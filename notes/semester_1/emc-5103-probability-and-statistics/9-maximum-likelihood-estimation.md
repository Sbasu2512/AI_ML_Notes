# Maximum Likelihood Estimation (MLE)

*EMC 5103 – Probability and Statistics*

> **Intuition:** Suppose you have seen the data and want to know which version of the world most plausibly produced it. For each candidate value of the parameter, ask: "if this were the truth, how likely would it be to see exactly this data?" Slide the parameter until that likelihood is as large as possible. The winning value is the **maximum likelihood estimate**: the parameter that makes the observed data least surprising. Most of modern machine learning (logistic regression, neural network training with cross-entropy, language models) is maximum likelihood in disguise.

## 1. Likelihood versus Probability

Let $X_1,\dots,X_n$ be iid from $f(x;\theta)$ and let $\mathbf x=(x_1,\dots,x_n)$ be the **observed** data.

| | Probability / density | Likelihood |
|---|---|---|
| Written as | $f(\mathbf x;\theta)$ | $L(\theta;\mathbf x)=\prod_{i=1}^nf(x_i;\theta)$ |
| Fixed | the parameter $\theta$ | the data $\mathbf x$ |
| Varies | the data $\mathbf x$ | the parameter $\theta$ |
| Sums or integrates to 1? | yes, over $\mathbf x$ | **no**, over $\theta$ |
| Answers | "how probable is this data, given $\theta$?" | "how well does $\theta$ explain this data?" |

The likelihood is the same formula as the joint PMF or PDF, merely read the other way round. It is **not** the probability that $\theta$ takes a value (that would need a prior and Bayes' rule); for continuous data, it is a density, not a probability. Only **ratios** of likelihoods are meaningful: $L(\theta_1)/L(\theta_2)$ tells how many times better $\theta_1$ explains the data than $\theta_2$.

**Definition (MLE).** $\hat\theta_{\text{MLE}}$ is any value in the parameter space $\Theta$ that maximises the likelihood:

$$\hat\theta=\arg\max_{\theta\in\Theta}L(\theta;\mathbf x).$$

The corresponding estimator, $\hat\theta(X_1,\dots,X_n)$, is a random variable and has a sampling distribution like any estimator (Topic 7).

## 2. Log-Likelihood

Work with $\ell(\theta)=\ln L(\theta)=\sum_{i=1}^n\ln f(x_i;\theta)$ instead of $L$.

**Why it is allowed.** $\ln$ is strictly increasing, so $L$ and $\ell$ are maximised at the same $\theta$.

**Why it helps.**

1. A product of $n$ terms becomes a sum, so derivatives are easy (no product rule on $n$ factors).
2. Densities in exponential families contain exponentials, and $\ln$ cancels them.
3. Numerical stability: a product of hundreds of numbers below 1 underflows to $0$ in floating point; the sum of logs does not.
4. Additivity makes the LLN and CLT apply (the score is a sum of iid terms; Topic 8).

In ML terms, minimising the **negative log-likelihood** $-\ell(\theta)$ is the same as minimising the cross-entropy loss (classification) or the squared error (Gaussian noise regression, Section 6).

## 3. Deriving an MLE: Procedure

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

1. Write down $L(\theta)$ and take logs.
2. Differentiate and solve $\dfrac{\partial\ell}{\partial\theta}=0$.
3. **Check it is a maximum**: $\dfrac{\partial^2\ell}{\partial\theta^2}\Big|_{\hat\theta}<0$ (for several parameters: the Hessian matrix is negative definite). A critical point is not automatically a maximum.
4. Compare with boundary values of the parameter space.

### Boundary cases

The calculus recipe fails if $\ell$ is monotone in $\theta$ so no interior root exists, or if the support depends on $\theta$. Maximise $L$ directly and reason about constraints.

*Example: $U(0,\theta)$.* $L(\theta)=\theta^{-n}$ if $\theta\ge\max x_i$ and $0$ if $\theta<\max x_i$ (any $\theta$ below the largest observation makes the data impossible). $\theta^{-n}$ decreases in $\theta$, so $L$ is largest at the smallest allowed value:

$$\hat\theta_{\text{MLE}}=X_{(n)}=\max_iX_i.$$

The derivative of $\ln L=-n\ln\theta$ is $-n/\theta\ne0$: setting the score to zero has no solution. This MLE is biased (Topic 7: $E[X_{(n)}]=\frac n{n+1}\theta$), a reminder that MLE is not automatically unbiased. The CRLB does not apply here (support depends on $\theta$).

*Other boundary situations:* a parameter restricted to $[0,1]$ where the root of the likelihood equation falls outside (take the nearest endpoint); all-success data in a Bernoulli model, $\hat p=1$.

### Several parameters

For $\boldsymbol\theta=(\theta_1,\dots,\theta_k)$ solve the **simultaneous** equations $\partial\ell/\partial\theta_j=0$, $j=1,\dots,k$, and verify that the Hessian $H=\big[\partial^2\ell/\partial\theta_j\partial\theta_m\big]$ is negative definite at the solution. Parameters may be estimated in stages (e.g. solve for $\mu$, substitute, then solve for $\sigma^2$).

## 4. Invariance Property

**Statement.** If $\hat\theta$ is the MLE of $\theta$, then for any function $g$ the MLE of $\tau=g(\theta)$ is $g(\hat\theta)$.

**Why.** For one-to-one $g$, reparameterise the likelihood in terms of $\tau$: $L^*(\tau)=L(g^{-1}(\tau))$. Its maximum occurs where $g^{-1}(\tau)=\hat\theta$, i.e. $\tau=g(\hat\theta)$. (For non-injective $g$, define $L^*(\tau)=\sup_{\theta:g(\theta)=\tau}L(\theta)$; the same conclusion holds.)

**Examples.** $\widehat{\sigma}=\sqrt{\widehat{\sigma^2}}$; MLE of $P(X=0)=e^{-\lambda}$ in a Poisson model is $e^{-\hat\lambda}=e^{-\bar x}$; MLE of the odds $p/(1-p)$ is $\hat p/(1-\hat p)$.

**Contrast with unbiasedness.** Unbiasedness is *not* invariant ($E[S]\ne\sigma$), but the MLE principle is. This makes MLE very convenient for derived quantities.

## 5. Properties of the MLE (Supporting)

Under the regularity conditions of Topic 8 and iid data, for the true parameter $\theta_0$:

| Property | Statement | Comment |
|---|---|---|
| **Consistency** | $\hat\theta_n\xrightarrow{P}\theta_0$ | with enough data the MLE homes in on the truth |
| **Asymptotic normality** | $\sqrt n\,(\hat\theta_n-\theta_0)\xrightarrow{d}N\!\big(0,\ 1/I(\theta_0)\big)$, i.e. $\hat\theta_n\approx N\big(\theta_0,\ 1/(nI(\theta_0))\big)$ | enables standard errors and confidence intervals |
| **Asymptotic efficiency** | asymptotic variance equals the Cramér–Rao bound $1/(nI)$ | no consistent, asymptotically unbiased estimator does better in large samples |
| **Invariance** | MLE of $g(\theta)$ is $g(\hat\theta)$ | exact for any $n$ |
| **Bias** | may be biased in finite samples | bias is $O(1/n)$ |

**Why asymptotic normality holds (sketch).** Expand the score around $\theta_0$: $0=U(\hat\theta)\approx U(\theta_0)+(\hat\theta-\theta_0)\,U'(\theta_0)$, so
$$\hat\theta-\theta_0\approx\frac{U(\theta_0)}{-U'(\theta_0)}.$$
By the CLT $U(\theta_0)/\sqrt n\to N(0,I)$ (it is a sum of iid mean-zero terms with variance $I$ each), and by the LLN $-U'(\theta_0)/n\to I$. Hence $\sqrt n(\hat\theta-\theta_0)\to N(0,I/I^2)=N(0,1/I)$.

**Standard error in practice.** Replace $I(\theta_0)$ by $I(\hat\theta)$ (or by the observed information $-\ell''(\hat\theta)$): $\widehat{\mathrm{se}}(\hat\theta)=1/\sqrt{nI(\hat\theta)}$. Approximate $95\%$ interval: $\hat\theta\pm1.96\,\widehat{\mathrm{se}}$ (Topic 10).

**Caveat.** These are **large-sample** results. For small $n$ the MLE can be biased and its variance may exceed the CRLB; and the properties fail when regularity fails (e.g. $U(0,\theta)$, where the MLE converges at rate $1/n$ with a non-normal limit).

## 6. MLE for Standard Models

### Bernoulli($p$)

$L=p^{s}(1-p)^{n-s}$ with $s=\sum x_i$. $\ell=s\ln p+(n-s)\ln(1-p)$.

$$\frac{d\ell}{dp}=\frac sp-\frac{n-s}{1-p}=0\ \Rightarrow\ \hat p=\frac sn=\bar x.$$

Second derivative $-\frac s{p^2}-\frac{n-s}{(1-p)^2}<0$: maximum. The MLE is the sample proportion. Asymptotic variance $p(1-p)/n$ (equals the CRLB).

### Binomial($N,p$) with $k$ successes observed

$L=\binom Nkp^k(1-p)^{N-k}$ gives $\hat p=k/N$: the binomial coefficient does not depend on $p$ so it drops out. (For $m$ binomial observations $k_1,\dots,k_m$ each with $N$ trials: $\hat p=\sum k_j/(mN)$.)

### Poisson($\lambda$)

$\ell=-n\lambda+\big(\sum x_i\big)\ln\lambda-\sum\ln x_i!$, so $\dfrac{d\ell}{d\lambda}=-n+\dfrac{\sum x_i}{\lambda}=0\Rightarrow\hat\lambda=\bar x$. Second derivative $-\sum x_i/\lambda^2<0$.

### Exponential (rate $\lambda$)

$\ell=n\ln\lambda-\lambda\sum x_i$, $\hat\lambda=n/\sum x_i=1/\bar x$. Biased: $E[\hat\lambda]=\frac{n}{n-1}\lambda$, but consistent, asymptotically unbiased and asymptotically efficient.

### Normal $N(\mu,\sigma^2)$, both unknown

$$\ell(\mu,\sigma^2)=-\frac n2\ln(2\pi\sigma^2)-\frac{1}{2\sigma^2}\sum_{i=1}^n(x_i-\mu)^2.$$

Setting the partial derivatives to zero (write $v=\sigma^2$):

$$\frac{\partial\ell}{\partial\mu}=\frac1v\sum(x_i-\mu)=0\ \Rightarrow\ \hat\mu=\bar x,$$

$$\frac{\partial\ell}{\partial v}=-\frac{n}{2v}+\frac{1}{2v^2}\sum(x_i-\mu)^2=0\ \Rightarrow\ \hat v=\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$$

(after substituting $\mu=\hat\mu$). Hessian at $(\hat\mu,\hat v)$: $\ell_{\mu\mu}=-n/\hat v<0$, $\ell_{\mu v}=-\frac{1}{\hat v^2}\sum(x_i-\hat\mu)=0$, $\ell_{vv}=\frac n{2\hat v^2}-\frac{n\hat v}{\hat v^3}=-\frac{n}{2\hat v^2}<0$: negative definite, so a maximum.

The MLE of $\sigma^2$ divides by $n$, so it is **biased**: $E[\hat\sigma^2]=\frac{n-1}{n}\sigma^2$ (Topic 7); the unbiased $S^2$ divides by $n-1$. Both are consistent. By invariance $\hat\sigma=\sqrt{\hat\sigma^2}$.

**Link to regression.** With $y_i\sim N(\mathbf w^\top\mathbf x_i,\sigma^2)$, maximising the likelihood in $\mathbf w$ minimises $\sum(y_i-\mathbf w^\top\mathbf x_i)^2$: least squares *is* Gaussian MLE. Bernoulli noise gives logistic regression with cross-entropy loss.

### Summary

| Model | MLE | Unbiased? |
|---|---|---|
| Bernoulli / Binomial | $\hat p=\bar x$ (or $k/N$) | yes |
| Poisson | $\hat\lambda=\bar x$ | yes |
| Exponential (rate) | $\hat\lambda=1/\bar x$ | no, $E=\frac n{n-1}\lambda$ |
| Normal mean | $\hat\mu=\bar x$ | yes |
| Normal variance | $\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$ | no, factor $\frac{n-1}n$ |
| $U(0,\theta)$ | $X_{(n)}$ | no, $E=\frac n{n+1}\theta$ |

## 7. Interpretation in a Data-Science Setting

- **A/B conversion.** $k=7$ conversions in $N=20$ trials gives $\hat p=0.35$: the conversion rate under which the observed data are most probable. It is a single best guess, not a guarantee; the standard error $\sqrt{\hat p(1-\hat p)/N}=0.107$ shows how uncertain it is at this sample size.
- **Event counts** (arrivals per minute, defects per batch): the Poisson MLE is the average count; by invariance the probability of a quiet interval is $e^{-\bar x}$.
- **Model training:** fitting a classifier by minimising cross-entropy is MLE for a categorical model; Gaussian MLE corresponds to mean-squared error. Overfitting happens because MLE has no mechanism to avoid fitting noise; adding a prior (MAP estimation) acts as regularisation (a prior on $\mathbf w$ adds a penalty term to $-\ell$).
- **Limits:** MLE gives point estimates and relies on the assumed model family; with misspecification it estimates the member of the family closest to the truth in KL divergence. Uncertainty is quantified through the Fisher information and intervals (Topic 10).

```python
import numpy as np
from scipy.optimize import minimize

# Bernoulli: 7 successes in 20 trials -> grid search of log-lik
g = np.linspace(0.01, 0.99, 9801)
print(round(float(g[np.argmax(7*np.log(g) + 13*np.log(1-g))]), 2))
# 0.35

# Normal: numerical MLE vs closed form
x = np.array([4.2, 5.1, 3.8, 4.9, 5.5, 4.5])
n = len(x)
def nll(t):                          # t = (mu, variance)
    return n/2*np.log(2*np.pi*t[1]) + ((x - t[0])**2).sum()/(2*t[1])
r = minimize(nll, [4, 1], method="Nelder-Mead",
             options=dict(xatol=1e-9, fatol=1e-12))
print(np.round(r.x, 4))              # [4.6667 0.3222]
print(round(float(x.mean()), 4), round(float(x.var()), 4))
# 4.6667 0.3222   (np.var divides by n by default)
```

## Worked Example

**Problem.** The following measurements (mm) of a machined part are modelled as iid $N(\mu,\sigma^2)$ with both parameters unknown:

$$4.2,\ 5.1,\ 3.8,\ 4.9,\ 5.5,\ 4.5\quad(n=6).$$

(a) Derive the MLEs of $\mu$ and $\sigma^2$ and verify that they give a maximum. (b) Compute them for the data, along with the MLE of $\sigma$. (c) Compare with the unbiased variance estimate. (d) Give approximate standard errors using the asymptotic theory, and the maximised log-likelihood.

**Approach.** Write the log-likelihood, differentiate with respect to both parameters, solve, verify the Hessian, and then insert the numbers.

**(a) Derivation.** As in Section 6: $\hat\mu=\bar x$ and $\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$, with Hessian entries $-n/\hat v$, $0$, $-n/(2\hat v^2)$ (negative definite), so the stationary point is the global maximum (for any fixed $\sigma^2$, $\ell$ is a concave parabola in $\mu$; the profile in $v$ then falls to $-\infty$ at both $v\to0$ and $v\to\infty$).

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

The numerical optimiser in the code block returns $(4.6667,\ 0.3222)$, matching the closed form.

**Interpretation.** The most plausible process mean is $4.67$ mm with spread $0.57$ mm. The standard error $0.23$ mm for $\mu$ shows the estimate is good to about $\pm0.45$ mm (95%, approximately); the standard error of $\hat\sigma^2$ ($0.19$) is almost as large as the estimate itself ($0.32$), so with only six observations the variance is poorly determined. (Complexity of the closed form: $O(n)$ time, $O(1)$ extra space.)

## Common Mistakes

> **Watch Out:** Calling the likelihood a probability of the parameter, or expecting it to integrate to 1 over $\theta$. $L(\theta;\mathbf x)$ is a function of $\theta$ for fixed data; it is not a probability distribution over $\theta$. To speak about the probability of $\theta$ one needs a prior and Bayes' theorem (Topic 12). Also, for continuous data $L$ is a product of densities and can exceed $1$.

> **Watch Out:** Stopping at "derivative $=0$". Always verify a maximum with the second derivative (or Hessian), and look for boundary and support effects. For $U(0,\theta)$ the likelihood equation has no solution; the MLE is $\max x_i$, found by direct inspection. Another frequent error: forgetting that the Binomial coefficient is constant in $p$ and so drops out of the maximisation.

> **Watch Out:** Assuming MLEs are unbiased. $\hat\sigma^2_{\text{MLE}}=\frac1n\sum(x_i-\bar x)^2$ has expectation $\frac{n-1}n\sigma^2$, and $1/\bar x$ is biased for the exponential rate. MLEs are consistent and asymptotically efficient, but not necessarily unbiased. The converse slip also occurs: applying invariance to *unbiasedness*. The MLE of $g(\theta)$ is $g(\hat\theta)$, yet $g(\hat\theta)$ need not be unbiased for $g(\theta)$.

## Solved Practice Questions

### Q1 (binomial MLE, invariance, standard error)

In $N=20$ independent trials of a feature, $k=7$ users convert. (a) Find the MLE of the conversion probability $p$ and compare the log-likelihood with that at $p=0.5$. (b) Find the MLE of the odds $p/(1-p)$. (c) Give the estimated standard error.

**Solution.**

(a) $\ell(p)=7\ln p+13\ln(1-p)$ (dropping $\ln\binom{20}{7}$). $\ell'=\frac7p-\frac{13}{1-p}=0\Rightarrow7(1-p)=13p\Rightarrow\hat p=\frac7{20}=0.35$. $\ell''<0$. Log-likelihood values: $\ell(0.35)=7\ln0.35+13\ln0.65=-7.349-5.600=-12.949$; $\ell(0.5)=20\ln0.5=-13.863$. The difference $0.914$ means the likelihood ratio is $e^{0.914}=2.49$: $p=0.35$ explains the data about $2.5$ times better than $p=0.5$.

(b) Invariance: $\widehat{\text{odds}}=\dfrac{\hat p}{1-\hat p}=\dfrac{0.35}{0.65}=0.5385$.

(c) $I(p)=\frac1{p(1-p)}$, so $\widehat{\mathrm{se}}=\sqrt{\dfrac{\hat p(1-\hat p)}{N}}=\sqrt{\dfrac{0.35\times0.65}{20}}=0.1067$. An approximate $95\%$ interval $0.35\pm1.96(0.1067)=(0.14,\ 0.56)$ is wide: 20 trials are few. (With $N=20$ the normal approximation is crude; see Topic 10.)

### Q2 (Poisson MLE and a derived probability)

The number of server errors in eight consecutive hours was $2,0,3,1,4,2,2,1$. Assuming iid Poisson($\lambda$), find (a) $\hat\lambda$, (b) the MLE of the probability of an error-free hour, (c) the standard error of $\hat\lambda$.

**Solution.**

(a) $\hat\lambda=\bar x=\dfrac{15}{8}=1.875$ errors per hour (checks: $\ell''=-\sum x_i/\lambda^2<0$).

(b) Invariance: $\widehat{P(X=0)}=e^{-\hat\lambda}=e^{-1.875}=0.1534$. In the sample, one of eight hours was error-free ($0.125$), which agrees reasonably.

(c) $I(\lambda)=1/\lambda$, so $\widehat{\mathrm{se}}(\hat\lambda)=\sqrt{\hat\lambda/n}=\sqrt{1.875/8}=0.484$. For comparison, the Poisson assumption implies variance $=$ mean; here the sample variance of the counts is $1.55$, comparable to the mean $1.875$, consistent with the model.

### Q3 (boundary case and bias)

A sample from $U(0,\theta)$ is $2.1,\ 4.7,\ 3.3,\ 1.8$. (a) Find $\hat\theta_{\text{MLE}}$ and explain why differentiation fails. (b) Compute the unbiased alternative. (c) Evaluate the likelihood at $\theta=4.7$ and $\theta=6$.

**Solution.**

(a) $L(\theta)=\theta^{-4}$ for $\theta\ge4.7$ and $0$ for smaller $\theta$ (the observation $4.7$ would be impossible). $L$ is decreasing for $\theta\ge4.7$, so the maximum is at the boundary: $\hat\theta=4.7$. $\ell'=-4/\theta$ never vanishes, so no stationary point exists.

(b) $E[X_{(n)}]=\frac n{n+1}\theta$, so the MLE underestimates on average; the bias-corrected (unbiased, MVUE) estimator is $\dfrac{n+1}nX_{(n)}=\dfrac54(4.7)=5.875$.

(c) $L(4.7)=4.7^{-4}=2.05\times10^{-3}$ and $L(6)=6^{-4}=7.7\times10^{-4}$: the data are about $2.65$ times more likely under $\theta=4.7$ than $\theta=6$, yet no value below $4.7$ is admissible. MLE is not the same as unbiased: here it is biased low by the factor $\frac n{n+1}$.

## Unsolved Practice Set

1. Let $X_1,\dots,X_n$ be iid with density $f(x;\theta)=\theta x^{\theta-1}$ for $0<x<1$, $\theta>0$. (a) Derive the MLE of $\theta$ and verify it is a maximum. (b) Find the MLE of $\theta^2$ and of $P(X>\tfrac12)$ using invariance. (c) Evaluate the MLE for the data $0.9,\ 0.6,\ 0.8,\ 0.5,\ 0.7$.

2. For a sample from $N(\mu,\sigma^2)$ show all steps of deriving the joint MLE $(\hat\mu,\hat\sigma^2)$, including the Hessian check, and prove that $E[\hat\sigma^2_{\text{MLE}}]=\frac{n-1}n\sigma^2$. Then show the MLE of $\sigma^2$ is nevertheless consistent and compute its mean square error relative to that of $S^2$ for $n=10$.

3. A website records the number of purchases per day for 10 days: $3,\ 5,\ 4,\ 6,\ 2,\ 5,\ 4,\ 3,\ 7,\ 5$. Assume iid Poisson($\lambda$). Find the MLE of $\lambda$, its estimated standard error, an approximate $95\%$ interval from asymptotic normality, and the MLE of the probability of a day with at least one purchase. Comment on whether the Poisson assumption is plausible from these data.

## One-Page Revision Sheet

### Definitions

| Item | Definition |
|---|---|
| Likelihood | $L(\theta;\mathbf x)=\prod f(x_i;\theta)$: function of $\theta$, data fixed; not a probability over $\theta$ |
| Log-likelihood | $\ell=\sum\ln f(x_i;\theta)$: same maximiser, easier maths and numerics |
| MLE | $\hat\theta=\arg\max_\theta L(\theta)$ |
| Score / likelihood equation | $\partial\ell/\partial\theta=0$ |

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
5. ML connections: Gaussian MLE equals least squares; Bernoulli/categorical MLE equals cross-entropy minimisation; a prior turns MLE into regularised MAP.
