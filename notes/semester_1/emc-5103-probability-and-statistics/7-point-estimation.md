# Point Estimation

*EMC 5103 – Probability and Statistics*

> **Intuition:** A population has some unknown fixed number we care about (the true average height, the true defect rate). We cannot measure everyone, so we measure a sample and compute one number from it as our best guess. Because a different sample would give a different guess, the guess itself is random. **Point estimation** is the study of which recipes for guessing are good: on average right (**unbiased**), not too jumpy (**low variance**), and getting better with more data (**consistent**). Often a small bias is worth accepting if it removes a lot of jumpiness, which is why the final yardstick is **mean square error**.

## 1. Introduction and Overview

**What the topic is about.** How to turn sample data into a single-number guess (a point estimate) of an unknown population parameter, and how to judge the quality of the guessing rule (the estimator): bias, variance, mean square error, consistency, sufficiency, minimum-variance unbiased estimation and efficiency.

**Why it is important.** Every model fitted to data is a collection of point estimates: the mean and variance of a feature, the coefficients of a regression, the parameters of a distribution. Without criteria for a good estimator we cannot say whether one fitting rule is better than another, or whether a quoted number deserves trust.

**The problem it addresses.** The parameter $\theta$ is fixed but unknown; the data are random. A rule $T(X_1,\dots,X_n)$ produces a different value in every sample. We need properties of the *rule*, measured over repeated sampling, that tell us how far it typically lands from $\theta$ and whether more data helps.

**Relevance within the subject.** It builds on Topic 6 (sampling distributions, LLN, standard error), Topic 5 (variances of sums) and Topic 2 (distributions). It leads to Topic 8 (the Cramer-Rao lower bound on variance), Topic 9 (maximum likelihood, a systematic way to produce estimators) and Topics 10 and 11 (intervals and tests built from the sampling distribution of an estimator).

**Prerequisites.** Expectation, variance and their algebra; the sample mean and its sampling distribution; conditional expectation (tower law); Markov and Chebyshev inequalities.

**Major components.**

```mermaid
flowchart TD
    T["Point estimation"]
    T --> V["Vocabulary<br/>parameter, statistic,<br/>estimator, estimate"]
    T --> B["Bias and unbiasedness"]
    T --> C["Consistency<br/>(large samples)"]
    T --> S["Sufficiency<br/>(information)"]
    T --> M["MVUE<br/>(Lehmann-Scheffe)"]
    T --> E["MSE = Var + Bias^2"]
    E --> EF["Comparison and efficiency"]
    B --> E
    S --> M
    M --> EF
```

*Topic hierarchy. Bias and variance combine into MSE, sufficiency leads to the MVUE, and efficiency compares estimators; consistency is the separate large-sample requirement.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Population, sample, parameter, statistic, estimator, estimate

**Definition.**

| Term | Meaning | Example (average height) |
|---|---|---|
| **Population** | the full collection (or distribution) of interest | all adults in a city, modelled by $f(x;\theta)$ |
| **Parameter** $\theta$ | fixed, unknown number describing the population | true mean $\mu$, true variance $\sigma^2$ |
| **Sample** | $X_1,\dots,X_n$, random variables; usually **iid** from $f(x;\theta)$ | $n$ people drawn at random |
| **Statistic** | any function $T(X_1,\dots,X_n)$ of the sample not involving unknown parameters | $\bar X$, $S^2$, $\max X_i$ |
| **Estimator** $\hat\theta$ | a statistic used to guess $\theta$; a *random variable* (a rule) | $\hat\mu=\bar X$ |
| **Estimate** | the numerical value the estimator takes on observed data; a *number* | $\bar x=172.4$ cm |

**Intuition.** The parameter is a fixed target; the estimator is a dart-thrower whose throws vary from sample to sample; the estimate is where one particular throw landed.

**Purpose and significance.** The distinction fixes what probability statements are about: they concern the estimator over repeated sampling, never a single estimate.

**Detailed explanation.** The parameter is fixed and the estimator is random. "Unbiased" and "variance" describe the **sampling distribution** of $\hat\theta$, the distribution over all possible samples of size $n$ (Topic 6): its mean gives the bias, its spread the variance, and its behaviour as $n\to\infty$ the consistency.

**Types and classifications.** Estimators of a parameter come in many forms: moment-based ($\bar X$), order-statistic-based ($X_{(n)}$), likelihood-based (Topic 9), shrinkage estimators (biased on purpose). A *point* estimator gives one number; an *interval* estimator (Topic 10) gives a range.

**Formulation.** *Legend:* $T$: a function of the sample; $\hat\theta=T(X_1,\dots,X_n)$. *Meaning:* a rule that maps data to a guess. *Assumptions:* the sample is iid from $f(x;\theta)$. *Use:* every estimation problem begins by naming the parameter and the estimator. *Example:* $\hat\mu=\bar X$ and, for data $172,\,168,\,181$, the estimate is $\bar x=173.67$.

**Short example.** From $\mathrm{Bernoulli}(p)$ data with $7$ successes in $10$ trials the estimator is $\hat p=\bar X$ and the estimate is $0.7$.

**Visual representation.**

```mermaid
flowchart LR
    P["Population<br/>parameter theta (fixed, unknown)"] -->|"random sampling"| S["Sample X1..Xn"]
    S -->|"rule T"| E["Estimator theta-hat = T(X1..Xn)<br/>(random variable)"]
    E -->|"observed data"| N["Estimate: a number"]
    E -.->|"repeat sampling"| D["Sampling distribution of theta-hat"]
```

*The estimation pipeline. The solid path is one analysis; the dotted path (repeated sampling) is the thought experiment behind every property below.*

**Practical relevance.** Every reported mean, rate or coefficient is an estimate whose estimator and sampling distribution determine how much it can be trusted.

### 2.2 Bias and unbiasedness

**Definition.** The **bias** of $\hat\theta$ for $\theta$ is
$$\mathrm{Bias}(\hat\theta)=E[\hat\theta]-\theta.$$
$\hat\theta$ is **unbiased** if $E[\hat\theta]=\theta$ for every possible value of $\theta$.

**Intuition.** Aim at the true value on average: over many repetitions the estimates scatter evenly around $\theta$, with no systematic over- or under-shoot.

**Purpose and significance.** It rules out systematic error. It is the first requirement imposed in classical estimation, because it allows a clean search for the best estimator (the MVUE).

**Detailed explanation.** *Standard unbiased estimators.* For iid $X_i$ with mean $\mu$ and variance $\sigma^2$: the sample mean has $E[\bar X]=\frac1n\sum E[X_i]=\mu$ and $\mathrm{Var}(\bar X)=\sigma^2/n$; the sample proportion $\hat p=\bar X$ for Bernoulli data is unbiased for $p$ with $\mathrm{Var}=p(1-p)/n$. *Sample variance.* $S^2=\frac1{n-1}\sum(X_i-\bar X)^2$ is unbiased for $\sigma^2$ while $S_n^2=\frac1n\sum(X_i-\bar X)^2$ is biased low (Section 4.1).

*Limitations of unbiasedness.* Unbiased estimators may not exist or can be absurd (a single observation $X_1$ is unbiased for $\mu$ but ignores the other $n-1$ data points). Unbiasedness is not preserved by nonlinear maps: $E[S]\ne\sigma$ even though $E[S^2]=\sigma^2$ (Jensen). Unbiased estimators can have larger MSE than biased ones (Section 2.7).

**Types.** Unbiased; biased (bias positive or negative); **asymptotically unbiased** ($\mathrm{Bias}\to0$ as $n\to\infty$, e.g. $S_n^2$ with bias $-\sigma^2/n$).

**Formulation.** *Legend:* $\hat\theta$: estimator; $E[\hat\theta]$: mean of its sampling distribution; $\theta$: true value. *Meaning:* the average systematic error. *Reasoning:* linearity of expectation. *Assumptions:* expectation exists. *Use:* check $E[\hat\theta]$ first. *Example:* $E[\max X_i]=\frac{n}{n+1}\theta$ for $U(0,\theta)$, bias $-\theta/(n+1)$.

**Short example.** For $n=2$ observations $X_1,X_2$ with mean $\mu$, the estimator $\frac13X_1+\frac23X_2$ has expectation $\mu$ (unbiased) but variance $\frac59\sigma^2$, larger than the variance $\frac12\sigma^2$ of $\bar X$: both are unbiased, one is better.

**Visual representation.**

```mermaid
flowchart LR
    A["Many samples"] --> B["Many estimates<br/>theta-hat 1, 2, 3, ..."]
    B --> C{"Average of the estimates<br/>equals theta?"}
    C -->|"yes"| U["Unbiased<br/>(scatter is symmetric about theta)"]
    C -->|"no"| BI["Biased<br/>(systematic offset)"]
```

*Unbiasedness is a statement about the centre of the estimates over repeated samples, not about any single estimate.*

**Practical relevance.** Unbiased gradient estimates are the foundation of stochastic gradient descent; the $n-1$ divisor is the default in every statistics library for the sample variance.

### 2.3 Consistency

**Definition.** $\hat\theta_n$ is **consistent** for $\theta$ if $\hat\theta_n\xrightarrow{P}\theta$ as $n\to\infty$, i.e. $P(\lvert\hat\theta_n-\theta\rvert>\varepsilon)\to0$ for all $\varepsilon>0$.

**Intuition.** With enough data the estimator pins down the truth.

**Purpose and significance.** It is the minimum large-sample requirement: an estimator that does not converge even with infinite data is useless however it behaves for small $n$.

**Detailed explanation.** *Sufficient condition:* if $\mathrm{Bias}(\hat\theta_n)\to0$ and $\mathrm{Var}(\hat\theta_n)\to0$ then $\hat\theta_n$ is consistent (Section 4.3). Examples: $\bar X$ (WLLN); $S^2$ and $S_n^2$ (both consistent, though $S_n^2$ is biased); the sample maximum for $U(0,\theta)$. An unbiased estimator need not be consistent ($X_1$ alone), and a biased one can be.

**Types.** Weak consistency (in probability), strong consistency (almost surely), mean-square consistency ($\mathrm{MSE}\to0$).

**Formulation.** *Legend:* $\hat\theta_n$: estimator from $n$ observations; $\varepsilon$: tolerance. *Meaning:* the chance of missing by more than $\varepsilon$ vanishes. *Reasoning:* Markov on the squared error. *Assumptions:* a sequence of estimators indexed by $n$. *Use:* check bias and variance both $\to0$. *Example:* $\mathrm{Var}(\bar X)=\sigma^2/n\to0$.

**Short example.** $X_1$ has $P(\lvert X_1-\mu\rvert>0.1)$ constant in $n$ (Section 5.2 shows $0.96$ for every $n$), so it is not consistent, whereas $\bar X$ reaches $0.113$ at $n=1000$ and falls towards $0$.

**Visual representation.**

```mermaid
flowchart LR
    B["Bias to 0"] --> M["MSE to 0"]
    V["Variance to 0"] --> M
    M --> K["Markov on squared error"]
    K --> C["Consistent<br/>(convergence in probability)"]
```

*The standard route to consistency: both bias and variance vanish, so MSE vanishes, and Markov converts it into convergence in probability.*

**Practical relevance.** It is the basis for trusting estimates from large data sets; maximum likelihood estimators are consistent under mild conditions (Topic 9).

### 2.4 Sufficiency

**Definition.** A statistic $T(X_1,\dots,X_n)$ is **sufficient** for $\theta$ if the conditional distribution of the sample given $T$ does not depend on $\theta$.

**Intuition.** $T$ captures all the information the sample holds about $\theta$. Once $T$ is known, the raw data add nothing about $\theta$ (for a coin, only the number of heads matters, not their order).

**Purpose and significance.** It allows data reduction without loss, and by Rao-Blackwell it shows where good estimators come from: functions of sufficient statistics.

**Detailed explanation.** **Fisher-Neyman factorisation theorem.** $T$ is sufficient for $\theta$ iff the joint density/PMF factors as
$$f(x_1,\dots,x_n;\theta)=g\big(T(x);\theta\big)\cdot h(x),$$
where $h$ does not depend on $\theta$. The factor $g$ carries all dependence on $\theta$ and sees the data only through $T$.

*Examples.* Bernoulli: $f=p^{\sum x_i}(1-p)^{n-\sum x_i}$ depends on the data only through $T=\sum x_i$. Poisson($\lambda$): $f=\dfrac{e^{-n\lambda}\lambda^{\sum x_i}}{\prod x_i!}$, so $T=\sum X_i$ is sufficient ($h=1/\prod x_i!$). Normal with known $\sigma$: $\bar X$ is sufficient for $\mu$. $U(0,\theta)$: $f=\theta^{-n}\mathbf 1\{x_{(n)}\le\theta\}$ so $X_{(n)}$ is sufficient.

**Types.** Sufficient; **minimal sufficient** (the greatest reduction); **complete** sufficient (no non-trivial unbiased estimator of zero is a function of $T$, Section 2.5).

**Formulation.** *Legend:* $g$: part of the likelihood that depends on $\theta$ through $T$; $h$: part free of $\theta$. *Meaning:* $\theta$ interacts with the data only through $T$. *Reasoning:* if the likelihood splits this way, conditioning on $T$ cancels $g$. *Assumptions:* a parametric family. *Use:* find $T$ by factorising. *Example:* above.

**Short example.** For a Bernoulli sample of size $4$ with $\sum x_i=2$, each of the $6$ arrangements has conditional probability $1/6$, whatever the value of $p$ (Section 5.3 verifies this by simulation for two values of $p$).

**Visual representation.**

```mermaid
flowchart LR
    D["Raw data x1..xn"] -->|"reduce"| T["Sufficient statistic T"]
    T --> I["All information about theta"]
    D -.->|"given T, leftover detail<br/>is free of theta"| R["Order, labels: no information"]
```

*Sufficiency as lossless compression: the data are reduced to $T$, and what is discarded carries no information about $\theta$.*

**Practical relevance.** Sufficient statistics define the "sufficient summaries" (counts, sums) that streaming algorithms keep, and are the basis of the exponential-family and Bayesian conjugate machinery used in machine learning.

### 2.5 Minimum Variance Unbiased Estimator (MVUE)

**Definition.** An estimator $\hat\theta^*$ is a **UMVUE** (uniformly minimum variance unbiased estimator; commonly "MVUE") if (1) it is unbiased: $E_\theta[\hat\theta^*]=\theta$ for all $\theta$, and (2) $\mathrm{Var}_\theta(\hat\theta^*)\le\mathrm{Var}_\theta(\tilde\theta)$ for every $\theta$ and every other unbiased estimator $\tilde\theta$.

**Intuition.** Among all estimators that are right on average, it is the least jumpy, for every value of the true parameter.

**Purpose and significance.** It gives a definite answer to "which is the best estimator?" inside the unbiased class.

**Detailed explanation.** *Lehmann-Scheffe theorem:* if $T$ is a **complete sufficient** statistic and $\phi(T)$ is unbiased for $\theta$, then $\phi(T)$ is the (unique) MVUE. Completeness means no non-trivial function of $T$ has expectation $0$ for all $\theta$ (it makes the unbiased function of $T$ unique). Routes to an MVUE: Rao-Blackwellise any unbiased estimator by conditioning on a complete sufficient statistic; or attain the Cramer-Rao bound (Topic 8).

**Types.** Known MVUEs: $\bar X$ for $\mu$ (normal) and for $p$ (Bernoulli); $S^2$ for $\sigma^2$ (normal); $\bar X$ for $\lambda$ (Poisson); $\frac{n+1}{n}X_{(n)}$ for $\theta$ in $U(0,\theta)$.

**Formulation.** *Legend:* $T$: complete sufficient statistic; $\phi$: a function. *Meaning:* the unique unbiased function of $T$ is the best unbiased estimator. *Reasoning:* Section 4.5 (Rao-Blackwell) and 4.6 (Lehmann-Scheffe). *Assumptions:* completeness. *Use:* build an unbiased function of $T$. *Example:* Section 6.1.

**Short example.** For Poisson($\lambda$) data, $T=\sum X_i$ is complete sufficient and $E[T/n]=\lambda$, so $\bar X$ is the MVUE of $\lambda$.

**Visual representation.**

```mermaid
flowchart TD
    W["Any unbiased estimator W"] --> RB["Condition on complete<br/>sufficient T: W* = E[W | T]"]
    RB --> U["W* unbiased, Var(W*) <= Var(W)"]
    U --> L["Lehmann-Scheffe:<br/>W* is the unique MVUE"]
```

*The recipe for an MVUE: start from any unbiased estimator and Rao-Blackwellise.*

**Caveats.** An MVUE may not exist; when it exists it may still lose to a biased estimator in MSE; "uniformly" means the same estimator must win for all $\theta$.

**Practical relevance.** Provides the benchmark ("is there anything better among unbiased estimators?") used to certify standard estimators such as the sample mean.

### 2.6 Mean square error and the bias-variance decomposition

**Definition.**
$$\mathrm{MSE}(\hat\theta)=E\big[(\hat\theta-\theta)^2\big]=\mathrm{Var}(\hat\theta)+\big[\mathrm{Bias}(\hat\theta)\big]^2.$$

**Intuition.** The average squared distance of the estimate from the truth; it penalises both systematic error and scatter.

**Purpose and significance.** It is the single yardstick that compares biased and unbiased estimators fairly.

**Detailed explanation.** For an unbiased estimator $\mathrm{MSE}=\mathrm{Var}$. The decomposition (Section 4.2) separates two sources of error that behave differently: variance falls with more data, bias usually does not unless it is of order $1/n$. **Bias-variance trade-off:** shrinking an estimator towards a fixed value reduces its variance but introduces bias; if the variance saved exceeds the squared bias added, MSE falls. This is the statistical core of regularisation (ridge, weight decay) in machine learning.

**Types.** Root MSE (RMSE, in the units of $\theta$); mean absolute error (a different loss); mean-square consistency.

**Formulation.** *Legend:* $\mathrm{Var}(\hat\theta)=E(\hat\theta-E\hat\theta)^2$: scatter; $\mathrm{Bias}=E\hat\theta-\theta$: offset. *Meaning:* total expected squared error. *Reasoning:* add and subtract $E\hat\theta$. *Assumptions:* finite second moment. *Use:* compare any two estimators. *Example:* $\hat\theta_2=X_{(n)}$ has $\mathrm{Var}=0.689$, $\mathrm{Bias}^2=0.826$, $\mathrm{MSE}=1.515$ for $\theta=10$, $n=10$.

**Short example.** An estimator has bias $0.5$ and variance $1$: MSE $=1+0.25=1.25$. An unbiased competitor with variance $1.5$ has larger MSE.

**Visual representation.**

```mermaid
flowchart TD
    M["MSE = E[(theta-hat - theta)^2]"] --> V["Variance<br/>scatter around E[theta-hat]"]
    M --> B["Bias squared<br/>(E[theta-hat] - theta)^2<br/>systematic offset"]
    V -.->|"reduce by more data<br/>or shrinkage"| T["Trade-off:<br/>accept a little bias for much less variance"]
    B -.-> T
```

*MSE splits into two pieces; shrinkage trades one against the other.*

**Practical relevance.** Test error of a regression model decomposes in the same way (bias, variance, noise), guiding the choice of model complexity.

### 2.7 Comparing estimators and efficiency

**Definition.** Estimator $\hat\theta_1$ **dominates** $\hat\theta_2$ if $\mathrm{MSE}_1(\theta)\le\mathrm{MSE}_2(\theta)$ for all $\theta$ with strict inequality somewhere. The **relative efficiency** of $\hat\theta_1$ with respect to $\hat\theta_2$, for unbiased estimators, is
$$\mathrm{eff}(\hat\theta_1,\hat\theta_2)=\frac{\mathrm{Var}(\hat\theta_2)}{\mathrm{Var}(\hat\theta_1)}.$$

**Intuition.** Efficiency measures how many observations one estimator saves over another: if $\mathrm{eff}=2$, the second needs twice as many observations to match the first's precision.

**Purpose and significance.** It turns a comparison of variances into a statement about the cost of data.

**Detailed explanation.** Greater than $1$ means $\hat\theta_1$ is more efficient. In general (biased allowed) use the MSE ratio $\mathrm{MSE}(\hat\theta_2)/\mathrm{MSE}(\hat\theta_1)$. Frequently neither estimator dominates (MSE curves cross), so there is no universally best estimator unless the class is restricted (for example to unbiased estimators, where the MVUE wins). **Absolute efficiency** compares an unbiased estimator with the smallest variance any unbiased estimator could have, the Cramer-Rao bound: $\mathrm{eff}(\hat\theta)=\mathrm{CRLB}/\mathrm{Var}(\hat\theta)\le1$ (Topic 8).

**Types.** Relative efficiency (two estimators), absolute efficiency (against the CRLB), asymptotic relative efficiency (limit as $n\to\infty$).

**Formulation.** *Legend:* $\mathrm{Var}(\hat\theta_i)$: variances of the competitors. *Meaning:* ratio of precisions. *Reasoning:* variances scale like $1/n$, so a variance ratio $r$ is a sample-size ratio $r$. *Assumptions:* both unbiased (otherwise use MSE). *Use:* choose between estimators. *Example:* $\bar X$ versus the median for normal data has asymptotic efficiency $2/\pi\approx0.637$ for the median (Section 5.3).

**Short example.** Estimators with variances $4/n$ and $9/n$: the first is $9/4=2.25$ times as efficient; the second needs $2.25n$ observations to match it.

**Visual representation.**

| Property | Question it answers | Quantity |
|---|---|---|
| Unbiasedness | right on average? | $E\hat\theta-\theta$ |
| Efficiency / variance | how jumpy? | $\mathrm{Var}(\hat\theta)$ |
| MSE | overall accuracy | $\mathrm{Var}+\mathrm{Bias}^2$ |
| Consistency | right with infinite data? | $\hat\theta_n\xrightarrow{P}\theta$ |
| Sufficiency | uses all information? | factorisation theorem |

*The five properties and the question each answers: choose the criterion that matches the purpose.*

**Practical relevance.** Choosing between the mean and the median as a "location" estimator depends on the data's tails (Section 5.3): the mean wins for normal data, the median wins for heavy-tailed data.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why the sample variance divides by $n-1$

Deviations are measured from $\bar X$, which was fitted to the same data and lies closer to the points than the true mean $\mu$ does, so the spread is under-counted by the factor $(n-1)/n$. Only $n-1$ of the deviations are free (they sum to $0$): this is the **degrees of freedom** idea. Dividing by $n-1$ restores unbiasedness (Section 4.1). It is a *convention for unbiasedness*, not the minimum-MSE choice (Section 4.7).

### 3.2 Bias is not preserved by transformations

If $\hat\theta$ is unbiased for $\theta$, then $g(\hat\theta)$ is in general biased for $g(\theta)$ unless $g$ is linear. By Jensen's inequality, for convex $g$: $E[g(\hat\theta)]\ge g(E\hat\theta)$. Thus $S=\sqrt{S^2}$ is biased low for $\sigma$ (the simulation in Section 5.1 gives $E[S]=0.9726\sigma$ for $n=10$). Unbiasedness is a property of a specific parameterisation.

### 3.3 Information flows through sufficient statistics

The Rao-Blackwell mechanism says: replace an estimator by its conditional expectation given a sufficient statistic. The new estimator (i) is still unbiased, (ii) is a legitimate statistic (it does not involve $\theta$, by sufficiency) and (iii) has no larger variance. Intuitively, the part of $W$ that is not a function of $T$ is noise with respect to $\theta$, and averaging it out can only reduce variance.

```mermaid
flowchart LR
    W["Crude unbiased W<br/>(ignores much data)"] --> C["E[W | T]<br/>average out the noise"]
    T["Sufficient T"] --> C
    C --> WS["W*: same mean, smaller variance"]
```

*Rao-Blackwellisation: conditioning on $T$ averages away the part of $W$ that carries no information about $\theta$.*

### 3.4 Trade-offs and choosing a criterion

| Situation | Criterion to use |
|---|---|
| small $n$, need exactly right on average | unbiased, then smallest variance (MVUE) |
| predictive accuracy matters | MSE, accept bias |
| large $n$ | consistency, then efficiency (asymptotic) |
| data reduction | sufficiency |

**Assumptions and boundary cases.** All properties above refer to repeated sampling from the *assumed* model. If the model is wrong (outliers, wrong family), an estimator that is "best" under the model may be poor in practice (robust statistics). A biased estimator with small variance can beat an unbiased one by a wide margin when $n$ is small relative to the number of parameters.

---

## 4. Mathematical Foundations and Derivations

### 4.1 $S^2$ is unbiased for $\sigma^2$

**Statement.** For iid $X_i$ with variance $\sigma^2$: $E[S^2]=\sigma^2$ and $E[S_n^2]=\frac{n-1}{n}\sigma^2$.

**Step 1 (add and subtract $\mu$).**
$$\sum_{i=1}^n(X_i-\bar X)^2=\sum_{i=1}^n(X_i-\mu)^2-n(\bar X-\mu)^2.$$
(Expand $(X_i-\mu)-(\bar X-\mu)$ squared; the cross term is $-2(\bar X-\mu)\sum(X_i-\mu)=-2n(\bar X-\mu)^2$, and the last square adds $n(\bar X-\mu)^2$.)

**Step 2 (take expectations).** Using $E(X_i-\mu)^2=\sigma^2$ and $E(\bar X-\mu)^2=\mathrm{Var}(\bar X)=\sigma^2/n$:
$$E\Big[\sum(X_i-\bar X)^2\Big]=n\sigma^2-n\cdot\frac{\sigma^2}{n}=(n-1)\sigma^2.$$

**Step 3 (divide).** $E[S^2]=\sigma^2$ and $E[S_n^2]=\frac{n-1}{n}\sigma^2$, bias $-\sigma^2/n$.

**Interpretation.** The bias of $S_n^2$ is of order $1/n$: negligible for large samples, noticeable for $n=10$ ($-10\%$).

**Worked example.** $n=5$, $\sigma^2=4$: $E[S_n^2]=\frac45\times4=3.2$, bias $-0.8$.

### 4.2 MSE decomposition

$$\begin{aligned}
\mathrm{MSE}(\hat\theta)&=E\big[(\hat\theta-E\hat\theta)+(E\hat\theta-\theta)\big]^2\\
&=E(\hat\theta-E\hat\theta)^2+2(E\hat\theta-\theta)\underbrace{E(\hat\theta-E\hat\theta)}_{=0}+(E\hat\theta-\theta)^2\\
&=\boxed{\mathrm{Var}(\hat\theta)+\big[\mathrm{Bias}(\hat\theta)\big]^2}
\end{aligned}$$

The cross term vanishes because $E[\hat\theta-E\hat\theta]=0$ and $E\hat\theta-\theta$ is a constant. **Worked example:** $\hat\theta_2=X_{(n)}$ with $\theta=10$, $n=10$: $0.689+(0.909)^2=1.515$.

### 4.3 Consistency from bias and variance

If $\mathrm{Bias}(\hat\theta_n)\to0$ and $\mathrm{Var}(\hat\theta_n)\to0$ then $\mathrm{MSE}=\mathrm{Var}+\mathrm{Bias}^2\to0$, and by Markov's inequality applied to $(\hat\theta_n-\theta)^2$,
$$P(\lvert\hat\theta_n-\theta\rvert>\varepsilon)\le\frac{E[(\hat\theta_n-\theta)^2]}{\varepsilon^2}=\frac{\mathrm{MSE}}{\varepsilon^2}\to0.$$
**Worked example.** $S_n^2$ for normal data: bias $-\sigma^2/n\to0$, variance $\frac{2(n-1)\sigma^4}{n^2}\to0$, so consistent.

### 4.4 Factorisation theorem (statement and idea, supplementary)

If $f(x;\theta)=g(T(x);\theta)h(x)$ then for fixed $t$, $P(X=x\mid T=t)=\dfrac{g(t;\theta)h(x)}{\sum_{x':T(x')=t}g(t;\theta)h(x')}=\dfrac{h(x)}{\sum_{x':T(x')=t}h(x')}$ (discrete case), which is free of $\theta$. The converse (sufficiency implies a factorisation) follows by taking $g=P_\theta(T=t)$ and $h(x)=P(X=x\mid T=t)$.

### 4.5 Rao-Blackwell theorem (proof)

**Theorem.** Let $W$ be unbiased for $\theta$, $T$ sufficient, and $W^*=E[W\mid T]$. Then $W^*$ is an estimator (free of $\theta$), is unbiased, and $\mathrm{Var}(W^*)\le\mathrm{Var}(W)$.

**Proof.** (i) By sufficiency, the conditional law of the sample given $T$ does not involve $\theta$, so $W^*$ is a statistic. (ii) Tower law: $E[W^*]=E[E[W\mid T]]=E[W]=\theta$. (iii) Total variance: $\mathrm{Var}(W)=E[\mathrm{Var}(W\mid T)]+\mathrm{Var}(E[W\mid T])\ge\mathrm{Var}(W^*)$ because the first term is non-negative. $\blacksquare$

### 4.6 Lehmann-Scheffe (statement and idea, supplementary)

If $T$ is complete sufficient and $\phi(T)$ is unbiased, then every unbiased estimator $W$ gives $E[W\mid T]=\phi(T)$ by completeness (two unbiased functions of $T$ differ by an unbiased estimator of zero, which must be $0$). By Rao-Blackwell $\mathrm{Var}(\phi(T))\le\mathrm{Var}(W)$ for all $W$, so $\phi(T)$ is the MVUE.

### 4.7 MSE of the variance estimators for normal data

For normal data $Q=\sum(X_i-\bar X)^2$ satisfies $Q/\sigma^2\sim\chi^2_{n-1}$, so $E[Q]=(n-1)\sigma^2$ and $\mathrm{Var}(Q)=2(n-1)\sigma^4$. For $\hat\sigma^2_d=Q/d$:
$$\mathrm{Bias}=\frac{(n-1)-d}{d}\sigma^2,\qquad\mathrm{Var}=\frac{2(n-1)}{d^2}\sigma^4,$$
$$\mathrm{MSE}(d)=\sigma^4\Big[\frac{2(n-1)}{d^2}+\frac{(n-1-d)^2}{d^2}\Big]=\sigma^4\frac{(n-1)(n+1)-2(n-1)d+d^2}{d^2}.$$
Setting $\frac{d}{dd}\mathrm{MSE}=0$ gives $d=n+1$: the minimum-MSE divisor is $n+1$, with $\mathrm{MSE}=\frac{2\sigma^4}{n+1}$. For $d=n-1$: $\frac{2\sigma^4}{n-1}$; for $d=n$: $\frac{(2n-1)\sigma^4}{n^2}$. (Check: $d=n$ gives $\frac{2(n-1)+1}{n^2}=\frac{2n-1}{n^2}$.)

### 4.8 The maximum of a uniform sample

For $U(0,\theta)$: $P(X_{(n)}\le t)=(t/\theta)^n$, so $f(t)=nt^{n-1}/\theta^n$ on $(0,\theta)$, $E[X_{(n)}]=\frac n{n+1}\theta$, $E[X_{(n)}^2]=\frac n{n+2}\theta^2$ and
$$\mathrm{Var}(X_{(n)})=\frac{n\theta^2}{n+2}-\frac{n^2\theta^2}{(n+1)^2}=\frac{n\theta^2}{(n+1)^2(n+2)}.$$
Section 6.1 uses these.

---

## 5. Executable Models (Python)

### 5.1 Bias, variance and MSE by simulation, and the variance divisors

**Pseudocode.**

```text
repeat N times: draw a sample of size n
    compute each estimator on every sample
bias <- mean(estimate) - theta
var  <- variance of the estimates over samples
mse  <- mean((estimate - theta)^2)     (equals var + bias^2)
compare with the closed forms of Sections 4.7 and 4.8
variance divisors: Q <- sum((x - xbar)^2); estimate <- Q / d
```

```python
import numpy as np

rng = np.random.default_rng(1)

# U(0, theta): three estimators of theta (theta = 10, n = 10)
th, n, N = 10.0, 10, 10**6
x = rng.uniform(0, th, (N, n))
m, xb = x.max(axis=1), x.mean(axis=1)
ests = [("2*Xbar", 2 * xb), ("max", m),
        ("(n+1)/n*max", (n + 1) / n * m)]
print("estimator       bias    var    mse")
for name, e in ests:
    print("%-12s %7.3f %6.3f %6.3f"
          % (name, e.mean() - th, e.var(), ((e - th) ** 2).mean()))
v1 = th**2 / (3 * n)
v2 = n * th**2 / ((n + 1) ** 2 * (n + 2))
m2 = 2 * th**2 / ((n + 1) * (n + 2))
v3 = th**2 / (n * (n + 2))
print("theory       %7.3f %6.3f %6.3f" % (0, v1, v1))
print("max (theory) %7.3f %6.3f %6.3f" % (-th / (n + 1), v2, m2))
print("corr (theory)%7.3f %6.3f %6.3f" % (0, v3, v3))
print("relative efficiency 3 vs 1: %.2f" % (v1 / v3))

# Normal data, n = 10: divisors d = n-1, n, n+1 for the variance
z = rng.normal(0, 1, (N, n))
Q = ((z - z.mean(axis=1, keepdims=True)) ** 2).sum(axis=1)
print(" d   bias    var    mse   (theory mse)")
for d, t in ((n - 1, 2 / (n - 1)), (n, (2 * n - 1) / n**2),
             (n + 1, 2 / (n + 1))):
    e = Q / d
    print("%2d %7.4f %6.4f %6.4f   %6.4f"
          % (d, e.mean() - 1, e.var(), ((e - 1) ** 2).mean(), t))

# S is biased for sigma even though S^2 is unbiased for sigma^2
S = np.sqrt(Q / (n - 1))
print("E[S^2] %.4f  E[S] %.4f  (sigma = 1)" % ((Q / (n - 1)).mean(),
                                               S.mean()))
```

*Output:*

```text
estimator       bias    var    mse
2*Xbar        -0.000  3.332  3.332
max           -0.909  0.690  1.517
(n+1)/n*max   -0.000  0.835  0.835
theory         0.000  3.333  3.333
max (theory)  -0.909  0.689  1.515
corr (theory)  0.000  0.833  0.833
relative efficiency 3 vs 1: 4.00
 d   bias    var    mse   (theory mse)
 9 -0.0002 0.2221 0.2221   0.2222
10 -0.1002 0.1799 0.1899   0.1900
11 -0.1820 0.1487 0.1818   0.1818
E[S^2] 0.9998  E[S] 0.9726  (sigma = 1)
```

**Reading the output.** For $U(0,10)$ with $n=10$: $2\bar X$ is unbiased with variance $3.332$ (theory $3.333$); the maximum is biased by $-0.909$ with MSE $1.517$ (theory $1.515$), *smaller* than the unbiased $2\bar X$; and the bias-corrected maximum has MSE $0.835$ (theory $0.833$), four times more efficient than $2\bar X$. For the normal variance with $n=10$ the unbiased divisor $d=9$ has the largest MSE ($0.2221$) and $d=11$ the smallest ($0.1818$), matching $2/(n-1)$, $(2n-1)/n^2$ and $2/(n+1)$. Finally $E[S^2]=0.9998\approx1$ but $E[S]=0.9726<1$: unbiasedness is lost under the square root.

**Complexity.** $O(Nn)$ time and memory. **Edge cases:** a million replications keep the Monte Carlo error of the MSE near $10^{-3}$; with few replications the ranking of close competitors (e.g. $d=n$ and $d=n+1$) can flip.

### 5.2 Shrinkage, Rao-Blackwell improvement and consistency

**Pseudocode.**

```text
shrinkage: for each p, MSE <- sum_s P(S = s) (estimate - p)^2
Rao-Blackwell: W <- 1{X1 = 0};  W* <- ((n-1)/n)^(sum of X)
consistency: for n in sizes:
    P(|X1 - mu| > eps), P(|Xbar - mu| > eps) over many samples
    bias of S_n^2 <- mean(var(sample)) - sigma^2
```

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(2)

# Bernoulli: p1 = S/n versus shrunken p2 = (S+1)/(n+2), exact MSE
n = 10
s = np.arange(n + 1)
print("   p   mse(S/n)  mse((S+1)/(n+2))")
for p in (0.1, 0.3, 0.5, 0.7):
    w = stats.binom.pmf(s, n, p)
    m1 = (w * (s / n - p) ** 2).sum()
    m2 = (w * ((s + 1) / (n + 2) - p) ** 2).sum()
    print("%.1f   %.5f   %.5f" % (p, m1, m2))

# Poisson: W = 1{X1 = 0} versus Rao-Blackwell W* = ((n-1)/n)^T
n, lam, N = 5, 2.0, 10**6
x = rng.poisson(lam, (N, n))
W = (x[:, 0] == 0).astype(float)
Ws = ((n - 1) / n) ** x.sum(axis=1)
print("target exp(-lam) = %.4f" % np.exp(-lam))
print("W : mean %.4f var %.4f" % (W.mean(), W.var()))
print("W*: mean %.4f var %.4f" % (Ws.mean(), Ws.var()))
vt = np.exp(n * lam * (((n - 1) / n) ** 2 - 1)) - np.exp(-2 * lam)
print("exact var W* %.4f, exact var W %.4f"
      % (vt, np.exp(-lam) * (1 - np.exp(-lam))))

# Consistency: X1, Xbar, and the biased S_n^2 (mu = 5, sigma^2 = 4)
print("     n  P(|X1-5|>.1) P(|Xbar-5|>.1)  bias(Sn^2)")
reps = 20_000
for n in (10, 100, 1000):
    y = rng.normal(5, 2, (reps, n))
    p1 = (np.abs(y[:, 0] - 5) > 0.1).mean()
    p2 = (np.abs(y.mean(axis=1) - 5) > 0.1).mean()
    bias = y.var(axis=1).mean() - 4
    print("%6d     %.3f         %.3f        %7.4f"
          % (n, p1, p2, bias))
```

*Output:*

```text
   p   mse(S/n)  mse((S+1)/(n+2))
0.1   0.00900   0.01069
0.3   0.02100   0.01569
0.5   0.02500   0.01736
0.7   0.02100   0.01569
target exp(-lam) = 0.1353
W : mean 0.1357 var 0.1173
W*: mean 0.1352 var 0.0090
exact var W* 0.0090, exact var W 0.1170
     n  P(|X1-5|>.1) P(|Xbar-5|>.1)  bias(Sn^2)
    10     0.960         0.875        -0.4005
   100     0.961         0.621        -0.0466
  1000     0.961         0.113        -0.0054
```

**Reading the output.** For the proportion with $n=10$, the shrunken estimator $(S+1)/(n+2)$ has the smaller MSE at $p=0.3,0.5,0.7$ ($0.01569,\ 0.01736$) but the larger at $p=0.1$ ($0.01069$ against $0.00900$): the MSE curves cross, so neither dominates. In the Poisson experiment both $W$ and $W^*$ average $\approx e^{-2}=0.1353$ (unbiased) but the variance drops from $0.1173$ to $0.0090$, matching the exact values $0.1170$ and $0.0090$. In the consistency table $X_1$ misses by more than $0.1$ with probability about $0.96$ at every $n$, while for $\bar X$ the probability falls $0.875\to0.621\to0.113$; the bias of $S_n^2$ is $-0.4005,\ -0.0466,\ -0.0054$, close to the theoretical $-\sigma^2/n=-0.4,\ -0.04,\ -0.004$.

**Complexity.** $O(\text{reps}\times n)$ for the simulations; the shrinkage table is exact and $O(n)$. **Edge cases:** the exact MSE uses the binomial PMF (no simulation noise); the consistency table has Monte Carlo error of about $0.003$ per entry.

### 5.3 Efficiency of the mean and median, and a check of sufficiency

**Pseudocode.**

```text
for each distribution: draw reps samples of size n = 101
    vm <- variance of sample means; vmed <- variance of medians
    efficiency of the median relative to the mean <- vm / vmed
sufficiency: simulate Bernoulli(p) samples of size 4; keep sum = 2
    estimate P(pattern 1,1,0,0 | sum = 2) for two values of p
```

```python
import numpy as np

rng = np.random.default_rng(3)

# Efficiency of the sample median relative to the mean (n = 101)
n, reps = 101, 40_000
for name, gen, sd in (
        ("normal ", lambda: rng.normal(0, 1, (reps, n)), 1.0),
        ("laplace", lambda: rng.laplace(0, 1, (reps, n)), 2**0.5)):
    x = gen()
    vm, vmed = x.mean(axis=1).var(), np.median(x, axis=1).var()
    print("%s var(mean) %.5f var(median) %.5f eff %.3f"
          % (name, vm, vmed, vm / vmed))
print("asymptotic eff: normal 2/pi = %.3f, laplace 2" % (2 / np.pi))

# Sufficiency: given the sum, the pattern does not depend on p
N = 400_000
for p in (0.2, 0.7):
    x = (rng.random((N, 4)) < p).astype(int)
    two = x[x.sum(axis=1) == 2]
    hit = (two == [1, 1, 0, 0]).all(axis=1).mean()
    print("p=%.1f  P(1,1,0,0 | sum=2) = %.4f  (1/6 = 0.1667)"
          % (p, hit))
```

*Output:*

```text
normal  var(mean) 0.01002 var(median) 0.01560 eff 0.642
laplace var(mean) 0.01976 var(median) 0.01156 eff 1.709
asymptotic eff: normal 2/pi = 0.637, laplace 2
p=0.2  P(1,1,0,0 | sum=2) = 0.1648  (1/6 = 0.1667)
p=0.7  P(1,1,0,0 | sum=2) = 0.1671  (1/6 = 0.1667)
```

**Reading the output.** For normal data the mean is the more precise estimator: $\mathrm{Var}(\text{median})=0.01560$ against $0.01002$ for the mean, efficiency of the median $0.642$ (the asymptotic value is $2/\pi=0.637$). For Laplace (heavier-tailed) data the ranking reverses: efficiency of the median relative to the mean is $1.709$ at $n=101$ (asymptotically $2$). No estimator is best for every distribution. The last two lines estimate $P(1,1,0,0\mid\text{sum}=2)=0.1648$ for $p=0.2$ and $0.1671$ for $p=0.7$, both consistent with $1/6=0.1667$: given the sum, the arrangement carries no information about $p$, which is sufficiency.

**Complexity.** $O(\text{reps}\times n\log n)$ for the medians. **Edge cases:** the median needs $n$ large for the asymptotic efficiency to apply; the Cauchy distribution (no mean) would be a case where $\bar X$ is not even consistent.

---

## 6. Worked Examples and Problem Solving

### 6.1 Estimators of the upper limit of a uniform distribution

**Problem.** A sample $X_1,\dots,X_n$ is drawn iid from $U(0,\theta)$, $\theta>0$ unknown. Consider three estimators:
$$\hat\theta_1=2\bar X,\qquad\hat\theta_2=X_{(n)}=\max_iX_i,\qquad\hat\theta_3=\frac{n+1}{n}X_{(n)}.$$
(a) Find the bias, variance and MSE of each. (b) Which are unbiased and consistent? (c) Evaluate for $\theta=10$, $n=10$ and the relative efficiency of $\hat\theta_3$ with respect to $\hat\theta_1$.

**Given.** For $U(0,\theta)$: $E[X]=\theta/2$, $\mathrm{Var}(X)=\theta^2/12$.

**Approach.** The first estimator comes from the mean. The maximum needs its own distribution: derive its CDF and PDF, then moments (Section 4.8).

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
So $2\bar X$ needs about four times as many observations as the corrected maximum for the same precision, and the ratio grows with $n$ (variance of order $1/n^2$ against $1/n$). The simulation of Section 5.1 agrees with all entries.

**Interpretation.** (i) The biased $\hat\theta_2$ has lower MSE than the unbiased $\hat\theta_1$ ($1.515$ vs $3.333$): unbiasedness is not everything. (ii) Correcting $\hat\theta_2$'s bias gives $\hat\theta_3$, which wins on both counts and is the MVUE here ($X_{(n)}$ is complete and sufficient, so Lehmann-Scheffe applies). (iii) $2\bar X$ is not a function of the sufficient statistic $X_{(n)}$ and is therefore inefficient, consistent with Rao-Blackwell.

### 6.2 Mean versus median for normal data

**Problem.** For $n=101$ iid $N(\mu,1)$ observations compare the sample mean and the sample median as estimators of $\mu$.

**Given.** Both are unbiased by symmetry. $\mathrm{Var}(\bar X)=1/n=0.0099$.

**Approach.** Efficiency is the variance ratio. For the median of a continuous distribution with density $f$ the large-sample variance is $\dfrac{1}{4n f(\mu)^2}$ (a standard result, supplementary); for $N(\mu,1)$, $f(\mu)=1/\sqrt{2\pi}$.

**Step 1.** $\mathrm{Var}(\text{median})\approx\dfrac{2\pi}{4n}=\dfrac{\pi}{2n}=\dfrac{1.5708}{101}=0.01555$.

**Step 2.** Efficiency of the median relative to the mean: $\dfrac{1/n}{\pi/(2n)}=\dfrac2\pi=0.637$.

**Interpretation.** The median needs about $1/0.637=1.57$ times as many observations as the mean for the same precision when the data are exactly normal (Section 5.3 measures $0.01560$ and efficiency $0.642$). The price buys robustness: for Laplace data the median is the better estimator (efficiency $1.7$ at $n=101$).

### 6.3 Bias and consistency of the variance estimators

**Problem.** For $n=5$ observations from a distribution with $\sigma^2=4$, find the bias of $S_n^2$, the expected value of $S^2$, and decide which estimators are consistent: $X_1$ for $\mu$, $\bar X$ for $\mu$, $S_n^2$ for $\sigma^2$.

**Given.** $n=5$, $\sigma^2=4$; normal data for the variance formula.

**Step 1.** $E[S_n^2]=\frac{n-1}{n}\sigma^2=\frac45\times4=3.2$, bias $-0.8$. $E[S^2]=4$.

**Step 2 (consistency).** $X_1$: $\mathrm{Var}=\sigma^2$ does not go to $0$, so $P(\lvert X_1-\mu\rvert>\varepsilon)$ does not vanish. Not consistent (but unbiased). $\bar X$: unbiased and $\mathrm{Var}=\sigma^2/n\to0$. Consistent. $S_n^2$: bias $-\sigma^2/n\to0$ and (normal data) $\mathrm{Var}=\frac{2(n-1)\sigma^4}{n^2}\to0$. Consistent though biased.

**Interpretation.** Consistency and unbiasedness are independent properties: $X_1$ is unbiased but not consistent, $S_n^2$ is consistent but biased. For $n=10$ the simulated bias of $S_n^2$ is $-0.40$ (theory $-\sigma^2/n=-0.4$) and vanishes with $n$ (Section 5.2).

---

## 7. Comparative Analysis

### 7.1 Estimator properties

| Property | Question | Quantity | Sample size needed | Preserved by transformation? |
|---|---|---|---|---|
| Unbiasedness | right on average? | $E\hat\theta-\theta$ | any $n$ | no (only linear maps) |
| Consistency | right with infinite data? | $\hat\theta_n\xrightarrow{P}\theta$ | large $n$ | yes (continuous maps) |
| Efficiency | how precise? | $\mathrm{Var}$ ratio or CRLB/Var | any $n$ | not in general |
| Sufficiency | uses all the data's information? | factorisation | any $n$ | functions of $T$ (one-to-one) |
| MSE | overall accuracy | $\mathrm{Var}+\mathrm{Bias}^2$ | any $n$ | no |

### 7.2 Estimators of $\theta$ in $U(0,\theta)$ (n = 10, $\theta$ = 10)

| Estimator | Unbiased | Consistent | Function of sufficient statistic | MSE |
|---|---|---|---|---|
| $2\bar X$ | yes | yes | no | $3.333$ |
| $X_{(n)}$ | no | yes | yes | $1.515$ |
| $\frac{n+1}{n}X_{(n)}$ | yes | yes | yes (MVUE) | $0.833$ |

### 7.3 Variance estimators (normal data, $n=10$)

| Divisor $d$ | Bias | MSE (units $\sigma^4$) | Remark |
|---|---|---|---|
| $n-1$ | $0$ | $0.2222$ | unbiased; convention |
| $n$ | $-\sigma^2/n$ | $0.1900$ | MLE for normal data |
| $n+1$ | $-2\sigma^2/(n+1)$ | $0.1818$ | minimum MSE |

### 7.4 Unbiased versus minimum-MSE thinking

| | Unbiased / MVUE | Minimum MSE |
|---|---|---|
| Goal | no systematic error; then smallest variance | smallest total squared error |
| Class | restricted to unbiased estimators | all estimators |
| Existence | may not exist | exists for each $\theta$ but depends on $\theta$ |
| Typical result | $S^2$, $\bar X$ | shrunken estimators, regularisation |
| When preferred | reporting, unbiased gradient estimates | prediction, small samples |

The fundamental difference: unbiasedness is a *constraint*, MSE is an *objective*. Imposing the constraint makes the problem solvable (one best estimator), but may exclude estimators that are better overall.

---

## 8. Real-World Applications and Case Studies

**Descriptive statistics in every library.** `numpy.var` uses divisor $n$ by default (`ddof=0`) while `pandas` uses $n-1$ (`ddof=1`): the bias issue of Section 4.1 is exactly this discrepancy, and it matters for small samples.

**Regularisation in machine learning.** Ridge regression and weight decay deliberately introduce bias to reduce variance; the shrinkage estimator $(S+1)/(n+2)$ for a proportion (Laplace smoothing) is the simplest example and is used in naive Bayes to avoid zero probabilities. The criterion is MSE or test error, not unbiasedness.

**Stochastic gradient descent.** A mini-batch gradient is an unbiased estimator of the full-batch gradient (an average of $b$ per-example gradients), with variance falling like $1/b$. Consistency and unbiasedness together justify convergence arguments.

**Estimating the size of a population (German tank problem).** The serial numbers of captured tanks form a sample from $U(1,N)$. The estimator $\frac{n+1}{n}X_{(n)}-1$ (the discrete analogue of $\hat\theta_3$) was used in the Second World War, and was far more accurate than the mean-based $2\bar X-1$, as Section 6.1 shows.

**Choosing a location estimator.** Mean versus median: the mean is the efficient choice for normal data, the median for heavy-tailed data such as incomes or latency (Section 5.3), and robust M-estimators interpolate.

**Complete scenario: streaming counters.** A web service counts error events per minute (Poisson). To estimate the probability of a minute with no errors, $e^{-\lambda}$, from $n$ minutes, the crude indicator $\mathbf 1\{X_1=0\}$ uses one minute. The Rao-Blackwell estimator $((n-1)/n)^T$ uses only the running total $T$ and reduces the variance thirteen-fold for $n=5$ (Section 5.2), with the same unbiasedness: sufficiency means only the counter must be stored.

**Limitations.** All guarantees assume an iid sample from the assumed family; correlated data, outliers and model misspecification can invalidate "optimal" estimators.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Confusing estimator and estimate, or reading "unbiased" as a property of one result. $E[\hat\theta]=\theta$ is a statement about the average over repeated samples; a particular estimate can be far off. The parameter $\theta$ is a constant; the randomness lives in $\hat\theta$. Also, unbiased does **not** mean best: compare variance and MSE.

> **Watch Out:** Using $\mathrm{MSE}=\mathrm{Var}$ for a biased estimator, or forgetting to **square** the bias. Correct: $\mathrm{MSE}=\mathrm{Var}+\mathrm{Bias}^2$. In Section 6.1, $\hat\theta_2$ has $\mathrm{Var}=0.689$ but $\mathrm{MSE}=1.515$.

> **Watch Out:** Assuming unbiasedness survives a transformation. $S^2$ is unbiased for $\sigma^2$ but $S$ is biased for $\sigma$ ($E[S]=0.9726\sigma$ at $n=10$, Section 5.1); $1/\bar X$ is biased for $1/\mu$.

> **Watch Out:** Dividing by $n$ and calling it the unbiased variance, or dividing by $n-1$ and calling it the minimum-MSE choice. $\frac1{n-1}\sum(X_i-\bar X)^2$ is the unbiased one; for normal data the divisor that minimises MSE is $n+1$. Which one is "right" depends on the criterion asked for.

> **Watch Out:** Claiming "consistent implies unbiased" or the reverse. They are independent properties: a single $X_1$ is unbiased but not consistent; $S_n^2$ is biased but consistent.

> **Watch Out:** Expecting a universally best estimator. Two estimators' MSE curves can cross (the shrunken proportion estimator beats $S/n$ at $p=0.5$ and loses at $p=0.1$), and the best choice depends on the unknown parameter. Optimality is meaningful only within a stated class (e.g. unbiased estimators).

> **Watch Out:** Using the factorisation theorem with a factor $h$ that depends on $\theta$, or forgetting the support. For $U(0,\theta)$ the indicator $\mathbf 1\{x_{(n)}\le\theta\}$ depends on $\theta$ and belongs to $g$; the sufficient statistic is the maximum, not the mean.

---

## 10. Exam-Oriented Questions and Solved Problems

(The $U(0,\theta)$ example of Section 6.1 is also a model exam answer.)

### Q1 (MSE of variance estimators)

For a sample of size $n=10$ from a normal distribution with variance $\sigma^2$, compare the estimators $\hat\sigma_d^2=\frac1d\sum(X_i-\bar X)^2$ for divisors $d=n-1,\ n,\ n+1$, using the fact that $\frac{\sum(X_i-\bar X)^2}{\sigma^2}\sim\chi^2_{n-1}$ (mean $n-1$, variance $2(n-1)$).

**Solution.** Let $Q=\sum(X_i-\bar X)^2$, so $E[Q]=(n-1)\sigma^2$ and $\mathrm{Var}(Q)=2(n-1)\sigma^4$. For $\hat\sigma^2_d=Q/d$:
$$\mathrm{Bias}=\frac{(n-1)-d}{d}\sigma^2,\qquad\mathrm{Var}=\frac{2(n-1)}{d^2}\sigma^4.$$

| $d$ | Bias | Variance | MSE |
|---|---|---|---|
| $n-1=9$ | $0$ | $2\sigma^4/9=0.2222\sigma^4$ | $0.2222\sigma^4$ |
| $n=10$ | $-\sigma^2/10$ | $18\sigma^4/100=0.18\sigma^4$ | $0.18+0.01=0.19\sigma^4$ |
| $n+1=11$ | $-2\sigma^2/11$ | $18\sigma^4/121=0.1488\sigma^4$ | $0.1488+0.0331=0.1818\sigma^4$ |

General closed forms: $\mathrm{MSE}(d=n-1)=\frac{2\sigma^4}{n-1}$, $\mathrm{MSE}(d=n)=\frac{(2n-1)\sigma^4}{n^2}$, $\mathrm{MSE}(d=n+1)=\frac{2\sigma^4}{n+1}$. Simulation (Section 5.1) gives $0.2221,\ 0.1899,\ 0.1818$ in units of $\sigma^4$.

Conclusion: the unbiased divisor $n-1$ has the **largest** MSE of the three, and $n+1$ the smallest. Biased estimators that shrink slightly are better in MSE, a standard bias-variance trade-off. Use $n-1$ when unbiasedness is required (the standard textbook convention).

### Q2 (shrinkage for a proportion: no estimator is uniformly best)

For $S\sim\mathrm{Bin}(n,p)$ with $n=10$, compare $\hat p_1=S/n$ and $\hat p_2=\dfrac{S+1}{n+2}$ at $p=0.5$ and $p=0.1$.

**Solution.** For $\hat p_1$: unbiased, $\mathrm{MSE}=p(1-p)/n$. For $\hat p_2$: $E[\hat p_2]=\dfrac{np+1}{n+2}$, so
$$\mathrm{Bias}=\frac{np+1}{n+2}-p=\frac{1-2p}{n+2},\qquad\mathrm{Var}=\frac{np(1-p)}{(n+2)^2}.$$

| $p$ | $\mathrm{MSE}(\hat p_1)$ | Bias$^2$ of $\hat p_2$ | Var of $\hat p_2$ | $\mathrm{MSE}(\hat p_2)$ |
|---|---|---|---|---|
| $0.5$ | $0.025$ | $0$ | $2.5/144=0.01736$ | $0.01736$ |
| $0.1$ | $0.009$ | $(0.8/12)^2=0.00444$ | $0.9/144=0.00625$ | $0.01069$ |

At $p=0.5$ the shrunken estimator wins (it pulls the estimate toward $\tfrac12$, which is exactly right there), but at $p=0.1$ the unbiased $\hat p_1$ wins. The MSE curves cross, so **neither estimator dominates**: with MSE as criterion there is no uniformly best estimator in the full class. Restricted to unbiased estimators, $\hat p_1$ is the MVUE. The exact values of Section 5.2 ($0.01736$ and $0.01069$ for $\hat p_2$; $0.025$ and $0.009$ for $\hat p_1$) agree.

### Q3 (sufficiency and Rao-Blackwell improvement)

$X_1,\dots,X_n$ iid $\mathrm{Poisson}(\lambda)$. We want to estimate $\theta=P(X=0)=e^{-\lambda}$. (a) Show that $W=\mathbf 1\{X_1=0\}$ is unbiased. (b) Find $W^*=E[W\mid T]$ with $T=\sum X_i$. (c) Compare variances for $n=5$, $\lambda=2$.

**Solution.**

(a) $E[W]=P(X_1=0)=e^{-\lambda}$: unbiased, but it ignores $X_2,\dots,X_n$.

(b) $T=\sum X_i$ is sufficient (factorisation, Section 2.4), and $T\sim\mathrm{Poisson}(n\lambda)$. Given $T=t$, the $t$ events are spread among the $n$ variables as $\mathrm{Multinomial}\big(t;\tfrac1n,\dots,\tfrac1n\big)$ (this conditional law is free of $\lambda$: sufficiency), so $X_1\mid T=t\sim\mathrm{Bin}(t,\tfrac1n)$ and
$$W^*=P(X_1=0\mid T)=\Big(1-\frac1n\Big)^T=\Big(\frac{n-1}{n}\Big)^T.$$
Check unbiasedness: the Poisson generating function $E[s^T]=e^{n\lambda(s-1)}$ at $s=\frac{n-1}{n}$ gives $e^{-\lambda}$. (Complete sufficiency of $T$ makes $W^*$ the MVUE.) Example: $n=5$, $T=3$ gives $W^*=(0.8)^3=0.512$.

(c) $\mathrm{Var}(W)=e^{-\lambda}(1-e^{-\lambda})=0.1353\times0.8647=0.1170$. For $W^*$: $E[W^{*2}]=E[s^{2T}]=e^{n\lambda(s^2-1)}$ with $s^2=0.64$, so $E[W^{*2}]=e^{10(-0.36)}=e^{-3.6}=0.02732$ and
$$\mathrm{Var}(W^*)=0.02732-e^{-4}=0.02732-0.01832=0.0090.$$
The variance falls about thirteen-fold ($0.1170\to0.0090$), with no loss of unbiasedness. The simulation of Section 5.2 gives $0.1173$ and $0.0090$.

### Q4 (consistency without unbiasedness)

Show that $S_n^2=\frac1n\sum(X_i-\bar X)^2$ is a consistent estimator of $\sigma^2$ for normal data although it is biased, and find the smallest $n$ for which the relative bias $\lvert\mathrm{Bias}\rvert/\sigma^2$ is at most $1\%$.

**Solution.** $E[S_n^2]=\frac{n-1}{n}\sigma^2$, so $\mathrm{Bias}=-\sigma^2/n\to0$. With $Q/\sigma^2\sim\chi^2_{n-1}$, $\mathrm{Var}(S_n^2)=\frac{2(n-1)\sigma^4}{n^2}\to0$. Hence $\mathrm{MSE}=\mathrm{Var}+\mathrm{Bias}^2\to0$ and by Markov (Section 4.3) $S_n^2\xrightarrow{P}\sigma^2$. Relative bias $1/n\le0.01$ requires $n\ge100$. Check with Section 5.2: at $n=100$ the simulated bias $-0.0466$ for $\sigma^2=4$ is about $1.2\%$ of $4$ (theory $1\%$, i.e. $-0.04$).

### Q5 (efficiency and sample size)

Two unbiased estimators of the same parameter have variances $\dfrac{4}{n}$ and $\dfrac{9}{n}$. (a) Find the relative efficiency. (b) How many observations does the second need to match the precision of the first with $n=50$? (c) Is the first necessarily the MVUE?

**Solution.**

(a) $\mathrm{eff}=\dfrac{\mathrm{Var}_2}{\mathrm{Var}_1}=\dfrac{9/n}{4/n}=2.25$ in favour of the first estimator.

(b) Equal variances: $\dfrac{9}{n_2}=\dfrac{4}{50}\Rightarrow n_2=112.5\to113$ observations, i.e. $2.25$ times as many.

(c) Not necessarily. It beats the second one, but a third estimator might have smaller variance. It is the MVUE only if it is a function of a complete sufficient statistic or attains the Cramer-Rao bound (Topic 8).

---

## 11. Independent Practice Questions

1. Let $X_1,\dots,X_n$ be iid with mean $\mu$ and variance $\sigma^2$. (a) Prove that $\sum_i(X_i-\bar X)^2=\sum_i(X_i-\mu)^2-n(\bar X-\mu)^2$ and use it to show $S^2$ is unbiased for $\sigma^2$. (b) Prove $\mathrm{MSE}(\hat\theta)=\mathrm{Var}(\hat\theta)+\mathrm{Bias}^2$. (c) Show that the weighted estimator $\hat\mu_c=c\bar X$ has MSE smaller than $\bar X$ for some $c<1$ when $\mu\ne0$, and find the optimal $c$ in terms of $\mu$, $\sigma^2$ and $n$; explain why it is not a usable estimator.

2. Let $X_1,\dots,X_n$ be iid with density $f(x;\theta)=\theta x^{\theta-1}$ for $0<x<1$ ($\theta>0$). Use the factorisation theorem to find a sufficient statistic for $\theta$. Then, for $\hat\theta_a=\dfrac{n}{-\sum\ln X_i}$ and $\hat\theta_b=\dfrac{n-1}{-\sum\ln X_i}$, determine which is unbiased and compare their MSEs for $n=10$.

3. Two unbiased estimators of a mean $\mu$ from $n=2m$ normal observations are $\hat\mu_A=\bar X$ (all observations) and $\hat\mu_B=\bar X_{\text{odd}}$ (the mean of the odd-numbered observations only). (a) Find their variances and the relative efficiency of $\hat\mu_A$ with respect to $\hat\mu_B$. (b) Interpret the efficiency in terms of sample size. (c) Is $\hat\mu_B$ consistent? Justify using the bias-and-variance criterion.

4. Let $X_1,\dots,X_n$ be iid exponential with mean $\theta$ (density $\frac1\theta e^{-x/\theta}$, $x>0$). Compare $\hat\theta_1=\bar X$ and $\hat\theta_2=n\min_iX_i$: show that both are unbiased, find their variances, and decide which is more efficient and by what factor. Identify a sufficient statistic and explain how your answer relates to Rao-Blackwell.

5. For a sample of size $n=4$ from $N(\mu,\sigma^2)$ the sample standard deviation $S$ satisfies $E[S]=c_4\sigma$ with $c_4=\sqrt{\dfrac{2}{n-1}}\dfrac{\Gamma(n/2)}{\Gamma((n-1)/2)}$. Evaluate $c_4$ for $n=4$, find the bias of $S$ as an estimator of $\sigma$, construct an unbiased estimator of $\sigma$, and explain why this does not contradict the unbiasedness of $S^2$.

---

## 12. Quick Revision Sheet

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

*Legend:* $\hat\theta$ estimator, $\theta$ parameter, $Q=\sum(X_i-\bar X)^2$, $d$ divisor, $n$ sample size.

### Properties and relationships

| Property | Meaning | Key facts |
|---|---|---|
| Unbiased | $E\hat\theta=\theta$ for all $\theta$ | not preserved by nonlinear maps; may be poor |
| Consistent | $\hat\theta_n\xrightarrow{P}\theta$ | Bias $\to0$ and Var $\to0$ suffices |
| Sufficient | contains all information about $\theta$ | Rao-Blackwell: $E[W\mid T]$ never has larger variance |
| MVUE | unbiased with smallest variance for all $\theta$ | via complete sufficient statistic (Lehmann-Scheffe) or CRLB attainment |
| Efficient | variance reaches CRLB | $\mathrm{eff}=\mathrm{CRLB}/\mathrm{Var}\le1$ (Topic 8) |

### Standard results from the notes

| Model | Result |
|---|---|
| $U(0,\theta)$ | $2\bar X$: unbiased, $\theta^2/(3n)$. $X_{(n)}$: bias $-\theta/(n+1)$, MSE $\frac{2\theta^2}{(n+1)(n+2)}$. $\frac{n+1}{n}X_{(n)}$: MVUE, variance $\frac{\theta^2}{n(n+2)}$; relative efficiency vs $2\bar X$ is $(n+2)/3$ |
| Bernoulli | $\hat p=\bar X$ MVUE; $\sum X_i$ sufficient; $(S+1)/(n+2)$ biased but lower MSE near $p=\tfrac12$ |
| Poisson | $\sum X_i$ sufficient; $((n-1)/n)^T$ is the MVUE of $e^{-\lambda}$ |
| Normal location | mean vs median: median efficiency $2/\pi$ |

### Exam decision rules

1. Quote bias, variance and MSE; with bias present, MSE is the fair comparison.
2. Unbiased estimators are compared by variance only; the one with smaller variance is more efficient.
3. To show consistency: show $\mathrm{Bias}\to0$ and $\mathrm{Var}\to0$ (or use the WLLN).
4. To find a sufficient statistic: factorise the joint density and read off $T$.
5. To improve an unbiased estimator: condition on a sufficient statistic (Rao-Blackwell).
6. Unbiased $\ne$ best; biased $\ne$ bad; consistent and unbiased are independent properties.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 6 (sampling distributions, LLN, standard error), Topic 5 (variance of sums), conditional expectation (tower law, Topic 5).

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 8, Cramer-Rao inequality | a lower bound on the variance of unbiased estimators: absolute efficiency and certification of MVUEs |
| Topic 9, maximum likelihood | a systematic recipe for estimators; consistent, asymptotically efficient and invariant to transformation |
| Topics 10 and 11, intervals and tests | built from the sampling distribution of an estimator and its standard error |
| EAI 6103 | bias-variance trade-off, regularisation, SGD gradient estimators, bootstrap |

**Suggested reading (established textbooks).**

- G. Casella and R. L. Berger, *Statistical Inference* (Chapter 7: point estimation; Chapter 6: sufficiency).
- V. K. Rohatgi and A. K. Md. Ehsanes Saleh, *An Introduction to Probability and Statistics* (point estimation chapters).
- S. Ross, *A First Course in Probability* (sampling and parameter estimation, supplementary reading).
- E. L. Lehmann and G. Casella, *Theory of Point Estimation* (completeness, Lehmann-Scheffe; advanced, supplementary).
- T. Hastie, R. Tibshirani and J. Friedman, *The Elements of Statistical Learning* (bias-variance decomposition; supplementary).
