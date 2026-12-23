# Maximum Likelihood Estimation (MLE)

*EMC 5103 – Probability and Statistics*

> **Intuition:** Suppose you have seen the data and want to know which version of the world most plausibly produced it. For each candidate value of the parameter, ask: "if this were the truth, how likely would it be to see exactly this data?" Slide the parameter until that likelihood is as large as possible. The winning value is the **maximum likelihood estimate**: the parameter that makes the observed data least surprising. Most of modern machine learning (logistic regression, neural network training with cross-entropy, language models) is maximum likelihood in disguise.

## 1. Introduction and Overview

**What the topic is about.** The likelihood function and how it differs from a probability; the log-likelihood; deriving maximum likelihood estimators (MLEs) by differentiation, with a check that the stationary point is a maximum; boundary cases and several parameters; the invariance property; the large-sample properties (consistency, asymptotic normality, efficiency); and the MLEs of the Bernoulli, binomial, Poisson and normal models.

**Why it is important.** Topic 7 gave criteria for judging an estimator but no systematic way to *construct* one. MLE is that recipe. It works for almost any parametric model, produces estimators with excellent large-sample properties, and delivers standard errors for free through the Fisher information of Topic 8. It is also the principle behind most loss functions used in machine learning.

**The problem it addresses.** Given data and a parametric family $f(x;\theta)$, which parameter value should be reported? MLE answers: the one that assigns the highest density to the data actually observed.

**Relevance within the subject.** It builds on Topic 7 (bias, MSE, consistency), Topic 8 (score, Fisher information, CRLB) and Topic 6 (LLN and CLT, used to prove consistency and asymptotic normality). It leads to Topics 10 and 11 (Wald intervals, likelihood-ratio and score tests) and Topic 12 (statistical reasoning for ML: cross-entropy, MAP, Bayesian updating).

**Prerequisites.** Joint density of iid data; logarithms and differentiation; second-derivative test; Fisher information and the score.

**Major components.**

```mermaid
flowchart TD
    T["Maximum likelihood"]
    T --> L["Likelihood versus<br/>probability"]
    L --> LL["Log-likelihood"]
    LL --> D["Derivation<br/>score = 0, check maximum"]
    D --> B["Boundary cases,<br/>several parameters"]
    D --> M["Standard models<br/>Bernoulli, Poisson, normal"]
    T --> I["Invariance"]
    T --> P["Properties<br/>consistent, normal, efficient"]
    P --> A["Applications in<br/>data science"]
    M --> A
```

*Topic hierarchy. The likelihood and its logarithm lead to the derivation procedure, with invariance and the large-sample properties as supporting results and the model-fitting examples as applications.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Likelihood versus probability

**Definition.** Let $X_1,\dots,X_n$ be iid from $f(x;\theta)$ and let $\mathbf x=(x_1,\dots,x_n)$ be the **observed** data. The **likelihood** is
$$L(\theta;\mathbf x)=\prod_{i=1}^nf(x_i;\theta),$$
and the **MLE** is any value in the parameter space $\Theta$ that maximises it:
$$\hat\theta=\arg\max_{\theta\in\Theta}L(\theta;\mathbf x).$$

**Intuition.** The likelihood is the same formula as the joint PMF or PDF, merely read the other way round: fix the data and vary the parameter. It scores how well each candidate parameter explains what was seen.

**Purpose and significance.** Probability reasons forward (parameter to data); likelihood reasons backward (data to parameter) without needing a prior. This is the foundation of frequentist estimation.

**Detailed explanation.**

| | Probability / density | Likelihood |
|---|---|---|
| Written as | $f(\mathbf x;\theta)$ | $L(\theta;\mathbf x)=\prod_{i=1}^nf(x_i;\theta)$ |
| Fixed | the parameter $\theta$ | the data $\mathbf x$ |
| Varies | the data $\mathbf x$ | the parameter $\theta$ |
| Sums or integrates to 1? | yes, over $\mathbf x$ | **no**, over $\theta$ |
| Answers | "how probable is this data, given $\theta$?" | "how well does $\theta$ explain this data?" |

The likelihood is **not** the probability that $\theta$ takes a value (that would need a prior and Bayes' rule); for continuous data it is a density, not a probability, and can exceed $1$. Only **ratios** of likelihoods are meaningful: $L(\theta_1)/L(\theta_2)$ tells how many times better $\theta_1$ explains the data than $\theta_2$. The MLE, as an estimator $\hat\theta(X_1,\dots,X_n)$, is a random variable with a sampling distribution like any estimator (Topic 7).

**Types.** Likelihood of discrete data (product of PMFs), of continuous data (product of densities), of grouped or censored data (probabilities of intervals), and conditional likelihood (regression).

**Formulation.** *Legend:* $f(x;\theta)$: density or PMF; $L$: likelihood; $\Theta$: parameter space. *Meaning:* the plausibility of $\theta$ given the data. *Reasoning:* independence turns the joint density into a product. *Assumptions:* iid sample from the assumed family. *Use:* start of every derivation. *Example:* Bernoulli: $L(p)=p^s(1-p)^{n-s}$ with $s=\sum x_i$.

**Short example.** Seven successes in twenty trials: $L(0.35)/L(0.5)=2.49$ (Section 5.1): the data are about $2.5$ times more likely if $p=0.35$ than if $p=0.5$.

**Visual representation.**

```mermaid
flowchart LR
    P["Parameter theta (fixed)"] -->|"probability f(x; theta)<br/>varies the data"| D["Data x"]
    D2["Data x (fixed)"] -->|"likelihood L(theta; x)<br/>varies the parameter"| Q["Parameter theta"]
```

*The same formula read in two directions: as a probability distribution over data (left) and as a likelihood function over parameters (right).*

**Practical relevance.** Every model-fitting procedure (regression, classification, language modelling) picks the parameters under which the training data have the highest likelihood.

### 2.2 Log-likelihood

**Definition.** $\ell(\theta)=\ln L(\theta)=\sum_{i=1}^n\ln f(x_i;\theta)$.

**Intuition.** Taking logs converts products into sums, which are far easier to differentiate and to compute with.

**Purpose and significance.** It makes the mathematics and the numerics tractable without changing the answer.

**Detailed explanation.** *Why it is allowed:* $\ln$ is strictly increasing, so $L$ and $\ell$ are maximised at the same $\theta$. *Why it helps:*

1. A product of $n$ terms becomes a sum, so derivatives are easy (no product rule on $n$ factors).
2. Densities in exponential families contain exponentials, and $\ln$ cancels them.
3. Numerical stability: a product of hundreds of numbers below $1$ underflows to $0$ in floating point; the sum of logs does not (Section 5.3: the product of $1000$ normal densities prints $0.0$, while the sum of logs is $-1408.32$).
4. Additivity makes the LLN and CLT apply (the score is a sum of iid terms; Topic 8).

In ML terms, minimising the **negative log-likelihood** $-\ell(\theta)$ is the same as minimising the cross-entropy loss (classification) or the squared error (Gaussian noise regression, Section 5.3).

**Types.** Log-likelihood, negative log-likelihood (loss), average log-likelihood $\ell/n$ (converges to an expected value by the LLN), profile log-likelihood (nuisance parameters maximised out).

**Formulation.** *Legend:* $\ell$: log-likelihood. *Meaning:* total log-density of the data under $\theta$. *Reasoning:* $\ln\prod=\sum\ln$. *Assumptions:* positive likelihood. *Use:* always differentiate $\ell$, never $L$. *Example:* Poisson: $\ell=-n\lambda+\sum x_i\ln\lambda-\sum\ln x_i!$.

**Short example.** For the Bernoulli data above $\ell(p)=7\ln p+13\ln(1-p)$ is maximal at $0.35$ with $\ell=-12.949$; this matches the grid search of Section 5.1.

**Visual representation.**

```mermaid
flowchart LR
    A["L(theta)<br/>product of n terms"] -->|"take ln"| B["l(theta)<br/>sum of n terms"]
    B --> C["same maximiser,<br/>easy derivative, no underflow"]
```

*The logarithm preserves the location of the maximum while simplifying the function.*

**Practical relevance.** Every deep-learning loss function (cross-entropy, Gaussian negative log-likelihood) is a negative log-likelihood; all implementations work with logs for stability.

### 2.3 Deriving an MLE: the procedure and the maximum check

**Definition.** The **likelihood equation** is $\partial\ell/\partial\theta=0$; a solution is a candidate MLE, accepted only after the second-order check.

**Intuition.** The top of a hill has zero slope and the surface curves downwards.

**Purpose and significance.** A critical point may be a minimum or a saddle; the check prevents reporting a wrong value.

**Detailed explanation.**

1. Write down $L(\theta)$ and take logs.
2. Differentiate and solve $\dfrac{\partial\ell}{\partial\theta}=0$.
3. **Check it is a maximum**: $\dfrac{\partial^2\ell}{\partial\theta^2}\Big|_{\hat\theta}<0$ (for several parameters: the Hessian matrix is negative definite). A critical point is not automatically a maximum.
4. Compare with boundary values of the parameter space.

**Types.** Closed-form MLEs (Section 2.7) and numerical MLEs (Newton-Raphson, gradient methods, Section 5.3).

**Formulation.** *Legend:* $\hat\theta$: solution; $\ell''$: second derivative. *Meaning:* stationary point with downward curvature. *Reasoning:* second-derivative test. *Assumptions:* $\ell$ differentiable and $\hat\theta$ interior. *Use:* every derivation. *Example:* Bernoulli: $\ell''=-\frac{s}{p^2}-\frac{n-s}{(1-p)^2}<0$.

**Short example.** Poisson: $\ell'=-n+\sum x_i/\lambda=0\Rightarrow\hat\lambda=\bar x$ and $\ell''=-\sum x_i/\lambda^2<0$.

**Visual representation.**

```mermaid
flowchart TD
    A["Write L(theta) = product of f(x_i; theta)"] --> B["Take logs: l(theta) = sum ln f(x_i; theta)"]
    B --> C["Differentiate: score U(theta) = dl/dtheta"]
    C --> D["Solve U(theta) = 0 (likelihood equation)"]
    D --> E{"Second-derivative test:<br/>l''(theta-hat) < 0 ?"}
    E -- yes --> F["Interior maximum: theta-hat is the MLE"]
    E -- no --> G["Not a maximum: check other roots"]
    A --> H{"Support depends on theta,<br/>or derivative never zero?"}
    H -- yes --> I["Boundary case: maximise L directly,<br/>by inspection"]
```

*The derivation procedure, with the exceptional route for boundary cases.*

**Practical relevance.** Software reports a convergence flag and the Hessian; a Hessian that is not negative definite signals a saddle point or an unidentifiable parameter.

### 2.4 Boundary cases and several parameters

**Definition.** A **boundary case** is one in which the likelihood equation has no interior solution or the support depends on $\theta$.

**Intuition.** If the likelihood is monotone, the best value sits at the edge of what is allowed.

**Purpose and significance.** Calculus alone fails here; recognising the pattern prevents wrong answers.

**Detailed explanation.** *Example: $U(0,\theta)$.* $L(\theta)=\theta^{-n}$ if $\theta\ge\max x_i$ and $0$ if $\theta<\max x_i$ (any $\theta$ below the largest observation makes the data impossible). $\theta^{-n}$ decreases in $\theta$, so $L$ is largest at the smallest allowed value:
$$\hat\theta_{\text{MLE}}=X_{(n)}=\max_iX_i.$$
The derivative of $\ln L=-n\ln\theta$ is $-n/\theta\ne0$: setting the score to zero has no solution. This MLE is biased (Topic 7: $E[X_{(n)}]=\frac n{n+1}\theta$); the CRLB does not apply (support depends on $\theta$). *Other boundary situations:* a parameter restricted to $[0,1]$ where the root falls outside (take the nearest endpoint); all-success data in a Bernoulli model, $\hat p=1$.

*Several parameters.* For $\boldsymbol\theta=(\theta_1,\dots,\theta_k)$ solve the **simultaneous** equations $\partial\ell/\partial\theta_j=0$, $j=1,\dots,k$, and verify that the Hessian $H=\big[\partial^2\ell/\partial\theta_j\partial\theta_m\big]$ is negative definite at the solution. Parameters may be estimated in stages (solve for $\mu$, substitute, then solve for $\sigma^2$).

**Types.** Monotone likelihood; support-dependent; constrained parameter space; multi-parameter with nuisance parameters.

**Formulation.** *Legend:* $X_{(n)}$: sample maximum; $H$: Hessian. *Meaning:* the maximiser lies at the admissibility boundary. *Reasoning:* the likelihood is zero below the maximum observation and decreasing above it. *Assumptions:* uniform model. *Use:* inspect the likelihood directly. *Example:* data $2.1,4.7,3.3,1.8$: $\hat\theta=4.7$.

**Short example.** For the sample above $L(4.7)=2.05\times10^{-3}$ and $L(6)=7.72\times10^{-4}$ (Section 5.1); values below $4.7$ have likelihood $0$.

**Visual representation.**

```mermaid
flowchart LR
    A["theta below max x"] --> B["L = 0 (data impossible)"]
    C["theta = max x"] --> D["L = theta^-n, the largest value"]
    E["theta above max x"] --> F["L = theta^-n, decreasing"]
    B --> G["MLE = max x"]
    D --> G
    F --> G
```

*The shape of the uniform likelihood: zero, then a jump to its maximum at $\max x_i$, then a decline.*

**Practical relevance.** Estimating the range of a quantity from its extremes (maximum latency, capacity) is a boundary problem; MLE converges at rate $1/n$ and needs a bias correction.

### 2.5 Invariance property

**Definition.** If $\hat\theta$ is the MLE of $\theta$, then for any function $g$ the MLE of $\tau=g(\theta)$ is $g(\hat\theta)$.

**Intuition.** Renaming the parameter does not change which world explains the data best.

**Purpose and significance.** Derived quantities (standard deviations, probabilities, odds) can be estimated by plugging in.

**Detailed explanation.** For one-to-one $g$ reparameterise the likelihood in terms of $\tau$: $L^*(\tau)=L(g^{-1}(\tau))$. Its maximum occurs where $g^{-1}(\tau)=\hat\theta$, i.e. $\tau=g(\hat\theta)$. For non-injective $g$ define $L^*(\tau)=\sup_{\theta:g(\theta)=\tau}L(\theta)$; the same conclusion holds. *Contrast with unbiasedness:* unbiasedness is *not* invariant ($E[S]\ne\sigma$), but the MLE principle is.

**Types.** One-to-one (reparameterisation) and many-to-one (functions such as $\theta^2$).

**Formulation.** *Legend:* $g$: any function; $\tau=g(\theta)$. *Meaning:* plug-in estimation. *Reasoning:* the likelihood value at the best $\theta$ is the profile likelihood value of $\tau$. *Assumptions:* none beyond the model. *Use:* $\hat\sigma=\sqrt{\widehat{\sigma^2}}$. *Example:* Poisson: MLE of $P(X=0)=e^{-\lambda}$ is $e^{-\bar x}$.

**Short example.** $\hat p=0.35$ gives the MLE of the odds $\hat p/(1-\hat p)=0.5385$ (Section 5.1).

**Visual representation.**

```mermaid
flowchart LR
    A["Data"] --> B["MLE theta-hat"]
    B --> C["g(theta-hat)"]
    A --> D["Reparameterise with tau = g(theta)"]
    D --> E["MLE tau-hat"]
    C --- E
```

*Both routes (estimate then transform, or transform then estimate) give the same answer.*

**Practical relevance.** Standard deviations, rates, probabilities and odds are obtained without re-deriving anything.

### 2.6 Properties of the MLE (supporting concepts)

**Definition.** Under the regularity conditions of Topic 8 and iid data, with $\theta_0$ the true parameter, the MLE is consistent, asymptotically normal and asymptotically efficient.

**Intuition.** With enough data the likelihood becomes sharply peaked near the truth, and its shape near the peak is a Gaussian whose width is the Fisher information.

**Purpose and significance.** These properties justify using the MLE even when no finite-sample optimality is available, and give standard errors.

**Detailed explanation.**

| Property | Statement | Comment |
|---|---|---|
| **Consistency** | $\hat\theta_n\xrightarrow{P}\theta_0$ | with enough data the MLE homes in on the truth |
| **Asymptotic normality** | $\sqrt n\,(\hat\theta_n-\theta_0)\xrightarrow{d}N\!\big(0,\ 1/I(\theta_0)\big)$, i.e. $\hat\theta_n\approx N\big(\theta_0,\ 1/(nI(\theta_0))\big)$ | enables standard errors and confidence intervals |
| **Asymptotic efficiency** | asymptotic variance equals the Cramer-Rao bound $1/(nI)$ | no consistent, asymptotically unbiased estimator does better in large samples |
| **Invariance** | MLE of $g(\theta)$ is $g(\hat\theta)$ | exact for any $n$ |
| **Bias** | may be biased in finite samples | bias is $O(1/n)$ |

**Standard error in practice.** Replace $I(\theta_0)$ by $I(\hat\theta)$ (or by the observed information $-\ell''(\hat\theta)$): $\widehat{\mathrm{se}}(\hat\theta)=1/\sqrt{nI(\hat\theta)}$. Approximate $95\%$ interval: $\hat\theta\pm1.96\,\widehat{\mathrm{se}}$ (Topic 10).

**Caveat.** These are **large-sample** results. For small $n$ the MLE can be biased and its variance may exceed the CRLB; and the properties fail when regularity fails (e.g. $U(0,\theta)$, where the MLE converges at rate $1/n$ with a non-normal limit).

**Types.** Weak and strong consistency; $\sqrt n$-asymptotics; asymptotic relative efficiency; multivariate version with the information matrix.

**Formulation.** *Legend:* $\theta_0$: true value; $I$: Fisher information per observation. *Meaning:* large-sample distribution of the MLE. *Reasoning:* Section 4.3. *Assumptions:* regularity, iid, identifiable model. *Use:* standard errors and intervals. *Example:* Bernoulli: $\hat p\approx N\big(p,\,p(1-p)/n\big)$.

**Short example.** For the exponential rate with $n=500$: simulated mean ratio $1.0019$, scaled variance $1.0031$ (theory $1$) and skewness $0.189$: close to the asymptotic normal behaviour (Section 5.2). At $n=5$ they are $1.25$, $2.56$ and $3.06$: far from it.

**Visual representation.**

```mermaid
flowchart LR
    A["n small<br/>biased, skewed, variance above CRLB"] --> B["n moderate<br/>bias O(1/n)"] --> C["n large<br/>approx N(theta, 1/(n I)), efficient"]
```

*The MLE improves with sample size: small-sample behaviour can be poor, large-sample behaviour is optimal.*

**Practical relevance.** Standard errors reported by statistical software are exactly $1/\sqrt{nI(\hat\theta)}$ or its observed-information analogue.

### 2.7 MLEs of the standard models

**Definition.** Closed-form MLEs for the four models of the syllabus.

**Intuition.** In each case the MLE is the sample analogue of the population parameter: the sample proportion, the sample average, the sample variance.

**Purpose and significance.** These are the building blocks used throughout the rest of the course and in applications.

**Detailed explanation.**

*Bernoulli($p$).* $L=p^{s}(1-p)^{n-s}$ with $s=\sum x_i$; $\ell=s\ln p+(n-s)\ln(1-p)$.
$$\frac{d\ell}{dp}=\frac sp-\frac{n-s}{1-p}=0\ \Rightarrow\ \hat p=\frac sn=\bar x.$$
Second derivative $-\frac s{p^2}-\frac{n-s}{(1-p)^2}<0$: maximum. Asymptotic variance $p(1-p)/n$ (equals the CRLB).

*Binomial($N,p$) with $k$ successes observed.* $L=\binom Nkp^k(1-p)^{N-k}$ gives $\hat p=k/N$: the binomial coefficient does not depend on $p$ so it drops out. (For $m$ binomial observations $k_1,\dots,k_m$ each with $N$ trials: $\hat p=\sum k_j/(mN)$.)

*Poisson($\lambda$).* $\ell=-n\lambda+\big(\sum x_i\big)\ln\lambda-\sum\ln x_i!$, so $\dfrac{d\ell}{d\lambda}=-n+\dfrac{\sum x_i}{\lambda}=0\Rightarrow\hat\lambda=\bar x$. Second derivative $-\sum x_i/\lambda^2<0$.

*Exponential (rate $\lambda$).* $\ell=n\ln\lambda-\lambda\sum x_i$, $\hat\lambda=n/\sum x_i=1/\bar x$. Biased: $E[\hat\lambda]=\frac{n}{n-1}\lambda$, but consistent, asymptotically unbiased and asymptotically efficient.

*Normal $N(\mu,\sigma^2)$, both unknown.*
$$\ell(\mu,\sigma^2)=-\frac n2\ln(2\pi\sigma^2)-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i-\mu)^2.$$
With $v=\sigma^2$:
$$\frac{\partial\ell}{\partial\mu}=\frac1v\sum(x_i-\mu)=0\ \Rightarrow\ \hat\mu=\bar x,$$
$$\frac{\partial\ell}{\partial v}=-\frac{n}{2v}+\frac{1}{2v^2}\sum(x_i-\mu)^2=0\ \Rightarrow\ \hat v=\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$$
(after substituting $\mu=\hat\mu$). Hessian at $(\hat\mu,\hat v)$: $\ell_{\mu\mu}=-n/\hat v<0$, $\ell_{\mu v}=-\frac{1}{\hat v^2}\sum(x_i-\hat\mu)=0$, $\ell_{vv}=\frac n{2\hat v^2}-\frac{n\hat v}{\hat v^3}=-\frac{n}{2\hat v^2}<0$: negative definite, so a maximum. The MLE of $\sigma^2$ divides by $n$, so it is **biased**: $E[\hat\sigma^2]=\frac{n-1}{n}\sigma^2$ (Topic 7); the unbiased $S^2$ divides by $n-1$. Both are consistent. By invariance $\hat\sigma=\sqrt{\hat\sigma^2}$.

**Types.** Summary:

| Model | MLE | Unbiased? |
|---|---|---|
| Bernoulli / Binomial | $\hat p=\bar x$ (or $k/N$) | yes |
| Poisson | $\hat\lambda=\bar x$ | yes |
| Exponential (rate) | $\hat\lambda=1/\bar x$ | no, $E=\frac n{n-1}\lambda$ |
| Normal mean | $\hat\mu=\bar x$ | yes |
| Normal variance | $\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$ | no, factor $\frac{n-1}n$ |
| $U(0,\theta)$ | $X_{(n)}$ | no, $E=\frac n{n+1}\theta$ |

**Formulation.** *Legend:* $s=\sum x_i$; $k$ successes in $N$ trials; $v=\sigma^2$. *Meaning:* closed-form maximisers. *Reasoning:* the derivations above. *Assumptions:* iid from the stated model. *Use:* quote and apply. *Example:* Section 6.1.

**Short example.** The counts $2,0,3,1,4,2,2,1$ give $\hat\lambda=15/8=1.875$ errors per hour and, by invariance, $e^{-1.875}=0.1534$ for the probability of an error-free hour (Section 5.1).

**Visual representation.**

```mermaid
flowchart TD
    M["Model"] --> B["Bernoulli, Binomial<br/>p-hat = sample proportion"]
    M --> P["Poisson<br/>lambda-hat = sample mean"]
    M --> E["Exponential<br/>lambda-hat = 1 / sample mean"]
    M --> N["Normal<br/>mu-hat = mean<br/>var-hat = mean squared deviation"]
```

*A map from model to MLE: all are sample analogues of the parameter.*

**Practical relevance.** Link to regression: with $y_i\sim N(\mathbf w^\top\mathbf x_i,\sigma^2)$, maximising the likelihood in $\mathbf w$ minimises $\sum(y_i-\mathbf w^\top\mathbf x_i)^2$: least squares *is* Gaussian MLE (Section 5.3). Bernoulli noise gives logistic regression with the cross-entropy loss.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why the MLE is consistent: the likelihood as an average

Divide the log-likelihood by $n$: $\frac1n\ell(\theta)=\frac1n\sum\ln f(X_i;\theta)\xrightarrow{P}E_{\theta_0}[\ln f(X;\theta)]$ by the LLN. This limit, as a function of $\theta$, is maximised at $\theta=\theta_0$: by Jensen's inequality, $E_{\theta_0}\big[\ln\frac{f(X;\theta)}{f(X;\theta_0)}\big]\le\ln E_{\theta_0}\big[\frac{f(X;\theta)}{f(X;\theta_0)}\big]=\ln1=0$, with equality only if $\theta=\theta_0$ (identifiability). The data maximiser therefore converges to the true maximiser: consistency. The quantity $E_{\theta_0}[\ln f(X;\theta_0)-\ln f(X;\theta)]$ is the Kullback-Leibler divergence, so the MLE minimises the KL divergence between the empirical distribution and the model.

### 3.2 Why the MLE is asymptotically normal and efficient

Expand the score around $\theta_0$ (Section 4.3): the error $\hat\theta-\theta_0$ is the score divided by the information. The score is a sum of iid mean-zero terms (CLT: normal with variance $nI$), and the information concentrates (LLN). The ratio is normal with variance $nI/(nI)^2=1/(nI)$: exactly the CRLB. This is why the MLE is asymptotically efficient.

### 3.3 When calculus is not enough

If no closed form exists (logistic regression, mixture models), the likelihood equation is solved iteratively: **Newton-Raphson** $\theta^{(t+1)}=\theta^{(t)}-\ell'(\theta^{(t)})/\ell''(\theta^{(t)})$, whose Hessian is the negative observed information; **Fisher scoring** replaces $-\ell''$ by $nI$; gradient methods (BFGS, SGD) scale to large models. The inverse Hessian at the optimum gives the standard errors (Section 5.3). For latent-variable models the EM algorithm is used (supplementary).

### 3.4 Likelihood, regularisation and MAP

MLE has no mechanism against overfitting: it fits noise. Adding a prior $\pi(\theta)$ gives the **maximum a posteriori** estimate $\arg\max[\ell(\theta)+\ln\pi(\theta)]$. A Gaussian prior on weights adds an $\ell_2$ penalty (ridge, weight decay), a Laplace prior an $\ell_1$ penalty (lasso). Section 5.3 shows the weights shrinking as the penalty grows.

**Assumptions and limits.** MLE relies on the assumed model family; with misspecification it estimates the member of the family closest to the truth in KL divergence. Large-sample properties fail when regularity fails, and for small $n$ the MLE may be biased or have a variance well above the CRLB (Section 5.2).

---

## 4. Mathematical Foundations and Derivations

### 4.1 Invariance (proof for one-to-one $g$)

Let $\tau=g(\theta)$ with $g$ one-to-one. The likelihood of $\tau$ is $L^*(\tau)=L(g^{-1}(\tau))$, since both describe the same distribution. $L^*$ is maximised when $g^{-1}(\tau)$ maximises $L$, i.e. $g^{-1}(\tau)=\hat\theta$, so $\hat\tau=g(\hat\theta)$. $\blacksquare$

**Worked example.** Poisson $\bar x=1.875$: $\widehat{e^{-\lambda}}=e^{-1.875}=0.1534$.

### 4.2 Bias of two MLEs

*Normal variance.* $E\big[\sum(X_i-\bar X)^2\big]=(n-1)\sigma^2$ (Topic 7), so $E[\hat\sigma^2]=\frac{n-1}n\sigma^2$.

*Exponential rate.* $\sum X_i\sim\mathrm{Gamma}(n,\text{rate }\lambda)$ and $E[1/\sum X_i]=\frac{\lambda}{n-1}$, so $E[\hat\lambda]=E[n/\sum X_i]=\frac{n}{n-1}\lambda$. Bias $\frac{\lambda}{n-1}$, which is $O(1/n)$. Simulation: the mean ratio is $1.2501$, $1.1118$, $1.0200$, $1.0019$ for $n=5,10,50,500$ (theory $1.25,\ 1.1111,\ 1.0204,\ 1.0020$).

### 4.3 Asymptotic normality (sketch)

Expand the score around $\theta_0$: $0=U(\hat\theta)\approx U(\theta_0)+(\hat\theta-\theta_0)\,U'(\theta_0)$, so
$$\hat\theta-\theta_0\approx\frac{U(\theta_0)}{-U'(\theta_0)}.$$
By the CLT $U(\theta_0)/\sqrt n\to N(0,I)$ (a sum of iid mean-zero terms with variance $I$ each), and by the LLN $-U'(\theta_0)/n\to I$. Hence
$$\sqrt n(\hat\theta-\theta_0)\to N\Big(0,\frac{I}{I^2}\Big)=N\Big(0,\frac1I\Big).$$
**Interpretation.** The MLE is a ratio of a normal numerator to a nearly constant denominator.

### 4.4 Fisher information of the standard models and the standard errors

From Topic 8: Bernoulli $I=\frac1{p(1-p)}$, Poisson $I=\frac1\lambda$, normal mean $I=\frac1{\sigma^2}$, normal variance $I=\frac1{2\sigma^4}$. Hence $\widehat{\mathrm{se}}(\hat p)=\sqrt{\hat p(1-\hat p)/n}$, $\widehat{\mathrm{se}}(\hat\lambda)=\sqrt{\hat\lambda/n}$, $\widehat{\mathrm{se}}(\hat\mu)=\hat\sigma/\sqrt n$, $\widehat{\mathrm{se}}(\hat\sigma^2)=\hat\sigma^2\sqrt{2/n}$.

### 4.5 Least squares as Gaussian maximum likelihood

For $y_i=\mathbf w^\top\mathbf x_i+\varepsilon_i$, $\varepsilon_i\sim N(0,\sigma^2)$ iid: $\ell(\mathbf w,\sigma^2)=-\frac n2\ln(2\pi\sigma^2)-\frac{1}{2\sigma^2}\sum(y_i-\mathbf w^\top\mathbf x_i)^2$. For any $\sigma^2$ the maximiser over $\mathbf w$ minimises the sum of squares, so $\hat{\mathbf w}$ is the least-squares solution, and then $\hat\sigma^2=\frac1n\sum(y_i-\hat{\mathbf w}^\top\mathbf x_i)^2$ (the mean squared residual).

---

## 5. Executable Models (Python)

### 5.1 Closed-form MLEs checked numerically

**Pseudocode.**

```text
Bernoulli: evaluate l(p) = 7 ln p + 13 ln(1-p) on a grid; argmax
           likelihood ratio <- exp(l(0.35) - l(0.5))
Normal: minimise the negative log-likelihood from (mu, var) = (4, 1)
        compare with the sample mean and the divisor-n variance
        standard errors <- sqrt(var / n), sqrt(2 var^2 / n)
Poisson: lambda-hat <- mean; P(0) <- exp(-lambda-hat)
Uniform: theta-hat <- max; unbiased <- (n+1)/n max
```

```python
import numpy as np
from scipy.optimize import minimize

# Bernoulli / binomial: 7 conversions in 20 trials
g = np.linspace(0.01, 0.99, 9801)
ll = 7 * np.log(g) + 13 * np.log(1 - g)
print("grid MLE %.2f" % g[ll.argmax()])
l35 = 7 * np.log(0.35) + 13 * np.log(0.65)
l50 = 20 * np.log(0.5)
print("l(0.35) %.3f  l(0.5) %.3f  ratio %.2f"
      % (l35, l50, np.exp(l35 - l50)))
p = 0.35
se = (p * (1 - p) / 20) ** 0.5
print("odds %.4f  se %.4f" % (p / (1 - p), se))

# Normal, both parameters unknown: numerical versus closed form
x = np.array([4.2, 5.1, 3.8, 4.9, 5.5, 4.5])
n = len(x)
def nll(t):
    quad = ((x - t[0]) ** 2).sum() / (2 * t[1])
    return n / 2 * np.log(2 * np.pi * t[1]) + quad
r = minimize(nll, [4, 1], method="Nelder-Mead",
             options=dict(xatol=1e-9, fatol=1e-12))
print("numeric", np.round(r.x, 4), " closed",
      round(x.mean(), 4), round(x.var(), 4))
print("s2 (n-1) %.4f  max loglik %.3f" % (x.var(ddof=1), -r.fun))
print("se(mu) %.4f  se(var) %.4f"
      % ((x.var() / n) ** 0.5, (2 * x.var() ** 2 / n) ** 0.5))

# Poisson hourly error counts
c = np.array([2, 0, 3, 1, 4, 2, 2, 1])
lam = c.mean()
print("lam %.3f  P0 %.4f  se %.3f  s2 %.2f"
      % (lam, np.exp(-lam), (lam / len(c)) ** 0.5, c.var(ddof=1)))

# Uniform(0, theta): boundary MLE
u = np.array([2.1, 4.7, 3.3, 1.8])
print("mle %.1f  unbiased %.3f  L(4.7) %.2e  L(6) %.2e"
      % (u.max(), 5 / 4 * u.max(), 4.7**-4, 6.0**-4))
```

*Output:*

```text
grid MLE 0.35
l(0.35) -12.949  l(0.5) -13.863  ratio 2.49
odds 0.5385  se 0.1067
numeric [4.6667 0.3222]  closed 4.6667 0.3222
s2 (n-1) 0.3867  max loglik -5.116
se(mu) 0.2317  se(var) 0.1860
lam 1.875  P0 0.1534  se 0.484  s2 1.55
mle 4.7  unbiased 5.875  L(4.7) 2.05e-03  L(6) 7.72e-04
```

**Reading the output.** The grid search returns $0.35=7/20$. The log-likelihoods are $-12.949$ and $-13.863$, a likelihood ratio of $2.49$. The odds estimate is $0.5385$ and $\widehat{\mathrm{se}}(\hat p)=0.1067$. For the six measurements the numerical optimiser reproduces the closed form $(4.6667,\ 0.3222)$; the unbiased variance is $0.3867$; the maximised log-likelihood is $-5.116$; the standard errors are $0.2317$ for $\mu$ and $0.1860$ for $\sigma^2$. The Poisson counts give $\hat\lambda=1.875$, $\widehat{P(0)}=0.1534$, standard error $0.484$ and sample variance $1.55$ (close to the mean, as a Poisson model implies). The uniform sample has $\hat\theta=4.7$, unbiased $5.875$, and likelihood ratio $L(4.7)/L(6)=2.65$.

**Complexity.** Closed forms are $O(n)$; the grid is $O(\text{grid size})$; Nelder-Mead needs a few hundred function evaluations of cost $O(n)$. **Edge cases:** the optimiser needs a positive starting variance; for the Bernoulli grid the end points $0$ and $1$ are excluded because $\ln0=-\infty$.

### 5.2 Finite-sample behaviour of MLEs

**Pseudocode.**

```text
exponential rate: for n in sizes
    simulate reps samples; lambda-hat <- 1 / mean
    report mean(lambda-hat)/lambda, n var / lambda^2, skewness
normal variance: compare divisor n (MLE) with n - 1 on bias and MSE
Wald interval: phat +/- 1.96 sqrt(phat (1-phat) / n)
    coverage <- fraction of intervals containing the true p
```

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(5)
lam, reps = 2.0, 100_000

# Exponential rate: MLE 1/xbar. Bias n/(n-1), variance, normality
print("   n  mean/lam  var*n/lam^2  skew   (theory n/(n-1))")
for n in (5, 10, 50, 500):
    x = rng.exponential(1 / lam, (reps, n))
    mle = 1 / x.mean(axis=1)
    z = (mle - mle.mean()) / mle.std()
    print("%4d  %.4f    %.4f    %6.3f  %.4f"
          % (n, mle.mean() / lam, mle.var() * n / lam**2,
             (z**3).mean(), n / (n - 1)))

# Normal variance: MLE (divide by n) versus unbiased (n - 1)
print("   n  E[mle]/s2  E[S2]/s2  mse(mle)  mse(S2)")
for n in (5, 50, 100):
    z = rng.normal(0, 1, (reps, n))
    a, b = z.var(axis=1), z.var(axis=1, ddof=1)
    print("%4d  %.4f    %.4f   %.4f   %.4f"
          % (n, a.mean(), b.mean(), ((a - 1) ** 2).mean(),
             ((b - 1) ** 2).mean()))

# Wald interval phat +/- 1.96 se for a Bernoulli proportion
print("   n     p  coverage of the 95 percent Wald interval")
for n, p in ((20, 0.35), (100, 0.35), (20, 0.05), (400, 0.05)):
    ph = rng.binomial(n, p, reps) / n
    se = np.sqrt(ph * (1 - ph) / n)
    cov = ((ph - 1.96 * se <= p) & (p <= ph + 1.96 * se)).mean()
    print("%4d  %.2f  %.4f" % (n, p, cov))
```

*Output:*

```text
   n  mean/lam  var*n/lam^2  skew   (theory n/(n-1))
   5  1.2501    2.5577     3.055  1.2500
  10  1.1118    1.5596     1.660  1.1111
  50  1.0200    1.0866     0.579  1.0204
 500  1.0019    1.0031     0.189  1.0020
   n  E[mle]/s2  E[S2]/s2  mse(mle)  mse(S2)
   5  0.7973    0.9966   0.3586   0.4962
  50  0.9793    0.9993   0.0400   0.0412
 100  0.9898    0.9997   0.0200   0.0203
   n     p  coverage of the 95 percent Wald interval
  20  0.35  0.9363
 100  0.35  0.9404
  20  0.05  0.6367
 400  0.05  0.9267
```

**Reading the output.** For the exponential rate the bias factor $n/(n-1)$ is reproduced ($1.2501$ at $n=5$ down to $1.0019$ at $n=500$). The scaled variance tends to $1$, the value of the CRLB, and the skewness falls from $3.055$ to $0.189$: the MLE becomes normal only for large $n$. For the normal variance the MLE has the lower MSE in each case ($0.3586$ against $0.4962$ at $n=5$; $0.0400$ against $0.0412$ at $n=50$) although it is biased low ($0.7973$ at $n=5$); the difference vanishes as $n$ grows. The Wald interval shows the limits of asymptotics: $93.6\%$ coverage at $n=20$, $p=0.35$ and $94.0\%$ at $n=100$, but only $63.8\%$ at $n=20$, $p=0.05$, improving to $92.5\%$ at $n=400$.

**Complexity.** $O(\text{reps}\times n)$. **Edge cases:** when $\hat p=0$ the Wald standard error is $0$ and the interval degenerates; the poor coverage at small $np$ comes from this and from skewness.

### 5.3 Underflow, numerical MLE, regularisation and least squares

**Pseudocode.**

```text
underflow: product of 1000 densities versus sum of logs
logistic regression: nll(w) <- sum(log(1 + e^z) - y z), z <- X w
    gradient <- X^T (p - y); minimise with BFGS
    standard errors <- sqrt(diag(inverse(X^T diag(p(1-p)) X)))
penalised: add lambda * sum of squared weights (not the intercept)
Gaussian regression: least squares versus numerical MLE
sigma^2 mle <- mean squared residual
```

```python
import numpy as np
from scipy.optimize import minimize

rng = np.random.default_rng(6)

# Underflow: product of 1000 densities versus the sum of logs
x = rng.normal(0, 1, 1000)
dens = np.exp(-x**2 / 2) / np.sqrt(2 * np.pi)
print("product of densities %.1f" % np.prod(dens))
print("sum of log densities %.2f" % np.log(dens).sum())

# Logistic regression by maximum likelihood (no closed form)
n = 2000
X = np.column_stack([np.ones(n), rng.normal(0, 1, (n, 2))])
w_true = np.array([-0.5, 1.0, -2.0])
y = (rng.random(n) < 1 / (1 + np.exp(-X @ w_true))).astype(float)

def nll(w, lam=0.0):
    z = X @ w
    pen = lam * (w[1:] ** 2).sum()
    return (np.logaddexp(0, z) - y * z).sum() + pen

def grad(w, lam=0.0):
    p = 1 / (1 + np.exp(-X @ w))
    g = X.T @ (p - y)
    g[1:] += 2 * lam * w[1:]
    return g

r = minimize(nll, np.zeros(3), jac=grad, method="BFGS")
print("MLE weights", np.round(r.x, 3), " true", w_true)
p = 1 / (1 + np.exp(-X @ r.x))
H = (X * (p * (1 - p))[:, None]).T @ X     # observed information
se = np.sqrt(np.diag(np.linalg.inv(H)))
print("std errors ", np.round(se, 3))

# Penalised likelihood (MAP, Gaussian prior) shrinks the weights
for lam in (0.0, 50.0, 500.0):
    rr = minimize(nll, np.zeros(3), args=(lam,), jac=grad,
                  method="BFGS")
    print("lambda %5.0f  weights" % lam, np.round(rr.x, 3))

# Gaussian noise: maximum likelihood equals least squares
t = X @ np.array([1.0, 2.0, -1.0]) + rng.normal(0, 0.5, n)
w_ls = np.linalg.lstsq(X, t, rcond=None)[0]
f = lambda w: ((t - X @ w) ** 2).sum()
w_ml = minimize(f, np.zeros(3), method="BFGS").x
print("least squares", np.round(w_ls, 4))
print("numeric MLE  ", np.round(w_ml, 4))
print("sigma2 mle %.4f" % (((t - X @ w_ls) ** 2).mean()))
```

*Output:*

```text
product of densities 0.0
sum of log densities -1408.32
MLE weights [-0.467  0.992 -1.978]  true [-0.5  1.  -2. ]
std errors  [0.061 0.068 0.095]
lambda     0  weights [-0.467  0.992 -1.978]
lambda    50  weights [-0.348  0.606 -1.174]
lambda   500  weights [-0.272  0.199 -0.369]
least squares [ 0.9887  2.0298 -0.9949]
numeric MLE   [ 0.9887  2.0298 -0.9949]
sigma2 mle 0.2468
```

**Reading the output.** The product of $1000$ standard normal densities underflows to $0.0$, while the sum of logs is $-1408.32$. The logistic-regression MLE $(-0.467,\ 0.992,\ -1.978)$ recovers the true weights $(-0.5,\ 1.0,\ -2.0)$ within about one standard error ($0.061,\ 0.068,\ 0.095$, obtained from the observed information). Adding a penalty shrinks the weights toward zero: $(0.992,\ -1.978)$ at $\lambda=0$, $(0.606,\ -1.174)$ at $\lambda=50$ and $(0.199,\ -0.369)$ at $\lambda=500$ (the MAP estimate under a Gaussian prior). The numerical Gaussian MLE equals the least-squares solution to four decimals, $(0.9887,\ 2.0298,\ -0.9949)$, and the MLE of the noise variance is $0.2468$ (true $0.25$).

**Complexity.** Each BFGS iteration costs $O(nd)$ for $d$ weights; the information matrix costs $O(nd^2)$. **Edge cases:** perfectly separable classes make the logistic MLE diverge (weights go to infinity) and the penalty fixes this; the intercept is conventionally not penalised.

---

## 6. Worked Examples and Problem Solving

### 6.1 Normal model with both parameters unknown

**Problem.** The following measurements (mm) of a machined part are modelled as iid $N(\mu,\sigma^2)$ with both parameters unknown: $4.2,\ 5.1,\ 3.8,\ 4.9,\ 5.5,\ 4.5$ ($n=6$). (a) Derive the MLEs of $\mu$ and $\sigma^2$ and verify that they give a maximum. (b) Compute them for the data, along with the MLE of $\sigma$. (c) Compare with the unbiased variance estimate. (d) Give approximate standard errors using the asymptotic theory, and the maximised log-likelihood.

**Approach.** Write the log-likelihood, differentiate with respect to both parameters, solve, verify the Hessian, and then insert the numbers.

**(a) Derivation.** As in Section 2.7: $\hat\mu=\bar x$ and $\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$, with Hessian entries $-n/\hat v$, $0$, $-n/(2\hat v^2)$ (negative definite), so the stationary point is the global maximum (for any fixed $\sigma^2$, $\ell$ is a concave parabola in $\mu$; the profile in $v$ then falls to $-\infty$ at both $v\to0$ and $v\to\infty$).

**(b) Numbers.**
$$\sum x_i=28.0,\qquad\hat\mu=\bar x=\frac{28.0}{6}=4.6667.$$
Deviations from $\bar x$: $-0.4667,\ 0.4333,\ -0.8667,\ 0.2333,\ 0.8333,\ -0.1667$. Their squares are $0.2178,\ 0.1878,\ 0.7511,\ 0.0544,\ 0.6944,\ 0.0278$, so
$$\sum(x_i-\bar x)^2=1.9333.$$
$$\hat\sigma^2=\frac{1.9333}{6}=0.3222,\qquad\hat\sigma=\sqrt{0.3222}=0.5676\ \text{mm}\ (\text{invariance}).$$

**(c) Comparison.** Unbiased $s^2=\dfrac{1.9333}{5}=0.3867$. The MLE is smaller by the factor $\frac{n-1}n=\frac56$. For $n=6$ the difference is substantial ($20\%$); for $n=1000$ it would be negligible, in line with the MLE being asymptotically unbiased.

**(d) Standard errors and maximised log-likelihood.** From the Fisher information for the normal model ($I(\mu)=1/\sigma^2$, $I(\sigma^2)=1/(2\sigma^4)$):
$$\widehat{\mathrm{se}}(\hat\mu)=\sqrt{\frac{\hat\sigma^2}{n}}=\sqrt{\frac{0.3222}{6}}=0.2317,\qquad\widehat{\mathrm{se}}(\hat\sigma^2)=\sqrt{\frac{2\hat\sigma^4}{n}}=\sqrt{\frac{2(0.3222)^2}{6}}=0.1860.$$
Substituting back, $\sum(x_i-\hat\mu)^2=n\hat\sigma^2$, so
$$\ell(\hat\mu,\hat\sigma^2)=-\frac n2\ln(2\pi\hat\sigma^2)-\frac n2=-3\ln(2.0245)-3=-3(0.7052)-3=-5.116.$$
The numerical optimiser of Section 5.1 returns $(4.6667,\ 0.3222)$, matching the closed form.

**Interpretation.** The most plausible process mean is $4.67$ mm with spread $0.57$ mm. The standard error $0.23$ mm for $\mu$ shows the estimate is good to about $\pm0.45$ mm (95%, approximately); the standard error of $\hat\sigma^2$ ($0.19$) is almost as large as the estimate itself ($0.32$), so with only six observations the variance is poorly determined.

### 6.2 Exponential lifetimes: bias of the MLE and its correction

**Problem.** Lifetimes are iid exponential with rate $\lambda$, $n=10$. Find the bias, variance and MSE of the MLE $\hat\lambda=1/\bar X$ in units of $\lambda$, compare with the bias-corrected $\tilde\lambda=(n-1)/\sum X_i$, and say which is preferable.

**Given.** $\sum X_i\sim\mathrm{Gamma}(n,\lambda)$, so $E[1/\sum X_i]=\frac{\lambda}{n-1}$ and $E[1/(\sum X_i)^2]=\frac{\lambda^2}{(n-1)(n-2)}$.

**Step 1 (MLE).** $E[\hat\lambda]=\frac{n}{n-1}\lambda=1.1111\lambda$: bias $0.1111\lambda$. Variance $n^2\Big[\frac{1}{(n-1)(n-2)}-\frac{1}{(n-1)^2}\Big]\lambda^2=\frac{n^2\lambda^2}{(n-1)^2(n-2)}=\frac{100}{81\times8}\lambda^2=0.1543\lambda^2$. MSE $=0.1543+0.0123=0.1667\lambda^2$.

**Step 2 (corrected).** $\tilde\lambda=\frac{n-1}{n}\hat\lambda$ is unbiased with variance $\frac{\lambda^2}{n-2}=0.125\lambda^2$ (Topic 8), so $\mathrm{MSE}=0.125\lambda^2$.

**Step 3 (comparison).** The corrected estimator has smaller bias and smaller MSE here: scaling by $\frac{n-1}{n}$ reduces both. Both are consistent and share the asymptotic variance $\lambda^2/n$, since the ratio of the two tends to $1$.

**Interpretation.** The MLE is only guaranteed to be good for large samples. At $n=10$ a $10\%$ bias is visible (Section 5.2: $1.1118$), and a simple correction improves it; MSE rather than unbiasedness decides the preference.

### 6.3 Fitting a classifier by maximum likelihood

**Problem.** A logistic model $P(y=1\mid\mathbf x)=\sigma(\mathbf w^\top\mathbf x)$ is fitted to $n=2000$ labelled points. Describe the MLE, its standard errors and the effect of a Gaussian prior.

**Approach.** The likelihood of the labels is $\prod p_i^{y_i}(1-p_i)^{1-y_i}$ with $p_i=\sigma(\mathbf w^\top\mathbf x_i)$, so
$$-\ell(\mathbf w)=\sum_i\big[\ln(1+e^{z_i})-y_iz_i\big],\quad z_i=\mathbf w^\top\mathbf x_i,$$
which is the cross-entropy loss. Its gradient is $\mathbf X^\top(\mathbf p-\mathbf y)$ and its Hessian $\mathbf X^\top\mathrm{diag}(p_i(1-p_i))\mathbf X$, positive definite, so the problem is convex and has a single optimum (no closed form).

**Step 1.** BFGS gives $\hat{\mathbf w}=(-0.467,\ 0.992,\ -1.978)$ for true weights $(-0.5,\ 1,\ -2)$.

**Step 2.** The inverse Hessian at the optimum gives the standard errors $(0.061,\ 0.068,\ 0.095)$. Every weight is within about one standard error of the truth (the intercept is $0.54$ standard errors away; the second weight $0.12$; the third $0.23$).

**Step 3.** A penalty $\lambda\sum w_j^2$ (a Gaussian prior) shrinks the weights: $(0.606,\ -1.174)$ at $\lambda=50$, which trades variance for bias (Topic 7).

**Interpretation.** Training a classifier *is* maximum likelihood, and its uncertainty comes from the same Fisher information as in the simple models (Section 5.3).

---

## 7. Comparative Analysis

### 7.1 Likelihood versus probability versus posterior

| | Probability | Likelihood | Posterior (Bayes) |
|---|---|---|---|
| Object | $P(\text{data}\mid\theta)$ as a function of data | the same expression as a function of $\theta$ | $P(\theta\mid\text{data})\propto L(\theta)\pi(\theta)$ |
| Normalised? | over data | no | over $\theta$ |
| Needs a prior? | no | no | yes |
| Gives | predictions | point estimate (MLE), ratios | a full distribution for $\theta$ |

### 7.2 MLE versus unbiased estimators versus MAP

| | MLE | MVUE | MAP (penalised MLE) |
|---|---|---|---|
| Criterion | maximise $L$ | unbiased, minimum variance | maximise $L\times\text{prior}$ |
| Finite-sample bias | possible, $O(1/n)$ | none | deliberate shrinkage |
| Large-sample | consistent, efficient, normal | efficient if it attains CRLB | same as MLE as $n\to\infty$ |
| Invariance | yes | no | no |
| Exists | almost always | not always | needs a prior |
| Typical use | default method | small-sample exactness | regularised ML models |

### 7.3 Finite-sample and asymptotic behaviour of selected MLEs

| Model | MLE | Bias | Exact or asymptotic variance |
|---|---|---|---|
| Bernoulli / Poisson / normal mean | sample mean | none | equals CRLB |
| Exponential rate | $1/\bar x$ | $+\lambda/(n-1)$ | $n^2\lambda^2/((n-1)^2(n-2))$; tends to $\lambda^2/n$ |
| Normal variance | $\frac1n\sum(x_i-\bar x)^2$ | $-\sigma^2/n$ | $2(n-1)\sigma^4/n^2$ |
| $U(0,\theta)$ | $X_{(n)}$ | $-\theta/(n+1)$ | $O(1/n^2)$, not normal |

### 7.4 Calculus versus numerical versus boundary MLE

| | Closed form | Numerical | Boundary |
|---|---|---|---|
| Method | solve $U=0$ | Newton, BFGS, EM | inspect $L$ |
| Example | Poisson, normal | logistic regression | $U(0,\theta)$ |
| Check | $\ell''<0$ | Hessian negative definite, convergence | direct comparison of $L$ values |
| Standard error | $1/\sqrt{nI(\hat\theta)}$ | inverse observed information | not given by the formula |

The fundamental difference between *likelihood* and *probability*: they are the same function with a different variable; only probabilities add up to $1$.

---

## 8. Real-World Applications and Case Studies

**A/B testing and conversion rates.** $k=7$ conversions in $N=20$ trials gives $\hat p=0.35$ with standard error $0.107$; the likelihood ratio against any rival value (for example $0.5$) shows how strongly the data favour the estimate. The sample is too small to separate close rates.

**Reliability and queueing.** Event counts per interval (arrivals per minute, defects per batch) are modelled as Poisson; the MLE is the average count, and by invariance the probability of a quiet interval is $e^{-\bar x}$. Lifetimes modelled as exponential use $\hat\lambda=1/\bar x$ (with the $(n-1)/n$ correction for small samples).

**Machine learning.** Fitting a classifier by minimising cross-entropy is MLE for a categorical model; Gaussian MLE corresponds to mean-squared error. Overfitting happens because MLE has no mechanism to avoid fitting noise; adding a prior (MAP) acts as regularisation. Language models are trained by maximising the log-likelihood of text.

**Engineering measurement.** The mean and variance of a process are estimated by the normal MLEs; the standard errors tell how many parts must be measured to pin down the process spread (Section 6.1: six parts leave $\sigma^2$ uncertain by more than $50\%$).

**Complete scenario: a production line.** Defect counts per shift are Poisson with unknown $\lambda$; the MLE is the mean count, the standard error $\sqrt{\hat\lambda/n}$ gives a Wald interval, and the invariance property gives the probability of a defect-free shift. Measurement errors of a part dimension are normal: $\hat\mu,\hat\sigma$ give the process capability. Pass/fail inspection is Bernoulli: $\hat p$ is the defect rate. The same single principle supplies all three estimates and their standard errors.

**Limitations.** MLE needs the model family to be right; asymptotic standard errors and Wald intervals can be poor in small samples or near boundaries (Section 5.2: $63.8\%$ coverage at $n=20$, $p=0.05$); the likelihood may be multimodal in complex models (mixtures, neural networks), so the optimiser may find only a local maximum.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Calling the likelihood a probability of the parameter, or expecting it to integrate to 1 over $\theta$. $L(\theta;\mathbf x)$ is a function of $\theta$ for fixed data; it is not a probability distribution over $\theta$. To speak about the probability of $\theta$ one needs a prior and Bayes' theorem (Topic 12). Also, for continuous data $L$ is a product of densities and can exceed $1$.

> **Watch Out:** Stopping at "derivative $=0$". Always verify a maximum with the second derivative (or Hessian), and look for boundary and support effects. For $U(0,\theta)$ the likelihood equation has no solution; the MLE is $\max x_i$, found by direct inspection.

> **Watch Out:** Forgetting that terms free of the parameter drop out. The binomial coefficient $\binom Nk$ and $\sum\ln x_i!$ in the Poisson log-likelihood do not affect the maximiser; keeping them is harmless, but differentiating them as if they depended on the parameter is an error.

> **Watch Out:** Assuming MLEs are unbiased. $\hat\sigma^2_{\text{MLE}}=\frac1n\sum(x_i-\bar x)^2$ has expectation $\frac{n-1}n\sigma^2$, and $1/\bar x$ is biased for the exponential rate. MLEs are consistent and asymptotically efficient, but not necessarily unbiased.

> **Watch Out:** Applying invariance to unbiasedness. The MLE of $g(\theta)$ is $g(\hat\theta)$, yet $g(\hat\theta)$ need not be unbiased for $g(\theta)$ ($\sqrt{\hat\sigma^2}$ is biased for $\sigma$, and $e^{-\bar x}$ for $e^{-\lambda}$).

> **Watch Out:** Trusting asymptotic standard errors and Wald intervals in small samples or near a boundary. For $n=20$, $p=0.05$ the nominal $95\%$ interval covered only $63.8\%$ of the time (Section 5.2). Check $np$ and $n(1-p)$ or use better intervals (Topic 10).

> **Watch Out:** Using the product of densities in code. With hundreds of observations the product underflows to zero and every parameter looks equally bad; always sum log-densities (Section 5.3).

---

## 10. Exam-Oriented Questions and Solved Problems

(The normal example of Section 6.1 is also a model exam answer.)

### Q1 (binomial MLE, invariance, standard error)

In $N=20$ independent trials of a feature, $k=7$ users convert. (a) Find the MLE of the conversion probability $p$ and compare the log-likelihood with that at $p=0.5$. (b) Find the MLE of the odds $p/(1-p)$. (c) Give the estimated standard error.

**Solution.**

(a) $\ell(p)=7\ln p+13\ln(1-p)$ (dropping $\ln\binom{20}{7}$). $\ell'=\frac7p-\frac{13}{1-p}=0\Rightarrow7(1-p)=13p\Rightarrow\hat p=\frac7{20}=0.35$. $\ell''<0$. Log-likelihood values: $\ell(0.35)=7\ln0.35+13\ln0.65=-7.349-5.600=-12.949$; $\ell(0.5)=20\ln0.5=-13.863$. The difference $0.914$ means the likelihood ratio is $e^{0.914}=2.49$: $p=0.35$ explains the data about $2.5$ times better than $p=0.5$.

(b) Invariance: $\widehat{\text{odds}}=\dfrac{\hat p}{1-\hat p}=\dfrac{0.35}{0.65}=0.5385$.

(c) $I(p)=\frac1{p(1-p)}$, so $\widehat{\mathrm{se}}=\sqrt{\dfrac{\hat p(1-\hat p)}{N}}=\sqrt{\dfrac{0.35\times0.65}{20}}=0.1067$. An approximate $95\%$ interval $0.35\pm1.96(0.1067)=(0.14,\ 0.56)$ is wide: 20 trials are few. (With $N=20$ the normal approximation is crude; see Topic 10.)

### Q2 (Poisson MLE and a derived probability)

The number of server errors in eight consecutive hours was $2,0,3,1,4,2,2,1$. Assuming iid Poisson($\lambda$), find (a) $\hat\lambda$, (b) the MLE of the probability of an error-free hour, (c) the standard error of $\hat\lambda$.

**Solution.**

(a) $\hat\lambda=\bar x=\dfrac{15}{8}=1.875$ errors per hour (check: $\ell''=-\sum x_i/\lambda^2<0$).

(b) Invariance: $\widehat{P(X=0)}=e^{-\hat\lambda}=e^{-1.875}=0.1534$. In the sample, one of eight hours was error-free ($0.125$), which agrees reasonably.

(c) $I(\lambda)=1/\lambda$, so $\widehat{\mathrm{se}}(\hat\lambda)=\sqrt{\hat\lambda/n}=\sqrt{1.875/8}=0.484$. For comparison, the Poisson assumption implies variance $=$ mean; here the sample variance of the counts is $1.55$, comparable to the mean $1.875$, consistent with the model.

### Q3 (boundary case and bias)

A sample from $U(0,\theta)$ is $2.1,\ 4.7,\ 3.3,\ 1.8$. (a) Find $\hat\theta_{\text{MLE}}$ and explain why differentiation fails. (b) Compute the unbiased alternative. (c) Evaluate the likelihood at $\theta=4.7$ and $\theta=6$.

**Solution.**

(a) $L(\theta)=\theta^{-4}$ for $\theta\ge4.7$ and $0$ for smaller $\theta$ (the observation $4.7$ would be impossible). $L$ is decreasing for $\theta\ge4.7$, so the maximum is at the boundary: $\hat\theta=4.7$. $\ell'=-4/\theta$ never vanishes, so no stationary point exists.

(b) $E[X_{(n)}]=\frac n{n+1}\theta$, so the MLE underestimates on average; the bias-corrected (unbiased, MVUE) estimator is $\dfrac{n+1}nX_{(n)}=\dfrac54(4.7)=5.875$.

(c) $L(4.7)=4.7^{-4}=2.05\times10^{-3}$ and $L(6)=6^{-4}=7.7\times10^{-4}$: the data are about $2.65$ times more likely under $\theta=4.7$ than $\theta=6$, yet no value below $4.7$ is admissible. MLE is not the same as unbiased: here it is biased low by the factor $\frac n{n+1}$.

### Q4 (exponential lifetimes: MLE, correction and a derived probability)

Five components fail after $120,\ 340,\ 90,\ 210,\ 240$ hours. Assuming exponential lifetimes with rate $\lambda$, find (a) the MLE of $\lambda$ and of the mean life, (b) the bias-corrected estimate of $\lambda$ and the approximate standard error, (c) the MLE of $P(\text{lifetime}>300)$.

**Solution.**

(a) $\sum x_i=1000$, $\bar x=200$. $\hat\lambda=n/\sum x_i=5/1000=0.005$ per hour; by invariance the MLE of the mean life $1/\lambda$ is $200$ hours.

(b) $\tilde\lambda=\frac{n-1}{\sum x_i}=\frac{4}{1000}=0.004$ (unbiased). The asymptotic standard error is $\hat\lambda/\sqrt n=0.005/\sqrt5=0.00224$, a large $45\%$ of the estimate: five failures say little about the rate.

(c) $\widehat{P(X>300)}=e^{-300\hat\lambda}=e^{-1.5}=0.2231$ (invariance). With the corrected rate it would be $e^{-1.2}=0.3012$, a visible difference, again showing the small-sample influence of the bias.

### Q5 (when the asymptotic interval misleads)

In $n=20$ inspections exactly one unit is defective. Compute the MLE of the defect rate and the Wald $95\%$ interval, and explain why the interval is not trustworthy.

**Solution.** $\hat p=1/20=0.05$ (an interior maximum, with $\ell''<0$). $\widehat{\mathrm{se}}=\sqrt{0.05\times0.95/20}=0.0487$ and the Wald interval is $0.05\pm1.96(0.0487)=(-0.0455,\ 0.1455)$. The lower limit is negative, impossible for a probability. The reasons: $n\hat p=1<10$, so the sampling distribution of $\hat p$ is skewed and the normal approximation is inaccurate, and the standard error was estimated from the single observed count. Section 5.2 confirms that the actual coverage of this interval type is only about $64\%$ for $n=20$, $p=0.05$. Better intervals (Topic 10: Wilson, exact binomial) respect the $[0,1]$ range.

---

## 11. Independent Practice Questions

1. Let $X_1,\dots,X_n$ be iid with density $f(x;\theta)=\theta x^{\theta-1}$ for $0<x<1$, $\theta>0$. (a) Derive the MLE of $\theta$ and verify it is a maximum. (b) Find the MLE of $\theta^2$ and of $P(X>\tfrac12)$ using invariance. (c) Evaluate the MLE for the data $0.9,\ 0.6,\ 0.8,\ 0.5,\ 0.7$.

2. For a sample from $N(\mu,\sigma^2)$ with $\mu$ **known**, derive the MLE of $\sigma^2$, show it is unbiased, and find its variance and compare it with the Cramer-Rao bound. Then, for $\mu$ unknown, prove that the MLE of $\sigma^2$ is consistent and compute its mean square error relative to that of $S^2$ for $n=20$.

3. A website records the number of purchases per day for 10 days: $3,\ 5,\ 4,\ 6,\ 2,\ 5,\ 4,\ 3,\ 7,\ 5$. Assume iid Poisson($\lambda$). Find the MLE of $\lambda$, its estimated standard error, an approximate $95\%$ interval from asymptotic normality, and the MLE of the probability of a day with at least one purchase. Comment on whether the Poisson assumption is plausible from these data.

4. Let $X_1,\dots,X_n$ be iid geometric with $P(X=x)=p(1-p)^{x-1}$, $x=1,2,\dots$ Derive the MLE of $p$ and verify that it is a maximum. Use invariance to obtain the MLE of the mean $1/p$, and explain whether this is unbiased. Evaluate for the observations $3,\ 1,\ 4,\ 2,\ 5,\ 1$.

5. The Laplace density is $f(x;\mu,b)=\dfrac1{2b}e^{-\lvert x-\mu\rvert/b}$. For an iid sample, show that the MLE of $\mu$ is a sample median and that the MLE of $b$ is the mean absolute deviation from it. Explain what loss function this corresponds to in a regression setting, and contrast with the Gaussian case.

---

## 12. Quick Revision Sheet

### Definitions

| Item | Definition |
|---|---|
| Likelihood | $L(\theta;\mathbf x)=\prod f(x_i;\theta)$: function of $\theta$, data fixed; not a probability over $\theta$ |
| Log-likelihood | $\ell=\sum\ln f(x_i;\theta)$: same maximiser, easier maths and numerics |
| MLE | $\hat\theta=\arg\max_\theta L(\theta)$ |
| Score / likelihood equation | $\partial\ell/\partial\theta=0$ |

*Legend:* $f$: density or PMF; $I$: Fisher information per observation; $\theta_0$: true parameter; $n$: sample size.

### Procedure

1. Write $L$, take $\ln$.
2. Differentiate (partial derivatives for several parameters), set to zero.
3. Solve; check $\ell''<0$ (Hessian negative definite).
4. Check boundaries/support (e.g. $U(0,\theta)$: $\hat\theta=\max x_i$).
5. Use invariance for functions $g(\theta)$.

### Standard results

| Model | MLE |
|---|---|
| Bernoulli / Binomial | $\hat p=\bar x=k/N$ |
| Poisson | $\hat\lambda=\bar x$ |
| Exponential (rate) | $\hat\lambda=1/\bar x$ |
| Normal | $\hat\mu=\bar x$, $\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$ |
| $U(0,\theta)$ | $\hat\theta=X_{(n)}$ |

### Properties

| Property | Statement |
|---|---|
| Invariance | MLE of $g(\theta)=g(\hat\theta)$ (exact) |
| Consistency | $\hat\theta_n\to\theta_0$ in probability |
| Asymptotic normality | $\hat\theta_n\approx N\big(\theta_0,\ 1/(nI(\theta_0))\big)$ |
| Asymptotic efficiency | reaches the CRLB for large $n$ |
| Finite-sample bias | possible: $\hat\sigma^2$ has $E=\frac{n-1}n\sigma^2$; $1/\bar x$ has $E=\frac n{n-1}\lambda$ |
| Standard error | $\widehat{\mathrm{se}}=1/\sqrt{nI(\hat\theta)}$ |

### Decision rules and traps

1. Likelihood $\ne$ probability of the parameter; only likelihood ratios matter.
2. A zero of the score is a maximum only if the second derivative is negative.
3. Support depending on $\theta$ means no calculus and no CRLB.
4. MLE $\ne$ unbiased; invariance applies to the MLE, not to unbiasedness.
5. Sum log-densities, never multiply densities (underflow).
6. ML connections: Gaussian MLE equals least squares; Bernoulli/categorical MLE equals cross-entropy minimisation; a prior turns MLE into regularised MAP.
7. Wald intervals need large $np$ and $n(1-p)$; they can fall outside $[0,1]$.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 7 (estimator properties), Topic 8 (score, Fisher information, CRLB), Topic 6 (LLN, CLT).

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 10, confidence intervals | Wald intervals $\hat\theta\pm z\,\widehat{\mathrm{se}}$ and likelihood-based intervals use the asymptotic normality of the MLE |
| Topic 11, hypothesis testing | the likelihood-ratio, Wald and score tests are built from $\ell$ and its derivatives |
| Topic 12, statistical reasoning for AI | cross-entropy, MAP and Bayesian estimation, model misspecification and KL divergence |
| EAI 6103 | training by maximum likelihood, EM algorithm, regularisation, natural gradient |

**Suggested reading (established textbooks).**

- G. Casella and R. L. Berger, *Statistical Inference* (Section 7.2: methods of finding estimators; Section 10.1: asymptotic properties of the MLE).
- V. K. Rohatgi and A. K. Md. Ehsanes Saleh, *An Introduction to Probability and Statistics* (maximum likelihood estimation chapters).
- S. Ross, *A First Course in Probability* (limit theorems used in the consistency argument; supplementary).
- Y. Pawitan, *In All Likelihood* (likelihood-based inference; supplementary).
- K. P. Murphy, *Probabilistic Machine Learning: An Introduction* (MLE, MAP and the link to loss functions; supplementary).
