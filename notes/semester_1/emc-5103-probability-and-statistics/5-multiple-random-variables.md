# Multiple Random Variables

*EMC 5103 – Probability and Statistics*

> **Intuition:** One random variable describes one measurement; real problems involve several measured together (height and weight, two sensor readings, the features of a data point). The **joint distribution** is the complete map of how likely every combination is. From that single map you can recover each variable alone (**marginals**), each variable once the other is known (**conditionals**), and how strongly they move together (**covariance**). If knowing one tells you nothing about the other, the map factorises into a product: the variables are **independent**.

## 1. Introduction and Overview

**What the topic is about.** Joint, marginal and conditional distributions of two (or more) random variables; independence and how to test it; expectations of functions of several variables; conditional expectation and the tower and total-variance laws; covariance and correlation; and distributions and moments of sums.

**Why it matters.** Almost every data set is multivariate. The joint distribution is the model of a data point with several features, the conditional distribution is the model behind prediction ("the distribution of $Y$ given $X$"), and independence is the assumption that makes likelihoods and sampling theory tractable. Regression, naive Bayes, Gaussian models, Markov models and graphical models all start here.

**The problem it addresses.** (i) How do we describe several uncertain quantities together? (ii) How do we get the behaviour of one variable from the joint model, and how do we update it when another is observed? (iii) When can the joint model be replaced by separate models? (iv) How do the mean and variance of a combination depend on the dependence between the parts?

**Relevance within the subject.** It builds on Topic 1 (conditional probability, independence), Topic 2 (distributions), Topic 3 (covariance) and Topic 4 (sums, Jacobian). It is used in Topic 6 (the law of large numbers and CLT for sums), Topics 7 to 9 (the joint likelihood of a sample) and Topics 10 and 11 (distributions of test statistics).

**Prerequisites.** Double sums and double integrals over regions; conditional probability; the properties of expectation and variance.

```mermaid
flowchart TD
    T["Multiple random variables"]
    T --> J["Joint distribution<br/>CDF, PMF, PDF"]
    J --> M["Marginals<br/>sum or integrate out"]
    J --> C["Conditionals<br/>joint / marginal"]
    M --> I["Independence<br/>joint = product of marginals"]
    C --> I
    C --> CE["Conditional expectation<br/>tower, total variance"]
    J --> CV["Covariance and correlation"]
    I --> CV
    J --> S["Sums and functions<br/>E, Var, convolution"]
    CV --> S
```

*Topic hierarchy. Everything is derived from the joint distribution: marginals and conditionals by slicing, independence as a special structure, and covariance, conditional expectation and sums as summaries of it.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Joint distributions

**Definition.** Let $X$ and $Y$ be random variables defined on the same sample space. The pair $(X,Y)$ is a **random vector**, and its **joint distribution** assigns probabilities to events about the pair. Its three descriptions are

$$F_{X,Y}(x,y)=P(X\le x,\ Y\le y),\qquad p_{X,Y}(x,y)=P(X=x,\ Y=y),\qquad P\big((X,Y)\in A\big)=\iint_Af_{X,Y}(x,y)\,dx\,dy .$$

**Intuition.** The PMF is a table of probabilities for every pair of values; the PDF is a height over the plane, and probability is the volume under that surface above a region.

**Purpose and significance.** One variable at a time cannot express relationships. The joint distribution is the single object from which all marginal, conditional and dependence statements follow.

**Detailed explanation.** Properties of the joint CDF: non-decreasing in each argument; $F(-\infty,y)=F(x,-\infty)=0$; $F(\infty,\infty)=1$; and the probability of a rectangle is

$$P(a<X\le b,\ c<Y\le d)=F(b,d)-F(a,d)-F(b,c)+F(a,c).$$

(Inclusion-exclusion: subtract the two strips, add back the corner subtracted twice.) A joint PMF satisfies $p\ge0$ and $\sum_x\sum_yp(x,y)=1$; a joint PDF satisfies $f\ge0$, $\iint f=1$ and $f=\partial^2F/\partial x\partial y$. The density is a *height*, not a probability, and may exceed $1$. Always take the support into account: the integration region is where $f>0$ intersected with the event.

**Types.** Discrete pairs (joint table), continuous pairs (joint density), and mixed pairs (one discrete, one continuous). The extension to $n$ variables replaces the plane by $\mathbb{R}^n$.

**Formulation (legend and use).** *Legend:* $(x,y)$: a pair of values; $A$: a region of the plane. *Meaning:* probability of a combination, or the volume over a region. *Assumption:* both variables live on one probability space. *Use:* the starting point of every multivariate calculation.

**Short example.** The discrete table of Question 1 (Section 10) and the density $f(x,y)=x+y$ on the unit square (Section 6.1) are the two reference examples.

```mermaid
flowchart LR
    J["Joint f(x,y)"] -->|"integrate over y"| MX["Marginal f_X(x)"]
    J -->|"integrate over x"| MY["Marginal f_Y(y)"]
    J -->|"divide by marginal"| C["Conditional f(y given x)"]
    MX --> C
    MX -.->|"marginals alone cannot rebuild J"| J
```

*The joint distribution determines the marginals and the conditionals. The dotted arrow marks the one-way nature of the relation: marginals alone lose the dependence.*

**Practical relevance.** Joint models of sensor readings, feature vectors, paired measurements and joint risk factors.

### 2.2 Marginal distributions

**Definition.** The marginal of $X$ is the distribution of $X$ alone, obtained by summing or integrating the joint over all values of $Y$:

$$p_X(x)=\sum_y p_{X,Y}(x,y),\qquad f_X(x)=\int_{-\infty}^{\infty}f_{X,Y}(x,y)\,dy.$$

**Intuition.** Ignore the other variable: add up every way in which $X=x$ can happen. In a joint table the marginals are the row and column totals, written in the margins, which is the origin of the name.

**Purpose and significance.** It recovers a single-variable model from a multivariate one, for example the overall defect rate from a machine-by-defect table.

**Detailed explanation.** Reason: $\{X=x\}$ is the disjoint union over $y$ of $\{X=x,Y=y\}$ (law of total probability, Topic 1). **The joint determines the marginals, but not conversely.** Many different joints share the same marginals; the extra information is the *dependence* (Section 5.1 shows two joints with identical marginals $(0.5,0.5)$ and correlations $0$ and $1$). For a non-rectangular support the integration limits in $y$ depend on $x$.

**Short example.** For $f(x,y)=x+y$ on the unit square, $f_X(x)=\int_0^1(x+y)dy=x+\frac12$.

**Practical relevance.** Marginalization is how Bayesian models remove nuisance parameters and how hidden variables are summed out in graphical models.

### 2.3 Conditional distributions

**Definition.** Directly from $P(A\mid B)=P(A\cap B)/P(B)$,

$$p_{Y\mid X}(y\mid x)=\frac{p_{X,Y}(x,y)}{p_X(x)},\qquad f_{Y\mid X}(y\mid x)=\frac{f_{X,Y}(x,y)}{f_X(x)}\quad(\text{where }p_X(x)>0\text{ or }f_X(x)>0).$$

**Intuition.** Fix $X=x$, take the slice of the joint surface at that $x$, and rescale it by $f_X(x)$ so that it integrates to $1$.

**Purpose and significance.** It is the model of prediction: the distribution of what we do not know given what we have observed.

**Detailed explanation.** For continuous $X$ the event $\{X=x\}$ has probability $0$, so the formula is a *definition* that behaves correctly (it is the limit of conditioning on $x<X<x+dx$). Consequences: the **multiplication rule** $f_{X,Y}(x,y)=f_{Y\mid X}(y\mid x)f_X(x)=f_{X\mid Y}(x\mid y)f_Y(y)$; **Bayes for densities** $f_{X\mid Y}(x\mid y)=\dfrac{f_{Y\mid X}(y\mid x)f_X(x)}{f_Y(y)}$ with $f_Y(y)=\int f_{Y\mid X}(y\mid x)f_X(x)dx$; and each conditional is a genuine distribution: $\int f_{Y\mid X}(y\mid x)dy=1$ for every fixed $x$.

**Short example.** For $f=x+y$: $f_{Y\mid X}(y\mid x)=\dfrac{x+y}{x+\frac12}$ on $0\le y\le1$. For the machine table of Section 6.2, $P(\text{machine}\mid\text{defective})$ is a conditional PMF computed by Bayes' rule.

**Practical relevance.** Regression is the study of $E[Y\mid X]$; classifiers estimate $P(\text{class}\mid\text{features})$; hierarchical (multi-level) models are specified conditionally.

### 2.4 Independence of random variables

**Definition.** $X$ and $Y$ are **independent** if every event about $X$ is independent of every event about $Y$. Equivalent working criteria:

$$F_{X,Y}(x,y)=F_X(x)F_Y(y)\iff p_{X,Y}=p_Xp_Y\ (\text{discrete})\iff f_{X,Y}=f_Xf_Y\ (\text{continuous}),$$

for all $x,y$. Also equivalent: $f_{Y\mid X}(y\mid x)=f_Y(y)$ for all $x$ (conditioning does nothing).

**Intuition.** Learning the value of one variable does not change the distribution of the other: all slices of the joint surface are scaled copies of one another.

**Purpose and significance.** It reduces a joint model to separate one-variable models and makes products and sums tractable: it is the "i.i.d." assumption behind samples.

**Detailed explanation (factorisation criterion).** $X,Y$ are independent iff $f_{X,Y}(x,y)=g(x)\,h(y)$ for *some* functions $g,h$ **and the support is a rectangle** (a product set $A\times B$). The functions need not themselves be densities; the normalising constants can be fixed afterwards. The rectangle condition is essential: $f(x,y)=2$ on the triangle $0<x<y<1$ looks like a product of constants but the support couples $x$ and $y$ (knowing $x$ restricts $y>x$), so $X,Y$ are dependent.

**Consequences of independence.** $E[XY]=E[X]E[Y]$, $\operatorname{Cov}(X,Y)=0$, $\operatorname{Var}(X+Y)=\operatorname{Var}X+\operatorname{Var}Y$, $E[g(X)h(Y)]=E[g(X)]E[h(Y)]$, and the MGF of the sum factorises.

```mermaid
flowchart TD
    A["Joint f(x,y) given"] --> B{"Support a rectangle?"}
    B -- "no" --> D["Dependent"]
    B -- "yes" --> C{"f = g(x) h(y)?"}
    C -- "no" --> D
    C -- "yes" --> E["Independent"]
    D --> F["Quick disproof: one point where<br/>joint is not marginal x marginal"]
```

*Decision procedure for independence from a joint density. Both conditions are needed; for a table one mismatched cell (joint $\ne$ product of marginals) is enough to prove dependence.*

**Practical relevance.** Independent samples, repeated trials, independent features in naive Bayes, independent noise terms in a regression model.

### 2.5 Expectation of functions of several variables

**Definition.**

$$E[g(X,Y)]=\sum_x\sum_y g(x,y)\,p(x,y)\quad\text{or}\quad\iint g(x,y)f(x,y)\,dx\,dy.$$

**Intuition.** The two-variable version of LOTUS: weight $g$ by the joint probability.

**Purpose and significance.** It defines $E[XY]$, $\operatorname{Cov}$, $E[X+Y]$ and any other joint summary.

**Detailed explanation.** Linearity holds with **no independence assumption**: $E[aX+bY]=aE[X]+bE[Y]$. Products need independence (or zero covariance) to split. The distribution of $g(X,Y)$ itself is not needed.

**Short example.** For the table of Section 10 (Question 1), $E[XY]=\sum xy\,p(x,y)=1(0.10)+2(0.30)=0.70$.

**Practical relevance.** Expected cost as a function of two random inputs, expected product of correlated returns.

### 2.6 Conditional expectation and conditional variance *(supporting)*

**Definition.** For fixed $x$ the conditional distribution has a mean and a variance:

$$E[Y\mid X=x]=\int y\,f_{Y\mid X}(y\mid x)\,dy,\qquad \operatorname{Var}(Y\mid X=x)=E[Y^2\mid X=x]-\big(E[Y\mid X=x]\big)^2.$$

Writing $\psi(x)=E[Y\mid X=x]$, the random variable $E[Y\mid X]=\psi(X)$ is the **regression function**.

**Intuition.** It is the average of $Y$ after we have seen $X$; before we see $X$ it is itself random.

**Purpose and significance.** $E[Y\mid X]$ is the best prediction of $Y$ from $X$ in the mean-square sense, and the two laws below split the mean and variance of $Y$ into a within-slice and a between-slice part.

**Detailed explanation.**

| Law | Statement | Reason |
|---|---|---|
| Tower (total expectation) | $E[Y]=E\big[E[Y\mid X]\big]$ | average the slice means weighted by $f_X$ |
| Total variance (Eve's law) | $\operatorname{Var}(Y)=E\big[\operatorname{Var}(Y\mid X)\big]+\operatorname{Var}\big(E[Y\mid X]\big)$ | variance = average spread inside slices + spread of the slice means |

**Short example.** If $X\sim U(0,1)$ and $Y\mid X\sim U(0,X)$, then $E[Y\mid X]=X/2$ and $E[Y]=\frac14$ (Section 10, Question 3).

```mermaid
flowchart LR
    X["Observe X = x"] --> S["Slice of the joint at x"]
    S --> M["Slice mean psi(x)<br/>and slice variance"]
    M --> T["Average over X:<br/>E[Y] = E[psi(X)]"]
    M --> V["Var Y = E[slice variance]<br/>+ Var(psi(X))"]
```

*The tower and total-variance laws as a procedure: describe the slices, then average over the slicing variable.*

**Practical relevance.** Regression and prediction, hierarchical and mixture models, the bias-variance decomposition, and the Rao-Blackwell improvement of estimators (Topic 8).

### 2.7 Covariance and correlation

**Definition.**

$$\operatorname{Cov}(X,Y)=E\big[(X-\mu_X)(Y-\mu_Y)\big]=E[XY]-E[X]E[Y],\qquad \rho_{XY}=\frac{\operatorname{Cov}(X,Y)}{\sigma_X\sigma_Y},\ \ -1\le\rho\le1.$$

**Intuition.** Positive: large $X$ tends to come with large $Y$. Negative: large $X$ with small $Y$. Zero: no *linear* tendency.

**Purpose and significance.** One number for the linear association of two variables, needed for the variance of any sum.

**Detailed explanation.** Properties: symmetric; $\operatorname{Cov}(X,X)=\operatorname{Var}(X)$; $\operatorname{Cov}(aX+b,cY+d)=ac\operatorname{Cov}(X,Y)$; bilinear; and

$$\operatorname{Var}(X+Y)=\operatorname{Var}X+\operatorname{Var}Y+2\operatorname{Cov}(X,Y),\qquad \operatorname{Var}\Big(\sum_iX_i\Big)=\sum_i\operatorname{Var}X_i+2\sum_{i<j}\operatorname{Cov}(X_i,X_j).$$

**Types (interpretation of $\rho$).**

| $\rho$ | Meaning |
|---|---|
| $+1$ / $-1$ | exact increasing / decreasing linear relation |
| near $0$ | weak or no *linear* relation |
| $\lvert\rho\rvert$ moderate | scatter around a line; $\rho^2$ = fraction of $\operatorname{Var}(Y)$ explained by the best linear predictor |

**Independent $\Rightarrow$ uncorrelated, but not conversely.** Zero covariance says only "no linear trend". Example: $X\sim U(-1,1)$, $Y=X^2$. Then $E[XY]=E[X^3]=0$ and $E[X]=0$, so $\operatorname{Cov}=0$, yet $Y$ is a function of $X$. (An important exception: for jointly **normal** variables, uncorrelated does imply independent.)

```mermaid
flowchart LR
    I["Independent"] -- "always implies" --> U["Uncorrelated<br/>Cov = 0"]
    U -. "does NOT imply<br/>(except jointly normal)" .-> I
    L["Exact linear relation<br/>abs(rho) = 1"] --> D["Dependent"]
    U --> V["Var(X + Y) = Var X + Var Y"]
```

*The hierarchy of relationships: independence is the strongest "no relation" statement, zero correlation the weakest.*

**Practical relevance.** Portfolio risk, multicollinearity in regression, PCA and Gaussian models (covariance matrices).

### 2.8 Sums of random variables

**Definition.** For independent $X,Y$ the PMF or PDF of $Z=X+Y$ is the convolution
$p_Z(z)=\sum_xp_X(x)p_Y(z-x)$, $f_Z(z)=\int f_X(x)f_Y(z-x)dx$.

**Intuition.** To reach total $z$, $X$ takes some value $x$ and $Y$ must supply the rest $z-x$; add up all ways, weighting by probability. Graphically one density is flipped and slid across the other; the sum density is the overlap area at each shift, which is why sums are *smoother* and *wider* than the parts.

**Purpose and significance.** Totals (total demand, total error, a sample sum) are the most common derived quantities.

**Detailed explanation.** Without independence the convolution is invalid, but **mean and variance rules still hold**: $E[X+Y]=E[X]+E[Y]$ always and $\operatorname{Var}(X+Y)=\operatorname{Var}X+\operatorname{Var}Y+2\operatorname{Cov}(X,Y)$. For the general (dependent) case find the distribution of $Z$ from the joint: $F_Z(z)=\iint_{x+y\le z}f(x,y)\,dx\,dy$.

**Short example.** Two independent Bernoulli-type variables with PMFs $(0.5,0.3,0.2)$ and $(0.6,0.4)$ give a sum with PMF $(0.30,0.38,0.24,0.08)$ (Section 6.3).

**Practical relevance.** Totals in queues, equicorrelated sums in risk (Section 6.4), and the sample mean (Topic 6).

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Working procedure for a joint-distribution problem

1. **Sketch the support** and mark where $f>0$.
2. **Validate** the joint: non-negative and total mass $1$ (this fixes unknown constants).
3. **Marginals:** integrate out the other variable over its range *for that value*.
4. **Conditionals:** joint divided by the marginal of the conditioning variable.
5. **Independence:** test factorisation and the rectangle, or find one violating point.
6. **Summaries:** $E[X]$, $E[XY]$, $\operatorname{Cov}$, $\rho$ by double integrals or sums.
7. **Events:** $P((X,Y)\in A)$ integrates $f$ over $A\cap\text{support}$.

### 3.2 Special cases and boundary conditions

- *Rectangle versus non-rectangle supports.* Limits are constants on a rectangle and depend on the other variable otherwise.
- *Degenerate dependence.* If $Y=aX+b$ the joint has no density on the plane (all mass on a line), though each marginal may have one.
- *Discrete table checks.* One cell with $p(x,y)\ne p_X(x)p_Y(y)$ disproves independence; all cells must match to prove it.
- *Bivariate normal* *(supplementary)*: uncorrelated implies independent; the conditional distribution of $Y$ given $X=x$ is normal with mean $\rho x$ and variance $1-\rho^2$ for standardized variables (Section 5.3).

### 3.3 Why dependence matters for sums

For $n$ equicorrelated variables with common variance $\sigma^2$ and correlation $\rho$, $\operatorname{Var}\big(\sum X_i\big)=n\sigma^2\big(1+(n-1)\rho\big)$. With $\rho>0$ the variance of the mean no longer falls as $\sigma^2/n$: it tends to $\rho\sigma^2$, so adding correlated observations stops helping. The effective number of independent observations is $n_{\text{eff}}=n/(1+(n-1)\rho)$ (Section 6.4).

### 3.4 Advantages and limitations

| Tool | Advantage | Limitation |
|---|---|---|
| Joint PDF/PMF | complete information | hard to estimate in high dimension |
| Marginals | simple | lose dependence |
| Conditionals | predictive model | need the joint or a model |
| Correlation | one number, unit-free | linear association only |
| Independence | factorizes everything | rarely exactly true |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Rectangle probability from the joint CDF

$P(a<X\le b,\,c<Y\le d)=P(a<X\le b,\,Y\le d)-P(a<X\le b,\,Y\le c)=[F(b,d)-F(a,d)]-[F(b,c)-F(a,c)]$, which is the stated formula. $\blacksquare$

### 4.2 Marginal from the joint

By the law of total probability over the partition $\{Y=y\}$, $P(X=x)=\sum_yP(X=x,Y=y)$. For densities, $P(a<X\le b)=P(a<X\le b,\,-\infty<Y<\infty)=\int_a^b\Big(\int f(x,y)dy\Big)dx$, so the inner integral is the density of $X$. $\blacksquare$

### 4.3 Independence implies factorization of expectations

If $f=f_Xf_Y$ then $E[g(X)h(Y)]=\iint g(x)h(y)f_X(x)f_Y(y)dxdy=\int g f_X\,dx\int h f_Y\,dy=E[g(X)]E[h(Y)]$. With $g(x)=x$, $h(y)=y$ this gives $E[XY]=E[X]E[Y]$, hence $\operatorname{Cov}=0$. $\blacksquare$

### 4.4 Tower law and total variance

$E[Y]=\iint y f(x,y)\,dy\,dx=\int\Big(\int y f_{Y\mid X}(y\mid x)dy\Big)f_X(x)dx=\int\psi(x)f_X(x)dx=E[\psi(X)]$.

For the variance, $E[Y^2]=E\big[E[Y^2\mid X]\big]=E\big[\operatorname{Var}(Y\mid X)+\psi(X)^2\big]$ (because $E[Y^2\mid X]=\operatorname{Var}(Y\mid X)+\psi(X)^2$). Subtract $(E[Y])^2=(E[\psi(X)])^2$:

$$\operatorname{Var}(Y)=E[\operatorname{Var}(Y\mid X)]+\big(E[\psi(X)^2]-(E[\psi(X)])^2\big)=E[\operatorname{Var}(Y\mid X)]+\operatorname{Var}(\psi(X)).\ \blacksquare$$

### 4.5 The correlation bound (Cauchy-Schwarz)

For any real $t$, $0\le\operatorname{Var}(X-tY)=\sigma_X^2-2t\operatorname{Cov}(X,Y)+t^2\sigma_Y^2$. A non-negative quadratic in $t$ has non-positive discriminant: $4\operatorname{Cov}^2-4\sigma_X^2\sigma_Y^2\le0$, i.e. $\operatorname{Cov}^2\le\sigma_X^2\sigma_Y^2$ and $\lvert\rho\rvert\le1$. Equality holds iff $\operatorname{Var}(X-tY)=0$ for some $t$, i.e. $X=tY+\text{const}$ with probability $1$: an exact linear relation. $\blacksquare$

### 4.6 Variance of a sum and of an equicorrelated sum

$\operatorname{Var}(X+Y)=E[(X'+Y')^2]$ with centred variables $X',Y'$, giving $\operatorname{Var}X+\operatorname{Var}Y+2\operatorname{Cov}(X,Y)$. For $n$ equicorrelated variables, the $n$ variances give $n\sigma^2$ and the $n(n-1)$ ordered pairs give $n(n-1)\rho\sigma^2$, so $\operatorname{Var}\sum X_i=n\sigma^2(1+(n-1)\rho)$. $\blacksquare$

### 4.7 Convolution formula

For independent $X,Y$ and $Z=X+Y$, $F_Z(z)=\iint_{x+y\le z}f_X(x)f_Y(y)dydx=\int f_X(x)F_Y(z-x)dx$. Differentiating with respect to $z$ gives $f_Z(z)=\int f_X(x)f_Y(z-x)dx$. $\blacksquare$

### 4.8 Conditional distribution of a bivariate normal *(supplementary)*

For standardized jointly normal $(X,Y)$ with correlation $\rho$, the joint density is $\frac1{2\pi\sqrt{1-\rho^2}}\exp\!\big(-\frac{x^2-2\rho xy+y^2}{2(1-\rho^2)}\big)$. Dividing by the $N(0,1)$ marginal of $X$ and completing the square in $y$ gives $Y\mid X=x\sim N(\rho x,\,1-\rho^2)$. The conditional mean is linear in $x$, the conditional variance does not depend on $x$, and the explained fraction of variance is $\rho^2$.

---

## 5. Executable Models (Python)

### 5.1 Joint tables: marginals, conditionals, covariance and Bayes

**Pseudocode.**

```text
px <- row sums;  py <- column sums
E[X] <- xs . px;  E[XY] <- sum of x y p(x,y)
Cov <- E[XY] - E[X] E[Y];  rho <- Cov / (sd_X sd_Y)
independent <- every cell equals px[i] * py[j]
conditional p(y | X = x) <- row x divided by px[x]
machine/defect: joint[m, d] <- P(m) P(d | m); Bayes by column
```

```python
import numpy as np

def summarise(p, xs, ys):
    """Marginals, moments, covariance, rho and independence test."""
    p, xs, ys = np.asarray(p), np.asarray(xs), np.asarray(ys)
    px, py = p.sum(axis=1), p.sum(axis=0)
    ex, ey = xs @ px, ys @ py
    exy = xs @ p @ ys
    vx = xs**2 @ px - ex**2
    vy = ys**2 @ py - ey**2
    cov = exy - ex * ey
    rho = cov / np.sqrt(vx * vy)
    indep = np.allclose(p, np.outer(px, py))
    return px, py, ex, ey, exy, cov, rho, indep

# joint table of Q1 (rows X in {0,1}, columns Y in {0,1,2})
p = [[0.10, 0.20, 0.10],
     [0.20, 0.10, 0.30]]
xs, ys = [0, 1], [0, 1, 2]
px, py, ex, ey, exy, cov, rho, ind = summarise(p, xs, ys)
print("px", px, "py", py)
print("E[X] %.2f E[Y] %.2f E[XY] %.2f" % (ex, ey, exy))
print("cov %.2f rho %.4f independent %s" % (cov, rho, ind))
P = np.array(p)
cond1 = P[1] / px[1]
print("p(y|X=1)", np.round(cond1, 4), "E %.4f" % (cond1 @ ys))
cond0 = P[0] / px[0]
print("p(y|X=0)", np.round(cond0, 4), "E %.4f" % (cond0 @ ys))
mask = np.add.outer(xs, ys) <= 1
print("P(X+Y<=1) = %.2f" % P[mask].sum())
print("p(0,0) = %.2f vs px*py = %.2f" % (P[0, 0], px[0] * py[0]))

# two different joints with the SAME marginals (0.5, 0.5)
a = [[0.25, 0.25], [0.25, 0.25]]
b = [[0.50, 0.00], [0.00, 0.50]]
for name, t in (("independent", a), ("copies", b)):
    r = summarise(t, [0, 1], [0, 1])
    print("%-11s px %s py %s cov %.2f rho %.2f" %
          (name, r[0], r[1], r[5], r[6]))

# machine / defect model: multiplication rule and Bayes
pm = np.array([0.5, 0.3, 0.2])
pd = np.array([0.01, 0.02, 0.05])
joint = np.column_stack([pm * (1 - pd), pm * pd])
pdef = joint[:, 1].sum()
post = joint[:, 1] / pdef
print("P(defective) = %.4f" % pdef)
print("P(machine | defective)", np.round(post, 4))
m = np.array([1, 2, 3])
r = summarise(joint, m, [0, 1])
ex2, ey2, cov2, rho2 = r[2], r[3], r[5], r[6]
print("E[M] %.2f E[D] %.4f cov %.5f rho %.4f" %
      (ex2, ey2, cov2, rho2))
print("E[M | D=1] = %.4f" % (m @ post))
print("P(D=1 | M=3) = %.2f vs P(D=1) = %.3f" % (pd[2], pdef))
```

*Output:*

```text
px [0.4 0.6] py [0.3 0.3 0.4]
E[X] 0.60 E[Y] 1.10 E[XY] 0.70
cov 0.04 rho 0.0983 independent False
p(y|X=1) [0.3333 0.1667 0.5   ] E 1.1667
p(y|X=0) [0.25 0.5  0.25] E 1.0000
P(X+Y<=1) = 0.50
p(0,0) = 0.10 vs px*py = 0.12
independent px [0.5 0.5] py [0.5 0.5] cov 0.00 rho 0.00
copies      px [0.5 0.5] py [0.5 0.5] cov 0.25 rho 1.00
P(defective) = 0.0210
P(machine | defective) [0.2381 0.2857 0.4762]
E[M] 1.70 E[D] 0.0210 cov 0.01130 rho 0.1009
E[M | D=1] = 2.2381
P(D=1 | M=3) = 0.05 vs P(D=1) = 0.021
```

**Reading the output.** The marginals are $(0.4,0.6)$ and $(0.3,0.3,0.4)$; $\operatorname{Cov}=0.04$, $\rho=0.0983$, and the cell $p(0,0)=0.10$ differs from $0.12$, so the variables are dependent. The conditional means are $E[Y\mid X=1]=1.1667$ and $E[Y\mid X=0]=1$. The two $2\times2$ joints share the marginals $(0.5,0.5)$ but have $\rho=0$ and $\rho=1$: **the marginals do not determine the joint**. In the machine/defect model $P(\text{defective})=0.0210$ and the posterior over machines $(0.2381,0.2857,0.4762)$ shifts towards machine 3, whose defect rate is highest.

**Complexity.** $O(mn)$ for an $m\times n$ table. **Edge cases:** a conditional is undefined when the marginal is $0$; floating-point `allclose` is used for independence because exact equality fails after arithmetic.

### 5.2 Continuous joint densities by numerical integration

**Pseudocode.**

```text
total <- double integral of f over the support       (should be 1)
E[X], E[XY], E[X^2] <- double integrals of x f, xy f, x^2 f
Cov, rho from the moments; P(X+Y <= 1) <- integral over triangle
rectangle probability: formula with F versus direct integral
tower law: integrate psi(x) f_X(x)
```

```python
import numpy as np
from scipy import integrate

def f(y, x):
    """Joint density f(x,y) = x + y on the unit square."""
    return x + y

def dbl(g, ylim=(0, 1), xlim=(0, 1)):
    val, _ = integrate.dblquad(g, *xlim, *ylim)
    return val

total = dbl(f)
ex = dbl(lambda y, x: x * f(y, x))
exy = dbl(lambda y, x: x * y * f(y, x))
ex2 = dbl(lambda y, x: x * x * f(y, x))
var = ex2 - ex**2
cov = exy - ex**2
print("total %.4f E[X] %.4f E[XY] %.4f" % (total, ex, exy))
print("Var X %.4f Cov %.5f rho %.4f" % (var, cov, cov / var))
tri, _ = integrate.dblquad(f, 0, 1, 0, lambda x: 1 - x)
print("P(X+Y<=1) = %.4f" % tri)

def F(x, y):
    return (x * x * y + x * y * y) / 2

# rectangle probability P(0.2<X<=0.6, 0.1<Y<=0.5)
rect = F(0.6, 0.5) - F(0.2, 0.5) - F(0.6, 0.1) + F(0.2, 0.1)
direct, _ = integrate.dblquad(f, 0.2, 0.6, 0.1, 0.5)
print("rectangle: formula %.4f direct %.4f" % (rect, direct))

# conditional mean psi(x) = (3x+2)/(6x+3) and the tower law
psi = lambda x: (3 * x + 2) / (6 * x + 3)
fx = lambda x: x + 0.5
for x in (0.0, 0.5, 1.0):
    print("E[Y|X=%.1f] = %.4f" % (x, psi(x)))
tower, _ = integrate.quad(lambda x: psi(x) * fx(x), 0, 1)
print("E[E[Y|X]] = %.4f (7/12 = %.4f)" % (tower, 7 / 12))

# how much does X help to predict Y?  Var Y = E[Var(Y|X)] + Var(psi)
ey2 = ex2
vy = ey2 - ex**2
ev, _ = integrate.quad(lambda x: (psi(x) ** 2) * fx(x), 0, 1)
v_psi = ev - ex**2
print("Var Y %.5f Var(E[Y|X]) %.6f" % (vy, v_psi))
print("exact (ln3-1)/144 = %.6f" % ((np.log(3) - 1) / 144))
print("explained: nonlinear %.5f, linear rho^2 %.5f" %
      (v_psi / vy, (1 / 11) ** 2))

# P(X<Y) for f = 6 exp(-(2x+3y)): independent exponentials
g = lambda y, x: 6 * np.exp(-2 * x - 3 * y)
p_lt, _ = integrate.dblquad(g, 0, np.inf, lambda x: x, np.inf)
print("P(X<Y) = %.4f" % p_lt)
tot, _ = integrate.dblquad(g, 0, np.inf, 0, np.inf)
print("normalisation %.4f" % tot)
```

*Output:*

```text
total 1.0000 E[X] 0.5833 E[XY] 0.3333
Var X 0.0764 Cov -0.00694 rho -0.0909
P(X+Y<=1) = 0.3333
rectangle: formula 0.1120 direct 0.1120
E[Y|X=0.0] = 0.6667
E[Y|X=0.5] = 0.5833
E[Y|X=1.0] = 0.5556
E[E[Y|X]] = 0.5833 (7/12 = 0.5833)
Var Y 0.07639 Var(E[Y|X]) 0.000685
exact (ln3-1)/144 = 0.000685
explained: nonlinear 0.00896, linear rho^2 0.00826
P(X<Y) = 0.4000
normalisation 1.0000
```

**Reading the output.** For $f=x+y$ the total mass is $1$, $E[X]=0.5833=7/12$, $E[XY]=1/3$, $\operatorname{Cov}=-0.00694=-1/144$, $\rho=-0.0909=-1/11$ and $P(X+Y\le1)=1/3$. The rectangle formula equals the direct integral ($0.1120$). The conditional mean falls from $0.6667$ to $0.5556$ as $x$ goes from $0$ to $1$, and the tower law returns $E[Y]=7/12$. The slice means explain only $0.9\%$ of $\operatorname{Var}(Y)$ (and linear prediction $0.8\%$), consistent with the weak correlation. For independent exponentials with rates $2$ and $3$, $P(X<Y)=2/5=0.4$.

**Complexity.** Adaptive quadrature in two dimensions; the cost grows quickly with dimension. **Edge cases:** the limits of the inner integral must follow the support (the triangle case uses `lambda x: 1 - x`).

### 5.3 Simulation: triangles, hierarchies, dependence without correlation, equicorrelation

**Pseudocode.**

```text
triangle f = 2 on 0 < x < y < 1: X <- min, Y <- max of two uniforms
hierarchy: X ~ U(0,1), Y | X ~ U(0, X)
uncorrelated but dependent: X ~ U(-1,1), Y <- X^2
equicorrelated sum: covariance matrix s^2 (rho J + (1-rho) I)
bivariate normal: condition on X near 1
```

```python
import itertools
import numpy as np

rng = np.random.default_rng(5103)
n = 1_000_000

# (a) triangle f = 2 on 0<x<y<1: X = min, Y = max of two uniforms
u = rng.random((n, 2))
x, y = u.min(axis=1), u.max(axis=1)
c = np.cov(x, y)
print("triangle: E[X] %.4f E[Y] %.4f" % (x.mean(), y.mean()))
print("  cov %.4f (1/36 = %.4f) rho %.4f" %
      (c[0, 1], 1 / 36, np.corrcoef(x, y)[0, 1]))
sl = (x > 0.39) & (x < 0.41)
print("  E[Y | X near 0.4] = %.3f (theory 0.700)" % y[sl].mean())

# (b) hierarchy X ~ U(0,1), Y | X ~ U(0, X)
x = rng.random(n)
y = rng.random(n) * x
print("hierarchy: E[Y] %.4f Var %.4f Cov %.4f" %
      (y.mean(), y.var(), np.cov(x, y)[0, 1]))
print("  theory 0.2500 %.4f %.4f" % (7 / 144, 1 / 24))

# (c) uncorrelated but dependent: Y = X^2, X ~ U(-1,1)
x = rng.uniform(-1, 1, n)
y = x**2
print("Y = X^2: corr %.4f" % np.corrcoef(x, y)[0, 1])
big = np.abs(x) > 0.9
print("  P(Y > 0.81) = %.4f but P(Y>0.81 | |X|>0.9) = %.1f" %
      ((y > 0.81).mean(), (y[big] > 0.81).mean()))

# (d) equicorrelated variables: Var(sum) = n s^2 (1 + (n-1) rho)
k, s, rho = 10, 2.0, 0.3
cov = s * s * (rho * np.ones((k, k)) + (1 - rho) * np.eye(k))
z = rng.multivariate_normal(np.zeros(k), cov, size=200_000)
tot = z.sum(axis=1)
print("sum of 10: simulated %.1f, formula %.1f" %
      (tot.var(), k * s * s * (1 + (k - 1) * rho)))
print("mean: var %.3f, independent %.3f, n_eff %.2f" %
      (z.mean(axis=1).var(), s * s / k, k / (1 + (k - 1) * rho)))

# (e) two balls without replacement from 3 red, 2 blue (exact)
balls = [1, 1, 1, 0, 0]
pairs = list(itertools.permutations(range(5), 2))
a = np.array([balls[i] for i, j in pairs])
b = np.array([balls[j] for i, j in pairs])
pab = (a * b).mean()
print("urn: P(R1) %.2f P(R1R2) %.2f cov %.3f" %
      (a.mean(), pab, pab - a.mean() * b.mean()))
print("  Var(R1+R2) = %.3f" % (a + b).var())

# (f) convolution of independent discrete variables
px = np.array([0.5, 0.3, 0.2])
py = np.array([0.6, 0.4])
pz = np.convolve(px, py)
vals = np.arange(len(pz))
ez = vals @ pz
print("pZ", np.round(pz, 2), "sum %.2f" % pz.sum())
print("E[Z] %.2f Var[Z] %.2f" % (ez, vals**2 @ pz - ez**2))

# (g) bivariate normal: corr and conditional mean/variance
r = 0.8
z = rng.multivariate_normal([0, 0], [[1, r], [r, 1]], size=n)
sel = np.abs(z[:, 0] - 1.0) < 0.02
print("normal: corr %.3f" % np.corrcoef(z.T)[0, 1])
print("  X near 1: E[Y|X] %.3f (rho x = 0.8) Var %.3f (0.36)" %
      (z[sel, 1].mean(), z[sel, 1].var()))
```

*Output:*

```text
triangle: E[X] 0.3330 E[Y] 0.6666
  cov 0.0277 (1/36 = 0.0278) rho 0.4991
  E[Y | X near 0.4] = 0.699 (theory 0.700)
hierarchy: E[Y] 0.2502 Var 0.0487 Cov 0.0417
  theory 0.2500 0.0486 0.0417
Y = X^2: corr -0.0034
  P(Y > 0.81) = 0.1000 but P(Y>0.81 | |X|>0.9) = 1.0
sum of 10: simulated 147.6, formula 148.0
mean: var 1.476, independent 0.400, n_eff 2.70
urn: P(R1) 0.60 P(R1R2) 0.30 cov -0.060
  Var(R1+R2) = 0.360
pZ [0.3  0.38 0.24 0.08] sum 1.00
E[Z] 1.10 Var[Z] 0.85
normal: corr 0.800
  X near 1: E[Y|X] 0.792 (rho x = 0.8) Var 0.363 (0.36)
```

**Reading the output.** For the triangle density the simulated covariance is $0.0277$ ($1/36=0.0278$) and $\rho=0.499$; the conditional mean at $x=0.4$ is $0.699$ against the exact $(1+x)/2=0.7$. The hierarchy gives $E[Y]=0.2502$, $\operatorname{Var}(Y)=0.0487$ and $\operatorname{Cov}=0.0417$ (exact $0.25$, $0.0486$, $0.0417$). $Y=X^2$ has correlation $-0.003$ yet $P(Y>0.81)=0.10$ while $P(Y>0.81\mid\lvert X\rvert>0.9)=1$: the variables are strongly dependent. Ten equicorrelated variables ($\rho=0.3$) have $\operatorname{Var}(\text{sum})=147.6$ (formula $148$) and the variance of their mean is $1.476$, against $0.4$ for independent data, so $n_{\text{eff}}=2.7$. The urn without replacement has covariance $-0.06$ and $\operatorname{Var}(R_1+R_2)=0.36$. The convolution of two PMFs gives $(0.30,0.38,0.24,0.08)$. The bivariate normal with $\rho=0.8$ has $E[Y\mid X=1]\approx0.792$ and conditional variance $0.363\approx1-\rho^2=0.36$.

**Complexity.** $O(N)$ per experiment ($N=10^6$). **Edge cases:** conditioning on a measure-zero event is approximated by a thin slice $\lvert X-1\rvert<0.02$.

---

## 6. Worked Examples and Problem Solving

### 6.1 A joint density on the unit square

**Problem.** The joint density of $(X,Y)$ is $f(x,y)=x+y$ for $0\le x\le1$, $0\le y\le1$, and $0$ otherwise. Find (a) that it is a valid density and its joint CDF, (b) the marginals, (c) $f_{Y\mid X}$ and $E[Y\mid X=x]$, (d) $P(X+Y\le1)$, (e) $\operatorname{Cov}(X,Y)$ and $\rho$, (f) whether $X,Y$ are independent.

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

$$\operatorname{Cov}(X,Y)=\tfrac13-\Big(\tfrac7{12}\Big)^2=\tfrac{48-49}{144}=-\tfrac1{144}.$$

$E[X^2]=\int_0^1x^2(x+\tfrac12)dx=\tfrac14+\tfrac16=\tfrac5{12}$, so $\operatorname{Var}X=\tfrac5{12}-\tfrac{49}{144}=\tfrac{11}{144}=\operatorname{Var}Y$. Hence

$$\rho=\frac{-1/144}{11/144}=-\frac1{11}\approx-0.0909.$$

**(f) Independence.** $f_Xf_Y=(x+\tfrac12)(y+\tfrac12)\ne x+y$ (e.g. at $x=y=0$: $\tfrac14\ne0$). Also $\operatorname{Cov}\ne0$. So $X,Y$ are **dependent**, although the correlation is small. Note the support is a rectangle, but $x+y$ does not factorise as $g(x)h(y)$.

**Tower-law check.** $E\big[E[Y\mid X]\big]=\int_0^1\frac{3x+2}{6x+3}\,(x+\tfrac12)dx=\int_0^1\frac{3x+2}{6}dx=\tfrac14+\tfrac13=\tfrac7{12}=E[Y]$ (verified).

**Interpretation.** The weak negative correlation $-1/11$ matches the gentle downward slope of $E[Y\mid X=x]$ from $2/3$ to $5/9$. Section 5.2 reproduces $E[X]=0.5833$, $E[XY]=0.3333$, $\operatorname{Var}X=0.0764$ and $P(X+Y\le1)=0.3333$.

### 6.2 Machines and defects: a joint table from a conditional model

**Problem.** Machine $M\in\{1,2,3\}$ produces $50\%$, $30\%$, $20\%$ of the items with defect rates $1\%$, $2\%$, $5\%$. Let $D=1$ if an item is defective. Find the joint PMF, $P(D=1)$, $P(M\mid D=1)$, $\operatorname{Cov}(M,D)$ and $\rho$.

**Given.** $P(M)=(0.5,0.3,0.2)$, $P(D=1\mid M)=(0.01,0.02,0.05)$.

**Approach.** The multiplication rule builds the joint, marginalization gives $P(D=1)$, and division gives the conditional.

**Solution.** The joint cells are $P(M=m,D=1)=0.005,\,0.006,\,0.010$ and $P(M=m,D=0)=0.495,\,0.294,\,0.190$. Then $P(D=1)=0.021$ and $P(M\mid D=1)=\big(\frac{0.005}{0.021},\frac{0.006}{0.021},\frac{0.010}{0.021}\big)=(0.2381,0.2857,0.4762)$. Moments: $E[M]=1.7$, $E[D]=0.021$, and $\operatorname{Cov}(M,D)=0.0113$, so $\rho=0.1009$. The conditional mean $E[M\mid D=1]=2.2381>E[M]=1.7$.

**Interpretation.** Observing a defect shifts belief towards the machine with the high defect rate, and the positive covariance records that large machine numbers go with defects. The correlation is small ($0.10$) because defects are rare, even though the dependence is real: $P(D=1\mid M=3)=0.05$ against $P(D=1)=0.021$. The program of Section 5.1 prints every number.

### 6.3 The distribution of a sum of independent discrete variables

**Problem.** $X$ has PMF $(0.5,0.3,0.2)$ on $\{0,1,2\}$ and $Y$ has PMF $(0.6,0.4)$ on $\{0,1\}$; they are independent. Find the PMF, mean and variance of $Z=X+Y$.

**Approach.** Convolution, then check the moment rules.

**Solution.** $P(Z=0)=0.5(0.6)=0.30$; $P(Z=1)=0.5(0.4)+0.3(0.6)=0.38$; $P(Z=2)=0.3(0.4)+0.2(0.6)=0.24$; $P(Z=3)=0.2(0.4)=0.08$. The total is $1.00$. $E[Z]=0.38+0.48+0.24=1.10$ and $E[Z^2]=0.38+0.96+0.72=2.06$, so $\operatorname{Var}Z=2.06-1.21=0.85$. Check with the moment rules: $E[X]=0.3+0.4=0.7$, $E[X^2]=0.3+0.8=1.1$, $\operatorname{Var}X=1.1-0.49=0.61$; $E[Y]=0.4$, $\operatorname{Var}Y=0.4\times0.6=0.24$. Then $0.7+0.4=1.1$ and $0.61+0.24=0.85$, in agreement.

**Interpretation.** The convolution and the moment rules agree (independence makes the variances add); the sum is wider than either part and its mean is the sum of the means. The program of Section 5.3 prints $E[Z]=1.10$ and $\operatorname{Var}Z=0.85$.

### 6.4 Effective sample size with correlated observations

**Problem.** Ten measurements each have standard deviation $2$ and pairwise correlation $0.3$. Find the variance of their mean and the effective number of independent observations.

**Approach.** $\operatorname{Var}(\bar X)=\frac{\sigma^2}{n}\big(1+(n-1)\rho\big)$.

**Solution.** $\operatorname{Var}(\bar X)=\frac{4}{10}\big(1+9(0.3)\big)=0.4\times3.7=1.48$, and $n_{\text{eff}}=\frac{10}{3.7}=2.70$. If the measurements were independent the variance would be $0.4$.

**Interpretation.** Correlated data carry much less information: ten readings are worth about $2.7$ independent ones, and as $n\to\infty$ the variance of the mean tends to $\rho\sigma^2=1.2$, not to $0$. The simulation of Section 5.3 gives $1.476$.

---

## 7. Comparative Analysis

### 7.1 Joint, marginal and conditional

| Object | Obtained by | Answers | Loses |
|---|---|---|---|
| Joint | modelling or data | everything about the pair | nothing |
| Marginal | summing or integrating out one variable | behaviour of one variable ignoring the other | the dependence |
| Conditional | joint divided by marginal | behaviour of one given the other | information on the conditioning variable's own law |

### 7.2 Independent, uncorrelated, dependent

| Property | Independent | Uncorrelated | Linearly related |
|---|---|---|---|
| $f=f_Xf_Y$ | yes | not necessarily | no |
| $\operatorname{Cov}=0$ | yes | yes | no ($\lvert\rho\rvert=1$) |
| $E[XY]=E[X]E[Y]$ | yes | yes | no |
| Convolution valid | yes | no (needs independence) | no |
| $\operatorname{Var}(X+Y)$ | sum | sum | $(\sigma_X\pm\sigma_Y)^2$ |

### 7.3 Discrete and continuous joint models

| Aspect | Discrete | Continuous |
|---|---|---|
| Description | joint table | joint density |
| Marginal | row and column sums | integrate out |
| Probability of an event | add cells | integrate over region |
| Independence test | every cell | factorization and rectangular support |
| Conditional | normalized row | normalized slice |

### 7.4 Moment rules: what needs independence

| Quantity | Always valid | Needs independence or zero covariance |
|---|---|---|
| $E[X+Y]$ | yes | no |
| $E[XY]$ | no | yes |
| $\operatorname{Var}(X+Y)$ | with $2\operatorname{Cov}$ | simple sum |
| Distribution of $X+Y$ | via the joint | convolution |

---

## 8. Real-World Applications and Case Studies

- **Machine learning.** A data set is a sample from a joint distribution of features and label; a discriminative model estimates $p(y\mid x)$, a generative model estimates $p(x,y)$; naive Bayes assumes conditional independence of features given the class.
- **Finance.** The joint distribution of asset returns gives portfolio risk through the covariance matrix; correlation spikes in a crash reduce diversification (Section 6.4 and Topic 3).
- **Quality control.** The machine-defect table of Section 6.2 turns defect reports into posterior blame for each machine.
- **Signal processing and sensors.** Two noisy readings of the same quantity are correlated through the shared signal; the conditional distribution of one given the other is the basis of filtering and of the Kalman filter.
- **Insurance and risk.** The total claim is a sum of dependent claims; ignoring positive correlation understates the variance of the total (Section 3.3).
- **Hierarchical and mixture models.** Section 10 (Question 3) describes $Y$ given $X$; the tower and total-variance laws give the marginal mean and variance without finding the marginal density.

*Case study: pairing measurements before and after a treatment (supplementary).* If a quantity is measured on the same units twice, the two readings are positively correlated through unit-level effects. The variance of the difference is $\sigma_1^2+\sigma_2^2-2\rho\sigma_1\sigma_2$, which is much smaller than for independent groups when $\rho$ is large. This is why paired designs detect smaller effects, and Topic 11 uses the paired $t$ test.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Concluding independence from a product-looking formula without checking the support. $f(x,y)=2$ on $0<x<y<1$ has no visible coupling but the triangular support makes $X,Y$ dependent ($E[Y\mid X=x]=(1+x)/2$ varies with $x$). A product form is valid only on a **rectangle**.

> **Watch Out:** Treating zero correlation as independence. $X\sim U(-1,1)$ and $Y=X^2$ are perfectly dependent yet uncorrelated (Section 5.3 shows $P(Y>0.81)=0.10$ but $P(Y>0.81\mid\lvert X\rvert>0.9)=1$). Correlation detects only linear association. The implication holds one way only (independent $\Rightarrow$ uncorrelated), except for jointly normal variables.

> **Watch Out:** Using $\operatorname{Var}(X+Y)=\operatorname{Var}X+\operatorname{Var}Y$ without independence (or at least zero covariance), or using the convolution formula for dependent variables. Without independence add $2\operatorname{Cov}(X,Y)$. Also, a marginal is obtained by integrating over the *other* variable's full range for that $x$ (for a non-rectangular support the limits depend on $x$).

> **Watch Out:** Believing that the marginals determine the joint. Two joints with the same marginals can have correlations $0$ and $1$ (Section 5.1). Never reconstruct a joint as the product of marginals unless independence is given.

> **Watch Out:** Forgetting to divide by the marginal when forming a conditional. A slice of the joint is not a distribution until it is rescaled by $f_X(x)$; $\int f(x,y)dy=f_X(x)\ne1$ in general.

> **Watch Out:** Misreading a small $\rho$ as "no relationship". For $f=x+y$ the correlation is $-0.09$ but $X$ and $Y$ are dependent (the conditional mean changes from $0.667$ to $0.556$), and for $Y=X^2$ it is $0$ with total dependence.

> **Watch Out:** Assuming that averaging always reduces variance like $\sigma^2/n$. With positively correlated observations the variance of the mean levels off at $\rho\sigma^2$ and the effective sample size is much smaller than $n$ (Section 6.4).

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (discrete joint table).** The joint PMF of $X\in\{0,1\}$ and $Y\in\{0,1,2\}$ is

| | $Y=0$ | $Y=1$ | $Y=2$ |
|---|---|---|---|
| $X=0$ | 0.10 | 0.20 | 0.10 |
| $X=1$ | 0.20 | 0.10 | 0.30 |

Find the marginals, $P(X+Y\le1)$, $E[Y\mid X=1]$, $\operatorname{Cov}(X,Y)$, $\rho$, and decide on independence.

*Solution.* Row totals: $p_X(0)=0.4$, $p_X(1)=0.6$. Column totals: $p_Y=(0.3,\,0.3,\,0.4)$.

$P(X+Y\le1)=p(0,0)+p(0,1)+p(1,0)=0.10+0.20+0.20=0.50$.

$p_{Y\mid X}(y\mid1)=p(1,y)/0.6=(\tfrac13,\tfrac16,\tfrac12)$, so $E[Y\mid X=1]=0+\tfrac16+1=\tfrac76$. (For comparison $E[Y\mid X=0]=(0.2+0.2)/0.4=1$.)

$E[X]=0.6$, $E[Y]=0.3+0.8=1.1$, $E[XY]=1(0.10)+2(0.30)=0.70$, so $\operatorname{Cov}=0.70-0.66=0.04$.
$\operatorname{Var}X=0.6-0.36=0.24$, $E[Y^2]=0.3+1.6=1.9$, $\operatorname{Var}Y=1.9-1.21=0.69$:

$$\rho=\frac{0.04}{\sqrt{0.24\times0.69}}=\frac{0.04}{0.4069}=0.0983.$$

Independence fails: $p(0,0)=0.10\ne p_X(0)p_Y(0)=0.4\times0.3=0.12$. One violated cell is enough. (Section 5.1 confirms every value.)

**Question 2 (non-rectangular support, conditional and total variance).** $f(x,y)=2$ on $0<x<y<1$. Find the marginals, $E[Y\mid X=x]$, $\operatorname{Cov}(X,Y)$ and $\rho$.

*Solution.* The triangle has area $\tfrac12$, so $f=2$ is valid. For fixed $x$, $y$ runs from $x$ to $1$; for fixed $y$, $x$ runs from $0$ to $y$:

$$f_X(x)=\int_x^12\,dy=2(1-x),\qquad f_Y(y)=\int_0^y2\,dx=2y.$$

Given $X=x$: $f_{Y\mid X}=\dfrac{2}{2(1-x)}=\dfrac1{1-x}$ on $(x,1)$, i.e. $Y\mid X=x\sim U(x,1)$ and $E[Y\mid X=x]=\dfrac{1+x}{2}$, $\operatorname{Var}(Y\mid X=x)=\dfrac{(1-x)^2}{12}$.

$E[X]=\int_0^1 2x(1-x)dx=\tfrac13$, $E[Y]=\int_0^12y^2dy=\tfrac23$ (tower check: $E[\frac{1+X}{2}]=\frac{1+1/3}{2}=\frac23$, verified).

$E[XY]=\int_0^1\!\!\int_0^y2xy\,dx\,dy=\int_0^1y^3dy=\tfrac14$, so $\operatorname{Cov}=\tfrac14-\tfrac13\cdot\tfrac23=\tfrac14-\tfrac29=\tfrac1{36}$.

$E[X^2]=\int_0^12x^2(1-x)dx=\tfrac16$, $\operatorname{Var}X=\tfrac16-\tfrac19=\tfrac1{18}$; $E[Y^2]=\int_0^12y^3dy=\tfrac12$, $\operatorname{Var}Y=\tfrac12-\tfrac49=\tfrac1{18}$.

$$\rho=\frac{1/36}{1/18}=\frac12.$$

Positive correlation: $Y>X$ always, so they rise together. Section 5.3 (minimum and maximum of two uniforms) gives covariance $0.0277\approx1/36$ and $\rho\approx0.499$.

**Question 3 (hierarchical model, total variance).** $X\sim U(0,1)$ and, given $X=x$, $Y\sim U(0,x)$. Find $E[Y]$, $\operatorname{Var}(Y)$ and $\operatorname{Cov}(X,Y)$.

*Solution.* $E[Y\mid X]=X/2$ and $\operatorname{Var}(Y\mid X)=X^2/12$.

Tower law: $E[Y]=E[X/2]=\tfrac14$.

Total variance: $E[\operatorname{Var}(Y\mid X)]=\tfrac1{12}E[X^2]=\tfrac1{12}\cdot\tfrac13=\tfrac1{36}$ and $\operatorname{Var}(E[Y\mid X])=\tfrac14\operatorname{Var}X=\tfrac14\cdot\tfrac1{12}=\tfrac1{48}$, so

$$\operatorname{Var}(Y)=\tfrac1{36}+\tfrac1{48}=\tfrac{4+3}{144}=\tfrac7{144}\approx0.0486.$$

Covariance: $E[XY]=E\big[X\,E[Y\mid X]\big]=E[X^2/2]=\tfrac16$ and $E[X]E[Y]=\tfrac12\cdot\tfrac14=\tfrac18$, so $\operatorname{Cov}=\tfrac16-\tfrac18=\tfrac1{24}$.

Section 5.3 gives $E[Y]=0.2502$, $\operatorname{Var}(Y)=0.0487$, $\operatorname{Cov}=0.0417$. This is the standard route for hierarchical models: describe $X$, then $Y$ given $X$, and use the tower and total-variance laws instead of computing the marginal of $Y$.

**Question 4 (dependence from sampling without replacement).** An urn holds $3$ red and $2$ blue balls; two are drawn without replacement. Let $R_i=1$ if the $i$-th ball is red. Find $\operatorname{Cov}(R_1,R_2)$ and $\operatorname{Var}(R_1+R_2)$, and compare with sampling with replacement.

*Solution.* $P(R_1=1)=P(R_2=1)=\frac35$ and $P(R_1=R_2=1)=\frac35\cdot\frac24=\frac3{10}$. Hence $\operatorname{Cov}=\frac3{10}-\frac9{25}=-0.06$. Each $R_i$ has variance $\frac35\cdot\frac25=0.24$, so $\operatorname{Var}(R_1+R_2)=0.24+0.24+2(-0.06)=0.36$. With replacement the draws are independent and the variance would be $0.48$. The negative covariance (a red ball makes the next red less likely) reduces the variance of the count; Section 5.3 prints $-0.060$ and $0.360$.

**Question 5 (probability that one exponential is smaller than another).** $X\sim\text{Exp}(2)$ and $Y\sim\text{Exp}(3)$ are independent (rates). Find $P(X<Y)$.

*Solution.* The joint density is $6e^{-2x-3y}$ on the positive quadrant, and the event is $\{y>x\}$. Do the inner integral first: $\int_x^\infty3e^{-3y}dy=e^{-3x}$. Then
$$P(X<Y)=\int_0^\infty2e^{-2x}\,e^{-3x}\,dx=\int_0^\infty2e^{-5x}dx=\frac25=0.4.$$
In general $P(X<Y)=\lambda_X/(\lambda_X+\lambda_Y)$: the faster process wins more often. Section 5.2 prints $0.4000$.

**Question 6 (conditional distribution of a bivariate normal).** $(X,Y)$ is standard bivariate normal with $\rho=0.8$. Find the distribution of $Y$ given $X=1$.

*Solution.* From the result of Section 4.8, $Y\mid X=1\sim N(\rho\cdot1,\ 1-\rho^2)=N(0.8,\ 0.36)$. The conditional standard deviation $0.6$ is smaller than the marginal $1$: knowing $X$ explains $\rho^2=64\%$ of the variance. Section 5.3 finds mean $0.792$ and variance $0.363$ among samples with $X$ near $1$.

**Question 7 (proof: the correlation coefficient lies in $[-1,1]$).** Prove $\lvert\rho\rvert\le1$ and characterize equality.

*Solution.* See Section 4.5: the non-negative quadratic $\operatorname{Var}(X-tY)=\sigma_X^2-2t\operatorname{Cov}+t^2\sigma_Y^2$ has discriminant $4\operatorname{Cov}^2-4\sigma_X^2\sigma_Y^2\le0$. Equality means the quadratic has a double root $t_0$ with $\operatorname{Var}(X-t_0Y)=0$, so $X=t_0Y+c$ with probability $1$. $\blacksquare$

**Question 8 (uncorrelated but dependent).** $X\sim U(-1,1)$ and $Y=X^2$. Show that $\operatorname{Cov}(X,Y)=0$ and that $X,Y$ are not independent.

*Solution.* $E[X]=0$, $E[XY]=E[X^3]=\int_{-1}^1\frac{x^3}2dx=0$, so $\operatorname{Cov}=0-0\cdot E[Y]=0$. For dependence take the events $\{\lvert X\rvert>0.9\}$ and $\{Y>0.81\}$: they are the same event, so $P(Y>0.81\mid\lvert X\rvert>0.9)=1$ while $P(Y>0.81)=P(\lvert X\rvert>0.9)=0.1$. The product rule $P(A\cap B)=P(A)P(B)$ fails ($0.1\ne0.01$). $\blacksquare$

---

## 11. Independent Practice Questions

1. The joint density of $(X,Y)$ is $f(x,y)=k\,xy$ for $0\le x\le1,\ 0\le y\le2$. Find $k$, the marginals and the joint CDF; decide whether $X,Y$ are independent and justify with the factorisation criterion; and compute $P(X+Y\le1)$.

2. Let $f(x,y)=e^{-y}$ for $0<x<y<\infty$. Find the marginal densities, the conditional density $f_{X\mid Y}(x\mid y)$ and $E[X\mid Y=y]$. Use the tower law to obtain $E[X]$, and compute $\operatorname{Cov}(X,Y)$.

3. (a) Prove that $\operatorname{Var}(aX+bY)=a^2\operatorname{Var}X+b^2\operatorname{Var}Y+2ab\,\operatorname{Cov}(X,Y)$ and use it to show that for $\operatorname{Var}X=\operatorname{Var}Y=\sigma^2$ the quantity $\operatorname{Var}(X-Y)$ can be $0$ only when $\rho=1$. (b) A portfolio holds equal amounts of two assets with standard deviations $0.2$ and $0.3$ and correlation $0.5$; find the standard deviation of the average return and explain how it changes if $\rho$ drops to $-0.5$.

4. The joint PMF of $X\in\{1,2\}$ and $Y\in\{1,2,3\}$ is $p(x,y)=c\,(x+2y)$. Find $c$, the marginals, $E[Y\mid X=2]$, $\operatorname{Cov}(X,Y)$ and $\rho$, and decide whether $X$ and $Y$ are independent.

5. $X$ and $Y$ are independent Poisson variables with means $\lambda_1$ and $\lambda_2$. Show that the conditional distribution of $X$ given $X+Y=n$ is binomial, identify its parameters, and use it to find $E[X\mid X+Y=n]$ and $\operatorname{Var}(X\mid X+Y=n)$.

---

## 12. Quick Revision Sheet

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
| Total variance | $\operatorname{Var}Y=E[\operatorname{Var}(Y\mid X)]+\operatorname{Var}(E[Y\mid X])$ |
| Covariance | $E[XY]-E[X]E[Y]$ |
| Correlation | $\rho=\operatorname{Cov}/(\sigma_X\sigma_Y)$, $\lvert\rho\rvert\le1$ |
| Variance of a sum | $\operatorname{Var}X+\operatorname{Var}Y+2\operatorname{Cov}$ |
| Equicorrelated sum | $n\sigma^2(1+(n-1)\rho)$; $n_{\text{eff}}=n/(1+(n-1)\rho)$ |
| Linear change | $\operatorname{Cov}(aX+b,cY+d)=ac\operatorname{Cov}(X,Y)$ |
| Sum density (independent) | $f_Z(z)=\int f_X(x)f_Y(z-x)dx$ |
| Rectangle probability | $F(b,d)-F(a,d)-F(b,c)+F(a,c)$ |
| Bivariate normal *(suppl.)* | $Y\mid X=x\sim N(\rho x,1-\rho^2)$ (standardized) |

### Decision rules

1. Always sketch the support; set integration limits from it.
2. Independence check: factorisation **and** rectangular support (or a single mismatched cell/point).
3. Marginal: integrate out the other variable. Conditional: joint divided by marginal.
4. Hierarchical model ("$Y$ given $X$"): use tower and total-variance laws.
5. Independent $\Rightarrow$ uncorrelated; uncorrelated $\not\Rightarrow$ independent (except jointly normal).
6. $\lvert\rho\rvert=1$ iff $Y=aX+b$ exactly; $\rho$ measures only linear association.
7. $E$ of a sum needs nothing; $\operatorname{Var}$ of a sum needs covariances; convolution needs independence.

### Handy results from the examples

| Joint | Result |
|---|---|
| $f=x+y$ on unit square | $f_X=x+\tfrac12$, $\operatorname{Cov}=-\tfrac1{144}$, $\rho=-\tfrac1{11}$, $P(X+Y\le1)=\tfrac13$ |
| $f=2$ on $0<x<y<1$ | $f_X=2(1-x)$, $f_Y=2y$, $\operatorname{Cov}=\tfrac1{36}$, $\rho=\tfrac12$ |
| $X\sim U(0,1)$, $Y\mid X\sim U(0,X)$ | $E[Y]=\tfrac14$, $\operatorname{Var}Y=\tfrac7{144}$, $\operatorname{Cov}=\tfrac1{24}$ |
| Exp($\lambda_X$), Exp($\lambda_Y$) independent | $P(X<Y)=\lambda_X/(\lambda_X+\lambda_Y)$ |

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Topic 1 (conditional probability, independence), Topic 2 (distributions), Topic 3 (covariance), Topic 4 (sums, Jacobian); double integration.

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 6, inequalities and convergence | the law of large numbers and CLT concern sums of independent variables; Chebyshev uses $\operatorname{Var}(\bar X)$ |
| Topics 7 to 9, estimation | the likelihood of a sample is a joint density; independence turns it into a product |
| Topics 10 and 11, intervals and tests | joint distributions of the sample mean and sample variance (independent for normal data) |
| EAI 6103 | graphical models factorize joint distributions through conditional independence; Gaussian processes and PCA use covariance matrices |

**Suggested reading (established textbooks).**

- S. Ross, *A First Course in Probability* (jointly distributed random variables, Chapter 6; properties of expectation, Chapter 7).
- D. P. Bertsekas and J. N. Tsitsiklis, *Introduction to Probability* (Chapters 2 to 4: joint PMFs and PDFs, conditioning).
- G. Casella and R. L. Berger, *Statistical Inference* (multiple random variables, Chapter 4).
- J. K. Blitzstein and J. Hwang, *Introduction to Probability* (conditional expectation, Eve's law; supplementary).
