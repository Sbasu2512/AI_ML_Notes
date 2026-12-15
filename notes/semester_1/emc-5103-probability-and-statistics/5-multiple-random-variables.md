# Multiple Random Variables

*EMC 5103 – Probability and Statistics*

> **Intuition:** One random variable describes one measurement; real problems involve several measured together (height and weight, two sensor readings, the features of a data point). The **joint distribution** is the complete map of how likely every combination is. From that single map you can recover each variable alone (**marginals**), each variable once the other is known (**conditionals**), and how strongly they move together (**covariance**). If knowing one tells you nothing about the other, the map factorises into a product: the variables are **independent**.

## 1. Joint Distributions

Let $X$ and $Y$ be random variables defined on the same sample space. The pair $(X,Y)$ is a **random vector**.

### Joint CDF

$$F_{X,Y}(x,y)=P(X\le x,\ Y\le y)$$

Properties: non-decreasing in each argument; $F(-\infty,y)=F(x,-\infty)=0$; $F(\infty,\infty)=1$; and the probability of a rectangle is

$$P(a<X\le b,\ c<Y\le d)=F(b,d)-F(a,d)-F(b,c)+F(a,c).$$

(Inclusion–exclusion: subtract the two strips, add back the corner subtracted twice.)

### Joint PMF (discrete)

$$p_{X,Y}(x,y)=P(X=x,\ Y=y),\qquad p\ge0,\quad \sum_x\sum_y p(x,y)=1.$$

For any event $A\subseteq\mathbb{R}^2$: $P((X,Y)\in A)=\sum_{(x,y)\in A}p(x,y)$.

### Joint PDF (continuous)

$f_{X,Y}$ is a function with $f\ge0$ and

$$P((X,Y)\in A)=\iint_A f_{X,Y}(x,y)\,dx\,dy,\qquad \iint_{\mathbb{R}^2}f=1,\qquad f(x,y)=\frac{\partial^2F}{\partial x\,\partial y}.$$

The density is a *height* over the plane and probability is a *volume* under it; $f$ itself is not a probability and may exceed 1. Always take the support into account: the integration region is where $f>0$ intersected with the event.

## 2. Marginal Distributions

The marginal of $X$ is what you see if you ignore $Y$: sum (or integrate) the joint over all values of $Y$.

$$p_X(x)=\sum_y p_{X,Y}(x,y),\qquad f_X(x)=\int_{-\infty}^{\infty}f_{X,Y}(x,y)\,dy.$$

Reason: $\{X=x\}$ is the disjoint union over $y$ of $\{X=x,Y=y\}$ (law of total probability, Topic 1). In a joint table, marginals are the row and column totals, written in the margins, which is the origin of the name.

**The joint determines the marginals, but not conversely.** Many different joints share the same marginals; the extra information is the *dependence*.

```mermaid
flowchart LR
    J["Joint f(x,y)"] -->|"integrate over y"| MX["Marginal f_X(x)"]
    J -->|"integrate over x"| MY["Marginal f_Y(y)"]
    J -->|"divide by marginal"| C["Conditional f(y given x)"]
    MX --> C
    MX -.->|"marginals alone cannot rebuild J"| J
```

## 3. Conditional Distributions

Directly from the definition $P(A\mid B)=P(A\cap B)/P(B)$:

$$p_{Y\mid X}(y\mid x)=\frac{p_{X,Y}(x,y)}{p_X(x)},\qquad f_{Y\mid X}(y\mid x)=\frac{f_{X,Y}(x,y)}{f_X(x)}\quad(\text{where }p_X(x)>0\text{ or }f_X(x)>0).$$

Interpretation: fix $X=x$, take the slice of the joint surface at that $x$, and rescale it by $f_X(x)$ so that it integrates to 1. For continuous $X$ the event $\{X=x\}$ has probability 0, so the formula is a *definition* that behaves correctly (it is the limit of conditioning on $x<X<x+dx$).

Consequences:

- **Multiplication rule:** $f_{X,Y}(x,y)=f_{Y\mid X}(y\mid x)\,f_X(x)=f_{X\mid Y}(x\mid y)\,f_Y(y)$.
- **Bayes for densities:** $f_{X\mid Y}(x\mid y)=\dfrac{f_{Y\mid X}(y\mid x)f_X(x)}{f_Y(y)}$, with $f_Y(y)=\int f_{Y\mid X}(y\mid x)f_X(x)dx$.
- Each conditional is a genuine distribution: $\int f_{Y\mid X}(y\mid x)dy=1$ for every fixed $x$.

## 4. Independence of Random Variables

$X$ and $Y$ are **independent** if every event about $X$ is independent of every event about $Y$. Equivalent working criteria:

$$F_{X,Y}(x,y)=F_X(x)F_Y(y)\iff p_{X,Y}=p_Xp_Y\ (\text{discrete})\iff f_{X,Y}=f_Xf_Y\ (\text{continuous}),$$

for all $x,y$. Also equivalent: $f_{Y\mid X}(y\mid x)=f_Y(y)$ for all $x$ (conditioning does nothing).

**Factorisation criterion.** $X,Y$ are independent iff $f_{X,Y}(x,y)=g(x)\,h(y)$ for *some* functions $g,h$ **and the support is a rectangle** (a product set $A\times B$). The functions need not themselves be densities; the normalising constants can be fixed afterwards.

> The rectangle condition is essential. $f(x,y)=2$ on the triangle $0<x<y<1$ looks like a product of constants but the support couples $x$ and $y$ (knowing $x$ restricts $y>x$), so $X,Y$ are dependent.

Consequences of independence: $E[XY]=E[X]E[Y]$, $\mathrm{Cov}(X,Y)=0$, $\mathrm{Var}(X+Y)=\mathrm{Var}X+\mathrm{Var}Y$, $E[g(X)h(Y)]=E[g(X)]E[h(Y)]$, and the MGF of the sum factorises.

## 5. Expectation of Functions of Several Variables

$$E[g(X,Y)]=\sum_x\sum_y g(x,y)\,p(x,y)\quad\text{or}\quad\iint g(x,y)f(x,y)\,dx\,dy.$$

Linearity holds with **no independence assumption**: $E[aX+bY]=aE[X]+bE[Y]$.

## 6. Conditional Expectation and Conditional Variance *(Supporting)*

For fixed $x$, the conditional distribution has a mean and a variance:

$$E[Y\mid X=x]=\int y\,f_{Y\mid X}(y\mid x)\,dy,\qquad \mathrm{Var}(Y\mid X=x)=E[Y^2\mid X=x]-\big(E[Y\mid X=x]\big)^2.$$

Writing $\psi(x)=E[Y\mid X=x]$, the random variable $E[Y\mid X]=\psi(X)$ is the best prediction of $Y$ from $X$ in mean-square sense. Two laws:

| Law | Statement | Reason |
|---|---|---|
| Tower (total expectation) | $E[Y]=E\big[E[Y\mid X]\big]$ | average the slice means weighted by $f_X$ |
| Total variance (Eve's law) | $\mathrm{Var}(Y)=E\big[\mathrm{Var}(Y\mid X)\big]+\mathrm{Var}\big(E[Y\mid X]\big)$ | variance = average spread inside slices + spread of the slice means |

Proof of the tower law: $E[Y]=\iint y f(x,y)\,dy\,dx=\int\Big(\int y f_{Y\mid X}(y\mid x)dy\Big)f_X(x)dx=\int\psi(x)f_X(x)dx$. For the variance law, expand $E[Y^2]=E\big[E[Y^2\mid X]\big]=E\big[\mathrm{Var}(Y\mid X)+\psi(X)^2\big]$ and subtract $(E[Y])^2=(E[\psi(X)])^2$.

## 7. Covariance and Correlation

**Covariance** measures the tendency of the two variables to move together about their means:

$$\mathrm{Cov}(X,Y)=E\big[(X-\mu_X)(Y-\mu_Y)\big]=E[XY]-E[X]E[Y].$$

Positive: large $X$ tends to come with large $Y$. Negative: large $X$ with small $Y$. Zero: no *linear* tendency.

**Properties:** symmetric; $\mathrm{Cov}(X,X)=\mathrm{Var}(X)$; $\mathrm{Cov}(aX+b,\,cY+d)=ac\,\mathrm{Cov}(X,Y)$; bilinear; and

$$\mathrm{Var}(X+Y)=\mathrm{Var}X+\mathrm{Var}Y+2\,\mathrm{Cov}(X,Y),\qquad \mathrm{Var}\Big(\sum_i X_i\Big)=\sum_i\mathrm{Var}X_i+2\sum_{i<j}\mathrm{Cov}(X_i,X_j).$$

**Correlation coefficient** removes the units:

$$\rho_{XY}=\frac{\mathrm{Cov}(X,Y)}{\sigma_X\sigma_Y},\qquad -1\le\rho\le1.$$

*Why $|\rho|\le1$.* For any real $t$, $0\le\mathrm{Var}(X-tY)=\sigma_X^2-2t\,\mathrm{Cov}+t^2\sigma_Y^2$. A non-negative quadratic in $t$ has discriminant $\le0$: $4\mathrm{Cov}^2-4\sigma_X^2\sigma_Y^2\le0$, i.e. $\mathrm{Cov}^2\le\sigma_X^2\sigma_Y^2$ (Cauchy–Schwarz). Equality iff $Y=aX+b$ exactly.

**Interpretation.**

| $\rho$ | Meaning |
|---|---|
| $+1$ / $-1$ | exact increasing / decreasing linear relation |
| near $0$ | weak or no *linear* relation |
| $\lvert\rho\rvert$ moderate | scatter around a line; $\rho^2$ = fraction of $\mathrm{Var}(Y)$ explained by the best linear predictor |

**Independent $\Rightarrow$ uncorrelated, but not conversely.** Zero covariance says only "no linear trend". Example: $X\sim U(-1,1)$, $Y=X^2$. Then $E[XY]=E[X^3]=0$ and $E[X]=0$, so $\mathrm{Cov}=0$, yet $Y$ is a function of $X$. (An important exception: for jointly **normal** variables, uncorrelated does imply independent.)

## 8. Sums of Random Variables

Recall from Topic 4: for independent $X,Y$ the PMF/PDF of $Z=X+Y$ is the convolution
$p_Z(z)=\sum_xp_X(x)p_Y(z-x)$, $f_Z(z)=\int f_X(x)f_Y(z-x)dx$.

*Intuition:* to reach total $z$, $X$ takes some value $x$ and $Y$ must supply the rest $z-x$; add up all ways, weighting by probability. Graphically, one density is flipped and slid across the other; the sum density is the overlap area at each shift, which is why sums are *smoother* and *wider* than the parts.

Without independence the convolution is invalid, but **mean and variance rules still hold**:

$$E[X+Y]=E[X]+E[Y]\ (\text{always}),\qquad \mathrm{Var}(X+Y)=\mathrm{Var}X+\mathrm{Var}Y+2\mathrm{Cov}(X,Y).$$

For the general (dependent) case find the distribution of $Z$ from the joint: $F_Z(z)=\iint_{x+y\le z}f(x,y)\,dx\,dy$.

## 9. Computation with a Joint Table

```python
import numpy as np

# rows: X in {0,1}; columns: Y in {0,1,2}
p = np.array([[0.10, 0.20, 0.10],
              [0.20, 0.10, 0.30]])
xs, ys = np.array([0, 1]), np.array([0, 1, 2])

px, py = p.sum(axis=1), p.sum(axis=0)       # marginals
EX, EY = xs @ px, ys @ py
EXY = xs @ p @ ys                           # sum x*y*p(x,y)
cov = EXY - EX * EY
rho = cov / np.sqrt((xs**2 @ px - EX**2) * (ys**2 @ py - EY**2))
print(px, py)                    # [0.4 0.6] [0.3 0.3 0.4]
print(round(EXY, 2), round(cov, 2), round(rho, 4))
# 0.7 0.04 0.0983
print(np.allclose(p, np.outer(px, py)))     # False: dependent
```

Time $O(mn)$ for an $m\times n$ table. Marginals are single passes along each axis.

## Worked Example

**Problem.** The joint density of $(X,Y)$ is

$$f(x,y)=x+y,\qquad 0\le x\le1,\ 0\le y\le1,$$

and $0$ otherwise. Find (a) that it is a valid density and its joint CDF, (b) the marginals, (c) $f_{Y\mid X}$ and $E[Y\mid X=x]$, (d) $P(X+Y\le1)$, (e) $\mathrm{Cov}(X,Y)$ and $\rho$, (f) whether $X,Y$ are independent.

**Approach.** Integrate the joint to get everything; use the unit-square support to set limits.

**(a) Validity and CDF.**

$$\int_0^1\!\!\int_0^1(x+y)\,dy\,dx=\int_0^1\Big(x+\tfrac12\Big)dx=\tfrac12+\tfrac12=1.\ \checkmark$$

For $0\le x,y\le1$:

$$F(x,y)=\int_0^x\!\!\int_0^y(s+t)\,dt\,ds=\int_0^x\Big(sy+\tfrac{y^2}{2}\Big)ds=\frac{x^2y+xy^2}{2}.$$

**(b) Marginals.**

$$f_X(x)=\int_0^1(x+y)\,dy=x+\tfrac12,\qquad f_Y(y)=y+\tfrac12\quad(0\le\cdot\le1).$$

Check: $\int_0^1(x+\tfrac12)dx=1$.

**(c) Conditional.** For $0\le x\le1$,

$$f_{Y\mid X}(y\mid x)=\frac{x+y}{x+\tfrac12},\quad0\le y\le1.$$

$$E[Y\mid X=x]=\frac{1}{x+\frac12}\int_0^1y(x+y)\,dy=\frac{x/2+1/3}{x+1/2}=\frac{3x+2}{6x+3}.$$

E.g. $E[Y\mid X=0]=\tfrac23$ and $E[Y\mid X=1]=\tfrac59$: the larger $X$ is, the smaller the expected $Y$ (negative dependence).

**(d) $P(X+Y\le1)$.** The region is the triangle $0\le y\le1-x$:

$$\int_0^1\!\!\int_0^{1-x}(x+y)\,dy\,dx=\int_0^1\Big[x(1-x)+\tfrac{(1-x)^2}{2}\Big]dx=\int_0^1\frac{1-x^2}{2}\,dx=\frac12\Big(1-\frac13\Big)=\frac13.$$

**(e) Covariance.**

$$E[X]=\int_0^1x\Big(x+\tfrac12\Big)dx=\tfrac13+\tfrac14=\tfrac7{12}=E[Y]\ (\text{by symmetry}).$$

$$E[XY]=\int_0^1\!\!\int_0^1xy(x+y)\,dy\,dx=\int_0^1\Big(\tfrac{x^2}{2}+\tfrac{x}{3}\Big)dx=\tfrac16+\tfrac16=\tfrac13.$$

$$\mathrm{Cov}(X,Y)=\tfrac13-\Big(\tfrac7{12}\Big)^2=\tfrac{48-49}{144}=-\tfrac1{144}.$$

$E[X^2]=\int_0^1x^2(x+\tfrac12)dx=\tfrac14+\tfrac16=\tfrac5{12}$, so $\mathrm{Var}X=\tfrac5{12}-\tfrac{49}{144}=\tfrac{11}{144}=\mathrm{Var}Y$. Hence

$$\rho=\frac{-1/144}{11/144}=-\frac1{11}\approx-0.0909.$$

**(f) Independence.** $f_Xf_Y=(x+\tfrac12)(y+\tfrac12)\ne x+y$ (e.g. at $x=y=0$: $\tfrac14\ne0$). Also $\mathrm{Cov}\ne0$. So $X,Y$ are **dependent**, although the correlation is small. Note the support is a rectangle, but $x+y$ does not factorise as $g(x)h(y)$.

**Tower-law check.** $E\big[E[Y\mid X]\big]=\int_0^1\frac{3x+2}{6x+3}\,(x+\tfrac12)dx=\int_0^1\frac{3x+2}{6}dx=\tfrac14+\tfrac13=\tfrac7{12}=E[Y]$ (verified).

**Interpretation.** The weak negative correlation $-1/11$ matches the gentle downward slope of $E[Y\mid X=x]$ from $2/3$ to $5/9$. A numerical integration reproduces $E[X]=0.5833$, $E[XY]=0.3333$, $\mathrm{Var}X=0.0764$, $P(X+Y\le1)=0.3333$.

## Common Mistakes

> **Watch Out:** Concluding independence from a product-looking formula without checking the support. $f(x,y)=2$ on $0<x<y<1$ has no visible coupling but the triangular support makes $X,Y$ dependent ($E[Y\mid X=x]=(1+x)/2$ varies with $x$). A product form is valid only on a **rectangle**.

> **Watch Out:** Treating zero correlation as independence. $X\sim U(-1,1)$ and $Y=X^2$ are perfectly dependent yet uncorrelated. Correlation detects only linear association. The implication holds one way only (independent $\Rightarrow$ uncorrelated), except for jointly normal variables.

> **Watch Out:** Using $\mathrm{Var}(X+Y)=\mathrm{Var}X+\mathrm{Var}Y$ without independence (or at least zero covariance), or using the convolution formula for dependent variables. Without independence add $2\,\mathrm{Cov}(X,Y)$. Also, a marginal is obtained by integrating over the *other* variable's full range for that $x$ (for a non-rectangular support the limits depend on $x$).

## Solved Practice Questions

### Q1 (discrete joint table)

The joint PMF of $X\in\{0,1\}$ and $Y\in\{0,1,2\}$ is

| | $Y=0$ | $Y=1$ | $Y=2$ |
|---|---|---|---|
| $X=0$ | 0.10 | 0.20 | 0.10 |
| $X=1$ | 0.20 | 0.10 | 0.30 |

Find the marginals, $P(X+Y\le1)$, $E[Y\mid X=1]$, $\mathrm{Cov}(X,Y)$, $\rho$, and decide on independence.

**Solution.** Row totals: $p_X(0)=0.4$, $p_X(1)=0.6$. Column totals: $p_Y=(0.3,\,0.3,\,0.4)$.

$P(X+Y\le1)=p(0,0)+p(0,1)+p(1,0)=0.10+0.20+0.20=0.50$.

$p_{Y\mid X}(y\mid1)=p(1,y)/0.6=(\tfrac13,\tfrac16,\tfrac12)$, so $E[Y\mid X=1]=0+\tfrac16+1=\tfrac76$. (For comparison $E[Y\mid X=0]=(0.2+0.2)/0.4=1$.)

$E[X]=0.6$, $E[Y]=0.3+0.8=1.1$, $E[XY]=1(0.10)+2(0.30)=0.70$, so $\mathrm{Cov}=0.70-0.66=0.04$.
$\mathrm{Var}X=0.6-0.36=0.24$, $E[Y^2]=0.3+1.6=1.9$, $\mathrm{Var}Y=1.9-1.21=0.69$:

$$\rho=\frac{0.04}{\sqrt{0.24\times0.69}}=\frac{0.04}{0.4069}=0.0983.$$

Independence fails: $p(0,0)=0.10\ne p_X(0)p_Y(0)=0.4\times0.3=0.12$. One violated cell is enough. (Code in Section 9 confirms every value.)

### Q2 (non-rectangular support, conditional and total variance)

$f(x,y)=2$ on $0<x<y<1$. Find the marginals, $E[Y\mid X=x]$, $\mathrm{Cov}(X,Y)$ and $\rho$.

**Solution.** The triangle has area $\tfrac12$, so $f=2$ is valid. For fixed $x$, $y$ runs from $x$ to $1$; for fixed $y$, $x$ runs from $0$ to $y$:

$$f_X(x)=\int_x^12\,dy=2(1-x),\qquad f_Y(y)=\int_0^y2\,dx=2y.$$

Given $X=x$: $f_{Y\mid X}=\dfrac{2}{2(1-x)}=\dfrac1{1-x}$ on $(x,1)$, i.e. $Y\mid X=x\sim U(x,1)$ and $E[Y\mid X=x]=\dfrac{1+x}{2}$, $\mathrm{Var}(Y\mid X=x)=\dfrac{(1-x)^2}{12}$.

$E[X]=\int_0^1 2x(1-x)dx=\tfrac13$, $E[Y]=\int_0^12y^2dy=\tfrac23$ (tower check: $E[\frac{1+X}{2}]=\frac{1+1/3}{2}=\frac23$, verified).

$E[XY]=\int_0^1\!\!\int_0^y2xy\,dx\,dy=\int_0^1y^3dy=\tfrac14$, so $\mathrm{Cov}=\tfrac14-\tfrac13\cdot\tfrac23=\tfrac14-\tfrac29=\tfrac1{36}$.

$E[X^2]=\int_0^12x^2(1-x)dx=\tfrac16$, $\mathrm{Var}X=\tfrac16-\tfrac19=\tfrac1{18}$; $E[Y^2]=\int_0^12y^3dy=\tfrac12$, $\mathrm{Var}Y=\tfrac12-\tfrac49=\tfrac1{18}$.

$$\rho=\frac{1/36}{1/18}=\frac12.$$

Positive correlation: $Y>X$ always, so they rise together. Simulation (min and max of two uniforms) gives covariance $0.0277\approx1/36$ and $\rho\approx0.4997$.

### Q3 (hierarchical model, total variance)

$X\sim U(0,1)$ and, given $X=x$, $Y\sim U(0,x)$. Find $E[Y]$, $\mathrm{Var}(Y)$ and $\mathrm{Cov}(X,Y)$.

**Solution.** $E[Y\mid X]=X/2$ and $\mathrm{Var}(Y\mid X)=X^2/12$.

Tower law: $E[Y]=E[X/2]=\tfrac14$.

Total variance: $E[\mathrm{Var}(Y\mid X)]=\tfrac1{12}E[X^2]=\tfrac1{12}\cdot\tfrac13=\tfrac1{36}$ and $\mathrm{Var}(E[Y\mid X])=\tfrac14\mathrm{Var}X=\tfrac14\cdot\tfrac1{12}=\tfrac1{48}$, so

$$\mathrm{Var}(Y)=\tfrac1{36}+\tfrac1{48}=\tfrac{4+3}{144}=\tfrac7{144}\approx0.0486.$$

Covariance: $E[XY]=E\big[X\,E[Y\mid X]\big]=E[X^2/2]=\tfrac16$ and $E[X]E[Y]=\tfrac12\cdot\tfrac14=\tfrac18$, so $\mathrm{Cov}=\tfrac16-\tfrac18=\tfrac1{24}$.

Simulation: $E[Y]=0.2499$, $\mathrm{Var}(Y)=0.0485$, $\mathrm{Cov}=0.0416$. This is the standard route for hierarchical models: describe $X$, then $Y$ given $X$, and use the tower and total-variance laws instead of computing the marginal of $Y$.

## Unsolved Practice Set

1. The joint density of $(X,Y)$ is $f(x,y)=k\,xy$ for $0\le x\le1,\ 0\le y\le2$. Find $k$, the marginals and the joint CDF; decide whether $X,Y$ are independent and justify with the factorisation criterion; and compute $P(X+Y\le1)$.

2. Let $f(x,y)=e^{-y}$ for $0<x<y<\infty$. Find the marginal densities, the conditional density $f_{X\mid Y}(x\mid y)$ and $E[X\mid Y=y]$. Use the tower law to obtain $E[X]$, and compute $\mathrm{Cov}(X,Y)$.

3. (a) Prove that $\mathrm{Var}(aX+bY)=a^2\mathrm{Var}X+b^2\mathrm{Var}Y+2ab\,\mathrm{Cov}(X,Y)$ and use it to show that for $\mathrm{Var}X=\mathrm{Var}Y=\sigma^2$ the quantity $\mathrm{Var}(X-Y)$ can be $0$ only when $\rho=1$. (b) A portfolio holds equal amounts of two assets with standard deviations $0.2$ and $0.3$ and correlation $0.5$; find the standard deviation of the average return and explain how it changes if $\rho$ drops to $-0.5$.

## One-Page Revision Sheet

### Definitions

| Object | Discrete | Continuous |
|---|---|---|
| Joint | $p(x,y)=P(X=x,Y=y)$ | $f(x,y)$, $P=\iint_A f$ |
| Joint CDF | $F(x,y)=P(X\le x,Y\le y)$ | $f=\partial^2F/\partial x\partial y$ |
| Marginal | $p_X=\sum_yp(x,y)$ | $f_X=\int f(x,y)\,dy$ |
| Conditional | $p(x,y)/p_X(x)$ | $f(x,y)/f_X(x)$ |
| Independence | $p=p_Xp_Y$ | $f=f_Xf_Y$ (all $x,y$) |

### Key formulas

| Quantity | Formula |
|---|---|
| Multiplication rule | $f(x,y)=f_{Y\mid X}(y\mid x)f_X(x)$ |
| $E[g(X,Y)]$ | $\iint g\,f$ |
| Tower law | $E[Y]=E[E[Y\mid X]]$ |
| Total variance | $\mathrm{Var}Y=E[\mathrm{Var}(Y\mid X)]+\mathrm{Var}(E[Y\mid X])$ |
| Covariance | $E[XY]-E[X]E[Y]$ |
| Correlation | $\rho=\mathrm{Cov}/(\sigma_X\sigma_Y)$, $\lvert\rho\rvert\le1$ |
| Variance of a sum | $\mathrm{Var}X+\mathrm{Var}Y+2\mathrm{Cov}$ |
| Linear change | $\mathrm{Cov}(aX+b,cY+d)=ac\,\mathrm{Cov}(X,Y)$ |
| Sum density (independent) | $f_Z(z)=\int f_X(x)f_Y(z-x)dx$ |
| Rectangle probability | $F(b,d)-F(a,d)-F(b,c)+F(a,c)$ |

### Decision rules

1. Always sketch the support; set integration limits from it.
2. Independence check: factorisation **and** rectangular support (or a single mismatched cell/point).
3. Marginal: integrate out the other variable. Conditional: joint divided by marginal.
4. Hierarchical model ("$Y$ given $X$"): use tower and total-variance laws.
5. Independent $\Rightarrow$ uncorrelated; uncorrelated $\not\Rightarrow$ independent (except jointly normal).
6. $\lvert\rho\rvert=1$ iff $Y=aX+b$ exactly; $\rho$ measures only linear association.
7. $E$ of a sum needs nothing; $\mathrm{Var}$ of a sum needs covariances; convolution needs independence.

### Handy results from the examples

| Joint | Result |
|---|---|
| $f=x+y$ on unit square | $f_X=x+\tfrac12$, $\mathrm{Cov}=-\tfrac1{144}$, $\rho=-\tfrac1{11}$, $P(X+Y\le1)=\tfrac13$ |
| $f=2$ on $0<x<y<1$ | $f_X=2(1-x)$, $f_Y=2y$, $\mathrm{Cov}=\tfrac1{36}$, $\rho=\tfrac12$ |
| $X\sim U(0,1)$, $Y\mid X\sim U(0,X)$ | $E[Y]=\tfrac14$, $\mathrm{Var}Y=\tfrac7{144}$, $\mathrm{Cov}=\tfrac1{24}$ |
