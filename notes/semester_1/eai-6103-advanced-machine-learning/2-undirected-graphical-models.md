# Undirected Graphical Models

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** Imagine a group of friends where each pair that knows each other nudges one another's opinion, but nobody "causes" anybody else. We draw people as dots and friendships as lines, and give every small group a **compatibility score** that is high when their opinions agree. Multiplying all the local scores gives a global score for any combination of opinions, and dividing by the total over all combinations turns scores into probabilities. A **Conditional Random Field (CRF)** uses exactly this idea to label the words of a sentence: the label of each word is influenced by the words around it and by the neighbouring labels.

**Notation.** $\mathbf{x}$ is the observed input, $\mathbf{y}=(y_1,\dots,y_T)$ the output label sequence, $K$ the number of labels per position and $T$ the sequence length. Items marked *(supplementary)* go beyond the listed syllabus bullets.

## 1. Introduction and Overview

**What the topic is about.** Probabilistic models whose structure is an undirected graph (Module 2.1), the Conditional Random Field for structured prediction (2.2) and its use for sequence labelling in natural language processing (2.3).

**Why it matters.** Real data have many interacting variables (pixels, words, labels). A full joint table over $n$ variables with $K$ states has $K^n-1$ parameters, which is impossible to store or learn. A graph states which variables interact directly, so the joint factorizes into small local functions.

**Problem addressed.** Represent, learn from and reason with joint distributions over many dependent variables, and predict whole structured outputs (a label sequence) rather than isolated labels.

**Prerequisites.** Probability rules, conditional independence, likelihood and gradients (Module 1), logarithms and log-sum-exp.

**Major components.**

```mermaid
flowchart TD
    G["Undirected graphical models"] --> F["2.1 Foundations"]
    G --> C["2.2 Conditional Random Fields"]
    G --> N["2.3 NLP applications"]
    F --> F1["Graph, cliques, potentials"]
    F --> F2["Factorization and Z"]
    F --> F3["Separation, Markov properties"]
    C --> C1["Linear-chain CRF, features"]
    C --> C2["Forward-backward, Viterbi"]
    C --> C3["Learning, comparison with HMM"]
    N --> N1["POS tagging, NER, BIO"]
```

*Figure 1. Topic hierarchy: foundations feed the CRF, and the CRF is applied to sequence labelling.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Variables as nodes, dependencies as edges

**Definition.** A **probabilistic graphical model** uses a graph $G=(V,E)$ to describe the structure of a joint distribution $p(x_1,\dots,x_n)$: each node is a random variable and each edge a direct dependency. An **undirected graphical model** (**Markov random field**, **Markov network**) has undirected edges, meaning symmetric interaction with no notion of cause.

**Intuition.** Two variables with no edge influence each other only indirectly through other variables.

**Purpose and significance.** Structure replaces an exponential table by a product of small local functions.

**Detailed explanation.** Neither directed nor undirected models are strictly more expressive. The 4-cycle $1-2-3-4-1$ encodes $1\perp3\mid\{2,4\}$ and $2\perp4\mid\{1,3\}$, which no directed acyclic graph encodes exactly *(supplementary)*.

**Types and classifications.**

| Aspect | Directed (Bayesian network) | Undirected (Markov network) |
|:--|:--|:--|
| Graph | directed acyclic | undirected, cycles allowed |
| Edge meaning | parent influences child | symmetric dependency |
| Factors | conditionals $p(x_i\mid\text{pa}_i)$, normalized | non-negative potentials $\psi_C$ on cliques |
| Joint | $\prod_ip(x_i\mid\text{pa}_i)$ | $\frac1Z\prod_C\psi_C(\mathbf{x}_C)$ |
| Normalization | automatic ($Z=1$) | needs the partition function $Z$ |
| Independence test | d-separation | graph separation |
| Natural for | causal or generative stories (HMM, naive Bayes) | symmetric interactions (images, CRFs) |

**Formulation.** $p(\mathbf{x})=\frac1Z\prod_C\psi_C(\mathbf{x}_C)$ (Section 2.3). *Legend:* $C$ a clique, $\psi_C\ge0$ a potential, $Z$ the normalizer. *Meaning:* local scores multiplied and normalized. *Reasoning:* locality of interaction. *Assumptions:* the graph captures the true structure. *Use:* images, spatial data, sequences. *Example:* Section 6.1.

**Short example.** For five binary variables a full table needs $2^5-1=31$ numbers, the three clique tables of Figure 2 need $8+8+4=20$.

**Visual representation.**

```mermaid
graph LR
    A((A)) --- B((B))
    A --- C((C))
    B --- C
    B --- D((D))
    C --- D
    D --- E((E))
```

*Figure 2. An undirected graph on five variables used throughout this note.*

**Practical relevance.** Image segmentation (pixel grids), spatial statistics, social networks and sequence labelling all use Markov networks.

### 2.2 Cliques and potential functions

**Definition.** A **clique** is a set of nodes in which every pair is joined by an edge; a **maximal clique** cannot be enlarged. A **potential function** $\psi_C(\mathbf{x}_C)\ge0$ assigns a compatibility score to each joint setting of the clique.

**Intuition.** A potential says "how happy are these variables with this combination of values".

**Purpose and significance.** Potentials are the building blocks of the joint distribution.

**Detailed explanation.** Potentials are **not probabilities**: they need not sum to one and matter only relative to each other. In Figure 2 the maximal cliques are $\{A,B,C\}$, $\{B,C,D\}$ and $\{D,E\}$; $\{A,B\}$ is a clique but not maximal because $C$ can be added.

**Types and classifications.** Pairwise potentials (edges only), higher-order potentials (larger cliques), unary potentials (single nodes).

**Formulation.** *Legend:* $\mathbf{x}_C$ variables in $C$. *Meaning:* score table over $K^{|C|}$ settings. *Reasoning:* non-negativity keeps probabilities valid. *Assumptions:* $\psi>0$ for the Hammersley-Clifford theorem. *Use:* define the model. *Example:* the program lists the three maximal cliques of Figure 2 (Section 5.1).

**Short example.** A potential $\psi(x,y)$ with $\psi(0,0)=\psi(1,1)=3$ and $\psi(0,1)=\psi(1,0)=1$ says neighbours prefer to agree.

**Visual representation.**

| Variables | $(0,0)$ | $(0,1)$ | $(1,0)$ | $(1,1)$ |
|:--|:--|:--|:--|:--|
| $\psi(x_1,x_2)$ | 3 | 1 | 1 | 3 |

*A potential is a table of non-negative scores, one per joint setting.*

**Practical relevance.** Choosing the cliques is choosing which interactions the model can represent.

### 2.3 Factorization, the partition function and the energy form

**Definition.** With $\mathcal{C}$ the set of maximal cliques,
$$p(\mathbf{x})=\frac1Z\prod_{C\in\mathcal{C}}\psi_C(\mathbf{x}_C),\qquad Z=\sum_{\mathbf{x}}\prod_{C\in\mathcal{C}}\psi_C(\mathbf{x}_C).$$
$Z$ is the **partition function**.

**Intuition.** Score every configuration by multiplying local scores, then divide by the total so that the scores sum to one.

**Purpose and significance.** It gives a compact joint distribution, and its cost ($Z$) is the central computational problem of the field.

**Detailed explanation.** For Figure 2: $p(a,b,c,d,e)=\frac1Z\psi_1(a,b,c)\psi_2(b,c,d)\psi_3(d,e)$. **Energy (Gibbs) form:** $\psi_C=e^{-E_C}$ gives $p=\frac1Z\exp(-\sum_CE_C)$; low energy means high probability. If $E_C=-\sum_k\lambda_kf_k$ the model is **log-linear**, the form used by CRFs. $Z$ sums over $K^n$ configurations, so it is exponentially expensive unless the structure is a chain or tree. Maximizing over $\mathbf{x}$ does not need $Z$, since a common divisor does not change the argmax. **Hammersley-Clifford theorem:** a strictly positive $p$ satisfies the Markov properties of $G$ iff it factorizes over the cliques of $G$.

**Types and classifications.** Log-linear models, the Ising model $p\propto\exp(\sum\theta_ix_i+\sum_{(i,j)\in E}\theta_{ij}x_ix_j)$ *(supplementary)*.

**Formulation.** *Legend:* above. *Meaning:* normalized product of potentials. *Reasoning:* factorization from locality. *Assumptions:* positivity for the equivalence theorem. *Use:* every computation. *Example:* chain $X_1-X_2-X_3$ with the agreeing potential: $Z=32$, $p(0,0,0)=9/32=0.281$, $p(0,1,0)=1/32=0.031$ (Section 5.1).

**Short example.** For $x_2=0$ the sum over $x_1,x_3$ is $(3+1)(3+1)=16$, likewise for $x_2=1$, so $Z=32$.

**Visual representation.**

```mermaid
flowchart LR
    P1["psi_1(a,b,c)"] --> M["Multiply"]
    P2["psi_2(b,c,d)"] --> M
    P3["psi_3(d,e)"] --> M
    M --> U["Unnormalized score"]
    U --> D["Divide by Z"]
    D --> J["p(a,b,c,d,e)"]
```

*From local potentials to the joint distribution.*

**Practical relevance.** Inference methods (belief propagation, dynamic programming) exist to avoid the sum over $K^n$.

### 2.4 Conditional independence and the Markov properties

**Definition.** $X_A\perp X_B\mid X_S$ iff $p(x_A,x_B\mid x_S)=p(x_A\mid x_S)p(x_B\mid x_S)$. A set $S$ **separates** $A$ from $B$ if every path from $A$ to $B$ passes through $S$.

**Intuition.** Information flows along paths; conditioning on a separating set blocks them all.

**Purpose and significance.** Independence statements can be read off the graph without computing anything.

**Detailed explanation.**

| Property | Statement |
|:--|:--|
| Global | $S$ separates $A$ from $B$ $\Rightarrow X_A\perp X_B\mid X_S$ |
| Local | $X_v\perp X_{\text{rest}}\mid X_{N(v)}$, where $N(v)$ (the **Markov blanket**) is the set of neighbours |
| Pairwise | non-adjacent $u,v$: $X_u\perp X_v\mid X_{\text{all others}}$ |

Global implies local implies pairwise; for strictly positive $p$ all three are equivalent. In Figure 2 the Markov blanket of $D$ is $\{B,C,E\}$, $\{B,C\}$ separates $A$ from $\{D,E\}$, and $D$ separates $\{A,B,C\}$ from $E$.

**Types and classifications.** Global, local and pairwise Markov properties.

**Formulation.** Proof that separation gives independence is in Section 4.1. *Legend:* $A^*$ nodes reachable from $A$ avoiding $S$. *Meaning:* the joint splits into a function of $(\mathbf{x}_{A^*},\mathbf{x}_S)$ times one of $(\mathbf{x}_{B^*},\mathbf{x}_S)$. *Assumptions:* factorization over cliques. *Use:* reading independences. *Example:* the chain $X_1-X_2-X_3$: $X_1\perp X_3\mid X_2$.

**Short example.** In the chain with agreeing potentials, $p(x_1{=}0,x_3{=}0)=\frac{9+1}{32}=0.3125$ but $p(x_1{=}0)p(x_3{=}0)=0.25$: marginally **dependent**; conditioned on $X_2$ they factorize (gap $0$ in Section 5.1).

**Visual representation.**

```mermaid
flowchart LR
    X1(("X1")) --- X2(("X2")) --- X3(("X3"))
    S["Observing X2 blocks the only path<br/>between X1 and X3"] -.-> X2
```

*Conditioning on the middle node of a chain separates its ends.*

**Practical relevance.** Independence structure tells which variables a prediction at one node really depends on (its Markov blanket).

### 2.5 Inference tasks and their cost

**Definition.** *Inference* means computing $Z$, marginals $p(x_i)$ or the most probable configuration (MAP) of a model.

**Intuition.** Naively it means enumerating $K^n$ states; structure lets us reuse partial sums.

**Purpose and significance.** Learning and prediction both call inference repeatedly.

**Detailed explanation.**

| Task | Naive | Chain or tree |
|:--|:--|:--|
| Partition function $Z$ | $O(K^n)$ | $O(nK^2)$ |
| Marginal $p(x_i)$ | $O(K^n)$ | $O(nK^2)$ |
| MAP configuration | $O(K^n)$ | $O(nK^2)$ |
| Graphs with loops | - | exponential in the treewidth; approximate methods (loopy belief propagation, sampling) *(supplementary)* |

**Types and classifications.** Exact (dynamic programming) and approximate inference.

**Formulation.** The chain recursions are given in Section 2.7. *Legend:* $n$ nodes, $K$ states. *Meaning:* each node needs a $K\times K$ message. *Reasoning:* distributive law. *Assumptions:* tree structure. *Use:* CRFs. *Example:* Section 6.1.

**Short example.** For $T=40$ tokens and $K=9$ tags there are $9^{40}\approx1.5\times10^{38}$ sequences but only $TK^2=3240$ dynamic-programming steps (Section 5.3).

**Visual representation.**

| Method | Time to get $Z$ for a chain |
|:--|:--|
| Enumerate | $O(K^T)$ |
| Forward algorithm | $O(TK^2)$ |

*The gap between exponential and linear-in-$T$ cost is why the chain structure is essential.*

**Practical relevance.** Graphs with loops (images) rely on approximate inference.

### 2.6 Conditional random fields and linear-chain CRFs

**Definition.** A **Conditional Random Field** is an undirected model of $p(\mathbf{y}\mid\mathbf{x})$ whose potentials may depend on the whole input:
$$p(\mathbf{y}\mid\mathbf{x})=\frac1{Z(\mathbf{x})}\prod_C\psi_C(\mathbf{y}_C,\mathbf{x}),\quad Z(\mathbf{x})=\sum_{\mathbf{y}'}\prod_C\psi_C(\mathbf{y}'_C,\mathbf{x}).$$
The **linear-chain CRF** has one label per position in a chain ($y_0=\text{START}$):
$$p(\mathbf{y}\mid\mathbf{x})=\frac1{Z(\mathbf{x})}\exp\Big(\sum_{t=1}^T\sum_{k=1}^F\lambda_kf_k(y_{t-1},y_t,\mathbf{x},t)\Big).$$

**Intuition.** Score a whole labelling by adding how well each label fits its word and how well neighbouring labels fit each other.

**Purpose and significance.** In **structured prediction** the output is a whole structure with $K^T$ possible values whose parts depend on each other. A **generative** model (HMM) models $p(\mathbf{x},\mathbf{y})$ and so must also model how inputs are generated, forcing independence assumptions. A **discriminative** model models only $p(\mathbf{y}\mid\mathbf{x})$; $\mathbf{x}$ is always given, so any overlapping feature of the input may be used.

**Detailed explanation.** $Z(\mathbf{x})$ depends on $\mathbf{x}$ and is recomputed for each input. Features are of two kinds:

| Type | Form | Role | Example |
|:--|:--|:--|:--|
| State (observation) | $f(y_t,\mathbf{x},t)$ | ties the label to the input around $t$ | $\mathbb{1}[x_t$ capitalized and $y_t=$ PER$]$ |
| Transition | $f(y_{t-1},y_t)$ | scores a pair of labels | $\mathbb{1}[y_{t-1}=$ B-PER, $y_t=$ I-PER$]$ |

A common parameterization: $\text{score}(\mathbf{y},\mathbf{x})=\sum_t[A_{y_{t-1},y_t}+\mathbf{w}_{y_t}^\top\boldsymbol\phi(\mathbf{x},t)]$ with transition matrix $A\in\mathbb{R}^{K\times K}$. **Matrix form:** with $M_t(i,j)=\psi_t(i,j,\mathbf{x})$, $Z(\mathbf{x})=\mathbf{e}_{\text{START}}^\top M_1\cdots M_T\mathbf{1}$.

**Types and classifications.** Linear-chain (first order), higher-order chains (cost $K^{m+1}$), general graph CRFs, neural-encoder CRFs *(supplementary)*.

**Formulation.** *Legend:* $f_k$ feature functions (usually 0/1), $\lambda_k$ weights, $F$ number of features. *Meaning:* weighted feature counts. *Reasoning:* log-linear exponential family. *Assumptions:* first-order label dependence. *Use:* tagging. *Example:* Section 6.1.

**Short example.** Features "capitalized $\Rightarrow$ B-*" (state) and "O $\to$ I-PER is forbidden" (transition with a very negative weight).

**Visual representation.**

```mermaid
flowchart LR
    X["Observed input x = (x1, ..., xT)<br/>conditioned on, never modelled"]
    Y1(("y1")) --- Y2(("y2")) --- Y3(("y3")) --- D["..."] --- YT(("yT"))
    X -.- Y1
    X -.- Y2
    X -.- Y3
    X -.- YT
```

*Figure 3. Linear-chain CRF. Solid edges are label-to-label transitions, dotted edges show that each label may look at the whole input.*

**Practical relevance.** Sequence labelling in text, bioinformatics and activity recognition.

### 2.7 Inference in a linear-chain CRF: forward-backward and Viterbi

**Definition.** The **forward** value $\alpha_t(j)$ is the total weight of label prefixes ending in $y_t=j$; the **backward** value $\beta_t(i)$ the total weight of suffixes given $y_t=i$; **Viterbi** replaces sums by maxima to find $\hat{\mathbf{y}}=\arg\max_{\mathbf{y}}p(\mathbf{y}\mid\mathbf{x})$.

**Intuition.** Reuse the best partial results instead of re-scoring every full sequence; the number of distinct partial results is only $K$ per position.

**Purpose and significance.** They provide $Z$, marginals (for learning and confidence) and the best labelling (for prediction) in $O(TK^2)$.

**Detailed explanation.**
$$\alpha_1(j)=M_1(\text{START},j),\ \alpha_t(j)=\sum_i\alpha_{t-1}(i)M_t(i,j),\ Z=\sum_j\alpha_T(j);$$
$$\beta_T(i)=1,\ \beta_t(i)=\sum_jM_{t+1}(i,j)\beta_{t+1}(j);$$
$$p(y_t=j\mid\mathbf{x})=\frac{\alpha_t(j)\beta_t(j)}{Z},\quad p(y_{t-1}=i,y_t=j\mid\mathbf{x})=\frac{\alpha_{t-1}(i)M_t(i,j)\beta_t(j)}{Z};$$
$$\delta_t(j)=\max_i\delta_{t-1}(i)M_t(i,j),\quad\text{back}_t(j)=\arg\max_i\delta_{t-1}(i)M_t(i,j).$$
Viterbi does not need $Z$. In practice products underflow, so implementations work in log space with log-sum-exp (Module 1).

**Types and classifications.**

| Algorithm | Computes | Time | Space |
|:--|:--|:--|:--|
| Brute force | $Z$, MAP | $O(TK^T)$ | $O(T)$ |
| Forward | $Z$ | $O(TK^2)$ | $O(TK)$ |
| Forward-backward | all marginals | $O(TK^2)$ | $O(TK)$ |
| Viterbi | MAP sequence | $O(TK^2)$ | $O(TK)$ |

**Formulation.** *Legend:* $M_t(i,j)$ potential from label $i$ to $j$ at position $t$. *Meaning:* sums (forward) or maxima (Viterbi) over predecessors. *Reasoning:* distributive law $\sum\prod=\prod\sum$ along a chain. *Assumptions:* chain structure. *Use:* decode and train. *Example:* Section 6.1.

**Short example.** Viterbi pseudocode is in Section 5.2.

**Visual representation.** The trellis of Figure 4 in Section 6.1 shows the forward values.

**Practical relevance.** Every CRF library (and the CRF layer on top of neural taggers) implements exactly these recursions.

### 2.8 Parameter learning

**Definition.** CRF weights are fitted by maximizing the regularized **conditional log-likelihood**
$$\ell(\boldsymbol\lambda)=\sum_{n}\Big[\sum_k\lambda_kF_k(\mathbf{y}^{(n)},\mathbf{x}^{(n)})-\log Z(\mathbf{x}^{(n)})\Big]-\sum_k\frac{\lambda_k^2}{2\sigma^2},$$
where $F_k(\mathbf{y},\mathbf{x})=\sum_tf_k(y_{t-1},y_t,\mathbf{x},t)$ is the total count of feature $k$.

**Intuition.** Raise the score of the correct labelling relative to all competitors; the weights move until the model's expected feature counts match the observed ones.

**Purpose and significance.** It is the maximum a posteriori estimate with a Gaussian prior (Module 1) and is a **concave** problem, so any local optimum is global.

**Detailed explanation.** The gradient (derived in Section 4.3) is
$$\frac{\partial\ell}{\partial\lambda_k}=\sum_n\Big(F_k(\mathbf{y}^{(n)},\mathbf{x}^{(n)})-\mathbb{E}_{p(\mathbf{y}\mid\mathbf{x}^{(n)})}[F_k]\Big)-\frac{\lambda_k}{\sigma^2},$$
observed counts minus expected counts, with expectations from the forward-backward pair marginals. Cost per pass: $O(NTK^2)$ plus feature evaluation, so CRF training is much slower than the counting used for HMMs.

**Types and classifications.** Batch (L-BFGS) and stochastic gradient training; $L_2$ and $L_1$ regularization.

**Formulation.** *Legend:* $\sigma^2$ prior variance. *Meaning:* penalized conditional likelihood. *Reasoning:* Section 4.3. *Assumptions:* independent training sequences. *Use:* fitting. *Example:* the program trains a small CRF, log-likelihood from $-43.94$ to $-3.79$ (Section 5.3).

**Short example.** With one token and three labels the CRF is softmax regression and the gradient is "one-hot minus probabilities" (Section 10, Q2).

**Visual representation.**

```mermaid
flowchart TD
    A["lambda = 0"] --> B["For each (x, y): run forward-backward"]
    B --> C["gradient += F_observed - E[F]"]
    C --> D["gradient -= lambda / sigma^2"]
    D --> E["Update lambda (L-BFGS or SGD)"]
    E --> F{"Gradient small?"}
    F -- no --> B
    F -- yes --> G["Trained weights"]
```

*Training loop: every iteration repeats inference.*

**Practical relevance.** Regularization is essential because feature sets often contain millions of sparse features.

### 2.9 CRF versus HMM versus independent classifiers

**Definition.** An **HMM** has $p(\mathbf{x},\mathbf{y})=\prod_tp(y_t\mid y_{t-1})p(x_t\mid y_t)$. An **independent classifier** labels each token on its own, $\prod_tp(y_t\mid\mathbf{x},t)$.

**Intuition.** The HMM and the independent classifier are both special cases or restrictions of the CRF.

**Purpose and significance.** Understanding the relationship says when each model is appropriate.

**Detailed explanation.** By Bayes' rule $p(\mathbf{y}\mid\mathbf{x})\propto\exp\big(\sum_t[\log p(y_t\mid y_{t-1})+\log p(x_t\mid y_t)]\big)$, a linear-chain CRF with weights fixed to log-probabilities and $Z(\mathbf{x})=p(\mathbf{x})$. Setting all transition weights to zero makes $Z$ factorize over positions: an independent classifier. *(Supplementary)* **Label bias:** a MEMM normalizes each transition locally, so a state with few successors ignores the observation; the CRF normalizes once globally and avoids this.

**Types and classifications.**

| Aspect | Independent classifier | HMM | Linear-chain CRF |
|:--|:--|:--|:--|
| Models | $\prod_tp(y_t\mid\mathbf{x},t)$ | joint $p(\mathbf{x},\mathbf{y})$ | conditional $p(\mathbf{y}\mid\mathbf{x})$ |
| Type | discriminative | generative, directed | discriminative, undirected |
| Label dependencies | ignored | first order | first order |
| Input features | arbitrary | $x_t$ depends only on $y_t$ | arbitrary, overlapping |
| Normalization | per token | local | global $Z(\mathbf{x})$ |
| Training | convex, fast | counting | concave, iterative |
| Weakness | inconsistent sequences | restrictive assumptions | slower training, feature design |

**Formulation.** Section 4.4 gives the equivalence. *Legend:* as above. *Meaning:* HMM equals a CRF with constrained weights. *Reasoning:* log of products. *Assumptions:* first-order Markov. *Use:* model choice. *Example:* Section 10, Q3.

**Short example.** For the worked example the independent labelling is EOE (score 36) while the CRF decodes EOO (score 96).

**Visual representation.**

```mermaid
flowchart TD
    CRF["Linear-chain CRF<br/>free weights, rich features"] -->|"weights = log probabilities,<br/>features = word identity"| HMM["HMM"]
    CRF -->|"transition weights = 0"| IND["Independent classifier"]
```

*HMMs and independent token classifiers are constrained CRFs.*

**Practical relevance.** Choose a CRF when you have labels and rich input features, an HMM when you need to model or generate $\mathbf{x}$ or train by counting.

### 2.10 NLP applications: sequence labelling

**Definition.** A sentence is a sequence of **tokens** $x_1,\dots,x_T$, each receiving a **label** $y_t$ from a tag set of size $K$. The **context** of position $t$ is everything in $\mathbf{x}$ that may influence $y_t$. **Sequence labelling** learns $\mathbf{x}\mapsto\mathbf{y}$ from labelled sentences.

**Intuition.** Words are tagged using their own properties and their neighbours' labels.

**Purpose and significance.** POS tagging and named-entity recognition (NER) are the standard tasks. NER uses the **BIO scheme** (**B**egin, **I**nside, **O**utside with an entity type).

**Detailed explanation.**

| Token | Sundar | Pichai | visited | Paris |
|:--|:--|:--|:--|:--|
| Label | B-PER | I-PER | O | B-LOC |

**Types and classifications.** Feature templates:

| Template | Type | Effect |
|:--|:--|:--|
| capitalized word, label B-* | state | raises B-PER/LOC/ORG |
| word in a place dictionary, label B-LOC | state | raises B-LOC |
| suffix "-ing"/"-ed", label VERB | state | raises VERB |
| previous word "Mr.", label B-PER | state (context) | raises B-PER |
| B-PER $\to$ I-PER | transition | large positive |
| O $\to$ I-PER | transition | very negative (entity cannot start with I) |
| B-PER $\to$ I-LOC | transition | very negative (type mismatch) |

**Formulation.** *Legend:* $K$ tags, $T$ tokens. *Meaning:* observation features explain why a word looks like a label; transition features enforce a consistent sequence. *Reasoning:* the Viterbi path maximizes the sum of both. *Assumptions:* first-order dependence. *Use:* NER, POS. *Example:* Section 5.3: a CRF decodes "low Cap Cap low" as O B I O while the independent argmax gives O I I O (an invalid start with I).

**Short example.** An independent classifier may output O, I-PER, O, which is invalid; the transition weights make it nearly impossible in a CRF.

**Visual representation.**

```mermaid
flowchart LR
    S["Sentence"] --> TK["Tokens + context features"]
    TK --> CRF["Linear-chain CRF<br/>state + transition scores"]
    CRF --> V["Viterbi decoding"]
    V --> L["Valid BIO label sequence"]
```

*Pipeline of a CRF tagger.*

**Practical relevance.** Strengths: accuracy with modest data, interpretable features, valid sequences, confidence from marginals. Limitations: hand-designed features, only local label interactions, no deep semantics.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why undirected structure helps

A full joint table has $K^n-1$ free parameters; clique tables grow only with the clique sizes. For a chain of $n$ binary nodes, $4(n-1)$ potential entries replace $2^n-1$ table entries.

### 3.2 What the partition function does

$Z$ turns relative scores into probabilities and couples all potentials: changing one potential changes every probability. It is cheap on chains (a product of matrices, $O(TK^2)$) and exponential in general. In a CRF it depends on the input $\mathbf{x}$, so it is recomputed for every sentence, and the likelihood gradient needs it through the expected counts.

### 3.3 Sum versus max

The forward algorithm and Viterbi differ only in replacing $\sum$ by $\max$. Sums answer probabilistic questions ($Z$, marginals); maxima answer "which labelling is best". Both rely on the distributive property of the chain.

### 3.4 Why the CRF gradient is observed minus expected

Differentiating $\log Z$ gives the model expectation of each feature count, because $Z$ is a sum of exponentials of weighted counts. Training therefore pushes weights until the model reproduces the empirical counts (moment matching).

### 3.5 Special cases and boundary conditions

Zero transition weights give independent classifiers; log-probability weights give an HMM; $T=1$ gives softmax regression; with no edges $Z$ factorizes over nodes. Non-positive potentials break the equivalence of the Markov properties. Loops raise the cost of exact inference.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Separation implies conditional independence

*Statement.* If $S$ separates $A$ from $B$ in $G$ and $p$ factorizes over cliques, then $X_A\perp X_B\mid X_S$. *Assumptions:* factorization over cliques.

*Proof.* Let $A^*$ be the nodes reachable from $A$ without passing through $S$ and $B^*=V\setminus(A^*\cup S)$, so $B\subseteq B^*$. No edge joins $A^*$ and $B^*$ (otherwise a node of $B^*$ would be reachable from $A$ avoiding $S$), hence no clique contains nodes from both. Each clique lies inside $A^*\cup S$ or inside $B^*\cup S$, so
$$p(\mathbf{x})=\frac1Zg(\mathbf{x}_{A^*},\mathbf{x}_S)\,h(\mathbf{x}_{B^*},\mathbf{x}_S).$$
For fixed $\mathbf{x}_S$ this is a product of a function of $\mathbf{x}_{A^*}$ and a function of $\mathbf{x}_{B^*}$: conditional independence. $\blacksquare$ *Worked check:* chain $X_1-X_2-X_3$ with $S=\{X_2\}$.

### 4.2 The forward recursion and the matrix form of $Z$

Write $Z=\sum_{y_1..y_T}\prod_tM_t(y_{t-1},y_t)$. Pulling out the sum over $y_T$ and defining $\alpha_t(j)=\sum_{y_1..y_{t-1}}\prod_{s\le t}M_s(y_{s-1},y_s)\big|_{y_t=j}$ gives $\alpha_t(j)=\sum_i\alpha_{t-1}(i)M_t(i,j)$ because the only term involving $y_{t-1}$ beyond $\alpha_{t-1}$ is $M_t(y_{t-1},j)$. In matrix form $\boldsymbol\alpha_t^\top=\boldsymbol\alpha_{t-1}^\top M_t$, hence $Z=\mathbf{e}_{\text{START}}^\top M_1\cdots M_T\mathbf{1}$. Each step costs $K^2$, total $O(TK^2)$.

### 4.3 The CRF gradient

Since $Z(\mathbf{x})=\sum_{\mathbf{y}'}\exp(\sum_l\lambda_lF_l(\mathbf{y}',\mathbf{x}))$,
$$\frac{\partial\log Z}{\partial\lambda_k}=\frac1Z\sum_{\mathbf{y}'}F_k(\mathbf{y}',\mathbf{x})\exp\Big(\sum_l\lambda_lF_l\Big)=\sum_{\mathbf{y}'}p(\mathbf{y}'\mid\mathbf{x})F_k=\mathbb{E}[F_k].$$
Therefore $\partial\ell/\partial\lambda_k=\sum_n(F_k^{\text{obs}}-\mathbb{E}[F_k])-\lambda_k/\sigma^2$. The expectation uses the pair marginals: $\mathbb{E}[F_k]=\sum_t\sum_{i,j}p(y_{t-1}=i,y_t=j\mid\mathbf{x})f_k(i,j,\mathbf{x},t)$. Differentiating again gives the Hessian $-\operatorname{Cov}_p[F_k,F_l]$ (plus the penalty), negative semi-definite: $\ell$ is **concave**. *Check:* the program compares this expression with finite differences and they agree to five decimals (Section 5.2).

### 4.4 HMM as a linear-chain CRF

$p(\mathbf{y}\mid\mathbf{x})=\dfrac{p(\mathbf{x},\mathbf{y})}{\sum_{\mathbf{y}'}p(\mathbf{x},\mathbf{y}')}=\dfrac{\exp\big(\sum_t[\log p(y_t\mid y_{t-1})+\log p(x_t\mid y_t)]\big)}{Z(\mathbf{x})}$ with $Z(\mathbf{x})=p(\mathbf{x})$. This is a CRF with transition weights $\log p(y_t\mid y_{t-1})$ and observation weights $\log p(x_t\mid y_t)$.

### 4.5 Why Viterbi needs no normalizer

For any two sequences $p(\mathbf{y}\mid\mathbf{x})/p(\mathbf{y}'\mid\mathbf{x})$ equals the ratio of unnormalized scores because $Z(\mathbf{x})$ cancels, so $\arg\max_{\mathbf{y}}p=\arg\max_{\mathbf{y}}\prod_tM_t$. The maximum over a product of non-negative terms obeys the same recursion as the sum: $\max_i\delta_{t-1}(i)M_t(i,j)$.

---

## 5. Executable Models (Python)

### 5.1 Cliques, factorization and Markov properties

**Pseudocode.**

```text
maximal cliques of the 5-node graph by brute force
chain x1-x2-x3 with psi(agree)=3, psi(differ)=1:
    P <- product of edge potentials / Z
    compare p(x1,x3) with p(x1)p(x3); test given x2
for random positive potentials on the 5-node graph:
    gap(A,B|S) <- max |p(a,b|s) - p(a|s)p(b|s)|
same for a random 4-cycle
```

```python
import itertools
import numpy as np

# --- Figure 1 graph: maximal cliques by brute force
E = {("A","B"),("A","C"),("B","C"),("B","D"),("C","D"),("D","E")}
V = "ABCDE"
adj = lambda u, v: (u, v) in E or (v, u) in E
def is_clique(s):
    return all(adj(u, v) for u, v in itertools.combinations(s, 2))
cl = [set(s) for r in range(2, 6)
      for s in itertools.combinations(V, r) if is_clique(s)]
maxi = [sorted(c) for c in cl if not any(c < o for o in cl)]
print("maximal cliques:", maxi)
sizes = [len(c) for c in maxi]
print("table entries", sum(2 ** s for s in sizes),
      "vs free params", 2 ** 5 - 1)

# --- 3-chain with agreeing potentials: Z, marginals, dependence
psi = np.array([[3., 1.], [1., 3.]])
P = np.zeros((2, 2, 2))
for a, b, c in itertools.product(range(2), repeat=3):
    P[a, b, c] = psi[a, b] * psi[b, c]
Z = P.sum(); P /= Z
print("Z", Z, " p(000) %.4f p(010) %.4f" % (P[0,0,0], P[0,1,0]))
p13 = P.sum(1)
print("p(x1=0,x3=0) %.4f vs product %.4f"
      % (p13[0, 0], p13[0].sum() * p13[:, 0].sum()))
for b in (0, 1):
    c = P[:, b, :] / P[:, b, :].sum()
    print("x2=%d: max |p(x1,x3|x2) - p(x1|x2)p(x3|x2)| = %.1e"
          % (b, np.abs(c - np.outer(c.sum(1), c.sum(0))).max()))

# --- Markov properties checked numerically (random potentials)
def gap(J, A, B, S):
    """max |p(a,b|s) - p(a|s) p(b|s)| for axis lists A, B, S."""
    keep = A + B + S
    drop = tuple(i for i in range(J.ndim) if i not in keep)
    M = J.sum(drop) if drop else J
    order = sorted(keep)
    M = M.transpose([order.index(v) for v in keep])
    M = M.reshape(2 ** len(A), 2 ** len(B), -1)
    g = 0.0
    for s in range(M.shape[2]):
        q = M[:, :, s] / M[:, :, s].sum()
        g = max(g, np.abs(q - np.outer(q.sum(1), q.sum(0))).max())
    return g

rng = np.random.default_rng(2)
r = lambda *s: rng.uniform(0.2, 3, size=s)
J = np.einsum("abc,bcd,de->abcde", r(2,2,2), r(2,2,2), r(2,2))
J /= J.sum()                          # axes 0..4 = A..E
g = gap(J, [0], [3, 4], [1, 2])
print("A _||_ {D,E} | {B,C}: gap %.1e" % g)
g = gap(J, [0, 1, 2], [4], [3])
print("{A,B,C} _||_ E | D:   gap %.1e" % g)
print("A _||_ D, no cond:    gap %.1e" % gap(J, [0], [3], []))
print("A _||_ D | B only:    gap %.1e" % gap(J, [0], [3], [1]))

C4 = np.einsum("ab,bc,cd,da->abcd", r(2,2), r(2,2), r(2,2), r(2,2))
C4 /= C4.sum()                        # 4-cycle X1-X2-X3-X4-X1
g = gap(C4, [0], [2], [1, 3])
print("4-cycle X1,X3 | {X2,X4}: gap %.1e" % g)
print("4-cycle X1,X3 | {X2}:    gap %.4f" % gap(C4, [0], [2], [1]))
```

*Output:*

```text
maximal cliques: [['D', 'E'], ['A', 'B', 'C'], ['B', 'C', 'D']]
table entries 20 vs free params 31
Z 32.0  p(000) 0.2812 p(010) 0.0312
p(x1=0,x3=0) 0.3125 vs product 0.2500
x2=0: max |p(x1,x3|x2) - p(x1|x2)p(x3|x2)| = 0.0e+00
x2=1: max |p(x1,x3|x2) - p(x1|x2)p(x3|x2)| = 0.0e+00
A _||_ {D,E} | {B,C}: gap 2.8e-17
{A,B,C} _||_ E | D:   gap 1.4e-17
A _||_ D, no cond:    gap 1.1e-02
A _||_ D | B only:    gap 1.3e-03
4-cycle X1,X3 | {X2,X4}: gap 5.6e-17
4-cycle X1,X3 | {X2}:    gap 0.0068
```

**Reading the output.** The maximal cliques are $\{D,E\}$, $\{A,B,C\}$ and $\{B,C,D\}$ with $20$ table entries against $31$ free parameters. The chain has $Z=32$, $p(0,0,0)=0.2812$ and $p(0,1,0)=0.0312$; $p(x_1{=}0,x_3{=}0)=0.3125$ differs from the product $0.25$ (marginal dependence) while the conditional gap is $0$. For random positive potentials the dependence gaps are $\approx10^{-17}$ exactly when the set separates (machine zero), and $0.011$ and $0.0013$ otherwise. In the 4-cycle, $\{X_2,X_4\}$ gives gap $\sim10^{-17}$ but $\{X_2\}$ alone leaves $0.0068$.

**Complexity.** $O(2^n)$ for the explicit joint tables used here. **Edge cases:** the gap test requires strictly positive potentials; the numbers $0.011$, $0.0013$ depend on the random seed.

### 5.2 Forward-backward, Viterbi, log space and the gradient check

**Pseudocode.**

```text
enumerate all K^T sequences; Z <- sum of scores
alpha_1 <- phi_1; alpha_t <- phi_t * (alpha_{t-1} psi)
beta_T <- 1; beta_t <- psi (phi_{t+1} * beta_{t+1})
marginal p(y_t) <- alpha_t * beta_t / Z
Viterbi: delta_t(j) <- phi_t(j) max_i delta_{t-1}(i) psi(i,j)
long chain T=2000: log-space forward versus plain product
random small CRF: gradient = observed - expected counts;
    compare with central finite differences
```

```python
import itertools
import numpy as np
from scipy.special import logsumexp

obs = np.array([[4, 1], [1, 3], [3, 2]], float)   # E, O
psi = np.array([[1.0, 2.0], [0.5, 2.0]])
T, K = obs.shape

def score(y):
    s = obs[0, y[0]]
    for t in range(1, T):
        s *= psi[y[t - 1], y[t]] * obs[t, y[t]]
    return s

names = "EO"
tab = {"".join(names[i] for i in y): score(y)
       for y in itertools.product(range(K), repeat=T)}
Zb = sum(tab.values())
print("brute-force Z", Zb)
for k, v in tab.items():
    print(k, v, "%.3f" % (v / Zb))

alpha = np.zeros((T, K)); alpha[0] = obs[0]
for t in range(1, T):
    alpha[t] = obs[t] * (alpha[t - 1] @ psi)
beta = np.ones((T, K))
for t in range(T - 2, -1, -1):
    beta[t] = psi @ (obs[t + 1] * beta[t + 1])
Z = alpha[-1].sum()
print("forward Z", Z, " alpha_3", alpha[2])
print("marginal p(y2):", alpha[1] * beta[1] / Z)
p12 = alpha[0][0] * psi[0, 1] * obs[1, 1] * beta[1][1] / Z
print("p(y1=E, y2=O) %.4f" % p12)

delta = np.zeros((T, K)); back = np.zeros((T, K), int)
delta[0] = obs[0]
for t in range(1, T):
    c = delta[t - 1][:, None] * psi
    back[t] = c.argmax(0); delta[t] = obs[t] * c.max(0)
path = [int(delta[-1].argmax())]
for t in range(T - 1, 0, -1):
    path.append(int(back[t][path[-1]]))
path = path[::-1]
print("viterbi", "".join(names[i] for i in path),
      delta[-1].max(), "p %.4f" % (delta[-1].max() / Z))
ind = obs.argmax(1)
print("independent", "".join(names[i] for i in ind),
      "score", score(ind))

# --- log-space forward on a long chain (plain product underflows)
rng = np.random.default_rng(1)
Tl, Kl = 2000, 5
logM = np.log(rng.uniform(0.01, 0.2, size=(Tl, Kl, Kl)))
a = logM[0, 0]
for t in range(1, Tl):
    a = logsumexp(a[:, None] + logM[t], axis=0)
print("log Z (T=2000) = %.1f" % logsumexp(a))
M = np.exp(logM); v = M[0, 0]
for t in range(1, Tl):
    v = v @ M[t]
print("plain-product Z =", v.sum())

# --- gradient = observed - expected counts, vs finite difference
rng = np.random.default_rng(7)
Kg, Tg, F = 3, 4, 5
feat = rng.integers(0, 2, size=(Tg, Kg, Kg, F)).astype(float)
lam = rng.normal(size=F)
y = [0, 2, 1, 1]
def logZ_and_grad(lam):
    S = feat @ lam                      # S[t,i,j]
    al = np.zeros((Tg, Kg)); al[0] = S[0, 0]
    for t in range(1, Tg):
        al[t] = logsumexp(al[t-1][:, None] + S[t], axis=0)
    be = np.zeros((Tg, Kg))
    for t in range(Tg - 2, -1, -1):
        be[t] = logsumexp(S[t+1] + be[t+1][None, :], axis=1)
    lz = logsumexp(al[-1])
    exp_f = np.zeros(F)
    for t in range(1, Tg):
        pr = np.exp(al[t-1][:, None] + S[t] + be[t][None, :] - lz)
        exp_f += np.einsum("ij,ijf->f", pr, feat[t])
    pr0 = np.exp(S[0, 0] + be[0] - lz)
    exp_f += pr0 @ feat[0, 0]
    return lz, exp_f
obs_f = feat[0, 0, y[0]].copy()
for t in range(1, Tg):
    obs_f += feat[t, y[t-1], y[t]]
lz, ef = logZ_and_grad(lam)
g = obs_f - ef
num = np.zeros(F)
ll = lambda l: (obs_f @ l) - logZ_and_grad(l)[0]
for k in range(F):
    d = np.zeros(F); d[k] = 1e-6
    num[k] = (ll(lam + d) - ll(lam - d)) / 2e-6
print("analytic ", np.round(g, 5))
print("numerical", np.round(num, 5))
```

*Output:*

```text
brute-force Z 196.5
EEE 12.0 0.061
EEO 16.0 0.081
EOE 36.0 0.183
EOO 96.0 0.489
OEE 1.5 0.008
OEO 2.0 0.010
OOE 9.0 0.046
OOO 24.0 0.122
forward Z 196.5  alpha_3 [ 58.5 138. ]
marginal p(y2): [0.16030534 0.83969466]
p(y1=E, y2=O) 0.6718
viterbi EOO 96.0 p 0.4885
independent EOE score 36.0
log Z (T=2000) = -1299.6
plain-product Z = 0.0
analytic  [ 1.23629  1.14491  0.41566  0.12307 -0.73459]
numerical [ 1.23629  1.14491  0.41566  0.12307 -0.73459]
```

**Reading the output.** Brute force and the forward algorithm both give $Z=196.5$ and $\alpha_3=(58.5,138)$. The marginal $p(y_2)=(0.160,0.840)$ and $p(y_1{=}E,y_2{=}O)=0.6718$. Viterbi returns EOO with score $96$ and probability $0.4885$, whereas the independent labelling is EOE with score $36$. On a chain of $2000$ positions the plain product underflows to exactly $0.0$ but the log-space recursion gives $\log Z=-1299.6$. The analytic gradient (observed minus expected counts) equals the numerical one to five decimals.

**Complexity.** $O(TK^2)$ per recursion (the enumeration is $O(TK^T)$). **Edge cases:** ties in `argmax` go to the lowest index; for $T=1$ the loops are skipped.

### 5.3 Training a small CRF for entity tagging

**Pseudocode.**

```text
tags O,B,I; token types low, Cap, punct
weights: W[type, tag] (state), A[tag, tag] (transition), S[tag]
repeat 400 times:
    for each training sentence: forward-backward in log space
        gradient += observed counts - expected counts
    gradient -= lam * weights            # L2 penalty
    weights += 0.1 * gradient
decode with Viterbi; compare with the argmax of state scores
count: K^T sequences versus T K^2 steps for T=40, K=9
```

```python
import numpy as np
from scipy.special import logsumexp

# tags: 0=O 1=B 2=I ; token types: 0=low 1=Cap 2=punct
DATA = [
    ([1, 1, 0, 0, 1], [1, 2, 0, 0, 1]),
    ([0, 1, 1, 0, 2], [0, 1, 2, 0, 0]),
    ([1, 0, 0, 1, 1], [1, 0, 0, 1, 2]),
    ([0, 0, 1, 0, 2], [0, 0, 1, 0, 0]),
    ([1, 1, 1, 0, 2], [1, 2, 2, 0, 0]),
    ([0, 1, 0, 1, 1], [0, 1, 0, 1, 2]),
    ([1, 0, 1, 1, 0], [0, 0, 1, 2, 0]),
    ([0, 0, 0, 0, 2], [0, 0, 0, 0, 0]),
]
K, V = 3, 3

def scores(x, W, A, S):
    """emission[t,j] = W[x_t,j]; start S[j]; trans A[i,j]."""
    em = W[x]
    em = em.copy(); em[0] += S
    return em

def fwd_bwd(em, A):
    T = len(em)
    al = np.zeros((T, K)); al[0] = em[0]
    for t in range(1, T):
        al[t] = em[t] + logsumexp(al[t-1][:, None] + A, axis=0)
    be = np.zeros((T, K))
    for t in range(T - 2, -1, -1):
        be[t] = logsumexp(A + (em[t+1] + be[t+1])[None, :], axis=1)
    return al, be, logsumexp(al[-1])

def loglik_grad(W, A, S, lam):
    gW, gA, gS = (np.zeros_like(W), np.zeros_like(A),
                  np.zeros_like(S))
    ll = 0.0
    for x, y in DATA:
        em = scores(x, W, A, S)
        al, be, lz = fwd_bwd(em, A)
        sc = em[0, y[0]] + sum(A[y[t-1], y[t]] + em[t, y[t]]
                               for t in range(1, len(x)))
        ll += sc - lz
        gS[y[0]] += 1; gW[x[0], y[0]] += 1
        for t in range(1, len(x)):
            gA[y[t-1], y[t]] += 1; gW[x[t], y[t]] += 1
        mg = np.exp(al + be - lz)          # p(y_t = j | x)
        gS -= mg[0]
        for t in range(len(x)):
            gW[x[t]] -= mg[t]
        for t in range(1, len(x)):
            gA -= np.exp(al[t-1][:, None] + A
                         + (em[t] + be[t])[None, :] - lz)
    ll -= lam * (W**2).sum() / 2 + lam * (A**2).sum() / 2
    return ll, gW - lam * W, gA - lam * A, gS

def viterbi(em, A):
    T = len(em); d = em[0].copy(); bk = np.zeros((T, K), int)
    for t in range(1, T):
        c = d[:, None] + A
        bk[t] = c.argmax(0); d = em[t] + c.max(0)
    p = [int(d.argmax())]
    for t in range(T - 1, 0, -1):
        p.append(int(bk[t][p[-1]]))
    return p[::-1]

W = np.zeros((V, K)); A = np.zeros((K, K)); S = np.zeros(K)
for it in range(401):
    ll, gW, gA, gS = loglik_grad(W, A, S, 0.05)
    if it in (0, 10, 50, 400):
        print("iter %3d  penalised log-lik %8.3f" % (it, ll))
    W += 0.1 * gW; A += 0.1 * gA; S += 0.1 * gS
print("transition A (rows from O,B,I; cols to O,B,I):")
print(np.round(A, 2))

names = "OBI"
test = [0, 1, 1, 0]                      # low Cap Cap low
em = scores(test, W, A, S)
print("CRF decode        :", "".join(names[i]
      for i in viterbi(em, A)))
print("independent argmax:", "".join(names[i]
      for i in em.argmax(1)))
em2 = scores([1, 1, 0], W, A, S)
print("CRF  Cap Cap low  :", "".join(names[i]
      for i in viterbi(em2, A)))
_, _, lz = fwd_bwd(em2, A)
print("log Z(x) = %.3f" % lz)

# --- enumeration vs dynamic programming
T, Kt = 40, 9
print("sequences %.2e vs T*K^2 = %d"
      % (float(Kt) ** T, T * Kt**2))
```

*Output:*

```text
iter   0  penalised log-lik  -43.944
iter  10  penalised log-lik   -6.460
iter  50  penalised log-lik   -4.173
iter 400  penalised log-lik   -3.793
transition A (rows from O,B,I; cols to O,B,I):
[[ 1.46  1.31 -2.6 ]
 [-0.23 -1.95  2.02]
 [ 0.18 -1.26  1.07]]
CRF decode        : OBIO
independent argmax: OIIO
CRF  Cap Cap low  : BIO
log Z(x) = 9.436
sequences 1.48e+38 vs T*K^2 = 3240
```

**Reading the output.** The penalized log-likelihood rises from $-43.94$ at zero weights to $-3.79$. The learned transitions have $A(O\to I)=-2.60$ (strongly forbidden), $A(B\to I)=2.02$ and $A(I\to B)=-1.26$, matching the BIO grammar. For "low Cap Cap low" the CRF decodes O B I O, whereas taking the best state score per token ignores transitions and returns O I I O, which is invalid because an entity starts with I. Enumeration would need $1.48\times10^{38}$ sequences against $3240$ dynamic-programming steps.

**Complexity.** $O(NTK^2)$ per iteration. **Edge cases:** without the penalty, weights for events never seen in training could diverge; the toy data set is tiny and results depend on it.

---

## 6. Worked Examples and Problem Solving

### 6.1 A two-label CRF: $Z$, Viterbi and marginals

**Problem.** A two-label CRF marks tokens as entity (E) or outside (O) for $\mathbf{x}=$ ("Mary", "visited", "Paris"). (a) Write the model and count candidate sequences. (b) Compute $Z$ by brute force and by the forward algorithm. (c) Find the Viterbi sequence and compare it with independent labelling. (d) Compute $p(y_2\mid\mathbf{x})$ and $p(y_1=E,y_2=O\mid\mathbf{x})$. (e) State the complexities.

**Given.** $M_1(\text{START},j)=\phi_1(j)$ and $M_t(i,j)=\psi(i,j)\phi_t(j)$ for $t\ge2$.

| Token | $\phi_t(E)$ | $\phi_t(O)$ |
|:--|:--|:--|
| 1: Mary | 4 | 1 |
| 2: visited | 1 | 3 |
| 3: Paris | 3 | 2 |

| $\psi(i,j)$ | $j=E$ | $j=O$ |
|:--|:--|:--|
| $i=E$ | 1 | 2 |
| $i=O$ | 0.5 | 2 |

**(a)** $p(\mathbf{y}\mid\mathbf{x})=\frac1{Z}\phi_1(y_1)\psi(y_1,y_2)\phi_2(y_2)\psi(y_2,y_3)\phi_3(y_3)$; $K^T=2^3=8$ sequences.

**(b)** Example: EOO scores $4\cdot2\cdot3\cdot2\cdot2=96$.

| Sequence | Score | Probability |
|:--|:--|:--|
| EEE | 12 | 0.061 |
| EEO | 16 | 0.081 |
| EOE | 36 | 0.183 |
| **EOO** | 96 | **0.489** |
| OEE | 1.5 | 0.008 |
| OEO | 2 | 0.010 |
| OOE | 9 | 0.046 |
| OOO | 24 | 0.122 |

$Z=196.5$. Forward: $\alpha_1=(4,1)$; $\alpha_2(E)=1\cdot[4\cdot1+1\cdot0.5]=4.5$, $\alpha_2(O)=3\cdot[4\cdot2+1\cdot2]=30$; $\alpha_3(E)=3\cdot[4.5+30\cdot0.5]=58.5$, $\alpha_3(O)=2\cdot[4.5\cdot2+30\cdot2]=138$; $Z=196.5$.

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

*Figure 4. Trellis: edge labels are $\psi(i,j)$, node labels the forward values; every left-to-right path is a label sequence.*

**(c)** $\delta_1=(4,1)$; $\delta_2(E)=1\cdot\max(4,0.5)=4$, $\delta_2(O)=3\cdot\max(8,2)=24$ (both from E); $\delta_3(E)=3\cdot\max(4,12)=36$ (from O), $\delta_3(O)=2\cdot\max(8,48)=96$ (from O). Backtracking gives $\hat{\mathbf{y}}=(E,O,O)$, probability $96/196.5=0.489$. Independent labelling picks the larger $\phi_t$ at each token, E, O, E, with score $36$ (probability $0.183$): the penalty $\psi(O,E)=0.5$ changes the answer.

**(d)** $\beta_3=(1,1)$, $\beta_2(E)=1\cdot3+2\cdot2=7$, $\beta_2(O)=0.5\cdot3+2\cdot2=5.5$. $p(y_2=E)=\frac{4.5\cdot7}{196.5}=0.160$, $p(y_2=O)=\frac{30\cdot5.5}{196.5}=0.840$. $p(y_1=E,y_2=O)=\frac{4\cdot2\cdot3\cdot5.5}{196.5}=0.672$, equal to $0.183+0.489$ from the table.

**(e)** Brute force $O(TK^T)$ ($24$ steps here, exponential in $T$); forward, backward, Viterbi $O(TK^2)$.

**Interpretation.** The probabilistic reading (marginals, confidence) and the decoding reading (best sequence) both come from the same potentials; Section 5.2 reproduces every number.

### 6.2 Reading independences and a factorization from a graph

**Problem.** For Figure 2 write the factorization, list the Markov blanket of $B$, and state which of $A\perp D\mid\{B,C\}$ and $A\perp D\mid\{B\}$ hold.

**Solution.** $p=\frac1Z\psi_1(a,b,c)\psi_2(b,c,d)\psi_3(d,e)$. The neighbours of $B$ are $A,C,D$, so the Markov blanket is $\{A,C,D\}$. Every path from $A$ to $D$ goes through $B$ or $C$ ($A-B-D$, $A-C-D$, $A-B-C-D$), so $\{B,C\}$ separates them and $A\perp D\mid\{B,C\}$ holds. The set $\{B\}$ alone leaves the path $A-C-D$ open, so independence need not hold (Section 5.1 gives a gap of $0.0013$ for one random model).

### 6.3 Probability of a sequence from the HMM-as-CRF view

**Problem.** In the chain with $\psi(\text{agree})=3$, $\psi(\text{differ})=1$ what is the most probable assignment of $(x_1,x_2,x_3)$ and its probability?

**Solution.** Each assignment scores $\psi(x_1,x_2)\psi(x_2,x_3)$. All-equal assignments (000, 111) score $3\cdot3=9$; others score $3$ or $1$. The maximum is $9$ and there are two maximizers, so each has probability $9/32=0.281$ and together $0.5625$.

---

## 7. Comparative Analysis

### 7.1 Directed versus undirected models

See the table in Section 2.1. The fundamental difference: directed factors are normalized conditionals (so $Z=1$) and read causally; undirected factors are unnormalized compatibilities that need $Z$, which allows symmetric and cyclic interactions.

### 7.2 Independent classifier, HMM and CRF

See Section 2.9. The crux is what is modelled and how normalization is done: the CRF models only $p(\mathbf{y}\mid\mathbf{x})$ and normalizes globally, which is what allows rich overlapping features and avoids label bias.

### 7.3 Sum-product versus max-product

| | Forward / forward-backward | Viterbi |
|:--|:--|:--|
| Operation | sum over predecessors | max over predecessors |
| Result | $Z$, marginals | best sequence |
| Needs $Z$? | it computes it | no |
| Complexity | $O(TK^2)$ | $O(TK^2)$ |

### 7.4 Per-token argmax versus Viterbi

Per-token argmax of the marginals maximizes the expected number of correct tokens but can output a sequence that is invalid or improbable as a whole; Viterbi maximizes the probability of the entire sequence.

---

## 8. Real-World Applications and Case Studies

**Named-entity recognition and POS tagging.** CRFs with word-shape, suffix, dictionary and context features were the standard before neural models and remain a strong baseline.

**Neural-CRF taggers.** A neural encoder produces the state scores and a CRF layer learns the transitions, so that decoding yields valid BIO sequences *(supplementary)*.

**Image and spatial models.** Grid-structured Markov random fields for denoising and segmentation, with pairwise potentials favouring agreeing neighbours.

**Bioinformatics.** Gene finding and protein secondary-structure labelling as sequence labelling.

**Complete scenario.** For a news NER system: tokenize, extract state features (shape, suffix, gazetteer membership, neighbouring words), add transition features over BIO tags, train with L-BFGS and an $L_2$ penalty (each iteration runs forward-backward on every sentence), decode with Viterbi, and keep marginals as confidence scores. The $O(TK^2)$ cost makes this practical for long documents.

**Limitations.** Hand-designed features, first-order label dependence, expensive training and no semantic understanding beyond the features.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Potentials are not probabilities, and in a CRF $Z(\mathbf{x})$ depends on the input. Students forget to divide by $Z$ (so "probabilities" exceed $1$), reuse one $Z$ for different sentences or multiply local normalizers together. Viterbi needs only the unnormalized scores but any probability needs $Z(\mathbf{x})$ from the forward algorithm.

> **Watch Out:** Mixing up sum and max. The forward algorithm uses **sum** ($Z$, marginals), Viterbi uses **max** (best sequence). Also the most probable sequence is not the sequence of individually most probable labels: in Section 5.3 the per-token argmax gives the invalid O I I O.

> **Watch Out:** "No edge" does not mean "independent". Non-adjacent nodes are independent only given a separating set. In the three-node chain $X_1$ and $X_3$ are dependent marginally ($0.3125\ne0.25$) and independent only given $X_2$. In the 4-cycle, $\{X_2\}$ alone does not separate $X_1$ from $X_3$.

> **Watch Out:** Assuming the factorization uses all pairwise edges rather than maximal cliques. A model with a size-3 clique potential is more general than one with its three pairwise potentials.

> **Watch Out:** Forgetting that the CRF gradient needs expected counts under the *current model*, not just the observed counts. Using observed counts alone gives no learning signal; at the optimum the two match (moment matching, before regularization).

> **Watch Out:** Multiplying many potentials directly. For long sequences the product underflows to $0.0$ (Section 5.2 at $T=2000$); use log space and log-sum-exp.

> **Watch Out:** Confusing a CRF with an HMM. A CRF models $p(\mathbf{y}\mid\mathbf{x})$, may use arbitrary overlapping features and has unconstrained weights; an HMM models the joint, with each $x_t$ depending only on $y_t$. The HMM is a constrained CRF, not the other way round.

---

## 10. Exam-Oriented Questions and Solved Problems

(The worked example of Section 6.1 is a model Viterbi/forward answer.)

### Q1 (graph interpretation)

An undirected graph on binary $X_1,\dots,X_4$ has edges $1-2$, $2-3$, $3-4$, $4-1$. (a) List the maximal cliques and write the joint. (b) Which conditional independences hold? (c) Does $\{X_2\}$ separate $X_1$ from $X_3$? (d) Count table entries versus a full table.

**Solution.** (a) No triangles, so the maximal cliques are the four edges: $p=\frac1Z\psi_{12}\psi_{23}\psi_{34}\psi_{41}$. (b) $X_1\perp X_3\mid\{X_2,X_4\}$ and $X_2\perp X_4\mid\{X_1,X_3\}$ (the pairwise statements; verified numerically in Section 5.1). (c) No: the path $1-4-3$ avoids $X_2$, so both $X_2$ and $X_4$ are needed. (d) Four $2\times2$ tables give $16$ entries against $2^4-1=15$ free parameters: no saving for so small a graph; for a chain of $n$ binary nodes $4(n-1)$ versus $2^n-1$.

### Q2 (gradient of the CRF log-likelihood)

A one-token CRF has labels $\{A,B,C\}$, features $f_1=\mathbb{1}[y=A]$, $f_2=\mathbb{1}[y=B]$, weights $\lambda_1=\ln2$, $\lambda_2=0$ and true label $A$. Compute $p$, the log-likelihood and the gradient; relate to Module 1.

**Solution.** Scores: A $e^{\ln2}=2$, B $1$, C $1$; $Z=4$, $p=(0.5,0.25,0.25)$. $\ell=\ln2-\ln4=-0.693$. Gradient: $\partial\ell/\partial\lambda_1=1-0.5=0.5$, $\partial\ell/\partial\lambda_2=0-0.25=-0.25$. Gradient ascent raises $\lambda_1$ and lowers $\lambda_2$. With $T=1$ the CRF is softmax regression and the gradient is "one-hot minus probabilities", the negative of the cross-entropy gradient $\mathbf{p}-\mathbf{y}$ from Module 1.

### Q3 (HMM as a CRF)

An HMM has $\boldsymbol\pi=(0.6,0.4)$, $P(S_1\to S_1)=0.7$, $P(S_1\to S_2)=0.3$, $P(S_2\to S_1)=0.4$, $P(S_2\to S_2)=0.6$, emissions $P(a\mid S_1)=0.9$, $P(b\mid S_1)=0.1$, $P(a\mid S_2)=0.2$, $P(b\mid S_2)=0.8$. For $\mathbf{x}=(a,b)$ find $p(\mathbf{y}\mid\mathbf{x})$ for all four sequences, $Z(\mathbf{x})$, the best sequence, and explain why this is a CRF.

**Solution.** $p(\mathbf{x},\mathbf{y})=\pi_{y_1}P(a\mid y_1)P(y_1\to y_2)P(b\mid y_2)$:

| $\mathbf{y}$ | Computation | $p(\mathbf{x},\mathbf{y})$ | $p(\mathbf{y}\mid\mathbf{x})$ |
|:--|:--|:--|:--|
| $S_1S_1$ | $0.6\cdot0.9\cdot0.7\cdot0.1$ | 0.0378 | 0.181 |
| $S_1S_2$ | $0.6\cdot0.9\cdot0.3\cdot0.8$ | 0.1296 | **0.620** |
| $S_2S_1$ | $0.4\cdot0.2\cdot0.4\cdot0.1$ | 0.0032 | 0.015 |
| $S_2S_2$ | $0.4\cdot0.2\cdot0.6\cdot0.8$ | 0.0384 | 0.184 |

The sum $p(\mathbf{x})=0.209$ is the CRF normalizer $Z(\mathbf{x})$ when the weights are the log-probabilities; the best sequence is $S_1S_2$ ($0.620$). It is a linear-chain CRF because $p(\mathbf{y}\mid\mathbf{x})\propto\exp(\sum_t[\log P(y_t\mid y_{t-1})+\log P(x_t\mid y_t)])$; a general CRF has free real weights and can add features (suffixes, neighbouring words) that an HMM cannot represent without a model of $p(\mathbf{x})$.

### Q4 (Markov blanket and separation)

In Figure 2 which nodes must be observed to make $E$ independent of everything else, and does $\{C\}$ separate $A$ from $E$?

**Solution.** The Markov blanket of $E$ is $\{D\}$ (its only neighbour), so observing $D$ makes $E$ independent of $A,B,C$. $\{C\}$ does not separate $A$ from $E$ because of the path $A-B-D-E$; $\{D\}$ does separate them.

---

## 11. Independent Practice Questions

1. An undirected graph on binary variables $A,\dots,F$ has edges $A-B$, $B-C$, $C-A$, $C-D$, $D-E$, $E-F$, $F-D$. (a) List all cliques of size 3 and all maximal cliques, and write the factorized joint distribution. (b) Give the Markov blanket of $C$. (c) Does $\{C\}$ separate $\{A,B\}$ from $\{D,E,F\}$? Does $\{D\}$ separate $A$ from $E$? State the conditional independence each separation implies, and prove one of them from your factorization. (d) Compare the number of potential-table entries with the number of free parameters of a full joint table.

2. A linear-chain CRF with tags $\{N,V\}$ has $T=3$ and no start potential. The observation potentials are $\phi_1=(3,1)$, $\phi_2=(1,4)$, $\phi_3=(2,2)$ for $(N,V)$, and the transition potentials are $\psi(N,N)=1$, $\psi(N,V)=3$, $\psi(V,N)=2$, $\psi(V,V)=0.5$. (a) Compute $Z(\mathbf{x})$ with the forward algorithm and check it by enumerating all eight sequences. (b) Find the Viterbi sequence and its probability. (c) Compute $p(y_2=N\mid\mathbf{x})$ and $p(y_2=V,y_3=N\mid\mathbf{x})$. (d) Decide whether the sequence of per-position most probable labels equals the Viterbi sequence.

3. You must build a CRF-based named-entity recogniser for news text with the tags B-PER, I-PER, B-LOC, I-LOC, B-ORG, I-ORG and O ($K=7$). (a) Propose at least six state-feature templates and four transition constraints, and say which weights should be strongly negative and why. (b) Explain, with an example sentence, how your CRF would behave differently from an independent per-token classifier and from an HMM. (c) For a sentence of $T=30$ tokens, compare the number of operations of enumerating all label sequences with that of the forward algorithm. (d) Describe how the training objective is regularized, what is computed at each gradient step, and why training is concave.

4. A chain of four binary variables $X_1-X_2-X_3-X_4$ has the same edge potential $\psi(0,0)=\psi(1,1)=5$, $\psi(0,1)=\psi(1,0)=1$ on every edge. (a) Compute $Z$ using the transfer matrix $\begin{bmatrix}5&1\\1&5\end{bmatrix}$. (b) Find $P(X_1=X_4)$. (c) State which conditional independences hold and explain why $X_1$ and $X_4$ are nevertheless dependent.

5. A two-token CRF ($T=2$, no start potential) has labels $\{0,1\}$ and two features: $f_1(y_1,y_2)=\mathbb{1}[y_1=y_2]$ and $f_2(y_t)=\mathbb{1}[y_t=1]$ summed over both positions, with weights $\lambda_1=\ln3$ and $\lambda_2=0$. The true labelling is $(1,1)$. (a) Compute $Z$ and the probability of every labelling. (b) Compute the log-likelihood of $(1,1)$ and the gradient with respect to $\lambda_1$ and $\lambda_2$ as observed minus expected counts. (c) Predict the direction in which each weight moves and say what the model's expected counts equal at the optimum.

---

## 12. Quick Revision Sheet

### Foundations

| Item | Key fact |
|:--|:--|
| Model | nodes = variables, edges = direct dependencies; Markov random field = Markov network |
| Clique / maximal clique | fully connected subset / cannot be enlarged |
| Potential | $\psi_C\ge0$, compatibility score, **not** a probability |
| Joint | $p=\frac1Z\prod_C\psi_C$, $Z=\sum_{\mathbf{x}}\prod_C\psi_C$ |
| Energy form | $\psi=e^{-E}$; log-linear: $E=-\sum\lambda_kf_k$ |
| Hammersley-Clifford | positive $p$ obeys the graph's Markov properties iff it factorizes over cliques |
| Separation | $S$ separates $A,B$ $\Rightarrow X_A\perp X_B\mid X_S$ |
| Markov properties | global $\Rightarrow$ local (neighbours) $\Rightarrow$ pairwise (non-adjacent given the rest) |
| Parameters | clique tables vs $K^n-1$ |
| Directed vs undirected | normalized conditionals, $Z=1$, d-separation vs potentials, $Z$, graph separation |

### Linear-chain CRF

| Item | Formula or rule |
|:--|:--|
| Model | $p(\mathbf{y}\mid\mathbf{x})=\frac1{Z(\mathbf{x})}\exp(\sum_t\sum_k\lambda_kf_k(y_{t-1},y_t,\mathbf{x},t))$ |
| Normalizer | $Z(\mathbf{x})=\mathbf{e}_{\text{START}}^\top M_1\cdots M_T\mathbf{1}$, depends on $\mathbf{x}$ |
| Features | state $f(y_t,\mathbf{x},t)$; transition $f(y_{t-1},y_t)$ |
| Forward | $\alpha_t(j)=\sum_i\alpha_{t-1}(i)M_t(i,j)$; $Z=\sum_j\alpha_T(j)$ |
| Backward | $\beta_t(i)=\sum_jM_{t+1}(i,j)\beta_{t+1}(j)$ |
| Marginals | $p(y_t=j\mid\mathbf{x})=\alpha_t\beta_t/Z$; pairs $\alpha_{t-1}M_t\beta_t/Z$ |
| Viterbi | $\delta_t(j)=\max_i\delta_{t-1}(i)M_t(i,j)$ with backpointers, no $Z$ |
| Objective | $\sum_n[\sum_k\lambda_kF_k-\log Z]-\sum_k\lambda_k^2/(2\sigma^2)$ |
| Gradient | observed counts $-$ expected counts $-\lambda_k/\sigma^2$; concave |
| Complexity | forward, backward, Viterbi $O(TK^2)$; brute force $O(TK^T)$; training pass $O(NTK^2)$ |

| | Independent | HMM | CRF |
|:--|:--|:--|:--|
| Models | $\prod p(y_t\mid\mathbf{x},t)$ | $p(\mathbf{x},\mathbf{y})$ | $p(\mathbf{y}\mid\mathbf{x})$ |
| Label dependency | none | first order | first order |
| Features | rich | restricted | rich, overlapping |
| Normalization | per token | local | global |
| Training | easy | counting | iterative, concave |

### NLP

- Sequence labelling: tokens $\to$ tags; POS tagging; NER with BIO.
- State features describe a word and its context; transition features enforce valid sequences (O $\to$ I gets a very negative weight).
- $K^T$ versus $TK^2$ makes exact inference practical.

### Decision rules and traps

- Probability or $Z$: **sum** (forward). Best labelling: **max** (Viterbi). Confidence at a position: forward-backward marginals.
- Independence in an undirected graph needs a separating set; no edge only implies independence given the rest.
- Rich features with labels: CRF. Model $p(\mathbf{x})$ or train by counting: HMM.
- At the optimum the model's expected counts equal the observed counts (before regularization).
- Use log space for long sequences.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Module 1: probability, conditional independence, likelihood, gradients, log-sum-exp.

**Where this leads.**

| Later topic | Connection |
|:--|:--|
| Module 3 (sequence prediction) | HMM/CRF as precursors of RNN taggers; neural-CRF layers |
| Module 4 (generation) | energy-based and undirected latent models (e.g. restricted Boltzmann machines) |
| Module 5 | learned representations replace hand-designed CRF features |

**Suggested reading.**

- J. Lafferty, A. McCallum, F. Pereira, "Conditional Random Fields: Probabilistic Models for Segmenting and Labeling Sequence Data", ICML 2001.
- C. Sutton and A. McCallum, "An Introduction to Conditional Random Fields", Foundations and Trends in Machine Learning, 2012.
- D. Koller and N. Friedman, *Probabilistic Graphical Models* (Markov networks, Chapters 4 and 20).
- C. M. Bishop, *Pattern Recognition and Machine Learning*, Chapter 8.
- D. Jurafsky and J. H. Martin, *Speech and Language Processing* (sequence labelling, CRFs).
