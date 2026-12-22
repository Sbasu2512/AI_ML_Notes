# Inequalities and Convergence

*EMC 5103 – Probability and Statistics*

> **Intuition:** A single random outcome is unpredictable, but averages of many outcomes become predictable. Two ideas make this precise. **Inequalities** (Markov, Chebyshev) give guaranteed, distribution-free limits on how likely a variable is to be far from its centre, using only its mean and variance. **Limit theorems** say what happens as we average more and more data: the average settles on the true mean (**law of large numbers**), and the leftover error looks like a bell curve whatever the original shape was (**central limit theorem**). This is why polling, Monte Carlo estimation, and training on sampled mini-batches work.

## 1. Introduction and Overview

**What the topic is about.** Part A of the syllabus covers probability inequalities (Markov, Chebyshev), the modes of convergence of random variables, the weak law of large numbers, the central limit theorem, and the sampling distribution of the mean. Together they connect the *model* world (distributions with parameters) to the *data* world (finite samples and averages).

**Why it is important.** Every statistical procedure that follows (estimation, confidence intervals, hypothesis tests) uses an average of data, and needs to know (i) that the average is close to the truth and (ii) how close, with what probability. The LLN answers (i); the CLT and the standard error answer (ii). In machine learning the same pair justifies empirical risk minimisation, Monte Carlo methods, bootstrap and the behaviour of mini-batch gradients.

**The problem it addresses.** Exact distributions of sums and averages are usually hard to compute (a convolution of $n$ densities). We need tools that (a) bound tail probabilities from very little information, (b) describe the long-run behaviour of averages, and (c) approximate the distribution of an average without knowing the population shape.

**Relevance within the subject.** It builds on Topic 3 (mean, variance), Topic 4 (MGF, sums) and Topic 5 (variance of sums, independence). It is the bridge to Topics 7 to 9 (estimators and their consistency) and Topics 10 and 11 (confidence intervals and tests rely on the CLT).

**Prerequisites.** Expectation and variance; the MGF; independence; the normal distribution and its table; the binomial distribution.

**Major components.**

```mermaid
flowchart TD
    T["Inequalities and convergence"]
    T --> I["Tail inequalities"]
    I --> MK["Markov<br/>needs X >= 0 and mean"]
    I --> CH["Chebyshev<br/>needs mean and variance"]
    T --> MC["Modes of convergence"]
    MC --> AS["almost sure"]
    MC --> PR["in probability"]
    MC --> LR["in mean L^r"]
    MC --> DI["in distribution"]
    T --> LT["Limit theorems"]
    LT --> LLN["LLN<br/>average to mean"]
    LT --> CLT["CLT<br/>shape of the error"]
    T --> SD["Sampling distribution<br/>standard error"]
    CH --> LLN
    CLT --> SD
```

*Topic hierarchy. Markov leads to Chebyshev, Chebyshev gives the weak LLN, the modes of convergence say precisely what "the average settles" means, and the CLT supplies the sampling distribution used in later topics.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Markov's inequality

**Definition.** If $X\ge0$ and $E[X]$ exists, then for every $a>0$

$$\boxed{P(X\ge a)\le\frac{E[X]}{a}}$$

**Intuition.** If the average income is $\mu$, at most $1/10$ of people can earn $10\mu$ or more. If more did, their share alone would push the average above $\mu$, and nobody can earn a negative amount to compensate.

**Purpose and significance.** It converts a single number (the mean) into a guaranteed tail bound, and it is the engine from which Chebyshev's inequality, the Chernoff bound and many learning-theory bounds are derived.

**Detailed explanation.** The bound needs only (i) $X\ge0$ and (ii) a finite mean. It is trivial when $a\le E[X]$ (the right side is at least $1$). It is tight only for extreme two-point distributions, so for ordinary distributions it is very loose. A useful variant applies it to any non-negative function: $P(g(X)\ge a)\le E[g(X)]/a$ for $g\ge0$.

**Types and variations.** (1) Plain Markov for $X\ge0$. (2) Markov on $g(X)$: with $g(X)=(X-\mu)^2$ this is Chebyshev; with $g(X)=e^{tX}$ it is the Chernoff bound $P(X\ge a)\le e^{-ta}M_X(t)$. (3) For a variable with a finite $r$-th absolute moment, $P(\lvert X\rvert\ge a)\le E\lvert X\rvert^r/a^r$.

**Formulation.** *Legend:* $X$: non-negative random variable; $E[X]$: its mean; $a$: threshold; $P(X\ge a)$: tail probability. *Meaning:* the tail beyond $a$ cannot exceed the mean measured in units of $a$. *Reasoning:* the proof in Section 4.1. *Assumptions:* $X\ge0$, finite mean. *Use:* when only the mean is known. *Example:* a request takes $2$ s on average, so $P(T\ge10)\le0.2$.

**Short example.** For $X\sim\mathrm{Exp}(1)$: $P(X\ge3)=e^{-3}=0.0498$, but Markov gives $1/3$. The bound is valid and loose.

**Visual representation.**

```mermaid
flowchart LR
    A["Mean E[X]"] --> B["Region x >= a contributes at least<br/>a times P(X >= a) to the mean"]
    B --> C["So a P(X >= a) <= E[X]"]
    C --> D["P(X >= a) <= E[X] / a"]
```

*The budget argument as a chain: the tail region alone contributes at least $a\,P(X\ge a)$ to the mean, which cannot exceed the total mean.*

**Practical relevance.** Quick sanity limits for latency tails, resource budgets and the first step in proofs of concentration inequalities in learning theory.

### 2.2 Chebyshev's inequality

**Definition.** If $X$ has finite mean $\mu$ and variance $\sigma^2$, then for every $k>0$

$$\boxed{P\big(\lvert X-\mu\rvert\ge k\big)\le\frac{\sigma^2}{k^2}},\qquad\text{equivalently}\quad P\big(\lvert X-\mu\rvert\ge c\sigma\big)\le\frac1{c^2}.$$

**Intuition.** Variance measures typical squared spread. If a large share of the probability sat far from the mean, the variance would be large. So a small variance forces most of the probability to lie near the mean.

**Purpose and significance.** It is the first inequality that uses *spread*, giving a distribution-free guarantee for two-sided deviations. It proves the weak LLN in two lines.

**Detailed explanation.** At least $1-1/c^2$ of the probability lies within $c$ standard deviations of the mean: at least $75\%$ within $2\sigma$ and $88.9\%$ within $3\sigma$, for *any* distribution. For the normal distribution the true values are $95.4\%$ and $99.7\%$, so Chebyshev is conservative (the price of generality). The bound is two-sided. One-sided versions exist (Cantelli: $P(X-\mu\ge k)\le\sigma^2/(\sigma^2+k^2)$).

**Types and variations.** Markov on $(X-\mu)^2$ (standard); higher-moment versions $P(\lvert X-\mu\rvert\ge k)\le E\lvert X-\mu\rvert^r/k^r$; Cantelli (one-sided); the vector and multivariate versions.

**Formulation.** *Legend:* $\mu$: mean; $\sigma^2$: variance; $k$: deviation in the units of $X$; $c=k/\sigma$: deviation in standard deviations. *Meaning:* the probability of being at least $k$ from the mean is at most $\sigma^2/k^2$. *Reasoning:* Markov applied to $(X-\mu)^2$ (Section 4.2). *Assumptions:* finite variance. *Use:* when only mean and variance are known and a guarantee is wanted. *Example:* bags with $\mu=50$ g and $\sigma^2=25$: $P(\lvert X-50\rvert\ge10)\le0.25$.

**Short example.** A score has mean $70$ and standard deviation $10$. At most $1/9\approx11\%$ of scores can be at least $30$ points from the mean, whatever the distribution.

| | Markov | Chebyshev |
|---|---|---|
| Needs | $X\ge0$, mean | mean and variance |
| Bounds | $P(X\ge a)$ | $P(\lvert X-\mu\rvert\ge k)$ |
| Bound | $E[X]/a$ | $\sigma^2/k^2$ |
| Quality | very loose | loose, but sharper (uses more information) |

**Visual representation.**

```mermaid
flowchart LR
    X["X with mean mu, variance sigma^2"] --> Y["Y = (X - mu)^2 >= 0, E[Y] = sigma^2"]
    Y --> M["Markov with a = k^2"]
    M --> R["P(Y >= k^2) <= sigma^2 / k^2"]
    R --> E["same event as |X - mu| >= k"]
```

*Chebyshev is Markov applied to the squared deviation. The two events $\{\lvert X-\mu\rvert\ge k\}$ and $\{(X-\mu)^2\ge k^2\}$ are identical.*

**Practical relevance.** Distribution-free confidence statements, outlier thresholds ("$k$-sigma rules" without a normality assumption), and sample-size bounds for the weak LLN.

### 2.3 Modes of convergence

**Definition.** Let $X_1,X_2,\dots$ be random variables and $X$ a random variable (possibly a constant), all on one probability space. "$X_n\to X$" can mean four different things:

| Mode | Notation | Definition | Plain meaning |
|---|---|---|---|
| **Almost surely** | $X_n\xrightarrow{a.s.}X$ | $P\big(\lim_{n\to\infty}X_n=X\big)=1$ | for almost every outcome, the actual sequence of numbers converges |
| **In probability** | $X_n\xrightarrow{P}X$ | $\forall\varepsilon>0:\ P(\lvert X_n-X\rvert>\varepsilon)\to0$ | the chance of being $\varepsilon$-away shrinks to 0 |
| **In mean ($L^r$)** | $X_n\xrightarrow{L^r}X$ | $E\lvert X_n-X\rvert^r\to0$ ($r=2$: mean square) | average distance goes to 0 |
| **In distribution** | $X_n\xrightarrow{d}X$ | $F_{X_n}(x)\to F_X(x)$ at every continuity point of $F_X$ | the shape of the distribution converges |

**Intuition.** Random variables are functions of an outcome $\omega$, so "closeness" has several meanings. Almost sure convergence is about each *path*; convergence in probability is about the *probability of a deviation at one time $n$*; $L^r$ is about the *size* of the deviation; convergence in distribution is only about the *CDFs*, not about closeness of the variables.

**Purpose and significance.** Without these definitions the sentence "the sample mean converges to the true mean" is ambiguous. The weak LLN is a statement in probability, the strong LLN is a statement almost surely, and the CLT is a statement in distribution.

**Detailed explanation.** The relationships between the modes are summarised below.

```mermaid
flowchart LR
    AS["Almost sure"] --> P["In probability"]
    LR["In mean L^r"] --> P
    P --> D["In distribution"]
    LR2["L^r (higher r)"] --> LS["L^s (lower s)"]
    D -.->|"only if limit is a constant"| P
```

*Arrows are valid implications. The dotted arrow holds only when the limit is a constant.*

- **Almost sure $\Rightarrow$ in probability $\Rightarrow$ in distribution.**
- **$L^r\Rightarrow$ in probability** (by Markov: $P(\lvert X_n-X\rvert>\varepsilon)\le E\lvert X_n-X\rvert^r/\varepsilon^r$), and $L^r\Rightarrow L^s$ for $r>s\ge1$.
- **In distribution $\Rightarrow$ in probability** only when the limit $X=c$ is a constant.
- No other implication holds in general. Almost sure and $L^r$ do not imply each other. In probability implies a.s. only along a subsequence.

**Types (counterexamples that separate the modes).**

| Claim that fails | Counterexample |
|---|---|
| in distribution $\not\Rightarrow$ in probability | $X\sim N(0,1)$, $X_n=-X$. Each $X_n$ has the same law as $X$, so $X_n\xrightarrow{d}X$, but $\lvert X_n-X\rvert=2\lvert X\rvert\not\to0$ |
| in probability $\not\Rightarrow$ in mean | independent $X_n=n$ w.p. $1/n$, else $0$. $P(X_n>\varepsilon)=1/n\to0$ but $E[X_n]=1\not\to0$ |
| in probability $\not\Rightarrow$ a.s. | the same $X_n$: $\sum1/n=\infty$, so by the second Borel-Cantelli lemma $X_n=n$ infinitely often with probability 1 |
| a.s. $\not\Rightarrow$ in mean | independent $X_n=n^2$ w.p. $1/n^2$, else $0$. $\sum1/n^2<\infty$ so a.s. $X_n\to0$ (first Borel-Cantelli), yet $E[X_n]=1$ |

The mean-failure examples put a tiny probability on a huge value: rare in probability terms but large enough to keep the mean from falling.

**Formulation (legend and use).** *Legend:* $\varepsilon$: tolerance; $F_{X_n}$: CDF of $X_n$. *Meaning:* the four definitions above. *Reasoning:* the proofs of the implications are in Section 4.5. *Use:* state the mode whenever you claim convergence of a random sequence. *Example:* the sample mean converges to $\mu$ in probability (weak LLN) and almost surely (strong LLN).

**Short example.** Let $U\sim U(0,1)$ and $X_n=U/n$. Then $X_n\to0$ for every outcome, so a.s.; and $E\lvert X_n\rvert=1/(2n)\to0$, so in mean as well, and hence in probability and in distribution.

**Practical relevance.** Consistency of an estimator is convergence in probability; the strong LLN justifies "the running average of one long simulation converges"; convergence in distribution is what the CLT and the asymptotic tests use.

### 2.4 The laws of large numbers

**Definition.** Let $\bar X_n=\frac1n\sum_{i=1}^nX_i$ be the sample mean. The **weak law of large numbers** (WLLN) says $\bar X_n\xrightarrow{P}\mu$; the **strong law** (SLLN) says $\bar X_n\xrightarrow{a.s.}\mu$.

**Intuition.** Averaging cancels the random fluctuations of individual observations, so the average stabilises at the true mean. The variance of the average, $\sigma^2/n$, shrinks to zero.

**Purpose and significance.** It justifies the frequency interpretation of probability, Monte Carlo estimation and empirical risk minimisation.

**Detailed explanation.** *WLLN (Chebyshev-type).* If $X_1,\dots,X_n$ are independent (uncorrelated suffices) with common mean $\mu$ and variance $\sigma^2<\infty$, then for every $\varepsilon>0$

$$P\big(\lvert\bar X_n-\mu\rvert\ge\varepsilon\big)\le\frac{\sigma^2}{n\varepsilon^2}\to0 .$$

Khinchin's version needs only iid with finite mean (no variance). The SLLN upgrades the conclusion to almost sure convergence (iid, finite mean, Kolmogorov). The mean must exist: the Cauchy distribution has none, and $\bar X_n$ of Cauchy samples is again standard Cauchy for every $n$, so it never settles (Section 5.2).

**Types.** Weak vs strong; Chebyshev (finite variance), Khinchin (finite mean), Kolmogorov (SLLN for iid).

**Formulation.** *Legend:* $\bar X_n$: sample mean of $n$ observations; $\mu,\sigma^2$: population mean and variance; $\varepsilon$: tolerance. *Meaning:* the probability that the average misses the mean by $\varepsilon$ or more vanishes. *Reasoning:* $\operatorname{Var}(\bar X_n)=\sigma^2/n$ plus Chebyshev (Section 4.3). *Assumptions:* independence (or uncorrelated), finite variance for this proof. *Use:* sample-size planning. *Example:* to get $P(\lvert\bar X_n-\mu\rvert\ge\varepsilon)\le\delta$ it suffices that $n\ge\sigma^2/(\varepsilon^2\delta)$.

**Short example.** Relative frequency of heads in $n$ tosses of a fair coin: $X_i=\mathbf 1\{\text{head}\}$, $\mu=\tfrac12$, $\sigma^2=\tfrac14$. For $\varepsilon=0.05$, $\delta=0.05$: $n\ge 0.25/(0.0025\times0.05)=2000$ tosses suffice by Chebyshev.

**Visual representation.**

```mermaid
flowchart LR
    S["X1 ... Xn iid, mean mu, var sigma^2"] --> A["Average: E = mu, Var = sigma^2 / n"]
    A --> C["Chebyshev: P(|avg - mu| >= eps) <= sigma^2 / (n eps^2)"]
    C --> L["goes to 0 as n grows"]
```

*The proof of the WLLN as a pipeline: compute the mean and variance of the average, then apply Chebyshev.*

**Practical relevance.** Monte Carlo ($E[g(X)]\approx\frac1n\sum g(X_i)$ with error of order $1/\sqrt n$), insurance and casino long-run arguments, empirical risk converging to expected risk (the basis of generalisation arguments), and mini-batch gradient estimates.

### 2.5 The central limit theorem

**Definition (Lindeberg-Levy).** Let $X_1,X_2,\dots$ be iid with mean $\mu$ and finite variance $\sigma^2>0$, and $S_n=X_1+\dots+X_n$. Then

$$\boxed{Z_n=\frac{\bar X_n-\mu}{\sigma/\sqrt n}=\frac{S_n-n\mu}{\sigma\sqrt n}\ \xrightarrow{d}\ N(0,1)}$$

**Intuition.** The LLN says $\bar X_n$ collapses onto $\mu$. The CLT looks at the *fluctuation*: magnify the error by $\sqrt n$ and a universal bell shape appears, whatever the shape of the individual $X_i$. Many small independent contributions add up to a normal.

**Purpose and significance.** It lets us compute probabilities for sums and averages without knowing the parent distribution, and is the basis of confidence intervals and tests.

**Detailed explanation.** For large $n$,

$$\bar X_n\ \overset{\text{approx}}{\sim}\ N\!\Big(\mu,\frac{\sigma^2}{n}\Big),\qquad S_n\ \overset{\text{approx}}{\sim}\ N\big(n\mu,\ n\sigma^2\big).$$

Standardisation is needed because $\bar X_n$ itself converges to the constant $\mu$; dividing by its standard deviation $\sigma/\sqrt n$ keeps a non-degenerate limit. This is **convergence in distribution** only. The rule of thumb $n\ge30$ is adequate for moderately skewed parents, symmetric parents need fewer, and heavy skew needs more. The rate of convergence is $O(1/\sqrt n)$ (Berry-Esseen), governed by the skewness of the parent.

**Types and variations.** Lindeberg-Levy (iid, finite variance); Lyapunov and Lindeberg (independent, not identically distributed); the de Moivre-Laplace theorem (the binomial case); multivariate CLT; CLT for weakly dependent sequences.

*De Moivre-Laplace.* $S_n\sim\mathrm{Bin}(n,p)$ is a sum of $n$ iid Bernoulli($p$): $\mu=p$, $\sigma^2=p(1-p)$, so $S_n\approx N\big(np,\ np(1-p)\big)$, good when $np\ge10$ and $n(1-p)\ge10$. For integer-valued $S_n$ use the **continuity correction**: $P(S_n\le k)\approx\Phi\big(\frac{k+0.5-n\mu}{\sigma\sqrt n}\big)$.

**Formulation.** *Legend:* $\mu,\sigma$: parent mean and standard deviation; $n$: sample size; $Z_n$: standardised sum; $\Phi$: standard normal CDF. *Meaning:* the standardised average is approximately standard normal. *Reasoning:* MGF expansion (Section 4.4). *Assumptions:* independence, identical distribution, finite variance. *Use:* approximate $P(\bar X_n\le a)\approx\Phi\big(\frac{a-\mu}{\sigma/\sqrt n}\big)$. *Example:* packets with $\mu=10$, $\sigma=3$, $n=36$: $P(\bar X>10.5)\approx P(Z>1)=0.1587$.

**Short example.** Sum of $48$ fair dice: $\mu=48\times3.5=168$, $\sigma^2=48\times35/12=140$. So $S\approx N(168,140)$, and $P(S\le150)\approx\Phi\big((150.5-168)/11.83\big)=\Phi(-1.48)=0.0694$.

**Limitations.** Fails for infinite variance (Cauchy; sums of heavy-tailed variables follow stable laws). Tail accuracy for small $n$ is poor (large relative error far out).

**Visual representation.**

```mermaid
flowchart LR
    P["Any parent shape<br/>mean mu, var sigma^2"] --> S["Sum or average of n iid draws"]
    S --> ST["Standardise<br/>subtract mean, divide by sd"]
    ST --> N["Approximately N(0,1)<br/>error O(1/sqrt n)"]
```

*The CLT workflow: the parent shape disappears after summing and standardising. Only $\mu$ and $\sigma^2$ matter.*

**Practical relevance.** Polling margins of error, quality-control charts, confidence intervals, A/B tests, and Gaussian approximation of mini-batch gradient noise.

### 2.6 Sampling distribution and the standard error

**Definition.** A **statistic** (such as $\bar X_n$) is a function of a random sample, and so is itself a random variable. Its distribution over repeated samples is its **sampling distribution**. The standard deviation of a statistic is its **standard error** (SE). For the mean, $\mathrm{SE}(\bar X_n)=\sigma/\sqrt n$.

**Intuition.** Draw a sample, compute its mean; draw another sample, compute its mean again. The means vary from sample to sample. The sampling distribution describes how much, and the SE is the typical size of the miss.

**Purpose and significance.** It is the basis of all frequentist inference: confidence intervals and tests quantify how far a statistic typically lands from the parameter.

**Detailed explanation.** $E[\bar X_n]=\mu$ (unbiased), $\operatorname{Var}(\bar X_n)=\sigma^2/n$, and by the CLT $\bar X_n$ is approximately normal. Quadrupling the sample size halves the SE. If $\sigma$ is unknown it is estimated by the sample standard deviation $s$ (the topic of Topics 7 to 11). For a proportion, $\mathrm{SE}(\hat p)=\sqrt{p(1-p)/n}\le\frac{1}{2\sqrt n}$.

**Types.** Sampling distribution of the mean, of a proportion, of the variance, and (Topic 10) of the $t$, $\chi^2$ and $F$ statistics.

**Formulation.** *Legend:* $\sigma$: population standard deviation; $n$: sample size; $\hat p$: sample proportion. *Meaning:* the typical error of the sample mean. *Reasoning:* $\operatorname{Var}(\bar X_n)=\sigma^2/n$ for independent observations. *Assumptions:* independent observations (with correlation $\rho$ the variance levels off, Topic 5). *Use:* interval half-width $z\,\sigma/\sqrt n$. *Example:* $\sigma=3$, $n=36$: $\mathrm{SE}=0.5$.

**Short example.** A model gets $\hat p=0.90$ on a test set of $n=400$: $\mathrm{SE}=\sqrt{0.9\times0.1/400}=0.015$, so the accuracy is known only to about $\pm3$ percentage points at $95\%$.

**Visual representation.**

```mermaid
flowchart LR
    P["Population<br/>mean mu, variance sigma^2"] --> S1["Sample 1: mean x1"]
    P --> S2["Sample 2: mean x2"]
    P --> S3["Sample 3: mean x3"]
    S1 --> D["Sampling distribution of the mean:<br/>approx N(mu, sigma^2 / n)"]
    S2 --> D
    S3 --> D
```

*Repeated sampling produces different sample means. Their spread is the standard error, and their shape is approximately normal by the CLT.*

**Practical relevance.** Statistics: confidence intervals ($\bar x\pm z\,\sigma/\sqrt n$) and tests. Machine learning: mini-batch SGD gradient noise is approximately Gaussian with variance proportional to $1/b$ (batch size $b$); test-set accuracy over $n$ examples has standard error $\sqrt{\hat p(1-\hat p)/n}$, used to judge whether two models truly differ; bootstrap and Monte Carlo errors follow the same $1/\sqrt n$ law.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 From the mean to the tail: how the inequalities chain

Each inequality uses more information and gives a sharper guarantee. With only the mean and non-negativity we get Markov. With the variance we square the deviation first and get Chebyshev. With the MGF we exponentiate and get the Chernoff bound $P(X\ge a)\le\min_{t>0}e^{-ta}M_X(t)$, which decays exponentially. With the full distribution we get the exact tail.

| Information | Tool | Tail decay as $a\to\infty$ |
|---|---|---|
| mean, $X\ge0$ | Markov | $1/a$ |
| mean, variance | Chebyshev | $1/a^2$ |
| MGF exists | Chernoff | exponential |
| full law | exact | whatever it is |

**Boundary conditions and special cases.** Markov is useless for $a\le E[X]$. Chebyshev is useless for $k\le\sigma$ (the bound is at least $1$). Both inequalities are attained by some distribution: Markov by a two-point law with mass at $0$ and $a$, Chebyshev by a three-point law at $\mu$ and $\mu\pm k$ with $P(\lvert X-\mu\rvert=k)=\sigma^2/k^2$. So neither can be improved without more information.

**Assumptions and what happens when they change.** Remove $X\ge0$ and Markov fails (a variable with negative values can have a small mean and large tail). Remove the finite variance and Chebyshev has no content. Weaker versions (higher moments, truncation) replace the variance.

### 3.2 Why averaging works: the two scales

For $n$ iid observations, $\bar X_n-\mu$ has standard deviation $\sigma/\sqrt n$. Two views follow.

- **At scale 1 (no magnification):** $\bar X_n-\mu\to0$, because its spread $\sigma/\sqrt n\to0$. This is the LLN.
- **At scale $\sqrt n$ (magnified):** $\sqrt n(\bar X_n-\mu)$ has constant variance $\sigma^2$, and its shape converges to the normal. This is the CLT.

The CLT therefore refines the LLN: it tells how fast and in what shape the error vanishes. The LLN gives the *first-order* behaviour (the limit), the CLT the *second-order* behaviour (the fluctuations).

### 3.3 Putting it together: a statistical inference workflow

```mermaid
flowchart TD
    Q["Question about a mean or proportion"] --> K{"What is known?"}
    K -->|"only mean, X >= 0"| MK["Markov bound"]
    K -->|"mean and variance, need a guarantee"| CH["Chebyshev bound"]
    K -->|"iid, finite variance, n large"| CL["CLT approximation"]
    K -->|"exact law known and tractable"| EX["Exact calculation"]
    MK --> O["state bound or approximation"]
    CH --> O
    CL --> O
    EX --> O
```

*Decision flow used in Sections 6 and 10: use the weakest tool that the available information allows when a guarantee is needed, and the CLT when an accurate approximation is acceptable.*

### 3.4 Practical use of the CLT

1. Check the assumptions: independent (or weakly dependent), identically distributed, finite variance.
2. Compute $\mu$ and $\sigma$; state $\bar X_n\approx N(\mu,\sigma^2/n)$ or $S_n\approx N(n\mu,n\sigma^2)$.
3. Standardise and use the normal table: $P(\bar X_n\le a)\approx\Phi\big(\frac{a-\mu}{\sigma/\sqrt n}\big)$.
4. For integer-valued sums apply the continuity correction $\pm0.5$.
5. Judge the quality of the approximation from $n$ and the skewness of the parent (Section 5.3 shows the error for Bernoulli parents).

**Advantages and limitations.** The CLT is general and requires only two moments, but it is asymptotic (no error guarantee for a given $n$ without Berry-Esseen), poor in the far tails, and invalid for heavy tails and strong dependence.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Markov's inequality (theorem and proof)

**Theorem.** If $X\ge0$ and $a>0$, then $P(X\ge a)\le E[X]/a$.

**Proof (continuous case; the discrete case is identical with sums).** Split the mean at $a$ and drop the part below $a$ (it is non-negative):

$$E[X]=\int_0^\infty xf(x)\,dx\ \ge\ \int_a^\infty xf(x)\,dx\ \ge\ a\int_a^\infty f(x)\,dx=a\,P(X\ge a).$$

The first inequality discards $\int_0^axf(x)\,dx\ge0$. The second uses $x\ge a$ on the region of integration. Dividing by $a>0$ gives the result. A proof valid for every $X\ge0$: $X\ge a\,\mathbf 1\{X\ge a\}$ pointwise, so $E[X]\ge a\,P(X\ge a)$.

**Interpretation.** The tail region carries at least $a\,P(X\ge a)$ of the mean.

**Worked example.** $E[T]=2$ s: $P(T\ge10)\le2/10=0.2$.

### 4.2 Chebyshev's inequality (derivation from Markov)

$Y=(X-\mu)^2\ge0$ with $E[Y]=\sigma^2$. The events $\{\lvert X-\mu\rvert\ge k\}$ and $\{(X-\mu)^2\ge k^2\}$ coincide. Markov with $a=k^2$:

$$P(\lvert X-\mu\rvert\ge k)=P\big((X-\mu)^2\ge k^2\big)\le\frac{E[(X-\mu)^2]}{k^2}=\frac{\sigma^2}{k^2}.$$

**Interpretation.** Setting $k=c\sigma$ gives $P(\lvert X-\mu\rvert\ge c\sigma)\le1/c^2$.

**Sharpness (supplementary).** Take $P(X=\mu\pm k)=\frac{\sigma^2}{2k^2}$ each and $P(X=\mu)=1-\frac{\sigma^2}{k^2}$ (valid for $k\ge\sigma$). Then $\operatorname{Var}(X)=2k^2\cdot\frac{\sigma^2}{2k^2}=\sigma^2$ and $P(\lvert X-\mu\rvert\ge k)=\sigma^2/k^2$, so equality is attained.

**Worked example.** $\mu=50$, $\sigma^2=25$: $P(\lvert X-50\rvert\ge10)\le0.25$.

### 4.3 Weak law of large numbers (proof)

**Theorem.** $X_i$ independent, $E[X_i]=\mu$, $\operatorname{Var}(X_i)=\sigma^2<\infty$. Then $\bar X_n\xrightarrow{P}\mu$.

**Proof.** By linearity $E[\bar X_n]=\frac1n\sum E[X_i]=\mu$. By independence the variances add:

$$\operatorname{Var}(\bar X_n)=\frac1{n^2}\sum_{i=1}^n\operatorname{Var}(X_i)=\frac{n\sigma^2}{n^2}=\frac{\sigma^2}{n}.$$

Chebyshev applied to $\bar X_n$:

$$P(\lvert\bar X_n-\mu\rvert\ge\varepsilon)\le\frac{\sigma^2}{n\varepsilon^2}\xrightarrow[n\to\infty]{}0.\qquad\blacksquare$$

**Corollary (sample size).** $P(\lvert\bar X_n-\mu\rvert\ge\varepsilon)\le\delta$ whenever $n\ge\dfrac{\sigma^2}{\varepsilon^2\delta}$.

**Worked example.** $\sigma^2=1$, $\varepsilon=0.1$, $\delta=0.05$: $n\ge1/(0.01\times0.05)=2000$.

### 4.4 Central limit theorem (MGF derivation, supplementary)

Assume the MGF exists in a neighbourhood of $0$. WLOG $\mu=0$, $\sigma=1$ (replace $X_i$ by $(X_i-\mu)/\sigma$). Then $Z_n=\frac1{\sqrt n}\sum X_i$.

*Step 1 (independence).* $M_{Z_n}(t)=\big[M_X(t/\sqrt n)\big]^n$.

*Step 2 (Taylor).* $M_X(s)=1+sE[X]+\frac{s^2}{2}E[X^2]+o(s^2)=1+\frac{s^2}{2}+o(s^2)$ since the mean is $0$ and the variance is $1$.

*Step 3 (substitute $s=t/\sqrt n$).*

$$M_{Z_n}(t)=\Big[1+\frac{t^2}{2n}+o\Big(\frac1n\Big)\Big]^n.$$

*Step 4 (limit).* Using $(1+u/n)^n\to e^u$, we get $M_{Z_n}(t)\to e^{t^2/2}$, the MGF of $N(0,1)$. By the continuity theorem for MGFs, $Z_n\xrightarrow{d}N(0,1)$. $\blacksquare$

The general proof uses the characteristic function, which always exists.

**Interpretation.** Only the first two moments survive in the limit; all higher-order terms vanish at rate $n^{-1/2}$ or faster. This is why the parent shape is forgotten.

### 4.5 Proofs of the implications between modes

**$L^r\Rightarrow P$.** By Markov applied to $\lvert X_n-X\rvert^r$:
$P(\lvert X_n-X\rvert>\varepsilon)\le E\lvert X_n-X\rvert^r/\varepsilon^r\to0$.

**a.s. $\Rightarrow P$.** Let $A_n=\{\sup_{m\ge n}\lvert X_m-X\rvert>\varepsilon\}$. If $X_n\to X$ almost surely then $A_n\downarrow\emptyset$ up to a null set, so $P(A_n)\to0$. Since $\{\lvert X_n-X\rvert>\varepsilon\}\subseteq A_n$, $P(\lvert X_n-X\rvert>\varepsilon)\to0$.

**P $\Rightarrow$ d.** If $X_n\xrightarrow{P}X$ and $x$ is a continuity point of $F_X$, then for any $\varepsilon>0$
$F_X(x-\varepsilon)-P(\lvert X_n-X\rvert>\varepsilon)\le F_{X_n}(x)\le F_X(x+\varepsilon)+P(\lvert X_n-X\rvert>\varepsilon)$. Let $n\to\infty$, then $\varepsilon\to0$.

**$L^r\Rightarrow L^s$ ($r>s$).** Jensen (or Lyapunov): $\big(E\lvert Y\rvert^s\big)^{1/s}\le\big(E\lvert Y\rvert^r\big)^{1/r}$.

**Borel-Cantelli (for the counterexamples).** (1) If $\sum P(A_n)<\infty$ then $P(A_n\text{ i.o.})=0$. (2) If the $A_n$ are independent and $\sum P(A_n)=\infty$ then $P(A_n\text{ i.o.})=1$. For $X_n=n$ w.p. $1/n$: $\sum1/n=\infty$, so $X_n=n$ infinitely often a.s., and there is no a.s. convergence even though $X_n\xrightarrow{P}0$.

### 4.6 Normal approximation to the binomial and the continuity correction

$S_n\sim\mathrm{Bin}(n,p)$ with $E[S_n]=np$ and $\operatorname{Var}(S_n)=np(1-p)$. A discrete variable takes integer values, but the normal is continuous. The integer $k$ is represented by the interval $[k-\tfrac12,k+\tfrac12)$, so

$$P(S_n\le k)\approx\Phi\Big(\frac{k+\tfrac12-np}{\sqrt{np(1-p)}}\Big),\qquad P(S_n\ge k)\approx1-\Phi\Big(\frac{k-\tfrac12-np}{\sqrt{np(1-p)}}\Big).$$

**Worked example.** $S\sim\mathrm{Bin}(100,\tfrac12)$: $P(S\le 55)\approx\Phi\big((55.5-50)/5\big)=\Phi(1.1)=0.8643$.

### 4.7 Distribution-free sample size for a proportion

For $\hat p=\bar X_n$ (Bernoulli), $\sigma^2=p(1-p)\le\frac14$ with equality at $p=\tfrac12$. The worst case is therefore $p=\tfrac12$.

- *Chebyshev:* $n\ge\dfrac{1/4}{\varepsilon^2\delta}$.
- *CLT:* require $z_{1-\delta/2}\sqrt{p(1-p)/n}\le\varepsilon$, so $n\ge\big(z_{1-\delta/2}\cdot0.5/\varepsilon\big)^2$.

For $\varepsilon=\delta=0.05$ the two give $2000$ and $385$ respectively (Section 5.3 confirms the coverage).

---

## 5. Executable Models (Python)

### 5.1 Bounds versus exact tail probabilities

**Pseudocode.**

```text
for a in thresholds:
    markov <- E[X] / a
    cheby  <- sigma^2 / (a - mu)^2      (valid for a > mu)
    exact  <- survival function of the true law at a
coin: X ~ Bin(n, p); mu <- n p; sd <- sqrt(n p (1 - p))
    CLT  <- 1 - Phi((k - 0.5 - mu) / sd)    (continuity correction)
    exact <- binomial survival function
```

```python
import numpy as np
from scipy import stats

# Exp(1): mean 1, variance 1. Bounds on P(X >= a) versus exact.
print(" a  markov  cheby   exact")
for a in (2, 3, 5, 8):
    markov = 1 / a
    cheby = 1 / (a - 1) ** 2        # k = a - mu, one event inside
    exact = np.exp(-a)
    print("%2d  %.4f  %.4f  %.4f" % (a, markov, cheby, exact))

# Fair coin, n = 100 tosses: X ~ Bin(100, 1/2)
n, p = 100, 0.5
X = stats.binom(n, p)
mu, sd = n * p, (n * p * (1 - p)) ** 0.5
print("P(X>=70) markov %.4f" % (mu / 70))
print("P(X>=70) cheby  %.4f (two-sided %.4f)"
      % (0.5 * sd**2 / 20**2, sd**2 / 20**2))
print("P(X>=70) clt    %.2e" % stats.norm.sf((69.5 - mu) / sd))
print("P(X>=70) exact  %.2e" % X.sf(69))
z = lambda v: stats.norm.cdf((v - mu) / sd)
mid_clt = z(59.5) - z(40.5)
print("P(40<X<60) cheby >= %.4f" % (1 - sd**2 / 10**2))
print("P(40<X<60) clt    %.4f" % mid_clt)
print("P(40<X<60) exact  %.4f" % (X.cdf(59) - X.cdf(40)))

# Chebyshev within c sigma versus the normal
for c in (2, 3):
    print("within %d sd: cheby >= %.4f, normal %.4f"
          % (c, 1 - 1 / c**2, 2 * stats.norm.cdf(c) - 1))
```

*Output:*

```text
 a  markov  cheby   exact
 2  0.5000  1.0000  0.1353
 3  0.3333  0.2500  0.0498
 5  0.2000  0.0625  0.0067
 8  0.1250  0.0204  0.0003
P(X>=70) markov 0.7143
P(X>=70) cheby  0.0312 (two-sided 0.0625)
P(X>=70) clt    4.81e-05
P(X>=70) exact  3.93e-05
P(40<X<60) cheby >= 0.7500
P(40<X<60) clt    0.9426
P(40<X<60) exact  0.9431
within 2 sd: cheby >= 0.7500, normal 0.9545
within 3 sd: cheby >= 0.8889, normal 0.9973
```

**Reading the output.** For $X\sim\mathrm{Exp}(1)$ the exact tail falls like $e^{-a}$ while Markov falls only like $1/a$ and Chebyshev like $1/(a-1)^2$; at $a=8$ the bounds $0.125$ and $0.0204$ overstate the truth $0.0003$ by factors of about $400$ and $60$. At $a=2$ Chebyshev gives $1.0$ (no information). For the coin, Markov $0.7143$, Chebyshev $0.0312$, CLT $4.81\times10^{-5}$ and exact $3.93\times10^{-5}$ reproduce the worked example, and the central interval has Chebyshev lower bound $0.75$ against the truth $0.9431$. Chebyshev's $75\%$ and $88.9\%$ lie far below the normal values $95.45\%$ and $99.73\%$.

**Complexity.** $O(1)$ per threshold. **Edge cases:** Markov requires $X\ge0$; the Chebyshev line is valid only for $a>\mu$ and is capped by $1$ in practice.

### 5.2 Simulating the LLN, the CLT and a failing convergence

**Pseudocode.**

```text
LLN:  draw x1..xN; report running mean at n = 10, 100, ..., N
      repeat for Cauchy samples (no mean)
Weak law: reps times draw n values; mean; count |mean - 1| >= eps
CLT:  for each n: z <- (sum - n mu) / (sigma sqrt n)
      report skewness of z and P(z > 1.645)
Counterexample: X_n <- n with probability 1/n, else 0
```

```python
import numpy as np

rng = np.random.default_rng(7)

# Law of large numbers: running mean of Exp(1) and of Cauchy
n = 100_000
e = rng.exponential(1.0, n)
c = rng.standard_cauchy(n)
for k in (10, 100, 1_000, 10_000, 100_000):
    print("n=%6d  exp mean %.4f  cauchy mean %9.4f"
          % (k, e[:k].mean(), c[:k].mean()))

# Weak law: P(|mean - 1| >= 0.1) for Exp(1) vs Chebyshev 1/(n e^2)
eps, reps = 0.1, 20_000
print("   n  empirical  chebyshev")
for m in (50, 200, 800):
    means = rng.exponential(1.0, (reps, m)).mean(axis=1)
    emp = (np.abs(means - 1) >= eps).mean()
    print("%4d  %.4f     %.4f" % (m, emp, min(1, 1 / (m * eps**2))))

# CLT: standardised means of Exp(1) for growing n, skewness and tail
print("   n  skew(Z)  P(Z>1.645)  (normal 0.05)")
for m in (1, 2, 5, 30, 200):
    s = rng.exponential(1.0, (100_000, m)).sum(axis=1)
    z = (s - m) / np.sqrt(m)
    skew = ((z - z.mean()) ** 3).mean() / z.std() ** 3
    print("%4d  %6.3f   %.4f" % (m, skew, (z > 1.645).mean()))

# Convergence counterexample: X_n = n with probability 1/n
trials = 200_000
for m in (10, 100, 1000):
    x = np.where(rng.random(trials) < 1 / m, m, 0)
    print("n=%4d  P(X_n>0) %.4f  E[X_n] %.3f"
          % (m, (x > 0).mean(), x.mean()))
```

*Output:*

```text
n=    10  exp mean 1.0481  cauchy mean    0.7309
n=   100  exp mean 1.0101  cauchy mean    0.3805
n=  1000  exp mean 0.9794  cauchy mean   -1.6080
n= 10000  exp mean 1.0029  cauchy mean    3.7527
n=100000  exp mean 0.9994  cauchy mean   -1.2583
   n  empirical  chebyshev
  50  0.4777     1.0000
 200  0.1590     0.5000
 800  0.0052     0.1250
   n  skew(Z)  P(Z>1.645)  (normal 0.05)
   1   1.975   0.0713
   2   1.426   0.0688
   5   0.887   0.0677
  30   0.373   0.0579
 200   0.147   0.0543
n=  10  P(X_n>0) 0.1002  E[X_n] 1.002
n= 100  P(X_n>0) 0.0102  E[X_n] 1.024
n=1000  P(X_n>0) 0.0010  E[X_n] 0.985
```

**Reading the output.** The Exp(1) running mean settles at $1$ (values $1.0481,\ 1.0101,\ 0.9794,\ 1.0029,\ 0.9994$), while the Cauchy running mean keeps jumping ($0.73,\ 0.38,\ -1.61,\ 3.75,\ -1.26$): no mean, so no LLN. In the weak-law table the empirical probability $0.0052$ at $n=800$ is far below the Chebyshev bound $0.125$, and at $n=50$ the bound is the trivial $1$ while the real probability is $0.4777$. In the CLT table the skewness of the standardised sum falls from $1.975$ ($n=1$, the Exp(1) value $2$) to $0.147$ ($n=200$), and the upper tail $P(Z>1.645)$ moves from $0.0713$ towards the normal value $0.05$ (it is $0.0543$ at $n=200$): convergence is real but slow for a skewed parent. In the last block $P(X_n>0)=1/n$ goes to $0$ (convergence in probability) while $E[X_n]$ stays near $1$ (no convergence in mean).

**Complexity.** $O(\text{reps}\times n)$ per row. **Edge cases:** a fixed seed (`default_rng(7)`) makes the table reproducible; the Cauchy output changes completely with the seed, which is itself the point.

### 5.3 Sample sizes, coverage and the quality of the normal approximation

**Pseudocode.**

```text
poll: n_cheb <- ceil(0.25 / (eps^2 delta))
      n_clt  <- ceil((1.96 * 0.5 / eps)^2)
coverage: draw phat ~ Bin(n, p) / n; fraction with |phat - p| < eps
dice: pmf of S <- repeated convolution of the uniform(1..6) pmf
Poisson(100) tail, accuracy interval phat +/- 1.96 se
Berry-Esseen flavour: max |exact cdf - normal cdf| for Bin(n, p)
```

```python
import numpy as np
from scipy import stats

# Poll size for margin 0.05 at 95 percent, worst case p = 1/2
eps, delta, var = 0.05, 0.05, 0.25
print("chebyshev n >= %d" % np.ceil(var / (eps**2 * delta)))
print("clt       n >= %d" % np.ceil((1.96 * 0.5 / eps) ** 2))

# Simulated coverage of the CLT sample size for several p
rng = np.random.default_rng(3)
for p in (0.5, 0.2, 0.05):
    for n in (385, 2000):
        ph = rng.binomial(n, p, 100_000) / n
        cov = (np.abs(ph - p) < eps).mean()
        print("p=%.2f n=%4d coverage %.4f" % (p, n, cov))

# Fair die, 200 rolls: P(660 <= S <= 740), CLT vs exact vs Chebyshev
r, var = 200, 35 / 12
m, s = r * 3.5, (r * var) ** 0.5
F = lambda v: stats.norm.cdf((v - m) / s)
clt = F(740.5) - F(659.5)
pmf = np.array([1.0])
for _ in range(r):
    pmf = np.convolve(pmf, np.ones(6) / 6)   # index = sum - r
sums = np.arange(len(pmf)) + r
exact = pmf[(sums >= 660) & (sums <= 740)].sum()
print("die: clt %.4f exact %.4f cheby >= %.4f"
      % (clt, exact, 1 - (r * var) / 40.5**2))

# Sum of 50 iid Poisson(2) is Poisson(100): P(S >= 110)
S = stats.poisson(100)
print("poisson: exact %.4f clt %.4f markov %.4f"
      % (S.sf(109), stats.norm.sf(9.5 / 10), 100 / 110))
print("poisson: clt without correction %.4f" % stats.norm.sf(1.0))

# Test-set accuracy 0.9 on n = 400: standard error and 95% interval
se = (0.9 * 0.1 / 400) ** 0.5
print("accuracy se %.4f interval (%.4f, %.4f)"
      % (se, 0.9 - 1.96 * se, 0.9 + 1.96 * se))

# Berry-Esseen flavour: Bernoulli(p) sums, error of normal cdf
for p in (0.5, 0.1, 0.01):
    for n in (30, 300):
        k = np.arange(n + 1)
        ex = stats.binom(n, p).cdf(k)
        sd = (n * p * (1 - p)) ** 0.5
        ap = stats.norm.cdf((k + 0.5 - n * p) / sd)
        print("p=%.2f n=%3d max cdf error %.4f"
              % (p, n, np.abs(ex - ap).max()))

# Q1 check (Markov, Chebyshev k)
print("k for 96 percent: %.1f" % (25 / 0.04) ** 0.5)
print("normal k for 96 percent: %.2f" % (5 * stats.norm.ppf(0.98)))
```

*Output:*

```text
chebyshev n >= 2000
clt       n >= 385
p=0.50 n= 385 coverage 0.9474
p=0.50 n=2000 coverage 1.0000
p=0.20 n= 385 coverage 0.9868
p=0.20 n=2000 coverage 1.0000
p=0.05 n= 385 coverage 1.0000
p=0.05 n=2000 coverage 1.0000
die: clt 0.9064 exact 0.9064 cheby >= 0.6444
poisson: exact 0.1706 clt 0.1711 markov 0.9091
poisson: clt without correction 0.1587
accuracy se 0.0150 interval (0.8706, 0.9294)
p=0.50 n= 30 max cdf error 0.0009
p=0.50 n=300 max cdf error 0.0001
p=0.10 n= 30 max cdf error 0.0309
p=0.10 n=300 max cdf error 0.0102
p=0.01 n= 30 max cdf error 0.0965
p=0.01 n=300 max cdf error 0.0362
k for 96 percent: 25.0
normal k for 96 percent: 10.27
```

**Reading the output.** The Chebyshev poll size is $2000$ and the CLT size is $385$. With $n=385$ the simulated coverage at $p=0.5$ is $0.9474$ (close to the target $0.95$), and larger for $p=0.2$ and $p=0.05$ because $p(1-p)$ is smaller than the worst case. With $n=2000$ coverage is essentially $1.0$: the Chebyshev size is safe but wasteful. For $200$ dice rolls the normal approximation $0.9064$ agrees with the exact convolution $0.9064$, and the Chebyshev bound is only $0.6444$. For a sum of $50$ Poisson(2) variables (exactly Poisson(100)) the exact tail $0.1706$ is matched by the corrected CLT value $0.1711$, while the uncorrected value $0.1587$ is visibly worse, and Markov gives the useless $0.9091$. The accuracy interval for $0.90$ on $400$ test cases is $(0.8706,\ 0.9294)$. The last table shows the CLT error depends on skewness: $0.0009$ for $p=0.5$, $n=30$ but $0.0965$ for $p=0.01$, $n=30$, and it improves only like $1/\sqrt n$ ($0.0965\to0.0362$ when $n$ grows tenfold).

**Complexity.** The dice convolution costs $O(r^2)$ for $r$ rolls. **Edge cases:** for very small $p$ the binomial is better approximated by a Poisson; the rule $np\ge10$ and $n(1-p)\ge10$ rules out the last rows.

---

## 6. Worked Examples and Problem Solving

### 6.1 Markov, Chebyshev and the CLT on one problem (coin tosses)

**Problem.** A fair coin is tossed $n=100$ times; $X$ is the number of heads. Bound or approximate (a) $P(X\ge70)$ by Markov, (b) $P(X\ge70)$ by Chebyshev, (c) $P(40<X<60)$ by Chebyshev, (d) $P(X\ge70)$ and $P(40<X<60)$ by the CLT, and (e) compare with the exact binomial values.

**Given.** $X\sim\mathrm{Bin}(100,\tfrac12)$: $E[X]=np=50$, $\mathrm{Var}(X)=np(1-p)=25$, $\sigma=5$.

**Approach.** Use the weakest tool first (it needs the least information) and see how much each extra piece of information (variance, then the CLT) improves the answer.

**(a) Markov.** $X\ge0$, so
$$P(X\ge70)\le\frac{50}{70}=0.714.$$

**(b) Chebyshev.** $\{X\ge70\}\subseteq\{\lvert X-50\rvert\ge20\}$, so
$$P(X\ge70)\le P(\lvert X-50\rvert\ge20)\le\frac{25}{20^2}=0.0625.$$
Because the fair-coin distribution is symmetric about 50, the upper tail is half of the two-sided one: $P(X\ge70)\le0.03125$.

**(c) Chebyshev for a central interval.** $\{40<X<60\}=\{\lvert X-50\rvert<10\}$, so
$$P(40<X<60)\ge1-\frac{25}{10^2}=0.75.$$

**(d) CLT.** $X=\sum_{i=1}^{100}B_i$ with $B_i$ iid Bernoulli($\tfrac12$), so $X\approx N(50,25)$. With the continuity correction:

$$P(X\ge70)=P(X\ge69.5)\approx P\Big(Z\ge\frac{69.5-50}{5}\Big)=P(Z\ge3.9)=4.8\times10^{-5},$$

$$P(40<X<60)=P(41\le X\le59)\approx\Phi\Big(\frac{59.5-50}{5}\Big)-\Phi\Big(\frac{40.5-50}{5}\Big)=\Phi(1.9)-\Phi(-1.9)=0.9426.$$

**(e) Exact.** $P(X\ge70)=3.93\times10^{-5}$ and $P(40<X<60)=0.9431$.

| Quantity | Markov | Chebyshev | CLT | Exact |
|---|---|---|---|---|
| $P(X\ge70)$ | $\le0.714$ | $\le0.031$ | $4.8\times10^{-5}$ | $3.9\times10^{-5}$ |
| $P(40<X<60)$ | none | $\ge0.75$ | $0.9426$ | $0.9431$ |

**Interpretation.** Each extra piece of information tightens the answer by orders of magnitude, but the inequalities are guarantees valid for any distribution, whereas the CLT is an approximation that is excellent here ($np=50\gg10$). Chebyshev's $0.031$ is about $800$ times larger than the truth: use inequalities when you need a certain guarantee or know only the mean and variance, the CLT when you can accept an approximation. Without the continuity correction the tail estimate becomes $3.2\times10^{-5}$ ($z=4$), which shows the correction matters in the far tail. (Section 5.1 reproduces all these numbers.)

### 6.2 Sample size for an opinion poll

**Problem.** A pollster wants $P(\lvert\hat p-p\rvert<0.03)\ge0.95$ for every $p$. How many people must be sampled (a) by Chebyshev, (b) by the CLT?

**Given.** $\varepsilon=0.03$, $\delta=0.05$, worst case $p(1-p)=\tfrac14$.

**Approach.** Plug into the two sample-size formulas of Section 4.7.

**(a)** $n\ge\dfrac{0.25}{0.03^2\times0.05}=\dfrac{0.25}{0.000045}=5555.6$, so $n=5556$.

**(b)** $n\ge\Big(\dfrac{1.96\times0.5}{0.03}\Big)^2=(32.667)^2=1067.1$, so $n=1068$.

**Interpretation.** The CLT needs about one fifth of the sample. Chebyshev is a guarantee for every $n$, while the CLT answer is an approximation that is accurate at this size (Section 5.3: coverage $0.947$ at $n=385$ for $\varepsilon=0.05$). Halving the margin of error multiplies $n$ by four.

### 6.3 The sampling distribution of a mean

**Problem.** Component lifetimes (in hours) have unknown shape, mean $800$ and standard deviation $120$. A batch of $n=64$ is tested. Find the probability that the batch mean is below $780$, and the batch size needed to make the standard error $5$ hours.

**Given.** $\mu=800$, $\sigma=120$, $n=64$.

**Approach.** The CLT with the standard error.

**Step 1.** $\mathrm{SE}=120/\sqrt{64}=15$, so $\bar X\approx N(800,15^2)$.

**Step 2.** $P(\bar X<780)=P\big(Z<\frac{780-800}{15}\big)=P(Z<-1.333)=0.0912$.

**Step 3.** $120/\sqrt n=5\Rightarrow\sqrt n=24\Rightarrow n=576$.

**Interpretation.** About $9\%$ of batches will average below $780$ even though the true mean is $800$: sampling variation alone produces such deviations. Reducing the SE from $15$ to $5$ (a factor $3$) costs $9$ times the sample.

### 6.4 Which mode of convergence? (conceptual example)

**Problem.** $U\sim U(0,1)$. Classify $X_n=\mathbf 1\{U<1/n\}\cdot n$ and $Y_n=U^n$ with respect to convergence to $0$.

**Approach.** Compute $P(\lvert X_n\rvert>\varepsilon)$, $E\lvert X_n\rvert$ and the behaviour on each path.

**$X_n$.** $P(X_n=n)=1/n$ (since $P(U<1/n)=1/n$). In probability: $P(X_n>\varepsilon)=1/n\to0$, yes. In mean: $E[X_n]=n\cdot\frac1n=1\not\to0$, no. Almost surely: for a given $U=u>0$, $X_n=0$ as soon as $n>1/u$, so $X_n\to0$ for every $u>0$, hence a.s., yes. (Here the $X_n$ are *not* independent, which is why the a.s. conclusion differs from the independent example of Section 2.3.)

**$Y_n=U^n$.** For $u<1$, $u^n\to0$, so a.s. $Y_n\to0$. Also $E[Y_n]=\frac1{n+1}\to0$, so in mean, hence in probability and in distribution.

**Interpretation.** The same words ("converges to $0$") hold or fail depending on the mode, and independence or dependence among the $X_n$ changes the almost-sure behaviour.

---

## 7. Comparative Analysis

### 7.1 Inequalities

| Property | Markov | Chebyshev | Chernoff (supplementary) |
|---|---|---|---|
| Information used | mean, $X\ge0$ | mean, variance | MGF |
| Bound on | $P(X\ge a)$ | $P(\lvert X-\mu\rvert\ge k)$ | $P(X\ge a)$ |
| Formula | $E[X]/a$ | $\sigma^2/k^2$ | $\min_t e^{-ta}M_X(t)$ |
| Decay in the threshold | $1/a$ | $1/k^2$ | exponential |
| Tight for | two-point law | three-point law | sums of independent variables |
| Typical use | quick budget limits | sample-size, LLN proof | learning-theory bounds |

### 7.2 Modes of convergence

| Mode | Concerns | Implies | Does not imply |
|---|---|---|---|
| a.s. | each path | in probability | in mean |
| in probability | one time $n$ | in distribution | a.s., in mean |
| in $L^r$ | size of deviation | in probability, $L^s$ ($s<r$) | a.s. |
| in distribution | CDFs only | nothing about the variables | in probability (unless limit constant) |

### 7.3 LLN versus CLT

| | WLLN | CLT |
|---|---|---|
| Statement | $\bar X_n\xrightarrow{P}\mu$ | $\dfrac{\bar X_n-\mu}{\sigma/\sqrt n}\xrightarrow{d}N(0,1)$ |
| Answers | where does the average go | how does it fluctuate |
| Mode | in probability (SLLN: a.s.) | in distribution |
| Assumptions | iid (or uncorrelated), finite mean (variance for the Chebyshev proof) | iid, finite variance $\sigma^2>0$ |
| Proof idea | $\operatorname{Var}(\bar X_n)=\sigma^2/n$ plus Chebyshev | MGF expansion $\to e^{t^2/2}$ |
| Practical form | $n\ge\sigma^2/(\varepsilon^2\delta)$ | $\bar X\approx N(\mu,\sigma^2/n)$, $S_n\approx N(n\mu,n\sigma^2)$ |
| Fails for | no mean (Cauchy) | infinite variance |

### 7.4 Guarantee versus approximation

| | Chebyshev bound | CLT approximation |
|---|---|---|
| Nature | proven inequality | asymptotic approximation |
| Valid for every $n$ | yes | no |
| Accuracy | loose (orders of magnitude) | accurate when $n$ large, parent not too skewed |
| Needs | mean, variance | iid, finite variance, large $n$ |
| Choose when | a certain statement is required | an estimate is enough |

The fundamental difference: an inequality bounds the probability for the worst distribution with the given moments, while the CLT assumes the sum has "settled" to its typical shape. The first is safe and wasteful; the second is efficient and can mislead for small $n$ or heavy tails.

---

## 8. Real-World Applications and Case Studies

**Opinion polls and A/B tests.** The margin of error $z\sqrt{\hat p(1-\hat p)/n}$ is the CLT standard error. The sample sizes of Section 6.2 are the standard planning numbers: about $385$ respondents for $\pm5\%$, $1068$ for $\pm3\%$ at $95\%$ confidence.

**Monte Carlo integration.** To estimate $E[g(X)]$ draw $n$ samples and average. The LLN gives convergence, the CLT gives the error bar $\hat\sigma/\sqrt n$. Accuracy improves only as $1/\sqrt n$: ten times more digits cost $10^2$ times more samples.

**Machine learning.** The empirical risk $\frac1n\sum\ell_i$ converges to the expected risk (LLN), which is the basis of ERM and of generalisation arguments. Mini-batch gradients are unbiased averages whose noise has standard deviation $\propto1/\sqrt b$ (CLT). The standard error of test accuracy, $\sqrt{\hat p(1-\hat p)/n}$, shows that a $1$-point difference on a test set of $400$ examples ($\mathrm{SE}=1.5$ points) is not evidence of a better model. The bootstrap resamples to estimate standard errors.

**Quality control.** Shewhart charts place control limits at $\mu\pm3\sigma/\sqrt n$ for sample means (CLT), and Chebyshev gives a distribution-free fallback ($\ge88.9\%$ within $3\sigma$).

**Insurance and finance.** Claims of many independent policies sum to an approximately normal total (CLT), so reserves are set from $n\mu$ and $\sigma\sqrt n$; the LLN justifies pooling risk. Heavy-tailed losses (infinite variance) violate the CLT, which is why catastrophe risk is modelled separately.

**Complete scenario: evaluating two classifiers.** Model A scores $0.90$ on a test set of $400$; model B scores $0.92$. The standard error of each accuracy is about $0.015$, and the standard error of the difference between two independent estimates is $\sqrt{0.015^2+0.0136^2}\approx0.020$. The observed gap $0.02$ is about one standard error, so it is not statistically convincing. This uses the LLN (accuracies approximate the true rates), the CLT (normal error), the variance of a difference (Topic 5) and the standard error (this topic). Collecting a larger test set is the only remedy.

**Limitations.** All the above assume independent, identically distributed data. Correlated observations (time series, clustered users) shrink the effective sample size (Topic 5, Section 6.4), and distribution shift invalidates the "same population" assumption.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Applying Markov to a variable that can be negative, or treating the Markov or Chebyshev value as the probability. They are only upper bounds, often very loose, and are useless when the bound exceeds $1$ (e.g. $a\le E[X]$ in Markov).

> **Watch Out:** Halving the Chebyshev bound without symmetry. Chebyshev bounds the *two-sided* deviation. The one-sided tail is half of it only when the distribution is symmetric (as in the fair-coin example); otherwise use Cantelli's $\sigma^2/(\sigma^2+k^2)$ or the two-sided value.

> **Watch Out:** Mixing up the two limit theorems. The LLN says $\bar X_n\to\mu$ (a number; the error shrinks to 0); the CLT says the *standardised* error $\sqrt n(\bar X_n-\mu)/\sigma$ is approximately $N(0,1)$ (a distribution). The CLT does **not** say the data become normal, only that sums or averages do.

> **Watch Out:** Forgetting the standard error: using $\sigma^2$ instead of $\sigma^2/n$ for an average, or $\sigma\sqrt n$ instead of $\sigma$ for the variance of a sum. For $\bar X$ the variance is $\sigma^2/n$; for $S_n$ it is $n\sigma^2$.

> **Watch Out:** Treating $n=30$ as a theorem. It is a guideline for moderately skewed parents. For a very skewed parent (Bernoulli with $p=0.01$) the CDF error is still $0.097$ at $n=30$ (Section 5.3). The CLT also needs finite variance: it fails for the Cauchy law.

> **Watch Out:** Over-reading convergence in distribution. $X_n\xrightarrow{d}X$ does not mean $X_n$ is close to $X$ (e.g. $X_n=-X$ for symmetric $X$). Also "converges in probability" does not give convergence of the mean ($E[X_n]\not\to E[X]$ in general; Section 5.2 shows $E[X_n]\approx1$ with $P(X_n>0)\to0$).

> **Watch Out:** Skipping the continuity correction for integer-valued sums. For $\mathrm{Bin}(100,\tfrac12)$ the tail $P(X\ge70)$ is $4.8\times10^{-5}$ with the correction and $3.2\times10^{-5}$ without (exact $3.9\times10^{-5}$); for Poisson(100) the corrected $0.1711$ versus uncorrected $0.1587$ against the exact $0.1706$ (Section 5.3).

---

## 10. Exam-Oriented Questions and Solved Problems

(The worked coin example of Section 6.1 is also a model exam answer.)

### Q1 (Markov and Chebyshev, interpretation and numbers)

(a) A server's average response time is $2$ s. Bound the probability that a request takes at least $10$ s. (b) A machine fills bags with mean weight $50$ g and variance $25$ g$^2$. Give a lower bound on the probability that a bag weighs between $40$ and $60$ g, and find the smallest $k$ such that at least $96\%$ of bags are guaranteed to lie within $k$ g of the mean.

**Solution.**

(a) Response time $T\ge0$, so by Markov $P(T\ge10)\le2/10=0.2$. At most $20\%$ of requests take $10$ s or more, whatever the distribution.

(b) $P(\lvert X-50\rvert<10)\ge1-\frac{25}{100}=0.75$ (strict inequality, so use the complement of $\ge10$). For $96\%$: need $1-\frac{25}{k^2}\ge0.96\Rightarrow\frac{25}{k^2}\le0.04\Rightarrow k^2\ge625\Rightarrow k=25$ g (that is, $5\sigma$). If the weights were known to be normal, $2.05\sigma\approx10.3$ g would already give $96\%$ (Section 5.3 prints $10.27$); the gap shows the price of distribution-free guarantees.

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

The CLT gives a sample size about five times smaller. Chebyshev's $2000$ is guaranteed for any $n$ but conservative; the CLT figure is approximate but accurate for this $n$ (the standard "about $400$ respondents for $\pm5\%$" rule used by pollsters).

### Q3 (modes of convergence, conceptual)

Let $X_n$ be independent with $P(X_n=n)=\frac1n$ and $P(X_n=0)=1-\frac1n$. Decide whether $X_n\to0$ (i) in probability, (ii) in mean, (iii) almost surely, (iv) in distribution.

**Solution.**

(i) For $0<\varepsilon<n$: $P(\lvert X_n\rvert>\varepsilon)=\frac1n\to0$. **Yes.**

(ii) $E\lvert X_n\rvert=n\cdot\frac1n=1\not\to0$. **No.**

(iii) $\sum_nP(X_n=n)=\sum\frac1n=\infty$ and the $X_n$ are independent, so by the second Borel-Cantelli lemma $X_n=n$ happens infinitely often with probability 1; the sequence of numbers does not converge to $0$ on almost any path. **No.**

(iv) Convergence in probability implies convergence in distribution (to the point mass at 0). **Yes.**

This shows in probability $\not\Rightarrow$ in mean and in probability $\not\Rightarrow$ a.s. A numerical check (Section 5.2): for $n=1000$, $P(X_n>0)\approx0.001$ while the simulated mean is $0.985\approx1$.

### Q4 (standard error and a confidence statement)

A classifier is correct on $360$ of $400$ independent test cases. Find the standard error of the accuracy, a $95\%$ interval for the true accuracy, and the number of test cases needed for a standard error of $0.005$ if the accuracy is near $0.9$.

**Solution.**

$\hat p=360/400=0.90$. $\mathrm{SE}=\sqrt{\hat p(1-\hat p)/n}=\sqrt{0.09/400}=0.015$. The interval is $0.90\pm1.96\times0.015=(0.8706,\ 0.9294)$ (Section 5.3). For $\mathrm{SE}=0.005$: $\dfrac{0.09}{n}=0.005^2\Rightarrow n=\dfrac{0.09}{0.000025}=3600$. A threefold reduction of the standard error needs nine times the data.

### Q5 (CLT for a discrete sum, with the failure of Markov)

Fifty independent counts each follow Poisson(2). Approximate $P(S\ge110)$ for the total $S$, and compare with the Markov bound.

**Solution.**

$E[S]=\operatorname{Var}(S)=100$ (also $S\sim\mathrm{Poisson}(100)$ exactly). By the CLT with the continuity correction:
$$P(S\ge110)=P(S\ge109.5)\approx P\Big(Z\ge\frac{9.5}{10}\Big)=P(Z\ge0.95)=1-0.8289=0.1711.$$
The exact value is $0.1706$. Markov gives $100/110=0.9091$, almost no information, and Chebyshev (two-sided) gives $100/10^2=1$, none at all. With only the mean and variance given, the guarantee is weak, but once we know the sum is of many independent terms the CLT is very accurate.

### Q6 (proof: mean-square convergence of the sample mean)

Show that if $X_i$ are independent with mean $\mu$ and variance $\sigma^2$ then $\bar X_n\to\mu$ in mean square, and deduce the weak LLN.

**Solution.**

$E[(\bar X_n-\mu)^2]=\operatorname{Var}(\bar X_n)=\sigma^2/n\to0$, so $\bar X_n\xrightarrow{L^2}\mu$. Since $L^2$ convergence implies convergence in probability (Markov on $(\bar X_n-\mu)^2$ with threshold $\varepsilon^2$):
$$P(\lvert\bar X_n-\mu\rvert>\varepsilon)\le\frac{E[(\bar X_n-\mu)^2]}{\varepsilon^2}=\frac{\sigma^2}{n\varepsilon^2}\to0.$$
This is the WLLN; the argument is the Chebyshev proof in disguise.

---

## 11. Independent Practice Questions

1. Prove Markov's inequality for a discrete non-negative random variable, then derive Chebyshev's inequality from it. For $X\sim\mathrm{Exp}(1)$ compare the Markov bound and the Chebyshev bound with the exact value of $P(X\ge4)$, and comment on which is tighter and why.

2. Let $X_1,\dots,X_n$ be iid with mean $\mu$ and variance $\sigma^2$ and let $\bar X_n$ be the sample mean. (a) State and prove the WLLN under the finite-variance assumption, and give the smallest $n$ guaranteed by Chebyshev so that $P(\lvert\bar X_n-\mu\rvert\ge0.2\sigma)\le0.1$. (b) Give an example of a sequence converging in distribution but not in probability, and an example converging in probability but not in mean.

3. A fair die is rolled $n=100$ times. Use the CLT (with continuity correction) to approximate the probability that the total of the rolls lies between $330$ and $370$ inclusive, and compare with the Chebyshev lower bound for the same event. Then state, with reasons, how the approximation changes if the die is replaced by a heavily biased one.

4. Let $X$ have finite variance. Use Chebyshev's inequality to prove that $\operatorname{Var}(X)=0$ implies $P(X=E[X])=1$. Then construct a non-negative variable with $E[X]=1$ for which Markov's bound $P(X\ge a)\le1/a$ holds with equality, for a given $a>1$.

5. The per-example gradient of a loss has standard deviation $2$ across training examples. A mini-batch of size $b$ gives an unbiased gradient estimate. Using the CLT, find the smallest $b$ for which the estimate is within $0.1$ of the full-batch gradient with probability about $95\%$, and discuss two reasons why the true required batch size could be larger in practice.

---

## 12. Quick Revision Sheet

### Inequalities

| Result | Statement | Needs |
|---|---|---|
| Markov | $P(X\ge a)\le E[X]/a$ | $X\ge0$, mean |
| Chebyshev | $P(\lvert X-\mu\rvert\ge k)\le\sigma^2/k^2$ | mean, variance |
| Chebyshev (in $\sigma$) | $P(\lvert X-\mu\rvert\ge c\sigma)\le1/c^2$ | same |
| Cantelli (one-sided) | $P(X-\mu\ge k)\le\sigma^2/(\sigma^2+k^2)$ | same |
| Derivation | Markov on $(X-\mu)^2$ with $a=k^2$ | |
| Within $2\sigma$ / $3\sigma$ | $\ge75\%$ / $\ge88.9\%$ | any distribution |

### Modes of convergence

| Mode | Definition |
|---|---|
| a.s. | $P(\lim X_n=X)=1$ |
| in probability | $P(\lvert X_n-X\rvert>\varepsilon)\to0$ |
| in mean $L^r$ | $E\lvert X_n-X\rvert^r\to0$ |
| in distribution | $F_{X_n}(x)\to F_X(x)$ at continuity points |

**Valid implications:** a.s. $\Rightarrow$ P $\Rightarrow$ d; $L^r\Rightarrow$ P; $L^r\Rightarrow L^s$ ($r>s$); d $\Rightarrow$ P only if the limit is constant.
**Counterexamples:** $X_n=-X$ (d, not P); $X_n=n$ w.p. $1/n$ independent (P, not mean, not a.s.); $X_n=n^2$ w.p. $1/n^2$ independent (a.s., not mean).

### Limit theorems

| | WLLN | CLT |
|---|---|---|
| Statement | $\bar X_n\xrightarrow{P}\mu$ | $\dfrac{\bar X_n-\mu}{\sigma/\sqrt n}\xrightarrow{d}N(0,1)$ |
| Legend | $\bar X_n$ sample mean, $\mu$ mean | $\sigma$ sd, $n$ sample size |
| Assumptions | independent, finite variance (for this proof) | iid, finite variance $\sigma^2>0$ |
| Proof idea | $\mathrm{Var}(\bar X_n)=\sigma^2/n$ plus Chebyshev | MGF expansion $\to e^{t^2/2}$ |
| Practical form | $n\ge\sigma^2/(\varepsilon^2\delta)$ | $\bar X\approx N(\mu,\sigma^2/n)$, $S_n\approx N(n\mu,n\sigma^2)$ |

### Key formulas and rules

- Standard error of the mean $\sigma/\sqrt n$; of a proportion $\sqrt{p(1-p)/n}\le\frac1{2\sqrt n}$.
- Continuity correction: $P(S\le k)\approx\Phi\big((k+0.5-\mu_S)/\sigma_S\big)$.
- Binomial normal approximation: $np\ge10$ and $n(1-p)\ge10$; mean $np$, variance $np(1-p)$.
- Poll size at $95\%$: $n\ge(1.96\cdot0.5/\varepsilon)^2$ (CLT), $n\ge0.25/(\varepsilon^2\delta)$ (Chebyshev). Values: $385$ and $2000$ for $\varepsilon=\delta=0.05$.
- Quadruple $n$ to halve the standard error.
- Sum of $n$ iid: mean $n\mu$, variance $n\sigma^2$.

### Exam decision rules

1. Only the mean known and $X\ge0$: Markov. Mean and variance known and a guarantee needed: Chebyshev.
2. Approximating a sum or an average with large $n$: CLT; standardise with the **standard error**.
3. Integer-valued sums: apply the continuity correction.
4. Check the assumptions before quoting a theorem: non-negativity (Markov), finite variance (Chebyshev, CLT), finite mean (LLN).

### Common traps

- Bounds are not probabilities; a bound above $1$ is useless.
- LLN is about the value, CLT about the shape; $\sigma^2/n$ versus $n\sigma^2$.
- Convergence in distribution does not mean closeness; in probability does not mean in mean.
- $n=30$ is a rule of thumb, not a theorem; Cauchy breaks both laws.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 3 (expectation, variance), Topic 4 (MGF, sums of independent variables), Topic 5 (variance of sums, independence).

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topics 7 to 9, estimation | consistency of an estimator is convergence in probability; asymptotic normality is the CLT for estimators |
| Topics 10 and 11, intervals and tests | confidence intervals $\bar x\pm z\sigma/\sqrt n$ and $z$-tests are the CLT; $t$ and $\chi^2$ handle unknown $\sigma$ |
| EAI 6103 | concentration inequalities (Hoeffding, Chernoff) in learning theory, Monte Carlo and SGD noise, bootstrap |

**Suggested reading (established textbooks).**

- S. Ross, *A First Course in Probability* (Chapter 8: limit theorems, Markov, Chebyshev, LLN, CLT).
- D. P. Bertsekas and J. N. Tsitsiklis, *Introduction to Probability* (Chapter 5: limit theorems).
- G. Casella and R. L. Berger, *Statistical Inference* (Chapter 5: properties of a random sample, convergence concepts).
- P. Billingsley, *Probability and Measure* (modes of convergence, Borel-Cantelli, rigorous CLT; supplementary and advanced).
- M. Mitzenmacher and E. Upfal, *Probability and Computing* (Chernoff bounds and applications; supplementary).
