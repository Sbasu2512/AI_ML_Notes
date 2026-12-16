# Statistical Reasoning for AI and Data Science

*EMC 5103 – Probability and Statistics*

> **Intuition:** Every dataset is one random sample of a messy world, and every model is a bet made from that sample. Probability gives the language for the bet ("how sure are we?"), Bayes' rule says how to change our mind when evidence arrives, confidence intervals and tests say how much of an observed number is real signal and how much is sampling luck, and the assumptions behind all of this (samples that look like the future) tell us when to distrust the numbers. This topic ties Topics 1 to 11 to everyday machine-learning practice.

> **Scope note:** this topic is a set of **application connections** between the syllabus material and AI/data-science practice. It is not an additional official syllabus heading; everything here applies results from Topics 1 to 11, and any extension beyond them is marked *(Supplementary)*.

## 1. Probability as a Model of Uncertainty

**Two sources of uncertainty.**

| Type | Meaning | Reducible with more data? | Example |
|---|---|---|---|
| **Aleatoric** | genuine randomness in the outcome | no | coin toss, sensor noise, whether a customer clicks |
| **Epistemic** | ignorance about the model or parameters | yes | uncertainty about $p$ from $n=20$ observations |

Statistics (Topics 7 to 11) mostly quantifies epistemic uncertainty: how well the sample pins down the parameter. A probabilistic model of the data, $p(y\mid x;\theta)$, captures aleatoric uncertainty.

**Probabilistic predictions.** A classifier that outputs $\hat p(y=1\mid x)=0.8$ is making a probability statement (via the sigmoid/softmax). It is **calibrated** if, among all cases predicted at $0.8$, about $80\%$ are truly positive. A model can be accurate but badly calibrated; calibration matters whenever the probability feeds a decision (risk, ranking, cost-sensitive thresholds).

**Loss functions are likelihoods (Topic 9).** For Bernoulli labels the average negative log-likelihood is the **log-loss** (binary cross-entropy):

$$\mathrm{NLL}=-\frac1n\sum_{i=1}^n\big[y_i\ln\hat p_i+(1-y_i)\ln(1-\hat p_i)\big].$$

Training a logistic regression or a neural classifier by minimising cross-entropy is maximum likelihood estimation; training a regressor with squared error is Gaussian MLE. The Fisher information and the asymptotic normality of the MLE (Topics 8 and 9) explain why parameter estimates are approximately normal and why their standard errors shrink like $1/\sqrt n$.

**Random variables everywhere.** Features, labels, noise, weights under random initialisation, mini-batches, and the performance metric itself are all random variables; expectation, variance and covariance (Topics 3 and 5) are the tools for reasoning about them (e.g. the variance of a mini-batch gradient is $\sigma^2/b$ by Topic 6).

## 2. Bayesian Updating and Probabilistic Classification

### Bayes' rule as learning

From Topic 1: $P(A\mid B)=\dfrac{P(B\mid A)P(A)}{P(B)}$. In inference language, with hypotheses/classes $H$ and evidence $E$:

$$\underbrace{P(H\mid E)}_{\text{posterior}}=\frac{\underbrace{P(E\mid H)}_{\text{likelihood}}\ \underbrace{P(H)}_{\text{prior}}}{P(E)},\qquad P(E)=\sum_HP(E\mid H)P(H).$$

```mermaid
flowchart LR
    P["Prior belief P(H)"] --> U["Update with<br/>likelihood P(E | H)"]
    D["New evidence E"] --> U
    U --> Q["Posterior P(H | E)"]
    Q -->|"becomes the prior for<br/>the next observation"| P
```

**Odds form** (convenient for sequential evidence): posterior odds $=$ prior odds $\times$ likelihood ratio,

$$\frac{P(H_1\mid E)}{P(H_0\mid E)}=\frac{P(H_1)}{P(H_0)}\times\frac{P(E\mid H_1)}{P(E\mid H_0)}.$$

Each independent piece of evidence multiplies the odds by its own likelihood ratio, and the order of the evidence does not matter.

### Probabilistic classification and Naive Bayes

A classifier picks the class with the highest posterior $P(c\mid\mathbf x)\propto P(\mathbf x\mid c)P(c)$. Estimating $P(\mathbf x\mid c)$ for many features is hard, so **Naive Bayes** assumes the features are conditionally independent given the class (Topic 1: conditional independence):

$$P(c\mid x_1,\dots,x_d)\ \propto\ P(c)\prod_{j=1}^dP(x_j\mid c).$$

The independence assumption is usually false, yet the classifier often ranks classes well; its probability outputs, however, tend to be over-confident (poorly calibrated) when features are correlated. Class conditionals are estimated by (smoothed) MLE (Topic 9). Discriminative models (logistic regression) instead model $P(c\mid\mathbf x)$ directly. *Decision rule:* with costs of errors unequal, classify as positive when the posterior exceeds a threshold chosen from the cost ratio, not automatically $0.5$.

### Bayesian estimation: Beta–Binomial *(Supplementary)*

Treat the unknown success probability $p$ as random with a **prior** $\mathrm{Beta}(a,b)$, density $\propto p^{a-1}(1-p)^{b-1}$. After observing $k$ successes in $n$ trials the likelihood is $\propto p^k(1-p)^{n-k}$, so by Bayes

$$\text{posterior}\ \propto\ p^{a+k-1}(1-p)^{b+n-k-1}\ \Longrightarrow\ p\mid\text{data}\sim\mathrm{Beta}(a+k,\ b+n-k).$$

(**Conjugacy**: posterior in the same family as the prior.) Posterior mean:

$$E[p\mid\text{data}]=\frac{a+k}{a+b+n}=\underbrace{\frac{n}{a+b+n}}_{w}\cdot\frac kn+(1-w)\cdot\frac a{a+b},$$

a weighted average of the MLE $k/n$ and the prior mean, with the data weight $w\to1$ as $n$ grows. The prior acts like $a+b$ imaginary observations, i.e. **regularisation** (this is the estimator $(S+1)/(n+2)$ of Topic 7, with $a=b=1$). The **MAP** estimate maximises the posterior; with a flat prior it equals the MLE. A **credible interval** (central $95\%$ posterior mass) states a probability about $p$ given the data, unlike a confidence interval, which describes a procedure (Topic 10).

*Example.* Prior $\mathrm{Beta}(1,1)$ (uniform), data $k=7$ conversions in $n=20$: posterior $\mathrm{Beta}(8,14)$, mean $8/22=0.364$, posterior standard deviation $0.100$, $95\%$ credible interval $(0.181,\ 0.570)$; the MLE is $0.35$ and the prior pulls slightly towards $0.5$.

## 3. Sampling Variation and Uncertainty in Model Evaluation

A test-set metric is a **statistic**: it varies from test sample to test sample, so it has a sampling distribution, a standard error and a confidence interval (Topics 6 and 10).

**Accuracy as a proportion.** If the test examples are independent draws, the number correct is $\mathrm{Bin}(n,p)$ and the accuracy $\hat p$ has

$$\mathrm{SE}(\hat p)=\sqrt{\frac{\hat p(1-\hat p)}{n}},\qquad\hat p\pm1.96\,\mathrm{SE}\ \text{(approx. }95\%\text{ interval)}.$$

For $\hat p=0.87$: $n=100$ gives $\mathrm{SE}=0.0336$ and interval $(0.804,\ 0.936)$; $n=1000$ gives $\mathrm{SE}=0.0106$ and $(0.849,\ 0.891)$. A "2 percentage point improvement" on a test set of 100 is well within noise.

**Comparing models.**

- Same test set: use a **paired** comparison (McNemar's test on the examples where the models disagree, or a paired $t$-test/bootstrap on per-example loss differences). Treating the two accuracies as independent is conservative because the same examples make errors correlated.
- Independent test sets: two-proportion $z$ test, $\mathrm{SE}=\sqrt{\hat p_1(1-\hat p_1)/n_1+\hat p_2(1-\hat p_2)/n_2}$.
- Always ask whether the difference is **larger than its standard error**, and whether it matters practically (Topic 11).

**Resampling.** The **bootstrap** draws samples of size $n$ with replacement from the test set, recomputes the metric each time, and uses the percentiles as an interval; it works for metrics without simple formulas (F1, AUC). **$k$-fold cross-validation** averages $k$ estimates; the average has lower variance than a single split, but the folds are not independent, so the naive standard error is optimistic.

**Pitfalls.**

| Pitfall | Why it misleads |
|---|---|
| Reusing the test set for tuning | the test score becomes biased upward (selection bias) |
| Many model variants compared | with $m$ comparisons at level $\alpha$, $P(\ge1\text{ false win})=1-(1-\alpha)^m$ (Bonferroni: use $\alpha/m$) |
| Small or imbalanced test sets | huge standard error for the minority class |
| Reporting a single run | random seeds, data splits and initialisation add variance; report mean and spread |
| Data leakage | train and test not independent, so the SE formulas and the estimates are invalid |

## 4. Estimation and Hypothesis Testing in Experiments

An **A/B test** randomly assigns units to control (A) and treatment (B) and compares an outcome. Randomisation makes the groups comparable in expectation, so a difference can be attributed to the treatment rather than to confounders. The analysis is exactly Topics 10 and 11:

- **Estimate** the effect: $\hat\Delta=\hat p_B-\hat p_A$ with confidence interval $\hat\Delta\pm1.96\sqrt{\frac{\hat p_A(1-\hat p_A)}{n_A}+\frac{\hat p_B(1-\hat p_B)}{n_B}}$.
- **Test** $H_0:p_A=p_B$ with the pooled two-proportion $z$ statistic

$$Z=\frac{\hat p_B-\hat p_A}{\sqrt{\hat p(1-\hat p)\big(\frac1{n_A}+\frac1{n_B}\big)}},\qquad\hat p=\frac{x_A+x_B}{n_A+n_B}.$$

- **Plan the sample size before the experiment** (power analysis): to detect a true difference $\Delta$ with power $1-\beta$ at level $\alpha$,

$$n_{\text{per group}}\ \approx\ \frac{(z_{\alpha/2}+z_\beta)^2\,[p_A(1-p_A)+p_B(1-p_B)]}{\Delta^2}.$$

```mermaid
flowchart TD
    A["Define metric, hypothesis, minimum effect worth detecting"] --> B["Power analysis: choose n, alpha, power"]
    B --> C["Randomise units to A / B; run for the planned n"]
    C --> D["Estimate effect + confidence interval"]
    D --> E["Test H0 (z or t test, p-value)"]
    E --> F{"Significant AND practically meaningful?"}
    F -- yes --> G["Ship / adopt (check guardrail metrics)"]
    F -- no --> H["Do not conclude 'no effect':<br/>report interval and power"]
```

**Common experimental errors.** Peeking and stopping as soon as $p<0.05$ (inflates Type I error); testing many metrics or segments without correction; ignoring that users, not page views, are the independent units; and confusing a statistically significant tiny effect with an important one (Topic 11).

## 5. Dataset Sampling, Distribution Shift and Limits of Statistical Assumptions

**The central assumption.** Almost all the results of this course assume the data are **iid draws from the same distribution that the model will face**. Generalisation guarantees (WLLN, CLT, confidence intervals) are statements about that distribution.

**How it fails.**

| Problem | Meaning | Example |
|---|---|---|
| **Sampling / selection bias** | sample not representative of the target population | survey only of app users; survivorship bias |
| **Covariate shift** | $P(x)$ changes, $P(y\mid x)$ stays the same | deployment images are brighter than training images |
| **Label (prior) shift** | $P(y)$ changes | disease prevalence differs between hospitals |
| **Concept drift** | $P(y\mid x)$ changes over time | customer behaviour after a policy change |
| **Dependence** | samples not independent | time series, repeated users, patients with several records |
| **Leakage** | information from test enters training | duplicates across splits; target-derived features |

**Effect on estimates.** A model's accuracy is a weighted average of its accuracy in sub-populations (law of total probability, Topic 1). If group $g$ has accuracy $a_g$ and the deployment mix is $q_g$ while the training mix was $p_g$, the training accuracy $\sum_gp_ga_g$ is no longer the right number; deployment accuracy is $\sum_gq_ga_g$.

**Importance weighting (covariate shift)** *(Supplementary)*: reweight each training example by $w(x)=q(x)/p(x)$ to estimate performance under the new distribution: $E_q[\ell]=E_p\big[w(x)\ell\big]$ (a change of measure; compare the change of variables in Topic 4). Weights with huge variance make this unstable.

**Practical safeguards:** random (or stratified) sampling; time-based splits for temporal data; group-aware splits; monitoring input and prediction distributions in production; reporting uncertainty rather than a single number; and stating the population to which the conclusion applies. **Limits of the toolkit:** $p$-values and intervals quantify *sampling* error only, not bias, wrong model specification, leakage, or shift; the normal approximations (CLT) need adequate $n$; and all of the above describe association, whereas causal claims need randomisation or explicit causal assumptions.

## 6. Computation

```python
import numpy as np
from scipy import stats

# 1. Beta-Binomial update: prior Beta(1,1), 7 successes of 20
post = stats.beta(1 + 7, 1 + 13)
print(round(post.mean(), 3), np.round(post.interval(0.95), 3))
# 0.364 [0.181 0.57]

# 2. Naive Bayes posterior odds (two words)
odds = (0.4 / 0.6) * (0.6 / 0.1) * (0.5 / 0.2)
print(round(odds, 1), round(odds / (1 + odds), 3))   # 10.0 0.909

# 3. A/B test: 200/5000 vs 245/5000
xa, xb, n = 200, 245, 5000
pa, pb, pp = xa / n, xb / n, (xa + xb) / (2 * n)
se0 = (pp * (1 - pp) * 2 / n) ** 0.5
z = (pb - pa) / se0
print(round(z, 2), round(2 * stats.norm.sf(z), 4))   # 2.18 0.0291
se1 = (pa*(1-pa)/n + pb*(1-pb)/n) ** 0.5
print(round(pb - pa - 1.96 * se1, 4),
      round(pb - pa + 1.96 * se1, 4))                # 0.0009 0.0171

# 4. Distribution shift: accuracy by group
acc, train, deploy = [0.9, 0.6], [0.7, 0.3], [0.3, 0.7]
print(np.dot(acc, train), np.dot(acc, deploy))       # 0.81 0.69
```

## Worked Example

**Problem.** An e-commerce team tests a redesigned checkout page. Users were randomly assigned: control $x_A=200$ purchases out of $n_A=5000$; treatment $x_B=245$ out of $n_B=5000$. (a) Estimate the effect and test whether the redesign changes the purchase rate at $\alpha=0.05$. (b) Give a $95\%$ confidence interval for the difference. (c) Was the experiment adequately powered for a true difference of $0.9$ percentage points? How many users per group are needed for $80\%$ and $90\%$ power? (d) Interpret and give a recommendation.

**Given.** $\hat p_A=200/5000=0.040$, $\hat p_B=245/5000=0.049$, observed difference $\hat\Delta=0.009$ (relative lift $0.009/0.040=22.5\%$). Random assignment, large samples ($n\hat p\ge10$ in all cells).

**Approach.** Two-proportion $z$ test with the pooled standard error (null hypothesis equal rates), an unpooled interval for the effect, and a power analysis.

**(a) Test.**

1. $H_0:p_A=p_B$ versus $H_1:p_A\ne p_B$ (the redesign could also hurt).
2. Pooled rate $\hat p=\dfrac{200+245}{10000}=0.0445$.
3. $\mathrm{SE}_0=\sqrt{0.0445\times0.9555\times\Big(\tfrac1{5000}+\tfrac1{5000}\Big)}=\sqrt{1.7008\times10^{-5}}=0.004124.$
4. $z=\dfrac{0.009}{0.004124}=2.18$; two-sided $p=2P(Z>2.18)=0.0291$.
5. $p=0.029<0.05$ (and $\lvert z\rvert>1.96$): **reject $H_0$ at the $5\%$ level**; but at $\alpha=0.01$ we would not (critical value $2.576$).

**(b) Confidence interval.** Unpooled standard error:

$$\mathrm{SE}=\sqrt{\frac{0.04\times0.96}{5000}+\frac{0.049\times0.951}{5000}}=\sqrt{1.6999\times10^{-5}}=0.004123.$$

$$0.009\pm1.96(0.004123)=0.009\pm0.0081\ \Rightarrow\ (0.0009,\ 0.0171).$$

The interval excludes $0$ (consistent with the test) but is wide: the true lift could be anywhere from $0.09$ to $1.7$ percentage points.

**(c) Power and sample size.** With a true difference $0.009$, the standardised shift is $\delta=0.009/0.004123=2.18$, so

$$\text{power}\approx P(Z>1.96-2.18)=P(Z>-0.22)\approx0.59\ (\text{adding the negligible lower tail gives }0.588).$$

The test had only about $59\%$ power to detect a real effect of this size. Required sample size per group:

$$n\approx\frac{(1.96+0.8416)^2\,(0.04\times0.96+0.049\times0.951)}{0.009^2}=\frac{7.849\times0.08500}{0.000081}=8237\quad(80\%\text{ power}),$$

and $(1.96+1.2816)^2$ in place of the first factor gives $n\approx11027$ per group for $90\%$ power.

**(d) Interpretation.** There is statistically significant evidence ($p=0.029$) that the redesign raised the purchase rate, with an estimated absolute lift of $0.9$ percentage points ($22.5\%$ relative), but the interval is wide and the experiment was underpowered, so the estimate of the lift is imprecise (a significant result from a low-powered test tends to overstate the true effect). Recommendation: the result favours adopting the redesign, but because it is only borderline significant, the team should check guardrail metrics (returns, revenue per user), confirm that the effect is practically valuable ($0.9$ points of conversion at their traffic), and, if the decision is costly, extend the test to about $8200$ to $11000$ users per group. The analysis was valid only because the sample size and the stopping rule were fixed in advance: stopping at the first $p<0.05$ would inflate the false-positive rate.

## Common Mistakes

> **Watch Out:** Treating a single test-set number as exact. An accuracy of $87\%$ on $100$ examples has a $95\%$ interval of about $(80\%,\ 94\%)$; model A at $87\%$ and model B at $82\%$ on such a test set give $z=0.98$, $p=0.33$: no evidence that A is better. Report intervals, use paired comparisons on the same test set, and keep the test set untouched until the final evaluation.

> **Watch Out:** Misreading probabilities. A $p$-value is $P(\text{data this extreme}\mid H_0)$, not $P(H_0\mid\text{data})$; a confidence interval is a statement about a procedure, while a Bayesian credible interval is a statement about the parameter given the data and the prior. Likewise $P(\text{positive test}\mid\text{disease})\ne P(\text{disease}\mid\text{positive test})$: ignoring the prior (base rate) is the base-rate fallacy, and Bayes' rule corrects it.

> **Watch Out:** Assuming the future looks like the sample. All the standard errors above describe **sampling** variation under iid sampling from the target population; they say nothing about bias from a non-representative sample, covariate or label shift, leakage, or drift. A model with $90\%$ accuracy on a training mix can have $69\%$ accuracy after the population mix changes. Also, running many tests inflates false positives: $20$ independent tests at $\alpha=0.05$ give a $64\%$ chance of at least one spurious significant result.

## Solved Practice Questions

### Q1 (Bayesian updating and Naive Bayes)

An email filter has prior $P(\text{spam})=0.4$. The word "offer" appears in $60\%$ of spam and $10\%$ of non-spam; the word "free" appears in $50\%$ of spam and $20\%$ of non-spam. Assuming the words are conditionally independent given the class, find the probability that an email containing both words is spam. Show that the result does not depend on the order in which the words are processed.

**Solution.** Prior odds $=0.4/0.6=0.667$. Likelihood ratios: "offer": $0.6/0.1=6$; "free": $0.5/0.2=2.5$.

*Both words:* posterior odds $=0.667\times6\times2.5=10$, so $P(\text{spam}\mid\text{both})=\dfrac{10}{11}=0.909$. Direct check: $P(\text{both},\text{spam})=0.4(0.6)(0.5)=0.12$; $P(\text{both},\text{ham})=0.6(0.1)(0.2)=0.012$; $0.12/(0.12+0.012)=0.909$.

*Sequential:* after "offer" alone, odds $=0.667\times6=4$, probability $0.8$ (the posterior $0.8$ becomes the new prior); then "free": odds $=4\times2.5=10$, probability $0.909$. Multiplication commutes, so the order of evidence is irrelevant. The independence assumption is doing real work: if the two words are positively correlated in spam, the true posterior is lower than $0.909$ (Naive Bayes is over-confident).

### Q2 (uncertainty in model evaluation)

Model A is correct on $87$ of $100$ test examples and model B on $82$ of $100$. (a) Give a $95\%$ interval for A's accuracy. (b) Is A significantly better than B (treating the test sets as independent)? (c) What happens to the interval if A still scores $87\%$ on $1000$ examples? (d) What would you do differently since both models were scored on the same examples?

**Solution.**

(a) $\mathrm{SE}=\sqrt{0.87\times0.13/100}=0.0336$; interval $0.87\pm0.0659=(0.804,\ 0.936)$. A bootstrap of the $100$ outcomes gives about $(0.80,\ 0.93)$.

(b) $\mathrm{SE}_{\text{diff}}=\sqrt{\frac{0.87\times0.13}{100}+\frac{0.82\times0.18}{100}}=0.0511$; $z=0.05/0.0511=0.98$, $p=0.33$: **no significant difference**.

(c) $\mathrm{SE}=\sqrt{0.87\times0.13/1000}=0.0106$; interval $(0.849,\ 0.891)$: about $\sqrt{10}\approx3.2$ times narrower.

(d) Use a **paired** test (McNemar, or a bootstrap of the per-example differences): errors of two models on the same inputs are correlated, so the unpaired standard error overstates the noise and a real difference may be detectable even when the unpaired test fails. Also guard against using the same test set repeatedly for model selection.

### Q3 (distribution shift and multiple testing)

A classifier has accuracy $0.90$ on group A and $0.60$ on group B. (a) If training data were $70\%$ A and $30\%$ B, what overall accuracy is measured on a test set with that mix, and what accuracy will be seen in deployment where the mix is $30\%$ A and $70\%$ B? (b) What importance weights would let the original test set estimate deployment performance? (c) A team tests $20$ model variants against a baseline, each at $\alpha=0.05$; how likely is at least one false "win" if none is truly better, and what per-test level keeps the family-wise error at $0.05$?

**Solution.**

(a) Law of total probability: test-mix accuracy $0.7(0.9)+0.3(0.6)=0.63+0.18=0.81$; deployment accuracy $0.3(0.9)+0.7(0.6)=0.27+0.42=0.69$. The headline number drops by $12$ points although the model is unchanged.

(b) Covariate-shift weights $w=q/p$: group A: $0.3/0.7=0.429$; group B: $0.7/0.3=2.333$. The weighted accuracy $\dfrac{\sum w_ic_i}{\sum w_i}$ over the test set (with $c_i$ the correctness indicators) estimates $0.69$ because group A examples count for $0.429\times0.7=0.3$ of the weight and group B for $2.333\times0.3=0.7$. The large weight on B means a small number of B examples dominate the estimate, so its variance is high.

(c) $P(\ge1\text{ false win})=1-0.95^{20}=0.642$; expected number of false wins $=20\times0.05=1$. Bonferroni correction uses $\alpha/m=0.05/20=0.0025$ per test, keeping the family-wise error at most $0.05$ (conservative but simple).

## Unsolved Practice Set

1. A diagnostic test has sensitivity $95\%$ and specificity $90\%$, and the disease prevalence is $2\%$. (a) Compute the probability of disease given a positive test and explain why it is far lower than the sensitivity. (b) Give the odds-form update, and find the posterior if a second, independent, identical test is also positive. (c) Explain what changes if the same test is used in a high-risk clinic with prevalence $30\%$.

2. A classifier is evaluated on $400$ test images and is correct on $352$. (a) Give a $95\%$ confidence interval for its accuracy and state the assumptions. (b) How many test images are needed for the interval half-width to be at most $1.5$ percentage points (use $\hat p=0.88$)? (c) A second model scores $360/400$ on the same images. Explain precisely why an unpaired two-proportion test is not the best choice and what you would do instead, and why testing $50$ model variants against the baseline at $\alpha=0.05$ without correction is dangerous.

3. A recommender is trained on logs collected from users in one country and deployed in another. (a) Name the kinds of distribution shift that may occur and give a concrete example of each. (b) Show, using the law of total probability, how overall accuracy depends on the deployment mix of sub-populations, and construct numerical accuracies for two sub-populations that give a training-mix accuracy of $0.85$ but a deployment accuracy of $0.70$. (c) Describe two monitoring or sampling practices that would detect or reduce the problem, and state what a confidence interval computed on the training-country test set does and does not guarantee.

## One-Page Revision Sheet

*(All items are application connections of Topics 1 to 11.)*

### Probability and uncertainty

| Idea | Key point |
|---|---|
| Aleatoric vs epistemic | irreducible randomness vs lack of knowledge (shrinks with data) |
| Log-loss / cross-entropy | negative log-likelihood; minimising it is MLE |
| Squared error | Gaussian MLE |
| Calibration | predicted $p$ should match observed frequency |

### Bayesian updating

| Item | Formula |
|---|---|
| Bayes | posterior $\propto$ likelihood $\times$ prior |
| Odds form | posterior odds $=$ prior odds $\times$ LR (LRs multiply; order irrelevant) |
| Naive Bayes | $P(c\mid\mathbf x)\propto P(c)\prod_jP(x_j\mid c)$ (conditional independence) |
| Beta–Binomial | prior $\mathrm{Beta}(a,b)$, data $k/n$ $\Rightarrow$ $\mathrm{Beta}(a+k,\ b+n-k)$; mean $\frac{a+k}{a+b+n}$ |
| MAP vs MLE | prior acts as regulariser; flat prior $\Rightarrow$ MAP $=$ MLE |

### Evaluation uncertainty

| Quantity | Formula |
|---|---|
| Accuracy SE | $\sqrt{\hat p(1-\hat p)/n}$; interval $\hat p\pm1.96\,\mathrm{SE}$ |
| Two models, independent | $\sqrt{\mathrm{SE}_1^2+\mathrm{SE}_2^2}$ |
| Same test set | use paired test (McNemar, paired bootstrap) |
| Multiple comparisons | $P(\ge1\text{ false positive})=1-(1-\alpha)^m$; Bonferroni $\alpha/m$ |

### A/B testing

| Step | Formula |
|---|---|
| Test | $Z=\dfrac{\hat p_B-\hat p_A}{\sqrt{\hat p(1-\hat p)(1/n_A+1/n_B)}}$, pooled $\hat p$ |
| Interval | $\hat\Delta\pm1.96\sqrt{\hat p_A\hat q_A/n_A+\hat p_B\hat q_B/n_B}$ |
| Sample size | $n\approx\dfrac{(z_{\alpha/2}+z_\beta)^2[p_Aq_A+p_Bq_B]}{\Delta^2}$ per group |
| Rules | fix $n$ and stopping rule in advance; randomise; check practical size |

### Shift and limits

- Overall accuracy $=\sum_gq_ga_g$ (deployment mix $q$); training-mix number is not deployment accuracy.
- Shifts: covariate $P(x)$, label $P(y)$, concept $P(y\mid x)$; plus selection bias, dependence, leakage.
- Importance weights $w=q/p$ estimate performance under the new distribution (high variance if weights are large).
- Intervals and $p$-values measure **sampling** error only; they cannot repair bias, shift, leakage or a misspecified model, and do not by themselves establish causation.

### Decision rules

1. Report uncertainty (interval or SE), not just a point metric.
2. Compare models with paired methods on the same data; correct for many comparisons.
3. Plan sample size by power analysis; do not peek.
4. State the population your sample represents; monitor for shift after deployment.
5. $p$-value $\ne P(H_0)$; confidence interval $\ne$ credible interval; $P(A\mid B)\ne P(B\mid A)$.
