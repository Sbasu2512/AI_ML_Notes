# Mathematics of Machine Learning

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** Machine learning is "fitting a flexible function to data". Linear algebra stores data and functions as arrays of numbers. Probability tells us how to reason when data are noisy and incomplete, and it hands us the loss function. Calculus tells us how a tiny change in a parameter changes the error, and optimization uses that information to walk downhill. The learning paradigms (supervised, unsupervised, multi-task) describe what data we have and what we ask the function to do.

**Notation.** Scalars are plain ($a$), vectors are bold lowercase ($\mathbf{x}$, column vectors), matrices are bold uppercase ($\mathbf{X}$). A data set of $n$ examples with $d$ features is the **design matrix** $\mathbf{X}\in\mathbb{R}^{n\times d}$ whose $i$-th row is $\mathbf{x}_i^\top$. Items marked *(supplementary)* go beyond the listed syllabus bullets.

## 1. Introduction and Overview

**What the topic is about.** The mathematical toolkit used by every later module (Module 1.1) and a map of the three learning paradigms (Module 1.2).

**Why it matters.** Every model in this course is a composition of matrix products and simple nonlinearities (linear algebra), whose loss is a negative log-likelihood (probability), whose gradient comes from the chain rule (calculus), and whose parameters are found by an iterative or constrained optimizer.

**Problem addressed.** Given finite, noisy data, choose parameters of a model so that it predicts well on new data, and do so numerically reliably even when the number of features is very large.

**Prerequisites.** School-level algebra, basic derivatives and basic probability.

**Major components.**

```mermaid
flowchart LR
    LA["Linear algebra<br/>represent data and models"] --> M["Model f(x; w)"]
    PR["Probability<br/>noise and uncertainty"] --> OBJ["Objective J(w)<br/>loss + regularizer"]
    M --> OBJ
    OBJ --> CAL["Calculus<br/>gradient of J"]
    CAL --> OPT["Optimization<br/>update w"]
    OPT -->|"repeat until converged"| M
```

*Figure 1. How the four mathematical areas cooperate in every learning algorithm: linear algebra builds the model, probability justifies the objective, calculus differentiates it and optimization improves the parameters.*

```mermaid
flowchart TD
    T["Mathematics of ML"] --> F["1.1 Foundations"]
    T --> P["1.2 Learning paradigms"]
    F --> F1["Vectors, matrices, tensors, norms"]
    F --> F2["Probability, likelihood"]
    F --> F3["Gradients, Jacobians, chain rule"]
    F --> F4["Losses, regularization, constraints"]
    F --> F5["Numerical stability, high dimensions"]
    P --> P1["Supervised"]
    P --> P2["Unsupervised"]
    P --> P3["Multi-task"]
```

*Figure 2. Topic hierarchy following the syllabus.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Vectors, matrices and tensors

**Definition.** A **vector** $\mathbf{x}\in\mathbb{R}^d$ is an ordered list of $d$ numbers, a **matrix** $\mathbf{A}\in\mathbb{R}^{m\times n}$ a rectangular array, and a **tensor** a multi-axis array. The number of axes is its **order**.

**Intuition.** A data point is a point in $d$-dimensional space, a data set is a stack of points, and a linear map is a matrix that moves points.

**Purpose and significance.** One matrix product processes a whole batch at once, which is what makes modern training fast.

**Detailed explanation.**

| Object | Symbol | Shape | ML example |
|:--|:--|:--|:--|
| Scalar | $a$ | $()$ | learning rate $\eta$, loss |
| Vector | $\mathbf{x}$ | $(d)$ | one example, weight vector |
| Matrix | $\mathbf{X}$ | $(n,d)$ | design matrix, layer weights |
| Tensor | $\mathcal{X}$ | $(B,T,d)$ or $(B,C,H,W)$ | batch of sequences or images |

Operations: transpose $(\mathbf{AB})^\top=\mathbf{B}^\top\mathbf{A}^\top$; matrix-vector product $(\mathbf{Ax})_i=\sum_jA_{ij}x_j$ (a combination of the columns of $\mathbf{A}$); matrix product $(\mathbf{AB})_{ik}=\sum_jA_{ij}B_{jk}$ (inner dimensions must match; associative, not commutative; cost $O(mnp)$); Hadamard product $\mathbf{A}\odot\mathbf{B}$ (element-wise, used in gates and masks); outer product $\mathbf{xy}^\top$ (rank one); trace $\operatorname{tr}(\mathbf{AB})=\operatorname{tr}(\mathbf{BA})$; inverse (square, full rank only). The **rank** is the number of independent columns.

**Types and classifications.** Symmetric ($\mathbf{A}=\mathbf{A}^\top$), orthogonal ($\mathbf{Q}^\top\mathbf{Q}=\mathbf{I}$), diagonal, positive semi-definite (PSD: $\mathbf{x}^\top\mathbf{A}\mathbf{x}\ge0$ for all $\mathbf{x}$, equivalently all eigenvalues $\ge0$). Covariance matrices and Hessians of convex functions are PSD.

**Formulation.** A linear layer: $\mathbf{z}=\mathbf{Wx}+\mathbf{b}$. *Legend:* $\mathbf{W}\in\mathbb{R}^{m\times d}$ weights, $\mathbf{b}\in\mathbb{R}^m$ bias. *Meaning:* $m$ weighted sums of the inputs. *Reasoning:* the simplest map that respects scaling and addition (plus an offset). *Assumptions:* none (it is a definition). *Use:* building block of all networks. *Example:* for $\mathbf{A}=\begin{bmatrix}1&2\\3&4\end{bmatrix}$, $\mathbf{x}=(1,-1)^\top$, $\mathbf{Ax}=(-1,-1)^\top$.

**Short example.** A batch of $B$ sequences of $T$ tokens with $d$ features has shape $(B,T,d)$. A weight matrix $\mathbf{W}\in\mathbb{R}^{d\times d'}$ acts on the last axis and yields $(B,T,d')$; a bias of shape $(d')$ is **broadcast** over the other axes.

**Visual representation.**

```mermaid
flowchart LR
    X["X: (n, d)"] --> P["X W : (n, d')"]
    W["W: (d, d')"] --> P
    P --> A["+ b (broadcast)"]
    A --> O["Output: (n, d')"]
```

*A batched linear layer: shapes must agree on the shared axis $d$, and the bias is broadcast over the $n$ rows.*

**Practical relevance.** Shape bookkeeping is the most common source of bugs in deep-learning code; frameworks express contractions with `einsum`.

### 2.2 Inner products and norms

**Definition.** The **inner product** is $\langle\mathbf{x},\mathbf{y}\rangle=\mathbf{x}^\top\mathbf{y}=\sum_ix_iy_i=\|\mathbf{x}\|_2\|\mathbf{y}\|_2\cos\theta$. A **norm** $\|\cdot\|$ assigns a length and satisfies (i) $\|\mathbf{x}\|\ge0$ with equality only at $\mathbf{0}$, (ii) $\|a\mathbf{x}\|=|a|\|\mathbf{x}\|$, (iii) $\|\mathbf{x}+\mathbf{y}\|\le\|\mathbf{x}\|+\|\mathbf{y}\|$.

**Intuition.** The inner product measures alignment (positive: same direction, zero: orthogonal, negative: opposed); a norm measures size.

**Purpose and significance.** A linear model $\hat y=\mathbf{w}^\top\mathbf{x}+b$ is an inner product; losses and penalties are norms of errors or weights.

**Detailed explanation.** The **Cauchy-Schwarz inequality** $|\mathbf{x}^\top\mathbf{y}|\le\|\mathbf{x}\|_2\|\mathbf{y}\|_2$ guarantees that cosine similarity lies in $[-1,1]$. The component of $\mathbf{y}$ along a unit vector $\mathbf{u}$ is $(\mathbf{u}^\top\mathbf{y})\mathbf{u}$, and least squares is an orthogonal projection onto the column space of $\mathbf{X}$.

**Types and classifications.**

| Norm | Definition | Typical use |
|:--|:--|:--|
| $\ell_2$ | $\sqrt{\sum x_i^2}$ | squared error, ridge, weight decay |
| $\ell_1$ | $\sum\lvert x_i\rvert$ | absolute error, lasso (sparsity) |
| $\ell_\infty$ | $\max\lvert x_i\rvert$ | worst-case error, gradient clipping |
| $\ell_p$ | $(\sum\lvert x_i\rvert^p)^{1/p}$, $p\ge1$ | generalizes the above |
| Frobenius | $\sqrt{\sum A_{ij}^2}$ | penalty on a weight matrix |

The "$\ell_0$ norm" (count of non-zeros) is not a norm (it fails homogeneity) but expresses sparsity.

**Formulation.** Cosine similarity $\cos\theta=\dfrac{\mathbf{x}^\top\mathbf{y}}{\|\mathbf{x}\|\|\mathbf{y}\|}$. *Legend:* $\theta$ angle between the vectors. *Meaning:* scale-free similarity. *Reasoning:* divide the inner product by the two lengths. *Assumptions:* nonzero vectors. *Use:* embeddings, retrieval. *Example:* $\mathbf{x}=(1,2,2)$, $\mathbf{y}=(2,0,1)$: $\mathbf{x}^\top\mathbf{y}=4$, $\|\mathbf{x}\|=3$, $\|\mathbf{y}\|=\sqrt5$, $\cos\theta=0.5963$ (Section 5.1).

**Short example.** For $\mathbf{x}=(1,2,2)$: $\ell_1=5$, $\ell_2=3$, $\ell_\infty=2$.

**Visual representation.**

```mermaid
flowchart TD
    N["Norms"] --> L1["l1: sum of absolute values<br/>diamond ball, corners on axes<br/>promotes sparsity"]
    N --> L2["l2: Euclidean length<br/>round ball<br/>smooth shrinkage"]
    N --> LI["linf: largest entry<br/>square ball<br/>caps worst case"]
```

*The unit balls of the three main norms. The corners of the $\ell_1$ ball lie on the axes, which is why $\ell_1$ penalties drive weights to exactly zero.*

**Practical relevance.** $\ell_2$ and $\ell_1$ penalties, cosine similarity for embeddings and gradient clipping by norm all rely on these definitions.

### 2.3 Probability, expectation and likelihood

**Definition.** For random variables with joint $p(x,y)$: sum rule $p(x)=\sum_yp(x,y)$; product rule $p(x,y)=p(y\mid x)p(x)$; Bayes' rule $p(y\mid x)=\dfrac{p(x\mid y)p(y)}{p(x)}$ (posterior $\propto$ likelihood $\times$ prior); chain rule $p(x_{1:n})=\prod_tp(x_t\mid x_{<t})$. The **likelihood** is $L(\theta)=p(\mathcal{D}\mid\theta)=\prod_ip(x_i\mid\theta)$ viewed as a function of $\theta$ for fixed data.

**Intuition.** Probability quantifies uncertainty; the likelihood asks "for which parameter values would the data we saw be least surprising?"

**Purpose and significance.** It turns "fit the data" into a precise objective and explains where losses and regularizers come from.

**Detailed explanation.** Independence: $X\perp Y$ iff $p(x,y)=p(x)p(y)$; conditional independence $X\perp Y\mid Z$ iff $p(x,y\mid z)=p(x\mid z)p(y\mid z)$ (the basis of graphical models, Module 2). Expectation $\mathbb{E}[g(X)]=\sum g(x)p(x)$ or $\int g(x)p(x)dx$ is linear. $\operatorname{Var}(X)=\mathbb{E}[X^2]-\mu^2$, $\operatorname{Cov}(X,Y)=\mathbb{E}[XY]-\mu_X\mu_Y$, $\operatorname{Var}(aX+bY)=a^2\operatorname{Var}X+b^2\operatorname{Var}Y+2ab\operatorname{Cov}(X,Y)$, correlation $\rho\in[-1,1]$. Independent implies uncorrelated, not conversely. The covariance matrix $\boldsymbol\Sigma=\mathbb{E}[(\mathbf{x}-\boldsymbol\mu)(\mathbf{x}-\boldsymbol\mu)^\top]$ is symmetric and PSD.

**Types and classifications.**

| Distribution | Form | Mean, variance | Used for |
|:--|:--|:--|:--|
| Bernoulli($\theta$) | $\theta^x(1-\theta)^{1-x}$ | $\theta,\ \theta(1-\theta)$ | binary labels |
| Categorical($\boldsymbol\pi$) | $p(k)=\pi_k$ | - | classes, next token |
| Gaussian | $\frac{1}{\sqrt{2\pi\sigma^2}}e^{-(x-\mu)^2/2\sigma^2}$ | $\mu,\ \sigma^2$ | noise, priors, latents |
| Multivariate Gaussian | $\frac{\exp(-\frac12(\mathbf{x}-\boldsymbol\mu)^\top\boldsymbol\Sigma^{-1}(\mathbf{x}-\boldsymbol\mu))}{(2\pi)^{d/2}\lvert\boldsymbol\Sigma\rvert^{1/2}}$ | $\boldsymbol\mu,\ \boldsymbol\Sigma$ | vector noise, VAEs |
| Laplace($\mu,b$) | $\frac{1}{2b}e^{-\lvert x-\mu\rvert/b}$ | $\mu,\ 2b^2$ | robust noise, sparsity prior |

A discrete variable has a mass function summing to 1; a continuous one has a density integrating to 1 (a density can exceed 1).

**Formulation.** $\ell(\theta)=\sum_{i=1}^n\log p(x_i\mid\theta)$, $\hat\theta_{\text{MLE}}=\arg\max_\theta\ell(\theta)$. *Legend:* $\mathcal{D}=\{x_i\}$ i.i.d. data. *Meaning:* parameter value that makes the data most probable. *Reasoning:* the log turns a product into a sum (easier to differentiate, numerically stable) and does not move the maximizer. *Assumptions:* i.i.d. data, correct model family. *Use:* default estimator. *Example:* Bernoulli, $\hat\theta=n_1/n$ (Section 4.1).

**Short example.** Disease prevalence $1\%$, sensitivity $0.90$, false-positive rate $0.05$: $P(D\mid+)=\frac{0.009}{0.0585}=0.1538$. The low prior makes most positives false alarms.

**Visual representation.**

```mermaid
flowchart LR
    PR["Prior p(theta)"] --> PO["Posterior p(theta | D)"]
    LI["Likelihood p(D | theta)"] --> PO
    PO --> MAP["MAP: maximize posterior<br/>= loss + regularizer"]
    LI --> MLE["MLE: maximize likelihood<br/>= loss only"]
```

*Bayes' rule links the three estimators: the likelihood alone gives MLE, adding a prior gives MAP.*

**Practical relevance.** Cross-entropy, squared error and weight decay all come from this framework (next concept).

### 2.4 Noise models, loss functions and MAP

**Definition.** A **loss function** $\ell(\hat y,y)$ scores a prediction. **Maximum a posteriori (MAP)** estimation maximizes $p(\mathbf{w}\mid\mathcal{D})\propto p(\mathcal{D}\mid\mathbf{w})p(\mathbf{w})$.

**Intuition.** Choosing a noise model and a prior is the same as choosing a loss and a regularizer.

**Purpose and significance.** It justifies familiar losses and tells us when to use which (Gaussian noise: squared error; heavy tails: absolute error).

**Detailed explanation.** If $y=f(\mathbf{x};\mathbf{w})+\varepsilon$ with $\varepsilon\sim\mathcal{N}(0,\sigma^2)$, then $-\log p(y_i\mid\mathbf{x}_i,\mathbf{w})=\frac1{2\sigma^2}(y_i-\hat y_i)^2+\text{const}$, so MLE is least squares. With a Gaussian prior $w_j\sim\mathcal{N}(0,\tau^2)$ the extra term is $\frac1{2\tau^2}\|\mathbf{w}\|^2$, giving ridge regression with $\lambda=\sigma^2/\tau^2$.

**Types and classifications.**

| Assumption | Negative log-likelihood | Loss |
|:--|:--|:--|
| Gaussian noise | $\propto\sum(y-\hat y)^2$ | squared error (MSE) |
| Laplace noise | $\propto\sum\lvert y-\hat y\rvert$ | absolute error (MAE) |
| Bernoulli label | $-\sum[y\log p+(1-y)\log(1-p)]$ | binary cross-entropy |
| Categorical label | $-\sum\log p_{i,y_i}$ | cross-entropy |
| Gaussian prior on $\mathbf{w}$ | $\frac1{2\tau^2}\lVert\mathbf{w}\rVert_2^2$ | $\ell_2$ penalty (ridge) |
| Laplace prior on $\mathbf{w}$ | $\propto\lVert\mathbf{w}\rVert_1$ | $\ell_1$ penalty (lasso) |

Other losses: Huber (quadratic near $0$, linear in the tails), 0-1 loss (the true goal but non-differentiable) and hinge $\max(0,1-yf(\mathbf{x}))$ *(supplementary)*.

**Formulation.** $\hat{\mathbf{w}}_{\text{MAP}}=\arg\min_{\mathbf{w}}[-\log p(\mathcal{D}\mid\mathbf{w})-\log p(\mathbf{w})]$. *Legend:* first term data fit, second regularizer. *Meaning:* penalized fit. *Reasoning:* Bayes' rule and the monotone $\log$. *Assumptions:* the chosen noise and prior. *Use:* deriving losses. *Example:* $\sigma^2=0.5$, $\tau^2=0.5$ give $\lambda=1$ (Section 5.1).

**Short example.** For data $(9.8,10.1,10.0,9.9,10.2,30.0)$ the squared-error minimizer is the mean $13.33$ (dragged by the outlier), the absolute-error minimizer the median $\approx10.05$ (Section 5.1).

**Visual representation.**

```mermaid
flowchart LR
    G["Gaussian noise"] --> MSE["Squared error"]
    LP["Laplace noise"] --> MAE["Absolute error"]
    BE["Bernoulli / categorical"] --> CE["Cross-entropy"]
    GP["Gaussian prior"] --> RG["Ridge (l2)"]
    LPR["Laplace prior"] --> LS["Lasso (l1)"]
```

*Each probabilistic assumption on the left yields the loss or penalty on the right.*

**Practical relevance.** Choosing MAE or Huber when outliers are present, and weight decay as a Gaussian prior, are routine decisions.

### 2.5 Derivatives, gradients, Jacobians and the chain rule

**Definition.** The **gradient** of $f:\mathbb{R}^d\to\mathbb{R}$ is $\nabla f=(\partial f/\partial w_1,\dots,\partial f/\partial w_d)^\top$. The **Jacobian** of $\mathbf{f}:\mathbb{R}^n\to\mathbb{R}^m$ is the $m\times n$ matrix $J_{ij}=\partial f_i/\partial x_j$. The **Hessian** is the symmetric matrix of second derivatives $H_{ij}=\partial^2f/\partial x_i\partial x_j$.

**Intuition.** The gradient points in the direction of steepest increase; the Jacobian is the best linear approximation of a vector function; the Hessian describes curvature.

**Purpose and significance.** Gradients tell the optimizer how to change parameters; the chain rule makes this computable layer by layer (backpropagation).

**Detailed explanation.** The rate of change in a unit direction $\mathbf{u}$ is $\nabla f^\top\mathbf{u}=\|\nabla f\|\cos\theta$, largest for $\mathbf{u}\parallel\nabla f$ (Cauchy-Schwarz), so $-\nabla f$ is the steepest descent direction. Chain rule: Jacobians multiply, $\mathbf{J}_{y/x}=\mathbf{J}_g\mathbf{J}_h$, and for a scalar loss $\nabla_{\mathbf{w}}L=\mathbf{J}_{\mathbf{z}}^\top\nabla_{\mathbf{z}}L$. **Backpropagation is this rule applied from the loss backwards over a computation graph.**

**Types and classifications.** Partial derivative, directional derivative, gradient, Jacobian, Hessian; subgradient for non-smooth functions such as $|w|$ and ReLU.

**Formulation.** Useful identities (symmetric $\mathbf{A}$ where stated):

| Function | Gradient |
|:--|:--|
| $\mathbf{a}^\top\mathbf{w}$ | $\mathbf{a}$ |
| $\mathbf{w}^\top\mathbf{Aw}$ | $(\mathbf{A}+\mathbf{A}^\top)\mathbf{w}$ ($=2\mathbf{Aw}$ if symmetric) |
| $\lVert\mathbf{w}\rVert_2^2$ | $2\mathbf{w}$ |
| $\lVert\mathbf{Xw}-\mathbf{y}\rVert^2$ | $2\mathbf{X}^\top(\mathbf{Xw}-\mathbf{y})$ |
| $\sigma(z)=1/(1+e^{-z})$ | $\sigma(z)(1-\sigma(z))$ |
| $\tanh z$ | $1-\tanh^2z$ |

*Meaning/reasoning:* each follows from expanding and differentiating term by term. *Assumptions:* differentiability. *Use:* deriving updates. *Example:* $L=(wx+b-y)^2$ with $x=2,w=3,b=1,y=5$: $r=2$, $\partial L/\partial w=2rx=8$, $\partial L/\partial b=2r=4$ (finite differences agree, Section 5.2).

**Short example.** Taylor: $f(\mathbf{w}+\boldsymbol\delta)\approx f+\nabla f^\top\boldsymbol\delta+\frac12\boldsymbol\delta^\top\mathbf{H}\boldsymbol\delta$; the first-order term justifies gradient descent.

**Visual representation.**

```mermaid
flowchart LR
    w["w"] --> m["m = w*x"]
    x["x"] --> m
    m --> z["z = m + b"]
    b["b"] --> z
    z --> r["r = z - y"]
    y["y"] --> r
    r --> L["L = r^2"]
```

*Computation graph of $L=(wx+b-y)^2$. Reading it backwards gives $\partial L/\partial r=2r$, $\partial r/\partial z=1$, $\partial z/\partial b=1$, $\partial m/\partial w=x$, so $\partial L/\partial w=2rx$.*

**Practical relevance.** Automatic differentiation in every framework is the chain rule on such graphs.

### 2.6 Optimization: ERM, gradient descent, convexity and regularization

**Definition.** **Empirical risk minimization (ERM)** minimizes $J(\mathbf{w})=\frac1n\sum_i\ell(f(\mathbf{x}_i;\mathbf{w}),y_i)+\lambda\Omega(\mathbf{w})$, the average training loss plus a regularizer, as a proxy for the unknown expected risk. **Gradient descent (GD)** iterates $\mathbf{w}_{t+1}=\mathbf{w}_t-\eta\nabla J(\mathbf{w}_t)$.

**Intuition.** Roll downhill on the loss surface; the regularizer tilts the surface towards simpler models.

**Purpose and significance.** Almost no interesting model has a closed-form solution, so iterative descent is the workhorse; regularization controls overfitting and repairs ill-posed problems ($d>n$, collinearity).

**Detailed explanation.** By the first-order Taylor expansion $J(\mathbf{w}-\eta\mathbf{g})\approx J(\mathbf{w})-\eta\|\mathbf{g}\|^2$, so a small enough step decreases $J$. A function is **convex** if its chord lies above its graph; for twice-differentiable $f$, iff the Hessian is PSD everywhere. Then every local minimum is global. Least squares (Hessian $2\mathbf{X}^\top\mathbf{X}$) and logistic regression are convex; deep networks are not.

**Types and classifications.**

| Variant | Batch per step | Gradient | Cost per step |
|:--|:--|:--|:--|
| Batch GD | all $n$ | exact | $O(nd)$ |
| Stochastic GD | 1 | very noisy | $O(d)$ |
| Mini-batch SGD | $B$ (32-512) | noisy, unbiased | $O(Bd)$ |

Momentum and Adam *(supplementary)* smooth and rescale the steps. Regularizers: ridge ($\ell_2$), lasso ($\ell_1$), elastic net, early stopping, dropout *(supplementary)*.

**Formulation.** Ridge solution $\hat{\mathbf{w}}=(\mathbf{X}^\top\mathbf{X}+\lambda\mathbf{I})^{-1}\mathbf{X}^\top\mathbf{y}$. *Legend:* $\lambda\ge0$ strength. *Meaning:* least squares with shrinkage. *Reasoning:* set the gradient $2\mathbf{X}^\top(\mathbf{Xw}-\mathbf{y})+2\lambda\mathbf{w}$ to zero. *Assumptions:* squared loss. *Use:* ill-conditioned or $d>n$ problems. *Example:* Section 6.1.

**Short example.** For $\mathbf{X}^\top\mathbf{X}=\mathbf{I}$ ridge scales each least-squares weight by $1/(1+\lambda)$; lasso subtracts $\lambda/2$ and truncates at zero. With $\hat{\mathbf{w}}=(3,0.4,-1.2,0.1)$, $\lambda=1$: ridge $(1.5,0.2,-0.6,0.05)$, lasso $(2.5,0,-0.7,0)$ (Section 5.2).

**Visual representation.**

```mermaid
flowchart TD
    A["Initialize w"] --> B["Compute gradient g of J(w)<br/>on a mini-batch"]
    B --> C["w = w - eta * g"]
    C --> D{"Converged or<br/>max epochs?"}
    D -- no --> B
    D -- yes --> E["Return w"]
```

*The (mini-batch) gradient descent loop.*

**Practical relevance.** Learning-rate choice, feature standardization and weight decay decide whether training works.

### 2.7 Constrained optimization

**Definition.** Minimize $f(\mathbf{w})$ subject to $g_i(\mathbf{w})\le0$ and $h_j(\mathbf{w})=0$, using the **Lagrangian** $\mathcal{L}=f+\sum_i\mu_ig_i+\sum_j\nu_jh_j$ with $\mu_i\ge0$.

**Intuition.** At a constrained optimum on a constraint surface, $\nabla f$ must be parallel to the constraint normal; otherwise sliding along the surface would lower $f$.

**Purpose and significance.** It handles probability simplices ($\sum\pi_k=1$), margin problems (SVMs) and the "norm budget" view of regularization.

**Detailed explanation.** The **KKT conditions**: (1) stationarity $\nabla f+\sum\mu_i\nabla g_i+\sum\nu_j\nabla h_j=\mathbf{0}$; (2) primal feasibility; (3) dual feasibility $\mu_i\ge0$; (4) complementary slackness $\mu_ig_i=0$ (a constraint is active or its multiplier is zero). For convex problems with Slater's condition they are necessary and sufficient.

**Types and classifications.** Equality-constrained (Lagrange multipliers), inequality-constrained (KKT), convex programs, and the dual problem (weak duality $d\le p^*$, *supplementary*).

**Formulation.** *Legend:* $\mu_i,\nu_j$ multipliers. *Meaning:* prices of the constraints. *Reasoning:* turns a constrained problem into an unconstrained stationarity system. *Assumptions:* differentiability, regularity. *Use:* Section 6.2. *Example:* min $x^2+y^2$ s.t. $x+y=1$ gives $x=y=\frac12$.

**Short example.** "Minimize loss subject to $\|\mathbf{w}\|^2\le t$" is equivalent to ridge with $\lambda$ equal to the optimal multiplier; a bigger budget $t$ means smaller $\lambda$.

**Visual representation.**

```mermaid
flowchart TD
    P["min f(w) s.t. g(w) <= 0"] --> L["Form Lagrangian f + mu g"]
    L --> S["Solve stationarity"]
    S --> Q{"Constraint active?"}
    Q -- "mu = 0" --> U["Unconstrained optimum<br/>check feasibility"]
    Q -- "g = 0" --> A["On the boundary<br/>check mu >= 0"]
```

*Case analysis driven by complementary slackness.*

**Practical relevance.** Categorical MLE, mixture weights and SVM duals are all constrained problems.

### 2.8 Numerical stability and high-dimensional data

**Definition.** **Numerical stability** means that finite-precision arithmetic does not destroy the result; the **curse of dimensionality** is the set of phenomena that make geometry and learning harder as $d$ grows.

**Intuition.** Computers have limited range and precision, and high-dimensional space is mostly empty "corner and boundary".

**Purpose and significance.** Many training failures (NaN losses, no progress) are numerical, and the choice of regularization and dimensionality reduction is driven by high-dimensional behaviour.

**Detailed explanation.** Failures: overflow of $e^z$, underflow of products of small probabilities, catastrophic cancellation. **Log-sum-exp:** $\operatorname{LSE}(\mathbf{z})=m+\log\sum_je^{z_j-m}$ with $m=\max_jz_j$. **Conditioning:** $\kappa=\sigma_{\max}/\sigma_{\min}$; forming the normal equations squares it, $\kappa(\mathbf{X}^\top\mathbf{X})=\kappa(\mathbf{X})^2$, so libraries use QR or SVD; GD contracts at rate $(\kappa-1)/(\kappa+1)$, so standardizing features helps. **High dimensions:** volume near the boundary, concentration of distances, exponential data need, and rank deficiency for $d>n$.

**Types and classifications.** Overflow/underflow, cancellation, ill-conditioning; and four high-dimensional effects (boundary volume, distance concentration, sparsity, rank deficiency). *(Supplementary)* vanishing and exploding gradients from long Jacobian products (Module 3).

**Formulation.** Fraction of the unit cube within $\varepsilon$ of the boundary: $1-(1-2\varepsilon)^d$. *Legend:* $\varepsilon$ margin, $d$ dimension. *Meaning:* share of "edge" volume. *Reasoning:* the interior is a cube of side $1-2\varepsilon$. *Assumptions:* uniform data. *Use:* explaining why neighbours are far. *Example:* $\varepsilon=0.05$: $0.651$ at $d=10$, $0.99997$ at $d=100$.

**Short example.** Softmax of $(1000,1001,1002)$: naive gives `nan`, shifting by the maximum gives $(0.0900,0.2447,0.6652)$ (Section 5.3).

**Visual representation.**

| $d$ | 1 | 2 | 10 | 100 |
|:--|:--|:--|:--|:--|
| Boundary fraction ($\varepsilon=0.05$) | 0.100 | 0.190 | 0.651 | 0.99997 |

*Almost all volume sits within a thin shell near the surface as $d$ increases.*

**Practical relevance.** Use fused cross-entropy-from-logits, log-probabilities, `lstsq`, standardization and PCA or regularization for wide data.

### 2.9 Supervised learning

**Definition.** Given labelled examples $\{(\mathbf{x}_i,y_i)\}$ drawn i.i.d. from an unknown $P(\mathbf{x},y)$, learn $f:\mathcal{X}\to\mathcal{Y}$ minimizing expected loss on new data.

**Intuition.** A teacher shows inputs with correct answers.

**Purpose and significance.** It is the most direct and measurable form of learning.

**Detailed explanation.** Workflow: choose hypothesis class and loss, minimize regularized empirical risk on the training split, tune hyperparameters on the validation split, report once on the test split. If training risk is far below held-out risk, the model has overfitted.

**Types and classifications.** Regression ($y\in\mathbb{R}$, squared error); classification (finite labels, cross-entropy). *(Supplementary)* discriminative ($p(y\mid\mathbf{x})$) versus generative ($p(\mathbf{x},y)$) models.

**Formulation.** $\hat{\mathbf{w}}=\arg\min_{\mathbf{w}}J(\mathbf{w})$ (Section 2.6). *Legend, meaning, reasoning, assumptions:* as in ERM; train and test data come from the same distribution. *Use:* spam filters, price prediction. *Example:* Section 6.1.

**Short example.** Predict a house price from area and rooms with squared error.

**Visual representation.**

```mermaid
flowchart LR
    D["Labelled data"] --> TR["Train split"]
    D --> VA["Validation split"]
    D --> TE["Test split"]
    TR --> FIT["Fit parameters"]
    VA --> TUNE["Tune lambda, eta"]
    FIT --> TUNE
    TUNE --> REP["Report on test once"]
    TE --> REP
```

*The standard supervised workflow keeps the test split untouched until the end.*

**Practical relevance.** The majority of deployed ML systems.

### 2.10 Unsupervised learning

**Definition.** Given unlabelled $\{\mathbf{x}_i\}$, discover structure in $p(\mathbf{x})$.

**Intuition.** Sorting toys by similarity without being told the categories.

**Purpose and significance.** Labels are costly while raw data are abundant.

**Detailed explanation.** There is no ground truth, so objectives are indirect (reconstruction error, likelihood, within-cluster distance) and evaluation relies on internal measures or downstream use.

**Types and classifications.** Clustering ($k$-means minimizes $\sum\|\mathbf{x}_i-\boldsymbol\mu_{c(i)}\|^2$, Module 7); density estimation (maximize log-likelihood, e.g. Gaussian mixtures); representation learning and dimensionality reduction (PCA, autoencoders, Module 4); anomaly detection. *(Supplementary)* semi-supervised and self-supervised learning.

**Formulation.** *Example objective:* $\max_\theta\sum_i\log p(\mathbf{x}_i;\theta)$. *Legend:* $\theta$ density parameters. *Meaning:* fit the data distribution. *Reasoning:* MLE. *Assumptions:* a model family that can represent the structure. *Use:* clustering, anomaly scores. *Example:* Gaussian fit in Section 5.1.

**Short example.** Group customers by purchase pattern with $k$-means.

**Visual representation.**

```mermaid
flowchart LR
    X["Unlabelled x"] --> C["Clusters"]
    X --> Dn["Density p(x)"]
    X --> Z["Low-dim code z"]
    Dn --> An["Low density = anomaly"]
```

*Four typical goals of unsupervised learning from the same raw data.*

**Practical relevance.** Customer segmentation, compression, anomaly detection, pre-training.

### 2.11 Multi-task learning (MTL)

**Definition.** Multi-task learning trains one model on $K$ related tasks **simultaneously**, sharing part of the parameters. With shared encoder $g_\theta$ and heads $h_{\phi_k}$: $\hat y^{(k)}=h_{\phi_k}(g_\theta(\mathbf{x}))$ and
$$\min_{\theta,\phi_1,\dots,\phi_K}\sum_{k=1}^K\lambda_k\frac1{n_k}\sum_{i=1}^{n_k}\ell_k\big(h_{\phi_k}(g_\theta(\mathbf{x}_i^{(k)})),y_i^{(k)}\big)+\lambda\Omega(\theta,\phi).$$

**Intuition.** Practising reading and writing together: each skill reinforces the other.

**Purpose and significance.** The shared encoder sees more data, the tasks regularize each other, and features hard to learn for one task can be learned through another.

**Detailed explanation.** The encoder receives the weighted sum of task gradients $\nabla_\theta L=\sum_k\lambda_k\nabla_\theta L_k$ while head $\phi_k$ is updated only by its own task. **Negative transfer** occurs when tasks conflict, e.g. $\mathbf{g}_j^\top\mathbf{g}_k<0$, or when one task dominates through data volume or loss scale.

**Types and classifications.** Hard parameter sharing (one trunk, several heads), soft sharing (separate networks tied by a penalty such as $\|\theta_j-\theta_k\|^2$).

**Formulation.** *Legend:* $\lambda_k$ task weights, $\ell_k$ task losses. *Meaning:* weighted joint loss. *Reasoning:* linearity of the gradient. *Assumptions:* tasks share structure. *Use:* tagging plus NER on one text encoder. *Example:* Section 5.3: with only 15 samples, task 2 alone has test MSE $0.959$, jointly trained $0.549$.

**Short example.** Pneumonia and effusion heads on one X-ray encoder.

**Visual representation.**

```mermaid
flowchart LR
    X["Input x"] --> E["Shared encoder g(theta)"]
    E --> H1["Head 1"]
    E --> H2["Head 2"]
    H1 --> L1["Loss L1"]
    H2 --> L2["Loss L2"]
    L1 --> L["L = w1 L1 + w2 L2"]
    L2 --> L
```

*Hard parameter sharing: one encoder, one head per task, one weighted loss.*

**Practical relevance.** Joint POS/chunking/NER, multilingual translation, detection plus segmentation.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 From noise model to training algorithm

One recipe underlies nearly every model: (1) pick a probabilistic noise model for $y$ given $\mathbf{x}$; (2) its negative log-likelihood is the loss; (3) a prior on the weights is the regularizer; (4) the gradient follows from the chain rule through the computation graph; (5) update with (stochastic) gradient descent. A linear model is $\hat{\mathbf{y}}=\mathbf{Xw}+b\mathbf{1}$, logistic regression passes the same score through $\sigma$, and a neural layer is $\mathbf{h}=\phi(\mathbf{Wx}+\mathbf{b})$.

### 3.2 Why least squares is a projection

The prediction $\mathbf{X}\hat{\mathbf{w}}$ is the point in the column space of $\mathbf{X}$ closest to $\mathbf{y}$, so the residual $\mathbf{r}=\mathbf{y}-\mathbf{X}\hat{\mathbf{w}}$ is orthogonal to every column: $\mathbf{X}^\top\mathbf{r}=\mathbf{0}$, which is exactly the normal equations.

### 3.3 Geometry of regularization

Ridge shrinks every weight smoothly; lasso's diamond constraint region has corners on the axes where the loss contours typically touch, giving exact zeros. Larger $\lambda$ raises bias and lowers variance (bias-variance trade-off: test error $=\text{bias}^2+\text{variance}+\text{noise}$).

### 3.4 Gradient descent dynamics

On a quadratic, each eigen-direction of the error is multiplied by $1-\eta\lambda_i$ per step. A large $\lambda_{\max}$ forces a small $\eta$ for stability while a small $\lambda_{\min}$ makes progress along that direction slow: the ratio $\kappa$ governs the speed (Section 4.4, Section 5.2).

### 3.5 Boundary conditions and special cases

If $\mathbf{X}$ is rank deficient, $\mathbf{X}^\top\mathbf{X}$ is singular and OLS is not unique; ridge fixes this. If $\eta>2/\lambda_{\max}$, GD diverges. If tasks are unrelated, MTL can hurt. A density can exceed 1. Uncorrelated variables need not be independent.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Maximum likelihood for Bernoulli and Gaussian models

*Assumptions:* i.i.d. data. With $n_1$ ones among $n$ Bernoulli trials, $\ell(\theta)=n_1\log\theta+(n-n_1)\log(1-\theta)$ and $\ell'=\frac{n_1}{\theta}-\frac{n-n_1}{1-\theta}=0\Rightarrow\hat\theta=n_1/n$.

For the Gaussian, $\ell(\mu,\sigma^2)=-\frac n2\log(2\pi\sigma^2)-\frac1{2\sigma^2}\sum(x_i-\mu)^2$. Then $\partial\ell/\partial\mu=\frac1{\sigma^2}\sum(x_i-\mu)=0\Rightarrow\hat\mu=\bar x$, and $\partial\ell/\partial\sigma^2=-\frac n{2\sigma^2}+\frac1{2\sigma^4}\sum(x_i-\hat\mu)^2=0\Rightarrow\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$. This divides by $n$ and is slightly biased; the unbiased estimate divides by $n-1$ (simulation: $4.1274$ versus $4.1377$).

### 4.2 Gaussian MLE equals least squares; MAP equals ridge

With $p(y_i\mid\mathbf{x}_i)=\mathcal{N}(\mathbf{w}^\top\mathbf{x}_i,\sigma^2)$, $\ell=-\frac n2\log(2\pi\sigma^2)-\frac1{2\sigma^2}\sum(y_i-\mathbf{w}^\top\mathbf{x}_i)^2$; the first term is constant in $\mathbf{w}$, so maximizing $\ell$ minimizes the squared error. Adding $-\log p(\mathbf{w})=\frac1{2\tau^2}\|\mathbf{w}\|^2+\text{const}$ and multiplying the objective by $2\sigma^2$ gives $\sum(y_i-\hat y_i)^2+\frac{\sigma^2}{\tau^2}\|\mathbf{w}\|^2$: ridge with $\lambda=\sigma^2/\tau^2$.

### 4.3 Normal equations and ridge solution

Expand $\|\mathbf{Xw}-\mathbf{y}\|^2=\mathbf{w}^\top\mathbf{X}^\top\mathbf{Xw}-2\mathbf{y}^\top\mathbf{Xw}+\mathbf{y}^\top\mathbf{y}$. The gradient (Section 2.5 table, $\mathbf{X}^\top\mathbf{X}$ symmetric) is $2\mathbf{X}^\top\mathbf{Xw}-2\mathbf{X}^\top\mathbf{y}$. Setting it to zero: $\mathbf{X}^\top\mathbf{X}\mathbf{w}=\mathbf{X}^\top\mathbf{y}$, so $\hat{\mathbf{w}}=(\mathbf{X}^\top\mathbf{X})^{-1}\mathbf{X}^\top\mathbf{y}$ for full column rank. Adding $\lambda\|\mathbf{w}\|^2$ adds $2\lambda\mathbf{w}$ to the gradient, giving $(\mathbf{X}^\top\mathbf{X}+\lambda\mathbf{I})\mathbf{w}=\mathbf{X}^\top\mathbf{y}$; for $\lambda>0$ the matrix is positive definite, hence invertible. The least-squares Hessian $2\mathbf{X}^\top\mathbf{X}$ is PSD because $\mathbf{v}^\top\mathbf{X}^\top\mathbf{Xv}=\|\mathbf{Xv}\|^2\ge0$, so the problem is convex.

### 4.4 Convergence of gradient descent on a quadratic

Let $f=\frac12\mathbf{w}^\top\mathbf{Aw}-\mathbf{b}^\top\mathbf{w}$, $\mathbf{A}$ symmetric positive definite, $\mathbf{w}^*=\mathbf{A}^{-1}\mathbf{b}$. Since $\nabla f=\mathbf{A}(\mathbf{w}-\mathbf{w}^*)$:
$$\mathbf{w}_{t+1}-\mathbf{w}^*=(\mathbf{I}-\eta\mathbf{A})(\mathbf{w}_t-\mathbf{w}^*).$$
In the eigenbasis the $i$-th error component is multiplied by $1-\eta\lambda_i$, so convergence requires $|1-\eta\lambda_i|<1$ for all $i$, i.e. $0<\eta<2/\lambda_{\max}$. The best $\eta$ equalizes $1-\eta\lambda_{\min}$ and $\eta\lambda_{\max}-1$: $\eta^*=\frac2{\lambda_{\max}+\lambda_{\min}}$, giving contraction $\frac{\lambda_{\max}-\lambda_{\min}}{\lambda_{\max}+\lambda_{\min}}=\frac{\kappa-1}{\kappa+1}$. *Worked check:* eigenvalues $1$ and $10$: $\eta^*=0.1818$, factor $0.8182$; $\eta=0.21$ exceeds $2/10$ and diverges (Section 5.2).

### 4.5 Ridge versus lasso for orthonormal features

If $\mathbf{X}^\top\mathbf{X}=\mathbf{I}$ the objective separates per weight: $(w-\hat w)^2+\lambda\Omega(w)$ (+ const). Ridge: $2(w-\hat w)+2\lambda w=0\Rightarrow w=\hat w/(1+\lambda)$. Lasso: $2(w-\hat w)+\lambda\operatorname{sign}(w)=0\Rightarrow w=\hat w-\frac\lambda2\operatorname{sign}(\hat w)$, valid only if $|\hat w|>\lambda/2$; otherwise the minimum is at $0$. Hence $w=\operatorname{sign}(\hat w)\max(|\hat w|-\lambda/2,0)$ (soft thresholding).

### 4.6 Softmax cross-entropy gradient and log-sum-exp

With $p_k=e^{z_k}/\sum_je^{z_j}$ and one-hot $\mathbf{y}$: $L=-\sum y_k\log p_k=-\sum y_kz_k+\log\sum_je^{z_j}$ (since $\sum y_k=1$), so $\partial L/\partial z_i=-y_i+p_i$. The shift $e^{z_j}=e^me^{z_j-m}$ gives $\operatorname{LSE}(\mathbf{z})=m+\log\sum e^{z_j-m}$ with all exponents $\le0$.

### 4.7 Why a gradient step helps, and the sigmoid derivative

$\sigma'(z)=\frac{e^{-z}}{(1+e^{-z})^2}=\frac1{1+e^{-z}}\cdot\frac{e^{-z}}{1+e^{-z}}=\sigma(z)(1-\sigma(z))$. For gradient descent, $J(\mathbf{w}-\eta\mathbf{g})\approx J(\mathbf{w})-\eta\mathbf{g}^\top\mathbf{g}<J(\mathbf{w})$ whenever $\mathbf{g}\ne\mathbf{0}$ and $\eta$ is small.

---

## 5. Executable Models (Python)

### 5.1 Linear algebra, probability and noise models

**Pseudocode.**

```text
cosine, norms, projection of y on u
Bayes: P(D|+) <- sens*pD / (sens*pD + fpr*(1-pD))
Var(a'X) <- a' S a
MLE: Bernoulli mean; Gaussian mean and variance (1/n, 1/(n-1))
argmin of squared and absolute error on data with an outlier
OLS versus MAP (ridge, lambda = sigma2 / tau2) on 3 points
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

# --- linear algebra: inner product, norms, cosine, projection
x = np.array([1., 2., 2.]); y = np.array([2., 0., 1.])
cos = x @ y / (np.linalg.norm(x) * np.linalg.norm(y))
print("x.y", x @ y, " |x|", np.linalg.norm(x),
      " cos %.4f" % cos)
print("l1 %.1f l2 %.3f linf %.1f" % (np.abs(x).sum(),
      np.linalg.norm(x), np.abs(x).max()))
u = np.array([1., 0., 0.])
print("projection of y on u:", (u @ y) * u)

# --- probability: Bayes (disease test) and variance of a combo
pD, sens, fpr = 0.01, 0.90, 0.05
post = sens * pD / (sens * pD + fpr * (1 - pD))
print("P(D|+) = %.4f" % post)
S = np.array([[4., 1.], [1., 9.]]); a = np.array([2., -3.])
print("Var(2X-3Y) =", a @ S @ a)

# --- MLE: Bernoulli and Gaussian on simulated data
rng = np.random.default_rng(11)
b = rng.binomial(1, 0.3, 500)
print("Bernoulli MLE %.4f (true 0.3)" % b.mean())
g = rng.normal(5.0, 2.0, 400)
print("Gaussian MLE mu %.4f var(1/n) %.4f var(1/(n-1)) %.4f"
      % (g.mean(), g.var(), g.var(ddof=1)))

# --- noise model -> loss: mean (Gaussian) vs median (Laplace)
d = np.array([9.8, 10.1, 10.0, 9.9, 10.2, 30.0])
cs = np.linspace(5, 35, 30001)
sq = ((d[:, None] - cs) ** 2).sum(0)
ab = np.abs(d[:, None] - cs).sum(0)
print("argmin squared %.3f (mean %.3f)" % (cs[sq.argmin()],
      d.mean()))
print("argmin absolute %.3f (median %.3f)" % (cs[ab.argmin()],
      np.median(d)))

# --- MAP: ridge = Gaussian prior, lambda = sigma^2 / tau^2
X = np.array([[1, 1], [1, 2], [1, 3]], float)
t = np.array([1., 2., 2.])
sig2, tau2 = 0.5, 0.5
lam = sig2 / tau2
D = np.diag([0., 1.])
print("OLS  ", np.linalg.solve(X.T @ X, X.T @ t))
print("MAP  ", np.linalg.solve(X.T @ X + lam * D, X.T @ t),
      " lambda", lam)
```

*Output:*

```text
x.y 4.0  |x| 3.0  cos 0.5963
l1 5.0 l2 3.000 linf 2.0
projection of y on u: [2. 0. 0.]
P(D|+) = 0.1538
Var(2X-3Y) = 85.0
Bernoulli MLE 0.2800 (true 0.3)
Gaussian MLE mu 5.0033 var(1/n) 4.1274 var(1/(n-1)) 4.1377
argmin squared 13.333 (mean 13.333)
argmin absolute 10.039 (median 10.050)
OLS   [0.6667 0.5   ]
MAP   [1.     0.3333]  lambda 1.0
```

**Reading the output.** The cosine of $0.5963$ matches the hand value. Bayes gives $0.1538$ and the variance of $2X-3Y$ is $85$. The Bernoulli MLE from 500 draws is $0.2800$ (true $0.3$; sampling error), the Gaussian MLEs show the $1/n$ versus $1/(n-1)$ difference. With one outlier the squared-error minimizer is the mean $13.333$ and the absolute-error minimizer the median $\approx10.05$. MAP with $\lambda=1$ gives $(1,\frac13)$, versus OLS $(\frac23,\frac12)$.

**Complexity.** All $O(n)$ or $O(d^3)$ for the tiny solves. **Edge cases:** a singular $\mathbf{X}^\top\mathbf{X}$ would make `solve` fail without $\lambda>0$.

### 5.2 Gradients, gradient descent, regularization and KKT

**Pseudocode.**

```text
gradient of L=(wx+b-y)^2 by chain rule and by finite differences
for quadratic with eigenvalues (1, lam): error <- (I - eta A) error
   compare best eta, factor (kappa-1)/(kappa+1), and eta > 2/lam
ridge: w/(1+lam); lasso: sign(w) max(|w| - lam/2, 0)
GD on the 3-point data (eta = 0.1); compare with closed form
KKT check at (1,1) for min x^2+y^2 s.t. x+y >= 2
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

# --- chain rule check: L = (w x + b - y)^2 at x=2,w=3,b=1,y=5
x, w, b, y = 2., 3., 1., 5.
L = lambda w, b: (w * x + b - y) ** 2
r = w * x + b - y
print("L %.1f  dL/dw %.1f  dL/db %.1f" % (L(w, b), 2*r*x, 2*r))
h = 1e-6
print("finite diff dw %.4f db %.4f" % ((L(w+h, b)-L(w-h, b))/(2*h),
      (L(w, b+h)-L(w, b-h))/(2*h)))

# --- GD on a quadratic: rate vs condition number
def run(lams, eta, steps=50):
    A = np.diag(lams); e = np.array([1., 1.])
    for _ in range(steps):
        e = (np.eye(2) - eta * A) @ e
    return np.linalg.norm(e)
for lams in ([1., 2.], [1., 10.], [1., 100.]):
    k = lams[1] / lams[0]
    best = 2 / (lams[0] + lams[1])
    print("kappa %5.0f best eta %.4f factor %.4f err50 %.2e"
          % (k, best, (k-1)/(k+1), run(lams, best)))
lm = 10.
for eta in (0.15, 0.19, 0.21):
    print("lam_max 10 eta %.2f (limit 0.20): err50 %.2e"
          % (eta, run([1., lm], eta)))

# --- ridge and lasso (orthonormal case)
w_hat = np.array([3.0, 0.4, -1.2, 0.1])
lam = 1.0
print("ridge", w_hat / (1 + lam))
soft = np.maximum(np.abs(w_hat) - lam / 2, 0)
print("lasso", np.sign(w_hat) * soft)

# --- gradient descent on the 3-point data set
X = np.array([[1, 1], [1, 2], [1, 3]], float)
t = np.array([1., 2., 2.]); n = 3
wv = np.zeros(2)
for k in range(1, 201):
    g = X.T @ (X @ wv - t) / n
    wv = wv - 0.1 * g
    if k in (1, 10, 200):
        Lk = ((X @ wv - t) ** 2).sum() / (2 * n)
        print("step %3d w %s loss %.4f" % (k, wv, Lk))
print("closed form", np.linalg.solve(X.T @ X, X.T @ t))

# --- KKT: min x^2+y^2 s.t. x+y>=2 via the active constraint
p = np.array([1., 1.]); mu = 2 * p[0]
print("KKT point", p, "mu", mu, "f", p @ p,
      "slack mu*g", mu * (2 - p.sum()))
```

*Output:*

```text
L 4.0  dL/dw 8.0  dL/db 4.0
finite diff dw 8.0000 db 4.0000
kappa     2 best eta 0.6667 factor 0.3333 err50 1.97e-24
kappa    10 best eta 0.1818 factor 0.8182 err50 6.21e-05
kappa   100 best eta 0.0198 factor 0.9802 err50 5.20e-01
lam_max 10 eta 0.15 (limit 0.20): err50 2.96e-04
lam_max 10 eta 0.19 (limit 0.20): err50 5.15e-03
lam_max 10 eta 0.21 (limit 0.20): err50 1.17e+02
ridge [ 1.5   0.2  -0.6   0.05]
lasso [ 2.5  0.  -0.7  0. ]
step   1 w [0.1667 0.3667] loss 0.3276
step  10 w [0.3349 0.6457] loss 0.0357
step 200 w [0.6333 0.5147] loss 0.0279
closed form [0.6667 0.5   ]
KKT point [1. 1.] mu 2.0 f 2.0 slack mu*g 0.0
```

**Reading the output.** Analytic and numerical gradients agree ($8$ and $4$). The contraction factor equals $(\kappa-1)/(\kappa+1)$: $0.3333$, $0.8182$, $0.9802$ for $\kappa=2,10,100$, and after 50 steps the error is $10^{-24}$, $10^{-5}$ and $0.52$. A rate above $2/\lambda_{\max}=0.20$ diverges ($117$ after 50 steps). Ridge scales by $1/2$ and lasso zeroes the weights below $0.5$. GD from the origin reaches loss $0.3276$ after one step (matches Section 6.1) and approaches the closed form slowly, because $\kappa$ of the Hessian is large. The KKT point $(1,1)$ has $\mu=2\ge0$ and zero slackness.

**Complexity.** $O(nd)$ per GD step. **Edge cases:** a negative multiplier would signal an inactive constraint; a non-smooth $\ell_1$ term needs subgradients.

### 5.3 Numerical stability, high dimensions and multi-task learning

**Pseudocode.**

```text
softmax naive vs shifted by max; LSE; product vs sum of logs
cond(X), cond(X'X), after standardizing
boundary fraction 1-(1-2e)^d; (dmax-dmin)/dmin for random points
rank of X'X when d > n
MTL: shared linear encoder W (d x r), heads h1, h2;
   gradient of W = sum of task gradients; compare with ridge on
   task 2 alone (15 samples)
cosine between two task gradients
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

# --- numerical stability
z = np.array([1000., 1001., 1002.])
with np.errstate(all="ignore"):
    e = np.exp(z); print("naive", e / e.sum())
s = np.exp(z - z.max()); print("stable", s / s.sum())
m = z.max(); print("LSE %.4f" % (m + np.log(np.exp(z - m).sum())))
p = np.full(2000, 0.01)
print("product of 2000 probs:", np.prod(p),
      " sum of logs: %.2f" % np.log(p).sum())

# --- conditioning: kappa(X'X) = kappa(X)^2
rng = np.random.default_rng(5)
X = rng.normal(size=(50, 3)) * np.array([1., 1., 0.01])
kX = np.linalg.cond(X); kG = np.linalg.cond(X.T @ X)
print("kappa(X) %.1f  kappa(X'X) %.1f  kappa^2 %.1f"
      % (kX, kG, kX ** 2))
Xs = (X - X.mean(0)) / X.std(0)
print("after standardizing: kappa(X) %.2f" % np.linalg.cond(Xs))

# --- curse of dimensionality
for d in (1, 2, 10, 100):
    print("d %3d boundary fraction %.5f" % (d, 1 - 0.9 ** d))
for d in (2, 10, 100, 1000):
    P = rng.random((300, d))
    q = rng.random(d)
    dist = np.linalg.norm(P - q, axis=1)
    print("d %4d (dmax-dmin)/dmin %.3f"
          % (d, (dist.max() - dist.min()) / dist.min()))
n, d = 10, 30
Xw = rng.normal(size=(n, d))
print("d>n: rank of X'X =", np.linalg.matrix_rank(Xw.T @ Xw),
      "of", d)

# --- multi-task learning: shared linear encoder, two heads
rng = np.random.default_rng(3)
d, r = 12, 2
B = rng.normal(size=(d, r))                 # true shared subspace
def make(n, a):
    X = rng.normal(size=(n, d)); Z = X @ B
    return X, Z @ a + 0.3 * rng.normal(size=n)
a1, a2 = np.array([1., -1.]), np.array([0.5, 1.5])
X1, y1 = make(400, a1); X2, y2 = make(15, a2)
Xt, yt = make(2000, a2)
ridge = lambda X, y, l: np.linalg.solve(
    X.T @ X + l * np.eye(d), X.T @ y)
w2 = ridge(X2, y2, 1.0)
print("task2 alone   test MSE %.3f" % np.mean((Xt @ w2 - yt) ** 2))

def mtl(steps=3000, eta=0.01):
    W = 0.1 * rng.normal(size=(d, r))        # shared encoder
    h1 = 0.1 * rng.normal(size=r); h2 = h1.copy()
    for _ in range(steps):
        e1 = X1 @ W @ h1 - y1; e2 = X2 @ W @ h2 - y2
        gW = (X1.T @ np.outer(e1, h1)) / len(y1) \
           + (X2.T @ np.outer(e2, h2)) / len(y2)
        g1 = (X1 @ W).T @ e1 / len(y1)
        g2 = (X2 @ W).T @ e2 / len(y2)
        W -= eta * gW; h1 -= eta * g1; h2 -= eta * g2
    return W @ h2
w2m = mtl()
print("multi-task    test MSE %.3f" % np.mean((Xt @ w2m - yt) ** 2))

# --- gradient conflict: cosine of two task gradients
g1v, g2v = np.array([3., 1.]), np.array([-1., 2.])
c = g1v @ g2v / (np.linalg.norm(g1v) * np.linalg.norm(g2v))
print("cos(g1,g2) %.3f" % c)
```

*Output:*

```text
naive [nan nan nan]
stable [0.09   0.2447 0.6652]
LSE 1002.4076
product of 2000 probs: 0.0  sum of logs: -9210.34
kappa(X) 114.5  kappa(X'X) 13109.5  kappa^2 13109.5
after standardizing: kappa(X) 1.25
d   1 boundary fraction 0.10000
d   2 boundary fraction 0.19000
d  10 boundary fraction 0.65132
d 100 boundary fraction 0.99997
d    2 (dmax-dmin)/dmin 42.241
d   10 (dmax-dmin)/dmin 3.014
d  100 (dmax-dmin)/dmin 0.341
d 1000 (dmax-dmin)/dmin 0.109
d>n: rank of X'X = 10 of 30
task2 alone   test MSE 0.959
multi-task    test MSE 0.549
cos(g1,g2) -0.141
```

**Reading the output.** The naive softmax gives `nan`, the stable one gives $(0.0900,0.2447,0.6652)$ and $\operatorname{LSE}=1002.4076$; a product of 2000 probabilities underflows to $0$ while the sum of logs is $-9210.34$. $\kappa(\mathbf{X}^\top\mathbf{X})$ equals $\kappa(\mathbf{X})^2$ ($13109.5$) and standardizing drops $\kappa(\mathbf{X})$ from $114.5$ to $1.25$. The boundary fraction rises to $0.99997$; the relative spread of distances falls from $42$ at $d=2$ to $0.11$ at $d=1000$, so near and far neighbours become alike. With $d=30>n=10$ the rank of $\mathbf{X}^\top\mathbf{X}$ is only $10$. In the multi-task experiment, task 2 with 15 samples has test MSE $0.959$ alone and $0.549$ when its encoder is shared with a data-rich related task. The gradient cosine is $-0.141$ (mild conflict).

**Complexity.** The MTL loop is $O(\text{steps}\cdot nd\,r)$. **Edge cases:** if the tasks had unrelated structure the shared encoder would not help (negative transfer); results depend on the seed.

---

## 6. Worked Examples and Problem Solving

### 6.1 Fitting a line: OLS, gradient descent and ridge

**Problem.** Three observations $(x,y)$ are $(1,1)$, $(2,2)$, $(3,2)$. Fit $\hat y=b+wx$ with squared loss. (a) Show that Gaussian MLE gives least squares. (b) Solve the normal equations and check the residuals. (c) From $(b,w)=(0,0)$ take one GD step with $\eta=0.1$ on $L=\frac1{2n}\sum(b+wx_i-y_i)^2$. (d) Fit ridge with $\lambda=1$ on the slope only. (e) For $\sigma^2=0.5$ find the prior variance $\tau^2$ matching $\lambda=1$.

**Given.** $n=3$, $\mathbf{X}=\begin{bmatrix}1&1\\1&2\\1&3\end{bmatrix}$, $\mathbf{y}=(1,2,2)^\top$, $\mathbf{w}=(b,w)^\top$.

**(a)** With $y_i=b+wx_i+\varepsilon_i$, $\varepsilon_i\sim\mathcal{N}(0,\sigma^2)$: $\ell=-\frac n2\log(2\pi\sigma^2)-\frac1{2\sigma^2}\sum(y_i-b-wx_i)^2$; maximizing $\ell$ minimizes the SSE.

**(b)** $\mathbf{X}^\top\mathbf{X}=\begin{bmatrix}3&6\\6&14\end{bmatrix}$, $\mathbf{X}^\top\mathbf{y}=(5,11)^\top$, determinant $6$, inverse $\frac16\begin{bmatrix}14&-6\\-6&3\end{bmatrix}$:
$$\hat{\mathbf{w}}=\tfrac16(14\cdot5-6\cdot11,\ -6\cdot5+3\cdot11)^\top=\tfrac16(4,3)^\top=(\tfrac23,\tfrac12)^\top.$$
Predictions $1.167,1.667,2.167$; residuals $-\frac16,+\frac13,-\frac16$. Check: $\sum r_i=0$, $\sum x_ir_i=-\frac16+\frac23-\frac12=0$, so $\mathbf{X}^\top\mathbf{r}=\mathbf{0}$. SSE $=\frac16$, MSE $=0.056$, $R^2=1-\frac{1/6}{2/3}=0.75$.

**(c)** $\nabla L=\frac1n\mathbf{X}^\top(\mathbf{Xw}-\mathbf{y})$. At $\mathbf{w}=\mathbf{0}$ the residual vector is $(-1,-2,-2)$, so $\nabla L=\frac13(-5,-11)=(-1.667,-3.667)$. Update: $(0,0)-0.1(-1.667,-3.667)=(0.167,0.367)$. The loss falls from $1.5$ to $0.328$ (program: $0.3276$); the minimum is $0.028$.

**(d)** Minimize $\sum(b+wx_i-y_i)^2+\lambda w^2$. $\partial_b=0\Rightarrow b=\bar y-w\bar x$ with $\bar x=2,\bar y=\frac53$. Then $w(S_{xx}+\lambda)=S_{xy}$ with $S_{xx}=2$, $S_{xy}=1$: $w=\frac13$, $b=1$. Matrix check: $\begin{bmatrix}3&6\\6&15\end{bmatrix}\mathbf{w}=(5,11)^\top$ gives $(1,\frac13)$.

| | OLS | Ridge $\lambda=1$ |
|:--|:--|:--|
| $b$, $w$ | $0.667,\ 0.500$ | $1.000,\ 0.333$ |
| Predictions at $x=1,2,3$ | 1.167, 1.667, 2.167 | 1.333, 1.667, 2.000 |
| Training SSE | 0.167 | 0.222 |
| SSE $+\lambda w^2$ | 0.417 | 0.333 |

**(e)** $\lambda=\sigma^2/\tau^2\Rightarrow\tau^2=0.5$.

**Interpretation.** Ridge has higher training error but a lower penalized objective: it trades a little fit for a flatter line (slope shrunk by $S_{xx}/(S_{xx}+\lambda)=\frac23$). The program (Section 5.1) reproduces $(\frac23,\frac12)$ and $(1,\frac13)$.

### 6.2 Constrained optimization with Lagrange and KKT

**Problem.** (i) Minimize $x^2+y^2$ subject to $x+y=1$. (ii) Minimize $x^2+y^2$ subject to $x+y\ge2$.

**(i)** $\mathcal{L}=x^2+y^2+\nu(x+y-1)$: $2x+\nu=0$, $2y+\nu=0\Rightarrow x=y=-\nu/2$; the constraint gives $\nu=-1$, so $x=y=\frac12$, $f=\frac12$.

**(ii)** $g=2-x-y\le0$. Stationarity $2x-\mu=0$, $2y-\mu=0\Rightarrow x=y=\mu/2$. Case $\mu=0$: $(0,0)$ violates feasibility. Case $g=0$: $x=y=1$, $\mu=2\ge0$, all four KKT conditions hold. Optimum $(1,1)$, $f=2$ (verified in Section 5.2).

**Interpretation.** The inequality example shows complementary slackness choosing the active constraint; the same mechanics give the "norm budget" form of ridge regression.

### 6.3 Gaussian MLE and the bias of the variance estimate

**Problem.** Data $2,4,6,8$ are modelled as $\mathcal{N}(\mu,\sigma^2)$. Find the MLEs and the unbiased variance.

**Solution.** $\hat\mu=\bar x=5$. Squared deviations: $9,1,1,9$ sum to $20$. $\hat\sigma^2_{\text{MLE}}=20/4=5$; unbiased $s^2=20/3=6.667$.

**Interpretation.** The MLE underestimates the variance because $\bar x$ is fitted to the same data; the correction factor is $n/(n-1)$.

---

## 7. Comparative Analysis

### 7.1 The three learning paradigms

| Aspect | Supervised | Unsupervised | Multi-task |
|:--|:--|:--|:--|
| Data required | inputs with labels | inputs only | several related labelled tasks (partial labels allowed) |
| Objective | minimize prediction loss | reconstruction, likelihood, within-cluster distance | weighted sum of task losses over shared parameters |
| Key assumptions | labels correct; train and test same distribution | structure exists; similarity meaningful | tasks share useful structure |
| Strengths | clear target, measurable accuracy | uses unlabelled data, reveals structure | data efficiency, regularization, one model for many outputs |
| Limitations | label cost and noise, shift | vague objective, hard validation | negative transfer, loss balancing |
| Examples | spam filter, price regression | segmentation, PCA | tagging plus NER |

### 7.2 Multi-task versus independent models versus transfer learning

| Aspect | Independent models | Multi-task | Transfer learning |
|:--|:--|:--|:--|
| Schedule | each task separately | all tasks at once | source first, then target |
| Parameters | nothing shared | shared trunk plus heads | source weights reused as initialization or frozen features |
| Benefit direction | none | mutual | mainly source to target |
| Data at training time | one set per model | all tasks together | large source, smaller target |
| Main risk | no cross-task learning | negative transfer, balancing | domain mismatch, forgetting |

### 7.3 Ridge versus lasso

| Aspect | Ridge ($\ell_2$) | Lasso ($\ell_1$) |
|:--|:--|:--|
| Prior | Gaussian | Laplace |
| Orthonormal solution | $\hat w/(1+\lambda)$ | soft threshold at $\lambda/2$ |
| Zeros | never exactly | many exact zeros |
| Closed form | yes | no (in general) |
| Typical use | collinear features, conditioning | feature selection |

### 7.4 Batch, stochastic and mini-batch gradient descent

Batch GD is exact but costs $O(nd)$ per step; stochastic GD is cheap but noisy; mini-batch balances the two and uses hardware well. The fundamental difference is the variance of the gradient estimate versus cost per step.

---

## 8. Real-World Applications and Case Studies

**Regression and forecasting.** Normal equations or `lstsq` for linear models; ridge for correlated predictors; Huber or MAE for data with outliers.

**Text and vision.** Cross-entropy from logits with log-sum-exp is the standard classification loss; batched tensors $(B,T,d)$ drive every transformer and CNN.

**Medical imaging with multi-task heads.** One encoder shared by pneumonia and effusion classifiers uses scarce labels more efficiently, but differing prevalence demands task weights.

**Recommendation and retrieval.** Cosine similarity of embeddings in high dimension; distance concentration motivates approximate nearest-neighbour methods and dimensionality reduction.

**End-to-end scenario.** A team predicts prices from 200 correlated features and 150 listings: $d>n$ makes OLS singular, so they standardize, fit ridge (tuning $\lambda$ on a validation split), monitor the loss for NaNs (stable numerics) and report test error once. A second related target (rental yield) is added as an auxiliary head; they check that the gradient cosine between tasks is not strongly negative before trusting the joint model.

**Limitations.** The i.i.d. assumption, a correct noise model and related tasks are assumptions, not guarantees.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Treating the likelihood as the probability of the parameter. $p(\mathcal{D}\mid\theta)$ is a function of $\theta$ for fixed data and does not integrate to $1$ over $\theta$; the probability of the parameter is the posterior $p(\theta\mid\mathcal{D})$, which needs a prior.

> **Watch Out:** The Gaussian MLE variance divides by $n$ (biased), while the unbiased sample variance divides by $n-1$. For data $2,4,6,8$ these are $5$ and $6.667$; quote the one the question asks for.

> **Watch Out:** Ridge never sets weights exactly to zero; only lasso does. Also, do not penalize the intercept, and standardize features first, otherwise the penalty depends on units. And $\nabla(\mathbf{w}^\top\mathbf{Aw})=2\mathbf{Aw}$ only for symmetric $\mathbf{A}$.

> **Watch Out:** Using any learning rate. On a quadratic, GD converges only for $0<\eta<2/\lambda_{\max}$; above that it diverges (error $117$ instead of shrinking in Section 5.2). A large condition number also makes it slow.

> **Watch Out:** Computing softmax or probabilities naively. $e^{1000}$ overflows and a product of many probabilities underflows to $0$; subtract the maximum and work with log-probabilities. Likewise, avoid inverting $\mathbf{X}^\top\mathbf{X}$ (it squares the condition number).

> **Watch Out:** Confusing multi-task learning with transfer learning or assuming more tasks always help. MTL trains tasks jointly with shared parameters; transfer reuses a previously trained model. Unrelated or conflicting tasks cause negative transfer.

> **Watch Out:** Trusting low-dimensional intuition. In high dimensions nearly all volume is near the boundary, neighbours are almost equidistant, and with $d>n$ the matrix $\mathbf{X}^\top\mathbf{X}$ is singular, so an unregularized fit can interpolate the training data.

---

## 10. Exam-Oriented Questions and Solved Problems

(The worked examples of Section 6 are also model answers.)

### Q1 (probability, numerical)

(a) A disease has prevalence $1\%$; the test has sensitivity $0.90$ and false-positive rate $0.05$. Find $P(D\mid+)$. (b) With $\operatorname{Var}(X)=4$, $\operatorname{Var}(Y)=9$, $\operatorname{Cov}(X,Y)=1$ find $\operatorname{Var}(2X-3Y+1)$ and the correlation.

**Solution.** (a) $P(D\mid+)=\frac{0.90\cdot0.01}{0.90\cdot0.01+0.05\cdot0.99}=\frac{0.009}{0.0585}=0.154$. Even after a positive test the probability is only about $15\%$ because the low base rate makes most positives false alarms. (b) $a^2\operatorname{Var}X+b^2\operatorname{Var}Y+2ab\operatorname{Cov}=4\cdot4+9\cdot9+2(2)(-3)(1)=16+81-12=85$ (the constant does not matter). $\rho=\frac{1}{\sqrt4\sqrt9}=0.167$.

### Q2 (calculus and numerical stability)

For logits $\mathbf{z}$, $p_k=e^{z_k}/\sum_je^{z_j}$, $L=-\sum y_k\log p_k$ (one-hot $\mathbf{y}$): show $\partial L/\partial z_i=p_i-y_i$. Evaluate for $\mathbf{z}=(2,1,0)$ with true class $0$, and the loss for $\mathbf{z}=(1000,1001,1002)$ with true class $2$.

**Solution.** From Section 4.6, $\partial L/\partial z_i=p_i-y_i$. For $\mathbf{z}=(2,1,0)$: $e^2=7.389$, $e^1=2.718$, $1$, sum $11.107$, $\mathbf{p}=(0.6652,0.2447,0.0900)$. Gradient $(-0.3348,0.2447,0.0900)$ (sums to $0$); loss $-\ln0.6652=0.4076$. For the large logits use $m=1002$: $\operatorname{LSE}=1002+\ln(e^{-2}+e^{-1}+1)=1002.4076$; loss $=\operatorname{LSE}-z_2=0.4076$, the same as for $(0,1,2)$ (shift invariance; Section 5.3 prints the same LSE).

### Q3 (multi-task learning)

A shared encoder feeds two heads. At the current point $\nabla_\theta L_1=\mathbf{g}_1=(2,0)$, $\nabla_\theta L_2=\mathbf{g}_2=(-1,4)$ and $L=L_1+0.5L_2$. (a) Compute $\nabla_\theta L$ and an update with $\eta=0.1$. (b) Find the cosine of $\mathbf{g}_1,\mathbf{g}_2$ and interpret. (c) Classify: (i) pneumonia and effusion heads on one X-ray encoder; (ii) pre-train on photos then fine-tune on X-rays; (iii) cluster 50,000 unlabelled images.

**Solution.** (a) $\mathbf{g}_1+0.5\mathbf{g}_2=(1.5,2)$; $\theta\leftarrow\theta-(0.15,0.20)$. (b) $\cos=\frac{-2}{2\sqrt{17}}=-0.243$: mild conflict. To first order $\Delta L_1=-0.1\cdot\mathbf{g}_1^\top(1.5,2)=-0.30$ and $\Delta L_2=-0.1\cdot6.5=-0.65$, so both still improve; with weight $\lambda_2$ task 2 improves only if $-2+17\lambda_2>0$, i.e. $\lambda_2>0.118$. (c) (i) multi-task, (ii) transfer learning, (iii) unsupervised.

### Q4 (derivation: Gaussian MLE equals least squares, then ridge)

Derive the least-squares objective from Gaussian noise and show how a Gaussian prior gives ridge regression.

**Solution.** See Section 4.2: the first term of the log-likelihood is constant in $\mathbf{w}$; the second is $\frac1{2\sigma^2}\sum(y_i-\hat y_i)^2$. The prior adds $\frac1{2\tau^2}\|\mathbf{w}\|^2$; multiplying by $2\sigma^2$ gives $\lambda=\sigma^2/\tau^2$. Larger prior variance $\tau^2$ means weaker regularization.

---

## 11. Independent Practice Questions

1. Let $n$ independent observations fall into $K$ categories with counts $n_1,\dots,n_K$ ($\sum n_k=n$), modelled by a categorical distribution with $\sum\pi_k=1$, $\pi_k\ge0$. Derive the maximum likelihood estimate of $\pi_k$ using Lagrange multipliers and evaluate it for $(n_1,n_2,n_3)=(30,50,20)$.

2. Consider $f(\mathbf{w})=\frac12\mathbf{w}^\top\mathbf{Aw}-\mathbf{b}^\top\mathbf{w}$ with $\mathbf{A}=\begin{bmatrix}3&1\\1&3\end{bmatrix}$, $\mathbf{b}=\begin{bmatrix}4\\0\end{bmatrix}$. (a) Find the minimizer and the minimum value. (b) Find the eigenvalues of $\mathbf{A}$ and decide whether $f$ is convex. (c) Compute the condition number. (d) Give the range of learning rates for which GD converges, the best rate and the contraction factor. (e) From $\mathbf{w}_0=\mathbf{0}$ with $\eta=0.25$ perform two steps and report $f(\mathbf{w}_1)$, $f(\mathbf{w}_2)$.

3. A company wants one model that predicts the sentiment (3 classes, 40,000 labelled reviews) and the topic (10 classes, only 2,000 labelled reviews) of a review. (a) Describe a hard-parameter-sharing architecture and write the joint objective with task weights. (b) Give two ways it could help the topic classifier and two ways it could harm one task. (c) Contrast it with two independent models and with pre-training on sentiment then fine-tuning on topic. (d) How would you evaluate whether multi-task learning helped?

4. Features are orthonormal ($\mathbf{X}^\top\mathbf{X}=\mathbf{I}$) and the least-squares weights are $\hat{\mathbf{w}}=(2.4,-0.5,0.9,-3.1)$. (a) Compute the ridge and lasso solutions for $\lambda=0.8$. (b) Which weights does lasso set to zero, and for what value of $\lambda$ would it set all of them to zero? (c) Explain geometrically why lasso produces zeros and ridge does not.

5. (a) For points uniform in the unit cube $[0,1]^d$, find the fraction of volume within $\varepsilon=0.02$ of the boundary for $d=50$. (b) How many grid cells of side $0.2$ are needed to cover $[0,1]^8$, and what does this imply for data requirements? (c) A design matrix has $n=40$ examples and $d=120$ features: what is the maximum rank of $\mathbf{X}^\top\mathbf{X}$, and which two remedies would you apply?

---

## 12. Quick Revision Sheet

### Linear algebra

| Item | Key fact |
|:--|:--|
| Shapes | $\mathbf{X}\in\mathbb{R}^{n\times d}$, rows are examples; $(\mathbf{AB})^\top=\mathbf{B}^\top\mathbf{A}^\top$; product not commutative, cost $O(mnp)$ |
| Inner product | $\mathbf{x}^\top\mathbf{y}=\lVert\mathbf{x}\rVert\lVert\mathbf{y}\rVert\cos\theta$; cosine in $[-1,1]$ |
| Norms | $\ell_2=\sqrt{\sum x_i^2}$, $\ell_1=\sum\lvert x_i\rvert$, $\ell_\infty=\max\lvert x_i\rvert$, Frobenius |
| PSD | $\mathbf{x}^\top\mathbf{Ax}\ge0$, all eigenvalues $\ge0$; covariance, convex Hessians |
| Condition | $\kappa=\sigma_{\max}/\sigma_{\min}$; $\kappa(\mathbf{X}^\top\mathbf{X})=\kappa(\mathbf{X})^2$ |

### Probability and losses

| Item | Key fact |
|:--|:--|
| Rules | sum, product, Bayes (posterior $\propto$ likelihood $\times$ prior), chain rule |
| Moments | $\operatorname{Var}X=\mathbb{E}X^2-\mu^2$; $\operatorname{Var}(aX+bY)=a^2\operatorname{Var}X+b^2\operatorname{Var}Y+2ab\operatorname{Cov}$ |
| MLE | $\arg\max\sum\log p(x_i\mid\theta)$; Bernoulli $n_1/n$; Gaussian $\bar x$, $\frac1n\sum(x_i-\bar x)^2$ |
| Noise to loss | Gaussian to MSE; Laplace to MAE; Bernoulli/categorical to cross-entropy |
| MAP | Gaussian prior to ridge, $\lambda=\sigma^2/\tau^2$; Laplace prior to lasso |

### Calculus and optimization

| Item | Key fact |
|:--|:--|
| Gradient | steepest ascent; Jacobian $m\times n$; Hessian symmetric; chain rule multiplies Jacobians |
| Identities | $\nabla\lVert\mathbf{Xw}-\mathbf{y}\rVert^2=2\mathbf{X}^\top(\mathbf{Xw}-\mathbf{y})$; $\sigma'=\sigma(1-\sigma)$; softmax-CE gradient $p-y$ |
| Normal equations | $\mathbf{X}^\top\mathbf{Xw}=\mathbf{X}^\top\mathbf{y}$; ridge $(\mathbf{X}^\top\mathbf{X}+\lambda\mathbf{I})^{-1}\mathbf{X}^\top\mathbf{y}$ |
| GD | $\mathbf{w}\leftarrow\mathbf{w}-\eta\nabla J$; converges iff $0<\eta<2/\lambda_{\max}$; best factor $(\kappa-1)/(\kappa+1)$ |
| Convexity | Hessian PSD; local = global minimum; least squares and logistic regression convex |
| Regularizers | ridge $\hat w/(1+\lambda)$; lasso soft threshold at $\lambda/2$ |
| KKT | stationarity, primal feasibility, $\mu\ge0$, $\mu g=0$ |

### Numerics and high dimensions

- Stable softmax and LSE: subtract $m=\max_jz_j$; use log-probabilities; use `lstsq`; standardize features.
- Boundary fraction $1-(1-2\varepsilon)^d$; distances concentrate; $10^d$ grid cells; $d>n$ means singular $\mathbf{X}^\top\mathbf{X}$.

### Learning paradigms

| Paradigm | Data | Objective | Remember |
|:--|:--|:--|:--|
| Supervised | $(\mathbf{x},y)$ | minimize prediction loss (ERM) | needs labels; regression versus classification |
| Unsupervised | $\mathbf{x}$ | structure: clusters, density, representation | no ground truth |
| Multi-task | several related tasks | $\sum_k\lambda_kL_k$, shared $\theta$ | encoder gets summed gradients; negative transfer |

**Decision rules.** No labels: unsupervised. One labelled task: supervised. Several related tasks trained together: multi-task (sequential reuse is transfer). $d$ large or $n$ small: regularize, reduce dimension. Need sparsity: $\ell_1$. Need stable shrinkage: $\ell_2$.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Calculus, matrices, basic probability.

**Where this leads.**

| Later module | Connection |
|:--|:--|
| 2 Graphical models | conditional independence, factorization, partition function (constrained normalization) |
| 3 Sequence prediction | chain rule of probability, vanishing/exploding gradients |
| 4 Generation | likelihood, KL divergence, Gaussian latents |
| 5 Representations | PCA via eigen/SVD, norms |
| 7 Clustering | within-cluster objectives, distance concentration |

**Suggested reading.**

- I. Goodfellow, Y. Bengio, A. Courville, *Deep Learning* (Part I: applied math and machine-learning basics).
- C. M. Bishop, *Pattern Recognition and Machine Learning* (probability, linear models, Chapters 1-3).
- M. P. Deisenroth, A. A. Faisal, C. S. Ong, *Mathematics for Machine Learning*.
- S. Boyd and L. Vandenberghe, *Convex Optimization* (KKT, duality; supplementary).
- R. Caruana, "Multitask Learning", *Machine Learning*, 1997 (supplementary).
