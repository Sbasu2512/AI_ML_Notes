# Statistical Reasoning for AI and Data Science

*EMC 5103 – Probability and Statistics*

> **Intuition:** Every dataset is one random sample of a messy world, and every model is a bet made from that sample. Probability gives the language for the bet ("how sure are we?"), Bayes' rule says how to change our mind when evidence arrives, confidence intervals and tests say how much of an observed number is real signal and how much is sampling luck, and the assumptions behind all of this (samples that look like the future) tell us when to distrust the numbers. This topic ties Topics 1 to 11 to everyday machine-learning practice.

> **Scope note:** this topic is a set of **application connections** between the syllabus material and AI and data-science practice. It is not an additional official syllabus heading; everything here applies results from Topics 1 to 11, and any extension beyond them is marked *(Supplementary)*.

## 1. Introduction and Overview

**What the topic is about.** How the probability and statistics of Topics 1 to 11 are used to reason about data and models: probability as a model of uncertainty, Bayesian updating and probabilistic classification, uncertainty in evaluating models, estimation and testing in experiments, and the limits of the assumptions behind all of it.

**Why it matters.** A model's metric is a random variable, a business experiment is a hypothesis test, and a deployed model faces data that differ from its training sample. Without this reasoning one cannot say whether an improvement is real, whether a probability can be trusted, or whether a result will survive deployment.

**Problem addressed.** Turning "the new model scored higher" into a defensible statement with a stated uncertainty, a stated population, and a stated decision rule.

**Relevance within the subject.** It is the integration topic: Topic 1 (Bayes, independence), Topics 3 to 6 (moments, sums, CLT), Topics 7 to 9 (estimation, likelihood), Topics 10 and 11 (intervals, tests) all appear here.

**Prerequisites.** Conditional probability and Bayes' rule, expectation and variance, the CLT, maximum likelihood, confidence intervals, hypothesis tests.

**Major components.**

```mermaid
flowchart TD
    A["Statistical reasoning<br/>for AI"] --> B["Probability as uncertainty<br/>aleatoric, epistemic, calibration"]
    A --> C["Bayesian updating<br/>and classification"]
    A --> D["Uncertainty in evaluation<br/>SE, CI, bootstrap, paired tests"]
    A --> E["Experiments<br/>A/B tests, power"]
    A --> F["Sampling and shift<br/>limits of assumptions"]
    C --> C1["Bayes, odds form,<br/>Naive Bayes, Beta-Binomial"]
    D --> D1["Multiple comparisons"]
    F --> F1["Covariate, label, concept shift<br/>leakage, dependence"]
```

*Figure 1. Topic hierarchy: each branch applies results from Topics 1 to 11 to a practical question.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Probability as a model of uncertainty in data and predictions

**Definition.** A probabilistic model describes data through a distribution $p(y\mid x;\theta)$. Two sources of uncertainty are distinguished: **aleatoric** (genuine randomness in the outcome) and **epistemic** (ignorance about the model or its parameters).

**Intuition.** Aleatoric uncertainty is the coin that is truly random; epistemic uncertainty is not knowing how biased the coin is because you have flipped it only twenty times.

**Purpose and significance.** Separating the two tells us what more data can fix (epistemic) and what it cannot (aleatoric), and a probabilistic prediction lets a decision use the confidence and not only the label.

**Detailed explanation.** A classifier that outputs $\hat p(y=1\mid x)=0.8$ makes a probability statement (through the sigmoid or softmax). It is **calibrated** if, among all cases predicted at $0.8$, about $80\%$ are truly positive. A model can be accurate yet badly calibrated; calibration matters whenever the probability feeds a decision (risk, ranking, cost-sensitive thresholds). Loss functions are likelihoods (Topic 9): training by cross-entropy is maximum likelihood estimation for Bernoulli or categorical labels, and squared-error regression is Gaussian MLE. Features, labels, noise, random initial weights, mini-batches and the performance metric itself are random variables, so expectation, variance and covariance (Topics 3 and 5) apply; for example a mini-batch gradient of batch size $b$ has variance $\sigma^2/b$ (Topic 6).

**Types and classifications.**

| Type | Meaning | Reducible with more data? | Example |
|---|---|---|---|
| **Aleatoric** | genuine randomness in the outcome | no | coin toss, sensor noise, whether a customer clicks |
| **Epistemic** | ignorance about the model or parameters | yes | uncertainty about $p$ from $n=20$ observations |

**Formulation.** The average negative log-likelihood of Bernoulli labels is the **log-loss**
$$\mathrm{NLL}=-\frac1n\sum_{i=1}^n\big[y_i\ln\hat p_i+(1-y_i)\ln(1-\hat p_i)\big].$$
*Legend:* $y_i\in\{0,1\}$ true labels, $\hat p_i$ predicted probabilities, $n$ cases. *Meaning:* it punishes confident wrong predictions heavily. *Reasoning:* it is $-\frac1n\ln$ of the likelihood of the labels (Section 4.3). *Assumptions:* independent labels. *Use:* training objective and a probabilistic score (the Brier score $\frac1n\sum(\hat p_i-y_i)^2$ is a bounded alternative). *Example:* predictions $(0.8,0.7,0.6)$ for three true positives give $\mathrm{NLL}=\frac{\ln1.25+\ln1.4286+\ln1.6667}{3}=0.3635$.

**Short example.** The sample mean of $1000$ labels with $27.7\%$ positives minimizes the log-loss at $\hat p=0.277$ (Section 5.1); epistemic uncertainty about $p$ shrinks with $n$, aleatoric uncertainty of each label does not.

**Visual representation.** The two-row table above: read the last column as "what would more data change".

**Practical relevance.** Risk scoring, ranking, calibrated probabilities for decision thresholds, and uncertainty reporting.

### 2.2 Bayesian updating

**Definition.** Bayes' rule updates a prior belief $P(H)$ into a posterior $P(H\mid E)$ after evidence $E$:
$$P(H\mid E)=\frac{P(E\mid H)\,P(H)}{P(E)},\qquad P(E)=\sum_HP(E\mid H)P(H).$$

**Intuition.** Start with what you believed, multiply by how well each hypothesis explains the new evidence, and renormalize.

**Purpose and significance.** It is the rule for learning from data sequentially, and it corrects the base-rate fallacy.

**Detailed explanation.** In **odds form**, posterior odds equal prior odds times the likelihood ratio:
$$\frac{P(H_1\mid E)}{P(H_0\mid E)}=\frac{P(H_1)}{P(H_0)}\times\frac{P(E\mid H_1)}{P(E\mid H_0)}.$$
Each independent piece of evidence multiplies the odds by its own likelihood ratio, and the order of the evidence does not matter. The posterior from one observation becomes the prior for the next.

**Types and classifications.** Discrete hypotheses (spam or not, disease or not); continuous parameters (Beta-Binomial below); sequential versus batch updating.

**Formulation (Beta-Binomial, *Supplementary*).** With prior $\mathrm{Beta}(a,b)$ on a success probability $p$ and $k$ successes in $n$ trials,
$$p\mid\text{data}\sim\mathrm{Beta}(a+k,\ b+n-k),\qquad E[p\mid\text{data}]=\frac{a+k}{a+b+n}=w\cdot\frac kn+(1-w)\frac a{a+b},\quad w=\frac{n}{a+b+n}.$$
*Legend:* $a,b$ prior pseudo-counts of successes and failures, $k/n$ the MLE, $w$ the weight on the data. *Meaning:* the posterior mean is a weighted average of the MLE and the prior mean. *Reasoning:* multiplying the prior density by the Binomial likelihood (Section 4.1); the prior acts like $a+b$ imaginary observations, that is **regularization**. *Assumptions:* Binomial likelihood, Beta prior (**conjugacy**). *Use:* estimates from few trials, with shrinkage; MAP with a flat prior equals the MLE. *Example:* prior $\mathrm{Beta}(1,1)$ and $k=7$, $n=20$ give $\mathrm{Beta}(8,14)$ with mean $0.364$, sd $0.100$ and $95\%$ credible interval $(0.181,0.570)$.

**Short example.** Prior $\mathrm{Beta}(20,20)$ (a strong belief in $0.5$) and the same data give a posterior mean of $0.45$, whereas $\mathrm{Beta}(2,8)$ gives $0.30$ (Section 5.1).

**Visual representation.**

```mermaid
flowchart LR
    P["Prior belief P(H)"] --> U["Update with<br/>likelihood P(E given H)"]
    D["New evidence E"] --> U
    U --> Q["Posterior P(H given E)"]
    Q -->|"becomes the prior for<br/>the next observation"| P
```

*Figure 2. Sequential Bayesian updating: today's posterior is tomorrow's prior.*

**Practical relevance.** Spam filtering, A/B testing with priors, medical test interpretation, regularization, Thompson sampling *(Supplementary)*.

### 2.3 Probabilistic classification

**Definition.** A probabilistic classifier picks the class with the highest posterior $P(c\mid\mathbf{x})\propto P(\mathbf{x}\mid c)P(c)$. **Naive Bayes** assumes the features are conditionally independent given the class (Topic 1).

**Intuition.** Multiply the evidence from each feature separately, as if each word in an email voted independently.

**Purpose and significance.** Estimating $P(\mathbf{x}\mid c)$ for many features is hard; the independence assumption makes it a product of one-dimensional estimates.

**Detailed explanation.** The assumption is usually false, yet the classifier often ranks classes well; its probability outputs, however, tend to be over-confident when features are correlated (Section 5.1). Class conditionals are estimated by smoothed MLE (Topic 9). **Discriminative** models (logistic regression) model $P(c\mid\mathbf{x})$ directly. With unequal error costs, classify as positive when the posterior exceeds a threshold taken from the cost ratio, not automatically $0.5$.

**Types and classifications.**

| Model | Models | Strength | Weakness |
|---|---|---|---|
| **Naive Bayes** (generative) | $P(\mathbf{x}\mid c)P(c)$ | few parameters, fast, works with little data | independence assumption, over-confident probabilities |
| **Logistic regression** (discriminative) | $P(c\mid\mathbf{x})$ | usually better calibrated | needs optimization, more data |

**Formulation.**
$$P(c\mid x_1,\dots,x_d)\ \propto\ P(c)\prod_{j=1}^dP(x_j\mid c).$$
*Legend:* $c$ class, $x_j$ feature $j$. *Meaning:* posterior is prior times a product of per-feature likelihoods. *Reasoning:* conditional independence factorizes the joint likelihood (Section 4.2). *Assumptions:* features conditionally independent given the class. *Use:* text classification, quick baselines. *Example:* prior spam $0.4$, "offer" likelihood ratio $6$, "free" ratio $2.5$ give odds $0.667\times6\times2.5=10$, so $P(\text{spam})=0.909$ (Section 10).

**Short example.** Six copies of one noisy signal fed to Naive Bayes are counted as six independent pieces of evidence, so its probabilities are pushed toward $0$ and $1$ (Section 5.1: $1094$ cases above $0.9$, only $73.5\%$ truly positive).

**Visual representation.**

```mermaid
flowchart TD
    R["Email"] --> S["Prior: spam 0.4, ham 0.6"]
    S -->|"spam"| S1["offer: 0.6<br/>free: 0.5<br/>joint 0.12"]
    S -->|"ham"| H1["offer: 0.1<br/>free: 0.2<br/>joint 0.012"]
    S1 --> Z["Posterior spam =<br/>0.12 / (0.12 + 0.012) = 0.909"]
    H1 --> Z
```

*Figure 3. A two-class probability tree for Naive Bayes with two words: branch probabilities multiply along each path and the posterior normalizes the two paths.*

**Practical relevance.** Spam and sentiment baselines, medical decision support, quick probabilistic models.

### 2.4 Sampling variation, confidence and uncertainty in model evaluation

**Definition.** A test-set metric is a **statistic**: it varies from one test sample to another, so it has a sampling distribution, a standard error and a confidence interval (Topics 6 and 10).

**Intuition.** Measuring accuracy on 100 images is like polling 100 voters: another batch of 100 would give a different number.

**Purpose and significance.** It decides whether a difference between two models is signal or noise.

**Detailed explanation.** If test examples are independent draws, the number correct is $\mathrm{Bin}(n,p)$. **Comparing models.** On the same test set use a **paired** comparison (McNemar's test on the examples where the models disagree, or a paired bootstrap), because the two models' errors are correlated. On independent test sets use a two-proportion $z$ test. Always ask whether the difference exceeds its standard error and whether it matters practically (Topic 11). **Resampling:** the **bootstrap** resamples the test set with replacement, recomputes the metric and takes percentiles; it works for metrics without a simple formula (F1, AUC). **$k$-fold cross-validation** averages $k$ estimates; the folds are not independent, so the naive standard error is optimistic.

**Types and classifications.**

| Pitfall | Why it misleads |
|---|---|
| Reusing the test set for tuning | the test score becomes biased upward (selection bias) |
| Many model variants compared | with $m$ comparisons at level $\alpha$, $P(\ge1\text{ false win})=1-(1-\alpha)^m$ (Bonferroni: use $\alpha/m$) |
| Small or imbalanced test sets | huge standard error for the minority class |
| Reporting a single run | seeds, splits and initialization add variance; report mean and spread |
| Data leakage | train and test not independent, so the SE formulas and estimates are invalid |

**Formulation.**
$$\mathrm{SE}(\hat p)=\sqrt{\frac{\hat p(1-\hat p)}{n}},\qquad \hat p\pm1.96\,\mathrm{SE}\ \ (\text{approx. }95\%\text{ interval}).$$
*Legend:* $\hat p$ observed accuracy, $n$ test size. *Meaning:* the typical error of the accuracy estimate. *Reasoning:* variance of a binomial proportion, plus the CLT (Section 4.4). *Assumptions:* independent examples, $n\hat p$ and $n(1-\hat p)$ not small. *Use:* error bars on accuracy. *Example:* $\hat p=0.87$: $n=100$ gives $\mathrm{SE}=0.0336$ and $(0.804,0.936)$; $n=1000$ gives $0.0106$ and $(0.849,0.891)$.

**Short example.** A "2 percentage point improvement" on a test set of $100$ is well within noise.

**Visual representation.**

```mermaid
flowchart TD
    A["Two models, one test set"] --> B{"Same examples?"}
    B -- yes --> C["Paired test<br/>McNemar or paired bootstrap"]
    B -- no --> D["Two-proportion z test<br/>SE = sqrt(SE1^2 + SE2^2)"]
    C --> E{"Many variants compared?"}
    D --> E
    E -- yes --> F["Correct: Bonferroni alpha/m"]
    E -- no --> G["Report estimate, interval,<br/>practical size"]
    F --> G
```

*Figure 4. Choosing the comparison: pair when the examples are shared, correct when many comparisons are made.*

**Practical relevance.** Benchmark reporting, model selection, regression testing of ML systems.

### 2.5 Estimation and hypothesis testing in experiments

**Definition.** An **A/B test** randomly assigns units to control (A) and treatment (B) and compares an outcome; randomization makes the groups comparable in expectation, so a difference can be attributed to the treatment.

**Intuition.** A fair coin decides who gets the new feature, so nothing except the feature differs systematically between the groups.

**Purpose and significance.** It is the standard way to establish that a change causes an improvement.

**Detailed explanation.** The analysis is Topics 10 and 11: *estimate* the effect $\hat\Delta=\hat p_B-\hat p_A$ with a confidence interval, *test* $H_0:p_A=p_B$, and *plan the sample size before the experiment* by a power analysis. The units must be the independent entities (users, not page views).

**Types and classifications.** Two-sided versus one-sided tests; fixed-horizon versus sequential designs *(Supplementary)*; proportion outcomes versus means ($t$ tests).

**Formulation.**
$$Z=\frac{\hat p_B-\hat p_A}{\sqrt{\hat p(1-\hat p)\big(\frac1{n_A}+\frac1{n_B}\big)}},\ \ \hat p=\frac{x_A+x_B}{n_A+n_B};\qquad n_{\text{per group}}\approx\frac{(z_{\alpha/2}+z_\beta)^2\,[p_A(1-p_A)+p_B(1-p_B)]}{\Delta^2}.$$
*Legend:* $x_A,x_B$ successes, $n_A,n_B$ group sizes, $\Delta$ true difference to detect, $z_{\alpha/2}$ and $z_\beta$ normal quantiles for level $\alpha$ and power $1-\beta$. *Meaning:* the first is the pooled test statistic, the second the required sample size. *Reasoning:* Section 4.5. *Assumptions:* large samples, independent units, a fixed stopping rule. *Use:* ship or reject a change, and plan its duration. *Example:* Section 6, Worked Example 1.

**Short example.** If rates are $4.0\%$ and $4.9\%$, about $8237$ users per group give $80\%$ power at $\alpha=0.05$.

**Visual representation.**

```mermaid
flowchart TD
    A["Define metric, hypothesis, minimum effect worth detecting"] --> B["Power analysis: choose n, alpha, power"]
    B --> C["Randomise units to A or B; run for the planned n"]
    C --> D["Estimate effect + confidence interval"]
    D --> E["Test H0 with z or t test, p-value"]
    E --> F{"Significant AND practically meaningful?"}
    F -- yes --> G["Ship or adopt; check guardrail metrics"]
    F -- no --> H["Do not conclude no effect:<br/>report interval and power"]
```

*Figure 5. The life cycle of a well-run experiment: decisions are fixed before the data arrive.*

**Practical relevance.** Product experimentation, clinical trials, model rollouts.

### 2.6 Dataset sampling, distribution shift and limitations of statistical assumptions

**Definition.** The results of this course assume the data are **iid draws from the distribution the model will face**. **Distribution shift** is any difference between the training and deployment distributions.

**Intuition.** Polling only people who answer their phones tells you about phone-answerers.

**Purpose and significance.** It identifies when the standard errors and intervals are not valid and what to monitor.

**Detailed explanation.** A model's accuracy is a weighted average of its accuracy in sub-populations (law of total probability, Topic 1). If group $g$ has accuracy $a_g$ and the deployment mix is $q_g$ while the training mix was $p_g$, the training accuracy $\sum_gp_ga_g$ is no longer the right number; deployment accuracy is $\sum_gq_ga_g$. **Importance weighting** *(Supplementary)* reweights each example by $w(x)=q(x)/p(x)$ to estimate performance under the new distribution.

**Types and classifications.**

| Problem | Meaning | Example |
|---|---|---|
| **Sampling or selection bias** | sample not representative of the target population | survey only of app users; survivorship bias |
| **Covariate shift** | $P(x)$ changes, $P(y\mid x)$ stays | deployment images are brighter than training images |
| **Label (prior) shift** | $P(y)$ changes | disease prevalence differs between hospitals |
| **Concept drift** | $P(y\mid x)$ changes over time | customer behaviour after a policy change |
| **Dependence** | samples not independent | time series, repeated users, patients with several records |
| **Leakage** | information from test enters training | duplicates across splits; target-derived features |

**Formulation.** $E_q[\ell]=E_p\big[w(x)\ell\big]$ with $w(x)=q(x)/p(x)$. *Legend:* $p$ training density, $q$ deployment density, $\ell$ the loss or error indicator. *Meaning:* an expectation under the new distribution computed from old samples. *Reasoning:* change of measure (Section 4.7). *Assumptions:* $q(x)>0\Rightarrow p(x)>0$ (overlap) and $P(y\mid x)$ unchanged. *Use:* estimate deployment performance. *Example:* groups with training mix $(0.7,0.3)$ and deployment mix $(0.3,0.7)$ get weights $(0.429,2.333)$ (Section 10).

**Short example.** A classifier at $78.8\%$ on its own distribution falls to $64.8\%$ after an input shift in Section 5.3.

**Visual representation.**

```mermaid
flowchart TD
    A["Train distribution P(x,y)"] --> B{"What changed in deployment?"}
    B --> C["P(x) only<br/>covariate shift"]
    B --> D["P(y) only<br/>label shift"]
    B --> E["P(y given x)<br/>concept drift"]
    B --> F["Sampling or dependence<br/>selection bias, leakage"]
    C --> G["Importance weights,<br/>monitor inputs"]
    D --> H["Re-estimate priors,<br/>recalibrate"]
    E --> I["Retrain, time-based splits"]
    F --> J["Redesign sampling,<br/>group-aware splits"]
```

*Figure 6. A taxonomy of shift, each with its standard response.*

**Practical relevance.** Production monitoring, retraining policies, fairness audits, medical model deployment.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 A model of the whole evaluation chain

A reported number goes through five random or fallible steps: (1) the **data** are a sample from some population; (2) the **split** assigns examples to train and test; (3) the **model** is a random function of the training data and seed; (4) the **metric** is a statistic of the test sample; (5) the **decision** compares that statistic with a threshold or a competitor. Statistical reasoning attaches uncertainty to steps 3 and 4 (sampling error) and checks the assumptions in steps 1 and 2 (representativeness, independence).

### 3.2 What a confidence interval and a p-value do and do not say

A $95\%$ confidence interval is produced by a procedure that covers the true value in $95\%$ of repeated samples; a Bayesian $95\%$ credible interval is a probability statement about the parameter given the data **and the prior**. A $p$-value is $P(\text{data this extreme}\mid H_0)$, not $P(H_0\mid\text{data})$. Both quantify *sampling* error under the assumed model only; they cannot repair bias, leakage, shift or misspecification, and they do not by themselves establish causation (that needs randomization or explicit causal assumptions).

### 3.3 Variance reduction versus bias

More data shrinks standard errors like $1/\sqrt n$ (a hundred times more data for ten times more precision), but it does nothing for bias: a biased sampling mechanism gives a precise estimate of the wrong quantity. This is why the order of questions is: *is the sample representative?* then *how large must it be?*.

### 3.4 Sequential evidence and optional stopping

Bayesian updating is order-independent for independent evidence. Frequentist tests are not stopping-rule invariant: looking at the data repeatedly and stopping at the first significant result gives each look a chance to produce a false positive, so the overall false-positive rate exceeds $\alpha$ (Section 5.3). Either fix $n$ in advance or use a sequential method designed for repeated looks *(Supplementary)*.

### 3.5 Assumptions and boundary conditions

| Result | Assumption | If it fails |
|---|---|---|
| $\mathrm{SE}=\sqrt{\hat p(1-\hat p)/n}$ | independent, identically distributed examples | intervals too narrow (duplicates, repeated users) |
| Normal interval for a proportion | $n\hat p$ and $n(1-\hat p)$ at least about $10$ | use exact or Wilson interval, or bootstrap |
| Two-proportion $z$ test | independent groups, large $n$ | use Fisher exact test or a paired test |
| Naive Bayes | conditional independence | over-confident probabilities |
| Beta-Binomial | exchangeable Bernoulli trials | wrong shrinkage |
| Importance weighting | overlap, $P(y\mid x)$ unchanged | infinite or very high variance, or bias |

---

## 4. Mathematical Foundations and Derivations

### 4.1 The Beta-Binomial posterior (derived result)

**Statement.** If $p\sim\mathrm{Beta}(a,b)$ and $K\mid p\sim\mathrm{Bin}(n,p)$, then $p\mid K=k\sim\mathrm{Beta}(a+k,b+n-k)$.

**Symbols.** As in Section 2.2.

**Derivation.** The prior density is $\propto p^{a-1}(1-p)^{b-1}$ and the likelihood is $\propto p^k(1-p)^{n-k}$ (constants not involving $p$ are dropped). By Bayes' rule the posterior is proportional to the product,
$$p^{a-1}(1-p)^{b-1}\cdot p^{k}(1-p)^{n-k}=p^{a+k-1}(1-p)^{b+n-k-1},$$
which is the kernel of $\mathrm{Beta}(a+k,\,b+n-k)$; the normalizing constant is fixed by the requirement that a density integrates to $1$. The mean of $\mathrm{Beta}(\alpha,\beta)$ is $\alpha/(\alpha+\beta)$, so $E[p\mid k]=\frac{a+k}{a+b+n}$. Writing $\frac{a+k}{a+b+n}=\frac{n}{a+b+n}\cdot\frac kn+\frac{a+b}{a+b+n}\cdot\frac a{a+b}$ shows the weighted average.

**Interpretation.** The prior counts as $a+b$ imaginary trials. As $n\to\infty$, $w\to1$ and the posterior mean tends to the MLE; with $a=b=1$ the mean is $(k+1)/(n+2)$, the estimator of Topic 7.

### 4.2 Posterior odds and the Naive Bayes factorization

**Derivation.** Write Bayes' rule for two hypotheses and divide: $\frac{P(H_1\mid E)}{P(H_0\mid E)}=\frac{P(E\mid H_1)P(H_1)}{P(E\mid H_0)P(H_0)}$; $P(E)$ cancels. If $E=(E_1,E_2)$ with $E_1\perp E_2$ given each hypothesis, then $P(E\mid H)=P(E_1\mid H)P(E_2\mid H)$, so the likelihood ratio factorizes into $\mathrm{LR}_1\cdot\mathrm{LR}_2$, and multiplication is commutative, which proves that the order of evidence is irrelevant. For $d$ features and classes $c$, the same factorization gives $P(c\mid\mathbf{x})\propto P(c)\prod_jP(x_j\mid c)$.

**Interpretation.** When features are *not* conditionally independent the product counts the same evidence repeatedly. If $m$ identical copies of a feature are given, its likelihood ratio enters $m$ times, so the log-odds are $m$ times too large; this is the over-confidence seen in Section 5.1.

### 4.3 Cross-entropy minimization is maximum likelihood

**Derivation.** For independent Bernoulli labels with a constant probability $p$, the log-likelihood is $\ell(p)=\sum_i\big[y_i\ln p+(1-y_i)\ln(1-p)\big]=n\big[\bar y\ln p+(1-\bar y)\ln(1-p)\big]$ with $\bar y$ the fraction of ones, so $\mathrm{NLL}=-\ell/n$. Differentiating, $\frac{d}{dp}\big[\bar y\ln p+(1-\bar y)\ln(1-p)\big]=\frac{\bar y}{p}-\frac{1-\bar y}{1-p}=0$ gives $\hat p=\bar y$, and the second derivative is negative, so it is a maximum. A model with $\hat p_i=\sigma(\mathbf{w}^\top\mathbf{x}_i)$ minimizes the same expression with $p$ replaced by the model's per-example probability, so minimizing cross-entropy is MLE. For a Gaussian likelihood with fixed variance, $-\ln L=\text{const}+\frac1{2\sigma^2}\sum(y_i-\mu_i)^2$, so squared-error minimization is Gaussian MLE.

**Interpretation.** Loss functions are not arbitrary: they encode a noise model, which is why the asymptotic normality of the MLE (Topics 8 and 9) gives standard errors shrinking like $1/\sqrt n$.

### 4.4 Standard error of accuracy and the sample size for a given half-width

**Derivation.** The number correct $S\sim\mathrm{Bin}(n,p)$ has $\mathrm{Var}(S)=np(1-p)$, so $\hat p=S/n$ has variance $p(1-p)/n$ and $\mathrm{SE}=\sqrt{p(1-p)/n}$ (Topic 6). By the CLT $\hat p$ is approximately normal, so $\hat p\pm z_{\alpha/2}\mathrm{SE}$ covers $p$ with probability about $1-\alpha$. For a desired half-width $h$, $z\sqrt{p(1-p)/n}\le h$ gives
$$n\ge\frac{z^2p(1-p)}{h^2},$$
and since $p(1-p)\le\frac14$ the conservative choice is $n\ge z^2/(4h^2)$.

**Interpretation.** Halving the width needs four times the data. Rare-class metrics (recall on $5\%$ positives) have an effective $n$ equal to the number of positives, so they are far noisier than overall accuracy.

### 4.5 The two-proportion test and the sample-size formula

**Derivation.** Under $H_0:p_A=p_B=p$ the difference $\hat p_B-\hat p_A$ has mean $0$ and variance $p(1-p)\big(\frac1{n_A}+\frac1{n_B}\big)$, estimated with the pooled $\hat p$; the CLT gives $Z\approx N(0,1)$. Under the alternative with true difference $\Delta$, the difference has mean $\Delta$ and variance $V=\frac{p_Aq_A}{n}+\frac{p_Bq_B}{n}$ (equal group sizes $n$). We reject when $\hat\Delta>z_{\alpha/2}\sqrt{V_0}$; approximating $V_0\approx V$, the power is $P\big(\hat\Delta>z_{\alpha/2}\sqrt V\big)=P\big(Z>z_{\alpha/2}-\Delta/\sqrt V\big)$. Setting this equal to $1-\beta$ requires $z_{\alpha/2}-\Delta/\sqrt V=-z_\beta$, that is $\Delta/\sqrt V=z_{\alpha/2}+z_\beta$. Substituting $V=[p_Aq_A+p_Bq_B]/n$ and solving for $n$,
$$n=\frac{(z_{\alpha/2}+z_\beta)^2[p_Aq_A+p_Bq_B]}{\Delta^2}.$$

**Interpretation.** $n$ grows as $1/\Delta^2$: detecting an effect half as large needs four times the users.

### 4.6 Multiple comparisons

**Derivation.** If $m$ independent tests are each run at level $\alpha$ and all null hypotheses are true, $P(\text{no false positive})=(1-\alpha)^m$, so $P(\ge1\text{ false positive})=1-(1-\alpha)^m$, and the expected number of false positives is $m\alpha$. For dependent tests, Boole's inequality gives $P(\bigcup_iA_i)\le\sum_iP(A_i)=m\alpha'$, so choosing $\alpha'=\alpha/m$ guarantees family-wise error at most $\alpha$ whatever the dependence (**Bonferroni**).

**Interpretation.** Repeated looks at the same data (peeking) act like multiple comparisons with strongly dependent tests; the false-positive rate rises, but less than $1-(1-\alpha)^m$.

### 4.7 Importance weighting (change of measure) and its variance

**Derivation.** For any function $\ell$, $E_q[\ell(x)]=\int\ell(x)q(x)\,dx=\int\ell(x)\frac{q(x)}{p(x)}p(x)\,dx=E_p[w(x)\ell(x)]$, valid when $p(x)>0$ wherever $q(x)>0$. With a sample $x_1..x_n\sim p$, the self-normalized estimator is $\sum_iw_i\ell_i/\sum_iw_i$. Its variance grows with the spread of the weights; a diagnostic is the **effective sample size** $n_{\text{eff}}=\frac{(\sum w_i)^2}{\sum w_i^2}\le n$, with equality when all weights are equal.

**Interpretation.** Reweighting corrects the bias from covariate shift but pays with variance; when $q$ puts mass where $p$ has almost none, a few examples carry the whole estimate (Section 5.3: effective $n=457$ of $4000$).

### 4.8 McNemar's test for paired classifiers

**Derivation.** Cross-tabulate two models on the same examples. Cases where both are correct or both wrong carry no information about which model is better. Let $b$ be the count where only A is correct and $c$ where only B is correct. Under $H_0$ (equal accuracy) each disagreement is equally likely to favour A or B, so $b\sim\mathrm{Bin}(b+c,\tfrac12)$, giving an exact test; the normal approximation is $\chi^2=\frac{(b-c)^2}{b+c}$ with one degree of freedom.

**Interpretation.** The unpaired test uses the total variance of two separate accuracies; the paired test uses only the disagreements, which is far more powerful when errors are correlated (Section 5.2).

---


## 5. Executable Models (Python)

All programs use numpy, scipy and scikit-learn with fixed seeds; the outputs below are the real captured outputs.

### 5.1 Bayesian updating, log-loss as MLE, Naive Bayes odds and calibration

**Pseudocode.**

```text
posterior = Beta(a + k, b + n - k); report mean, sd, 95% interval
compare priors (1,1), (20,20), (2,8) on the same data
posterior sd for n = 20, 200, 2000 at the same proportion
NLL(p) on a grid; the argmin should equal the sample mean
odds = prior odds * LR(word 1) * LR(word 2)
one noisy signal repeated 6 times as features
fit logistic regression and Gaussian Naive Bayes on the first half
on the second half: log-loss, Brier score, and the observed rate
among cases predicted above 0.9
```

```python
import numpy as np
from scipy import stats
from sklearn.linear_model import LogisticRegression
from sklearn.naive_bayes import GaussianNB
from sklearn.metrics import log_loss, brier_score_loss

# 1. Beta-Binomial updating: 7 successes in 20 trials
post = stats.beta(1 + 7, 1 + 13)
print(round(post.mean(), 3), round(post.std(), 3),
      np.round(post.interval(0.95), 3))
for a, b in [(1, 1), (20, 20), (2, 8)]:
    print("prior", (a, b), "posterior mean",
          round((a + 7) / (a + b + 20), 3))
for n in (20, 200, 2000):                 # same proportion 0.35
    k = round(0.35 * n)
    print("n", n, "posterior sd",
          round(stats.beta(1 + k, 1 + n - k).std(), 4))

# 2. The Bernoulli log-loss is minimised at the sample mean
rng = np.random.default_rng(0)
y = (rng.random(1000) < 0.3).astype(int)
grid = np.linspace(0.01, 0.99, 981)
nll = -(y.mean() * np.log(grid)
        + (1 - y.mean()) * np.log(1 - grid))
print("sample mean", y.mean(), "argmin NLL", grid[nll.argmin()])

# 3. Naive Bayes posterior odds for two words
odds = (0.4 / 0.6) * (0.6 / 0.1) * (0.5 / 0.2)
print(round(odds, 1), round(odds / (1 + odds), 3))

# 4. Calibration: one signal repeated 6 times breaks Naive Bayes
n = 6000
yy = rng.integers(0, 2, n)
sig = (yy - 0.5) + rng.normal(0, 1.0, n)
X = np.column_stack([sig + 0.05 * rng.normal(size=n)
                     for _ in range(6)])
tr, te = slice(0, 3000), slice(3000, n)
models = {"logistic": LogisticRegression(),
          "naive Bayes": GaussianNB()}
for name, m in models.items():
    m.fit(X[tr], yy[tr])
    p = m.predict_proba(X[te])[:, 1]
    hi = p > 0.9
    print(name, "logloss", round(log_loss(yy[te], p), 3),
          "brier", round(brier_score_loss(yy[te], p), 3))
    print("   cases with p>0.9:", int(hi.sum()),
          "observed rate", round(yy[te][hi].mean(), 3),
          "mean p", round(p[hi].mean(), 3))
```

*Output:*

```text
0.364 0.1 [0.181 0.57 ]
prior (1, 1) posterior mean 0.364
prior (20, 20) posterior mean 0.45
prior (2, 8) posterior mean 0.3
n 20 posterior sd 0.1003
n 200 posterior sd 0.0335
n 2000 posterior sd 0.0107
sample mean 0.277 argmin NLL 0.277
10.0 0.909
logistic logloss 0.576 brier 0.197
   cases with p>0.9: 61 observed rate 0.967 mean p 0.928
naive Bayes logloss 1.227 brier 0.26
   cases with p>0.9: 1094 observed rate 0.735 mean p 0.986
```

**Reading the output.** The $\mathrm{Beta}(8,14)$ posterior has mean $0.364$, sd $0.100$ and interval $(0.181,0.570)$. A strong $\mathrm{Beta}(20,20)$ prior pulls the mean to $0.45$ and a $\mathrm{Beta}(2,8)$ prior to $0.30$ while the MLE is $0.35$. With the same proportion the posterior sd falls from $0.1003$ to $0.0335$ and $0.0107$ for $n=20,200,2000$ (about $1/\sqrt n$): epistemic uncertainty shrinks. The log-loss on $1000$ labels is minimized exactly at the sample mean $0.277$. The odds $10.0$ give posterior $0.909$. On six copies of one signal, logistic regression has log-loss $0.576$ and Brier $0.197$ and is well calibrated at the top (mean prediction $0.928$ against observed $0.967$ among $61$ cases above $0.9$), whereas Naive Bayes has log-loss $1.227$, Brier $0.260$ and says $0.986$ for $1094$ cases of which only $0.735$ are positive.

**Complexity.** Beta updating is $O(1)$; Naive Bayes training $O(nd)$. **Edge cases:** $k=0$ or $k=n$ with a flat prior still gives a proper posterior (the MLE would be $0$ or $1$); the log-loss is infinite if a predicted probability is exactly $0$ or $1$ and wrong, so clip probabilities.

### 5.2 Uncertainty in evaluation: intervals, bootstrap, paired test, multiple comparisons

**Pseudocode.**

```text
SE = sqrt(p(1-p)/n); interval p +- 1.96 SE for n = 100, 1000
bootstrap: resample the 100 outcomes 5000 times, take percentiles
same test set: 2x2 table of agreement; unpaired z versus exact
  McNemar test on the disagreements (30 versus 15)
20 useless variants: simulate z statistics, count any |z| > 1.96
repeat with the Bonferroni critical value (alpha/20, two-sided)
```

```python
import numpy as np
from scipy import stats

# 5. Accuracy as a proportion: interval width versus n
for n in (100, 1000):
    p = 0.87
    se = (p * (1 - p) / n) ** 0.5
    print(n, round(se, 4), round(p - 1.96 * se, 3),
          round(p + 1.96 * se, 3))

# 6. Bootstrap interval for 87 correct out of 100
rng = np.random.default_rng(0)
c = np.array([1] * 87 + [0] * 13)
bs = [rng.choice(c, 100).mean() for _ in range(5000)]
print(np.round(np.percentile(bs, [2.5, 97.5]), 3))

# 7. Same test set: unpaired z versus paired exact (McNemar)
both, a_only, b_only, neither = 400, 30, 15, 55
n = both + a_only + b_only + neither
pa = (both + a_only) / n
pb = (both + b_only) / n
se = (pa * (1 - pa) / n + pb * (1 - pb) / n) ** 0.5
z = (pa - pb) / se
print("acc", pa, pb, "unpaired z", round(z, 2),
      "p", round(2 * stats.norm.sf(z), 3))
mc = stats.binomtest(a_only, a_only + b_only, 0.5)
print("McNemar exact p", round(mc.pvalue, 3))

# 8. Twenty useless variants: chance of at least one false win
sims = 20000
z = rng.normal(size=(sims, 20))
hit = (np.abs(z) > 1.96).any(axis=1).mean()
print("simulated", round(hit, 3),
      "theory", round(1 - 0.95 ** 20, 3))
bon = (np.abs(z) > stats.norm.isf(0.05 / 40)).any(axis=1).mean()
print("Bonferroni", round(bon, 3))
```

*Output:*

```text
100 0.0336 0.804 0.936
1000 0.0106 0.849 0.891
[0.8  0.93]
acc 0.86 0.83 unpaired z 1.31 p 0.19
McNemar exact p 0.036
simulated 0.638 theory 0.642
Bonferroni 0.05
```

**Reading the output.** For accuracy $0.87$ the intervals are $(0.804,0.936)$ at $n=100$ and $(0.849,0.891)$ at $n=1000$; the bootstrap interval for $87$ of $100$ is about $(0.80,0.93)$, in agreement. For two models on $500$ shared examples with accuracies $0.86$ and $0.83$, the unpaired $z=1.31$ gives $p=0.19$ (no evidence), while the exact McNemar test on the $45$ disagreements ($30$ versus $15$) gives $p=0.036$: pairing exposes a difference that the unpaired test hides. Among $20$ useless variants, a false win appears in $63.8\%$ of simulations (theory $0.642$); with the Bonferroni cutoff the rate is $0.05$.

**Complexity.** Bootstrap $O(Bn)$ for $B$ resamples; McNemar $O(n)$. **Edge cases:** with few disagreements ($b+c<25$) use the exact test; Bonferroni is conservative when the tests are positively correlated.

### 5.3 A/B test, peeking, and covariate shift with importance weights

**Pseudocode.**

```text
pooled z test, unpooled CI, power at observed effect, n at 80/90%
A/A test (no true difference): look at n = 1000, 2000, ..., 5000
  reject if any look has |z| > 1.96; compare with one final look
train a logistic regression on x ~ N(0,1), y ~ Bernoulli(sigmoid of
  2.5 sin(1.5 x)); test on the same distribution and on x ~ N(1.5,1)
weights w = q(x)/p(x) = exp(1.5 x - 1.125); weighted accuracy, n_eff
```

```python
import numpy as np
from scipy import stats
from sklearn.linear_model import LogisticRegression

# 9. A/B test: pooled z, interval, power, sample size
xa, xb, n = 200, 245, 5000
pa, pb, pp = xa / n, xb / n, (xa + xb) / (2 * n)
se0 = (pp * (1 - pp) * 2 / n) ** 0.5
z = (pb - pa) / se0
print(round(z, 2), round(2 * stats.norm.sf(z), 4))
se1 = (pa*(1-pa)/n + pb*(1-pb)/n) ** 0.5
print(round(pb - pa - 1.96 * se1, 4),
      round(pb - pa + 1.96 * se1, 4))
print("power", round(stats.norm.sf(1.96 - (pb - pa) / se1), 3))
for pw in (0.8, 0.9):
    zb = stats.norm.isf(1 - pw)
    nn = (1.96 + zb) ** 2 * (pa*(1-pa) + pb*(1-pb)) / (pb - pa) ** 2
    print("power", pw, "n per group", int(np.ceil(nn)))

# 10. Peeking: A/A test, look five times
rng = np.random.default_rng(1)
sims, looks, p0 = 4000, [1000, 2000, 3000, 4000, 5000], 0.05
xa = rng.random((sims, 5000)) < p0
xb = rng.random((sims, 5000)) < p0
rej_any = np.zeros(sims, bool)
for m in looks:
    a, b = xa[:, :m].mean(1), xb[:, :m].mean(1)
    pool = (a + b) / 2
    z = (b - a) / np.sqrt(pool * (1 - pool) * 2 / m)
    rej_any |= np.abs(z) > 1.96
    if m == 5000:
        rej_last = np.abs(z) > 1.96
print("one look", round(rej_last.mean(), 3),
      "five looks", round(rej_any.mean(), 3))

# 11. Covariate shift and importance weights
def sig(t):
    return 1 / (1 + np.exp(-t))
def draw(mu, m):
    x = rng.normal(mu, 1, m)
    p = sig(2.5 * np.sin(1.5 * x))
    return x, (rng.random(m) < p).astype(int)
xt, yt = draw(0.0, 4000)
clf = LogisticRegression().fit(xt[:, None], yt)
xs, ys = draw(1.5, 4000)
xv, yv = draw(0.0, 4000)
acc = lambda x, y: (clf.predict(x[:, None]) == y)
print("train-distribution test", round(acc(xv, yv).mean(), 3))
print("shifted deployment    ", round(acc(xs, ys).mean(), 3))
w = np.exp(1.5 * xv - 1.125)     # q/p for N(1.5,1) vs N(0,1)
est = (w * acc(xv, yv)).sum() / w.sum()
ess = w.sum() ** 2 / (w ** 2).sum()
print("importance-weighted estimate", round(est, 3),
      "effective n", int(ess), "of", len(w))
```

*Output:*

```text
2.18 0.0291
0.0009 0.0171
power 0.588
power 0.8 n per group 8237
power 0.9 n per group 11027
one look 0.045 five looks 0.135
train-distribution test 0.788
shifted deployment     0.648
importance-weighted estimate 0.683 effective n 457 of 4000
```

**Reading the output.** The A/B test gives $z=2.18$, $p=0.0291$ and interval $(0.0009,0.0171)$; the power at the observed effect is $0.588$ and the sample size per group is $8237$ for $80\%$ power and $11027$ for $90\%$. In an A/A test with no true difference, a single look rejects in $4.5\%$ of runs (close to $\alpha=0.05$) but five looks reject in $13.5\%$: peeking nearly triples the false-positive rate. The linear classifier scores $0.788$ on data from its own distribution and $0.648$ after the inputs shift to $N(1.5,1)$, where the relationship has curved away from what a linear model learned. The importance-weighted estimate from the original test set is $0.683$ (the true shifted value is $0.648$) with effective sample size $457$ of $4000$: the correction moves the estimate in the right direction but is noisy.

**Complexity.** $O(n)$ per test; the peeking simulation $O(\text{sims}\times n)$. **Edge cases:** the weights explode when $q$ has heavier tails than $p$; weights need an overlap of supports; the covariate-shift correction assumes $P(y\mid x)$ is unchanged, which holds here by construction.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: A/B test of a checkout page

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

**(d) Interpretation.** There is statistically significant evidence ($p=0.029$) that the redesign raised the purchase rate, with an estimated absolute lift of $0.9$ percentage points ($22.5\%$ relative), but the interval is wide and the experiment was underpowered, so the estimate of the lift is imprecise (a significant result from a low-powered test tends to overstate the true effect). Recommendation: the result favours adopting the redesign, but because it is only borderline significant, the team should check guardrail metrics (returns, revenue per user), confirm that the effect is practically valuable ($0.9$ points of conversion at their traffic), and, if the decision is costly, extend the test to about $8200$ to $11000$ users per group. The analysis was valid only because the sample size and the stopping rule were fixed in advance: stopping at the first $p<0.05$ would inflate the false-positive rate. The code is in Section 5.3.

### Worked Example 2: Posterior of a success probability and shrinkage

**Problem.** A feature is shown to $20$ users and $7$ use it. Prior belief (from similar features): $\mathrm{Beta}(2,8)$. Find the posterior, its mean, the MAP estimate, the weight on the data and the posterior sd, and compare with the MLE.

**Approach.** Conjugate update of Section 4.1.

**Solution.** Posterior $\mathrm{Beta}(2+7,\ 8+13)=\mathrm{Beta}(9,21)$. Mean $=9/30=0.30$. Data weight $w=\frac{20}{2+8+20}=0.667$, so mean $=0.667(0.35)+0.333(0.20)=0.2333+0.0667=0.30$ (the prior mean is $2/10=0.20$). MAP $=\frac{a'-1}{a'+b'-2}=\frac{8}{28}=0.2857$. Variance $=\frac{a'b'}{(a'+b')^2(a'+b'+1)}=\frac{189}{900\times31}=0.006774$, sd $=0.0823$. The MLE is $0.35$.

**Interpretation.** The prior holds $10$ pseudo-observations against $20$ real ones, so the estimate is pulled one third of the way toward $0.20$; with $200$ users the prior would carry weight $1/21$ only.

### Worked Example 3: Same test set, paired versus unpaired comparison

**Problem.** Models A and B are tested on the same $500$ examples: both correct $400$, only A correct $30$, only B correct $15$, both wrong $55$. Is A better?

**Given.** $n=500$; accuracy A $=430/500=0.86$, B $=415/500=0.83$.

**Unpaired view.** $\mathrm{SE}=\sqrt{\frac{0.86\times0.14}{500}+\frac{0.83\times0.17}{500}}=\sqrt{0.0002408+0.0002822}=0.02287$; $z=\frac{0.03}{0.02287}=1.31$, $p=0.19$: not significant.

**Paired view (McNemar).** Only the $b+c=45$ disagreements matter. Under $H_0$, $b=30\sim\mathrm{Bin}(45,\tfrac12)$: exact two-sided $p=0.036$. The chi-square form is $\frac{(30-15)^2}{45}=5.0$, with $p=0.025$ on one degree of freedom.

**Interpretation.** The same data give opposite conclusions at $\alpha=0.05$: the examples both models get right or wrong say nothing about the difference, yet the unpaired test treats them as noise. When models are tested on the same data, use the paired test.

---

## 7. Comparative Analysis

### 7.1 Frequentist and Bayesian inference

| | Frequentist (Topics 10, 11) | Bayesian (Section 2.2) |
|---|---|---|
| Parameter | fixed, unknown | random with a prior distribution |
| Interval | confidence interval: a property of the procedure over repeated samples | credible interval: probability of the parameter given data and prior |
| Prior needed | no | yes, and it matters for small $n$ |
| Output of a test | $p$-value $=P(\text{data}\mid H_0)$ | posterior $P(H\mid\text{data})$ |
| Strength | objective operating characteristics, simple formulas | uses prior knowledge, sequential updating, direct probability statements |
| Weakness | commonly misread as $P(H_0\mid\text{data})$ | prior choice must be defended |
| Agreement | with flat priors and large $n$ the two usually agree numerically | |

### 7.2 Generative and discriminative classifiers

| | Naive Bayes | Logistic regression |
|---|---|---|
| Models | $P(\mathbf{x}\mid c)P(c)$ | $P(c\mid\mathbf{x})$ |
| Assumption | conditional independence of features | linear log-odds |
| Data needed | little | more |
| Calibration with correlated features | over-confident (Section 5.1) | usually better |
| Typical use | text baseline, fast | general purpose |

### 7.3 Choosing a test for comparing two models

| Situation | Test | Why |
|---|---|---|
| Same test examples, accuracy | McNemar or paired bootstrap | errors are correlated |
| Different test sets | two-proportion $z$ test | independent samples |
| Metric without a formula (F1, AUC) | bootstrap interval | resampling |
| Many variants | Bonferroni or false-discovery control | multiple comparisons |
| Small counts | exact tests | normal approximation fails |

### 7.4 Kinds of distribution shift

| Shift | What changes | Detect by | Typical fix |
|---|---|---|---|
| Covariate | $P(x)$ | compare input distributions | importance weights, retrain |
| Label | $P(y)$ | monitor predicted class rates | re-estimate priors, recalibrate |
| Concept | $P(y\mid x)$ | delayed labels, performance monitoring | retrain on recent data |
| Selection bias | the sampling mechanism | compare sample with the target population | redesign sampling |

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: rolling out a fraud-detection model

A bank replaces a rule system by a model. Offline, the model is evaluated on a time-based split (not random, because fraud patterns drift), with recall at a fixed false-positive rate and bootstrap intervals; the uncertainty is dominated by the few fraud cases, so the number of positives sets the precision of the estimate (Section 4.4). Online, an A/B test randomizes by customer, fixes the sample size by power analysis, and monitors guardrails (false declines, complaint rate). Probabilities are calibrated before thresholds are set from the cost ratio of missed fraud to false declines. After launch, input distributions and the fraud rate are monitored for shift.

### 8.2 Case study: calibration of a clinical risk score

A hospital uses a model's predicted risk to decide who is referred for follow-up. Because the probability itself drives the decision, calibration is checked on held-out data by comparing the average predicted risk with the observed rate in bins of predicted risk, and the log-loss and Brier score are tracked. A model with high accuracy but overconfident probabilities (the Naive Bayes behaviour of Section 5.1) would refer too many patients; recalibration on recent data, and a check by hospital or subgroup, restores reliable probabilities. A Bayesian view helps explain the results to clinicians: the same test result means different things at different base rates.

### 8.3 Case study: demand forecasting after a pricing policy change

A retailer's demand model was trained before a price change. After the change, the relationship between price and sales differs, so $P(y\mid x)$ has shifted (concept drift) and the old error estimates no longer hold. Fixes: monitor forecast error with an interval, retrain on recent data with time-based validation, and report predictions with uncertainty ranges so that planners see that the post-change forecasts are less reliable until enough new data accumulate.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Treating a single test-set number as exact. An accuracy of $87\%$ on $100$ examples has a $95\%$ interval of about $(80\%,\ 94\%)$; model A at $87\%$ and model B at $82\%$ on such a test set give $z=0.98$, $p=0.33$: no evidence that A is better. Report intervals, use paired comparisons on the same test set, and keep the test set untouched until the final evaluation.

> **Watch Out:** Misreading probabilities. A $p$-value is $P(\text{data this extreme}\mid H_0)$, not $P(H_0\mid\text{data})$; a confidence interval is a statement about a procedure, while a Bayesian credible interval is a statement about the parameter given the data and the prior. Likewise $P(\text{positive test}\mid\text{disease})\ne P(\text{disease}\mid\text{positive test})$: ignoring the prior (base rate) is the base-rate fallacy, and Bayes' rule corrects it.

> **Watch Out:** Assuming the future looks like the sample. All the standard errors above describe **sampling** variation under iid sampling from the target population; they say nothing about bias from a non-representative sample, covariate or label shift, leakage, or drift. A model with $90\%$ accuracy on a training mix can have $69\%$ accuracy after the population mix changes. Also, running many tests inflates false positives: $20$ independent tests at $\alpha=0.05$ give a $64\%$ chance of at least one spurious significant result.

> **Watch Out:** Trusting the probabilities of Naive Bayes. The product of per-feature likelihoods counts correlated features as independent evidence, so the posterior is pushed toward $0$ or $1$. In Section 5.1 it assigns about $0.99$ to cases that are positive only $73.5\%$ of the time. The class ranking may still be good; check calibration (log-loss, Brier score, reliability by bin) before using the probability in a decision.

> **Watch Out:** Peeking at an A/B test and stopping when $p<0.05$. Each look is another chance for a false positive: five looks at an A/A test rejected $13.5\%$ of the time, not $5\%$ (Section 5.3). Fix the sample size and stopping rule in advance, or use a sequential design built for repeated looks.

> **Watch Out:** Using an unpaired test when both models are scored on the same examples. The unpaired standard error ignores the correlation of the two models' errors and can hide a real difference ($p=0.19$ versus McNemar $p=0.036$ in Section 5.2). Conversely, treating dependent samples (repeated users, patients with several records) as independent makes intervals too narrow.

> **Watch Out:** Believing importance weighting repairs any shift. It needs overlapping supports and an unchanged $P(y\mid x)$; it cannot fix concept drift, and large weights make the estimate very noisy (effective sample size $457$ of $4000$ in Section 5.3). Report the effective sample size, and prefer collecting data from the deployment distribution when that is possible.

---

## 10. Exam-Oriented Questions and Solved Problems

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

### Q4 (Beta-Binomial with a stronger prior)

A prior $\mathrm{Beta}(4,6)$ is placed on the click probability of a banner, and $9$ clicks are observed in $15$ impressions. Find the posterior, the posterior mean, the MAP estimate and the weight placed on the data.

**Solution.** Posterior $\mathrm{Beta}(4+9,\ 6+6)=\mathrm{Beta}(13,12)$. Mean $=13/25=0.52$. MAP $=\frac{13-1}{13+12-2}=\frac{12}{23}=0.522$. Data weight $w=\frac{15}{4+6+15}=0.6$: check $0.6(0.6)+0.4(0.4)=0.36+0.16=0.52$ (MLE $9/15=0.6$, prior mean $0.4$). The data and the prior pull in different directions and the prior holds $10$ of the $25$ effective observations.

### Q5 (sample size for an interval)

How many test examples are needed so that a $95\%$ interval for accuracy has half-width at most $3$ percentage points when nothing is known about the accuracy in advance?

**Solution.** Use the worst case $p(1-p)\le\frac14$: $n\ge\frac{z^2}{4h^2}=\frac{1.96^2}{4(0.03)^2}=\frac{3.8416}{0.0036}=1067.1$, so $n=1068$. If a pilot suggested $p\approx0.9$ then $p(1-p)=0.09$ and only $n\ge\frac{3.8416\times0.09}{0.0009}=385$ would be needed (Section 4.4).

---

## 11. Independent Practice Questions

1. A diagnostic test has sensitivity $95\%$ and specificity $90\%$, and the disease prevalence is $2\%$. (a) Compute the probability of disease given a positive test and explain why it is far lower than the sensitivity. (b) Give the odds-form update, and find the posterior if a second, independent, identical test is also positive. (c) Explain what changes if the same test is used in a high-risk clinic with prevalence $30\%$.

2. A classifier is evaluated on $400$ test images and is correct on $352$. (a) Give a $95\%$ confidence interval for its accuracy and state the assumptions. (b) How many test images are needed for the interval half-width to be at most $1.5$ percentage points (use $\hat p=0.88$)? (c) A second model scores $360/400$ on the same images. Explain precisely why an unpaired two-proportion test is not the best choice and what you would do instead, and why testing $50$ model variants against the baseline at $\alpha=0.05$ without correction is dangerous.

3. A recommender is trained on logs collected from users in one country and deployed in another. (a) Name the kinds of distribution shift that may occur and give a concrete example of each. (b) Show, using the law of total probability, how overall accuracy depends on the deployment mix of sub-populations, and construct numerical accuracies for two sub-populations that give a training-mix accuracy of $0.85$ but a deployment accuracy of $0.70$. (c) Describe two monitoring or sampling practices that would detect or reduce the problem, and state what a confidence interval computed on the training-country test set does and does not guarantee.

4. A prior $\mathrm{Beta}(3,7)$ is placed on a conversion rate and $12$ conversions are observed in $30$ visitors. (a) Find the posterior, its mean, the MAP estimate and the weight on the data. (b) Compute the posterior standard deviation and explain, without recomputing, how it changes if the same proportion is seen in $300$ visitors. (c) Explain why a flat prior would give the MLE as the MAP estimate but not as the posterior mean.

5. (a) A model outputs probabilities $0.9,0.2,0.7,0.6$ for four cases whose true labels are $1,0,0,1$. Compute the log-loss and the Brier score and say which case contributes most to each. (b) A baseline conversion rate is $8\%$ and the smallest lift worth detecting is to $9.5\%$; find the number of users per group for $80\%$ power at $\alpha=0.05$ (two-sided). (c) The team plans to check the test daily for 10 days and stop at the first $p<0.05$; explain the statistical problem and give two ways to avoid it.

---

## 12. Quick Revision Sheet

*(All items are application connections of Topics 1 to 11.)*

### Probability and uncertainty

| Idea | Key point |
|---|---|
| Aleatoric vs epistemic | irreducible randomness vs lack of knowledge (shrinks with data) |
| Log-loss or cross-entropy | negative log-likelihood; minimizing it is MLE |
| Squared error | Gaussian MLE |
| Calibration | predicted $p$ should match observed frequency; check log-loss, Brier score, reliability bins |

### Bayesian updating

| Item | Formula |
|---|---|
| Bayes | posterior $\propto$ likelihood $\times$ prior |
| Odds form | posterior odds $=$ prior odds $\times$ LR (LRs multiply; order irrelevant) |
| Naive Bayes | $P(c\mid\mathbf{x})\propto P(c)\prod_jP(x_j\mid c)$ (conditional independence; over-confident if violated) |
| Beta-Binomial | prior $\mathrm{Beta}(a,b)$, data $k/n$ $\Rightarrow$ $\mathrm{Beta}(a+k,\ b+n-k)$; mean $\frac{a+k}{a+b+n}$ |
| MAP vs MLE | prior acts as regularizer; flat prior $\Rightarrow$ MAP $=$ MLE |

### Evaluation uncertainty

| Quantity | Formula |
|---|---|
| Accuracy SE | $\sqrt{\hat p(1-\hat p)/n}$; interval $\hat p\pm1.96\,\mathrm{SE}$ |
| Sample size for half-width $h$ | $n\ge z^2p(1-p)/h^2$, worst case $z^2/(4h^2)$ |
| Two models, independent | $\sqrt{\mathrm{SE}_1^2+\mathrm{SE}_2^2}$ |
| Same test set | paired test (McNemar $\chi^2=\frac{(b-c)^2}{b+c}$, paired bootstrap) |
| Multiple comparisons | $P(\ge1\text{ false positive})=1-(1-\alpha)^m$; Bonferroni $\alpha/m$ |

### A/B testing

| Step | Formula |
|---|---|
| Test | $Z=\dfrac{\hat p_B-\hat p_A}{\sqrt{\hat p(1-\hat p)(1/n_A+1/n_B)}}$, pooled $\hat p$ |
| Interval | $\hat\Delta\pm1.96\sqrt{\hat p_A\hat q_A/n_A+\hat p_B\hat q_B/n_B}$ |
| Sample size | $n\approx\dfrac{(z_{\alpha/2}+z_\beta)^2[p_Aq_A+p_Bq_B]}{\Delta^2}$ per group |
| Rules | fix $n$ and stopping rule in advance; randomize; check practical size; peeking inflates Type I error |

### Shift and limits

- Overall accuracy $=\sum_gq_ga_g$ (deployment mix $q$); the training-mix number is not deployment accuracy.
- Shifts: covariate $P(x)$, label $P(y)$, concept $P(y\mid x)$; plus selection bias, dependence, leakage.
- Importance weights $w=q/p$ estimate performance under the new distribution; $n_{\text{eff}}=(\sum w)^2/\sum w^2$ measures their cost.
- Intervals and $p$-values measure **sampling** error only; they cannot repair bias, shift, leakage or a misspecified model, and do not by themselves establish causation.

### Decision rules

1. Report uncertainty (interval or SE), not just a point metric.
2. Compare models with paired methods on the same data; correct for many comparisons.
3. Plan sample size by power analysis; do not peek.
4. State the population your sample represents; monitor for shift after deployment.
5. $p$-value $\ne P(H_0)$; confidence interval $\ne$ credible interval; $P(A\mid B)\ne P(B\mid A)$.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** Topic 1 (Bayes, independence, total probability) underlies Sections 2.2, 2.3 and 2.6; Topics 3 to 6 (moments, sums, CLT) give the standard errors; Topics 7 to 9 (estimation, MLE) explain loss functions and the Beta-Binomial estimator; Topics 10 and 11 (intervals, tests) give the A/B analysis. In the Advanced Machine Learning course, calibration, probabilistic classifiers, evaluation under shift and train-test hygiene are used throughout (for example the leakage and validation discussion in Module 8).

**Established references.**

- Wasserman, *All of Statistics* (estimation, testing, Bayesian inference, bootstrap).
- Gelman et al., *Bayesian Data Analysis* (conjugate models, priors, posterior summaries).
- Kohavi, Tang and Xu, *Trustworthy Online Controlled Experiments* (A/B testing, power, peeking).
- Quinonero-Candela et al., *Dataset Shift in Machine Learning* (covariate, label and concept shift).
- Dietterich (1998), approximate statistical tests for comparing supervised learning algorithms; Guo et al. (2017), calibration of modern neural networks.

**Optional advanced material *(Supplementary)*.** Sequential and always-valid tests, false discovery rate control, causal inference from observational data, conformal prediction.
