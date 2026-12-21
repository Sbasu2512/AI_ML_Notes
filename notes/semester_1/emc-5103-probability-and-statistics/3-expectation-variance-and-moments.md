# Expectation, Variance and Moments

*EMC 5103 – Probability and Statistics*

> **Intuition:** A random variable has a whole distribution, but we often need just a few numbers that summarize it: where its values are centred (the expected value, the long-run average) and how widely they scatter around that centre (the variance). Moments generalize this idea to describe asymmetry and tail weight, and covariance measures whether two quantities tend to move together.

## 1. Introduction and Overview

**What the topic is about.** The numerical summaries of a distribution: the expected value and its rules (LOTUS, linearity, the tail formula); the variance and standard deviation; raw and central moments, skewness and kurtosis; covariance and correlation; and indicator random variables as a tool for computing means and variances of counts.

**Why it matters.** A PMF or density is a complete description but is rarely needed in full. A mean and a variance are enough to compare two designs, to size a sample, to set a safety margin, or to state what a model predicts. In machine learning the mean squared error is a variance plus a squared bias, covariance matrices describe multivariate data (PCA, Gaussian models), and the expected loss is the quantity every training procedure minimizes.

**The problem it addresses.** (i) How do we replace a distribution by a few informative numbers? (ii) How do these numbers behave when we add, scale or transform variables? (iii) How do we measure the joint behaviour of two variables with one number? (iv) How do we compute the mean of a complicated count without finding its distribution?

**Relevance within the subject.** Topic 2 supplies the PMFs and densities. This topic turns them into numbers. Topic 5 extends covariance to joint distributions, Topic 6 uses the variance in Chebyshev's inequality and the law of large numbers, and Topics 7 to 9 evaluate estimators by their bias and variance.

**Prerequisites.** Topic 2 (PMF, PDF, CDF, standard distributions); sums, integrals and integration by parts.

```mermaid
flowchart TD
    T["Expectation, variance and moments"]
    T --> E["Expected value<br/>LOTUS, linearity, tail formula"]
    T --> V["Variance<br/>spread, computational formula"]
    T --> M["Moments<br/>raw, central, skewness, kurtosis"]
    T --> C["Covariance and correlation<br/>joint behaviour"]
    T --> I["Indicator variables<br/>counts as sums"]
    E --> V
    V --> M
    V --> C
    E --> I
    I --> C
```

*Figure 1. Topic hierarchy. The variance is an expected value of a squared deviation, moments generalize the variance to higher powers, and covariance is the two-variable version of the variance. Indicators use linearity of expectation to avoid computing distributions.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Expected value

**Definition.** The **expected value** (mean, expectation) of a random variable $X$ is the probability-weighted average of its values:

$$E[X]=\sum_{x}x\,p_X(x)\quad(\text{discrete}),\qquad E[X]=\int_{-\infty}^{\infty}x\,f_X(x)\,dx\quad(\text{continuous}),$$

where $p_X$ is the PMF and $f_X$ the PDF. It is defined only when the sum or integral converges absolutely ($\sum\lvert x\rvert p(x)<\infty$). It is often denoted $\mu_X$ or $\mu$.

**Intuition.** If probability is mass placed on a rod, $E[X]$ is the balance point. It is also the long-run average: the average of many independent observations of $X$ approaches $E[X]$ (law of large numbers, Topic 6). It need not be a possible value: a fair die has $E[X]=3.5$.

**Purpose and significance.** It is the single number that best represents a distribution "on average" and the quantity that decisions under uncertainty (expected cost, expected profit, expected loss) are based on.

**Detailed explanation.** Each value is weighted by how likely it is, so rare values influence the mean only through the product $x\,p(x)$. A very large but extremely rare value can dominate the mean (the mean is not robust), and for heavy-tailed distributions the sum or integral can diverge, in which case the mean does not exist.

**Types and related results.**

- *Expectation of a function (LOTUS).* For any function $g$, $E[g(X)]=\sum_xg(x)p_X(x)$ or $\int g(x)f_X(x)dx$. We do not need the distribution of $Y=g(X)$ first. In general $E[g(X)]\ne g(E[X])$ (for example $E[X^2]\ne(E[X])^2$).
- *Tail formula for $X\ge0$.* $E[X]=\int_0^\infty P(X>t)dt$, and in the integer case $E[X]=\sum_{k\ge0}P(X>k)$.
- *Existence.* *(Supplementary)* The Cauchy density $f(x)=\frac1{\pi(1+x^2)}$ is symmetric but $\int\lvert x\rvert f(x)dx=\infty$, so its mean does not exist: symmetry alone is not sufficient.

**Formulation (with legend and use).** The definitions above are the formulas. *Legend:* $x$: value; $p_X(x)$: probability mass; $f_X(x)$: density; $g$: any function. *Meaning:* the weighted average of $x$ (or of $g(x)$). *Reason:* weighting by probability makes the average equal to the long-run mean. *Assumption:* absolute convergence. *Use:* whenever a typical value, an expected cost or a long-run average is needed.

**Short example.** Fair die: $E[X]=\frac{1+2+\dots+6}6=3.5$. Bernoulli($p$): $E[X]=0(1-p)+1(p)=p$. For the density $f(x)=\frac38x^2$ on $[0,2]$: $E[X]=\int_0^2x\cdot\frac38x^2dx=\frac38\cdot\frac{2^4}4=1.5$.

```mermaid
flowchart LR
    X["Random variable X<br/>with PMF or PDF"] --> G["Choose g<br/>(g(x) = x gives the mean)"]
    G --> W["Weight g(x) by p(x) or f(x)"]
    W --> S["Sum or integrate"]
    S --> R["E[g(X)]"]
    R -. "not the same as" .-> N["g(E[X])"]
```

*Figure 2. LOTUS as a procedure. The distribution of $X$ is used directly; the last dotted link is the classic error of moving $g$ outside the expectation.*

**Practical relevance.** Expected loss in machine learning, expected profit, mean waiting times, and the first step of every moment-based summary.

### 2.2 Linearity of expectation

**Definition (theorem).** For constants $a,b$ and any random variables $X,Y$ on the same experiment, whether or not they are independent,

$$E[aX+b]=aE[X]+b,\qquad E[X+Y]=E[X]+E[Y].$$

**Intuition.** Averages of sums are sums of averages: the long-run average of a total is the total of the long-run averages, even if the pieces influence each other.

**Purpose and significance.** It lets us find the mean of a complicated quantity by splitting it into simple parts, without knowing how the parts depend on each other.

**Detailed explanation.** The proof of Section 4.2 uses only that the marginal PMF is obtained by summing out the other variable; independence never enters. By induction $E[\sum a_iX_i+b]=\sum a_iE[X_i]+b$.

**Contrast with products.** $E[XY]=E[X]E[Y]$ holds when $X,Y$ are independent (more generally when uncorrelated), *not* in general. This distinction between "sums are always easy" and "products need independence" recurs throughout statistics.

**Formulation.** *Legend:* $a,b$: constants; $X,Y$: random variables. *Meaning:* expectation is a linear operator. *Assumption:* the means exist. *Use:* sums of indicators, sample means, affine changes of units.

**Short example.** The sum of two dice has mean $3.5+3.5=7$ without listing the $36$ outcomes. Temperature: $F=1.8C+32$ has mean $1.8\mu_C+32$.

```mermaid
flowchart TD
    S["Sum X + Y"] --> L["E[X + Y] = E[X] + E[Y]<br/>always true"]
    P["Product X Y"] --> Q{"Independent or<br/>uncorrelated?"}
    Q -- "yes" --> R["E[XY] = E[X] E[Y]"]
    Q -- "no" --> T["E[XY] = E[X] E[Y] + Cov(X, Y)"]
```

*Figure 3. Sums versus products. Linearity needs no condition; the product rule needs zero covariance, and the correction term is exactly the covariance.*

**Practical relevance.** Expected total cost of a project, expected number of collisions in hashing, and the unbiasedness of the sample mean (Topic 7).

### 2.3 Variance and standard deviation

**Definition.** The **variance** is the expected squared deviation from the mean:

$$\operatorname{Var}(X)=\sigma_X^2=E\big[(X-\mu)^2\big],\qquad \sigma_X=\sqrt{\operatorname{Var}(X)}\ \ (\text{standard deviation}),$$

with $\mu=E[X]$.

**Intuition.** It measures how far values typically stray from the centre. Squaring prevents positive and negative deviations from cancelling and penalizes large deviations more. The standard deviation has the same units as $X$.

**Purpose and significance.** The mean alone cannot distinguish a stable process from a wildly fluctuating one with the same average. The variance is the standard risk measure and the quantity that appears in Chebyshev's inequality, the central limit theorem and every confidence interval.

**Detailed explanation.** $\operatorname{Var}(X)=0$ iff $X$ is constant with probability $1$. The variance is the mean squared distance to the *best constant predictor*: $E[(X-c)^2]$ is smallest at $c=\mu$, where it equals $\operatorname{Var}(X)$.

**Types and properties.**

| Property | Formula | Reason |
|---|---|---|
| Shift invariance | $\operatorname{Var}(X+b)=\operatorname{Var}(X)$ | adding $b$ moves $X$ and $\mu$ equally |
| Scaling | $\operatorname{Var}(aX)=a^2\operatorname{Var}(X)$, $\sigma_{aX}=\lvert a\rvert\sigma_X$ | deviations are multiplied by $a$ and then squared |
| Affine | $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$ | combine the two |
| Sum | $\operatorname{Var}(X+Y)=\operatorname{Var}(X)+\operatorname{Var}(Y)+2\operatorname{Cov}(X,Y)$ | expand $E[(X+Y-\mu_X-\mu_Y)^2]$ |
| Independent sum | $\operatorname{Var}(X+Y)=\operatorname{Var}(X)+\operatorname{Var}(Y)$ | covariance is $0$ |
| Standardization | $Z=\dfrac{X-\mu}{\sigma}$ has $E[Z]=0$, $\operatorname{Var}(Z)=1$ | shift then scale |

**Formulation (computational formula).**

$$\operatorname{Var}(X)=E[X^2]-\big(E[X]\big)^2 .$$

*Legend:* $E[X^2]$: mean of the square; $(E[X])^2$: square of the mean. *Meaning:* "mean of the square minus square of the mean". *Reason:* expand the square and use linearity (Section 4.3). *Consequence:* $E[X^2]\ge(E[X])^2$ always. *Use:* it is the fastest way to compute a variance by hand.

**Short example.** Fair die: $E[X^2]=\frac{91}6$, so $\operatorname{Var}(X)=\frac{91}6-\frac{49}4=\frac{35}{12}=2.917$. The score $Y=2X+1$ has $E[Y]=8$ and $\operatorname{Var}(Y)=4\cdot\frac{35}{12}=\frac{35}3$.

**Standard distributions.**

| Distribution | Mean | Variance | Derivation idea |
|---|---|---|---|
| Bernoulli($p$) | $p$ | $p(1-p)$ | $X^2=X$ |
| Binomial($n,p$) | $np$ | $np(1-p)$ | sum of independent indicators |
| Geometric($p$) | $1/p$ | $(1-p)/p^2$ | series, or tail formula for the mean |
| Poisson($\lambda$) | $\lambda$ | $\lambda$ | $E[X(X-1)]=\lambda^2$ |
| Uniform($a,b$) | $(a+b)/2$ | $(b-a)^2/12$ | integrate $x$ and $x^2$ |
| Exponential($\lambda$) | $1/\lambda$ | $1/\lambda^2$ | integration by parts |
| Normal($\mu,\sigma^2$) | $\mu$ | $\sigma^2$ | the parameters are the mean and variance |

```mermaid
flowchart TD
    A["Need Var(X)"] --> B{"Distribution known?"}
    B -- "standard family" --> C["Read the formula from the table"]
    B -- "PMF or PDF given" --> D["Compute E[X] and E[X^2] by LOTUS"]
    D --> E["Var = E[X^2] - (E[X])^2"]
    B -- "X is a sum of parts" --> F{"Parts uncorrelated?"}
    F -- "yes" --> G["Add the variances"]
    F -- "no" --> H["Add variances and 2 x covariances"]
```

*Figure 4. Choosing a method for a variance. The sum branch is the only one that needs information about dependence.*

**Practical relevance.** Risk and volatility (finance), measurement precision, the noise term in a regression model, and the diversification effect (Section 6.4).

### 2.4 Raw and central moments, skewness and kurtosis

**Definition.** For $k=1,2,\dots$

$$\mu_k'=E[X^k]\ \ (\textbf{raw moment}),\qquad \mu_k=E\big[(X-\mu)^k\big]\ \ (\textbf{central moment}),$$

with $\mu_1'=\mu$ the mean, $\mu_1=0$ always and $\mu_2=\sigma^2$ the variance.

**Intuition.** The first moment locates the distribution, the second measures spread, the third measures lopsidedness and the fourth measures how heavy the tails are. Odd central moments change sign when the distribution is reflected, so they detect asymmetry.

**Purpose and significance.** Together the moments often determine a distribution, and they give compact numerical fingerprints for comparing a data set with a model (a normal model has skewness $0$ and kurtosis $3$).

**Detailed explanation and conversions.** Expanding $(X-\mu)^k$ with the binomial theorem and using linearity gives

$$\mu_2=\mu_2'-\mu^2,\qquad \mu_3=\mu_3'-3\mu\,\mu_2'+2\mu^3,\qquad \mu_4=\mu_4'-4\mu\,\mu_3'+6\mu^2\mu_2'-3\mu^4 .$$

**Types (moment-based measures).**

| Measure | Formula | Describes |
|---|---|---|
| Mean | $\mu_1'$ | location |
| Variance | $\mu_2$ | spread |
| **Skewness** | $\gamma_1=\mu_3/\sigma^3$ | asymmetry: $>0$ long right tail, $<0$ long left tail, $0$ for symmetric distributions |
| **Kurtosis** | $\mu_4/\sigma^4$ (excess kurtosis $=\mu_4/\sigma^4-3$) | tail heaviness and peakedness (normal has kurtosis $3$) |

Dividing by powers of $\sigma$ makes skewness and kurtosis scale-free. For an exponential distribution, skewness $=2$ (right-skewed) and excess kurtosis $=6$ (the program of Section 5.2 recovers both numerically).

**Moment generating function** *(supplementary).* $M_X(t)=E[e^{tX}]$ (when finite near $t=0$). Since $e^{tX}=\sum_k\frac{t^kX^k}{k!}$, $E[X^k]=M_X^{(k)}(0)$. For $\text{Exp}(\lambda)$, $M(t)=\frac\lambda{\lambda-t}$ for $t<\lambda$, so $M'(0)=\frac1\lambda$ and $M''(0)=\frac2{\lambda^2}$, matching the direct results.

**Short example.** For the PMF of Section 6.1, $\mu_3=-0.072$ and $\gamma_1=-0.094$: almost symmetric.

```mermaid
flowchart LR
    D["Distribution<br/>PMF / PDF"] --> R["Raw moments<br/>E[X^k]"]
    R --> M["Mean<br/>k = 1"]
    R --> C["Central moments<br/>E[(X - mean)^k]"]
    M --> C
    C --> V["Variance<br/>k = 2: spread"]
    C --> S["Skewness<br/>k = 3 / sigma^3"]
    C --> K["Kurtosis<br/>k = 4 / sigma^4"]
```

*Figure 5. Moments summarize a distribution step by step: location (mean), spread (variance), asymmetry (skewness) and tail weight (kurtosis).*

**Practical relevance.** Checking normality of residuals, characterizing return distributions in finance (negative skew, fat tails), method-of-moments estimation (Topic 7).

### 2.5 Covariance and correlation

**Definition.** For random variables $X,Y$ with means $\mu_X,\mu_Y$,

$$\operatorname{Cov}(X,Y)=E\big[(X-\mu_X)(Y-\mu_Y)\big]=E[XY]-\mu_X\mu_Y,\qquad \rho_{XY}=\frac{\operatorname{Cov}(X,Y)}{\sigma_X\sigma_Y}\in[-1,1].$$

**Intuition.** The covariance is positive when large values of $X$ tend to accompany large values of $Y$, negative when they accompany small values. The correlation removes the units so that the strength of the *linear* relation can be read directly.

**Purpose and significance.** The variance of a sum depends on the covariances, so covariance is needed for any portfolio, ensemble or estimator that combines related quantities. Covariance matrices are the basic object of multivariate statistics.

**Detailed explanation.** Properties: $\operatorname{Cov}(X,X)=\operatorname{Var}(X)$; symmetric; $\operatorname{Cov}(aX+b,cY+d)=ac\operatorname{Cov}(X,Y)$; bilinear; and for many variables

$$\operatorname{Var}\Big(\sum_iX_i\Big)=\sum_i\operatorname{Var}(X_i)+2\sum_{i<j}\operatorname{Cov}(X_i,X_j).$$

Also $\rho(aX+b,cY+d)=\operatorname{sign}(ac)\,\rho(X,Y)$: correlation is unit-free. $\rho=\pm1$ holds iff $Y=aX+b$ with $a$ of the corresponding sign.

**Types and relations.**

| Situation | Covariance | Consequence |
|---|---|---|
| independent | $0$ | $E[XY]=E[X]E[Y]$, variances add |
| uncorrelated | $0$ | same moment identities, but dependence may remain |
| exact linear relation | $\rho=\pm1$ | the variable is determined by the other |
| jointly normal and uncorrelated | $0$ | independent (special case) |

**Interpretation and caution.** $\rho$ measures **linear** association only.

```mermaid
flowchart LR
    I["X, Y independent"] -- "always implies" --> U["Cov(X, Y) = 0<br/>uncorrelated"]
    U -. "does NOT imply<br/>(only linear dependence is excluded)" .-> I
    U --> V["Var(X + Y) = Var(X) + Var(Y)"]
    I --> P["E[XY] = E[X] E[Y]"]
```

*Figure 6. Independence implies zero covariance, but zero covariance does not imply independence.*

**Short example (counter-example).** $X$ uniform on $\{-1,0,1\}$ and $Y=X^2$. Then $E[X]=0$, $E[XY]=E[X^3]=0$, so $\operatorname{Cov}(X,Y)=0$, yet $Y$ is completely determined by $X$ (a nonlinear relationship).

**Practical relevance.** Portfolio risk, feature correlation and multicollinearity in regression, whitening and PCA.

### 2.6 Indicator random variables

**Definition.** The **indicator** of an event $A$ is $I_A=1$ if $A$ occurs and $0$ otherwise.

**Intuition.** It turns "did it happen?" into a number, so that counting becomes adding.

**Purpose and significance.** A count can be written as a **sum of indicators**, and linearity then gives its mean *without knowing its distribution and without any independence*.

**Detailed explanation and properties.**

- $E[I_A]=P(A)$ (the expectation of an indicator is a probability).
- $I_A^2=I_A$, so $\operatorname{Var}(I_A)=P(A)\big(1-P(A)\big)$.
- $I_AI_B=I_{A\cap B}$, so $E[I_AI_B]=P(A\cap B)$ and $\operatorname{Cov}(I_A,I_B)=P(A\cap B)-P(A)P(B)$.
- $I_{A^c}=1-I_A$.

**Types of use.** (i) Mean of a count (hearts in a hand, empty boxes); (ii) variance of a count, adding covariances of the pairs; (iii) deriving the binomial mean and variance from independent Bernoulli indicators.

**Short example.** Number of aces in a $5$-card hand: $X=\sum_{i=1}^5I_i$, $P(I_i=1)=\frac4{52}$ by symmetry, so $E[X]=\frac5{13}=0.385$ even though the indicators are dependent.

```mermaid
flowchart LR
    C["Count X"] --> D["Write X = I1 + I2 + ... + In"]
    D --> M["E[X] = sum of P(Ii = 1)<br/>no independence needed"]
    D --> V["Var X = sum Var(Ii)<br/>+ 2 sum Cov(Ii, Ij)"]
    V --> N["Covariances vanish<br/>only if indicators uncorrelated"]
```

*Figure 7. The indicator method. The mean needs only the individual probabilities; the variance needs the pairwise probabilities too.*

**Practical relevance.** Expected collisions in hashing, expected number of empty buckets, coupon collector bounds, and expected number of correct predictions of a classifier.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Expectation and variance of transformed random variables

- **Affine transformations:** $E[aX+b]=aE[X]+b$ and $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$.
- **Nonlinear transformations:** use LOTUS. $E[g(X)]=\sum g(x)p(x)$, and $\operatorname{Var}(g(X))=E[g(X)^2]-(E[g(X)])^2$. For $Y=X^2$: $E[Y]=E[X^2]$ and $E[Y^2]=E[X^4]$, so $\operatorname{Var}(Y)=E[X^4]-(E[X^2])^2$.
- **Sums:** $E[\sum X_i]=\sum E[X_i]$ always; variances add only for uncorrelated variables. For the mean of $n$ independent identically distributed variables, $\bar X=\frac1n\sum X_i$ has $E[\bar X]=\mu$ and $\operatorname{Var}(\bar X)=\sigma^2/n$, the basis of statistical inference (Part B).

### 3.2 General procedure for numerical problems

1. **From a PMF/PDF:** compute $E[X]=\sum xp(x)$ or $\int xf(x)dx$, then $E[X^2]$ (or $E[g(X)]$ by LOTUS) and $\operatorname{Var}=E[X^2]-\mu^2$.
2. **From a CDF:** differentiate to get the PDF (continuous) or read jumps as the PMF (discrete), *or* use the tail formula $E[X]=\int_0^\infty\big(1-F(x)\big)dx$ for $X\ge0$.
3. **Moments for shape:** compute raw moments up to $k=3$ or $4$ and convert to central moments.
4. **Counts:** write the count as a sum of indicators and apply linearity.
5. **Check:** $\operatorname{Var}\ge0$, $\lvert\rho\rvert\le1$, and the mean lies within the support.

### 3.3 Working mechanisms and assumptions

- The expectation is a linear operator on random variables that preserves order ($X\le Y\Rightarrow E[X]\le E[Y]$).
- Variance is *quadratic*, not linear, which is why it needs covariance terms for sums and scales as $a^2$.
- Sample means shrink the variance: $\operatorname{Var}(\bar X)=\sigma^2/n$ requires uncorrelated observations; positively correlated data reduce the benefit of averaging.

### 3.4 Special cases and boundary conditions

- Degenerate variable ($\sigma=0$): skewness, kurtosis and correlation are undefined (division by zero).
- Moments of a distribution may not exist (Cauchy: no mean; Pareto with a small shape: infinite variance).
- A variable bounded in $[a,b]$ has $\operatorname{Var}\le(b-a)^2/4$.
- The mean of a sum always exists if the individual means do; the variance of a sum exists if the individual variances do.

### 3.5 Advantages and limitations

| Summary | Advantage | Limitation |
|---|---|---|
| Mean | linear, easy to compute | not robust to outliers, may not exist |
| Variance | additive for uncorrelated variables | squares units, outlier-sensitive |
| Skewness, kurtosis | detect departures from normality | unstable in small samples |
| Correlation | unit-free, bounded | only linear association, sensitive to outliers |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Tail formula for the mean *(theorem with proof)*

**Statement.** If $X\ge0$, $E[X]=\int_0^\infty P(X>t)\,dt$ (and $E[X]=\sum_{k\ge0}P(X>k)$ in the integer case).

**Derivation (continuous).** $\int_0^\infty P(X>t)dt=\int_0^\infty\int_t^\infty f(x)\,dx\,dt$. Swap the order of integration over the region $0\le t<x$: $=\int_0^\infty f(x)\Big(\int_0^xdt\Big)dx=\int_0^\infty x f(x)\,dx=E[X]$. $\blacksquare$

**Use.** For $X\sim\text{Exp}(\lambda)$, $P(X>t)=e^{-\lambda t}$ so $E[X]=\int_0^\infty e^{-\lambda t}dt=\frac1\lambda$. For the geometric, $P(X>k)=(1-p)^k$ gives $E[X]=\sum_{k\ge0}(1-p)^k=\frac1p$.

### 4.2 Linearity of expectation *(theorem with proof)*

**Proof of the sum (discrete, joint PMF $p(x,y)$).**

$$E[X+Y]=\sum_{x,y}(x+y)p(x,y)=\sum_xx\sum_yp(x,y)+\sum_yy\sum_xp(x,y)=\sum_xx\,p_X(x)+\sum_yy\,p_Y(y).$$

The marginal PMFs appear after summing out the other variable, and no independence is used. For $aX+b$: $\sum(ax+b)p(x)=a\sum xp(x)+b\sum p(x)=aE[X]+b$. $\blacksquare$

### 4.3 Computational formula for the variance

**Derivation.** With $\mu=E[X]$ a constant,

$$\operatorname{Var}(X)=E[X^2-2\mu X+\mu^2]=E[X^2]-2\mu E[X]+\mu^2=E[X^2]-2\mu^2+\mu^2=E[X^2]-\mu^2.$$

The first step expands the square, the second uses linearity, the third uses $E[X]=\mu$. Since $\operatorname{Var}\ge0$, $E[X^2]\ge(E[X])^2$. $\blacksquare$

**Variance of a sum.** $\operatorname{Var}(X+Y)=E[(X-\mu_X+Y-\mu_Y)^2]=E[(X-\mu_X)^2]+E[(Y-\mu_Y)^2]+2E[(X-\mu_X)(Y-\mu_Y)]=\operatorname{Var}X+\operatorname{Var}Y+2\operatorname{Cov}(X,Y)$.

**Variance of the sample mean.** For uncorrelated $X_1,\dots,X_n$ with variance $\sigma^2$: $\operatorname{Var}(\bar X)=\frac1{n^2}\sum\operatorname{Var}(X_i)=\frac{n\sigma^2}{n^2}=\frac{\sigma^2}n$. The program of Section 5.4 confirms $4/n$ for exponential data with $\sigma^2=4$.

### 4.4 Means and variances of the standard distributions

- **Bernoulli($p$):** $E[X^2]=p$ (since $X^2=X$), so $\operatorname{Var}=p-p^2=p(1-p)$.
- **Binomial($n,p$):** $X=I_1+\dots+I_n$ with independent Bernoulli($p$) indicators, so $E[X]=np$ and $\operatorname{Var}(X)=np(1-p)$ (variances add for independent variables).
- **Poisson($\lambda$):** $E[X]=\sum_{k\ge1}k\,\frac{e^{-\lambda}\lambda^k}{k!}=\lambda\sum_{k\ge1}\frac{e^{-\lambda}\lambda^{k-1}}{(k-1)!}=\lambda$. For the second moment use $E[X(X-1)]=\sum_{k\ge2}k(k-1)\frac{e^{-\lambda}\lambda^k}{k!}=\lambda^2$, so $E[X^2]=\lambda^2+\lambda$ and $\operatorname{Var}=\lambda$ (mean equals variance).
- **Uniform($a,b$):** $E[X]=\frac{a+b}2$, $E[X^2]=\frac1{b-a}\int_a^bx^2dx=\frac{a^2+ab+b^2}3$, so $\operatorname{Var}=\frac{a^2+ab+b^2}3-\frac{(a+b)^2}4=\frac{(b-a)^2}{12}$.
- **Exponential($\lambda$):** $E[X]=\frac1\lambda$. Integrating by parts, $E[X^2]=\int_0^\infty x^2\lambda e^{-\lambda x}dx=\big[-x^2e^{-\lambda x}\big]_0^\infty+\int_0^\infty2xe^{-\lambda x}dx=\frac2\lambda E[X]=\frac2{\lambda^2}$, so $\operatorname{Var}=\frac2{\lambda^2}-\frac1{\lambda^2}=\frac1{\lambda^2}$.
- **Geometric($p$):** $E[X]=\frac1p$, $\operatorname{Var}=\frac{1-p}{p^2}$. **Normal($\mu,\sigma^2$):** the parameters are the mean and variance by construction ($E[Z]=0$ by symmetry and $\operatorname{Var}(Z)=1$ by integration by parts for $Z\sim N(0,1)$).

### 4.5 Moment conversions

**Derivation of $\mu_3$.** $E[(X-\mu)^3]=E[X^3-3\mu X^2+3\mu^2X-\mu^3]=\mu_3'-3\mu\mu_2'+3\mu^2\cdot\mu-\mu^3=\mu_3'-3\mu\mu_2'+2\mu^3$. The same expansion with $(X-\mu)^4$ gives $\mu_4$. For the exponential, $\mu_3'=6/\lambda^3$ and $\mu_4'=24/\lambda^4$ give skewness $2$ and kurtosis $9$ (excess $6$).

### 4.6 Bound on the correlation coefficient *(theorem with proof)*

Let $Z_X,Z_Y$ be the standardized variables (mean $0$, variance $1$), so $\rho=E[Z_XZ_Y]$. Then $0\le\operatorname{Var}(Z_X\pm Z_Y)=1+1\pm2\rho$, giving $-1\le\rho\le1$. Equality $\rho=\pm1$ forces $\operatorname{Var}(Z_X\mp Z_Y)=0$, i.e. $Z_Y=\pm Z_X$ with probability $1$, an exact linear relation. $\blacksquare$

### 4.7 Indicator calculations *(worked derivations)*

*Hypergeometric mean and variance.* Number of aces in a $5$-card hand: $E[X]=5\cdot\frac4{52}=\frac5{13}$. Each ordered pair has $P(I_i=I_j=1)=\frac4{52}\cdot\frac3{51}$, so $\operatorname{Cov}=\frac{4\cdot3}{52\cdot51}-\big(\frac4{52}\big)^2=-0.00366$ and
$$\operatorname{Var}(X)=5\cdot\tfrac4{52}\tfrac{48}{52}+20(-0.00366)=0.3550-0.0731=0.3272 .$$
The negative covariance reduces the variance relative to the binomial value $0.355$ (drawing without replacement makes the counts more regular).

*Matching problem.* $n$ people each pick a random hat; with $I_i=1$ if person $i$ gets their own hat, $P(I_i=1)=\frac1n$, so $E[X]=n\cdot\frac1n=1$ for every $n$. The variance is also $1$ for $n\ge2$: the diagonal terms give $n\cdot\frac1n\big(1-\frac1n\big)=1-\frac1n$, and each of the $n(n-1)$ ordered pairs has $P(I_i=I_j=1)=\frac1{n(n-1)}$, hence covariance $\frac1{n(n-1)}-\frac1{n^2}=\frac1{n^2(n-1)}$ and total covariance contribution $n(n-1)\cdot\frac1{n^2(n-1)}=\frac1n$. Adding, $\operatorname{Var}(X)=1-\frac1n+\frac1n=1$. (The enumeration of Section 5.3 shows mean $1$ and variance $1$ for $n=3,4,5$.)

*Binomial.* $X=\sum I_i$ with independent trials gives $E[X]=np$, $\operatorname{Var}(X)=np(1-p)$, the quickest derivation.

---

## 5. Executable Models (Python)

### 5.1 Moments of a discrete distribution

**Pseudocode.**

```text
E[g(X)] <- sum of g(x) * p(x) over the support
mean <- E[X];  var <- E[X^2] - mean^2
central_k <- E[(X - mean)^k];  skew <- central_3 / sd^3
kurtosis <- central_4 / var^2
for Y = g(X): apply the same sums with g(x) in place of x
Cov(X,Y) <- E[XY] - E[X] E[Y]
```

```python
import numpy as np

x = np.array([-1, 0, 1, 2.0])          # support of X
p = np.array([.2, .3, .4, .1])         # PMF, sums to 1
E = lambda g: float((g(x) * p).sum())  # LOTUS: sum of g(x) p(x)

mu = E(lambda v: v)                    # E[X]
m2, m3, m4 = (E(lambda v, k=k: v**k) for k in (2, 3, 4))
var = m2 - mu**2                       # E[X^2] - (E[X])^2
sd = var ** 0.5
print(mu, m2, round(var, 4), round(sd, 4))     # 0.4 1.0 0.84 0.9165

c3 = E(lambda v: (v - mu) ** 3)        # third central moment
c4 = E(lambda v: (v - mu) ** 4)
print(round(c3, 4), round(c3 / sd**3, 4), round(c4 / var**2, 4))
print(round(m3 - 3*mu*m2 + 2*mu**3, 4))        # same as c3

# transformed variables
print(round(3 * mu - 2, 4), round(9 * var, 4)) # E[3X-2], Var(3X-2)
y = x ** 2                             # Y = X^2
Ey = float((y * p).sum())
vy = float((y**2 * p).sum()) - Ey**2
cov = float((x * y * p).sum()) - mu * Ey       # Cov(X, Y)
print(Ey, round(vy, 4), round(cov, 4),
      round(cov / (sd * vy**.5), 4))

# a fair die: E[g(X)] versus g(E[X])
d = np.arange(1, 7)
print(d.mean(), round((d**2).mean(), 4), round(d.var(), 4))
print(round((1 / d).mean(), 4), round(1 / d.mean(), 4))
```

*Output:*

```text
0.4 1.0 0.84 0.9165
-0.072 -0.0935 2.102
-0.072
-0.8 7.56
1.0 1.2 0.6 0.5976
3.5 15.1667 2.9167
0.4083 0.2857
```

**Reading the output.** The mean is $0.4$ and the variance $0.84$; the two routes to the third central moment agree ($-0.072$); skewness $-0.0935$ and kurtosis $2.102$. For $Y=X^2$ the covariance is $0.6$ and $\rho=0.5976$. The last two lines are for a fair die: $E[X^2]=15.17$ exceeds $(E[X])^2=12.25$, and $E[1/X]=0.4083$ exceeds $1/E[X]=0.2857$ (a convex function lies above its tangent, so $E[g(X)]\ge g(E[X])$ for convex $g$: Jensen's inequality, *supplementary*).

**Complexity.** One pass over the support: $O(m)$ for $m$ values. **Edge cases:** the PMF must sum to $1$; a degenerate distribution gives $\sigma=0$ and a division by zero in skewness.

### 5.2 Continuous distributions, the tail formula and non-existence

**Pseudocode.**

```text
integrate g over [a,b] with the midpoint rule (m cells)
moments of Exp(lam): integrate x^k f(x) for k = 1..4
tail formula: integrate P(X > t) and compare with E[X]
Poisson: sum k pm(k) and k(k-1) pm(k)
Cauchy: print the running mean of a growing sample
```

```python
import math
import numpy as np

def integrate(g, a, b, m=400_000):
    x = a + (np.arange(m) + 0.5) * (b - a) / m
    return float(g(x).sum() * (b - a) / m)

# 1. moments of an Exp(lam) by numerical integration
lam = 0.5
f = lambda x: lam * np.exp(-lam * x)
m1 = integrate(lambda x: x * f(x), 0, 60)
m2 = integrate(lambda x: x**2 * f(x), 0, 60)
m3 = integrate(lambda x: x**3 * f(x), 0, 60)
m4 = integrate(lambda x: x**4 * f(x), 0, 60)
var = m2 - m1**2
c3 = m3 - 3 * m1 * m2 + 2 * m1**3
c4 = m4 - 4 * m1 * m3 + 6 * m1**2 * m2 - 3 * m1**4
print(round(m1, 4), round(var, 4))             # 1/lam, 1/lam^2
print(round(c3 / var**1.5, 3), round(c4 / var**2 - 3, 3))

# 2. tail formula E[X] = integral of P(X > t) dt
print(round(integrate(lambda t: np.exp(-lam * t), 0, 60), 4))
print(round(sum(0.8 ** k for k in range(500)), 4))

# 3. Poisson: E[X] and E[X(X-1)] by summation
L = 3.0
pm = lambda k: math.exp(-L) * L**k / math.factorial(k)
ks = range(0, 80)
e1 = sum(k * pm(k) for k in ks)
e2 = sum(k * (k - 1) * pm(k) for k in ks)
print(round(e1, 4), round(e2, 4), round(e1 + e2 - e1**2, 4))

# 4. Uniform(2, 8): E[X], Var(X) against (b-a)^2/12
a, b = 2.0, 8.0
u1 = integrate(lambda x: x / (b - a), a, b)
u2 = integrate(lambda x: x**2 / (b - a), a, b)
print(round(u1, 4), round(u2 - u1**2, 4), (b - a) ** 2 / 12)

# 5. Cauchy: the running mean never settles (no mean exists)
rng = np.random.default_rng(3)
c = rng.standard_cauchy(1_000_000)
n = (10**2, 10**3, 10**4, 10**5, 10**6)
print([round(float(c[:k].mean()), 2) for k in n])
e = rng.exponential(2.0, 1_000_000)
print([round(float(e[:k].mean()), 3) for k in n])
```

*Output:*

```text
2.0 4.0
2.0 6.0
2.0
5.0
3.0 9.0 3.0
5.0 3.0 3.0
[-0.05, 8.23, 0.0, -1.85, -0.43]
[1.978, 1.995, 2.021, 2.0, 2.002]
```

**Reading the output.** For $\lambda=0.5$: mean $2.0$, variance $4.0$, skewness $2.0$, excess kurtosis $6.0$; the tail formula gives the same mean $2.0$, and the geometric series with $p=0.2$ gives $5.0=1/p$. The Poisson($3$) sums give $E[X]=3$, $E[X(X-1)]=9=\lambda^2$ and variance $3$. For Uniform$(2,8)$: mean $5$, variance $3=36/12$. The last two lines contrast the running mean of Cauchy data (it wanders: $-0.05,8.23,0.0,-1.85,-0.43$) with exponential data (it settles at $2$): the Cauchy mean does not exist, so no law of large numbers applies.

**Complexity.** $O(m)$ per integral. **Edge cases:** truncating the infinite integrals at $60$ is safe only because the exponential tail is negligible there; heavy tails need analytical treatment.

### 5.3 Indicator variables by enumeration and simulation

**Pseudocode.**

```text
matching: for every permutation q of n items,
          fixed points <- number of i with q[i] = i;  mean, var
aces: E <- 5 * 4/52;  Var <- 5 p(1-p) + 20 (P(Ii=Ij=1) - p^2)
empty boxes: E <- n (1 - 1/n)^n;  compare with simulation
exactly-one boxes: E <- m * n (1/m) (1 - 1/m)^(n-1)
```

```python
import numpy as np
from itertools import permutations
from fractions import Fraction as Fr

# Matching problem: fixed points of a random permutation
for n in (3, 4, 5):
    fp = [sum(i == s for i, s in enumerate(q))
          for q in permutations(range(n))]
    print(n, np.mean(fp), np.var(fp))          # mean 1, variance 1

# Aces in a 5-card hand: X = I_1 + ... + I_5, P(I_i = 1) = 4/52
pa = Fr(4, 52)
print(5 * pa, float(5 * pa))                   # E[X] = 5/13
pab = Fr(4, 52) * Fr(3, 51)                    # P(I_i = I_j = 1)
var = 5 * pa * (1 - pa) + 20 * (pab - pa**2)   # 20 ordered pairs
print(round(float(var), 4))                    # 0.3272

# Empty boxes when n balls go into n boxes
rng = np.random.default_rng(5)
for n in (3, 10, 100):
    exact = n * (1 - 1 / n) ** n
    sim = np.mean([n - len(set(rng.integers(0, n, n)))
                   for _ in range(40000)])
    print(n, round(exact, 3), round(float(sim), 3))
print("limit n / e:", round(1 / np.e, 4))

# Boxes holding exactly one ball: n balls, m boxes
n, m = 5, 4
pone = n * (1 / m) * (1 - 1 / m) ** (n - 1)
sim = np.mean([sum(np.bincount(rng.integers(0, m, n),
                               minlength=m) == 1)
               for _ in range(40000)])
print(round(m * pone, 4), round(float(sim), 3))
```

*Output:*

```text
3 1.0 1.0
4 1.0 1.0
5 1.0 1.0
5/13 0.38461538461538464
0.3272
3 0.889 0.892
10 3.487 3.477
100 36.603 36.6
limit n / e: 0.3679
1.582 1.581
```

**Reading the output.** The matching variable has mean $1$ and variance $1$ for each $n$. The ace calculation gives $E=5/13$ and $\operatorname{Var}=0.3272$. The expected number of empty boxes is $0.889$ for $n=3$, $3.487$ for $n=10$ and $36.6$ for $n=100$, always about $n/e$ (the limit fraction $0.3679$); simulation agrees. For $5$ balls in $4$ boxes the expected number of boxes with exactly one ball is $1.582$ (exact) and $1.581$ (simulated).

**Complexity.** Enumeration is $O(n!\cdot n)$, so it is used only for small $n$; the formulas are $O(1)$. **Edge cases:** the indicator method gives the mean for any dependence, but the variance formula needs the pairwise probabilities.

### 5.4 Covariance, correlation, portfolios and the sample mean

**Pseudocode.**

```text
Cov(X,Y) <- E[XY] - E[X] E[Y];  rho <- Cov / (sd_X sd_Y)
portfolio: Var <- w^2 s1^2 + w^2 s2^2 + 2 w^2 rho s1 s2
sample mean: simulate many size-n samples, compare Var of
             the sample means with sigma^2 / n
Var(X+Y): compare simulation with Var X + Var Y + 2 Cov
```

```python
import numpy as np

# 1. uncorrelated but dependent: X uniform on {-1, 0, 1}, Y = X^2
x = np.array([-1.0, 0.0, 1.0])
p = np.full(3, 1 / 3)
y = x**2
cov = (x * y * p).sum() - (x * p).sum() * (y * p).sum()
print("Cov(X, X^2) =", round(float(cov), 4))

# 2. covariance, correlation of a linear relation Z = -2X + 1
z = -2 * x + 1
vz = (z**2 * p).sum() - (z * p).sum() ** 2
vx = (x**2 * p).sum()
cxz = (x * z * p).sum() - (x * p).sum() * (z * p).sum()
print(round(float(cxz), 4), round(float(cxz / np.sqrt(vx * vz)), 4))

# 3. portfolio of two assets: weights 1/2, sigma 0.20 and 0.30
s1, s2, w = 0.20, 0.30, 0.5
for r in (1.0, 0.5, 0.0, -1.0):
    v = w**2 * s1**2 + w**2 * s2**2 + 2 * w * w * r * s1 * s2
    print(f"rho {r:4.1f}: variance {v:.4f} sd {v**.5:.4f}")

# 4. Var(sample mean) = sigma^2 / n, by simulation
rng = np.random.default_rng(2)
for n in (1, 4, 25, 100):
    xb = rng.exponential(2.0, (50000, n)).mean(axis=1)
    print(n, round(float(xb.mean()), 3), round(float(xb.var()), 4),
          round(4.0 / n, 4))

# 5. Var(X + Y) with correlated normals, rho = 0.6
cv = [[1.0, 0.6], [0.6, 4.0]]     # Cov(X, Y) = 0.6
s = rng.multivariate_normal([0, 0], cv, 400000)
print(round(float(np.var(s[:, 0] + s[:, 1])), 3), 1 + 4 + 2 * 0.6)
print(round(float(np.corrcoef(s.T)[0, 1]), 3))
```

*Output:*

```text
Cov(X, X^2) = 0.0
-1.3333 -1.0
rho  1.0: variance 0.0625 sd 0.2500
rho  0.5: variance 0.0475 sd 0.2179
rho  0.0: variance 0.0325 sd 0.1803
rho -1.0: variance 0.0025 sd 0.0500
1 1.993 3.9763 4.0
4 2.003 1.0121 1.0
25 2.0 0.1608 0.16
100 2.001 0.0401 0.04
6.191 6.2
0.299
```

**Reading the output.** $X$ and $X^2$ are uncorrelated (covariance $0$) although one determines the other. The linear relation $Z=-2X+1$ has $\rho=-1$. Portfolio standard deviation falls from $0.25$ ($\rho=1$) to $0.2179$ ($\rho=0.5$), $0.1803$ ($\rho=0$) and $0.05$ ($\rho=-1$). The variance of the sample mean of exponential data ($\sigma^2=4$) is $3.98,1.01,0.161,0.040$ for $n=1,4,25,100$, against the theoretical $4/n$. For correlated normals with $\operatorname{Cov}=0.6$ the simulated $\operatorname{Var}(X+Y)=6.19$ matches $1+4+2(0.6)=6.2$ and the sample correlation is $0.299$ (theory $0.6/2=0.3$).

**Complexity.** $O(N)$ for $N$ simulated values. **Edge cases:** the sample variance formula needs at least two observations; correlation requires non-zero standard deviations.

---

## 6. Worked Examples and Problem Solving

### 6.1 Moments, transformations and correlation for a discrete variable

**Problem.** The random variable $X$ has PMF

| $x$ | $-1$ | $0$ | $1$ | $2$ |
|---|---|---|---|---|
| $p(x)$ | $0.2$ | $0.3$ | $0.4$ | $0.1$ |

(a) Compute $E[X]$, $E[X^2]$, $\operatorname{Var}(X)$ and $\sigma_X$. (b) Find $E[3X-2]$ and $\operatorname{Var}(3X-2)$. (c) Compute the raw moments $E[X^3]$, $E[X^4]$ and the third central moment and skewness. (d) For $Y=X^2$ find the PMF of $Y$, $E[Y]$, $\operatorname{Var}(Y)$, $\operatorname{Cov}(X,Y)$ and $\rho_{XY}$.

**Given.** The PMF above (it sums to $1$).

**Approach.** Use LOTUS with the PMF for every moment, the computational formula for variances, linearity and the scaling rule for (b), and $E[XY]=E[X\cdot X^2]=E[X^3]$ for the covariance in (d).

**(a)** $E[X]=(-1)(0.2)+0(0.3)+1(0.4)+2(0.1)=-0.2+0+0.4+0.2=\mathbf{0.4}$. $E[X^2]=1(0.2)+0+1(0.4)+4(0.1)=0.2+0.4+0.4=\mathbf{1.0}$. $\operatorname{Var}(X)=1.0-0.4^2=\mathbf{0.84}$, $\sigma_X=\sqrt{0.84}=0.9165$.

**(b)** By linearity $E[3X-2]=3(0.4)-2=\mathbf{-0.8}$. By scaling $\operatorname{Var}(3X-2)=3^2(0.84)=\mathbf{7.56}$ (the shift $-2$ has no effect).

**(c)** $E[X^3]=(-1)(0.2)+0+1(0.4)+8(0.1)=1.0$ and $E[X^4]=0.2+0+0.4+16(0.1)=2.2$. Third central moment:
$$\mu_3=E[X^3]-3\mu E[X^2]+2\mu^3=1.0-3(0.4)(1.0)+2(0.064)=1.0-1.2+0.128=-0.072 .$$
Skewness $\gamma_1=\dfrac{-0.072}{0.84^{3/2}}=\dfrac{-0.072}{0.7699}=-0.094$ (nearly symmetric, a very slight left skew). Kurtosis $=\mu_4/\sigma^4=2.10$, i.e. excess kurtosis $-0.90$ (lighter tails than a normal distribution, as expected for a variable on four points).

**(d)** $Y=X^2$ takes the values $0$ (from $x=0$), $1$ (from $x=\pm1$) and $4$ (from $x=2$): $P(Y=0)=0.3$, $P(Y=1)=0.2+0.4=0.6$, $P(Y=4)=0.1$. $E[Y]=0.6+0.4=1.0$ (equals $E[X^2]$ as it must). $E[Y^2]=E[X^4]=2.2$, so $\operatorname{Var}(Y)=2.2-1.0=1.2$. Covariance: $E[XY]=E[X^3]=1.0$, so $\operatorname{Cov}(X,Y)=1.0-(0.4)(1.0)=\mathbf{0.6}$, and
$$\rho_{XY}=\frac{0.6}{0.9165\times1.0954}=\mathbf{0.598},$$
where $\sigma_Y=\sqrt{1.2}=1.0954$.

**Interpretation.** The mean $0.4$ is the balance point of the PMF; the variance $0.84$ quantifies the spread; the negligible skewness reflects the near-symmetric mass. $X$ and $Y=X^2$ are strongly dependent (one determines the other), yet $\rho$ is only $0.6$, which illustrates that correlation captures only the linear part of dependence. The program of Section 5.1 reproduces every number.

### 6.2 Moments of a continuous variable from its CDF

**Problem.** A waiting time $X$ (hours, $0\le X\le1$) has CDF $F(x)=1-(1-x)^2$ on $[0,1]$. Find the PDF, $E[X]$ in two ways, $\operatorname{Var}(X)$, and the mean and variance of the cost $C=2X+1$.

**Given.** $F(x)=1-(1-x)^2$ on $[0,1]$, $F=0$ below $0$, $F=1$ above $1$.

**Approach.** Differentiate for the density; use both the definition and the tail formula for the mean; then the computational formula.

**Solution.** $f(x)=F'(x)=2(1-x)$ on $[0,1]$. Density route: $E[X]=\int_0^1x\cdot2(1-x)dx=2(\frac12-\frac13)=\frac13$. Tail route: $P(X>x)=(1-x)^2$, so $E[X]=\int_0^1(1-x)^2dx=\frac13$. $E[X^2]=\int_0^1x^2\cdot2(1-x)dx=2(\frac13-\frac14)=\frac16$, so $\operatorname{Var}(X)=\frac16-\frac19=\frac1{18}=0.0556$. For $C=2X+1$: $E[C]=\frac53$ and $\operatorname{Var}(C)=4\cdot\frac1{18}=\frac29$.

**Interpretation.** The two routes agree, as Section 4.1 guarantees; the tail route needs no density. The program of Section 10 (Question 1) confirms the numbers by numerical integration.

### 6.3 Indicators: expected number of empty boxes

**Problem.** $n$ balls are placed independently and uniformly into $n$ boxes. Find the expected number of empty boxes and its limit.

**Approach.** Let $I_j=1$ if box $j$ is empty, so $\#\text{empty}=\sum_jI_j$. The indicators are dependent (if one box is empty the others receive more balls) but linearity ignores this.

**Solution.** $P(I_j=1)=(1-\frac1n)^n$ because each ball must avoid box $j$. Hence $E[\#\text{empty}]=n(1-\frac1n)^n$: $0.889$ for $n=3$, $3.487$ for $n=10$, $36.6$ for $n=100$ (Section 5.3), tending to $n/e$.

**Interpretation.** Even with as many boxes as balls, a fraction $e^{-1}\approx37\%$ stays empty: hash tables always have collisions and empty slots.

### 6.4 Diversification: variance of a portfolio

**Problem.** Two assets have return standard deviations $0.20$ and $0.30$. Half the money goes into each. Find the portfolio standard deviation when the correlation is $1$, $0.5$ and $-1$.

**Approach.** Use $\operatorname{Var}(wX+(1-w)Y)=w^2\sigma_1^2+(1-w)^2\sigma_2^2+2w(1-w)\rho\sigma_1\sigma_2$ with $w=\frac12$.

**Solution.** $\frac14(0.04)+\frac14(0.09)=0.0325$ and $2\cdot\frac14\cdot\rho\cdot0.06=0.03\rho$. So the variance is $0.0625,0.0475,0.0025$ and the standard deviations are $0.25,0.218,0.05$.

**Interpretation.** Perfectly correlated assets give no benefit; the lower the correlation, the more variance cancels. The covariance term is the entire effect.

---

## 7. Comparative Analysis

### 7.1 Measures of centre, spread and shape

| Measure | Formula | Sensitive to outliers | Units | Note |
|---|---|---|---|---|
| Mean | $E[X]$ | yes | same as $X$ | balance point |
| Median | $F^{-1}(0.5)$ | no | same as $X$ | equals mean for symmetric distributions |
| Variance | $E[(X-\mu)^2]$ | yes | squared | additive for uncorrelated sums |
| Standard deviation | $\sqrt{\operatorname{Var}}$ | yes | same as $X$ | interpretable spread |
| Skewness | $\mu_3/\sigma^3$ | very | none | sign gives direction of tail |
| Kurtosis | $\mu_4/\sigma^4$ | extremely | none | $3$ for the normal |

### 7.2 Independent, uncorrelated, and linearly related

| Property | Independent | Uncorrelated | $\lvert\rho\rvert=1$ |
|---|---|---|---|
| $\operatorname{Cov}(X,Y)$ | $0$ | $0$ | $\pm\sigma_X\sigma_Y$ |
| $E[XY]=E[X]E[Y]$ | yes | yes | no |
| $\operatorname{Var}(X+Y)$ | sum | sum | $(\sigma_X\pm\sigma_Y)^2$ |
| Implies the other? | implies uncorrelated | does not imply independent | implies dependent |

### 7.3 Expectation versus variance operations

| Operation | Mean | Variance |
|---|---|---|
| $aX+b$ | $aE[X]+b$ | $a^2\operatorname{Var}(X)$ |
| $X+Y$ | $E[X]+E[Y]$ always | adds only if uncorrelated |
| $XY$ | product only if uncorrelated | no simple rule |
| $g(X)$ | $\sum g(x)p(x)$, not $g(E[X])$ | $E[g^2]-(E[g])^2$ |
| $\bar X$ of $n$ i.i.d. | $\mu$ | $\sigma^2/n$ |

---

## 8. Real-World Applications and Case Studies

- **Finance.** Expected return and standard deviation of return define risk-return trade-offs; the covariance matrix drives portfolio optimization (Section 6.4); skewness and kurtosis of returns show crash risk that a normal model hides.
- **Machine learning.** The mean squared error of a predictor decomposes as variance plus squared bias; the expected loss is the training objective; the covariance matrix of features is the input of PCA and of Gaussian models.
- **Quality and measurement.** The standard deviation of a measurement is its precision, and $\sigma/\sqrt n$ is the precision of an average of $n$ readings (Section 5.4).
- **Algorithm analysis.** The expected number of comparisons or collisions is computed with indicators (Sections 6.3 and 2.6), for example the expected number of empty hash slots.
- **Insurance and queueing.** Expected payout, expected waiting time, and the variance that determines the safety reserve.

*Case study: why the mean of a heavy-tailed quantity can mislead (supplementary).* The sample mean of Cauchy data does not settle as the sample grows (Section 5.2). In practice, quantities such as insurance claims or file sizes have such heavy tails that the sample mean is dominated by a few giant values; medians or trimmed means are reported instead.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Using $E[g(X)]=g(E[X])$. In general $E[X^2]\ne(E[X])^2$; the difference is $\operatorname{Var}(X)\ge0$. For example for the die, $E[X^2]=15.17$ while $(E[X])^2=12.25$. To get $E[g(X)]$, apply LOTUS with the distribution of $X$.

> **Watch Out:** Adding variances without independence, or scaling variances like means. $\operatorname{Var}(X+Y)=\operatorname{Var}(X)+\operatorname{Var}(Y)$ needs zero covariance; $\operatorname{Var}(X-Y)=\operatorname{Var}(X)+\operatorname{Var}(Y)-2\operatorname{Cov}(X,Y)$ (variances still add, with a plus, for independent variables); and $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$, never $a\operatorname{Var}(X)$ or $a^2\operatorname{Var}(X)+b$.

> **Watch Out:** Reading $\rho=0$ as independence. Zero correlation only rules out *linear* dependence: $X$ uniform on $\{-1,0,1\}$ and $Y=X^2$ are perfectly dependent with $\rho=0$. Conversely, independence does imply $\rho=0$. Also remember $E[XY]=E[X]E[Y]$ requires uncorrelated variables, whereas $E[X+Y]=E[X]+E[Y]$ always holds.

> **Watch Out:** Assuming every mean exists. The Cauchy distribution is symmetric about $0$ yet has no mean, and the running average of its samples never converges (Section 5.2). A symmetric density does not guarantee an expectation; absolute convergence is the condition.

> **Watch Out:** Forgetting that the second formula for the variance subtracts the *square of the mean*, not the mean of the squares of the deviations: $\operatorname{Var}=E[X^2]-\mu^2$, not $E[X^2]-\mu$. A negative result signals an arithmetic error because a variance cannot be negative.

> **Watch Out:** Believing that indicators must be independent for linearity. Linearity of expectation holds for dependent indicators (aces in a hand, empty boxes). Independence matters only when you add *variances*, where the covariance terms must be included.

> **Watch Out:** Quoting correlation as if it measured strength of any relationship. $\rho$ is zero for a perfect parabola and is distorted by outliers; always plot the data and quote the correlation together with the scatter.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (continuous variable from a CDF).** A waiting time $X$ (in hours, $0\le X\le1$) has CDF $F(x)=1-(1-x)^2$ on $[0,1]$ ($F=0$ for $x<0$, $F=1$ for $x>1$). (a) Find the PDF. (b) Compute $E[X]$ in two ways (density and tail formula). (c) Find $E[X^2]$, $\operatorname{Var}(X)$ and $\sigma_X$. (d) For the cost $C=2X+1$ find $E[C]$ and $\operatorname{Var}(C)$.

*Solution.* (a) $f(x)=F'(x)=2(1-x)$ on $[0,1]$ (a decreasing "triangular" density; it integrates to $1$ since $F(1)=1$).

(b) By the density: $E[X]=\int_0^1x\cdot2(1-x)dx=2\big(\frac12-\frac13\big)=\frac13$. By the tail formula: $P(X>x)=1-F(x)=(1-x)^2$, so $E[X]=\int_0^1(1-x)^2dx=\frac13$. Both agree.

(c) $E[X^2]=\int_0^1x^2\cdot2(1-x)dx=2\big(\frac13-\frac14\big)=\frac16$. $\operatorname{Var}(X)=\frac16-\frac19=\frac1{18}=0.0556$, $\sigma_X=0.2357$.

(d) $E[C]=2\cdot\frac13+1=\frac53=1.667$; $\operatorname{Var}(C)=4\cdot\frac1{18}=\frac29=0.222$. The code below confirms these by numerical integration, together with $E[X]=1.5$, $\operatorname{Var}=0.15$ for the density $\frac38x^2$ on $[0,2]$ used in Topic 2.

```python
import numpy as np

m = 200_000                                    # midpoint rule cells
def integrate(g, a, b):
    x = a + (np.arange(m) + 0.5) * (b - a) / m
    return float(g(x).sum() * (b - a) / m)

f = lambda x: 3 * x**2 / 8                     # pdf on [0, 2]
mean = integrate(lambda x: x * f(x), 0, 2)
ex2 = integrate(lambda x: x**2 * f(x), 0, 2)
print(round(mean, 4), round(ex2, 4), round(ex2 - mean**2, 4))

# Triangular pdf 2(1-x) on [0,1]: tail formula E[X] = int P(X>x) dx
tail = integrate(lambda x: (1 - x) ** 2, 0, 1)  # P(X > x) = (1-x)^2
direct = integrate(lambda x: x * 2 * (1 - x), 0, 1)
print(round(tail, 4), round(direct, 4))         # both 1/3
ex2 = integrate(lambda x: x**2 * 2 * (1 - x), 0, 1)
print(round(ex2 - direct**2, 4))                # 1/18 = 0.0556
```

*Output:*

```text
1.5 2.4 0.15
0.3333 0.3333
0.0556
```

**Question 2 (indicator variables).** (a) A $5$-card hand is dealt from a standard deck. Find the expected number of hearts and the expected number of ace-or-king cards. (b) In the matching problem with $n=3$ people, list all $6$ permutations and compute the mean and variance of the number of people receiving their own hat. (c) $n$ balls are placed independently and uniformly into $n$ boxes; find the expected number of empty boxes and evaluate it for $n=3$ and as $n\to\infty$.

*Solution.* (a) Hearts: $X=\sum_{i=1}^5I_i$, $P(I_i=1)=\frac{13}{52}=\frac14$, so $E[X]=\frac54=1.25$. Ace-or-king: $8$ of $52$ cards, $E=5\cdot\frac8{52}=\frac{10}{13}=0.769$. No independence is needed.

(b) Fixed points of the permutations of $(1,2,3)$: identity $(1,2,3)$: $3$; $(1,3,2)$: $1$; $(2,1,3)$: $1$; $(3,2,1)$: $1$; $(2,3,1)$: $0$; $(3,1,2)$: $0$. So $E[X]=\frac{3+1+1+1+0+0}6=1$, $E[X^2]=\frac{9+1+1+1}6=2$, $\operatorname{Var}=2-1=1$, in agreement with the indicator result $E[X]=1$ (the program of Section 5.3 enumerates $n=3,4,5$).

(c) Let $I_j=1$ if box $j$ is empty. $P(I_j=1)=\big(1-\frac1n\big)^n$ because each of the $n$ balls must avoid the box. Hence $E[\#\text{empty}]=n\big(1-\frac1n\big)^n$. For $n=3$: $3\big(\frac23\big)^3=3\cdot\frac8{27}=\frac89=0.889$. As $n\to\infty$, $(1-\frac1n)^n\to e^{-1}$ so about $36.8\%$ of the boxes remain empty (a classic hashing result).

**Question 3 (covariance, correlation and portfolio variance).** (a) Let $X$ be uniform on $\{-1,0,1\}$. Find $\operatorname{Var}(X)$, and $\operatorname{Cov}(X,Y)$ and $\rho$ for $Y=X^2$ and for $Z=-2X+1$. (b) Two assets have return standard deviations $\sigma_1=0.20$ and $\sigma_2=0.30$ and correlation $\rho=0.5$. Find the variance and standard deviation of a portfolio with half the money in each, and compare it with the case $\rho=1$ and $\rho=-1$.

*Solution.* (a) $E[X]=0$, $E[X^2]=\frac23$, so $\operatorname{Var}(X)=\frac23$. For $Y=X^2$: $E[Y]=\frac23$, $E[XY]=E[X^3]=0$, so $\operatorname{Cov}=0-0\cdot\frac23=0$ and $\rho=0$, although $Y$ is a function of $X$ (uncorrelated but dependent). For $Z=-2X+1$: $\operatorname{Cov}(X,Z)=-2\operatorname{Var}(X)=-\frac43$, $\operatorname{Var}(Z)=4\cdot\frac23=\frac83$, so $\rho=\frac{-4/3}{\sqrt{(2/3)(8/3)}}=\frac{-4/3}{4/3}=-1$: an exact decreasing linear relation.

(b) With weights $\frac12,\frac12$: $\operatorname{Var}=\frac14\sigma_1^2+\frac14\sigma_2^2+2\cdot\frac14\rho\sigma_1\sigma_2=0.01+0.0225+0.5(0.5)(0.06)=0.01+0.0225+0.015=0.0475$, so the standard deviation is $\sqrt{0.0475}=0.218$. For $\rho=1$: $0.01+0.0225+0.03=0.0625$, $\sigma=0.25$ (no diversification benefit, the average of the two standard deviations). For $\rho=-1$: $0.01+0.0225-0.03=0.0025$, $\sigma=0.05$. The lower the correlation, the larger the variance reduction from diversification, which is the covariance term at work. (Section 5.4 prints these values.)

**Question 4 (fair die: $E[g(X)]$ against $g(E[X])$).** A fair die is rolled. Compute $E[X]$, $E[X^2]$, $\operatorname{Var}(X)$, and compare $E[1/X]$ with $1/E[X]$.

*Solution.* $E[X]=3.5$, $E[X^2]=\frac{91}6=15.167$, $\operatorname{Var}(X)=15.167-12.25=\frac{35}{12}=2.917$. $E[1/X]=\frac16\big(1+\frac12+\frac13+\frac14+\frac15+\frac16\big)=\frac{2.45}6=0.4083$, whereas $1/E[X]=0.2857$. They differ: the mean of a function is not the function of the mean. Here $E[1/X]>1/E[X]$ because $g(x)=1/x$ is convex (Jensen's inequality). Section 5.1 prints all four numbers.

**Question 5 (proof: variance of a sum and of the sample mean).** Prove $\operatorname{Var}(X+Y)=\operatorname{Var}X+\operatorname{Var}Y+2\operatorname{Cov}(X,Y)$ and deduce $\operatorname{Var}(\bar X)=\sigma^2/n$ for uncorrelated variables with common variance $\sigma^2$.

*Solution.* Let $X'=X-\mu_X$ and $Y'=Y-\mu_Y$ (mean $0$). Then $\operatorname{Var}(X+Y)=E[(X'+Y')^2]=E[X'^2]+2E[X'Y']+E[Y'^2]=\operatorname{Var}X+2\operatorname{Cov}(X,Y)+\operatorname{Var}Y$. By induction, $\operatorname{Var}(\sum X_i)=\sum\operatorname{Var}X_i+2\sum_{i<j}\operatorname{Cov}(X_i,X_j)$. If the covariances are zero and each variance is $\sigma^2$, $\operatorname{Var}(\sum X_i)=n\sigma^2$, and $\operatorname{Var}(\bar X)=\operatorname{Var}\big(\frac1n\sum X_i\big)=\frac1{n^2}n\sigma^2=\frac{\sigma^2}n$. $\blacksquare$ For $\sigma^2=4$ and $n=25$ this gives $0.16$, and the simulation of Section 5.4 gives $0.1608$.

**Question 6 (Poisson mean and variance by summation).** Compute $E[X]$, $E[X(X-1)]$ and $\operatorname{Var}(X)$ for $X\sim\text{Poisson}(3)$.

*Solution.* $E[X]=\lambda=3$; $E[X(X-1)]=\lambda^2=9$ (the terms $k(k-1)\frac{e^{-\lambda}\lambda^k}{k!}=\lambda^2\frac{e^{-\lambda}\lambda^{k-2}}{(k-2)!}$ sum to $\lambda^2$); therefore $E[X^2]=9+3=12$ and $\operatorname{Var}(X)=12-9=3=\lambda$. The direct summation in Section 5.2 prints $3.0$, $9.0$ and $3.0$.

**Question 7 (correlated sum).** $X$ and $Y$ have variances $1$ and $4$ and covariance $0.6$. Find $\rho$, $\operatorname{Var}(X+Y)$ and $\operatorname{Var}(X-Y)$.

*Solution.* $\rho=\frac{0.6}{1\cdot2}=0.3$. $\operatorname{Var}(X+Y)=1+4+2(0.6)=6.2$ and $\operatorname{Var}(X-Y)=1+4-1.2=3.8$. A positive covariance inflates the variance of the sum and shrinks that of the difference. The simulation of Section 5.4 gives $6.19$ and $\rho=0.299$.

**Question 8 (a distribution whose mean does not exist).** Explain why the Cauchy density $f(x)=\frac1{\pi(1+x^2)}$ has no mean, although it is symmetric about $0$.

*Solution.* $E\lvert X\rvert=2\int_0^\infty\frac{x}{\pi(1+x^2)}dx=\frac1\pi\big[\ln(1+x^2)\big]_0^\infty=\infty$, so the integral for $E[X]$ is not absolutely convergent and the expectation is undefined (the symmetric "cancellation" $\infty-\infty$ is meaningless). Consequently the law of large numbers does not apply, and the running mean in Section 5.2 keeps jumping. The sample median, by contrast, converges to $0$.

---

## 11. Independent Practice Questions

1. Starting from the definition, prove that $\operatorname{Var}(X)=E[X^2]-(E[X])^2$ and $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$. Then derive the mean and variance of the exponential($\lambda$) distribution using integration by parts, and verify your result for the mean with the tail formula and for both moments with the moment generating function $\lambda/(\lambda-t)$.

2. A random variable $X$ has PMF $p(x)=\frac{x}{10}$ for $x=1,2,3,4$. (a) Find $E[X]$, $E[X^2]$, $\operatorname{Var}(X)$, and the skewness. (b) Find $E[g(X)]$ for $g(x)=\frac1x$ and compare it with $g(E[X])$; state the relationship between them. (c) Let $Y=(X-2)^2$; find the PMF of $Y$, $E[Y]$, and $\operatorname{Cov}(X,Y)$ and $\rho_{XY}$. (d) The random variable $W$ has density $f(x)=6x(1-x)$ on $[0,1]$; find its mean, variance and median.

3. Each of $n$ distinct letters is placed uniformly at random into one of $n$ distinct addressed envelopes (one letter per envelope). Using indicator variables, find the expected number of correctly addressed letters, and the variance of that number (include the covariance terms). Then, for $n$ balls dropped independently and uniformly into $m$ boxes, find the expected number of boxes containing exactly one ball, and discuss whether the indicators for different boxes are independent.

4. Show that the moment generating function of a Bernoulli($p$) variable is $M(t)=1-p+pe^t$ and use independence to write the MGF of a Binomial($n,p$) variable. Differentiate it to obtain the mean and variance, and compute the third central moment and the skewness of a Binomial($10,0.2$) variable. State when the skewness is positive, negative or zero as a function of $p$.

5. Two fair dice are rolled. Let $M$ be the larger and $L$ the smaller of the two scores. Find $E[M]$, $E[L]$, $\operatorname{Var}(M)$ and $\operatorname{Cov}(M,L)$, and the correlation coefficient. Explain why $M+L$ has a simpler variance than $M$ and $L$ individually.

---

## 12. Quick Revision Sheet

**Expectation**

| Item | Formula |
|---|---|
| Discrete / continuous | $E[X]=\sum xp(x)$ ; $E[X]=\int xf(x)dx$ (absolute convergence needed) |
| LOTUS | $E[g(X)]=\sum g(x)p(x)$ or $\int g(x)f(x)dx$; $E[g(X)]\ne g(E[X])$ in general |
| Linearity | $E[aX+b]=aE[X]+b$; $E[X+Y]=E[X]+E[Y]$ always (no independence) |
| Product | $E[XY]=E[X]E[Y]$ if independent (or uncorrelated) |
| Tail formula ($X\ge0$) | $E[X]=\int_0^\infty P(X>t)dt$; integer case $\sum_{k\ge0}P(X>k)$ |

**Variance**

| Item | Formula |
|---|---|
| Definition | $\operatorname{Var}(X)=E[(X-\mu)^2]$, $\sigma=\sqrt{\operatorname{Var}}$ |
| Computational | $E[X^2]-(E[X])^2\ge0$ |
| Affine | $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$ |
| Sum | $\operatorname{Var}(X\pm Y)=\operatorname{Var}X+\operatorname{Var}Y\pm2\operatorname{Cov}(X,Y)$ |
| Mean of $n$ i.i.d. | $E[\bar X]=\mu$, $\operatorname{Var}(\bar X)=\sigma^2/n$ |
| Standardize | $Z=(X-\mu)/\sigma$: mean $0$, variance $1$ |

**Moments**

| Item | Formula |
|---|---|
| Raw / central | $E[X^k]$ ; $E[(X-\mu)^k]$ |
| Conversions | $\mu_2=\mu_2'-\mu^2$; $\mu_3=\mu_3'-3\mu\mu_2'+2\mu^3$ |
| Skewness / kurtosis | $\mu_3/\sigma^3$ ; $\mu_4/\sigma^4$ (excess $-3$) |
| MGF *(supp.)* | $E[X^k]=M^{(k)}(0)$ |

**Covariance and correlation**

| Item | Formula |
|---|---|
| Covariance | $E[XY]-E[X]E[Y]$; $\operatorname{Cov}(aX+b,cY+d)=ac\operatorname{Cov}(X,Y)$ |
| Correlation | $\rho=\operatorname{Cov}/(\sigma_X\sigma_Y)\in[-1,1]$, $\lvert\rho\rvert=1$ iff exact linear relation |
| Relations | independent $\Rightarrow$ uncorrelated; uncorrelated $\not\Rightarrow$ independent |
| Sum of many | $\operatorname{Var}(\sum X_i)=\sum\operatorname{Var}X_i+2\sum_{i<j}\operatorname{Cov}(X_i,X_j)$ |

**Indicators:** $E[I_A]=P(A)$, $\operatorname{Var}(I_A)=P(A)(1-P(A))$, $I_AI_B=I_{A\cap B}$; count $=\sum$ indicators $\Rightarrow$ mean by linearity.

**Standard distributions**

| Distribution | Mean | Variance |
|---|---|---|
| Bernoulli($p$) | $p$ | $p(1-p)$ |
| Binomial($n,p$) | $np$ | $np(1-p)$ |
| Geometric($p$) | $1/p$ | $(1-p)/p^2$ |
| Poisson($\lambda$) | $\lambda$ | $\lambda$ |
| Uniform($a,b$) | $(a+b)/2$ | $(b-a)^2/12$ |
| Exponential($\lambda$) | $1/\lambda$ | $1/\lambda^2$ |
| Normal($\mu,\sigma^2$) | $\mu$ | $\sigma^2$ |

**Exam decision rules:** compute $E[X^2]$ then use $\operatorname{Var}=E[X^2]-\mu^2$; use LOTUS for any function of $X$; use linearity and indicators for counts; check independence before adding variances or multiplying expectations; $\rho$ detects only linear dependence; sanity-check $\operatorname{Var}\ge0$ and $\lvert\rho\rvert\le1$.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 2 (distributions and CDFs); integration by parts; series.

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 4, functions of random variables | distributions of $g(X)$ and of sums; MGFs as a tool |
| Topic 5, multiple random variables | joint distributions, covariance matrices, conditional expectation |
| Topic 6, inequalities and convergence | Markov and Chebyshev use $E[X]$ and $\operatorname{Var}(X)$; the law of large numbers uses $\operatorname{Var}(\bar X)=\sigma^2/n$ |
| Topics 7 to 9, estimation | bias, variance and mean squared error of estimators; method of moments |
| EAI 6103 | expected loss, bias-variance trade-off, covariance matrices in Gaussian models and PCA |

**Suggested reading (established textbooks).**

- S. Ross, *A First Course in Probability* (expectation and moments, Chapters 4, 7 and 8).
- D. P. Bertsekas and J. N. Tsitsiklis, *Introduction to Probability* (Chapters 2, 3 and 4).
- L. Wasserman, *All of Statistics* (Chapter 3, expectation).
- G. Casella and R. L. Berger, *Statistical Inference* (moments and MGFs, Chapter 2; supplementary).
