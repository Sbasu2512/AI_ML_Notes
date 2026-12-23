# Rao-Cramer (Cramer-Rao) Inequality

*EMC 5103 – Probability and Statistics*

> **Intuition:** Every data set carries a limited amount of information about an unknown parameter. If the likelihood of the data changes sharply when the parameter moves, the data pinpoint the parameter well; if the likelihood is flat, they cannot. **Fisher information** measures how sharply the likelihood reacts. The **Cramer-Rao bound** turns this into a speed limit: no unbiased estimator, however clever, can have variance below the reciprocal of the information. An estimator that reaches this limit cannot be beaten and is called **efficient**.

## 1. Introduction and Overview

**What the topic is about.** The likelihood and score function, Fisher information (as the variance of the score and as the curvature of the log-likelihood), the Cramer-Rao lower bound (CRLB) on the variance of an unbiased estimator, the conditions under which the bound is attained, and the regularity conditions that make it valid.

**Why it is important.** Topic 7 asked "which unbiased estimator is best?" but could answer only case by case (Lehmann-Scheffe). The CRLB gives a universal benchmark: a number that no unbiased estimator can beat. It tells us when to stop searching for a better estimator, how many observations a given precision requires, and how much information an experiment contains. In machine learning the same quantity is the Fisher information matrix that appears in natural gradient methods, in Laplace approximations and in the asymptotic variance of maximum-likelihood parameters.

**The problem it addresses.** How small can the variance of an unbiased estimator be? Answering requires a measure of how much a sample tells us about $\theta$ (information) and a proof that variance cannot fall below its reciprocal.

**Relevance within the subject.** It builds on Topic 7 (bias, variance, MVUE, efficiency), Topic 5 (covariance and the Cauchy-Schwarz inequality $\lvert\rho\rvert\le1$) and Topic 2 (density functions). It leads to Topic 9 (maximum likelihood estimators attain the bound asymptotically) and Topics 10 and 11 (standard errors and Wald-type intervals use $1/\sqrt{nI(\hat\theta)}$).

**Prerequisites.** Differentiation of logarithms; expectation of functions of random variables; covariance and the correlation bound; the MVUE idea.

**Major components.**

```mermaid
flowchart TD
    T["Cramer-Rao inequality"]
    T --> L["Likelihood and<br/>score function"]
    T --> R["Regularity conditions"]
    L --> F["Fisher information<br/>I(theta)"]
    R --> F
    F --> C["CRLB<br/>Var >= 1 / (n I)"]
    C --> A["Attainment<br/>efficient estimators"]
    C --> V["Validity: when the<br/>bound fails"]
    A --> M["Link to MVUE"]
```

*Topic hierarchy. The score and regularity conditions give the information, the information gives the bound, and the bound leads to efficiency and its relation to the MVUE.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Likelihood and the score function

**Definition.** Let $X_1,\dots,X_n$ be iid with density (or PMF) $f(x;\theta)$, where $\theta$ is a scalar parameter. The **likelihood** and **log-likelihood** are
$$L(\theta;\mathbf x)=\prod_{i=1}^nf(x_i;\theta),\qquad\ell(\theta;\mathbf x)=\ln L=\sum_{i=1}^n\ln f(x_i;\theta).$$
The **score function** is
$$U(\theta)=\frac{\partial}{\partial\theta}\ell(\theta;\mathbf X)=\sum_{i=1}^n\frac{\partial}{\partial\theta}\ln f(X_i;\theta)=\sum_{i=1}^nU_i(\theta).$$

**Intuition.** The likelihood is the same expression as the joint density but read as a function of $\theta$ with the *observed* data held fixed: it says how plausible each parameter value is. The score is the slope of the log-likelihood, the direction in which the data "pull" $\theta$.

**Purpose and significance.** The log turns the product into a sum, which is easy to differentiate and to analyse with the LLN and CLT. Setting $U=0$ is the maximum-likelihood equation (Topic 9). At the true $\theta$ the score is a *random variable* (it depends on the sample) with very special properties (Section 4.1).

**Detailed explanation.** For fixed data the score vanishes at the peak of the log-likelihood. For random data at the true value, positive and negative slopes balance, so the score averages to zero (Section 4.1), while its spread measures how strongly the data react to a change in $\theta$.

**Types.** Score of one observation $U_i$; score of the whole sample $U=\sum U_i$; for a vector parameter the score is a vector and its covariance is the Fisher information matrix (supplementary).

**Formulation.** *Legend:* $f(x;\theta)$: density or PMF; $\ell$: log-likelihood; $U_i$: score of observation $i$. *Meaning:* slope of the log-likelihood. *Reasoning:* $\frac{\partial\ln f}{\partial\theta}=\frac1f\frac{\partial f}{\partial\theta}$ (relative rate of change of the density). *Assumptions:* $f$ differentiable in $\theta$. *Use:* the starting point of every computation below. *Example:* exponential with mean $\theta$: $\ln f=-\ln\theta-x/\theta$, so $U_1=\dfrac{x-\theta}{\theta^2}$.

**Short example.** Bernoulli: $\ln f=x\ln p+(1-x)\ln(1-p)$ gives $U_1=\dfrac xp-\dfrac{1-x}{1-p}$. A success ($x=1$) pushes the estimate of $p$ up ($U_1=1/p>0$), a failure pushes it down ($U_1=-1/(1-p)<0$).

**Visual representation.**

```mermaid
flowchart LR
    D["Data x1..xn"] --> L["Likelihood L(theta)"]
    L --> LL["Log-likelihood l(theta)"]
    LL --> U["Score U = dl/dtheta<br/>slope at theta"]
    U --> Z["U = 0 at the peak<br/>(maximum likelihood)"]
```

*From data to score: the likelihood is read as a function of $\theta$, its logarithm is differentiated, and the zero of the slope is the maximum-likelihood estimate.*

**Practical relevance.** Gradients of log-likelihoods are exactly the gradients used to train probabilistic models (logistic regression, language models); the score of one example is its per-example gradient of the log-loss.

### 2.2 Regularity conditions

**Definition.** The results of this topic hold under the following **regularity conditions**, stated at the level needed for the course:

1. The **support** $\{x:f(x;\theta)>0\}$ does **not depend on** $\theta$.
2. $\theta$ is an interior point of the parameter space, and $f(x;\theta)$ is differentiable in $\theta$ (twice, for the second-derivative form of the information).
3. Differentiation with respect to $\theta$ and integration over $x$ can be interchanged: $\dfrac{d}{d\theta}\displaystyle\int f\,dx=\int\dfrac{\partial f}{\partial\theta}\,dx$.
4. $0<I(\theta)<\infty$.

**Intuition.** The conditions ensure that moving $\theta$ only re-weights probabilities and never moves the boundary of where data can occur.

**Purpose and significance.** Without them the proof fails (Section 4.5) and the "bound" can be wrong. In an exam, always say "under regularity conditions".

**Detailed explanation.** Exponential families (normal, Bernoulli, binomial, Poisson, exponential, gamma with known shape) satisfy them. $U(0,\theta)$ does not, because condition 1 fails: the support $(0,\theta)$ moves with the parameter.

**Types.** Support conditions (1), smoothness conditions (2), interchange conditions (3), finiteness (4).

**Formulation.** *Legend:* as above. *Meaning:* permission to differentiate under the integral sign. *Reasoning:* if the limits of integration depended on $\theta$, differentiating the integral would produce boundary terms. *Assumptions:* these four. *Use:* verify before applying the CRLB. *Example:* normal, Poisson: hold; uniform: fails.

**Short example.** For $f(x;\theta)=\frac1\theta$ on $(0,\theta)$, $\frac{d}{d\theta}\int_0^\theta\frac1\theta dx=0$ but $\int_0^\theta\frac{\partial}{\partial\theta}\frac1\theta dx=-\frac1\theta\ne0$: the interchange fails.

**Visual representation.**

```mermaid
flowchart TD
    S["Model f(x; theta)"] --> Q1{"Support free of theta?"}
    Q1 -- no --> X["Regularity fails<br/>CRLB not valid"]
    Q1 -- yes --> Q2{"Differentiable in theta,<br/>interchange allowed?"}
    Q2 -- no --> X
    Q2 -- yes --> Q3{"0 < I(theta) < infinity?"}
    Q3 -- no --> X
    Q3 -- yes --> OK["CRLB applies"]
```

*A checklist for validity: any "no" disqualifies the CRLB.*

**Practical relevance.** Models with parameter-dependent boundaries (uniform, shifted exponential, change-point problems) need other tools; their estimators can converge faster than $1/\sqrt n$.

### 2.3 Fisher information

**Definition.** The Fisher information in **one** observation is
$$I(\theta)=E\Big[\Big(\frac{\partial\ln f(X;\theta)}{\partial\theta}\Big)^2\Big]=\mathrm{Var}\big(U_1(\theta)\big)=-E\Big[\frac{\partial^2\ln f(X;\theta)}{\partial\theta^2}\Big].$$
The information in a sample of size $n$ is $I_n(\theta)=\mathrm{Var}(U)=n\,I(\theta)$.

**Intuition.** $-\partial^2\ell/\partial\theta^2$ is the curvature of the log-likelihood. A sharply peaked log-likelihood means the data discriminate well between nearby parameter values: high information, small attainable variance. A flat one gives low information.

**Purpose and significance.** It is the quantitative measure of how much an observation says about $\theta$; independent observations add information, which is why good estimators have variance of order $1/n$.

**Detailed explanation.** The first two forms agree because $E[U_1]=0$. The third form (Section 4.2) is usually the easier to compute. *Properties:* $I(\theta)\ge0$; additive over independent data; depends on the parameterisation: if $\tau=\tau(\theta)$ is a smooth one-to-one reparameterisation then $I_\tau=I_\theta\big/\big(\tau'(\theta)\big)^2$.

**Types.** Expected information (above) versus **observed information** $-\partial^2\ell/\partial\theta^2$ evaluated at the data; per-observation versus whole-sample information; scalar versus matrix.

**Formulation.** *Legend:* $I(\theta)$: information in one observation; $I_n$: in $n$; $\tau$: a reparameterisation. *Meaning:* variance of the score; mean curvature of the log-likelihood. *Reasoning:* Sections 4.1 to 4.3. *Assumptions:* regularity. *Use:* compute $I$, multiply by $n$, invert. *Example:* exponential mean: $I=1/\theta^2$.

| Model | Parameter | $I(\theta)$ |
|---|---|---|
| Bernoulli($p$) | $p$ | $\dfrac{1}{p(1-p)}$ |
| Poisson($\lambda$) | $\lambda$ | $\dfrac1\lambda$ |
| $N(\mu,\sigma^2)$, $\sigma^2$ known | $\mu$ | $\dfrac1{\sigma^2}$ |
| $N(\mu,\sigma^2)$, $\mu$ known | $v=\sigma^2$ | $\dfrac1{2\sigma^4}$ |
| Exponential, mean $\theta$ | $\theta$ | $\dfrac1{\theta^2}$ |
| Exponential, rate $\lambda$ | $\lambda$ | $\dfrac1{\lambda^2}$ |

**Short example.** For the exponential mean $\theta=3$: $I=1/9=0.1111$; a sample of $n=10$ has $I_n=1.111$. Section 5.1 simulates the score and obtains variance $0.1114$ and mean $0.0001$.

**Visual representation.**

```mermaid
flowchart LR
    A["Sharp peak of l(theta)<br/>large curvature"] --> B["Large I(theta)"] --> C["Small attainable variance"]
    D["Flat l(theta)<br/>small curvature"] --> E["Small I(theta)"] --> F["Large attainable variance"]
```

*Two regimes. The sharper the likelihood peak, the more the data say about $\theta$.*

**Practical relevance.** Standard errors of maximum-likelihood estimates are $1/\sqrt{nI(\hat\theta)}$; the Fisher information matrix defines the natural gradient and the geometry of parameter space.

### 2.4 The Cramer-Rao lower bound (CRLB)

**Definition.** Let $X_1,\dots,X_n$ be iid from $f(x;\theta)$ satisfying the regularity conditions and let $T=T(X_1,\dots,X_n)$ be an estimator with $E_\theta[T]=\tau(\theta)$ (finite variance). Then
$$\boxed{\mathrm{Var}_\theta(T)\ \ge\ \frac{\big[\tau'(\theta)\big]^2}{I_n(\theta)}=\frac{\big[\tau'(\theta)\big]^2}{n\,I(\theta)}}$$
For an **unbiased estimator of $\theta$** ($\tau(\theta)=\theta$, $\tau'=1$): $\mathrm{Var}_\theta(\hat\theta)\ge\dfrac{1}{n\,I(\theta)}$.

**Intuition.** Information is a budget: with information $nI$ about $\theta$ no unbiased estimator can be more precise than $1/(nI)$.

**Purpose and significance.** It is a benchmark that does not depend on any particular estimator: if an unbiased estimator hits it, the search is over.

**Detailed explanation.** For a biased estimator with bias $b(\theta)$, $\tau(\theta)=\theta+b(\theta)$ and $\tau'(\theta)=1+b'(\theta)$, so bias can reduce variance below $1/(nI)$ (but at a cost in MSE, Section 6.2). The proof is a Cauchy-Schwarz argument (Section 4.4): the estimator cannot be more than perfectly correlated with the score.

**Types.** Unbiased case; general case for $\tau(\theta)$; biased case with known $b(\theta)$; multi-parameter (matrix) version.

**Formulation.** *Legend:* $T$: estimator; $\tau(\theta)=E_\theta T$; $I_n=nI$: sample information. *Meaning:* lower limit of the variance. *Reasoning:* $\mathrm{Cov}(T,U)=\tau'$ and Cauchy-Schwarz. *Assumptions:* regularity; $T$ has finite variance. *Use:* the recipe of Section 3.3. *Example:* Bernoulli: $\dfrac{p(1-p)}{n}$.

**Short example.** For $N(\mu,\sigma^2)$ with $\sigma^2=4$ known and $n=25$: $I=1/4$, CRLB $=\dfrac{1}{25/4}=0.16$, so no unbiased estimator of $\mu$ has standard deviation below $0.4$; $\bar X$ achieves it.

**Visual representation.**

```mermaid
flowchart TD
    A["Log-likelihood l(theta)"] --> B["Score U = dl/dtheta"]
    B --> C["E[U] = 0 (regularity)"]
    B --> D["Var(U) = I_n(theta) = n I(theta)"]
    E["Estimator T: E[T] = tau(theta)"] --> F["Cov(T, U) = tau'(theta)"]
    C --> F
    F --> G["Cauchy-Schwarz:<br/>Cov(T,U)^2 <= Var(T) Var(U)"]
    D --> G
    G --> H["Var(T) >= tau'(theta)^2 / (n I(theta))"]
```

*The proof as a flow: the covariance with the score equals $\tau'$, the variance of the score is the information, and Cauchy-Schwarz connects them.*

**Practical relevance.** Experimental design (how many observations for a target standard error), certification of estimators, and the basis of asymptotic efficiency of maximum likelihood.

### 2.5 Attainment and efficient estimators

**Definition.** An unbiased estimator $\hat\theta$ is **efficient** if it attains the CRLB, $\mathrm{Var}(\hat\theta)=\frac{1}{nI(\theta)}$ for all $\theta$. The **efficiency** of any unbiased estimator is
$$e(\hat\theta)=\frac{1/(nI(\theta))}{\mathrm{Var}(\hat\theta)}\in(0,1].$$

**Intuition.** Efficiency is the fraction of the available information that the estimator actually uses; $1/e$ is the sample-size multiple needed to compensate.

**Purpose and significance.** It quantifies how far an estimator is from the best possible.

**Detailed explanation.** Equality in Cauchy-Schwarz holds iff $U$ is a linear function of $T$:
$$U(\theta)=\frac{\partial\ell}{\partial\theta}=k(\theta)\,\big[T-\tau(\theta)\big]$$
for some $k(\theta)$ free of the data. Then $\mathrm{Var}(T)=\tau'(\theta)/k(\theta)$. In practice the bound is attained only for the **mean parameter of a one-parameter exponential family** (and affine functions of it): $\bar X$ for $\mu$ (normal), $p$ (Bernoulli/binomial), $\lambda$ (Poisson), $\theta$ (exponential mean).

*Relationship to MVUE.* An efficient estimator is automatically the MVUE. The converse is **false**: an MVUE may fail to reach the bound, because the bound is not always attainable (Example: $S^2$ for $\sigma^2$ with unknown $\mu$ has efficiency $(n-1)/n$, Q2). When the bound is not attained, the CRLB alone gives no certificate of optimality, and Lehmann-Scheffe (Topic 7) is needed.

**Types.** Efficient (finite $n$); **asymptotically efficient** (efficiency $\to1$, e.g. maximum likelihood); inefficient but MVUE; inefficient and not MVUE.

**Formulation.** *Legend:* $k(\theta)$: proportionality function; $e$: efficiency. *Meaning:* the estimator is a sufficient linear summary of the score. *Reasoning:* equality condition of Cauchy-Schwarz (Section 4.6). *Assumptions:* regularity. *Use:* check linearity of the score in $T$. *Example:* exponential: $U=\frac{n}{\theta^2}(\bar X-\theta)$.

**Short example.** Poisson: $U=\sum\big(\frac{X_i}{\lambda}-1\big)=\frac{n}{\lambda}(\bar X-\lambda)$, linear in $\bar X$, so $\bar X$ is efficient with variance $\tau'/k=\lambda/n$.

**Visual representation.**

```mermaid
flowchart TD
    S["Given model f(x; theta) and an unbiased T"] --> R{"Regularity holds?"}
    R -- no --> X["CRLB not valid<br/>(e.g. Uniform 0 to theta)"]
    R -- yes --> I["Compute I(theta) = Var(score)<br/>or -E[second derivative]"]
    I --> B["CRLB = 1 / (n I(theta))"]
    B --> C{"Var(T) = CRLB?"}
    C -- yes --> EF["T efficient, hence MVUE"]
    C -- no --> EF2["Efficiency e = CRLB / Var(T) < 1;<br/>T may still be MVUE"]
```

*Decision flow for using the bound: validity first, then the bound, then the comparison with the candidate estimator.*

**Practical relevance.** Efficient estimators need the fewest data; for inefficient ones the ratio $1/e$ is the price in extra observations.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why information adds and variance scales as $1/n$

The scores $U_i$ of independent observations are iid with mean $0$ and variance $I(\theta)$. Their sum has variance $nI(\theta)$. So $n$ observations contain $n$ times the information and the best attainable variance is $\frac1n\cdot\frac1{I}$. This is the reason variances of good estimators fall like $1/n$.

### 3.2 Information, curvature and the shape of the likelihood

Near the maximum $\hat\theta$ the log-likelihood is approximately a parabola, $\ell(\theta)\approx\ell(\hat\theta)-\frac12J(\theta-\hat\theta)^2$ with $J=-\ell''(\hat\theta)\approx nI$. A likelihood that falls quickly away from $\hat\theta$ (large $J$) excludes many parameter values, so uncertainty is small; the standard error is about $1/\sqrt J$. This is the link between the CRLB and the asymptotic normality of maximum likelihood (Topic 9).

### 3.3 Computation recipe

1. Write $\ln f(x;\theta)$ for one observation.
2. Differentiate once: score $U_1=\partial\ln f/\partial\theta$. Check $E[U_1]=0$.
3. Fisher information: $I(\theta)=E[U_1^2]$ or $-E[\partial^2\ln f/\partial\theta^2]$ (usually the second form is easier).
4. Multiply by $n$: $I_n=nI$.
5. For a parameter $\tau(\theta)$: bound $=[\tau'(\theta)]^2/(nI(\theta))$.
6. Compare with the variance of the candidate estimator; report efficiency.

### 3.4 Interpretation of attainment, limits and the biased case

The bound is attained only when the score is exactly linear in the estimator. If $U$ is a nonlinear function of the sufficient statistic (as for the rate of an exponential, $U=n/\lambda-\sum X_i$ versus the estimator $(n-1)/\sum X_i$), the best unbiased estimator has correlation below $1$ with the score, and its efficiency equals the squared correlation (Section 5.3: $0.8947^2\approx0.80=(n-2)/n$). For a biased estimator the same inequality holds with $[1+b'(\theta)]^2$ in place of $1$ (Section 6.2).

**Assumptions and boundary cases.** The bound is a statement about *finite-sample variance of unbiased estimators* under regularity. It says nothing about estimators with parameter-dependent support, nor about biased estimators with unknown bias function. Superefficient estimators (Hodges' example) beat the asymptotic bound at isolated points only, at the cost of poor behaviour nearby (supplementary).

---

## 4. Mathematical Foundations and Derivations

### 4.1 The score has mean zero

**Statement.** Under regularity, $E_\theta[U_1(\theta)]=0$.

**Derivation.** Using $\frac{\partial}{\partial\theta}\ln f=\frac{1}{f}\frac{\partial f}{\partial\theta}$:
$$E[U_1]=\int\frac{1}{f}\frac{\partial f}{\partial\theta}\,f\,dx=\int\frac{\partial f}{\partial\theta}dx=\frac{d}{d\theta}\int f\,dx=\frac{d}{d\theta}(1)=0.$$
The third equality interchanges derivative and integral (condition 3); the next uses $\int f\,dx=1$.

**Interpretation.** On average the log-likelihood is flat at the truth; the typical size of its wiggles is the information. By additivity $E[U]=0$ for the whole sample.

**Worked example.** Exponential mean: $E[U_1]=\dfrac{E[X]-\theta}{\theta^2}=0$.

### 4.2 The second-derivative form of the information

Differentiate the identity $\int\frac{\partial\ln f}{\partial\theta}\,f\,dx=0$ with respect to $\theta$ (product rule):
$$\int\frac{\partial^2\ln f}{\partial\theta^2}f\,dx+\int\frac{\partial\ln f}{\partial\theta}\frac{\partial f}{\partial\theta}dx=0.$$
Since $\frac{\partial f}{\partial\theta}=f\,\frac{\partial\ln f}{\partial\theta}$ the second integral equals $E[(\partial\ln f/\partial\theta)^2]=I(\theta)$. Therefore $E[\partial^2\ln f/\partial\theta^2]=-I(\theta)$.

**Worked example.** Bernoulli: $\frac{\partial^2\ln f}{\partial p^2}=-\frac{x}{p^2}-\frac{1-x}{(1-p)^2}$, expectation $-\frac1p-\frac1{1-p}=-\frac1{p(1-p)}$, so $I=\frac1{p(1-p)}$.

### 4.3 Additivity and reparameterisation

*Additivity.* $U=\sum U_i$ with independent $U_i$, so $\mathrm{Var}(U)=\sum\mathrm{Var}(U_i)=nI(\theta)$.

*Reparameterisation.* If $\theta=\theta(\tau)$ then by the chain rule $\frac{\partial\ln f}{\partial\tau}=\frac{\partial\ln f}{\partial\theta}\frac{d\theta}{d\tau}$, so $I_\tau=I_\theta\big(\frac{d\theta}{d\tau}\big)^2=I_\theta\big/\big(\tau'(\theta)\big)^2$. For the exponential with $\lambda=1/\theta$: $I_\lambda=\frac{1/\theta^2}{(1/\theta^2)^2}=\theta^2=\frac{1}{\lambda^2}$, as in the table (Section 5.2 confirms it numerically: $9.0000$ at $\lambda=1/3$).

### 4.4 The Cramer-Rao inequality (Cauchy-Schwarz proof)

**Step 1 (covariance with the score equals $\tau'$).** $E[U]=0$, so $\mathrm{Cov}(T,U)=E[TU]$. Write $U=\frac{1}{L}\frac{\partial L}{\partial\theta}$:
$$E[TU]=\int T(\mathbf x)\frac{1}{L}\frac{\partial L}{\partial\theta}\,L\,d\mathbf x=\frac{\partial}{\partial\theta}\int T(\mathbf x)L\,d\mathbf x=\frac{\partial}{\partial\theta}E_\theta[T]=\tau'(\theta).$$
(Interchange of derivative and integral: condition 3.)

**Step 2 (Cauchy-Schwarz).** $\mathrm{Cov}(T,U)^2\le\mathrm{Var}(T)\,\mathrm{Var}(U)$. Substituting Step 1 and $\mathrm{Var}(U)=I_n(\theta)$:
$$[\tau'(\theta)]^2\le\mathrm{Var}(T)\,I_n(\theta)\ \Longrightarrow\ \mathrm{Var}(T)\ge\frac{[\tau'(\theta)]^2}{I_n(\theta)}.\qquad\blacksquare$$

**Interpretation.** Cauchy-Schwarz is the same fact as $\lvert\rho\rvert\le1$ (Topic 5): the estimator can be no more than perfectly correlated with the score. The squared correlation between $T$ and $U$ equals the efficiency (Section 5.3).

**Worked example.** Exponential mean, $T=\bar X$: $\mathrm{Cov}(\bar X,U)=\mathrm{Cov}\big(\bar X,\frac n{\theta^2}(\bar X-\theta)\big)=\frac{n}{\theta^2}\cdot\frac{\theta^2}{n}=1=\tau'$.

### 4.5 Why regularity matters: the uniform counterexample

For $U(0,\theta)$, $\ln f=-\ln\theta$ for $0<x<\theta$, so formally $\partial\ln f/\partial\theta=-1/\theta$ and $I=1/\theta^2$, giving the "bound" $\theta^2/n$. But the unbiased $\frac{n+1}{n}X_{(n)}$ has variance $\frac{\theta^2}{n(n+2)}$ (Topic 7), which is of order $1/n^2$ and **smaller** than $\theta^2/n$. The proof fails because $E[U_1]=-1/\theta\ne0$ (the true score is not defined at the moving boundary). The information has been mis-computed by ignoring the support condition.

### 4.6 Attainment condition

Cauchy-Schwarz $\mathrm{Cov}(T,U)^2\le\mathrm{Var}(T)\mathrm{Var}(U)$ holds with equality iff $U-E[U]=k\,(T-E[T])$ with probability $1$ for a constant $k$ (which may depend on $\theta$). Since $E[U]=0$ and $E[T]=\tau(\theta)$ this is $U=k(\theta)[T-\tau(\theta)]$. Then $\mathrm{Cov}(T,U)=k\mathrm{Var}(T)=\tau'$, giving $\mathrm{Var}(T)=\tau'/k$.

### 4.7 Generalised bound for a biased estimator

For $T$ with $E[T]=\theta+b(\theta)$ the same proof gives $\mathrm{Var}(T)\ge\dfrac{[1+b'(\theta)]^2}{nI(\theta)}$. For $T=c\bar X$ with exponential data $b(\theta)=(c-1)\theta$, $b'=c-1$, so the bound is $\dfrac{c^2\theta^2}{n}$, which equals the actual variance (Section 6.2): the shrunken estimator attains its own bound.

---

## 5. Executable Models (Python)

### 5.1 Score, information and efficiency by simulation

**Pseudocode.**

```text
simulate N samples of size n from the model
score of observation 1: U1 <- d ln f / d theta at the true theta
check: mean(U1) near 0, var(U1) near I(theta)
second-derivative form: -mean(d2 ln f / d theta2) near I(theta)
for each estimator: var vs CRLB; efficiency <- CRLB / var
```

```python
import numpy as np

rng = np.random.default_rng(2)
N, n = 10**6, 10

# Exponential with mean theta: score, information, CRLB for theta
th = 3.0
x = rng.exponential(th, (N, n))
U1 = (x[:, 0] - th) / th**2                 # one-observation score
print("score mean %.4f  var %.4f  (1/theta^2 = %.4f)"
      % (U1.mean(), U1.var(), 1 / th**2))
d2 = 1 / th**2 - 2 * x[:, 0] / th**3        # second derivative
print("-E[d2] = %.4f" % (-d2.mean()))
vx = x.mean(axis=1).var()
print("Var(Xbar) %.4f  CRLB %.4f" % (vx, th**2 / n))

# Rate lambda = 1/theta: unbiased (n-1)/sum, bound lam^2/n
lam = 2.0
y = rng.exponential(1 / lam, (N, n))
lh = (n - 1) / y.sum(axis=1)
v = lh.var()
print("lam-hat mean %.3f var %.3f  theory %.3f  CRLB %.3f"
      % (lh.mean(), v, lam**2 / (n - 2), lam**2 / n))
print("efficiency %.3f (theory %.3f)"
      % (lam**2 / n / v, (n - 2) / n))

# Bernoulli: I(p) = 1/(p(1-p)); n = 50, p = 0.3
p, m = 0.3, 50
s = rng.binomial(m, p, N) / m
print("Bernoulli Var(phat) %.5f  CRLB %.5f"
      % (s.var(), p * (1 - p) / m))

# Normal, sigma^2 = v: known mu versus unknown mu (n = 10)
z = rng.normal(0, 1, (N, n))
vhat = (z**2).mean(axis=1)
S2 = z.var(axis=1, ddof=1)
print("known mu:   var %.4f  CRLB %.4f" % (vhat.var(), 2 / n))
print("unknown mu: var %.4f  CRLB %.4f  eff %.3f"
      % (S2.var(), 2 / n, 2 / n / S2.var()))
```

*Output:*

```text
score mean 0.0001  var 0.1114  (1/theta^2 = 0.1111)
-E[d2] = 0.1112
Var(Xbar) 0.9020  CRLB 0.9000
lam-hat mean 2.000 var 0.499  theory 0.500  CRLB 0.400
efficiency 0.801 (theory 0.800)
Bernoulli Var(phat) 0.00420  CRLB 0.00420
known mu:   var 0.2001  CRLB 0.2000
unknown mu: var 0.2222  CRLB 0.2000  eff 0.900
```

**Reading the output.** The score of one exponential observation has mean $0.0001$ and variance $0.1114$ (theory $0$ and $1/\theta^2=0.1111$); minus the mean second derivative is $0.1112$, confirming the two forms of $I(\theta)$. $\mathrm{Var}(\bar X)=0.9020$ matches the CRLB $0.9000$ (efficient). For the rate, $\hat\lambda=(n-1)/\sum X_i$ is unbiased (mean $2.000$) with variance $0.499$ against the bound $0.400$: efficiency $0.801$, matching $(n-2)/n=0.8$. The Bernoulli proportion has $\mathrm{Var}=0.00420$, equal to the bound. For the normal variance with known mean $\hat v$ attains the bound ($0.2001$ vs $0.2000$) but $S^2$ with unknown mean does not (efficiency $0.900=(n-1)/n$).

**Complexity.** $O(Nn)$. **Edge cases:** the Monte Carlo error of a variance estimated from $10^6$ replications is about $0.1\%$, so equalities appear as agreement to $2$ or $3$ digits.

### 5.2 Numerical Fisher information, reparameterisation and invalid bounds

**Pseudocode.**

```text
I(theta) <- integral of score^2 f dx, with central difference
    score <- (ln f(x; t+h) - ln f(x; t-h)) / (2h)
reparameterise exponential: mean theta -> rate lambda; compare
Poisson: CRLB for exp(-lam) <- lam exp(-2 lam) / n
         Var(W*) <- exact sum over the Poisson(n lam) pmf
uniform: formal bound theta^2/n versus true variance
```

```python
import numpy as np
from scipy import integrate, stats

# Fisher information: integrate (d ln f / d theta)^2 f numerically
def info(logpdf, pdf, th, lo, hi, h=1e-5):
    def integrand(x):
        s = (logpdf(x, th + h) - logpdf(x, th - h)) / (2 * h)
        return s * s * pdf(x, th)
    return integrate.quad(integrand, lo, hi)[0]

# Exponential in the mean parameter, then in the rate parameter
lpe = lambda x, t: -np.log(t) - x / t
pe = lambda x, t: np.exp(-x / t) / t
I_th = info(lpe, pe, 3.0, 0, 200)
print("I(theta=3) numeric %.5f  exact %.5f" % (I_th, 1 / 9))
lpr = lambda x, r: np.log(r) - r * x
pr = lambda x, r: r * np.exp(-r * x)
I_lam = info(lpr, pr, 1 / 3, 0, 200)
print("I(lambda=1/3) numeric %.4f  exact %.4f" % (I_lam, 9.0))
print("reparam I_theta / (dlam/dtheta)^2 = %.4f"
      % (I_th / (1 / 9) ** 2))

# Poisson: bound for e^{-lam}, n = 5, lam = 2, versus the MVUE
n, lam = 5, 2.0
bound = lam * np.exp(-2 * lam) / n
t = np.arange(0, 400)
w = stats.poisson.pmf(t, n * lam)
s = ((n - 1) / n) ** t
var_ws = (w * s**2).sum() - (w * s).sum() ** 2
print("poisson CRLB %.5f  Var(W*) %.5f  eff %.3f"
      % (bound, var_ws, bound / var_ws))

# Uniform(0, theta): formal 1/(n I) is not a bound
th, n = 10.0, 10
print("formal theta^2/n = %.2f  actual var = %.4f"
      % (th**2 / n, th**2 / (n * (n + 2))))
```

*Output:*

```text
I(theta=3) numeric 0.11111  exact 0.11111
I(lambda=1/3) numeric 9.0000  exact 9.0000
reparam I_theta / (dlam/dtheta)^2 = 9.0000
poisson CRLB 0.00733  Var(W*) 0.00901  eff 0.813
formal theta^2/n = 10.00  actual var = 0.8333
```

**Reading the output.** Numerical integration of the squared score reproduces the closed forms: $I(\theta=3)=0.11111=1/9$ and $I(\lambda=1/3)=9.0000=1/\lambda^2$; dividing the first by $(d\lambda/d\theta)^2=(1/9)^2$ gives $9.0000$, confirming $I_\lambda=I_\theta/(\tau')^2$. For Poisson with $n=5$, $\lambda=2$ the CRLB for $e^{-\lambda}$ is $0.00733$ while the MVUE has variance $0.00901$ (efficiency $0.813$): the MVUE does not attain the bound. For the uniform the formal "bound" is $10$ but the true variance is $0.8333$, twelve times smaller: the formula is not a bound there.

**Complexity.** Adaptive quadrature, a few hundred function evaluations per information value. **Edge cases:** the finite-difference step $h=10^{-5}$ balances rounding and truncation error; for models with parameter-dependent support the numerical routine would silently give a meaningless number, so check regularity first.

### 5.3 Correlation with the score and the biased bound

**Pseudocode.**

```text
U <- sum of per-observation scores;  check var(U) near n I
corr(T, U): equals 1 for an efficient T, sqrt(e) otherwise
rate estimator: score for lambda is n / lambda - sum(x)
biased c * Xbar: bound <- (1 + b')^2 / (n I) with b' = c - 1
compare variance, bound and MSE for c = 1, 0.9, 0.7
```

```python
import numpy as np

rng = np.random.default_rng(4)
N, n, th = 10**6, 10, 3.0
x = rng.exponential(th, (N, n))

# Score of the whole sample for the exponential mean
U = ((x - th) / th**2).sum(axis=1)
xb = x.mean(axis=1)
print("Var(U) %.3f  n/theta^2 = %.3f" % (U.var(), n / th**2))
print("Cov(Xbar, U) %.4f  (tau' = 1)" % np.cov(xb, U)[0, 1])
print("corr(Xbar, U) %.4f  (attains the bound: 1)"
      % np.corrcoef(xb, U)[0, 1])

# An estimator that does not attain the bound: correlation below 1
lam = 1 / th
sm = x.sum(axis=1)
lh = (n - 1) / sm
Ul = n / lam - sm                # score for the rate lambda
print("corr(lam-hat, score) %.4f  (sqrt((n-2)/n) = %.4f)"
      % (np.corrcoef(lh, Ul)[0, 1], ((n - 2) / n) ** 0.5))

# Biased c * Xbar: bound (1 + b')^2 / (n I) with b' = c - 1
for c in (1.0, 0.9, 0.7):
    e = c * xb
    bias = e.mean() - th
    var = e.var()
    gen = c**2 * th**2 / n
    mse = ((e - th) ** 2).mean()
    print("c=%.1f bias %6.3f var %.4f bound %.4f  mse %.4f"
          % (c, bias, var, gen, mse))
print("unbiased CRLB theta^2/n = %.4f" % (th**2 / n))
```

*Output:*

```text
Var(U) 1.109  n/theta^2 = 1.111
Cov(Xbar, U) 0.9979  (tau' = 1)
corr(Xbar, U) 1.0000  (attains the bound: 1)
corr(lam-hat, score) 0.8947  (sqrt((n-2)/n) = 0.8944)
c=1.0 bias -0.002 var 0.8981 bound 0.9000  mse 0.8981
c=0.9 bias -0.302 var 0.7275 bound 0.7290  mse 0.8186
c=0.7 bias -0.901 var 0.4401 bound 0.4410  mse 1.2526
unbiased CRLB theta^2/n = 0.9000
```

**Reading the output.** $\mathrm{Var}(U)=1.109$ against $n/\theta^2=1.111$. The covariance of $\bar X$ with the score is $0.9979\approx\tau'=1$ and their correlation is $1.0000$: $\bar X$ is a perfect linear function of the score, so it is efficient. For the rate estimator the correlation is $0.8947$, close to $\sqrt{(n-2)/n}=0.8944$: the squared correlation is the efficiency. For the shrunken $c\bar X$ the variances $0.8981,\ 0.7275,\ 0.4401$ equal the generalised bounds $c^2\theta^2/n$ ($0.9000,\ 0.7290,\ 0.4410$) up to simulation noise, and are *below* the unbiased bound $0.9$ for $c<1$; but the MSEs ($0.8981,\ 0.8186,\ 1.2526$) show the price: the bias term eventually dominates.

**Complexity.** $O(Nn)$. **Edge cases:** the correlation approach works for any estimator and gives a direct empirical estimate of efficiency; it requires the exact score, which is unavailable for misspecified models.

---

## 6. Worked Examples and Problem Solving

### 6.1 Exponential distribution: information, bound and efficiency

**Problem.** $X_1,\dots,X_n$ iid exponential with mean $\theta$: $f(x;\theta)=\frac1\theta e^{-x/\theta}$, $x>0$. (a) Find the score and verify $E[U_1]=0$. (b) Find $I(\theta)$ by both formulas. (c) Find the CRLB for unbiased estimators of $\theta$; show $\bar X$ attains it. (d) Find the CRLB for the **rate** $\lambda=1/\theta$ and decide whether the unbiased estimator $\hat\lambda=\frac{n-1}{\sum X_i}$ is efficient.

**Regularity.** Support $(0,\infty)$ is free of $\theta$; the density is smooth: conditions hold.

**(a) Score.** $\ln f=-\ln\theta-\dfrac x\theta$, so
$$U_1=\frac{\partial\ln f}{\partial\theta}=-\frac1\theta+\frac{x}{\theta^2}=\frac{x-\theta}{\theta^2}.$$
$E[U_1]=\dfrac{E[X]-\theta}{\theta^2}=0$ since $E[X]=\theta$.

**(b) Information.** *First form:* $I(\theta)=E[U_1^2]=\dfrac{\mathrm{Var}(X)}{\theta^4}=\dfrac{\theta^2}{\theta^4}=\dfrac1{\theta^2}$. *Second form:* $\dfrac{\partial^2\ln f}{\partial\theta^2}=\dfrac1{\theta^2}-\dfrac{2x}{\theta^3}$, so $E[\cdot]=\dfrac1{\theta^2}-\dfrac{2\theta}{\theta^3}=-\dfrac1{\theta^2}$ and $I(\theta)=\dfrac1{\theta^2}$. Same answer. For the sample, $I_n(\theta)=\dfrac n{\theta^2}$.

**(c) CRLB for $\theta$.**
$$\mathrm{Var}(\hat\theta)\ge\frac{1}{I_n(\theta)}=\frac{\theta^2}{n}.$$
$\bar X$ is unbiased with $\mathrm{Var}(\bar X)=\dfrac{\theta^2}{n}$, **equal to the bound**: efficient (hence MVUE). Attainment: $U=\sum\frac{X_i-\theta}{\theta^2}=\frac{n}{\theta^2}(\bar X-\theta)$, linear in $\bar X$ with $k(\theta)=n/\theta^2$; variance $=\tau'/k=\theta^2/n$.

**(d) Rate $\lambda=\tau(\theta)=1/\theta$.** $\tau'(\theta)=-1/\theta^2$, so
$$\mathrm{CRLB}_\lambda=\frac{[\tau']^2}{I_n}=\frac{\theta^{-4}}{n/\theta^2}=\frac{1}{n\theta^2}=\frac{\lambda^2}{n}.$$
The sum $\sum X_i\sim\mathrm{Gamma}(n,\text{rate }\lambda)$ has $E[1/\sum X_i]=\dfrac{\lambda}{n-1}$ and $E[1/(\sum X_i)^2]=\dfrac{\lambda^2}{(n-1)(n-2)}$, so $\hat\lambda=\dfrac{n-1}{\sum X_i}$ is unbiased with
$$\mathrm{Var}(\hat\lambda)=(n-1)^2\Big[\frac{\lambda^2}{(n-1)(n-2)}-\frac{\lambda^2}{(n-1)^2}\Big]=\frac{\lambda^2}{n-2}.$$
Efficiency: $e=\dfrac{\lambda^2/n}{\lambda^2/(n-2)}=\dfrac{n-2}{n}$. For $n=10$, $e=0.8$: **not efficient**, although it is the MVUE (an unbiased function of the complete sufficient statistic $\sum X_i$). The bound is not attained because $\lambda$ is not the mean parameter of the family. Efficiency tends to $1$ as $n\to\infty$ (asymptotic efficiency). Section 5.1 reproduces $\mathrm{Var}(\hat\lambda)=0.499$ and $e=0.801$.

**Interpretation.** For the mean parameter the data can be summarised perfectly by $\bar X$ and its variance sits on the CRLB. After a nonlinear reparameterisation the best unbiased estimator is only $80\%$ efficient at $n=10$. The loss is $O(1/n)$ in relative terms, so it matters in small samples only.

### 6.2 A biased estimator and the generalised bound

**Problem.** For exponential data with mean $\theta=3$ and $n=10$ consider $T_c=c\bar X$. Find its bias, the generalised CRLB $[1+b']^2/(nI)$, its variance and its MSE for $c=0.9$, and compare with $\bar X$.

**Given.** $I(\theta)=1/\theta^2$, so $nI=n/\theta^2$; $E[\bar X]=\theta$, $\mathrm{Var}(\bar X)=\theta^2/n=0.9$.

**Step 1 (bias).** $E[T_c]=c\theta$, $b(\theta)=(c-1)\theta=-0.3$ at $\theta=3$.

**Step 2 (bound).** $b'(\theta)=c-1=-0.1$, so $[1+b']^2=c^2=0.81$ and the bound is $\dfrac{0.81\times9}{10}=0.729$.

**Step 3 (variance).** $\mathrm{Var}(T_c)=c^2\mathrm{Var}(\bar X)=0.81\times0.9=0.729$: equal to the bound.

**Step 4 (MSE).** $0.729+(0.3)^2=0.819$ against $0.9$ for $\bar X$.

**Interpretation.** The variance $0.729$ is below the unbiased bound $0.9$: the CRLB applies to *unbiased* estimators only. The MSE is also lower ($0.819<0.9$), so mild shrinkage improves accuracy (Topic 7). But too much shrinkage is harmful: for $c=0.7$ the MSE rises to $1.25$ (Section 5.3 reproduces $0.8186$ and $1.2526$).

### 6.3 Sample size from the bound

**Problem.** A proportion near $p=0.3$ is to be estimated with standard deviation at most $0.01$. What is the smallest $n$ for which an unbiased estimator can possibly achieve this, and how large must $n$ be for $\hat p=\bar X$ to achieve it?

**Approach.** The CRLB is $p(1-p)/n$ and $\bar X$ attains it, so the two answers coincide.

**Step 1.** Need $\dfrac{p(1-p)}{n}\le0.01^2=10^{-4}$, i.e. $n\ge\dfrac{0.21}{10^{-4}}=2100$.

**Step 2.** No unbiased estimator can do better with fewer observations, and $\bar X$ achieves the target at $n=2100$.

**Interpretation.** The CRLB converts a precision requirement directly into a minimum sample size. At $p=0.5$ the requirement is $2500$; proportions near $0.5$ are the most expensive to estimate.

---

## 7. Comparative Analysis

### 7.1 Efficient versus MVUE versus unbiased

| Property | Definition | Guarantee | Existence |
|---|---|---|---|
| Unbiased | $E\hat\theta=\theta$ | no systematic error | may not exist |
| MVUE | smallest variance among unbiased | best unbiased | usually via complete sufficiency |
| Efficient | variance $=1/(nI)$ | cannot be beaten by any unbiased estimator | only for the mean parameter of an exponential family |

Efficient $\Rightarrow$ MVUE, but not conversely.

### 7.2 Examples: bound attained or not ($n=10$)

| Estimator of | Estimator | Variance | CRLB | Efficiency |
|---|---|---|---|---|
| exponential mean $\theta$ | $\bar X$ | $\theta^2/n$ | $\theta^2/n$ | $1$ |
| exponential rate $\lambda$ | $\frac{n-1}{\sum X_i}$ | $\lambda^2/(n-2)$ | $\lambda^2/n$ | $0.8$ |
| normal variance, $\mu$ known | $\frac1n\sum(X_i-\mu)^2$ | $2\sigma^4/n$ | $2\sigma^4/n$ | $1$ |
| normal variance, $\mu$ unknown | $S^2$ | $2\sigma^4/(n-1)$ | $2\sigma^4/n$ | $0.9$ |
| Bernoulli $p$ | $\bar X$ | $p(1-p)/n$ | $p(1-p)/n$ | $1$ |
| uniform $\theta$ | $\frac{n+1}{n}X_{(n)}$ | $\theta^2/(n(n+2))$ | invalid | not defined |

### 7.3 Valid versus invalid use of the bound

| | Regular model | Parameter-dependent support |
|---|---|---|
| Example | normal, Poisson, exponential | uniform $(0,\theta)$ |
| Score has mean zero | yes | no |
| Best variance order | $1/n$ | can be $1/n^2$ |
| CRLB | valid for unbiased estimators | not applicable |

### 7.4 Variance form versus curvature form of $I$

| | $E[U_1^2]$ | $-E[\partial^2\ln f/\partial\theta^2]$ |
|---|---|---|
| Meaning | spread of the score | average curvature |
| Computation | squares of a first derivative | one more derivative, expectation is usually simpler |
| Validity | needs $E[U]=0$ for the equality | needs interchange conditions |
| Sign trap | none | carries a minus sign |

The fundamental difference between *efficient* and *MVUE*: efficiency is a statement relative to a universal bound that may be unattainable; MVUE is a statement relative to the class of unbiased estimators.

---

## 8. Real-World Applications and Case Studies

**Experimental design.** Before collecting data, the CRLB gives the smallest sample size that could possibly meet a precision target (Section 6.3), for clinical trials, surveys and A/B tests. If the bound requires more samples than the budget allows, no estimator can rescue the design.

**Sensor and signal processing.** For a signal in Gaussian noise the Fisher information is the inverse noise variance times the squared sensitivity of the measurement to the parameter, and the CRLB is the standard benchmark for frequency, delay and position estimators (radar, GPS).

**Machine learning.** The Fisher information matrix defines the geometry used by natural gradient descent and by the Laplace approximation to Bayesian posteriors; elastic weight consolidation penalises changes in directions of high Fisher information. The asymptotic covariance of maximum-likelihood parameters of a logistic regression is the inverse information, which gives the standard errors printed by statistical software.

**Quality and reliability.** Lifetimes modelled as exponential: $\bar X$ is the efficient estimator of the mean life, with standard error $\theta/\sqrt n$; the rate $\lambda$ has relative efficiency $(n-2)/n$ for its unbiased estimator, which matters when testing only a few units.

**Complete scenario: choosing the number of test units.** A manufacturer needs the mean lifetime $\theta\approx3000$ hours to within a standard deviation of $300$ hours. The CRLB is $\theta^2/n\le300^2$, so $n\ge(3000/300)^2=100$ failures; no unbiased procedure can do with fewer. If instead the failure *rate* is the reported quantity, the unbiased estimator needs $n-2\ge100$, i.e. $n\ge102$ for the same relative precision, illustrating the small efficiency loss.

**Limitations.** The bound is for unbiased estimators of regular models. Heavy tails, misspecification, small samples with biased but accurate estimators (shrinkage), and parameter-dependent supports are outside its scope.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Applying the CRLB when the regularity conditions fail. For $U(0,\theta)$, $f=1/\theta$ on $(0,\theta)$ has $\theta$-dependent support; the formal value $\theta^2/n$ is not a bound, and the unbiased $\frac{n+1}{n}X_{(n)}$ has variance $\theta^2/(n(n+2))\ll\theta^2/n$. Always state "under regularity conditions" in an exam answer. The bound also applies **only to unbiased estimators** (or, in the general form, to estimators with a known bias function).

> **Watch Out:** Using $I(\theta)$ instead of $nI(\theta)$ in the bound, or forgetting the reparameterisation factor. The bound for $n$ observations is $1/(nI(\theta))$, and for a function $\tau(\theta)$ it is $[\tau'(\theta)]^2/(nI(\theta))$.

> **Watch Out:** Dropping the minus sign in the second-derivative form: $I=-E[\partial^2\ln f/\partial\theta^2]$. Since the log-likelihood is concave near its peak the second derivative is negative on average, and the information must be positive.

> **Watch Out:** Concluding "the MVUE must attain the CRLB". The MVUE is the best unbiased estimator, but the bound may be unattainable. $S^2$ is the MVUE of $\sigma^2$ for normal data with unknown mean, yet its variance $2\sigma^4/(n-1)$ exceeds the CRLB $2\sigma^4/n$. Conversely, failing to attain the bound does **not** prove an estimator is poor.

> **Watch Out:** Believing that no estimator can have variance below the CRLB. Biased estimators can (Section 6.2: $c\bar X$ has variance $0.729<0.9$); the bound is about unbiased estimators, and in terms of MSE the shrunken estimator is genuinely better.

> **Watch Out:** Computing the information in the wrong parameterisation. $I$ for the mean $\theta=1/\lambda$ is $1/\theta^2$ but for the rate it is $1/\lambda^2$; the CRLB for a function $\tau(\theta)$ must be computed with $[\tau']^2$, not by simply transforming the variance of the estimator.

> **Watch Out:** Mixing the unconditional and per-observation quantities: $E[U]=0$ is for any $n$, but $I_n=nI$ only for *independent* observations. For dependent data (time series) the information does not simply add.

---

## 10. Exam-Oriented Questions and Solved Problems

(The exponential example of Section 6.1 is also a model exam answer.)

### Q1 (Fisher information of a Bernoulli sample)

$X_1,\dots,X_n$ iid Bernoulli($p$). Find $I(p)$, the CRLB for unbiased estimators of $p$, and show that $\hat p=\bar X$ is efficient. Evaluate for $n=50$, $p=0.3$.

**Solution.** $\ln f=x\ln p+(1-x)\ln(1-p)$, $x\in\{0,1\}$.
$$\frac{\partial\ln f}{\partial p}=\frac xp-\frac{1-x}{1-p},\qquad\frac{\partial^2\ln f}{\partial p^2}=-\frac{x}{p^2}-\frac{1-x}{(1-p)^2}.$$
$$I(p)=-E[\cdot]=\frac{p}{p^2}+\frac{1-p}{(1-p)^2}=\frac1p+\frac1{1-p}=\frac{1}{p(1-p)}.$$
CRLB $=\dfrac{1}{nI(p)}=\dfrac{p(1-p)}{n}$. Since $\mathrm{Var}(\bar X)=\dfrac{p(1-p)}{n}$, the bound is attained: $\bar X$ is efficient and MVUE. (Attainment form: $U=\sum\big[\frac{X_i}{p}-\frac{1-X_i}{1-p}\big]=\frac{n(\bar X-p)}{p(1-p)}$, linear in $\bar X$.)

Numbers: $n=50$, $p=0.3$: CRLB $=\dfrac{0.3\times0.7}{50}=0.0042$, standard deviation $0.0648$. (Section 5.1: simulated $\mathrm{Var}(\hat p)=0.00420$.) The bound $p(1-p)/n$ is largest at $p=\tfrac12$: proportions near $0.5$ are the hardest to estimate.

### Q2 (normal variance: bound attained or not)

$X_i\sim N(\mu,\sigma^2)$, $n=10$. (a) With $\mu$ known, show $\hat v=\frac1n\sum(X_i-\mu)^2$ is efficient for $v=\sigma^2$. (b) With $\mu$ unknown, find the efficiency of $S^2$.

**Solution.** Use $v=\sigma^2$: $\ln f=-\frac12\ln(2\pi v)-\frac{(x-\mu)^2}{2v}$.
$$\frac{\partial\ln f}{\partial v}=-\frac1{2v}+\frac{(x-\mu)^2}{2v^2},\qquad\frac{\partial^2\ln f}{\partial v^2}=\frac1{2v^2}-\frac{(x-\mu)^2}{v^3}.$$
$E[(X-\mu)^2]=v$, so $I(v)=-\Big[\frac1{2v^2}-\frac v{v^3}\Big]=\frac1{2v^2}$ and CRLB $=\dfrac{2v^2}{n}=\dfrac{2\sigma^4}{n}$.

(a) $\hat v$ is unbiased. Since $(X_i-\mu)^2/\sigma^2\sim\chi^2_1$ (variance 2), $\mathrm{Var}(\hat v)=\dfrac{\sigma^4\cdot2n}{n^2}=\dfrac{2\sigma^4}{n}$: **equals the bound; efficient.** (The score is $\frac{n}{2v^2}(\hat v-v)$, linear in $\hat v$.)

(b) $S^2$ has $\mathrm{Var}(S^2)=\dfrac{2\sigma^4}{n-1}$, so
$$e(S^2)=\frac{2\sigma^4/n}{2\sigma^4/(n-1)}=\frac{n-1}{n}=0.9\quad(n=10).$$
The price for estimating $\mu$ is one degree of freedom, a 10% efficiency loss at $n=10$. $S^2$ is still the MVUE (complete sufficient statistic $(\bar X,S^2)$) even though it misses the bound. Section 5.1 gives $0.2001$ against $0.2$ for $\hat v$ and $0.2222$ against the bound $0.2$ for $S^2$ (efficiency $0.900$).

### Q3 (bound for a function of the parameter, and invalid use)

(a) $X_i\sim\mathrm{Poisson}(\lambda)$. Find the CRLB for unbiased estimators of $\tau(\lambda)=e^{-\lambda}=P(X=0)$ and compare with the Rao-Blackwell estimator $W^*=\big(\frac{n-1}{n}\big)^{\sum X_i}$ for $n=5$, $\lambda=2$ (Topic 7: $\mathrm{Var}(W^*)=0.0090$). (b) For $U(0,\theta)$, $n=10$, $\theta=10$, compute the formal bound $\theta^2/n$ and compare with the actual variance of $\frac{n+1}{n}X_{(n)}$.

**Solution.**

(a) $\ln f=-\lambda+x\ln\lambda-\ln x!$, $\frac{\partial^2\ln f}{\partial\lambda^2}=-\frac{x}{\lambda^2}$, so $I(\lambda)=\dfrac{E[X]}{\lambda^2}=\dfrac1\lambda$ and $I_n=\dfrac n\lambda$. With $\tau'(\lambda)=-e^{-\lambda}$:
$$\mathrm{CRLB}=\frac{e^{-2\lambda}}{n/\lambda}=\frac{\lambda e^{-2\lambda}}{n}.$$
At $n=5$, $\lambda=2$: $\dfrac{2e^{-4}}{5}=\dfrac{2\times0.018316}{5}=0.00733$. The actual variance of the MVUE is $0.0090>0.00733$, so $W^*$ has efficiency $0.00733/0.0090\approx0.81$ (Section 5.2: $0.813$): the MVUE does not attain the bound but improves vastly on the crude estimator $\mathbf 1\{X_1=0\}$ (variance $0.117$).

(b) The formal quantity $1/(nI)$ with $I=1/\theta^2$ is $\theta^2/n=10$. The actual variance is $\dfrac{\theta^2}{n(n+2)}=\dfrac{100}{120}=0.833$, **twelve times smaller than the "bound"**. No contradiction: the regularity condition (support free of $\theta$) fails, so the inequality does not apply.

### Q4 (efficiency as squared correlation)

Show that for the exponential rate, with the unbiased $\hat\lambda=\frac{n-1}{\sum X_i}$, the efficiency equals $\rho(\hat\lambda,U)^2$, and evaluate it for $n=10$.

**Solution.** From the proof, $\mathrm{Cov}(\hat\lambda,U)=\tau'=1$ (unbiased estimator of the parameter itself), so $\rho^2=\dfrac{\mathrm{Cov}^2}{\mathrm{Var}(\hat\lambda)\mathrm{Var}(U)}=\dfrac{1}{\mathrm{Var}(\hat\lambda)\,I_n}=\dfrac{\mathrm{CRLB}}{\mathrm{Var}(\hat\lambda)}=e$. With $I_n(\lambda)=n/\lambda^2$ and $\mathrm{Var}(\hat\lambda)=\lambda^2/(n-2)$: $e=\dfrac{n-2}{n}=0.8$ and $\rho=\sqrt{0.8}=0.894$. Section 5.3 measures the correlation $0.8947$.

### Q5 (information needed for a target precision)

A sensor reading is $N(\mu,\sigma^2)$ with $\sigma=2$. How many independent readings are needed so that an unbiased estimate of $\mu$ has standard deviation at most $0.25$, and what is the Fisher information in that sample?

**Solution.** $I(\mu)=1/\sigma^2=0.25$ per reading, CRLB $=\sigma^2/n=4/n$. Need $4/n\le0.25^2=0.0625$, so $n\ge64$. The information in $64$ readings is $I_n=64\times0.25=16$ and $1/I_n=0.0625$. $\bar X$ attains the bound, so $64$ readings suffice and fewer cannot.

---

## 11. Independent Practice Questions

1. Let $X_1,\dots,X_n$ be iid Poisson($\lambda$). (a) Show $E[U_1]=0$ for the one-observation score and compute $I(\lambda)$ using both the variance form and the second-derivative form. (b) State the CRLB for unbiased estimators of $\lambda$, and show that $\bar X$ attains it, using the attainment condition on the score. (c) Find the CRLB for estimating $\lambda^2$ and decide whether $\bar X^2-\bar X/n$ (unbiased for $\lambda^2$) can attain it.

2. Prove the Cramer-Rao inequality for an unbiased estimator $T$ of $\theta$ from first principles: show that $\mathrm{Cov}(T,U)=1$ and apply the Cauchy-Schwarz inequality. State exactly where each regularity condition is used, and explain why the proof breaks for $X_i\sim U(0,\theta)$.

3. For the normal model $N(\mu,\sigma^2)$ with $\sigma^2$ known, compute the Fisher information for $\mu$ and the CRLB for unbiased estimators of $\mu$. An analyst proposes the sample median as an estimator of $\mu$, whose large-sample variance is $\dfrac{\pi\sigma^2}{2n}$. Compute its asymptotic efficiency and interpret it as a required sample-size multiple relative to $\bar X$.

4. Let $X_1,\dots,X_n$ be iid geometric with $P(X=x)=p(1-p)^{x-1}$, $x=1,2,\dots$ Find $I(p)$ by the second-derivative form, state the CRLB for unbiased estimators of $p$, and determine whether $\bar X$ is efficient for the mean $1/p$.

5. For a Bernoulli($p$) sample let $\psi=\ln\frac{p}{1-p}$ be the log-odds. Use the reparameterisation formula to find the information $I(\psi)$ per observation, and then find the CRLB for unbiased estimators of the variance $p(1-p)$ of one observation, expressed in terms of $p$ and $n$.

---

## 12. Quick Revision Sheet

### Definitions

| Object | Formula |
|---|---|
| Likelihood | $L(\theta)=\prod f(x_i;\theta)$ |
| Log-likelihood | $\ell=\sum\ln f(x_i;\theta)$ |
| Score | $U=\partial\ell/\partial\theta$ |
| Fisher information (1 obs) | $I(\theta)=E[U_1^2]=\mathrm{Var}(U_1)=-E[\partial^2\ln f/\partial\theta^2]$ |
| Information in $n$ obs | $I_n=nI$ |
| Efficiency | $e=\mathrm{CRLB}/\mathrm{Var}(\hat\theta)\le1$ |

*Legend:* $f$ density or PMF, $\theta$ parameter, $U_1$ score of one observation, $T$ an estimator, $\tau(\theta)=E_\theta T$, $b(\theta)$ bias.

### Key results

| Result | Statement |
|---|---|
| Score has mean zero | $E_\theta[U]=0$ (regularity) |
| CRLB (unbiased for $\theta$) | $\mathrm{Var}(\hat\theta)\ge\dfrac1{nI(\theta)}$ |
| CRLB (for $\tau(\theta)$) | $\mathrm{Var}(T)\ge\dfrac{[\tau'(\theta)]^2}{nI(\theta)}$ |
| Biased estimator | $\mathrm{Var}(T)\ge\dfrac{[1+b'(\theta)]^2}{nI(\theta)}$ |
| Reparameterisation | $I_\tau=I_\theta/[\tau'(\theta)]^2$ |
| Proof core | $\mathrm{Cov}(T,U)=\tau'(\theta)$ and Cauchy-Schwarz |
| Attainment | iff $U=k(\theta)[T-\tau(\theta)]$ (mean parameter of exponential family) |
| Efficiency and correlation | $e=\rho(T,U)^2$ for unbiased $T$ |

### Standard values

| Model | $I(\theta)$ | CRLB for $\theta$ | Attained by |
|---|---|---|---|
| Bernoulli($p$) | $1/(p(1-p))$ | $p(1-p)/n$ | $\bar X$ |
| Poisson($\lambda$) | $1/\lambda$ | $\lambda/n$ | $\bar X$ |
| $N(\mu,\sigma^2)$, $\sigma$ known | $1/\sigma^2$ | $\sigma^2/n$ | $\bar X$ |
| $N(\mu,\sigma^2)$, $\mu$ known, $v=\sigma^2$ | $1/(2\sigma^4)$ | $2\sigma^4/n$ | $\frac1n\sum(X_i-\mu)^2$ |
| Exponential, mean $\theta$ | $1/\theta^2$ | $\theta^2/n$ | $\bar X$ |

### Decision rules and assumptions

1. State the regularity conditions: support independent of $\theta$, differentiability, interchange of $\partial_\theta$ and $\int$, finite positive information.
2. The bound applies to **unbiased** estimators (use $[1+b'(\theta)]^2/(nI)$ if the bias $b(\theta)$ is known).
3. Efficient $\Rightarrow$ MVUE; MVUE $\not\Rightarrow$ efficient ($S^2$ has $e=(n-1)/n$; $\hat\lambda=(n-1)/\sum X_i$ has $e=(n-2)/n$).
4. Bound for a function of $\theta$ needs $[\tau'(\theta)]^2$; do not forget the factor $n$.
5. Uniform$(0,\theta)$ violates regularity: the CRLB does not apply and $\frac{n+1}{n}X_{(n)}$ has variance $O(1/n^2)$.
6. Large $I$ means a sharp likelihood and small achievable variance; $1/e$ is the extra sample size an inefficient estimator needs.
7. Sample size for target standard deviation $s$: $n\ge1/(I\,s^2)$.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 7 (bias, MVUE, efficiency), Topic 5 (covariance, Cauchy-Schwarz), Topic 6 (standard error).

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 9, maximum likelihood | solves $U(\theta)=0$; the MLE is asymptotically normal with variance $1/(nI(\theta))$, i.e. asymptotically efficient |
| Topics 10 and 11, intervals and tests | Wald intervals $\hat\theta\pm z/\sqrt{nI(\hat\theta)}$; the score and likelihood-ratio tests are built from $U$ and $\ell$ |
| EAI 6103 | Fisher information matrix in natural gradient, Laplace approximation, elastic weight consolidation; Bayesian posterior asymptotics |

**Suggested reading (established textbooks).**

- G. Casella and R. L. Berger, *Statistical Inference* (Section 7.3: the Cramer-Rao lower bound; efficiency).
- V. K. Rohatgi and A. K. Md. Ehsanes Saleh, *An Introduction to Probability and Statistics* (Fisher information and the Cramer-Rao inequality).
- E. L. Lehmann and G. Casella, *Theory of Point Estimation* (information inequalities; advanced, supplementary).
- S. M. Kay, *Fundamentals of Statistical Signal Processing: Estimation Theory* (CRLB in engineering practice; supplementary).
