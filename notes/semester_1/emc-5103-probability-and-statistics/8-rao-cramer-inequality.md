# Rao–Cramér (Cramér–Rao) Inequality

*EMC 5103 – Probability and Statistics*

> **Intuition:** Every data set carries a limited amount of information about an unknown parameter. If the likelihood of the data changes sharply when the parameter moves, the data pinpoint the parameter well; if the likelihood is flat, they cannot. **Fisher information** measures how sharply the likelihood reacts. The **Cramér–Rao bound** turns this into a speed limit: no unbiased estimator, however clever, can have variance below the reciprocal of the information. An estimator that reaches this limit cannot be beaten and is called **efficient**.

## 1. Likelihood and Score Function

Let $X_1,\dots,X_n$ be iid with density (or PMF) $f(x;\theta)$, where $\theta$ is a scalar parameter.

**Likelihood and log-likelihood.**

$$L(\theta;\mathbf x)=\prod_{i=1}^nf(x_i;\theta),\qquad\ell(\theta;\mathbf x)=\ln L=\sum_{i=1}^n\ln f(x_i;\theta).$$

The likelihood is the same expression as the joint density, but read as a function of $\theta$ for the *observed* data held fixed. The log turns the product into a sum, which is easier to differentiate and to analyse with the LLN and CLT.

**Score function.**

$$U(\theta)=\frac{\partial}{\partial\theta}\ell(\theta;\mathbf X)=\sum_{i=1}^n\frac{\partial}{\partial\theta}\ln f(X_i;\theta)=\sum_{i=1}^nU_i(\theta).$$

The score is the slope of the log-likelihood. Setting $U=0$ is the maximum-likelihood equation (Topic 9). At the true $\theta$ the score is a *random variable* (it depends on the sample) with very special properties.

### Regularity conditions

The results below hold under the following **regularity conditions** (stated at the level needed for this course):

1. The **support** $\{x:f(x;\theta)>0\}$ does **not depend on** $\theta$.
2. $\theta$ is an interior point of the parameter space, and $f(x;\theta)$ is differentiable in $\theta$ (twice, for the second-derivative form of the information).
3. Differentiation with respect to $\theta$ and integration over $x$ can be interchanged: $\dfrac{d}{d\theta}\displaystyle\int f\,dx=\int\dfrac{\partial f}{\partial\theta}\,dx$.
4. $0<I(\theta)<\infty$.

Exponential families (normal, Bernoulli, binomial, Poisson, exponential, gamma with known shape) satisfy them; $U(0,\theta)$ does not (condition 1 fails).

### Mean of the score is zero

For one observation, using $\frac{\partial}{\partial\theta}\ln f=\frac{1}{f}\frac{\partial f}{\partial\theta}$:

$$E[U_1]=\int\frac{1}{f}\frac{\partial f}{\partial\theta}\,f\,dx=\int\frac{\partial f}{\partial\theta}dx=\frac{d}{d\theta}\int f\,dx=\frac{d}{d\theta}(1)=0.$$

So $E[U_1(\theta)]=0$ and $E[U(\theta)]=0$ at the true $\theta$: on average the log-likelihood is flat at the truth, and the typical size of its wiggles is the information.

## 2. Fisher Information

**Definition.** The Fisher information in **one** observation is

$$I(\theta)=E\Big[\Big(\frac{\partial\ln f(X;\theta)}{\partial\theta}\Big)^2\Big]=\mathrm{Var}\big(U_1(\theta)\big),$$

(the two forms agree because $E[U_1]=0$). The information in a sample of size $n$ is $I_n(\theta)=\mathrm{Var}(U)$.

**Additivity.** The $U_i$ are iid with mean 0 and variance $I(\theta)$, so

$$I_n(\theta)=n\,I(\theta).$$

Independent observations add information. This is why variances of good estimators scale as $1/n$.

**Second-derivative form.** Under the regularity conditions,

$$I(\theta)=-E\Big[\frac{\partial^2\ln f(X;\theta)}{\partial\theta^2}\Big].$$

*Derivation.* Differentiate the identity $\int\frac{\partial\ln f}{\partial\theta}\,f\,dx=0$ with respect to $\theta$ (product rule):

$$\int\frac{\partial^2\ln f}{\partial\theta^2}f\,dx+\int\frac{\partial\ln f}{\partial\theta}\frac{\partial f}{\partial\theta}dx=0.$$

Since $\frac{\partial f}{\partial\theta}=f\,\frac{\partial\ln f}{\partial\theta}$ the second integral is $E[(\partial\ln f/\partial\theta)^2]=I(\theta)$, so $E[\partial^2\ln f/\partial\theta^2]=-I(\theta)$.

**Interpretation.** $-\partial^2\ell/\partial\theta^2$ is the curvature of the log-likelihood. A sharply peaked log-likelihood (large curvature) means the data discriminate between nearby $\theta$ values well: high information, small attainable variance. A flat one gives low information.

**Properties.** $I(\theta)\ge0$; additive over independent data; depends on the parameterisation. If $\tau=\tau(\theta)$ is a smooth one-to-one reparameterisation, $I_\tau=I_\theta\big/\big(\tau'(\theta)\big)^2$.

### Fisher information of common models (one observation)

| Model | Parameter | $I(\theta)$ |
|---|---|---|
| Bernoulli($p$) | $p$ | $\dfrac{1}{p(1-p)}$ |
| Poisson($\lambda$) | $\lambda$ | $\dfrac1\lambda$ |
| $N(\mu,\sigma^2)$, $\sigma^2$ known | $\mu$ | $\dfrac1{\sigma^2}$ |
| $N(\mu,\sigma^2)$, $\mu$ known | $v=\sigma^2$ | $\dfrac1{2\sigma^4}$ |
| Exponential, mean $\theta$ | $\theta$ | $\dfrac1{\theta^2}$ |
| Exponential, rate $\lambda$ | $\lambda$ | $\dfrac1{\lambda^2}$ |

## 3. The Cramér–Rao Lower Bound (CRLB)

**Theorem.** Let $X_1,\dots,X_n$ be iid from $f(x;\theta)$ satisfying the regularity conditions and let $T=T(X_1,\dots,X_n)$ be an estimator with $E_\theta[T]=\tau(\theta)$ (finite variance). Then

$$\boxed{\mathrm{Var}_\theta(T)\ \ge\ \frac{\big[\tau'(\theta)\big]^2}{I_n(\theta)}=\frac{\big[\tau'(\theta)\big]^2}{n\,I(\theta)}}$$

**Special case: unbiased estimator of $\theta$** ($\tau(\theta)=\theta$, $\tau'=1$):

$$\mathrm{Var}_\theta(\hat\theta)\ge\frac{1}{n\,I(\theta)}.$$

For a biased estimator with bias $b(\theta)$, $\tau'(\theta)=1+b'(\theta)$ in the general form, so bias can reduce variance below $1/(nI)$ (but at a cost in MSE).

### Derivation (Cauchy–Schwarz)

1. **Covariance with the score equals $\tau'$.** $E[U]=0$, so $\mathrm{Cov}(T,U)=E[TU]$. Write $U=\frac{\partial}{\partial\theta}\ln L=\frac{1}{L}\frac{\partial L}{\partial\theta}$:

$$E[TU]=\int T(\mathbf x)\frac{1}{L}\frac{\partial L}{\partial\theta}\,L\,d\mathbf x=\frac{\partial}{\partial\theta}\int T(\mathbf x)L\,d\mathbf x=\frac{\partial}{\partial\theta}E_\theta[T]=\tau'(\theta).$$

(interchange of derivative and integral: regularity condition 3).

2. **Cauchy–Schwarz inequality:** $\mathrm{Cov}(T,U)^2\le\mathrm{Var}(T)\,\mathrm{Var}(U)$. Substituting step 1 and $\mathrm{Var}(U)=I_n(\theta)$:

$$[\tau'(\theta)]^2\le\mathrm{Var}(T)\,I_n(\theta)\ \Longrightarrow\ \mathrm{Var}(T)\ge\frac{[\tau'(\theta)]^2}{I_n(\theta)}.\qquad\blacksquare$$

Cauchy–Schwarz is the same fact as $\lvert\rho\rvert\le1$ (Topic 5): the estimator can be no more correlated with the score than perfectly.

```mermaid
flowchart TD
    A["Log-likelihood l(theta)"] --> B["Score U = dl/dtheta"]
    B --> C["E[U] = 0 (regularity)"]
    B --> D["Var(U) = I_n(theta) = n I(theta)"]
    E["Unbiased T: E[T] = tau(theta)"] --> F["Cov(T, U) = tau'(theta)"]
    C --> F
    F --> G["Cauchy-Schwarz:<br/>Cov(T,U)^2 <= Var(T) Var(U)"]
    D --> G
    G --> H["Var(T) >= tau'(theta)^2 / (n I(theta))"]
```

## 4. Attainment and Efficient Estimators

**Efficiency.** An unbiased estimator $\hat\theta$ is **efficient** if it attains the CRLB, $\mathrm{Var}(\hat\theta)=\frac{1}{nI(\theta)}$ for all $\theta$. The **efficiency** of any unbiased estimator is

$$e(\hat\theta)=\frac{1/(nI(\theta))}{\mathrm{Var}(\hat\theta)}\in(0,1].$$

**When is the bound attained?** Equality in Cauchy–Schwarz holds iff $U$ is a linear function of $T$:

$$U(\theta)=\frac{\partial\ell}{\partial\theta}=k(\theta)\,\big[T-\tau(\theta)\big]$$

for some function $k(\theta)$ not depending on the data. Then $\mathrm{Var}(T)=\tau'(\theta)/k(\theta)$. In practice, the bound is attained only for the **mean parameter of a one-parameter exponential family** (and affine functions of it): $\bar X$ for $\mu$ (normal), $p$ (Bernoulli/binomial), $\lambda$ (Poisson), $\theta$ (exponential mean).

**Relationship to MVUE.**

- An efficient estimator is automatically the MVUE (nothing unbiased can do better).
- The converse is **false**: an MVUE may exist but fail to reach the bound, because the bound is not always attainable. Example: $S^2$ for $\sigma^2$ when $\mu$ is unknown (efficiency $(n-1)/n$, Q2). A sharper tool (Lehmann–Scheffé, Topic 7) is then needed to prove it is the MVUE.
- When the bound is not attained there is no certificate of optimality from CRLB alone.

**Regularity matters.** If the support depends on $\theta$ the bound may simply be false. For $U(0,\theta)$ the unbiased $\frac{n+1}{n}X_{(n)}$ has variance $\frac{\theta^2}{n(n+2)}$, which is of order $1/n^2$ and **smaller** than the formal "bound" $\theta^2/n$ obtained by plugging in $I(\theta)=1/\theta^2$.

```mermaid
flowchart TD
    S["Given model f(x; theta) and an unbiased T"] --> R{"Regularity holds?<br/>(support free of theta,<br/>differentiation under integral)"}
    R -- no --> X["CRLB not valid<br/>(e.g. Uniform 0 to theta)"]
    R -- yes --> I["Compute I(theta) = Var(score)<br/>or -E[second derivative]"]
    I --> B["CRLB = 1 / (n I(theta))"]
    B --> C{"Var(T) = CRLB?"}
    C -- yes --> EF["T efficient, hence MVUE"]
    C -- no --> EF2["Efficiency e = CRLB / Var(T) < 1;<br/>T may still be MVUE"]
```

## 5. Computation Recipe

1. Write $\ln f(x;\theta)$ for one observation.
2. Differentiate once: score $U_1=\partial\ln f/\partial\theta$. Check $E[U_1]=0$.
3. Fisher information: $I(\theta)=E[U_1^2]$ or $-E[\partial^2\ln f/\partial\theta^2]$ (usually the second form is easier).
4. Multiply by $n$: $I_n=nI$.
5. For parameter $\tau(\theta)$: bound $=[\tau'(\theta)]^2/(nI(\theta))$.
6. Compare with the variance of the candidate estimator; report efficiency.

## Worked Example

**Problem.** $X_1,\dots,X_n$ iid exponential with mean $\theta$: $f(x;\theta)=\frac1\theta e^{-x/\theta}$, $x>0$. (a) Find the score and verify $E[U_1]=0$. (b) Find $I(\theta)$ by both formulas. (c) Find the CRLB for unbiased estimators of $\theta$; show $\bar X$ attains it. (d) Find the CRLB for the **rate** $\lambda=1/\theta$ and decide whether the unbiased estimator $\hat\lambda=\frac{n-1}{\sum X_i}$ is efficient.

**Regularity.** Support $(0,\infty)$ is free of $\theta$; the density is smooth: conditions hold.

**(a) Score.** $\ln f=-\ln\theta-\dfrac x\theta$, so

$$U_1=\frac{\partial\ln f}{\partial\theta}=-\frac1\theta+\frac{x}{\theta^2}=\frac{x-\theta}{\theta^2}.$$

$E[U_1]=\dfrac{E[X]-\theta}{\theta^2}=0$ since $E[X]=\theta$ (as promised by the theory).

**(b) Information.**

*First form:* $I(\theta)=E[U_1^2]=\dfrac{E(X-\theta)^2}{\theta^4}=\dfrac{\mathrm{Var}(X)}{\theta^4}=\dfrac{\theta^2}{\theta^4}=\dfrac1{\theta^2}$.

*Second form:* $\dfrac{\partial^2\ln f}{\partial\theta^2}=\dfrac1{\theta^2}-\dfrac{2x}{\theta^3}$, so $E[\cdot]=\dfrac1{\theta^2}-\dfrac{2\theta}{\theta^3}=-\dfrac1{\theta^2}$ and $I(\theta)=\dfrac1{\theta^2}$. Same answer.

For the sample, $I_n(\theta)=\dfrac n{\theta^2}$.

**(c) CRLB for $\theta$.**

$$\mathrm{Var}(\hat\theta)\ge\frac{1}{I_n(\theta)}=\frac{\theta^2}{n}.$$

$\bar X$ is unbiased with $\mathrm{Var}(\bar X)=\dfrac{\mathrm{Var}(X)}{n}=\dfrac{\theta^2}{n}$, **equal to the bound**: $\bar X$ is efficient (hence MVUE). Check with the attainment condition: $U=\sum\frac{X_i-\theta}{\theta^2}=\frac{n}{\theta^2}(\bar X-\theta)$, linear in $\bar X$ with $k(\theta)=n/\theta^2$; variance $=\tau'/k=\theta^2/n$, as found.

**(d) Rate $\lambda=\tau(\theta)=1/\theta$.** $\tau'(\theta)=-1/\theta^2$, so

$$\mathrm{CRLB}_\lambda=\frac{[\tau']^2}{I_n}=\frac{\theta^{-4}}{n/\theta^2}=\frac{1}{n\theta^2}=\frac{\lambda^2}{n}.$$

(Consistent with $I(\lambda)=1/\lambda^2$ in the table.) The sum $\sum X_i\sim\mathrm{Gamma}(n,\text{rate }\lambda)$ has $E[1/\sum X_i]=\dfrac{\lambda}{n-1}$ and $E[1/(\sum X_i)^2]=\dfrac{\lambda^2}{(n-1)(n-2)}$, so $\hat\lambda=\dfrac{n-1}{\sum X_i}$ is unbiased with

$$\mathrm{Var}(\hat\lambda)=(n-1)^2\Big[\frac{\lambda^2}{(n-1)(n-2)}-\frac{\lambda^2}{(n-1)^2}\Big]=\frac{\lambda^2}{n-2}.$$

Efficiency: $e=\dfrac{\lambda^2/n}{\lambda^2/(n-2)}=\dfrac{n-2}{n}$. For $n=10$, $e=0.8$: **not efficient** (although it is the MVUE, being an unbiased function of the complete sufficient statistic $\sum X_i$). The bound is not attained here because $\lambda$ is not the mean parameter of the family. The efficiency tends to $1$ as $n\to\infty$ (asymptotic efficiency).

```python
import numpy as np

rng = np.random.default_rng(2)
N, n, th = 10**6, 10, 3.0
x = rng.exponential(th, (N, n))          # mean theta = 3
print(round(float(x.mean()), 3))         # 3.001
print(round(float(x.mean(axis=1).var()), 3), th**2 / n)
# 0.902 0.9   : Var(Xbar) = CRLB = theta^2/n
U1 = (x[:, 0] - th) / th**2              # one-observation score
print(round(float(U1.mean()), 4), round(float(U1.var()), 4))
# 0.0001 0.1114 (theory 0 and 1/theta^2 = 0.1111)
lam = 2.0
y = rng.exponential(1 / lam, (N, n))     # rate lambda = 2
lh = (n - 1) / y.sum(axis=1)
print(round(float(lh.mean()), 3), round(float(lh.var()), 3))
# 2.0 0.499   : theory lam^2/(n-2) = 0.5 > CRLB lam^2/n = 0.4
```

**Interpretation.** For the mean parameter the data can be summarised perfectly by $\bar X$ and its variance sits on the CRLB. After a nonlinear reparameterisation the best unbiased estimator is only $80\%$ efficient at $n=10$. The loss is $O(1/n)$ relative, so it matters in small samples only.

## Common Mistakes

> **Watch Out:** Applying the CRLB when the regularity conditions fail. For $U(0,\theta)$, $f=1/\theta$ on $(0,\theta)$ has $\theta$-dependent support; the formal value $\theta^2/n$ is not a bound, and the unbiased $\frac{n+1}{n}X_{(n)}$ has variance $\theta^2/(n(n+2))\ll\theta^2/n$. Always state "under regularity conditions" in an exam answer. The bound also applies **only to unbiased estimators** (or, in the general form, to estimators with a known bias function).

> **Watch Out:** Using $I(\theta)$ instead of $nI(\theta)$ in the bound, or forgetting the reparameterisation factor. The bound for $n$ observations is $1/(nI(\theta))$, and for a function $\tau(\theta)$ it is $[\tau'(\theta)]^2/(nI(\theta))$. Also remember the second-derivative form carries a **minus sign**: $I=-E[\partial^2\ln f/\partial\theta^2]$.

> **Watch Out:** Concluding "the MVUE must attain the CRLB". The MVUE is the best unbiased estimator, but the bound may be unattainable. $S^2$ is the MVUE of $\sigma^2$ for normal data with unknown mean, yet its variance $2\sigma^4/(n-1)$ exceeds the CRLB $2\sigma^4/n$. Conversely, failing to attain the bound does **not** prove an estimator is poor.

## Solved Practice Questions

### Q1 (Fisher information of a Bernoulli sample)

$X_1,\dots,X_n$ iid Bernoulli($p$). Find $I(p)$, the CRLB for unbiased estimators of $p$, and show that $\hat p=\bar X$ is efficient. Evaluate for $n=50$, $p=0.3$.

**Solution.** $\ln f=x\ln p+(1-x)\ln(1-p)$, $x\in\{0,1\}$.

$$\frac{\partial\ln f}{\partial p}=\frac xp-\frac{1-x}{1-p},\qquad\frac{\partial^2\ln f}{\partial p^2}=-\frac{x}{p^2}-\frac{1-x}{(1-p)^2}.$$

$$I(p)=-E[\cdot]=\frac{p}{p^2}+\frac{1-p}{(1-p)^2}=\frac1p+\frac1{1-p}=\frac{1}{p(1-p)}.$$

CRLB $=\dfrac{1}{nI(p)}=\dfrac{p(1-p)}{n}$. Since $\mathrm{Var}(\bar X)=\dfrac{p(1-p)}{n}$, the bound is attained: $\bar X$ is efficient and MVUE. (Attainment form: $U=\sum\big[\frac{X_i}{p}-\frac{1-X_i}{1-p}\big]=\frac{n(\bar X-p)}{p(1-p)}$, linear in $\bar X$.)

Numbers: $n=50$, $p=0.3$: CRLB $=\dfrac{0.3\times0.7}{50}=0.0042$, standard deviation $0.0648$. (Simulation: $\mathrm{Var}(\bar X)=0.0042$.) The bound $p(1-p)/n$ is largest at $p=\tfrac12$: proportions near $0.5$ are the hardest to estimate.

### Q2 (normal variance: bound attained or not)

$X_i\sim N(\mu,\sigma^2)$, $n=10$. (a) With $\mu$ known, show $\hat v=\frac1n\sum(X_i-\mu)^2$ is efficient for $v=\sigma^2$. (b) With $\mu$ unknown, find the efficiency of $S^2$.

**Solution.** Use $v=\sigma^2$: $\ln f=-\frac12\ln(2\pi v)-\frac{(x-\mu)^2}{2v}$.

$$\frac{\partial\ln f}{\partial v}=-\frac1{2v}+\frac{(x-\mu)^2}{2v^2},\qquad\frac{\partial^2\ln f}{\partial v^2}=\frac1{2v^2}-\frac{(x-\mu)^2}{v^3}.$$

$E[(X-\mu)^2]=v$, so $I(v)=-\Big[\frac1{2v^2}-\frac v{v^3}\Big]=\frac1{2v^2}$ and CRLB $=\dfrac{2v^2}{n}=\dfrac{2\sigma^4}{n}$.

(a) $\hat v$ is unbiased. Since $(X_i-\mu)^2/\sigma^2\sim\chi^2_1$ (variance 2), $\mathrm{Var}(\hat v)=\dfrac{\sigma^4\cdot2n}{n^2}=\dfrac{2\sigma^4}{n}$: **equals the bound; efficient.** (The score is $\frac{n}{2v^2}(\hat v-v)$, linear in $\hat v$.)

(b) $S^2$ has $\mathrm{Var}(S^2)=\dfrac{2\sigma^4}{n-1}$, so

$$e(S^2)=\frac{2\sigma^4/n}{2\sigma^4/(n-1)}=\frac{n-1}{n}=0.9\quad(n=10).$$

The price for estimating $\mu$ is one degree of freedom, a 10% efficiency loss at $n=10$. $S^2$ is still the MVUE (complete sufficient statistic $(\bar X,S^2)$) even though it misses the bound. Simulation gives $\mathrm{Var}(S^2)=0.2227\sigma^4$ against $0.2222$ theory and $\mathrm{Var}(\hat v)=0.2005\sigma^4$ against $0.2$.

### Q3 (bound for a function of the parameter, and invalid use)

(a) $X_i\sim\mathrm{Poisson}(\lambda)$. Find the CRLB for unbiased estimators of $\tau(\lambda)=e^{-\lambda}=P(X=0)$ and compare with the Rao–Blackwell estimator $W^*=\big(\frac{n-1}{n}\big)^{\sum X_i}$ for $n=5$, $\lambda=2$ (Topic 7: $\mathrm{Var}(W^*)=0.0090$). (b) For $U(0,\theta)$, $n=10$, $\theta=10$, compute the formal bound $\theta^2/n$ and compare with the actual variance of $\frac{n+1}{n}X_{(n)}$.

**Solution.**

(a) $\ln f=-\lambda+x\ln\lambda-\ln x!$, $\frac{\partial^2\ln f}{\partial\lambda^2}=-\frac{x}{\lambda^2}$, so $I(\lambda)=\dfrac{E[X]}{\lambda^2}=\dfrac1\lambda$ and $I_n=\dfrac n\lambda$. With $\tau'(\lambda)=-e^{-\lambda}$:

$$\mathrm{CRLB}=\frac{e^{-2\lambda}}{n/\lambda}=\frac{\lambda e^{-2\lambda}}{n}.$$

At $n=5$, $\lambda=2$: $\dfrac{2e^{-4}}{5}=\dfrac{2\times0.018316}{5}=0.00733$. The actual variance of the MVUE is $0.0090>0.00733$, so $W^*$ has efficiency $0.00733/0.0090\approx0.81$: the MVUE does not attain the bound (as for $\hat\lambda$ in the worked example) but improves vastly on the crude estimator $\mathbf 1\{X_1=0\}$ (variance $0.117$).

(b) The formal quantity $1/(nI)$ with $I=1/\theta^2$ is $\theta^2/n=10$. The actual variance is $\dfrac{\theta^2}{n(n+2)}=\dfrac{100}{120}=0.833$, **twelve times smaller than the "bound"**. No contradiction: the regularity condition (support free of $\theta$) fails, so the inequality does not apply. (Simulation: $0.831$.)

## Unsolved Practice Set

1. Let $X_1,\dots,X_n$ be iid Poisson($\lambda$). (a) Show $E[U_1]=0$ for the one-observation score and compute $I(\lambda)$ using both the variance form and the second-derivative form. (b) State the CRLB for unbiased estimators of $\lambda$, and show that $\bar X$ attains it, using the attainment condition on the score. (c) Find the CRLB for estimating $\lambda^2$ and decide whether $\bar X^2-\bar X/n$ (unbiased for $\lambda^2$) can attain it.

2. Prove the Cramér–Rao inequality for an unbiased estimator $T$ of $\theta$ from first principles: show that $\mathrm{Cov}(T,U)=1$ and apply the Cauchy–Schwarz inequality. State exactly where each regularity condition is used, and explain why the proof breaks for $X_i\sim U(0,\theta)$.

3. For the normal model $N(\mu,\sigma^2)$ with $\sigma^2$ known, compute the Fisher information for $\mu$ and the CRLB for unbiased estimators of $\mu$. An analyst proposes the sample median as an estimator of $\mu$, whose large-sample variance is $\dfrac{\pi\sigma^2}{2n}$. Compute its asymptotic efficiency and interpret it as a required sample-size multiple relative to $\bar X$.

## One-Page Revision Sheet

### Definitions

| Object | Formula |
|---|---|
| Likelihood | $L(\theta)=\prod f(x_i;\theta)$ |
| Log-likelihood | $\ell=\sum\ln f(x_i;\theta)$ |
| Score | $U=\partial\ell/\partial\theta$ |
| Fisher information (1 obs) | $I(\theta)=E[U_1^2]=\mathrm{Var}(U_1)=-E[\partial^2\ln f/\partial\theta^2]$ |
| Information in $n$ obs | $I_n=nI$ |
| Efficiency | $e=\mathrm{CRLB}/\mathrm{Var}(\hat\theta)\le1$ |

### Key results

| Result | Statement |
|---|---|
| Score has mean zero | $E_\theta[U]=0$ (regularity) |
| CRLB (unbiased for $\theta$) | $\mathrm{Var}(\hat\theta)\ge\dfrac1{nI(\theta)}$ |
| CRLB (for $\tau(\theta)$) | $\mathrm{Var}(T)\ge\dfrac{[\tau'(\theta)]^2}{nI(\theta)}$ |
| Reparameterisation | $I_\tau=I_\theta/[\tau'(\theta)]^2$ |
| Proof core | $\mathrm{Cov}(T,U)=\tau'(\theta)$ and Cauchy–Schwarz |
| Attainment | iff $U=k(\theta)[T-\tau(\theta)]$ (mean parameter of exponential family) |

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
2. Bound applies to **unbiased** estimators (use $[1+b'(\theta)]^2/(nI)$ if bias $b(\theta)$ is known).
3. Efficient $\Rightarrow$ MVUE; MVUE $\not\Rightarrow$ efficient ($S^2$ has $e=(n-1)/n$; $\hat\lambda=(n-1)/\sum X_i$ has $e=(n-2)/n$).
4. Bound for functions of $\theta$ needs $[\tau'(\theta)]^2$; do not forget the factor $n$.
5. Uniform$(0,\theta)$ violates regularity: the CRLB does not apply and $\frac{n+1}{n}X_{(n)}$ has variance $O(1/n^2)$.
6. Large $I$ means sharp likelihood and small achievable variance; efficiency tells how many extra observations an inefficient estimator requires ($1/e$).
