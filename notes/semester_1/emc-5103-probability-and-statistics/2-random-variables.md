# Random Variables

*EMC 5103 – Probability and Statistics*

> **Intuition:** A random variable is a rule that turns the outcome of a random experiment into a number, so that we can add, average and plot uncertain quantities instead of describing them in words. Once outcomes are numbers, a single function (the probability mass function, density or cumulative distribution function) tells us how the probability is spread over the number line, and every question about the variable is answered from that spread.

## 1. Introduction and Overview

**What the topic is about.** A random experiment (tossing coins, receiving a request at a server, measuring a voltage) has outcomes that may be words, pairs, or whole sequences. Probability theory is easiest to use when the outcome is a *number*. A **random variable** is the bridge: it attaches a real number to each outcome, and the **distribution** of that number (its PMF, PDF or CDF) is everything we need to know about it.

**Why it is important.** Every later topic in this course is stated in terms of random variables: expectation and variance (Topic 3), functions of random variables (Topic 4), several variables together (Topic 5), limit theorems (Topic 6), estimators and tests (Topics 7 to 11). In machine learning, a model output, a loss value, a noisy label and a sampled mini-batch are all random variables.

**The problem it addresses.** Without random variables we would have to reason about events on an abstract sample space $S$ that changes from experiment to experiment. A random variable transfers probability from $S$ to the real line, where one common toolbox (sums, integrals, derivatives, tables) applies to every problem.

**Relevance within the subject.** Topic 1 gave the rules for events. This topic converts events into numerical questions such as $\{X\le x\}$ and builds the three descriptions of a distribution: PMF, PDF, CDF. Everything that follows uses them.

**Prerequisites.** Sample space, event, probability axioms, conditional probability and independence (Topic 1); sums, integrals and derivatives; the geometric series.

**Major components.**

1. The definition of a random variable as a function on $S$ (Section 2.1).
2. The split into discrete, continuous and mixed variables (Section 2.2).
3. The three descriptions of a distribution: PMF (2.3), PDF (2.4), CDF (2.5).
4. Quantiles, the median and sampling by inverse transform (2.6).
5. Standard families used as working examples *(supplementary)* (2.7).

```mermaid
flowchart TD
    E["Random experiment<br/>sample space S"] -->|"X: S to R"| RV["Random variable X"]
    RV --> T{"Type"}
    T -->|"countable support"| D["Discrete<br/>PMF p(x)"]
    T -->|"interval support"| C["Continuous<br/>PDF f(x)"]
    T -->|"both"| M["Mixed<br/>jumps + density"]
    D --> F["CDF F(x) = P(X <= x)"]
    C --> F
    M --> F
    F --> Q["Probabilities, quantiles,<br/>simulation"]
```

*Figure 1. Topic map. A random variable is built from an experiment, classified by type, described by the PMF or PDF, and always summarized by the CDF, from which probabilities, quantiles and simulation follow.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Random Variable

**Definition.** Given a random experiment with sample space $S$, a **random variable** (r.v.) is a function

$$X:S\longrightarrow\mathbb{R},\qquad \omega\mapsto X(\omega),$$

that assigns a real number to every outcome $\omega\in S$, such that $\{\omega:X(\omega)\le x\}$ is an event (has a probability) for every real $x$. By convention random variables are capital letters ($X,Y$) and their observed values lower-case ($x,y$).

**Intuition.** Think of $X$ as a *measuring instrument*. The experiment produces an outcome $\omega$ (a card, a sequence of tosses); the instrument reads off a number $X(\omega)$ (its value, the number of heads). Different instruments can be attached to the same experiment, each summarizing a different aspect of it.

**Purpose and Significance.** The map $X$ lets us talk about events on the real line. For any set $B\subseteq\mathbb{R}$,

$$P(X\in B)=P\big(\{\omega\in S: X(\omega)\in B\}\big),$$

so probability on $S$ is *transferred* ("pushed forward") to a distribution on $\mathbb{R}$, the **distribution of $X$**. After this transfer the underlying experiment is no longer needed.

**Detailed Explanation.** Despite the name, a random variable is neither random nor a variable: it is a fixed function. The randomness lies in which outcome $\omega$ occurs. The measurability condition (that $\{X\le x\}$ is an event) is exactly what makes $F(x)=P(X\le x)$ well defined; for every random variable used in this course it holds automatically. $X$ is usually **many-to-one**: several outcomes can give the same number, and the probability of a value is the total probability of all outcomes mapped to it.

**Types and Classifications.** By the kind of values taken: discrete, continuous, mixed (Section 2.2). By the number of outcomes mapped to a value: one-to-one (every outcome has its own number, e.g. $X$ = the card label) or many-to-one (e.g. number of heads). An **indicator** random variable $I_A(\omega)=1$ if $\omega\in A$ and $0$ otherwise turns an event into a $0/1$ variable.

**Mathematical Formulation.**

$$p_X(x)=P(X=x)=\sum_{\omega:\,X(\omega)=x}P(\{\omega\})\qquad(\text{finite or countable }S).$$

*Legend.* $S$: sample space; $\omega$: one outcome; $X(\omega)$: the number assigned to $\omega$; $P(\{\omega\})$: probability of that outcome. *Meaning:* the probability that $X$ equals $x$ is the sum over all outcomes that $X$ sends to $x$. *Why it is true:* the sets $\{X=x\}$ for different $x$ are disjoint, and probability of a disjoint union adds. *Assumption:* $S$ finite or countable (for uncountable $S$ the sum is replaced by an integral over the density). *Use:* whenever the outcomes and their probabilities are known.

**Short Example (two coin tosses).** $S=\{HH,HT,TH,TT\}$, each with probability $\frac14$, and $X=$ number of heads. Then $X(HH)=2$, $X(HT)=X(TH)=1$, $X(TT)=0$, and $\{X=1\}=\{HT,TH\}$ has probability $\frac12$.

**Visual Representation.**

```mermaid
flowchart LR
    subgraph SS["Sample space S"]
        W1["TT"]
        W2["HT"]
        W3["TH"]
        W4["HH"]
    end
    subgraph RL["Real line"]
        X0["0"]
        X1["1"]
        X2["2"]
    end
    W1 --> X0
    W2 --> X1
    W3 --> X1
    W4 --> X2
```

*Figure 2. $X$ = number of heads maps four outcomes to three real numbers. Two outcomes map to $1$, so $P(X=1)=P(HT)+P(TH)=\frac12$. Read each arrow as "outcome gives value"; the probability arriving at a value is the sum over the arrows entering it.*

**Practical Relevance.** Every data field is a random variable: a sensor reading, the class label of a random training example, the number of requests per second. Defining several variables on one experiment (count of heads, count of tails, indicator that the first toss is heads) is routine.

### 2.2 Discrete, Continuous and Mixed Random Variables

**Definition.** The **support** of $X$ is the set of values that $X$ can take (more precisely, where its probability or density is positive). $X$ is **discrete** if its support is finite or countably infinite, **continuous** if $P(X\in B)=\int_Bf(x)dx$ for a density $f$, and **mixed** if it has both a discrete part (point masses) and a continuous part.

**Intuition.** Counting gives discrete variables (how many?). Measuring on a scale gives continuous variables (how much?). A measurement that is clipped or can be exactly zero with positive probability gives a mix.

**Purpose and Significance.** The type decides which tool describes the distribution (a table of masses, a density curve, or only a CDF) and whether probabilities are computed by sums or integrals.

**Detailed Explanation.**

| | **Discrete** | **Continuous** |
|---|---|---|
| Possible values | finite or countably infinite set $\{x_1,x_2,\dots\}$ (the support) | an interval or union of intervals of $\mathbb{R}$ |
| Typical sources | counts (defects, arrivals, heads) | measurements (time, length, voltage) |
| Probability at a point | $P(X=x)$ may be positive | $P(X=x)=0$ for every $x$ |
| Described by | probability mass function (PMF) | probability density function (PDF) |
| Probability of a set | sum over points | integral over the set |
| CDF | staircase with jumps | continuous function |

**Types and Classifications.**

```mermaid
flowchart TD
    R["Random variable"] --> D["Discrete"]
    R --> C["Continuous"]
    R --> M["Mixed"]
    D --> D1["finite support<br/>Bernoulli, Binomial"]
    D --> D2["countably infinite<br/>Geometric, Poisson"]
    C --> C1["bounded support<br/>Uniform"]
    C --> C2["unbounded support<br/>Exponential, Normal"]
    M --> M1["clipped measurement<br/>min(Y, c)"]
    M --> M2["zero-inflated amounts<br/>insurance claims"]
```

*Figure 3. Classification of random variables with a typical member of each class. Every branch has a CDF, which is why the CDF is the universal description.*

**Mathematical Formulation.** Discrete: $P(X\in B)=\sum_{x_i\in B}p(x_i)$. Continuous: $P(X\in B)=\int_Bf(x)dx$. Mixed: $P(X\in B)=\sum_{x_i\in B}p(x_i)+\int_Bf_c(x)dx$ with total mass $\sum p+\int f_c=1$. *Legend.* $p(x_i)$: point masses; $f_c$: the continuous part (a density that integrates to less than $1$). *Reason:* the total probability is split between atoms and spread-out mass. *Use:* clipped or censored data (Solved Question 3).

**Short Example.** The number of defects in a batch is discrete. The time to failure is continuous. The payout of an insurance policy (zero with probability $0.9$, otherwise a continuous amount) is mixed.

**Visual Representation.** Figure 3 above.

**Practical Relevance.** Choosing the wrong type is the most common modelling error: modelling a count with a normal density hides the fact that $P(X=3)>0$, and modelling a clipped sensor as continuous ignores the pile-up at the clip value.

### 2.3 Probability Mass Function (PMF)

**Definition.** For a discrete r.v. $X$ the **PMF** is $p_X(x)=P(X=x)$.

**Intuition.** A PMF is a bar chart: the height of the bar at $x$ is the probability of seeing exactly $x$, and the heights add to $1$.

**Purpose and Significance.** It is the complete description of a discrete distribution: once $p_X$ is known, every probability about $X$ is a sum of bar heights.

**Detailed Explanation.** *Properties.*

1. $p_X(x)\ge0$ for all $x$, and $p_X(x)>0$ only on the support $\{x_1,x_2,\dots\}$.
2. $\sum_ip_X(x_i)=1$ (the events $\{X=x_i\}$ partition $S$).
3. For any set $B$: $P(X\in B)=\sum_{x_i\in B}p_X(x_i)$.

*Calculation recipe.* (i) Find the support; (ii) for each value $x$, add the probabilities of all outcomes that map to $x$; (iii) check that the probabilities sum to $1$.

**Types and Classifications.** Finite-support PMFs (die, Binomial, hypergeometric); countably infinite PMFs (Geometric, Poisson); PMFs given by a formula, by a table, or by counting outcomes.

**Mathematical Formulation.** $P(a\le X\le b)=\sum_{a\le x_i\le b}p_X(x_i)$. *Legend:* $a,b$: interval ends (both included for a discrete variable); $p_X(x_i)$: bar heights. *Meaning:* the probability of an interval is the total height of the bars in it. *Assumption:* discrete $X$. *Use:* whenever the question asks for the probability of a set of values.

**Short Example (sum of two fair dice).** There are $36$ equally likely outcomes, and the sum $x$ occurs in $6-\lvert x-7\rvert$ of them:

| $x$ | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| $36\,p_X(x)$ | 1 | 2 | 3 | 4 | 5 | 6 | 5 | 4 | 3 | 2 | 1 |

So $P(4\le X\le8)=\frac{3+4+5+6+5}{36}=\frac{23}{36}$, and the total is $\frac{36}{36}=1$.

**Visual Representation.**

```mermaid
xychart-beta
    title "PMF of the sum of two dice (bar height = 36 p(x))"
    x-axis [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
    y-axis "36 p(x)" 0 --> 7
    bar [1, 2, 3, 4, 5, 6, 5, 4, 3, 2, 1]
```

*Figure 4. The PMF of the dice sum is a symmetric triangle peaking at $7$. Each bar height divided by $36$ is $p_X(x)$; the heights add to $36$, which is the normalization check.*

**Practical Relevance.** Class-probability outputs of a classifier (for example a softmax vector) are PMFs over the labels; a loss such as cross-entropy is built from $-\log p_X$.

### 2.4 Probability Density Function (PDF)

**Definition.** A continuous r.v. $X$ has a **PDF** $f_X$ if for all $a\le b$

$$P(a\le X\le b)=\int_a^bf_X(x)\,dx .$$

**Intuition.** A density is the continuous analogue of the bar chart: instead of bar heights, a curve whose *area* over an interval is the probability of that interval. Where the curve is high, values are packed more densely.

**Purpose and Significance.** A continuous variable has uncountably many values, each of probability zero, so probabilities can only be assigned to intervals. The density provides them through areas.

**Detailed Explanation.** *Properties.*

1. **Non-negativity:** $f_X(x)\ge0$ for all $x$.
2. **Normalization:** $\int_{-\infty}^{\infty}f_X(x)\,dx=1$.
3. $P(X=x)=\int_x^xf_X=0$, so endpoints do not matter: $P(a\le X\le b)=P(a<X<b)$.
4. **A density is not a probability.** $f_X(x)$ may exceed $1$; it is probability *per unit length*, since $P(x\le X\le x+\delta)\approx f_X(x)\,\delta$ for small $\delta$. Only areas under the curve are probabilities.

**Types and Classifications.** Bounded-support densities (uniform, the polynomial and triangular densities used below); unbounded-support densities (exponential on $[0,\infty)$, normal on $\mathbb{R}$); densities defined piecewise by several formulas.

**Mathematical Formulation.** $P(x\le X\le x+\delta)\approx f_X(x)\,\delta$. *Legend:* $\delta$: a small width; $f_X(x)$: density at $x$. *Meaning:* density times width is the probability of a thin sliver. *Reason:* the integral over a short interval is approximately the integrand times the width (the numerical check in Section 5.2 shows the ratio converging to $f(1)=0.375$). *Assumption:* $f_X$ continuous near $x$. *Use:* to interpret a density value, never to find $P(X=x)$.

**Short Example.** Let $f(x)=kx^2$ on $[0,2]$ and $0$ elsewhere. Normalization: $\int_0^2kx^2\,dx=\frac{8k}{3}=1$, so $k=\frac38$. Then $P(0.5\le X\le1.5)=\frac38\int_{0.5}^{1.5}x^2dx=\frac{1.5^3-0.5^3}{8}=0.40625$. The density takes the value $f(2)=1.5>1$ at the right end, which is legitimate. A uniform density on a short interval, e.g. $f=10$ on $[0,0.1]$, is valid too: the *height* is only required to make the *area* equal to $1$.

**Visual Representation.**

```mermaid
flowchart LR
    A["f(x) >= 0<br/>everywhere"] --> N["area under curve = 1<br/>(fixes constants like k)"]
    N --> P["P(a <= X <= b)<br/>= area between a and b"]
    P --> Z["P(X = x) = 0<br/>single point has no area"]
    A --> H["f(x) may exceed 1<br/>(density, not probability)"]
```

*Figure 5. The logic of a density. Non-negativity and unit area are the only constraints; probabilities are areas; a single point has zero area, and a tall thin density can exceed $1$.*

**Practical Relevance.** Likelihood functions in estimation (Topics 7 to 9) are products of densities; a density value above $1$ is perfectly normal when units are small (for example measurements in metres).

### 2.5 Cumulative Distribution Function (CDF)

**Definition.** For any random variable (discrete, continuous or mixed)

$$F_X(x)=P(X\le x),\qquad x\in\mathbb{R}.$$

**Intuition.** $F(x)$ is a running total: the probability collected from $-\infty$ up to $x$. It starts at $0$, only ever increases, and ends at $1$.

**Purpose and Significance.** The CDF exists for every random variable, answers interval and tail questions by subtraction, and determines the distribution uniquely. It is the universal description when a variable has no PMF or PDF (mixed variables).

**Detailed Explanation.** *Properties.*

| Property | Statement | Reason |
|---|---|---|
| Limits | $\lim_{x\to-\infty}F(x)=0$, $\lim_{x\to\infty}F(x)=1$ | $\{X\le x\}$ shrinks to $\varnothing$ or grows to $S$ |
| Non-decreasing | $a<b\Rightarrow F(a)\le F(b)$ | $\{X\le a\}\subseteq\{X\le b\}$ and monotonicity of $P$ |
| Right-continuous | $F(x)=\lim_{h\downarrow0}F(x+h)$ | the event $\{X\le x\}$ includes the endpoint |
| Interval probability | $P(a<X\le b)=F(b)-F(a)$ | $\{X\le b\}=\{X\le a\}\cup\{a<X\le b\}$ disjoint |
| Point probability | $P(X=x)=F(x)-F(x^-)$ (size of the jump at $x$) | difference of the right and left limits |
| Complement | $P(X>x)=1-F(x)$ | complement rule |

Proofs of the limit, right-continuity and jump properties are in Section 4.1.

**Types and Classifications.**

- **Discrete:** $F(x)=\sum_{x_i\le x}p(x_i)$, a **staircase**: flat between support points, jumping by $p(x_i)$ at each $x_i$, right-continuous. For the dice sum, $F(6)=\frac{15}{36}=\frac5{12}$, $F(6.9)=\frac5{12}$ (no change between integers), $F(7)=\frac{21}{36}=\frac7{12}$; the jump at $7$ is $\frac16=p(7)$.
- **Continuous:** $F(x)=\int_{-\infty}^xf(t)\,dt$ is continuous (no jumps), and $f(x)=F'(x)$ at points where $F$ is differentiable. For the density $\frac38x^2$ above: $F(x)=0$ ($x<0$), $x^3/8$ ($0\le x\le2$), $1$ ($x>2$).
- **Mixed:** a continuous rise together with jumps.

**Mathematical Formulation.**

$$P(a<X\le b)=F(b)-F(a),\qquad P(X<x)=F(x^-),\qquad P(a\le X\le b)=F(b)-F(a^-).$$

*Legend:* $F(x^-)=\lim_{h\downarrow0}F(x-h)$ is the left limit. *Meaning:* the three formulas differ only in which endpoints are included. *Reason:* subtracting running totals leaves exactly the probability of the interval; including a left endpoint adds its jump. *Assumption:* none (valid for every random variable). *Use:* every interval probability. *Example:* dice sum, $P(3\le X\le8)=F(8)-F(2)=\frac{26-1}{36}=\frac{25}{36}$. For a continuous variable all three formulas coincide because $F(a^-)=F(a)$.

**Short Example.** $F(x)=x^3/8$ on $[0,2]$ gives $P(0.5<X<1.5)=F(1.5)-F(0.5)=0.40625$, equal to the integral of the density computed above.

**Visual Representation.**

```mermaid
flowchart LR
    P["PMF p(x)<br/>(discrete)"] -- "F(x) = sum of p(t), t <= x" --> C["CDF F(x)"]
    C -- "p(x) = jump of F at x" --> P
    D["PDF f(x)<br/>(continuous)"] -- "F(x) = integral of f up to x" --> C
    C -- "f(x) = dF/dx where it exists" --> D
```

*Figure 6. The CDF is obtained by accumulating the PMF (summation) or the PDF (integration), and the PMF or PDF is recovered by taking the jump size or the derivative of the CDF.*

**Practical Relevance.** Tail probabilities (p-values, service-level targets such as "$99\%$ of requests finish within $x$ ms") are CDF values; empirical CDFs of data are the basis of nonparametric statistics.

### 2.6 Quantiles and the Median

**Definition.** For $0<q<1$ the **$q$-quantile** (the $100q$-th percentile) is the smallest value at which the CDF reaches $q$:

$$x_q=F^{-1}(q)=\inf\{x:\ F(x)\ge q\}.$$

**Intuition.** The quantile asks the reverse question of the CDF: instead of "what share lies below $x$?" it asks "below which value does the share $q$ lie?". The median splits the probability in half.

**Purpose and Significance.** Quantiles describe location and spread without moments (the median, quartiles, interquartile range) and give thresholds ("the $95$th percentile latency"). The same inverse function drives random-number generation.

**Detailed Explanation.**

- For a continuous r.v. with strictly increasing CDF this is the unique solution of $F(x_q)=q$.
- For a discrete r.v. it is the first support point with $F(x)\ge q$ (the CDF jumps over the level $q$, so equality may be impossible).
- The **median** is $x_{0.5}$: half the probability lies at or below it. The **quartiles** are $x_{0.25},x_{0.5},x_{0.75}$.

**Types and Classifications.** Median, quartiles, deciles, percentiles; discrete (generalized inverse, may sit at a jump) versus continuous (ordinary inverse) quantiles; the **mode** (peak of the PMF or PDF) is a different measure of location.

**Mathematical Formulation.** **Inverse-transform sampling.** If $U\sim\text{Uniform}(0,1)$ and $F$ is a CDF, then $X=F^{-1}(U)$ has CDF $F$. *Legend:* $U$: a uniform random number from a generator; $F^{-1}$: the quantile function. *Why:* $P(F^{-1}(U)\le x)=P(U\le F(x))=F(x)$ (the key equivalence is proved in Section 4.3). *Assumption:* $F^{-1}$ as defined above. *Use:* simulation. *Example:* for $F=x^3/8$ solve $u=x^3/8$ to get $X=2U^{1/3}$.

**Short Example.** Dice sum: $F(4)=\frac16<0.25\le F(5)=\frac5{18}$, so $x_{0.25}=5$; $F(6)=\frac5{12}<0.5\le F(7)=\frac7{12}$, so the median is $7$. For $f=\frac38x^2$, $F(x)=x^3/8=\frac12$ gives median $4^{1/3}=1.587$, above the midpoint $1$ of the support because the density is larger near $2$.

**Visual Representation.**

```mermaid
flowchart LR
    U["U ~ Uniform(0,1)<br/>from the generator"] --> Q["Invert the CDF:<br/>X = F^-1(U)"]
    Q --> X["X has CDF F"]
    CDF["Target CDF F<br/>(or its quantile function)"] --> Q
    X --> S["Simulation,<br/>Monte Carlo"]
```

*Figure 7. Inverse-transform sampling. A uniform number is pushed through the quantile function of the target distribution; the output has exactly that distribution.*

**Practical Relevance.** Service-level agreements (p95, p99 latency), robust summaries (median income), value-at-risk in finance, and every Monte Carlo simulation of a non-uniform variable use quantiles.

### 2.7 Common Distributions as Supporting Examples *(supplementary)*

**Definition.** A **parametric family** is a PMF or PDF with a fixed functional form and a few parameters. These families illustrate the general concepts of Sections 2.1 to 2.6; the general definitions are the required material, and the means and variances are derived in Topic 3.

**Intuition.** Each family is the answer to a standard story: one trial (Bernoulli), count successes in $n$ trials (Binomial), wait for the first success (Geometric), count rare events (Poisson), pick uniformly (Uniform), wait for the next event (Exponential), add many small effects (Normal).

**Purpose and Significance.** They are the vocabulary in which real problems are stated and solved, so that a PMF or density need not be derived each time.

**Detailed Explanation and Formulation.**

| Distribution | Type, support | PMF / PDF | CDF | Mean | Variance |
|---|---|---|---|---|---|
| **Bernoulli**($p$) | discrete, $\{0,1\}$ | $p^x(1-p)^{1-x}$ | $0,\ 1-p,\ 1$ | $p$ | $p(1-p)$ |
| **Binomial**($n,p$) | discrete, $\{0,\dots,n\}$ | $\binom nk p^k(1-p)^{n-k}$ | sum of PMF | $np$ | $np(1-p)$ |
| **Geometric**($p$) | discrete, $\{1,2,\dots\}$ | $(1-p)^{k-1}p$ | $1-(1-p)^k$ | $1/p$ | $(1-p)/p^2$ |
| **Poisson**($\lambda$) | discrete, $\{0,1,\dots\}$ | $e^{-\lambda}\lambda^k/k!$ | sum of PMF | $\lambda$ | $\lambda$ |
| **Uniform**($a,b$) | continuous, $[a,b]$ | $\dfrac1{b-a}$ | $\dfrac{x-a}{b-a}$ | $\dfrac{a+b}2$ | $\dfrac{(b-a)^2}{12}$ |
| **Exponential**($\lambda$) | continuous, $[0,\infty)$ | $\lambda e^{-\lambda x}$ | $1-e^{-\lambda x}$ | $1/\lambda$ | $1/\lambda^2$ |
| **Normal**($\mu,\sigma^2$) | continuous, $\mathbb{R}$ | $\dfrac1{\sigma\sqrt{2\pi}}e^{-(x-\mu)^2/(2\sigma^2)}$ | $\Phi\!\big(\frac{x-\mu}\sigma\big)$ | $\mu$ | $\sigma^2$ |

*Legend.* $p$: success probability; $n$: number of trials; $k$: count; $\lambda$: rate (events per unit for Poisson and Exponential); $a,b$: interval ends; $\mu,\sigma^2$: mean and variance; $\Phi$: standard normal CDF.

**What each models.**

- **Bernoulli:** one trial with success probability $p$. **Binomial:** number of successes in $n$ independent Bernoulli trials (the sum of $n$ Bernoulli variables). **Geometric:** number of trials up to and including the first success.
- **Poisson:** number of events in a fixed interval when events occur independently at an average rate $\lambda$ (arrivals, typos, defects).
- **Uniform:** all values in an interval equally likely. **Exponential:** waiting time until the next event of a Poisson process. **Normal:** sums of many small effects; the standard model of measurement error.

**Key relations.**

- *Poisson as a limit of the binomial:* for large $n$ and small $p$, $\text{Bin}(n,p)\approx\text{Poisson}(np)$ (derived in Section 4.4).
- *Memorylessness:* the exponential and the geometric have $P(X>s+t\mid X>s)=P(X>t)$ (Section 4.5).
- *Standardization:* if $X\sim N(\mu,\sigma^2)$ then $Z=(X-\mu)/\sigma\sim N(0,1)$ and $P(X\le x)=\Phi\big(\frac{x-\mu}{\sigma}\big)$, with $\Phi(-z)=1-\Phi(z)$ (Section 4.6). **Empirical rule:** $P(\lvert Z\rvert<1)=0.683$, $P(\lvert Z\rvert<2)=0.954$, $P(\lvert Z\rvert<3)=0.997$, and $P(\lvert Z\rvert<1.96)=0.95$.

**Short Example.** $\text{Bin}(10,0.3)$: $P(X=3)=\binom{10}3(0.3)^3(0.7)^7=0.2668$. $\text{Poisson}(2)$: $P(X\le2)=e^{-2}(1+2+2)=0.6767$. $\text{Exp}(0.5)$: $P(X>2)=e^{-1}=0.3679$. $N(100,15^2)$: $P(85<X<130)=\Phi(2)-\Phi(-1)=0.9772-0.1587=0.8186$.

**Visual Representation.**

```mermaid
flowchart LR
    BE["Bernoulli(p)"] -- "sum of n independent" --> BI["Binomial(n, p)"]
    BI -- "n large, p small,<br/>lambda = np" --> PO["Poisson(lambda)"]
    PO -. "waiting time between events" .-> EX["Exponential(lambda)"]
    BE -. "trials until first success" .-> GE["Geometric(p)"]
    GE -. "continuous analogue" .-> EX
    BI -- "n large (CLT, Topic 6)" --> NO["Normal"]
```

*Figure 8. Relationships among the standard distributions (solid: derivable limits or sums; dotted: modelling analogies).*

**Practical Relevance.** Binomial for pass/fail inspection, Poisson for arrivals and rare defects, exponential for lifetimes and gaps, normal for measurement error and (via the CLT) for averages.

| Required general concepts | Supporting examples only |
|---|---|
| random variable as a function; discrete vs continuous | specific families in Section 2.7 |
| PMF, PDF, CDF definitions, properties and relations | formulas for means and variances (Topic 3) |
| quantiles, median, jumps, continuity | tables of $\Phi$, Poisson limit, memorylessness |

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 From outcomes to a distribution on the real line

The mechanism that underlies every problem is the *push-forward*: choose an outcome $\omega$ with the probabilities of the experiment, compute $X(\omega)$, and record the value. The probability that the recorded value lands in a set $B$ is $P(X\in B)$. Three consequences follow.

1. **Information is lost.** Many outcomes share a value, so the distribution of $X$ does not determine the experiment. Two different experiments can produce the same distribution (a die and a spinner can both give a uniform number from $1$ to $6$).
2. **Only the distribution matters for questions about $X$ alone.** Mean, variance, quantiles and tail probabilities of $X$ depend on $F_X$ only.
3. **Equality of distribution is not equality of variables.** $X$ and $Y$ with the same CDF can be different functions (the numbers of heads and of tails in $n$ fair tosses have the same distribution but $X\ne Y$).

### 3.2 Choosing the description

```mermaid
flowchart TD
    Q["Given a random variable X"] --> A{"Is the set of values<br/>countable?"}
    A -->|"yes"| P["Use the PMF p(x)<br/>probabilities by sums"]
    A -->|"no, an interval"| B{"Does a density f exist<br/>with no point masses?"}
    B -->|"yes"| F["Use the PDF f(x)<br/>probabilities by integrals"]
    B -->|"no, jumps present"| C["Use the CDF F(x)<br/>jumps give masses"]
    P --> CDF["Always available:<br/>F(x) = P(X <= x)"]
    F --> CDF
    C --> CDF
```

*Figure 9. Decision flow for the description of a distribution. The CDF is the fallback that always works; the PMF and PDF are convenient special cases.*

### 3.3 Working procedure for a typical problem

1. Identify the variable and its support (what values are possible?).
2. Decide the type (Figure 9) and write the PMF or density, determining any unknown constant from normalization ($\sum p=1$ or $\int f=1$).
3. Convert to the CDF if the question involves "at most", "more than", intervals or quantiles.
4. Express the requested event with the CDF, paying attention to endpoints for discrete or mixed variables ($F(b)-F(a)$ versus $F(b)-F(a^-)$).
5. For quantiles, solve $F(x)=q$ (continuous) or find the first support point with $F\ge q$ (discrete).
6. Check: probabilities lie in $[0,1]$, the total is $1$, the CDF is non-decreasing.

### 3.4 Special cases and boundary conditions

- **Support edges.** A density is $0$ outside its support, so the CDF equals $0$ below and $1$ above. A pdf formula such as $kx^2$ is valid only on $[0,2]$.
- **Zero-probability events.** For continuous $X$, $P(X=x)=0$ for every $x$ yet some value occurs. "Probability $0$" does not mean "impossible".
- **Discrete versus continuous endpoints.** For discrete $X$, $P(X<x)\ne P(X\le x)$ when $p(x)>0$; for continuous $X$ they are equal.
- **Quantiles at jumps.** Several levels $q$ map to the same quantile when $F$ jumps over them (for the dice sum every $q\in(\frac5{12},\frac7{12}]$ gives the median $7$).
- **Flat parts of $F$.** If $F$ is constant on an interval (no probability there), the inverse is not unique, which is why the infimum is used.

### 3.5 Advantages and limitations

| Aspect | PMF/PDF description | CDF description |
|---|---|---|
| Advantage | direct shape of the distribution, easy normalization check | exists for every variable, interval probabilities by subtraction, defines quantiles |
| Limitation | PDF/PMF do not exist for mixed variables in one formula | shape is harder to read (cumulative) |
| Assumption | discrete support or a density exists | none |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Properties of the CDF *(theorem with proof)*

**Theorem.** For every random variable $X$ with CDF $F$: (a) $F$ is non-decreasing; (b) $F(-\infty)=0$ and $F(+\infty)=1$; (c) $F$ is right-continuous; (d) $P(X=x)=F(x)-F(x^-)$.

*Underlying tool: continuity of probability.* If $A_1\supseteq A_2\supseteq\cdots$ and $A=\bigcap A_n$ then $P(A_n)\to P(A)$; if $A_1\subseteq A_2\subseteq\cdots$ and $A=\bigcup A_n$ then $P(A_n)\to P(A)$. (Both follow from countable additivity.)

*Proof.* (a) If $a<b$ then $\{X\le a\}\subseteq\{X\le b\}$, and probability is monotone, so $F(a)\le F(b)$.

(b) The events $\{X\le-n\}$ decrease to $\varnothing$ as $n\to\infty$, so $F(-n)\to P(\varnothing)=0$. The events $\{X\le n\}$ increase to $S$, so $F(n)\to P(S)=1$. Monotonicity from (a) extends the limits from integers to real $x$.

(c) Fix $x$ and let $A_n=\{X\le x+\frac1n\}$. These events decrease and $\bigcap_nA_n=\{X\le x\}$, so $F(x+\frac1n)\to F(x)$. By monotonicity, $F(x+h)\to F(x)$ as $h\downarrow0$.

(d) Let $B_n=\{X\le x-\frac1n\}$. These events increase and $\bigcup_nB_n=\{X<x\}$, so $F(x^-)=P(X<x)$. Since $\{X\le x\}=\{X<x\}\cup\{X=x\}$ is a disjoint union, $F(x)=F(x^-)+P(X=x)$. $\square$

*Interpretation.* The CDF is continuous at $x$ exactly when $P(X=x)=0$; the staircase jumps of a discrete variable are its point masses. *Worked check.* Dice sum: $F(7)-F(7^-)=\frac{21}{36}-\frac{15}{36}=\frac16=p(7)$.

### 4.2 Density as the derivative of the CDF; why $P(X=x)=0$

**Statement.** If $X$ has density $f$, then $F(x)=\int_{-\infty}^xf(t)dt$ is continuous, $P(X=x)=0$, and $F'(x)=f(x)$ at every point where $f$ is continuous.

*Derivation.* By definition $F(x)=P(X\le x)=\int_{-\infty}^xf(t)\,dt$. An integral of an integrable function is continuous in its upper limit, so $F$ has no jumps and by 4.1(d) $P(X=x)=F(x)-F(x^-)=0$. At a point where $f$ is continuous, the fundamental theorem of calculus gives $F'(x)=f(x)$. For an interval, $P(a<X\le b)=F(b)-F(a)=\int_a^bf$.

*Assumptions.* $f\ge0$, $\int f=1$. *Interpretation.* The density is the slope of the CDF, steep where probability accumulates quickly. *Application.* Triangular density: $F(x)=x^2/2$ on $[0,1]$ has slope $f(x)=x$; at the kink $x=1$ the slope jumps from $1$ to $-1$ on the next piece, so $F$ is not differentiable there, but $F$ is still continuous and probabilities are unaffected (Solved Question 8).

### 4.3 Inverse-transform sampling *(theorem with proof)*

**Theorem.** Let $F$ be any CDF and define $F^{-1}(u)=\inf\{x:F(x)\ge u\}$ for $0<u<1$. Then for all real $x$ and $u\in(0,1)$

$$F^{-1}(u)\le x\iff u\le F(x).$$

Consequently, if $U\sim\text{Uniform}(0,1)$, then $X=F^{-1}(U)$ has CDF $F$.

*Proof of the equivalence.* ($\Leftarrow$) If $u\le F(x)$ then $x$ belongs to the set $\{t:F(t)\ge u\}$, so its infimum is at most $x$. ($\Rightarrow$) Suppose $F^{-1}(u)\le x$. By right-continuity (4.1(c)) the infimum is attained: $F(F^{-1}(u))\ge u$. Monotonicity gives $F(x)\ge F(F^{-1}(u))\ge u$. $\square$

*Proof of the sampling claim.* $P(X\le x)=P(F^{-1}(U)\le x)=P(U\le F(x))=F(x)$, because $P(U\le c)=c$ for $c\in[0,1]$. $\square$

*Assumptions.* Only that $F$ is a genuine CDF; it need not be continuous or strictly increasing, so the result covers discrete and mixed variables. *Worked application.* For $F(x)=x^3/8$ on $[0,2]$ the inverse is $x=2u^{1/3}$, so $X=2U^{1/3}$ (Sections 5.2 and 6.1). For a discrete $X$, $X=x_i$ exactly when $U$ falls in the interval of length $p(x_i)$ between $F(x_{i-1})$ and $F(x_i)$, so the sampler is a table lookup (Section 5.1).

### 4.4 Poisson limit of the binomial *(theorem, special-case approximation)*

**Statement.** If $p=\lambda/n$ with $\lambda$ fixed, then for each fixed $k$, $\binom nkp^k(1-p)^{n-k}\to e^{-\lambda}\lambda^k/k!$ as $n\to\infty$.

*Derivation.* Substitute $p=\lambda/n$ and rearrange:

$$\binom nk\Big(\frac\lambda n\Big)^k\Big(1-\frac\lambda n\Big)^{n-k}=\underbrace{\frac{n(n-1)\cdots(n-k+1)}{n^k}}_{A_n}\cdot\frac{\lambda^k}{k!}\cdot\underbrace{\Big(1-\frac\lambda n\Big)^{n}}_{B_n}\cdot\underbrace{\Big(1-\frac\lambda n\Big)^{-k}}_{C_n}.$$

*Step 1.* $A_n=\prod_{j=0}^{k-1}(1-\frac jn)\to1$ because it is a product of $k$ factors, each tending to $1$, and $k$ is fixed. *Step 2.* $B_n\to e^{-\lambda}$ by the standard limit $(1+\frac an)^n\to e^a$. *Step 3.* $C_n\to1$ since $\frac\lambda n\to0$ and $k$ is fixed. Multiplying the limits gives $\frac{\lambda^k}{k!}e^{-\lambda}$. $\square$

*Legend.* $n$: number of trials; $k$: count; $\lambda=np$: expected count. *Interpretation.* Many trials, each with a tiny success chance, give a Poisson count. *Conditions.* Use $\text{Bin}(n,p)\approx\text{Poisson}(np)$ when $n$ is large ($n\ge50$) and $p$ small ($p\le0.1$, with $np$ moderate). *Numerical check* (Section 5.3): with $\lambda=2$, $P(X=2)$ is $0.3020$ for $n=10$, $0.2734$ for $n=100$, $0.2709$ for $n=1000$, against the Poisson value $0.2707$.

### 4.5 Memorylessness of the exponential and geometric

**Statement.** If $X\sim\text{Exp}(\lambda)$ then for all $s,t\ge0$, $P(X>s+t\mid X>s)=P(X>t)$. The same holds for the geometric on $\{1,2,\dots\}$ with integer $s,t$.

*Derivation (exponential).* The survival function is $P(X>x)=1-F(x)=e^{-\lambda x}$. Since $\{X>s+t\}\subseteq\{X>s\}$,

$$P(X>s+t\mid X>s)=\frac{P(X>s+t)}{P(X>s)}=\frac{e^{-\lambda(s+t)}}{e^{-\lambda s}}=e^{-\lambda t}=P(X>t).$$

*Derivation (geometric).* $P(X>k)=(1-p)^k$ (the first $k$ trials all fail), so $P(X>s+t\mid X>s)=\frac{(1-p)^{s+t}}{(1-p)^s}=(1-p)^t=P(X>t)$.

*Uniqueness (supplementary).* Writing $g(t)=P(X>t)$, memorylessness says $g(s+t)=g(s)g(t)$. A right-continuous, non-increasing solution with $g(0)=1$ must be $g(t)=e^{-\lambda t}$, so the exponential is the only continuous memoryless distribution and the geometric the only discrete one.

*Interpretation.* The remaining wait does not depend on how long one has already waited: no "ageing". *Limitation.* This is a poor model for wear-out (a bulb ageing) or for human behaviour with deadlines. A uniform variable is not memoryless (Section 5.3 shows $0.7143\ne0.8$).

### 4.6 Standardization of the normal *(theorem)*

**Statement.** If $X\sim N(\mu,\sigma^2)$ with $\sigma>0$, then $Z=(X-\mu)/\sigma\sim N(0,1)$ and $P(X\le x)=\Phi\big(\frac{x-\mu}{\sigma}\big)$.

*Derivation.* $P(Z\le z)=P(X\le\mu+\sigma z)=\int_{-\infty}^{\mu+\sigma z}\frac1{\sigma\sqrt{2\pi}}e^{-(t-\mu)^2/(2\sigma^2)}dt$. Substitute $t=\mu+\sigma s$, $dt=\sigma\,ds$: the exponent becomes $-s^2/2$ and the factor $\sigma$ cancels, giving $\int_{-\infty}^z\frac1{\sqrt{2\pi}}e^{-s^2/2}ds=\Phi(z)$. $\square$

*Use.* One table of $\Phi$ serves every normal distribution. Symmetry gives $\Phi(-z)=1-\Phi(z)$. *Example.* $N(100,15^2)$: $P(85<X<130)=\Phi(2)-\Phi(-1)=0.9772-(1-0.8413)=0.8186$.

### 4.7 Normalization of the geometric PMF

*Derivation.* $\sum_{k=1}^\infty(1-p)^{k-1}p=p\sum_{j=0}^\infty(1-p)^j=p\cdot\frac1{1-(1-p)}=1$ using the geometric series with ratio $1-p$, $\lvert1-p\rvert<1$. Its CDF is $1-(1-p)^k$, the complement of "the first $k$ trials all fail". *Application.* $p=0.2$: $P(X>5)=0.8^5=0.3277$.

---

## 5. Executable Models (Python)

Six programs check the objects of this topic by exact arithmetic or by simulation. Each is preceded by its pseudocode and followed by its captured output.

### 5.1 Discrete random variables: PMF, CDF, quantile, sampler

**Pseudocode.**

```text
pmf[x] <- sum of P(w) over outcomes w with X(w) = x
F(x) <- sum of pmf[v] over support points v <= x
quantile(q) <- smallest support point v with F(v) >= q
sample(U) <- quantile(U)               (table lookup)
```

```python
from fractions import Fraction as Fr
from itertools import product, combinations


def pmf_of(outcomes, prob, X):
    """Push the probability on S forward through X."""
    pmf = {}
    for w in outcomes:
        x = X(w)
        pmf[x] = pmf.get(x, 0) + prob(w)
    return dict(sorted(pmf.items()))


def make_cdf(pmf):
    return lambda x: sum(p for v, p in pmf.items() if v <= x)


def quantile(pmf, q):
    F = make_cdf(pmf)
    return min(v for v in pmf if F(v) >= q)


def show(pmf):
    return {k: str(v) for k, v in pmf.items()}


# 1. two coin tosses, X = number of heads
S = list(product("HT", repeat=2))
heads = pmf_of(S, lambda w: Fr(1, 4), lambda w: w.count("H"))
print(show(heads))

# 2. box of 8 items (3 defective), draw 3 without replacement
items = ["D0", "D1", "D2", "G0", "G1", "G2", "G3", "G4"]
S = list(combinations(items, 3))
pm = pmf_of(S, lambda w: Fr(1, len(S)),
            lambda w: sum(i[0] == "D" for i in w))
F = make_cdf(pm)
print(len(S), show(pm))
print("sum", sum(pm.values()))
print("F", [str(F(x)) for x in (0, 1, 2, 3)])
print("P(X>=1)", 1 - F(0), " median", quantile(pm, Fr(1, 2)))

# 3. discrete inverse transform: U -> X
for u in (Fr(3, 10), Fr(8, 10), Fr(99, 100)):
    print("U =", u, "-> X =", quantile(pm, u))
```

*Output:*

```text
{0: '1/4', 1: '1/2', 2: '1/4'}
56 {0: '5/28', 1: '15/28', 2: '15/56', 3: '1/56'}
sum 1
F ['5/28', '5/7', '55/56', '1']
P(X>=1) 23/28  median 1
U = 3/10 -> X = 1
U = 4/5 -> X = 2
U = 99/100 -> X = 3
```

**Reading the output.** Pushing the equally likely outcomes through $X$ gives the PMF (the 56 three-item selections are grouped by the number of defectives). The CDF steps $5/28,5/7,55/56,1$ and the median is $1$. The three sampler lines show that a uniform number $U$ is converted into a value of $X$ by the quantile function: $U=0.30\to1$, $U=0.80\to2$, $U=0.99\to3$.

**Complexity.** Building the PMF is $O(\lvert S\rvert)$ and each quantile call $O(m)$ for $m$ support points (binary search over a stored CDF gives $O(\log m)$). **Edge cases:** the quantile uses "smallest $v$ with $F(v)\ge q$", which is well defined even when $F$ jumps over $q$; floating-point sums can miss $q=1$, hence the use of `Fraction`.

### 5.2 Continuous random variables: normalization, density as a limit, sampling

**Pseudocode.**

```text
normalization <- sum f(midpoint_i) * width over m cells
F_numeric <- running sum of f * width
density check: ratio <- (F(1+h) - F(1-h)) / (2h), h -> 0
sample: U ~ Uniform(0,1); X <- F^{-1}(U) = 2 * U^(1/3)
compare histogram frequencies with F(b) - F(a) per bin
```

```python
import numpy as np

f = lambda x: 3 * x**2 / 8            # pdf on [0, 2]
F = lambda x: x**3 / 8                # cdf on [0, 2]

# 1. normalization: midpoint rule with 100000 cells
m = 100_000
x = (np.arange(m) + 0.5) * (2 / m)
print(round(float((f(x) * 2 / m).sum()), 6))      # 1.0

# 2. a numeric CDF (running integral) against the closed form
cum = np.cumsum(f(x) * 2 / m)
err = float(np.abs(cum - F(x + 1 / m)).max())
print(f"max |numeric F - F| = {err:.1e}")

# 3. density as a limit: P(1-h <= X <= 1+h) / (2h) -> f(1)
for h in (0.1, 0.01, 0.001):
    print(h, round((F(1 + h) - F(1 - h)) / (2 * h), 5))
print("f(1) =", f(1.0))

# 4. inverse-transform sampling: X = F^{-1}(U) = 2 U^(1/3)
rng = np.random.default_rng(0)
u = rng.random(200_000)
s = 2 * u ** (1 / 3)
print(round(float(np.median(s)), 3), round(float(s.mean()), 3))
print(round(float((s <= 1).mean()), 3), F(1.0))   # 0.126 vs 0.125

# 5. histogram against the pdf: 4 equal bins on [0, 2]
cnt, edges = np.histogram(s, bins=4, range=(0, 2))
for c, a, b in zip(cnt, edges[:-1], edges[1:]):
    print(f"[{a:.1f},{b:.1f}) sample {c / len(s):.4f}"
          f"  theory {F(b) - F(a):.4f}")
```

*Output:*

```text
1.0
max |numeric F - F| = 2.5e-11
0.1 0.37625
0.01 0.37501
0.001 0.375
f(1) = 0.375
1.585 1.499
0.126 0.125
[0.0,0.5) sample 0.0154  theory 0.0156
[0.5,1.0) sample 0.1106  theory 0.1094
[1.0,1.5) sample 0.2958  theory 0.2969
[1.5,2.0) sample 0.5782  theory 0.5781
```

**Reading the output.** The density integrates to $1$ and the running sum reproduces $F(x)=x^3/8$ to $10^{-11}$. The interval ratio converges to the density value $f(1)=0.375$ as $h\to0$ (this is why density is "probability per unit length"). The inverse-transform samples have median $1.585$ (theory $2\cdot0.5^{1/3}=1.587$), mean $1.499$ (theory $1.5$) and $P(X\le1)=0.126$ (theory $0.125$); the four-bin histogram matches the exact bin probabilities to about two decimals.

**Complexity.** $O(m)$ for the numerical integration, $O(1)$ per sample. **Edge cases:** the midpoint rule needs a density that is integrable on a finite interval; inverse-transform sampling needs $F^{-1}$ in closed form or a numerical root-finder.

### 5.3 Standard families: spot values, Poisson limit, memorylessness

**Pseudocode.**

```text
binom(k) <- C(n,k) p^k (1-p)^(n-k)
pois(k)  <- exp(-lam) lam^k / k!
Phi(x)   <- 0.5 (1 + erf((x - mu) / (sigma sqrt 2)))
Poisson limit: compare binom(k; n, lam/n) with pois(k; lam)
memoryless test: P(X > s+t) / P(X > s)  against  P(X > t)
```

```python
import math
from scipy import stats


def binom_pmf(k, n, p):
    return math.comb(n, k) * p**k * (1 - p)**(n - k)


def pois_pmf(k, lam):
    return math.exp(-lam) * lam**k / math.factorial(k)


def norm_cdf(x, mu=0.0, sigma=1.0):
    return 0.5 * (1 + math.erf((x - mu) / (sigma * math.sqrt(2))))


# 1. spot values, with scipy as an independent check
print(round(binom_pmf(3, 10, .3), 4),
      round(stats.binom.pmf(3, 10, .3), 4))
print(round(sum(pois_pmf(k, 2) for k in range(3)), 4),
      round(stats.poisson.cdf(2, 2), 4))
print(round(math.exp(-0.5 * 2), 4),
      round(stats.expon.sf(2, scale=2), 4))
mine = norm_cdf(130, 100, 15) - norm_cdf(85, 100, 15)
ref = stats.norm.cdf(130, 100, 15) - stats.norm.cdf(85, 100, 15)
print(round(mine, 4), round(ref, 4))

# 2. Poisson limit: Bin(n, lam/n) -> Poisson(lam), lam = 2
print("   n   P(X=2) bin  P(X=2) poi  max |diff| over k")
for n in (10, 50, 100, 1000):
    p = 2 / n
    d = max(abs(binom_pmf(k, n, p) - pois_pmf(k, 2))
            for k in range(31))
    print(f"{n:5d}   {binom_pmf(2, n, p):.4f}      "
          f"{pois_pmf(2, 2):.4f}     {d:.5f}")

# 3. memorylessness: P(X > s+t | X > s) against P(X > t)
lam, s, t = 0.5, 3.0, 2.0
cond = math.exp(-lam * (s + t)) / math.exp(-lam * s)
print("exp ", round(cond, 4), round(math.exp(-lam * t), 4))
p = 0.2
print("geom", round((1 - p) ** (3 + 5) / (1 - p) ** 3, 4),
      round((1 - p) ** 5, 4))
b = 10                     # Uniform(0, 10) is NOT memoryless
cu = (b - (s + t)) / (b - s)
print("unif", round(cu, 4), round((b - t) / b, 4))

# 4. empirical rule
for z in (1, 2, 3, 1.96):
    print(z, round(norm_cdf(z) - norm_cdf(-z), 4))
```

*Output:*

```text
0.2668 0.2668
0.6767 0.6767
0.3679 0.3679
0.8186 0.8186
   n   P(X=2) bin  P(X=2) poi  max |diff| over k
   10   0.3020      0.2707     0.03132
   50   0.2762      0.2707     0.00556
  100   0.2734      0.2707     0.00274
 1000   0.2709      0.2707     0.00027
exp  0.3679 0.3679
geom 0.3277 0.3277
unif 0.7143 0.8
1 0.6827
2 0.9545
3 0.9973
1.96 0.95
```

**Reading the output.** The hand-written functions agree with `scipy.stats` to four decimals. The table shows the Poisson limit: the largest difference between the binomial and Poisson PMFs falls from $0.031$ at $n=10$ to $0.00027$ at $n=1000$. The exponential and geometric ratios equal the unconditional tails ($0.3679$, $0.3277$), whereas for a uniform variable on $(0,10)$ the conditional probability is $0.7143$ against $0.8$: the uniform is **not** memoryless. The last block reproduces the empirical rule $68.3$, $95.4$, $99.7\%$.

**Complexity.** Each PMF value is $O(k)$ with `math.comb`; the table is $O(31)$ per row. **Edge cases:** for large $n$ the binomial coefficient overflows floats, so work with logarithms (`scipy.stats` does this internally).

### 5.4 A mixed random variable

**Pseudocode.**

```text
X <- min(Y, 1), Y ~ Exponential(1)
F(x) <- 0 for x < 0;  1 - exp(-x) for 0 <= x < 1;  1 for x >= 1
atom at 1 <- F(1) - F(1-)             (size of the jump)
check: continuous part + atom = 1; compare simulation
```

```python
import math
import numpy as np

# X = min(Y, 1) with Y ~ Exp(1): continuous part plus an atom at 1
def F(x):
    if x < 0:
        return 0.0
    return 1 - math.exp(-x) if x < 1 else 1.0

print("F(0.5), F(1-), F(1) =", round(F(0.5), 4),
      round(1 - math.exp(-1), 4), F(1))
print("atom at 1: P(X=1) =", round(F(1) - (1 - math.exp(-1)), 4))
cont = 1 - math.exp(-1)               # integral of e^-x over [0, 1)
print("continuous part", round(cont, 4), " total",
      round(cont + math.exp(-1), 4))

rng = np.random.default_rng(1)
x = np.minimum(rng.exponential(1.0, 200_000), 1.0)
share = float((x == 1.0).mean())
print("sample share at exactly 1:", round(share, 4))
print("sample mean", round(float(x.mean()), 4),
      " theory E[X] = 1 - e^-1 =", round(1 - math.exp(-1), 4))
print("sample median", round(float(np.median(x)), 4),
      " theory ln 2 =", round(math.log(2), 4))
```

*Output:*

```text
F(0.5), F(1-), F(1) = 0.3935 0.6321 1.0
atom at 1: P(X=1) = 0.3679
continuous part 0.6321  total 1.0
sample share at exactly 1: 0.3672
sample mean 0.6312  theory E[X] = 1 - e^-1 = 0.6321
sample median 0.6896  theory ln 2 = 0.6931
```

**Reading the output.** The CDF jumps at $1$ from $0.6321$ to $1$, so the atom has size $0.3679=e^{-1}$, and the continuous part carries the remaining $0.6321$. In the simulation $36.7\%$ of the values equal $1$ exactly, which a continuous variable would never produce. The median ($\ln2=0.693$) and the mean ($1-e^{-1}$) agree with theory.

**Complexity.** $O(1)$ per CDF evaluation, $O(N)$ for $N$ simulated values. **Edge cases:** a density-only description fails for such a variable; always use the CDF when a measurement is clipped, censored or saturated.

### 5.5 Capacity planning with Poisson and geometric laws

**Pseudocode.**

```text
N ~ Poisson(lam) requests per second, capacity c
p_over <- P(N > c) = 1 - sum of pois(k) for k <= c
waiting time to first overloaded second ~ Geometric(p_over)
gap between requests ~ Exponential(lam)
```

```python
import math

lam, cap = 2.0, 5      # 2 requests/s on average, capacity 5


def pois_pmf(k, lam):
    return math.exp(-lam) * lam**k / math.factorial(k)


# N = requests in one second ~ Poisson(2); overload means N > cap
p_over = 1 - sum(pois_pmf(k, lam) for k in range(cap + 1))
print("P(overload in a second)  =", round(p_over, 5))

# seconds until the first overloaded second ~ Geometric(p_over)
print("mean wait (seconds)      =", round(1 / p_over, 1))
print("P(no overload in 60 s)   =", round((1 - p_over) ** 60, 4))
print("P(overload within 100 s) =",
      round(1 - (1 - p_over) ** 100, 4))

# gaps between requests ~ Exponential(rate 2 per second)
print("P(gap > 1 s)             =", round(math.exp(-lam * 1.0), 4))
print("median gap (s)           =", round(math.log(2) / lam, 4))
```

*Output:*

```text
P(overload in a second)  = 0.01656
mean wait (seconds)      = 60.4
P(no overload in 60 s)   = 0.3671
P(overload within 100 s) = 0.8118
P(gap > 1 s)             = 0.1353
median gap (s)           = 0.3466
```

**Reading the output.** With a mean load of $2$ requests per second and room for $5$, a single second is overloaded with probability $0.01656$. The geometric waiting time has mean $1/p=60.4$ seconds, yet the chance of surviving a full minute without overload is only $0.3671$, and an overload within $100$ seconds is $81\%$ likely. Rare per-second events are common over long horizons.

**Complexity.** $O(c)$ for the Poisson sum. **Edge cases:** the Poisson model assumes independent arrivals at a constant rate; bursts (a flash sale) make the overload probability much larger.

---

## 6. Worked Examples and Problem Solving

### 6.1 A continuous random variable from density to samples

**Problem.** The error $X$ of a measuring instrument (in suitable units) has density $f(x)=kx^2$ for $0\le x\le2$ and $f(x)=0$ otherwise. (a) Find $k$. (b) Find the CDF. (c) Compute $P(0.5<X<1.5)$ and $P(X>1.8)$. (d) Find the median and the 90th percentile. (e) Describe how to generate random values of $X$ from a uniform random number generator, and verify by simulation. (f) Compute $P(X\le1)$ by both the CDF and the density at a point, and state $P(X=1)$.

**Given.** $f(x)=kx^2$ on $[0,2]$, zero elsewhere.

**Approach.** Normalization fixes $k$; integrate the density to get the CDF; read probabilities as differences of the CDF; solve $F(x)=q$ for quantiles; invert the CDF for sampling.

**(a) Normalization.** $1=\int_0^2kx^2dx=k\cdot\frac{x^3}3\Big|_0^2=\frac{8k}3$, so $k=\dfrac38$. Non-negativity holds since $k>0$.

**(b) CDF.** For $0\le x\le2$: $F(x)=\int_0^x\frac38t^2dt=\frac{x^3}8$. So
$$F(x)=\begin{cases}0,&x<0\\ x^3/8,&0\le x\le2\\ 1,&x>2.\end{cases}$$
It is continuous, increasing from $0$ to $1$, and $F'(x)=\frac38x^2=f(x)$ as required.

**(c) Probabilities.** $P(0.5<X<1.5)=F(1.5)-F(0.5)=\frac{3.375-0.125}{8}=\frac{3.25}8=0.40625$. $P(X>1.8)=1-F(1.8)=1-\frac{5.832}8=1-0.729=0.271$.

**(d) Quantiles.** Median: $\frac{x^3}8=0.5\Rightarrow x^3=4\Rightarrow x=4^{1/3}=1.587$. $90$th percentile: $x^3=7.2\Rightarrow x=7.2^{1/3}=1.931$. The median lies far above the support's midpoint $1$ because the density piles up near $2$.

**(e) Inverse-transform sampling.** Solve $u=F(x)=x^3/8$ for $x$: $X=2U^{1/3}$ with $U\sim\text{Uniform}(0,1)$ has CDF $F$, since $P(2U^{1/3}\le x)=P(U\le x^3/8)=x^3/8$. The program of Section 5.2 gives a sample median $1.585$ (theory $1.587$) and $P(X\le1)\approx0.126$ (theory $0.125$).

**(f) Single point.** $P(X\le1)=F(1)=\frac18=0.125$. The density at the point is $f(1)=\frac38=0.375$, which is *not* a probability; $P(X=1)=0$ although $1$ is a possible value, and $P(0.99\le X\le1.01)\approx f(1)(0.02)=0.0075$.

**Interpretation.** The CDF is the single object from which every probability, quantile and simulation procedure above follows. Normalization is the only constraint needed to determine the unknown constant. The simulated mean $1.499$ matches the theoretical mean $\int_0^2x\cdot\frac38x^2dx=1.5$, derived in Topic 3.

### 6.2 A discrete random variable from an experiment

**Problem.** A box holds $8$ items, $3$ of them defective. Three items are drawn at once without replacement. Let $X$ be the number of defective items drawn. Find (a) the PMF, (b) the CDF, (c) $P(X\ge1)$, (d) the median.

**Given.** $\lvert S\rvert=\binom83=56$ equally likely selections.

**Approach.** Count the selections that contain exactly $k$ defectives: choose $k$ of the $3$ defective items and $3-k$ of the $5$ good ones.

**Solution.** (a) $P(X=k)=\dfrac{\binom3k\binom5{3-k}}{56}$:

| $k$ | selections | $P(X=k)$ |
|---|---|---|
| 0 | $\binom30\binom53=10$ | $10/56=5/28$ |
| 1 | $\binom31\binom52=30$ | $30/56=15/28$ |
| 2 | $\binom32\binom51=15$ | $15/56$ |
| 3 | $\binom33\binom50=1$ | $1/56$ |

The counts $10+30+15+1=56$ add up, so the PMF sums to $1$.

(b) $F(0)=5/28$, $F(1)=5/28+15/28=5/7$, $F(2)=55/56$, $F(3)=1$.

(c) $P(X\ge1)=1-F(0)=23/28=0.821$.

(d) The smallest $x$ with $F(x)\ge0.5$ is $x=1$ because $F(0)=0.179<0.5\le F(1)=0.714$.

**Interpretation.** Most draws contain exactly one defective item. The program of Section 5.1 reproduces all four probabilities and the three sampled values.

### 6.3 Overload probability for a server

**Problem.** A server handles at most $5$ requests per second. Requests arrive as a Poisson process of rate $2$ per second. Find the probability that a given second is overloaded, the mean number of seconds until the first overloaded second, the probability of no overload in a minute, and the probability that the gap between two requests exceeds one second.

**Given.** $N\sim\text{Poisson}(2)$ per second; overload means $N\ge6$.

**Approach.** Use the complement for the Poisson tail, the geometric distribution for the waiting time (each second is an independent trial) and the exponential distribution for inter-arrival gaps.

```mermaid
flowchart LR
    A["Arrivals: Poisson process<br/>rate 2 per second"] --> B["Count per second<br/>N ~ Poisson(2)"]
    A --> C["Gap between requests<br/>~ Exponential(2)"]
    B --> D["Overload: N > 5<br/>p = 0.01656"]
    D --> E["Seconds until first overload<br/>~ Geometric(p), mean 60.4"]
```

*Figure 10. One arrival process, three distributions. The same Poisson process gives a count (Poisson), a waiting time between events (exponential) and, after thresholding, a waiting time between overload seconds (geometric).*

**Solution.** $P(N\le5)=\sum_{k=0}^5e^{-2}2^k/k!=0.98344$, so $p=P(N\ge6)=0.01656$. The waiting time $T\sim\text{Geometric}(p)$ has mean $1/p=60.4$ seconds. $P(\text{no overload in }60\text{ s})=(1-p)^{60}=0.3671$. The gap exceeds one second with probability $e^{-2(1)}=0.1353$.

**Interpretation.** A one-in-sixty chance per second looks safe, but over a minute it is a $63\%$ chance of at least one overload. The program of Section 5.5 prints all of these numbers.

---

## 7. Comparative Analysis

### 7.1 PMF, PDF and CDF

| Aspect | PMF $p(x)$ | PDF $f(x)$ | CDF $F(x)$ |
|---|---|---|---|
| Applies to | discrete variables | continuous variables | every variable |
| Value meaning | a probability, $P(X=x)$ | density, probability per unit length | $P(X\le x)$ |
| Range of values | $[0,1]$ | $[0,\infty)$ (may exceed $1$) | $[0,1]$ |
| Total | sums to $1$ | integrates to $1$ | rises from $0$ to $1$ |
| Shape | spikes | curve | non-decreasing, right-continuous |
| Interval probability | sum of spikes | area under curve | $F(b)-F(a)$ |

### 7.2 Discrete families

| Family | Counts | Parameters | Mean | Variance | Typical use |
|---|---|---|---|---|---|
| Bernoulli | one trial, success or failure | $p$ | $p$ | $p(1-p)$ | a single test or click |
| Binomial | successes in $n$ fixed trials | $n,p$ | $np$ | $np(1-p)$ | defects in a batch |
| Geometric | trials until the first success | $p$ | $1/p$ | $(1-p)/p^2$ | retries until success |
| Poisson | events in an interval | $\lambda$ | $\lambda$ | $\lambda$ | arrivals, rare events |

### 7.3 Continuous families

| Family | Support | Memoryless | Shape | Typical use |
|---|---|---|---|---|
| Uniform | $[a,b]$ | no | flat | random numbers, rounding error |
| Exponential | $[0,\infty)$ | yes (the only continuous one) | decaying | waiting times, lifetimes without ageing |
| Normal | $\mathbb{R}$ | no | bell | measurement error, sums of many effects |

### 7.4 Related pairs

| Pair | Relationship |
|---|---|
| Binomial and Poisson | $\text{Bin}(n,p)\to\text{Poisson}(np)$ for large $n$, small $p$ |
| Geometric and exponential | discrete and continuous waiting times; both memoryless |
| Poisson and exponential | counts in time and gaps between events of the same process |
| Discrete and continuous quantile | smallest $x$ with $F\ge q$ vs solve $F(x)=q$ |

---

## 8. Real-World Applications and Case Studies

- **Quality control.** The number of defectives in a sample is hypergeometric or binomial (Section 6.2); the Poisson approximation of Section 5.3 sets acceptance limits for rare defects.
- **Capacity planning and queueing.** Section 6.3: Poisson counts, exponential gaps and geometric waiting times describe request traffic, call centres and network packets.
- **Reliability.** Exponential lifetimes model components with a constant failure rate; the median ($\ln2/\lambda$) and mean ($1/\lambda$) differ because of skew, and the memoryless property is a modelling assumption that wear-out violates.
- **Simulation and Monte Carlo.** Inverse-transform sampling turns uniform random numbers into any distribution whose CDF can be inverted; it underlies the samplers in numerical libraries.
- **Machine learning.** Class labels are Bernoulli or categorical variables, regression errors are modelled as normal, count outputs as Poisson, and the loss functions of later topics are negative log PMFs or densities.
- **Clipped and censored data.** A sensor that saturates or a survival study with censoring produces mixed variables (Section 5.4); using only a density would assign zero probability to the clipping value.

*Case study: latency service-level objectives (supplementary).* Response times are often modelled with an exponential or log-normal distribution. An objective such as "$95\%$ of requests finish within $T$ ms" is a quantile statement $F(T)=0.95$. For an exponential latency with mean $100$ ms, $T=-100\ln0.05=299.6$ ms: the 95th percentile is three times the mean, which is why averages hide the experience of the slowest users.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Treating the PDF value as a probability. $f(x)$ can be larger than $1$ (e.g. $f=1.5$ above, or a uniform on $[0,0.1]$ with height $10$) and $P(X=x)=0$ for continuous $X$. Probabilities come only from areas: $\int_a^bf$. Likewise, "impossible" and "probability $0$" are different for continuous variables.

> **Watch Out:** Forgetting that the CDF of a discrete variable is a right-continuous staircase and mixing up $<$ with $\le$. $P(X\le x)=F(x)$ but $P(X<x)=F(x^-)=F(x)-p(x)$, and $P(a<X\le b)=F(b)-F(a)$ excludes $a$. For a discrete variable, $P(3\le X\le8)=F(8)-F(2)$, not $F(8)-F(3)$. The inequality type is irrelevant only for continuous variables.

> **Watch Out:** Defining the median or a quantile as "the value with $F(x)=q$". For a discrete variable such a value may not exist (the CDF jumps over $q$); use the smallest $x$ with $F(x)\ge q$. Also confusing a PMF/PDF with a CDF: the PMF sums to $1$ over the support, whereas the CDF *rises* to $1$; a normalization check applies to the PMF/PDF, not to $F$.

> **Watch Out:** Calling every "memoryless" claim true. Only the geometric (discrete) and exponential (continuous) distributions are memoryless. For a uniform variable on $(0,10)$, $P(X>5\mid X>3)=0.7143$ while $P(X>2)=0.8$ (Section 5.3). Memorylessness is a strong modelling assumption.

> **Watch Out:** Using the Poisson approximation to the binomial when $p$ is not small. $\text{Bin}(10,0.3)$ is not close to Poisson(3); the approximation needs large $n$ and small $p$ (the error at $n=10$, $p=0.2$ in Section 5.3 is $0.031$ in the PMF).

> **Watch Out:** Confusing the geometric definitions. Some books count the failures before the first success (support $0,1,2,\dots$, mean $(1-p)/p$), others the trials including the success (support $1,2,\dots$, mean $1/p$). This note uses the second; check the convention before using a formula.

> **Watch Out:** Assuming every random variable is either discrete or continuous. A clipped measurement (Section 5.4) has an atom plus a density; its PMF/PDF description is incomplete, while its CDF is always valid.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (discrete PMF, CDF and quantiles).** Two fair dice are rolled and $X$ is their sum. (a) Give the PMF and CDF. (b) Find $P(X\ge10)$ and $P(4\le X\le8)$. (c) Find the lower quartile, the median and the 90th percentile.

*Solution.* (a) The PMF is $p(x)=\frac{6-\lvert x-7\rvert}{36}$ for $x=2,\dots,12$. Cumulating: $F(2)=\frac1{36}$, $F(3)=\frac3{36}$, $F(4)=\frac6{36}$, $F(5)=\frac{10}{36}$, $F(6)=\frac{15}{36}$, $F(7)=\frac{21}{36}$, $F(8)=\frac{26}{36}$, $F(9)=\frac{30}{36}$, $F(10)=\frac{33}{36}$, $F(11)=\frac{35}{36}$, $F(12)=1$; $F(x)=0$ for $x<2$ and is constant between integers.

(b) $P(X\ge10)=1-F(9)=1-\frac{30}{36}=\frac16$ (equivalently $\frac{3+2+1}{36}$). $P(4\le X\le8)=F(8)-F(3)=\frac{26-3}{36}=\frac{23}{36}$ (note we subtract $F(3)$, not $F(4)$, because $4$ is included).

(c) Lower quartile: smallest $x$ with $F(x)\ge0.25$: $F(4)=0.167<0.25\le F(5)=0.278$, so $x_{0.25}=5$. Median: $F(6)=0.417<0.5\le F(7)=0.583$, so $7$. $90\%$: $F(9)=0.833<0.9\le F(10)=0.917$, so $10$. The code below confirms.

```python
from fractions import Fraction as Fr
from itertools import product

# X = sum of two fair dice: map each outcome to a real number
pmf = {}
for a, b in product(range(1, 7), repeat=2):
    pmf[a + b] = pmf.get(a + b, 0) + Fr(1, 36)

def cdf(x):                          # F(x) = P(X <= x), a staircase
    return sum(p for v, p in pmf.items() if v <= x)

def quantile(q):                     # smallest x with F(x) >= q
    return min(v for v in pmf if cdf(v) >= q)

print(sum(pmf.values()))                         # 1
print(pmf[7], cdf(6), cdf(6.9), cdf(7))   # 1/6 5/12 5/12 7/12
print(cdf(8) - cdf(3))                           # P(3 < X <= 8)
print(quantile(.25), quantile(.5), quantile(.9)) # 5 7 10
```

*Output:*

```text
1
1/6 5/12 5/12 7/12
23/36
5 7 10
```

**Question 2 (standard distributions).** (a) In a batch each item is defective independently with probability $0.3$. Among $10$ items, find $P(\text{exactly }3\text{ defective})$ and $P(\text{at least one})$. (b) A server receives on average $2$ requests per second (Poisson). Find $P(\text{at most }2\text{ requests in a second})$. (c) The number of trials until the first success is geometric with $p=0.2$. Find $P(X>5)$ and $P(X>8\mid X>3)$. (d) Test scores are $N(100,15^2)$; find $P(85<X<130)$. (e) For an exponential waiting time with rate $0.5$, find $P(X>2)$ and the median.

*Solution.* (a) $X\sim\text{Bin}(10,0.3)$: $P(X=3)=\binom{10}3(0.3)^3(0.7)^7=120(0.027)(0.0823543)=0.2668$. $P(X\ge1)=1-0.7^{10}=1-0.0282=0.9718$.

(b) $X\sim\text{Poisson}(2)$: $P(X\le2)=e^{-2}\big(1+2+\frac{2^2}{2}\big)=5e^{-2}=0.6767$.

(c) $P(X>5)=(1-p)^5=0.8^5=0.3277$ (the first five trials all fail). By memorylessness, $P(X>8\mid X>3)=P(X>5)=0.3277$: having already failed three times does not change the chance of five more failures.

(d) Standardize: $z_1=\frac{85-100}{15}=-1$, $z_2=\frac{130-100}{15}=2$. $P=\Phi(2)-\Phi(-1)=0.9772-0.1587=0.8186$.

(e) $P(X>2)=e^{-0.5\cdot2}=e^{-1}=0.3679$. Median: $1-e^{-0.5x}=0.5\Rightarrow x=\frac{\ln2}{0.5}=1.386$ (less than the mean $2$ because of right skew). All values are reproduced by:

```python
import math

def binom_pmf(k, n, p):
    return math.comb(n, k) * p**k * (1 - p)**(n - k)

def poisson_pmf(k, lam):
    return math.exp(-lam) * lam**k / math.factorial(k)

def norm_cdf(x, mu=0.0, sigma=1.0):
    z = (x - mu) / (sigma * math.sqrt(2))
    return 0.5 * (1 + math.erf(z))

print(round(binom_pmf(3, 10, .3), 4))                  # 0.2668
print(round(1 - binom_pmf(0, 10, .3), 4))              # 0.9718
print(round(sum(poisson_pmf(k, 2) for k in range(3)), 4))  # 0.6767
print(round(0.8 ** 5, 4), round(1 - 0.8 ** 5, 4))      # P(X>5), cdf
print(round(math.exp(-0.5 * 2), 4))        # Exp(.5): P(X>2)
print(round(norm_cdf(130, 100, 15) - norm_cdf(85, 100, 15), 4))
print(round(binom_pmf(2, 100, .02), 4),
      round(poisson_pmf(2, 2), 4))         # Poisson approx
```

*Output:*

```text
0.2668
0.9718
0.6767
0.3277 0.6723
0.3679
0.8186
0.2734 0.2707
```

**Question 3 (CDF, jumps and a mixed variable).** Let $Y\sim\text{Exp}(1)$ and let $X=\min(Y,1)$ (a measurement clipped at $1$). (a) Find the CDF of $X$. (b) Is $X$ discrete, continuous or mixed? (c) Find $P(X=1)$, $P(X<1)$, $P(0.5<X\le1)$ and the median.

*Solution.* (a) For $x<0$: $F(x)=0$. For $0\le x<1$: $X\le x\iff Y\le x$, so $F(x)=1-e^{-x}$. For $x\ge1$: $X\le1$ always, so $F(x)=1$. Hence $F$ rises continuously on $[0,1)$ and then **jumps** at $x=1$ from $F(1^-)=1-e^{-1}=0.6321$ to $1$.

(b) **Mixed.** It has a continuous part (a density $e^{-x}$ on $[0,1)$) and a discrete part: a point mass at $1$.

(c) The jump gives $P(X=1)=F(1)-F(1^-)=1-(1-e^{-1})=e^{-1}=0.3679$ (this equals $P(Y\ge1)$). $P(X<1)=F(1^-)=0.6321$. $P(0.5<X\le1)=F(1)-F(0.5)=1-(1-e^{-0.5})=e^{-0.5}=0.6065$. Median: solve $1-e^{-x}=0.5$ to get $x=\ln2=0.693$, which is less than $1$, so it lies in the continuous part. Check that the total probability is $1$: $0.6321+0.3679=1$. A single PDF could not describe this variable, but the CDF can, which is why the CDF is the universal description. (The program of Section 5.4 confirms these values.)

**Question 4 (a triangular density).** $X$ has density $f(x)=x$ on $[0,1]$, $f(x)=2-x$ on $[1,2]$ and $0$ elsewhere. (a) Verify that $f$ is a density and find the CDF. (b) Find $P(0.5<X<1.5)$ and $P(X>1.8)$.

*Solution.* (a) The graph is a triangle with base $2$ and height $1$, so its area is $\frac12(2)(1)=1$. Integrating, $F(x)=x^2/2$ on $[0,1]$ (so $F(1)=\frac12$) and $F(x)=1-(2-x)^2/2$ on $[1,2]$; $F=0$ below $0$ and $1$ above $2$. (b) $P(0.5<X<1.5)=F(1.5)-F(0.5)=\big(1-0.125\big)-0.125=\mathbf{0.75}$. $P(X>1.8)=1-F(1.8)=\frac{(0.2)^2}2=\mathbf{0.02}$. The symmetry about $x=1$ shows that $F(1)=\frac12$, so the median is $1$.

**Question 5 (inverse-transform sampling for the triangular density).** For the variable of Question 4, derive $F^{-1}$ and compute the sample values corresponding to $U=0.18$ and $U=0.82$.

*Solution.* On the first branch $u=x^2/2$ gives $x=\sqrt{2u}$ for $0\le u\le\frac12$. On the second branch $u=1-(2-x)^2/2$ gives $x=2-\sqrt{2(1-u)}$ for $\frac12<u\le1$. For $U=0.18$: $x=\sqrt{0.36}=\mathbf{0.6}$. For $U=0.82$: $x=2-\sqrt{0.36}=\mathbf{1.4}$. The two values are symmetric about $1$ because the density is. For $U=\frac12$ both branches give $x=1$.

```python
import math


def binom_pmf(k, n, p):
    return math.comb(n, k) * p**k * (1 - p)**(n - k)


def pois_pmf(k, lam):
    return math.exp(-lam) * lam**k / math.factorial(k)


# Q4/Q5: triangular density f = x on [0,1], 2 - x on [1,2]
def F(x):
    if x <= 0:
        return 0.0
    if x <= 1:
        return x * x / 2
    if x <= 2:
        return 1 - (2 - x) ** 2 / 2
    return 1.0


def Finv(u):
    if u <= 0.5:
        return math.sqrt(2 * u)
    return 2 - math.sqrt(2 * (1 - u))


print("Q4", round(F(1.5) - F(0.5), 4), round(1 - F(1.8), 4), F(1.0))
print("Q5", round(Finv(0.18), 4), round(Finv(0.82), 4), Finv(0.5))

# Q6: Bin(50, 0.04) against Poisson(2)
print("Q6")
for k in range(5):
    print(k, round(binom_pmf(k, 50, .04), 4),
          round(pois_pmf(k, 2), 4))
tb = 1 - sum(binom_pmf(k, 50, .04) for k in range(3))
tp = 1 - sum(pois_pmf(k, 2) for k in range(3))
print("P(X>=3)", round(tb, 4), round(tp, 4))

# Q7: exponential lifetime with mean 1000 h (rate 0.001)
r = 1 / 1000
print("Q7", round(math.exp(-r * 1500), 4),
      round(math.exp(-r * 1500) / math.exp(-r * 1000), 4),
      round(math.log(2) / r, 1), round(-math.log(0.05) / r, 1))
```

*Output:*

```text
Q4 0.75 0.02 0.5
Q5 0.6 1.4 1.0
Q6
0 0.1299 0.1353
1 0.2706 0.2707
2 0.2762 0.2707
3 0.1842 0.1804
4 0.0902 0.0902
P(X>=3) 0.3233 0.3233
Q7 0.2231 0.6065 693.1 2995.7
```

(The same program also computes the numbers of Questions 6 and 7 below.)

**Question 6 (Poisson approximation to the binomial).** A line produces defective items independently with probability $0.04$. In a sample of $50$ items find $P(X=k)$ for $k=0,\dots,4$ and $P(X\ge3)$, exactly and with the Poisson approximation.

*Solution.* $X\sim\text{Bin}(50,0.04)$ and $\lambda=np=2$. The program prints exact and approximate values: for $k=0,1,2,3,4$ they are $0.1299/0.1353$, $0.2706/0.2707$, $0.2762/0.2707$, $0.1842/0.1804$, $0.0902/0.0902$. The tail is $P(X\ge3)=1-\sum_{k\le2}P(X=k)=\mathbf{0.3233}$ exactly and $\mathbf{0.3233}$ by the approximation. The conditions $n=50$, $p=0.04$ (large $n$, small $p$) are exactly those under which the approximation is good, and the agreement to four decimals in the tail is partly because errors in individual terms cancel.

**Question 7 (exponential lifetime).** A component has an exponential lifetime with mean $1000$ hours. Find the probability that it lasts more than $1500$ hours, the probability that it lasts more than $1500$ hours given that it has already lasted $1000$, the median lifetime and the time by which $95\%$ of components have failed.

*Solution.* The rate is $\lambda=1/1000$. $P(X>1500)=e^{-1.5}=\mathbf{0.2231}$. By the memoryless property $P(X>1500\mid X>1000)=P(X>500)=e^{-0.5}=\mathbf{0.6065}$ (the printed ratio $0.2231/0.3679$ confirms it). Median: $\frac{\ln2}{\lambda}=\mathbf{693.1}$ hours, below the mean because of right skew. The 95th percentile solves $1-e^{-\lambda x}=0.95$, so $x=-\ln(0.05)/\lambda=\mathbf{2995.7}$ hours: the 95th percentile is about three times the mean.

**Question 8 (proof: the jump of the CDF is the point mass, and memorylessness characterizes the exponential).** (a) Prove $P(X=x)=F(x)-F(x^-)$. (b) Show that a continuous non-negative variable with $P(X>s+t)=P(X>s)P(X>t)$ for all $s,t\ge0$ has an exponential distribution.

*Solution.* (a) Write $\{X=x\}=\bigcap_{n}\{x-\frac1n<X\le x\}$, a decreasing intersection. By continuity of probability, $P(X=x)=\lim_nP(x-\frac1n<X\le x)=\lim_n\big(F(x)-F(x-\tfrac1n)\big)=F(x)-F(x^-)$.

(b) Let $G(t)=P(X>t)$, which is non-increasing and right-continuous with $G(0)=1$. The assumption is the functional equation $G(s+t)=G(s)G(t)$. Then $G(t)=G(t/n)^n$ for every integer $n$, so for rational $t=m/n$ we get $G(m/n)=G(1)^{m/n}$, and by right-continuity $G(t)=G(1)^t$ for all $t\ge0$. Because $0<G(1)<1$ for a non-degenerate variable, write $G(1)=e^{-\lambda}$ with $\lambda>0$: $G(t)=e^{-\lambda t}$, the exponential survival function. $\blacksquare$

---

## 11. Independent Practice Questions

1. Prove that every CDF satisfies $P(a<X\le b)=F(b)-F(a)$ and $P(X=x)=F(x)-F(x^-)$. Then show that if $U$ is uniform on $(0,1)$ and $F$ is a continuous, strictly increasing CDF, $X=F^{-1}(U)$ has CDF $F$, and use this to give a formula for generating an $\text{Exp}(\lambda)$ sample from $U$.

2. A discrete random variable has PMF $p(x)=c\,(5-x)$ for $x=1,2,3,4$ and $0$ otherwise. (a) Find $c$. (b) Sketch or tabulate the CDF and give $F(2.5)$. (c) Find $P(X\ge2)$, the median, and the 75th percentile. (d) A continuous random variable has density $g(x)=\frac{2}{9}x$ on $[0,3]$ and $0$ otherwise: verify that $g$ is a valid density, find its CDF, and compute $P(1<X<2)$ and the median.

3. Calls reach a help desk as a Poisson process with an average of $4$ calls per hour. (a) Find the probability of exactly $6$ calls in an hour and of at most $2$ calls in half an hour. (b) The time between calls is exponential; find the probability that the next call arrives more than $30$ minutes from now, and the probability that it arrives after $45$ minutes given that no call arrived in the last $15$ minutes. (c) Explain, using the relationship between the two distributions, why the answers to (b) agree with a Poisson count of zero calls, and comment on whether the memoryless property is realistic for human behaviour.

4. A random variable has the Laplace density $f(x)=\frac12e^{-\lvert x\rvert}$ for $x\in\mathbb{R}$. Verify that it is a density, derive its CDF in two cases ($x<0$ and $x\ge0$), find $P(\lvert X\rvert>2)$ and the 90th percentile, and give a formula that converts a uniform $U$ into a Laplace sample.

5. A function $F$ is given by $F(x)=0$ for $x<0$, $0.2$ for $0\le x<1$, $0.5$ for $1\le x<3$, $0.9$ for $3\le x<4$ and $1$ for $x\ge4$. (a) Show that $F$ is a valid CDF and state whether the variable is discrete, continuous or mixed. (b) Recover the PMF. (c) Compute $P(1\le X<4)$, $P(X>2)$ and $F(3.5)$. (d) For $U=0.45$, $0.5$ and $0.95$ give the values produced by inverse-transform sampling.

---

## 12. Quick Revision Sheet

**Core definitions**

| Concept | Definition / formula |
|---|---|
| Random variable | function $X:S\to\mathbb{R}$; $P(X\in B)=P(\{\omega:X(\omega)\in B\})$ |
| Discrete r.v. | finite or countable support; described by PMF $p(x)=P(X=x)$ |
| Continuous r.v. | described by PDF $f$; $P(X=x)=0$ for every $x$ |
| Mixed r.v. | has both jumps and a continuous part; always has a CDF |

**PMF, PDF, CDF**

| Item | Discrete | Continuous |
|---|---|---|
| Basic function | $p(x)\ge0$, $\sum p=1$ | $f(x)\ge0$, $\int f=1$ |
| Probability of a set | $\sum_{x\in B}p(x)$ | $\int_Bf(x)dx$ |
| CDF | $F(x)=\sum_{t\le x}p(t)$ (staircase) | $F(x)=\int_{-\infty}^xf(t)dt$ (continuous) |
| Recover base function | $p(x)=F(x)-F(x^-)$ | $f(x)=F'(x)$ |
| $f$ or $p$ greater than 1? | no ($p\le1$) | yes possible: density is not a probability |

**CDF properties:** non-decreasing; right-continuous; $F(-\infty)=0$, $F(\infty)=1$; $P(a<X\le b)=F(b)-F(a)$; $P(X>x)=1-F(x)$; $P(X=x)=$ jump size.

**Quantiles:** $x_q=\inf\{x:F(x)\ge q\}$; median $=x_{0.5}$; continuous: solve $F(x)=q$; discrete: first support point with $F\ge q$. Inverse-transform sampling: $X=F^{-1}(U)$, $U\sim\text{Unif}(0,1)$.

**Distribution summary**

| Family | PMF / PDF | Mean | Variance |
|---|---|---|---|
| Bernoulli($p$) | $p^x(1-p)^{1-x}$ | $p$ | $p(1-p)$ |
| Binomial($n,p$) | $\binom nkp^k(1-p)^{n-k}$ | $np$ | $np(1-p)$ |
| Geometric($p$) | $(1-p)^{k-1}p$, CDF $1-(1-p)^k$ | $1/p$ | $(1-p)/p^2$ |
| Poisson($\lambda$) | $e^{-\lambda}\lambda^k/k!$ | $\lambda$ | $\lambda$ |
| Uniform($a,b$) | $1/(b-a)$ | $(a+b)/2$ | $(b-a)^2/12$ |
| Exponential($\lambda$) | $\lambda e^{-\lambda x}$, CDF $1-e^{-\lambda x}$ | $1/\lambda$ | $1/\lambda^2$ |
| Normal($\mu,\sigma^2$) | $\frac1{\sigma\sqrt{2\pi}}e^{-(x-\mu)^2/2\sigma^2}$ | $\mu$ | $\sigma^2$ |

**Key relations:** Binomial = sum of Bernoullis; $\text{Bin}(n,p)\approx\text{Poisson}(np)$ for large $n$, small $p$; geometric and exponential are memoryless, $P(X>s+t\mid X>s)=P(X>t)$; $Z=(X-\mu)/\sigma\sim N(0,1)$; empirical rule $68$, $95$, $99.7\%$ for $\pm1,2,3\sigma$.

**Exam decision rules:** (1) find $k$ by normalization; (2) probabilities of intervals are CDF differences; (3) for discrete variables watch $<$ versus $\le$ and use $F(b)-F(a^-)$ for a closed interval $[a,b]$; (4) never read a density value as a probability; (5) a quantile of a discrete variable uses "smallest $x$ with $F\ge q$"; (6) use the CDF when a variable is mixed.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 1 (events, conditional probability, independence); integration and series.

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 3, expectation, variance and moments | summarizes a distribution by numbers computed from the PMF or PDF |
| Topic 4, functions of random variables | the distribution of $Y=g(X)$ via the CDF method, which generalizes inverse-transform sampling |
| Topic 5, multiple random variables | joint PMF, PDF and CDF |
| Topic 6, inequalities and convergence | tail probabilities $P(X\ge a)$ and the normal limit |
| Topics 7 to 9, estimation | likelihood is a PMF or PDF viewed as a function of its parameters |
| EAI 6103 | softmax outputs are PMFs; generative models learn densities; sampling relies on inverse transforms and their generalizations |

**Suggested reading (established textbooks).**

- S. Ross, *A First Course in Probability* (random variables, Chapters 4 and 5).
- D. P. Bertsekas and J. N. Tsitsiklis, *Introduction to Probability* (Chapters 2 and 3).
- L. Wasserman, *All of Statistics* (Chapters 2 and 3, CDFs and standard distributions).
- L. Devroye, *Non-Uniform Random Variate Generation* (inverse-transform and other sampling methods, supplementary).
