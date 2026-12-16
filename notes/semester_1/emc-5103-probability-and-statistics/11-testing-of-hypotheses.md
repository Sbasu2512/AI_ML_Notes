# Testing of Hypotheses

*EMC 5103 – Probability and Statistics*

> **Intuition:** A hypothesis test is a courtroom for a claim about a population. We start by assuming the claim ("nothing unusual is going on") is true, then ask whether the data we actually got would be very surprising under that assumption. If the data are surprising enough, we reject the claim; if not, we say we lack evidence against it, which is not the same as proving it. Because data are random we can wrongly convict an innocent claim (**Type I error**) or acquit a guilty one (**Type II error**); the theory of testing is about controlling and balancing those two mistakes.

## 1. Statistical Hypotheses

A **statistical hypothesis** is a statement about the distribution of the data, usually about a parameter $\theta$.

- **Simple hypothesis:** completely specifies the distribution (e.g. $\mu=500$ with $\sigma$ known).
- **Composite hypothesis:** leaves some freedom (e.g. $\mu>500$).

A test decides between two competing hypotheses:

| | Meaning | Role |
|---|---|---|
| **Null hypothesis** $H_0$ | the default, "no effect / no difference / status quo" claim, usually containing equality ($=,\le,\ge$) | assumed true while computing probabilities; rejected only on strong evidence |
| **Alternative hypothesis** $H_1$ (or $H_a$) | what we suspect or want to show | accepted only if the data contradict $H_0$ |

**Formulation advice.** Put the claim you hope to *demonstrate* in $H_1$ (burden of proof is on the data), and state hypotheses **before** seeing the data. Example: a manufacturer claims bottles contain $500$ ml; an inspector who suspects under-filling tests $H_0:\mu=500$ against $H_1:\mu<500$.

### One-sided and two-sided tests

| Type | Hypotheses | Rejects when |
|---|---|---|
| Two-sided | $H_0:\theta=\theta_0$ vs $H_1:\theta\ne\theta_0$ | statistic is extreme in **either** tail |
| Right-tailed | $H_0:\theta\le\theta_0$ vs $H_1:\theta>\theta_0$ | statistic is large |
| Left-tailed | $H_0:\theta\ge\theta_0$ vs $H_1:\theta<\theta_0$ | statistic is small |

Use a one-sided test only when a deviation in the other direction is irrelevant or impossible, decided in advance. A two-sided test is the default.

## 2. Test Statistic and Null Distribution

A **test statistic** $T=T(X_1,\dots,X_n)$ summarises the evidence against $H_0$. Its distribution **assuming $H_0$ is true** is the **null (reference) distribution**; it must be fully known so that probabilities can be computed.

| Setting | Test statistic | Null distribution |
|---|---|---|
| Mean, $\sigma$ known (normal or large $n$) | $Z=\dfrac{\bar X-\mu_0}{\sigma/\sqrt n}$ | $N(0,1)$ |
| Mean, $\sigma$ unknown (normal) | $T=\dfrac{\bar X-\mu_0}{S/\sqrt n}$ | $t_{n-1}$ |
| Proportion (large $n$) | $Z=\dfrac{\hat p-p_0}{\sqrt{p_0(1-p_0)/n}}$ | approx $N(0,1)$ |

Note that for a proportion test the standard error uses $p_0$ (the value assumed under $H_0$), unlike the confidence interval, which uses $\hat p$.

## 3. Errors, Significance Level and Critical Region

### Decision rule and critical region

The **critical (rejection) region** $C$ is the set of values of the test statistic for which we reject $H_0$; its complement is the **acceptance (non-rejection) region**. The **critical values** are the boundaries.

### Type I and Type II errors

| | $H_0$ true | $H_0$ false ($H_1$ true) |
|---|---|---|
| **Reject $H_0$** | **Type I error** (false positive), probability $\alpha$ | correct, probability $1-\beta$ (**power**) |
| **Do not reject $H_0$** | correct, probability $1-\alpha$ | **Type II error** (false negative), probability $\beta$ |

$$\alpha=P(\text{reject }H_0\mid H_0\text{ true}),\qquad\beta=P(\text{do not reject }H_0\mid H_1\text{ true}).$$

- The **significance level** (or **size**) $\alpha$ is the maximum Type I error probability we are willing to tolerate, chosen **before** the test ($0.05$, $0.01$, $0.10$). The critical region is chosen to have exactly this size under $H_0$.
- For fixed $n$, $\alpha$ and $\beta$ trade off: shrinking the critical region (smaller $\alpha$) makes it harder to reject, so $\beta$ rises. Only a larger sample reduces both.
- Analogy: $H_0$ = "defendant innocent". Type I = convict an innocent person; Type II = free a guilty one. A test controls Type I, so a failure to reject means "not enough evidence", not "proved true".

### The p-value

The **p-value** is the probability, **computed assuming $H_0$ is true**, of obtaining a test statistic at least as extreme (in the direction of $H_1$) as the one observed:

$$\text{right-tailed: }p=P(T\ge t_{\text{obs}}\mid H_0);\quad\text{two-sided: }p=2\,P(T\ge\lvert t_{\text{obs}}\rvert\mid H_0)\text{ for a symmetric null.}$$

**Decision:** reject $H_0$ at level $\alpha$ iff $p\le\alpha$.

**$\alpha$ versus $p$.** $\alpha$ is a *pre-chosen threshold* describing the procedure's error rate; $p$ is *computed from the data* and measures how surprising they are under $H_0$. Under a true $H_0$ and continuous $T$, $p$ is uniform on $(0,1)$, which is why $P(p\le\alpha)=\alpha$.

**What the p-value is not:** it is not the probability that $H_0$ is true, nor the probability that the result happened "by chance", and $1-p$ is not the probability that $H_1$ is true. A small $p$ says the data are unusual *if* $H_0$ were true.

### Relation to confidence intervals

A two-sided level-$\alpha$ test of $H_0:\theta=\theta_0$ rejects iff $\theta_0$ lies outside the $100(1-\alpha)\%$ confidence interval for $\theta$ (Topic 10).

## 4. Power Function

The **power function** of a test is

$$\pi(\theta)=P_\theta(\text{reject }H_0).$$

For $\theta$ in $H_0$, $\pi(\theta)\le\alpha$ (it equals the size at the boundary); for $\theta$ in $H_1$, $\pi(\theta)=1-\beta(\theta)$ is the **power**: the probability of correctly detecting the effect. We want power high (conventionally $\ge0.8$ or $0.9$).

### Power of the $z$ test

For $H_0:\mu=\mu_0$ against a true mean $\mu$, define the standardised shift $\delta=\dfrac{(\mu-\mu_0)\sqrt n}{\sigma}$. The statistic $Z$ then has distribution $N(\delta,1)$, so:

$$\text{two-sided: }\pi(\mu)=P(Z>z_{\alpha/2}-\delta)+P(Z<-z_{\alpha/2}-\delta)\ \ (Z\sim N(0,1)),$$

$$\text{right-tailed: }\pi(\mu)=P(Z>z_\alpha-\delta).$$

### What increases power

| Factor | Effect on power |
|---|---|
| Larger true effect $\lvert\mu-\mu_0\rvert$ | increases |
| Larger sample size $n$ | increases ($\delta\propto\sqrt n$) |
| Smaller $\sigma$ (less noise) | increases |
| Larger $\alpha$ | increases (at the cost of more Type I errors) |
| One-sided instead of two-sided (correct direction) | increases |

### Sample size for given power

To detect a true shift $\Delta=\lvert\mu-\mu_0\rvert$ with power $1-\beta$ using a two-sided level-$\alpha$ $z$ test:

$$n\ \ge\ \Big(\frac{(z_{\alpha/2}+z_\beta)\,\sigma}{\Delta}\Big)^2$$

(for a one-sided test replace $z_{\alpha/2}$ by $z_\alpha$). Because $n$ grows like $1/\Delta^2$, detecting an effect half as large needs four times the data. Round up.

## 5. Procedure (Standard Test)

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

Both the critical-value method and the p-value method give the same decision. Always state the conclusion in the context of the problem, mention the level, and phrase a non-rejection as "insufficient evidence", never "H0 is true".

## 6. Neyman–Pearson Lemma

**Question.** Among all tests of a given size $\alpha$, which has the greatest power? For **simple vs simple** hypotheses the answer is exact.

**Setting.** Data $\mathbf X$ with likelihood $L(\theta;\mathbf x)$; $H_0:\theta=\theta_0$ versus $H_1:\theta=\theta_1$. The **likelihood ratio** is

$$\Lambda(\mathbf x)=\frac{L(\theta_1;\mathbf x)}{L(\theta_0;\mathbf x)}.$$

Large $\Lambda$ means the data are much better explained by $H_1$ than $H_0$.

**Statement (Neyman–Pearson lemma).** Let $C^*=\{\mathbf x:\Lambda(\mathbf x)>k\}$ where $k$ is chosen so that $P_{\theta_0}(\mathbf X\in C^*)=\alpha$. Then the test that rejects $H_0$ when $\mathbf x\in C^*$ is a **most powerful** (MP) test of size $\alpha$: no other test with size $\le\alpha$ has greater power at $\theta_1$.

**Proof sketch (continuous case).** Let $C$ be any other critical region with $P_{\theta_0}(C)\le\alpha$. Subtract the common part $C\cap C^*$:

$$P_{\theta_1}(C^*)-P_{\theta_1}(C)=\int_{C^*\setminus C}L_1-\int_{C\setminus C^*}L_1.$$

On $C^*\setminus C$ we have $L_1>kL_0$, and on $C\setminus C^*$ we have $L_1\le kL_0$, so

$$\ge k\Big[\int_{C^*\setminus C}L_0-\int_{C\setminus C^*}L_0\Big]=k\big[P_{\theta_0}(C^*)-P_{\theta_0}(C)\big]=k\big[\alpha-P_{\theta_0}(C)\big]\ge0,\qquad\blacksquare$$

where the last step uses $P_{\theta_0}(C)\le\alpha$ and $k>0$.

**Interpretation.** Rank the outcomes by "bang for the buck" $L_1/L_0$ and reject those with the highest ratio first, until the Type I budget $\alpha$ is used up. This is the optimal use of the budget.

**Consequences.**

- Many likelihood ratios are monotone in a simple statistic, so the NP test reduces to a familiar one. For $N(\mu,\sigma^2)$ with $\sigma$ known and $\mu_1>\mu_0$: $\Lambda=\exp\!\big[\frac{(\mu_1-\mu_0)}{\sigma^2}\sum x_i-\frac{n(\mu_1^2-\mu_0^2)}{2\sigma^2}\big]$ increases with $\bar x$, so the MP test rejects when $\bar X>c$: exactly the right-tailed $z$ test.
- Because the rejection region $\{\bar X>c\}$ does not depend on $\mu_1$ (only on its being larger than $\mu_0$), that test is the **uniformly most powerful** (UMP) test for the composite $H_1:\mu>\mu_0$. (This extension needs a monotone likelihood ratio; there is generally no UMP test for two-sided alternatives.)
- The lemma needs simple hypotheses; for discrete data randomised tests may be needed to hit $\alpha$ exactly.

## 7. Practical versus Statistical Significance *(Supplementary)*

**Statistical significance** means "unlikely to be explained by chance alone" ($p\le\alpha$); **practical significance** means "large enough to matter".

With a huge sample, tiny, irrelevant effects become statistically significant. Example: $\sigma=1$, $n=10^6$, observed shift $\bar x-\mu_0=0.003$ gives $z=0.003\times1000=3$ and a two-sided $p=0.0027$: "significant", but a $0.003\sigma$ effect is usually of no value. Conversely, a small study can miss an important effect (low power). Always report the **effect size and a confidence interval**, not only a $p$-value; and avoid searching through many tests until one is significant (multiple testing inflates Type I error: with $m$ independent tests at $\alpha=0.05$, $P(\text{at least one false positive})=1-0.95^m$, which is $0.40$ for $m=10$).

## 8. Computation

```python
import numpy as np
from scipy.stats import norm

mu0, sig, n, xbar = 500, 8, 36, 503.2
se = sig / n**0.5
z = (xbar - mu0) / se
print(round(z, 2), round(2 * norm.sf(abs(z)), 4))   # 2.4 0.0164

d = 3 / se                              # shift for true mu = 503
pw = norm.sf(1.96 - d) + norm.cdf(-1.96 - d)
print(round(pw, 4))                     # 0.6141 (power at mu=503)

rng = np.random.default_rng(5)
for mu in (500, 503):                   # size, then power
    xb = rng.normal(mu, se, 10**6)
    zz = (xb - mu0) / se
    print(mu, (abs(zz) > 1.96).mean())
# 500 0.0496   503 0.6144
```

The simulated rejection rate $0.0496$ at $\mu=500$ confirms Type I error $\approx\alpha$; at $\mu=503$ it reproduces the theoretical power $0.614$.

## Worked Example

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

**(e) Interpretation.** At the $5\%$ level there is statistically significant evidence that the mean fill differs from $500$ ml ($z=2.40$, $p=0.016$). This does not prove the machine is off by $3.2$ ml; it says that if the true mean were $500$, a sample mean this far away would occur only about $1.6\%$ of the time. A $95\%$ interval, $503.2\pm2.61=(500.6,\ 505.8)$, excludes $500$ (consistent with rejection) and shows the plausible size of the shift. Whether $3$ ml matters is a practical question. The simulation above ($0.0496$ at $\mu=500$, $0.614$ at $\mu=503$) confirms the error rates.

## Common Mistakes

> **Watch Out:** Interpreting the p-value as the probability that $H_0$ is true, or "failing to reject" as proof of $H_0$. $p=0.016$ means: if $H_0$ were true, results at least this extreme occur with probability $0.016$. It says nothing directly about $P(H_0)$. A non-significant result means insufficient evidence, often because the sample is small (low power), not that $H_0$ is true. Also, never choose $\alpha$, or one- versus two-sided, after seeing the data.

> **Watch Out:** Mixing up the two errors and their probabilities. $\alpha=P(\text{reject}\mid H_0\text{ true})$ is the **size**, fixed by us; $\beta=P(\text{not reject}\mid H_1\text{ true})$ depends on the particular alternative; power is $1-\beta$, not $1-\alpha$. Lowering $\alpha$ with $n$ fixed raises $\beta$. Also, in a two-sided test split $\alpha$ into $\alpha/2$ in each tail and double the one-tail area to get $p$.

> **Watch Out:** Using the wrong standard error or distribution. For a proportion *test* the standard error uses $p_0$, $\sqrt{p_0(1-p_0)/n}$ (the interval uses $\hat p$). With $\sigma$ unknown and small $n$ use $t_{n-1}$, not $z$. For the Neyman–Pearson lemma, remember that it requires *simple* hypotheses and gives the most powerful test **for the stated alternative value**; extending it to UMP needs the rejection region to be the same for all alternatives in $H_1$.

## Solved Practice Questions

### Q1 (one-sample t test, one-sided)

A process is claimed to have mean $\mu=10$ units. A sample of $n=9$ gives $\bar x=10.8$ and $s=1.5$ (normal population). Test $H_0:\mu=10$ against $H_1:\mu>10$ at $\alpha=0.05$.

**Solution.** $\sigma$ unknown and $n$ small, so use the $t$ test with $n-1=8$ degrees of freedom.

$$t=\frac{\bar x-\mu_0}{s/\sqrt n}=\frac{0.8}{1.5/3}=1.60.$$

Critical value (right tail, $\alpha=0.05$): $t_{0.05,8}=1.860$. Since $1.60<1.860$, **do not reject $H_0$**. The p-value $P(T_8>1.60)=0.074>0.05$ gives the same decision. Conclusion: at the $5\%$ level there is insufficient evidence that the mean exceeds $10$. (It would be significant at the $10\%$ level, which shows that the conclusion depends on the chosen $\alpha$, fixed in advance.) A simulation under $H_0$ confirms that this rule rejects $4.97\%$ of the time.

### Q2 (proportion test; p-value versus $\alpha$)

A coin is tossed $100$ times and shows $60$ heads. Test whether it is fair at (a) $\alpha=0.05$ and (b) $\alpha=0.01$.

**Solution.** $H_0:p=0.5$ versus $H_1:p\ne0.5$. Under $H_0$: $n p_0=50\ge10$ so the normal approximation is fine; standard error $\sqrt{0.5\times0.5/100}=0.05$.

$$z=\frac{0.60-0.50}{0.05}=2.00,\qquad p=2P(Z>2)=2(0.0228)=0.0455.$$

(a) $p=0.0455<0.05$: reject $H_0$; there is evidence at the $5\%$ level that the coin is biased. (Critical value $\pm1.96$; $2.00>1.96$.)

(b) $p=0.0455>0.01$: do not reject (critical value $\pm2.576$). The result is borderline: it is significant at one level and not at another, so report the p-value ($0.046$) and an interval, not only a verdict. Note that with a two-sided test $60$ heads is exactly as surprising as $40$.

### Q3 (Neyman–Pearson)

$X_1,\dots,X_n\sim N(\mu,1)$ with $n=4$. Find the most powerful test of size $0.05$ for $H_0:\mu=0$ against $H_1:\mu=1$ and its power. How does the power change for $n=9$?

**Solution.** Likelihood ratio (using $\sum(x_i-1)^2-\sum x_i^2=-2\sum x_i+n$):

$$\Lambda=\frac{L(1)}{L(0)}=\exp\Big[\sum x_i-\frac n2\Big]=\exp\Big[n\bar x-\frac n2\Big],$$

increasing in $\bar x$. So $\Lambda>k\iff\bar X>c$, and the MP test rejects when $\bar X>c$. Under $H_0$, $\bar X\sim N(0,1/n)$; the size condition $P_0(\bar X>c)=0.05$ gives $c=1.645/\sqrt n$.

$n=4$: $c=0.8225$. Under $H_1$, $\bar X\sim N(1,\tfrac14)$:

$$\text{power}=P(\bar X>0.8225)=P\Big(Z>\frac{0.8225-1}{0.5}\Big)=P(Z>-0.355)=0.639.$$

$n=9$: $c=1.645/3=0.548$, $\text{power}=P\big(Z>(0.548-1)\times3\big)=P(Z>-1.355)=0.912$. More data push the power from $0.64$ to $0.91$ at the same size. Since the region $\bar X>c$ is the same for every $\mu_1>0$, the test is also UMP for $H_1:\mu>0$.

## Unsolved Practice Set

1. A website's historical conversion rate is $12\%$. After a redesign, $75$ of $500$ visitors convert. (a) State suitable hypotheses and carry out a test at $\alpha=0.05$, giving the test statistic, critical value, p-value and conclusion in context. (b) Describe in words what Type I and Type II errors would mean here and which is costlier for the business. (c) Compute the power of the test against a true rate of $15\%$.

2. The lifetimes of a component are normal with $\sigma=20$ hours. A test of $H_0:\mu=1000$ versus $H_1:\mu<1000$ is based on $n=25$ components and rejects when $\bar X<c$. (a) Find $c$ for size $\alpha=0.05$. (b) Compute the power function at $\mu=990$ and $\mu=980$. (c) Determine the smallest $n$ with power at least $0.95$ at $\mu=990$ (size $0.05$) and explain why increasing $n$ is the only way to improve power without increasing $\alpha$.

3. (a) State the Neyman–Pearson lemma and prove it for continuous distributions. (b) Use it to find the most powerful test of size $\alpha$ of $H_0:\lambda=\lambda_0$ against $H_1:\lambda=\lambda_1$ with $\lambda_1>\lambda_0$ for a sample from an exponential distribution with rate $\lambda$, and say whether the test is also UMP for $H_1:\lambda>\lambda_0$. (c) Explain why a result with $p=0.03$ in a study of $n=2{,}000{,}000$ users may nevertheless be of little practical importance.

## One-Page Revision Sheet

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

Critical values: two-sided $\alpha=0.05$: $\pm1.96$; one-sided $0.05$: $1.645$; two-sided $0.01$: $\pm2.576$.

### Power and sample size

| Formula | |
|---|---|
| Shift | $\delta=(\mu-\mu_0)\sqrt n/\sigma$ |
| Right-tailed power | $P(Z>z_\alpha-\delta)$ |
| Two-sided power | $P(Z>z_{\alpha/2}-\delta)+P(Z<-z_{\alpha/2}-\delta)$ |
| Sample size | $n\ge\big[(z_{\alpha/2}+z_\beta)\sigma/\Delta\big]^2$ (one-sided: $z_\alpha$) |

Power rises with effect size, $n$, $\alpha$; falls with $\sigma$. Halving the detectable effect needs four times the data.

### Neyman–Pearson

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
7. Many tests: $P(\ge1\text{ false positive})=1-(1-\alpha)^m$.
