# Functions of Random Variables

*EMC 5103 – Probability and Statistics*

> **Intuition:** If you know how a quantity $X$ behaves randomly (say, a temperature in Celsius), you automatically know how anything computed from it behaves (the same temperature in Fahrenheit, or its square). The only work is bookkeeping: every outcome of $X$ is *pushed through* the function, and the probability that sat on $x$ now sits on $g(x)$. Where the function stretches the axis the probability thins out, where it squeezes the axis the probability piles up, and where two different inputs land on the same output their probabilities add.

## 1. The Problem

Let $X$ be a random variable with a known distribution and let $g:\mathbb{R}\to\mathbb{R}$ be a function. Then

$$Y = g(X)$$

is again a random variable (for every reasonable $g$; precisely, $g$ must be Borel measurable). The question of this topic is:

> Given the distribution of $X$ (PMF, PDF or CDF) and the rule $g$, find the distribution of $Y$.

Why this matters: measurement units change, models apply nonlinear functions to noisy inputs (squared error, $\log$-likelihood, sigmoid), and random number generators build complicated distributions from simple ones.

Notation used throughout:

- $p_X, f_X, F_X$: PMF, PDF and CDF of $X$; $p_Y, f_Y, F_Y$ likewise for $Y$.
- $S_X$: the **support** of $X$ (where $p_X$ or $f_X$ is positive); $S_Y = g(S_X)$ is the support of $Y$.
- $g^{-1}$ or $h$: inverse of $g$ when it exists.

### Which method to use

```mermaid
flowchart TD
    A["Given X and Y = g(X)"] --> B{"X discrete?"}
    B -- yes --> C["Sum p_X(x) over all x with g(x) = y"]
    B -- no --> D{"g strictly monotone<br/>and differentiable?"}
    D -- yes --> E["PDF formula:<br/>f_Y(y) = f_X(h(y)) |h'(y)|"]
    D -- no --> F{"Easy to list all<br/>roots of g(x) = y?"}
    F -- yes --> G["Branch sum:<br/>f_X(x_k) / |g'(x_k)| over roots x_k"]
    F -- no --> H["CDF method:<br/>F_Y(y) = P(g(X) <= y), then differentiate"]
```

The **CDF method** always works and is the safest default. The PDF formulas are shortcuts derived from it.

## 2. Discrete Case

If $X$ is discrete, $Y=g(X)$ is discrete and no calculus is needed. The event $\{Y=y\}$ is exactly the event that $X$ lands on *any* $x$ that $g$ sends to $y$:

$$p_Y(y) = P(g(X)=y) = \sum_{x:\; g(x)=y} p_X(x)$$

Here $p_X(x)$ is the PMF of $X$ and the sum runs over the **preimage** $g^{-1}(\{y\})$. If $g$ is one-to-one the sum has one term and $p_Y(g(x)) = p_X(x)$: the probabilities are merely relabelled.

**Example.** $X$ uniform on $\{-2,-1,0,1,2\}$ (each $1/5$) and $Y=X^2$.

| $y$ | preimage $\{x: x^2=y\}$ | $p_Y(y)$ |
|---|---|---|
| 0 | $\{0\}$ | $1/5$ |
| 1 | $\{-1, 1\}$ | $2/5$ |
| 4 | $\{-2, 2\}$ | $2/5$ |

Although $X$ was uniform, $Y$ is not: squaring merges $\pm x$.

```python
from fractions import Fraction as Fr

px = {x: Fr(1, 5) for x in range(-2, 3)}
py = {}
for x, p in px.items():
    # add the mass of every x that maps to the same y
    py[x * x] = py.get(x * x, 0) + p
print(py)
# {4: Fraction(2, 5), 1: Fraction(2, 5), 0: Fraction(1, 5)}
```

Complexity: one pass over the support, $O(|S_X|)$ time and space.

## 3. The CDF Method (Continuous Case)

### Idea

A CDF is a probability, $F_Y(y)=P(Y\le y)$. Replace $Y$ by $g(X)$ and **translate the event into a statement about $X$**:

$$F_Y(y) = P(g(X)\le y) = P\big(X \in \{x : g(x)\le y\}\big)$$

Evaluate that probability with $f_X$ or $F_X$, then differentiate to get the density:

$$f_Y(y) = \frac{d}{dy}F_Y(y)$$

### Procedure

1. Find the support $S_Y=g(S_X)$ of $Y$. Outside it $F_Y$ is $0$ or $1$.
2. For $y\in S_Y$, solve the inequality $g(x)\le y$ for $x$ (draw the graph of $g$ if unsure).
3. Write $F_Y(y)$ as an integral or as a combination of values of $F_X$.
4. Differentiate with respect to $y$ (chain rule).
5. Check that $f_Y\ge 0$ and $\int f_Y = 1$.

### Why it is the most general method

It needs neither monotonicity nor differentiability of $g$. It also works for mixed outcomes, for example $Y=\max(X,0)$, where $Y$ has an atom at $0$ and a density above $0$.

## 4. PDF Method for One-to-One Transformations

### Statement

Let $X$ be continuous with density $f_X$ and let $g$ be **strictly monotone and differentiable** on $S_X$, with inverse $h=g^{-1}$ (so $x=h(y)$). Then for $y\in g(S_X)$

$$\boxed{f_Y(y) = f_X\big(h(y)\big)\,\left|\frac{dh(y)}{dy}\right|}$$

and $f_Y(y)=0$ elsewhere.

### Derivation

*Case 1: $g$ increasing.* Then $g(x)\le y \iff x\le h(y)$, and $h$ is increasing so $h'(y)>0$:

$$F_Y(y) = P(X\le h(y)) = F_X(h(y)) \;\Rightarrow\; f_Y(y) = f_X(h(y))\,h'(y).$$

*Case 2: $g$ decreasing.* Then $g(x)\le y \iff x\ge h(y)$, and $h$ is decreasing so $h'(y)<0$:

$$F_Y(y) = P(X\ge h(y)) = 1-F_X(h(y)) \;\Rightarrow\; f_Y(y) = -f_X(h(y))\,h'(y) = f_X(h(y))\,|h'(y)|.$$

The absolute value merges both cases. (We used $F_X$ continuous, so $P(X\ge a)=1-F_X(a)$.)

### Interpretation: the stretching factor

Probability in a tiny interval is conserved: $f_Y(y)\,|dy| = f_X(x)\,|dx|$. Hence $f_Y = f_X\,|dx/dy|$. If $g$ stretches the axis ($|dy/dx|>1$), then $|dx/dy|<1$ and the density thins out; if $g$ compresses the axis, the density rises. Equivalently,

$$f_Y(y)=\frac{f_X(x)}{|g'(x)|}\Big|_{x=h(y)}.$$

### Linear transformation (most used special case)

For $Y=aX+b$ with $a\ne0$: $h(y)=(y-b)/a$, $|h'|=1/|a|$, so

$$f_Y(y)=\frac{1}{|a|}\,f_X\!\left(\frac{y-b}{a}\right),\qquad E[Y]=aE[X]+b,\quad \mathrm{Var}[Y]=a^2\mathrm{Var}[X].$$

Consequence: if $X\sim N(\mu,\sigma^2)$ then $aX+b\sim N(a\mu+b,\,a^2\sigma^2)$. Standardisation $Z=(X-\mu)/\sigma\sim N(0,1)$ is the case $a=1/\sigma$, $b=-\mu/\sigma$.

### Worked mini-examples

| $X$ | $Y=g(X)$ | $h(y)$, $\lvert h'\rvert$ | Result |
|---|---|---|---|
| $U(0,1)$ | $a+(b-a)X$ | $(y-a)/(b-a)$, $1/(b-a)$ | $U(a,b)$ |
| $\mathrm{Exp}(\lambda)$ | $cX$, $c>0$ | $y/c$, $1/c$ | $\mathrm{Exp}(\lambda/c)$ |
| $N(0,1)$ | $e^{X}$ | $\ln y$, $1/y$ | lognormal: $f_Y=\varphi(\ln y)/y$, $y>0$ |
| $U(0,1)$ | $-\ln(X)/\lambda$ | $e^{-\lambda y}$, $\lambda e^{-\lambda y}$ | $\mathrm{Exp}(\lambda)$ |

## 5. Many-to-One Transformations

When $g$ is not monotone (e.g. $X^2$, $|X|$, $\sin X$), several inputs $x$ give the same $y$. Split the domain into pieces on each of which $g$ **is** monotone, find the inverse on each piece, and add the contributions.

Let $x_1(y),x_2(y),\dots,x_m(y)$ be all the solutions of $g(x)=y$ (the **inverse branches**), with $g'(x_k)\neq 0$. Then

$$\boxed{f_Y(y)=\sum_{k=1}^{m} f_X\big(x_k(y)\big)\,\left|\frac{dx_k(y)}{dy}\right| = \sum_{k=1}^{m}\frac{f_X(x_k)}{|g'(x_k)|}}$$

This is the continuous version of the discrete rule "add the masses of all preimages".

Key point: the number of branches can **change with $y$**, because a branch only counts if $x_k(y)$ lies in the support of $X$. Always check which branches are inside $S_X$ for each range of $y$.

```mermaid
flowchart LR
    Y["observed y"] --> P["x1 = +sqrt(y)"]
    Y --> N["x2 = -sqrt(y)"]
    P --> S["f_X(x1)/(2 sqrt(y))"]
    N --> T["f_X(x2)/(2 sqrt(y))"]
    S --> R["f_Y(y) = sum of both"]
    T --> R
```

The diagram shows $Y=X^2$: each $y>0$ has two preimages $\pm\sqrt y$ with $|g'|=2\sqrt y$; both contributions are added.

## 6. Sums of Independent Random Variables

### Discrete convolution

Let $X,Y$ be independent integer-valued and $Z=X+Y$. The event $\{Z=z\}$ is the union over $x$ of the disjoint events $\{X=x,\,Y=z-x\}$, so by independence

$$p_Z(z)=\sum_{x}p_X(x)\,p_Y(z-x).$$

### Continuous convolution

For independent continuous $X,Y$, the CDF method gives $F_Z(z)=\iint_{x+y\le z}f_X(x)f_Y(y)\,dy\,dx=\int f_X(x)F_Y(z-x)\,dx$. Differentiating in $z$:

$$f_Z(z)=\int_{-\infty}^{\infty}f_X(x)\,f_Y(z-x)\,dx=(f_X * f_Y)(z).$$

The limits shrink to the region where **both** $f_X(x)>0$ and $f_Y(z-x)>0$. Forgetting this is the commonest error in convolution problems.

### Standard results (all follow by convolution)

| Independent summands | Sum |
|---|---|
| $\mathrm{Bin}(n_1,p)$, $\mathrm{Bin}(n_2,p)$ | $\mathrm{Bin}(n_1+n_2,p)$ |
| $\mathrm{Poisson}(\lambda_1)$, $\mathrm{Poisson}(\lambda_2)$ | $\mathrm{Poisson}(\lambda_1+\lambda_2)$ |
| $N(\mu_1,\sigma_1^2)$, $N(\mu_2,\sigma_2^2)$ | $N(\mu_1+\mu_2,\ \sigma_1^2+\sigma_2^2)$ |
| $\mathrm{Exp}(\lambda)$ twice (iid) | $\mathrm{Gamma}(2,\lambda)$, $f=\lambda^2 z e^{-\lambda z}$ |
| $U(0,1)$ twice (iid) | triangular on $(0,2)$ |

Sums of independent variables are the reason the **moment generating function** is useful: $M_{X+Y}(t)=M_X(t)M_Y(t)$ turns convolution into multiplication (Topic 3).

```python
from fractions import Fraction as Fr
from itertools import product
from math import exp, factorial

# two fair dice: p_Z(z) = sum_x p_X(x) p_Y(z - x)
die = {k: Fr(1, 6) for k in range(1, 7)}
conv = {}
for a, b in product(die, die):
    conv[a + b] = conv.get(a + b, 0) + die[a] * die[b]
print(conv[2], conv[7], conv[12])        # 1/36 1/6 1/36

# Poisson(2) + Poisson(3) at z = 4 vs Poisson(5) at 4
P = lambda k, lam: exp(-lam) * lam**k / factorial(k)
via_conv = sum(P(k, 2) * P(4 - k, 3) for k in range(5))
print(round(via_conv, 6), round(P(4, 5), 6))   # 0.175467 0.175467
```

Complexity: discrete convolution of supports of sizes $m$ and $n$ costs $O(mn)$ directly.

## 7. Several Random Variables and the Jacobian Method *(Supplementary)*

This section extends the one-variable formula to vectors. It is supplementary depth, but the idea is a direct generalisation.

### Statement

Let $(X_1,X_2)$ have joint density $f_{X_1,X_2}$ and let $(U,V)=(g_1(X_1,X_2),\,g_2(X_1,X_2))$ be a one-to-one differentiable map with inverse $x_1=x_1(u,v)$, $x_2=x_2(u,v)$. Then

$$f_{U,V}(u,v)=f_{X_1,X_2}\big(x_1(u,v),x_2(u,v)\big)\;\big|\det J\big|,\qquad J=\begin{pmatrix}\dfrac{\partial x_1}{\partial u}&\dfrac{\partial x_1}{\partial v}\\[2mm]\dfrac{\partial x_2}{\partial u}&\dfrac{\partial x_2}{\partial v}\end{pmatrix}.$$

$J$ is the Jacobian matrix of the **inverse** map. $|\det J|$ is the factor by which area is scaled when passing from $(u,v)$ to $(x_1,x_2)$; it replaces $|h'(y)|$ of the one-variable case.

### Procedure to get a marginal of one function of two variables

1. Introduce an auxiliary variable (e.g. $V=X_1$ or $V=X_1/(X_1+X_2)$) so the map is two-to-two.
2. Invert, compute $|\det J|$, substitute into the joint density.
3. Integrate (or sum) out the auxiliary variable to get the marginal of $U$.

### Example: Exponential pair

$X,Y$ iid $\mathrm{Exp}(1)$ so $f_{X,Y}=e^{-(x+y)}$ for $x,y>0$. Let $U=X+Y$, $V=X/(X+Y)$.

- Inverse: $x=uv$, $y=u(1-v)$, with $u>0$, $0<v<1$.
- Jacobian: $\dfrac{\partial x}{\partial u}=v,\ \dfrac{\partial x}{\partial v}=u,\ \dfrac{\partial y}{\partial u}=1-v,\ \dfrac{\partial y}{\partial v}=-u$, so $\det J=-uv-u(1-v)=-u$ and $|\det J|=u$.
- Joint density: $f_{U,V}(u,v)=e^{-u}\cdot u$, for $u>0$, $0<v<1$.

This factorises as $\big(ue^{-u}\big)\cdot 1$: $U\sim\mathrm{Gamma}(2,1)$, $V\sim U(0,1)$, and **$U,V$ are independent**.

```python
import numpy as np

rng = np.random.default_rng(0)
a = rng.exponential(1, 1_000_000)   # X ~ Exp(1)
b = rng.exponential(1, 1_000_000)   # Y ~ Exp(1), independent
U, V = a + b, a / (a + b)
print(round(float(U.mean()), 2), round(float(U.var()), 2))
# 2.0 2.0     (Gamma(2,1): mean 2, variance 2)
print(round(float(V.mean()), 3), round(float(V.var()), 3))
# 0.5 0.083   (U(0,1): mean 1/2, variance 1/12)
print(round(float(np.corrcoef(U, V**2)[0, 1]), 3))
# 0.002       (about 0: independence)
```

### Links to machine learning *(Supplementary)*

| Idea here | Where it appears |
|---|---|
| Linear map $Z=\mu+\sigma\varepsilon$ of a standard normal | **Reparameterisation trick** in VAEs (EAI 6103, Module 4) |
| $-\ln(U)/\lambda\sim\mathrm{Exp}(\lambda)$ | **Inverse-transform sampling** (Topic 2) |
| $f_Y(y)=f_X(h(y))\,\lvert\det J_h\rvert$ | **Normalising flows**: log-density uses $\log\lvert\det J\rvert$ |

## Worked Example

**Problem.** Let $X\sim N(0,1)$ with density $\varphi(x)=\dfrac{1}{\sqrt{2\pi}}e^{-x^2/2}$ and CDF $\Phi$.

(a) Find the distribution of $W=2X+3$.

(b) Find the density of $Y=X^2$, identify it, and verify it by computing $P(Y\le 1)$, $E[Y]$ and $\mathrm{Var}[Y]$.

**Given.** $X$ standard normal; $g_1(x)=2x+3$ (monotone), $g_2(x)=x^2$ (not monotone).

**Approach.** (a) one-to-one PDF formula. (b) CDF method, then cross-check with the branch-sum formula.

**Solution (a).** $g_1$ is strictly increasing with inverse $h(w)=(w-3)/2$, so $|h'(w)|=1/2$.

$$f_W(w)=\varphi\!\left(\frac{w-3}{2}\right)\cdot\frac12=\frac{1}{2\sqrt{2\pi}}\exp\!\left(-\frac{(w-3)^2}{2\cdot 4}\right).$$

This is the $N(3,\,2^2)$ density: $W\sim N(3,4)$, matching $E[W]=2\cdot0+3$ and $\mathrm{Var}[W]=2^2\cdot1$.

**Solution (b), CDF method.** Support: $Y\ge0$, so $F_Y(y)=0$ for $y\le0$. For $y>0$,

$$F_Y(y)=P(X^2\le y)=P(-\sqrt y\le X\le\sqrt y)=\Phi(\sqrt y)-\Phi(-\sqrt y)=2\Phi(\sqrt y)-1,$$

using $\Phi(-t)=1-\Phi(t)$. Differentiate with the chain rule, $\frac{d}{dy}\sqrt y=\frac{1}{2\sqrt y}$ and $\Phi'=\varphi$:

$$f_Y(y)=2\varphi(\sqrt y)\cdot\frac{1}{2\sqrt y}=\frac{\varphi(\sqrt y)}{\sqrt y}=\frac{1}{\sqrt{2\pi y}}\,e^{-y/2},\qquad y>0.$$

**Cross-check by branch sum.** Roots of $x^2=y$ are $\pm\sqrt y$ with $|g'|=2\sqrt y$:

$$f_Y(y)=\frac{\varphi(\sqrt y)}{2\sqrt y}+\frac{\varphi(-\sqrt y)}{2\sqrt y}=\frac{\varphi(\sqrt y)}{\sqrt y},$$

since $\varphi$ is even. Same answer.

**Identification.** $f_Y(y)=\dfrac{y^{-1/2}e^{-y/2}}{\sqrt{2\pi}}$ is the $\mathrm{Gamma}(\tfrac12,\tfrac12)$ density, i.e. the **chi-square distribution with 1 degree of freedom**. This is why sums of squares of independent standard normals (Topic 6 onwards, inference) are chi-square.

**Verification.**

- $P(Y\le1)=2\Phi(1)-1=2(0.8413)-1=0.6827$.
- $E[Y]=E[X^2]=\mathrm{Var}[X]+(E[X])^2=1$.
- $E[Y^2]=E[X^4]=3$ (fourth moment of the standard normal), so $\mathrm{Var}[Y]=3-1^2=2$.
- Tail: $P(Y>3.8415)=P(|X|>1.96)=0.05$, since $1.96^2=3.8415$.
- Median: $P(|X|\le m)=0.5\Rightarrow m=0.6745$, so the median of $Y$ is $0.6745^2=0.4549$ (below the mean 1: the density is right-skewed).

```python
import numpy as np
from math import erf, sqrt

rng = np.random.default_rng(0)
Phi = lambda v: 0.5 * (1 + erf(v / sqrt(2)))
N = 1_000_000

y = rng.standard_normal(N) ** 2          # Y = X^2
print(round(float(y.mean()), 3), round(float(y.var()), 3))
# 1.001 2.007
print(round(float((y <= 1).mean()), 3), round(Phi(1) - Phi(-1), 3))
# 0.682 0.683
print(round(float((y > 3.8415).mean()), 3))
# 0.05
```

Simulation agrees with theory. Time $O(N)$, space $O(N)$.

**Interpretation.** Even though $X$ is symmetric about 0, squaring folds the negative half onto the positive half and doubles the density there; the $1/\sqrt y$ factor makes $f_Y$ blow up at $0$ because $g'(0)=0$ (the map flattens the axis near $0$, compressing a lot of probability into a short interval).

## Common Mistakes

> **Watch Out:** Forgetting the Jacobian factor $|h'(y)|$. Writing $f_Y(y)=f_X(h(y))$ does not integrate to 1 in general. Test: $Y=2X$ with $X\sim U(0,1)$ must give density $1/2$ on $(0,2)$, not $1$. Also remember the absolute value for decreasing $g$; a negative density is the signal that you dropped it.

> **Watch Out:** Using the one-to-one formula for $Y=X^2$ (or $|X|$, $\sin X$) with a single inverse. One branch gives half the density. Equally, do not blindly add *both* branches when one of $\pm\sqrt y$ lies outside the support of $X$: for $X\sim U(-2,3)$ and $4<y<9$, only $x=+\sqrt y$ survives.

> **Watch Out:** Assuming $E[g(X)]=g(E[X])$ or that a function of a normal is normal. For $X\sim N(0,1)$, $E[X^2]=1\neq(E[X])^2=0$; in general $E[g(X)]=\int g(x)f_X(x)\,dx$ and, for convex $g$, $E[g(X)]\ge g(E[X])$ (Jensen). Only **linear** maps preserve normality. When asked for $E[g(X)]$ alone, integrate against $f_X$; no need to find $f_Y$ first.

## Solved Practice Questions

### Q1 (CDF method, three quick transformations)

Let $X\sim U(0,1)$. (a) Show $Y=-\ln(X)/\lambda$ ($\lambda>0$) is $\mathrm{Exp}(\lambda)$. (b) Find the density of $Y=X^2$. (c) If instead $X\sim N(0,1)$ and $Y=e^X$, find $P(Y\le2)$.

**Solution.**

(a) $Y>0$. For $y>0$: $F_Y(y)=P(-\ln X\le\lambda y)=P(X\ge e^{-\lambda y})=1-e^{-\lambda y}$, because $P(X\ge a)=1-a$ for $a\in(0,1)$. This is the $\mathrm{Exp}(\lambda)$ CDF. (This is inverse-transform sampling: take uniform draws, apply $F^{-1}$.) For $\lambda=2$: $E[Y]=0.5$, $P(Y>1)=e^{-2}=0.1353$ (simulation gives $0.5$ and $0.135$).

(b) $Y\in(0,1)$. $F_Y(y)=P(X^2\le y)=P(X\le\sqrt y)=\sqrt y$ (only $X\ge0$ matters). Hence $f_Y(y)=\dfrac{1}{2\sqrt y}$, $0<y<1$. Check: $\int_0^1\frac{dy}{2\sqrt y}=\sqrt y\,\big|_0^1=1$.

(c) $F_Y(y)=P(e^X\le y)=P(X\le\ln y)=\Phi(\ln y)$ for $y>0$, so $f_Y(y)=\varphi(\ln y)/y$ (lognormal). $P(Y\le2)=\Phi(\ln2)=\Phi(0.6931)=0.7559$.

### Q2 (many-to-one with partial branches)

$X\sim U(-2,3)$ and $Y=X^2$. Find $f_Y$, then $F_Y(1)$, $F_Y(4)$ and $F_Y(6)$.

**Solution.** $f_X=\tfrac15$ on $(-2,3)$. $Y$ takes values in $(0,9)$ (as $x=3$ gives 9). For given $y$ the roots are $\pm\sqrt y$ and $|g'|=2\sqrt y$.

- $0<y<4$: $\sqrt y<2$, so both $\sqrt y$ and $-\sqrt y$ lie in $(-2,3)$:
  $$f_Y(y)=\frac{1/5}{2\sqrt y}+\frac{1/5}{2\sqrt y}=\frac{1}{5\sqrt y}.$$
- $4<y<9$: $-\sqrt y<-2$ is outside the support, only $+\sqrt y\in(2,3)$ counts:
  $$f_Y(y)=\frac{1/5}{2\sqrt y}=\frac{1}{10\sqrt y}.$$

Check: $\int_0^4\frac{dy}{5\sqrt y}=\frac{2\cdot2}{5}=\frac45$ and $\int_4^9\frac{dy}{10\sqrt y}=\frac{2(3-2)}{10}=\frac15$; total $1$.

CDF values:

- $F_Y(1)=P(-1\le X\le1)=\frac25$.
- $F_Y(4)=P(-2\le X\le2)=\frac45$.
- $F_Y(6)=\frac45+\int_4^6\frac{dy}{10\sqrt y}=\frac45+\frac{\sqrt6-2}{5}=\frac{\sqrt6+2}{5}=0.8899$.

Simulation of $10^6$ draws gives $0.400,\ 0.800,\ 0.890$, in agreement:

```python
v = rng.uniform(-2, 3, N) ** 2    # rng, N, sqrt as above
for t, ex in [(1, 2/5), (4, 4/5), (6, (sqrt(6) + 2) / 5)]:
    print(t, round(float((v <= t).mean()), 3), round(ex, 3))
# 1 0.4 0.4 / 4 0.8 0.8 / 6 0.89 0.89
```

*Contrast:* for $X\sim U(-1,1)$, $Y=X^2$ has $f_Y=\frac{1}{2\sqrt y}$ on $(0,1)$, and $|X|\sim U(0,1)$ (two branches, $|g'|=1$, $\tfrac12+\tfrac12=1$).

### Q3 (sums of independent variables)

(a) Two fair dice are rolled; find the PMF of the sum at $2$, $7$ and $12$. (b) $X,Y$ iid $\mathrm{Exp}(\lambda)$; find the density of $Z=X+Y$ and, for $\lambda=2$, $P(Z>1)$. (c) $X,Y$ iid $U(0,1)$; find $P(X+Y\le 0.5)$.

**Solution.**

(a) $p_Z(z)=\sum_x\frac16\cdot\frac16\,\mathbf 1\{1\le z-x\le6\}$: number of valid $x$ over $36$. $z=2$: one pair, $\frac1{36}$; $z=7$: six pairs, $\frac16$; $z=12$: one pair, $\frac1{36}$.

(b) For $z>0$ both densities are positive only when $0<x<z$:
$$f_Z(z)=\int_0^z\lambda e^{-\lambda x}\,\lambda e^{-\lambda(z-x)}\,dx=\lambda^2e^{-\lambda z}\int_0^z dx=\lambda^2ze^{-\lambda z}.$$
This is $\mathrm{Gamma}(2,\lambda)$. For $\lambda=2$,
$$P(Z>1)=\int_1^\infty4ze^{-2z}dz=\Big[-(2z+1)e^{-2z}\Big]_1^\infty=3e^{-2}=0.4060.$$
(Simulation: $0.4065$.)

(c) $f_Z(z)=z$ on $(0,1)$ (convolution limits $0<x<z$), so $P(Z\le0.5)=\int_0^{0.5}z\,dz=0.125$. Geometrically this is the area of a triangle with legs $0.5$ in the unit square. (Simulation: $0.1250$.)

## Unsolved Practice Set

1. Prove the one-to-one PDF formula for a strictly **decreasing** differentiable $g$ starting from the definition of the CDF. Then let $X$ have density $f_X(x)=2x$ on $(0,1)$ and find the densities of $Y=-\ln X$ and $W=1/X$, naming the distribution of $Y$ if it is standard.

2. Let $X\sim U(-1,2)$. Find the density and CDF of $Y=X^2$ and of $Z=|X|$ (take care with the ranges of $y$ where the number of inverse branches changes), and compute $P(Y>1)$ and $E[Y]$ in two ways: from $f_Y$ and directly from $f_X$.

3. Let $X\sim\mathrm{Exp}(1)$ and $Y\sim\mathrm{Exp}(2)$ be independent (rates 1 and 2). Using convolution, find the density of $S=X+Y$ and verify that it integrates to 1. Then, using the CDF method, find the density of the ratio $R=X/Y$.

## One-Page Revision Sheet

### Core formulas

| Situation | Rule |
|---|---|
| Discrete $X$ | $p_Y(y)=\sum_{x:\,g(x)=y}p_X(x)$ |
| General (CDF method) | $F_Y(y)=P(g(X)\le y)$, then $f_Y=F_Y'$ |
| One-to-one, $x=h(y)$ | $f_Y(y)=f_X(h(y))\,\lvert h'(y)\rvert$ |
| Equivalent form | $f_Y(y)=f_X(x)/\lvert g'(x)\rvert$ at $x=h(y)$ |
| Many-to-one | $f_Y(y)=\sum_k f_X(x_k)/\lvert g'(x_k)\rvert$, roots $x_k$ of $g(x)=y$ in $S_X$ |
| Linear $Y=aX+b$ | $f_Y(y)=\frac{1}{\lvert a\rvert}f_X\!\big(\frac{y-b}{a}\big)$ |
| Sum, discrete | $p_Z(z)=\sum_x p_X(x)\,p_Y(z-x)$ |
| Sum, continuous | $f_Z(z)=\int f_X(x)\,f_Y(z-x)\,dx$ |
| Two variables *(suppl.)* | $f_{U,V}=f_{X_1,X_2}\,\lvert\det J\rvert$, $J=\partial(x_1,x_2)/\partial(u,v)$ |

### Decision rules

1. Always find the support of $Y$ first.
2. $X$ discrete: add masses over the preimage.
3. $g$ monotone and differentiable: PDF formula (needs the absolute value).
4. $g$ not monotone: CDF method, or branch sum (count only branches inside $S_X$).
5. Unsure: CDF method works every time.
6. Final check: $f_Y\ge0$ and $\int f_Y=1$.

### Facts worth remembering

| Fact | Result |
|---|---|
| $N(\mu,\sigma^2)$ under $aX+b$ | $N(a\mu+b,\,a^2\sigma^2)$ |
| $X\sim N(0,1)$, $X^2$ | $\chi^2_1=\mathrm{Gamma}(\tfrac12,\tfrac12)$, mean 1, variance 2 |
| $U(0,1)$, $-\ln(X)/\lambda$ | $\mathrm{Exp}(\lambda)$ |
| $N(0,1)$, $e^X$ | lognormal, $f=\varphi(\ln y)/y$ |
| Exp$(\lambda)$ + Exp$(\lambda)$ | Gamma$(2,\lambda)$, $f=\lambda^2ze^{-\lambda z}$ |
| $U(0,1)+U(0,1)$ | triangular on $(0,2)$ |
| Independent Normal, Poisson, Binomial (common $p$) sums | same family, parameters add |
| Dice: sum of two | $p(7)=\tfrac16$, $p(2)=p(12)=\tfrac1{36}$ |

### Traps

- Missing $\lvert h'\rvert$ or its absolute value.
- One branch only for $X^2$, or two branches where one is outside the support.
- Convolution limits ignoring where both densities are positive.
- $E[g(X)]\ne g(E[X])$ unless $g$ is linear; compute $E[g(X)]=\int g f_X$ directly.

### Supplementary (not core)

- Jacobian method; auxiliary variable trick; reparameterisation trick; normalising flows.
