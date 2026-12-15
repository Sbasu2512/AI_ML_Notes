# Expectation, Variance and Moments

*EMC 5103 – Probability and Statistics*

> **Intuition:** A random variable has a whole distribution, but we often need just a few numbers that summarize it: where its values are centred (the expected value, the long-run average) and how widely they scatter around that centre (the variance). Moments generalize this idea to describe asymmetry and tail weight, and covariance measures whether two quantities tend to move together.

---

## 3.1 Expected Value

**Definition.** The **expected value** (mean, expectation) of a random variable $X$ is the probability-weighted average of its values:

$$E[X]=\sum_{x}x\,p_X(x)\quad(\text{discrete}),\qquad E[X]=\int_{-\infty}^{\infty}x\,f_X(x)\,dx\quad(\text{continuous}),$$

where $p_X$ is the PMF and $f_X$ the PDF. It is defined only when the sum or integral converges absolutely ($\sum\lvert x\rvert p(x)<\infty$). It is often denoted $\mu_X$ or $\mu$.

**Interpretation.**

- **Centre of mass:** if probability is mass placed on a rod, $E[X]$ is the balance point.
- **Long-run average:** by the law of large numbers (Topic 6), the average of many independent observations of $X$ approaches $E[X]$. The expected value need not be a possible value (a fair die has $E[X]=3.5$).

*Examples.* Fair die: $E[X]=\frac{1+2+\dots+6}{6}=3.5$. Sum of two dice: $E[X]=\sum x\,p(x)=7$. Bernoulli($p$): $E[X]=0(1-p)+1(p)=p$. For the density $f(x)=\frac38x^2$ on $[0,2]$: $E[X]=\int_0^2x\cdot\frac38x^2dx=\frac38\cdot\frac{2^4}{4}=1.5$.

**Existence.** *(Supplementary)* The Cauchy density $f(x)=\frac1{\pi(1+x^2)}$ is symmetric but $\int\lvert x\rvert f(x)dx=\infty$, so its mean does not exist: symmetry alone is not sufficient.

**Tail formula for non-negative variables.** If $X\ge0$,

$$E[X]=\int_0^\infty P(X>t)\,dt\quad(\text{discrete integer case: }E[X]=\sum_{k\ge0}P(X>k)).$$

*Derivation (continuous).* $\int_0^\infty P(X>t)dt=\int_0^\infty\int_t^\infty f(x)\,dx\,dt$. Swap the order of integration over the region $0\le t<x$: $=\int_0^\infty f(x)\Big(\int_0^xdt\Big)dx=\int_0^\infty x f(x)\,dx=E[X]$. It is often the quickest route: for $X\sim\text{Exp}(\lambda)$, $P(X>t)=e^{-\lambda t}$ so $E[X]=\int_0^\infty e^{-\lambda t}dt=\frac1\lambda$; for the geometric, $P(X>k)=(1-p)^k$ gives $E[X]=\sum_{k\ge0}(1-p)^k=\frac1p$.

### Expectation of a function of $X$ (law of the unconscious statistician, LOTUS)

For any function $g$,

$$E[g(X)]=\sum_xg(x)\,p_X(x)\quad\text{or}\quad\int g(x)f_X(x)\,dx .$$

We do **not** need the distribution of $Y=g(X)$ first. Warning: in general $E[g(X)]\ne g(E[X])$ (for example $E[X^2]\ne(E[X])^2$; the gap is exactly the variance).

---

## 3.2 Linearity of Expectation

**Theorem.** For constants $a,b$ and any random variables $X,Y$ (on the same experiment), whether or not they are independent,

$$E[aX+b]=aE[X]+b,\qquad E[X+Y]=E[X]+E[Y].$$

*Proof of the sum (discrete, joint PMF $p(x,y)$).* 

$$E[X+Y]=\sum_{x,y}(x+y)p(x,y)=\sum_xx\sum_yp(x,y)+\sum_yy\sum_xp(x,y)=\sum_xx\,p_X(x)+\sum_yy\,p_Y(y).$$

The marginal PMFs appear after summing out the other variable, and no independence is used. By induction, $E\big[\sum_iX_i\big]=\sum_iE[X_i]$, and $E\big[\sum_ia_iX_i+b\big]=\sum_ia_iE[X_i]+b$.

**Contrast with products.** $E[XY]=E[X]E[Y]$ holds when $X,Y$ are **independent** (more generally when uncorrelated), *not* in general. This distinction between "sums are always easy" and "products need independence" recurs throughout statistics.

---

## 3.3 Variance, Standard Deviation and Computational Formulas

**Definition.** The **variance** measures the expected squared deviation from the mean:

$$\operatorname{Var}(X)=\sigma_X^2=E\big[(X-\mu)^2\big],\qquad \sigma_X=\sqrt{\operatorname{Var}(X)}\ \ (\text{standard deviation}),$$

with $\mu=E[X]$. Squaring prevents positive and negative deviations from cancelling and penalizes large deviations more. The standard deviation has the same units as $X$.

**Computational formula.** Expand the square and use linearity:

$$\operatorname{Var}(X)=E[X^2-2\mu X+\mu^2]=E[X^2]-2\mu E[X]+\mu^2=\boxed{E[X^2]-\big(E[X]\big)^2}.$$

("mean of the square minus square of the mean".) Consequently $E[X^2]\ge(E[X])^2$ always, because $\operatorname{Var}\ge0$, and $\operatorname{Var}(X)=0$ iff $X$ is constant with probability $1$.

**Properties.**

| Property | Formula | Reason |
|---|---|---|
| Shift invariance | $\operatorname{Var}(X+b)=\operatorname{Var}(X)$ | adding $b$ moves $X$ and $\mu$ equally |
| Scaling | $\operatorname{Var}(aX)=a^2\operatorname{Var}(X)$, $\sigma_{aX}=\lvert a\rvert\sigma_X$ | deviations are multiplied by $a$ and then squared |
| Affine | $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$ | combine the two |
| Sum | $\operatorname{Var}(X+Y)=\operatorname{Var}(X)+\operatorname{Var}(Y)+2\operatorname{Cov}(X,Y)$ | expand $E[(X+Y-\mu_X-\mu_Y)^2]$ |
| Independent sum | $\operatorname{Var}(X+Y)=\operatorname{Var}(X)+\operatorname{Var}(Y)$ | covariance is $0$ |
| Standardization | $Z=\dfrac{X-\mu}{\sigma}$ has $E[Z]=0$, $\operatorname{Var}(Z)=1$ | shift then scale |

### Derivations for the standard distributions

- **Bernoulli($p$):** $E[X^2]=p$ (since $X^2=X$), so $\operatorname{Var}=p-p^2=p(1-p)$.
- **Binomial($n,p$):** $X=I_1+\dots+I_n$ with independent Bernoulli($p$) indicators, so $E[X]=np$ and $\operatorname{Var}(X)=np(1-p)$ (variances add for independent variables).
- **Poisson($\lambda$):** $E[X]=\sum_{k\ge1}k\,\frac{e^{-\lambda}\lambda^k}{k!}=\lambda\sum_{k\ge1}\frac{e^{-\lambda}\lambda^{k-1}}{(k-1)!}=\lambda$. For the second moment use $E[X(X-1)]=\sum_{k\ge2}k(k-1)\frac{e^{-\lambda}\lambda^k}{k!}=\lambda^2$, so $E[X^2]=\lambda^2+\lambda$ and $\operatorname{Var}=\lambda$ (mean equals variance).
- **Uniform($a,b$):** $E[X]=\frac{a+b}2$, $E[X^2]=\frac1{b-a}\int_a^bx^2dx=\frac{a^2+ab+b^2}3$, so $\operatorname{Var}=\frac{a^2+ab+b^2}3-\frac{(a+b)^2}4=\frac{(b-a)^2}{12}$.
- **Exponential($\lambda$):** $E[X]=\frac1\lambda$. Integrating by parts, $E[X^2]=\int_0^\infty x^2\lambda e^{-\lambda x}dx=\big[-x^2e^{-\lambda x}\big]_0^\infty+\int_0^\infty2xe^{-\lambda x}dx=\frac2\lambda E[X]=\frac2{\lambda^2}$, so $\operatorname{Var}=\frac2{\lambda^2}-\frac1{\lambda^2}=\frac1{\lambda^2}$.
- **Geometric($p$):** $E[X]=\frac1p$, $\operatorname{Var}=\frac{1-p}{p^2}$. **Normal($\mu,\sigma^2$):** the parameters are the mean and variance by construction ($E[Z]=0$ by symmetry and $\operatorname{Var}(Z)=1$ by integration by parts for $Z\sim N(0,1)$).

---

## 3.4 Raw and Central Moments

**Definitions.** For $k=1,2,\dots$

$$\mu_k'=E[X^k]\ \ (\textbf{raw moment}),\qquad \mu_k=E\big[(X-\mu)^k\big]\ \ (\textbf{central moment}),$$

with $\mu_1'=\mu$ the mean, $\mu_1=0$ always and $\mu_2=\sigma^2$ the variance.

**Conversions** (binomial expansion of $(X-\mu)^k$ and linearity):

$$\mu_2=\mu_2'-\mu^2,\qquad \mu_3=\mu_3'-3\mu\,\mu_2'+2\mu^3,\qquad \mu_4=\mu_4'-4\mu\,\mu_3'+6\mu^2\mu_2'-3\mu^4 .$$

*Derivation of $\mu_3$:* $E[(X-\mu)^3]=E[X^3-3\mu X^2+3\mu^2X-\mu^3]=\mu_3'-3\mu\mu_2'+3\mu^2\cdot\mu-\mu^3=\mu_3'-3\mu\mu_2'+2\mu^3$.

**What the moments describe.**

| Moment-based measure | Formula | Describes |
|---|---|---|
| Mean | $\mu_1'$ | location |
| Variance | $\mu_2$ | spread |
| **Skewness** | $\gamma_1=\mu_3/\sigma^3$ | asymmetry: $>0$ long right tail, $<0$ long left tail, $0$ for symmetric distributions |
| **Kurtosis** | $\mu_4/\sigma^4$ (excess kurtosis $=\mu_4/\sigma^4-3$) | tail heaviness and peakedness (normal has kurtosis $3$) |

Dividing by powers of $\sigma$ makes skewness and kurtosis scale-free. For an exponential distribution, skewness $=2$ (right-skewed) and excess kurtosis $=6$.

**Moment generating function** *(Supplementary)*: $M_X(t)=E[e^{tX}]$ (when finite near $t=0$). Since $e^{tX}=\sum_k\frac{t^kX^k}{k!}$, $E[X^k]=M_X^{(k)}(0)$, the $k$-th derivative at $0$. Example: $\text{Exp}(\lambda)$: $M(t)=\frac\lambda{\lambda-t}$ for $t<\lambda$, so $M'(0)=\frac1\lambda$ and $M''(0)=\frac2{\lambda^2}$, matching the results above.

```mermaid
flowchart LR
    D["Distribution<br/>PMF / PDF"] --> R["Raw moments<br/>E[X^k]"]
    R --> M["Mean<br/>k = 1"]
    R --> C["Central moments<br/>E[(X - mean)^k]"]
    M --> C
    C --> V["Variance<br/>k = 2: spread"]
    C --> S["Skewness<br/>k = 3 / sigma^3"]
    C --> K["Kurtosis<br/>k = 4 / sigma^4"]
```

*Figure 1. Moments summarize a distribution step by step: location (mean), spread (variance), asymmetry (skewness) and tail weight (kurtosis).*

---

## 3.5 Covariance and Correlation *(Supporting concepts for several variables)*

**Covariance.** For random variables $X,Y$ with means $\mu_X,\mu_Y$,

$$\operatorname{Cov}(X,Y)=E\big[(X-\mu_X)(Y-\mu_Y)\big]=E[XY]-\mu_X\mu_Y .$$

It is positive when large values of $X$ tend to accompany large values of $Y$, negative when they accompany small values. Properties: $\operatorname{Cov}(X,X)=\operatorname{Var}(X)$; symmetric; $\operatorname{Cov}(aX+b,cY+d)=ac\operatorname{Cov}(X,Y)$; bilinear; and for many variables

$$\operatorname{Var}\Big(\sum_iX_i\Big)=\sum_i\operatorname{Var}(X_i)+2\sum_{i<j}\operatorname{Cov}(X_i,X_j).$$

Covariance depends on units, so we normalize.

**Correlation coefficient.**

$$\rho_{XY}=\operatorname{Corr}(X,Y)=\frac{\operatorname{Cov}(X,Y)}{\sigma_X\sigma_Y}\in[-1,1].$$

*Proof of the bound.* Let $Z_X,Z_Y$ be the standardized variables (mean $0$, variance $1$), so $\rho=E[Z_XZ_Y]$. Then $0\le\operatorname{Var}(Z_X\pm Z_Y)=1+1\pm2\rho$, giving $-1\le\rho\le1$. Equality $\rho=\pm1$ holds iff $Y=aX+b$ with $a$ of the corresponding sign (an exact linear relationship). Also $\rho(aX+b,cY+d)=\operatorname{sign}(ac)\,\rho(X,Y)$: correlation is unit-free.

**Interpretation and caution.** $\rho$ measures **linear** association only.

```mermaid
flowchart LR
    I["X, Y independent"] -- "always implies" --> U["Cov(X, Y) = 0<br/>uncorrelated"]
    U -. "does NOT imply<br/>(only linear dependence is excluded)" .-> I
    U --> V["Var(X + Y) = Var(X) + Var(Y)"]
    I --> P["E[XY] = E[X] E[Y]"]
```

*Figure 2. Independence implies zero covariance, but zero covariance does not imply independence.*

*Counter-example.* $X$ uniform on $\{-1,0,1\}$ and $Y=X^2$. Then $E[X]=0$, $E[XY]=E[X^3]=0$, so $\operatorname{Cov}(X,Y)=0$, yet $Y$ is completely determined by $X$ (a nonlinear relationship). The exceptions: for **jointly normal** variables, zero correlation does imply independence.

---

## 3.6 Expectation and Variance of Transformed Random Variables

- **Affine transformations:** $E[aX+b]=aE[X]+b$ and $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$. Example: converting temperature, $F=1.8C+32$, gives mean $1.8\mu_C+32$ and standard deviation $1.8\sigma_C$.
- **Nonlinear transformations:** use LOTUS. $E[g(X)]=\sum g(x)p(x)$, and $\operatorname{Var}(g(X))=E[g(X)^2]-(E[g(X)])^2$. For $Y=X^2$: $E[Y]=E[X^2]$ and $E[Y^2]=E[X^4]$, so $\operatorname{Var}(Y)=E[X^4]-(E[X^2])^2$.
- **Sums:** $E[\sum X_i]=\sum E[X_i]$ always; variances add only for uncorrelated variables. For the mean of $n$ independent identically distributed variables, $\bar X=\frac1n\sum X_i$ has $E[\bar X]=\mu$ and $\operatorname{Var}(\bar X)=\sigma^2/n$, the basis of statistical inference (Part B).

*Example (fair die).* $E[X]=3.5$, $E[X^2]=\frac{1+4+9+16+25+36}{6}=\frac{91}6$, so $\operatorname{Var}(X)=\frac{91}6-\frac{49}4=\frac{35}{12}=2.917$. The score $Y=2X+1$ has $E[Y]=8$ and $\operatorname{Var}(Y)=4\cdot\frac{35}{12}=\frac{35}3$.

---

## 3.7 Indicator Random Variables

**Definition.** The **indicator** of an event $A$ is $I_A=1$ if $A$ occurs and $0$ otherwise.

**Properties.**

- $E[I_A]=P(A)$ (expectation of an indicator is a probability).
- $I_A^2=I_A$, so $\operatorname{Var}(I_A)=P(A)\big(1-P(A)\big)$.
- $I_AI_B=I_{A\cap B}$, so $E[I_AI_B]=P(A\cap B)$ and $\operatorname{Cov}(I_A,I_B)=P(A\cap B)-P(A)P(B)$.
- $I_{A^c}=1-I_A$.

**Why they are powerful.** A count can be written as a **sum of indicators**, and then linearity gives its mean *without knowing its distribution and without any independence*.

*Example 1 (hypergeometric mean).* Number of aces in a $5$-card hand: $X=\sum_{i=1}^5I_i$ with $I_i=1$ if card $i$ is an ace, $P(I_i=1)=\frac4{52}$ for each position by symmetry, so $E[X]=5\cdot\frac4{52}=\frac5{13}=0.385$. The indicators are dependent (drawing without replacement), but the expectation is unaffected. For the variance, each pair has $P(I_i=I_j=1)=\frac4{52}\cdot\frac3{51}$, so $\operatorname{Cov}=\frac{4\cdot3}{52\cdot51}-\big(\frac4{52}\big)^2=-0.00366$ and
$$\operatorname{Var}(X)=5\cdot\tfrac4{52}\tfrac{48}{52}+20(-0.00366)=0.3550-0.0731=0.3272 .$$
The negative covariance reduces the variance relative to the binomial value $0.355$.

*Example 2 (matching problem).* $n$ people each pick a random hat; let $X$ be the number who get their own hat. With $I_i=1$ if person $i$ gets their own hat, $P(I_i=1)=\frac1n$, so $E[X]=n\cdot\frac1n=1$ for every $n$, remarkable independence of $n$. (The variance is also $1$ for $n\ge2$.)

*Example 3 (binomial).* $X=\sum I_i$ with independent trials gives $E[X]=np$, $\operatorname{Var}(X)=np(1-p)$, the quickest derivation.

---

## 3.8 Numerical Exercises Involving PMFs, PDFs and CDFs

General procedure:

1. **From a PMF/PDF:** compute $E[X]=\sum xp(x)$ or $\int xf(x)dx$, then $E[X^2]$ (or $E[g(X)]$ by LOTUS) and $\operatorname{Var}=E[X^2]-\mu^2$.
2. **From a CDF:** differentiate to get the PDF (continuous) or read jumps as the PMF (discrete), *or* use the tail formula $E[X]=\int_0^\infty\big(1-F(x)\big)dx$ for $X\ge0$.
3. **Moments for shape:** compute raw moments up to $k=3$ or $4$ and convert to central moments.
4. Check: $\operatorname{Var}\ge0$, $\lvert\rho\rvert\le1$, and the mean lies within the support.

The Worked Example and the Solved Practice Questions apply these steps.

---

## Worked Example: Moments, Transformations and Correlation for a Discrete Variable

**Problem.** The random variable $X$ has PMF

| $x$ | $-1$ | $0$ | $1$ | $2$ |
|---|---|---|---|---|
| $p(x)$ | $0.2$ | $0.3$ | $0.4$ | $0.1$ |

(a) Compute $E[X]$, $E[X^2]$, $\operatorname{Var}(X)$ and $\sigma_X$. (b) Find $E[3X-2]$ and $\operatorname{Var}(3X-2)$. (c) Compute the raw moments $E[X^3]$, $E[X^4]$ and the third central moment and skewness. (d) For $Y=X^2$ find the PMF of $Y$, $E[Y]$, $\operatorname{Var}(Y)$, $\operatorname{Cov}(X,Y)$ and $\rho_{XY}$.

**Given.** The PMF above (it sums to $1$).

**Approach.** Use LOTUS with the PMF for every moment, the computational formula for variances, linearity and the scaling rule for (b), and $E[XY]=E[X\cdot X^2]=E[X^3]$ for the covariance in (d).

**(a)** $E[X]=(-1)(0.2)+0(0.3)+1(0.4)+2(0.1)=-0.2+0+0.4+0.2=\mathbf{0.4}$. $E[X^2]=1(0.2)+0+1(0.4)+4(0.1)=0.2+0.4+0.4=\mathbf{1.0}$. $\operatorname{Var}(X)=1.0-0.4^2=\mathbf{0.84}$, $\sigma_X=\sqrt{0.84}=0.9165$.

**(b)** By linearity $E[3X-2]=3(0.4)-2=\mathbf{-0.8}$. By scaling $\operatorname{Var}(3X-2)=3^2(0.84)=\mathbf{7.56}$ (the shift $-2$ has no effect).

**(c)** $E[X^3]=(-1)(0.2)+0+1(0.4)+8(0.1)=1.0$ and $E[X^4]=0.2+0+0.4+16(0.1)=2.2$. Third central moment:
$$\mu_3=E[X^3]-3\mu E[X^2]+2\mu^3=1.0-3(0.4)(1.0)+2(0.064)=1.0-1.2+0.128=-0.072 .$$
Skewness $\gamma_1=\dfrac{-0.072}{0.84^{3/2}}=\dfrac{-0.072}{0.7699}=-0.094$ (nearly symmetric, a very slight left skew). Fourth central moment $1.4832$ gives kurtosis $1.4832/0.84^2=2.10$, i.e. excess kurtosis $-0.90$ (lighter tails than a normal distribution, as expected for a variable on four points).

**(d)** $Y=X^2$ takes the values $0$ (from $x=0$), $1$ (from $x=\pm1$) and $4$ (from $x=2$): $P(Y=0)=0.3$, $P(Y=1)=0.2+0.4=0.6$, $P(Y=4)=0.1$. $E[Y]=0.6+0.4=1.0$ (equals $E[X^2]$ as it must). $E[Y^2]=E[X^4]=2.2$, so $\operatorname{Var}(Y)=2.2-1.0=1.2$. Covariance: $E[XY]=E[X^3]=1.0$, so $\operatorname{Cov}(X,Y)=1.0-(0.4)(1.0)=\mathbf{0.6}$, and
$$\rho_{XY}=\frac{0.6}{0.9165\times1.0954}=\mathbf{0.598},$$
where $\sigma_Y=\sqrt{1.2}=1.0954$. A moderately strong positive correlation, because large $x$ (the value $2$) produces a large $Y$.

**Interpretation.** The mean $0.4$ is the balance point of the PMF; the variance $0.84$ quantifies the spread; the negligible skewness reflects the near-symmetric mass. $X$ and $Y=X^2$ are strongly dependent (one determines the other), yet $\rho$ is only $0.6$, which illustrates that correlation captures only the linear part of dependence.

**Complexity.** Each moment is a single pass over the support: $O(m)$ for $m$ support points.

```python
import numpy as np

x = np.array([-1, 0, 1, 2.0])          # support of X
p = np.array([.2, .3, .4, .1])         # PMF, sums to 1
E = lambda g: float((g(x) * p).sum())  # LOTUS: sum of g(x) p(x)

mu = E(lambda v: v)                    # E[X]
m2, m3, m4 = (E(lambda v, k=k: v**k) for k in (2, 3, 4))
var = m2 - mu**2                       # E[X^2] - (E[X])^2
sd = var ** 0.5
print(mu, m2, round(var, 4), round(sd, 4))     # 0.4 1.0 0.84 0.9165

c3 = E(lambda v: (v - mu) ** 3)        # third central moment
c4 = E(lambda v: (v - mu) ** 4)
print(round(c3, 4), round(c3 / sd**3, 4), round(c4 / var**2, 4))
print(round(m3 - 3*mu*m2 + 2*mu**3, 4))        # same as c3

# transformed variables
print(round(3 * mu - 2, 4), round(9 * var, 4)) # E[3X-2], Var(3X-2)
y = x ** 2                             # Y = X^2
Ey = float((y * p).sum())
vy = float((y**2 * p).sum()) - Ey**2
cov = float((x * y * p).sum()) - mu * Ey       # Cov(X, Y)
print(Ey, round(vy, 4), round(cov, 4),
      round(cov / (sd * vy**.5), 4))
```

*Output:*

```text
0.4 1.0 0.84 0.9165
-0.072 -0.0935 2.102
-0.072
-0.8 7.56
1.0 1.2 0.6 0.5976
```

Edge cases: moments exist only if the sum or integral converges absolutely; a degenerate variable ($\sigma=0$) has undefined skewness, kurtosis and correlation (division by zero).

---

## Common Mistakes

> **Watch Out:** Using $E[g(X)]=g(E[X])$. In general $E[X^2]\ne(E[X])^2$; the difference is $\operatorname{Var}(X)\ge0$. For example for the die, $E[X^2]=15.17$ while $(E[X])^2=12.25$. To get $E[g(X)]$, apply LOTUS with the distribution of $X$.

> **Watch Out:** Adding variances without independence, or scaling variances like means. $\operatorname{Var}(X+Y)=\operatorname{Var}(X)+\operatorname{Var}(Y)$ needs zero covariance; $\operatorname{Var}(X-Y)=\operatorname{Var}(X)+\operatorname{Var}(Y)-2\operatorname{Cov}(X,Y)$ (variances still add, with a plus, for independent variables); and $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$, never $a\operatorname{Var}(X)$ or $a^2\operatorname{Var}(X)+b$.

> **Watch Out:** Reading $\rho=0$ as independence. Zero correlation only rules out *linear* dependence: $X$ uniform on $\{-1,0,1\}$ and $Y=X^2$ are perfectly dependent with $\rho=0$. Conversely, independence does imply $\rho=0$. Also remember $E[XY]=E[X]E[Y]$ requires uncorrelated variables, whereas $E[X+Y]=E[X]+E[Y]$ always holds.

---

## Solved Practice Questions

**Question 1 (continuous variable from a CDF).** A waiting time $X$ (in hours, $0\le X\le1$) has CDF $F(x)=1-(1-x)^2$ on $[0,1]$ ($F=0$ for $x<0$, $F=1$ for $x>1$). (a) Find the PDF. (b) Compute $E[X]$ in two ways (density and tail formula). (c) Find $E[X^2]$, $\operatorname{Var}(X)$ and $\sigma_X$. (d) For the cost $C=2X+1$ find $E[C]$ and $\operatorname{Var}(C)$.

*Solution.* (a) $f(x)=F'(x)=2(1-x)$ on $[0,1]$ (a decreasing "triangular" density; it integrates to $1$ since $F(1)=1$).

(b) By the density: $E[X]=\int_0^1x\cdot2(1-x)dx=2\big(\frac12-\frac13\big)=\frac13$. By the tail formula: $P(X>x)=1-F(x)=(1-x)^2$, so $E[X]=\int_0^1(1-x)^2dx=\frac13$. Both agree.

(c) $E[X^2]=\int_0^1x^2\cdot2(1-x)dx=2\big(\frac13-\frac14\big)=\frac16$. $\operatorname{Var}(X)=\frac16-\frac19=\frac1{18}=0.0556$, $\sigma_X=0.2357$.

(d) $E[C]=2\cdot\frac13+1=\frac53=1.667$; $\operatorname{Var}(C)=4\cdot\frac1{18}=\frac29=0.222$. The code below confirms these by numerical integration, together with $E[X]=1.5$, $\operatorname{Var}=0.15$ for the density $\frac38x^2$ on $[0,2]$ used in Topic 2.

```python
import numpy as np

m = 200_000                                    # midpoint rule cells
def integrate(g, a, b):
    x = a + (np.arange(m) + 0.5) * (b - a) / m
    return float(g(x).sum() * (b - a) / m)

f = lambda x: 3 * x**2 / 8                     # pdf on [0, 2]
mean = integrate(lambda x: x * f(x), 0, 2)
ex2 = integrate(lambda x: x**2 * f(x), 0, 2)
print(round(mean, 4), round(ex2, 4), round(ex2 - mean**2, 4))

# Triangular pdf 2(1-x) on [0,1]: tail formula E[X] = int P(X>x) dx
tail = integrate(lambda x: (1 - x) ** 2, 0, 1)  # P(X > x) = (1-x)^2
direct = integrate(lambda x: x * 2 * (1 - x), 0, 1)
print(round(tail, 4), round(direct, 4))         # both 1/3
ex2 = integrate(lambda x: x**2 * 2 * (1 - x), 0, 1)
print(round(ex2 - direct**2, 4))                # 1/18 = 0.0556
```

*Output:*

```text
1.5 2.4 0.15
0.3333 0.3333
0.0556
```

**Question 2 (indicator variables).** (a) A $5$-card hand is dealt from a standard deck. Find the expected number of hearts and the expected number of ace-or-king cards. (b) In the matching problem with $n=3$ people, list all $6$ permutations and compute the mean and variance of the number of people receiving their own hat. (c) $n$ balls are placed independently and uniformly into $n$ boxes; find the expected number of empty boxes and evaluate it for $n=3$ and as $n\to\infty$.

*Solution.* (a) Hearts: $X=\sum_{i=1}^5I_i$, $P(I_i=1)=\frac{13}{52}=\frac14$, so $E[X]=\frac54=1.25$. Ace-or-king: $8$ of $52$ cards, $E=5\cdot\frac8{52}=\frac{10}{13}=0.769$. No independence is needed.

(b) Fixed points of the permutations of $(1,2,3)$: identity $(1,2,3)$: $3$; $(1,3,2)$: $1$; $(2,1,3)$: $1$; $(3,2,1)$: $1$; $(2,3,1)$: $0$; $(3,1,2)$: $0$. So $E[X]=\frac{3+1+1+1+0+0}6=1$, $E[X^2]=\frac{9+1+1+1}6=2$, $\operatorname{Var}=2-1=1$, in agreement with the indicator result $E[X]=1$. (Direct enumeration for $n=3,4,5$ shows mean $1$ and variance $1$ every time.)

(c) Let $I_j=1$ if box $j$ is empty. $P(I_j=1)=\big(1-\frac1n\big)^n$ because each of the $n$ balls must avoid the box. Hence $E[\#\text{empty}]=n\big(1-\frac1n\big)^n$. For $n=3$: $3\big(\frac23\big)^3=3\cdot\frac8{27}=\frac89=0.889$. As $n\to\infty$, $(1-\frac1n)^n\to e^{-1}$ so about $36.8\%$ of the boxes remain empty (a classic hashing result). The code below enumerates part (b) and recomputes the ace variance of Section 3.7:

```python
import numpy as np
from itertools import permutations
from fractions import Fraction as Fr

# Matching problem: fixed points of a random permutation of n items
for n in (3, 4, 5):
    fp = [sum(i == s for i, s in enumerate(q))
          for q in permutations(range(n))]
    print(n, np.mean(fp), np.var(fp))          # mean 1, variance 1

# Aces in a 5-card hand: X = I_1 + ... + I_5, P(I_i = 1) = 4/52
pa = Fr(4, 52)
print(5 * pa, float(5 * pa))                   # E[X] = 5/13
pab = Fr(4, 52) * Fr(3, 51)                    # P(I_i = I_j = 1)
var = 5 * pa * (1 - pa) + 20 * (pab - pa**2)   # 20 ordered pairs
print(round(float(var), 4))                    # 0.3272
```

*Output:*

```text
3 1.0 1.0
4 1.0 1.0
5 1.0 1.0
5/13 0.38461538461538464
0.3272
```


**Question 3 (covariance, correlation and portfolio variance).** (a) Let $X$ be uniform on $\{-1,0,1\}$. Find $\operatorname{Var}(X)$, and $\operatorname{Cov}(X,Y)$ and $\rho$ for $Y=X^2$ and for $Z=-2X+1$. (b) Two assets have return standard deviations $\sigma_1=0.20$ and $\sigma_2=0.30$ and correlation $\rho=0.5$. Find the variance and standard deviation of a portfolio with half the money in each, and compare it with the case $\rho=1$ and $\rho=-1$.

*Solution.* (a) $E[X]=0$, $E[X^2]=\frac23$, so $\operatorname{Var}(X)=\frac23$. For $Y=X^2$: $E[Y]=\frac23$, $E[XY]=E[X^3]=0$, so $\operatorname{Cov}=0-0\cdot\frac23=0$ and $\rho=0$, although $Y$ is a function of $X$ (uncorrelated but dependent). For $Z=-2X+1$: $\operatorname{Cov}(X,Z)=-2\operatorname{Var}(X)=-\frac43$, $\operatorname{Var}(Z)=4\cdot\frac23=\frac83$, so $\rho=\frac{-4/3}{\sqrt{(2/3)(8/3)}}=\frac{-4/3}{4/3}=-1$: an exact decreasing linear relation.

(b) With weights $\frac12,\frac12$: $\operatorname{Var}=\frac14\sigma_1^2+\frac14\sigma_2^2+2\cdot\frac14\rho\sigma_1\sigma_2=0.01+0.0225+0.5(0.5)(0.06)=0.01+0.0225+0.015=0.0475$, so the standard deviation is $\sqrt{0.0475}=0.218$. For $\rho=1$: $0.01+0.0225+0.03=0.0625$, $\sigma=0.25$ (no diversification benefit, the average of the two standard deviations). For $\rho=-1$: $0.01+0.0225-0.03=0.0025$, $\sigma=0.05$. The lower the correlation, the larger the variance reduction from diversification, which is the covariance term at work.

---

## Unsolved Practice Set

1. Starting from the definition, prove that $\operatorname{Var}(X)=E[X^2]-(E[X])^2$ and $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$. Then derive the mean and variance of the Poisson($\lambda$) distribution using $E[X]$ and $E[X(X-1)]$, and the mean and variance of the exponential($\lambda$) distribution using integration by parts. Verify your exponential result with the tail formula and the moment generating function $\lambda/(\lambda-t)$.

2. A random variable $X$ has PMF $p(x)=\frac{x}{10}$ for $x=1,2,3,4$. (a) Find $E[X]$, $E[X^2]$, $\operatorname{Var}(X)$, and the skewness. (b) Find $E[g(X)]$ for $g(x)=\frac1x$ and compare it with $g(E[X])$; state the relationship between them. (c) Let $Y=(X-2)^2$; find the PMF of $Y$, $E[Y]$, and $\operatorname{Cov}(X,Y)$ and $\rho_{XY}$. (d) The random variable $W$ has density $f(x)=6x(1-x)$ on $[0,1]$; find its mean, variance and median.

3. Each of $n$ distinct letters is placed uniformly at random into one of $n$ distinct addressed envelopes (one letter per envelope). Using indicator variables, find the expected number of correctly addressed letters, and the variance of that number (include the covariance terms). Then, for $n$ balls dropped independently and uniformly into $m$ boxes, find the expected number of boxes containing exactly one ball, and discuss whether the indicators for different boxes are independent.

---

## One-Page Revision Sheet

**Expectation**

| Item | Formula |
|---|---|
| Discrete / continuous | $E[X]=\sum xp(x)$ ; $E[X]=\int xf(x)dx$ (absolute convergence needed) |
| LOTUS | $E[g(X)]=\sum g(x)p(x)$ or $\int g(x)f(x)dx$; $E[g(X)]\ne g(E[X])$ in general |
| Linearity | $E[aX+b]=aE[X]+b$; $E[X+Y]=E[X]+E[Y]$ always (no independence) |
| Product | $E[XY]=E[X]E[Y]$ if independent (or uncorrelated) |
| Tail formula ($X\ge0$) | $E[X]=\int_0^\infty P(X>t)dt$; integer case $\sum_{k\ge0}P(X>k)$ |

**Variance**

| Item | Formula |
|---|---|
| Definition | $\operatorname{Var}(X)=E[(X-\mu)^2]$, $\sigma=\sqrt{\operatorname{Var}}$ |
| Computational | $E[X^2]-(E[X])^2\ge0$ |
| Affine | $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$ |
| Sum | $\operatorname{Var}(X\pm Y)=\operatorname{Var}X+\operatorname{Var}Y\pm2\operatorname{Cov}(X,Y)$ |
| Mean of $n$ i.i.d. | $E[\bar X]=\mu$, $\operatorname{Var}(\bar X)=\sigma^2/n$ |
| Standardize | $Z=(X-\mu)/\sigma$: mean $0$, variance $1$ |

**Moments**

| Item | Formula |
|---|---|
| Raw / central | $E[X^k]$ ; $E[(X-\mu)^k]$ |
| Conversions | $\mu_2=\mu_2'-\mu^2$; $\mu_3=\mu_3'-3\mu\mu_2'+2\mu^3$ |
| Skewness / kurtosis | $\mu_3/\sigma^3$ ; $\mu_4/\sigma^4$ (excess $-3$) |
| MGF *(supp.)* | $E[X^k]=M^{(k)}(0)$ |

**Covariance and correlation**

| Item | Formula |
|---|---|
| Covariance | $E[XY]-E[X]E[Y]$; $\operatorname{Cov}(aX+b,cY+d)=ac\operatorname{Cov}(X,Y)$ |
| Correlation | $\rho=\operatorname{Cov}/(\sigma_X\sigma_Y)\in[-1,1]$, $\lvert\rho\rvert=1$ iff exact linear relation |
| Relations | independent $\Rightarrow$ uncorrelated; uncorrelated $\not\Rightarrow$ independent |
| Sum of many | $\operatorname{Var}(\sum X_i)=\sum\operatorname{Var}X_i+2\sum_{i<j}\operatorname{Cov}(X_i,X_j)$ |

**Indicators:** $E[I_A]=P(A)$, $\operatorname{Var}(I_A)=P(A)(1-P(A))$, $I_AI_B=I_{A\cap B}$; count $=\sum$ indicators $\Rightarrow$ mean by linearity.

**Standard distributions**

| Distribution | Mean | Variance |
|---|---|---|
| Bernoulli($p$) | $p$ | $p(1-p)$ |
| Binomial($n,p$) | $np$ | $np(1-p)$ |
| Geometric($p$) | $1/p$ | $(1-p)/p^2$ |
| Poisson($\lambda$) | $\lambda$ | $\lambda$ |
| Uniform($a,b$) | $(a+b)/2$ | $(b-a)^2/12$ |
| Exponential($\lambda$) | $1/\lambda$ | $1/\lambda^2$ |
| Normal($\mu,\sigma^2$) | $\mu$ | $\sigma^2$ |

**Exam decision rules:** compute $E[X^2]$ then use $\operatorname{Var}=E[X^2]-\mu^2$; use LOTUS for any function of $X$; use linearity and indicators for counts; check independence before adding variances or multiplying expectations; $\rho$ detects only linear dependence; sanity-check $\operatorname{Var}\ge0$ and $\lvert\rho\rvert\le1$.
