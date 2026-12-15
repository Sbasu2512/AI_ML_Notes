# Inequalities and Convergence

*EMC 5103 – Probability and Statistics*

> **Intuition:** A single random outcome is unpredictable, but averages of many outcomes become predictable. Two ideas make this precise. **Inequalities** (Markov, Chebyshev) give guaranteed, distribution-free limits on how likely a variable is to be far from its centre, using only its mean and variance. **Limit theorems** say what happens as we average more and more data: the average settles on the true mean (**law of large numbers**), and the leftover error looks like a bell curve whatever the original shape was (**central limit theorem**). This is why polling, Monte Carlo estimation, and training on sampled mini-batches work.

## 1. Probability Inequalities

### 1.1 Markov inequality

**Statement.** If $X\ge0$ (non-negative) and $E[X]$ exists, then for every $a>0$

$$\boxed{P(X\ge a)\le\frac{E[X]}{a}}$$

**Assumptions.** Only (i) $X\ge0$ and (ii) a finite mean. Nothing else about the distribution is needed.

**Proof (continuous case; discrete is identical with sums).** Split the mean at $a$ and drop the part below $a$ (it is non-negative):

$$E[X]=\int_0^\infty xf(x)dx\ \ge\ \int_a^\infty xf(x)dx\ \ge\ a\int_a^\infty f(x)dx=a\,P(X\ge a).$$

The second step uses $x\ge a$ on the region of integration. Divide by $a$.

**Intuition.** Suppose the average income is $\mu$. Then at most $1/10$ of people can earn $10\mu$ or more: if more than that did, their share alone would push the average above $\mu$ (no one can earn a negative amount to compensate). The inequality is the formal version of this "budget" argument.

**Remarks.** The bound is trivial for $a\le E[X]$ (right side $\ge1$). It is usually loose: for $X\sim\mathrm{Exp}(1)$, $P(X\ge3)=e^{-3}=0.0498$ but Markov gives $1/3$. It is tight only for extreme two-point distributions. A useful variant applies it to $g(X)\ge0$: $P(g(X)\ge a)\le E[g(X)]/a$.

### 1.2 Chebyshev inequality

**Statement.** If $X$ has finite mean $\mu$ and variance $\sigma^2$, then for every $k>0$

$$\boxed{P\big(|X-\mu|\ge k\big)\le\frac{\sigma^2}{k^2}},\qquad\text{equivalently}\quad P\big(|X-\mu|\ge c\sigma\big)\le\frac1{c^2}.$$

**Derivation from Markov.** The variable $Y=(X-\mu)^2$ is non-negative with $E[Y]=\sigma^2$. The events $\{|X-\mu|\ge k\}$ and $\{(X-\mu)^2\ge k^2\}$ are the same event. Apply Markov with $a=k^2$:

$$P(|X-\mu|\ge k)=P\big((X-\mu)^2\ge k^2\big)\le\frac{E[(X-\mu)^2]}{k^2}=\frac{\sigma^2}{k^2}.$$

**Interpretation.** At least $1-1/c^2$ of the probability lies within $c$ standard deviations of the mean, for *any* distribution: at least $75\%$ within $2\sigma$, $88.9\%$ within $3\sigma$. The normal distribution actually has $95.4\%$ and $99.7\%$, so Chebyshev is conservative; the price of generality.

**Assumption check.** Finite variance is required. The bound is two-sided; do not halve it unless the distribution is symmetric (one-sided versions exist, e.g. Cantelli).

| | Markov | Chebyshev |
|---|---|---|
| Needs | $X\ge0$, mean | mean and variance |
| Bounds | $P(X\ge a)$ | $P(\lvert X-\mu\rvert\ge k)$ |
| Bound | $E[X]/a$ | $\sigma^2/k^2$ |
| Quality | very loose | loose, but sharper (uses more information) |

## 2. Modes of Convergence (Structured Overview)

Let $X_1,X_2,\dots$ be a sequence of random variables and $X$ a random variable (possibly a constant), all on one probability space. "$X_n\to X$" can mean several different things, because random variables are functions of an outcome $\omega$.

| Mode | Notation | Definition | Plain meaning |
|---|---|---|---|
| **Almost surely** | $X_n\xrightarrow{a.s.}X$ | $P\big(\lim_{n\to\infty}X_n=X\big)=1$ | for almost every outcome, the actual sequence of numbers converges |
| **In probability** | $X_n\xrightarrow{P}X$ | $\forall\varepsilon>0:\ P(\lvert X_n-X\rvert>\varepsilon)\to0$ | the chance of being $\varepsilon$-away shrinks to 0 |
| **In mean ($L^r$)** | $X_n\xrightarrow{L^r}X$ | $E\lvert X_n-X\rvert^r\to0$ ($r=2$: mean square) | average distance goes to 0 |
| **In distribution** | $X_n\xrightarrow{d}X$ | $F_{X_n}(x)\to F_X(x)$ at every continuity point $x$ of $F_X$ | the shape of the distribution converges; no claim about closeness of the variables |

Reading guide: a.s. convergence is about each *path*; convergence in probability is about the *probability of a deviation at one time $n$*; $L^r$ is about the *size* of the deviation; convergence in distribution is only about the *CDFs*.

### Relationships

```mermaid
flowchart LR
    AS["Almost sure"] --> P["In probability"]
    LR["In mean L^r"] --> P
    P --> D["In distribution"]
    LR2["L^r (higher r)"] --> LS["L^s (lower s)"]
    D -.->|"only if limit is a constant"| P
```

- **Almost sure $\Rightarrow$ in probability $\Rightarrow$ in distribution.**
- **$L^r\Rightarrow$ in probability** (by Markov: $P(\lvert X_n-X\rvert>\varepsilon)\le E\lvert X_n-X\rvert^r/\varepsilon^r$), and $L^r\Rightarrow L^s$ for $r>s\ge1$. In particular, mean-square convergence implies convergence in mean.
- **In distribution $\Rightarrow$ in probability** only when the limit $X=c$ is a constant.
- No other implication holds in general. Almost sure and $L^r$ do not imply each other. In probability implies a.s. only along a subsequence.

### Non-relationships (counterexamples)

| Claim that fails | Counterexample |
|---|---|
| in distribution $\not\Rightarrow$ in probability | $X\sim N(0,1)$, $X_n=-X$. Each $X_n$ has the same law as $X$, so $X_n\xrightarrow{d}X$, but $\lvert X_n-X\rvert=2\lvert X\rvert\not\to0$ |
| in probability $\not\Rightarrow$ in mean | independent $X_n=n$ w.p. $1/n$, else $0$. $P(X_n>\varepsilon)=1/n\to0$ but $E[X_n]=1\not\to0$ |
| in probability $\not\Rightarrow$ a.s. | the same $X_n$: $\sum1/n=\infty$, so by the second Borel–Cantelli lemma $X_n=n$ infinitely often with probability 1 |
| a.s. $\not\Rightarrow$ in mean | independent $X_n=n^2$ w.p. $1/n^2$, else $0$. $\sum1/n^2<\infty$ so a.s. $X_n\to0$ (first Borel–Cantelli), yet $E[X_n]=1$ |

The mean-failure examples work by putting a tiny probability on a huge value: rare in probability terms but large enough to keep the mean from falling.

## 3. Weak Law of Large Numbers (WLLN)

Let $\bar X_n=\frac1n\sum_{i=1}^nX_i$ denote the sample mean.

**Statement (Chebyshev-type, finite variance).** If $X_1,\dots,X_n$ are independent (uncorrelated suffices) with common mean $\mu$ and common variance $\sigma^2<\infty$, then

$$\bar X_n\xrightarrow{P}\mu,\qquad\text{i.e.}\quad\forall\varepsilon>0:\ P\big(\lvert\bar X_n-\mu\rvert\ge\varepsilon\big)\to0.$$

**Proof.** $E[\bar X_n]=\mu$ and, by independence, $\mathrm{Var}(\bar X_n)=\frac1{n^2}\cdot n\sigma^2=\frac{\sigma^2}{n}$. Chebyshev gives

$$P(\lvert\bar X_n-\mu\rvert\ge\varepsilon)\le\frac{\sigma^2}{n\varepsilon^2}\xrightarrow[n\to\infty]{}0.$$

**Assumptions and remarks.**

- Khinchin's version needs only iid with finite mean $\mu$ (no variance), but the proof is harder.
- The **Strong LLN** upgrades the conclusion to $\bar X_n\xrightarrow{a.s.}\mu$ (iid, finite mean).
- The mean must exist: the Cauchy distribution has none, and $\bar X_n$ of Cauchy samples is again Cauchy for every $n$; it never settles.

**Implications.**

- *Frequency interpretation of probability:* the fraction of heads $\to p$. With $X_i=\mathbf 1_A$, relative frequency of an event $A\to P(A)$.
- *Monte Carlo:* $E[g(X)]\approx\frac1n\sum g(X_i)$ with variance $\sigma^2/n$ (error $O(1/\sqrt n)$).
- *Machine learning:* empirical risk $\frac1n\sum\ell_i$ converges to the expected risk, which is the basis for generalisation arguments; a mini-batch gradient is an unbiased average whose noise shrinks like $1/\sqrt{b}$.
- *Sample size from Chebyshev:* to get $P(\lvert\bar X_n-\mu\rvert\ge\varepsilon)\le\delta$ it suffices that $n\ge\dfrac{\sigma^2}{\varepsilon^2\delta}$ (conservative).

## 4. Central Limit Theorem (CLT)

The LLN says $\bar X_n$ collapses to $\mu$. The CLT looks at the *fluctuation*: magnify the error by $\sqrt n$ and a universal shape appears.

**Statement (Lindeberg–Lévy).** Let $X_1,X_2,\dots$ be iid with mean $\mu$ and finite variance $\sigma^2>0$. Then

$$\boxed{Z_n=\frac{\bar X_n-\mu}{\sigma/\sqrt n}=\frac{S_n-n\mu}{\sigma\sqrt n}\ \xrightarrow{d}\ N(0,1)}\qquad(S_n=X_1+\dots+X_n).$$

**Interpretation.** For large $n$, regardless of the shape of the parent distribution,

$$\bar X_n\ \overset{\text{approx}}{\sim}\ N\!\Big(\mu,\frac{\sigma^2}{n}\Big),\qquad S_n\ \overset{\text{approx}}{\sim}\ N\big(n\mu,\ n\sigma^2\big).$$

Standardisation is needed because $\bar X_n$ itself converges to the constant $\mu$; dividing by its standard deviation $\sigma/\sqrt n$ keeps a non-degenerate limit. Note this is **convergence in distribution** only.

**Why it holds (sketch, supplementary).** WLOG $\mu=0,\ \sigma=1$. The MGF of $Z_n$ is $\big[M_X(t/\sqrt n)\big]^n$. Expanding $M_X(s)=1+\frac{s^2}{2}+o(s^2)$ (mean 0, variance 1) gives $\big[1+\frac{t^2}{2n}+o(1/n)\big]^n\to e^{t^2/2}$, the MGF of $N(0,1)$. By the continuity theorem for MGFs, $Z_n\xrightarrow{d}N(0,1)$.

**Practical use.**

1. Check the assumptions: independent (or weakly dependent), identically distributed, finite variance.
2. Compute $\mu$, $\sigma$; state $\bar X_n\approx N(\mu,\sigma^2/n)$ or $S_n\approx N(n\mu,n\sigma^2)$.
3. Standardise and use the normal table: $P(\bar X_n\le a)\approx\Phi\big(\frac{a-\mu}{\sigma/\sqrt n}\big)$.
4. **Rule of thumb:** $n\ge30$ is adequate for moderately skewed parents; symmetric parents need fewer; heavy skew needs more.
5. **Continuity correction** for integer-valued $S_n$ (e.g. binomial): $P(S_n\le k)\approx\Phi\big(\frac{k+0.5-n\mu}{\sigma\sqrt n}\big)$.

**Special case (de Moivre–Laplace).** $S_n\sim\mathrm{Bin}(n,p)$ is a sum of $n$ iid Bernoulli($p$): $\mu=p,\ \sigma^2=p(1-p)$, so $S_n\approx N\big(np,\ np(1-p)\big)$, good when $np\ge10$ and $n(1-p)\ge10$.

**Limitations.** Fails for infinite variance (e.g. Cauchy; sums of heavy-tailed variables follow stable laws). Gives poor *tail* accuracy for small $n$ (relative error large far out), and the rate of convergence is $O(1/\sqrt n)$ (Berry–Esseen), governed by skewness.

### 4.1 Sampling distribution and why it matters

A **statistic** such as $\bar X_n$ is itself a random variable because it depends on a random sample. Its distribution over repeated samples is the **sampling distribution**. The sampling distribution of $\bar X_n$ has mean $\mu$ (unbiased), standard deviation (the **standard error**) $\sigma/\sqrt n$, and by the CLT is approximately normal.

```mermaid
flowchart LR
    P["Population<br/>mean mu, variance sigma^2"] --> S1["Sample 1: mean x1"]
    P --> S2["Sample 2: mean x2"]
    P --> S3["Sample 3: mean x3"]
    S1 --> D["Sampling distribution of the mean:<br/>approx N(mu, sigma^2 / n)"]
    S2 --> D
    S3 --> D
```

Why it matters:

- **Statistics:** it is the basis of confidence intervals ($\bar x\pm z\,\sigma/\sqrt n$) and hypothesis tests (Part B of the syllabus), with no need to know the population shape. Quadrupling the sample size halves the standard error.
- **Machine learning:** mini-batch SGD gradient noise is approximately Gaussian with variance $\propto1/b$ (batch size $b$), which underlies learning-rate/batch-size scaling arguments; test-set accuracy over $n$ examples has standard error $\sqrt{\hat p(1-\hat p)/n}$, used to judge whether two models truly differ; bootstrap and Monte Carlo errors follow the same $1/\sqrt n$ law.

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(0)
n, N = 30, 200_000
# N sample means, each from n iid Exp(1) (skewed, mu=sigma=1)
m = rng.exponential(1, (N, n)).mean(axis=1)
print(round(float(m.mean()), 3), round(float(m.std()), 3))
# prints 0.999 0.182 (theory: 1 and 1/sqrt(30) = 0.183)
print(round(float((m <= 1.2).mean()), 3))        # simulated
print(round(stats.norm.cdf(0.2 * n**0.5), 3))    # CLT   0.863
print(round(stats.gamma(n, scale=1/n).cdf(1.2), 3))  # exact 0.862
```

The CLT value $0.863$ is within $0.001$ of the exact Gamma answer: the sum of $30$ exponentials is exactly $\mathrm{Gamma}(30,1)$, and the normal approximation is already close despite the skewed parent.

## Worked Example

**Problem.** A fair coin is tossed $n=100$ times; $X$ is the number of heads. Bound or approximate (a) $P(X\ge70)$ by Markov, (b) $P(X\ge70)$ by Chebyshev, (c) $P(40<X<60)$ by Chebyshev, (d) $P(X\ge70)$ and $P(40<X<60)$ by the CLT, and (e) compare with the exact binomial values.

**Given.** $X\sim\mathrm{Bin}(100,\tfrac12)$: $E[X]=np=50$, $\mathrm{Var}(X)=np(1-p)=25$, $\sigma=5$.

**Approach.** Use the weakest tool first (needs the least information) and see how much each extra piece of information (variance, then the CLT) improves the answer.

**(a) Markov.** $X\ge0$, so
$$P(X\ge70)\le\frac{50}{70}=0.714.$$

**(b) Chebyshev.** $\{X\ge70\}\subseteq\{\lvert X-50\rvert\ge20\}$, so
$$P(X\ge70)\le P(\lvert X-50\rvert\ge20)\le\frac{25}{20^2}=0.0625.$$
Because the fair-coin distribution is symmetric about 50, the upper tail is half of the two-sided one: $P(X\ge70)\le0.03125$.

**(c) Chebyshev for a central interval.** $\{40<X<60\}=\{\lvert X-50\rvert<10\}$, so
$$P(40<X<60)\ge1-\frac{25}{10^2}=0.75.$$

**(d) CLT.** $X=\sum_{i=1}^{100}B_i$ with $B_i$ iid Bernoulli($\tfrac12$), so $X\approx N(50,25)$. Use the continuity correction (integer-valued $X$):

$$P(X\ge70)=P(X\ge69.5)\approx P\Big(Z\ge\frac{69.5-50}{5}\Big)=P(Z\ge3.9)=4.8\times10^{-5},$$

$$P(40<X<60)=P(41\le X\le59)\approx\Phi\Big(\frac{59.5-50}{5}\Big)-\Phi\Big(\frac{40.5-50}{5}\Big)=\Phi(1.9)-\Phi(-1.9)=0.9426.$$

**(e) Exact.** $P(X\ge70)=3.93\times10^{-5}$ and $P(40<X<60)=0.9431$.

| Quantity | Markov | Chebyshev | CLT | Exact |
|---|---|---|---|---|
| $P(X\ge70)$ | $\le0.714$ | $\le0.031$ | $4.8\times10^{-5}$ | $3.9\times10^{-5}$ |
| $P(40<X<60)$ | none | $\ge0.75$ | $0.9426$ | $0.9431$ |

**Interpretation.** Each extra piece of information tightens the answer by orders of magnitude, but the inequalities are guarantees valid for any distribution, whereas the CLT is an approximation that is excellent here ($np=50\gg10$). Chebyshev's $0.031$ is about $800$ times larger than the truth: use inequalities when you need a certain guarantee or know only the mean and variance, the CLT when you can accept an approximation. With the continuity correction omitted, the tail estimate becomes $3.2\times10^{-5}$ (using $z=4$), which shows the correction matters in the far tail.

## Common Mistakes

> **Watch Out:** Applying Markov to a variable that can be negative, or treating the Markov or Chebyshev value as the probability. They are only upper bounds, often very loose, and are useless when the bound exceeds $1$ (e.g. $a\le E[X]$ in Markov). Chebyshev gives a bound on *two-sided* deviations; the one-sided tail is not automatically half of it unless symmetry is known.

> **Watch Out:** Mixing up the two limit theorems. The LLN says $\bar X_n\to\mu$ (a number; the error shrinks to 0); the CLT says the *standardised* error $\sqrt n(\bar X_n-\mu)/\sigma$ is approximately $N(0,1)$ (a distribution). The CLT does **not** say the data become normal, only that sums or averages do. It needs finite variance, and "large $n$" is judged relative to skewness: $n=30$ is a guideline, not a theorem.

> **Watch Out:** Over-reading convergence in distribution. $X_n\xrightarrow{d}X$ does not mean $X_n$ is close to $X$ (e.g. $X_n=-X$ for symmetric $X$). Also, "converges in probability" does not give convergence of the mean ($E[X_n]\not\to E[X]$ in general). Only the chain a.s. $\Rightarrow$ P $\Rightarrow$ d (and $L^r\Rightarrow$ P) is valid. Another frequent slip is using $\sigma^2$ instead of $\sigma^2/n$ in the CLT for an average, i.e. forgetting the standard error.

## Solved Practice Questions

### Q1 (Markov and Chebyshev, interpretation and numbers)

(a) A server's average response time is $2$ s. Bound the probability that a request takes at least $10$ s. (b) A machine fills bags with mean weight $50$ g and variance $25$ g$^2$. Give a lower bound on the probability that a bag weighs between $40$ and $60$ g, and find the smallest $k$ such that at least $96\%$ of bags are guaranteed to lie within $k$ g of the mean.

**Solution.**

(a) Response time $T\ge0$, so by Markov $P(T\ge10)\le2/10=0.2$. At most $20\%$ of requests take $10$ s or more, whatever the distribution.

(b) $P(\lvert X-50\rvert<10)\ge1-\frac{25}{100}=0.75$ (strict inequality, so use the complement of $\ge10$). For $96\%$: need $1-\frac{25}{k^2}\ge0.96\Rightarrow\frac{25}{k^2}\le0.04\Rightarrow k^2\ge625\Rightarrow k=25$ g (that is, $5\sigma$). If the weights were known to be normal, $2.05\sigma\approx10.3$ g would already give $96\%$; the gap shows the price of distribution-free guarantees.

### Q2 (CLT for an average and sample size)

(a) Packets have mean weight $10$ kg and standard deviation $3$ kg. For a random sample of $n=36$ packets, estimate $P(\bar X>10.5)$. (b) A poll estimates a proportion $p$ with $\hat p=\bar X_n$ ($X_i$ Bernoulli). How large must $n$ be so that $P(\lvert\hat p-p\rvert<0.05)\ge0.95$ for every $p$, using (i) Chebyshev and (ii) the CLT?

**Solution.**

(a) $\bar X\approx N(10,\ 3^2/36=0.25)$, standard error $0.5$:
$$P(\bar X>10.5)=P\Big(Z>\frac{0.5}{0.5}\Big)=P(Z>1)=1-0.8413=0.1587.$$

(b) The worst case variance is $p(1-p)\le\tfrac14$.

(i) Chebyshev: $P(\lvert\hat p-p\rvert\ge\varepsilon)\le\dfrac{p(1-p)}{n\varepsilon^2}\le\dfrac{1}{4n\varepsilon^2}\le0.05$ gives
$$n\ge\frac{0.25}{(0.05)^2(0.05)}=2000.$$

(ii) CLT: need $1.96\,\sqrt{p(1-p)/n}\le0.05$, with worst case $\sqrt{p(1-p)}=0.5$:
$$n\ge\Big(\frac{1.96\times0.5}{0.05}\Big)^2=384.16\Rightarrow n=385.$$

The CLT gives a sample size about five times smaller. Chebyshev's $2000$ is guaranteed for any $n$ but conservative; the CLT figure is approximate but accurate for this $n$ (this is the standard "about $400$ respondents for $\pm5\%$" rule used by pollsters).

### Q3 (modes of convergence, conceptual)

Let $X_n$ be independent with $P(X_n=n)=\frac1n$ and $P(X_n=0)=1-\frac1n$. Decide whether $X_n\to0$ (i) in probability, (ii) in mean, (iii) almost surely, (iv) in distribution.

**Solution.**

(i) For $0<\varepsilon<n$: $P(\lvert X_n\rvert>\varepsilon)=\frac1n\to0$. **Yes.**

(ii) $E\lvert X_n\rvert=n\cdot\frac1n=1\not\to0$. **No.**

(iii) $\sum_nP(X_n=n)=\sum\frac1n=\infty$ and the $X_n$ are independent, so by the second Borel–Cantelli lemma $X_n=n$ happens infinitely often with probability 1; the sequence of numbers does not converge to $0$ on almost any path. **No.**

(iv) Convergence in probability implies convergence in distribution (to the point mass at 0). **Yes.**

This shows in probability $\not\Rightarrow$ in mean and in probability $\not\Rightarrow$ a.s. A numerical check with $n=1000$: $P(X_n\ne0)=0.001$ but the simulated mean is $1.06\approx1$.

## Unsolved Practice Set

1. Prove Markov's inequality for a discrete non-negative random variable, then derive Chebyshev's inequality from it. For $X\sim\mathrm{Exp}(1)$ compare the Markov bound and the Chebyshev bound with the exact value of $P(X\ge4)$, and comment on which is tighter and why.

2. Let $X_1,\dots,X_n$ be iid with mean $\mu$ and variance $\sigma^2$ and let $\bar X_n$ be the sample mean. (a) State and prove the WLLN under the finite-variance assumption, and give the smallest $n$ guaranteed by Chebyshev so that $P(\lvert\bar X_n-\mu\rvert\ge0.1\sigma)\le0.05$. (b) Give an example of a sequence converging in distribution but not in probability, and an example converging in probability but not in mean.

3. A fair die is rolled $n=100$ times. Use the CLT (with continuity correction) to approximate the probability that the total of the rolls lies between $330$ and $370$ inclusive, and compare with the Chebyshev lower bound for the same event. Then state, with reasons, how the approximation changes if the die is replaced by a heavily biased one.

## One-Page Revision Sheet

### Inequalities

| Result | Statement | Needs |
|---|---|---|
| Markov | $P(X\ge a)\le E[X]/a$ | $X\ge0$, mean |
| Chebyshev | $P(\lvert X-\mu\rvert\ge k)\le\sigma^2/k^2$ | mean, variance |
| Chebyshev (in $\sigma$) | $P(\lvert X-\mu\rvert\ge c\sigma)\le1/c^2$ | same |
| Derivation | Markov on $(X-\mu)^2$ with $a=k^2$ | |
| Within $2\sigma$ / $3\sigma$ | $\ge75\%$ / $\ge88.9\%$ | any distribution |

### Modes of convergence

| Mode | Definition |
|---|---|
| a.s. | $P(\lim X_n=X)=1$ |
| in probability | $P(\lvert X_n-X\rvert>\varepsilon)\to0$ |
| in mean $L^r$ | $E\lvert X_n-X\rvert^r\to0$ |
| in distribution | $F_{X_n}(x)\to F_X(x)$ at continuity points |

**Valid implications:** a.s. $\Rightarrow$ P $\Rightarrow$ d; $L^r\Rightarrow$ P; $L^r\Rightarrow L^s$ ($r>s$); d $\Rightarrow$ P only if limit is constant.
**Counterexamples:** $X_n=-X$ (d, not P); $X_n=n$ w.p. $1/n$ (P, not mean, not a.s.); $X_n=n^2$ w.p. $1/n^2$ (a.s., not mean).

### Limit theorems

| | WLLN | CLT |
|---|---|---|
| Statement | $\bar X_n\xrightarrow{P}\mu$ | $\dfrac{\bar X_n-\mu}{\sigma/\sqrt n}\xrightarrow{d}N(0,1)$ |
| Assumptions | iid (or uncorrelated), finite mean (variance for the Chebyshev proof) | iid, finite variance $\sigma^2>0$ |
| Proof idea | $\mathrm{Var}(\bar X_n)=\sigma^2/n$ plus Chebyshev | MGF expansion $\to e^{t^2/2}$ |
| Practical form | sample size $n\ge\sigma^2/(\varepsilon^2\delta)$ | $\bar X\approx N(\mu,\sigma^2/n)$, $S_n\approx N(n\mu,n\sigma^2)$ |

### Exam decision rules

1. Only mean known, variable non-negative: Markov. Mean and variance known, guaranteed bound: Chebyshev.
2. Approximation of a sum or average with large $n$: CLT. Standardise with the **standard error** $\sigma/\sqrt n$.
3. Integer-valued sums (binomial, Poisson, dice): continuity correction $\pm0.5$.
4. Binomial normal approximation: $np\ge10$ and $n(1-p)\ge10$; mean $np$, variance $np(1-p)$.
5. Poll size for margin $\varepsilon$ at $95\%$: $n\ge(1.96\sigma/\varepsilon)^2$, with $\sigma=0.5$ worst case, giving $385$ for $\varepsilon=0.05$.
6. Standard error shrinks like $1/\sqrt n$: to halve it, quadruple $n$.

### Key facts

- Markov and Chebyshev bounds are loose guarantees, never approximations.
- LLN is about the value; CLT is about the shape of the fluctuation.
- The CLT is a statement of convergence **in distribution** and needs finite variance (fails for Cauchy).
- Sampling distribution of $\bar X$: mean $\mu$, standard error $\sigma/\sqrt n$, approximately normal for large $n$.
