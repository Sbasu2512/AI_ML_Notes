# Point Estimation

*EMC 5103 – Probability and Statistics*

> **Intuition:** A population has some unknown fixed number we care about (the true average height, the true defect rate). We cannot measure everyone, so we measure a sample and compute one number from it as our best guess. Because a different sample would give a different guess, the guess itself is random. **Point estimation** is the study of which recipes for guessing are good: on average right (**unbiased**), not too jumpy (**low variance**), and getting better with more data (**consistent**). Often a small bias is worth accepting if it removes a lot of jumpiness, which is why the final yardstick is **mean square error**.

## 1. Basic Vocabulary

| Term | Meaning | Example (average height) |
|---|---|---|
| **Population** | the full collection (or distribution) of interest | all adults in a city, modelled by $f(x;\theta)$ |
| **Parameter** $\theta$ | fixed, unknown number describing the population | true mean $\mu$, true variance $\sigma^2$ |
| **Sample** | $X_1,\dots,X_n$, random variables; usually **iid** from $f(x;\theta)$ | $n$ people drawn at random |
| **Statistic** | any function $T(X_1,\dots,X_n)$ of the sample not involving unknown parameters | $\bar X$, $S^2$, $\max X_i$ |
| **Estimator** $\hat\theta$ | a statistic used to guess $\theta$; a *random variable* (a rule) | $\hat\mu=\bar X$ |
| **Estimate** | the numerical value the estimator takes on observed data; a *number* | $\bar x=172.4$ cm |

Key distinction: the parameter is fixed and the estimator is random. Probability statements ("unbiased", "variance") are about the estimator over repeated sampling; they are not about a single estimate.

```mermaid
flowchart LR
    P["Population<br/>parameter theta (fixed, unknown)"] -->|"random sampling"| S["Sample X1..Xn"]
    S -->|"rule T"| E["Estimator theta-hat = T(X1..Xn)<br/>(random variable)"]
    E -->|"observed data"| N["Estimate: a number"]
    E -.->|"repeat sampling"| D["Sampling distribution of theta-hat"]
```

**Sampling distribution.** The distribution of $\hat\theta$ over all possible samples of size $n$ (Topic 6). All properties below are properties of this distribution: its mean (bias), its spread (variance), and where it goes as $n\to\infty$ (consistency).

## 2. Bias and Unbiasedness

**Definition.** The **bias** of $\hat\theta$ for $\theta$ is

$$\mathrm{Bias}(\hat\theta)=E[\hat\theta]-\theta.$$

$\hat\theta$ is **unbiased** if $E[\hat\theta]=\theta$ for every possible value of $\theta$. Intuition: aim at the true value on average; over many repetitions the estimates scatter evenly around $\theta$.

### Standard unbiased estimators

For iid $X_i$ with mean $\mu$ and variance $\sigma^2$:

- **Sample mean.** $E[\bar X]=\frac1n\sum E[X_i]=\mu$. Unbiased, with $\mathrm{Var}(\bar X)=\sigma^2/n$.
- **Sample proportion.** $\hat p=\bar X$ for Bernoulli data is unbiased for $p$, $\mathrm{Var}=p(1-p)/n$.

### Sample variance: why divide by $n-1$

Define $S_n^2=\frac1n\sum(X_i-\bar X)^2$ and $S^2=\frac1{n-1}\sum(X_i-\bar X)^2$. Start from the identity (add and subtract $\mu$)

$$\sum_{i=1}^n(X_i-\bar X)^2=\sum_{i=1}^n(X_i-\mu)^2-n(\bar X-\mu)^2.$$

Take expectations, using $E(X_i-\mu)^2=\sigma^2$ and $E(\bar X-\mu)^2=\mathrm{Var}(\bar X)=\sigma^2/n$:

$$E\Big[\sum(X_i-\bar X)^2\Big]=n\sigma^2-n\cdot\frac{\sigma^2}{n}=(n-1)\sigma^2.$$

Therefore

$$E[S^2]=\sigma^2\ (\text{unbiased}),\qquad E[S_n^2]=\frac{n-1}{n}\sigma^2\ (\text{biased low}).$$

Reason: deviations are measured from $\bar X$, which is fitted to the same data and sits closer to the points than $\mu$ does, so the spread is under-counted. Only $n-1$ deviations are free (they sum to 0); this is the **degrees of freedom** idea.

### Limitations of unbiasedness

- Unbiased estimators may not exist, or can be absurd (e.g. a single observation $X_1$ is unbiased for $\mu$ but ignores the other $n-1$ data points).
- Unbiasedness is not preserved by nonlinear maps: $E[S]\ne\sigma$ even though $E[S^2]=\sigma^2$ (Jensen).
- Unbiased estimators can have larger MSE than biased ones (Section 5).

## 3. Consistency and Sufficiency *(Supporting Concepts)*

### Consistency

$\hat\theta_n$ is **consistent** for $\theta$ if $\hat\theta_n\xrightarrow{P}\theta$ as $n\to\infty$, i.e. $P(\lvert\hat\theta_n-\theta\rvert>\varepsilon)\to0$ for all $\varepsilon>0$. It is a large-sample requirement: with enough data the estimator pins down the truth.

**Sufficient condition.** If $\mathrm{Bias}(\hat\theta_n)\to0$ and $\mathrm{Var}(\hat\theta_n)\to0$, then $\hat\theta_n$ is consistent. Proof: $\mathrm{MSE}=\mathrm{Var}+\mathrm{Bias}^2\to0$, and by Markov's inequality applied to $(\hat\theta_n-\theta)^2$,

$$P(\lvert\hat\theta_n-\theta\rvert>\varepsilon)\le\frac{E[(\hat\theta_n-\theta)^2]}{\varepsilon^2}=\frac{\mathrm{MSE}}{\varepsilon^2}\to0.$$

Examples: $\bar X$ (WLLN); $S^2$ and $S_n^2$ (both consistent, though $S_n^2$ is biased); the sample maximum for $U(0,\theta)$. An unbiased estimator need not be consistent ($X_1$ alone), and a biased one can be.

### Sufficiency

A statistic $T(X_1,\dots,X_n)$ is **sufficient** for $\theta$ if it captures all the information in the sample about $\theta$: given $T$, the conditional distribution of the sample no longer depends on $\theta$. Once you know $T$, the raw data add nothing about $\theta$.

**Fisher–Neyman factorisation theorem.** $T$ is sufficient for $\theta$ iff the joint density/PMF factors as

$$f(x_1,\dots,x_n;\theta)=g\big(T(x);\theta\big)\cdot h(x),$$

where $h$ does not depend on $\theta$.

*Example (Bernoulli).* $f(x;p)=p^{\sum x_i}(1-p)^{n-\sum x_i}$ depends on the data only through $T=\sum x_i$, so $T$ (the number of successes) is sufficient: the order of successes is irrelevant.
*Example (Poisson($\lambda$)).* $f=\dfrac{e^{-n\lambda}\lambda^{\sum x_i}}{\prod x_i!}$, so $T=\sum X_i$ is sufficient ($h=1/\prod x_i!$).
*Example (Normal, known $\sigma$).* $\bar X$ is sufficient for $\mu$.

**Why it matters: Rao–Blackwell theorem.** If $W$ is any unbiased estimator of $\theta$ and $T$ is sufficient, then $W^*=E[W\mid T]$ is again unbiased and $\mathrm{Var}(W^*)\le\mathrm{Var}(W)$. (Proof: tower law for unbiasedness; total variance $\mathrm{Var}(W)=E[\mathrm{Var}(W\mid T)]+\mathrm{Var}(W^*)\ge\mathrm{Var}(W^*)$; sufficiency ensures $W^*$ does not involve $\theta$ so it is a statistic.) Conditioning on a sufficient statistic never hurts.

## 4. Minimum Variance Unbiased Estimator (MVUE)

**Definition.** An estimator $\hat\theta^*$ is a **UMVUE** (uniformly minimum variance unbiased estimator; commonly "MVUE") if

1. it is unbiased: $E_\theta[\hat\theta^*]=\theta$ for all $\theta$, and
2. $\mathrm{Var}_\theta(\hat\theta^*)\le\mathrm{Var}_\theta(\tilde\theta)$ for every $\theta$ and every other unbiased estimator $\tilde\theta$.

Interpretation: among all estimators that are right on average, it is the least jumpy, for every value of the true parameter.

**How MVUEs are found.**

- *Lehmann–Scheffé theorem:* if $T$ is a **complete sufficient** statistic and $\phi(T)$ is unbiased for $\theta$, then $\phi(T)$ is the (unique) MVUE. Completeness means no non-trivial function of $T$ has expectation $0$ for all $\theta$ (it makes the unbiased function of $T$ unique).
- *Rao–Blackwellisation:* start from any unbiased estimator, condition on a complete sufficient statistic.
- *Cramér–Rao bound (Topic 8):* if an unbiased estimator attains the lower bound it is automatically MVUE.

**Known MVUEs.** $\bar X$ for $\mu$ (normal) and for $p$ (Bernoulli); $S^2$ for $\sigma^2$ (normal); $\bar X$ for $\lambda$ (Poisson).

Caveats: an MVUE may not exist; when it exists it may still lose to a biased estimator in MSE; "uniformly" means the same estimator must win for all $\theta$.

## 5. Mean Square Error and the Bias–Variance Decomposition

**Definition.**

$$\mathrm{MSE}(\hat\theta)=E\big[(\hat\theta-\theta)^2\big].$$

It is the average squared distance of the estimate from the truth; it penalises both systematic error and scatter.

**Decomposition.** Add and subtract $E[\hat\theta]$:

$$\begin{aligned}
\mathrm{MSE}(\hat\theta)&=E\big[(\hat\theta-E\hat\theta)+(E\hat\theta-\theta)\big]^2\\
&=E(\hat\theta-E\hat\theta)^2+2(E\hat\theta-\theta)\underbrace{E(\hat\theta-E\hat\theta)}_{=0}+(E\hat\theta-\theta)^2\\
&=\boxed{\mathrm{Var}(\hat\theta)+\big[\mathrm{Bias}(\hat\theta)\big]^2}
\end{aligned}$$

The cross term vanishes because $E[\hat\theta-E\hat\theta]=0$ and $E\hat\theta-\theta$ is a constant. For an unbiased estimator, $\mathrm{MSE}=\mathrm{Var}$.

```mermaid
flowchart TD
    M["MSE = E[(theta-hat - theta)^2]"] --> V["Variance<br/>scatter around E[theta-hat]"]
    M --> B["Bias squared<br/>(E[theta-hat] - theta)^2<br/>systematic offset"]
    V -.->|"reduce by more data<br/>or shrinkage"| T["Trade-off:<br/>accept a little bias for much less variance"]
    B -.-> T
```

**Bias–variance trade-off.** Shrinking an estimator towards a fixed value reduces its variance but introduces bias; if the variance saved exceeds the squared bias added, MSE falls. This is the statistical core of regularisation (ridge, weight decay) in machine learning.

## 6. Comparing Estimators; Efficiency

Estimators are compared by MSE, as a function of $\theta$ (and $n$). Estimator $\hat\theta_1$ **dominates** $\hat\theta_2$ if $\mathrm{MSE}_1(\theta)\le\mathrm{MSE}_2(\theta)$ for all $\theta$ with strict inequality somewhere. Frequently neither dominates (their MSE curves cross), so there is no universally best estimator unless we restrict the class (e.g. to unbiased estimators, where the MVUE wins).

**Efficiency (of $\hat\theta_1$ relative to $\hat\theta_2$)**, for unbiased estimators:

$$\mathrm{eff}(\hat\theta_1,\hat\theta_2)=\frac{\mathrm{Var}(\hat\theta_2)}{\mathrm{Var}(\hat\theta_1)}.$$

Greater than 1 means $\hat\theta_1$ is more efficient. In general (biased allowed) use the MSE ratio $\mathrm{MSE}(\hat\theta_2)/\mathrm{MSE}(\hat\theta_1)$. Interpretation: if $\mathrm{eff}=2$, $\hat\theta_2$ needs twice as many observations to match $\hat\theta_1$'s precision (since variances scale like $1/n$).

**Absolute efficiency** compares an unbiased estimator with the smallest variance any unbiased estimator could have, the Cramér–Rao bound: $\mathrm{eff}(\hat\theta)=\mathrm{CRLB}/\mathrm{Var}(\hat\theta)\le1$ (Topic 8).

**Property summary.**

| Property | Question it answers | Quantity |
|---|---|---|
| Unbiasedness | right on average? | $E\hat\theta-\theta$ |
| Efficiency / variance | how jumpy? | $\mathrm{Var}(\hat\theta)$ |
| MSE | overall accuracy | $\mathrm{Var}+\mathrm{Bias}^2$ |
| Consistency | right with infinite data? | $\hat\theta_n\xrightarrow{P}\theta$ |
| Sufficiency | uses all information? | factorisation theorem |

## Worked Example

**Problem.** A sample $X_1,\dots,X_n$ is drawn iid from $U(0,\theta)$, $\theta>0$ unknown. Consider three estimators:

$$\hat\theta_1=2\bar X,\qquad\hat\theta_2=X_{(n)}=\max_iX_i,\qquad\hat\theta_3=\frac{n+1}{n}X_{(n)}.$$

(a) Find the bias, variance and MSE of each. (b) Which are unbiased and consistent? (c) Evaluate for $\theta=10$, $n=10$ and the relative efficiency of $\hat\theta_3$ with respect to $\hat\theta_1$.

**Given.** For $U(0,\theta)$: $E[X]=\theta/2$, $\mathrm{Var}(X)=\theta^2/12$.

**Approach.** The first estimator comes from the mean. The maximum needs its own distribution: derive its CDF and PDF, then moments.

**(a-1) $\hat\theta_1=2\bar X$.** $E=2\cdot\frac\theta2=\theta$: unbiased. $\mathrm{Var}=4\cdot\frac{\theta^2/12}{n}=\frac{\theta^2}{3n}$. So $\mathrm{MSE}_1=\dfrac{\theta^2}{3n}$.

**(a-2) The maximum.** For $0<t<\theta$, $P(X_{(n)}\le t)=P(\text{all }X_i\le t)=(t/\theta)^n$, hence

$$f_{X_{(n)}}(t)=\frac{n\,t^{n-1}}{\theta^n},\quad0<t<\theta.$$

$$E[X_{(n)}]=\int_0^\theta t\frac{nt^{n-1}}{\theta^n}dt=\frac{n}{n+1}\theta,\qquad E[X_{(n)}^2]=\frac{n}{n+2}\theta^2.$$

$$\mathrm{Var}(X_{(n)})=\frac{n\theta^2}{n+2}-\frac{n^2\theta^2}{(n+1)^2}=\frac{n\,\theta^2}{(n+1)^2(n+2)}.$$

Bias of $\hat\theta_2$: $\frac{n}{n+1}\theta-\theta=-\frac{\theta}{n+1}$ (always underestimates). Then

$$\mathrm{MSE}_2=\frac{n\theta^2}{(n+1)^2(n+2)}+\frac{\theta^2}{(n+1)^2}=\frac{2\,\theta^2}{(n+1)(n+2)}.$$

**(a-3) Bias-corrected maximum.** $E[\hat\theta_3]=\frac{n+1}{n}\cdot\frac{n}{n+1}\theta=\theta$: unbiased. Its variance is

$$\mathrm{Var}(\hat\theta_3)=\Big(\frac{n+1}{n}\Big)^2\frac{n\theta^2}{(n+1)^2(n+2)}=\frac{\theta^2}{n(n+2)}=\mathrm{MSE}_3.$$

**(b)** $\hat\theta_1$ and $\hat\theta_3$ are unbiased; $\hat\theta_2$ is biased. All three are consistent: $\mathrm{Bias}\to0$ and $\mathrm{Var}\to0$ for each as $n\to\infty$.

**(c) Numbers ($\theta=10$, $n=10$).**

| Estimator | Bias | Variance | MSE |
|---|---|---|---|
| $\hat\theta_1=2\bar X$ | $0$ | $3.333$ | $3.333$ |
| $\hat\theta_2=X_{(n)}$ | $-0.909$ | $0.689$ | $1.515$ |
| $\hat\theta_3=\frac{n+1}{n}X_{(n)}$ | $0$ | $0.833$ | $0.833$ |

Relative efficiency of $\hat\theta_3$ with respect to $\hat\theta_1$:

$$\frac{\mathrm{Var}(\hat\theta_1)}{\mathrm{Var}(\hat\theta_3)}=\frac{\theta^2/(3n)}{\theta^2/(n(n+2))}=\frac{n+2}{3}=4\quad(n=10).$$

So $2\bar X$ needs about four times as many observations as the corrected maximum for the same precision, and the ratio grows with $n$ (variance of order $1/n^2$ against $1/n$).

```python
import numpy as np

rng = np.random.default_rng(1)
th, n, N = 10, 10, 10**6
x = rng.uniform(0, th, (N, n))
m, xb = x.max(axis=1), x.mean(axis=1)
for name, e in [("2*Xbar", 2 * xb), ("max", m),
                ("(n+1)/n*max", (n + 1) / n * m)]:
    print(name, round(e.mean(), 3), round(e.var(), 3),
          round(((e - th) ** 2).mean(), 3))
# 2*Xbar       10.0  3.332  3.332
# max           9.091 0.69   1.517
# (n+1)/n*max  10.0  0.835  0.835
```

The simulation agrees with the formulas.

**Interpretation.** (i) The biased $\hat\theta_2$ has lower MSE than the unbiased $\hat\theta_1$ (1.515 vs 3.333): unbiasedness is not everything. (ii) Correcting $\hat\theta_2$'s bias gives $\hat\theta_3$, which wins on both counts and is the MVUE here ($X_{(n)}$ is complete and sufficient, so Lehmann–Scheffé applies). (iii) $2\bar X$ is not a function of the sufficient statistic $X_{(n)}$ and is therefore inefficient, consistent with Rao–Blackwell. (Complexity: simulation is $O(Nn)$ time and memory.)

## Common Mistakes

> **Watch Out:** Confusing estimator and estimate, or reading "unbiased" as a property of one result. $E[\hat\theta]=\theta$ is a statement about the average over repeated samples; a particular estimate can be far off. The parameter $\theta$ is a constant; the randomness lives in $\hat\theta$. Also, unbiased does **not** mean best: compare variance and MSE.

> **Watch Out:** Using $\mathrm{MSE}=\mathrm{Var}$ for a biased estimator, or forgetting to **square** the bias. Correct: $\mathrm{MSE}=\mathrm{Var}+\mathrm{Bias}^2$. In the example above $\hat\theta_2$ has $\mathrm{Var}=0.689$ but $\mathrm{MSE}=1.515$. Remember also that bias carries over badly under transformation: $S^2$ is unbiased for $\sigma^2$ but $S$ is biased for $\sigma$.

> **Watch Out:** Dividing by $n$ and calling it unbiased variance, or dividing by $n-1$ and calling it the minimum-MSE choice. $\frac1{n-1}\sum(X_i-\bar X)^2$ is the unbiased one; for normal data the divisor that minimises MSE is $n+1$. Which one is "right" depends on the criterion asked for. Also do not claim "consistent $\Rightarrow$ unbiased" or the reverse: they are independent properties (a single $X_1$ is unbiased but not consistent; $S_n^2$ is biased but consistent).

## Solved Practice Questions

### Q1 (MSE of variance estimators)

For a sample of size $n=10$ from a normal distribution with variance $\sigma^2$, compare the estimators $\hat\sigma_d^2=\frac1d\sum(X_i-\bar X)^2$ for divisors $d=n-1,\ n,\ n+1$, using the fact that $\frac{\sum(X_i-\bar X)^2}{\sigma^2}\sim\chi^2_{n-1}$ (mean $n-1$, variance $2(n-1)$).

**Solution.** Let $Q=\sum(X_i-\bar X)^2$, so $E[Q]=(n-1)\sigma^2$ and $\mathrm{Var}(Q)=2(n-1)\sigma^4$. For $\hat\sigma^2_d=Q/d$:

$$\mathrm{Bias}=\frac{(n-1)-d}{d}\sigma^2,\qquad\mathrm{Var}=\frac{2(n-1)}{d^2}\sigma^4.$$

| $d$ | Bias | Variance | MSE |
|---|---|---|---|
| $n-1=9$ | $0$ | $2\sigma^4/9=0.2222\sigma^4$ | $0.2222\sigma^4$ |
| $n=10$ | $-\sigma^2/10$ | $18\sigma^4/100=0.18\sigma^4$ | $0.18+0.01=0.19\sigma^4$ |
| $n+1=11$ | $-2\sigma^2/11$ | $18\sigma^4/121=0.1488\sigma^4$ | $0.1488+0.0331=0.1818\sigma^4$ |

General closed forms: $\mathrm{MSE}(d=n-1)=\frac{2\sigma^4}{n-1}$, $\mathrm{MSE}(d=n)=\frac{(2n-1)\sigma^4}{n^2}$, $\mathrm{MSE}(d=n+1)=\frac{2\sigma^4}{n+1}$. Simulation gives $0.2221,\ 0.1899,\ 0.1818$ (in units of $\sigma^4$).

Conclusion: the unbiased divisor $n-1$ has the **largest** MSE of the three, and $n+1$ the smallest. Biased estimators that shrink slightly are better in MSE, a standard bias–variance trade-off. Use $n-1$ when unbiasedness is required (the standard textbook convention).

### Q2 (shrinkage for a proportion: no estimator is uniformly best)

For $S\sim\mathrm{Bin}(n,p)$ with $n=10$, compare $\hat p_1=S/n$ and $\hat p_2=\dfrac{S+1}{n+2}$ at $p=0.5$ and $p=0.1$.

**Solution.** For $\hat p_1$: unbiased, $\mathrm{MSE}=p(1-p)/n$. For $\hat p_2$: $E[\hat p_2]=\dfrac{np+1}{n+2}$, so

$$\mathrm{Bias}=\frac{np+1}{n+2}-p=\frac{1-2p}{n+2},\qquad\mathrm{Var}=\frac{np(1-p)}{(n+2)^2}.$$

| $p$ | $\mathrm{MSE}(\hat p_1)$ | Bias$^2$ of $\hat p_2$ | Var of $\hat p_2$ | $\mathrm{MSE}(\hat p_2)$ |
|---|---|---|---|---|
| $0.5$ | $0.025$ | $0$ | $2.5/144=0.01736$ | $0.01736$ |
| $0.1$ | $0.009$ | $(0.8/12)^2=0.00444$ | $0.9/144=0.00625$ | $0.01069$ |

At $p=0.5$ the shrunken estimator wins (it pulls the estimate toward $\tfrac12$, which is exactly right there), but at $p=0.1$ the unbiased $\hat p_1$ wins. The MSE curves cross, so **neither estimator dominates**: with MSE as criterion there is no uniformly best estimator in the full class. Restricted to unbiased estimators, $\hat p_1$ is the MVUE. (Simulated MSEs: $0.01735$ and $0.01071$ for $\hat p_2$; $0.02499$ and $0.00900$ for $\hat p_1$.)

### Q3 (sufficiency and Rao–Blackwell improvement)

$X_1,\dots,X_n$ iid $\mathrm{Poisson}(\lambda)$. We want to estimate $\theta=P(X=0)=e^{-\lambda}$. (a) Show that $W=\mathbf 1\{X_1=0\}$ is unbiased. (b) Find $W^*=E[W\mid T]$ with $T=\sum X_i$. (c) Compare variances for $n=5$, $\lambda=2$.

**Solution.**

(a) $E[W]=P(X_1=0)=e^{-\lambda}$: unbiased, but it ignores $X_2,\dots,X_n$.

(b) $T=\sum X_i$ is sufficient (factorisation, Section 3), and $T\sim\mathrm{Poisson}(n\lambda)$. Given $T=t$, the $t$ events are spread among the $n$ variables as $\mathrm{Multinomial}\big(t;\tfrac1n,\dots,\tfrac1n\big)$ (this conditional law is free of $\lambda$: sufficiency), so $X_1\mid T=t\sim\mathrm{Bin}(t,\tfrac1n)$ and

$$W^*=P(X_1=0\mid T)=\Big(1-\frac1n\Big)^T=\Big(\frac{n-1}{n}\Big)^T.$$

Check unbiasedness: the Poisson generating function $E[s^T]=e^{n\lambda(s-1)}$ at $s=\frac{n-1}{n}$ gives $e^{-\lambda}$. (verified). (Complete sufficiency of $T$ makes $W^*$ the MVUE.) Example: $n=5$, $T=3$ gives $W^*=(0.8)^3=0.512$.

(c) $\mathrm{Var}(W)=e^{-\lambda}(1-e^{-\lambda})=0.1353\times0.8647=0.1170$. For $W^*$: $E[W^{*2}]=E[s^{2T}]=e^{n\lambda(s^2-1)}$ with $s^2=0.64$, so $E[W^{*2}]=e^{10(-0.36)}=e^{-3.6}=0.02732$ and

$$\mathrm{Var}(W^*)=0.02732-e^{-4}=0.02732-0.01832=0.0090.$$

The variance falls about thirteen-fold ($0.1170\to0.0090$), with no loss of unbiasedness. Simulation: $\mathrm{Var}(W)=0.1169$, $\mathrm{Var}(W^*)=0.0090$.

## Unsolved Practice Set

1. Let $X_1,\dots,X_n$ be iid with mean $\mu$ and variance $\sigma^2$. (a) Prove that $\sum_i(X_i-\bar X)^2=\sum_i(X_i-\mu)^2-n(\bar X-\mu)^2$ and use it to show $S^2$ is unbiased for $\sigma^2$. (b) Prove $\mathrm{MSE}(\hat\theta)=\mathrm{Var}(\hat\theta)+\mathrm{Bias}^2$. (c) Show that the weighted estimator $\hat\mu_c=c\bar X$ has MSE smaller than $\bar X$ for some $c<1$ when $\mu\ne0$, and find the optimal $c$ in terms of $\mu$, $\sigma^2$ and $n$; explain why it is not a usable estimator.

2. Let $X_1,\dots,X_n$ be iid with density $f(x;\theta)=\theta x^{\theta-1}$ for $0<x<1$ ($\theta>0$). Use the factorisation theorem to find a sufficient statistic for $\theta$. Then, for $\hat\theta_a=\dfrac{n}{-\sum\ln X_i}$ and $\hat\theta_b=\dfrac{n-1}{-\sum\ln X_i}$, determine which is unbiased and compare their MSEs for $n=10$.

3. Two unbiased estimators of a mean $\mu$ from $n=2m$ normal observations are $\hat\mu_A=\bar X$ (all observations) and $\hat\mu_B=\bar X_{\text{odd}}$ (the mean of the odd-numbered observations only). (a) Find their variances and the relative efficiency of $\hat\mu_A$ with respect to $\hat\mu_B$. (b) Interpret the efficiency in terms of sample size. (c) Is $\hat\mu_B$ consistent? Justify using the bias-and-variance criterion.

## One-Page Revision Sheet

### Vocabulary

| Term | Meaning |
|---|---|
| Parameter | fixed unknown constant $\theta$ |
| Statistic | function of the sample, no unknown parameters |
| Estimator | statistic used to guess $\theta$ (random variable) |
| Estimate | observed numerical value of the estimator |
| Sampling distribution | distribution of the estimator over repeated samples |

### Core formulas

| Quantity | Formula |
|---|---|
| Bias | $E[\hat\theta]-\theta$ |
| MSE | $E[(\hat\theta-\theta)^2]=\mathrm{Var}(\hat\theta)+\mathrm{Bias}^2$ |
| Sample mean | $E[\bar X]=\mu$, $\mathrm{Var}=\sigma^2/n$ |
| Sample variance | $S^2=\frac1{n-1}\sum(X_i-\bar X)^2$, $E[S^2]=\sigma^2$; $E[S_n^2]=\frac{n-1}{n}\sigma^2$ |
| Normal variance MSEs | $\frac{2\sigma^4}{n-1}$ ($d=n-1$), $\frac{(2n-1)\sigma^4}{n^2}$ ($d=n$), $\frac{2\sigma^4}{n+1}$ ($d=n+1$) |
| Relative efficiency (unbiased) | $\mathrm{Var}(\hat\theta_2)/\mathrm{Var}(\hat\theta_1)$ |
| Factorisation | $f(x;\theta)=g(T(x);\theta)\,h(x)$ $\Rightarrow$ $T$ sufficient |

### Properties and relationships

| Property | Meaning | Key facts |
|---|---|---|
| Unbiased | $E\hat\theta=\theta$ for all $\theta$ | not preserved by nonlinear maps; may be poor |
| Consistent | $\hat\theta_n\xrightarrow{P}\theta$ | Bias $\to0$ and Var $\to0$ suffices |
| Sufficient | contains all information about $\theta$ | Rao–Blackwell: $E[W\mid T]$ never has larger variance |
| MVUE | unbiased with smallest variance for all $\theta$ | via complete sufficient statistic (Lehmann–Scheffé) or CRLB attainment |
| Efficient | variance reaches CRLB | $\mathrm{eff}=\mathrm{CRLB}/\mathrm{Var}\le1$ (Topic 8) |

### Standard results from the notes

| Model | Result |
|---|---|
| $U(0,\theta)$ | $2\bar X$: unbiased, $\theta^2/(3n)$. $X_{(n)}$: bias $-\theta/(n+1)$, MSE $\frac{2\theta^2}{(n+1)(n+2)}$. $\frac{n+1}{n}X_{(n)}$: MVUE, variance $\frac{\theta^2}{n(n+2)}$; relative efficiency vs $2\bar X$ is $(n+2)/3$ |
| Bernoulli | $\hat p=\bar X$ MVUE; $\sum X_i$ sufficient; $(S+1)/(n+2)$ biased but lower MSE near $p=\tfrac12$ |
| Poisson | $\sum X_i$ sufficient; $((n-1)/n)^T$ is the MVUE of $e^{-\lambda}$ |

### Exam decision rules

1. Quote bias, variance and MSE; with bias present, MSE is the fair comparison.
2. Unbiased estimators are compared by variance only; the one with smaller variance is more efficient.
3. To show consistency: show $\mathrm{Bias}\to0$ and $\mathrm{Var}\to0$ (or use the WLLN).
4. To find a sufficient statistic: factorise the joint density and read off $T$.
5. To improve an unbiased estimator: condition on a sufficient statistic (Rao–Blackwell).
6. Unbiased $\ne$ best; biased $\ne$ bad; consistent and unbiased are independent properties.
