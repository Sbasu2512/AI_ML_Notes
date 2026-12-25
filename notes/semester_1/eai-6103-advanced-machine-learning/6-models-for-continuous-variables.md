# Models for Continuous Variables

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** When the thing we predict is a measurement on a continuous scale (a price, a temperature, tomorrow's demand), there is no short list of possible answers to pick from, so a single guess is almost never exactly right. A good model therefore describes a *range of likely values* and says how confident it is, and a forecast is one such guess about a quantity that evolves over time, where the recent past carries most of the information about the near future.

**Notation.** $y$ is a continuous target, $\mathbf{x}$ the inputs, $p(y\mid\mathbf{x};\theta)$ the model's conditional density, $\mu,\sigma$ a Gaussian mean and standard deviation, $y_t$ a time series, $h$ the forecast horizon, $m$ a seasonal period, $e_t=y_t-\hat y_t$ a forecast error. Parts marked *(supplementary)* go beyond the listed syllabus bullets. Module 1 (maximum likelihood, least squares) and Modules 3 and 4 (sequence models) are assumed.

## 1. Introduction and Overview

**What the topic is about.** Modelling targets that take values on a continuum: densities, regression as conditional-distribution modelling, likelihood objectives and uncertainty (6.1), and the special case where the target is a time series to be forecast (6.2).

**Why it matters.** Most real prediction problems (demand, price, load, temperature) have continuous targets. Squared error, absolute error, intervals and forecast metrics are all consequences of a probabilistic model, and choosing among them correctly depends on understanding that model.

**Problem addressed.** A single number hides uncertainty, and ordinary machine-learning habits (shuffled cross-validation, i.i.d. assumptions) break when observations are ordered in time.

**Prerequisites.** Probability densities, expectation and variance, maximum likelihood, linear regression, gradient descent (Module 1); recurrent models and attention (Modules 3 and 4).

**Major components.**

```mermaid
flowchart TD
    C["Models for continuous variables"] --> A["6.1 Continuous-variable modelling"]
    C --> B["6.2 Time-series forecasting"]
    A --> A1["Densities and conditional models"]
    A --> A2["Likelihood objectives: MSE, MAE, NLL"]
    A --> A3["Uncertainty and probabilistic forecasts"]
    B --> B1["Components, lags, autocorrelation"]
    B --> B2["Leakage-free splitting and baselines"]
    B --> B3["AR, lag-feature ML, neural models"]
    B --> B4["Metrics, rolling origin, intervals, issues"]
```

*Figure 1. Topic hierarchy. Section 6.1 supplies the probabilistic machinery; Section 6.2 applies it to ordered data.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Continuous targets and probability densities

**Definition.** A continuous random variable $Y\in\mathbb{R}$ has a **probability density function** (pdf) $p(y)\ge0$ such that for every interval
$$P(a\le Y\le b)=\int_a^bp(y)\,dy,\qquad\int_{-\infty}^{\infty}p(y)\,dy=1,$$
and a **cumulative distribution function** (cdf) $F(y)=P(Y\le y)=\int_{-\infty}^yp(t)\,dt$.

**Intuition.** With uncountably many possible values the probability of hitting any one exactly is $0$; what is meaningful is the probability of landing in a region, which is the area under the density curve.

**Purpose and significance.** The density is the object that a probabilistic regressor outputs; likelihoods, intervals and scoring rules are all defined from it.

**Detailed explanation.** A density value is **not** a probability and can exceed $1$: $\mathcal{N}(\mu,\sigma^2)$ with $\sigma=0.1$ has peak $1/(\sigma\sqrt{2\pi})\approx3.99$, which is legal because the curve is only about $0.25$ wide. Consequently the log-likelihood of continuous data can be positive and a good model can have a *negative* NLL.

**Types and classifications.**

| Property | Discrete $P(Y=y)$ | Continuous density $p(y)$ |
|:--|:--|:--|
| Value at a point | a probability in $[0,1]$ | **not** a probability; can exceed $1$ |
| Probability of an exact value | positive | exactly $0$ |
| Probability of a set | sum over the set | integral over the set |
| Log-likelihood | $\le0$ | can be positive (negative NLL) |

**Formulation.** The Gaussian density (the workhorse):
$$\mathcal{N}(y\mid\mu,\sigma^2)=\frac{1}{\sqrt{2\pi\sigma^2}}\exp\!\Big(-\frac{(y-\mu)^2}{2\sigma^2}\Big).$$
*Legend:* $\mu$ mean (location), $\sigma^2>0$ variance (spread). *Meaning:* a bell curve; about $68\%$ of the mass lies within $\mu\pm\sigma$ and $95\%$ within $\mu\pm1.96\sigma$. *Reasoning:* the exponent penalizes squared distance from $\mu$. *Assumptions:* a single mode, symmetric noise. *Use:* the default noise model for regression. *Example:* for $\sigma=0.1$ the peak is $3.989$ and $P(-\sigma\le Y\le\sigma)=0.6827$ (Section 5.1).

**Short example.** If $Y\sim\mathcal{N}(0,0.1^2)$ the density at $0$ is $3.989$ yet the probability of the interval $[-0.1,0.1]$ is only $0.683$.

**Visual representation.**

```mermaid
flowchart LR
    D["Density p(y)<br/>height can exceed 1"] -->|"integrate over an interval"| P["Probability<br/>always between 0 and 1"]
    D -->|"integrate over all y"| T["Total mass = 1"]
    D -->|"cumulative integral"| F["cdf F(y)"]
```

*Figure 2. A density becomes a probability only after integration; the total area is $1$.*

**Practical relevance.** Every likelihood-based regression loss (Section 2.3) is the negative log of a density.

### 2.2 Regression as conditional distribution modelling

**Definition.** The probabilistic view of regression learns the **conditional distribution** $p(y\mid\mathbf{x};\theta)$ rather than only a function $\hat y=f_\theta(\mathbf{x})$. The standard assumption is
$$y=f_\theta(\mathbf{x})+\varepsilon,\quad\varepsilon\sim\mathcal{N}(0,\sigma^2)\ \Longleftrightarrow\ y\mid\mathbf{x}\sim\mathcal{N}\big(f_\theta(\mathbf{x}),\sigma^2\big).$$

**Intuition.** For the same input the outcome is not always the same; $f_\theta$ is the part that can be predicted (signal) and $\varepsilon$ the part that cannot (noise).

**Purpose and significance.** Once the model outputs a distribution, a point forecast, an interval and scenario samples can all be read from one object.

**Detailed explanation.** The network or regression model only has to output the parameters of a distribution: $\mu=f_\theta(\mathbf{x})$ and optionally $\sigma=g_\theta(\mathbf{x})$.

**Types and classifications.** Constant-variance (homoscedastic) Gaussian, input-dependent variance (heteroscedastic), heavy-tailed (Laplace, Student-$t$), mixtures, and distribution-free quantile models (Section 2.3).

**Formulation.** $p(y\mid\mathbf{x};\theta)=\mathcal{N}(y\mid\mu_\theta(\mathbf{x}),\sigma_\theta^2(\mathbf{x}))$. *Legend:* $\theta$ all parameters. *Meaning:* the model's belief about $y$ given $\mathbf{x}$. *Reasoning:* modelling the whole distribution keeps information a point estimate throws away. *Assumptions:* the chosen family contains the truth. *Use:* any regression that needs uncertainty. *Example:* Section 2.3.

**Short example.** Predicting tomorrow's demand as $\mathcal{N}(120,15^2)$ instead of "120".

**Visual representation.**

```mermaid
flowchart LR
    X["Input x<br/>features"] --> M["Model f(theta)"]
    M --> P["Distribution parameters<br/>mu(x), sigma(x)"]
    P --> D["Predictive density<br/>p(y | x)"]
    D --> A["Point forecast<br/>mean or median"]
    D --> B["Interval<br/>mu +/- 1.96 sigma"]
    D --> C["Samples<br/>scenarios"]
```

*Figure 3. A probabilistic regressor outputs a density; point forecasts, intervals and scenarios are all read off that single object.*

**Practical relevance.** Forecasting, risk management, and any decision with asymmetric costs.

### 2.3 Likelihood-based objectives

**Definition.** For i.i.d. training pairs $(\mathbf{x}_i,y_i)_{i=1}^n$ **maximum likelihood** chooses $\theta$ to maximize $\prod_ip(y_i\mid\mathbf{x}_i;\theta)$, equivalently to minimize the **negative log-likelihood**
$$\mathcal{L}(\theta)=-\sum_{i=1}^n\log p(y_i\mid\mathbf{x}_i;\theta).$$

**Intuition.** Prefer the parameters under which the observed data would have been least surprising. The logarithm turns the product into a sum (numerically stable, easier to differentiate) without changing the maximizer.

**Purpose and significance.** Familiar losses are not arbitrary: each is the NLL of a specific noise model, which tells us what it predicts and when it is appropriate.

**Detailed explanation.** (a) *Gaussian noise gives squared error*, with $\sigma$ fixed. (b) *Laplace noise gives absolute error.* (c) *Mean versus median:* MSE-trained models predict the conditional **mean**, MAE-trained models the conditional **median**, which is far less sensitive to outliers (for $\{1,2,3,4,100\}$ the mean is $22$ but the median is $3$). (d) *Heteroscedastic Gaussian:* the model outputs $\mu_\theta(\mathbf{x})$ and $s_\theta(\mathbf{x})=\log\sigma_\theta(\mathbf{x})$ (predicting the log keeps $\sigma>0$); uncertain points influence the fit less. (e) *Mixture density networks (supplementary):* when $p(y\mid\mathbf{x})$ is multi-modal a single Gaussian is wrong and its mean may lie in a region of near-zero density. (f) *Quantile (pinball) loss (supplementary):* predicts a chosen quantile directly. The derivations are in Section 4.

**Types and classifications.**

| Assumed noise | Loss obtained | Predicts | Robust to outliers? |
|:--|:--|:--|:--|
| Gaussian, constant $\sigma$ | MSE | conditional mean | No |
| Laplace | MAE | conditional median | Yes |
| Gaussian, learned $\sigma(\mathbf{x})$ | Gaussian NLL | mean and spread | No (but down-weights noisy points) |
| Student-$t$ | heavy-tailed NLL | mean | Yes |
| Mixture of Gaussians | MDN NLL | whole multi-modal density | Depends |
| None (direct quantile) | Pinball | a chosen quantile | Yes |

**Formulation.**
$$\mathcal{L}_{\text{Gauss}}=\frac n2\log(2\pi\sigma^2)+\frac1{2\sigma^2}\sum_i\big(y_i-f_\theta(\mathbf{x}_i)\big)^2,\qquad\ell_{\text{het}}=\tfrac12\log(2\pi)+s+\frac{(y-\mu)^2}{2e^{2s}},$$
$$p_{\text{MDN}}(y\mid\mathbf{x})=\sum_{k=1}^K\pi_k(\mathbf{x})\,\mathcal{N}\big(y\mid\mu_k(\mathbf{x}),\sigma_k^2(\mathbf{x})\big),\qquad\rho_\tau(u)=u\,\big(\tau-\mathbb{1}[u<0]\big).$$
*Legend:* $s=\log\sigma$; $\pi_k$ mixing weights with $\sum_k\pi_k=1$ (a softmax output); $u=y-c$ the residual of a constant or predicted quantile $c$; $\tau\in(0,1)$ the quantile level. *Meaning:* the first two are NLLs of Gaussian models, the third is a flexible density, the fourth a loss whose minimizer is a quantile. *Reasoning:* Section 4. *Assumptions:* i.i.d. data and a correct noise family. *Use:* choose by what the decision needs (mean, median, spread, quantile). *Example:* Solved Question 1 and Worked Example 3.

**Short example.** Two models predict $y=(3,5)$ with means $(2.5,6)$. A with $\sigma=(1,1)$ has NLL $2.4629$; B with $\sigma=(0.5,1.5)$ has $2.2724$: B is confident where it was accurate and humble where it erred (Section 5.1).

**Visual representation.**

```mermaid
flowchart TD
    N["Noise model for epsilon"] --> G["Gaussian, constant variance"]
    N --> L["Laplace"]
    N --> H["Gaussian, learned variance"]
    N --> M["Mixture of Gaussians"]
    N --> Q["No density: quantile loss"]
    G --> G1["MSE: conditional mean"]
    L --> L1["MAE: conditional median"]
    H --> H1["Mean and spread"]
    M --> M1["Multi-modal density"]
    Q --> Q1["Chosen quantile"]
```

*Figure 4. Each loss is the negative log-likelihood of a noise assumption (or a direct quantile target).*

**Practical relevance.** Picking MSE versus MAE versus NLL is a modelling decision about outliers, asymmetry and the need for uncertainty.

### 2.4 Prediction uncertainty

**Definition.** **Aleatoric** (data) uncertainty is irreducible randomness in $y$ given $\mathbf{x}$, captured by $\sigma(\mathbf{x})$. **Epistemic** (model) uncertainty is ignorance about $\theta$ because data are limited; it shrinks with more data *(supplementary)*. A **prediction interval** is a range expected to contain a new observation with stated probability.

**Intuition.** Aleatoric: even a perfect model cannot predict a coin toss. Epistemic: a model trained on ten examples is unsure about itself.

**Purpose and significance.** Decisions (stock levels, safety margins) depend on how wrong a forecast could be, not only on its centre.

**Detailed explanation.** A probabilistic forecast is judged on two properties: **calibration** (a nominal $95\%$ interval should contain the truth about $95\%$ of the time, its *coverage*) and **sharpness** (narrower intervals are better *given* calibration). NLL and CRPS are *proper scoring rules* that reward both together.

**Types and classifications.** Aleatoric versus epistemic; known-parameter Gaussian interval; regression prediction interval; empirical, quantile-based and sampling-based intervals.

**Formulation.** With known Gaussian parameters the central $100(1-\alpha)\%$ interval is $\mu\pm z_{1-\alpha/2}\sigma$, with $z_{0.975}=1.96$ and $z_{0.90}=1.2816$ for $80\%$. In a fitted linear regression with estimated residual standard deviation $s$,
$$\hat y_0\pm t_{n-p,\,1-\alpha/2}\;s\sqrt{1+\mathbf{x}_0^\top(X^\top X)^{-1}\mathbf{x}_0}.$$
*Legend:* $n$ training rows, $p$ fitted coefficients (including the intercept), $t_{n-p,1-\alpha/2}$ the Student-$t$ quantile, $\mathbf{x}_0$ the new feature vector. *Meaning:* the "$1$" is the new observation's noise and the quadratic form is uncertainty in the fitted mean. *Assumptions:* full-rank design, independent Gaussian errors. *Use:* small-sample regression intervals. *Example:* Worked Example 1.

**Short example.** A $95\%$ interval with $\mu=5$, $\sigma=2$ is $[1.08,8.92]$; in simulation $95.1\%$ of draws fall inside (Section 5.1).

**Visual representation.**

```mermaid
flowchart LR
    U["Prediction uncertainty"] --> AL["Aleatoric<br/>noise in data<br/>cannot shrink"]
    U --> EP["Epistemic<br/>limited data<br/>shrinks with more data"]
    AL --> I["Interval width from sigma"]
    EP --> E["Ensembles, Bayesian methods"]
    I --> C["Check coverage and sharpness"]
```

*Figure 5. Two sources of uncertainty and how an interval is judged.*

**Practical relevance.** Safety stock, energy-load scenarios, risk limits.

### 2.5 Point prediction versus probabilistic prediction

**Definition.** A **point prediction** is one number $\hat y$; a **probabilistic prediction** is a distribution $p(y\mid\mathbf{x})$.

**Intuition.** "About 120 units" versus "between 95 and 145 units with probability 0.95".

**Purpose and significance.** A point forecast is always a *summary* of the density: the mean (MSE-optimal), the median (MAE-optimal) or any quantile.

**Detailed explanation.** Point forecasts cannot size safety stock; a quantile of a probabilistic forecast can (for example order the 90th percentile).

**Types and classifications.**

| Aspect | Point prediction | Probabilistic prediction |
|:--|:--|:--|
| Output | one number $\hat y$ | a distribution $p(y\mid\mathbf{x})$ |
| Typical loss | MSE, MAE | NLL, CRPS, pinball |
| Answers | "what is the best guess?" | "how likely is each value, how wrong could I be?" |
| Decisions | cannot size safety stock or risk | supports quantile-based decisions |
| Evaluation | error size | error size, calibration, sharpness |

**Formulation.** $\hat y_{\text{mean}}=\mathbb{E}[y\mid\mathbf{x}]$, $\hat y_{\text{median}}=F^{-1}(0.5)$, $\hat y_\tau=F^{-1}(\tau)$. *Legend:* $F$ the predictive cdf. *Meaning:* different summaries of one density. *Reasoning:* each minimizes a different expected loss (Section 4). *Assumptions:* the density is correct. *Use:* pick the summary that matches the decision cost. *Example:* Solved Question 4.

**Short example.** For a right-skewed demand density the mean exceeds the median, so ordering the mean under-stocks half the time.

**Visual representation.** The comparison table above; the key point is that every row of the left column is derivable from the right column but not conversely.

**Practical relevance.** Newsvendor-type problems, service-level agreements.

### 2.6 Connection to time-series forecasting

**Definition.** A time series $y_1,y_2,\dots$ is a sequence of continuous variables. By the chain rule
$$p(y_1,\dots,y_T)=\prod_{t=1}^Tp(y_t\mid y_1,\dots,y_{t-1}).$$

**Intuition.** Predicting the next value is regression where the features are the past.

**Purpose and significance.** It lets all of Section 6.1 (densities, NLL, intervals) carry over to forecasting.

**Detailed explanation.** Each factor is a conditional density of a continuous variable given the past. This is the same autoregressive factorization used for sequence models in Modules 3 and 4, except that the output layer predicts the parameters of a continuous density (for example $\mu_t,\sigma_t$) instead of a softmax over words.

**Types and classifications.** Univariate versus multivariate series; with or without covariates; one series versus many related series.

**Formulation.** $p(y_t\mid y_{<t})=\mathcal{N}(\mu_t,\sigma_t^2)$ with $\mu_t,\sigma_t$ functions of $y_{<t}$. *Legend:* $y_{<t}$ the history. *Meaning:* the one-step predictive density. *Reasoning:* the chain rule is exact; only the conditional is modelled. *Assumptions:* the chosen family and a finite history window. *Use:* Section 6.2. *Example:* AR models (Section 2.12).

**Short example.** A language model's softmax is replaced by a Gaussian head and the loss by Gaussian NLL.

**Visual representation.**

```mermaid
flowchart LR
    H["History y(1..t-1)"] --> F["Model"]
    F --> PT["p(y_t | history)"]
    PT --> S["sample or take mean"]
    S -.->|"append to history"| H
```

*Figure 6. Autoregressive forecasting: each step is a continuous conditional density given the past.*

**Practical relevance.** Neural forecasters (DeepAR-style models) are autoregressive with a density head.

### 2.7 Time-indexed observations and their components

**Definition.** A **time series** is a sequence of observations $y_t$ indexed by time at a fixed **frequency** (hourly, daily, monthly). A decomposition separates **trend** $T_t$, **seasonality** $S_t$, **cycle** $C_t$ and **noise** $\varepsilon_t$.

**Intuition.** A series is a slow drift plus a repeating calendar pattern plus longer swings plus randomness.

**Purpose and significance.** Knowing which components are present decides the baseline, the transformation and the model.

**Detailed explanation.** The order is part of the data: shuffling destroys information, unlike i.i.d. tabular data. Use the additive form when the seasonal swing has constant size and the multiplicative form when it grows with the level (taking $\log$ converts multiplicative to additive).

**Types and classifications.**

| Component | Meaning | Example |
|:--|:--|:--|
| **Trend** $T_t$ | long-run increase or decrease | growing user base |
| **Seasonality** $S_t$ | pattern repeating with a *fixed, known period* $m$ | weekly cycle ($m=7$), yearly ($m=12$ for months) |
| **Cycle** $C_t$ | rises and falls with *variable, longer* length, not tied to the calendar | business cycles |
| **Noise** $\varepsilon_t$ | unpredictable residual | measurement error |

**Formulation.** $\text{Additive: }y_t=T_t+S_t+C_t+\varepsilon_t$; $\text{Multiplicative: }y_t=T_t\cdot S_t\cdot C_t\cdot\varepsilon_t$. *Legend:* as in the table. *Meaning:* two ways to combine components. *Reasoning:* $\log$ turns products into sums. *Assumptions:* stable seasonal period. *Use:* decomposition, choice of transformation. *Example:* a simulated series $y_t=10+0.5t+S_{t\bmod4}+\text{noise}$ is decomposed by a least-squares trend line and phase averages; the recovered slope is $0.484$ and seasonal indices $(2.8,-0.98,-3.97,2.15)$ against the true $(3,-1,-4,2)$ (Section 5.2).

**Short example.** Monthly airline passengers rise and their seasonal peaks grow with the level: multiplicative.

**Visual representation.**

```mermaid
flowchart LR
    Y["Observed series y(t)"] --> T["Trend"]
    Y --> S["Seasonality<br/>fixed period m"]
    Y --> C["Cycle<br/>variable length"]
    Y --> N["Noise"]
    T --> R["Recombine: sum or product"]
    S --> R
    C --> R
    N --> R
```

*Figure 7. A series as a combination of components.*

**Practical relevance.** Decomposition guides baselines (seasonal naive), differencing and feature design.

### 2.8 Lagged variables, forecast origin and horizon

**Definition.** A **lag** $k$ of the series is $y_{t-k}$. The **forecast origin** is the time $t$ up to which information is used; the **horizon** $h$ is how many steps ahead we predict, $\hat y_{t+h}$.

**Intuition.** The recent past is the input; $h$ says how far into the future we look.

**Purpose and significance.** Defining origin and horizon precisely prevents leakage and determines how the multi-step forecast is built.

**Detailed explanation.** *One-step-ahead* has $h=1$; *multi-step* has $h>1$, where error accumulates and uncertainty grows with $h$. Three strategies produce an $H$-step forecast.

**Types and classifications.**

| Strategy | How | Pro | Con |
|:--|:--|:--|:--|
| **Recursive** | one model for $h=1$; feed each forecast back as the next lag | one model, simple | errors compound |
| **Direct** | a separate model $f_h$ for each $h=1..H$ | no feedback of errors | $H$ models, ignores dependence between horizons |
| **Multi-output / seq2seq** | one model outputs the whole vector $(\hat y_{t+1},\dots,\hat y_{t+H})$ | shares structure, natural for neural nets | needs more data |

**Formulation.** Recursive: $\hat y_{t+h}=f(\hat y_{t+h-1},\dots,\hat y_{t+h-p})$ with observed values used once available; direct: $\hat y_{t+h}=f_h(y_t,\dots,y_{t-p+1})$. *Legend:* $p$ window length. *Meaning:* where the inputs of step $h$ come from. *Reasoning:* the recursive second forecast contains the first forecast's error. *Assumptions:* a fixed window. *Use:* choose by data volume and horizon. *Example:* Worked Example 1 (one-step versus recursive).

**Short example.** To forecast two days ahead recursively the model predicts day $t+1$ and uses that prediction as the lag for day $t+2$.

**Visual representation.**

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

*Figure 8. In the recursive strategy the second forecast uses the first forecast as an input, so its error contains the first error. The direct strategy sends the same observed history to separate models.*

**Practical relevance.** Demand and load forecasting pipelines choose between these strategies for every horizon.

### 2.9 Autocorrelation, temporal dependence and stationarity

**Definition.** **Temporal dependence** means $y_t$ is statistically related to $y_{t-k}$. The **sample autocorrelation function** (ACF) at lag $k$ is
$$r_k=\frac{\sum_{t=k+1}^n(y_t-\bar y)(y_{t-k}-\bar y)}{\sum_{t=1}^n(y_t-\bar y)^2}.$$
A series is (weakly) **stationary** if its mean, variance and autocovariances do not depend on $t$.

**Intuition.** The ACF asks "how similar is the series to itself shifted by $k$ steps?". A stationary series looks statistically the same in every window.

**Purpose and significance.** Dependence is what makes forecasting possible and what invalidates i.i.d. assumptions; stationarity is assumed by most classical methods.

**Detailed explanation.** $r_0=1$ and $r_k\in[-1,1]$. For white noise $r_k\approx0$ and about $95\%$ of the $r_k$ lie within $\pm1.96/\sqrt n$, the standard significance band. A slowly decaying ACF is the signature of a trend. Trend and changing seasonality violate stationarity, so we transform: **differencing** $\nabla y_t=y_t-y_{t-1}$ removes a linear trend, seasonal differencing $y_t-y_{t-m}$ removes seasonality, and $\log$ stabilizes growing variance. *(Supplementary)* The partial autocorrelation function (PACF) removes the effect of intermediate lags and helps choose the number of AR lags.

**Types and classifications.** ACF versus PACF; strict versus weak stationarity; trend-stationary versus difference-stationary.

**Formulation.** *Legend:* $\bar y$ sample mean, $n$ length. *Meaning:* the correlation between the series and itself shifted by $k$. *Reasoning:* sum of products of deviations normalized by the total variation. *Assumptions:* roughly stationary series. *Use:* diagnosing structure, choosing lags. *Example:* Worked Example 2.

**Short example.** For $y=(12,14,13,15,17,16,18,20,19,21)$: $r_1=0.591$, $r_2=0.448$, $r_3=0.148$ against a band of $0.620$; the slow decay indicates an upward trend. The first difference $(2,-1,2,2,-1,2,2,-1,2)$ has $r_1=-0.556$ (Section 5.2).

**Visual representation.**

```mermaid
flowchart TD
    S["Series"] --> A{"ACF decays slowly or<br/>mean changes with time?"}
    A -->|"yes: non-stationary"| D["Difference, detrend or log transform"]
    A -->|"no: roughly stationary"| M["Fit AR or lag-feature model"]
    D --> A2["Recheck ACF"]
    A2 --> M
```

*Figure 9. Using the ACF to decide whether to transform before modelling.*

**Practical relevance.** Choosing differencing orders, lag windows and seasonal periods.

### 2.10 Train, validation and test splitting without temporal leakage

**Definition.** **Data leakage** is any use of information at training time that would not be available at forecast time.

**Intuition.** If the exam questions were visible while studying, the score would say nothing about learning.

**Purpose and significance.** Leaked validation scores are over-optimistic and lead to deploying models that fail.

**Detailed explanation.** Random shuffling or ordinary $k$-fold cross-validation leaks because a training row may sit *after* a validation row, and neighbouring rows are highly correlated. The correct protocol: (1) split chronologically, train $<$ validation $<$ test, never shuffle; (2) fit *every* preprocessing step (scaler, imputer, encoders, feature selection) on training data only; (3) build features using only data at or before the origin (a rolling mean must exclude the current target); (4) optionally leave a **gap** between train and validation equal to the horizon (and any feature window) so that no target overlaps; (5) after model selection retrain on train plus validation, then touch the test set once. Typical leaks: centred moving averages, standardizing with whole-series statistics, using a future covariate that is unknown at forecast time, and tuning on the test set.

**Types and classifications.** Target leakage, preprocessing leakage, feature-window leakage, test-set tuning.

**Formulation.** Scaler: $\tilde y_t=(y_t-\mu_{\text{train}})/\sigma_{\text{train}}$. *Legend:* statistics from the training part only. *Meaning:* the transformation could have been computed at forecast time. *Reasoning:* whole-series statistics contain the future. *Assumptions:* none beyond chronology. *Use:* every pipeline. *Example:* in the series above the whole-series mean is $16.5$, but the training mean (first eight points) is $15.625$ (Section 5.2).

**Short example.** A rolling mean of window 3 at time $t$ must use $y_{t-3},y_{t-2},y_{t-1}$, not $y_t$.

**Visual representation.**

```mermaid
flowchart LR
    A["Train (earliest)"] --> G["Gap = horizon"] --> B["Validation"] --> C["Test (latest)"]
    A -.->|"fit scaler, imputer, features here only"| P["Preprocessing"]
    P --> B
    P --> C
```

*Figure 10. Chronological split with a gap; preprocessing is fitted on the training block only.*

**Practical relevance.** The usual explanation when a model scores well offline and poorly in production.

### 2.11 Baseline forecasting methods

**Definition.** A **baseline** is a simple forecaster that any model must beat to be useful.

**Intuition.** If "tomorrow equals today" is as accurate as a neural network, the network adds nothing.

**Purpose and significance.** Baselines calibrate expectations and define scale-free metrics such as MASE.

**Detailed explanation.** **Simple exponential smoothing (SES)** keeps a running level updated by $\ell_t=\alpha y_t+(1-\alpha)\ell_{t-1}$. Unrolling shows why it is called exponential: the weights $\alpha(1-\alpha)^j$ decay geometrically and sum to $1$. Large $\alpha$ reacts quickly (approaching naive as $\alpha\to1$); small $\alpha$ averages over a long history.

**Types and classifications.**

| Baseline | Forecast $\hat y_{t+h}$ | Good for |
|:--|:--|:--|
| **Mean** | $\bar y$ of history | stationary, no trend |
| **Naive** | $y_t$ | random-walk-like data |
| **Seasonal naive** | $y_{t+h-m\lceil h/m\rceil}$ (same season last cycle) | strong seasonality |
| **Drift** | $y_t+h\,\frac{y_t-y_1}{t-1}$ | steady trend |
| **Moving average** $(w)$ | mean of last $w$ values | smooth noisy level |
| **Simple exponential smoothing** | level $\ell_t$ | level with no trend or season |

**Formulation.** $\ell_t=\alpha y_t+(1-\alpha)\ell_{t-1}$, $0<\alpha\le1$, $\hat y_{t+h}=\ell_t$. *Legend:* $\alpha$ smoothing parameter, $\ell_t$ the level. *Meaning:* a weighted average of all past observations. *Reasoning:* Section 4.6. *Assumptions:* no trend or seasonality. *Use:* smoothing a noisy level. *Example:* with $\alpha=0.5$ the weights are $0.5,0.25,0.125,\dots$ (Section 5.2).

**Short example.** On $z=(10,12,11,13,15,14,16)$ the naive method beats a 3-point moving average because the series trends (Solved Question 2).

**Visual representation.**

```mermaid
flowchart TD
    S["Series features"] --> Q1{"Strong seasonality?"}
    Q1 -->|"yes"| SN["Seasonal naive"]
    Q1 -->|"no"| Q2{"Steady trend?"}
    Q2 -->|"yes"| DR["Drift or naive on differences"]
    Q2 -->|"no"| Q3{"Noisy level?"}
    Q3 -->|"yes"| MA["Moving average or SES"]
    Q3 -->|"no"| NV["Naive"]
```

*Figure 11. Which baseline to try first.*

**Practical relevance.** Forecasting competitions and production systems always report a seasonal-naive benchmark.

### 2.12 Classical forecasting overview *(supplementary context)*

**Definition.** The **autoregressive model AR($p$)** is $y_t=c+\phi_1y_{t-1}+\cdots+\phi_py_{t-p}+\varepsilon_t$ with white noise $\varepsilon_t\sim\mathcal{N}(0,\sigma^2)$. **ARIMA($p,d,q$)** adds $d$ rounds of differencing and $q$ lagged noise terms.

**Intuition.** Predict the next value as a weighted sum of recent values, plus noise.

**Purpose and significance.** AR is the bridge between classical forecasting and supervised learning: it is linear regression on own lags.

**Detailed explanation.** *Moving-average smoothing* averages recent **observations**; do not confuse it with the $\mathrm{MA}(q)$ **process**, which regresses on past **noise** terms. Because the noise is Gaussian, least squares is also the maximum-likelihood estimate (Section 2.3). For AR(1), $y_t=c+\phi y_{t-1}+\varepsilon_t$ is stationary iff $|\phi|<1$ with mean $c/(1-\phi)$ and ACF $\rho_k=\phi^k$. At $\phi=1$ it becomes a **random walk**, for which the best forecast is the naive forecast and the $h$-step standard deviation grows as $\sigma\sqrt h$.

**Types and classifications.** AR, MA, ARMA, ARIMA, seasonal ARIMA, exponential-smoothing (ETS) families.

**Formulation.** Least squares: $\hat\beta=(X^\top X)^{-1}X^\top\mathbf{y}$ with a design matrix of ones and lags. *Legend:* $X$ rows $(1,y_{t-1},\dots,y_{t-p})$. *Meaning:* the coefficient vector minimizing squared one-step error. *Reasoning:* normal equations (Section 4.7). *Assumptions:* stationarity, white-noise errors. *Use:* one-step forecasting. *Example:* Worked Example 1.

**Short example.** AR(1) with $\phi=0.8$: simulated ACF at lags $1,2,3$ is $0.81,0.66,0.54$ against the theory $0.8,0.64,0.51$ (Section 5.2).

**Visual representation.**

```mermaid
flowchart LR
    RW["Random walk<br/>phi = 1<br/>non-stationary"] -->|"difference once"| WN["White noise"]
    AR["AR(1), abs phi less than 1<br/>stationary"] -->|"ACF = phi^k decays"| OK["Mean reverting"]
    AR --> LR["Equals linear regression on lag"]
```

*Figure 12. AR(1) is stationary for $|\phi|<1$; at $\phi=1$ it is a random walk that differencing turns into white noise.*

**Practical relevance.** Strong, cheap benchmarks and building blocks of hybrid models.

### 2.13 Machine-learning approaches with lag features

**Definition.** **Turn forecasting into ordinary supervised learning** with a sliding window: for window length $p$ and a one-step target,
$$\mathbf{x}_t=(y_{t-1},y_{t-2},\dots,y_{t-p},\ \text{extra features}),\qquad\text{target}=y_t.$$

**Intuition.** Each time step becomes a row of a table whose columns are the recent past.

**Purpose and significance.** It lets any regressor (linear models, random forests, gradient-boosted trees, MLPs) forecast, with covariates.

**Detailed explanation.** Extra features that help: rolling statistics over *past* windows, calendar variables (hour, weekday, month, holiday), Fourier terms for seasonality, and known future covariates (planned promotions). Practical cautions: **trees cannot extrapolate**: a tree predicts an average of training targets, so on a trending series it saturates at the highest value seen (model the *difference* or the ratio to the last value, or detrend first); the window $p$ should cover at least one seasonal period; one model can be trained across *many related series* (a global model), which helps when each series is short.

**Types and classifications.** Linear (equals AR with covariates), tree ensembles, neural regressors; local (one series) versus global (many series) models.

**Formulation.** Algorithm:

```text
MAKE-SUPERVISED(y[1..n], p)
  rows <- empty list
  for t = p+1 to n:
      x_t <- [ y[t-1], y[t-2], ..., y[t-p] ]    # only the past
      add (x_t, y[t]) to rows
  return rows            # n - p supervised examples
```

*Legend:* $n$ series length. *Meaning:* $n-p$ training rows. *Reasoning:* the first $p$ points lack a full window. *Assumptions:* chronological order is preserved when splitting. *Use:* any ML forecaster. *Example:* Worked Example 1.

**Short example.** A random forest on lags of a trending series is accurate on shuffled rows but saturates when extrapolating (Section 5.2).

**Visual representation.**

```mermaid
flowchart LR
    S["Series y(1..n)"] --> W["Sliding window<br/>p lags + calendar features"]
    W --> T["Supervised table<br/>n minus p rows"]
    T --> M["Any regressor<br/>linear, forest, boosting, MLP"]
    M --> F["One-step forecast"]
```

*Figure 13. The sliding-window reduction.*

**Practical relevance.** Gradient-boosted lag models dominate many retail and energy forecasting benchmarks.

### 2.14 Neural sequence approaches

**Definition.** Neural forecasters use the sequence architectures of Modules 3 and 4 (RNN, LSTM, GRU, seq2seq, attention, Transformer) with a probabilistic output head.

**Intuition.** A recurrent state or attention mechanism learns which parts of the past matter, including the same phase of earlier cycles.

**Purpose and significance.** They scale to many series, long histories and rich covariates.

**Detailed explanation.** Two training issues carry over from sequence models: **teacher forcing** (feeding true past values while training) versus feeding the model's own forecasts at test time creates **exposure bias**, and recursive decoding accumulates error exactly as in Section 2.8. On a single short series, simple baselines and linear models are often equal or better.

**Types and classifications.**

| Model | Idea for forecasting | Relation to earlier modules |
|:--|:--|:--|
| **RNN / LSTM / GRU** | hidden state carries the history; gates retain long-range seasonality | Module 3; trained with BPTT |
| **Seq2seq** | encoder reads history, decoder generates horizon $H$ | Module 3 encoder-decoder |
| **Attention / Transformer** | attend to the *same phase of earlier cycles*, ignoring distance | Module 4 |
| **Probabilistic head** | decoder outputs $(\mu,\sigma)$ per step, trained with Gaussian NLL | Section 2.3 |

**Formulation.** Per-step head $(\mu_{t+h},\sigma_{t+h})$ trained with $\sum_h\ell_{\text{het}}$. *Legend:* as in Section 2.3. *Meaning:* a predictive distribution for each future step. *Reasoning:* the NLL is a proper scoring rule. *Assumptions:* enough data. *Use:* probabilistic multi-step forecasts. *Example:* Figure 14.

**Short example.** An LSTM reads 28 days of demand plus calendar features and outputs mean and standard deviation for each of the next 7 days.

**Visual representation.**

```mermaid
flowchart LR
    H["History<br/>y(t-p+1) ... y(t)<br/>+ covariates"] --> E["Encoder<br/>RNN / LSTM /<br/>Transformer"]
    E --> C["Context<br/>vector or<br/>attention"]
    C --> D["Decoder<br/>autoregressive or<br/>parallel"]
    D --> O["Output head<br/>mu(t+h), sigma(t+h)<br/>h = 1 .. H"]
```

*Figure 14. Encoder-decoder forecaster. The encoder summarizes the history; the decoder emits parameters of a predictive distribution for each future step.*

**Practical relevance.** Large-scale forecasting at retailers and utilities.

### 2.15 Forecast evaluation metrics

**Definition.** With $e_t=y_t-\hat y_t$ on $n$ test points the standard metrics are MAE, MSE, RMSE, MAPE, sMAPE and MASE.

**Intuition.** Each metric summarizes the error cloud differently: average size, penalizing large errors, relative size, or relative to a naive benchmark.

**Purpose and significance.** The metric should match the business cost and the loss that was trained.

**Detailed explanation.** Rules of thumb: use MAE or RMSE for one series, MASE across series, avoid MAPE when values may be $0$ or near $0$, and choose RMSE if large errors are disproportionately costly. MAPE's $1/|y_t|$ weighting lets small actuals dominate, so minimizing MAPE can yield a biased point forecast.

**Types and classifications.**

| Metric | Formula | Unit | Limitations |
|:--|:--|:--|:--|
| **MAE** | $\frac1n\sum_t\lvert e_t\rvert$ | same as $y$ | scale-dependent; cannot compare series; optimal = median |
| **MSE** | $\frac1n\sum_te_t^2$ | $y^2$ | very sensitive to outliers; units awkward |
| **RMSE** | $\sqrt{\mathrm{MSE}}$ | same as $y$ | still outlier-sensitive, scale-dependent |
| **MAPE** | $\frac{100}{n}\sum_t\frac{\lvert e_t\rvert}{\lvert y_t\rvert}\ \%$ | % | undefined if $y_t=0$; tiny actuals dominate |
| **sMAPE** | $\frac{100}{n}\sum_t\frac{2\lvert e_t\rvert}{\lvert y_t\rvert+\lvert\hat y_t\rvert}$ | % | still unstable near zero; asymmetric in practice |
| **MASE** | $\mathrm{MAE}\big/\frac{1}{N-m}\sum_{t>m}\lvert y_t-y_{t-m}\rvert$ | none | scale-free; $<1$ means better than (seasonal) naive on training data |

**Formulation.** The formulas are in the table. *Legend:* $N$ training length, $m$ seasonal period ($m=1$ for non-seasonal). *Meaning:* MASE divides by the in-sample naive MAE. *Reasoning:* a unit-free comparison across series. *Assumptions:* the training naive error is non-zero. *Use:* cross-series comparison. *Example:* seasonal MASE $=2.5/4=0.625$ (Solved Question 3).

**Short example.** Actuals $(1,100)$: forecasts $(2,100)$ have MAPE $50\%$ and MAE $0.5$; forecasts $(1,110)$ have MAPE $5\%$ and MAE $5$ (Solved Question 6).

**Visual representation.**

```mermaid
flowchart TD
    Q["Choose a metric"] --> Z{"Actuals can be zero<br/>or tiny?"}
    Z -->|"yes"| A["MAE, RMSE or MASE"]
    Z -->|"no"| B{"Comparing different series?"}
    B -->|"yes"| M["MASE or MAPE"]
    B -->|"no"| C{"Large errors very costly?"}
    C -->|"yes"| R["RMSE"]
    C -->|"no"| MA["MAE"]
```

*Figure 15. Metric selection.*

**Practical relevance.** Forecast competitions report MASE or sMAPE; operations teams use MAE or weighted MAPE.

### 2.16 Rolling-origin (time-series) cross-validation

**Definition.** **Rolling-origin evaluation** repeatedly moves the forecast origin forward, fitting on the past and forecasting the next block.

**Intuition.** Replay history: at each date pretend you are there, forecast, then reveal the truth.

**Purpose and significance.** Ordinary $k$-fold CV is invalid for time series; rolling origin respects time and reveals how performance changes over time.

**Detailed explanation.** Each validation block lies *after* its training data, training sets overlap and grow (expanding window) or slide (constant size), and the error is averaged over many origins. Cost is one model fit per fold.

**Types and classifications.** Expanding window, sliding window, with or without a gap, multi-step blocks.

**Formulation.** Algorithm:

```text
ROLLING-ORIGIN-CV(y, n0, H, model)
  for origin = n0 to n - H, step s:
      fit model on y[1..origin]          # only the past
      forecast y[origin+1 .. origin+H]
      record the errors
  return average of the recorded errors  # mean over folds
```

*Legend:* $n_0$ first origin, $H$ block length, $s$ step. *Meaning:* mean error over origins. *Reasoning:* no fold uses the future. *Assumptions:* the process is stable enough that old folds say something about new ones. *Use:* model selection. *Example:* Solved Question 2.

**Short example.** Folds with origins $4,5,6$ on a 7-point series, predicting $y_5,y_6,y_7$.

**Visual representation.**

```mermaid
flowchart TD
    F1["Fold 1: train 1..4, validate 5"] --> F2["Fold 2: train 1..5, validate 6"]
    F2 --> F3["Fold 3: train 1..6, validate 7"]
    F3 --> AVG["Average the errors"]
```

*Figure 16. Expanding-window rolling origin. A sliding-window variant drops the oldest point each fold so the training size stays constant.*

**Practical relevance.** The standard way to compare forecasting models honestly.

### 2.17 Forecast intervals and uncertainty *(supplementary)*

**Definition.** A forecast interval quantifies the range of plausible future values at horizon $h$.

**Intuition.** The further ahead, the less certain; the interval is a funnel.

**Purpose and significance.** Supports planning under uncertainty.

**Detailed explanation.** *Residual-based:* with one-step residual standard deviation $s$ a $95\%$ interval is $\hat y_{t+1}\pm1.96\,s$; this ignores parameter uncertainty, so it is slightly too narrow for small samples. *Widening with horizon:* for a random walk the $h$-step interval is $\hat y\pm1.96\,s\sqrt h$; for AR models it widens to the stationary spread. *Quantile regression* produces end points directly ($\tau=0.05,0.95$), *probabilistic networks* output $\sigma_{t+h}$ trained by NLL and sampling gives scenario paths. Always check **coverage** on held-out data.

**Types and classifications.** Residual-based, analytic, quantile-based, simulation-based.

**Formulation.** $\hat y_{t+h}\pm z_{1-\alpha/2}\,s\sqrt h$ (random walk). *Legend:* $s$ one-step residual standard deviation. *Meaning:* variance adds over $h$ independent steps. *Reasoning:* Section 4.8. *Assumptions:* independent Gaussian steps. *Use:* quick intervals. *Example:* Solved Question 5.

**Short example.** A random walk with $\sigma=1$ simulated over $4000$ paths has standard deviation $0.99,1.98,4.03$ at $h=1,4,16$ (Section 5.2).

**Visual representation.**

```mermaid
flowchart LR
    O["Origin t"] --> H1["h=1: narrow"]
    H1 --> H4["h=4: wider, factor 2"]
    H4 --> H16["h=16: wider, factor 4"]
    H16 --> N["Random walk: width grows like sqrt(h)"]
```

*Figure 17. Uncertainty grows with the horizon.*

**Practical relevance.** Capacity planning and risk reporting.

### 2.18 Common issues in forecasting

**Definition.** Recurring failure modes: non-stationarity, concept drift, leakage, sparse history and changing seasonality.

**Intuition.** The world changes, the data are scarce, and the evaluation can lie.

**Purpose and significance.** Recognizing the symptom points directly to the remedy.

**Detailed explanation.** See the table; each issue has a characteristic symptom.

**Types and classifications.**

| Issue | Meaning | Symptom | Remedy |
|:--|:--|:--|:--|
| **Non-stationarity** | mean, variance or seasonality change with time | slowly decaying ACF; trees plateau | differencing, log transform, detrending, predict changes |
| **Concept drift** | the relation between inputs and target changes | error increases over time after deployment | monitor error, retrain on recent data, sliding windows, down-weight old data |
| **Leakage** | future information in features or preprocessing | great validation score, poor live score | chronological splits, fit transforms on train only, shift rolling features |
| **Sparse history** | short series or many missing values | unstable estimates | global models across series, simple baselines, pooling, imputation using only the past |
| **Changing seasonality** | period or amplitude shifts | seasonal naive degrades | adaptive or multiple seasonality, recent-weighted fitting, calendar and event covariates |

**Formulation.** Drift monitor: track a rolling error $\overline{|e|}_{t-w+1..t}$ and alarm when it exceeds a multiple of its validation value. *Legend:* $w$ window. *Meaning:* a change detector. *Reasoning:* a stable model has stable error. *Assumptions:* labels arrive with delay. *Use:* deployed forecasters. *Example:* the retailer scenario in the practice set.

**Short example.** A price change last quarter makes last year's demand relationship obsolete (concept drift).

**Visual representation.** The table above; read each row from symptom to remedy.

**Practical relevance.** Most production forecasting effort goes into detecting and handling these issues.

---

## 3. Detailed Theory and Working Mechanisms

**From regression to forecasting, step by step.** (1) Choose a noise model: it fixes the loss and what the model predicts. (2) Build features from the past (lags, calendar, covariates) using only information available at the origin. (3) Fit on a chronological training block. (4) Forecast, either one step or recursively, and attach an uncertainty estimate. (5) Evaluate by rolling origin against baselines.

**Why squared error is not a law.** MSE is maximum likelihood under constant-variance Gaussian noise; if the noise is heavy-tailed, outliers dominate the squared-error fit, and MAE, Huber or Student-$t$ losses are better. If the variance changes with $\mathbf{x}$, a learned-variance loss both fits and weights the data correctly.

**Why autocorrelation breaks i.i.d. methods.** Neighbouring observations carry overlapping information, so the effective sample size is smaller than $n$, standard errors from i.i.d. formulas are too small, and shuffled validation leaks.

**Boundary conditions and special cases.** Horizon $h=0$ is a fit, not a forecast; $\alpha=1$ in SES is the naive forecast; $\alpha\to0$ is the long-run mean; $\phi=1$ is a random walk; with $p$ close to $n$ the lag regression is under-determined; an exactly collinear lag matrix (for example a perfectly linear series) makes $X^\top X$ singular.

**Assumptions and when they fail.** Gaussian NLL assumes symmetric light-tailed noise; AR assumes stationarity; the Student-$t$ interval assumes independent Gaussian errors; rolling-origin evaluation assumes the future resembles the recent past, which concept drift violates.

**Advantages and limitations.**

| Approach | Advantages | Limitations |
|:--|:--|:--|
| Probabilistic regression | Uncertainty, principled losses | Needs a correct noise family |
| Baselines and SES | Cheap, hard to beat | Cannot use covariates or complex patterns |
| AR / ARIMA | Interpretable, small data | Linear, stationarity needed |
| Lag-feature ML | Flexible, covariates | Trees cannot extrapolate, leakage risk |
| Neural sequence models | Many series, long histories | Data hungry, exposure bias |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Gaussian noise gives squared error (derived result)

**Statement.** Under $y_i\mid\mathbf{x}_i\sim\mathcal{N}(f_\theta(\mathbf{x}_i),\sigma^2)$ with $\sigma$ fixed, maximum likelihood is least squares.

**Derivation.** (1) Substitute the density into $\mathcal{L}=-\sum_i\log p(y_i\mid\mathbf{x}_i)$. (2) $\log\mathcal{N}=-\frac12\log(2\pi\sigma^2)-\frac{(y-f)^2}{2\sigma^2}$. (3) Summing with a minus sign,
$$\mathcal{L}=\frac n2\log(2\pi\sigma^2)+\frac1{2\sigma^2}\sum_i\big(y_i-f_\theta(\mathbf{x}_i)\big)^2.$$
(4) With $\sigma$ fixed the first term is constant and $1/(2\sigma^2)$ is a positive scale, so minimizing over $\theta$ is **exactly minimizing the sum of squared errors**.

**Interpretation.** MSE *is* maximum likelihood under constant-variance Gaussian noise, not an arbitrary choice.

### 4.2 The maximum-likelihood noise variance

**Derivation.** Let $S=\sum_i(y_i-f_\theta(\mathbf{x}_i))^2$. With respect to $\sigma^2$: $\dfrac{\partial\mathcal{L}}{\partial\sigma^2}=\dfrac{n}{2\sigma^2}-\dfrac{S}{2\sigma^4}=0\Rightarrow\hat\sigma^2=\dfrac Sn$.

**Interpretation.** The ML noise variance is the mean squared residual (the unbiased version divides by $n$ minus the number of fitted parameters). *Worked application:* two residuals $0.5$ and $-1$ give $\hat\sigma^2=0.625$, $\hat\sigma=0.791$ (Solved Question 1); a numerical optimizer reproduces $\hat\sigma^2$ on simulated regression data (Section 5.1).

### 4.3 Laplace noise gives absolute error

**Derivation.** With $p(y\mid\mathbf{x})=\frac1{2b}\exp\big(-|y-f_\theta(\mathbf{x})|/b\big)$, $-\log p=\log(2b)+|y-f|/b$, so $\mathcal{L}=n\log(2b)+\frac1b\sum_i|y_i-f_\theta(\mathbf{x}_i)|$. For fixed $b$ minimizing over $\theta$ is minimizing the **mean absolute error**.

### 4.4 Mean versus median (theorem)

**Statement.** The best constant for squared loss is the mean; for absolute loss it is the median.

**Derivation.** Squared: $\frac{d}{dc}\sum_i(y_i-c)^2=-2\sum_i(y_i-c)=0\Rightarrow c=\bar y$. Absolute: $\frac{d}{dc}\sum_i|y_i-c|=\sum_i\operatorname{sign}(c-y_i)=0$ when as many points lie below $c$ as above, i.e. $c$ is the **median**. (At the kinks the derivative is not defined; the minimizer is any point of balance.)

**Interpretation.** MSE-trained models predict the conditional **mean** and MAE-trained models the conditional **median**, far less sensitive to outliers. *Worked application:* for $\{1,2,3,4,100\}$ a grid search finds $22.0$ (mean) for squared loss and $3.0$ (median) for absolute loss (Section 5.1).

### 4.5 Heteroscedastic Gaussian loss and its gradients

**Derivation.** With $\mu_\theta(\mathbf{x})$ and $s=\log\sigma$, $\sigma^2=e^{2s}$ and $\ell=\tfrac12\log(2\pi)+s+\dfrac{(y-\mu)^2}{2e^{2s}}$. (1) $\dfrac{\partial\ell}{\partial\mu}=-\dfrac{(y-\mu)}{e^{2s}}=\dfrac{\mu-y}{\sigma^2}$. (2) $\dfrac{\partial\ell}{\partial s}=1+\dfrac{(y-\mu)^2}{2}\cdot(-2)e^{-2s}=1-\dfrac{(y-\mu)^2}{\sigma^2}$.

**Interpretation.** The mean gradient is the usual residual **down-weighted by the predicted variance** (uncertain points influence the fit less). $\partial\ell/\partial s=0$ exactly when $\sigma^2=(y-\mu)^2$: the model learns to predict how large its own error is. Predicting a huge $\sigma$ is not a free lunch because the term $s$ penalizes it. *Worked application:* Worked Example 3.

### 4.6 SES unrolled

**Derivation.** (1) $\ell_t=\alpha y_t+(1-\alpha)\ell_{t-1}$. (2) Substitute $\ell_{t-1}=\alpha y_{t-1}+(1-\alpha)\ell_{t-2}$: $\ell_t=\alpha y_t+\alpha(1-\alpha)y_{t-1}+(1-\alpha)^2\ell_{t-2}$. (3) Repeating,
$$\ell_t=\alpha y_t+\alpha(1-\alpha)y_{t-1}+\alpha(1-\alpha)^2y_{t-2}+\cdots+(1-\alpha)^t\ell_0.$$
(4) The weights $\alpha(1-\alpha)^j$ plus the final $(1-\alpha)^t$ form a geometric series summing to $1$.

**Interpretation.** A weighted average whose weights decay geometrically. *Worked application:* for $\alpha=0.5$ the first six weights are $0.5,0.25,0.125,0.0625,0.0312,0.0156$ and the remainder sits on $\ell_0$ (Section 5.2).

### 4.7 Least squares for AR models and the AR(1) autocorrelation

**Normal equations.** Minimizing $\|\mathbf{y}-X\beta\|^2$: the gradient $-2X^\top(\mathbf{y}-X\beta)=0$ gives $X^\top X\beta=X^\top\mathbf{y}$, so $\hat\beta=(X^\top X)^{-1}X^\top\mathbf{y}$ when $X$ has full column rank. Because the noise is Gaussian, this is also the ML estimate (Section 4.1).

**AR(1) autocorrelation.** For stationary $y_t=\phi y_{t-1}+\varepsilon_t$ (zero mean) multiply by $y_{t-k}$ and take expectations: $\gamma_k=\phi\gamma_{k-1}$ for $k\ge1$ because $\varepsilon_t$ is independent of the past. Hence $\gamma_k=\phi^k\gamma_0$ and $\rho_k=\phi^k$. Stationarity requires $|\phi|<1$ so that the variance $\gamma_0=\sigma^2/(1-\phi^2)$ is finite and positive.

**Worked application.** The AR(2) fit of Worked Example 1.

### 4.8 Random-walk forecast variance

**Derivation.** For $y_t=y_{t-1}+\varepsilon_t$ with independent $\varepsilon_t$ of variance $\sigma^2$, $y_{t+h}=y_t+\sum_{j=1}^h\varepsilon_{t+j}$. The best forecast is $\hat y_{t+h}=y_t$ and the error is the sum of $h$ independent terms, with variance $h\sigma^2$ and standard deviation $\sigma\sqrt h$.

**Interpretation.** Interval width grows with the square root of the horizon. *Worked application:* Solved Question 5.

### 4.9 Pinball loss minimizer (supplementary)

**Derivation.** Let $u=y-c$ and $\rho_\tau(u)=u(\tau-\mathbb{1}[u<0])$. The expected loss is $\mathbb{E}\rho_\tau=\tau\int_c^\infty(y-c)p\,dy+(1-\tau)\int_{-\infty}^c(c-y)p\,dy$. Differentiating in $c$ gives $-\tau\big(1-F(c)\big)+(1-\tau)F(c)=0$, i.e. $F(c)=\tau$. The minimizer is the $\tau$-quantile; $\tau=0.5$ recovers MAE up to a factor $1/2$.

**Interpretation.** Training with pinball loss at $\tau=0.05$ and $0.95$ yields the end points of a $90\%$ interval without assuming a distribution. *Worked application:* on $4000$ exponential draws the minimizer of the pinball loss at $\tau=0.9$ is $4.384$, equal to the sample $0.9$-quantile $4.375$ up to optimizer tolerance (Section 5.1).


## 5. Executable Models (Python)

All programs use only numpy, scipy and scikit-learn, with fixed seeds, and the outputs below are the real captured outputs.

### 5.1 Densities, likelihood losses, mean versus median, heteroscedastic gradients, mixtures and quantiles

**Pseudocode.**

```text
density peak 1/(sd sqrt(2 pi)); integrate pdf over intervals
Gaussian NLL for two (mu, sigma) models; ML sigma = rms residual
fit a line by least squares; minimise NLL over log sigma numerically
grid search c: squared loss -> mean, absolute loss -> median
heteroscedastic loss: analytic gradients versus finite differences
mixture NLL with log-sum-exp versus a single Gaussian
pinball loss minimiser versus the sample tau-quantile
coverage of a 1.96 sigma interval on simulated data
```

```python
import numpy as np
from scipy import integrate, stats
from scipy.optimize import minimize, minimize_scalar
from scipy.special import logsumexp

# 1. Densities are not probabilities
sd = 0.1
peak = 1 / (sd * np.sqrt(2 * np.pi))
pdf = lambda y: stats.norm.pdf(y, 0, sd)
p_int, _ = integrate.quad(pdf, -0.1, 0.1)
tot, _ = integrate.quad(pdf, -np.inf, np.inf)
print("peak density", round(peak, 3), "total mass", round(tot, 3))
print("P(-sd<=Y<=sd)", round(p_int, 4), "P(|Y|<1.96 sd)",
      round(stats.norm.cdf(1.96) - stats.norm.cdf(-1.96), 4))

# 2. Gaussian NLL for two models (Solved Question 1)
y = np.array([3.0, 5.0]); mu = np.array([2.5, 6.0])
def nll(y, mu, s):
    return (0.5 * np.log(2 * np.pi) + np.log(s)
            + (y - mu) ** 2 / (2 * s ** 2))
for name, s in (("A", [1, 1]), ("B", [0.5, 1.5])):
    l = nll(y, mu, np.array(s))
    print("model", name, l.round(4), "total", round(l.sum(), 4))
r = y - mu
print("ML sigma", round(np.sqrt((r ** 2).mean()), 4))

# 3. ML variance equals the mean squared residual
rng = np.random.default_rng(1)
x = np.linspace(0, 1, 50)
yy = 2 * x + 1 + rng.normal(0, 0.3, 50)
A = np.c_[np.ones(50), x]
beta = np.linalg.lstsq(A, yy, rcond=None)[0]
res = yy - A @ beta
f = lambda ls: nll(yy, A @ beta, np.exp(ls)).sum()
opt = minimize_scalar(f, bounds=(-3, 2), method="bounded")
print("beta", beta.round(3))
print("mean sq resid", round((res ** 2).mean(), 4))
print("numerical sigma^2", round(float(np.exp(2 * opt.x)), 4))

# 4. Mean versus median under squared and absolute loss
d = np.array([1, 2, 3, 4, 100.0])
cs = np.linspace(0, 100, 100001)
sq = ((d[:, None] - cs) ** 2).sum(0)
ab = np.abs(d[:, None] - cs).sum(0)
print("argmin squared", cs[sq.argmin()], "mean", d.mean())
print("argmin absolute", cs[ab.argmin()], "median", np.median(d))

# 5. Heteroscedastic Gaussian loss: gradients versus finite diffs
yv, m0, s0 = 2.0, 1.0, np.log(0.5)
def ell(m, s):
    var = np.exp(2 * s)
    return 0.5 * np.log(2 * np.pi) + s + (yv - m) ** 2 / (2 * var)
sig2 = np.exp(2 * s0)
g_mu, g_s = (m0 - yv) / sig2, 1 - (yv - m0) ** 2 / sig2
h = 1e-6
fd_mu = (ell(m0 + h, s0) - ell(m0 - h, s0)) / (2 * h)
fd_s = (ell(m0, s0 + h) - ell(m0, s0 - h)) / (2 * h)
print("loss", round(ell(m0, s0), 4))
print("grad mu", round(g_mu, 4), round(fd_mu, 4))
print("grad s ", round(g_s, 4), round(fd_s, 4))

# 6. Mixture density: log-sum-exp NLL of a bimodal target
pi = np.array([0.5, 0.5]); mus = np.array([-2.0, 2.0])
sg = np.array([0.5, 0.5])
def mdn_nll(yv):
    lp = np.log(pi) + stats.norm.logpdf(yv, mus, sg)
    return -logsumexp(lp)
single = lambda yv: -stats.norm.logpdf(yv, 0.0, 2.0)
print("NLL at y=2: MDN", round(mdn_nll(2.0), 4),
      "single N(0,2)", round(single(2.0), 4))
dens0 = np.exp(-mdn_nll(0.0))
print("density at the mean y=0: MDN", round(float(dens0), 6))

# 7. Pinball loss minimiser is the tau-quantile
rs = np.random.default_rng(2).exponential(2.0, 4000)
def pin(c, tau):
    u = rs - c
    return np.mean(u * (tau - (u < 0)))
for tau in (0.5, 0.9):
    best = minimize_scalar(lambda c: pin(c, tau), bounds=(0, 20),
                           method="bounded").x
    print("tau", tau, "argmin", round(best, 3), "quantile",
          round(float(np.quantile(rs, tau)), 3))

# 8. Prediction interval and its coverage
z = stats.norm.ppf([0.975, 0.9])
print("z for 95% and 80%", z.round(4))
ys = np.random.default_rng(3).normal(5, 2, 10000)
cov = np.mean(np.abs(ys - 5) < 1.96 * 2)
print("empirical coverage of 95% interval", round(float(cov), 4))
```

*Output:*

```text
peak density 3.989 total mass 1.0
P(-sd<=Y<=sd) 0.6827 P(|Y|<1.96 sd) 0.95
model A [1.0439 1.4189] total 2.4629
model B [0.7258 1.5466] total 2.2724
ML sigma 0.7906
beta [1.026 1.927]
mean sq resid 0.0694
numerical sigma^2 0.0694
argmin squared 22.0 mean 22.0
argmin absolute 3.0 median 3.0
loss 2.2258
grad mu -4.0 -4.0
grad s  -3.0 -3.0
NLL at y=2: MDN 0.9189 single N(0,2) 2.1121
density at the mean y=0: MDN 0.000268
tau 0.5 argmin 1.368 quantile 1.369
tau 0.9 argmin 4.384 quantile 4.375
z for 95% and 80% [1.96   1.2816]
empirical coverage of 95% interval 0.951
```

**Reading the output.** The Gaussian with $\sigma=0.1$ has peak density $3.989$ (above $1$) yet total mass $1.0$, with $P(-\sigma\le Y\le\sigma)=0.6827$ and $P(|Y|<1.96\sigma)=0.95$. Model A has NLL $2.4629$ and model B $2.2724$ (Solved Question 1), and the ML noise standard deviation of the residuals $(0.5,-1)$ is $0.7906$. On simulated regression data the numerical optimum of $\sigma^2$ ($0.0694$) equals the mean squared residual ($0.0694$). The grid search finds the squared-loss minimizer $22.0$ (the mean) and the absolute-loss minimizer $3.0$ (the median) for $\{1,2,3,4,100\}$. For the heteroscedastic loss at $y=2$, $\mu=1$, $\sigma=0.5$ the loss is $2.2258$ and the analytic gradients $-4.0$ (for $\mu$) and $-3.0$ (for $s$) equal the finite differences. The two-mode mixture gives NLL $0.9189$ at a mode ($y=2$) against $2.1121$ for a single $\mathcal{N}(0,2^2)$, and its density at the midpoint $y=0$ is only $0.000268$. The pinball minimizers ($1.368$ and $4.384$) match the sample quantiles ($1.369$ and $4.375$) to optimizer tolerance. The $95\%$ interval has empirical coverage $0.951$.

**Complexity.** Each NLL evaluation is $O(n)$; the grid search $O(nG)$ for $G$ grid points; the mixture NLL $O(nK)$. **Edge cases:** $\sigma\to0$ makes the NLL blow up, hence the $\log\sigma$ parameterization; a mixture evaluated without log-sum-exp underflows far from every mode; the median under absolute loss is not unique for an even number of points.

### 5.2 Time-series diagnostics, baselines, rolling origin, metrics and a leakage demonstration

**Pseudocode.**

```text
series = trend + season (period 4) + noise; fit, average by phase
ACF r_k = sum d_t d_{t-k} / sum d_t^2; compare with +-1.96/sqrt(n)
first difference and its ACF; white-noise coverage of the band
SES weights alpha (1-alpha)^j; AR(1) ACF vs phi^k; random walk sd
rolling origin on z with naive, MA(3), SES; seasonal naive and MASE
lag features (3 lags); shuffled split versus chronological split
random forest on levels versus on differences; linear AR; naive
```

```python
import numpy as np
from sklearn.ensemble import RandomForestRegressor
from sklearn.linear_model import LinearRegression

# 1. Components: trend + period-4 season + noise, then recover them
rng = np.random.default_rng(0)
t = np.arange(24)
season = np.array([3.0, -1.0, -4.0, 2.0])
y = 10 + 0.5 * t + season[t % 4] + rng.normal(0, 0.3, 24)
slope, icpt = np.polyfit(t, y, 1)
detr = y - (icpt + slope * t)
est = np.array([detr[t % 4 == k].mean() for k in range(4)])
print("trend slope", round(slope, 3), "intercept", round(icpt, 3))
print("seasonal index true", season, "est", est.round(2))

# 2. Autocorrelation of the example series and of its difference
ex = np.array([12, 14, 13, 15, 17, 16, 18, 20, 19, 21.0])
def acf(v, k):
    d = v - v.mean()
    return (d[k:] * d[:-k]).sum() / (d ** 2).sum()
rr = [round(float(acf(ex, k)), 3) for k in (1, 2, 3)]
print("r1 r2 r3", rr, "band", round(1.96 / np.sqrt(len(ex)), 3))
dx = np.diff(ex)
print("diff series", dx, "r1", round(acf(dx, 1), 3))
wn = np.random.default_rng(5).normal(size=400)
r = np.array([acf(wn, k) for k in range(1, 21)])
inside = np.mean(np.abs(r) < 1.96 / np.sqrt(400))
print("white noise: share of r_k inside band", inside)

# 3. Exponential smoothing weights and AR(1) facts
a = 0.5
w = [a * (1 - a) ** j for j in range(6)]
print("SES weights", np.round(w, 4), "sum", round(sum(w), 4))
phi = 0.8
sim = np.zeros(5000)
e = np.random.default_rng(7).normal(size=5000)
for i in range(1, 5000):
    sim[i] = phi * sim[i - 1] + e[i]
ra = [round(float(acf(sim, k)), 2) for k in (1, 2, 3)]
print("AR(1) phi 0.8 acf lag1..3", ra)
print("theory phi^k", [0.8, 0.64, 0.51])
steps = np.random.default_rng(8).normal(size=(4000, 16))
walk = np.cumsum(steps, 1)
sds = walk[:, [0, 3, 15]].std(0).round(2)
print("random walk sd at h=1,4,16", sds)

# 4. Baselines and rolling origin on z (as in the note)
z = np.array([10, 12, 11, 13, 15, 14, 16.0])
naive = lambda h: h[-1]
mean3 = lambda h: h[-3:].mean()
def ses(h, a=0.5):
    lv = h[0]
    for v in h[1:]:
        lv = a * v + (1 - a) * lv
    return lv
for name, m in (("naive", naive), ("ma3", mean3), ("ses", ses)):
    f = np.array([m(z[:n]) for n in (4, 5, 6)])
    ac = z[[4, 5, 6]]
    e = ac - f
    print(name, f, "MAE %.3f RMSE %.3f MAPE %.2f%%" % (
        np.abs(e).mean(), np.sqrt((e ** 2).mean()),
        100 * (np.abs(e) / ac).mean()))

# 5. Seasonal naive and MASE (Solved Question 3)
q = np.array([20, 30, 50, 40, 24, 34, 54, 44.0])
act = np.array([26, 33, 60, 45.0])
fs = q[-4:]
e = act - fs
scale = np.abs(q[4:] - q[:-4]).mean()
print("seasonal naive err", e, "MAE", np.abs(e).mean())
print("RMSE", round(float(np.sqrt((e ** 2).mean())), 3), "MAPE",
      round(float(100 * (np.abs(e) / act).mean()), 2), "MASE",
      round(float(np.abs(e).mean() / scale), 3))
en = act - q[-1]
print("plain naive MAE", np.abs(en).mean())

# 6. Leakage: shuffled k-fold versus chronological split
rg = np.random.default_rng(3)
n = 300
tt = np.arange(n)
cyc = 2 * np.sin(2 * np.pi * tt / 12)
ys = 0.05 * tt + cyc + rg.normal(0, 0.3, n)
P = 3
X = np.array([ys[i - P:i][::-1] for i in range(P, n)])
Y = ys[P:]
idx = rg.permutation(len(Y))
k = len(Y) // 5
te = idx[:k]; tr = idx[k:]
rf = RandomForestRegressor(50, random_state=0)
rf.fit(X[tr], Y[tr])
print("shuffled split RF MAE", round(float(np.abs(rf.predict(X[te])
      - Y[te]).mean()), 3))
cut = int(0.8 * len(Y))
rf.fit(X[:cut], Y[:cut])
mae_rf = np.abs(rf.predict(X[cut:]) - Y[cut:]).mean()
print("chronological RF MAE", round(float(mae_rf), 3))
last = X[:, 0]
rfd = RandomForestRegressor(50, random_state=0)
rfd.fit(X[:cut], (Y - last)[:cut])
pd_ = rfd.predict(X[cut:]) + last[cut:]
print("chrono RF on differences", round(float(np.abs(pd_ - Y[cut:])
      .mean()), 3))
lr = LinearRegression().fit(X[:cut], Y[:cut])
print("chrono linear AR(3) MAE", round(float(np.abs(lr.predict(
      X[cut:]) - Y[cut:]).mean()), 3))
print("chrono naive MAE", round(float(np.abs(last[cut:]
      - Y[cut:]).mean()), 3))
print("max train target", round(float(Y[:cut].max()), 2),
      "max test target", round(float(Y[cut:].max()), 2))
```

*Output:*

```text
trend slope 0.484 intercept 10.152
seasonal index true [ 3. -1. -4.  2.] est [ 2.8  -0.98 -3.97  2.15]
r1 r2 r3 [0.591, 0.448, 0.148] band 0.62
diff series [ 2. -1.  2.  2. -1.  2.  2. -1.  2.] r1 -0.556
white noise: share of r_k inside band 0.95
SES weights [0.5    0.25   0.125  0.0625 0.0312 0.0156] sum 0.9844
AR(1) phi 0.8 acf lag1..3 [0.81, 0.66, 0.54]
theory phi^k [0.8, 0.64, 0.51]
random walk sd at h=1,4,16 [0.99 1.98 4.03]
naive [13. 15. 14.] MAE 1.667 RMSE 1.732 MAPE 10.99%
ma3 [12. 13. 14.] MAE 2.000 RMSE 2.160 MAPE 13.21%
ses [12.   13.5  13.75] MAE 1.917 RMSE 2.184 MAPE 12.54%
seasonal naive err [ 2. -1.  6.  1.] MAE 2.5
RMSE 3.24 MAPE 5.74 MASE 0.625
plain naive MAE 11.5
shuffled split RF MAE 0.673
chronological RF MAE 1.442
chrono RF on differences 0.794
chrono linear AR(3) MAE 0.653
chrono naive MAE 0.708
max train target 13.25 max test target 16.88
```

**Reading the output.** The decomposition recovers the slope $0.484$ (true $0.5$) and the seasonal indices $(2.8,-0.98,-3.97,2.15)$ against the true $(3,-1,-4,2)$. The sample ACF of the example series is $(0.591,0.448,0.148)$ against the band $0.620$; its first difference alternates $(2,-1,2)$ and has $r_1=-0.556$, so differencing removed the trend. White noise has $95\%$ of its $r_k$ inside the band. The SES weights are $0.5,0.25,0.125,\dots$ (sum $0.9844$ for six terms, the remainder sits on $\ell_0$). The simulated AR(1) with $\phi=0.8$ has ACF $(0.81,0.66,0.54)$ against $\phi^k=(0.8,0.64,0.51)$, and the random-walk standard deviation grows $0.99,1.98,4.03$ at $h=1,4,16$, that is $\sigma\sqrt h$. The rolling-origin metrics reproduce Solved Question 2 (naive MAE $1.667$, MA(3) $2.000$, SES $1.917$). The seasonal naive forecast has errors $(2,-1,6,1)$, MAE $2.5$, RMSE $3.24$, MAPE $5.74\%$ and MASE $0.625$, while plain naive has MAE $11.5$ (Solved Question 3). In the leakage experiment the random forest looks acceptable on a shuffled split (MAE $0.673$) but its chronological MAE is $1.442$, more than twice as large: the test targets reach $16.88$ whereas the training targets never exceed $13.25$, and a forest cannot predict beyond what it has seen. Modelling the difference repairs most of this (MAE $0.794$), and the simple linear AR(3) ($0.653$) and even the naive forecast ($0.708$) beat the forest on the honest split. The shuffled score would have selected the wrong model.

**Complexity.** ACF $O(nK)$ for $K$ lags; SES $O(n)$; forest training $O(M\,n\log n)$ for $M$ trees. **Edge cases:** the ACF of a constant series is undefined (zero denominator); the shuffled-split result depends on the seed; the forest's saturation illustrates trend extrapolation, not a universal ranking of models.

### 5.3 The AR(2) lag-feature forecast of Worked Example 1

**Pseudocode.**

```text
rows <- [1, y[t-1], y[t-2]] -> y[t] for t in training part (6 rows)
beta <- solve(X'X, X'y); residuals; s <- sqrt(SSE / (rows - 3))
one-step uses TRUE lags; recursive feeds yhat_9 back as a lag
MAE, MSE, RMSE, MAPE for AR(2) one-step, recursive and naive
leverage h0 <- x0' (X'X)^-1 x0; interval yhat +- t s sqrt(1 + h0)
MASE with training naive scale; leakage-safe scaler, rolling mean
```

```python
import numpy as np
from scipy import stats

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
print("X'X", (X.T @ X).astype(int).tolist())
print("X'y", (X.T @ Y).astype(int).tolist())
beta = np.linalg.solve(X.T @ X, X.T @ Y)
print("beta", beta.round(4))
resid = Y - X @ beta
print("residuals", resid.round(3))
print("SSE", round((resid ** 2).sum(), 3))
s = np.sqrt((resid ** 2).sum() / (len(Y) - 3))
print("s", round(s, 4))

one = np.array([beta @ [1, y[t-1], y[t-2]] for t in (8, 9)])
print("one-step", one.round(4))
f9 = beta @ [1, y[7], y[6]]
f10 = beta @ [1, f9, y[7]]
rec = np.array([f9, f10])
print("recursive", rec.round(4))
naive = np.array([y[7], y[8]])
for name, f in [("one-step", one), ("recursive", rec),
                ("naive", naive)]:
    r = metrics(test, f)
    print(name)
    print(' ', {k: round(float(v), 3) for k, v in r.items()})

# t-based prediction interval for y9 with leverage
x0 = np.array([1.0, y[7], y[6]])
h0 = x0 @ np.linalg.inv(X.T @ X) @ x0
tq = stats.t.ppf(0.975, df=3)
half = tq * s * np.sqrt(1 + h0)
print("leverage", round(float(h0), 4), "t(.975,3)", round(tq, 3))
print("t interval y9:", round(f9 - half, 2), round(f9 + half, 2))
lo, hi = f9 - 1.96 * s, f9 + 1.96 * s
print("naive 1.96 s interval:", round(lo, 2), round(hi, 2))

# MASE against the training naive scale
scale = np.abs(np.diff(train)).mean()
print("naive scale", round(scale, 3))
for name, f in [("AR(2) one-step", one), ("naive", naive)]:
    print(name, "MASE", round(float(np.abs(test - f).mean()
                                    / scale), 3))
print("lag weights sum", round(float(beta[1] + beta[2]), 3))

# Leakage-safe preprocessing on the same series
leaky_mu = y.mean()
train_mu, train_sd = y[:8].mean(), y[:8].std()
print("whole-series mean", leaky_mu, "train mean", train_mu)
print("train std", round(float(train_sd), 4))
def prev_mean(y, w):
    return np.array([y[t - w:t].mean() for t in range(w, len(y))])
print("prev_mean w=3", prev_mean(y, 3))
```

*Output:*

```text
X'X [[6, 93, 87], [93, 1459, 1360], [87, 1360, 1279]]
X'y [99, 1552, 1453]
beta [-1.6034  0.6034  0.6034]
residuals [-1.086  0.31   1.707 -1.707 -0.31   1.086]
SSE 8.379
s 1.6713
one-step [21.3276 21.931 ]
recursive [21.3276 23.3356]
one-step
  {'MAE': 1.629, 'MSE': 3.142, 'RMSE': 1.773, 'MAPE%': 8.342}
recursive
  {'MAE': 2.332, 'MSE': 5.436, 'RMSE': 2.332, 'MAPE%': 11.686}
naive
  {'MAE': 1.5, 'MSE': 2.5, 'RMSE': 1.581, 'MAPE%': 7.393}
leverage 1.3534 t(.975,3) 3.182
t interval y9: 13.17 29.49
naive 1.96 s interval: 18.05 24.6
naive scale 1.714
AR(2) one-step MASE 0.95
naive MASE 0.875
lag weights sum 1.207
whole-series mean 16.5 train mean 15.625
train std 2.4969
prev_mean w=3 [13. 14. 15. 16. 17. 18. 19.]
```

**Reading the output.** The normal-equation matrices are $X^\top X=\begin{bmatrix}6&93&87\\93&1459&1360\\87&1360&1279\end{bmatrix}$ and $X^\top\mathbf{y}=(99,1552,1453)$, giving $\hat\beta=(-1.6034,0.6034,0.6034)$, residuals $(-1.086,0.310,1.707,-1.707,-0.310,1.086)$, SSE $8.379$ and $s=1.6713$. One-step forecasts are $(21.3276,21.931)$, recursive $(21.3276,23.3356)$. The one-step MAE/MSE/RMSE/MAPE are $1.629/3.142/1.773/8.34\%$, the recursive ones $2.332/5.436/2.332/11.69\%$ and the naive ones $1.5/2.5/1.581/7.39\%$. The leverage is $1.3534$ with $t_{0.975,3}=3.182$, so the proper interval for $y_9$ is $[13.17,29.49]$ while the naive $\pm1.96s$ interval $[18.05,24.60]$ is far narrower because it ignores parameter uncertainty and the $t$ quantile. The MASE values are $0.95$ (AR(2)) and $0.875$ (naive) with the lag weights summing to $1.207>1$. The whole-series mean $16.5$ differs from the training mean $15.625$, and the leakage-safe rolling mean is $(13,\dots,19)$.

**Complexity.** Building features $O(np)$; normal equations $O(np^2+p^3)$; each forecast $O(p)$. **Edge cases:** the first $p$ points have no full lag window and are dropped; with $p$ close to $n$ the system is under-determined; an exactly collinear lag matrix makes $X^\top X$ singular, so use `np.linalg.lstsq` or ridge regularization in practice.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: lag features, forecast and error metrics

**Problem.** The series $y=(12,14,13,15,17,16,18,20,19,21)$ (indexed $t=1..10$) is observed. Train on the first $8$ points and test on $y_9=19,\ y_{10}=21$. (a) Build lag-2 features and fit the AR(2) model $y_t=\beta_0+\beta_1y_{t-1}+\beta_2y_{t-2}$ by least squares. (b) Forecast $y_9$ and $y_{10}$ one-step-ahead and recursively. (c) Compute MAE, MSE, RMSE and MAPE and compare with the naive forecast. (d) Give a $95\%$ interval for $y_9$.

**Given.** $n=10$; $p=2$; chronological split $8/2$. **Approach.** Lagging turns the series into a regression table; fit on training data only; evaluate on the held-out last two points.

**Step 1: supervised table (training only).** Targets start at $t=3$ because two lags are needed, giving $8-2=6$ rows.

| $t$ | $1$ (bias) | $y_{t-1}$ | $y_{t-2}$ | target $y_t$ |
|:--|:--|:--|:--|:--|
| 3 | 1 | 14 | 12 | 13 |
| 4 | 1 | 13 | 14 | 15 |
| 5 | 1 | 15 | 13 | 17 |
| 6 | 1 | 17 | 15 | 16 |
| 7 | 1 | 16 | 17 | 18 |
| 8 | 1 | 18 | 16 | 20 |

**Step 2: normal equations** $X^\top X\beta=X^\top\mathbf{y}$:
$$X^\top X=\begin{bmatrix}6&93&87\\93&1459&1360\\87&1360&1279\end{bmatrix},\qquad X^\top\mathbf{y}=\begin{bmatrix}99\\1552\\1453\end{bmatrix}.$$
Subtract row 3 from row 2: $6\beta_0+99\beta_1+81\beta_2=99$. Subtract row 1 from this: $6\beta_1-6\beta_2=0$, so $\beta_1=\beta_2=c$. Row 1 gives $\beta_0=16.5-30c$. Substituting in row 2: $93(16.5-30c)+2819c=1552\Rightarrow1534.5+29c=1552\Rightarrow c=17.5/29=0.6034$. Hence $\hat\beta=(-1.6034,\ 0.6034,\ 0.6034)$.

**Step 3: training residuals** $(-1.086,\ 0.310,\ 1.707,\ -1.707,\ -0.310,\ 1.086)$, so $\mathrm{SSE}=8.379$; with $6-3=3$ degrees of freedom $s=\sqrt{8.379/3}=1.671$.

**Step 4: forecasts.** $\hat y_9=-1.6034+0.6034(20+18)=\mathbf{21.328}$ (lags $y_8=20,y_7=18$ observed). One-step $\hat y_{10}$ uses the *true* $y_9=19$: $-1.6034+0.6034(19+20)=\mathbf{21.931}$. Recursive $\hat y_{10}$ uses the *forecast* $\hat y_9$: $-1.6034+0.6034(21.328+20)=\mathbf{23.336}$.

**Step 5: errors** (actual $-$ forecast), actual $=(19,21)$:

| Method | $e_9$ | $e_{10}$ | MAE | MSE | RMSE | MAPE |
|:--|:--|:--|:--|:--|:--|:--|
| AR(2), one-step | $-2.328$ | $-0.931$ | 1.629 | 3.142 | 1.773 | 8.34% |
| AR(2), recursive | $-2.328$ | $-2.336$ | 2.332 | 5.436 | 2.332 | 11.69% |
| Naive ($\hat y_9=20,\hat y_{10}=19$) | $-1$ | $2$ | 1.500 | 2.500 | 1.581 | 7.39% |

For example one-step MAPE $=\frac{100}{2}\big(\frac{2.328}{19}+\frac{0.931}{21}\big)=\frac{100}{2}(0.1225+0.0443)=8.34\%$.

**Step 6: prediction interval for $y_9$.** For $\mathbf{x}_0=(1,20,18)$ the leverage is $h_0=\mathbf{x}_0^\top(X^\top X)^{-1}\mathbf{x}_0=1.3534$. With $t_{0.975,3}=3.182$ and $s=1.6713$,
$$\hat y_9\pm t_{0.975,3}\,s\sqrt{1+h_0}=21.3276\pm8.1594=[13.17,\,29.49].$$
This finite-sample interval accounts for uncertainty in both the future observation and the fitted coefficients and contains the actual value $19$. (The simpler $\hat y_9\pm1.96s=[18.05,24.60]$ also contains $19$ but is too narrow for six training rows.)

**Interpretation.** Both forecasts over-predict because the fitted lag weights sum to $1.207>1$, extrapolating the training uptrend while the true series flattened. Recursive forecasting is worse than one-step because the second forecast inherits the first error. On these two points the naive baseline is not beaten (MASE with training naive scale $\frac17\sum|\Delta y|=1.714$: AR(2) $0.95$ versus naive $0.875$); with only 6 training rows and 2 test points this comparison is statistically meaningless, but it shows why baselines must always be reported.

### Worked Example 2: sample autocorrelation by hand

**Problem.** Compute $r_1,r_2,r_3$ for the series of Worked Example 1 and compare with the significance band.

**Solution.** $\bar y=16.5$, deviations $d=(-4.5,-2.5,-3.5,-1.5,0.5,-0.5,1.5,3.5,2.5,4.5)$, denominator $\sum d_t^2=82.5$. Lag 1 products $d_td_{t-1}$: $11.25,8.75,5.25,-0.75,-0.25,-0.75,5.25,8.75,11.25$ sum to $48.75$, so $r_1=48.75/82.5=0.591$. Lag 2 products sum to $37.0$, so $r_2=0.448$; lag 3 sums to $12.25$ and $r_3=0.148$. The band is $1.96/\sqrt{10}=0.620$. **Interpretation:** only $r_1,r_2$ are large, and with $n=10$ even $r_1$ barely fails the formal test; the slow decay is the signature of the upward trend, which differencing removes (the differenced series has $r_1=-0.556$, Section 5.2).

### Worked Example 3: one heteroscedastic Gaussian step

**Problem.** The model predicts $\mu=1$ and $\sigma=0.5$ ($s=\ln0.5=-0.6931$) for the observation $y=2$. Compute the loss, the gradients and the direction of the update.

**Solution.** $\ell=\tfrac12\ln(2\pi)+s+\dfrac{(y-\mu)^2}{2\sigma^2}=0.9189-0.6931+\dfrac{1}{2(0.25)}=2.2258$. Gradients: $\partial\ell/\partial\mu=(\mu-y)/\sigma^2=-1/0.25=-4$ and $\partial\ell/\partial s=1-(y-\mu)^2/\sigma^2=1-4=-3$ (finite differences agree, Section 5.1). **Interpretation:** a gradient-descent step moves $\mu$ *up* towards $y=2$ and moves $s$ *up* (increases $\sigma$) because the error ($1$) is twice the predicted standard deviation ($0.5$): the model learns to widen its interval when it is over-confident.

### Worked Example 4: leakage-safe preprocessing

**Problem.** For the series of Worked Example 1 with the first eight points as training data, standardize correctly and build a 3-point rolling-mean feature that does not use the current value.

**Solution.** The whole-series mean is $16.5$ but the training mean is $15.625$ (training standard deviation $2.4969$): scale with the latter only, because $16.5$ already contains $y_9$ and $y_{10}$. The leakage-safe rolling mean at $t$ averages $y_{t-3},y_{t-2},y_{t-1}$, giving $(13,14,15,16,17,18,19)$ for $t=4..10$ (Section 5.3). **Interpretation:** every feature value could have been computed on the day of the forecast.

---

## 7. Comparative Analysis

**Loss functions and what they estimate.**

| Loss | Noise model | Predicts | Outlier behaviour | When to choose |
|:--|:--|:--|:--|:--|
| MSE | Gaussian, constant $\sigma$ | Conditional mean | Dominated by outliers | Clean data; mean needed |
| MAE | Laplace | Conditional median | Robust | Outliers; typical-value target |
| Gaussian NLL, learned $\sigma$ | Gaussian, $\sigma(\mathbf{x})$ | Mean and spread | Down-weights noisy points | Uncertainty needed |
| Mixture NLL | Mixture | Whole density | Depends | Multi-modal outcomes |
| Pinball | None | A quantile | Robust | Asymmetric costs, intervals |

**Cross-validation schemes.**

| Aspect | Shuffled $k$-fold | Rolling origin |
|:--|:--|:--|
| Validation lies after training? | Not necessarily (leakage) | Always |
| Respects autocorrelation | No | Yes |
| Folds | Disjoint, equal size | Overlapping, growing training sets |
| Result | Over-optimistic | Shows performance over time |
| Cost | $k$ fits | One fit per origin |

**Forecasting model families.**

| Model | Handles trend | Covariates | Uncertainty | Data needed | Typical use |
|:--|:--|:--|:--|:--|:--|
| Naive, seasonal naive | Drift variant | No | Residual-based | None | Baseline |
| SES | No | No | Residual-based | Little | Smoothing a level |
| AR / ARIMA | After differencing | Limited | Analytic | Little | Single series |
| Lag features + trees | Only if differenced | Yes | Quantile loss | Moderate | Retail, energy |
| Neural (LSTM, Transformer) | Learned | Yes | Probabilistic head | Large | Many series |

**Commonly confused pairs.** *Moving-average smoothing versus the MA($q$) process:* the first averages observations, the second regresses on past noise. *Aleatoric versus epistemic uncertainty:* the first cannot be reduced with more data, the second can. *One-step versus recursive forecast:* the first uses true lags, the second its own forecasts. *Density versus probability:* a density value may exceed $1$. *Seasonality versus cycle:* fixed calendar period versus variable length. *Calibration versus sharpness:* correct coverage versus narrow intervals.

---

## 8. Real-World Applications and Case Studies

- **Retail demand.** Daily sales per product are forecast with gradient-boosted trees on lag, calendar and promotion features, trained as one global model across thousands of series. *Evaluation:* rolling origin with MASE and a seasonal-naive benchmark; quantile outputs set safety stock. *Limitations:* zero-heavy series break MAPE; price changes cause drift.
- **Electricity load.** Hourly load has daily and weekly seasonality and temperature covariates; models output quantiles for operating reserves. *Benefit:* probabilistic forecasts support risk-aware dispatch.
- **Finance (volatility).** Returns have time-varying variance; heteroscedastic models predict $\sigma_t$ from past squared residuals. *Limitation:* heavy tails make Gaussian intervals too narrow, so Student-$t$ losses are common.
- **Weather and energy ensembles.** Multiple scenario paths sampled from probabilistic models give distributions of outcomes rather than one trajectory.
- **Case study, combining concepts.** A grocery chain forecasts next-week demand. It decomposes seasonality (weekly), differences the trend, builds lag and calendar features strictly from the past, fits a boosted model with pinball loss at $\tau=0.1,0.5,0.9$, evaluates by rolling origin with MASE against a seasonal-naive benchmark, orders the $90$th percentile for perishable items, and monitors rolling coverage and error to detect concept drift.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Using shuffled $k$-fold cross-validation (or `train_test_split` with `shuffle=True`) on a time series. Rows are autocorrelated, so training rows next to each validation row leak the answer and the score is over-optimistic. Always split chronologically and evaluate with rolling-origin CV.

> **Watch Out:** Treating a density value as a probability. $p(y)=3.99$ is possible and legal; only integrals of $p$ are probabilities, and a good model can have a *negative* NLL.

> **Watch Out:** Believing "MSE is the loss" is a law. It is an assumption (Gaussian noise of constant variance); heavy-tailed data call for MAE, Huber or Student-$t$ losses, and MSE models predict the mean, which is dragged by outliers, whereas MAE models predict the median.

> **Watch Out:** Computing MAPE when actual values can be $0$ or tiny, or comparing MAPE across series of different scales. MAPE is undefined at $0$ and its $1/|y_t|$ weighting lets small actuals dominate; minimizing average MAPE can select a point forecast different from the mean- or median-optimal forecast. Use MAE/RMSE for one series or MASE for comparisons, and always compare against the naive or seasonal-naive baseline.

> **Watch Out:** Reporting one-step errors as if they were multi-step errors. A recursive forecast feeds its own predictions back as lags, so its error contains earlier errors and grows with the horizon; interval width also grows (for a random walk like $\sqrt h$).

> **Watch Out:** Forgetting that tree models cannot extrapolate and that classical models assume stationarity. A forest on the levels of a trending series saturates at the largest training value; difference or detrend first.

> **Watch Out:** Leaking through preprocessing or features: scaling with whole-series statistics, centred moving averages, or a future covariate. Fit every transformation on the training block only and shift rolling features so they exclude the current target. Also remember that the simple $\pm1.96s$ interval ignores parameter uncertainty and is too narrow for short training sets.

---

## 10. Exam-Oriented Questions and Solved Problems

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

Naive wins on all three metrics here: the series has an upward trend, so averaging past values lags behind it. (Section 5.2 reproduces these numbers and also shows SES with $\alpha=0.5$: MAE $1.917$.)

**Question 3 (seasonal baseline and MASE).** Quarterly sales (period $m=4$) were $20,30,50,40,24,34,54,44$. The next four actual values are $26,33,60,45$. (a) Forecast with seasonal naive. (b) Compute MAE, RMSE, MAPE and the seasonal MASE. (c) Compare with the plain naive forecast.

*Solution.* (a) Seasonal naive repeats the last cycle: $\hat y=(24,34,54,44)$. Errors $=(26-24,\ 33-34,\ 60-54,\ 45-44)=(2,-1,6,1)$.

(b) MAE $=10/4=2.5$; MSE $=(4+1+36+1)/4=10.5$, RMSE $=3.240$; MAPE $=\frac{100}{4}\big(\frac2{26}+\frac1{33}+\frac6{60}+\frac1{45}\big)=5.74\%$. The training seasonal-naive scale is $\frac14\sum_{t=5}^8|y_t-y_{t-4}|=\frac{4+4+4+4}{4}=4$, so $\mathrm{MASE}=2.5/4=\mathbf{0.625}<1$: better than the in-sample seasonal naive.

(c) Plain naive forecasts $44$ for all four quarters: errors $(-18,-11,16,1)$, MAE $=11.5$ (RMSE $13.25$), about $4.6$ times worse, because it ignores the seasonal pattern. Seasonality dominates here, so the correct baseline is seasonal naive, not naive (Section 5.2).

**Question 4 (why a mixture density).** A bimodal outcome has equal-weight components at $-2$ and $+2$ with standard deviation $0.5$. Compare the NLL at $y=2$ under this mixture and under a single Gaussian $\mathcal{N}(0,2^2)$, and the mixture density at $y=0$.

*Solution.* Mixture at $y=2$: $p=0.5\,\mathcal{N}(2\mid2,0.25)+0.5\,\mathcal{N}(2\mid-2,0.25)=0.5(0.7979)+\approx0=0.3989$, so $\text{NLL}=-\ln0.3989=\mathbf{0.919}$. Single Gaussian: $\text{NLL}=0.9189+\ln2+\frac{4}{2\cdot4}=\mathbf{2.112}$. At $y=0$: $p=\mathcal{N}(0\mid2,0.25)=0.7979e^{-8}=\mathbf{0.000268}$. A single Gaussian fitted to this data has mean $0$ (its best point forecast) exactly where the true density is almost zero; the mixture describes both modes and its mean is not a useful forecast. The mixture NLL must be computed with log-sum-exp to avoid underflow.

**Question 5 (interval growth for a random walk).** A random-walk forecaster has one-step residual standard deviation $s=1.5$. Give $95\%$ interval half-widths at $h=1,4,16$.

*Solution.* Half-width $=1.96\,s\sqrt h$: $h=1$: $1.96(1.5)=2.94$; $h=4$: $2.94\times2=5.88$; $h=16$: $2.94\times4=11.76$. Quadrupling the horizon doubles the width because variances of independent steps add (Section 4.8). Interval widths from an AR model would instead level off at the stationary spread.

**Question 6 (MAPE pitfall).** Actuals are $(1,100)$. Forecaster A predicts $(2,100)$, forecaster B predicts $(1,110)$. Compute MAE and MAPE for both and comment.

*Solution.* A: errors $(-1,0)$, MAE $=0.5$, MAPE $=\frac{100}{2}(1+0)=50\%$. B: errors $(0,-10)$, MAE $=5$, MAPE $=\frac{100}{2}(0+0.1)=5\%$. MAPE prefers B although its absolute error is ten times larger, because the small actual $1$ gets a huge relative weight. For decisions driven by absolute error (units, money) MAE or MASE is the appropriate summary.

**Question 7 (stationarity and ACF of AR(1)).** The process $y_t=2+0.6\,y_{t-1}+\varepsilon_t$ has $\text{Var}(\varepsilon_t)=\sigma^2$. Is it stationary? Give its mean, variance and ACF at lags $1,2,3$.

*Solution.* $|\phi|=0.6<1$, so it is stationary. Mean $=c/(1-\phi)=2/0.4=\mathbf{5}$. Variance $\gamma_0=\sigma^2/(1-\phi^2)=\sigma^2/0.64=1.5625\sigma^2$. ACF $\rho_k=\phi^k$: $0.6,\ 0.36,\ 0.216$ (derivation in Section 4.7). For $\phi=1$ the process is a random walk with no finite stationary variance.

---

## 11. Independent Practice Questions

1. The Huber loss with threshold $\delta$ is $L_\delta(u)=\tfrac12u^2$ for $|u|\le\delta$ and $\delta\big(|u|-\tfrac12\delta\big)$ otherwise, where $u=y-\hat y$. (a) Show that $L_\delta$ and its derivative are continuous at $|u|=\delta$ and derive the gradient with respect to $\hat y$. (b) For $\delta=1$ compute the loss and the gradient for the residuals $u=-0.5$, $3.0$ and $-8$, and compare with squared and absolute loss. (c) Explain what the loss converges to as $\delta\to\infty$ and as $\delta\to0$. (d) Which loss would you choose for data with occasional extreme outliers, and what does each choice predict (mean, median or something in between)?

2. The series $(8,10,9,12,11,13,12,15,14,16)$ is split chronologically into training ($t=1..8$) and test ($t=9,10$). Build lag-1 features, fit the AR(1) model $y_t=\beta_0+\beta_1y_{t-1}$ by least squares on the training rows, produce recursive forecasts for $t=9,10$, and compute MAE, RMSE and MAPE. Also compute the lag-1 sample autocorrelation of the training part and compare your model with the naive forecast using MASE.

3. A retailer's daily-demand model scored MAPE $4\%$ with random $5$-fold cross-validation but $15\%$ after deployment. Many days have zero sales and the data contain a yearly seasonal pattern and a price change last quarter. Identify at least four likely causes (including leakage and concept drift), redesign the validation protocol (splits, gaps, preprocessing, metric choice and baselines), and state how you would monitor the deployed model.

4. A heteroscedastic model outputs $\mu=3.0$ and $\sigma=2.0$ for the observation $y=7.0$. (a) Compute the Gaussian NLL. (b) Compute the gradients with respect to $\mu$ and $s=\log\sigma$ and state in which direction a gradient step changes $\mu$ and $\sigma$ and why. (c) Give the $95\%$ interval and say whether $y$ falls inside. (d) A two-component mixture has $\pi=(0.3,0.7)$, means $(0,6)$ and standard deviations $(1,1)$; compute its density and NLL at $y=5$. (e) For a quantile forecast $c=10$ at $\tau=0.9$ compute the pinball loss when the actual is $14$ and when it is $6$, and explain why the two differ.

5. For the series $(5,7,6,9,8,10,9,12)$: (a) compute the lag-1 sample autocorrelation and compare it with the $95\%$ band; (b) compute the first-difference series and its lag-1 autocorrelation; (c) run simple exponential smoothing with $\alpha=0.3$ and $\ell_1=y_1$ and list the one-step forecasts for $t=2..8$ with their MAE; (d) compute the MASE of this SES forecast using the in-sample naive scale, and state whether SES beats the naive forecast.

---

## 12. Quick Revision Sheet

**Continuous targets**

| Item | Key fact |
|:--|:--|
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
| Regression interval | $\hat y_0\pm t_{n-p}\,s\sqrt{1+\mathbf{x}_0^\top(X^\top X)^{-1}\mathbf{x}_0}$ |
| Point vs probabilistic | point = summary (mean, median, quantile) of the density |

**Time series**

| Item | Key fact |
|:--|:--|
| Components | trend, seasonality (fixed period $m$), cycle (variable), noise; additive vs multiplicative |
| Horizon strategies | recursive (errors compound), direct ($H$ models), multi-output |
| ACF | $r_k=\sum(y_t-\bar y)(y_{t-k}-\bar y)/\sum(y_t-\bar y)^2$; band $\pm1.96/\sqrt n$ |
| Stationarity | constant mean, variance, autocovariance; fix by differencing, $\log$ |
| AR($p$) | linear regression on own lags; $\hat\beta=(X^\top X)^{-1}X^\top y$; AR(1) stationary iff $\lvert\phi\rvert<1$, $\rho_k=\phi^k$ |
| SES | $\ell_t=\alpha y_t+(1-\alpha)\ell_{t-1}$; geometric weights sum to $1$ |
| Baselines | mean, naive, seasonal naive, drift, MA, SES: always report |
| Lag features | rows $(y_{t-1..t-p},\text{covariates})\to y_t$; $n-p$ examples; trees cannot extrapolate trend |
| Neural | RNN/LSTM, seq2seq, attention/Transformer; probabilistic $(\mu,\sigma)$ head; exposure bias |
| Random walk | best forecast naive; $h$-step sd $=\sigma\sqrt h$ |

**Metrics**

| Metric | Formula | Caution |
|:--|:--|:--|
| MAE | $\frac1n\sum\lvert e\rvert$ | scale-dependent |
| MSE / RMSE | $\frac1n\sum e^2$ / $\sqrt{\cdot}$ | outlier-sensitive |
| MAPE | $\frac{100}n\sum\lvert e\rvert/\lvert y\rvert$ | undefined at $y=0$; tiny actuals dominate |
| sMAPE | $\frac{100}n\sum\frac{2\lvert e\rvert}{\lvert y\rvert+\lvert\hat y\rvert}$ | unstable near $0$ |
| MASE | $\mathrm{MAE}/$naive training MAE | $<1$ beats naive |

**Assumptions and decision rules**

- Split chronologically; never shuffle; fit all preprocessing on training only.
- Rolling-origin CV: fit on past, forecast next block, move the origin, average the errors.
- Beat the naive (or seasonal naive) baseline before trusting any model.
- Pick MAE/RMSE for one series, MASE across series; avoid MAPE with zeros.
- Multi-step uncertainty grows with $h$ (random walk: $\sigma\sqrt h$).
- Non-stationarity: difference or detrend. Drift: monitor and retrain.
- Traps: density is not a probability; MSE predicts the mean, MAE the median; recursive errors compound; shuffled CV leaks.

**Common issues:** non-stationarity, concept drift, leakage, sparse history, changing seasonality.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** Module 1 (maximum likelihood, least squares, regularization) supplies the objectives; Modules 3 and 4 (RNN/LSTM, attention, Transformers, teacher forcing) supply the neural forecasters; Module 5 (embeddings) supplies covariate representations; Module 8 (uncertainty-aware applications) builds on probabilistic prediction.

**Established knowledge.** The likelihood derivations, ACF and AR theory, SES and rolling-origin evaluation are standard textbook material. The relative performance of neural versus classical forecasters depends on data size and is an empirical, still-debated question.

**Suggested resources.**

- Hyndman and Athanasopoulos, *Forecasting: Principles and Practice* (free online), for decomposition, baselines, exponential smoothing, ARIMA, evaluation and time-series cross-validation.
- Bishop, *Pattern Recognition and Machine Learning*, chapter 1 (probabilistic regression) and section 5.6 (mixture density networks).
- Hyndman and Koehler, "Another look at measures of forecast accuracy" (MASE).
- Gneiting and Raftery, "Strictly Proper Scoring Rules, Prediction, and Estimation" (calibration and sharpness).
- Koenker, *Quantile Regression* (pinball loss).
- Box, Jenkins, Reinsel and Ljung, *Time Series Analysis: Forecasting and Control*.
- Salinas et al., "DeepAR: Probabilistic Forecasting with Autoregressive Recurrent Networks".

**Optional advanced material.** State-space models, Bayesian structural time series, conformal prediction for intervals and hierarchical forecast reconciliation are research-level or specialized topics beyond the syllabus.
