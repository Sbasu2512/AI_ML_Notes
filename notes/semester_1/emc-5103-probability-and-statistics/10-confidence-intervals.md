# Confidence Intervals

*EMC 5103 – Probability and Statistics*

> **Intuition:** A point estimate such as "the average battery life is 72.5 hours" is a single guess and says nothing about how far off it might be. A **confidence interval** adds the missing honesty: "somewhere between 69.3 and 75.7 hours". The $95\%$ does not describe this one interval; it describes the **method**. If you repeated the whole experiment many times and built an interval each time with the same recipe, about $95\%$ of those intervals would catch the true value. Wider intervals are safer but less informative; more data make intervals shorter.

## 1. Introduction and Overview

**What the topic is about.** Interval estimation: the definition of a confidence interval, confidence level and coverage, the repeated-sampling interpretation (and its common misreading), the pivotal-quantity method, intervals for a mean (known and unknown variance, normal and $t$ distributions) and for a proportion, margin of error and width, and sample-size determination.

**Why it is important.** A point estimate hides its own uncertainty. Reporting an interval quantifies the precision of an estimate and supports decisions ("is the mean life above $70$ hours?"), design of studies ("how many units must be tested?") and honest comparison of models (is a gain in accuracy larger than the noise?).

**The problem it addresses.** How to attach a quantified statement of reliability to an estimate computed from a random sample, without knowing the true parameter.

**Relevance within the subject.** It builds on Topic 6 (CLT, sampling distribution of the mean, standard error), Topic 7 (estimators and their variance) and Topic 9 (asymptotic normality of the MLE, Wald intervals). It leads to Topic 11 (hypothesis tests are the dual of intervals: a value is rejected at level $\alpha$ iff it lies outside the $100(1-\alpha)\%$ interval) and to Topic 12 (statistical reasoning for AI: uncertainty of metrics).

**Prerequisites.** Normal distribution and its quantiles; the sampling distribution $\bar X\sim N(\mu,\sigma^2/n)$; sample variance; the CLT.

**Major components.**

```mermaid
flowchart TD
    T["Confidence intervals"]
    T --> D["Definition, level,<br/>coverage"]
    D --> I["Interpretation:<br/>repeated sampling"]
    T --> P["Pivotal quantity<br/>method"]
    P --> Z["Mean, sigma known<br/>normal z"]
    P --> TT["Mean, sigma unknown<br/>Student t"]
    P --> PR["Proportion<br/>Wald, large n"]
    Z --> M["Margin of error<br/>and width"]
    TT --> M
    PR --> M
    M --> S["Sample size"]
```

*Topic hierarchy. The definition and its interpretation come first, then the pivot method yields the three standard intervals, whose margins of error determine the required sample size.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Point estimate versus interval estimate

**Definition.** A **point estimate** is a single number $\hat\theta$; an **interval estimate** is a range $(L,U)$ computed from the sample that is intended to contain the parameter.

**Intuition.** A point estimate is a dart thrown at a target; an interval is a net around it whose size reflects how unsteady the throw is.

**Purpose and significance.** The interval shows the precision of the estimate through its width, which a point estimate cannot do.

**Detailed explanation.**

| | Point estimate | Interval estimate |
|---|---|---|
| Output | one number $\hat\theta$ | a range $(L,U)$ |
| Shows precision? | no | yes (through the width) |
| Example | $\bar x=72.5$ | $(69.3,\ 75.7)$ |

**Types.** Two-sided intervals $(L,U)$, one-sided bounds $(L,\infty)$ or $(-\infty,U)$, and simultaneous intervals for several parameters (supplementary).

**Formulation.** *Legend:* $\hat\theta$: point estimate; $L,U$: lower and upper endpoints (statistics). *Meaning:* the interval accompanies the estimate with a statement of reliability. *Reasoning:* uses the sampling distribution of the estimator (Topic 6). *Assumptions:* random sample. *Use:* report both. *Example:* $72.5\pm3.2$.

**Short example.** Two surveys both estimate a proportion as $0.42$, one from $100$ people and one from $1000$. Their points agree; their intervals ($\pm0.097$ and $\pm0.031$) differ by a factor of about $3$, showing the different precision.

**Visual representation.**

```mermaid
flowchart LR
    A["Sample data"] --> B["Point estimate<br/>x-bar = 72.5"]
    A --> C["Interval estimate<br/>(69.3, 75.7)"]
    B --> C
```

*The interval is built around the point estimate and adds the amount of uncertainty.*

**Practical relevance.** Metrics reported without an interval (accuracy, conversion rate, mean latency) cannot be compared responsibly.

### 2.2 Confidence interval, confidence level and coefficient

**Definition.** A $100(1-\alpha)\%$ **confidence interval** for $\theta$ is a random interval $(L(X_1,\dots,X_n),\ U(X_1,\dots,X_n))$ such that
$$P_\theta\big(L\le\theta\le U\big)\ \ge\ 1-\alpha\quad\text{for every }\theta.$$
$1-\alpha$ is the **confidence coefficient** (e.g. $0.95$); $100(1-\alpha)\%$ is the **confidence level**; $\alpha$ is the **error probability** ($0.05$ for $95\%$).

**Intuition.** The recipe is designed so that before the data are seen, the random interval captures the parameter with probability $1-\alpha$.

**Purpose and significance.** It fixes the reliability of the *procedure*, independent of the (unknown) true value.

**Detailed explanation.** The endpoints $L,U$ are **statistics** (random). The parameter $\theta$ is a fixed constant. Once the data are observed and numbers are plugged in, we have a *realised* interval such as $(69.3,75.7)$. The inequality "$\ge$" allows for conservative intervals (discrete data); equality holds for continuous pivots.

**Types.** Exact intervals (probability exactly $1-\alpha$, as for a normal mean) and approximate intervals (asymptotic, by the CLT or MLE theory).

**Formulation.** *Legend:* $\alpha$: significance level; $L,U$: endpoint statistics. *Meaning:* coverage guarantee for every $\theta$. *Reasoning:* built from a pivot (Section 2.4). *Assumptions:* model for the data. *Use:* choose $\alpha$ before looking at the data. *Example:* $\alpha=0.05$.

**Short example.** A $90\%$ interval is narrower than a $95\%$ one from the same data; each trades width against the chance of missing the parameter ($10\%$ versus $5\%$).

**Visual representation.**

```mermaid
flowchart LR
    S["Random sample"] --> R["Recipe"]
    R --> I["Random interval (L, U)"]
    I --> C{"theta inside?"}
    C -->|"probability 1 - alpha"| Y["covers"]
    C -->|"probability alpha"| N["misses"]
```

*Before the data are collected, the recipe covers the parameter with probability $1-\alpha$.*

**Practical relevance.** The $95\%$ convention is a default; safety-critical applications use $99\%$ or more at the cost of wider intervals.

### 2.3 Coverage and the repeated-sampling interpretation

**Definition.** The **coverage probability** is the probability, over repeated samples, that the random interval contains the true $\theta$. A procedure with nominal level $95\%$ should have coverage $95\%$.

**Intuition.** Imagine a vertical line at the fixed $\mu$ and many horizontal intervals, one per repeated sample; the line passes through about $95\%$ of them. The intervals move from sample to sample; the line does not.

**Purpose and significance.** It states exactly what the $95\%$ means, and prevents the most common misinterpretation.

**Detailed explanation.** **Correct interpretation:** "If we were to repeat the sampling and construction many times, about $95\%$ of the intervals so built would contain the true parameter." The probability statement refers to the **procedure** before the data are seen. **Incorrect interpretation:** "There is a $95\%$ probability that $\mu$ lies in $(69.3,75.7)$." Once the numbers are fixed, the interval either contains the fixed $\mu$ or it does not; there is nothing random left to assign a probability to. The $95\%$ is our confidence in the method, not a probability statement about this particular interval. It is also not the proportion of observations inside the interval: the interval concerns the mean, not individual values.

*Trade-offs.* Higher confidence means a larger critical value and a wider interval. At a fixed level, a larger sample size gives a narrower interval. No interval can be both $100\%$ confident and informative.

**Types.** Nominal coverage (claimed) versus actual coverage (true); exact, conservative (actual $\ge$ nominal) and liberal (actual $<$ nominal) procedures.

**Formulation.** *Legend:* $C$: the event that the interval covers. *Meaning:* $P(C)=1-\alpha$ before sampling. *Reasoning:* each repetition is an independent Bernoulli trial with success probability $1-\alpha$. *Assumptions:* independent repetitions under the same model. *Use:* checking a procedure by simulation (Section 5.1). *Example:* of $100$ intervals the number covering is $\mathrm{Bin}(100,0.95)$: mean $95$, standard deviation $2.18$ (simulated: $95.00$ and $2.24$).

**Short example.** Ten independent groups each build a $95\%$ interval: the chance that all cover is $0.95^{10}=0.5987$ (Section 5.3), so a miss among ten is likelier than not to occur at least once ($0.4013$) and is no sign of error.

**Visual representation.**

```mermaid
flowchart LR
    T["True mu (fixed)"] --- I1["Interval 1: covers"]
    T --- I2["Interval 2: covers"]
    T --- I3["Interval 3: misses"]
    T --- I4["Interval 4: covers"]
    T --- I5["... 95% of all intervals cover"]
```

*Hold this picture in mind: the parameter is fixed, the intervals vary, and the coverage is the long-run fraction of intervals that include the parameter.*

**Practical relevance.** Coverage is the quantity checked in simulation studies of statistical methods; an interval method that undercovers is misleading.

### 2.4 The pivotal quantity method

**Definition.** A **pivot** is a function of the data *and* the parameter whose distribution does **not** depend on the unknown parameter.

**Intuition.** A pivot is a "standardised error" whose behaviour is known in advance, even though the parameter is not.

**Purpose and significance.** It converts a probability statement about a known distribution into an interval for the unknown parameter.

**Detailed explanation.** Recipe: (1) find a pivot $Q(\mathbf X;\theta)$ with a known distribution; (2) choose constants $a,b$ from that distribution with $P(a\le Q\le b)=1-\alpha$; (3) rearrange the inequality $a\le Q(\mathbf X;\theta)\le b$ into $L(\mathbf X)\le\theta\le U(\mathbf X)$. Standard pivots: $Z=\frac{\bar X-\mu}{\sigma/\sqrt n}\sim N(0,1)$; $T=\frac{\bar X-\mu}{S/\sqrt n}\sim t_{n-1}$; $\frac{(n-1)S^2}{\sigma^2}\sim\chi^2_{n-1}$ (supplementary: interval for a variance).

**Types.** Exact pivots (normal theory), asymptotic pivots (CLT or MLE: $\frac{\hat\theta-\theta}{\widehat{\mathrm{se}}}\approx N(0,1)$), and intervals obtained by inverting tests.

**Formulation.** *Legend:* $Q$: pivot; $a,b$: quantiles; $L,U$: endpoints. *Meaning:* probability statement about $Q$ turned into a statement about $\theta$. *Reasoning:* inequalities are rearranged since $\theta$ appears linearly. *Assumptions:* known distribution of $Q$. *Use:* every interval below. *Example:* Section 2.5.

**Short example.** For $\sigma=2$, $n=25$: $P(-1.96\le(\bar X-\mu)/0.4\le1.96)=0.95$ rearranges to $\bar X-0.784\le\mu\le\bar X+0.784$.

**Visual representation.**

```mermaid
flowchart TD
    A["Pivot Q(X; theta)<br/>known distribution"] --> B["P(a <= Q <= b) = 1 - alpha"]
    B --> C["Rearrange for theta"]
    C --> D["L(X) <= theta <= U(X)"]
    D --> E["Plug in data: realised interval"]
```

*The four steps of the pivotal method.*

**Practical relevance.** The method generalises: any estimator with a known (or asymptotically known) standardised distribution yields an interval.

### 2.5 Interval for a mean with known variance

**Definition.** If $X_i\sim N(\mu,\sigma^2)$ with $\sigma$ **known**, then $\bar X\sim N(\mu,\sigma^2/n)$ and the pivot is $Z=\dfrac{\bar X-\mu}{\sigma/\sqrt n}\sim N(0,1)$.

**Intuition.** The sample mean is within about two standard errors of $\mu$ in $95\%$ of samples, so $\mu$ is within about two standard errors of the sample mean.

**Purpose and significance.** The simplest interval; the template for all others.

**Detailed explanation.** Let $z_{\alpha/2}$ be the point with area $\alpha/2$ to its right ($z_{0.025}=1.96$). Then $P\big(-z_{\alpha/2}\le\frac{\bar X-\mu}{\sigma/\sqrt n}\le z_{\alpha/2}\big)=1-\alpha$. Multiplying through by $\sigma/\sqrt n$ and isolating $\mu$:
$$\boxed{\bar X\ \pm\ z_{\alpha/2}\,\frac{\sigma}{\sqrt n}}$$
**Assumptions:** random (independent) sample; $\sigma$ known; the population is normal, **or** $n$ is large so that the CLT (Topic 6) makes $\bar X$ approximately normal (the interval is then approximate).

| Confidence level | $\alpha$ | $z_{\alpha/2}$ |
|---|---|---|
| 90% | 0.10 | 1.645 |
| 95% | 0.05 | 1.960 |
| 99% | 0.01 | 2.576 |

**Types.** Two-sided (above) and one-sided ($\bar X-z_\alpha\sigma/\sqrt n$, using $z_\alpha$).

**Formulation.** *Legend:* $\bar X$: sample mean; $\sigma$: known population standard deviation; $n$: sample size; $z_{\alpha/2}$: standard normal quantile. *Meaning:* the estimate plus or minus a multiple of its standard error. *Reasoning:* rearranging the pivot. *Assumptions:* above. *Use:* when $\sigma$ is known from a calibrated instrument or long history. *Example:* $\bar x=72.5$, $\sigma=6$, $n=16$: $72.5\pm1.96(1.5)=(69.56,75.44)$.

**Short example.** A scale has known noise $\sigma=0.5$ g; five readings average $10.2$ g: $10.2\pm1.96(0.5/\sqrt5)=10.2\pm0.438$, i.e. $(9.76,10.64)$.

**Visual representation.**

```mermaid
flowchart LR
    A["x-bar"] --> B["minus z * sigma/sqrt(n)"]
    A --> C["plus z * sigma/sqrt(n)"]
    B --> D["Interval (L, U)"]
    C --> D
```

*The interval is symmetric about the estimate, with half-width equal to the critical value times the standard error.*

**Practical relevance.** Used in calibrated measurement settings and in large-sample problems where $\sigma$ can be treated as known.

### 2.6 Interval for a mean with unknown variance: the $t$ distribution

**Definition.** With $\sigma$ unknown, replace it by $S=\sqrt{\frac1{n-1}\sum(X_i-\bar X)^2}$. For a **normal** population the pivot $T=\dfrac{\bar X-\mu}{S/\sqrt n}\sim t_{n-1}$ (Student's $t$ with $n-1$ degrees of freedom).

**Intuition.** Estimating $\sigma$ adds extra uncertainty, so the pivot is more spread out than the normal; the $t$ distribution has heavier tails to account for it.

**Purpose and significance.** It is the correct interval in the usual situation where $\sigma$ is unknown and the sample is small.

**Detailed explanation.** For a normal population, $\bar X$ and $S^2$ are independent and $(n-1)S^2/\sigma^2\sim\chi^2_{n-1}$, so $T=\dfrac{Z}{\sqrt{\chi^2_{n-1}/(n-1)}}\sim t_{n-1}$. The $t$ distribution is symmetric and bell-shaped like the normal but with heavier tails, approaching $N(0,1)$ as $n\to\infty$. The interval is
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

*Why not just use $1.96$ with $S$?* For small $n$ the interval would be too narrow and undercover: with $n=10$ and normal data the "$\bar x\pm1.96\,s/\sqrt n$" interval covers only about $91.9\%$, not $95\%$ (Section 5.1: $0.9186$). The larger $t$ multiplier compensates for estimating $\sigma$.

**Assumptions for the $t$ interval:** iid sample from a (near) normal population, or $n$ moderately large (rule of thumb $n\ge30$, fewer if the population is symmetric). For heavy skew and small $n$ the interval can undercover (Section 5.1: $0.9015$ at $n=10$ for an exponential parent).

**Types.** Which interval to use:

```mermaid
flowchart TD
    A["Interval for a mean"] --> B{"Is sigma known?"}
    B -- yes --> C["z interval: x-bar +/- z sigma/sqrt(n)<br/>(normal population or large n)"]
    B -- no --> D{"Normal population<br/>or large n?"}
    D -- "normal" --> E["t interval: x-bar +/- t s/sqrt(n), df = n-1"]
    D -- "large n, non-normal" --> F["t (or z) approx by CLT"]
    D -- "small n, non-normal" --> G["non-parametric / bootstrap methods"]
```

**Formulation.** *Legend:* $S$: sample standard deviation; $t_{\alpha/2,n-1}$: $t$ quantile; $n-1$: degrees of freedom. *Meaning:* estimate plus or minus a $t$-multiple of the estimated standard error. *Reasoning:* $T$ is a pivot with a $t_{n-1}$ law. *Assumptions:* normal data (exact) or large $n$ (approximate). *Use:* the default for means. *Example:* $n=16$, $\bar x=72.5$, $s=6$: $72.5\pm2.131(1.5)=(69.30,75.70)$.

**Short example.** $n=9$, $\bar x=10$, $s=3$: $t_{0.025,8}=2.306$ and the interval is $(7.69,12.31)$, wider than the (wrong) $z$-interval $(8.04,11.96)$.

**Visual representation.** The comparison of the three recipes (coverage of a nominal $95\%$ interval for a normal mean, Section 5.1):

| $n$ | $t$ interval | $z$ with $s$ | $z$ with true $\sigma$ |
|---|---|---|---|
| 5 | 0.9505 | 0.8785 | 0.9503 |
| 10 | 0.9498 | 0.9186 | 0.9500 |
| 30 | 0.9505 | 0.9413 | 0.9507 |
| 100 | 0.9507 | 0.9481 | 0.9508 |

*Only the $t$ recipe holds its nominal level at every $n$; substituting $s$ into the $z$ recipe undercovers, badly for small $n$.*

**Practical relevance.** The $t$ interval is the default in A/B tests of means, benchmarking and measurement systems analysis.

### 2.7 Interval for a proportion

**Definition.** Let $X\sim\mathrm{Bin}(n,p)$ and $\hat p=X/n$. The **Wald interval** is
$$\boxed{\hat p\ \pm\ z_{\alpha/2}\sqrt{\frac{\hat p(1-\hat p)}{n}}}$$

**Intuition.** A proportion is a mean of $0/1$ variables; the CLT makes it approximately normal, and the unknown standard error is estimated by plugging in $\hat p$.

**Purpose and significance.** Polling, conversion rates, defect rates and classifier accuracy are all proportions.

**Detailed explanation.** By the CLT (de Moivre-Laplace), for large $n$, $\dfrac{\hat p-p}{\sqrt{p(1-p)/n}}\approx N(0,1)$. The standard error depends on the unknown $p$; replacing $p$ by $\hat p$ gives the Wald interval. **Conditions:** random sample; $n\hat p\ge10$ and $n(1-\hat p)\ge10$. **Caveat.** The Wald interval can undercover badly for small $n$ or $p$ near $0$ or $1$ (Section 5.2: coverage $0.9593$ at $n=20$, $p=0.5$; $0.8747$ at $n=20$, $p=0.1$; only $0.6358$ at $n=50$, $p=0.02$).

**Types.** *(Supplementary)* The **Wilson** interval (coverage $0.9208$ at $n=50$, $p=0.02$) and the **Clopper-Pearson** exact interval (conservative: $0.9822$) are better in such cases; in data-science practice, use them for rare events (conversion rates, defect rates).

**Formulation.** *Legend:* $\hat p$: sample proportion; $n$: number of trials. *Meaning:* estimate plus or minus a multiple of the estimated standard error. *Reasoning:* normal approximation to the binomial. *Assumptions:* above. *Use:* large-sample proportions. *Example:* $420$ of $1000$: $0.42\pm1.96(0.01561)=(0.389,0.451)$.

**Short example.** With one defective unit in $20$ the Wald interval is $(-0.0455,0.1455)$ (impossible negative limit), the Wilson interval is $(0.0089,0.2361)$ and the exact interval $(0.0013,0.2487)$ (Section 5.2).

**Visual representation.**

```mermaid
flowchart TD
    A["Proportion data: k successes in n"] --> B{"n p-hat >= 10 and<br/>n (1 - p-hat) >= 10 ?"}
    B -- yes --> C["Wald interval<br/>acceptable"]
    B -- no --> D["Use Wilson or<br/>Clopper-Pearson"]
```

*Choice of method for a proportion: the Wald interval needs enough successes and failures.*

**Practical relevance.** Conversion rates and defect rates are often small, which is exactly where the Wald interval fails.

### 2.8 Margin of error and interval width

**Definition.** For the $z$ interval the **margin of error** (half-width) and **width** are
$$E=z_{\alpha/2}\frac{\sigma}{\sqrt n},\qquad W=2E=2z_{\alpha/2}\frac{\sigma}{\sqrt n}.$$

**Intuition.** The margin of error is the largest typical distance between the estimate and the truth at the stated confidence.

**Purpose and significance.** It is the quantity one specifies when planning a study and the number reported in polls.

**Detailed explanation.** What controls it:

| Change | Effect on $E$ |
|---|---|
| Higher confidence (larger $z$) | wider |
| Larger $\sigma$ (noisier data) | wider |
| Larger $n$ | narrower, like $1/\sqrt n$ |
| Quadruple $n$ | halves $E$ |

Diminishing returns: halving the margin requires four times the data. For $\sigma=6$ the widths are $4.935,\ 5.880,\ 7.727$ at confidence $0.90,\ 0.95,\ 0.99$ for $n=16$, and exactly half of these for $n=64$ (Section 5.3).

**Types.** Absolute margin, relative margin ($E/\bar x$), margin for proportions ($\pm3$ percentage points).

**Formulation.** *Legend:* $E$: half-width; $W$: full width. *Meaning:* precision of the estimate. *Reasoning:* critical value times standard error. *Assumptions:* as for the interval. *Use:* planning. *Example:* $E=1.96\times1.5=2.94$.

**Short example.** Going from $n=16$ to $n=64$ ($\sigma=6$, $95\%$) reduces the width from $5.88$ to $2.94$.

**Visual representation.**

```mermaid
flowchart LR
    C["Confidence level up"] --> W["Width up"]
    S["Sigma up"] --> W
    N["n up"] --> N2["Width down (1 / sqrt n)"]
```

*Three levers: confidence and noise widen the interval, sample size narrows it.*

**Practical relevance.** Polls quote "margin of error $\pm3$ points": that is $E$ for a $95\%$ interval with $n\approx1068$.

### 2.9 Sample-size determination

**Definition.** Solve $E=z_{\alpha/2}\sigma/\sqrt n$ for $n$ and round **up**:
$$\boxed{n\ \ge\ \Big(\frac{z_{\alpha/2}\,\sigma}{E}\Big)^2}\qquad\text{(mean)}$$
For a proportion, $E=z_{\alpha/2}\sqrt{p(1-p)/n}$ gives
$$\boxed{n\ \ge\ \frac{z_{\alpha/2}^2\,p(1-p)}{E^2}}\qquad\text{(proportion)}$$

**Intuition.** Precision costs data: required $n$ grows with the square of the noise-to-margin ratio.

**Purpose and significance.** It tells how many observations to collect before the study, by turning a target precision into a number.

**Detailed explanation.** Because $p(1-p)\le\frac14$ (maximum at $p=\frac12$), the conservative choice when $p$ is unknown is $n\ge\dfrac{z_{\alpha/2}^2}{4E^2}$. If $\sigma$ is unknown, use a pilot estimate or prior value. For the mean with unknown $\sigma$, since $t$ depends on $n$, the $z$-based value is used as a first approximation.

**Types.** For a mean, for a proportion with a planning value, and for a proportion in the worst case.

**Formulation.** *Legend:* $E$: desired half-width; $\sigma$ or $p$: planning values. *Meaning:* the smallest $n$ achieving the margin. *Reasoning:* algebra on the margin formula. *Assumptions:* normal or large-sample approximation. *Use:* round up always. *Example:* $\sigma=6$, $E=1$: $n\ge138.3\Rightarrow139$.

**Short example.** A poll with $E=0.03$ at $95\%$ and no prior knowledge needs $n\ge\frac{1.96^2\times0.25}{0.03^2}=1067.1\Rightarrow1068$.

**Visual representation.**

```mermaid
flowchart LR
    A["Target margin E,<br/>confidence level"] --> B["z quantile, planning sigma or p"]
    B --> C["n >= (z sigma / E)^2"]
    C --> D["Round up"]
```

*From specification to sample size.*

**Practical relevance.** Experiment planning, survey design, number of test units in reliability studies.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why the $t$ distribution appears

The pivot $T=\frac{\bar X-\mu}{S/\sqrt n}$ equals $Z/\sqrt{V/(n-1)}$ with $Z\sim N(0,1)$ and $V=(n-1)S^2/\sigma^2\sim\chi^2_{n-1}$ independent of $Z$ (independence of $\bar X$ and $S^2$ holds only for normal data). The random denominator $\sqrt{V/(n-1)}$ is sometimes below $1$ (inflating $T$), so large values of $\lvert T\rvert$ are more probable than for a normal: heavier tails. As $n\to\infty$, $S\to\sigma$ and the $t$ law tends to the standard normal.

### 3.2 What can go wrong: assumptions and robustness

The $t$ interval is exact only for normal data. For a skewed parent and small $n$ it undercovers: for an exponential parent with mean $1$ the coverage of the nominal $95\%$ interval is $0.8813$ at $n=5$, $0.9015$ at $n=10$, $0.9279$ at $n=30$ and $0.9421$ at $n=100$ (Section 5.1). The CLT repairs the interval only slowly for skewed data. Independence is the other critical assumption: correlated observations make the true standard error larger than $s/\sqrt n$ and the interval too narrow.

### 3.3 Intervals and tests are two views of the same thing

A value $\mu_0$ lies inside the $100(1-\alpha)\%$ interval exactly when a test of $H_0:\mu=\mu_0$ at level $\alpha$ does not reject (Topic 11). The interval is therefore the set of parameter values compatible with the data at that level; checking whether $80$ lies in $(69.3,75.7)$ is the same as testing $\mu=80$.

### 3.4 Choosing among the procedures

| Situation | Procedure |
|---|---|
| Normal data, $\sigma$ known | $z$ interval |
| Normal data, $\sigma$ unknown | $t$ interval |
| Large $n$, non-normal | $t$ or $z$ by the CLT |
| Proportion, large counts | Wald |
| Proportion, small counts or rare | Wilson, Clopper-Pearson |
| Small $n$, skewed | bootstrap or non-parametric |

**Assumptions and boundary cases.** All intervals assume random sampling from the population of interest and a correctly specified model. They quantify *sampling* uncertainty only; bias from the measurement process or non-random sampling is not captured.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Derivation of the $z$ interval

Start from $P\big(-z_{\alpha/2}\le Z\le z_{\alpha/2}\big)=1-\alpha$ with $Z=\frac{\bar X-\mu}{\sigma/\sqrt n}$.

1. Multiply by $\sigma/\sqrt n>0$: $-z_{\alpha/2}\frac{\sigma}{\sqrt n}\le\bar X-\mu\le z_{\alpha/2}\frac{\sigma}{\sqrt n}$.
2. Subtract $\bar X$: $-\bar X-z_{\alpha/2}\frac{\sigma}{\sqrt n}\le-\mu\le-\bar X+z_{\alpha/2}\frac{\sigma}{\sqrt n}$.
3. Multiply by $-1$ (reverses the inequalities): $\bar X-z_{\alpha/2}\frac{\sigma}{\sqrt n}\le\mu\le\bar X+z_{\alpha/2}\frac{\sigma}{\sqrt n}$.

The interval has width $2z_{\alpha/2}\sigma/\sqrt n$, inversely proportional to $\sqrt n$. **Worked example:** $\sigma=6$, $n=16$, $95\%$: $2(1.96)(1.5)=5.88$.

### 4.2 Distribution of the $t$ pivot

Given normal data: (i) $\bar X\sim N(\mu,\sigma^2/n)$; (ii) $V=(n-1)S^2/\sigma^2\sim\chi^2_{n-1}$; (iii) $\bar X$ and $S^2$ independent. Then
$$T=\frac{(\bar X-\mu)/(\sigma/\sqrt n)}{\sqrt{V/(n-1)}}=\frac{Z}{\sqrt{V/(n-1)}}\sim t_{n-1},$$
the definition of the $t$ distribution. The same rearrangement as in Section 4.1 yields $\bar X\pm t_{\alpha/2,n-1}S/\sqrt n$.

### 4.3 Wald interval for a proportion

Write $\hat p=\bar X$ for $X_i\sim\mathrm{Bernoulli}(p)$: $E[\hat p]=p$, $\mathrm{Var}(\hat p)=p(1-p)/n$. By the CLT $\frac{\hat p-p}{\sqrt{p(1-p)/n}}\approx N(0,1)$. Replacing $p$ by $\hat p$ in the denominator (Slutsky's theorem: $\hat p\to p$ in probability, the ratio keeps the same limit law) gives the pivot and hence the interval. *Wilson interval (supplementary):* solving $\lvert\hat p-p\rvert\le z\sqrt{p(1-p)/n}$ for $p$ (a quadratic) instead of plugging in $\hat p$ gives centre $\frac{\hat p+z^2/(2n)}{1+z^2/n}$ and avoids the impossible limits of the Wald interval.

### 4.4 Sample size

From $E=z\sigma/\sqrt n$: $\sqrt n=z\sigma/E$, so $n=(z\sigma/E)^2$; rounding up guarantees the margin is *at most* $E$. For a proportion maximise $p(1-p)$: with $f(p)=p-p^2$, $f'(p)=1-2p=0\Rightarrow p=\frac12$, $f=\frac14$. **Worked example:** $E=0.03$, $z=1.96$: $n\ge\frac{3.8416\times0.25}{0.0009}=1067.1$.

### 4.5 Coverage as a binomial count

If $K$ independent intervals each cover with probability $1-\alpha$, $K\sim\mathrm{Bin}(K_{\text{total}},1-\alpha)$. For $100$ intervals at $95\%$: mean $95$, variance $100(0.95)(0.05)=4.75$, standard deviation $2.18$. The count therefore fluctuates by a few units around $95$ even for a perfect method; Section 5.1 reports $95.00\pm2.24$ with a minimum of $85$ and a maximum of $100$ in $2000$ repetitions.

---

## 5. Executable Models (Python)

### 5.1 Coverage simulation for the mean

**Pseudocode.**

```text
for each n: simulate N samples from N(mu, sigma^2)
    t interval:   xbar +/- t(0.975, n-1) s / sqrt(n)
    z with s:     xbar +/- 1.96 s / sqrt(n)
    z with sigma: xbar +/- 1.96 sigma / sqrt(n)
    coverage <- fraction of intervals containing mu
repeat: 2000 batches of 100 intervals; count covering per batch
skewed parent: same t interval, exponential data
```

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(4)
N, mu, sg = 200_000, 5.0, 2.0

# Coverage of three interval recipes for a normal mean
print("   n   t-interval  z with s  z with sigma")
for n in (5, 10, 30, 100):
    x = rng.normal(mu, sg, (N, n))
    m, sd = x.mean(axis=1), x.std(axis=1, ddof=1)
    tc = stats.t.ppf(0.975, n - 1)
    ct = (abs(m - mu) < tc * sd / n**0.5).mean()
    cz = (abs(m - mu) < 1.96 * sd / n**0.5).mean()
    cs = (abs(m - mu) < 1.96 * sg / n**0.5).mean()
    print("%4d     %.4f     %.4f     %.4f" % (n, ct, cz, cs))
print("exact coverage of z with s at n=9: %.4f"
      % (2 * stats.t.cdf(1.96, 8) - 1))

# Repeated sampling: how many of 100 intervals cover mu?
cnt = []
for _ in range(2000):
    x = rng.normal(mu, sg, (100, 10))
    m, sd = x.mean(axis=1), x.std(axis=1, ddof=1)
    tc = stats.t.ppf(0.975, 9)
    cnt.append((abs(m - mu) < tc * sd / 10**0.5).sum())
cnt = np.array(cnt)
print("covering out of 100: mean %.2f sd %.2f min %d max %d"
      % (cnt.mean(), cnt.std(), cnt.min(), cnt.max()))

# Skewed parent, small n: coverage of the t interval (Exp, mean 1)
for n in (5, 10, 30, 100):
    x = rng.exponential(1.0, (N, n))
    m, sd = x.mean(axis=1), x.std(axis=1, ddof=1)
    tc = stats.t.ppf(0.975, n - 1)
    c = (abs(m - 1) < tc * sd / n**0.5).mean()
    print("exponential parent n=%3d coverage %.4f" % (n, c))
```

*Output:*

```text
   n   t-interval  z with s  z with sigma
   5     0.9505     0.8785     0.9503
  10     0.9498     0.9186     0.9500
  30     0.9505     0.9413     0.9507
 100     0.9507     0.9481     0.9508
exact coverage of z with s at n=9: 0.9143
covering out of 100: mean 95.00 sd 2.24 min 85 max 100
exponential parent n=  5 coverage 0.8813
exponential parent n= 10 coverage 0.9015
exponential parent n= 30 coverage 0.9279
exponential parent n=100 coverage 0.9421
```

**Reading the output.** The $t$ interval covers $0.9505,\ 0.9498,\ 0.9505,\ 0.9507$ for $n=5,10,30,100$: it holds its nominal $95\%$. The "$z$ with $s$" interval covers only $0.8785$ at $n=5$ and $0.9186$ at $n=10$, approaching $0.95$ slowly ($0.9481$ at $n=100$); the exact figure at $n=9$ is $0.9143$. The "$z$ with $\sigma$" interval is also exact. Among batches of $100$ $t$ intervals the number covering averages $95.00$ with standard deviation $2.24$ (binomial theory $2.18$), ranging from $85$ to $100$. For the skewed exponential parent the $t$ interval undercovers at small $n$ ($0.8813$ at $n=5$) and needs a few dozen observations to get close to $0.95$.

**Complexity.** $O(Nn)$ per row. **Edge cases:** the sample standard deviation uses `ddof=1`; with `ddof=0` the intervals would be too narrow.

### 5.2 Coverage of proportion intervals

**Pseudocode.**

```text
k <- Binomial(n, p) counts; phat <- k / n
Wald:   phat +/- z sqrt(phat (1 - phat) / n)
Wilson: centre (phat + z^2/2n) / (1 + z^2/n), half-width
        z sqrt(phat(1-phat)/n + z^2/4n^2) / (1 + z^2/n)
Exact (Clopper-Pearson): beta quantiles of k and n - k + 1
coverage <- fraction of intervals containing p; also one data set
```

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(8)
N, z = 200_000, 1.96

def wald(k, n):
    p = k / n
    h = z * np.sqrt(p * (1 - p) / n)
    return p - h, p + h

def wilson(k, n):
    p = k / n
    d = 1 + z**2 / n
    c = (p + z**2 / (2 * n)) / d
    h = z * np.sqrt(p * (1 - p) / n + z**2 / (4 * n**2)) / d
    return c - h, c + h

def exact(k, n):
    lo = np.where(k == 0, 0.0, stats.beta.ppf(0.025, k, n - k + 1))
    hi = np.where(k == n, 1.0, stats.beta.ppf(0.975, k + 1, n - k))
    return lo, hi

print("   n     p    wald  wilson   exact   (coverage of 95%)")
for n, p in ((20, 0.5), (20, 0.1), (50, 0.02), (400, 0.3)):
    k = rng.binomial(n, p, N)
    out = []
    for f in (wald, wilson, exact):
        lo, hi = f(k, n)
        out.append(((lo <= p) & (p <= hi)).mean())
    print("%4d  %.2f  %.4f  %.4f  %.4f" % ((n, p) + tuple(out)))

# One data set: 1 defective in 20 units
k, n = np.array([1]), 20
for f in (wald, wilson, exact):
    lo, hi = f(k, n)
    print("%-6s (%.4f, %.4f)" % (f.__name__, lo[0], hi[0]))
```

*Output:*

```text
   n     p    wald  wilson   exact   (coverage of 95%)
  20  0.50  0.9593  0.9593  0.9593
  20  0.10  0.8747  0.9570  0.9887
  50  0.02  0.6358  0.9208  0.9822
 400  0.30  0.9500  0.9437  0.9564
wald   (-0.0455, 0.1455)
wilson (0.0089, 0.2361)
exact  (0.0013, 0.2487)
```

**Reading the output.** At $n=20$, $p=0.5$ all three methods cover $0.9593$ (conservative from discreteness). At $p=0.1$ the Wald interval drops to $0.8747$ while Wilson ($0.9570$) and exact ($0.9887$) hold up. For a rare event ($n=50$, $p=0.02$) the Wald interval covers only $0.6358$, Wilson $0.9208$ and exact $0.9822$ (conservative). For large counts ($n=400$, $p=0.3$) all agree near $0.95$. For one defective in $20$ units the Wald interval has an impossible negative lower limit $(-0.0455,0.1455)$, while Wilson gives $(0.0089,0.2361)$ and the exact interval $(0.0013,0.2487)$.

**Complexity.** $O(N)$ per method. **Edge cases:** at $k=0$ the Wald interval collapses to a point; the exact limits are $0$ and $1$ at $k=0$ and $k=n$, handled explicitly.

### 5.3 Worked-example numbers and the effect of confidence and $n$

**Pseudocode.**

```text
battery: se <- s / sqrt(n); xbar +/- t se (95 and 99 percent)
sample sizes: ceil((1.96 sigma / E)^2); poll: ceil(z^2 / (4 E^2))
poll interval: 420 of 1000
n = 9 sample: t interval and margin at n = 36
ten independent intervals: binomial(10, 0.95)
width of z interval for confidence 0.90, 0.95, 0.99 at n = 16, 64
```

```python
import numpy as np
from scipy import stats

# Battery example: n = 16, xbar = 72.5, s = 6
n, xb, s = 16, 72.5, 6.0
se = s / n**0.5
for conf in (0.95, 0.99):
    t = stats.t.ppf(1 - (1 - conf) / 2, n - 1)
    print("t %.0f%%: t=%.4f E=%.3f (%.2f, %.2f)"
          % (conf * 100, t, t * se, xb - t * se, xb + t * se))
print("z 95%%, sigma known: (%.2f, %.2f)"
      % (xb - 1.96 * se, xb + 1.96 * se))

# Sample sizes for the mean and for a proportion
need = lambda e: np.ceil((1.96 * 6 / e) ** 2)
print("n for E=1: %d  E=0.5: %d" % (need(1), need(0.5)))
print("poll n (worst case, 3 points): %d"
      % np.ceil(1.96**2 * 0.25 / 0.03**2))

# Poll: 420 of 1000
p, m = 0.42, 1000
h = 1.96 * np.sqrt(p * (1 - p) / m)
print("poll interval (%.4f, %.4f) margin %.4f" % (p - h, p + h, h))

# Small sample n = 9, xbar = 10, s = 3
t8 = stats.t.ppf(0.975, 8)
print("t8 %.3f  interval (%.2f, %.2f)"
      % (t8, 10 - t8, 10 + t8))
print("n=36 margin %.3f  n=9 margin %.3f"
      % (stats.t.ppf(0.975, 35) * 3 / 6, t8 * 3 / 3))

# Ten independent 95 percent intervals
pr = stats.binom(10, 0.95)
print("all cover %.4f  at least one misses %.4f  mean %.1f"
      % (pr.pmf(10), 1 - pr.pmf(10), pr.mean()))

# Width versus confidence level and n (sigma = 6)
for conf in (0.90, 0.95, 0.99):
    zc = stats.norm.ppf(1 - (1 - conf) / 2)
    print("conf %.2f z %.3f  width(n=16) %.3f  width(n=64) %.3f"
          % (conf, zc, 2 * zc * 6 / 4, 2 * zc * 6 / 8))
```

*Output:*

```text
t 95%: t=2.1314 E=3.197 (69.30, 75.70)
t 99%: t=2.9467 E=4.420 (68.08, 76.92)
z 95%, sigma known: (69.56, 75.44)
n for E=1: 139  E=0.5: 554
poll n (worst case, 3 points): 1068
poll interval (0.3894, 0.4506) margin 0.0306
t8 2.306  interval (7.69, 12.31)
n=36 margin 1.015  n=9 margin 2.306
all cover 0.5987  at least one misses 0.4013  mean 9.5
conf 0.90 z 1.645  width(n=16) 4.935  width(n=64) 2.467
conf 0.95 z 1.960  width(n=16) 5.880  width(n=64) 2.940
conf 0.99 z 2.576  width(n=16) 7.727  width(n=64) 3.864
```

**Reading the output.** The battery intervals are $(69.30,75.70)$ at $95\%$ and $(68.08,76.92)$ at $99\%$, against $(69.56,75.44)$ when $\sigma=6$ is known. The sample sizes are $139$ for $E=1$ and $554$ for $E=0.5$ (four times as many), and $1068$ for the poll. The poll interval $(0.3894,0.4506)$ has margin $0.0306$. The $n=9$ example gives $(7.69,12.31)$, and quadrupling to $n=36$ gives margin $1.015$ against $2.306$. Ten independent $95\%$ intervals all cover with probability $0.5987$ and some interval misses with probability $0.4013$. The widths scale with $z$ ($4.935,\ 5.880,\ 7.727$ at $n=16$) and halve when $n$ goes from $16$ to $64$.

**Complexity.** $O(1)$. **Edge cases:** `np.ceil` is essential, rounding down would fail the margin requirement; `stats.t.ppf` needs the correct degrees of freedom $n-1$.

---

## 6. Worked Examples and Problem Solving

### 6.1 Battery life: $t$ interval, known-$\sigma$ comparison, sample size

**Problem.** A random sample of $n=16$ batteries has mean life $\bar x=72.5$ hours and sample standard deviation $s=6.0$ hours. Lives are approximately normal. (a) Construct a $95\%$ confidence interval for the mean life $\mu$. (b) What would the interval be if $\sigma=6.0$ were known? (c) Construct a $99\%$ interval and compare. (d) How large must $n$ be for a $95\%$ margin of error of $1$ hour (taking $\sigma=6$)? (e) Interpret.

**Given.** $n=16$, $\bar x=72.5$, $s=6.0$; normal population; $\sigma$ unknown in (a).

**Approach.** $\sigma$ unknown with small $n$ and normal data: use the $t$ interval with $n-1=15$ degrees of freedom.

**(a) $95\%$ $t$ interval.** $\alpha=0.05$, $t_{0.025,15}=2.1314$. Standard error: $s/\sqrt n=6.0/4=1.5$. Margin $E=2.1314\times1.5=3.197$.
$$72.5\pm3.197\ \Rightarrow\ \boxed{(69.30,\ 75.70)}\ \text{hours}.$$

**(b) Known $\sigma=6$.** $z_{0.025}=1.96$, margin $1.96\times1.5=2.94$: $(69.56,\ 75.44)$. It is narrower (width $5.88$ versus $6.39$), because knowing $\sigma$ removes the extra uncertainty that the $t$ multiplier ($2.131$ vs $1.960$) charges.

**(c) $99\%$ interval.** $t_{0.005,15}=2.9467$, margin $=2.9467\times1.5=4.420$: $(68.08,\ 76.92)$. Moving from $95\%$ to $99\%$ widened the interval from $6.39$ to $8.84$ hours: more confidence costs precision.

**(d) Sample size.** $E=1$, $z=1.96$, $\sigma=6$: $n\ge\Big(\frac{1.96\times6}{1}\Big)^2=138.30\Rightarrow n=139$. (Halving the margin to $0.5$ would need $n\ge553.2\Rightarrow554$: four times as many.) Since $n=139$ is large, $z\approx t$ and this planning value is adequate.

**(e) Interpretation.** We are $95\%$ confident that the true mean battery life lies between $69.3$ and $75.7$ hours, in the sense that the procedure captures the true mean in $95\%$ of repeated samples. It is **not** correct to say there is a $95\%$ probability that $\mu$ is in this particular interval, and it is not a statement that $95\%$ of batteries last between $69.3$ and $75.7$ hours (that would concern individual lives, whose spread is governed by $s=6$, not $s/\sqrt n=1.5$). A common check: the interval does not include $80$, so $80$ is not a plausible mean at this level. Section 5.3 reproduces all numbers.

### 6.2 Poll: interval and the cost of precision

**Problem.** In a poll, $420$ of $1000$ voters favour a proposal. How does the margin of error change if the sample is $4000$ voters with the same proportion, and what sample size would give a margin of $\pm1$ point?

**Approach.** Wald interval with $\hat p=0.42$; margin $E=z\sqrt{\hat p(1-\hat p)/n}$.

**Step 1.** $n=1000$: $E=0.0306$ (Section 5.3). $n=4000$: $\mathrm{SE}=\sqrt{0.2436/4000}=0.00780$, $E=1.96\times0.00780=0.0153$: half the margin for four times the data.

**Step 2.** For $E=0.01$ and the planning value $\hat p=0.42$: $n\ge\frac{1.96^2(0.42)(0.58)}{0.01^2}=\frac{0.9359}{0.0001}=9359$ (planning with $\hat p$) or $9604$ (worst case $p=\frac12$).

**Interpretation.** Precision is expensive: moving from $\pm3$ to $\pm1$ points needs about nine times the sample. Polling firms therefore settle for about $\pm3$ points.

### 6.3 Small sample and the $z$ versus $t$ trap

**Problem.** Five measurements of a voltage give $\bar x=3.24$ V and $s=0.08$ V (normal errors). Give a $95\%$ interval, and the interval one would wrongly obtain with $z=1.96$.

**Step 1.** $\mathrm{SE}=0.08/\sqrt5=0.03578$. $t_{0.025,4}=2.776$, $E=2.776\times0.03578=0.0993$: $(3.141,\ 3.339)$.

**Step 2.** With $z=1.96$: $E=0.0701$: $(3.170,\ 3.310)$, about $29\%$ too narrow.

**Interpretation.** Its true coverage is only about $88\%$ (Section 5.1: $0.8785$ at $n=5$). With very few observations the $t$ multiplier is essential.

---

## 7. Comparative Analysis

### 7.1 $z$ versus $t$ intervals

| | $z$ interval | $t$ interval |
|---|---|---|
| $\sigma$ | known | estimated by $s$ |
| Pivot law | $N(0,1)$ | $t_{n-1}$ |
| Multiplier at $95\%$ | $1.960$ | $2.306$ ($n=9$), $2.131$ ($n=16$), $2.042$ ($n=31$) |
| Width | narrower | wider (compensates for estimating $\sigma$) |
| Normality needed | normal or large $n$ | normal or moderate $n$ |
| Coverage with correct use | $0.95$ | $0.95$ |

### 7.2 Interval methods for a proportion

| | Wald | Wilson | Clopper-Pearson |
|---|---|---|---|
| Formula | $\hat p\pm z\sqrt{\hat p(1-\hat p)/n}$ | centre shrunk toward $\frac12$ | beta quantiles |
| Coverage, large counts | $\approx0.95$ | $\approx0.95$ | $\ge0.95$ |
| Coverage, rare events | poor ($0.636$) | good ($0.921$) | conservative ($0.982$) |
| Limits inside $[0,1]$ | not always | yes | yes |
| Use | quick large-sample | recommended default | guarantee required |

### 7.3 Effect of design choices on the width

| Change | Effect on width |
|---|---|
| confidence $90\%\to95\%\to99\%$ | $\times1.19,\ \times1.31$ (ratios of $z$) |
| $n\times4$ | $\times\tfrac12$ |
| $\sigma\times2$ | $\times2$ |
| known $\to$ unknown $\sigma$ | wider by $t/z$ |

### 7.4 Confidence interval versus related concepts

| | Confidence interval | Prediction interval | Credible interval (Bayesian) |
|---|---|---|---|
| Concerns | a parameter | a future observation | a parameter |
| Width shrinks with $n$ | to $0$ | to a constant (population spread) | to $0$ |
| Interpretation | frequency of the procedure | covers a new value $95\%$ of the time | posterior probability $95\%$ |

The fundamental difference: a confidence interval is about the *procedure's* long-run coverage of a fixed parameter; only a credible interval (with a prior) supports the statement "probability $95\%$ that $\theta$ is in this interval".

---

## 8. Real-World Applications and Case Studies

**Opinion polls.** The "margin of error" is the half-width of a $95\%$ Wald interval; Section 6.2 shows why most polls use about $1000$ respondents. The margin applies to the sampling error only, not to biased samples.

**A/B tests and metrics.** Conversion rates are proportions; the interval for the difference decides whether a variant is better. For rare conversions the Wilson interval is advisable because the Wald interval undercovers (Section 5.2).

**Machine-learning evaluation.** A model scoring $0.90$ on $400$ test cases has a $95\%$ interval $(0.871,0.929)$; two models whose intervals overlap heavily cannot be ranked on that test set. Cross-validation scores are averaged and reported with their standard error.

**Reliability and quality.** The mean life of components, the mean fill volume of containers and the mean of a measured dimension are reported with $t$ intervals; the sample-size formula decides how many units to test (Section 6.1: $139$ for $\pm1$ hour).

**Measurement systems.** Repeated readings of a gauge yield $\bar x\pm t\,s/\sqrt n$; the interval separates measurement noise from true variation.

**Complete scenario: choosing the number of test cases.** A team must show that classifier accuracy is within $\pm2$ points (95%). With a planning accuracy of $0.90$, $n\ge\frac{1.96^2(0.9)(0.1)}{0.02^2}=864.4\Rightarrow865$ test cases; if the accuracy is unknown the conservative bound is $2401$. They collect $865$, observe $0.89$, and report the $95\%$ interval $0.89\pm0.0209$. The interpretation is repeated-sampling: the evaluation procedure covers the true accuracy in $95\%$ of repeated test sets.

**Limitations.** Intervals reflect random sampling error only; they assume independent observations, a correct model and a representative sample. Data drift, duplicates among test items and selection bias are not covered.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Saying "there is a $95\%$ probability that $\mu$ lies in $(69.3,75.7)$". The parameter is fixed and the realised interval is fixed; either it contains $\mu$ or not. The $95\%$ is the long-run proportion of intervals, from the repeated-sampling procedure, that cover $\mu$.

> **Watch Out:** Reading the interval as containing $95\%$ of the observations. The confidence interval concerns the mean (spread $\sigma/\sqrt n$), not individual values (spread $\sigma$). The interval for individuals is a prediction or tolerance interval and is much wider.

> **Watch Out:** Using the wrong distribution. If $\sigma$ is unknown and $n$ is small, use $t_{n-1}$, not $z$ (using $z$ with $s$ undercovers, $91.9\%$ for $n=10$ and $87.9\%$ for $n=5$).

> **Watch Out:** Using the standard deviation instead of the standard error. The margin is $z\,\sigma/\sqrt n$ (or $t\,s/\sqrt n$), not $z\sigma$; for a proportion it uses $\sqrt{\hat p(1-\hat p)/n}$. For a $99\%$ interval use $\alpha/2=0.005$ in each tail, not $0.01$.

> **Watch Out:** Not rounding the sample size up, or using the full width as $E$. $n=138.3$ must become $139$ (rounding down misses the target margin), and $E$ in the formulas is the **half-width**.

> **Watch Out:** Applying the Wald interval to small counts or extreme proportions. It needs $n\hat p\ge10$ and $n(1-\hat p)\ge10$; with $n=50$, $p=0.02$ its coverage is $63.6\%$, and with one defective in $20$ it gives a negative lower limit.

> **Watch Out:** Overlooking independence and representativeness. Every formula assumes an independent random sample; duplicates, clustering or self-selection make the true uncertainty larger than the interval reports, whatever the sample size.

---

## 10. Exam-Oriented Questions and Solved Problems

(The battery example of Section 6.1 is also a model exam answer.)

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

(b) With $z=1.96$: $(8.04,\ 11.96)$, narrower. Its true coverage is $P(\lvert T_8\rvert<1.96)=0.914$ (Section 5.1: $0.9143$), not $0.95$: it overstates the precision.

(c) $E\propto t_{\alpha/2,n-1}\,s/\sqrt n$; the $\sqrt n$ term dominates, so quadrupling $n$ (to $36$) halves the margin (slightly better than half because $t$ also falls: $2.030$ for $35$ df instead of $2.306$, giving $E\approx2.030\times3/6=1.015$; Section 5.3).

### Q3 (coverage reasoning)

Ten independent research groups each compute a $95\%$ confidence interval for the same mean from their own independent samples. (a) What is the probability that all ten intervals contain the true mean? (b) That at least one misses? (c) Expected number that cover? (d) Does a single realised interval have a $95\%$ chance of containing $\mu$?

**Solution.** The cover/miss events are independent Bernoulli trials with $P(\text{cover})=0.95$, so the number covering is $\mathrm{Bin}(10,0.95)$.

(a) $0.95^{10}=0.5987$.

(b) $1-0.5987=0.4013$: with ten groups, it is about $40\%$ likely that some group's interval misses; that is expected and not a sign of error.

(c) $E=10(0.95)=9.5$.

(d) No: after the data are collected, each realised interval either contains $\mu$ or does not. The $95\%$ describes the long-run behaviour of the procedure (as in (c)), not the probability for one realised interval.

### Q4 (known-sigma interval, relation to a test, sample size)

A filling machine has known $\sigma=4$ g. A sample of $n=36$ bags has mean $498.2$ g. (a) Give a $95\%$ interval for the mean fill. (b) Is the labelled value $500$ g plausible? (c) How many bags give a $95\%$ margin of $\pm1$ g?

**Solution.**

(a) $\mathrm{SE}=4/\sqrt{36}=0.6667$, $E=1.96\times0.6667=1.307$: $(496.89,\ 499.51)$.

(b) $500$ lies outside the interval, so the data are not compatible with a mean of $500$ g at the $5\%$ level (equivalently, a two-sided test at $\alpha=0.05$ rejects $\mu=500$; Topic 11).

(c) $n\ge(1.96\times4/1)^2=61.5\Rightarrow62$ bags.

### Q5 (an interval for a proportion with a planning value)

A defect rate is believed to be about $8\%$. How many items must be inspected to estimate it to within $\pm1.5$ percentage points at $95\%$, and how many if the belief is dropped?

**Solution.** With the planning value $p=0.08$: $n\ge\dfrac{1.96^2(0.08)(0.92)}{0.015^2}=\dfrac{0.28275}{0.000225}=1256.7\Rightarrow1257$. Without prior information ($p=\frac12$): $n\ge\dfrac{1.96^2(0.25)}{0.015^2}=4268.4\Rightarrow4269$. Knowing that the rate is small saves about two thirds of the sample. (The Wald approximation is acceptable since $np\approx100\ge10$.)

---

## 11. Independent Practice Questions

1. A sample of $n=25$ response times (ms) from a normal population gave $\bar x=240$ and $s=30$. (a) Construct $90\%$ and $99\%$ confidence intervals for the mean and explain why they differ in width. (b) A colleague states "there is a $99\%$ chance that the true mean lies in your $99\%$ interval". Explain precisely why this is wrong and state the correct interpretation. (c) How large a sample is needed for a margin of error of $5$ ms at $95\%$ if $\sigma=30$?

2. In a quality audit, $36$ of $150$ randomly selected components are defective. (a) Verify the conditions and construct a $95\%$ confidence interval for the defect proportion. (b) Determine the sample size needed to estimate the proportion to within $\pm2\%$ with $95\%$ confidence (i) using the audit's $\hat p$ as a planning value and (ii) with no prior information, and comment on the difference.

3. Derive the $100(1-\alpha)\%$ confidence interval for the mean of a normal population with known $\sigma$ from the pivotal quantity, stating what is random and what is fixed. Then show that the width of the interval is proportional to $1/\sqrt n$, and explain with a short simulation plan (no code needed) how you would verify empirically that the interval has $95\%$ coverage.

4. An analyst builds $1000$ independent $95\%$ confidence intervals for $1000$ different parameters. Using the normal approximation to the binomial, find the probability that fewer than $940$ of them contain their parameters. Then explain what changes if the same $1000$ intervals are built from the same data set rather than from independent data sets.

5. Nine independent measurements of a pH are $6.8,\ 7.1,\ 6.9,\ 7.3,\ 7.0,\ 6.7,\ 7.2,\ 7.1,\ 6.9$. Assuming normal errors, give a $95\%$ confidence interval for the true pH and a $99\%$ interval, and determine the number of measurements needed to bring the $95\%$ margin of error below $0.05$ if the sample standard deviation is taken as the planning value.

---

## 12. Quick Revision Sheet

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

*Legend:* $\bar x$ sample mean, $s$ sample standard deviation, $\hat p$ sample proportion, $n$ sample size, $E$ half-width.

Critical values: $z_{0.05}=1.645$, $z_{0.025}=1.960$, $z_{0.005}=2.576$; $t_{0.025}$: $8\to2.306$, $15\to2.131$, $30\to2.042$.

### Assumptions

- Random sample, independent observations.
- $z$ interval: $\sigma$ known; normal population or large $n$.
- $t$ interval: unknown $\sigma$; normal population (or moderate/large $n$).
- Proportion: $n\hat p\ge10$ and $n(1-\hat p)\ge10$ (else use Wilson/Clopper-Pearson).

### Behaviour of the interval

- Higher confidence $\Rightarrow$ wider.
- Larger $n$ $\Rightarrow$ narrower (like $1/\sqrt n$); quadruple $n$ to halve the margin.
- Larger $\sigma$ $\Rightarrow$ wider.
- $t$ is wider than $z$ for the same level and approaches it as $n\to\infty$.

### Decision rules and traps

1. $\sigma$ known: $z$. $\sigma$ unknown: $t$ with $n-1$ df.
2. Always round sample size **up**.
3. Interpretation: $95\%$ refers to the **procedure** (repeated sampling), not to the realised interval; it does not describe the spread of individual observations.
4. $z$ with $s$ for small $n$ undercovers ($91.9\%$ at $n=10$).
5. Use standard error, not standard deviation, in the margin: $\sigma/\sqrt n$.
6. A value outside the interval is rejected by the corresponding two-sided test at level $\alpha$.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 6 (CLT, standard error), Topic 7 (estimators), Topic 9 (asymptotic normality, Wald intervals).

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 11, hypothesis testing | an interval is the set of non-rejected values; $p$-values and intervals convey the same information |
| Topic 12, statistical reasoning for AI | uncertainty of evaluation metrics, bootstrap intervals, Bayesian credible intervals |
| EAI 6103 | confidence intervals for model performance, bootstrap and conformal prediction intervals |

**Suggested reading (established textbooks).**

- G. Casella and R. L. Berger, *Statistical Inference* (Chapter 9: interval estimation).
- D. C. Montgomery and G. C. Runger, *Applied Statistics and Probability for Engineers* (confidence intervals for means and proportions).
- S. Ross, *A First Course in Probability* (sampling distributions; supplementary).
- L. D. Brown, T. T. Cai and A. DasGupta, "Interval estimation for a binomial proportion", *Statistical Science*, 2001 (Wald versus Wilson; supplementary).
