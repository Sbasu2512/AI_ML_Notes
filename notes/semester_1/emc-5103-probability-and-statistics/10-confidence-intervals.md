# Confidence Intervals

*EMC 5103 – Probability and Statistics*

> **Intuition:** A point estimate such as "the average battery life is 72.5 hours" is a single guess and says nothing about how far off it might be. A **confidence interval** adds the missing honesty: "somewhere between 69.3 and 75.7 hours". The $95\%$ does not describe this one interval; it describes the **method**. If you repeated the whole experiment many times and built an interval each time with the same recipe, about $95\%$ of those intervals would catch the true value. Wider intervals are safer but less informative; more data make intervals shorter.

## 1. Point versus Interval Estimation

| | Point estimate | Interval estimate |
|---|---|---|
| Output | one number $\hat\theta$ | a range $(L,U)$ |
| Shows precision? | no | yes (through the width) |
| Example | $\bar x=72.5$ | $(69.3,\ 75.7)$ |

**Definition.** A $100(1-\alpha)\%$ **confidence interval** for $\theta$ is a random interval $(L(X_1,\dots,X_n),\ U(X_1,\dots,X_n))$ such that

$$P_\theta\big(L\le\theta\le U\big)\ \ge\ 1-\alpha\quad\text{for every }\theta.$$

- $1-\alpha$ is the **confidence coefficient** (e.g. $0.95$); $100(1-\alpha)\%$ is the **confidence level**.
- $\alpha$ is the **error probability** ($0.05$ for $95\%$).
- The endpoints $L,U$ are **statistics** (random). The parameter $\theta$ is a fixed constant. Once the data are observed and numbers are plugged in, we have a *realised* interval such as $(69.3,75.7)$.

## 2. Coverage and the Repeated-Sampling Interpretation

The **coverage probability** is the probability, over repeated samples, that the random interval contains the true $\theta$. A procedure with nominal level $95\%$ should have coverage $95\%$.

**Correct interpretation.** "If we were to repeat the sampling and construction many times, about $95\%$ of the intervals so built would contain the true parameter." The probability statement refers to the **procedure** before the data are seen.

**Incorrect interpretation.** "There is a $95\%$ probability that $\mu$ lies in $(69.3,75.7)$." Once the numbers are fixed, the interval either contains the fixed $\mu$ or it does not; there is nothing random left to assign a probability to. The $95\%$ is our confidence in the method, not a probability statement about this particular interval.

```mermaid
flowchart LR
    T["True mu (fixed)"] --- I1["Interval 1: covers"]
    T --- I2["Interval 2: covers"]
    T --- I3["Interval 3: misses"]
    T --- I4["Interval 4: covers"]
    T --- I5["... 95% of all intervals cover"]
```

A picture to hold in mind: a vertical line at $\mu$ with many horizontal intervals (one per repeated sample); the line passes through about $95\%$ of them. The intervals move from sample to sample; the line does not.

**Trade-offs.** Higher confidence means a larger critical value and a wider interval. At a fixed level, a larger sample size gives a narrower interval. No interval can be both $100\%$ confident and informative.

## 3. The Pivotal Quantity Method

A **pivot** is a function of the data *and* the parameter whose distribution does **not** depend on the unknown parameter. Recipe:

1. Find a pivot $Q(\mathbf X;\theta)$ with a known distribution.
2. Choose constants $a,b$ from that distribution with $P(a\le Q\le b)=1-\alpha$.
3. Rearrange the inequality $a\le Q(\mathbf X;\theta)\le b$ into $L(\mathbf X)\le\theta\le U(\mathbf X)$.

```mermaid
flowchart TD
    A["Pivot Q(X; theta)<br/>known distribution"] --> B["P(a <= Q <= b) = 1 - alpha"]
    B --> C["Rearrange for theta"]
    C --> D["L(X) <= theta <= U(X)"]
    D --> E["Plug in data: realised interval"]
```

## 4. Confidence Interval for a Mean

Let $X_1,\dots,X_n$ be a random sample with mean $\mu$.

### 4.1 Known variance (normal population or large $n$)

If $X_i\sim N(\mu,\sigma^2)$ with $\sigma$ **known**, then $\bar X\sim N(\mu,\sigma^2/n)$ and the pivot is

$$Z=\frac{\bar X-\mu}{\sigma/\sqrt n}\sim N(0,1).$$

Let $z_{\alpha/2}$ be the point with area $\alpha/2$ to its right ($z_{0.025}=1.96$). Then

$$P\Big(-z_{\alpha/2}\le\frac{\bar X-\mu}{\sigma/\sqrt n}\le z_{\alpha/2}\Big)=1-\alpha.$$

Multiply through by $\sigma/\sqrt n$ and isolate $\mu$:

$$\boxed{\bar X\ \pm\ z_{\alpha/2}\,\frac{\sigma}{\sqrt n}}$$

**Assumptions:** random (independent) sample; $\sigma$ known; the population is normal, **or** $n$ is large so the CLT (Topic 6) makes $\bar X$ approximately normal (the interval is then approximate).

| Confidence level | $\alpha$ | $z_{\alpha/2}$ |
|---|---|---|
| 90% | 0.10 | 1.645 |
| 95% | 0.05 | 1.960 |
| 99% | 0.01 | 2.576 |

### 4.2 Unknown variance: the $t$ interval

In practice $\sigma$ is unknown and is replaced by the sample standard deviation $S=\sqrt{\frac1{n-1}\sum(X_i-\bar X)^2}$. The extra randomness in $S$ makes the pivot

$$T=\frac{\bar X-\mu}{S/\sqrt n}$$

more spread out than normal. For a **normal** population, $\bar X$ and $S^2$ are independent and $(n-1)S^2/\sigma^2\sim\chi^2_{n-1}$, so

$$T=\frac{Z}{\sqrt{\chi^2_{n-1}/(n-1)}}\sim t_{n-1}\qquad(\text{Student's }t\text{ with }n-1\text{ degrees of freedom}).$$

The $t$ distribution is symmetric and bell-shaped like the normal but with heavier tails, approaching $N(0,1)$ as $n\to\infty$. The interval is

$$\boxed{\bar X\ \pm\ t_{\alpha/2,\,n-1}\,\frac{S}{\sqrt n}}$$

where $t_{\alpha/2,n-1}$ leaves area $\alpha/2$ in the upper tail of $t_{n-1}$.

| df | $t_{0.025}$ (95%) |
|---|---|
| 5 | 2.571 |
| 8 | 2.306 |
| 9 | 2.262 |
| 15 | 2.131 |
| 30 | 2.042 |
| $\infty$ | 1.960 |

**Why not just use $1.96$ with $S$?** For small $n$ the interval would be too narrow and undercover: with $n=10$ and normal data the "$\bar x\pm1.96\,s/\sqrt n$" interval covers only about $91.8\%$, not $95\%$ (simulation: $0.918$). The larger $t$ multiplier compensates for estimating $\sigma$.

**Assumptions for the $t$ interval:** iid sample from a (near) normal population, or $n$ moderately large (rule of thumb $n\ge30$, fewer if the population is symmetric). For heavy skew and small $n$ the interval can undercover.

### 4.3 Which interval?

```mermaid
flowchart TD
    A["Interval for a mean"] --> B{"Is sigma known?"}
    B -- yes --> C["z interval: x-bar +/- z sigma/sqrt(n)<br/>(normal population or large n)"]
    B -- no --> D{"Normal population<br/>or large n?"}
    D -- "normal" --> E["t interval: x-bar +/- t s/sqrt(n), df = n-1"]
    D -- "large n, non-normal" --> F["t (or z) approx by CLT"]
    D -- "small n, non-normal" --> G["non-parametric / bootstrap methods"]
```

## 5. Confidence Interval for a Proportion

Let $X\sim\mathrm{Bin}(n,p)$ and $\hat p=X/n$. By the CLT (de Moivre–Laplace), for large $n$

$$\frac{\hat p-p}{\sqrt{p(1-p)/n}}\approx N(0,1).$$

The standard error depends on the unknown $p$; replacing $p$ by $\hat p$ gives the **Wald interval**:

$$\boxed{\hat p\ \pm\ z_{\alpha/2}\sqrt{\frac{\hat p(1-\hat p)}{n}}}$$

**Conditions:** random sample; $n\hat p\ge10$ and $n(1-\hat p)\ge10$ (rule of thumb for normality).

**Caveat.** The Wald interval can undercover badly for small $n$ or $p$ near $0$ or $1$ (simulated coverage of nominal $95\%$: $0.959$ at $n=20$, $p=0.5$; $0.874$ at $n=20$, $p=0.1$; only $0.634$ at $n=50$, $p=0.02$). *(Supplementary)* The **Wilson** and **Clopper–Pearson** intervals are better in such cases; in data-science practice, use them for rare events (conversion rates, defect rates).

## 6. Margin of Error and Interval Width

For the $z$ interval the **margin of error** (half-width) and **width** are

$$E=z_{\alpha/2}\frac{\sigma}{\sqrt n},\qquad W=2E=2z_{\alpha/2}\frac{\sigma}{\sqrt n}.$$

What controls them:

| Change | Effect on $E$ |
|---|---|
| Higher confidence (larger $z$) | wider |
| Larger $\sigma$ (noisier data) | wider |
| Larger $n$ | narrower, like $1/\sqrt n$ |
| Quadruple $n$ | halves $E$ |

Diminishing returns: halving the margin requires four times the data.

## 7. Sample-Size Determination

Solve $E=z_{\alpha/2}\sigma/\sqrt n$ for $n$ and round **up**:

$$\boxed{n\ \ge\ \Big(\frac{z_{\alpha/2}\,\sigma}{E}\Big)^2}\qquad\text{(mean)}$$

For a proportion, $E=z_{\alpha/2}\sqrt{p(1-p)/n}$ gives

$$\boxed{n\ \ge\ \frac{z_{\alpha/2}^2\,p(1-p)}{E^2}}\qquad\text{(proportion)}$$

Because $p(1-p)\le\frac14$ (maximum at $p=\frac12$), the conservative choice when $p$ is unknown is $n\ge\dfrac{z_{\alpha/2}^2}{4E^2}$.

If $\sigma$ is unknown, use a pilot estimate or prior value. For the mean with unknown $\sigma$, since $t$ depends on $n$, the $z$-based value is used as a first approximation.

## 8. Computation

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(4)
N, n, mu, sg = 200_000, 10, 5, 2
x = rng.normal(mu, sg, (N, n))
m, sd = x.mean(axis=1), x.std(axis=1, ddof=1)
tc = stats.t.ppf(0.975, n - 1)
print((abs(m - mu) < tc * sd / n**0.5).mean())    # t   0.9498
print((abs(m - mu) < 1.96 * sd / n**0.5).mean())  # z,s 0.9184
print((abs(m - mu) < 1.96 * sg / n**0.5).mean())  # z,sigma 0.9504

# Wald coverage for a proportion
for p, k in [(0.5, 20), (0.1, 20), (0.02, 50)]:
    ph = rng.binomial(k, p, N) / k
    se = np.sqrt(ph * (1 - ph) / k)
    print(p, k, (abs(ph - p) <= 1.96 * se).mean())
# 0.5 20 0.9586 / 0.1 20 0.8745 / 0.02 50 0.6337
```

Coverage $0.95$ confirms the $t$ interval; the "$z$ with $s$" interval undercovers ($0.918$); the $z$ interval with the true $\sigma$ also achieves $0.95$.

## Worked Example

**Problem.** A random sample of $n=16$ batteries has mean life $\bar x=72.5$ hours and sample standard deviation $s=6.0$ hours. Lives are approximately normal. (a) Construct a $95\%$ confidence interval for the mean life $\mu$. (b) What would the interval be if $\sigma=6.0$ were known? (c) Construct a $99\%$ interval and compare. (d) How large must $n$ be for a $95\%$ margin of error of $1$ hour (taking $\sigma=6$)? (e) Interpret.

**Given.** $n=16$, $\bar x=72.5$, $s=6.0$; normal population; $\sigma$ unknown in (a).

**Approach.** $\sigma$ unknown with small $n$ and normal data: use the $t$ interval with $n-1=15$ degrees of freedom.

**(a) $95\%$ $t$ interval.** $\alpha=0.05$, $t_{0.025,15}=2.1314$. Standard error: $s/\sqrt n=6.0/4=1.5$. Margin:

$$E=2.1314\times1.5=3.197.$$

$$72.5\pm3.197\ \Rightarrow\ \boxed{(69.30,\ 75.70)}\ \text{hours}.$$

**(b) Known $\sigma=6$.** $z_{0.025}=1.96$, margin $1.96\times1.5=2.94$:

$$(69.56,\ 75.44).$$

It is narrower (width $5.88$ versus $6.39$), because knowing $\sigma$ removes the extra uncertainty that the $t$ multiplier ($2.131$ vs $1.960$) charges.

**(c) $99\%$ interval.** $t_{0.005,15}=2.9467$, margin $=2.9467\times1.5=4.420$:

$$72.5\pm4.42\ \Rightarrow\ (68.08,\ 76.92).$$

Moving from $95\%$ to $99\%$ widened the interval from $6.39$ to $8.84$ hours: more confidence costs precision.

**(d) Sample size.** $E=1$, $z=1.96$, $\sigma=6$:

$$n\ge\Big(\frac{1.96\times6}{1}\Big)^2=138.30\ \Rightarrow\ n=139.$$

(Halving the margin to $0.5$ would need $n\ge553.2\Rightarrow554$: four times as many.) Since $n=139$ is large, $z\approx t$ and this planning value is adequate.

**(e) Interpretation.** We are $95\%$ confident that the true mean battery life lies between $69.3$ and $75.7$ hours, in the sense that the procedure captures the true mean in $95\%$ of repeated samples. It is **not** correct to say there is a $95\%$ probability that $\mu$ is in this particular interval, and it is not a statement that $95\%$ of batteries last between $69.3$ and $75.7$ hours (that would concern individual lives, whose spread is governed by $s=6$, not $s/\sqrt n=1.5$). A common check: the interval does not include $80$, so $80$ is not a plausible mean at this level.

## Common Mistakes

> **Watch Out:** Saying "there is a $95\%$ probability that $\mu$ lies in $(69.3,75.7)$". The parameter is fixed and the realised interval is fixed; either it contains $\mu$ or not. The $95\%$ is the long-run proportion of intervals, from the repeated-sampling procedure, that cover $\mu$. Equally wrong: reading the interval as containing $95\%$ of the observations. The confidence interval concerns the mean, not individual values.

> **Watch Out:** Using the wrong distribution or standard error. If $\sigma$ is unknown and $n$ is small, use $t_{n-1}$, not $z$ (using $z$ with $s$ undercovers, $91.8\%$ for $n=10$). The standard error of the mean is $\sigma/\sqrt n$ (or $s/\sqrt n$), not $\sigma$ or $s$; and for a proportion it is $\sqrt{\hat p(1-\hat p)/n}$. For a $99\%$ interval use $\alpha/2=0.005$ in each tail, not $0.01$.

> **Watch Out:** Not rounding the sample size up, or ignoring conditions. $n=138.3$ must become $139$ (rounding down misses the target margin). The sample-size formulas need $E$ to be the **half-width** (margin), not the full width; and the proportion interval requires $n\hat p\ge10$ and $n(1-\hat p)\ge10$. Also remember that doubling precision costs four times the data.

## Solved Practice Questions

### Q1 (proportion interval and sample size)

In a poll, $420$ of $1000$ randomly chosen voters favour a proposal. (a) Find a $95\%$ confidence interval for the population proportion. (b) How many voters must be polled for a margin of error of $\pm3$ percentage points at $95\%$ confidence, with no prior information about $p$?

**Solution.**

(a) $\hat p=0.42$; check conditions: $n\hat p=420\ge10$, $n(1-\hat p)=580\ge10$. Standard error $\sqrt{\dfrac{0.42\times0.58}{1000}}=0.01561$. Margin $1.96\times0.01561=0.0306$:

$$0.42\pm0.0306\ \Rightarrow\ (0.389,\ 0.451).$$

(b) Worst case $p=\tfrac12$: $n\ge\dfrac{1.96^2\times0.25}{0.03^2}=\dfrac{0.9604}{0.0009}=1067.1\Rightarrow n=1068$. (Check of (a): the margin $3.06\%$ is consistent with $1000\approx n$.)

### Q2 (t versus z for a small sample)

A sample of $n=9$ measurements from a normal population has $\bar x=10$ and $s=3$. (a) Give a $95\%$ $t$ interval. (b) What interval would you get incorrectly by using $z=1.96$, and what is its true coverage? (c) By what factor must $n$ grow to cut the $t$-interval margin roughly in half?

**Solution.**

(a) $t_{0.025,8}=2.306$, $s/\sqrt n=3/3=1$, margin $2.306$: $(7.69,\ 12.31)$.

(b) With $z=1.96$: $(8.04,\ 11.96)$, narrower. Its true coverage is $P(\lvert T_8\rvert<1.96)=0.914$ (from the $t_8$ distribution), not $0.95$: it overstates the precision.

(c) $E\propto t_{\alpha/2,n-1}\,s/\sqrt n$; the $\sqrt n$ term dominates, so quadrupling $n$ (to about $36$) halves the margin (slightly better than half because $t$ also falls: $2.030$ for $35$ df instead of $2.306$, giving $E\approx2.030\times3/6=1.015$).

### Q3 (coverage reasoning)

Ten independent research groups each compute a $95\%$ confidence interval for the same mean from their own independent samples. (a) What is the probability that all ten intervals contain the true mean? (b) That at least one misses? (c) Expected number that cover? (d) Does a single realised interval have a $95\%$ chance of containing $\mu$?

**Solution.**

The cover/miss events are independent Bernoulli trials with $P(\text{cover})=0.95$, so the number covering is $\mathrm{Bin}(10,0.95)$.

(a) $0.95^{10}=0.5987$.

(b) $1-0.5987=0.4013$: with ten groups, it is more likely than not (about 40%) that some group's interval misses; that is expected and not a sign of error.

(c) $E=10(0.95)=9.5$.

(d) No: after the data are collected, each realised interval either contains $\mu$ or does not. The $95\%$ describes the long-run behaviour of the procedure (as in (c)), not the probability for one realised interval.

## Unsolved Practice Set

1. A sample of $n=25$ response times (ms) from a normal population gave $\bar x=240$ and $s=30$. (a) Construct $90\%$ and $99\%$ confidence intervals for the mean and explain why they differ in width. (b) A colleague states "there is a $99\%$ chance that the true mean lies in your $99\%$ interval". Explain precisely why this is wrong and state the correct interpretation. (c) How large a sample is needed for a margin of error of $5$ ms at $95\%$ if $\sigma=30$?

2. In a quality audit, $36$ of $150$ randomly selected components are defective. (a) Verify the conditions and construct a $95\%$ confidence interval for the defect proportion. (b) Determine the sample size needed to estimate the proportion to within $\pm2\%$ with $95\%$ confidence (i) using the audit's $\hat p$ as a planning value and (ii) with no prior information, and comment on the difference.

3. Derive the $100(1-\alpha)\%$ confidence interval for the mean of a normal population with known $\sigma$ from the pivotal quantity, stating what is random and what is fixed. Then show that the width of the interval is proportional to $1/\sqrt n$, and explain with a short simulation plan (no code needed) how you would verify empirically that the interval has $95\%$ coverage.

## One-Page Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Confidence interval | random interval $(L,U)$ with $P(L\le\theta\le U)\ge1-\alpha$ |
| Confidence coefficient | $1-\alpha$ (level $100(1-\alpha)\%$) |
| Coverage probability | long-run proportion of intervals that contain $\theta$ |
| Pivot | function of data and parameter with a parameter-free distribution |
| Margin of error | half-width $E$ of the interval |

### Formulas

| Situation | Interval | Distribution |
|---|---|---|
| Mean, $\sigma$ known | $\bar x\pm z_{\alpha/2}\,\sigma/\sqrt n$ | $N(0,1)$ |
| Mean, $\sigma$ unknown | $\bar x\pm t_{\alpha/2,n-1}\,s/\sqrt n$ | $t_{n-1}$ |
| Proportion | $\hat p\pm z_{\alpha/2}\sqrt{\hat p(1-\hat p)/n}$ | approx $N(0,1)$ |
| Margin of error (mean) | $E=z_{\alpha/2}\sigma/\sqrt n$ | |
| Sample size (mean) | $n\ge(z_{\alpha/2}\sigma/E)^2$ | round up |
| Sample size (proportion) | $n\ge z_{\alpha/2}^2\,p(1-p)/E^2$, worst case $p=\tfrac12$: $z^2/(4E^2)$ | round up |

Critical values: $z_{0.05}=1.645$, $z_{0.025}=1.960$, $z_{0.005}=2.576$; $t_{0.025}$: $8\to2.306$, $15\to2.131$, $30\to2.042$.

### Assumptions

- Random sample, independent observations.
- $z$ interval: $\sigma$ known; normal population or large $n$.
- $t$ interval: unknown $\sigma$; normal population (or moderate/large $n$).
- Proportion: $n\hat p\ge10$ and $n(1-\hat p)\ge10$ (else use Wilson/Clopper–Pearson).

### Behaviour of the interval

- Higher confidence $\Rightarrow$ wider.
- Larger $n$ $\Rightarrow$ narrower (like $1/\sqrt n$); quadruple $n$ to halve the margin.
- Larger $\sigma$ $\Rightarrow$ wider.
- $t$ is wider than $z$ for the same level and approaches it as $n\to\infty$.

### Decision rules and traps

1. $\sigma$ known: $z$. $\sigma$ unknown: $t$ with $n-1$ df.
2. Always round sample size **up**.
3. Interpretation: $95\%$ refers to the **procedure** (repeated sampling), not to the realised interval; it does not describe the spread of individual observations.
4. $z$ with $s$ for small $n$ undercovers ($91.8\%$ at $n=10$).
5. Use standard error, not standard deviation, in the margin: $\sigma/\sqrt n$.

