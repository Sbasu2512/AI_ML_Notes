# Mathematics of Machine Learning

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** Machine learning is "fitting a flexible function to data". Linear algebra gives us a way to store data and functions as arrays of numbers. Probability tells us how to reason when the data are noisy and incomplete. Calculus tells us how a tiny change in a parameter changes the error, and optimization uses that information to walk downhill until the error is small. The learning paradigms (supervised, unsupervised, multi-task) simply describe what kind of data we have and what we ask the function to do.

**Notation.** Scalars are plain ($a$), vectors are bold lowercase ($\mathbf{x}$, always column vectors), matrices are bold uppercase ($\mathbf{X}$). A data set of $n$ examples with $d$ features is stored in the **design matrix** $\mathbf{X}\in\mathbb{R}^{n\times d}$ whose $i$-th row is $\mathbf{x}_i^\top$. Parts marked *(Supplementary)* are supporting context beyond the listed syllabus bullets.

```mermaid
flowchart LR
    LA["Linear algebra<br/>represent data and models"] --> M["Model f(x; w)"]
    PR["Probability<br/>model noise and uncertainty"] --> OBJ["Objective J(w)<br/>loss + regularizer"]
    M --> OBJ
    OBJ --> CAL["Calculus<br/>gradient of J(w)"]
    CAL --> OPT["Optimization<br/>update w"]
    OPT -->|"repeat until converged"| M
```

*Figure 1. How the four mathematical areas of this module cooperate in every learning algorithm.*

Figure 1 is the map for the whole module: linear algebra builds the model, probability justifies the objective, calculus differentiates it, and optimization uses the derivative to improve the parameters.

---

## 1.1 Mathematical Foundations

### 1.1.1 Linear algebra

**Why it matters.** Almost every model in this course is a composition of matrix multiplications and simple nonlinear functions. Data points are vectors, a whole data set is a matrix, and a batch of sequences or images is a tensor.

**Data containers.**

| Object | Symbol | Shape | Machine-learning example |
|:--|:--|:--|:--|
| Scalar | $a$ | $()$ | Learning rate $\eta$, loss value |
| Vector | $\mathbf{x}\in\mathbb{R}^d$ | $(d)$ | One example with $d$ features; weight vector $\mathbf{w}$ |
| Matrix | $\mathbf{X}\in\mathbb{R}^{n\times d}$ | $(n,d)$ | Design matrix; weights of one layer |
| Tensor | $\mathcal{X}$ | $(B,T,d)$ or $(B,C,H,W)$ | Batch of $B$ sequences of $T$ tokens; batch of images |

The **order** of a tensor is its number of axes (scalar 0, vector 1, matrix 2).

**Matrix operations used in ML.**

- **Transpose:** $(\mathbf{A}^\top)_{ij}=A_{ji}$ and $(\mathbf{AB})^\top=\mathbf{B}^\top\mathbf{A}^\top$ (the order reverses).
- **Matrix–vector product:** $(\mathbf{A}\mathbf{x})_i=\sum_j A_{ij}x_j$. It is a linear combination of the columns of $\mathbf{A}$ with coefficients $x_j$. A linear layer is $\mathbf{z}=\mathbf{W}\mathbf{x}+\mathbf{b}$.
- **Matrix–matrix product:** $(\mathbf{AB})_{ik}=\sum_j A_{ij}B_{jk}$, defined only when the inner dimensions match. It is associative, distributive, but **not commutative**. For $\mathbf{A}\in\mathbb{R}^{m\times n}$, $\mathbf{B}\in\mathbb{R}^{n\times p}$ the cost is $O(mnp)$.
- **Hadamard (element-wise) product** $\mathbf{A}\odot\mathbf{B}$: multiply entries at the same position (used in gates, masks and attention weights later in the course).
- **Outer product** $\mathbf{x}\mathbf{y}^\top$: a rank-1 matrix with entries $x_iy_j$.
- **Trace, inverse, rank:** $\operatorname{tr}(\mathbf{A})=\sum_i A_{ii}$ with $\operatorname{tr}(\mathbf{AB})=\operatorname{tr}(\mathbf{BA})$. $\mathbf{A}^{-1}$ exists only for a square matrix of full rank. The **rank** is the number of linearly independent columns.

*Example.* For $\mathbf{A}=\begin{bmatrix}1&2\\3&4\end{bmatrix}$ and $\mathbf{x}=\begin{bmatrix}1\\-1\end{bmatrix}$: $\mathbf{Ax}=\begin{bmatrix}1-2\\3-4\end{bmatrix}=\begin{bmatrix}-1\\-1\end{bmatrix}$.

**Inner product.** For $\mathbf{x},\mathbf{y}\in\mathbb{R}^d$,

$$\langle \mathbf{x},\mathbf{y}\rangle=\mathbf{x}^\top\mathbf{y}=\sum_{i=1}^{d}x_iy_i=\|\mathbf{x}\|_2\,\|\mathbf{y}\|_2\cos\theta ,$$

where $\theta$ is the angle between the vectors. The inner product measures **alignment**: positive if they point the same way, zero if **orthogonal**, negative if opposed. A linear model prediction $\hat y=\mathbf{w}^\top\mathbf{x}+b$ is an inner product between weights and features.

**Norms.** A norm $\|\cdot\|$ assigns a length to a vector and satisfies (i) $\|\mathbf{x}\|\ge0$ with equality only at $\mathbf{0}$, (ii) $\|a\mathbf{x}\|=|a|\,\|\mathbf{x}\|$, (iii) the triangle inequality $\|\mathbf{x}+\mathbf{y}\|\le\|\mathbf{x}\|+\|\mathbf{y}\|$.

| Norm | Definition | Typical use in ML |
|:--|:--|:--|
| $\ell_2$ (Euclidean) | $\|\mathbf{x}\|_2=\sqrt{\sum_i x_i^2}$ | Squared error, ridge penalty, weight decay |
| $\ell_1$ | $\|\mathbf{x}\|_1=\sum_i \lvert x_i\rvert$ | Absolute error, lasso penalty (sparsity) |
| $\ell_\infty$ | $\|\mathbf{x}\|_\infty=\max_i \lvert x_i\rvert$ | Worst-case error, gradient clipping |
| $\ell_p$ | $\left(\sum_i \lvert x_i\rvert^p\right)^{1/p}$, $p\ge1$ | Generalizes the three above |
| Frobenius | $\|\mathbf{A}\|_F=\sqrt{\sum_{i,j}A_{ij}^2}$ | Penalty on a weight matrix |

The "$\ell_0$ norm" (number of non-zero entries) is not a true norm because it violates homogeneity, but it expresses the idea of sparsity.

**Cauchy–Schwarz inequality.** $\lvert\mathbf{x}^\top\mathbf{y}\rvert\le\|\mathbf{x}\|_2\|\mathbf{y}\|_2$. It guarantees that the **cosine similarity** $\cos\theta=\dfrac{\mathbf{x}^\top\mathbf{y}}{\|\mathbf{x}\|_2\|\mathbf{y}\|_2}$ always lies in $[-1,1]$. For $\mathbf{x}=(1,2,2)$ and $\mathbf{y}=(2,0,1)$: $\mathbf{x}^\top\mathbf{y}=4$, $\|\mathbf{x}\|=3$, $\|\mathbf{y}\|=\sqrt5$, so $\cos\theta=4/(3\sqrt5)\approx0.596$.

**Projection.** The component of $\mathbf{y}$ along a unit vector $\mathbf{u}$ is $(\mathbf{u}^\top\mathbf{y})\mathbf{u}$. Least squares (Section 1.1.4) is an orthogonal projection of $\mathbf{y}$ onto the column space of $\mathbf{X}$, so the residual is orthogonal to every column of $\mathbf{X}$.

**Eigenvalues, definiteness and SVD *(Supplementary)*.**

- $\mathbf{A}\mathbf{v}=\lambda\mathbf{v}$ defines an eigenvector $\mathbf{v}$ and eigenvalue $\lambda$. A real symmetric $\mathbf{A}$ factors as $\mathbf{A}=\mathbf{Q}\boldsymbol{\Lambda}\mathbf{Q}^\top$ with real eigenvalues and orthonormal eigenvectors.
- $\mathbf{A}$ is **positive semi-definite (PSD)** if $\mathbf{x}^\top\mathbf{A}\mathbf{x}\ge0$ for all $\mathbf{x}$, equivalently all $\lambda_i\ge0$. Covariance matrices and Hessians of convex functions are PSD.
- **SVD:** any $\mathbf{A}=\mathbf{U}\boldsymbol{\Sigma}\mathbf{V}^\top$ with singular values $\sigma_1\ge\sigma_2\ge\dots\ge0$. The **condition number** is $\kappa(\mathbf{A})=\sigma_{\max}/\sigma_{\min}$ and controls numerical stability (Section 1.1.4).

**Tensors.** A tensor generalizes a matrix to more axes. In practice we keep a *shape* and apply operations along chosen axes. A batch of $B$ sequences of $T$ tokens with $d$ features is $\mathcal{X}\in\mathbb{R}^{B\times T\times d}$. A linear layer with $\mathbf{W}\in\mathbb{R}^{d\times d'}$ acts on the last axis and gives $\mathcal{Y}\in\mathbb{R}^{B\times T\times d'}$. Contracting (summing over) a shared axis generalizes the matrix product; libraries express it as `einsum`. **Broadcasting** lets a bias of shape $(d')$ be added to every position without copying.

### 1.1.2 Probability

**Why it matters.** Data are noisy and finite. Probability lets a model say not only "the answer is $\hat y$" but also "how sure am I", and it supplies principled loss functions.

**Rules.** For random variables $X,Y$ with joint distribution $p(x,y)$:

- **Sum rule (marginalization):** $p(x)=\sum_y p(x,y)$ (integral for continuous $y$).
- **Product rule:** $p(x,y)=p(y\mid x)\,p(x)$.
- **Bayes' rule:** $p(y\mid x)=\dfrac{p(x\mid y)\,p(y)}{p(x)}$, so **posterior $\propto$ likelihood $\times$ prior**.
- **Independence:** $X\perp Y$ iff $p(x,y)=p(x)p(y)$. **Conditional independence** $X\perp Y\mid Z$ iff $p(x,y\mid z)=p(x\mid z)\,p(y\mid z)$ (the basis of graphical models in Module 2).
- **Chain rule:** $p(x_1,\dots,x_n)=\prod_{t=1}^{n}p(x_t\mid x_1,\dots,x_{t-1})$ (the basis of autoregressive sequence models in Modules 3 and 4).

A **discrete** variable has a probability mass function $p(x)\ge0$ with $\sum_xp(x)=1$. A **continuous** variable has a density $p(x)\ge0$ with $\int p(x)\,dx=1$. A density can exceed 1; only its integral over a region is a probability.

**Expectation, variance, covariance.**

$$\mathbb{E}[g(X)]=\sum_x g(x)p(x)\quad\text{or}\quad\int g(x)p(x)\,dx .$$

- **Linearity** (no independence needed): $\mathbb{E}[aX+bY+c]=a\mathbb{E}[X]+b\mathbb{E}[Y]+c$.
- **Variance:** $\operatorname{Var}(X)=\mathbb{E}[(X-\mu)^2]=\mathbb{E}[X^2]-\mu^2$, where $\mu=\mathbb{E}[X]$. Derivation: $\mathbb{E}[(X-\mu)^2]=\mathbb{E}[X^2]-2\mu\mathbb{E}[X]+\mu^2=\mathbb{E}[X^2]-\mu^2$.
- $\operatorname{Var}(aX+b)=a^2\operatorname{Var}(X)$.
- **Covariance:** $\operatorname{Cov}(X,Y)=\mathbb{E}[(X-\mu_X)(Y-\mu_Y)]=\mathbb{E}[XY]-\mu_X\mu_Y$.
- $\operatorname{Var}(aX+bY)=a^2\operatorname{Var}(X)+b^2\operatorname{Var}(Y)+2ab\operatorname{Cov}(X,Y)$.
- **Correlation:** $\rho=\dfrac{\operatorname{Cov}(X,Y)}{\sigma_X\sigma_Y}\in[-1,1]$. Independent implies uncorrelated, but **uncorrelated does not imply independent**.
- **Covariance matrix** of a random vector: $\boldsymbol{\Sigma}=\mathbb{E}[(\mathbf{x}-\boldsymbol\mu)(\mathbf{x}-\boldsymbol\mu)^\top]$, with $\Sigma_{ij}=\operatorname{Cov}(x_i,x_j)$. It is symmetric and PSD. The sample estimate is $\mathbf{S}=\frac{1}{n-1}\sum_i(\mathbf{x}_i-\bar{\mathbf{x}})(\mathbf{x}_i-\bar{\mathbf{x}})^\top$.

**Important distributions.**

| Distribution | Definition | Mean, variance | Used for |
|:--|:--|:--|:--|
| Bernoulli($\theta$) | $p(x)=\theta^x(1-\theta)^{1-x}$, $x\in\{0,1\}$ | $\theta,\ \theta(1-\theta)$ | Binary labels |
| Categorical($\boldsymbol\pi$) | $p(x=k)=\pi_k$, $\sum_k\pi_k=1$ | – | Multi-class labels, next token |
| Gaussian $\mathcal{N}(\mu,\sigma^2)$ | $\dfrac{1}{\sqrt{2\pi\sigma^2}}\exp\!\left(-\dfrac{(x-\mu)^2}{2\sigma^2}\right)$ | $\mu,\ \sigma^2$ | Regression noise, priors, latent variables |
| Multivariate Gaussian $\mathcal{N}(\boldsymbol\mu,\boldsymbol\Sigma)$ | $\dfrac{\exp\!\left(-\frac12(\mathbf{x}-\boldsymbol\mu)^\top\boldsymbol\Sigma^{-1}(\mathbf{x}-\boldsymbol\mu)\right)}{(2\pi)^{d/2}\lvert\boldsymbol\Sigma\rvert^{1/2}}$ | $\boldsymbol\mu,\ \boldsymbol\Sigma$ | Vector-valued noise, VAEs (Module 4) |
| Laplace($\mu,b$) | $\dfrac{1}{2b}\exp\!\left(-\dfrac{\lvert x-\mu\rvert}{b}\right)$ | $\mu,\ 2b^2$ | Robust noise, sparsity prior |

The Gaussian is popular because of the central limit theorem, because it has maximum entropy for a given mean and variance, and because linear transformations, marginals and conditionals of Gaussians are again Gaussian.

**Likelihood and maximum likelihood estimation (MLE).** Let $\mathcal{D}=\{x_1,\dots,x_n\}$ be independent and identically distributed (i.i.d.) draws from $p(x\mid\theta)$. The **likelihood** is the probability of the observed data viewed as a function of the parameter,

$$L(\theta)=p(\mathcal{D}\mid\theta)=\prod_{i=1}^{n}p(x_i\mid\theta),\qquad \ell(\theta)=\log L(\theta)=\sum_{i=1}^{n}\log p(x_i\mid\theta).$$

Taking the logarithm turns a product into a sum (easier to differentiate and numerically stable) and, because $\log$ is increasing, does not move the maximizer. The estimate is $\hat\theta_{\text{MLE}}=\arg\max_\theta\ell(\theta)=\arg\min_\theta\,[-\ell(\theta)]$, the **negative log-likelihood (NLL)**.

*Derivation 1: Bernoulli.* With $n_1$ ones among $n$ trials, $\ell(\theta)=n_1\log\theta+(n-n_1)\log(1-\theta)$. Setting $\dfrac{d\ell}{d\theta}=\dfrac{n_1}{\theta}-\dfrac{n-n_1}{1-\theta}=0$ gives $\hat\theta=n_1/n$, the sample fraction.

*Derivation 2: Gaussian.* $\ell(\mu,\sigma^2)=-\frac n2\log(2\pi\sigma^2)-\frac{1}{2\sigma^2}\sum_i(x_i-\mu)^2$.

- $\dfrac{\partial\ell}{\partial\mu}=\dfrac1{\sigma^2}\sum_i(x_i-\mu)=0\Rightarrow\hat\mu=\bar x$.
- $\dfrac{\partial\ell}{\partial\sigma^2}=-\dfrac n{2\sigma^2}+\dfrac1{2\sigma^4}\sum_i(x_i-\hat\mu)^2=0\Rightarrow\hat\sigma^2=\dfrac1n\sum_i(x_i-\bar x)^2$ (divides by $n$, so it is slightly biased; the unbiased estimate divides by $n-1$).

**How noise models create loss functions.** Suppose $y=f(\mathbf{x};\mathbf{w})+\varepsilon$ with $\varepsilon\sim\mathcal{N}(0,\sigma^2)$. Then $-\log p(y_i\mid\mathbf{x}_i,\mathbf{w})=\frac{1}{2\sigma^2}(y_i-f(\mathbf{x}_i;\mathbf{w}))^2+\text{const}$, so the NLL of the data is proportional to the sum of squared errors and

$$\text{MLE under Gaussian noise}\iff\text{least squares}.$$

| Probabilistic assumption | Negative log-likelihood | Resulting loss |
|:--|:--|:--|
| Gaussian noise on $y$ | $\propto\sum_i(y_i-\hat y_i)^2$ | Squared error (MSE) |
| Laplace noise on $y$ | $\propto\sum_i\lvert y_i-\hat y_i\rvert$ | Absolute error (MAE) |
| Bernoulli label, $p_i=P(y_i=1\mid\mathbf{x}_i)$ | $-\sum_i[y_i\log p_i+(1-y_i)\log(1-p_i)]$ | Binary cross-entropy |
| Categorical label, softmax probabilities | $-\sum_i\log p_{i,y_i}$ | Cross-entropy |

**Maximum a posteriori (MAP) estimation.** Treat the parameters as random with a prior $p(\mathbf{w})$. By Bayes' rule $p(\mathbf{w}\mid\mathcal{D})\propto p(\mathcal{D}\mid\mathbf{w})\,p(\mathbf{w})$, hence

$$\hat{\mathbf{w}}_{\text{MAP}}=\arg\min_{\mathbf{w}}\Big[\underbrace{-\log p(\mathcal{D}\mid\mathbf{w})}_{\text{data-fit loss}}\;\underbrace{-\log p(\mathbf{w})}_{\text{regularizer}}\Big].$$

For Gaussian noise (variance $\sigma^2$) and a Gaussian prior $w_j\sim\mathcal{N}(0,\tau^2)$, we have $-\log p(\mathbf{w})=\frac{1}{2\tau^2}\|\mathbf{w}\|_2^2+\text{const}$. Multiplying the whole objective by $2\sigma^2$ gives $\sum_i(y_i-\hat y_i)^2+\dfrac{\sigma^2}{\tau^2}\|\mathbf{w}\|_2^2$, which is **ridge regression with $\lambda=\sigma^2/\tau^2$**. A Laplace prior gives an $\ell_1$ penalty (lasso). Regularization is therefore a prior belief that weights are small.

### 1.1.3 Calculus

**Derivative and partial derivative.** The derivative $f'(x)=\lim_{h\to0}\frac{f(x+h)-f(x)}{h}$ is the sensitivity of $f$ to a small change in $x$. For several inputs, the **partial derivative** $\partial f/\partial x_j$ measures the change when only $x_j$ moves and the others are held fixed.

**Gradient.** For a scalar function $f:\mathbb{R}^d\to\mathbb{R}$,

$$\nabla f(\mathbf{w})=\begin{bmatrix}\partial f/\partial w_1&\cdots&\partial f/\partial w_d\end{bmatrix}^\top .$$

*Why the gradient points uphill.* The rate of change of $f$ in a unit direction $\mathbf{u}$ is $D_{\mathbf{u}}f=\nabla f^\top\mathbf{u}=\|\nabla f\|\cos\theta$. By Cauchy–Schwarz this is largest when $\mathbf{u}=\nabla f/\|\nabla f\|$ and smallest when $\mathbf{u}=-\nabla f/\|\nabla f\|$. So $-\nabla f$ is the direction of **steepest descent**.

**Taylor approximation.** Near $\mathbf{w}$: $f(\mathbf{w}+\boldsymbol\delta)\approx f(\mathbf{w})+\nabla f(\mathbf{w})^\top\boldsymbol\delta+\tfrac12\boldsymbol\delta^\top\mathbf{H}(\mathbf{w})\boldsymbol\delta$. The first-order term justifies gradient descent, the second-order term describes curvature.

**Jacobian and Hessian.**

- For a vector function $\mathbf{f}:\mathbb{R}^n\to\mathbb{R}^m$, the **Jacobian** $\mathbf{J}\in\mathbb{R}^{m\times n}$ has entries $J_{ij}=\partial f_i/\partial x_j$. It is the best linear approximation of $\mathbf{f}$ near a point.
- For a scalar $f$, the **Hessian** $\mathbf{H}\in\mathbb{R}^{d\times d}$ has entries $H_{ij}=\partial^2f/\partial x_i\partial x_j$. It is symmetric when the second derivatives are continuous.

**Chain rule.** If $y=g(u)$ and $u=h(x)$ then $\dfrac{dy}{dx}=\dfrac{dy}{du}\dfrac{du}{dx}$. For vectors, if $\mathbf{y}=\mathbf{g}(\mathbf{u})$ and $\mathbf{u}=\mathbf{h}(\mathbf{x})$, the Jacobians **multiply**: $\mathbf{J}_{\mathbf{y}/\mathbf{x}}=\mathbf{J}_{\mathbf{g}}(\mathbf{u})\,\mathbf{J}_{\mathbf{h}}(\mathbf{x})$. For a scalar loss $L$ that depends on $\mathbf{w}$ through $\mathbf{z}(\mathbf{w})$, the gradient is $\nabla_{\mathbf{w}}L=\mathbf{J}_{\mathbf{z}}(\mathbf{w})^\top\nabla_{\mathbf{z}}L$. **Backpropagation is exactly this rule applied from the loss backwards through a computation graph.**

```mermaid
flowchart LR
    w["w (parameter)"] --> m["m = w * x"]
    x["x (input)"] --> m
    m --> z["z = m + b"]
    b["b (parameter)"] --> z
    z --> r["r = z - y"]
    y["y (target)"] --> r
    r --> L["L = r^2"]
```

*Figure 2. Computation graph of the squared-error loss $L=(wx+b-y)^2$ for one example.*

Reading Figure 2 backwards gives the gradients: $\dfrac{\partial L}{\partial r}=2r$, $\dfrac{\partial r}{\partial z}=1$, $\dfrac{\partial z}{\partial m}=1$, $\dfrac{\partial z}{\partial b}=1$, $\dfrac{\partial m}{\partial w}=x$. Multiplying along the paths, $\dfrac{\partial L}{\partial w}=2rx$ and $\dfrac{\partial L}{\partial b}=2r$.

*Check.* Take $x=2$, $w=3$, $b=1$, $y=5$: $m=6$, $z=7$, $r=2$, $L=4$. Then $\partial L/\partial w=2\cdot2\cdot2=8$ and $\partial L/\partial b=4$. A finite difference with $w=3.001$ gives $L=4.008004$, so $(4.008004-4)/0.001\approx8.004$, which agrees.

**Gradient identities** (gradients are column vectors; $\mathbf{a}$ constant):

| Function | Gradient | Remark |
|:--|:--|:--|
| $\mathbf{a}^\top\mathbf{w}$ | $\mathbf{a}$ | Linear |
| $\mathbf{w}^\top\mathbf{A}\mathbf{w}$ | $(\mathbf{A}+\mathbf{A}^\top)\mathbf{w}$ | $=2\mathbf{A}\mathbf{w}$ only if $\mathbf{A}$ is symmetric |
| $\|\mathbf{w}\|_2^2$ | $2\mathbf{w}$ | Ridge penalty |
| $\|\mathbf{w}\|_1$ | $\operatorname{sign}(\mathbf{w})$ | Subgradient; undefined at $w_j=0$ |
| $\|\mathbf{X}\mathbf{w}-\mathbf{y}\|_2^2$ | $2\mathbf{X}^\top(\mathbf{X}\mathbf{w}-\mathbf{y})$ | Least squares |

*Derivation of the least-squares gradient.* Expand $\|\mathbf{X}\mathbf{w}-\mathbf{y}\|^2=\mathbf{w}^\top\mathbf{X}^\top\mathbf{X}\mathbf{w}-2\mathbf{y}^\top\mathbf{X}\mathbf{w}+\mathbf{y}^\top\mathbf{y}$. Using the first two rows of the table with the symmetric matrix $\mathbf{X}^\top\mathbf{X}$, the gradient is $2\mathbf{X}^\top\mathbf{X}\mathbf{w}-2\mathbf{X}^\top\mathbf{y}$. Setting it to zero gives the **normal equations** $\mathbf{X}^\top\mathbf{X}\,\mathbf{w}=\mathbf{X}^\top\mathbf{y}$, so $\hat{\mathbf{w}}=(\mathbf{X}^\top\mathbf{X})^{-1}\mathbf{X}^\top\mathbf{y}$ when $\mathbf{X}$ has full column rank.

**Derivatives of common activations.**

| Function | Formula | Derivative |
|:--|:--|:--|
| Sigmoid | $\sigma(z)=\dfrac1{1+e^{-z}}$ | $\sigma(z)\,(1-\sigma(z))$ |
| Tanh | $\tanh z$ | $1-\tanh^2z$ |
| ReLU | $\max(0,z)$ | $1$ if $z>0$, else $0$ (subgradient at $0$) |

Derivation for the sigmoid: $\sigma'(z)=\dfrac{e^{-z}}{(1+e^{-z})^2}=\dfrac{1}{1+e^{-z}}\cdot\dfrac{e^{-z}}{1+e^{-z}}=\sigma(z)(1-\sigma(z))$.

### 1.1.4 Optimization objectives, loss functions and regularization

**Empirical risk minimization (ERM).** The quantity we truly want to minimize is the **expected risk** $R(\mathbf{w})=\mathbb{E}_{(\mathbf{x},y)\sim P}[\ell(f(\mathbf{x};\mathbf{w}),y)]$, but the data distribution $P$ is unknown. We minimize the average loss over the training sample instead (the **empirical risk**) plus a penalty:

$$J(\mathbf{w})=\underbrace{\frac1n\sum_{i=1}^{n}\ell\big(f(\mathbf{x}_i;\mathbf{w}),y_i\big)}_{\hat R(\mathbf{w})}+\lambda\,\Omega(\mathbf{w}).$$

Here $\ell$ is the per-example loss, $\Omega$ the regularizer and $\lambda\ge0$ the regularization strength. If the empirical risk is much lower than the held-out risk the model has **overfitted**.

**Common loss functions.** Let $r=\hat y-y$ for regression.

| Loss | Formula | Task | Properties |
|:--|:--|:--|:--|
| Squared | $\tfrac12r^2$ | Regression | Convex, smooth, sensitive to outliers; Gaussian MLE |
| Absolute | $\lvert r\rvert$ | Regression | Robust, not differentiable at 0; Laplace MLE |
| Huber | $\tfrac12r^2$ if $\lvert r\rvert\le\delta$, else $\delta(\lvert r\rvert-\tfrac\delta2)$ | Regression | Smooth near 0, linear in the tails |
| 0–1 | $\mathbb{1}[\hat y\ne y]$ | Classification | The true goal, but non-convex with zero gradient almost everywhere |
| Cross-entropy | $-y\log p-(1-y)\log(1-p)$ | Binary classification | Convex for logistic regression; Bernoulli MLE |
| Categorical CE | $-\sum_ky_k\log p_k$ | Multi-class | Categorical MLE |
| Hinge *(Supplementary)* | $\max(0,1-y\,f(\mathbf{x}))$, $y\in\{\pm1\}$ | Margin classifiers | Convex, not smooth |

The 0–1 loss cannot be optimized by gradients, so a smooth convex **surrogate** such as cross-entropy or hinge loss is minimized instead.

**Gradient descent (GD).** Move opposite to the gradient:

$$\mathbf{w}_{t+1}=\mathbf{w}_t-\eta\,\nabla J(\mathbf{w}_t),$$

where $\eta>0$ is the **learning rate**. *Why it works:* by the first-order Taylor expansion, $J(\mathbf{w}-\eta\mathbf{g})\approx J(\mathbf{w})-\eta\|\mathbf{g}\|^2$ with $\mathbf{g}=\nabla J(\mathbf{w})$, which is smaller than $J(\mathbf{w})$ for a small enough $\eta$.

```text
Input: data D, initial w, learning rate eta, batch size B
repeat until convergence or max epochs:
    shuffle D
    for each mini-batch S of size B:
        g <- (1/B) * sum over i in S of grad loss_i(w)
        w <- w - eta * g
```

| Variant | Batch used per step | Gradient | Cost per step |
|:--|:--|:--|:--|
| Batch GD | All $n$ examples | Exact | $O(nd)$ |
| Stochastic GD | 1 example | Very noisy | $O(d)$ |
| Mini-batch SGD | $B$ examples (e.g. 32–512) | Noisy, unbiased | $O(Bd)$ |

*(Supplementary)* **Momentum** keeps a running average $\mathbf{v}\leftarrow\beta\mathbf{v}+\mathbf{g}$, $\mathbf{w}\leftarrow\mathbf{w}-\eta\mathbf{v}$ to smooth noise and speed up along consistent directions. Adaptive methods such as Adam rescale each coordinate's step.

*Convergence on a quadratic.* Let $f(\mathbf{w})=\tfrac12\mathbf{w}^\top\mathbf{A}\mathbf{w}-\mathbf{b}^\top\mathbf{w}$ with symmetric positive definite $\mathbf{A}$ and minimizer $\mathbf{w}^*=\mathbf{A}^{-1}\mathbf{b}$. Since $\nabla f=\mathbf{A}\mathbf{w}-\mathbf{b}=\mathbf{A}(\mathbf{w}-\mathbf{w}^*)$,

$$\mathbf{w}_{t+1}-\mathbf{w}^*=(\mathbf{I}-\eta\mathbf{A})(\mathbf{w}_t-\mathbf{w}^*).$$

In the eigenbasis of $\mathbf{A}$, the error along the $i$-th eigenvector is multiplied by $(1-\eta\lambda_i)$ each step. Convergence requires $\lvert1-\eta\lambda_i\rvert<1$ for all $i$, i.e. $0<\eta<2/\lambda_{\max}$. The best step $\eta=2/(\lambda_{\max}+\lambda_{\min})$ gives the contraction factor $\dfrac{\lambda_{\max}-\lambda_{\min}}{\lambda_{\max}+\lambda_{\min}}=\dfrac{\kappa-1}{\kappa+1}$, where $\kappa=\lambda_{\max}/\lambda_{\min}$. A large condition number therefore means very slow progress.

**Convexity.** A function is **convex** if $f(\theta\mathbf{a}+(1-\theta)\mathbf{b})\le\theta f(\mathbf{a})+(1-\theta)f(\mathbf{b})$ for all $\mathbf{a},\mathbf{b}$ and $\theta\in[0,1]$ (the chord lies above the graph). For a twice-differentiable $f$, convexity is equivalent to the Hessian being PSD everywhere. Consequences: **every local minimum is a global minimum**, and a strictly convex function has a unique minimizer. Least squares is convex because its Hessian is $2\mathbf{X}^\top\mathbf{X}$ and $\mathbf{v}^\top\mathbf{X}^\top\mathbf{X}\mathbf{v}=\|\mathbf{X}\mathbf{v}\|^2\ge0$. Logistic regression is also convex. Deep networks are non-convex (many local minima and saddle points), so GD gives no global guarantee there.

**Regularization.** It restricts model capacity or expresses a prior so that the model generalizes. It also repairs ill-posed problems such as $d>n$ or collinear features, where $\mathbf{X}^\top\mathbf{X}$ is singular.

*L2 (ridge).* Minimize $J(\mathbf{w})=\|\mathbf{X}\mathbf{w}-\mathbf{y}\|^2+\lambda\|\mathbf{w}\|^2$. Then $\nabla J=2\mathbf{X}^\top(\mathbf{X}\mathbf{w}-\mathbf{y})+2\lambda\mathbf{w}=\mathbf{0}$ gives

$$\hat{\mathbf{w}}_{\text{ridge}}=(\mathbf{X}^\top\mathbf{X}+\lambda\mathbf{I})^{-1}\mathbf{X}^\top\mathbf{y}.$$

For $\lambda>0$ the matrix $\mathbf{X}^\top\mathbf{X}+\lambda\mathbf{I}$ is positive definite, hence always invertible.

*L1 (lasso).* Minimize $\|\mathbf{X}\mathbf{w}-\mathbf{y}\|^2+\lambda\|\mathbf{w}\|_1$. There is no closed form in general, but it drives many weights to exactly zero. The contrast is clearest when $\mathbf{X}^\top\mathbf{X}=\mathbf{I}$. Then the objective separates into $\sum_j[(w_j-\hat w_j)^2+\lambda\lvert w_j\rvert]$ + const, where $\hat w_j$ are the least-squares weights:

| Method | Per-weight solution (orthonormal $\mathbf{X}$) | Behaviour |
|:--|:--|:--|
| Ridge | $w_j=\hat w_j/(1+\lambda)$ | Shrinks proportionally, never exactly zero |
| Lasso | $w_j=\operatorname{sign}(\hat w_j)\max(\lvert\hat w_j\rvert-\lambda/2,0)$ | Subtracts a constant, truncates small weights to zero (sparsity) |

*(Derivations: ridge $2(w-\hat w)+2\lambda w=0$; lasso $2(w-\hat w)+\lambda\operatorname{sign}(w)=0$, valid only when $\lvert\hat w\rvert>\lambda/2$, otherwise the minimum is at $0$.)*

*(Supplementary)* Other regularizers: elastic net ($\lambda_1\|\mathbf{w}\|_1+\lambda_2\|\mathbf{w}\|_2^2$), early stopping, dropout, data augmentation. The **bias–variance trade-off** for squared loss states that expected test error $=\text{bias}^2+\text{variance}+\text{irreducible noise}$. Increasing $\lambda$ raises bias and lowers variance.

**Constrained optimization.** Problem: minimize $f(\mathbf{w})$ subject to $g_i(\mathbf{w})\le0$ and $h_j(\mathbf{w})=0$. Build the **Lagrangian**

$$\mathcal{L}(\mathbf{w},\boldsymbol\mu,\boldsymbol\nu)=f(\mathbf{w})+\sum_i\mu_ig_i(\mathbf{w})+\sum_j\nu_jh_j(\mathbf{w}),\qquad\mu_i\ge0 .$$

*Intuition:* at a constrained optimum on an equality constraint, $\nabla f$ must be parallel to $\nabla h$; otherwise we could slide along the constraint surface and reduce $f$. The **Karush–Kuhn–Tucker (KKT) conditions** at an optimum are:

1. **Stationarity:** $\nabla f+\sum_i\mu_i\nabla g_i+\sum_j\nu_j\nabla h_j=\mathbf{0}$.
2. **Primal feasibility:** $g_i\le0$, $h_j=0$.
3. **Dual feasibility:** $\mu_i\ge0$.
4. **Complementary slackness:** $\mu_ig_i=0$ (a constraint is either active, $g_i=0$, or its multiplier is zero).

For convex problems satisfying a regularity condition (Slater's condition) the KKT conditions are necessary and sufficient. *(Supplementary)* The dual function is $d(\boldsymbol\mu,\boldsymbol\nu)=\inf_{\mathbf{w}}\mathcal{L}$ and weak duality gives $d\le p^*$.

*Example (equality).* Minimize $x^2+y^2$ subject to $x+y=1$. With $\mathcal{L}=x^2+y^2+\nu(x+y-1)$: $2x+\nu=0$ and $2y+\nu=0$ give $x=y=-\nu/2$. The constraint gives $-\nu=1$, so $x=y=\tfrac12$ and $f=\tfrac12$.

*Example (inequality).* Minimize $x^2+y^2$ subject to $x+y\ge2$, i.e. $g=2-x-y\le0$. Stationarity: $2x-\mu=0$, $2y-\mu=0$, so $x=y=\mu/2$.

- Case $\mu=0$: $x=y=0$, which violates $x+y\ge2$. Rejected.
- Case $g=0$: $x+y=2\Rightarrow x=y=1$ and $\mu=2\ge0$. All four conditions hold.

The optimum is $(1,1)$ with $f=2$.

*Connection to ML.* Minimizing $\hat R(\mathbf{w})$ subject to $\|\mathbf{w}\|^2\le t$ is equivalent to ridge regression for a suitable $\lambda$, because $\lambda$ plays the role of the multiplier $\mu$ (a larger budget $t$ corresponds to a smaller $\lambda$). Probability-simplex constraints $\sum_k\pi_k=1$ appear in categorical MLE and mixture models.

**Complexity of the main computations.**

| Computation | Time | Remark |
|:--|:--|:--|
| Matrix product $(m\times n)(n\times p)$ | $O(mnp)$ | Dominant cost in neural networks |
| Normal equations (OLS) | $O(nd^2+d^3)$ | Form $\mathbf{X}^\top\mathbf{X}$, then solve |
| One batch GD step | $O(nd)$ | Linear model |
| One mini-batch SGD step | $O(Bd)$ | Independent of $n$ |

### 1.1.5 Numerical stability and high-dimensional data

**Floating-point pitfalls.** Computers store real numbers with limited precision: `float32` has about 7 significant decimal digits and `exp(89)` already overflows to `inf`. Typical failures are (i) **overflow** of $e^z$ for large $z$, (ii) **underflow** of a product of many small probabilities to $0$, and (iii) **catastrophic cancellation** when subtracting nearly equal numbers.

**Log-sum-exp trick.** Define $\operatorname{LSE}(\mathbf{z})=\log\sum_je^{z_j}$. For any constant $m$, $e^{z_j}=e^{m}e^{z_j-m}$, so

$$\operatorname{LSE}(\mathbf{z})=m+\log\sum_je^{z_j-m},\qquad m=\max_jz_j .$$

Now every exponent is $\le0$, so nothing overflows. The **stable softmax** is $\operatorname{softmax}(\mathbf{z})_i=\dfrac{e^{z_i-m}}{\sum_je^{z_j-m}}$ (unchanged by the shift), and the log-softmax is $z_i-\operatorname{LSE}(\mathbf{z})$. General rules: work with log-probabilities and add instead of multiplying, use fused "cross-entropy from logits" functions, and clip probabilities away from $0$ before taking $\log$.

```python
import numpy as np

def softmax_naive(z):
    e = np.exp(z)
    return e / e.sum()

def softmax_stable(z):
    e = np.exp(z - z.max())      # shift by max: result unchanged
    return e / e.sum()

def logsumexp(z):
    m = z.max()
    return m + np.log(np.exp(z - m).sum())

z = np.array([1000.0, 1001.0, 1002.0])
print(softmax_naive(z))    # [nan nan nan]   exp overflows to inf
print(softmax_stable(z))   # [0.09003057 0.24472847 0.66524096]
print(logsumexp(z))        # 1002.4076059644444
```

Edge case: an all-equal vector gives $m=z_j$, every exponent is $0$ and the output is uniform, which is correct. Time $O(K)$ and space $O(K)$ for $K$ classes.

**Conditioning.** For a symmetric positive definite matrix, $\kappa=\lambda_{\max}/\lambda_{\min}$. A large $\kappa$ means tiny input changes cause large output changes (ill-conditioned). Two practical consequences:

- Forming the normal equations **squares** the condition number, $\kappa(\mathbf{X}^\top\mathbf{X})=\kappa(\mathbf{X})^2$. Numerical libraries therefore solve least squares with QR or SVD (`numpy.linalg.lstsq`) rather than inverting $\mathbf{X}^\top\mathbf{X}$, and ridge adds $\lambda\mathbf{I}$ to improve conditioning.
- GD zig-zags and slows down when $\kappa$ is large (contraction factor $(\kappa-1)/(\kappa+1)$). Standardizing features (zero mean, unit variance) reduces $\kappa$ and is standard practice.

*(Supplementary)* **Gradient magnitude.** By the chain rule the gradient of a deep or recurrent network contains a product of many Jacobians. If their norms are typically below 1 the product vanishes, if above 1 it explodes. Remedies are gradient clipping, careful initialization, residual connections and gated units such as LSTM (Module 3).

**High-dimensional data (curse of dimensionality).** Intuition from low dimensions fails when $d$ is large.

1. **Volume concentrates near the boundary.** In the unit hypercube $[0,1]^d$, the fraction of volume within distance $\varepsilon$ of the boundary is $1-(1-2\varepsilon)^d$. For $\varepsilon=0.05$:

| $d$ | 1 | 2 | 10 | 100 |
|:--|:--|:--|:--|:--|
| Fraction near boundary | 0.10 | 0.19 | 0.651 | 0.99997 |

2. **Distances concentrate.** For random points the ratio $(d_{\max}-d_{\min})/d_{\min}$ shrinks as $d$ grows, so "nearest" and "farthest" neighbours become nearly equally far and distance-based methods lose discrimination.
3. **Data sparsity.** Covering $[0,1]^d$ with grid cells of width $0.1$ needs $10^d$ cells, so the data needed grows exponentially with $d$.
4. **Rank deficiency.** When $d>n$, $\mathbf{X}^\top\mathbf{X}$ has rank at most $n<d$ and is singular, so an unregularized fit can interpolate the training data and overfit.

Mitigations: regularization, dimensionality reduction (such as PCA), feature selection, using structure in the model (convolution, attention) and collecting more data.

### 1.1.6 Putting it together: model representation and learning

A **linear model** represents the prediction as $\hat y=\mathbf{w}^\top\mathbf{x}+b$ (an inner product), and for the whole data set $\hat{\mathbf{y}}=\mathbf{X}\mathbf{w}+b\mathbf{1}$. **Logistic regression** passes the same score through the sigmoid, $P(y=1\mid\mathbf{x})=\sigma(\mathbf{w}^\top\mathbf{x}+b)$. A neural layer is $\mathbf{h}=\phi(\mathbf{W}\mathbf{x}+\mathbf{b})$ with a non-linearity $\phi$, and a deep network composes such layers. *Learning* then follows one recipe: pick a probabilistic noise model, take its NLL as the loss, add a prior as the regularizer, compute the gradient by the chain rule and update with (stochastic) gradient descent.

---

## 1.2 Learning Paradigms Overview

> **Intuition:** A child learns in different ways. With **supervised** learning a teacher shows pictures with names. With **unsupervised** learning the child sorts toys by similarity without being told categories. With **multi-task** learning the child practises reading and writing together, and each skill helps the other.

```mermaid
flowchart TD
    A["Data set available"] --> B{"Are labels<br/>available?"}
    B -->|"No"| U["Unsupervised<br/>clusters, density, representations"]
    B -->|"Yes"| C{"More than one<br/>related task?"}
    C -->|"No"| S["Supervised<br/>single-task ERM"]
    C -->|"Yes"| M["Multi-task<br/>shared representation + task heads"]
```

*Figure 3. Choosing a learning paradigm from the data and the goals.*

### 1.2.1 Supervised learning

**Definition.** Given labelled examples $\mathcal{D}=\{(\mathbf{x}_i,y_i)\}_{i=1}^n$ drawn i.i.d. from an unknown distribution $P(\mathbf{x},y)$, learn a prediction function $f:\mathcal{X}\to\mathcal{Y}$ that minimizes the expected loss on new data. Training uses ERM (Section 1.1.4).

- **Regression:** $y\in\mathbb{R}$ (or $\mathbb{R}^k$), for example house price. Typical loss: squared error.
- **Classification:** $y$ from a finite label set, for example spam or not spam. Typical loss: cross-entropy.
- **Workflow:** choose a hypothesis class and loss, minimize the regularized empirical risk on the *training* split, tune hyperparameters on the *validation* split, report performance once on the *test* split.

*(Supplementary)* A **discriminative** model learns $p(y\mid\mathbf{x})$ directly, a **generative** model learns $p(\mathbf{x},y)=p(\mathbf{x}\mid y)p(y)$. The HMM versus CRF comparison in Module 2 is an instance of this distinction.

### 1.2.2 Unsupervised learning

**Definition.** Given unlabelled data $\mathcal{D}=\{\mathbf{x}_i\}_{i=1}^n$, discover structure in $p(\mathbf{x})$.

- **Clustering:** group similar points. $k$-means minimizes $\sum_i\|\mathbf{x}_i-\boldsymbol\mu_{c(i)}\|^2$ (Module 7).
- **Density estimation:** fit $p(\mathbf{x};\theta)$ by maximizing the log-likelihood, for example a Gaussian mixture.
- **Representation learning / dimensionality reduction:** find a compact code $\mathbf{z}$ that retains the information in $\mathbf{x}$, for example PCA (maximize variance, or equivalently minimize reconstruction error) and autoencoders (Module 4).
- **Anomaly detection:** flag points with low density.

There is no ground truth, so objectives are indirect and evaluation relies on internal measures or downstream usefulness. *(Supplementary)* **Semi-supervised** learning mixes a few labels with many unlabelled points, and **self-supervised** learning creates labels from the data itself (for example predicting a masked word). Reinforcement learning is a separate paradigm that is not part of this outline.

### 1.2.3 Multi-task learning (MTL)

**Definition.** Multi-task learning trains one model on $K$ related tasks **simultaneously**, sharing part of the parameters so that what is learned for one task helps the others.

**Setup.** Task $k$ has its own data $\mathcal{D}_k=\{(\mathbf{x}_i^{(k)},y_i^{(k)})\}_{i=1}^{n_k}$. The model has **shared parameters** $\theta$ (a common encoder $g_\theta$) and **task-specific parameters** $\phi_k$ (a head $h_{\phi_k}$), so $\hat y^{(k)}=h_{\phi_k}(g_\theta(\mathbf{x}))$. The joint objective is

$$\min_{\theta,\phi_1,\dots,\phi_K}\;\sum_{k=1}^{K}\lambda_k\,\frac1{n_k}\sum_{i=1}^{n_k}\ell_k\!\Big(h_{\phi_k}\big(g_\theta(\mathbf{x}_i^{(k)})\big),\,y_i^{(k)}\Big)+\lambda\,\Omega(\theta,\phi),$$

where $\lambda_k>0$ are **task weights** and $\ell_k$ is the loss of task $k$.

```mermaid
flowchart LR
    X["Input x"] --> E["Shared encoder g(theta)"]
    E --> H["Shared representation h"]
    H --> T1["Head 1<br/>phi_1"]
    H --> T2["Head 2<br/>phi_2"]
    T1 --> L1["Loss L1"]
    T2 --> L2["Loss L2"]
    L1 --> L["Joint loss<br/>L = w1*L1 + w2*L2"]
    L2 --> L
```

*Figure 4. Hard parameter sharing: one encoder, one head per task, one weighted joint loss.*

Figure 4 shows the common architecture. Because the encoder contributes to both losses, its parameters receive the **weighted sum of the task gradients**, $\nabla_\theta L=\sum_k\lambda_k\nabla_\theta L_k$, while each head $\phi_k$ is updated only by its own task.

**Forms of sharing.**

- **Hard parameter sharing:** one trunk and several heads (Figure 4). It is the most common form and strongly reduces overfitting.
- **Soft parameter sharing:** every task keeps its own network, and a penalty such as $\|\theta_j-\theta_k\|^2$ keeps the parameters similar.

**Why it can help.** (i) The shared encoder is trained on more data in total, (ii) the tasks act as regularizers for each other because the encoder must work for all of them, (iii) features useful for one task but hard to learn from it alone can be learned through another, and (iv) an inductive bias that related tasks need related features.

**Risks and limits.** **Negative transfer** occurs when tasks are unrelated or conflict, for example when the gradients satisfy $\mathbf{g}_j^\top\mathbf{g}_k<0$. A task with much more data or a larger loss scale can dominate, so the weights $\lambda_k$ and loss scales need care. Tuning and evaluation become per-task. *Applications:* joint part-of-speech tagging, chunking and named-entity recognition on a shared text encoder; multilingual translation; detection plus segmentation in vision; predicting several properties of one molecule or protein.

### 1.2.4 Comparison of the paradigms

| Aspect | Supervised | Unsupervised | Multi-task |
|:--|:--|:--|:--|
| **Data required** | Inputs with labels | Inputs only | Inputs with labels for several related tasks (labels may be partial per task) |
| **Objective** | Minimize prediction loss on labels | Reconstruction, likelihood, within-cluster distance | Weighted sum of task losses over shared parameters |
| **Key assumptions** | Labels are correct, train and test come from the same distribution | Structure (clusters, low-dimensional manifold) exists, similarity is meaningful | Tasks share useful structure or features |
| **Strengths** | Clear target, measurable accuracy | Uses abundant unlabelled data, reveals hidden structure | Data efficiency, regularization, one model for many outputs |
| **Limitations** | Labels are costly and noisy, sensitive to distribution shift | Vague objective, hard validation, sensitive to scaling | Negative transfer, task balancing, harder tuning |
| **Examples** | Spam filter, price regression, POS tagging | Customer segmentation, PCA, density estimation | Tagging + NER together, detection + segmentation |

**Multi-task versus independent models versus transfer learning.**

| Aspect | Independent models | Multi-task learning | Transfer learning |
|:--|:--|:--|:--|
| **Training schedule** | Each task separately | All tasks at the same time | Sequential: source task first, then target task |
| **Parameters** | Nothing shared | Shared trunk plus task heads | Source parameters reused as initialization or as frozen features |
| **Direction of benefit** | None | Mutual, all tasks | Mainly source to target |
| **Data needed at training time** | One data set per model | Data for all tasks together | Large source data, smaller target data |
| **Main risk** | Wasted data, no cross-task learning | Negative transfer, loss balancing | Domain mismatch, forgetting source knowledge when fine-tuning |

---

## Worked Example

**Problem.** Three observations $(x,y)$ are $(1,1)$, $(2,2)$, $(3,2)$. Fit the model $\hat y=b+wx$ with squared loss.

(a) Show that maximum likelihood under Gaussian noise leads to least squares.
(b) Compute the least-squares solution from the normal equations and check the residuals.
(c) Starting from $(b,w)=(0,0)$ with $L=\frac1{2n}\sum_i(b+wx_i-y_i)^2$, compute the gradient and one gradient-descent step with $\eta=0.1$.
(d) Fit ridge regression with $\lambda=1$ that penalizes the slope but not the intercept, and compare with (b).
(e) If the noise variance is $\sigma^2=0.5$, find the Gaussian prior variance $\tau^2$ that corresponds to $\lambda=1$.

**Given.** $n=3$. The design matrix has a column of ones for the intercept:

$$\mathbf{X}=\begin{bmatrix}1&1\\1&2\\1&3\end{bmatrix},\quad\mathbf{y}=\begin{bmatrix}1\\2\\2\end{bmatrix},\quad\mathbf{w}=\begin{bmatrix}b\\w\end{bmatrix}.$$

**(a) MLE equals least squares.** Assume $y_i=b+wx_i+\varepsilon_i$, $\varepsilon_i\sim\mathcal{N}(0,\sigma^2)$ i.i.d. Then $p(y_i\mid x_i)=\mathcal{N}(b+wx_i,\sigma^2)$ and

$$\ell(b,w)=\sum_i\log p(y_i\mid x_i)=-\frac n2\log(2\pi\sigma^2)-\frac{1}{2\sigma^2}\sum_i(y_i-b-wx_i)^2 .$$

The first term does not depend on $(b,w)$, so maximizing $\ell$ is the same as minimizing $\sum_i(y_i-b-wx_i)^2$, the sum of squared errors (SSE).

**(b) Normal equations.**

$$\mathbf{X}^\top\mathbf{X}=\begin{bmatrix}3&6\\6&14\end{bmatrix},\quad\mathbf{X}^\top\mathbf{y}=\begin{bmatrix}1+2+2\\1\cdot1+2\cdot2+3\cdot2\end{bmatrix}=\begin{bmatrix}5\\11\end{bmatrix}.$$

The determinant is $3\cdot14-6\cdot6=6$, so $(\mathbf{X}^\top\mathbf{X})^{-1}=\frac16\begin{bmatrix}14&-6\\-6&3\end{bmatrix}$ and

$$\hat{\mathbf{w}}=\frac16\begin{bmatrix}14\cdot5-6\cdot11\\-6\cdot5+3\cdot11\end{bmatrix}=\frac16\begin{bmatrix}4\\3\end{bmatrix}=\begin{bmatrix}2/3\\1/2\end{bmatrix}.$$

The fitted line is $\hat y=\frac23+\frac12x$. Predictions are $1.167,\ 1.667,\ 2.167$ and the residuals $r_i=y_i-\hat y_i$ are $-\frac16,\ +\frac13,\ -\frac16$. Check orthogonality to the columns of $\mathbf{X}$: $\sum_ir_i=-\frac16+\frac13-\frac16=0$ and $\sum_ix_ir_i=-\frac16+\frac23-\frac12=0$. So $\mathbf{X}^\top\mathbf{r}=\mathbf{0}$, as the projection argument predicts. SSE $=\frac1{36}+\frac19+\frac1{36}=\frac16$, MSE $=\frac1{18}\approx0.056$. Since the total sum of squares is $\sum(y_i-\bar y)^2=\frac23$ with $\bar y=\frac53$, we get $R^2=1-\frac{1/6}{2/3}=0.75$.

**(c) One gradient step.** For $L=\frac1{2n}\|\mathbf{X}\mathbf{w}-\mathbf{y}\|^2$ the gradient is $\nabla L=\frac1n\mathbf{X}^\top(\mathbf{X}\mathbf{w}-\mathbf{y})$. At $\mathbf{w}=\mathbf{0}$ the residual vector $\mathbf{X}\mathbf{w}-\mathbf{y}$ is $(-1,-2,-2)^\top$, so

$$\nabla L=\frac13\begin{bmatrix}-1-2-2\\-1-4-6\end{bmatrix}=\begin{bmatrix}-1.667\\-3.667\end{bmatrix}.$$

The update is $\begin{bmatrix}b\\w\end{bmatrix}\leftarrow\begin{bmatrix}0\\0\end{bmatrix}-0.1\begin{bmatrix}-1.667\\-3.667\end{bmatrix}=\begin{bmatrix}0.167\\0.367\end{bmatrix}$. The loss falls from $L(0,0)=\frac{1+4+4}{6}=1.5$ to $L=\frac{0.4667^2+1.1^2+0.7333^2}{6}=\frac{1.9656}{6}=0.328$. The minimum value from (b) is $\frac{1/6}{6}=0.028$, so many more steps are needed. Each step costs $O(nd)$.

**(d) Ridge with an unpenalized intercept.** Minimize $J=\sum_i(b+wx_i-y_i)^2+\lambda w^2$.

- $\dfrac{\partial J}{\partial b}=2\sum_i(b+wx_i-y_i)=0\Rightarrow b=\bar y-w\bar x$, with $\bar x=2$, $\bar y=\frac53$.
- Substituting $b$ into $\dfrac{\partial J}{\partial w}=2\sum_ix_i(b+wx_i-y_i)+2\lambda w=0$ gives $w\,(S_{xx}+\lambda)=S_{xy}$, where $S_{xx}=\sum(x_i-\bar x)^2$ and $S_{xy}=\sum(x_i-\bar x)(y_i-\bar y)$.
- Here $S_{xx}=1+0+1=2$ and $S_{xy}=(-1)(-\frac23)+0+(1)(\frac13)=1$. Hence $w=\dfrac{S_{xy}}{S_{xx}+\lambda}=\dfrac{1}{2+1}=\dfrac13$ and $b=\frac53-\frac13\cdot2=1$.

*Cross-check in matrix form:* $(\mathbf{X}^\top\mathbf{X}+\lambda\operatorname{diag}(0,1))\mathbf{w}=\mathbf{X}^\top\mathbf{y}$ is $\begin{bmatrix}3&6\\6&15\end{bmatrix}\mathbf{w}=\begin{bmatrix}5\\11\end{bmatrix}$, whose solution is $(1,\frac13)$.

| Quantity | OLS (b) | Ridge $\lambda=1$ (d) |
|:--|:--|:--|
| Intercept $b$ | 0.667 | 1.000 |
| Slope $w$ | 0.500 | 0.333 |
| Predictions at $x=1,2,3$ | 1.167, 1.667, 2.167 | 1.333, 1.667, 2.000 |
| Training SSE | 0.167 | 0.222 |
| Penalized objective $\text{SSE}+\lambda w^2$ | 0.417 | 0.333 |

Ridge has a **higher training error** but a **lower penalized objective**, because it trades a little fit for a smaller slope. The slope shrinks by the factor $S_{xx}/(S_{xx}+\lambda)=\frac23$, and $\frac23\times0.5=\frac13$.

**(e) Bayesian reading.** From the MAP derivation, $\lambda=\sigma^2/\tau^2$, so $\tau^2=\sigma^2/\lambda=0.5/1=0.5$. Choosing $\lambda=1$ is the same as believing, before seeing data, that the slope is $\mathcal{N}(0,0.5)$.

**Result.** The least-squares line is $\hat y=\frac23+\frac12x$, one GD step reduces the loss from $1.5$ to $0.328$, and ridge produces the flatter line $\hat y=1+\frac13x$.

```python
import numpy as np

X = np.array([[1, 1], [1, 2], [1, 3]], float)
y = np.array([1, 2, 2], float)
w_ols = np.linalg.solve(X.T @ X, X.T @ y)
D = np.diag([0.0, 1.0])                  # do not penalize intercept
w_rdg = np.linalg.solve(X.T @ X + 1.0 * D, X.T @ y)
print(w_ols)    # [0.66666667 0.5       ]
print(w_rdg)    # [1.         0.33333333]
```

---

## Common Mistakes

> **Watch Out:** The likelihood $p(\mathcal{D}\mid\theta)$ is *not* the probability of the parameter. It is a function of $\theta$ for fixed data and does not integrate to 1 over $\theta$. The quantity $p(\theta\mid\mathcal{D})$ is the posterior and needs a prior. Also, the Gaussian MLE variance divides by $n$, whereas the unbiased sample variance divides by $n-1$. Using the wrong one in a numerical answer loses marks.

> **Watch Out:** Ridge never sets weights *exactly* to zero (it shrinks them by $1/(1+\lambda)$ in the orthonormal case), only lasso does. In practice, do not penalize the intercept and standardize the features first, otherwise the penalty depends on the arbitrary units of each feature. Likewise, $\nabla(\mathbf{w}^\top\mathbf{A}\mathbf{w})=2\mathbf{A}\mathbf{w}$ holds only for symmetric $\mathbf{A}$.

> **Watch Out:** Multi-task learning is not the same as transfer learning, and more tasks do not automatically help. MTL trains tasks jointly with shared parameters and a combined loss, transfer learning reuses a model trained earlier on a source task. Unrelated or conflicting tasks cause negative transfer, so the tasks must plausibly share structure.

---

## Solved Practice Questions

**Question 1 (probability, numerical).** (a) A disease has prevalence $1\%$. A test has sensitivity $P(+\mid D)=0.90$ and false-positive rate $P(+\mid\neg D)=0.05$. Find $P(D\mid+)$. (b) For random variables with $\operatorname{Var}(X)=4$, $\operatorname{Var}(Y)=9$, $\operatorname{Cov}(X,Y)=1$, find $\operatorname{Var}(2X-3Y+1)$ and the correlation.

*Solution.* (a) By Bayes' rule,

$$P(D\mid+)=\frac{P(+\mid D)P(D)}{P(+\mid D)P(D)+P(+\mid\neg D)P(\neg D)}=\frac{0.90\cdot0.01}{0.90\cdot0.01+0.05\cdot0.99}=\frac{0.009}{0.0585}\approx0.154 .$$

Even after a positive test the probability of disease is only about $15\%$, because the low prior (base rate) means most positives are false alarms.

(b) Using $\operatorname{Var}(aX+bY+c)=a^2\operatorname{Var}(X)+b^2\operatorname{Var}(Y)+2ab\operatorname{Cov}(X,Y)$ with $a=2$, $b=-3$ (the constant $c$ does not change the variance): $4\cdot4+9\cdot9+2\cdot2\cdot(-3)\cdot1=16+81-12=85$. The correlation is $\rho=\dfrac{1}{\sqrt4\sqrt9}=\dfrac16\approx0.167$.

**Question 2 (calculus and numerical stability).** For logits $\mathbf{z}\in\mathbb{R}^K$, $p_k=e^{z_k}/\sum_je^{z_j}$ and loss $L=-\sum_ky_k\log p_k$ with a one-hot target $\mathbf{y}$, show that $\partial L/\partial z_i=p_i-y_i$. Evaluate it for $\mathbf{z}=(2,1,0)$ with the true class $0$, and then compute the loss for $\mathbf{z}=(1000,1001,1002)$ with true class $2$.

*Solution.* Since $\log p_k=z_k-\log\sum_je^{z_j}$ and $\sum_ky_k=1$,

$$L=-\sum_ky_kz_k+\log\sum_je^{z_j}\;\Rightarrow\;\frac{\partial L}{\partial z_i}=-y_i+\frac{e^{z_i}}{\sum_je^{z_j}}=p_i-y_i .$$

For $\mathbf{z}=(2,1,0)$: $e^2=7.389$, $e^1=2.718$, $e^0=1$, sum $=11.107$, so $\mathbf{p}=(0.6652,\,0.2447,\,0.0900)$. With $\mathbf{y}=(1,0,0)$ the gradient is $(-0.3348,\,0.2447,\,0.0900)$, which sums to $0$, and the loss is $-\ln0.6652=0.4076$.

For $\mathbf{z}=(1000,1001,1002)$ direct exponentiation overflows. Using $m=1002$: $\operatorname{LSE}=1002+\ln(e^{-2}+e^{-1}+1)=1002+\ln1.5032=1002.4076$. The loss for class 2 is $\operatorname{LSE}-z_2=0.4076$, identical to the shifted logits $(0,1,2)$, which confirms that softmax is shift-invariant.

**Question 3 (multi-task learning).** A shared encoder with parameters $\theta$ feeds two task heads. At the current point $\nabla_\theta L_1=\mathbf{g}_1=(2,0)$ and $\nabla_\theta L_2=\mathbf{g}_2=(-1,4)$, and the joint loss is $L=L_1+0.5L_2$. (a) Compute $\nabla_\theta L$ and one update with $\eta=0.1$. (b) Compute the cosine between $\mathbf{g}_1$ and $\mathbf{g}_2$ and interpret it. (c) Classify each scenario: (i) one network with a pneumonia head and an effusion head trained on the same X-rays; (ii) pre-train on a large photo collection then fine-tune on X-rays; (iii) group 50,000 unlabelled images by appearance.

*Solution.* (a) $\nabla_\theta L=\mathbf{g}_1+0.5\mathbf{g}_2=(2-0.5,\;0+2)=(1.5,\,2)$ and $\theta\leftarrow\theta-0.1(1.5,2)=\theta-(0.15,\,0.20)$.

(b) $\cos=\dfrac{\mathbf{g}_1^\top\mathbf{g}_2}{\|\mathbf{g}_1\|\|\mathbf{g}_2\|}=\dfrac{-2}{2\sqrt{17}}\approx-0.243$. The slightly negative value means the tasks pull the shared parameters in mildly opposing directions. To first order the change in task $k$'s loss is $-\eta\,\mathbf{g}_k^\top\nabla L$: $\Delta L_1=-0.1\cdot3.0=-0.30$ and $\Delta L_2=-0.1\cdot6.5=-0.65$, so both tasks still improve here. With a weight $\lambda_2$ on task 2, task 2 improves only if $-2+17\lambda_2>0$, i.e. $\lambda_2>2/17\approx0.118$, which shows how task weights control conflicts.

(c) (i) is **multi-task learning** (shared trunk, two heads, joint training). (ii) is **transfer learning** (sequential, source then target). (iii) is **unsupervised learning** (clustering without labels).

---

## Unsolved Practice Set

**Question 1.** Let $n$ independent observations fall into $K$ categories with counts $n_1,\dots,n_K$ ($\sum_kn_k=n$), modelled by a categorical distribution with parameters $\pi_1,\dots,\pi_K$ satisfying $\sum_k\pi_k=1$ and $\pi_k\ge0$. Derive the maximum likelihood estimate of $\pi_k$ using the method of Lagrange multipliers. Evaluate it for $(n_1,n_2,n_3)=(30,50,20)$.

**Question 2.** Consider $f(\mathbf{w})=\tfrac12\mathbf{w}^\top\mathbf{A}\mathbf{w}-\mathbf{b}^\top\mathbf{w}$ with $\mathbf{A}=\begin{bmatrix}3&1\\1&3\end{bmatrix}$ and $\mathbf{b}=\begin{bmatrix}4\\0\end{bmatrix}$. (a) Find the minimizer and the minimum value. (b) Find the eigenvalues of $\mathbf{A}$ and decide whether $f$ is convex. (c) Compute the condition number. (d) Determine the range of learning rates for which gradient descent converges, the best learning rate, and the resulting error contraction factor per step. (e) Starting from $\mathbf{w}_0=\mathbf{0}$ with $\eta=0.25$, perform two gradient-descent steps and report $f(\mathbf{w}_1)$ and $f(\mathbf{w}_2)$.

**Question 3.** A company wants one model that predicts both the sentiment (3 classes, 40,000 labelled reviews) and the topic (10 classes, only 2,000 labelled reviews) of a product review. (a) Describe a hard-parameter-sharing architecture and write the joint training objective with task weights. (b) Explain two ways in which this design could improve the topic classifier and two ways in which it could harm one of the tasks. (c) Contrast this approach with training two independent models and with pre-training on sentiment then fine-tuning on topic. (d) State how you would evaluate whether multi-task learning actually helped.

---

## One-Page Revision Sheet

### Linear algebra

| Item | Key fact |
|:--|:--|
| Shapes | $\mathbf{X}\in\mathbb{R}^{n\times d}$ rows are examples. $(\mathbf{AB})^\top=\mathbf{B}^\top\mathbf{A}^\top$. Matrix product not commutative, cost $O(mnp)$ |
| Inner product | $\mathbf{x}^\top\mathbf{y}=\|\mathbf{x}\|\|\mathbf{y}\|\cos\theta$. Cosine similarity in $[-1,1]$ (Cauchy–Schwarz) |
| Norms | $\ell_2$: $\sqrt{\sum x_i^2}$. $\ell_1$: $\sum\lvert x_i\rvert$. $\ell_\infty$: $\max\lvert x_i\rvert$. Frobenius for matrices |
| PSD | $\mathbf{x}^\top\mathbf{A}\mathbf{x}\ge0$, all $\lambda_i\ge0$. Covariance and convex Hessians are PSD |
| Condition number | $\kappa=\sigma_{\max}/\sigma_{\min}$. $\kappa(\mathbf{X}^\top\mathbf{X})=\kappa(\mathbf{X})^2$ |

### Probability

| Item | Key fact |
|:--|:--|
| Rules | Sum, product, Bayes: posterior $\propto$ likelihood $\times$ prior. Chain rule $p(x_{1:n})=\prod_tp(x_t\mid x_{<t})$ |
| Moments | $\operatorname{Var}(X)=\mathbb{E}[X^2]-\mu^2$. $\operatorname{Var}(aX+bY)=a^2\operatorname{Var}X+b^2\operatorname{Var}Y+2ab\operatorname{Cov}$. Uncorrelated does not imply independent |
| MLE | $\hat\theta=\arg\max\sum\log p(x_i\mid\theta)$. Bernoulli $\hat\theta=n_1/n$. Gaussian $\hat\mu=\bar x$, $\hat\sigma^2=\frac1n\sum(x_i-\bar x)^2$ |
| Noise to loss | Gaussian $\to$ MSE. Laplace $\to$ MAE. Bernoulli/Categorical $\to$ cross-entropy |
| MAP | NLL $-\log$ prior. Gaussian prior $\to$ ridge with $\lambda=\sigma^2/\tau^2$. Laplace prior $\to$ lasso |

### Calculus and optimization

| Item | Key fact |
|:--|:--|
| Gradient | Steepest ascent direction. $D_{\mathbf{u}}f=\nabla f^\top\mathbf{u}$. Jacobian $m\times n$, Hessian symmetric $d\times d$ |
| Chain rule | Jacobians multiply. Backprop = chain rule from the loss backwards |
| Identities | $\nabla\mathbf{a}^\top\mathbf{w}=\mathbf{a}$. $\nabla\mathbf{w}^\top\mathbf{A}\mathbf{w}=(\mathbf{A}+\mathbf{A}^\top)\mathbf{w}$. $\nabla\|\mathbf{X}\mathbf{w}-\mathbf{y}\|^2=2\mathbf{X}^\top(\mathbf{X}\mathbf{w}-\mathbf{y})$. $\sigma'=\sigma(1-\sigma)$ |
| Normal equations | $\mathbf{X}^\top\mathbf{X}\mathbf{w}=\mathbf{X}^\top\mathbf{y}$. Ridge: $(\mathbf{X}^\top\mathbf{X}+\lambda\mathbf{I})^{-1}\mathbf{X}^\top\mathbf{y}$ |
| GD | $\mathbf{w}\leftarrow\mathbf{w}-\eta\nabla J$. On a quadratic converges iff $0<\eta<2/\lambda_{\max}$. Best factor $(\kappa-1)/(\kappa+1)$ |
| Convexity | Hessian PSD $\iff$ convex. Local minimum = global minimum. Least squares and logistic regression convex, deep nets not |
| Regularizers | Ridge shrinks by $1/(1+\lambda)$. Lasso soft-thresholds at $\lambda/2$ and gives sparsity |
| KKT | Stationarity, primal feasibility, $\mu\ge0$, complementary slackness $\mu g=0$ |

### Numerics and high dimensions

- Stable softmax and log-sum-exp: subtract $m=\max_jz_j$ first. Use log-probabilities, avoid products of probabilities.
- Prefer QR/SVD (`lstsq`) over inverting $\mathbf{X}^\top\mathbf{X}$. Standardize features to improve conditioning.
- Curse of dimensionality: boundary volume fraction $1-(1-2\varepsilon)^d$, distance concentration, $10^d$ grid cells, $d>n$ makes $\mathbf{X}^\top\mathbf{X}$ singular.

### Learning paradigms

| Paradigm | Data | Objective | Remember |
|:--|:--|:--|:--|
| Supervised | $(\mathbf{x},y)$ | Minimize prediction loss (ERM) | Regression vs classification, needs labels |
| Unsupervised | $\mathbf{x}$ only | Structure: clusters, density, representation | No ground truth, hard to validate |
| Multi-task | Several related labelled tasks | $\sum_k\lambda_kL_k$ with shared $\theta$ | Encoder gets summed gradients, risk of negative transfer |

**Decision rules.** No labels $\to$ unsupervised. Labels for one task $\to$ supervised. Several related tasks trained at once $\to$ multi-task (sequential reuse of a trained model is transfer learning). Large $d$ or small $n$ $\to$ regularize and reduce dimension. Need sparsity $\to$ $\ell_1$. Need smooth shrinkage or a well-conditioned solve $\to$ $\ell_2$.
