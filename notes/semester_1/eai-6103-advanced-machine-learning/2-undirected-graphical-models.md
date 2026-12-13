# Undirected Graphical Models

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** Imagine a group of friends where each pair that knows each other nudges one another's opinion, but nobody "causes" anybody else. We draw people as dots and friendships as lines, and give every small group a **compatibility score** that is high when their opinions agree. Multiplying all the local scores gives a global score for any combination of opinions, and dividing by the total over all combinations turns scores into probabilities. A **Conditional Random Field (CRF)** uses exactly this idea to label the words of a sentence: the label of each word is influenced by the words around it and by the neighbouring labels.

**Notation.** $\mathbf{x}$ is the observed input, $\mathbf{y}=(y_1,\dots,y_T)$ is the output label sequence, $K$ is the number of possible labels per position, $T$ is the sequence length. Parts marked *(Supplementary)* are supporting context beyond the listed syllabus bullets.

---

## 2.1 Graphical-Model Foundations

### 2.1.1 Variables as nodes, dependencies as edges

A **probabilistic graphical model** uses a graph to describe the structure of a joint probability distribution $p(x_1,\dots,x_n)$. Each **node** is a random variable and each **edge** is a direct dependency.

*Why we need structure.* A full joint table over $n$ variables with $K$ states each has $K^n-1$ free parameters, impossible to store or learn for even moderate $n$. If the variables interact only locally, the joint distribution can be written as a product of small local functions, and the graph tells us which variables belong together in each function.

An **undirected graphical model**, also called a **Markov random field (MRF)** or **Markov network**, uses an undirected graph $G=(V,E)$ with one node per random variable. An edge $(u,v)\in E$ means the two variables interact directly, with no notion of "cause" or direction.

| Aspect | Directed (Bayesian network) | Undirected (Markov network) |
|:--|:--|:--|
| Graph | Directed acyclic graph | Undirected graph, cycles allowed |
| Edge meaning | "Parent influences child" | Symmetric dependency |
| Factors | Conditional probabilities $p(x_i\mid\text{parents}_i)$, already normalized | Non-negative potentials $\psi_C$ on cliques, not normalized |
| Joint distribution | $\prod_ip(x_i\mid\text{pa}_i)$ | $\frac1Z\prod_C\psi_C(\mathbf{x}_C)$ |
| Normalization | Automatic ($Z=1$) | Needs the partition function $Z$ |
| Independence test | d-separation | Graph separation |
| Natural for | Causal or generative stories (HMM, naive Bayes) | Symmetric interactions (images, spatial data, CRFs) |

Neither class is strictly more expressive. For example, the 4-cycle $1-2-3-4-1$ encodes $1\perp3\mid\{2,4\}$ and $2\perp4\mid\{1,3\}$, which no directed acyclic graph can encode exactly *(Supplementary)*.

### 2.1.2 Cliques and potential functions

- A **clique** is a set of nodes in which every pair is joined by an edge.
- A **maximal clique** is a clique that cannot be enlarged by adding any other node.
- A **potential function** (or factor) $\psi_C(\mathbf{x}_C)\ge0$ assigns a non-negative "compatibility score" to every joint setting of the variables in clique $C$. Potentials are **not probabilities**: they need not sum to one and are only meaningful relative to one another.

```mermaid
graph LR
    A((A)) --- B((B))
    A --- C((C))
    B --- C
    B --- D((D))
    C --- D
    D --- E((E))
```

*Figure 1. An undirected graph on five variables.*

In Figure 1 the cliques of size 3 are $\{A,B,C\}$ and $\{B,C,D\}$, and $\{D,E\}$ is a clique of size 2. The **maximal cliques** are exactly these three sets. For example $\{A,B\}$ is a clique but is not maximal, because $C$ can be added.

### 2.1.3 Factorization of the joint distribution

Let $\mathcal{C}$ be the set of maximal cliques. An undirected model defines

$$p(\mathbf{x})=\frac1Z\prod_{C\in\mathcal{C}}\psi_C(\mathbf{x}_C),\qquad Z=\sum_{\mathbf{x}}\prod_{C\in\mathcal{C}}\psi_C(\mathbf{x}_C),$$

where $\mathbf{x}_C$ are the variables in clique $C$ and $Z$ is the **partition function** that normalizes the product so that $\sum_{\mathbf{x}}p(\mathbf{x})=1$ (an integral for continuous variables).

For Figure 1:

$$p(a,b,c,d,e)=\frac1Z\,\psi_1(a,b,c)\,\psi_2(b,c,d)\,\psi_3(d,e).$$

For binary variables the three tables have $8+8+4=20$ entries, compared with $2^5-1=31$ free parameters in a full table. The saving grows exponentially with the number of variables.

**Energy (Gibbs) form.** Writing $\psi_C=\exp(-E_C)$ with an **energy** $E_C$ gives

$$p(\mathbf{x})=\frac1Z\exp\Big(-\sum_CE_C(\mathbf{x}_C)\Big).$$

Low total energy means high probability. If every energy is a weighted sum of features, $E_C=-\sum_k\lambda_kf_k(\mathbf{x}_C)$, the model is **log-linear**, and this is the form used by CRFs. *(Supplementary)* The **Ising model** is the pairwise log-linear model $p(\mathbf{x})\propto\exp\big(\sum_i\theta_ix_i+\sum_{(i,j)\in E}\theta_{ij}x_ix_j\big)$.

**Why $Z$ matters.** $Z$ sums over all $K^n$ configurations, so it is exponentially expensive to compute naively. It is needed for exact probabilities and for training, which is why efficient algorithms on chains and trees (Section 2.2) are important. Maximizing over $\mathbf{x}$ does *not* need $Z$, because dividing every score by the same constant does not change which score is largest.

**Hammersley–Clifford theorem.** For a strictly positive distribution ($p(\mathbf{x})>0$ everywhere), $p$ satisfies the Markov properties of the graph $G$ if and only if it factorizes over the cliques of $G$. So "factorizes over cliques" and "obeys the independence statements of the graph" are two views of the same family of distributions.

### 2.1.4 Conditional independence and separation

Two variables are **conditionally independent** given $S$, written $X_A\perp X_B\mid X_S$, if $p(x_A,x_B\mid x_S)=p(x_A\mid x_S)\,p(x_B\mid x_S)$.

**Separation.** A set $S$ **separates** $A$ from $B$ if every path from a node in $A$ to a node in $B$ passes through a node in $S$.

**Markov properties.**

| Property | Statement |
|:--|:--|
| **Global** | If $S$ separates $A$ from $B$, then $X_A\perp X_B\mid X_S$ |
| **Local** | $X_v\perp X_{V\setminus(\{v\}\cup N(v))}\mid X_{N(v)}$, where $N(v)$ is the set of neighbours of $v$ (the **Markov blanket**) |
| **Pairwise** | If $u,v$ are *not* adjacent, $X_u\perp X_v\mid X_{\text{all other nodes}}$ |

Global implies local implies pairwise, and for strictly positive distributions all three are equivalent.

*Why clique factorization implies separation.* Suppose $S$ separates $A$ from $B$. Let $A^*$ be the set of nodes reachable from $A$ without passing through $S$, and let $B^*=V\setminus(A^*\cup S)$, so $B\subseteq B^*$. No edge joins $A^*$ and $B^*$ (otherwise a node of $B^*$ would be reachable from $A$ avoiding $S$), hence no clique contains nodes from both. Every clique therefore lies entirely inside $A^*\cup S$ or inside $B^*\cup S$, and the product splits:

$$p(\mathbf{x})=\frac1Z\,g\big(\mathbf{x}_{A^*},\mathbf{x}_S\big)\,h\big(\mathbf{x}_{B^*},\mathbf{x}_S\big).$$

For fixed $\mathbf{x}_S$ this is a product of a function of $\mathbf{x}_{A^*}$ and a function of $\mathbf{x}_{B^*}$, which is exactly conditional independence of $A^*$ and $B^*$ given $S$.

*Reading Figure 1.* The Markov blanket of $D$ is $\{B,C,E\}$. The set $\{B,C\}$ separates $A$ from $\{D,E\}$, so $A\perp\{D,E\}\mid\{B,C\}$. The single node $D$ separates $\{A,B,C\}$ from $E$.

**A small complete example.** Three binary variables on the chain $X_1-X_2-X_3$ with the same potential on both edges, $\psi(0,0)=\psi(1,1)=3$ and $\psi(0,1)=\psi(1,0)=1$ (neighbours prefer to agree). The maximal cliques are the two edges, so $p(x_1,x_2,x_3)=\frac1Z\psi(x_1,x_2)\psi(x_2,x_3)$.

- Partition function: for $x_2=0$ the sum over $x_1,x_3$ is $(3+1)(3+1)=16$, and for $x_2=1$ it is $(1+3)(1+3)=16$, so $Z=32$.
- For example $p(0,0,0)=\frac{3\cdot3}{32}=0.281$ and $p(0,1,0)=\frac{1\cdot1}{32}=0.031$.
- Conditional independence: given $x_2=0$, $p(x_1,x_3\mid x_2=0)=\dfrac{\psi(x_1,0)\psi(0,x_3)}{16}=\dfrac{\psi(x_1,0)}{4}\cdot\dfrac{\psi(0,x_3)}{4}$, a product, so $X_1\perp X_3\mid X_2$ (the middle node separates the ends).
- *Marginally* $X_1$ and $X_3$ are **dependent**: $p(x_1=0,x_3=0)=\frac{9+1}{32}=0.3125$, whereas $p(x_1=0)\,p(x_3=0)=0.5\cdot0.5=0.25$. Influence travels along the path, and conditioning on the middle node blocks it.

### 2.1.5 Inference and complexity overview

| Task | Naive cost | On a chain or tree |
|:--|:--|:--|
| Partition function $Z$ | $O(K^n)$ | $O(nK^2)$ by dynamic programming |
| Marginal $p(x_i)$ | $O(K^n)$ | $O(nK^2)$ |
| Most probable configuration (MAP) | $O(K^n)$ | $O(nK^2)$ |
| Graphs with loops | – | Exact inference cost grows exponentially with the treewidth; approximate methods (loopy belief propagation, sampling) are used *(Supplementary)* |

---

## 2.2 Conditional Random Fields (CRFs)

### 2.2.1 Motivation: conditional rather than generative modelling

In **sequence labelling** we observe a sequence $\mathbf{x}=(x_1,\dots,x_T)$, for example the words of a sentence, and want the label sequence $\mathbf{y}=(y_1,\dots,y_T)$, for example the part-of-speech tags. This is **structured prediction**: the output is a whole structure with $K^T$ possible values and the labels depend on each other.

A **generative** model such as a Hidden Markov Model (HMM) models the joint $p(\mathbf{x},\mathbf{y})$. To do this it must also model how the inputs are generated, which forces simplifying assumptions: each word depends only on its own label, so rich overlapping features of the word (capitalization, suffix, neighbouring words, dictionary membership) cannot be used without modelling their correlations.

A **discriminative** model models only $p(\mathbf{y}\mid\mathbf{x})$. Since $\mathbf{x}$ is always given at prediction time, we do not model it at all, and any feature of any part of $\mathbf{x}$ may be used freely. A **Conditional Random Field** is an undirected graphical model over the labels $\mathbf{y}$ whose potentials may depend on the whole observed input $\mathbf{x}$:

$$p(\mathbf{y}\mid\mathbf{x})=\frac{1}{Z(\mathbf{x})}\prod_{C}\psi_C(\mathbf{y}_C,\mathbf{x}),\qquad Z(\mathbf{x})=\sum_{\mathbf{y}'}\prod_C\psi_C(\mathbf{y}'_C,\mathbf{x}).$$

Note that the partition function now depends on $\mathbf{x}$, so it must be recomputed for every input sequence.

### 2.2.2 Linear-chain CRF

The most common CRF has one label node per position, connected in a chain. Let $y_0=\text{START}$. Then

$$p(\mathbf{y}\mid\mathbf{x})=\frac{1}{Z(\mathbf{x})}\exp\Bigg(\sum_{t=1}^{T}\sum_{k=1}^{F}\lambda_kf_k(y_{t-1},y_t,\mathbf{x},t)\Bigg),$$

where $f_k$ are **feature functions** (usually 0/1 indicators), $\lambda_k$ are real-valued **weights** to be learned, and $F$ is the number of features. The normalizer is

$$Z(\mathbf{x})=\sum_{\mathbf{y}'\in\{1..K\}^T}\exp\Bigg(\sum_{t=1}^{T}\sum_{k=1}^{F}\lambda_kf_k(y'_{t-1},y'_t,\mathbf{x},t)\Bigg).$$

```mermaid
flowchart LR
    X["Observed input x = (x1, ..., xT)<br/>conditioned on, never modelled"]
    Y1(("y1")) --- Y2(("y2")) --- Y3(("y3")) --- D["..."] --- YT(("yT"))
    X -.- Y1
    X -.- Y2
    X -.- Y3
    X -.- YT
```

*Figure 2. Linear-chain CRF. Solid edges are label-to-label dependencies (transitions). Dotted edges show that each label may look at the whole input.*

Figure 2 shows the structure. The maximal cliques over the labels are the neighbouring pairs $(y_{t-1},y_t)$, so the potential at position $t$ is

$$\psi_t(y_{t-1},y_t,\mathbf{x})=\exp\Big(\sum_k\lambda_kf_k(y_{t-1},y_t,\mathbf{x},t)\Big).$$

**Two kinds of features.**

| Feature type | Form | Role | Example |
|:--|:--|:--|:--|
| **State (observation)** | $f(y_t,\mathbf{x},t)$ | Links the current label to properties of the input around position $t$ | $\mathbb{1}[x_t\text{ is capitalized and }y_t=\text{PER}]$ |
| **Transition** | $f(y_{t-1},y_t)$ | Scores a pair of neighbouring labels | $\mathbb{1}[y_{t-1}=\text{B-PER},\,y_t=\text{I-PER}]$ |

A convenient parameterization separates the two: $\text{score}(\mathbf{y},\mathbf{x})=\sum_t\big[A_{y_{t-1},y_t}+\mathbf{w}_{y_t}^\top\boldsymbol\phi(\mathbf{x},t)\big]$, where $A\in\mathbb{R}^{K\times K}$ is a transition score matrix, $\boldsymbol\phi(\mathbf{x},t)$ is a feature vector describing position $t$, and $\mathbf{w}_y$ is the weight vector of label $y$. Then $p(\mathbf{y}\mid\mathbf{x})=\exp(\text{score}(\mathbf{y},\mathbf{x}))/Z(\mathbf{x})$.

**Matrix form.** Define the $K\times K$ matrix $M_t(i,j)=\psi_t(i,j,\mathbf{x})$. The unnormalized probability of $\mathbf{y}$ is $\prod_tM_t(y_{t-1},y_t)$, and summing over all $\mathbf{y}$ is a product of matrices:

$$Z(\mathbf{x})=\mathbf{e}_{\text{START}}^\top M_1M_2\cdots M_T\,\mathbf{1},$$

where $\mathbf{e}_{\text{START}}$ selects the start row and $\mathbf{1}$ is a vector of ones. This is the origin of the dynamic-programming recursion below, and it costs $O(TK^2)$ instead of $O(K^T)$.

### 2.2.3 Inference

**Forward algorithm (computes $Z(\mathbf{x})$).** Let $\alpha_t(j)$ be the total unnormalized weight of all label prefixes $y_1..y_t$ that end in $y_t=j$.

$$\alpha_1(j)=M_1(\text{START},j),\qquad\alpha_t(j)=\sum_{i=1}^{K}\alpha_{t-1}(i)\,M_t(i,j),\qquad Z(\mathbf{x})=\sum_j\alpha_T(j).$$

**Backward algorithm.** Let $\beta_t(i)$ be the total weight of all suffixes $y_{t+1}..y_T$ given $y_t=i$.

$$\beta_T(i)=1,\qquad\beta_t(i)=\sum_{j=1}^{K}M_{t+1}(i,j)\,\beta_{t+1}(j).$$

**Marginals.** Combining prefix and suffix gives

$$p(y_t=j\mid\mathbf{x})=\frac{\alpha_t(j)\,\beta_t(j)}{Z(\mathbf{x})},\qquad p(y_{t-1}=i,y_t=j\mid\mathbf{x})=\frac{\alpha_{t-1}(i)\,M_t(i,j)\,\beta_t(j)}{Z(\mathbf{x})}.$$

**Viterbi decoding (most probable sequence).** To find $\hat{\mathbf{y}}=\arg\max_{\mathbf{y}}p(\mathbf{y}\mid\mathbf{x})$ replace the sum by a maximum. $Z(\mathbf{x})$ is not needed, because it is the same for every $\mathbf{y}$.

$$\delta_1(j)=M_1(\text{START},j),\qquad\delta_t(j)=\max_i\delta_{t-1}(i)\,M_t(i,j),\qquad\text{back}_t(j)=\arg\max_i\delta_{t-1}(i)\,M_t(i,j).$$

```text
VITERBI(x):                          # time O(T K^2), space O(T K)
    delta[1][j] <- M_1(START, j)                 for every tag j
    for t = 2 .. T:
        for every tag j:
            delta[t][j] <- max_i  delta[t-1][i] * M_t(i, j)
            back[t][j]  <- argmax_i delta[t-1][i] * M_t(i, j)
    y[T] <- argmax_j delta[T][j]
    for t = T-1 down to 1:
        y[t] <- back[t+1][ y[t+1] ]
    return y
```

| Algorithm | Computes | Time | Space |
|:--|:--|:--|:--|
| Brute force enumeration | $Z$, MAP | $O(T\,K^T)$ | $O(T)$ |
| Forward | $Z(\mathbf{x})$ | $O(TK^2)$ | $O(TK)$ |
| Forward–backward | All marginals | $O(TK^2)$ | $O(TK)$ |
| Viterbi | MAP sequence | $O(TK^2)$ | $O(TK)$ |

In practice products of many potentials underflow, so implementations work in log space with the log-sum-exp trick from Module 1 (or rescale each $\alpha_t$).

### 2.2.4 Parameter learning

**Objective.** Given training pairs $\{(\mathbf{x}^{(n)},\mathbf{y}^{(n)})\}_{n=1}^N$, maximize the regularized **conditional log-likelihood**

$$\ell(\boldsymbol\lambda)=\sum_{n=1}^{N}\Big[\sum_k\lambda_kF_k\big(\mathbf{y}^{(n)},\mathbf{x}^{(n)}\big)-\log Z\big(\mathbf{x}^{(n)}\big)\Big]-\sum_k\frac{\lambda_k^2}{2\sigma^2},$$

where $F_k(\mathbf{y},\mathbf{x})=\sum_tf_k(y_{t-1},y_t,\mathbf{x},t)$ is the **total count** of feature $k$ in the sequence. The last term is an $L_2$ penalty, equivalently a zero-mean Gaussian prior on the weights with variance $\sigma^2$ (MAP estimation, Module 1). Regularization is important because there are often millions of sparse features.

**Gradient (derivation).** Since $Z(\mathbf{x})=\sum_{\mathbf{y}'}\exp\big(\sum_k\lambda_kF_k(\mathbf{y}',\mathbf{x})\big)$,

$$\frac{\partial\log Z(\mathbf{x})}{\partial\lambda_k}=\frac{1}{Z(\mathbf{x})}\sum_{\mathbf{y}'}F_k(\mathbf{y}',\mathbf{x})\exp\Big(\sum_l\lambda_lF_l(\mathbf{y}',\mathbf{x})\Big)=\sum_{\mathbf{y}'}p(\mathbf{y}'\mid\mathbf{x})F_k(\mathbf{y}',\mathbf{x})=\mathbb{E}_{p(\mathbf{y}\mid\mathbf{x})}[F_k].$$

Therefore

$$\boxed{\frac{\partial\ell}{\partial\lambda_k}=\sum_{n=1}^{N}\Big(F_k\big(\mathbf{y}^{(n)},\mathbf{x}^{(n)}\big)-\mathbb{E}_{p(\mathbf{y}\mid\mathbf{x}^{(n)})}[F_k]\Big)-\frac{\lambda_k}{\sigma^2}}$$

**Interpretation:** observed feature counts minus expected feature counts under the current model. At the optimum (ignoring the penalty) the model's expected counts equal the observed counts, a form of **moment matching**. The expectation is computed from the forward–backward marginals:

$$\mathbb{E}[F_k]=\sum_{t=1}^{T}\sum_{i,j}p(y_{t-1}=i,y_t=j\mid\mathbf{x})\,f_k(i,j,\mathbf{x},t).$$

**Concavity.** Differentiating the gradient once more gives the Hessian $-\operatorname{Cov}_{p(\mathbf{y}\mid\mathbf{x})}[F_k,F_l]$ (plus the penalty term), a negative semi-definite matrix, so $\ell$ is **concave**. As in Module 1, convexity means any local optimum is global, and gradient-based methods (L-BFGS, SGD) converge to it.

```text
TRAIN-CRF(data, sigma):                 # maximise concave l(lambda)
    lambda <- 0
    repeat until gradient is small (e.g. with L-BFGS):
        grad <- - lambda / sigma^2
        for each training pair (x, y):
            run forward-backward on x          # O(T K^2)
            grad += F(y, x) - E[F]             # observed - expected
        lambda <- lambda + step * grad
    return lambda
```

Cost per pass over the data: $O(NTK^2)$ for the forward–backward recursions plus the cost of evaluating features. Every iteration repeats inference, so CRF training is much slower than HMM training.

### 2.2.5 CRF versus HMM versus independent classifiers

**HMM as a special case.** An HMM has $p(\mathbf{x},\mathbf{y})=\prod_tp(y_t\mid y_{t-1})\,p(x_t\mid y_t)$. By Bayes' rule

$$p(\mathbf{y}\mid\mathbf{x})=\frac{p(\mathbf{x},\mathbf{y})}{\sum_{\mathbf{y}'}p(\mathbf{x},\mathbf{y}')}=\frac{\exp\Big(\sum_t\big[\log p(y_t\mid y_{t-1})+\log p(x_t\mid y_t)\big]\Big)}{Z(\mathbf{x})},$$

which is a linear-chain CRF whose transition weights are $\log p(y_t\mid y_{t-1})$ and whose observation weights are $\log p(x_t\mid y_t)$, and with $Z(\mathbf{x})=p(\mathbf{x})$. The CRF removes the requirement that these weights be log-probabilities and allows many more kinds of features.

**Independent classifier as a special case.** A classifier that labels every token on its own uses $p(\mathbf{y}\mid\mathbf{x})=\prod_tp(y_t\mid\mathbf{x},t)$. This is a CRF with all transition weights set to zero, so that $Z(\mathbf{x})$ factorizes over positions. It cannot prevent impossible label sequences.

| Aspect | Independent token classifier | HMM | Linear-chain CRF |
|:--|:--|:--|:--|
| Models | $\prod_tp(y_t\mid\mathbf{x},t)$ | Joint $p(\mathbf{x},\mathbf{y})$ | Conditional $p(\mathbf{y}\mid\mathbf{x})$ |
| Type | Discriminative | Generative, directed | Discriminative, undirected |
| Label dependencies | Ignored | First-order transitions | First-order transitions (higher order costs $K^{m+1}$) |
| Input features | Arbitrary, overlapping | Each $x_t$ depends only on $y_t$ | Arbitrary, overlapping, whole $\mathbf{x}$ |
| Normalization | Local per token | Local (probabilities) | **Global**, over whole sequence, $Z(\mathbf{x})$ |
| Training | Convex, fast | Counting, closed form | Concave, iterative, needs inference each step |
| Decoding | Per token argmax | Viterbi | Viterbi |
| Weakness | Inconsistent label sequences | Restrictive independence assumptions, models $p(\mathbf{x})$ unnecessarily | Slower training, feature engineering |

*(Supplementary)* **Label bias.** A Maximum-Entropy Markov Model (MEMM) normalizes each transition locally, $p(y_t\mid y_{t-1},\mathbf{x})$. A state with few successors must pass nearly all its probability to them regardless of the observation, so the observation is effectively ignored. The CRF normalizes once over the whole sequence, which avoids this problem.

**Advantages of CRFs.** Rich overlapping features, no independence assumption on the input, global normalization, a concave objective. **Limitations.** Training cost, hand-designed features, exact inference only for chains and trees (higher order or loopy structures need approximation), and long-range dependencies must be captured through features. *(Supplementary)* Modern systems often put a neural encoder under the CRF layer so that the features are learned.

---

## 2.3 Applications of Graphical Models to NLP

### 2.3.1 Tokens, labels and context

A sentence is a sequence of **tokens** (words or sub-words) $x_1,\dots,x_T$. Each token receives a **label** $y_t$ from a fixed **tag set** of size $K$. The **context** of position $t$ is everything in $\mathbf{x}$ that may influence $y_t$, typically a window such as $x_{t-2},\dots,x_{t+2}$ and properties of those words.

**Sequence labelling problem.** Learn a mapping from $\mathbf{x}=(x_1..x_T)$ to $\mathbf{y}=(y_1..y_T)\in\mathcal{Y}^T$ from labelled sentences. Two classic tasks:

- **Part-of-speech (POS) tagging:** $y_t\in\{\text{NOUN},\text{VERB},\text{ADJ},\dots\}$.
- **Named-entity recognition (NER):** find spans naming people, places or organizations. The **BIO scheme** marks each token as **B**-egin of an entity, **I**-nside an entity, or **O**utside, with a type, for example B-PER, I-PER, B-LOC, I-LOC, O.

| Token | Sundar | Pichai | visited | Paris |
|:--|:--|:--|:--|:--|
| Label | B-PER | I-PER | O | B-LOC |

### 2.3.2 Feature design and contextual dependencies

Each feature function pairs an observable property of the context with a label (state features) or with a label pair (transition features).

| Feature template | Type | Effect on the score |
|:--|:--|:--|
| Current word is capitalized, label $=$ B-* | State | Raises B-PER, B-LOC, B-ORG |
| Word is in a place-name dictionary, label $=$ B-LOC | State | Raises B-LOC |
| Suffix "-ing" or "-ed", label $=$ VERB | State | Raises VERB |
| Previous word is "Mr." and label $=$ B-PER | State (context) | Raises B-PER |
| Next word is "University" and label $=$ B-ORG | State (context) | Raises B-ORG |
| $y_{t-1}=$ B-PER, $y_t=$ I-PER | Transition | Large positive weight |
| $y_{t-1}=$ O, $y_t=$ I-PER | Transition | Very negative weight (an entity cannot start with I) |
| $y_{t-1}=$ B-PER, $y_t=$ I-LOC | Transition | Very negative weight (type mismatch) |

*Role of transition versus observation features.* Observation features explain *why a word looks like* a certain label from the word and its context. Transition features enforce *consistency of the label sequence as a whole*. An independent classifier may output O, I-PER, O, which is invalid, whereas the transition weights make that sequence almost impossible in a CRF. The quantity maximized by Viterbi is the sum of both kinds of scores along the whole path.

### 2.3.3 Strengths, limitations and computation

- **Strengths:** high accuracy on tagging with modest data, interpretable features, valid label sequences, probabilistic marginals for confidence.
- **Limitations:** features must be designed by hand and the number of weights can reach millions, only local label interactions, no deep semantic understanding of long-range context.
- **Computation:** with $T=40$ tokens and $K=9$ BIO tags, exact enumeration needs $9^{40}\approx1.5\times10^{38}$ sequences, whereas the forward algorithm or Viterbi needs only about $TK^2=40\cdot81=3240$ multiply-add steps in total. This is why the chain structure is essential.

---

## Worked Example

**Problem.** A two-label CRF marks tokens as entity (E) or outside (O). For the sentence $\mathbf{x}=$ ("Mary", "visited", "Paris") the feature weights have been converted into the non-negative potentials below.

(a) Write the CRF probability and the number of candidate label sequences.
(b) Compute $Z(\mathbf{x})$ by brute force and by the forward algorithm.
(c) Find the most probable sequence with Viterbi and compare it with labelling each token independently.
(d) Compute the marginal probabilities $p(y_2\mid\mathbf{x})$ and $p(y_1=\text{E},y_2=\text{O}\mid\mathbf{x})$.
(e) State the complexity of each method.

**Given.** Observation potentials $\phi_t(j)$ (how well token $t$ fits label $j$) and transition potentials $\psi(i,j)$ (compatibility of consecutive labels). There is no start potential, so $M_t(i,j)=\psi(i,j)\,\phi_t(j)$ for $t\ge2$ and $M_1(\text{START},j)=\phi_1(j)$.

| Token | $\phi_t(\text{E})$ | $\phi_t(\text{O})$ |
|:--|:--|:--|
| 1: Mary | 4 | 1 |
| 2: visited | 1 | 3 |
| 3: Paris | 3 | 2 |

| $\psi(i,j)$ | $j=$ E | $j=$ O |
|:--|:--|:--|
| $i=$ E | 1 | 2 |
| $i=$ O | 0.5 | 2 |

**(a) Model.**

$$p(\mathbf{y}\mid\mathbf{x})=\frac{1}{Z(\mathbf{x})}\,\phi_1(y_1)\,\psi(y_1,y_2)\,\phi_2(y_2)\,\psi(y_2,y_3)\,\phi_3(y_3).$$

There are $K^T=2^3=8$ candidate sequences.

**(b) Brute force.** For example EOO has score $\phi_1(\text{E})\,\psi(\text{E},\text{O})\,\phi_2(\text{O})\,\psi(\text{O},\text{O})\,\phi_3(\text{O})=4\cdot2\cdot3\cdot2\cdot2=96$. All eight sequences:

| Sequence | Unnormalized score | Probability |
|:--|:--|:--|
| EEE | $4\cdot1\cdot1\cdot1\cdot3=12$ | 0.061 |
| EEO | $4\cdot1\cdot1\cdot2\cdot2=16$ | 0.081 |
| EOE | $4\cdot2\cdot3\cdot0.5\cdot3=36$ | 0.183 |
| **EOO** | $4\cdot2\cdot3\cdot2\cdot2=96$ | **0.489** |
| OEE | $1\cdot0.5\cdot1\cdot1\cdot3=1.5$ | 0.008 |
| OEO | $1\cdot0.5\cdot1\cdot2\cdot2=2$ | 0.010 |
| OOE | $1\cdot2\cdot3\cdot0.5\cdot3=9$ | 0.046 |
| OOO | $1\cdot2\cdot3\cdot2\cdot2=24$ | 0.122 |

The sum is $Z=12+16+36+96+1.5+2+9+24=196.5$.

**Forward algorithm** (Figure 3). $\alpha_1=(4,\,1)$ for (E, O). Then

- $\alpha_2(\text{E})=\phi_2(\text{E})\,[\alpha_1(\text{E})\psi(\text{E},\text{E})+\alpha_1(\text{O})\psi(\text{O},\text{E})]=1\cdot[4\cdot1+1\cdot0.5]=4.5$
- $\alpha_2(\text{O})=3\cdot[4\cdot2+1\cdot2]=30$
- $\alpha_3(\text{E})=3\cdot[4.5\cdot1+30\cdot0.5]=58.5$
- $\alpha_3(\text{O})=2\cdot[4.5\cdot2+30\cdot2]=138$

$Z=58.5+138=196.5$, matching the brute-force sum.

```mermaid
flowchart LR
    subgraph t1["t=1 Mary"]
        E1["E: alpha=4"]
        O1["O: alpha=1"]
    end
    subgraph t2["t=2 visited"]
        E2["E: alpha=4.5"]
        O2["O: alpha=30"]
    end
    subgraph t3["t=3 Paris"]
        E3["E: alpha=58.5"]
        O3["O: alpha=138"]
    end
    E1 -->|"1"| E2
    E1 -->|"2"| O2
    O1 -->|"0.5"| E2
    O1 -->|"2"| O2
    E2 -->|"1"| E3
    E2 -->|"2"| O3
    O2 -->|"0.5"| E3
    O2 -->|"2"| O3
```

*Figure 3. Trellis for the example. Edge labels are the transition potentials $\psi(i,j)$ and node labels are the forward values $\alpha_t(j)$. Every path from left to right is one label sequence.*

**(c) Viterbi.** Replace the sum by a maximum. $\delta_1=(4,1)$.

- $\delta_2(\text{E})=1\cdot\max(4\cdot1,\;1\cdot0.5)=4$ (from E)
- $\delta_2(\text{O})=3\cdot\max(4\cdot2,\;1\cdot2)=24$ (from E)
- $\delta_3(\text{E})=3\cdot\max(4\cdot1,\;24\cdot0.5)=36$ (from O)
- $\delta_3(\text{O})=2\cdot\max(4\cdot2,\;24\cdot2)=96$ (from O)

The best final score is $96$ at O. Backtracking: $y_3=\text{O}$, its predecessor is O at $t=2$, whose predecessor is E at $t=1$, so $\hat{\mathbf{y}}=(\text{E},\text{O},\text{O})$ with probability $96/196.5=0.489$, in agreement with the table.

*Independent labelling.* Choosing the larger observation potential at each token gives (E, O, E), whose joint score is only $36$ (probability $0.183$). The transition $\psi(\text{O},\text{E})=0.5$ penalizes switching from O to E, so the CRF prefers (E, O, O). Label dependencies change the answer.

**(d) Marginals.** The backward values are $\beta_3=(1,1)$, $\beta_2(\text{E})=\psi(\text{E},\text{E})\phi_3(\text{E})+\psi(\text{E},\text{O})\phi_3(\text{O})=1\cdot3+2\cdot2=7$ and $\beta_2(\text{O})=0.5\cdot3+2\cdot2=5.5$. Then

$$p(y_2=\text{E}\mid\mathbf{x})=\frac{4.5\cdot7}{196.5}=0.160,\qquad p(y_2=\text{O}\mid\mathbf{x})=\frac{30\cdot5.5}{196.5}=0.840,$$

which sum to 1. For the pair,

$$p(y_1=\text{E},y_2=\text{O}\mid\mathbf{x})=\frac{\alpha_1(\text{E})\,\psi(\text{E},\text{O})\,\phi_2(\text{O})\,\beta_2(\text{O})}{Z}=\frac{4\cdot2\cdot3\cdot5.5}{196.5}=\frac{132}{196.5}=0.672.$$

Check: this equals the sum of the table probabilities for EOE and EOO, $0.183+0.489=0.672$.

**(e) Complexity.** Brute force: $O(TK^T)$, which is $TK^T=24$ steps here and exponential in $T$. Forward, backward and Viterbi: $O(TK^2)$ time and $O(TK)$ space.

```python
import numpy as np

# tag order: 0 = E (entity), 1 = O (outside)
obs = np.array([[4, 1], [1, 3], [3, 2]], float)   # phi[t, tag]
psi = np.array([[1.0, 2.0], [0.5, 2.0]])          # psi[i, j]

def forward(obs, psi):
    T, K = obs.shape
    alpha = np.zeros((T, K))
    alpha[0] = obs[0]
    for t in range(1, T):
        alpha[t] = obs[t] * (alpha[t - 1] @ psi)
    return alpha

def viterbi(obs, psi):
    T, K = obs.shape
    delta = np.zeros((T, K))
    back = np.zeros((T, K), int)
    delta[0] = obs[0]
    for t in range(1, T):
        cand = delta[t - 1][:, None] * psi    # cand[i, j]
        back[t] = cand.argmax(axis=0)
        delta[t] = obs[t] * cand.max(axis=0)
    path = [int(delta[-1].argmax())]
    for t in range(T - 1, 0, -1):
        path.append(int(back[t][path[-1]]))
    return path[::-1], float(delta[-1].max())

print(forward(obs, psi)[-1].sum())   # 196.5
print(viterbi(obs, psi))             # ([0, 1, 1], 96.0)  = E, O, O
```

Edge cases: for $T=1$ the loops are skipped and the answer is just the best $\phi_1$; ties in `argmax` are broken by the lowest index; for long sequences multiply in log space to avoid underflow.

---

## Common Mistakes

> **Watch Out:** Potentials are *not* probabilities, and in a CRF the normalizer $Z(\mathbf{x})$ depends on the input. Students often forget to divide by $Z$ (so "probabilities" exceed 1), reuse one $Z$ for different sentences, or multiply local normalizers together. Viterbi needs only the unnormalized scores, but any probability statement needs $Z(\mathbf{x})$ from the forward algorithm.

> **Watch Out:** The most probable *sequence* is not the sequence of individually most probable labels. In the worked example the marginals give $\arg\max p(y_t\mid\mathbf{x})$ equal to E, O, O (0.814, 0.840, 0.702), which happens to agree here, but in general the two can differ, and the Viterbi path (a max over sequences) can be an invalid or lower-marginal combination. Also remember that the forward algorithm uses **sum** and Viterbi uses **max**.

> **Watch Out:** "No edge" does not mean "independent". Two non-adjacent nodes are only conditionally independent given a separating set (or given all other nodes). In the three-node chain, $X_1$ and $X_3$ are dependent marginally ($0.3125\ne0.25$) and become independent only after conditioning on $X_2$. Likewise, factorizing over all pairwise edges is a different (more restrictive) model from factorizing over maximal cliques when cliques have size 3 or more.

---

## Solved Practice Questions

**Question 1 (graph interpretation).** An undirected graph on binary variables $X_1,\dots,X_4$ has edges $1-2$, $2-3$, $3-4$, $4-1$ (a 4-cycle, no diagonals). (a) List the maximal cliques and write the joint distribution. (b) Which conditional independences hold? (c) Does $\{X_2\}$ separate $X_1$ from $X_3$? (d) Count the potential-table entries and compare with a full joint table.

*Solution.* (a) The graph has no triangles, so the maximal cliques are the four edges and

$$p(\mathbf{x})=\frac1Z\psi_{12}(x_1,x_2)\,\psi_{23}(x_2,x_3)\,\psi_{34}(x_3,x_4)\,\psi_{41}(x_4,x_1).$$

(b) The non-adjacent pairs are $(1,3)$ and $(2,4)$. $\{X_2,X_4\}$ separates $X_1$ from $X_3$, so $X_1\perp X_3\mid\{X_2,X_4\}$, and $\{X_1,X_3\}$ separates $X_2$ from $X_4$, so $X_2\perp X_4\mid\{X_1,X_3\}$. These are also the pairwise Markov statements.

(c) No. The path $1-4-3$ avoids $X_2$, so conditioning on $X_2$ alone does not block the dependence. Both $X_2$ and $X_4$ are needed.

(d) Four tables of $2\times2$ entries give $16$ numbers, against $2^4-1=15$ free parameters for a full table. For so small a graph there is no saving: the benefit appears for sparse graphs with many variables (for a chain of $n$ binary nodes, $4(n-1)$ entries versus $2^n-1$).

**Question 2 (gradient of the CRF log-likelihood).** A one-token CRF ($T=1$) has three labels $\{A,B,C\}$ and two features $f_1=\mathbb{1}[y=A]$, $f_2=\mathbb{1}[y=B]$ with weights $\lambda_1=\ln2$, $\lambda_2=0$. The true label is $y^*=A$. Compute $p(y\mid x)$, the log-likelihood and its gradient. Relate the result to Module 1.

*Solution.* The unnormalized scores are $\exp(\lambda_1)=2$ for A, $\exp(\lambda_2)=1$ for B and $\exp(0)=1$ for C (no feature fires). So $Z=2+1+1=4$ and $p=(0.5,\,0.25,\,0.25)$. The log-likelihood of the true label is $\ell=\lambda_1-\log Z=\ln2-\ln4=-\ln2=-0.693$.

The gradient is observed count minus expected count: $\partial\ell/\partial\lambda_1=f_1(A)-\mathbb{E}[f_1]=1-0.5=0.5$ and $\partial\ell/\partial\lambda_2=0-\mathbb{E}[f_2]=0-0.25=-0.25$. Gradient ascent therefore increases $\lambda_1$ (A was under-predicted) and decreases $\lambda_2$.

With $T=1$ the CRF is multi-class logistic (softmax) regression, and the gradient is $\mathbf{y}-\mathbf{p}$ (true one-hot minus predicted probabilities), the negative of the softmax cross-entropy gradient $\mathbf{p}-\mathbf{y}$ derived in Module 1. The structured case replaces the single-position probabilities by marginals from forward–backward.

**Question 3 (HMM as a CRF).** An HMM has two states $S_1,S_2$, start probabilities $\boldsymbol\pi=(0.6,0.4)$, transitions $P(S_1\to S_1)=0.7$, $P(S_1\to S_2)=0.3$, $P(S_2\to S_1)=0.4$, $P(S_2\to S_2)=0.6$, and emissions $P(a\mid S_1)=0.9$, $P(b\mid S_1)=0.1$, $P(a\mid S_2)=0.2$, $P(b\mid S_2)=0.8$. For the observed sequence $\mathbf{x}=(a,b)$ find $p(\mathbf{y}\mid\mathbf{x})$ for all four label sequences, identify $Z(\mathbf{x})$ and the best sequence, and explain why this is a CRF.

*Solution.* The joint probabilities $p(\mathbf{x},\mathbf{y})=\pi_{y_1}P(a\mid y_1)\,P(y_1\to y_2)\,P(b\mid y_2)$ are:

| $\mathbf{y}$ | Computation | $p(\mathbf{x},\mathbf{y})$ | $p(\mathbf{y}\mid\mathbf{x})$ |
|:--|:--|:--|:--|
| $S_1S_1$ | $0.6\cdot0.9\cdot0.7\cdot0.1$ | 0.0378 | 0.181 |
| $S_1S_2$ | $0.6\cdot0.9\cdot0.3\cdot0.8$ | 0.1296 | **0.620** |
| $S_2S_1$ | $0.4\cdot0.2\cdot0.4\cdot0.1$ | 0.0032 | 0.015 |
| $S_2S_2$ | $0.4\cdot0.2\cdot0.6\cdot0.8$ | 0.0384 | 0.184 |

The sum is $p(\mathbf{x})=0.209$, which is exactly the CRF normalizer $Z(\mathbf{x})$ when the weights are the log-probabilities. Dividing each joint by $0.209$ gives the last column, so the best sequence is $S_1S_2$ with probability $0.620$.

This is a linear-chain CRF because $p(\mathbf{y}\mid\mathbf{x})\propto\exp\big(\sum_t[\log P(y_t\mid y_{t-1})+\log P(x_t\mid y_t)]\big)$, i.e. transition features with weights $\log P(y_t\mid y_{t-1})$ and observation features with weights $\log P(x_t\mid y_t)$. A general CRF is more flexible: its weights are free real numbers, unconstrained by probability axioms, and it can add features such as suffixes or neighbouring words that an HMM cannot represent without a model of $p(\mathbf{x})$.

---

## Unsolved Practice Set

**Question 1.** An undirected graph on binary variables $A,\dots,F$ has edges $A-B$, $B-C$, $C-A$, $C-D$, $D-E$, $E-F$, $F-D$. (a) List all cliques of size 3 and all maximal cliques, and write the factorized joint distribution. (b) Give the Markov blanket of $C$. (c) Does $\{C\}$ separate $\{A,B\}$ from $\{D,E,F\}$? Does $\{D\}$ separate $A$ from $E$? State the conditional independence each separation implies, and prove one of them from your factorization. (d) Compare the number of potential-table entries with the number of free parameters of a full joint table.

**Question 2.** A linear-chain CRF with tags $\{N,V\}$ has $T=3$ and no start potential. The observation potentials are $\phi_1=(3,1)$, $\phi_2=(1,4)$ and $\phi_3=(2,2)$ for $(N,V)$, and the transition potentials are $\psi(N,N)=1$, $\psi(N,V)=3$, $\psi(V,N)=2$, $\psi(V,V)=0.5$. (a) Compute $Z(\mathbf{x})$ with the forward algorithm and check it against enumeration of all eight sequences. (b) Find the Viterbi sequence and its probability. (c) Compute $p(y_2=N\mid\mathbf{x})$ and $p(y_2=V,y_3=N\mid\mathbf{x})$. (d) Show whether the sequence of per-position most probable labels equals the Viterbi sequence.

**Question 3.** You must build a CRF-based named-entity recogniser for news text with the tags B-PER, I-PER, B-LOC, I-LOC, B-ORG, I-ORG and O ($K=7$). (a) Propose at least six state-feature templates and four transition constraints, and say which weights should be strongly negative and why. (b) Explain, with an example sentence, how your CRF would behave differently from an independent per-token classifier and from an HMM. (c) For a sentence of $T=30$ tokens, compare the number of operations for enumerating all label sequences with the forward algorithm. (d) Describe how the training objective is regularized, what is computed at each gradient step, and why training is concave.

---

## One-Page Revision Sheet

### Foundations (2.1)

| Item | Key fact |
|:--|:--|
| Model | Nodes = variables, edges = direct dependencies, no direction. Markov random field = Markov network |
| Clique / maximal clique | Fully connected subset / cannot be enlarged |
| Potential | $\psi_C(\mathbf{x}_C)\ge0$, a compatibility score, **not** a probability |
| Joint | $p(\mathbf{x})=\frac1Z\prod_{C}\psi_C(\mathbf{x}_C)$, $Z=\sum_{\mathbf{x}}\prod_C\psi_C$ |
| Energy form | $\psi=e^{-E}$, $p\propto\exp(-\sum E_C)$. Log-linear: $E=-\sum\lambda_kf_k$ |
| Hammersley–Clifford | Positive $p$ obeys the graph's Markov properties $\iff$ it factorizes over cliques |
| Separation | $S$ separates $A$ and $B$ if all paths pass through $S$ $\Rightarrow X_A\perp X_B\mid X_S$ |
| Markov properties | Global $\Rightarrow$ local (condition on neighbours) $\Rightarrow$ pairwise (non-adjacent given the rest) |
| Parameters | Cliques give small tables, full joint $K^n-1$ |
| Directed vs undirected | DAG: normalized conditionals, $Z=1$, d-separation. Undirected: potentials, needs $Z$, graph separation |

### Linear-chain CRF (2.2)

| Item | Formula or rule |
|:--|:--|
| Model | $p(\mathbf{y}\mid\mathbf{x})=\frac{1}{Z(\mathbf{x})}\exp\big(\sum_t\sum_k\lambda_kf_k(y_{t-1},y_t,\mathbf{x},t)\big)$ |
| Normalizer | $Z(\mathbf{x})=\sum_{\mathbf{y}'}\exp(\cdot)=\mathbf{e}_{\text{START}}^\top M_1\cdots M_T\mathbf{1}$, depends on $\mathbf{x}$ |
| Features | State $f(y_t,\mathbf{x},t)$ and transition $f(y_{t-1},y_t)$ |
| Forward | $\alpha_t(j)=\sum_i\alpha_{t-1}(i)M_t(i,j)$, $Z=\sum_j\alpha_T(j)$ |
| Backward | $\beta_t(i)=\sum_jM_{t+1}(i,j)\beta_{t+1}(j)$, $\beta_T=1$ |
| Marginals | $p(y_t=j\mid\mathbf{x})=\alpha_t(j)\beta_t(j)/Z$. Pair: $\alpha_{t-1}(i)M_t(i,j)\beta_t(j)/Z$ |
| Viterbi | $\delta_t(j)=\max_i\delta_{t-1}(i)M_t(i,j)$ with backpointers. No $Z$ needed |
| Log-likelihood | $\sum_n[\sum_k\lambda_kF_k-\log Z(\mathbf{x}^{(n)})]-\sum_k\lambda_k^2/(2\sigma^2)$ |
| Gradient | $\sum_n(F_k^{\text{observed}}-\mathbb{E}_{p}[F_k])-\lambda_k/\sigma^2$. Concave, moment matching |
| Complexity | Forward, backward, Viterbi: $O(TK^2)$ time, $O(TK)$ space. Brute force $O(TK^T)$. Training pass $O(NTK^2)$ |

| | Independent classifier | HMM | CRF |
|:--|:--|:--|:--|
| Models | $\prod_tp(y_t\mid\mathbf{x},t)$ | $p(\mathbf{x},\mathbf{y})$ | $p(\mathbf{y}\mid\mathbf{x})$ |
| Label dependency | None | First-order | First-order |
| Features | Rich | Restricted | Rich, overlapping |
| Normalization | Per token | Local | Global |
| Training | Easy | Counting | Iterative, concave |

### NLP applications (2.3)

- Sequence labelling: map tokens $x_1..x_T$ to tags $y_1..y_T$. POS tagging, NER with the BIO scheme.
- State features describe a word and its context. Transition features enforce valid label sequences (for example O $\to$ I-PER gets a very negative weight).
- Enumeration $K^T$ versus dynamic programming $TK^2$ makes exact inference practical.

### Exam decision rules

- Need a probability or $Z$: use **sum** (forward). Need the best labelling: use **max** (Viterbi). Need confidence at one position: forward–backward marginals.
- Independence in an undirected graph: find a separating set. No edge only means independence *given the rest*.
- Observed labels and rich input features: choose a CRF. Need to model $p(\mathbf{x})$ or train by counting: HMM.
- At the optimum of the CRF, observed feature counts equal expected feature counts (before regularization).
