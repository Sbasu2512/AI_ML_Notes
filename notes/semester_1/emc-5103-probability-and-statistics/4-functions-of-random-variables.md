# Functions of Random Variables

*EMC 5103 – Probability and Statistics*

## 1. Introduction and Overview

> **Intuition:** If you know how a quantity $X$ behaves randomly (say, a temperature in Celsius), you automatically know how anything computed from it behaves (the same temperature in Fahrenheit, or its square). The only work is bookkeeping: every outcome of $X$ is *pushed through* the function, and the probability that sat on $x$ now sits on $g(x)$. Where the function stretches the axis the probability thins out, where it squeezes the axis the probability piles up, and where two different inputs land on the same output their probabilities add.

**What the topic is about.** Let $X$ be a random variable with a known distribution (PMF, PDF or CDF) and let $g:\mathbb{R}\to\mathbb{R}$ be a function. Then

$$Y = g(X)$$

is again a random variable (for every reasonable $g$; precisely, $g$ must be Borel measurable). The task of this topic is:

> Given the distribution of $X$ and the rule $g$, find the distribution of $Y$.

The topic covers the discrete rule, the CDF method, the PDF (change-of-variable) formula for one-to-one maps, the branch sum for many-to-one maps, sums of independent variables by convolution, and, as supplementary depth, the Jacobian method for several variables.

**Why it matters.** Measurement units change, models apply nonlinear functions to noisy inputs (squared error, $\log$-likelihood, sigmoid), and random number generators build complicated distributions from simple ones. Almost every named distribution in inference (chi-square, lognormal, Gamma, $t$) is obtained as a function of simpler variables.

**The problem it addresses.** A distribution describes a variable, not its transformations. Without a systematic method, one would have to guess the new distribution or simulate it. The methods here give the exact PMF, CDF or PDF of $Y$, together with checks that the answer is a valid distribution.

**Where it sits in the subject.** It uses the PMF, PDF and CDF of Topic 2 and the expectation and moment generating function of Topic 3. It feeds multiple random variables (Topic 5), limit theorems (Topic 6), and the sampling distributions of estimators (Topics 7 to 11).

**Prerequisites.** PMF, PDF, CDF and support (Topic 2); integration, differentiation and the chain rule; expectation and the moment generating function (Topic 3).

**Notation used throughout.**

- $p_X, f_X, F_X$: PMF, PDF and CDF of $X$; $p_Y, f_Y, F_Y$ likewise for $Y$.
- $S_X$: the **support** of $X$ (where $p_X$ or $f_X$ is positive); $S_Y = g(S_X)$ is the support of $Y$.
- $g^{-1}$ or $h$: inverse of $g$ when it exists, so $x=h(y)$.

```mermaid
flowchart TD
    T["Functions of random variables<br/>Y = g(X)"]
    T --> D["Discrete X<br/>add masses of preimages"]
    T --> C["Continuous X"]
    C --> M["CDF method<br/>always works"]
    C --> O["One-to-one g<br/>f_X(h(y)) abs h'(y)"]
    C --> B["Many-to-one g<br/>sum over branches"]
    T --> S["Sums of independent variables<br/>convolution"]
    T --> J["Several variables<br/>Jacobian, supplementary"]
    M --> O
    M --> B
    D --> S
    O --> J
```

The map shows how the methods relate: the CDF method is the foundation, the one-to-one and many-to-one formulas are shortcuts derived from it, convolution is the CDF method applied to $X+Y$, and the Jacobian is the one-to-one formula in several dimensions.

### Which method to use

```mermaid
flowchart TD
    A["Given X and Y = g(X)"] --> B{"X discrete?"}
    B -- yes --> C["Sum p_X(x) over all x with g(x) = y"]
    B -- no --> D{"g strictly monotone<br/>and differentiable?"}
    D -- yes --> E["PDF formula:<br/>f_Y(y) = f_X(h(y)) times abs h'(y)"]
    D -- no --> F{"Easy to list all<br/>roots of g(x) = y?"}
    F -- yes --> G["Branch sum:<br/>f_X(x_k) / abs g'(x_k) over roots x_k"]
    F -- no --> H["CDF method:<br/>F_Y(y) = P(g(X) <= y), then differentiate"]
```

Read the chart from the top: discrete variables need no calculus, monotone maps use the one-line formula, and everything else falls back to the CDF method. The **CDF method** always works and is the safest default. The PDF formulas are shortcuts derived from it.

## 2. Fundamental Concepts and Definitions

### 2.1 Function of a Random Variable, Support and Expectation

**Definition.** A **function of a random variable** is the random variable $Y=g(X)$ defined by $Y(\omega)=g(X(\omega))$ for every outcome $\omega$ of the experiment. Its **support** is $S_Y=g(S_X)$, the set of values $Y$ can take. Its distribution is fixed by

$$P(Y\in B)=P\big(X\in g^{-1}(B)\big),\qquad g^{-1}(B)=\{x:\,g(x)\in B\}.$$

**Intuition.** The experiment is run once and produces an outcome; $X$ reads one number off it, and $Y$ is that number after a further calculation. Nothing new is random: only the labelling changes.

**Purpose and significance.** Every statistic computed from data (a mean, a squared error, a log-likelihood) is a function of random variables, so its distribution is a function-of-a-random-variable problem. The defining identity above is the master rule from which every method in this topic is derived.

**Detailed explanation.** The event $\{Y\in B\}$ is translated into an event about $X$ by taking the **preimage** $g^{-1}(B)$ (the set of inputs that $g$ sends into $B$). Then the probability is computed with the distribution of $X$. The expectation can be computed *without* finding the distribution of $Y$ (the law of the unconscious statistician, proved in Section 4.4):

$$E[g(X)]=\sum_x g(x)\,p_X(x)\quad\text{or}\quad E[g(X)]=\int_{-\infty}^{\infty} g(x)\,f_X(x)\,dx.$$

**Types and classifications.** By the nature of $X$ and $g$:

| $X$ | $g$ | $Y$ |
|---|---|---|
| discrete | any | discrete (support $g(S_X)$ is countable) |
| continuous | strictly monotone, differentiable | continuous, with a density from the change-of-variable formula |
| continuous | many-to-one, piecewise monotone | continuous, density is a sum over branches |
| continuous | flat or step-like (floor, clip, ReLU) | discrete or **mixed** (atoms plus a density) |

**Mathematical formulation.** The master rule above plus $S_Y=g(S_X)$. Legend: $g^{-1}(B)$ is the preimage of the set $B$, not the inverse function (it exists for every $g$). Assumption: $g$ is Borel measurable, which holds for all functions met in practice. Use it: always, as the starting point.

**Short example.** $X$ is the result of a fair die and $g(x)=(x-3.5)^2$. Then $Y\in\{0.25,\,2.25,\,6.25\}$, and for instance $P(Y=0.25)=P(X\in\{3,4\})=2/6$.

**Visual representation.**

```mermaid
flowchart LR
    W["outcome omega"] --> X["X(omega)"]
    X --> G["g"]
    G --> Y["Y = g(X(omega))"]
    X -.->|"P(X in preimage of B)"| Y
```

The solid path says that $Y$ is computed outcome by outcome; the dashed arrow says that the probability of a $Y$-event is read from $X$ via the preimage.

**Practical relevance.** Unit changes, loss functions, transformations to stabilise variance (square roots, logs) and the distributions of test statistics all use this rule.

### 2.2 The Discrete Case

**Definition.** If $X$ is discrete, $Y=g(X)$ is discrete with PMF

$$p_Y(y) = P(g(X)=y) = \sum_{x:\; g(x)=y} p_X(x),$$

where the sum runs over the preimage $g^{-1}(\{y\})$ (all $x$ that $g$ sends to $y$).

**Intuition.** Each possible input carries a lump of probability. The function moves every lump to a new position; lumps that land on the same position merge into one bigger lump.

**Purpose and significance.** It is the simplest instance of the method and the template for the continuous formulas: "add the contributions of all preimages".

**Detailed explanation.** The event $\{Y=y\}$ is exactly the event that $X$ lands on *any* $x$ that $g$ sends to $y$. These events are disjoint for different $x$, so the probabilities add. If $g$ is one-to-one the sum has one term and $p_Y(g(x)) = p_X(x)$: the probabilities are merely relabelled.

**Types and classifications.** One-to-one $g$ (relabelling, same multiset of probabilities); many-to-one $g$ (merging, the probabilities of $Y$ differ from those of $X$); constant $g$ (all mass on one point).

**Mathematical formulation.** As above. Legend: $p_X$ is the PMF of $X$, $S_X$ its support. Assumption: none beyond discreteness. Use: any discrete $X$. Example below.

**Short example.** $X$ uniform on $\{-2,-1,0,1,2\}$ (each $1/5$) and $Y=X^2$.

| $y$ | preimage $\{x: x^2=y\}$ | $p_Y(y)$ |
|---|---|---|
| 0 | $\{0\}$ | $1/5$ |
| 1 | $\{-1, 1\}$ | $2/5$ |
| 4 | $\{-2, 2\}$ | $2/5$ |

Although $X$ was uniform, $Y$ is not: squaring merges $\pm x$. Program 5.1 reproduces the table by code.

**Visual representation.**

```mermaid
flowchart LR
    A["x = -2 (1/5)"] --> F4["y = 4"]
    B["x = -1 (1/5)"] --> F1["y = 1"]
    C["x = 0 (1/5)"] --> F0["y = 0"]
    D["x = 1 (1/5)"] --> F1
    E["x = 2 (1/5)"] --> F4
```

Arrows go from inputs to outputs; two arrows entering the same output node mean the masses add ($2/5$ at $y=1$ and at $y=4$).

**Practical relevance.** Quantisation and rounding, folding (absolute value), parity, hashing to buckets and counting events in several categories are discrete transformations.

### 2.3 The CDF Method (General Continuous Case)

**Definition.** The **CDF method** finds the distribution of $Y=g(X)$ by writing

$$F_Y(y) = P(Y\le y)=P(g(X)\le y) = P\big(X \in \{x : g(x)\le y\}\big)$$

evaluating the last probability with $f_X$ or $F_X$, and then differentiating:

$$f_Y(y) = \frac{d}{dy}F_Y(y).$$

**Intuition.** A CDF is a probability, and a probability about $Y$ is a probability about $X$ in disguise: translate the inequality $g(x)\le y$ into an inequality for $x$, then use what you know about $X$.

**Purpose and significance.** It is the one method that needs neither monotonicity nor differentiability of $g$, and it also works for mixed outcomes. All the PDF formulas are derived from it.

**Detailed explanation.** The procedure:

1. Find the support $S_Y=g(S_X)$. Outside it $F_Y$ is $0$ or $1$.
2. For $y\in S_Y$, solve the inequality $g(x)\le y$ for $x$ (draw the graph of $g$ if unsure).
3. Write $F_Y(y)$ as an integral or as a combination of values of $F_X$.
4. Differentiate with respect to $y$ (chain rule).
5. Check that $f_Y\ge 0$ and $\int f_Y = 1$.

**Types and classifications.** *Monotone $g$:* the set $\{g(x)\le y\}$ is a half-line, $F_Y$ is $F_X(h(y))$ or $1-F_X(h(y))$. *Non-monotone $g$:* the set is an interval or a union of intervals, e.g. $\{x^2\le y\}=[-\sqrt y,\sqrt y]$. *Mixed:* $g$ is constant on part of the line, so $F_Y$ jumps (an atom).

**Mathematical formulation.** As above. Legend: $F_X,F_Y$ are the CDFs, $\{g(x)\le y\}$ is the solution set of the inequality. Assumption: $F_Y$ is differentiable where a density is wanted. Use: always; it is the default when unsure.

**Short example.** $X\sim U(0,1)$ and $Y=X^2$ on $(0,1)$: $F_Y(y)=P(X\le\sqrt y)=\sqrt y$, so $f_Y(y)=\dfrac{1}{2\sqrt y}$. A mixed example: $Y=\max(X,0)$ for $X\sim N(0,1)$ has $P(Y=0)=\tfrac12$ (an atom) and density $\varphi(y)$ for $y>0$.

**Visual representation.**

```mermaid
flowchart LR
    S1["Step 1<br/>support of Y"] --> S2["Step 2<br/>solve g(x) <= y"]
    S2 --> S3["Step 3<br/>F_Y(y) from F_X"]
    S3 --> S4["Step 4<br/>differentiate in y"]
    S4 --> S5["Step 5<br/>check density and total 1"]
```

The five boxes are the procedure in order; most mistakes happen in step 2 (wrong inequality direction for a decreasing $g$) or step 5 (skipped).

**Practical relevance.** Derivation of the chi-square, lognormal and Weibull-type laws, of order statistics, and of the ReLU-type mixed distributions in machine learning.

### 2.4 The PDF Method for One-to-One Transformations

**Definition.** Let $X$ be continuous with density $f_X$ and let $g$ be **strictly monotone and differentiable** on $S_X$, with inverse $h=g^{-1}$ (so $x=h(y)$). Then for $y\in g(S_X)$

$$\boxed{f_Y(y) = f_X\big(h(y)\big)\,\left|\frac{dh(y)}{dy}\right|}$$

and $f_Y(y)=0$ elsewhere.

**Intuition.** Probability in a tiny interval is conserved: $f_Y(y)\,|dy| = f_X(x)\,|dx|$. If $g$ stretches the axis, the same probability is spread over a longer interval and the density drops; if $g$ compresses the axis, the density rises.

**Purpose and significance.** It turns a transformation problem into one substitution and one derivative, with no integration. It is the formula behind standardisation, log-normal and exponential-from-uniform results.

**Detailed explanation.** The factor $|dh/dy|=|dx/dy|$ is the local stretching factor. Equivalently

$$f_Y(y)=\frac{f_X(x)}{|g'(x)|}\Big|_{x=h(y)}.$$

The absolute value merges the increasing and decreasing cases (Section 4.1). The special case of a linear map $Y=aX+b$ with $a\ne0$ has $h(y)=(y-b)/a$, $|h'|=1/|a|$, so

$$f_Y(y)=\frac{1}{|a|}\,f_X\!\left(\frac{y-b}{a}\right),\qquad E[Y]=aE[X]+b,\quad \mathrm{Var}[Y]=a^2\mathrm{Var}[X].$$

Consequence: if $X\sim N(\mu,\sigma^2)$ then $aX+b\sim N(a\mu+b,\,a^2\sigma^2)$. Standardisation $Z=(X-\mu)/\sigma\sim N(0,1)$ is the case $a=1/\sigma$, $b=-\mu/\sigma$.

**Types and classifications.** Increasing $g$ ($h'>0$); decreasing $g$ ($h'<0$); linear $g$ (location-scale change); and $g$ monotone on a restricted support, where $f_Y$ is positive only on $g(S_X)$.

**Mathematical formulation.** As boxed. Legend: $f_X$ density of $X$; $h$ inverse of $g$; $h'$ its derivative; $|\cdot|$ absolute value. Assumptions: $g$ strictly monotone, differentiable, $X$ continuous. Use: a one-to-one map on the support; otherwise use the branch sum or the CDF method.

**Short example (a table of standard results).**

| $X$ | $Y=g(X)$ | $h(y)$, $\lvert h'\rvert$ | Result |
|---|---|---|---|
| $U(0,1)$ | $a+(b-a)X$ | $(y-a)/(b-a)$, $1/(b-a)$ | $U(a,b)$ |
| $\mathrm{Exp}(\lambda)$ | $cX$, $c>0$ | $y/c$, $1/c$ | $\mathrm{Exp}(\lambda/c)$ |
| $N(0,1)$ | $e^{X}$ | $\ln y$, $1/y$ | lognormal: $f_Y=\varphi(\ln y)/y$, $y>0$ |
| $U(0,1)$ | $-\ln(X)/\lambda$ | $e^{-\lambda y}$, $\lambda e^{-\lambda y}$ | $\mathrm{Exp}(\lambda)$ |

**Visual representation.**

```mermaid
flowchart LR
    X1["interval dx<br/>probability f_X dx"] --> G["g maps x to y"]
    G --> Y1["interval dy = abs g' times dx<br/>same probability"]
    Y1 --> R["f_Y = f_X / abs g'"]
```

The same probability sits on a stretched interval, so the density is divided by the stretch factor $|g'|$.

**Practical relevance.** Unit conversion, standardisation of test statistics, log transforms of skewed data, and the log-density correction in normalising flows.

### 2.5 Many-to-One Transformations (Branch Sum)

**Definition.** When $g$ is not monotone (e.g. $X^2$, $|X|$, $\sin X$), let $x_1(y),x_2(y),\dots,x_m(y)$ be all the solutions of $g(x)=y$ in $S_X$ (the **inverse branches**), with $g'(x_k)\neq 0$. Then

$$\boxed{f_Y(y)=\sum_{k=1}^{m} f_X\big(x_k(y)\big)\,\left|\frac{dx_k(y)}{dy}\right| = \sum_{k=1}^{m}\frac{f_X(x_k)}{|g'(x_k)|}}$$

**Intuition.** Several inputs fold onto the same output; each contributes its own piece of density and the pieces add. It is the continuous version of the discrete rule "add the masses of all preimages".

**Purpose and significance.** It covers all piecewise-monotone transformations without writing a CDF.

**Detailed explanation.** Split the domain into pieces on each of which $g$ **is** monotone, find the inverse on each piece, and add. The number of branches can **change with $y$**, because a branch only counts if $x_k(y)$ lies in $S_X$. Always check which branches are inside the support for each range of $y$.

**Types and classifications.** Symmetric folds ($X^2$, $|X|$ for symmetric $f_X$: two equal branches); asymmetric supports (branches drop out); periodic maps ($\sin$, $\cos$: infinitely many branches on $\mathbb{R}$, finitely many on a bounded support).

**Mathematical formulation.** As boxed. Legend: $x_k(y)$ the $k$th root of $g(x)=y$, $g'$ the derivative of $g$. Assumptions: finitely many roots, $g'(x_k)\ne0$ at each root. Use: piecewise monotone $g$; at points with $g'(x_k)=0$ the density usually blows up or the formula fails, and the CDF method is safer.

**Short example.** $X\sim N(0,1)$, $Y=X^2$: roots $\pm\sqrt y$, $|g'|=2\sqrt y$, so $f_Y(y)=2\cdot\dfrac{\varphi(\sqrt y)}{2\sqrt y}=\dfrac{\varphi(\sqrt y)}{\sqrt y}$ (worked in full in Section 6.1).

**Visual representation.**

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

**Practical relevance.** Squared errors, magnitudes and absolute deviations (chi-square, half-normal, folded distributions), and phase or angle transformations.

### 2.6 Sums of Independent Random Variables (Convolution)

**Definition.** For independent $X,Y$ and $Z=X+Y$, the distribution of $Z$ is the **convolution** of the distributions of $X$ and $Y$:

$$p_Z(z)=\sum_{x}p_X(x)\,p_Y(z-x)\quad\text{(discrete)},\qquad f_Z(z)=\int_{-\infty}^{\infty}f_X(x)\,f_Y(z-x)\,dx=(f_X * f_Y)(z)\quad\text{(continuous)}.$$

**Intuition.** To get a total $z$, the first variable takes some value $x$ and the second must supply the rest, $z-x$. Add the probability of every such split.

**Purpose and significance.** Totals, waiting times, accumulated errors and sample sums are all sums of independent pieces, so this is the bridge to the central limit theorem and to sampling distributions.

**Detailed explanation.** The event $\{Z=z\}$ is the union over $x$ of the disjoint events $\{X=x,\,Y=z-x\}$, so by independence the probabilities multiply and then add. In the continuous case the limits shrink to the region where **both** $f_X(x)>0$ and $f_Y(z-x)>0$. Forgetting this is the commonest error in convolution problems. The moment generating function turns convolution into multiplication, $M_{X+Y}(t)=M_X(t)M_Y(t)$ (Topic 3).

**Types and classifications.** The standard results (all follow by convolution):

| Independent summands | Sum |
|---|---|
| $\mathrm{Bin}(n_1,p)$, $\mathrm{Bin}(n_2,p)$ | $\mathrm{Bin}(n_1+n_2,p)$ |
| $\mathrm{Poisson}(\lambda_1)$, $\mathrm{Poisson}(\lambda_2)$ | $\mathrm{Poisson}(\lambda_1+\lambda_2)$ |
| $N(\mu_1,\sigma_1^2)$, $N(\mu_2,\sigma_2^2)$ | $N(\mu_1+\mu_2,\ \sigma_1^2+\sigma_2^2)$ |
| $\mathrm{Exp}(\lambda)$ twice (iid) | $\mathrm{Gamma}(2,\lambda)$, $f=\lambda^2 z e^{-\lambda z}$ |
| $U(0,1)$ twice (iid) | triangular on $(0,2)$ |

**Mathematical formulation.** As above. Legend: $p_X,p_Y$ PMFs, $f_X,f_Y$ densities, $z-x$ the complementary value. Assumptions: **independence** of $X$ and $Y$. Use: sums of independent variables; for dependent variables the joint distribution is needed instead.

**Short example.** Two fair dice: $p_Z(7)=\sum_{x=1}^{6}\frac16\cdot\frac16=\frac{6}{36}=\frac16$, $p_Z(2)=p_Z(12)=\frac1{36}$.

**Visual representation.**

```mermaid
flowchart LR
    A["fix a total z"] --> B["slide x over the support"]
    B --> C["pair x with z - x"]
    C --> D["multiply p_X(x) and p_Y(z-x)"]
    D --> E["add over all x"]
    E --> F["p_Z(z)"]
```

Convolution is "flip, shift, multiply, add": for each target $z$ every split $(x,z-x)$ is weighted and summed.

**Practical relevance.** Total claims in insurance, sum of dice, accumulated waiting times (Gamma), sums of Gaussian noise terms, and the exact distribution of sample sums.

### 2.7 The Jacobian Method for Several Variables *(supplementary)*

This subsection extends the one-variable formula to vectors. It is supplementary depth, but the idea is a direct generalisation.

**Definition.** Let $(X_1,X_2)$ have joint density $f_{X_1,X_2}$ and let $(U,V)=(g_1(X_1,X_2),\,g_2(X_1,X_2))$ be a one-to-one differentiable map with inverse $x_1=x_1(u,v)$, $x_2=x_2(u,v)$. Then

$$f_{U,V}(u,v)=f_{X_1,X_2}\big(x_1(u,v),x_2(u,v)\big)\;\big|\det J\big|,\qquad J=\begin{pmatrix}\dfrac{\partial x_1}{\partial u}&\dfrac{\partial x_1}{\partial v}\\[2mm]\dfrac{\partial x_2}{\partial u}&\dfrac{\partial x_2}{\partial v}\end{pmatrix}.$$

**Intuition.** In two dimensions "length stretch" becomes "area stretch". $|\det J|$ is the factor by which area is scaled when passing from $(u,v)$ to $(x_1,x_2)$; it replaces $|h'(y)|$.

**Purpose and significance.** It gives the joint law of two functions of two variables, and, after integrating out an auxiliary variable, the law of one function of two variables (sums, ratios, products).

**Detailed explanation.** Procedure to get a marginal of one function of two variables:

1. Introduce an auxiliary variable (e.g. $V=X_1$ or $V=X_1/(X_1+X_2)$) so the map is two-to-two.
2. Invert, compute $|\det J|$, substitute into the joint density.
3. Integrate (or sum) out the auxiliary variable to get the marginal of $U$.

**Types and classifications.** Linear maps (constant Jacobian, e.g. $U=X+Y$, $V=X-Y$); polar maps (Jacobian $r$); ratio and product maps with an auxiliary variable.

**Mathematical formulation.** As above. Legend: $J$ is the Jacobian matrix of the **inverse** map. Assumptions: the map is one-to-one and continuously differentiable on the support with $\det J\ne0$. Use: joint transformations; in higher dimensions the same formula holds with an $n\times n$ determinant.

**Short example.** $X,Y$ iid $\mathrm{Exp}(1)$ so $f_{X,Y}=e^{-(x+y)}$ for $x,y>0$. Let $U=X+Y$, $V=X/(X+Y)$.

- Inverse: $x=uv$, $y=u(1-v)$, with $u>0$, $0<v<1$.
- Jacobian: $\dfrac{\partial x}{\partial u}=v,\ \dfrac{\partial x}{\partial v}=u,\ \dfrac{\partial y}{\partial u}=1-v,\ \dfrac{\partial y}{\partial v}=-u$, so $\det J=-uv-u(1-v)=-u$ and $|\det J|=u$.
- Joint density: $f_{U,V}(u,v)=e^{-u}\cdot u$, for $u>0$, $0<v<1$.

This factorises as $\big(ue^{-u}\big)\cdot 1$: $U\sim\mathrm{Gamma}(2,1)$, $V\sim U(0,1)$, and **$U,V$ are independent**. Program 5.4 checks this numerically.

**Visual representation.**

```mermaid
flowchart TD
    A["joint density of X1, X2"] --> B["choose U = g1, V = g2<br/>add auxiliary variable if needed"]
    B --> C["invert: x1(u,v), x2(u,v)"]
    C --> D["compute abs det J"]
    D --> E["f_UV = f_X1X2 at (x1,x2) times abs det J"]
    E --> F["integrate out V to get f_U"]
```

The chain of boxes is the working procedure; the determinant step is the only new ingredient compared with one variable.

**Practical relevance.** The **reparameterisation trick** in variational autoencoders (EAI 6103, Module 4), **normalising flows** (log-density uses $\log\lvert\det J\rvert$), Box-Muller sampling and the derivation of the $t$, $F$ and Beta laws.

## 3. Detailed Theory and Working Mechanisms

### 3.1 Conservation of probability

Every method is a consequence of one principle: **the total probability is conserved when it is relabelled**. Probability attached to a set of $x$-values is moved, unchanged, to the image set. The differences between the methods are only in how the bookkeeping is done: sums for lumps (discrete), $f_X\,|dx/dy|$ for smooth mass spread over a stretched axis, additions for folds. A useful consequence is the sanity check $\int f_Y=1$, which catches missing Jacobian factors and wrong supports.

### 3.2 Supports and branch counting

The support of $Y$ is $g(S_X)$, and for non-monotone $g$ the **number of contributing branches depends on $y$**. For $X\sim U(-2,3)$ and $Y=X^2$ the range $0<y<4$ has two branches ($\pm\sqrt y$ both inside $(-2,3)$), the range $4<y<9$ has one ($-\sqrt y<-2$ is outside), and the density is defined piecewise. Writing the density as a single formula over the whole support is the typical source of errors.

### 3.3 Atoms and mixed distributions

If $g$ is constant on an interval of positive $X$-probability, $Y$ gets an **atom** there. For $Y=\max(X,0)$ (the ReLU activation) the whole negative half of $X$ is sent to $0$, so $P(Y=0)=P(X\le0)$ and above $0$ the distribution of $Y$ is that of $X$. The CDF is the only method that handles this naturally, because $F_Y$ simply jumps at $0$. Rounding and floor functions are the extreme case: a continuous $X$ becomes a discrete $Y$.

### 3.4 Expectation without the distribution of $Y$

To compute $E[g(X)]$ one does not need $f_Y$: integrate $g(x)f_X(x)$ directly (Section 4.4). This is both faster and less error-prone, and it is the reason moments of transformed variables, such as the lognormal mean $E[e^{\sigma Z}]=e^{\sigma^2/2}$, come out without a density. Two cautions: $E[g(X)]\ne g(E[X])$ in general, and for convex $g$ Jensen's inequality gives $E[g(X)]\ge g(E[X])$.

### 3.5 Probability integral transform and inverse-transform sampling

Two complementary facts link every continuous distribution to the uniform one.

- **Forward.** If $X$ is continuous with strictly increasing CDF $F$, then $U=F(X)\sim U(0,1)$.
- **Reverse (sampling).** If $U\sim U(0,1)$ then $X=F^{-1}(U)$ has CDF $F$.

Both are proved in Section 4.5. The second is how random number generators produce draws from any distribution whose inverse CDF is known; for the exponential, $F^{-1}(u)=-\ln(1-u)/\lambda$ and, since $1-U$ is also uniform, $-\ln(U)/\lambda$ works.

```mermaid
sequenceDiagram
    participant G as Uniform generator
    participant T as Transform F-inverse
    participant S as Sample
    G->>T: u drawn from U(0,1)
    T->>T: x = -ln(u) / lambda
    T->>S: x is Exp(lambda)
    Note over G,S: CDF of x equals F, by Section 4.5
```

The generator supplies a uniform number, the transform applies $F^{-1}$, and the output has the target distribution; no density is needed, only the inverse CDF.

### 3.6 Special cases and boundary conditions

- **Zero derivative.** Where $g'(x_0)=0$ the stretch factor is zero and $f_Y$ blows up: $Y=X^2$ at $y=0$ gives $f_Y\sim y^{-1/2}$, integrable but unbounded. The formula divides by $|g'|$, so these points must be checked separately.
- **Non-differentiable points.** For $|X|$ or $\max(X,0)$ the kink is a single point and does not change the density elsewhere.
- **Monotone but not strictly.** Flat pieces create atoms (Section 3.3).
- **Support change.** A linear map moves and rescales the support; $f_Y$ is zero outside $g(S_X)$ even if the formula returns a positive number there.
- **Dependent summands.** Convolution requires independence; otherwise integrate the joint density over $\{x+y=z\}$.

### 3.7 Advantages and limitations

| Method | Advantage | Limitation |
|---|---|---|
| Discrete push-forward | no calculus | large supports need computation |
| CDF method | always valid, handles atoms | needs to solve $g(x)\le y$ and integrate |
| PDF one-to-one | one substitution | only monotone $g$ |
| Branch sum | folds without integrals | needs all roots, careful support check |
| Convolution | exact law of sums | integral can be hard, independence needed |
| Jacobian | joint laws, polar and ratio maps | needs an invertible map and an auxiliary variable |

## 4. Mathematical Foundations and Derivations

### 4.1 One-to-one PDF formula (theorem)

**Statement.** If $g$ is strictly monotone and differentiable with inverse $h$, then $f_Y(y)=f_X(h(y))\,|h'(y)|$. **Assumptions.** $X$ continuous with CDF $F_X$ continuous; $g$ strictly monotone with a differentiable inverse.

*Case 1: $g$ increasing.* Then $g(x)\le y \iff x\le h(y)$, and $h$ is increasing so $h'(y)>0$:

$$F_Y(y) = P(X\le h(y)) = F_X(h(y)) \;\Rightarrow\; f_Y(y) = f_X(h(y))\,h'(y).$$

The first equality uses the equivalence of the events, the last step is the chain rule with $F_X'=f_X$.

*Case 2: $g$ decreasing.* Then $g(x)\le y \iff x\ge h(y)$, and $h$ is decreasing so $h'(y)<0$:

$$F_Y(y) = P(X\ge h(y)) = 1-F_X(h(y)) \;\Rightarrow\; f_Y(y) = -f_X(h(y))\,h'(y) = f_X(h(y))\,|h'(y)|.$$

The inequality reverses because $g$ is decreasing, and $P(X\ge a)=1-F_X(a)$ because $F_X$ is continuous. The absolute value merges the cases. **Interpretation.** The density at $y$ is the density of the pre-image point, rescaled by the local stretching factor $|h'|$. **Application.** $X\sim U(0,1)$, $Y=2X$: $h(y)=y/2$, $|h'|=1/2$, so $f_Y=1/2$ on $(0,2)$.

### 4.2 Many-to-one formula (theorem)

**Statement.** If $g$ is piecewise strictly monotone with branches $x_1(y),\dots,x_m(y)$, then $f_Y(y)=\sum_k f_X(x_k)\,|x_k'(y)|$.

**Derivation.** Partition $S_X$ into intervals $I_1,\dots,I_m$ on each of which $g$ is strictly monotone, with inverse $x_k(y)$ on $g(I_k)$. By the law of total probability over the disjoint pieces,

$$F_Y(y)=P(g(X)\le y)=\sum_{k=1}^{m}P\big(g(X)\le y,\ X\in I_k\big).$$

Each term is a one-to-one problem restricted to $I_k$ (the density of $X$ on $I_k$ is $f_X$ but the total mass there is less than 1). Differentiating each term exactly as in Section 4.1, restricted to the values of $y$ in $g(I_k)$ (the term is constant in $y$ outside it), gives $f_X(x_k(y))\,|x_k'(y)|$. Summing over $k$ gives the formula. **Interpretation.** The density at $y$ is the sum of the contributions of all preimages. **Application.** Section 6.1 and Q2 of Section 10.

### 4.3 Linear maps and closure of the normal family

**Statement.** If $X\sim N(\mu,\sigma^2)$ and $a\ne0$, then $aX+b\sim N(a\mu+b,a^2\sigma^2)$.

**Derivation.** With $h(y)=(y-b)/a$ and $|h'|=1/|a|$,

$$f_Y(y)=\frac{1}{|a|}\cdot\frac{1}{\sigma\sqrt{2\pi}}\exp\!\left(-\frac{\big(\tfrac{y-b}{a}-\mu\big)^2}{2\sigma^2}\right).$$

The exponent equals $-\dfrac{(y-b-a\mu)^2}{2a^2\sigma^2}$ (multiply numerator and denominator by $a^2$), and $\dfrac{1}{|a|\sigma}=\dfrac{1}{\sqrt{a^2\sigma^2}}$. This is the $N(a\mu+b,\,a^2\sigma^2)$ density. **Interpretation.** Linear maps keep the family; only a location and a scale change. **Application.** $Z=(X-\mu)/\sigma$ is standard normal, so $P(X\le x)=\Phi((x-\mu)/\sigma)$.

### 4.4 Law of the unconscious statistician (LOTUS)

**Statement.** $E[g(X)]=\int g(x)f_X(x)\,dx$ (or $\sum_x g(x)p_X(x)$).

**Proof, discrete case.** Group the outcomes by the value of $Y=g(X)$:

$$E[Y]=\sum_y y\,p_Y(y)=\sum_y y\sum_{x:\,g(x)=y}p_X(x)=\sum_y\sum_{x:\,g(x)=y}g(x)\,p_X(x)=\sum_x g(x)\,p_X(x).$$

The second equality is the discrete formula of Section 2.2, the third replaces $y$ by $g(x)$ inside each inner sum (they are equal there), and the last merges the double sum, since every $x$ belongs to exactly one value of $y$. The continuous case follows the same way by writing $E[Y]=\int y f_Y(y)dy$ and changing variables, or by approximating with discrete variables. **Application.** $E[X^2]=\int x^2 f_X$ for the normal gives $1$, so $\mathrm{Var}[X^2]$ needs $E[X^4]=3$.

### 4.5 Probability integral transform and inverse-transform sampling

**Statement.** (a) If $X$ has a continuous strictly increasing CDF $F$, then $F(X)\sim U(0,1)$. (b) If $U\sim U(0,1)$ and $F$ is a CDF with inverse $F^{-1}$, then $F^{-1}(U)$ has CDF $F$.

**Proof of (a).** For $u\in(0,1)$, $P(F(X)\le u)=P(X\le F^{-1}(u))=F(F^{-1}(u))=u$, the CDF of $U(0,1)$.

**Proof of (b).** $P(F^{-1}(U)\le x)=P(U\le F(x))=F(x)$, because $F^{-1}$ is increasing and $P(U\le t)=t$ on $(0,1)$. **Application.** Exponential: $F(x)=1-e^{-\lambda x}$, so $F^{-1}(u)=-\ln(1-u)/\lambda$; Section 10, Q1(a) obtains the same result by the CDF method.

### 4.6 Convolution and the standard sum results

**Derivation of the continuous formula.** For independent $X,Y$ with joint density $f_X(x)f_Y(y)$,

$$F_Z(z)=P(X+Y\le z)=\int_{-\infty}^{\infty}f_X(x)\int_{-\infty}^{z-x}f_Y(y)\,dy\,dx=\int f_X(x)F_Y(z-x)\,dx.$$

Differentiating in $z$ under the integral, with $F_Y'=f_Y$, gives $f_Z(z)=\int f_X(x)f_Y(z-x)\,dx$.

**Poisson sums.** For independent $X\sim\mathrm{Poisson}(\lambda_1)$ and $Y\sim\mathrm{Poisson}(\lambda_2)$,

$$P(Z=k)=\sum_{j=0}^{k}\frac{e^{-\lambda_1}\lambda_1^{j}}{j!}\cdot\frac{e^{-\lambda_2}\lambda_2^{k-j}}{(k-j)!}=\frac{e^{-(\lambda_1+\lambda_2)}}{k!}\sum_{j=0}^{k}\binom{k}{j}\lambda_1^{j}\lambda_2^{k-j}=\frac{e^{-(\lambda_1+\lambda_2)}(\lambda_1+\lambda_2)^k}{k!}.$$

The middle step multiplies and divides by $k!$ to form $\binom kj$, and the last step is the binomial theorem. **Interpretation.** Merging independent rare-event streams gives a rare-event stream with the sum of the rates. Section 5.1 checks $k=4$, $\lambda_1=2$, $\lambda_2=3$.

**MGF shortcut.** $M_{X+Y}(t)=E[e^{tX}e^{tY}]=M_X(t)M_Y(t)$ for independent $X,Y$. For normals, $M(t)=e^{\mu t+\sigma^2t^2/2}$, so the product is $e^{(\mu_1+\mu_2)t+(\sigma_1^2+\sigma_2^2)t^2/2}$, the $N(\mu_1+\mu_2,\sigma_1^2+\sigma_2^2)$ MGF. By the uniqueness theorem for MGFs this identifies the distribution.

### 4.7 The Jacobian formula *(supplementary)*

**Idea.** For a one-to-one differentiable map $(x_1,x_2)\mapsto(u,v)$, a tiny rectangle $du\,dv$ in the $(u,v)$ plane corresponds to a tiny parallelogram in the $(x_1,x_2)$ plane whose area is $|\det J|\,du\,dv$, where $J$ is the Jacobian of the inverse map. Conservation of probability gives $f_{U,V}(u,v)\,du\,dv=f_{X_1,X_2}(x_1,x_2)\cdot|\det J|\,du\,dv$, hence the formula of Section 2.7. **Application.** The exponential pair of Section 2.7 and the Box-Muller derivation of Section 10, Q8.

## 5. Executable Models (Python)

Five programs check the transformation rules by exact arithmetic, by a numerical convolution, or by simulation of $10^6$ draws. Each is preceded by its pseudocode and followed by its captured output.

### 5.1 Discrete transformations and sums

**Pseudocode.**

```text
push_forward(p_X, g): for each x, add p_X(x) to p_Y[g(x)]
convolve(p_A, p_B): for each pair (a, b), add p_A(a) p_B(b)
                    to p_Z[a + b]
Poisson check: sum over k of P(k; l1) P(n-k; l2) == P(n; l1 + l2)
```

```python
from fractions import Fraction as Fr
from itertools import product
from math import exp, factorial

def push_forward(px, g):
    """PMF of g(X): add the masses of all preimages of each y."""
    py = {}
    for x, p in px.items():
        py[g(x)] = py.get(g(x), 0) + p
    return dict(sorted(py.items()))

def convolve(pa, pb):
    """PMF of A + B for independent integer-valued A and B."""
    pz = {}
    for a, b in product(pa, pb):
        pz[a + b] = pz.get(a + b, 0) + pa[a] * pb[b]
    return dict(sorted(pz.items()))

show = lambda d: {k: str(v) for k, v in d.items()}

px = {x: Fr(1, 5) for x in range(-2, 3)}
print("X^2     :", show(push_forward(px, lambda x: x * x)))
print("X mod 3 :", show(push_forward(px, lambda x: x % 3)))
print("sum p   :", sum(push_forward(px, abs).values()))

die = {k: Fr(1, 6) for k in range(1, 7)}
two = convolve(die, die)
print("two dice:", [str(two[z]) for z in (2, 7, 12)])
print("three   :", str(convolve(two, die)[10]))

P = lambda k, lam: exp(-lam) * lam**k / factorial(k)
via = sum(P(k, 2) * P(4 - k, 3) for k in range(5))
print("Poisson : %.6f %.6f" % (via, P(4, 5)))
```

*Output:*

```text
X^2     : {0: '1/5', 1: '2/5', 4: '2/5'}
X mod 3 : {0: '1/5', 1: '2/5', 2: '2/5'}
sum p   : 1
two dice: ['1/36', '1/6', '1/36']
three   : 1/8
Poisson : 0.175467 0.175467
```

**Reading the output.** Squaring $X$ uniform on $\{-2,\dots,2\}$ merges $\pm1$ and $\pm2$: masses $1/5,2/5,2/5$. The map $x\bmod3$ also merges values. The sum of two dice peaks at $7$ ($1/6$); the sum of three dice equals $10$ with probability $1/8$. The Poisson convolution of rates $2$ and $3$ at $k=4$ equals the Poisson($5$) mass $0.175467$ exactly.

**Complexity.** Push-forward is $O(m)$ for $m$ support points; the convolution is $O(m_Am_B)$. **Edge cases:** the dictionary keys must be hashable and exactly comparable (use integers or fractions, not floats, for the merged values).

### 5.2 PDF formula for one-to-one and many-to-one maps

**Pseudocode.**

```text
f_Y(y) <- f_X(h(y)) * |h'(y)|           (h = inverse of g)
many-to-one: add f_X(x_k) / |g'(x_k)| over roots x_k in the support
check: integrate f_Y (area 1); compare histogram of simulated Y
       with f_Y at the bin centres
```

```python
import numpy as np
from math import pi, sqrt

rng = np.random.default_rng(1)
N = 1_000_000

def pdf_from_inverse(fx, h, dh):
    """f_Y(y) = f_X(h(y)) |h'(y)| for a one-to-one map."""
    return lambda y: fx(h(y)) * np.abs(dh(y))

phi = lambda x: np.exp(-x**2 / 2) / sqrt(2 * pi)
f_ln = pdf_from_inverse(phi, np.log, lambda y: 1 / y)

def hist_gap(samples, f, lo, hi, bins=40):
    """Largest |histogram density - formula| over bin centres."""
    cnt, ed = np.histogram(samples, bins=bins, range=(lo, hi))
    d = cnt / (len(samples) * (ed[1] - ed[0]))
    c = (ed[:-1] + ed[1:]) / 2
    return np.max(np.abs(d - f(c)))

y = np.exp(rng.standard_normal(N))
g = np.linspace(1e-6, 60, 600_001)
area = np.sum(f_ln(g)) * (g[1] - g[0])
print("lognormal area      : %.4f" % area)
print("lognormal max gap   : %.4f" % hist_gap(y, f_ln, 0.5, 4))

a, b = 3.0, 2.0                           # Y = aX + b, X ~ N(0,1)
f_lin = pdf_from_inverse(phi, lambda t: (t - b) / a,
                         lambda t: 1 / a + 0 * t)
w = a * rng.standard_normal(N) + b
print("linear max gap      : %.4f" % hist_gap(w, f_lin, -8, 12))

def f_sq(t):                              # X ~ U(-2,3), Y = X^2
    t = np.asarray(t, float)
    two = 1 / (5 * np.sqrt(t))            # both branches inside
    one = 1 / (10 * np.sqrt(t))           # only +sqrt(t) inside
    return np.where(t < 4, two, one)

s = rng.uniform(-2, 3, N) ** 2
print("U(-2,3)^2 max gap   : %.4f" % hist_gap(s, f_sq, 1, 9))
for t in (1.0, 4.5, 8.0):
    print("  f_Y(%.1f) = %.4f" % (t, float(f_sq(t))))
```

*Output:*

```text
lognormal area      : 1.0000
lognormal max gap   : 0.0069
linear max gap      : 0.0010
U(-2,3)^2 max gap   : 0.0017
  f_Y(1.0) = 0.2000
  f_Y(4.5) = 0.0471
  f_Y(8.0) = 0.0354
```

**Reading the output.** The lognormal density obtained from the formula integrates to $1.0000$ and agrees with the histogram of $e^Z$ to within $0.007$; the linear map $3X+2$ agrees to $0.001$. For $X\sim U(-2,3)$ and $Y=X^2$ the two-branch density $1/(5\sqrt y)$ below $4$ and the one-branch density $1/(10\sqrt y)$ above $4$ match the simulation to $0.002$; the printed values $0.2000$, $0.0471$, $0.0354$ show the drop at $y=4$.

**Complexity.** $O(N)$ for the histogram. **Edge cases:** the formula is invalid where $g'=0$ or the map is not one-to-one on the region; the density of the square diverges at $y=0$ and the grid starts at $10^{-6}$.

### 5.3 The CDF method, quantities of transformed variables

**Pseudocode.**

```text
Y <- g(X) for N simulated X; estimate P(Y <= t) by the share
of Y <= t, compare with the exact F_Y(t) (CDF method)
atoms: share of Y exactly equal to a point (clipped variables)
```

```python
import numpy as np
from math import erf, sqrt, log, exp

rng = np.random.default_rng(0)
N = 1_000_000
Phi = lambda v: 0.5 * (1 + erf(v / sqrt(2)))

def row(name, sim, exact):
    print("%-20s sim %.4f exact %.4f" % (name, sim, exact))

u = rng.uniform(size=N)
y = -np.log(u) / 2                  # Exp(2), inverse transform
row("E[-ln(U)/2]", y.mean(), 0.5)
row("P(-ln(U)/2 > 1)", (y > 1).mean(), exp(-2))

z = rng.standard_normal(N)
row("P(Z^2 <= 1)", (z**2 <= 1).mean(), 2 * Phi(1) - 1)
row("E[Z^2], Var[Z^2]", (z**2).mean(), 1.0)
row("", (z**2).var(), 2.0)
row("P(Z^2 > 3.8415)", (z**2 > 3.8415).mean(), 0.05)
row("P(e^Z <= 2)", (np.exp(z) <= 2).mean(), Phi(log(2)))
row("P(max(Z,0) = 0)", (np.maximum(z, 0) == 0).mean(), 0.5)
row("E[max(Z,0)]", np.maximum(z, 0).mean(), 1 / sqrt(2 * np.pi))

v = rng.uniform(-2, 3, N) ** 2
for t, ex in [(1, 2 / 5), (4, 4 / 5), (6, (sqrt(6) + 2) / 5)]:
    row("U(-2,3) P(X^2<=%d)" % t, (v <= t).mean(), ex)

e = rng.exponential(1, N)
row("P(sqrt(E) > 1)", (np.sqrt(e) > 1).mean(), exp(-1))
k = np.floor(e)
for j in range(3):
    ex = exp(-j) * (1 - exp(-1))
    row("P(floor(E)=%d)" % j, (k == j).mean(), ex)

ln = np.exp(0.5 * z)              # lognormal, mu 0, sigma 0.5
row("E[e^(0.5Z)]", ln.mean(), exp(0.125))
row("P(e^(0.5Z) <= 2)", (ln <= 2).mean(), Phi(log(2) / 0.5))
row("median of e^(0.5Z)", np.median(ln), 1.0)
```

*Output:*

```text
E[-ln(U)/2]          sim 0.4999 exact 0.5000
P(-ln(U)/2 > 1)      sim 0.1356 exact 0.1353
P(Z^2 <= 1)          sim 0.6838 exact 0.6827
E[Z^2], Var[Z^2]     sim 0.9981 exact 1.0000
                     sim 1.9983 exact 2.0000
P(Z^2 > 3.8415)      sim 0.0502 exact 0.0500
P(e^Z <= 2)          sim 0.7564 exact 0.7559
P(max(Z,0) = 0)      sim 0.4995 exact 0.5000
E[max(Z,0)]          sim 0.3989 exact 0.3989
U(-2,3) P(X^2<=1)    sim 0.4006 exact 0.4000
U(-2,3) P(X^2<=4)    sim 0.8005 exact 0.8000
U(-2,3) P(X^2<=6)    sim 0.8902 exact 0.8899
P(sqrt(E) > 1)       sim 0.3674 exact 0.3679
P(floor(E)=0)        sim 0.6326 exact 0.6321
P(floor(E)=1)        sim 0.2318 exact 0.2325
P(floor(E)=2)        sim 0.0857 exact 0.0855
E[e^(0.5Z)]          sim 1.1335 exact 1.1331
P(e^(0.5Z) <= 2)     sim 0.9173 exact 0.9172
median of e^(0.5Z)   sim 1.0006 exact 1.0000
```

**Reading the output.** Every simulated probability matches the exact CDF-method answer to two or three decimals: the exponential generated from a uniform, the chi-square quantities ($P(Z^2\le1)=0.6827$, mean $1$, variance $2$, $P(Z^2>3.8415)=0.05$), the lognormal ($P(e^Z\le2)=\Phi(\ln2)=0.7559$, mean $e^{0.125}=1.1331$ for $e^{0.5Z}$), the half-wave rectifier $\max(Z,0)$ (an atom of $0.5$ at zero and mean $1/\sqrt{2\pi}=0.3989$), and the integer part of an exponential, $P(\lfloor E\rfloor=j)=e^{-j}(1-e^{-1})$, which is geometric.

**Complexity.** $O(N)$. **Edge cases:** for a mixed result such as $\max(Z,0)$ the CDF has a jump; compare CDFs, not densities.

### 5.4 Convolution of densities on a grid

**Pseudocode.**

```text
f_Z(z) <- sum over x of f_X(x) f_Y(z - x) dx     (grid convolution)
compare Exp + Exp with Gamma(2, l)
compare U + U with the triangle
compare N(1,1) + N(2,4): mean 3, variance 5
```

```python
import numpy as np
from math import exp

dx = 0.001
x = np.arange(0, 20, dx)

def conv_pdf(f1, f2):
    """Grid approximation of (f1 * f2)(z) on the same grid."""
    return np.convolve(f1, f2)[: len(x)] * dx

lam = 2.0
f_exp = lam * np.exp(-lam * x)
f_sum = conv_pdf(f_exp, f_exp)
gamma2 = lam**2 * x * np.exp(-lam * x)
print("Exp+Exp max gap     : %.5f" % np.max(np.abs(f_sum - gamma2)))
tail = f_sum[x > 1].sum() * dx
print("P(Z > 1)            : %.4f vs %.4f" % (tail, 3 * exp(-2)))

xs = np.arange(0, 2, dx)
u = np.where(xs < 1, 1.0, 0.0)
tri = np.convolve(u, u)[: len(xs)] * dx
print("U+U at z=0.5, 1.0   : %.3f %.3f" % (tri[500], tri[1000]))
print("P(U+U <= 0.5)       : %.4f" % (tri[:500].sum() * dx))

t = np.arange(-15, 15, dx)
nrm = lambda m, s2: np.exp(-(t - m) ** 2 / (2 * s2)) \
    / np.sqrt(2 * np.pi * s2)
nn = np.convolve(nrm(1, 1.0), nrm(2, 4.0)) * dx
z = 2 * t[0] + dx * np.arange(len(nn))     # grid of the sum
mean = np.sum(z * nn) * dx
var = np.sum((z - mean) ** 2 * nn) * dx
print("N(1,1)+N(2,4): mean %.3f var %.3f" % (mean, var))
```

*Output:*

```text
Exp+Exp max gap     : 0.00400
P(Z > 1)            : 0.4060 vs 0.4060
U+U at z=0.5, 1.0   : 0.501 0.999
P(U+U <= 0.5)       : 0.1253
N(1,1)+N(2,4): mean 3.000 var 5.000
```

**Reading the output.** The numerical convolution of two $\text{Exp}(2)$ densities matches $\lambda^2ze^{-\lambda z}$ to within $0.004$ (the grid step $0.001$ sets the error), and the tail $P(Z>1)=3e^{-2}=0.4060$ is reproduced. The sum of two uniforms has density $z$ at $z=0.5$ ($0.501$) and $1$ at $z=1$ ($0.999$), and $P(U+U\le0.5)=0.1253$ (exact $0.125$). The sum of $N(1,1)$ and $N(2,4)$ has mean $3$ and variance $5$.

**Complexity.** $O(n^2)$ for a naive grid convolution of $n$ points (FFT gives $O(n\log n)$). **Edge cases:** the grid must cover the support of both densities, and the output index must be shifted by the starting points.

### 5.5 Two-variable transformations (Jacobian) and the Box-Muller method

**Pseudocode.**

```text
Jacobian determinant by central differences at a point
U <- A + B, V <- A / (A + B) for A, B iid Exp(1)
    expect U ~ Gamma(2,1), V ~ Uniform(0,1), U and V independent
Box-Muller: R <- sqrt(-2 ln U1), T <- 2 pi U2,
            X1 <- R cos T, X2 <- R sin T
S <- P + Q, D <- P - Q for iid N(0,1): uncorrelated
```

```python
import numpy as np
from scipy import stats

rng = np.random.default_rng(2)
N = 500_000

def num_jac_det(f, p, eps=1e-6):
    """Determinant of the numerical Jacobian of f at point p."""
    p = np.asarray(p, float)
    J = np.zeros((2, 2))
    for j in range(2):
        d = np.zeros(2); d[j] = eps
        J[:, j] = (f(p + d) - f(p - d)) / (2 * eps)
    return np.linalg.det(J)

inv = lambda uv: np.array([uv[0] * uv[1], uv[0] * (1 - uv[1])])
print("det J at (2,.3): %.4f (theory -u = -2)"
      % num_jac_det(inv, [2.0, 0.3]))

a, b = rng.exponential(1, N), rng.exponential(1, N)
U, V = a + b, a / (a + b)
ks = lambda s, *a: stats.kstest(s, *a).statistic
print("Gamma(2,1) KS D   : %.4f" % ks(U, "gamma", (2,)))
print("U(0,1) KS D       : %.4f" % ks(V, "uniform"))
print("corr(U, V)        : %.4f" % np.corrcoef(U, V)[0, 1])

u1, u2 = rng.uniform(size=N), rng.uniform(size=N)
r, th = np.sqrt(-2 * np.log(u1)), 2 * np.pi * u2
x1, x2 = r * np.cos(th), r * np.sin(th)
print("Box-Muller KS D   : %.4f %.4f"
      % (ks(x1, "norm"), ks(x2, "norm")))
print("corr(x1, x2)      : %.4f" % np.corrcoef(x1, x2)[0, 1])
print("R^2 mean (Exp 1/2): %.3f" % np.mean(r**2))

p, q = rng.standard_normal(N), rng.standard_normal(N)
s, d = p + q, p - q
print("var(s), var(d)    : %.3f %.3f" % (s.var(), d.var()))
print("corr(s, d)        : %.4f" % np.corrcoef(s, d)[0, 1])
```

*Output:*

```text
det J at (2,.3): -2.0000 (theory -u = -2)
Gamma(2,1) KS D   : 0.0013
U(0,1) KS D       : 0.0007
corr(U, V)        : 0.0017
Box-Muller KS D   : 0.0022 0.0012
corr(x1, x2)      : 0.0011
R^2 mean (Exp 1/2): 2.003
var(s), var(d)    : 2.002 1.997
corr(s, d)        : 0.0012
```

**Reading the output.** The numerical Jacobian at $(u,v)=(2,0.3)$ equals $-u=-2$. The Kolmogorov-Smirnov distances ($\le0.0022$) show that $U$ is Gamma($2,1$), $V$ is uniform and the two are uncorrelated (in fact independent). The Box-Muller outputs are standard normal and uncorrelated, and $R^2$ has mean $2$ (an exponential with rate $1/2$). Finally $P+Q$ and $P-Q$ have variance $2$ and zero correlation (for normals this means independence).

**Complexity.** $O(N)$. **Edge cases:** the Jacobian method needs a one-to-one map on the region; guard against $\ln0$ in Box-Muller by drawing $U_1$ from $(0,1]$.

---

## 6. Worked Examples and Problem Solving

### 6.1 A linear and a quadratic transformation of the standard normal

**Problem.** Let $X\sim N(0,1)$ with density $\varphi(x)=\dfrac{1}{\sqrt{2\pi}}e^{-x^2/2}$ and CDF $\Phi$. (a) Find the distribution of $W=2X+3$. (b) Find the density of $Y=X^2$, identify it, and verify it by computing $P(Y\le 1)$, $E[Y]$ and $\mathrm{Var}[Y]$.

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
print(round(float((y <= 1).mean()), 3), round(Phi(1) - Phi(-1), 3))
print(round(float((y > 3.8415).mean()), 3))
w = 2 * rng.standard_normal(N) + 3       # W = 2X + 3
print(round(float(w.mean()), 3), round(float(w.var()), 3))
```

*Output:*

```text
1.001 2.007
0.682 0.683
0.05
3.002 3.992
```

Simulation agrees with theory: mean $1.001$, variance $2.007$ for $Y$; $P(Y\le1)=0.682$; tail $0.05$; and $W$ has mean $3.002$ and variance $3.992$. Time $O(N)$, space $O(N)$.

**Interpretation.** Even though $X$ is symmetric about 0, squaring folds the negative half onto the positive half and doubles the density there; the $1/\sqrt y$ factor makes $f_Y$ blow up at $0$ because $g'(0)=0$ (the map flattens the axis near $0$, compressing a lot of probability into a short interval).

### 6.2 A discrete transformation with merging values

**Problem.** $X$ is uniform on $\{-2,-1,0,1,2\}$. Find the PMF of $Y=X^2$ and of $V=X\bmod3$, and check that each sums to $1$.

**Given.** $p_X(x)=\frac15$ for each of the five values.

**Approach.** Collect, for each output value, the inputs that map to it, and add their masses.

**Solution.** $X^2$: the value $0$ comes from $x=0$ only, $1$ from $x=\pm1$, $4$ from $x=\pm2$, so $P(Y=0)=\frac15$, $P(Y=1)=\frac25$, $P(Y=4)=\frac25$. Modulo $3$ (taking the non-negative residue): $-2\to1$, $-1\to2$, $0\to0$, $1\to1$, $2\to2$, so $P(V=0)=\frac15$, $P(V=1)=\frac25$, $P(V=2)=\frac25$. Both sum to $1$.

**Interpretation.** A many-to-one map merges outcomes, and the transformed variable is more concentrated than $X$. Note that $Y=X^2$ has $E[Y]=\frac15(0+1+1+4+4)=2$ although $(E[X])^2=0$. The program of Section 5.1 prints both PMFs.

### 6.3 Floor and square root of an exponential variable

**Problem.** $E\sim\text{Exp}(1)$. Find the PMF of $K=\lfloor E\rfloor$ and $P(\sqrt E>1)$.

**Given.** $P(E>t)=e^{-t}$ for $t\ge0$.

**Approach.** The integer part is discrete, so push the interval $[j,j+1)$ forward to the value $j$; the square root is monotone, so use the CDF method.

**Solution.** $P(K=j)=P(j\le E<j+1)=e^{-j}-e^{-(j+1)}=e^{-j}(1-e^{-1})$ for $j=0,1,2,\dots$: a geometric distribution with success probability $1-e^{-1}=0.6321$ on $\{0,1,\dots\}$. The first terms are $0.6321,0.2325,0.0855$. For the square root, $P(\sqrt E>1)=P(E>1)=e^{-1}=0.3679$.

**Interpretation.** Rounding down a continuous waiting time gives a geometric number of whole units, which is why geometric and exponential distributions are the discrete and continuous versions of the same memoryless idea. The program of Section 5.3 reproduces these numbers by simulation.

---

## 7. Comparative Analysis

### 7.1 Which method to use

| Method | Needs | Gives | Strength | Limitation |
|---|---|---|---|---|
| Discrete push-forward | discrete $X$ | PMF of $Y$ | no calculus | needs a countable support |
| CDF method | any $X$ and $g$ | $F_Y$, then $f_Y$ | always works, handles atoms and non-monotone $g$ | needs the inequality $g(X)\le y$ to be solvable |
| One-to-one PDF formula | monotone differentiable $g$ | $f_Y$ directly | one line | invalid for non-monotone $g$ |
| Many-to-one branch sum | roots of $g(x)=y$ | $f_Y$ directly | fast for $x^2$, $\lvert x\rvert$ | branches must lie in the support |
| Convolution | independent sum | density or PMF of a sum | exact | integral or double sum; heavy by hand |
| Jacobian | one-to-one map of several variables | joint density | handles $(U,V)$ jointly | determinant bookkeeping |
| Simulation | a sampler | numerical answer | any $g$ | sampling error |

### 7.2 Closure of families under sums of independent variables

| Family | Sum of independent members | Condition |
|---|---|---|
| Normal $N(\mu_i,\sigma_i^2)$ | $N(\sum\mu_i,\sum\sigma_i^2)$ | none |
| Poisson($\lambda_i$) | Poisson($\sum\lambda_i$) | none |
| Binomial($n_i,p$) | Binomial($\sum n_i,p$) | same $p$ |
| Exponential($\lambda$) | Gamma($k,\lambda$) | same rate |
| Uniform($0,1$) | triangular (not uniform) | $n=2$ |
| Geometric | negative binomial | same $p$ |

### 7.3 Monotone versus non-monotone maps

| | Monotone $g$ | Non-monotone $g$ |
|---|---|---|
| Number of branches | one | several |
| Density formula | $f_X(h(y))\lvert h'(y)\rvert$ | $\sum_kf_X(x_k)/\lvert g'(x_k)\rvert$ |
| Typical example | $aX+b$, $e^X$, $-\ln X$ | $X^2$, $\lvert X\rvert$, $\sin X$ |
| Common error | forgetting the absolute value | using one branch only |

---

## 8. Real-World Applications and Case Studies

- **Unit and scale changes.** Converting temperature, currency or log-scale measurements: $Y=aX+b$ keeps the family for the normal and changes mean and variance as in Topic 3.
- **Simulation.** Inverse-transform sampling produces any distribution from uniforms (Section 5.3); the Box-Muller transform (Section 5.5) produces normal samples from two uniforms and is the basis of many random number generators.
- **Statistics.** The chi-square law as the distribution of $Z^2$ (Section 6.1) and of sums of squares gives variance estimates and goodness-of-fit tests; the lognormal law models multiplicative growth (prices, file sizes).
- **Signal processing.** Rectifiers and clipping circuits transform a signal into a variable with an atom at $0$ ($\max(Z,0)$ in Section 5.3).
- **Reliability and queueing.** The total time of several sequential stages is a convolution; $k$ exponential stages give a Gamma (Erlang) distribution; merging independent Poisson streams adds the rates.
- **Machine learning.** Normalizing flows and the reparameterization trick express a random sample as a differentiable transformation of a simple base variable, with the density transformed by the Jacobian formula (Section 2.7).

*Case study: fixed-point quantization noise (supplementary).* A signal $X$ uniform on an interval is rounded to the nearest multiple of a step $\Delta$. The rounding error is uniform on $(-\Delta/2,\Delta/2)$ with variance $\Delta^2/12$, and the total error of $n$ independent roundings is, by the convolution results of Section 2.6 and the central limit theorem, approximately normal with variance $n\Delta^2/12$: a standard error budget in digital filter design.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Forgetting the Jacobian factor $|h'(y)|$. Writing $f_Y(y)=f_X(h(y))$ does not integrate to 1 in general. Test: $Y=2X$ with $X\sim U(0,1)$ must give density $1/2$ on $(0,2)$, not $1$. Also remember the absolute value for decreasing $g$; a negative density is the signal that you dropped it.

> **Watch Out:** Using the one-to-one formula for $Y=X^2$ (or $|X|$, $\sin X$) with a single inverse. One branch gives half the density. Equally, do not blindly add *both* branches when one of $\pm\sqrt y$ lies outside the support of $X$: for $X\sim U(-2,3)$ and $4<y<9$, only $x=+\sqrt y$ survives.

> **Watch Out:** Assuming $E[g(X)]=g(E[X])$ or that a function of a normal is normal. For $X\sim N(0,1)$, $E[X^2]=1\neq(E[X])^2=0$; in general $E[g(X)]=\int g(x)f_X(x)\,dx$ and, for convex $g$, $E[g(X)]\ge g(E[X])$ (Jensen). Only **linear** maps preserve normality. When asked for $E[g(X)]$ alone, integrate against $f_X$; no need to find $f_Y$ first.

> **Watch Out:** Reversing the inequality for a decreasing map. For $g(x)=-x$ or $g(x)=1/x$ on positive $x$, $g(X)\le y$ becomes $X\ge h(y)$, so $F_Y(y)=1-F_X(h(y))$ and the density keeps its sign only because of the absolute value $|h'|$.

> **Watch Out:** Treating a transformed variable with an atom as continuous. $\max(Z,0)$ puts probability $0.5$ exactly at $0$; its CDF jumps there and no density formula applies at that point (Section 5.3). Always check whether $g$ is constant on an interval of positive probability.

> **Watch Out:** Taking convolution limits over all of $\mathbb{R}$. The integrand $f_X(x)f_Y(z-x)$ is non-zero only where both arguments lie in their supports (for two $U(0,1)$ variables the limits change at $z=1$, which is why the density is triangular and not a single formula).

> **Watch Out:** Calling two functions of the same variable independent. $S=P+Q$ and $D=P-Q$ for independent normals are uncorrelated and in fact independent, but $X$ and $X^2$ are strongly dependent. Independence of $U$ and $V$ must be checked from the joint density (Jacobian), not assumed.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (CDF method, three quick transformations).** Let $X\sim U(0,1)$. (a) Show $Y=-\ln(X)/\lambda$ ($\lambda>0$) is $\mathrm{Exp}(\lambda)$. (b) Find the density of $Y=X^2$. (c) If instead $X\sim N(0,1)$ and $Y=e^X$, find $P(Y\le2)$.

*Solution.* (a) $Y>0$. For $y>0$: $F_Y(y)=P(-\ln X\le\lambda y)=P(X\ge e^{-\lambda y})=1-e^{-\lambda y}$, because $P(X\ge a)=1-a$ for $a\in(0,1)$. This is the $\mathrm{Exp}(\lambda)$ CDF. (This is inverse-transform sampling: take uniform draws, apply $F^{-1}$.) For $\lambda=2$: $E[Y]=0.5$, $P(Y>1)=e^{-2}=0.1353$ (the simulation of Section 5.3 gives $0.4999$ and $0.1356$).

(b) $Y\in(0,1)$. $F_Y(y)=P(X^2\le y)=P(X\le\sqrt y)=\sqrt y$ (only $X\ge0$ matters). Hence $f_Y(y)=\dfrac{1}{2\sqrt y}$, $0<y<1$. Check: $\int_0^1\frac{dy}{2\sqrt y}=\sqrt y\,\big|_0^1=1$.

(c) $F_Y(y)=P(e^X\le y)=P(X\le\ln y)=\Phi(\ln y)$ for $y>0$, so $f_Y(y)=\varphi(\ln y)/y$ (lognormal). $P(Y\le2)=\Phi(\ln2)=\Phi(0.6931)=0.7559$.

**Question 2 (many-to-one with partial branches).** $X\sim U(-2,3)$ and $Y=X^2$. Find $f_Y$, then $F_Y(1)$, $F_Y(4)$ and $F_Y(6)$.

*Solution.* $f_X=\tfrac15$ on $(-2,3)$. $Y$ takes values in $(0,9)$ (as $x=3$ gives 9). For given $y$ the roots are $\pm\sqrt y$ and $|g'|=2\sqrt y$.

- $0<y<4$: $\sqrt y<2$, so both $\sqrt y$ and $-\sqrt y$ lie in $(-2,3)$:
  $$f_Y(y)=\frac{1/5}{2\sqrt y}+\frac{1/5}{2\sqrt y}=\frac{1}{5\sqrt y}.$$
- $4<y<9$: $-\sqrt y<-2$ is outside the support, only $+\sqrt y\in(2,3)$ counts:
  $$f_Y(y)=\frac{1/5}{2\sqrt y}=\frac{1}{10\sqrt y}.$$

Check: $\int_0^4\frac{dy}{5\sqrt y}=\frac{2\cdot2}{5}=\frac45$ and $\int_4^9\frac{dy}{10\sqrt y}=\frac{2(3-2)}{10}=\frac15$; total $1$.

CDF values:

- $F_Y(1)=P(-1\le X\le1)=\frac25$.
- $F_Y(4)=P(-2\le X\le2)=\frac45$.
- $F_Y(6)=\frac45+\int_4^6\frac{dy}{10\sqrt y}=\frac45+\frac{\sqrt6-2}{5}=\frac{\sqrt6+2}{5}=0.8899$.

Simulation of $10^6$ draws gives $0.400,\ 0.799,\ 0.890$, in agreement:

```python
import numpy as np
from math import sqrt

rng = np.random.default_rng(4)
N = 1_000_000
v = rng.uniform(-2, 3, N) ** 2
for t, ex in [(1, 2/5), (4, 4/5), (6, (sqrt(6) + 2) / 5)]:
    print(t, round(float((v <= t).mean()), 3), round(ex, 3))
```

*Output:*

```text
1 0.4 0.4
4 0.799 0.8
6 0.89 0.89
```

*Contrast:* for $X\sim U(-1,1)$, $Y=X^2$ has $f_Y=\frac{1}{2\sqrt y}$ on $(0,1)$, and $|X|\sim U(0,1)$ (two branches, $|g'|=1$, $\tfrac12+\tfrac12=1$).

**Question 3 (sums of independent variables).** (a) Two fair dice are rolled; find the PMF of the sum at $2$, $7$ and $12$. (b) $X,Y$ iid $\mathrm{Exp}(\lambda)$; find the density of $Z=X+Y$ and, for $\lambda=2$, $P(Z>1)$. (c) $X,Y$ iid $U(0,1)$; find $P(X+Y\le 0.5)$.

*Solution.* (a) $p_Z(z)=\sum_x\frac16\cdot\frac16\,\mathbf 1\{1\le z-x\le6\}$: number of valid $x$ over $36$. $z=2$: one pair, $\frac1{36}$; $z=7$: six pairs, $\frac16$; $z=12$: one pair, $\frac1{36}$.

(b) For $z>0$ both densities are positive only when $0<x<z$:
$$f_Z(z)=\int_0^z\lambda e^{-\lambda x}\,\lambda e^{-\lambda(z-x)}\,dx=\lambda^2e^{-\lambda z}\int_0^z dx=\lambda^2ze^{-\lambda z}.$$
This is $\mathrm{Gamma}(2,\lambda)$. For $\lambda=2$,
$$P(Z>1)=\int_1^\infty4ze^{-2z}dz=\Big[-(2z+1)e^{-2z}\Big]_1^\infty=3e^{-2}=0.4060.$$
(The grid convolution of Section 5.4 gives $0.4060$.)

(c) $f_Z(z)=z$ on $(0,1)$ (convolution limits $0<x<z$), so $P(Z\le0.5)=\int_0^{0.5}z\,dz=0.125$. Geometrically this is the area of a triangle with legs $0.5$ in the unit square. (The grid convolution gives $0.1253$.)

**Question 4 (the lognormal distribution).** If $X\sim N(0,1)$ and $Y=e^{0.5X}$, find the CDF, the median, $E[Y]$ and $P(Y\le2)$.

*Solution.* $F_Y(y)=P(e^{0.5X}\le y)=P(X\le2\ln y)=\Phi(2\ln y)$ for $y>0$. Median: $\Phi(2\ln y)=0.5\Rightarrow\ln y=0$, so the median is $1$. $P(Y\le2)=\Phi(2\ln2)=\Phi(1.3863)=0.9172$. Mean: $E[e^{0.5X}]$ is the normal MGF at $t=0.5$, $e^{t^2/2}=e^{0.125}=1.1331$, larger than the median because of right skew (Section 5.3 confirms $1.1331$, $0.9172$ and $1.0$).

**Question 5 (a rectifier: transformation with an atom).** $Z\sim N(0,1)$ and $Y=\max(Z,0)$. Find $P(Y=0)$, the CDF of $Y$, and $E[Y]$.

*Solution.* $Y=0$ exactly when $Z\le0$, so $P(Y=0)=\frac12$. For $y>0$, $F_Y(y)=P(Z\le y)=\Phi(y)$; for $y<0$, $F_Y=0$. The CDF jumps from $0$ to $\frac12$ at $y=0$ and then follows $\Phi$: a mixed variable. $E[Y]=\int_0^\infty z\varphi(z)dz=\varphi(0)=\frac1{\sqrt{2\pi}}=0.3989$. (The atom contributes $0\cdot\frac12$.) The simulation of Section 5.3 gives $0.4995$ for the atom and $0.3989$ for the mean.

**Question 6 (Poisson convolution).** $X\sim\text{Poisson}(2)$ and $Y\sim\text{Poisson}(3)$ are independent. Show that $X+Y\sim\text{Poisson}(5)$ and evaluate $P(X+Y=4)$.

*Solution.* $P(X+Y=n)=\sum_{k=0}^nP(X=k)P(Y=n-k)=\sum_k\frac{e^{-\lambda_1}\lambda_1^k}{k!}\frac{e^{-\lambda_2}\lambda_2^{n-k}}{(n-k)!}=\frac{e^{-(\lambda_1+\lambda_2)}}{n!}\sum_k\binom nk\lambda_1^k\lambda_2^{n-k}=\frac{e^{-(\lambda_1+\lambda_2)}(\lambda_1+\lambda_2)^n}{n!}$ by the binomial theorem. For $n=4$: $e^{-5}5^4/24=0.175467$, the value printed in Section 5.1 both by the convolution sum and by the Poisson($5$) formula.

**Question 7 (Box-Muller: from uniforms to independent normals).** Let $U_1,U_2$ be independent uniform on $(0,1)$ and $R=\sqrt{-2\ln U_1}$, $\Theta=2\pi U_2$. Show that $X_1=R\cos\Theta$ and $X_2=R\sin\Theta$ are independent $N(0,1)$.

*Solution.* $R^2=-2\ln U_1$, so $P(R^2>t)=P(U_1<e^{-t/2})=e^{-t/2}$: $R^2\sim\text{Exp}(\frac12)$ (mean $2$, as printed in Section 5.5), with density $\frac12e^{-r^2/2}\cdot2r\,dr$ for $R$, i.e. $f_R(r)=re^{-r^2/2}$. $\Theta$ is uniform on $(0,2\pi)$ and independent of $R$. The joint density in polar form is $\frac{1}{2\pi}re^{-r^2/2}dr\,d\theta$; the Cartesian area element is $dx_1dx_2=r\,dr\,d\theta$ (the Jacobian of Section 4.7), so $f(x_1,x_2)=\frac1{2\pi}e^{-(x_1^2+x_2^2)/2}=\varphi(x_1)\varphi(x_2)$, a product of two standard normal densities. $\blacksquare$

**Question 8 (sum and ratio of exponentials by the Jacobian method).** $A,B$ iid $\text{Exp}(1)$. Let $U=A+B$ and $V=A/(A+B)$. Find the joint density and show that $U$ and $V$ are independent.

*Solution.* The inverse map is $A=UV$, $B=U(1-V)$ with Jacobian determinant $\det\begin{pmatrix}v&u\\1-v&-u\end{pmatrix}=-uv-u(1-v)=-u$, so $\lvert\det J\rvert=u$. The joint density of $(A,B)$ is $e^{-(a+b)}=e^{-u}$ on the positive quadrant, hence $f_{U,V}(u,v)=ue^{-u}\cdot1$ for $u>0$, $0<v<1$. It factors into $ue^{-u}$ (the Gamma($2,1$) density) times $1$ (the uniform density), so $U$ and $V$ are independent, with $U\sim\text{Gamma}(2,1)$ and $V\sim U(0,1)$. The program of Section 5.5 prints the determinant $-2$ at $u=2$ and the near-zero KS distances.

---

## 11. Independent Practice Questions

1. Prove the one-to-one PDF formula for a strictly **decreasing** differentiable $g$ starting from the definition of the CDF. Then let $X$ have density $f_X(x)=2x$ on $(0,1)$ and find the densities of $Y=-\ln X$ and $W=1/X$, naming the distribution of $Y$ if it is standard.

2. Let $X\sim U(-1,2)$. Find the density and CDF of $Y=X^2$ and of $Z=|X|$ (take care with the ranges of $y$ where the number of inverse branches changes), and compute $P(Y>1)$ and $E[Y]$ in two ways: from $f_Y$ and directly from $f_X$.

3. Let $X\sim\mathrm{Exp}(1)$ and $Y\sim\mathrm{Exp}(2)$ be independent (rates 1 and 2). Using convolution, find the density of $S=X+Y$ and verify that it integrates to 1. Then, using the CDF method, find the density of the ratio $R=X/Y$.

4. Let $\Theta$ be uniform on $(-\pi/2,\pi/2)$ and $Y=\tan\Theta$. Derive the density of $Y$ with the one-to-one formula, name the distribution, and explain why $E[Y]$ does not exist even though the density is symmetric about $0$.

5. Let $X_1,X_2$ be independent $U(0,1)$ variables and let $M=\max(X_1,X_2)$ and $L=\min(X_1,X_2)$. Use the CDF method to find the densities of $M$ and $L$, compute $E[M]$ and $E[L]$, and verify that $E[M]+E[L]=1$. State, with a reason, whether $M$ and $L$ are independent.

---

## 12. Quick Revision Sheet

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
| Box-Muller | $\sqrt{-2\ln U_1}(\cos2\pi U_2,\sin2\pi U_2)$: iid $N(0,1)$ |

### Traps

- Missing $\lvert h'\rvert$ or its absolute value.
- One branch only for $X^2$, or two branches where one is outside the support.
- Convolution limits ignoring where both densities are positive.
- $E[g(X)]\ne g(E[X])$ unless $g$ is linear; compute $E[g(X)]=\int g f_X$ directly.
- Atoms: a function that is constant on an interval produces a point mass.

### Supplementary (not core)

- Jacobian method; auxiliary variable trick; reparameterisation trick; normalising flows.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 2 (CDF, PDF, PMF); Topic 3 (LOTUS and moments); the chain rule and change of variables in integrals.

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 5, multiple random variables | joint transformations, sums and the Jacobian in two variables, conditional distributions |
| Topic 6, inequalities and convergence | the distribution of the sample mean and the central limit theorem rest on convolutions of many variables |
| Topics 7 to 9, estimation | chi-square, $t$ and $F$ distributions are transformations of normal variables; the likelihood of a transformed model needs the Jacobian |
| Topics 10 and 11, intervals and tests | pivotal quantities are transformations with a known distribution |
| EAI 6103 | normalizing flows, VAEs (reparameterization trick) and diffusion models use transformations of a simple base distribution |

**Suggested reading (established textbooks).**

- D. P. Bertsekas and J. N. Tsitsiklis, *Introduction to Probability* (derived distributions, Chapter 4).
- S. Ross, *A First Course in Probability* (functions of random variables, Chapter 5; sums, Chapter 6).
- G. Casella and R. L. Berger, *Statistical Inference* (transformations, Section 2.1 and Section 4.3).
- L. Devroye, *Non-Uniform Random Variate Generation* (inverse transform, Box-Muller; supplementary).
