# Random Variables

*EMC 5103 – Probability and Statistics*

> **Intuition:** A random variable is a rule that turns the outcome of a random experiment into a number, so that we can add, average and plot uncertain quantities instead of describing them in words. Once outcomes are numbers, a single function (the probability mass function, density or cumulative distribution function) tells us how the probability is spread over the number line, and every question about the variable is answered from that spread.

---

## 2.1 Definition of a Random Variable

**Definition.** Given a random experiment with sample space $S$, a **random variable** (r.v.) is a function

$$X:S\longrightarrow\mathbb{R},\qquad \omega\mapsto X(\omega),$$

that assigns a real number to every outcome $\omega\in S$ (formally, one for which $\{\omega:X(\omega)\le x\}$ is an event for every real $x$, so that its probability is defined). By convention random variables are written with capital letters ($X,Y$) and their observed values with lower-case letters ($x,y$).

**Why it is useful.** The map $X$ lets us talk about events on the real line. For any set $B\subseteq\mathbb{R}$,

$$P(X\in B)=P\big(\{\omega\in S: X(\omega)\in B\}\big),$$

so probability on $S$ is *transferred* to a distribution on $\mathbb{R}$, called the **distribution of $X$**. After this transfer we no longer need the underlying experiment.

*Example (two coin tosses).* $S=\{HH,HT,TH,TT\}$ (each with probability $\frac14$) and $X=$ number of heads. Then $X(HH)=2$, $X(HT)=X(TH)=1$, $X(TT)=0$, and the event $\{X=1\}=\{HT,TH\}$ has probability $\frac12$.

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

*Figure 1. $X$ = number of heads maps four outcomes to three real numbers; two outcomes map to $1$, so $P(X=1)=P(HT)+P(TH)=\frac12$. A random variable can be many-to-one.*

Several different random variables can be defined on the same experiment (number of heads, number of tails, indicator that the first toss is heads), each summarizing a different aspect of it.

---

## 2.2 Discrete and Continuous Random Variables

| | **Discrete** | **Continuous** |
|---|---|---|
| Possible values | finite or countably infinite set $\{x_1,x_2,\dots\}$ (the **support**) | an interval or union of intervals of $\mathbb{R}$ |
| Typical sources | counts (defects, arrivals, heads) | measurements (time, length, voltage) |
| Probability at a point | $P(X=x)$ may be positive | $P(X=x)=0$ for every $x$ |
| Described by | probability mass function (PMF) | probability density function (PDF) |
| Probability of a set | sum over points | integral over the set |
| CDF | staircase with jumps | continuous function |

A **mixed** random variable has both a discrete part and a continuous part (for example, a clipped measurement such as $\min(Y,1)$ with a positive probability exactly at $1$; see Solved Question 3). Every random variable has a CDF whether or not it has a PMF or PDF, so the CDF is the universal description.

---

## 2.3 Probability Mass Function (PMF)

**Definition.** For a discrete r.v. $X$ the **PMF** is $p_X(x)=P(X=x)$.

**Properties.**

1. $p_X(x)\ge0$ for all $x$, and $p_X(x)>0$ only on the support $\{x_1,x_2,\dots\}$.
2. $\sum_ip_X(x_i)=1$ (the events $\{X=x_i\}$ partition $S$).
3. For any set $B$: $P(X\in B)=\sum_{x_i\in B}p_X(x_i)$.

**Calculation recipe.** (i) Find the support; (ii) for each value $x$, add the probabilities of all outcomes that map to $x$; (iii) check that the probabilities sum to $1$.

*Example (sum of two fair dice).* Let $X$ be the sum. There are $36$ equally likely outcomes, and $x$ occurs in $6-\lvert x-7\rvert$ of them:

| $x$ | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| $36\,p_X(x)$ | 1 | 2 | 3 | 4 | 5 | 6 | 5 | 4 | 3 | 2 | 1 |

So $P(4\le X\le8)=\frac{3+4+5+6+5}{36}=\frac{23}{36}$, and the total is $\frac{36}{36}=1$.

---

## 2.4 Probability Density Function (PDF)

**Definition.** A continuous r.v. $X$ has a **PDF** $f_X$ if for all $a\le b$

$$P(a\le X\le b)=\int_a^bf_X(x)\,dx .$$

**Properties.**

1. **Non-negativity:** $f_X(x)\ge0$ for all $x$.
2. **Normalization:** $\int_{-\infty}^{\infty}f_X(x)\,dx=1$.
3. $P(X=x)=\int_x^xf_X=0$, so endpoints do not matter: $P(a\le X\le b)=P(a<X<b)$.
4. **A density is not a probability.** $f_X(x)$ may exceed $1$; it is probability *per unit length*, since $P(x\le X\le x+\delta)\approx f_X(x)\,\delta$ for small $\delta$. Only areas under the curve are probabilities.

*Example.* Let $f(x)=kx^2$ on $[0,2]$ and $0$ elsewhere. Normalization: $\int_0^2kx^2\,dx=\frac{8k}{3}=1$, so $k=\frac38$. Then $P(0.5\le X\le1.5)=\frac38\int_{0.5}^{1.5}x^2dx=\frac{1.5^3-0.5^3}{8}=0.40625$. The density takes the value $f(2)=1.5>1$ at the right end, which is legitimate.

**Support and scaling.** A uniform density on a short interval, e.g. $f=10$ on $[0,0.1]$, is valid; the *height* is only required to make the *area* equal to $1$.

---

## 2.5 Cumulative Distribution Function (CDF)

**Definition.** For any random variable (discrete, continuous or mixed)

$$F_X(x)=P(X\le x),\qquad x\in\mathbb{R}.$$

### Properties

| Property | Statement | Reason |
|---|---|---|
| Limits | $\lim_{x\to-\infty}F(x)=0$, $\lim_{x\to\infty}F(x)=1$ | $\{X\le x\}$ shrinks to $\varnothing$ or grows to $S$ |
| Non-decreasing | $a<b\Rightarrow F(a)\le F(b)$ | $\{X\le a\}\subseteq\{X\le b\}$ and monotonicity of $P$ |
| Right-continuous | $F(x)=\lim_{h\downarrow0}F(x+h)$ | the event $\{X\le x\}$ includes the endpoint |
| Interval probability | $P(a<X\le b)=F(b)-F(a)$ | $\{X\le b\}=\{X\le a\}\cup\{a<X\le b\}$ disjoint |
| Point probability | $P(X=x)=F(x)-F(x^-)$ (size of the jump at $x$) | difference of the right and left limits |
| Complement | $P(X>x)=1-F(x)$ | complement rule |

Since $0\le F\le1$ and $F$ is non-decreasing, it can only increase, never fall.

### Relation to the PMF and PDF

```mermaid
flowchart LR
    P["PMF p(x)<br/>(discrete)"] -- "F(x) = sum of p(t), t <= x" --> C["CDF F(x)"]
    C -- "p(x) = jump of F at x" --> P
    D["PDF f(x)<br/>(continuous)"] -- "F(x) = integral of f up to x" --> C
    C -- "f(x) = dF/dx where it exists" --> D
```

*Figure 2. The CDF is obtained by accumulating the PMF (summation) or the PDF (integration), and the PMF/PDF is recovered by taking the jump size or the derivative of the CDF.*

- **Discrete:** $F(x)=\sum_{x_i\le x}p(x_i)$, a **staircase**: flat between support points, jumping by $p(x_i)$ at each $x_i$, right-continuous. For the dice sum, $F(6)=\frac{15}{36}=\frac5{12}$, $F(6.9)=\frac5{12}$ (no change between integers), $F(7)=\frac{21}{36}=\frac7{12}$; the jump at $7$ is $\frac16=p(7)$.
- **Continuous:** $F(x)=\int_{-\infty}^xf(t)\,dt$ is continuous (no jumps), and $f(x)=F'(x)$ at points where $F$ is differentiable. For the example $f=\frac38x^2$: $F(x)=0$ ($x<0$), $x^3/8$ ($0\le x\le2$), $1$ ($x>2$).
- **Mixed:** both a continuous rise and jumps.

For a discrete r.v. be careful with the inequality type: $P(X<x)=F(x^-)$ differs from $P(X\le x)=F(x)$ by $p(x)$, whereas for a continuous r.v. the two are equal.

---

## 2.6 Quantiles and the Median

**Definition.** For $0<q<1$ the **$q$-quantile** (the $100q$-th percentile) is the smallest value at which the CDF reaches $q$:

$$x_q=F^{-1}(q)=\inf\{x:\ F(x)\ge q\}.$$

- For a continuous r.v. with strictly increasing CDF this is the unique solution of $F(x_q)=q$.
- For a discrete r.v. it is the first support point with $F(x)\ge q$ (the CDF jumps over the level $q$, so equality may be impossible).
- The **median** is $x_{0.5}$: half the probability lies at or below it. The **quartiles** are $x_{0.25},x_{0.5},x_{0.75}$.

*Examples.* Dice sum: $F(4)=\frac16<0.25\le F(5)=\frac5{18}$, so $x_{0.25}=5$; $F(6)=\frac5{12}<0.5\le F(7)=\frac7{12}$, so the median is $7$. For $f=\frac38x^2$, $F(x)=x^3/8=\frac12$ gives median $4^{1/3}=1.587$ (above the midpoint $1$ of the support, because the density is larger near $2$).

**Inverse-transform sampling.** *Theorem:* if $U\sim\text{Uniform}(0,1)$ and $F$ is a CDF, then $X=F^{-1}(U)$ has CDF $F$. *Proof:* $P(X\le x)=P(F^{-1}(U)\le x)=P(U\le F(x))=F(x)$. This is how computers generate samples from a given distribution, and it connects quantiles to simulation: for $F=x^3/8$ solve $u=x^3/8$ to get $X=2U^{1/3}$.

---

## 2.7 Common Distributions as Supporting Examples

*These standard families illustrate the general concepts above; the general definitions in Sections 2.1 to 2.6 are the required material, and the means and variances listed here are derived in Topic 3.*

| Distribution | Type, support | PMF / PDF | CDF | Mean | Variance |
|---|---|---|---|---|---|
| **Bernoulli**($p$) | discrete, $\{0,1\}$ | $p^x(1-p)^{1-x}$ | $0,\ 1-p,\ 1$ | $p$ | $p(1-p)$ |
| **Binomial**($n,p$) | discrete, $\{0,\dots,n\}$ | $\binom nk p^k(1-p)^{n-k}$ | sum of PMF | $np$ | $np(1-p)$ |
| **Geometric**($p$) | discrete, $\{1,2,\dots\}$ | $(1-p)^{k-1}p$ | $1-(1-p)^k$ | $1/p$ | $(1-p)/p^2$ |
| **Poisson**($\lambda$) | discrete, $\{0,1,\dots\}$ | $e^{-\lambda}\lambda^k/k!$ | sum of PMF | $\lambda$ | $\lambda$ |
| **Uniform**($a,b$) | continuous, $[a,b]$ | $\dfrac1{b-a}$ | $\dfrac{x-a}{b-a}$ | $\dfrac{a+b}2$ | $\dfrac{(b-a)^2}{12}$ |
| **Exponential**($\lambda$) | continuous, $[0,\infty)$ | $\lambda e^{-\lambda x}$ | $1-e^{-\lambda x}$ | $1/\lambda$ | $1/\lambda^2$ |
| **Normal**($\mu,\sigma^2$) | continuous, $\mathbb{R}$ | $\dfrac1{\sigma\sqrt{2\pi}}e^{-(x-\mu)^2/(2\sigma^2)}$ | $\Phi\!\big(\frac{x-\mu}\sigma\big)$ | $\mu$ | $\sigma^2$ |

**What each models.**

- **Bernoulli:** one trial with success probability $p$. **Binomial:** number of successes in $n$ independent Bernoulli trials (the sum of $n$ Bernoulli variables). **Geometric:** number of trials up to and including the first success.
- **Poisson:** number of events in a fixed interval when events occur independently at an average rate $\lambda$ (arrivals, typos, defects).
- **Uniform:** all values in an interval equally likely. **Exponential:** waiting time until the next event of a Poisson process. **Normal:** sums of many small effects; the standard model of measurement error.

**Key relations.**

- *Poisson as a limit of the binomial.* Let $p=\lambda/n$. Then $\binom nk p^k(1-p)^{n-k}=\frac{n(n-1)\cdots(n-k+1)}{n^k}\cdot\frac{\lambda^k}{k!}\cdot(1-\frac\lambda n)^{n}(1-\frac\lambda n)^{-k}\to1\cdot\frac{\lambda^k}{k!}\cdot e^{-\lambda}\cdot1$ as $n\to\infty$. So for large $n$ and small $p$, $\text{Bin}(n,p)\approx\text{Poisson}(np)$: for $n=100$, $p=0.02$, $P(X=2)=0.2734$ exactly versus $0.2707$ from Poisson(2).
- *Memorylessness.* For the exponential, $P(X>s+t\mid X>s)=\dfrac{e^{-\lambda(s+t)}}{e^{-\lambda s}}=e^{-\lambda t}=P(X>t)$: the past does not matter. The geometric is its discrete analogue: $P(X>s+t\mid X>s)=(1-p)^t$.
- *Standardization.* If $X\sim N(\mu,\sigma^2)$ then $Z=(X-\mu)/\sigma\sim N(0,1)$ and $P(X\le x)=\Phi\big(\frac{x-\mu}{\sigma}\big)$, where $\Phi$ is the standard-normal CDF, tabulated, with $\Phi(-z)=1-\Phi(z)$. **Empirical rule:** $P(\lvert Z\rvert<1)=0.683$, $P(\lvert Z\rvert<2)=0.954$, $P(\lvert Z\rvert<3)=0.997$, and $P(\lvert Z\rvert<1.96)=0.95$.

**Numerical illustrations.** $\text{Bin}(10,0.3)$: $P(X=3)=\binom{10}3(0.3)^3(0.7)^7=0.2668$. $\text{Poisson}(2)$: $P(X\le2)=e^{-2}(1+2+2)=0.6767$. $\text{Exp}(0.5)$: $P(X>2)=e^{-1}=0.3679$. $N(100,15^2)$: $P(85<X<130)=\Phi(2)-\Phi(-1)=0.9772-0.1587=0.8186$.

```mermaid
flowchart LR
    BE["Bernoulli(p)"] -- "sum of n independent" --> BI["Binomial(n, p)"]
    BI -- "n large, p small,<br/>lambda = np" --> PO["Poisson(lambda)"]
    PO -. "waiting time between events" .-> EX["Exponential(lambda)"]
    BE -. "trials until first success" .-> GE["Geometric(p)"]
    GE -. "continuous analogue" .-> EX
    BI -- "n large (CLT, Topic 6)" --> NO["Normal"]
```

*Figure 3. Relationships among the standard distributions (solid: derivable limits or sums; dotted: modelling analogies).*

### Required concepts versus examples

| Required general concepts | Supporting examples only |
|---|---|
| random variable as a function; discrete vs continuous | specific families in Section 2.7 |
| PMF, PDF, CDF definitions, properties and relations | formulas for means and variances (Topic 3) |
| quantiles, median, jumps, continuity | tables of $\Phi$, Poisson limit, memorylessness |

---

## Worked Example: A Continuous Random Variable from Density to Samples

**Problem.** The error $X$ of a measuring instrument (in suitable units) has density $f(x)=kx^2$ for $0\le x\le2$ and $f(x)=0$ otherwise. (a) Find $k$. (b) Find the CDF. (c) Compute $P(0.5<X<1.5)$ and $P(X>1.8)$. (d) Find the median and the 90th percentile. (e) Describe how to generate random values of $X$ from a uniform random number generator, and verify by simulation. (f) Compute $P(X\le1)$ by both the CDF and the density at a point, and state $P(X=1)$.

**Given.** $f(x)=kx^2$ on $[0,2]$, zero elsewhere.

**Approach.** Normalization fixes $k$; integrate the density to get the CDF; read probabilities as differences of the CDF; solve $F(x)=q$ for quantiles; invert the CDF for sampling.

**(a) Normalization.** $1=\int_0^2kx^2dx=k\cdot\frac{x^3}3\Big|_0^2=\frac{8k}3$, so $k=\dfrac38$. Non-negativity holds since $k>0$.

**(b) CDF.** For $0\le x\le2$: $F(x)=\int_0^x\frac38t^2dt=\frac{x^3}8$. So
$$F(x)=\begin{cases}0,&x<0\\ x^3/8,&0\le x\le2\\ 1,&x>2.\end{cases}$$
It is continuous, increasing from $0$ to $1$, and $F'(x)=\frac38x^2=f(x)$ as required.

**(c) Probabilities.** $P(0.5<X<1.5)=F(1.5)-F(0.5)=\frac{3.375-0.125}{8}=\frac{3.25}8=0.40625$. $P(X>1.8)=1-F(1.8)=1-\frac{5.832}8=1-0.729=0.271$.

**(d) Quantiles.** Median: $\frac{x^3}8=0.5\Rightarrow x^3=4\Rightarrow x=4^{1/3}=1.587$. $90$th percentile: $x^3=7.2\Rightarrow x=7.2^{1/3}=1.931$. The median lies far above the support's midpoint $1$ because the density piles up near $2$.

**(e) Inverse-transform sampling.** Solve $u=F(x)=x^3/8$ for $x$: $X=2U^{1/3}$ with $U\sim\text{Uniform}(0,1)$ has CDF $F$, since $P(2U^{1/3}\le x)=P(U\le x^3/8)=x^3/8$. Simulation with $200{,}000$ draws gives a sample median $1.585$ (theory $1.587$) and $P(X\le1)\approx0.126$ (theory $0.125$).

**(f) Single point.** $P(X\le1)=F(1)=\frac18=0.125$. The density at the point is $f(1)=\frac38=0.375$, which is *not* a probability; $P(X=1)=0$ although $1$ is a possible value, and $P(0.99\le X\le1.01)\approx f(1)(0.02)=0.0075$.

**Interpretation.** The CDF is the single object from which every probability, quantile and simulation procedure above follows. Normalization is the only constraint needed to determine the unknown constant.

**Complexity.** Evaluating $F$ is $O(1)$; sampling costs $O(1)$ per draw (one uniform and a cube root); the numerical integration check below costs $O(m)$ for $m$ cells.

```python
import numpy as np

f = lambda x: 3 * x**2 / 8            # pdf on [0, 2]
F = lambda x: x**3 / 8                # cdf on [0, 2]

# 1. normalization: midpoint rule with 100000 cells
m = 100_000
x = (np.arange(m) + 0.5) * (2 / m)
print(round(float((f(x) * 2 / m).sum()), 6))      # 1.0

print(F(1.5) - F(0.5))                            # 0.40625
print(round(4 ** (1 / 3), 4), round(7.2 ** (1 / 3), 4))

# 2. inverse-transform sampling: X = F^{-1}(U) = 2 U^(1/3)
rng = np.random.default_rng(0)
u = rng.random(200_000)
s = 2 * u ** (1 / 3)
print(round(float(np.median(s)), 3), round(float(s.mean()), 3))
print(round(float((s <= 1).mean()), 3), F(1.0))   # 0.126 vs 0.125
```

*Output:*

```text
1.0
0.40625
1.5874 1.931
1.585 1.499
0.126 0.125
```

(The simulated mean $1.499$ matches the theoretical mean $\int_0^2x\cdot\frac38x^2dx=1.5$, derived in Topic 3.) Edge cases: a CDF with flat regions has a non-unique inverse, which is why the quantile is defined with an infimum; $F^{-1}(0)$ and $F^{-1}(1)$ may be $\mp\infty$.

---

## Common Mistakes

> **Watch Out:** Treating the PDF value as a probability. $f(x)$ can be larger than $1$ (e.g. $f=1.5$ above, or a uniform on $[0,0.1]$ with height $10$) and $P(X=x)=0$ for continuous $X$. Probabilities come only from areas: $\int_a^bf$. Likewise, "impossible" and "probability $0$" are different for continuous variables.

> **Watch Out:** Forgetting that the CDF of a discrete variable is a right-continuous staircase and mixing up $<$ with $\le$. $P(X\le x)=F(x)$ but $P(X<x)=F(x^-)=F(x)-p(x)$, and $P(a<X\le b)=F(b)-F(a)$ excludes $a$. For a discrete variable, $P(3\le X\le8)=F(8)-F(2)$, not $F(8)-F(3)$. The inequality type is irrelevant only for continuous variables.

> **Watch Out:** Defining the median or a quantile as "the value with $F(x)=q$". For a discrete variable such a value may not exist (the CDF jumps over $q$); use the smallest $x$ with $F(x)\ge q$. Also confusing a PMF/PDF with a CDF: the PMF sums to $1$ over the support, whereas the CDF *rises* to $1$; a normalization check applies to the PMF/PDF, not to $F$.

---

## Solved Practice Questions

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

(c) The jump gives $P(X=1)=F(1)-F(1^-)=1-(1-e^{-1})=e^{-1}=0.3679$ (this equals $P(Y\ge1)$). $P(X<1)=F(1^-)=0.6321$. $P(0.5<X\le1)=F(1)-F(0.5)=1-(1-e^{-0.5})=e^{-0.5}=0.6065$. Median: solve $1-e^{-x}=0.5$ to get $x=\ln2=0.693$, which is less than $1$, so it lies in the continuous part. Check that the total probability is $1$: $0.6321+0.3679=1$. A single PDF could not describe this variable, but the CDF can, which is why the CDF is the universal description.

---

## Unsolved Practice Set

1. Prove that every CDF satisfies $P(a<X\le b)=F(b)-F(a)$ and $P(X=x)=F(x)-F(x^-)$. Then show that if $U$ is uniform on $(0,1)$ and $F$ is a continuous, strictly increasing CDF, $X=F^{-1}(U)$ has CDF $F$, and use this to give a formula for generating an $\text{Exp}(\lambda)$ sample from $U$.

2. A discrete random variable has PMF $p(x)=c\,(5-x)$ for $x=1,2,3,4$ and $0$ otherwise. (a) Find $c$. (b) Sketch or tabulate the CDF and give $F(2.5)$. (c) Find $P(X\ge2)$, the median, and the 75th percentile. (d) A continuous random variable has density $g(x)=\frac{2}{9}x$ on $[0,3]$ and $0$ otherwise: verify that $g$ is a valid density, find its CDF, and compute $P(1<X<2)$ and the median.

3. Calls reach a help desk as a Poisson process with an average of $4$ calls per hour. (a) Find the probability of exactly $6$ calls in an hour and of at most $2$ calls in half an hour. (b) The time between calls is exponential; find the probability that the next call arrives more than $30$ minutes from now, and the probability that it arrives after $45$ minutes given that no call arrived in the last $15$ minutes. (c) Explain, using the relationship between the two distributions, why the answers to (b) agree with a Poisson count of zero calls, and comment on whether the memoryless property is realistic for human behaviour.

---

## One-Page Revision Sheet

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

**Key relations:** Binomial = sum of Bernoullis; $\text{Bin}(n,p)\approx\text{Poisson}(np)$ for large $n$, small $p$; geometric and exponential are memoryless, $P(X>s+t\mid X>s)=P(X>t)$; $Z=(X-\mu)/\sigma\sim N(0,1)$; empirical rule $68$–$95$–$99.7\%$ for $\pm1,2,3\sigma$.

**Exam decision rules:** (1) find $k$ by normalization; (2) probabilities of intervals are CDF differences; (3) for discrete variables watch $<$ versus $\le$ and use $F(b)-F(a^-)$ for a closed interval $[a,b]$; (4) never read a density value as a probability; (5) a quantile of a discrete variable uses "smallest $x$ with $F\ge q$"; (6) use the CDF when a variable is mixed.
