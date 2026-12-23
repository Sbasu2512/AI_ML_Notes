# Testing of Hypotheses

*EMC 5103 – Probability and Statistics*

> **Intuition:** A hypothesis test is a courtroom for a claim about a population. We start by assuming the claim ("nothing unusual is going on") is true, then ask whether the data we actually got would be very surprising under that assumption. If the data are surprising enough, we reject the claim; if not, we say we lack evidence against it, which is not the same as proving it. Because data are random we can wrongly convict an innocent claim (**Type I error**) or acquit a guilty one (**Type II error**); the theory of testing is about controlling and balancing those two mistakes.

## 1. Introduction and Overview

**What the topic is about.** Statistical hypotheses and their formulation ($H_0$ versus $H_1$, simple and composite, one- and two-sided), the test statistic and its null distribution, the critical region and decision rule, Type I and Type II errors, the significance level and the p-value, the power function and sample-size planning, the Neyman-Pearson lemma, and the distinction between practical and statistical significance.

**Why it is important.** Decisions under uncertainty ("is the new design better?", "is the machine off target?", "is this feature predictive?") must be made from noisy samples. Hypothesis testing gives a disciplined procedure with a controlled false-positive rate, and the power analysis says how much data is needed to detect an effect worth detecting.

**The problem it addresses.** Given data and a claim about the population, decide whether the data contradict the claim strongly enough to reject it, while keeping the probability of wrongly rejecting a true claim below a stated level, and while knowing how likely we are to detect a real departure.

**Relevance within the subject.** It builds on Topic 6 (sampling distributions, CLT), Topic 10 (a test is the dual of a confidence interval) and Topic 9 (the likelihood ratio). It leads to Topic 12 (statistical reasoning for AI: A/B tests, multiple testing, effect sizes, p-hacking).

**Prerequisites.** Normal and $t$ distributions; sampling distribution of the mean and of a proportion; likelihood; confidence intervals.

**Major components.**

```mermaid
flowchart TD
    T["Testing of hypotheses"]
    T --> H["Hypotheses<br/>H0, H1, one or two sided"]
    T --> S["Test statistic<br/>and null distribution"]
    S --> C["Critical region,<br/>decision rule"]
    C --> E["Type I and II errors,<br/>significance level alpha"]
    S --> P["p-value"]
    E --> W["Power function,<br/>sample size"]
    W --> N["Neyman-Pearson lemma<br/>most powerful tests"]
    P --> Q["Practical versus<br/>statistical significance"]
```

*Topic hierarchy. Hypotheses and a test statistic produce a decision rule (critical region or p-value), whose error probabilities lead to power and optimal tests; interpretation closes the topic.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Statistical hypotheses: $H_0$ and $H_1$

**Definition.** A **statistical hypothesis** is a statement about the distribution of the data, usually about a parameter $\theta$. A **simple** hypothesis completely specifies the distribution (e.g. $\mu=500$ with $\sigma$ known); a **composite** hypothesis leaves some freedom (e.g. $\mu>500$). A test decides between two competing hypotheses.

**Intuition.** $H_0$ is the "innocent until proven guilty" default; $H_1$ is the claim that needs evidence.

**Purpose and significance.** The asymmetry between the two hypotheses is what allows the false-positive rate to be controlled: probabilities are computed assuming $H_0$ only.

**Detailed explanation.**

| | Meaning | Role |
|---|---|---|
| **Null hypothesis** $H_0$ | the default, "no effect / no difference / status quo" claim, usually containing equality ($=,\le,\ge$) | assumed true while computing probabilities; rejected only on strong evidence |
| **Alternative hypothesis** $H_1$ (or $H_a$) | what we suspect or want to show | accepted only if the data contradict $H_0$ |

*Formulation advice.* Put the claim you hope to *demonstrate* in $H_1$ (burden of proof is on the data), and state hypotheses **before** seeing the data. Example: a manufacturer claims bottles contain $500$ ml; an inspector who suspects under-filling tests $H_0:\mu=500$ against $H_1:\mu<500$.

**Types.** Simple versus simple (Neyman-Pearson setting), simple versus composite, composite versus composite.

**Formulation.** *Legend:* $\theta$: parameter; $\theta_0$: null value. *Meaning:* $H_0:\theta=\theta_0$ (or $\le,\ge$), $H_1:\theta\ne,>,<\theta_0$. *Reasoning:* only the null distribution is used to calibrate the test. *Assumptions:* a parametric model. *Use:* state hypotheses first. *Example:* $H_0:\mu=500$ versus $H_1:\mu\ne500$.

**Short example.** A new page design is expected to raise the conversion rate above the current $12\%$: $H_0:p=0.12$ (or $p\le0.12$), $H_1:p>0.12$.

**Visual representation.**

```mermaid
flowchart LR
    C["Claim of interest"] --> A["Put the claim in H1<br/>(burden of proof)"]
    D["Default / status quo"] --> B["Put the default in H0"]
    A --> T["Test: reject H0 only on<br/>strong evidence"]
    B --> T
```

*The asymmetric roles: the null is protected, and the alternative must earn acceptance.*

**Practical relevance.** In an A/B test the null is "no difference between variants"; rejecting it is the evidence required to ship.

### 2.2 One-sided and two-sided tests

**Definition.** A **two-sided** test has $H_1:\theta\ne\theta_0$ and rejects for extreme values in either tail; a **one-sided** (right- or left-tailed) test has $H_1:\theta>\theta_0$ or $H_1:\theta<\theta_0$.

**Intuition.** The direction of $H_1$ decides where the "surprising" region of the null distribution lies.

**Purpose and significance.** Matching the test to the question concentrates the rejection probability where the alternative lies, increasing power in that direction.

**Detailed explanation.**

| Type | Hypotheses | Rejects when |
|---|---|---|
| Two-sided | $H_0:\theta=\theta_0$ vs $H_1:\theta\ne\theta_0$ | statistic is extreme in **either** tail |
| Right-tailed | $H_0:\theta\le\theta_0$ vs $H_1:\theta>\theta_0$ | statistic is large |
| Left-tailed | $H_0:\theta\ge\theta_0$ vs $H_1:\theta<\theta_0$ | statistic is small |

Use a one-sided test only when a deviation in the other direction is irrelevant or impossible, decided in advance. A two-sided test is the default.

**Types.** Two-sided, right-tailed, left-tailed.

**Formulation.** *Legend:* $\alpha$: level. *Meaning:* the critical region has probability $\alpha$ under $H_0$, split as $\alpha/2+\alpha/2$ (two-sided) or $\alpha$ in one tail. *Reasoning:* the region is placed where the alternative would put the statistic. *Assumptions:* direction fixed in advance. *Use:* choose before data. *Example:* under-fill test is left-tailed.

**Short example.** For $\alpha=0.05$ with $N(0,1)$ null: two-sided critical values $\pm1.96$; right-tailed $z>1.645$.

**Visual representation.**

```mermaid
flowchart LR
    A["H1: theta not equal theta0"] --> B["reject in both tails<br/>alpha/2 each"]
    C["H1: theta greater than theta0"] --> D["reject in the right tail<br/>alpha"]
    E["H1: theta less than theta0"] --> F["reject in the left tail<br/>alpha"]
```

*Where the rejection region sits for each form of the alternative.*

**Practical relevance.** Choosing a one-sided test after seeing which direction the data went doubles the real Type I error: it is a form of p-hacking.

### 2.3 Test statistic and null distribution

**Definition.** A **test statistic** $T=T(X_1,\dots,X_n)$ summarises the evidence against $H_0$. Its distribution **assuming $H_0$ is true** is the **null (reference) distribution**; it must be fully known so that probabilities can be computed.

**Intuition.** The statistic measures "how far from $H_0$" the data are in standardised units; the null distribution says how far is far.

**Purpose and significance.** It reduces the data to one number whose behaviour under $H_0$ is known.

**Detailed explanation.**

| Setting | Test statistic | Null distribution |
|---|---|---|
| Mean, $\sigma$ known (normal or large $n$) | $Z=\dfrac{\bar X-\mu_0}{\sigma/\sqrt n}$ | $N(0,1)$ |
| Mean, $\sigma$ unknown (normal) | $T=\dfrac{\bar X-\mu_0}{S/\sqrt n}$ | $t_{n-1}$ |
| Proportion (large $n$) | $Z=\dfrac{\hat p-p_0}{\sqrt{p_0(1-p_0)/n}}$ | approx $N(0,1)$ |

Note that for a proportion test the standard error uses $p_0$ (the value assumed under $H_0$), unlike the confidence interval, which uses $\hat p$.

**Types.** $z$, $t$, $\chi^2$ and $F$ statistics (the last two in the wider subject); likelihood-ratio statistics (Section 2.8).

**Formulation.** *Legend:* $\mu_0$: null mean; $\bar X$: sample mean; $S$: sample standard deviation; $p_0$: null proportion. *Meaning:* standardised distance between estimate and null value. *Reasoning:* the same pivots as for confidence intervals (Topic 10), evaluated at $\theta_0$. *Assumptions:* normal data (exact) or large $n$ (approximate). *Use:* choose by what is known about $\sigma$. *Example:* $z=\frac{503.2-500}{8/6}=2.40$.

**Short example.** Coin: $60$ heads in $100$ tosses under $p_0=0.5$: $z=\frac{0.60-0.50}{\sqrt{0.25/100}}=2.00$.

**Visual representation.**

```mermaid
flowchart LR
    D["Data"] --> S["Test statistic t_obs"]
    N["Null distribution (H0 true)"] --> C["Where does t_obs fall?"]
    S --> C
    C --> R["Typical: no evidence against H0"]
    C --> X["Extreme tail: evidence against H0"]
```

*The statistic is judged against its null distribution: typical values support $H_0$, extreme tail values count against it.*

**Practical relevance.** Software reports the statistic, the degrees of freedom and the p-value; understanding the null distribution lets you check that the test's assumptions fit.

### 2.4 Critical region and decision rule

**Definition.** The **critical (rejection) region** $C$ is the set of values of the test statistic for which we reject $H_0$; its complement is the **acceptance (non-rejection) region**. The boundaries are **critical values**. The **decision rule** is: reject $H_0$ iff $T\in C$.

**Intuition.** The critical region is the part of the null distribution so unlikely that landing there is taken as evidence against $H_0$.

**Purpose and significance.** It makes the decision objective and fixes the Type I error before the data are seen.

**Detailed explanation.** The region is chosen so that $P_{H_0}(T\in C)=\alpha$ and so that it is concentrated where $H_1$ would send the statistic. The standard procedure:

```mermaid
flowchart TD
    A["State H0 and H1 (one- or two-sided)"] --> B["Choose significance level alpha"]
    B --> C["Choose test statistic T and null distribution"]
    C --> D["Compute t_obs from the data"]
    D --> E["Critical-value method:<br/>is t_obs in the critical region?"]
    D --> F["p-value method:<br/>is p <= alpha?"]
    E --> G{"Reject H0?"}
    F --> G
    G -- yes --> H["Conclude: data give evidence for H1<br/>at level alpha"]
    G -- no --> I["Conclude: insufficient evidence<br/>against H0 (not proof of H0)"]
```

Both the critical-value method and the p-value method give the same decision. Always state the conclusion in the context of the problem, mention the level, and phrase a non-rejection as "insufficient evidence", never "$H_0$ is true".

**Types.** Critical region in terms of the statistic ($\lvert Z\rvert>1.96$) or of the estimate ($\bar X>502.61$); randomised regions for discrete data (supplementary).

**Formulation.** *Legend:* $C$: critical region; $c$: critical value. *Meaning:* $P_{H_0}(T\in C)=\alpha$. *Reasoning:* quantiles of the null distribution. *Assumptions:* null distribution known. *Use:* two equivalent methods. *Example:* $502.61$ and $497.39$ for the bottling test.

**Short example.** Bottling: reject if $\bar X>500+1.96\times1.3333=502.61$ or $\bar X<497.39$; the observed $503.2$ is in the region.

**Practical relevance.** Regions expressed in terms of the raw estimate are convenient for quality-control charts and alarm thresholds.

### 2.5 Type I and Type II errors; significance level

**Definition.**

| | $H_0$ true | $H_0$ false ($H_1$ true) |
|---|---|---|
| **Reject $H_0$** | **Type I error** (false positive), probability $\alpha$ | correct, probability $1-\beta$ (**power**) |
| **Do not reject $H_0$** | correct, probability $1-\alpha$ | **Type II error** (false negative), probability $\beta$ |

$$\alpha=P(\text{reject }H_0\mid H_0\text{ true}),\qquad\beta=P(\text{do not reject }H_0\mid H_1\text{ true}).$$

**Intuition.** Analogy: $H_0$ = "defendant innocent". Type I = convict an innocent person; Type II = free a guilty one. A test controls Type I, so a failure to reject means "not enough evidence", not "proved true".

**Purpose and significance.** The two error probabilities quantify the risks of the two possible wrong decisions.

**Detailed explanation.** The **significance level** (or **size**) $\alpha$ is the maximum Type I error probability we are willing to tolerate, chosen **before** the test ($0.05$, $0.01$, $0.10$). The critical region is chosen to have exactly this size under $H_0$. For fixed $n$, $\alpha$ and $\beta$ trade off: shrinking the critical region (smaller $\alpha$) makes it harder to reject, so $\beta$ rises. Only a larger sample reduces both. For the bottling test at a true mean of $503$ ml: $\alpha=0.01\Rightarrow\beta=0.6277$; $0.05\Rightarrow0.3859$; $0.10\Rightarrow0.2725$; $0.20\Rightarrow0.1662$ (Section 5.2).

**Types.** Type I (false alarm), Type II (miss); the costs are problem-specific (a missed disease versus a false alarm).

**Formulation.** *Legend:* $\alpha$: size; $\beta$: Type II probability. *Meaning:* error rates of the procedure. *Reasoning:* $\alpha$ is computed under $H_0$, $\beta$ under a particular alternative. *Assumptions:* fixed decision rule. *Use:* choose $\alpha$ by the cost of a false positive. *Example:* $\alpha=0.05$.

**Short example.** A spam filter test: Type I = a good email flagged as spam; Type II = spam delivered. Lowering the threshold reduces one error and raises the other.

**Visual representation.**

```mermaid
flowchart TD
    D{"Decision"} -->|"reject H0"| R{"Truth"}
    D -->|"do not reject"| N{"Truth"}
    R -->|"H0 true"| T1["Type I error, prob alpha"]
    R -->|"H1 true"| P["Correct, power 1 - beta"]
    N -->|"H0 true"| OK["Correct, prob 1 - alpha"]
    N -->|"H1 true"| T2["Type II error, prob beta"]
```

*The four outcomes of a test: two correct decisions and two errors.*

**Practical relevance.** In medicine and safety the costs are asymmetric, so $\alpha$ and the target power are set accordingly rather than by the $0.05$ convention.

### 2.6 The p-value and its relation to $\alpha$

**Definition.** The **p-value** is the probability, **computed assuming $H_0$ is true**, of obtaining a test statistic at least as extreme (in the direction of $H_1$) as the one observed:
$$\text{right-tailed: }p=P(T\ge t_{\text{obs}}\mid H_0);\quad\text{two-sided: }p=2\,P(T\ge\lvert t_{\text{obs}}\rvert\mid H_0)\text{ for a symmetric null.}$$

**Intuition.** It measures how surprising the data are if $H_0$ were true; a small value means "this would rarely happen by chance under $H_0$".

**Purpose and significance.** It gives a graded measure of evidence and a decision rule independent of the chosen $\alpha$: reject $H_0$ at level $\alpha$ iff $p\le\alpha$.

**Detailed explanation.** **$\alpha$ versus $p$.** $\alpha$ is a *pre-chosen threshold* describing the procedure's error rate; $p$ is *computed from the data* and measures how surprising they are under $H_0$. Under a true $H_0$ and continuous $T$, $p$ is uniform on $(0,1)$, which is why $P(p\le\alpha)=\alpha$ (Section 5.2: each decile of the $p$-values holds $0.100$ of the samples; $P(p\le0.05)=0.0500$). Under a true alternative the $p$-values pile up near $0$ (at $\mu=503$ the median is $0.0243$).

**What the p-value is not:** it is not the probability that $H_0$ is true, nor the probability that the result happened "by chance", and $1-p$ is not the probability that $H_1$ is true. A small $p$ says the data are unusual *if* $H_0$ were true.

*Relation to confidence intervals.* A two-sided level-$\alpha$ test of $H_0:\theta=\theta_0$ rejects iff $\theta_0$ lies outside the $100(1-\alpha)\%$ confidence interval for $\theta$ (Topic 10).

**Types.** One-sided and two-sided p-values; exact p-values (binomial) versus approximate ones (normal).

**Formulation.** *Legend:* $t_{\text{obs}}$: observed statistic. *Meaning:* tail probability under $H_0$. *Reasoning:* the more extreme the data, the smaller the tail. *Assumptions:* null distribution correct. *Use:* compare with $\alpha$. *Example:* $z=2.40$: $p=2(0.0082)=0.0164$.

**Short example.** Coin with $60$ heads in $100$: $z=2.00$, $p=0.0455$ (normal approximation); the exact binomial two-sided p-value is $0.0569$ (Section 5.1), a reminder that the two methods can fall on opposite sides of $0.05$ in borderline cases.

**Visual representation.**

```mermaid
flowchart LR
    A["t_obs"] --> B["Tail area beyond t_obs<br/>under the null distribution"]
    B --> C["p-value"]
    C --> D{"p <= alpha ?"}
    D -- yes --> E["Reject H0"]
    D -- no --> F["Do not reject H0"]
```

*The p-value is the null tail area beyond the observed statistic; comparing it with $\alpha$ gives the decision.*

**Practical relevance.** Reporting the p-value (and an interval) is more informative than a bare "significant / not significant".

### 2.7 Power function, power and sample size

**Definition.** The **power function** of a test is $\pi(\theta)=P_\theta(\text{reject }H_0)$. For $\theta$ in $H_0$, $\pi(\theta)\le\alpha$ (it equals the size at the boundary); for $\theta$ in $H_1$, $\pi(\theta)=1-\beta(\theta)$ is the **power**: the probability of correctly detecting the effect.

**Intuition.** Power is the sensitivity of the test: if the effect is real and of a given size, how often will the test find it?

**Purpose and significance.** It tells whether a study can detect an effect worth detecting, and determines the sample size.

**Detailed explanation.** We want power high (conventionally $\ge0.8$ or $0.9$). *Power of the $z$ test.* For $H_0:\mu=\mu_0$ against a true mean $\mu$, define the standardised shift $\delta=\dfrac{(\mu-\mu_0)\sqrt n}{\sigma}$. The statistic $Z$ then has distribution $N(\delta,1)$, so:
$$\text{two-sided: }\pi(\mu)=P(Z>z_{\alpha/2}-\delta)+P(Z<-z_{\alpha/2}-\delta)\ \ (Z\sim N(0,1)),$$
$$\text{right-tailed: }\pi(\mu)=P(Z>z_\alpha-\delta).$$

| Factor | Effect on power |
|---|---|
| Larger true effect $\lvert\mu-\mu_0\rvert$ | increases |
| Larger sample size $n$ | increases ($\delta\propto\sqrt n$) |
| Smaller $\sigma$ (less noise) | increases |
| Larger $\alpha$ | increases (at the cost of more Type I errors) |
| One-sided instead of two-sided (correct direction) | increases |

*Sample size for given power.* To detect a true shift $\Delta=\lvert\mu-\mu_0\rvert$ with power $1-\beta$ using a two-sided level-$\alpha$ $z$ test:
$$n\ \ge\ \Big(\frac{(z_{\alpha/2}+z_\beta)\,\sigma}{\Delta}\Big)^2$$
(for a one-sided test replace $z_{\alpha/2}$ by $z_\alpha$). Because $n$ grows like $1/\Delta^2$, detecting an effect half as large needs four times the data (Section 5.2: $75,\ 299,\ 1196$ for shifts $3,\ 1.5,\ 0.75$). Round up.

**Types.** Power at a point alternative, power curve over all alternatives, and (in design) the minimum detectable effect for a given $n$.

**Formulation.** *Legend:* $\delta$: standardised shift; $z_\beta$: quantile for the Type II error. *Meaning:* the null distribution shifted by $\delta$. *Reasoning:* under the alternative $\bar X\sim N(\mu,\sigma^2/n)$, so $Z\sim N(\delta,1)$. *Assumptions:* $\sigma$ known or planning value. *Use:* design before data. *Example:* bottling, $\mu=503$: $\delta=2.25$, power $0.614$.

**Short example.** Power at $\mu=503$ rises with $n$: $0.3230$ at $n=16$, $0.6141$ at $36$, $0.9011$ at $75$ and $0.9958$ at $150$ (Section 5.2).

**Visual representation.**

```mermaid
flowchart LR
    E["Larger effect"] --> P["Higher power"]
    N["Larger n"] --> P
    S["Smaller sigma"] --> P
    A["Larger alpha"] --> P
    P --> B["Lower beta"]
```

*Four levers that raise power; only $n$ and $\sigma$ do so without extra false positives.*

**Practical relevance.** An under-powered study that fails to reject is uninformative; power analysis is a standard requirement for clinical trials and experiments.

### 2.8 The Neyman-Pearson lemma

**Definition.** For simple hypotheses $H_0:\theta=\theta_0$ versus $H_1:\theta=\theta_1$ with likelihood $L(\theta;\mathbf x)$, the **likelihood ratio** is
$$\Lambda(\mathbf x)=\frac{L(\theta_1;\mathbf x)}{L(\theta_0;\mathbf x)}.$$
**Neyman-Pearson lemma.** Let $C^*=\{\mathbf x:\Lambda(\mathbf x)>k\}$ where $k$ is chosen so that $P_{\theta_0}(\mathbf X\in C^*)=\alpha$. Then the test that rejects $H_0$ when $\mathbf x\in C^*$ is a **most powerful** (MP) test of size $\alpha$: no other test with size $\le\alpha$ has greater power at $\theta_1$.

**Intuition.** Rank the outcomes by "bang for the buck" $L_1/L_0$ (how much better $H_1$ explains them than $H_0$) and reject those with the highest ratio first, until the Type I budget $\alpha$ is used up. This is the optimal use of the budget.

**Purpose and significance.** It proves that the familiar tests are not arbitrary: they are optimal for their problem.

**Detailed explanation.** Large $\Lambda$ means the data are much better explained by $H_1$ than $H_0$. *Consequences.* Many likelihood ratios are monotone in a simple statistic, so the NP test reduces to a familiar one. For $N(\mu,\sigma^2)$ with $\sigma$ known and $\mu_1>\mu_0$: $\Lambda=\exp\!\big[\frac{(\mu_1-\mu_0)}{\sigma^2}\sum x_i-\frac{n(\mu_1^2-\mu_0^2)}{2\sigma^2}\big]$ increases with $\bar x$, so the MP test rejects when $\bar X>c$: exactly the right-tailed $z$ test. Because the rejection region $\{\bar X>c\}$ does not depend on $\mu_1$ (only on its being larger than $\mu_0$), that test is the **uniformly most powerful** (UMP) test for the composite $H_1:\mu>\mu_0$. (This extension needs a monotone likelihood ratio; there is generally no UMP test for two-sided alternatives.) The lemma needs simple hypotheses; for discrete data randomised tests may be needed to hit $\alpha$ exactly.

**Types.** MP (simple versus simple), UMP (composite one-sided with monotone likelihood ratio), likelihood-ratio tests (general composite; supplementary).

**Formulation.** *Legend:* $\Lambda$: likelihood ratio; $k$: cut-off; $C^*$: critical region. *Meaning:* reject where the data favour $H_1$ most strongly. *Reasoning:* Section 4.4. *Assumptions:* simple hypotheses. *Use:* derive the optimal test form. *Example:* Section 6.3.

**Short example.** $N(\mu,1)$, $H_0:\mu=0$ versus $H_1:\mu=1$: $\Lambda=e^{n\bar x-n/2}$, increasing in $\bar x$; with $n=4$ the MP test of size $0.05$ rejects when $\bar X>0.8224$, power $0.6388$. A two-sided test of the same size has power $0.5160$, lower, as the lemma requires (Section 5.3).

**Visual representation.**

```mermaid
flowchart TD
    A["Outcomes x"] --> B["Rank by Lambda(x) = L1 / L0"]
    B --> C["Add outcomes with highest ratio<br/>until P0(region) = alpha"]
    C --> D["Critical region C*"]
    D --> E["Most powerful test of size alpha"]
```

*The construction behind the lemma: fill the Type I budget with the most informative outcomes first.*

**Practical relevance.** It explains why $z$, $t$ and many other tests have the form they do and is the origin of likelihood-ratio testing in modern models.

### 2.9 Practical versus statistical significance (supplementary)

**Definition.** **Statistical significance** means "unlikely to be explained by chance alone" ($p\le\alpha$); **practical significance** means "large enough to matter".

**Intuition.** A test answers "is there an effect?", not "is the effect important?".

**Purpose and significance.** It prevents mistaking detectability for importance.

**Detailed explanation.** With a huge sample, tiny, irrelevant effects become statistically significant. Example: $\sigma=1$, $n=10^6$, observed shift $\bar x-\mu_0=0.003$ gives $z=0.003\times1000=3$ and a two-sided $p=0.0027$: "significant", but a $0.003\sigma$ effect is usually of no value. Conversely, a small study can miss an important effect (low power). Always report the **effect size and a confidence interval**, not only a $p$-value; and avoid searching through many tests until one is significant (multiple testing inflates Type I error: with $m$ independent true nulls at $\alpha=0.05$, $P(\text{at least one false positive})=1-0.95^m$, which is $0.40$ for $m=10$ and $0.92$ for $m=50$).

**Types.** Effect-size measures (difference in means, Cohen's $d$, relative lift), multiple-testing corrections (Bonferroni: use $\alpha/m$).

**Formulation.** *Legend:* $m$: number of tests. *Meaning:* family-wise error rate $1-(1-\alpha)^m$. *Reasoning:* independence of the tests. *Assumptions:* independent true nulls. *Use:* correct when many hypotheses are tested. *Example:* Bonferroni level $0.05/10=0.005$.

**Short example.** An A/B test on $2{,}000{,}000$ users finds a $0.05\%$ lift with $p=0.03$: statistically significant, but possibly worth less than the cost of the change.

**Visual representation.**

```mermaid
flowchart TD
    R["Test result"] --> S{"p <= alpha ?"}
    S -- no --> N["No evidence: check power"]
    S -- yes --> E{"Effect size large enough<br/>to matter?"}
    E -- no --> L["Significant but unimportant"]
    E -- yes --> OK["Significant and important"]
```

*Two questions, not one: is the effect detectable, and is it worth caring about?*

**Practical relevance.** Reporting effect sizes with intervals, pre-registering analyses and correcting for multiple comparisons are the standard defences against false discoveries.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why the Type I error is controlled and the Type II error is not

The critical region is built from the null distribution alone, so its probability under $H_0$ is $\alpha$ by construction, for every sample size. The Type II error depends on a specific alternative (how far $\mu$ is from $\mu_0$), on the noise and on $n$, none of which the analyst controls except $n$. That is why "do not reject" is a weak conclusion: its error rate $\beta$ may be large.

### 3.2 The geometry of a test: two distributions on one axis

For the $z$ test, draw the null density $N(0,1)$ and the alternative density $N(\delta,1)$ on the same axis. The critical value $z_{\alpha}$ cuts off area $\alpha$ of the null on the right and area $1-\beta$ (the power) of the alternative on the right. Moving the cut-off right lowers $\alpha$ and raises $\beta$; increasing $\delta$ (larger effect or larger $n$) separates the two curves and improves both. This one picture explains the trade-off and the power formula.

### 3.3 Critical-value and p-value methods are equivalent

$p\le\alpha$ iff $t_{\text{obs}}$ lies in the critical region of size $\alpha$ (both say the observed statistic is at least as extreme as the cut-off). The p-value is the smallest $\alpha$ at which $H_0$ would be rejected. It also makes the dependence on $\alpha$ explicit: $p=0.074$ in Q1 rejects at $0.10$ but not at $0.05$.

### 3.4 Tests and confidence intervals

The $100(1-\alpha)\%$ interval is the set of $\theta_0$ values that the two-sided level-$\alpha$ test does *not* reject. For the bottling data the interval $(500.59,\ 505.81)$ excludes $500$, matching the rejection. The interval additionally shows the plausible *size* of the effect, which is why it is preferred for reporting.

### 3.5 When the assumptions fail

The null distribution is exact only under the model assumptions (normality, independence, known $\sigma$). With estimated $\sigma$ and small $n$ the $t$ distribution replaces $z$; with skewed data and small $n$ the nominal level may not hold; dependent observations make the true standard error larger and inflate Type I error. The Neyman-Pearson optimality is also relative to the stated alternative: a test that is best for $\mu_1=1$ may be poor for other alternatives (Section 5.3: the one-sided region has power $0.0001$ against an alternative on the other side).

---

## 4. Mathematical Foundations and Derivations

### 4.1 Power of the $z$ test

Under a true mean $\mu$: $\bar X\sim N(\mu,\sigma^2/n)$, so $Z=\dfrac{\bar X-\mu_0}{\sigma/\sqrt n}=\dfrac{\bar X-\mu}{\sigma/\sqrt n}+\delta\sim N(\delta,1)$ with $\delta=\dfrac{(\mu-\mu_0)\sqrt n}{\sigma}$. For the right-tailed test, power $=P(Z>z_\alpha)=P\big(Z-\delta>z_\alpha-\delta\big)=P(Z'>z_\alpha-\delta)$ with $Z'\sim N(0,1)$. For the two-sided test add the lower-tail term $P(Z'<-z_{\alpha/2}-\delta)$. **Worked example:** $\mu=503$: $\delta=2.25$, power $=P(Z'>-0.29)+P(Z'<-4.21)=0.6141+0.00001$.

### 4.2 Sample size for a given power

For a right-tailed test the power is $P(Z'>z_\alpha-\delta)=1-\beta$, which requires $z_\alpha-\delta=-z_\beta$, i.e. $\delta=z_\alpha+z_\beta$. Substituting $\delta=\Delta\sqrt n/\sigma$:
$$\sqrt n=\frac{(z_\alpha+z_\beta)\sigma}{\Delta}\ \Rightarrow\ n=\Big(\frac{(z_\alpha+z_\beta)\sigma}{\Delta}\Big)^2.$$
For the two-sided test replace $z_\alpha$ by $z_{\alpha/2}$ (the negligible lower-tail term is ignored). **Worked example:** $\Delta=3$, $\sigma=8$, $z_{0.025}=1.96$, $z_{0.10}=1.2816$: $n\ge\big(3.2416\times8/3\big)^2=74.7\Rightarrow75$.

### 4.3 The p-value is uniform under $H_0$

Let $T$ have continuous CDF $F$ under $H_0$ and consider a right-tailed test with $p=1-F(T)$. Then $P(p\le u)=P(F(T)\ge1-u)=1-(1-u)=u$: uniform on $(0,1)$ (probability integral transform). Hence $P(p\le\alpha)=\alpha$, which is the justification of the rule "reject iff $p\le\alpha$".

### 4.4 Proof of the Neyman-Pearson lemma (continuous case)

Let $C^*=\{L_1>kL_0\}$ with $P_{\theta_0}(C^*)=\alpha$ and let $C$ be any region with $P_{\theta_0}(C)\le\alpha$. Subtract the common part $C\cap C^*$:
$$P_{\theta_1}(C^*)-P_{\theta_1}(C)=\int_{C^*\setminus C}L_1-\int_{C\setminus C^*}L_1.$$
On $C^*\setminus C$ we have $L_1>kL_0$; on $C\setminus C^*$ we have $L_1\le kL_0$. Therefore
$$\ge k\Big[\int_{C^*\setminus C}L_0-\int_{C\setminus C^*}L_0\Big]=k\big[P_{\theta_0}(C^*)-P_{\theta_0}(C)\big]=k\big[\alpha-P_{\theta_0}(C)\big]\ge0.\qquad\blacksquare$$
The last step uses $P_{\theta_0}(C)\le\alpha$ and $k>0$.

### 4.5 Likelihood ratio for a normal mean

For $X_i\sim N(\mu,\sigma^2)$ with $\sigma$ known, $L(\mu)\propto\exp\big[-\frac1{2\sigma^2}\sum(x_i-\mu)^2\big]$. Then
$$\Lambda=\exp\Big[\frac{1}{2\sigma^2}\Big(\sum(x_i-\mu_0)^2-\sum(x_i-\mu_1)^2\Big)\Big]=\exp\Big[\frac{\mu_1-\mu_0}{\sigma^2}\sum x_i-\frac{n(\mu_1^2-\mu_0^2)}{2\sigma^2}\Big],$$
using $\sum(x_i-\mu_0)^2-\sum(x_i-\mu_1)^2=2(\mu_1-\mu_0)\sum x_i-n(\mu_1^2-\mu_0^2)$. For $\mu_1>\mu_0$ this is increasing in $\bar x$, so $\Lambda>k\iff\bar X>c$.

### 4.6 Family-wise error rate

If $m$ independent true null hypotheses are each tested at level $\alpha$, the number of false rejections is $\mathrm{Bin}(m,\alpha)$ and $P(\ge1)=1-(1-\alpha)^m$. Using level $\alpha/m$ for each test (Bonferroni) gives $P(\ge1)\le m\cdot\alpha/m=\alpha$ for any dependence (union bound), at the price of lower power per test.

---

## 5. Executable Models (Python)

### 5.1 The bottling test, the $t$ test and the coin test

**Pseudocode.**

```text
z <- (xbar - mu0) / (sigma / sqrt(n)); p <- 2 P(Z > |z|)
critical xbar <- mu0 +/- 1.96 se
power(mu) <- P(Z > 1.96 - d) + P(Z < -1.96 - d), d <- (mu - mu0)/se
n for power 0.90 <- ((1.96 + z_0.10) sigma / shift)^2, rounded up
simulate xbar under mu = 500 and 503: rejection rates
t test: t <- (xbar - 10) / (s / 3); p from the t8 distribution
coin: z and p from the normal; exact binomial p for comparison
```

```python
import numpy as np
from scipy import stats
from scipy.stats import norm

# Bottling example: z test, critical region, power, sample size
mu0, sig, n, xbar = 500, 8, 36, 503.2
se = sig / n**0.5
z = (xbar - mu0) / se
print("z %.2f  two-sided p %.4f" % (z, 2 * norm.sf(abs(z))))
print("critical xbar: %.2f and %.2f"
      % (mu0 - 1.96 * se, mu0 + 1.96 * se))
print("95%% interval (%.2f, %.2f)"
      % (xbar - 1.96 * se, xbar + 1.96 * se))

def power(mu):
    d = (mu - mu0) / se
    return norm.sf(1.96 - d) + norm.cdf(-1.96 - d)

for mu in (500, 501, 502, 503, 504, 505):
    print("true mu %d  power %.4f" % (mu, power(mu)))
need = ((1.96 + norm.ppf(0.90)) * sig / 3) ** 2
print("n for power 0.90 at mu=503: %.1f -> %d"
      % (need, np.ceil(need)))

# Simulated size and power
rng = np.random.default_rng(5)
for mu in (500, 503):
    xb = rng.normal(mu, se, 10**6)
    zz = (xb - mu0) / se
    print("simulated reject rate at mu=%d: %.4f"
          % (mu, (abs(zz) > 1.96).mean()))

# One-sample t test (Q1) and coin test (Q2)
t = (10.8 - 10) / (1.5 / 3)
print("t %.2f  crit %.3f  p %.4f" % (t, stats.t.ppf(0.95, 8),
                                     stats.t.sf(t, 8)))
zc = (0.60 - 0.50) / 0.05
print("coin z %.2f  p %.4f  exact binomial p %.4f"
      % (zc, 2 * norm.sf(zc), 2 * stats.binom.sf(59, 100, 0.5)))
x = rng.standard_t(8, 10**6)
print("t8 upper 5%% point reject rate %.4f" % (x > 1.860).mean())
```

*Output:*

```text
z 2.40  two-sided p 0.0164
critical xbar: 497.39 and 502.61
95% interval (500.59, 505.81)
true mu 500  power 0.0500
true mu 501  power 0.1165
true mu 502  power 0.3230
true mu 503  power 0.6141
true mu 504  power 0.8508
true mu 505  power 0.9633
n for power 0.90 at mu=503: 74.7 -> 75
simulated reject rate at mu=500: 0.0496
simulated reject rate at mu=503: 0.6144
t 1.60  crit 1.860  p 0.0741
coin z 2.00  p 0.0455  exact binomial p 0.0569
t8 upper 5% point reject rate 0.0498
```

**Reading the output.** The bottling statistic is $z=2.40$ with two-sided $p=0.0164$, so $H_0$ is rejected at $5\%$. The critical region is $\bar x<497.39$ or $\bar x>502.61$, and the $95\%$ interval $(500.59,505.81)$ excludes $500$. The power rises from $0.0500$ (the size) at $\mu=500$ through $0.3230$ at $502$ and $0.6141$ at $503$ to $0.9633$ at $505$. The planning value is $n=75$ for power $0.90$ at a $3$ ml shift. The simulated rejection rates $0.0496$ at $\mu=500$ and $0.6144$ at $\mu=503$ confirm the size and the power. The $t$ test of Q1 has $t=1.60$ against the critical value $1.860$ with $p=0.0741$. The coin has $z=2.00$, normal $p=0.0455$ and exact binomial $p=0.0569$. The simulated rejection rate of the $t_8$ critical value under the null is $0.0498$.

**Complexity.** $O(1)$ for the formulas; $O(N)$ for the simulations. **Edge cases:** a left-tailed test uses the lower tail; for the two-sided p-value the normal approximation to a discrete statistic (continuity correction omitted here) can differ from the exact binomial value.

### 5.2 The p-value distribution, the $\alpha$-$\beta$ trade-off and sample size

**Pseudocode.**

```text
simulate xbar under H0: p <- 2 P(Z > |z|); histogram of p-values
fraction with p <= alpha for alpha in {0.01, 0.05, 0.10}
simulate under mu = 503: median p, P(p <= 0.05)
for alpha in {0.01, 0.05, 0.10, 0.20}: beta at mu = 503
power for n in {16, 36, 75, 150}; n needed for shifts 3, 1.5, 0.75
```

```python
import numpy as np
from scipy.stats import norm

rng = np.random.default_rng(11)
mu0, sig, n = 500, 8, 36
se = sig / n**0.5

# Under a true H0 the p-value is uniform on (0, 1)
xb = rng.normal(mu0, se, 10**6)
p = 2 * norm.sf(abs((xb - mu0) / se))
h = np.histogram(p, bins=10, range=(0, 1))[0] / len(p)
print("p-value decile shares:", np.round(h, 3))
for a in (0.01, 0.05, 0.10):
    print("alpha %.2f  P(p <= alpha) = %.4f" % (a, (p <= a).mean()))

# p-value when H1 is true (mu = 503): concentrates near 0
xb = rng.normal(503, se, 10**6)
p1 = 2 * norm.sf(abs((xb - mu0) / se))
print("mu=503: median p %.4f  P(p<=0.05) %.4f"
      % (np.median(p1), (p1 <= 0.05).mean()))

# Trade-off at fixed n: alpha versus beta at mu = 503
d = 3 / se
print(" alpha    beta   power")
for a in (0.01, 0.05, 0.10, 0.20):
    zc = norm.ppf(1 - a / 2)
    pw = norm.sf(zc - d) + norm.cdf(-zc - d)
    print("%5.2f  %.4f  %.4f" % (a, 1 - pw, pw))

# Power versus n at mu = 503, and the effect-size scaling of n
print("   n  power at 503")
for m in (16, 36, 75, 150):
    dd = 3 / (sig / m**0.5)
    pw = norm.sf(1.96 - dd) + norm.cdf(-1.96 - dd)
    print("%4d  %.4f" % (m, pw))
for delta in (3.0, 1.5, 0.75):
    k = ((1.96 + norm.ppf(0.90)) * sig / delta) ** 2
    print("shift %.2f needs n = %d" % (delta, np.ceil(k)))
```

*Output:*

```text
p-value decile shares: [0.1 0.1 0.1 0.1 0.1 0.1 0.1 0.1 0.1 0.1]
alpha 0.01  P(p <= alpha) = 0.0099
alpha 0.05  P(p <= alpha) = 0.0500
alpha 0.10  P(p <= alpha) = 0.1002
mu=503: median p 0.0243  P(p<=0.05) 0.6144
 alpha    beta   power
 0.01  0.6277  0.3723
 0.05  0.3859  0.6141
 0.10  0.2725  0.7275
 0.20  0.1662  0.8338
   n  power at 503
  16  0.3230
  36  0.6141
  75  0.9011
 150  0.9958
shift 3.00 needs n = 75
shift 1.50 needs n = 299
shift 0.75 needs n = 1196
```

**Reading the output.** Under $H_0$ the $p$-values are uniform: each decile holds $0.100$ of the samples and $P(p\le\alpha)=0.0099,\ 0.0500,\ 0.1002$ for $\alpha=0.01,0.05,0.10$. Under $\mu=503$ they concentrate near zero (median $0.0243$) and $P(p\le0.05)=0.6144$, the power. With $n$ fixed, raising $\alpha$ from $0.01$ to $0.20$ lowers $\beta$ from $0.6277$ to $0.1662$: the trade-off. Power at $\mu=503$ is $0.3230,\ 0.6141,\ 0.9011,\ 0.9958$ for $n=16,36,75,150$. The sample size needed grows from $75$ to $299$ to $1196$ as the detectable shift halves twice: each halving quadruples $n$.

**Complexity.** $O(N)$. **Edge cases:** the lower-tail term in the two-sided power is negligible for $\delta>2$ but is kept in the code for generality.

### 5.3 Neyman-Pearson optimality, practical significance and multiple testing

**Pseudocode.**

```text
NP test, N(mu,1): reject if xbar > 1.645/sqrt(n); power at mu=1
compare with a two-sided region of size 0.05 and with a
lower-tail region of size 0.05
verify numerically that the likelihood ratio increases with xbar
practical significance: z <- shift sqrt(n), n = 10^6, shift = 0.003
multiple testing: P(at least one false positive) <- 1 - 0.95^m
simulate m = 10; Bonferroni level <- 0.05 / m
```

```python
import numpy as np
from scipy.stats import norm

rng = np.random.default_rng(13)

# Neyman-Pearson: N(mu, 1), H0 mu = 0 versus H1 mu = 1
for n in (4, 9):
    c = norm.isf(0.05) / n**0.5
    pw = norm.sf((c - 1) * n**0.5)
    print("n=%d  reject if xbar > %.4f  power %.4f" % (n, c, pw))

# Competitor of size 0.05 (two-sided region) has less power
n = 4
zc = norm.isf(0.025)
pw2 = norm.sf(zc - n**0.5) + norm.cdf(-zc - n**0.5)
print("two-sided test of the same size: power %.4f" % pw2)
# Another size-0.05 region: reject when xbar is in the lower tail
pw3 = norm.cdf(norm.ppf(0.05) - n**0.5)
print("lower-tail region of size 0.05: power %.4f" % pw3)

# Check the likelihood ratio is increasing in xbar
x = rng.normal(0, 1, (5, n))
lr = np.exp((x - 0.5).sum(axis=1))
order = np.argsort(x.mean(axis=1))
inc = bool((np.diff(lr[order]) > 0).all())
print("LR increasing with xbar:", inc)

# Practical versus statistical significance
m, shift = 10**6, 0.003
zz = shift * m**0.5
print("n=1e6 shift 0.003 sd: z %.2f  p %.4f" % (zz,
                                                2 * norm.sf(zz)))
# Multiple testing: m true nulls, each at alpha = 0.05
for k in (1, 10, 50, 100):
    print("m=%3d  P(at least one false positive) = %.4f"
          % (k, 1 - 0.95**k))
sim = (rng.random((200_000, 10)) < 0.05).any(axis=1).mean()
print("simulated, m = 10: %.4f" % sim)
print("Bonferroni level for m = 10: %.4f" % (0.05 / 10))
```

*Output:*

```text
n=4  reject if xbar > 0.8224  power 0.6388
n=9  reject if xbar > 0.5483  power 0.9123
two-sided test of the same size: power 0.5160
lower-tail region of size 0.05: power 0.0001
LR increasing with xbar: True
n=1e6 shift 0.003 sd: z 3.00  p 0.0027
m=  1  P(at least one false positive) = 0.0500
m= 10  P(at least one false positive) = 0.4013
m= 50  P(at least one false positive) = 0.9231
m=100  P(at least one false positive) = 0.9941
simulated, m = 10: 0.4008
Bonferroni level for m = 10: 0.0050
```

**Reading the output.** The most powerful test of size $0.05$ rejects when $\bar x>0.8224$ for $n=4$ (power $0.6388$) and $\bar x>0.5483$ for $n=9$ (power $0.9123$). Among regions of the same size, the two-sided one has power $0.5160$ and the wrong-tail region only $0.0001$: the likelihood-ratio region wins, as the lemma says. The likelihood ratio increases with $\bar x$ (check prints `True`). A shift of $0.003$ standard deviations with $10^6$ observations gives $z=3.00$, $p=0.0027$: significant but negligible. With $m=10$ true nulls the chance of at least one false positive is $0.4013$ (simulated $0.4008$), and $0.9231$ for $m=50$; the Bonferroni level for $m=10$ is $0.005$.

**Complexity.** $O(1)$ formulas, $O(N)$ simulation. **Edge cases:** for discrete data the NP region may not have size exactly $\alpha$ without randomisation.

---

## 6. Worked Examples and Problem Solving

### 6.1 A bottling machine: a complete two-sided $z$ test with power

**Problem.** A bottling machine is supposed to fill bottles with mean $\mu=500$ ml. The fill volumes are normal with known $\sigma=8$ ml. An inspector takes a random sample of $n=36$ bottles and finds $\bar x=503.2$ ml. (a) Test at $\alpha=0.05$ whether the mean differs from $500$ ml. (b) State the critical region in terms of $\bar x$. (c) Find the power of this test if the true mean is $503$ ml, and the Type II error probability. (d) How large a sample is needed for power $0.90$ at $\mu=503$? (e) Interpret.

**Given.** $\mu_0=500$, $\sigma=8$, $n=36$, $\bar x=503.2$, $\alpha=0.05$. Standard error $\sigma/\sqrt n=8/6=1.3333$.

**(a) Test.**

1. $H_0:\mu=500$ versus $H_1:\mu\ne500$ (two-sided: deviations either way matter).
2. Statistic: $Z=\dfrac{\bar X-\mu_0}{\sigma/\sqrt n}\sim N(0,1)$ under $H_0$ (normal population, $\sigma$ known).
3. Observed: $z=\dfrac{503.2-500}{1.3333}=2.40$.
4. Critical region at $\alpha=0.05$: $\lvert Z\rvert>z_{0.025}=1.96$. Since $2.40>1.96$, **reject $H_0$**.
5. p-value: $p=2P(Z>2.40)=2(0.0082)=0.0164\le0.05$, same decision.

**(b) Critical region for $\bar X$.** $\bar X>500+1.96(1.3333)=502.61$ or $\bar X<500-2.613=497.39$. The observed $503.2$ lies in the upper part.

**(c) Power at $\mu=503$.** Shift $\delta=\dfrac{(503-500)}{1.3333}=2.25$. Then
$$\pi(503)=P(Z>1.96-2.25)+P(Z<-1.96-2.25)=P(Z>-0.29)+P(Z<-4.21)=0.6141+0.00001.$$
Power $\approx0.614$; $\beta=1-0.614=0.386$. Power at other true means (same test): $501$: $0.117$; $502$: $0.323$; $503$: $0.614$; $504$: $0.851$; $505$: $0.963$; and at $500$ it equals $\alpha=0.05$. Small departures from $500$ ml are hard to detect with $n=36$.

**(d) Sample size.** $\Delta=3$, $z_{0.025}=1.96$, $z_{0.10}=1.2816$ (for power $0.90$):
$$n\ge\Big(\frac{(1.96+1.2816)\times8}{3}\Big)^2=(8.644)^2=74.7\ \Rightarrow\ n=75.$$
More than doubling the sample moves the power at a $3$ ml shift from $0.61$ to $0.90$.

**(e) Interpretation.** At the $5\%$ level there is statistically significant evidence that the mean fill differs from $500$ ml ($z=2.40$, $p=0.016$). This does not prove the machine is off by $3.2$ ml; it says that if the true mean were $500$, a sample mean this far away would occur only about $1.6\%$ of the time. A $95\%$ interval, $503.2\pm2.61=(500.6,\ 505.8)$, excludes $500$ (consistent with rejection) and shows the plausible size of the shift. Whether $3$ ml matters is a practical question. The simulation of Section 5.1 ($0.0496$ at $\mu=500$, $0.614$ at $\mu=503$) confirms the error rates.

### 6.2 One-sided test of a proportion with power

**Problem.** A supplier claims a defect rate of at most $5\%$. In a sample of $n=400$ items, $28$ are defective. Test $H_0:p=0.05$ against $H_1:p>0.05$ at $\alpha=0.05$, and find the power against $p=0.08$.

**Approach.** Large-sample $z$ test for a proportion with the null standard error; power from the alternative distribution of $\hat p$.

**Step 1 (test).** $\hat p=0.07$; $n p_0=20\ge10$. $\mathrm{SE}_0=\sqrt{0.05\times0.95/400}=0.010897$. $z=\dfrac{0.07-0.05}{0.010897}=1.835$; critical value $1.645$; $p=P(Z>1.835)=0.0332$. Reject $H_0$ at $5\%$.

**Step 2 (critical region).** Reject when $\hat p>0.05+1.645(0.010897)=0.06793$.

**Step 3 (power at $p=0.08$).** Under the alternative $\hat p\approx N\big(0.08,\ \sqrt{0.08\times0.92/400}=0.013565\big)$:
$$\text{power}=P\Big(Z>\frac{0.06793-0.08}{0.013565}\Big)=P(Z>-0.890)=0.813.$$

**Interpretation.** There is evidence (at $5\%$, $p=0.033$) that the defect rate exceeds $5\%$. The test would detect a true rate of $8\%$ about $81\%$ of the time; a rate of $6\%$ would be much harder to detect. Note the different standard errors: $p_0$ for the critical region, the true $p$ for the power.

### 6.3 A Neyman-Pearson test for an exponential rate

**Problem.** Component lifetimes are exponential with rate $\lambda$. Find the most powerful test of $H_0:\lambda=1$ against $H_1:\lambda=2$ based on $n=5$ observations, size $0.05$, and its power.

**Approach.** Likelihood ratio, reduction to a statistic with a known law, then the cut-off.

**Step 1 (ratio).** $L(\lambda)=\lambda^ne^{-\lambda\sum x_i}$, so $\Lambda=\dfrac{2^ne^{-2\sum x_i}}{e^{-\sum x_i}}=2^ne^{-\sum x_i}$, decreasing in $\sum x_i$. Hence $\Lambda>k\iff\sum X_i<c$.

**Step 2 (cut-off).** Under $H_0$, $\sum X_i\sim\mathrm{Gamma}(5,1)$; choose $c$ with $P(\mathrm{Gamma}(5,1)<c)=0.05$: $c=1.970$.

**Step 3 (power).** Under $H_1$, $\sum X_i\sim\mathrm{Gamma}(5,\text{rate }2)$, so $P(\sum X_i<1.970)=P(\mathrm{Gamma}(5,1)<3.940)=0.3595$ (using the rescaling $2\sum X_i\sim\mathrm{Gamma}(5,1)$).

**Interpretation.** The best possible test of size $5\%$ for these simple hypotheses detects a doubled failure rate only $36\%$ of the time with five components. Since the region $\sum X_i<c$ is the same for every $\lambda_1>1$, it is also UMP for $H_1:\lambda>1$.

---

## 7. Comparative Analysis

### 7.1 Type I versus Type II error

| | Type I | Type II |
|---|---|---|
| Wrong decision | reject a true $H_0$ | keep a false $H_0$ |
| Probability | $\alpha$ (size) | $\beta$ (depends on the alternative) |
| Controlled by | choice of critical region | sample size, effect, noise |
| Analogy | convict the innocent | acquit the guilty |
| Reduced by | smaller critical region | larger $n$ (both) |

### 7.2 p-value versus significance level

| | $\alpha$ | p-value |
|---|---|---|
| Chosen or computed | chosen before the data | computed from the data |
| Describes | long-run error rate of the procedure | surprise of this sample under $H_0$ |
| Under a true $H_0$ | fixed | uniform on $(0,1)$ |
| Decision | threshold | reject iff $p\le\alpha$ |
| Misreading | a measure of the evidence | probability that $H_0$ is true |

### 7.3 Critical-value versus p-value versus interval

| | Critical-value method | p-value method | Confidence interval |
|---|---|---|---|
| Output | reject / do not reject | graded evidence | plausible parameter values |
| Needs | fixed $\alpha$ | any $\alpha$ afterwards | fixed confidence level |
| Shows effect size | no | no | yes |
| Agreement | same decision as p-value method | same decision | $\theta_0$ outside the interval iff reject |

### 7.4 Tests by setting

| Setting | Statistic | Null law | Optimality |
|---|---|---|---|
| Mean, $\sigma$ known | $z$ | $N(0,1)$ | UMP one-sided |
| Mean, $\sigma$ unknown | $t$ | $t_{n-1}$ | UMP unbiased |
| Proportion | $z$ with $p_0$ | approx normal | asymptotic |
| Exponential rate | $\sum X_i$ | Gamma | UMP one-sided |
| General simple vs simple | likelihood ratio | depends | Neyman-Pearson MP |

The fundamental difference between *testing* and *estimation*: testing answers a yes/no question about one claimed value with controlled error rates, while an interval estimates the whole range of compatible values.

---

## 8. Real-World Applications and Case Studies

**A/B testing.** The null is "no difference between variants"; a two-sided test on the difference of conversion rates controls the false-positive rate. Power analysis before launch sets the traffic needed to detect the minimum lift worth shipping; stopping early when $p$ first dips below $0.05$ inflates Type I error.

**Quality control and manufacturing.** Bottling and filling lines test the mean against the target (Section 6.1); the one-sided supplier acceptance test (Section 6.2) decides whether a lot is accepted. The significance level and power define the producer's and consumer's risks.

**Medicine and clinical trials.** Trials are designed for a target power ($0.8$ or $0.9$) at a minimum clinically important effect; the costs of Type I (approving an ineffective drug) and Type II (missing a useful one) are weighed explicitly, and multiple endpoints are corrected for.

**Machine learning.** Comparing two models on a test set, testing whether a feature has a non-zero coefficient, drift detection (is today's distribution the same as training?) and monitoring (alarm on a metric) are all hypothesis tests. With many features or many experiments, multiple-testing control (Bonferroni, false discovery rate) is essential: with $50$ independent true nulls a $5\%$ test produces at least one false positive $92\%$ of the time.

**Complete scenario: deciding whether to ship a change.** A team wants to know whether a redesign raises the conversion rate above $12\%$. They plan with a minimum worthwhile lift, compute the sample size for power $0.9$ at $\alpha=0.05$ (one-sided), run the experiment to the planned size, compute the statistic with the null standard error, and report the p-value together with a confidence interval for the lift. A significant but tiny lift is judged against the implementation cost (practical significance); an insignificant result is read through the power and the interval, not as proof of no effect.

**Limitations.** Tests quantify sampling error only. They assume independent observations, a correct model and a pre-specified analysis; p-values are sensitive to optional stopping, multiple comparisons and model misspecification.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Interpreting the p-value as the probability that $H_0$ is true, or "failing to reject" as proof of $H_0$. $p=0.016$ means: if $H_0$ were true, results at least this extreme occur with probability $0.016$. It says nothing directly about $P(H_0)$. A non-significant result means insufficient evidence, often because the sample is small (low power), not that $H_0$ is true.

> **Watch Out:** Choosing $\alpha$, the direction of $H_1$ or the test after seeing the data. Switching to a one-sided test in the direction the data went doubles the true Type I error; repeating the analysis with different tests until one is significant is p-hacking.

> **Watch Out:** Mixing up the two errors and their probabilities. $\alpha=P(\text{reject}\mid H_0\text{ true})$ is the **size**, fixed by us; $\beta=P(\text{not reject}\mid H_1\text{ true})$ depends on the particular alternative; power is $1-\beta$, not $1-\alpha$. Lowering $\alpha$ with $n$ fixed raises $\beta$.

> **Watch Out:** Using the wrong standard error or distribution. For a proportion *test* the standard error uses $p_0$, $\sqrt{p_0(1-p_0)/n}$ (the interval uses $\hat p$). With $\sigma$ unknown and small $n$ use $t_{n-1}$, not $z$. In a two-sided test split $\alpha$ into $\alpha/2$ in each tail and double the one-tail area to get $p$.

> **Watch Out:** Misusing the Neyman-Pearson lemma. It requires *simple* hypotheses and gives the most powerful test **for the stated alternative value**; extending it to a UMP test needs the rejection region to be the same for all alternatives in $H_1$, which usually fails for two-sided alternatives.

> **Watch Out:** Equating statistical with practical significance. With $n=10^6$ a shift of $0.003$ standard deviations has $p=0.0027$; conversely a study with low power can miss an important effect. Always report the effect size and a confidence interval.

> **Watch Out:** Ignoring multiple comparisons. Running $m$ tests at $\alpha=0.05$ yields at least one false positive with probability $1-0.95^m$ ($0.40$ at $m=10$); apply a correction (Bonferroni: $\alpha/m$) or declare a single primary hypothesis in advance.

---

## 10. Exam-Oriented Questions and Solved Problems

(The bottling example of Section 6.1 is also a model exam answer.)

### Q1 (one-sample t test, one-sided)

A process is claimed to have mean $\mu=10$ units. A sample of $n=9$ gives $\bar x=10.8$ and $s=1.5$ (normal population). Test $H_0:\mu=10$ against $H_1:\mu>10$ at $\alpha=0.05$.

**Solution.** $\sigma$ unknown and $n$ small, so use the $t$ test with $n-1=8$ degrees of freedom.
$$t=\frac{\bar x-\mu_0}{s/\sqrt n}=\frac{0.8}{1.5/3}=1.60.$$
Critical value (right tail, $\alpha=0.05$): $t_{0.05,8}=1.860$. Since $1.60<1.860$, **do not reject $H_0$**. The p-value $P(T_8>1.60)=0.074>0.05$ (Section 5.1: $0.0741$) gives the same decision. Conclusion: at the $5\%$ level there is insufficient evidence that the mean exceeds $10$. (It would be significant at the $10\%$ level, which shows that the conclusion depends on the chosen $\alpha$, fixed in advance.) A simulation under $H_0$ confirms that this rule rejects $4.98\%$ of the time.

### Q2 (proportion test; p-value versus $\alpha$)

A coin is tossed $100$ times and shows $60$ heads. Test whether it is fair at (a) $\alpha=0.05$ and (b) $\alpha=0.01$.

**Solution.** $H_0:p=0.5$ versus $H_1:p\ne0.5$. Under $H_0$: $n p_0=50\ge10$ so the normal approximation is fine; standard error $\sqrt{0.5\times0.5/100}=0.05$.
$$z=\frac{0.60-0.50}{0.05}=2.00,\qquad p=2P(Z>2)=2(0.0228)=0.0455.$$
(a) $p=0.0455<0.05$: reject $H_0$; there is evidence at the $5\%$ level that the coin is biased. (Critical value $\pm1.96$; $2.00>1.96$.)

(b) $p=0.0455>0.01$: do not reject (critical value $\pm2.576$). The result is borderline: it is significant at one level and not at another, so report the p-value ($0.046$) and an interval, not only a verdict. The exact binomial p-value is $0.0569$ (Section 5.1), which would not reject even at $5\%$: borderline results depend on the method. Note that with a two-sided test $60$ heads is exactly as surprising as $40$.

### Q3 (Neyman-Pearson)

$X_1,\dots,X_n\sim N(\mu,1)$ with $n=4$. Find the most powerful test of size $0.05$ for $H_0:\mu=0$ against $H_1:\mu=1$ and its power. How does the power change for $n=9$?

**Solution.** Likelihood ratio (using $\sum(x_i-1)^2-\sum x_i^2=-2\sum x_i+n$):
$$\Lambda=\frac{L(1)}{L(0)}=\exp\Big[\sum x_i-\frac n2\Big]=\exp\Big[n\bar x-\frac n2\Big],$$
increasing in $\bar x$. So $\Lambda>k\iff\bar X>c$, and the MP test rejects when $\bar X>c$. Under $H_0$, $\bar X\sim N(0,1/n)$; the size condition $P_0(\bar X>c)=0.05$ gives $c=1.645/\sqrt n$.

$n=4$: $c=0.8225$. Under $H_1$, $\bar X\sim N(1,\tfrac14)$:
$$\text{power}=P(\bar X>0.8225)=P\Big(Z>\frac{0.8225-1}{0.5}\Big)=P(Z>-0.355)=0.639.$$
$n=9$: $c=1.645/3=0.548$, $\text{power}=P\big(Z>(0.548-1)\times3\big)=P(Z>-1.355)=0.912$. More data push the power from $0.64$ to $0.91$ at the same size (Section 5.3). Since the region $\bar X>c$ is the same for every $\mu_1>0$, the test is also UMP for $H_1:\mu>0$.

### Q4 (power of a one-sided z test and the cost of lowering alpha)

A sensor reading has $\sigma=2$. Test $H_0:\mu=10$ against $H_1:\mu>10$ with $n=25$. (a) Find the critical value for $\bar x$ at $\alpha=0.05$ and the power at $\mu=10.8$. (b) What is the power at $\alpha=0.01$? (c) What $n$ gives power $0.90$ at $\mu=10.8$ for $\alpha=0.05$?

**Solution.**

(a) $\mathrm{SE}=2/5=0.4$. Critical value $10+1.645(0.4)=10.658$. Under $\mu=10.8$: $P(\bar X>10.658)=P\big(Z>\frac{10.658-10.8}{0.4}\big)=P(Z>-0.355)=0.639$.

(b) $\alpha=0.01$: $z_{0.01}=2.326$, critical value $10+2.326(0.4)=10.930$; power $=P\big(Z>\frac{10.930-10.8}{0.4}\big)=P(Z>0.325)=0.373$. Demanding a smaller $\alpha$ costs $27$ points of power at fixed $n$.

(c) $n\ge\Big(\frac{(1.645+1.2816)\times2}{0.8}\Big)^2=(7.315)^2=53.5\Rightarrow n=54$.

### Q5 (multiple testing)

A dashboard runs $10$ independent tests, each at $\alpha=0.05$, and all null hypotheses happen to be true. (a) Probability that at least one test is significant? (b) What per-test level keeps this probability at or below $0.05$ (Bonferroni)? (c) What is the family-wise error rate with the Bonferroni level?

**Solution.**

(a) $1-0.95^{10}=0.4013$ (Section 5.3). Even when nothing is going on, a "significant" result appears in about two dashboards out of five.

(b) $\alpha/m=0.05/10=0.005$ per test.

(c) With independent tests, $1-0.995^{10}=0.0489\le0.05$; the union bound $m\times0.005=0.05$ guarantees the bound without independence. The price is lower power per test.

---

## 11. Independent Practice Questions

1. A website's historical conversion rate is $12\%$. After a redesign, $75$ of $500$ visitors convert. (a) State suitable hypotheses and carry out a test at $\alpha=0.05$, giving the test statistic, critical value, p-value and conclusion in context. (b) Describe in words what Type I and Type II errors would mean here and which is costlier for the business. (c) Compute the power of the test against a true rate of $15\%$.

2. The lifetimes of a component are normal with $\sigma=20$ hours. A test of $H_0:\mu=1000$ versus $H_1:\mu<1000$ is based on $n=25$ components and rejects when $\bar X<c$. (a) Find $c$ for size $\alpha=0.05$. (b) Compute the power function at $\mu=990$ and $\mu=980$. (c) Determine the smallest $n$ with power at least $0.95$ at $\mu=990$ (size $0.05$) and explain why increasing $n$ is the only way to improve power without increasing $\alpha$.

3. (a) State the Neyman-Pearson lemma and prove it for continuous distributions. (b) Use it to find the most powerful test of size $\alpha$ of $H_0:\lambda=\lambda_0$ against $H_1:\lambda=\lambda_1$ with $\lambda_1<\lambda_0$ for a sample from a Poisson distribution with mean $\lambda$, and say whether the test is also UMP for $H_1:\lambda<\lambda_0$. (c) Explain why a result with $p=0.03$ in a study of $n=2{,}000{,}000$ users may nevertheless be of little practical importance.

4. Twelve patients' blood pressure was measured before and after a treatment; the mean paired difference (before minus after) was $1.4$ mmHg with sample standard deviation $2.6$ mmHg. Assuming the differences are normal, test whether the treatment lowers blood pressure at $\alpha=0.05$ and at $\alpha=0.01$, find the p-value (bounds from the $t$ table suffice), and give a $95\%$ confidence interval for the mean difference. State what each result says and what it does not say.

5. A team tests $20$ independent features for association with churn, each at $\alpha=0.05$, and finds $3$ significant. (a) How many false positives would you expect if no feature had any effect, and what is the probability of at least one? (b) Is it appropriate to claim that $3$ features matter? (c) Describe how a Bonferroni correction changes the decision rule and what it costs.

---

## 12. Quick Revision Sheet

### Concepts

| Term | Meaning |
|---|---|
| $H_0$ / $H_1$ | default claim (with equality) / competing claim to be demonstrated |
| Test statistic | function of data with known null distribution |
| Critical region | values of the statistic leading to rejection of $H_0$ |
| Significance level $\alpha$ | $P(\text{Type I error})$, chosen in advance (size) |
| Type I / Type II | reject true $H_0$ / fail to reject false $H_0$ ($\beta$) |
| Power | $1-\beta=P(\text{reject}\mid H_1\text{ true})$; power function $\pi(\theta)$ |
| p-value | $P(\text{statistic at least as extreme}\mid H_0)$; reject iff $p\le\alpha$ |

### Common tests

| Test | Statistic | Null distribution |
|---|---|---|
| Mean, $\sigma$ known | $\dfrac{\bar X-\mu_0}{\sigma/\sqrt n}$ | $N(0,1)$ |
| Mean, $\sigma$ unknown | $\dfrac{\bar X-\mu_0}{S/\sqrt n}$ | $t_{n-1}$ |
| Proportion | $\dfrac{\hat p-p_0}{\sqrt{p_0(1-p_0)/n}}$ | approx $N(0,1)$ |

*Legend:* $\bar X$ sample mean, $\mu_0$ null mean, $S$ sample standard deviation, $\hat p$ sample proportion, $p_0$ null proportion, $n$ sample size.

Critical values: two-sided $\alpha=0.05$: $\pm1.96$; one-sided $0.05$: $1.645$; two-sided $0.01$: $\pm2.576$.

### Power and sample size

| Formula | |
|---|---|
| Shift | $\delta=(\mu-\mu_0)\sqrt n/\sigma$ |
| Right-tailed power | $P(Z>z_\alpha-\delta)$ |
| Two-sided power | $P(Z>z_{\alpha/2}-\delta)+P(Z<-z_{\alpha/2}-\delta)$ |
| Sample size | $n\ge\big[(z_{\alpha/2}+z_\beta)\sigma/\Delta\big]^2$ (one-sided: $z_\alpha$) |

Power rises with effect size, $n$, $\alpha$; falls with $\sigma$. Halving the detectable effect needs four times the data.

### Neyman-Pearson

- Simple $H_0:\theta_0$ vs simple $H_1:\theta_1$; $\Lambda=L(\theta_1)/L(\theta_0)$.
- MP test of size $\alpha$: reject when $\Lambda>k$, with $P_{\theta_0}(\Lambda>k)=\alpha$.
- Normal mean (known $\sigma$): reduces to $\bar X>c$; same $c$ for every $\mu_1>\mu_0$, so UMP for the one-sided composite alternative.

### Decision rules and traps

1. Choose $\alpha$, $H_1$ direction and test **before** looking at data.
2. Critical-value and p-value methods agree: reject iff $p\le\alpha$.
3. "Do not reject" is not "accept $H_0$"; p-value is not $P(H_0)$.
4. Proportion test uses $p_0$ in the standard error; $\sigma$ unknown uses $t$.
5. Two-sided: $p=2\times$ one-tail area; $\alpha/2$ per tail.
6. Statistical significance is not practical significance; report effect size and interval.
7. Many tests: $P(\ge1\text{ false positive})=1-(1-\alpha)^m$; Bonferroni uses $\alpha/m$.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 6 (sampling distributions), Topic 9 (likelihood), Topic 10 (confidence intervals, pivots).

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 12, statistical reasoning for AI | A/B testing, multiple comparisons and false discovery rate, effect sizes, p-hacking, Bayesian alternatives |
| EAI 6103 | hypothesis tests for model comparison, drift detection, significance of feature effects, likelihood-ratio tests |

**Suggested reading (established textbooks).**

- G. Casella and R. L. Berger, *Statistical Inference* (Chapter 8: hypothesis testing; Neyman-Pearson lemma and UMP tests).
- V. K. Rohatgi and A. K. Md. Ehsanes Saleh, *An Introduction to Probability and Statistics* (testing of hypotheses).
- D. C. Montgomery and G. C. Runger, *Applied Statistics and Probability for Engineers* (tests on means and proportions, power and sample size).
- R. L. Wasserstein and N. A. Lazar, "The ASA statement on p-values: context, process, and purpose", *The American Statistician*, 2016 (interpretation of p-values; supplementary).
