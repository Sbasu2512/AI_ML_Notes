# Models for Continuous Variables

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** When the thing we predict is a measurement on a continuous scale (a price, a temperature, tomorrow's demand), there is no short list of possible answers to pick from, so a single guess is almost never exactly right. A good model therefore describes a *range of likely values* and says how confident it is, and a forecast is one such guess about a quantity that evolves over time, where the recent past carries most of the information about the near future.

---

## 6.1 Continuous-Variable Modelling

### 6.1.1 Continuous targets and probability densities

For a discrete target (a class label) the model outputs a probability for each label. For a **continuous target** $Y\in\mathbb{R}$ there are uncountably many values, and the probability of hitting any single exact value is $0$. We describe $Y$ with a **probability density function** (pdf) $p(y)$ instead.

**Definition.** $p(y)\ge 0$ is a density of $Y$ if for every interval

$$P(a\le Y\le b)=\int_a^b p(y)\,dy,\qquad \int_{-\infty}^{\infty}p(y)\,dy=1 .$$

Here $a,b$ are interval end points and $F(y)=P(Y\le y)=\int_{-\infty}^{y}p(t)\,dt$ is the **cumulative distribution function** (cdf).

Important properties that students often confuse:

| Property | Discrete $P(Y=y)$ | Continuous density $p(y)$ |
|---|---|---|
| Value at a point | a probability in $[0,1]$ | **not** a probability; can exceed $1$ |
| Probability of an exact value | positive | exactly $0$ |
| Probability of a set | sum over the set | integral over the set |
| Log-likelihood | $\le 0$ | can be positive (negative NLL) |

For example, $\mathcal{N}(\mu,\sigma^2)$ with $\sigma=0.1$ has peak density $1/(\sigma\sqrt{2\pi})\approx 3.99$, which is perfectly legal because the curve is only $\approx0.25$ wide.

**Gaussian density** (the workhorse):

$$\mathcal{N}(y\mid\mu,\sigma^2)=\frac{1}{\sqrt{2\pi\sigma^2}}\exp\!\Big(-\frac{(y-\mu)^2}{2\sigma^2}\Big),$$

where $\mu$ is the mean (location) and $\sigma^2>0$ the variance (spread). About $68\%$ of the mass lies within $\mu\pm\sigma$ and $95\%$ within $\mu\pm1.96\sigma$.

### 6.1.2 Regression as conditional distribution modelling

In supervised learning we are given inputs $\mathbf{x}$ (features) and want $y$. Classical regression learns a function $\hat y=f_\theta(\mathbf{x})$. The **probabilistic view** is that the correct object to learn is the *conditional distribution*

$$p(y\mid\mathbf{x};\theta),$$

where $\theta$ are the model parameters. The standard modelling assumption is

$$y=f_\theta(\mathbf{x})+\varepsilon,\qquad \varepsilon\sim\mathcal{N}(0,\sigma^2)\;\Longleftrightarrow\; y\mid\mathbf{x}\sim\mathcal{N}\big(f_\theta(\mathbf{x}),\sigma^2\big).$$

$f_\theta$ is the **signal** (what is predictable from $\mathbf{x}$) and $\varepsilon$ is the **noise** (what is not). The network or regression model only has to output the parameters of a distribution: $\mu=f_\theta(\mathbf{x})$ and optionally $\sigma=g_\theta(\mathbf{x})$.

```mermaid
flowchart LR
    X["Input x<br/>features"] --> M["Model f(theta)"]
    M --> P["Distribution parameters<br/>mu(x), sigma(x)"]
    P --> D["Predictive density<br/>p(y | x)"]
    D --> A["Point forecast<br/>mean or median"]
    D --> B["Interval<br/>mu +/- 1.96 sigma"]
    D --> C["Samples<br/>scenarios"]
```

*Figure 1. A probabilistic regressor outputs a density; point forecasts, intervals and scenarios are all read off that single object.*

### 6.1.3 Likelihood-based objectives

**Principle (maximum likelihood, see Module 1).** For i.i.d. training pairs $(\mathbf{x}_i,y_i)_{i=1}^n$ choose $\theta$ to maximize $\prod_i p(y_i\mid\mathbf{x}_i;\theta)$, equivalently to minimize the **negative log-likelihood** (NLL)

$$\mathcal{L}(\theta)=-\sum_{i=1}^{n}\log p(y_i\mid\mathbf{x}_i;\theta).$$

Taking the logarithm turns the product into a sum (numerically stable, easier to differentiate) and does not change the maximizer because $\log$ is increasing.

**(a) Gaussian noise gives squared error.** Substituting the Gaussian density,

$$\mathcal{L}=\frac n2\log(2\pi\sigma^2)+\frac{1}{2\sigma^2}\sum_{i=1}^{n}\big(y_i-f_\theta(\mathbf{x}_i)\big)^2 .$$

With $\sigma$ fixed, the first term is a constant and $\frac{1}{2\sigma^2}$ is a positive scale, so minimizing $\mathcal{L}$ over $\theta$ is **exactly minimizing the sum of squared errors**. MSE is therefore not an arbitrary choice: it *is* maximum likelihood under constant-variance Gaussian noise.

**(b) Estimating the noise level.** Let $S=\sum_i(y_i-f_\theta(\mathbf{x}_i))^2$. Differentiating with respect to $\sigma^2$:

$$\frac{\partial\mathcal{L}}{\partial\sigma^2}=\frac{n}{2\sigma^2}-\frac{S}{2\sigma^4}=0\;\Longrightarrow\;\hat\sigma^2=\frac Sn .$$

The ML noise variance is the mean squared residual. (The unbiased version divides by $n-\text{(number of fitted parameters)}$.)

**(c) Laplace noise gives absolute error.** With $p(y\mid\mathbf{x})=\frac1{2b}\exp(-\lvert y-f_\theta(\mathbf{x})\rvert/b)$,

$$\mathcal{L}=n\log(2b)+\frac1b\sum_i\lvert y_i-f_\theta(\mathbf{x}_i)\rvert,$$

so minimizing over $\theta$ is minimizing the **mean absolute error** (MAE).

**(d) Mean versus median.** Consider the best single constant $c$ for data $y_1,\dots,y_n$.

- Squared loss: $\frac{d}{dc}\sum_i(y_i-c)^2=-2\sum_i(y_i-c)=0\Rightarrow c=\bar y$ (the **mean**).
- Absolute loss: $\frac{d}{dc}\sum_i\lvert y_i-c\rvert=\sum_i\operatorname{sign}(c-y_i)=0$ when as many points lie below $c$ as above, i.e. $c=$ the **median**.

Hence MSE-trained models predict the conditional **mean** and MAE-trained models the conditional **median**, which is far less sensitive to outliers (for $\{1,2,3,4,100\}$ the mean is $22$ but the median is $3$).

**(e) Heteroscedastic Gaussian (learned variance).** Let the model output both $\mu_\theta(\mathbf{x})$ and $s_\theta(\mathbf{x})=\log\sigma_\theta(\mathbf{x})$ (predicting the log keeps $\sigma>0$). The per-example loss is

$$\ell=\tfrac12\log(2\pi)+s+\frac{(y-\mu)^2}{2e^{2s}} .$$

Gradients, using $\sigma^2=e^{2s}$:

$$\frac{\partial\ell}{\partial\mu}=\frac{\mu-y}{\sigma^2},\qquad \frac{\partial\ell}{\partial s}=1-\frac{(y-\mu)^2}{\sigma^2}.$$

Interpretation: the mean gradient is the usual residual **down-weighted by the predicted variance** (uncertain points influence the fit less), and $\partial\ell/\partial s=0$ exactly when $\sigma^2=(y-\mu)^2$, i.e. the model learns to predict how large its own error is. Predicting a huge $\sigma$ is not a free lunch because the term $s$ penalizes it.

**(f) Mixture density networks (MDN) (Supplementary).** When $p(y\mid\mathbf{x})$ is multi-modal (e.g. a bimodal arrival time) a single Gaussian is wrong, and its mean may lie in a region of near-zero density. Model instead

$$p(y\mid\mathbf{x})=\sum_{k=1}^{K}\pi_k(\mathbf{x})\,\mathcal{N}\big(y\mid\mu_k(\mathbf{x}),\sigma_k^2(\mathbf{x})\big),\quad \pi=\operatorname{softmax}(\cdot),$$

where $\pi_k$ are mixing weights ($\sum_k\pi_k=1$). The NLL is $-\log\sum_k\exp\big(\log\pi_k+\log\mathcal{N}_k\big)$, computed with the **log-sum-exp** trick for stability.

**(g) Quantile (pinball) loss (Supplementary).** To predict the $\tau$-quantile directly, minimize $\rho_\tau(u)=u\,(\tau-\mathbb{1}[u<0])$ with $u=y-c$. Setting the derivative of $\mathbb{E}\,\rho_\tau$ to zero gives $-\tau\big(1-F(c)\big)+(1-\tau)F(c)=0\Rightarrow F(c)=\tau$, so the minimizer is the $\tau$-quantile ($\tau=0.5$ recovers MAE up to a factor).

Summary of noise models:

| Assumed noise | Loss obtained | Predicts | Robust to outliers? |
|---|---|---|---|
| Gaussian, constant $\sigma$ | MSE | conditional mean | No |
| Laplace | MAE | conditional median | Yes |
| Gaussian, learned $\sigma(\mathbf{x})$ | Gaussian NLL | mean and spread | No (but down-weights noisy points) |
| Student-$t$ | heavy-tailed NLL | mean | Yes |
| Mixture of Gaussians | MDN NLL | whole multi-modal density | Depends |
| None (direct quantile) | Pinball | a chosen quantile | Yes |

### 6.1.4 Prediction uncertainty

Uncertainty has two sources:

- **Aleatoric** (data) uncertainty: irreducible randomness in $y$ given $\mathbf{x}$; captured by $\sigma(\mathbf{x})$.
- **Epistemic** (model) uncertainty: ignorance about $\theta$ because data are limited; shrinks with more data (Bayesian methods, ensembles). *(Supplementary)*

When the Gaussian predictive parameters are known, the central $100(1-\alpha)\%$ **prediction interval** is $\mu\pm z_{1-\alpha/2}\,\sigma$, with $z_{0.975}=1.96$ and $z_{0.90}=1.2816$ for an $80\%$ interval. In a fitted linear regression with Gaussian errors and estimated residual standard deviation $s$, a finite-sample interval for a new response at feature vector $\mathbf{x}_0$ is

$$\hat y_0\pm t_{n-p,\,1-\alpha/2}\,s\sqrt{1+\mathbf{x}_0^\top(X^\top X)^{-1}\mathbf{x}_0},$$

where $n$ is the number of training rows, $p$ is the number of fitted coefficients (including the intercept), and $t_{n-p,\,1-\alpha/2}$ is the Student-$t$ quantile. The extra factor accounts for both residual noise and uncertainty in the fitted mean; this formula assumes a full-rank design and independent Gaussian errors.

A probabilistic forecast must be judged on two properties: **calibration** (a nominal $95\%$ interval should contain the truth about $95\%$ of the time, called its *coverage*) and **sharpness** (narrower intervals are better *given* calibration). NLL and CRPS are *proper scoring rules* that reward both together.

### 6.1.5 Point prediction versus probabilistic prediction

| Aspect | Point prediction | Probabilistic prediction |
|---|---|---|
| Output | one number $\hat y$ | a distribution $p(y\mid\mathbf{x})$ |
| Typical loss | MSE, MAE | NLL, CRPS, pinball |
| Answers | "what is the best guess?" | "how likely is each value, how wrong could I be?" |
| Decisions | cannot size safety stock or risk | supports quantile-based decisions (e.g. order the 90th percentile) |
| Evaluation | error size | error size, calibration, sharpness |

A point forecast is always a *summary* of the density: mean (MSE-optimal), median (MAE-optimal) or any quantile.

### 6.1.6 Connection to time-series forecasting

A time series $y_1,y_2,\dots$ is a sequence of continuous variables. By the chain rule of probability

$$p(y_1,\dots,y_T)=\prod_{t=1}^{T}p\big(y_t\mid y_1,\dots,y_{t-1}\big).$$

Each factor is exactly a *conditional density of a continuous variable given the past*. Forecasting is therefore continuous-variable regression in which the "features" $\mathbf{x}_t$ are past values (and covariates). This is the same autoregressive factorization used for sequence models in Modules 3 and 4, except that the output layer predicts the parameters of a continuous density (e.g. $\mu_t,\sigma_t$ of a Gaussian) rather than a softmax over words.

---

## 6.2 Time-Series Forecasting

### 6.2.1 Time-indexed observations and their components

A **time series** is a sequence of observations $y_t$ indexed by time $t$ at a fixed **frequency** (hourly, daily, monthly). The order is part of the data: shuffling destroys information, unlike i.i.d. tabular data.

A series is commonly decomposed into:

| Component | Meaning | Example |
|---|---|---|
| **Trend** $T_t$ | long-run increase or decrease | growing user base |
| **Seasonality** $S_t$ | pattern repeating with a *fixed, known period* $m$ | weekly cycle ($m=7$), yearly ($m=12$ for months) |
| **Cycle** $C_t$ | rises and falls with *variable, longer* length, not tied to the calendar | business cycles |
| **Noise** $\varepsilon_t$ | unpredictable residual | measurement error |

Two standard combinations:

$$\text{Additive: } y_t=T_t+S_t+C_t+\varepsilon_t,\qquad \text{Multiplicative: } y_t=T_t\cdot S_t\cdot C_t\cdot\varepsilon_t .$$

Use the additive form when the seasonal swing has constant size; use the multiplicative form when the swing grows with the level (taking $\log$ converts it to an additive model).

### 6.2.2 Lagged variables and forecasting horizon

A **lag** $k$ of the series is $y_{t-k}$, the value $k$ steps in the past. The **forecast horizon** $h$ is how many steps ahead we predict: $\hat y_{t+h}$ made using information up to time $t$ (the **forecast origin**).

- **One-step-ahead:** $h=1$.
- **Multi-step:** $h>1$; error accumulates and uncertainty grows with $h$.

Three strategies produce an $H$-step forecast:

| Strategy | How | Pro | Con |
|---|---|---|---|
| **Recursive** | one model for $h=1$; feed each forecast back as the next lag | one model, simple | errors compound |
| **Direct** | a separate model $f_h$ for each $h=1..H$ | no feedback of errors | $H$ models, ignores dependence between horizons |
| **Multi-output / seq2seq** | one model outputs the whole vector $(\hat y_{t+1},\dots,\hat y_{t+H})$ | shares structure, natural for neural nets | needs more data |

```mermaid
flowchart LR
    subgraph REC["Recursive"]
        direction LR
        R0["y(t), y(t-1)"] --> R1["f"] --> R2["yhat(t+1)"]
        R2 --> R3["f"] --> R4["yhat(t+2)"]
    end
    subgraph DIR["Direct"]
        direction LR
        D0["y(t), y(t-1)"] --> D1["f_1"] --> D2["yhat(t+1)"]
        D0 --> D3["f_2"] --> D4["yhat(t+2)"]
    end
```

*Figure 2. In the recursive strategy the second forecast uses the first forecast as an input, so its error contains the first error. The direct strategy sends the same observed history to separate models.*

### 6.2.3 Autocorrelation and temporal dependence

**Temporal dependence** means $y_t$ is statistically related to $y_{t-k}$. It is what makes forecasting possible, and also what invalidates i.i.d. assumptions.

**Sample autocorrelation function (ACF)** at lag $k$:

$$r_k=\frac{\sum_{t=k+1}^{n}(y_t-\bar y)(y_{t-k}-\bar y)}{\sum_{t=1}^{n}(y_t-\bar y)^2},$$

where $\bar y$ is the sample mean and $n$ the series length. It is the correlation between the series and itself shifted by $k$, so $r_k\in[-1,1]$ and $r_0=1$. For white noise $r_k\approx0$ and about $95\%$ of the $r_k$ lie within $\pm1.96/\sqrt n$, which is the standard significance band.

**Computed example** with $y=(12,14,13,15,17,16,18,20,19,21)$, $n=10$. Mean $\bar y=16.5$, deviations $d=(-4.5,-2.5,-3.5,-1.5,0.5,-0.5,1.5,3.5,2.5,4.5)$, denominator $\sum d_t^2=82.5$.

- Lag 1 products $d_td_{t-1}$: $11.25,8.75,5.25,-0.75,-0.25,-0.75,5.25,8.75,11.25$ sum to $48.75$, so $r_1=48.75/82.5=0.591$.
- Lag 2 products sum to $37.0$, so $r_2=0.448$; lag 3 gives $r_3=0.148$.
- Band: $1.96/\sqrt{10}=0.620$. So only $r_1,r_2$ are large, and with $n=10$ even $r_1$ barely fails the formal test. The slow decay is the signature of the **upward trend**.

**Stationarity.** A series is (weakly) **stationary** if its mean, variance and autocovariances do not depend on $t$. Trend and changing seasonality violate this. Most classical methods and many ML models assume (approximate) stationarity, so we usually transform the series: **differencing** $\nabla y_t=y_t-y_{t-1}$ removes a linear trend, seasonal differencing $y_t-y_{t-m}$ removes seasonality, and $\log$ stabilizes growing variance.

The partial autocorrelation function (PACF) removes the effect of intermediate lags and helps choose the number of AR lags *(Supplementary)*.

### 6.2.4 Train/validation/test splitting without temporal leakage

**Data leakage** is any use of information at training time that would not be available at forecast time. Random shuffling or ordinary $k$-fold cross-validation leaks because a training row may sit *after* a validation row; neighbouring rows are highly correlated, so scores become over-optimistic.

**Correct protocol:**

1. Split chronologically: train $<$ validation $<$ test, never shuffle.
2. Fit *every* preprocessing step (scaler, imputer, encoders, feature selection) on training data only.
3. Build features using only data at or before the origin (e.g. a rolling mean must exclude the current target).
4. Optionally leave a **gap** between train and validation equal to the horizon (and any feature window) so that no target overlaps.
5. After model selection, retrain on train + validation, then touch the test set once.

Typical leaks: using centred moving averages, standardizing with whole-series statistics, using a future covariate that is unknown at forecast time, and tuning on the test set.

```python
import numpy as np

y = np.array([12, 14, 13, 15, 17, 16, 18, 20, 19, 21.0])
n_train = 8

# WRONG: statistics from the whole series leak future information
leaky = (y - y.mean()) / y.std()
# RIGHT: fit the scaler on the training part only
mu, sd = y[:n_train].mean(), y[:n_train].std()
ok = (y - mu) / sd
print(round(y.mean(), 3), round(mu, 3))      # 16.5  15.625

def prev_mean(y, w):
    """Mean of the w values BEFORE t (never includes y[t])."""
    return np.array([y[t - w:t].mean() for t in range(w, len(y))])

print(prev_mean(y, 3))   # first value uses y[0:3] to predict y[3]
```

*Output:* `16.5  15.625` and `[13. 14. 15. 16. 17. 18. 19.]`. The leaky scaler uses a mean ($16.5$) that contains the test values; the correct one uses $15.625$.

### 6.2.5 Baseline forecasting methods

A forecasting model is only useful if it beats simple baselines. Always report them.

| Baseline | Forecast $\hat y_{t+h}$ | Good for |
|---|---|---|
| **Mean** | $\bar y$ of history | stationary, no trend |
| **Naive** | $y_t$ | random-walk-like data |
| **Seasonal naive** | $y_{t+h-m\lceil h/m\rceil}$ (same season last cycle) | strong seasonality |
| **Drift** | $y_t+h\,\frac{y_t-y_1}{t-1}$ | steady trend |
| **Moving average** $(w)$ | mean of last $w$ values | smooth noisy level |
| **Simple exponential smoothing (SES)** | level $\ell_t$ | level with no trend/season |

**Simple exponential smoothing.** Keep a running level updated by

$$\ell_t=\alpha\,y_t+(1-\alpha)\,\ell_{t-1},\qquad 0<\alpha\le1,\qquad \hat y_{t+h}=\ell_t ,$$

where $\alpha$ is the smoothing parameter. Unrolling the recursion shows why it is called exponential:

$$\ell_t=\alpha y_t+\alpha(1-\alpha)y_{t-1}+\alpha(1-\alpha)^2y_{t-2}+\cdots+(1-\alpha)^t\ell_0 ,$$

a weighted average whose weights decay geometrically and sum to $1$. Large $\alpha$ reacts quickly to change (approaches the naive method as $\alpha\to1$); small $\alpha$ averages over a long history.

### 6.2.6 Classical forecasting overview *(Supplementary context)*

- **Moving-average smoothing** averages recent *observations* (above). Do not confuse it with the $\mathrm{MA}(q)$ *process*, which regresses on past *noise* terms.
- **Autoregressive model AR($p$):**

$$y_t=c+\phi_1y_{t-1}+\cdots+\phi_py_{t-p}+\varepsilon_t,\qquad \varepsilon_t\sim\mathcal{N}(0,\sigma^2),$$

where $c$ is a constant, $\phi_i$ are coefficients and $\varepsilon_t$ is white noise. It is just linear regression of $y_t$ on its own lags, so the least-squares solution is the **normal equation** $\hat\beta=(X^\top X)^{-1}X^\top\mathbf{y}$. Because the Gaussian noise assumption holds, this is also the maximum-likelihood estimate (Section 6.1.3a).

- For AR(1), $y_t=c+\phi y_{t-1}+\varepsilon_t$ is stationary iff $\lvert\phi\rvert<1$ with mean $c/(1-\phi)$ and $\mathrm{ACF}\ \rho_k=\phi^k$. At $\phi=1$ it becomes a **random walk**, for which the best forecast is the naive forecast and the $h$-step standard deviation grows as $\sigma\sqrt h$.
- **ARIMA($p,d,q$)** adds $d$ rounds of differencing and $q$ noise lags; seasonal versions add seasonal terms.

### 6.2.7 Machine-learning approaches with lag features

The key idea: **turn forecasting into ordinary supervised learning** with a sliding window. For window length $p$ and one-step target:

$$\mathbf{x}_t=(y_{t-1},y_{t-2},\dots,y_{t-p},\ \text{extra features}),\qquad \text{target}=y_t .$$

```text
Algorithm  MAKE-SUPERVISED(y[1..n], p)
  rows <- empty list
  for t = p+1 to n:
      x_t <- [ y[t-1], y[t-2], ..., y[t-p] ]    # only the past
      add (x_t, y[t]) to rows
  return rows            # n - p supervised examples
```

Extra features that help: rolling statistics over *past* windows, calendar variables (hour, weekday, month, holiday) and Fourier terms for seasonality, plus known future covariates (planned promotions). Any model can be used: linear regression (= AR with covariates), random forests, gradient-boosted trees, MLPs.

Practical cautions:

- **Trees cannot extrapolate.** A tree predicts an average of training targets, so on a trending series it saturates at the highest value seen. Model the *difference* or the ratio to the last value, or detrend first.
- Window length $p$ should cover at least one seasonal period.
- One model can be trained across *many related series* (global model), which helps when each series is short.

### 6.2.8 Neural sequence approaches

Forecasting is sequence modelling, so the architectures of Modules 3 and 4 apply directly.

```mermaid
flowchart LR
    H["History<br/>y(t-p+1) ... y(t)<br/>+ covariates"] --> E["Encoder<br/>RNN / LSTM /<br/>Transformer"]
    E --> C["Context<br/>vector or<br/>attention"]
    C --> D["Decoder<br/>autoregressive or<br/>parallel"]
    D --> O["Output head<br/>mu(t+h), sigma(t+h)<br/>h = 1 .. H"]
```

*Figure 3. Encoder-decoder forecaster. The encoder summarizes the history; the decoder emits parameters of a predictive distribution for each future step.*

| Model | Idea for forecasting | Relation to earlier modules |
|---|---|---|
| **RNN / LSTM / GRU** | hidden state carries the history; gates retain long-range seasonality | Module 3; trained with BPTT |
| **Seq2seq** | encoder reads history, decoder generates horizon $H$ | Module 3 encoder-decoder |
| **Attention / Transformer** | attend to the *same phase of earlier cycles*, ignoring distance | Module 4 |
| **Probabilistic head** | decoder outputs $(\mu,\sigma)$ per step, trained with Gaussian NLL | Section 6.1.3 |

Two training issues carry over from sequence models: **teacher forcing** (feeding true past values while training) versus feeding the model's own forecasts at test time creates **exposure bias**, and recursive decoding accumulates error exactly as in Section 6.2.2. Neural models shine with many series, long histories and rich covariates; on a single short series, simple baselines and linear models are often equal or better.

### 6.2.9 Forecast evaluation metrics

Let $e_t=y_t-\hat y_t$ be the forecast error on $n$ test points.

| Metric | Formula | Unit | Limitations |
|---|---|---|---|
| **MAE** | $\frac1n\sum_t\lvert e_t\rvert$ | same as $y$ | scale-dependent; cannot compare series; optimal = median |
| **MSE** | $\frac1n\sum_te_t^2$ | $y^2$ | very sensitive to outliers; units awkward |
| **RMSE** | $\sqrt{\mathrm{MSE}}$ | same as $y$ | still outlier-sensitive, scale-dependent |
| **MAPE** | $\frac{100}{n}\sum_t\frac{\lvert e_t\rvert}{\lvert y_t\rvert}\ \%$ | % | undefined if $y_t=0$; tiny actuals dominate, so minimizing MAPE can yield a biased point forecast |
| **sMAPE** | $\frac{100}{n}\sum_t\frac{2\lvert e_t\rvert}{\lvert y_t\rvert+\lvert\hat y_t\rvert}$ | % | still unstable near zero; asymmetric in practice |
| **MASE** | $\mathrm{MAE}\big/\frac{1}{N-m}\sum_{t>m}\lvert y_t-y_{t-m}\rvert$ | none | scale-free; $<1$ means better than (seasonal) naive on training data |

Rules of thumb: use MAE/RMSE for one series, MASE across series, avoid MAPE when values may be $0$ or near $0$, and choose the metric that matches the business cost (RMSE if large errors are disproportionately costly). The metric should be consistent with the loss that was trained.

### 6.2.10 Rolling-origin (time-series) cross-validation

Ordinary $k$-fold CV is invalid for time series. **Rolling-origin evaluation** repeatedly moves the forecast origin forward:

```text
Fold 1:  [TTTT]V . . .        origin n=4, predict y5
Fold 2:  [TTTTT]V . .         origin n=5, predict y6
Fold 3:  [TTTTTT]V .          origin n=6, predict y7
         T = training window (expanding), V = validation point(s)
```

*Figure 4. Expanding-window rolling origin. A sliding-window variant drops the oldest point each fold so the training size stays constant.*

```text
Algorithm  ROLLING-ORIGIN-CV(y, n0, H, model)
  for origin = n0 to n - H, step s:
      fit model on y[1..origin]          # only the past
      forecast y[origin+1 .. origin+H]
      record the errors
  return average of the recorded errors  # mean over folds
```

Differences from $k$-fold: each validation block lies *after* its training data, training sets overlap and grow, and the error is averaged over many origins, so it reveals how performance changes over time. Cost is one model fit per fold.

Code for baselines and rolling-origin evaluation on $z=(10,12,11,13,15,14,16)$:

```python
import numpy as np

def naive(h):   return h[-1]
def mean3(h):   return h[-3:].mean()
def ses(h, a=0.5):
    level = h[0]
    for v in h[1:]:
        level = a * v + (1 - a) * level   # EWMA update
    return level

z = np.array([10, 12, 11, 13, 15, 14, 16.0])
for name, m in [("naive", naive), ("ma3", mean3), ("ses", ses)]:
    f, a = [], []
    for n in (4, 5, 6):                # rolling origin, expanding
        f.append(m(z[:n]))             # fit on z[:n] only
        a.append(z[n])                 # score on next point
    f, a = np.array(f), np.array(a)
    e = a - f
    print(name, f, "MAE %.3f RMSE %.3f MAPE %.2f%%" % (
        np.abs(e).mean(), np.sqrt((e ** 2).mean()),
        100 * (np.abs(e) / a).mean()))
```

*Output:*

```text
naive [13. 15. 14.] MAE 1.667 RMSE 1.732 MAPE 10.99%
ma3 [12. 13. 14.] MAE 2.000 RMSE 2.160 MAPE 13.21%
ses [12.  13.5  13.75] MAE 1.917 RMSE 2.184 MAPE 12.54%
```

Complexity: each baseline fit is $O(n)$ per fold, so the evaluation is $O(n\cdot F)$ for $F$ folds.

### 6.2.11 Forecast intervals and uncertainty *(Supplementary)*

- **Residual-based interval.** If one-step residuals have standard deviation $s$ (estimated with $n-\text{(parameters)}$ degrees of freedom), a $95\%$ interval is $\hat y_{t+1}\pm1.96\,s$. This ignores parameter uncertainty, so it is slightly too narrow for small samples.
- **Widening with horizon.** For a random walk the $h$-step interval is $\hat y\pm1.96\,s\sqrt h$; for AR models it widens to the stationary spread.
- **Quantile regression / pinball loss** produces interval end points directly (e.g. $\tau=0.05$ and $0.95$).
- **Probabilistic networks** output $\sigma_{t+h}$ trained by NLL, and **sampling** from them gives scenario paths.
- Always check **coverage** on held-out data.

### 6.2.12 Common issues

| Issue | Meaning | Symptom | Remedy |
|---|---|---|---|
| **Non-stationarity** | mean/variance/seasonality change with time | slowly decaying ACF; trees plateau | differencing, log transform, detrending, predict changes |
| **Concept drift** | the relation between inputs and target changes | error increases over time after deployment | monitor error, retrain on recent data, sliding windows, down-weight old data |
| **Leakage** | future information in features or preprocessing | great validation score, poor live score | chronological splits, fit transforms on train only, shift rolling features |
| **Sparse history** | short series or many missing values | unstable estimates | global models across series, simple baselines, pooling, imputation using only the past |
| **Changing seasonality** | period or amplitude shifts | seasonal naive degrades | adaptive/multiple seasonality, recent-weighted fitting, include calendar/event covariates |

---

## Worked Example: Lag Features, Forecast and Error Metrics

**Problem.** The series $y=(12,14,13,15,17,16,18,20,19,21)$ (indexed $t=1..10$) is observed. Train on the first $8$ points and test on $y_9=19,\ y_{10}=21$. (a) Build lag-2 features and fit the AR(2) model $y_t=\beta_0+\beta_1y_{t-1}+\beta_2y_{t-2}$ by least squares. (b) Forecast $y_9$ and $y_{10}$ both one-step-ahead and recursively. (c) Compute MAE, MSE, RMSE and MAPE and compare with the naive forecast. (d) Give a $95\%$ interval for $y_9$.

**Given.** $n=10$; $p=2$; chronological split $8/2$.

**Approach.** Lagging turns the series into a regression table. Use only training data to fit; evaluate on the held-out last two points.

**Step 1: supervised table (training only).** Targets start at $t=3$ because two lags are needed, giving $8-2=6$ rows.

| $t$ | $1$ (bias) | $y_{t-1}$ | $y_{t-2}$ | target $y_t$ |
|---|---|---|---|---|
| 3 | 1 | 14 | 12 | 13 |
| 4 | 1 | 13 | 14 | 15 |
| 5 | 1 | 15 | 13 | 17 |
| 6 | 1 | 17 | 15 | 16 |
| 7 | 1 | 16 | 17 | 18 |
| 8 | 1 | 18 | 16 | 20 |

**Step 2: normal equations** $X^\top X\beta=X^\top\mathbf{y}$:

$$X^\top X=\begin{bmatrix}6&93&87\\93&1459&1360\\87&1360&1279\end{bmatrix},\qquad X^\top\mathbf{y}=\begin{bmatrix}99\\1552\\1453\end{bmatrix}.$$

Solve by elimination. Subtract row 3 from row 2: $6\beta_0+99\beta_1+81\beta_2=99$. Subtract row 1 from this: $6\beta_1-6\beta_2=0$, so $\beta_1=\beta_2=c$. Row 1 gives $\beta_0=16.5-30c$. Substituting in row 2: $93(16.5-30c)+2819c=1552\Rightarrow1534.5+29c=1552\Rightarrow c=17.5/29=0.6034$. Hence

$$\hat\beta=(-1.6034,\ 0.6034,\ 0.6034).$$

**Step 3: training residuals** $y_t-\hat y_t$: $(-1.086,\ 0.310,\ 1.707,\ -1.707,\ -0.310,\ 1.086)$, so $\mathrm{SSE}=8.379$. With $6-3=3$ degrees of freedom, $s=\sqrt{8.379/3}=1.671$.

**Step 4: forecasts.**

- $\hat y_9=-1.6034+0.6034(20+18)=\mathbf{21.328}$ (lags $y_8=20,y_7=18$ are observed).
- One-step $\hat y_{10}$ uses the *true* $y_9=19$: $-1.6034+0.6034(19+20)=\mathbf{21.931}$.
- Recursive $\hat y_{10}$ uses the *forecast* $\hat y_9$: $-1.6034+0.6034(21.328+20)=\mathbf{23.336}$.

**Step 5: errors** (actual $-$ forecast), actual $=(19,21)$:

| Method | $e_9$ | $e_{10}$ | MAE | MSE | RMSE | MAPE |
|---|---|---|---|---|---|---|
| AR(2), one-step | $-2.328$ | $-0.931$ | 1.629 | 3.142 | 1.773 | 8.34% |
| AR(2), recursive | $-2.328$ | $-2.336$ | 2.332 | 5.436 | 2.332 | 11.69% |
| Naive ($\hat y_9=20,\hat y_{10}=19$) | $-1$ | $2$ | 1.500 | 2.500 | 1.581 | 7.39% |

For example one-step MAPE $=\frac{100}{2}\big(\frac{2.328}{19}+\frac{0.931}{21}\big)=\frac{100}{2}(0.1225+0.0443)=8.34\%$.

**Step 6: prediction interval for $y_9$.** With $n=6$ training rows and $p=3$ coefficients, the residual degrees of freedom are $3$. For $\mathbf{x}_0=(1,20,18)$, the leverage is $h_0=\mathbf{x}_0^\top(X^\top X)^{-1}\mathbf{x}_0=1.3534$. Using $t_{0.975,3}=3.182$ and $s=1.6713$ gives

$$\hat y_9\pm t_{0.975,3}s\sqrt{1+h_0}=21.3276\pm8.1594=[13.17,\,29.49].$$

This finite-sample interval accounts for uncertainty in both the future observation and the fitted regression coefficients; it contains the actual value $19$.

**Interpretation.** Both forecasts over-predict because the fitted lag weights sum to $1.207>1$, extrapolating the training uptrend, while the true series flattened. Recursive forecasting is worse than one-step because the second forecast inherits the first error. On these two points the naive baseline is not beaten (MASE with training naive scale $\frac17\sum\lvert\Delta y\rvert=1.714$: AR(2) $0.95$ versus naive $0.875$); with only 6 training rows and 2 test points this comparison is statistically meaningless, but it illustrates why baselines must always be reported.

**Complexity.** Building features is $O(np)$; the normal equations cost $O(np^2+p^3)$; each forecast is $O(p)$.

```python
import numpy as np

def make_lags(y, p):
    """Rows [1, y[t-1], ..., y[t-p]] with target y[t]."""
    X = [[1.0] + [y[t - k] for k in range(1, p + 1)]
         for t in range(p, len(y))]
    return np.array(X), np.array(y[p:], dtype=float)

def metrics(actual, pred):
    e = actual - pred
    return {"MAE": np.abs(e).mean(),
            "MSE": (e ** 2).mean(),
            "RMSE": np.sqrt((e ** 2).mean()),
            "MAPE%": 100 * (np.abs(e) / np.abs(actual)).mean()}

y = np.array([12, 14, 13, 15, 17, 16, 18, 20, 19, 21.0])
train, test = y[:8], y[8:]             # chronological split
X, Y = make_lags(train, p=2)           # 6 rows, no test data used
beta = np.linalg.solve(X.T @ X, X.T @ Y)   # normal equations
print("beta", beta.round(4))           # [-1.6034 0.6034 0.6034]

resid = Y - X @ beta
s = np.sqrt((resid ** 2).sum() / (len(Y) - 3))   # n - (p+1) dof
print("s", round(s, 4))                # 1.6713

# one-step forecasts: use the TRUE previous values as lags
one = np.array([beta @ [1, y[t-1], y[t-2]] for t in (8, 9)])
print("one-step", one.round(4))        # [21.3276 21.931]

# recursive forecast: feed the first forecast back in as a lag
f9 = beta @ [1, y[7], y[6]]
f10 = beta @ [1, f9, y[7]]
rec = np.array([f9, f10])
print("recursive", rec.round(4))       # [21.3276 23.3356]

naive = np.array([y[7], y[8]])         # y_hat(t) = y(t-1)
for name, f in [("one-step", one), ("recursive", rec),
                ("naive", naive)]:
    r = metrics(test, f)
    print(name, {k: round(float(v), 3) for k, v in r.items()})
lo, hi = f9 - 1.96 * s, f9 + 1.96 * s
print("95% interval y9:", round(lo, 2), round(hi, 2))
```

*Output:*

```text
beta [-1.6034  0.6034  0.6034]
s 1.6713
one-step [21.3276 21.931 ]
recursive [21.3276 23.3356]
one-step {'MAE': 1.629, 'MSE': 3.142, 'RMSE': 1.773, 'MAPE%': 8.342}
recursive {'MAE': 2.332, 'MSE': 5.436, 'RMSE': 2.332, 'MAPE%': 11.686}
naive {'MAE': 1.5, 'MSE': 2.5, 'RMSE': 1.581, 'MAPE%': 7.393}
95% interval y9: 18.05 24.6
```

Edge cases: the first $p$ points have no full lag window and are dropped; with $p$ close to $n$ the system is under-determined; an exactly collinear lag matrix (e.g. a perfectly linear series) makes $X^\top X$ singular, so use `np.linalg.lstsq` or ridge regularization in practice.

---

## Common Mistakes

> **Watch Out:** Using shuffled $k$-fold cross-validation (or `train_test_split` with `shuffle=True`) on a time series. Rows are autocorrelated, so training rows next to each validation row leak the answer and the score is over-optimistic. Always split chronologically and evaluate with rolling-origin CV.

> **Watch Out:** Treating a density value as a probability. $p(y)=3.99$ is possible and legal; only integrals of $p$ are probabilities, and a good model can have a *negative* NLL. Likewise, "MSE is the loss" is an assumption (Gaussian noise of constant variance), not a law: heavy-tailed data call for MAE, Huber or Student-$t$ losses.

> **Watch Out:** Computing MAPE when actual values can be $0$ or tiny, or reading a MAPE comparison across series with different scales. MAPE is undefined at $0$ and its $1/\lvert y_t\rvert$ weighting lets small actuals dominate; it is symmetric for over- and under-forecasts at a fixed positive actual, but minimizing average MAPE can select a point forecast different from the mean- or median-optimal forecast. Use MAE/RMSE for one series or MASE for comparisons, and always compare against the naive/seasonal-naive baseline.

---

## Solved Practice Questions

**Question 1 (probabilistic loss).** Two models predict the observations $y=(3,5)$ with means $\mu=(2.5,6)$. Model A uses $\sigma=(1,1)$; Model B uses $\sigma=(0.5,1.5)$. (a) Compute the Gaussian NLL of each model. (b) Which is better and why? (c) What is the ML estimate of a single shared $\sigma$ for these residuals?

*Solution.* Per point $\ell=\tfrac12\ln(2\pi)+\ln\sigma+\frac{(y-\mu)^2}{2\sigma^2}$ with $\tfrac12\ln2\pi=0.9189$. Residuals: $r_1=0.5$, $r_2=-1$.

- Model A: $\ell_1=0.9189+0+\frac{0.25}{2}=1.0439$; $\ell_2=0.9189+0+\frac{1}{2}=1.4189$. Total $\mathbf{2.4629}$.
- Model B: $\ell_1=0.9189+\ln0.5+\frac{0.25}{0.5}=0.9189-0.6931+0.5=0.7258$; $\ell_2=0.9189+\ln1.5+\frac{1}{4.5}=0.9189+0.4055+0.2222=1.5466$. Total $\mathbf{2.2724}$.
- (b) Model B has the lower NLL because it is *confident where it was accurate* (small $\sigma$ for the small error) and *humble where it erred* (larger $\sigma$ for the large error). The $\ln\sigma$ term stops it from claiming huge $\sigma$ everywhere.
- (c) $\hat\sigma^2=\frac1n\sum r_i^2=\frac{0.25+1}{2}=0.625$, $\hat\sigma=0.791$.

**Question 2 (rolling origin).** For $z=(10,12,11,13,15,14,16)$ run an expanding rolling-origin evaluation with origins $n=4,5,6$ (one-step forecasts) for the naive and 3-point moving-average forecasters and report MAE, RMSE and MAPE.

*Solution.* Targets are $z_5,z_6,z_7=15,14,16$.

- Naive forecasts $=z_n$: $(13,15,14)$ so errors $(2,-1,2)$. MAE $=5/3=1.667$; RMSE $=\sqrt{(4+1+4)/3}=1.732$; MAPE $=\frac{100}{3}(\frac2{15}+\frac1{14}+\frac2{16})=10.99\%$.
- MA(3): origin 4 uses $(12,11,13)\to12$; origin 5 uses $(11,13,15)\to13$; origin 6 uses $(13,15,14)\to14$. Errors $(3,1,2)$. MAE $=2.0$; RMSE $=\sqrt{14/3}=2.160$; MAPE $=\frac{100}3(\frac3{15}+\frac1{14}+\frac2{16})=13.21\%$.

Naive wins on all three metrics here: the series has an upward trend, so averaging past values lags behind it. (The code in Section 6.2.10 reproduces these numbers and also shows SES with $\alpha=0.5$: MAE $1.917$.)

**Question 3 (seasonal baseline and MASE).** Quarterly sales (period $m=4$) were $20,30,50,40,24,34,54,44$. The next four actual values are $26,33,60,45$. (a) Forecast with seasonal naive. (b) Compute MAE, RMSE, MAPE and the seasonal MASE. (c) Compare with the plain naive forecast.

*Solution.* (a) Seasonal naive repeats the last cycle: $\hat y=(24,34,54,44)$. Errors $=(26-24,\ 33-34,\ 60-54,\ 45-44)=(2,-1,6,1)$.

(b) MAE $=10/4=2.5$; MSE $=(4+1+36+1)/4=10.5$, RMSE $=3.240$; MAPE $=\frac{100}{4}\big(\frac2{26}+\frac1{33}+\frac6{60}+\frac1{45}\big)=5.74\%$. The training seasonal-naive scale is $\frac14\sum_{t=5}^8\lvert y_t-y_{t-4}\rvert=\frac{4+4+4+4}{4}=4$, so $\mathrm{MASE}=2.5/4=\mathbf{0.625}<1$: better than the in-sample seasonal naive.

(c) Plain naive forecasts $44$ for all four quarters: errors $(-18,-11,16,1)$, MAE $=11.5$ (RMSE $13.25$), about $4.6$ times worse, because it ignores the seasonal pattern. Seasonality dominates here, so the correct baseline is seasonal naive, not naive.

---

## Unsolved Practice Set

1. Starting from the Laplace density $p(y\mid\mathbf{x})=\frac1{2b}\exp\!\big(-\lvert y-f_\theta(\mathbf{x})\rvert/b\big)$, derive the negative log-likelihood and show that maximum likelihood corresponds to MAE minimization. Then show that the best constant prediction under absolute loss is the median, and explain which loss you would choose for data with occasional extreme outliers and why.

2. The series $(8,10,9,12,11,13,12,15,14,16)$ is split chronologically into training ($t=1..8$) and test ($t=9,10$). Build lag-1 features, fit the AR(1) model $y_t=\beta_0+\beta_1y_{t-1}$ by least squares on the training rows, produce recursive forecasts for $t=9,10$, and compute MAE, RMSE and MAPE. Also compute the lag-1 sample autocorrelation of the training part and compare your model with the naive forecast using MASE.

3. A retailer's daily-demand model scored MAPE $4\%$ with random $5$-fold cross-validation but $15\%$ after deployment. Many days have zero sales and the data contain a yearly seasonal pattern and a price change last quarter. Identify at least four likely causes (including leakage and concept drift), redesign the validation protocol (splits, gaps, preprocessing, metric choice and baselines), and state how you would monitor the deployed model.

---

## One-Page Revision Sheet

**Continuous targets**

| Item | Key fact |
|---|---|
| Density | $P(a\le Y\le b)=\int_a^bp(y)dy$; $p(y)$ may exceed $1$; $P(Y=y)=0$ |
| Regression as distribution | learn $p(y\mid\mathbf{x};\theta)$; $y=f_\theta(\mathbf{x})+\varepsilon$ |
| NLL | $-\sum_i\log p(y_i\mid\mathbf{x}_i;\theta)$ |
| Gaussian + fixed $\sigma$ | NLL $\propto\sum(y-f)^2$: MSE, predicts mean |
| Laplace | MAE, predicts median |
| ML variance | $\hat\sigma^2=\frac1n\sum(y_i-f_i)^2$ |
| Learned $\sigma$ | $\partial\ell/\partial\mu=(\mu-y)/\sigma^2$; $\partial\ell/\partial\log\sigma=1-(y-\mu)^2/\sigma^2$ |
| MDN | $\sum_k\pi_k\mathcal{N}_k$, use log-sum-exp; for multi-modal $y$ |
| Pinball loss | $\rho_\tau(u)=u(\tau-\mathbb{1}[u<0])$; minimizer is $\tau$-quantile |
| Interval | $\mu\pm1.96\sigma$ ($95\%$); check coverage and sharpness |
| Point vs probabilistic | point = summary (mean, median, quantile) of the density |

**Time series**

| Item | Key fact |
|---|---|
| Components | trend, seasonality (fixed period $m$), cycle (variable), noise; additive vs multiplicative |
| Horizon strategies | recursive (errors compound), direct ($H$ models), multi-output |
| ACF | $r_k=\sum(y_t-\bar y)(y_{t-k}-\bar y)/\sum(y_t-\bar y)^2$; band $\pm1.96/\sqrt n$ |
| Stationarity | constant mean, variance, autocovariance; fix by differencing, $\log$ |
| AR($p$) | linear regression on own lags; $\hat\beta=(X^\top X)^{-1}X^\top y$; AR(1) stationary iff $\lvert\phi\rvert<1$ |
| SES | $\ell_t=\alpha y_t+(1-\alpha)\ell_{t-1}$; geometric weights sum to $1$ |
| Baselines | mean, naive, seasonal naive, drift, MA, SES: always report |
| Lag features | rows $(y_{t-1..t-p},\text{covariates})\to y_t$; $n-p$ examples; trees cannot extrapolate trend |
| Neural | RNN/LSTM, seq2seq, attention/Transformer; probabilistic $(\mu,\sigma)$ head; exposure bias |

**Metrics**

| Metric | Formula | Caution |
|---|---|---|
| MAE | $\frac1n\sum\lvert e\rvert$ | scale-dependent |
| MSE / RMSE | $\frac1n\sum e^2$ / $\sqrt{\cdot}$ | outlier-sensitive |
| MAPE | $\frac{100}n\sum\lvert e\rvert/\lvert y\rvert$ | undefined at $y=0$; tiny actuals dominate and can bias the MAPE-optimal forecast |
| sMAPE | $\frac{100}n\sum\frac{2\lvert e\rvert}{\lvert y\rvert+\lvert\hat y\rvert}$ | unstable near $0$ |
| MASE | $\mathrm{MAE}/$naive training MAE | $<1$ beats naive |

**Decision rules**

- Split chronologically; never shuffle; fit all preprocessing on training only.
- Rolling-origin CV: fit on past, forecast next block, move the origin, average the errors.
- Beat the naive (or seasonal naive) baseline before trusting any model.
- Pick MAE/RMSE for one series, MASE across series; avoid MAPE with zeros.
- Multi-step uncertainty grows with $h$ (random walk: $\sigma\sqrt h$).
- Non-stationarity: difference or detrend. Drift: monitor and retrain.

**Common issues:** non-stationarity, concept drift, leakage, sparse history, changing seasonality.
