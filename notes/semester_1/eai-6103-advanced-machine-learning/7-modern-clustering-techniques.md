# Modern Clustering Techniques

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** Clustering is sorting a pile of unlabelled objects into groups so that things in the same group look alike and things in different groups look different, without anyone telling the algorithm what the groups are. "Alike" can mean *close to a common centre*, *linked through a chain of neighbours*, or *living in the same crowded region*, and each of these meanings gives a different algorithm and a different answer on the same data.

**Notation.** $X=\{\mathbf{x}_1,\dots,\mathbf{x}_n\}\subset\mathbb{R}^d$ is the data, $K$ the number of clusters, $C_k$ cluster $k$ with $n_k=\lvert C_k\rvert$ points and mean $\boldsymbol\mu_k$, $\boldsymbol\mu$ the global mean, $d(\cdot,\cdot)$ a distance, $J$ the k-means objective. Parts marked *(supplementary)* go beyond the listed syllabus bullets. Module 1 (Gaussians, maximum likelihood) and Module 5 (embeddings, cosine similarity) are assumed.

## 1. Introduction and Overview

**What the topic is about.** Unsupervised grouping of data: the formulation and objectives, distances and scaling, the main algorithm families (centroid, hierarchical, density, model-based), the problems of high dimensions, how to validate a clustering without labels, and how to compare algorithms.

**Why it matters.** Customer segmentation, document and image grouping, anomaly detection and exploratory analysis all start from clustering; it is also a building block of deep and self-supervised pipelines (clustering embeddings).

**Problem addressed.** With no ground-truth labels, "good" has no single definition. The objective and the distance together define what a cluster is, so choosing a method is a modelling decision.

**Prerequisites.** Euclidean distance and means, Gaussian densities, expectation and likelihood, cosine similarity (Module 5).

**Major components.**

```mermaid
flowchart TD
    A["Clustering"] --> B["Partitional"]
    A --> C["Hierarchical"]
    A --> D["Density-based"]
    B --> B1["Centroid: k-means, k-medoids"]
    B --> B2["Model-based: Gaussian mixture, EM"]
    C --> C1["Agglomerative, bottom-up"]
    C --> C2["Divisive, top-down"]
    D --> D1["DBSCAN"]
    D --> D2["OPTICS, HDBSCAN"]
```

*Figure 1. Taxonomy of the clustering methods in this module.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Clustering problem formulation and unsupervised objectives

**Definition.** Given unlabelled data $X$, **clustering** finds a grouping $\mathcal{C}=\{C_1,\dots,C_K\}$ such that points in the same cluster are more similar to one another than to points in other clusters.

**Intuition.** Sort a pile of photographs into albums without being told the album names.

**Purpose and significance.** It reveals structure, compresses data into prototypes and creates pseudo-labels for later steps.

**Detailed explanation.** There is no ground-truth label to minimize error against, so the notion of a good cluster comes entirely from the *objective* and the *similarity measure*. Different objectives encode different assumptions. For centroid methods the central quantity is the **scatter decomposition** (derived in Section 4.1): the total scatter $T$ splits into within-cluster scatter $W$ and between-cluster scatter $B$, with $T$ fixed, so minimizing $W$ is the same as maximizing $B$.

**Types and classifications.**

| Output type | Meaning | Example |
|:--|:--|:--|
| **Hard partition** | each point in exactly one cluster, $C_i\cap C_j=\emptyset$ | k-means |
| **Soft / fuzzy** | membership probabilities $\gamma_{ik}$ with $\sum_k\gamma_{ik}=1$ | Gaussian mixture |
| **Hierarchical** | a nested tree of partitions | agglomerative clustering |
| **Partial with noise** | some points belong to no cluster | DBSCAN |

| Family | What a cluster is | Objective or principle |
|:--|:--|:--|
| Centroid | points close to a representative centre | minimize within-cluster squared distance |
| Hierarchical | a node in a merge tree | greedy merging by a linkage rule |
| Density | a dense region separated by sparse regions | density-reachability |
| Model-based | samples from one mixture component | maximize likelihood |
| Graph / spectral *(supplementary)* | a well-connected subgraph | minimize graph cut |

**Formulation.**
$$\underbrace{\sum_{k}\sum_{i\in C_k}\lVert\mathbf{x}_i-\boldsymbol\mu\rVert^2}_{T}=\underbrace{\sum_k\sum_{i\in C_k}\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2}_{W}+\underbrace{\sum_kn_k\lVert\boldsymbol\mu_k-\boldsymbol\mu\rVert^2}_{B}.$$
*Legend:* $\boldsymbol\mu_k$ cluster mean, $\boldsymbol\mu$ global mean, $n_k$ cluster size. *Meaning:* total variation equals unexplained plus explained variation, the same split as in regression. *Reasoning:* Section 4.1. *Assumptions:* Euclidean geometry. *Use:* justify k-means and indices such as Calinski-Harabasz. *Example:* for the seven points of Worked Example 1 and the final partition, $T=37.071=8.525+28.546$ (Section 5.1).

**Short example.** Six customers described by (spend, visits) fall into "occasional" and "frequent" groups that nobody named in advance.

**Visual representation.** The two taxonomy tables above and Figure 1; read them as "different rows, different definition of a cluster".

**Practical relevance.** Segmentation, exploratory analysis, and vector quantization.

### 2.2 Similarity, distance measures and feature scaling

**Definition.** A **metric** $d$ satisfies $d(\mathbf{x},\mathbf{y})\ge0$, $d(\mathbf{x},\mathbf{y})=0\Leftrightarrow\mathbf{x}=\mathbf{y}$, symmetry, and the triangle inequality $d(\mathbf{x},\mathbf{z})\le d(\mathbf{x},\mathbf{y})+d(\mathbf{y},\mathbf{z})$. **Feature scaling** rescales features so that each contributes comparably to distances.

**Intuition.** A clustering algorithm only sees pairwise distances; if one feature is measured in dollars and another in years, the dollars decide everything.

**Purpose and significance.** The distance is the most influential modelling choice, often more than the algorithm.

**Detailed explanation.** Distances add contributions from every feature, so a large-unit feature dominates. Three people described by (age, income) are $A=(25,50000)$, $B=(45,52000)$, $C=(30,90000)$. Raw Euclidean distances are $d(A,B)=2000.1$ and $d(A,C)=40000$, so $A$ is "closest" to $B$ although they are 20 years apart. After z-scoring the distances are $2.36$ and $2.25$, and $A$ is closest to $C$; min-max scaling gives $1.001$ and $1.031$ (again closest to $B$, so different scalings can disagree on near-ties). Scaling statistics must be computed on the fitting data and reused for new points.

**Types and classifications.**

| Measure | Formula | Use when |
|:--|:--|:--|
| Euclidean ($L_2$) | $\sqrt{\sum_j(x_j-y_j)^2}$ | comparably scaled continuous features; k-means, Ward |
| Manhattan ($L_1$) | $\sum_j\lvert x_j-y_j\rvert$ | outlier-robust, grid-like or high-dimensional data |
| Minkowski ($L_p$) | $\big(\sum_j\lvert x_j-y_j\rvert^p\big)^{1/p}$ | generalizes the two above |
| Cosine distance | $1-\dfrac{\mathbf{x}^\top\mathbf{y}}{\lVert\mathbf{x}\rVert\lVert\mathbf{y}\rVert}$ | text and embeddings: direction matters, length does not |
| Mahalanobis | $\sqrt{(\mathbf{x}-\mathbf{y})^\top\Sigma^{-1}(\mathbf{x}-\mathbf{y})}$ | correlated features; equals Euclidean when $\Sigma=I$ |
| Hamming / Jaccard | fraction of differing bits / $1-\frac{\lvert A\cap B\rvert}{\lvert A\cup B\rvert}$ | binary, categorical or set data |
| Gower *(supplementary)* | mean of per-feature normalized dissimilarities | mixed numeric and categorical |

Scaling options: **z-score** $x'_j=(x_j-\bar x_j)/s_j$; **min-max** $x'_j=(x_j-\min_j)/(\max_j-\min_j)$ (sensitive to outliers); **whitening** (removes correlations too).

**Formulation.** For unit vectors $\lVert\mathbf{x}-\mathbf{y}\rVert^2=2-2\cos\theta$ (Module 5). *Legend:* $\Sigma$ the data covariance, $\theta$ the angle. *Meaning:* clustering normalized embeddings with cosine or with Euclidean distance is the same. *Reasoning:* expand the square. *Assumptions:* unit length. *Use:* embedding clustering. *Example:* for correlated data with correlation $0.9$, the points $\mathbf{a}=(2,2)$ and $\mathbf{b}=(2,-2)$ are both $2.83$ from the origin in Euclidean distance, but the Mahalanobis distances are $1.02$ and $4.50$: $\mathbf{b}$ is far more unusual because it runs against the correlation (Section 5.1).

**Short example.** The (age, income) example above.

**Visual representation.**

```mermaid
flowchart LR
    R["Raw features<br/>mixed units"] --> S{"Scale?"}
    S -->|"no"| D1["Largest-unit feature<br/>dominates distance"]
    S -->|"z-score or min-max"| D2["Features comparable"]
    D2 --> M["Choose distance:<br/>Euclid, cosine, Mahalanobis"]
    M --> A["Clustering algorithm"]
```

*Figure 2. Scaling and the distance choice come before the algorithm.*

**Practical relevance.** Forgetting to scale is the most common cause of a meaningless clustering.

### 2.3 Centroid-based clustering: k-means

**Definition.** k-means partitions the data into $K$ clusters by minimizing the **within-cluster sum of squares** (WCSS, inertia, distortion)
$$J(C,\boldsymbol\mu)=\sum_{k=1}^{K}\sum_{\mathbf{x}_i\in C_k}\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2 .$$
Equivalently with binary assignments $z_{ik}\in\{0,1\}$ ($\sum_kz_{ik}=1$): $J=\sum_i\sum_kz_{ik}\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2$.

**Intuition.** Put $K$ pins on the map and let every point join its nearest pin; then move each pin to the middle of its group; repeat until nothing changes.

**Purpose and significance.** It is the fastest, simplest and most widely used clustering method and the baseline for the others.

**Detailed explanation.** Finding the global minimum is NP-hard, so **Lloyd's algorithm** is a local-search heuristic:

```mermaid
flowchart TD
    S["Initialize K centroids"] --> A["Assignment step:<br/>nearest centroid"]
    A --> U["Update step:<br/>centroid = mean of members"]
    U --> Q{"Any assignment<br/>changed?"}
    Q -- "yes" --> A
    Q -- "no" --> E["Converged: local minimum of J"]
```

*Figure 3. Each of the two steps can only decrease $J$.*

```text
Algorithm  K-MEANS(X, K)
  choose initial centroids mu_1..mu_K
  repeat
      for each x_i:  c_i <- argmin_k || x_i - mu_k ||^2     # assign
      for each k:    mu_k <- mean{ x_i : c_i = k }          # update
  until assignments do not change
  return clusters, centroids
```

**Initialization.** The result depends strongly on the starting centroids because $J$ has many local minima. *Random (Forgy):* pick $K$ random points (may place two centres in one cluster). *k-means++:* pick the first centre uniformly; then each new centre $\mathbf{x}$ with probability proportional to $D(\mathbf{x})^2$, the squared distance to the nearest chosen centre, which spreads the centres out and is $O(\log K)$-competitive with the optimum in expectation. *Restarts:* run several and keep the lowest $J$. For the seven points with first centre $B=(1.5,2)$ the squared distances are $(1.25,0,6.25,37.25,13,18,10.25)$ with total $86$, so $D=(5,7)$ is picked next with probability $0.433$ and the near neighbour $A$ with only $0.015$.

**Choosing $K$.** *Elbow:* $J$ always decreases with $K$ (it is $0$ at $K=n$), so look for the bend. *Silhouette* (Section 2.8) maximized over $K$; *gap statistic* *(supplementary)*. An empty cluster is re-seeded with the point farthest from its centroid.

**Types and classifications.** k-means (means, squared $L_2$), k-medians (medians, $L_1$), k-medoids / PAM (actual data points, any distance, $O(K(n-K)^2)$ per iteration), mini-batch k-means (random subsets for speed), k-means++ (initialization).

**Formulation.** Assignment: $z_{ik}=1$ for $k=\arg\min_j\lVert\mathbf{x}_i-\boldsymbol\mu_j\rVert^2$. Update: $\boldsymbol\mu_k=\frac1{n_k}\sum_{i\in C_k}\mathbf{x}_i$. *Legend:* as above. *Meaning:* coordinate descent on $J$. *Reasoning:* Section 4.2 proves both steps and the convergence. *Assumptions:* Euclidean distance, roughly spherical equal-size clusters. *Use:* large numeric data. *Cost:* one iteration $O(nKd)$, total $O(nKdI)$ time and $O((n+K)d)$ memory; $I$ is typically tens. *Example:* Worked Example 1.

**Limitations.** Needs $K$; finds only **convex, roughly spherical, similarly sized** clusters (boundaries between centroids are straight lines); sensitive to outliers (a mean is pulled by extremes), scaling and initialization; numeric data only. k-means is the **hard-assignment limit** of a Gaussian mixture with equal weights and shared spherical covariance $\sigma^2I$ as $\sigma^2\to0$ (Section 4.3).

**Short example.** On blobs with five centres, a single random start has mean $J=1352.7$ (worst $3442.5$) while a single k-means++ start has mean $970.4$ (worst $1779.4$); $32$ of $60$ random starts but $54$ of $60$ k-means++ starts are within $1\%$ of the best (Section 5.1).

**Visual representation.** Figure 3 and the tables above; interpret Figure 3 as two alternating improvements of the same number $J$.

**Practical relevance.** Customer segmentation, color quantization, vector quantization and initializing mixtures.

### 2.4 Hierarchical clustering

**Definition.** Hierarchical clustering produces a **tree of nested clusterings** from which any $K$ can be read off. **Agglomerative** (bottom-up) starts with $n$ singletons and repeatedly merges the two closest clusters; **divisive** (top-down) starts with one cluster and splits.

**Intuition.** Build a family tree of the data: first the closest relatives, then cousins, finally everyone.

**Purpose and significance.** It needs no $K$ in advance and gives a multi-scale view.

**Detailed explanation.** Divisive search over all $2^{n-1}-1$ splits is infeasible, so heuristics such as **bisecting k-means** (repeatedly split the cluster with the largest scatter) are used.

```text
Algorithm  AGGLOMERATIVE(X, linkage)
  clusters <- { {x_1}, ..., {x_n} }
  compute the n x n distance matrix D
  while |clusters| > 1:
      (A, B) <- pair of clusters with the smallest linkage distance
      record the merge (A, B, height = linkage(A, B))
      replace A and B by A union B and update the distances
  return the merge tree (dendrogram)
```

A **dendrogram** draws the merge tree: leaves are points, each internal node a merge, and the **height** of a node is the linkage distance at which the merge happened. Cutting at height $h$ gives clusters (the branches crossed is $K$); a long vertical gap between successive merge heights suggests a natural cut. The procedure is deterministic, but merges are **greedy and irreversible**. It needs $O(n^2)$ memory for the distance matrix (tens of thousands of points at most), and gives no direct rule for new points.

**Types and classifications (linkage).**

| Linkage | $D(A,B)$ | Behaviour |
|:--|:--|:--|
| **Single** | $\min_{a\in A,b\in B}d(a,b)$ | follows chains; finds elongated shapes but suffers from **chaining** through noise bridges |
| **Complete** | $\max_{a\in A,b\in B}d(a,b)$ | compact clusters of similar diameter; sensitive to outliers |
| **Average (UPGMA)** | $\frac1{\lvert A\rvert\lvert B\rvert}\sum_{a,b}d(a,b)$ | compromise between single and complete |
| **Centroid** | $d(\boldsymbol\mu_A,\boldsymbol\mu_B)$ | can produce *inversions* (a later merge at a lower height) |
| **Ward** | $\dfrac{\lvert A\rvert\lvert B\rvert}{\lvert A\rvert+\lvert B\rvert}\lVert\boldsymbol\mu_A-\boldsymbol\mu_B\rVert^2$ | merges the pair that increases total within-cluster variance $W$ the least; compact, k-means-like clusters |

**Formulation.** The linkage formulas above. *Legend:* $A,B$ clusters. *Meaning:* how far two sets are. *Reasoning:* each rule encodes a notion of "closest". *Assumptions:* a meaningful distance. *Use:* choose by cluster shape. *Cost:* naive $O(n^3)$ time, $O(n^2\log n)$ with a priority queue, single linkage $O(n^2)$. *Example:* Solved Question 1. The Ward cost formula can be checked numerically: merging $A=\{(0,0),(2,0)\}$ with $B=\{(5,4)\}$ raises $W$ by $21.3333$ and the formula gives the same $21.3333$ (Section 5.2).

**Short example.** Points $3,8,9,13,15,18$: the closest pair $8,9$ merges at height $1$ under every linkage.

**Visual representation.**

```mermaid
flowchart BT
    p8["8"] --> m1["height 1"]
    p9["9"] --> m1
    p13["13"] --> m2["height 2"]
    p15["15"] --> m2
    m2 --> m3["18 joins: complete 5, single 3"]
    p18["18"] --> m3
    m1 --> m4["3 joins: complete 6"]
    p3["3"] --> m4
    m4 --> top["final merge: complete 15"]
    m3 --> top
```

*Figure 4. A dendrogram for the data of Solved Question 1 under complete linkage; heights are the merge distances and cutting between $6$ and $15$ gives two clusters.*

**Practical relevance.** Taxonomies, gene-expression analysis, small data sets where a tree is informative.

### 2.5 Density-based clustering: DBSCAN

**Definition.** A cluster is a region where points are packed densely, separated from other clusters by regions of low density; points in sparse regions are **noise**. The **$\varepsilon$-neighbourhood** of $p$ is $N_\varepsilon(p)=\{q\in X:d(p,q)\le\varepsilon\}$ and **includes $p$ itself**.

**Intuition.** Clusters are crowds: start with a busy spot, keep adding everyone within shouting distance of the crowd, and treat loners as noise.

**Purpose and significance.** Finds arbitrarily shaped clusters, needs no $K$ and labels outliers explicitly.

**Detailed explanation.** Parameters are $\varepsilon$ (radius) and MinPts (the count needed for a neighbourhood to be dense).

| Term | Definition |
|:--|:--|
| **Core point** | $\lvert N_\varepsilon(p)\rvert\ge\text{MinPts}$ |
| **Border point** | not core, but in $N_\varepsilon(c)$ of some core point $c$ |
| **Noise point** | neither core nor border |
| **Directly density-reachable** | $q\in N_\varepsilon(p)$ with $p$ core |
| **Density-reachable** | $q$ reachable from $p$ through a chain of directly reachable steps (all but the last are core) |
| **Density-connected** | $p$ and $q$ are both density-reachable from some point $o$ |
| **Cluster** | a maximal set of mutually density-connected points |

```mermaid
flowchart TD
    P["For a point p:<br/>count points within eps<br/>(including p)"] --> Q{"count >= MinPts?"}
    Q -- "yes" --> C["CORE point<br/>starts or extends a cluster"]
    Q -- "no" --> R{"within eps of<br/>some core point?"}
    R -- "yes" --> B["BORDER point<br/>joins that cluster,<br/>does not extend it"]
    R -- "no" --> N["NOISE"]
```

*Figure 5. Classification of every point in DBSCAN. Only core points grow a cluster.*

```text
Algorithm  DBSCAN(X, eps, MinPts)
  label every point UNVISITED; c <- 0
  for each point p:
      if p is already in a cluster or p is not core: continue
      c <- c + 1; put p in cluster c; queue <- N_eps(p)
      while queue not empty:
          q <- pop(queue)
          if q has no cluster:  put q in cluster c
              if q is core: queue += unvisited points of N_eps(q)
  points never assigned are NOISE
```

**Choosing parameters.** MinPts $\ge d+1$ (commonly $2d$; $3$ to $5$ for 2-D data). For $\varepsilon$ plot the sorted distance of every point to its $k$-th nearest neighbour ($k=$ MinPts) and take the knee of this **k-distance plot**: a smaller $\varepsilon$ labels more points noise, a larger $\varepsilon$ merges clusters.

**Types and classifications.** DBSCAN; OPTICS (an ordering over all $\varepsilon$); HDBSCAN (hierarchy of density levels, handles varying density) *(supplementary)*.

**Formulation.** Core test: $\lvert N_\varepsilon(p)\rvert\ge\text{MinPts}$. *Legend:* $\varepsilon$, MinPts as above. *Meaning:* local density threshold. *Reasoning:* chains of core points trace a dense region. *Assumptions:* one global density level. *Use:* arbitrary shapes with noise. *Cost:* $O(n\log n)$ with a spatial index in low dimensions, $O(n^2)$ otherwise; memory $O(n)$. *Example:* Solved Question 2.

**Short example.** On two crescents (300 points, noise $0.06$) DBSCAN with $\varepsilon=0.2$, MinPts $=5$ recovers them exactly (ARI $1.0$) whereas k-means gives ARI $0.234$ (Section 5.2).

**Visual representation.** Figure 5 above; the points-by-type table is the quickest summary.

**Practical relevance.** Geospatial clustering, anomaly detection, image segmentation.

### 2.6 Model-based (probabilistic) clustering and mixture models *(supplementary depth)*

**Definition.** A **Gaussian mixture model (GMM)** assumes
$$p(\mathbf{x})=\sum_{k=1}^{K}\pi_k\,\mathcal{N}(\mathbf{x}\mid\boldsymbol\mu_k,\Sigma_k),\qquad\pi_k\ge0,\ \sum_k\pi_k=1.$$

**Intuition.** Each point was produced by first picking a hidden component and then sampling from its Gaussian; clustering means inferring which component.

**Purpose and significance.** It gives soft assignments, ellipsoidal clusters and a likelihood to compare models.

**Detailed explanation.** The posterior probability of component $k$ for point $i$ (the **responsibility**) is
$$\gamma_{ik}=\frac{\pi_k\,\mathcal{N}(\mathbf{x}_i\mid\boldsymbol\mu_k,\Sigma_k)}{\sum_{j}\pi_j\,\mathcal{N}(\mathbf{x}_i\mid\boldsymbol\mu_j,\Sigma_j)} .$$
**Expectation-Maximization (EM)** maximizes the log-likelihood $\sum_i\log\sum_k\pi_k\mathcal{N}(\mathbf{x}_i\mid\boldsymbol\mu_k,\Sigma_k)$, which has no closed form because of the sum inside the logarithm. *E-step:* compute $\gamma_{ik}$. *M-step:* with $N_k=\sum_i\gamma_{ik}$,
$$\pi_k=\frac{N_k}{n},\quad\boldsymbol\mu_k=\frac1{N_k}\sum_i\gamma_{ik}\mathbf{x}_i,\quad\Sigma_k=\frac1{N_k}\sum_i\gamma_{ik}(\mathbf{x}_i-\boldsymbol\mu_k)(\mathbf{x}_i-\boldsymbol\mu_k)^\top .$$
EM never decreases the log-likelihood and converges to a local maximum (restart from k-means). $K$ is chosen by the **Bayesian information criterion** $\text{BIC}=p\ln n-2\ln\hat L$ ($p$ free parameters; lower is better). Pitfall: a component collapsing onto one point sends $\Sigma_k\to0$ and the likelihood to infinity (add a small regularizer).

**Types and classifications.** Covariance structure: spherical (k-means-like), diagonal, tied, full. *(Supplementary)* Mixtures of other distributions (Bernoulli, Student-$t$) and Bayesian mixtures.

**Formulation.** The E and M formulas above. *Legend:* $\gamma_{ik}$ responsibility, $N_k$ effective count. *Meaning:* weighted versions of the k-means steps. *Reasoning:* Section 4.3. *Assumptions:* Gaussian components. *Use:* overlapping or elongated clusters, soft membership. *Cost:* $O(nKd^2I)$ with full covariances. *Example:* Solved Question 3.

**Short example.** For three blobs the BIC is $3494.2,\ 2975.3,\ 2882.9,\ 2909.6,\ 2945.6$ for $K=1..5$: the minimum at $K=3$ recovers the truth (Section 5.2).

**Visual representation.**

```mermaid
flowchart LR
    I["Initialize pi, mu, Sigma<br/>(for example from k-means)"] --> E["E-step: responsibilities gamma"]
    E --> M["M-step: weighted pi, mu, Sigma"]
    M --> L{"Log-likelihood<br/>still rising?"}
    L -- "yes" --> E
    L -- "no" --> D["Done: local maximum"]
```

*Figure 6. The EM loop; k-means is the same loop with 0/1 responsibilities.*

**Practical relevance.** Speaker modelling, background subtraction, density estimation and anomaly scores.

### 2.7 High-dimensional clustering challenges

**Definition.** As the number of features $d$ grows, distance-based clustering degrades: the **curse of dimensionality**.

**Intuition.** In a very large room everyone is roughly equally far from everyone else, so "nearest" stops meaning anything.

**Purpose and significance.** Embeddings, text and genomic data routinely have hundreds to thousands of features.

**Detailed explanation.** (1) **Distance concentration:** for $d$ independent coordinates, squared distances to a query have mean growing like $d$ but standard deviation like $\sqrt d$, so the relative spread shrinks, $(d_{\max}-d_{\min})/d_{\min}\to0$ (Section 4.4); k-means, linkage and DBSCAN's $\varepsilon$ all become unreliable. (2) **Sparsity and irrelevant features:** data fill a vanishing fraction of the space and many noisy features can hide the few that separate clusters. (3) **Hubness and cost:** a few points become nearest neighbours of many others, and distance computations scale with $d$.

In an experiment with $200$ uniform points in $[0,1]^d$ and one query, the relative contrast $(d_{\max}-d_{\min})/d_{\min}$ falls from $230.6$ at $d=2$ to $0.11$ at $d=1000$ (Section 5.3). In a second experiment two informative dimensions (three well-separated blobs, k-means ARI $0.98$) were padded with Gaussian noise dimensions of standard deviation $3$: with $10$ noise dimensions the ARI falls to $0.50$ and with $500$ to $0.02$; clustering only the informative columns stays at $0.98$ (oracle knowledge), while PCA to two dimensions gives $0.50$ and $0.17$ because PCA keeps the highest-variance directions, which here are noise.

**Types and classifications of remedies.**

| Remedy | Idea | Caution |
|:--|:--|:--|
| Feature selection or weighting | keep the relevant features | needs a criterion without labels |
| Dimension reduction (PCA, autoencoder, embeddings) | cluster in a low-dimensional space | PCA keeps variance, not cluster structure |
| Cosine or $L_1$ distance | less affected by concentration | only partly |
| Subspace / projected clustering | clusters live in different feature subsets | complex |
| Spectral and deep clustering *(supplementary)* | cluster a learned latent code | needs training |

**Formulation.** Relative contrast $(d_{\max}-d_{\min})/d_{\min}$. *Legend:* extreme distances from a query. *Meaning:* how well "nearest" is defined. *Reasoning:* Section 4.4. *Assumptions:* i.i.d. coordinates. *Use:* diagnosing the problem. *Example:* values above.

**Short example.** A 1000-dimensional uniform data set where the farthest point is only $11\%$ farther than the nearest.

**Visual representation.**

```mermaid
flowchart LR
    D["d grows"] --> C["Distances concentrate"]
    D --> S["Data sparse, irrelevant features"]
    D --> H["Hubs"]
    C --> F["Nearest neighbour loses meaning"]
    S --> F
    F --> R["Remedies:<br/>select features, reduce dimension,<br/>cosine, subspace or deep clustering"]
```

*Figure 7. Why high dimensions hurt and what to try.*

**Practical relevance.** Clustering text, images and user behaviour almost always starts with an embedding or reduction step.

### 2.8 Cluster validation

**Definition.** **Internal** validation judges a clustering using only the data and the partition; **external** validation compares it to ground-truth labels.

**Intuition.** Internal: "are the groups tight and far apart?". External: "do the groups match the known classes?".

**Purpose and significance.** Without labels we still need evidence that a clustering is meaningful, to choose $K$ and compare algorithms.

**Detailed explanation.** *Silhouette.* For point $i$ in cluster $C_I$: $a(i)=\frac1{\lvert C_I\rvert-1}\sum_{j\in C_I,j\ne i}d(i,j)$ (cohesion) and $b(i)=\min_{J\ne I}\frac1{\lvert C_J\rvert}\sum_{j\in C_J}d(i,j)$ (separation). Then
$$s(i)=\frac{b(i)-a(i)}{\max\{a(i),b(i)\}}\in[-1,1],$$
with $s(i)=0$ for a singleton. Near $+1$: well matched; near $0$: on a boundary; negative: probably in the wrong cluster. The silhouette score is the mean; maximizing it over $K$ is common. *External.* Count pairs of points: $a$ pairs together in both labelings and $d$ pairs apart in both; **Rand index** $\text{RI}=(a+d)/\binom n2$. The **adjusted Rand index** corrects for chance:
$$\text{ARI}=\frac{\sum_{ij}\binom{n_{ij}}2-\big[\sum_i\binom{a_i}2\sum_j\binom{b_j}2\big]\big/\binom n2}{\frac12\big[\sum_i\binom{a_i}2+\sum_j\binom{b_j}2\big]-\big[\sum_i\binom{a_i}2\sum_j\binom{b_j}2\big]\big/\binom n2},$$
with $n_{ij}$ contingency counts and $a_i,b_j$ row and column sums; it is $0$ for random labelings and $1$ for identical ones (the mean ARI of $2000$ shuffled labelings in Section 5.3 is $0.001$). **Purity** (trivially $1$ with $n$ clusters) and **normalized mutual information (NMI)** are other external indices.

**Limitations.** Internal indices favour the assumptions of the algorithm: silhouette and WCSS prefer convex compact clusters, so they rate a correct DBSCAN clustering of crescents *worse* than a wrong k-means partition (Section 5.3: silhouette $0.327$ for the true crescents versus $0.488$ for the wrong k-means split). Silhouette needs $O(n^2)$ distances and at least two clusters; noise points need separate handling; external indices need labels that may not match the structure sought. Combine several indices, visual inspection, stability under resampling and domain knowledge.

**Types and classifications.**

| Index | Idea | Better when |
|:--|:--|:--|
| Silhouette | $(b-a)/\max(a,b)$ | higher |
| WCSS / inertia | $\sum\lVert x-\mu_k\rVert^2$ | lower (always falls with $K$; use elbow) |
| Calinski-Harabasz | $\dfrac{B/(K-1)}{W/(n-K)}$ | higher |
| Davies-Bouldin | mean over clusters of $\max_{j\ne i}\frac{s_i+s_j}{d(\mu_i,\mu_j)}$ | lower |
| Rand / ARI | pair-counting agreement with labels | higher |
| NMI, purity | information shared with labels / majority purity | higher |

**Formulation.** The silhouette and ARI formulas above. *Legend:* as defined. *Meaning:* cohesion versus separation; agreement beyond chance. *Reasoning:* Section 4.5. *Assumptions:* a meaningful distance (silhouette); valid reference labels (ARI). *Use:* choosing $K$, comparing methods. *Example:* Worked Example 1 and Solved Question 3(b).

**Short example.** For labelings $(0,0,0,1,1,1,2,2)$ and $(0,0,1,1,1,1,2,2)$ the Rand index is $0.821$ but the ARI only $0.545$.

**Visual representation.**

```mermaid
flowchart TD
    V["Validate a clustering"] --> Q{"Ground-truth labels?"}
    Q -->|"no"| I["Internal: silhouette, CH, DB, elbow"]
    Q -->|"yes"| E["External: ARI, NMI, purity"]
    I --> S["Also check stability under resampling"]
    E --> S
    S --> D["Combine with domain knowledge"]
```

*Figure 8. Choosing validation tools.*

**Practical relevance.** Choosing $K$, comparing algorithms, reporting trustworthiness.

### 2.9 Comparing algorithms and why they differ

**Definition.** Different algorithms optimize different notions of "cluster", so they return different structures on the same data.

**Intuition.** Ask a surveyor, a hiker and a bird-watcher to divide a landscape: one draws straight borders around towns, one follows the ridges, one counts habitats.

**Purpose and significance.** Matching the algorithm to the data shape, noise level and scale avoids systematically wrong answers.

**Detailed explanation.** k-means assigns each point to the nearest centroid, so cluster boundaries are the perpendicular bisectors between centroids (a Voronoi diagram), straight lines or planes: two interleaved crescents cannot be separated by a line, so k-means cuts both in half. DBSCAN follows chains of dense neighbourhoods, so it walks along each crescent and ignores the gap between them. Single linkage also follows chains (and also recovers crescents) but one noisy bridge point can merge two clusters; complete linkage minimizes cluster diameter and behaves like k-means. A GMM fits ellipsoids and can represent overlapping or elongated blobs that k-means cannot.

**Types and classifications.**

| Property | k-means | Hierarchical | DBSCAN | GMM (EM) |
|:--|:--|:--|:--|:--|
| Cluster shape | convex, spherical | depends on linkage | arbitrary | ellipsoidal |
| Noise / outliers | none; outliers distort means | none; single linkage chains | explicit noise label | none |
| Number of clusters | must set $K$ | not needed; choose cut | not needed | must set $K$ (BIC) |
| Other parameters | initialization, restarts | linkage, distance | $\varepsilon$, MinPts | covariance type, init |
| Time | $O(nKdI)$ | $O(n^2\log n)$ to $O(n^3)$ | $O(n\log n)$ to $O(n^2)$ | $O(nKd^2I)$ |
| Memory | $O(nd)$ | $O(n^2)$ | $O(n)$ | $O(nK+Kd^2)$ |
| Assignment | hard | hard, nested | hard + noise | soft |
| Deterministic | no | yes | nearly | no |
| High dimensions | weak | weak | weak | weak |
| New points | nearest centroid | no direct rule | nearest core point | posterior $\gamma$ |

**Formulation.** On two crescents, scored by the adjusted Rand index against the truth: k-means $0.234$, complete linkage $0.197$, Ward $0.297$, GMM $0.461$, single linkage $1.0$, DBSCAN $1.0$. *Legend:* ARI as in Section 2.8. *Meaning:* the methods with a chaining or density notion succeed, those with a compactness notion fail. *Reasoning:* the geometry argument above. *Assumptions:* this one synthetic data set. *Use:* matching method to shape. *Example:* Section 5.2.

**Short example.** The crescents above.

**Visual representation.**

```mermaid
flowchart TD
    Q1{"Know K and expect<br/>round, similar-size clusters?"} -- "yes" --> K["k-means<br/>or GMM if overlap or ellipses"]
    Q1 -- "no" --> Q2{"Arbitrary shapes<br/>or noise points?"}
    Q2 -- "yes" --> D["DBSCAN or HDBSCAN"]
    Q2 -- "no" --> Q3{"Need a multi-scale tree<br/>and n is moderate?"}
    Q3 -- "yes" --> H["Hierarchical: Ward or average"]
    Q3 -- "no" --> M["Reduce dimension first,<br/>then try again"]
```

*Figure 9. A rough decision guide; always validate the choice.*

**Practical relevance.** Algorithm choice should follow the data, then be checked with several indices.

---

## 3. Detailed Theory and Working Mechanisms

**The clustering workflow.** (1) Understand and clean the data. (2) Choose features and a distance; scale. (3) Reduce dimension if $d$ is large. (4) Pick an algorithm family from the expected shape and noise. (5) Choose parameters ($K$, $\varepsilon$, linkage) with the elbow, silhouette, BIC or the k-distance plot. (6) Validate internally and by stability. (7) Interpret the clusters with domain knowledge.

**k-means as coordinate descent.** Alternating minimization of one function $J$ over two blocks of variables (assignments, centroids). Each block has a closed-form minimizer, so $J$ never increases; the price is that the limit is only a local minimum. The restart and k-means++ remedies attack that price.

**Soft versus hard.** EM is the same alternation on a likelihood: the E-step is the optimal "soft assignment" and the M-step the weighted fit. Hard assignments emerge when components are very narrow relative to their spacing: with $\sigma^2=4$ the point $x=4$ (centres $2$ and $8$) has $P(k=1\mid x)=0.8176$, at $\sigma^2=1$ it is $0.9975$ and at $\sigma^2\le0.25$ it is $1.0$ to four digits (Section 5.3).

**Boundary conditions and special cases.** $K=1$ gives $J=T$; $K=n$ gives $J=0$; $\varepsilon$ very small makes all points noise, $\varepsilon$ very large merges everything into one cluster; a tie in assignment is broken by a fixed rule; duplicates and $K>n$ are degenerate; a cluster that loses all its points is re-seeded.

**Assumptions and when they fail.** k-means assumes compact convex clusters of similar size; single linkage assumes no noise bridges; DBSCAN assumes one global density; GMM assumes Gaussian components; every method assumes the distance is meaningful.

**Advantages and limitations.**

| Method | Advantages | Limitations |
|:--|:--|:--|
| k-means | fast, simple, scalable | $K$, shape, outliers, local optima |
| Hierarchical | tree, no $K$, deterministic | $O(n^2)$ memory, greedy, linkage-sensitive |
| DBSCAN | shapes, noise, no $K$ | density variation, high $d$, parameters |
| GMM | soft, ellipsoids, likelihood, BIC | Gaussian assumption, local maxima, cost |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Scatter decomposition (identity)

**Statement.** $T=W+B$ for every partition.

**Derivation.** (1) For a point in cluster $k$ write $\mathbf{x}_i-\boldsymbol\mu=(\mathbf{x}_i-\boldsymbol\mu_k)+(\boldsymbol\mu_k-\boldsymbol\mu)$. (2) Square and sum over all points: $T=\sum_k\sum_{i\in C_k}\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2+\sum_k\sum_{i\in C_k}\lVert\boldsymbol\mu_k-\boldsymbol\mu\rVert^2+2\sum_k(\boldsymbol\mu_k-\boldsymbol\mu)^\top\sum_{i\in C_k}(\mathbf{x}_i-\boldsymbol\mu_k)$. (3) The cross term vanishes because the deviations from a cluster's own mean sum to zero. (4) The middle term is $\sum_kn_k\lVert\boldsymbol\mu_k-\boldsymbol\mu\rVert^2=B$.

**Interpretation.** $T$ does not depend on the clustering, so minimizing $W$ equals maximizing $B$: compact and well separated are the same goal. *Worked application:* Section 5.1 ($37.071=8.525+28.546$).

### 4.2 k-means: the two steps and convergence (derived result)

**Statement.** (i) The point $\mathbf{m}$ minimizing $\sum_{i\in C}\lVert\mathbf{x}_i-\mathbf{m}\rVert^2$ is the mean; (ii) each step of Lloyd's algorithm does not increase $J$, so the algorithm terminates at a local minimum.

**Derivation.** (i) $\dfrac{\partial}{\partial\mathbf{m}}\sum_{i}\lVert\mathbf{x}_i-\mathbf{m}\rVert^2=-2\sum_i(\mathbf{x}_i-\mathbf{m})=0\Rightarrow\mathbf{m}=\frac1{n_C}\sum_i\mathbf{x}_i$; the second derivative is $2n_C>0$, so it is a minimum (with $L_1$ distance the minimizer is the median: k-medians). (ii) *Assignment step* (centroids fixed): $J$ is a sum of per-point terms each minimized by the nearest centroid, so $J$ cannot rise. *Update step* (assignments fixed): by (i) each centroid becomes the minimizer of its cluster's term. (iii) $J\ge0$ and is non-increasing; there are finitely many partitions ($K^n$); if the assignments do not change the centroids do not either, and the algorithm stops.

**Interpretation.** The limit is a fixed point, a *local* minimum. *Worked application:* $J=26.5\to12.208\to11.226\to8.525\to8.525$ in Worked Example 1; a grid search over a centre for two points finds a minimum $0.625$ equal to the value at their mean (Section 5.1).

### 4.3 EM mean update and the k-means limit

**Derivation of the mean update.** The log-likelihood is $\log L=\sum_i\log\sum_k\pi_k\mathcal{N}(\mathbf{x}_i\mid\boldsymbol\mu_k,\Sigma_k)$. Differentiating $\mathcal{N}$ with respect to $\boldsymbol\mu_k$ gives $\mathcal{N}\,\Sigma_k^{-1}(\mathbf{x}_i-\boldsymbol\mu_k)$, so
$$\frac{\partial\log L}{\partial\boldsymbol\mu_k}=\sum_i\frac{\pi_k\mathcal{N}_{ik}}{\sum_j\pi_j\mathcal{N}_{ij}}\Sigma_k^{-1}(\mathbf{x}_i-\boldsymbol\mu_k)=\sum_i\gamma_{ik}\Sigma_k^{-1}(\mathbf{x}_i-\boldsymbol\mu_k)=0\Rightarrow\boldsymbol\mu_k=\frac{\sum_i\gamma_{ik}\mathbf{x}_i}{\sum_i\gamma_{ik}}.$$
This is the k-means update with $\gamma$-weights in place of 0/1 membership.

**k-means as a limit.** Take equal weights $\pi_k=1/K$ and shared covariance $\sigma^2I$. Then $\gamma_{ik}=\dfrac{\exp(-\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2/2\sigma^2)}{\sum_j\exp(-\lVert\mathbf{x}_i-\boldsymbol\mu_j\rVert^2/2\sigma^2)}$, a softmax over negative squared distances with temperature $2\sigma^2$. As $\sigma^2\to0$ the largest term (the nearest centroid) dominates, so $\gamma_{ik}\to1$ for the nearest centroid and $0$ otherwise: the E-step becomes the assignment step and the M-step the centroid mean.

**Interpretation.** k-means is EM for a degenerate Gaussian mixture. *Worked application:* Section 5.3 (the responsibilities harden as $\sigma^2$ shrinks).

### 4.4 Distance concentration

**Derivation (sketch).** Let $\mathbf{q}$ and $\mathbf{x}$ have independent coordinates. The squared distance $\lVert\mathbf{x}-\mathbf{q}\rVert^2=\sum_{j=1}^d(x_j-q_j)^2$ is a sum of $d$ independent terms with mean $m$ and variance $v$ each, so it has mean $dm$ and standard deviation $\sqrt{dv}$. The relative spread $\sqrt{dv}/(dm)=\sqrt{v}/(m\sqrt d)\to0$ as $d\to\infty$, so $(d_{\max}-d_{\min})/d_{\min}\to0$.

**Interpretation.** The farthest and nearest points become indistinguishable. *Worked application:* contrast falls from $230.6$ to $0.11$ (Section 5.3).

### 4.5 Silhouette bounds and the Rand index

**Silhouette.** If $a\le b$ then $s=1-a/b\in[0,1)$; if $a>b$ then $s=b/a-1\in(-1,0)$; the extreme $+1$ needs $a=0$ (identical points) and $-1$ needs $b=0$. **Rand index.** There are $\binom n2$ pairs; each pair is either together or apart in each labeling, so the agreeing pairs are $a+d$ and $\text{RI}=(a+d)/\binom n2$. Since $\text{RI}=(\binom n2+2\sum\binom{n_{ij}}2-\sum\binom{a_i}2-\sum\binom{b_j}2)/\binom n2$ (inclusion-exclusion), most pairs are "apart in both" for many small clusters and RI stays high even for poor clusterings; ARI subtracts the expected value under random labelings with the same marginals, $\sum\binom{a_i}2\sum\binom{b_j}2/\binom n2$, and divides by the maximum possible improvement. *Worked application:* Solved Question 3(b), $\text{RI}=0.821$, $\text{ARI}=0.545$.


## 5. Executable Models (Python)

All programs use numpy, scipy and scikit-learn, with fixed seeds; the outputs below are the real captured outputs.

### 5.1 Scatter decomposition, scaling, Mahalanobis, the mean as minimizer, initialization and choosing K

**Pseudocode.**

```text
T <- sum |x - mu|^2; W, B from the partition; check T = W + B
distances of person A to B, C: raw, z-score and min-max scaling
correlated data: Euclid versus Mahalanobis distance for a and b
grid search for the point minimising the sum of squares of 2 points
k-means++: D^2 to the first centre, normalise to probabilities
60 single starts, random versus k-means++ init on 5-blob data
K = 1..4: best-of-20 inertia and silhouette for the seven points
```

```python
import numpy as np
from sklearn.cluster import KMeans
from sklearn.datasets import make_blobs
from sklearn.metrics import silhouette_score

X = np.array([[1, 1], [1.5, 2], [3, 4], [5, 7],
              [3.5, 5], [4.5, 5], [3.5, 4.5]])
lab = np.array([0, 0, 1, 1, 1, 1, 1])

# 1. Scatter decomposition T = W + B
mu = X.mean(0)
T = ((X - mu) ** 2).sum()
W = B = 0.0
for k in (0, 1):
    Ck = X[lab == k]
    mk = Ck.mean(0)
    W += ((Ck - mk) ** 2).sum()
    B += len(Ck) * ((mk - mu) ** 2).sum()
print("T", round(T, 3), "W", round(W, 3), "B", round(B, 3),
      "W+B", round(W + B, 3))

# 2. Scaling changes nearest neighbours (people: age, income)
A = np.array([[25, 50000], [45, 52000], [30, 90000.0]])
dist = lambda M: np.linalg.norm(M[:, None] - M[None], axis=2)
print("raw d(A,.)", dist(A)[0].round(1))
Z = (A - A.mean(0)) / A.std(0)
print("z-score d(A,.)", dist(Z)[0].round(2))
mm = (A - A.min(0)) / (A.max(0) - A.min(0))
print("min-max d(A,.)", dist(mm)[0].round(3))

# 3. Euclidean, cosine and Mahalanobis on correlated data
rng = np.random.default_rng(0)
S = np.array([[4.0, 3.6], [3.6, 4.0]])
D = rng.multivariate_normal([0, 0], S, 2000)
Sig = np.cov(D.T)
a, b = np.array([2.0, 2.0]), np.array([2.0, -2.0])
Si = np.linalg.inv(Sig)
mah = lambda u, v: float(np.sqrt((u - v) @ Si @ (u - v)))
print("origin->a, origin->b Euclid", np.linalg.norm(a).round(2),
      np.linalg.norm(b).round(2))
print("origin->a, origin->b Mahal ", round(mah(0 * a, a), 2),
      round(mah(0 * b, b), 2))
cs = a @ b / np.linalg.norm(a) / np.linalg.norm(b)
print("cosine(a, b)", round(float(cs), 3))

# 4. The mean minimises the sum of squares
pts = np.array([[1, 1], [1.5, 2.0]])
g = np.linspace(0, 3, 301)
best = min(((pts - [u, v]) ** 2).sum()
           for u in g for v in g)
print("min over grid", round(best, 4), "at mean",
      round(((pts - pts.mean(0)) ** 2).sum(), 4))

# 5. k-means++ selection probabilities (first centre B)
d2 = ((X - X[1]) ** 2).sum(1)
print("D^2", d2, "sum", d2.sum())
print("P(next)", (d2 / d2.sum()).round(3))

# 6. Initialisation: random versus k-means++ with a single start
Xb, _ = make_blobs(600, centers=5, cluster_std=0.9, random_state=1)
for init in ("random", "k-means++"):
    J = [KMeans(5, init=init, n_init=1, random_state=s)
         .fit(Xb).inertia_ for s in range(60)]
    J = np.array(J)
    print(init, "mean J", J.mean().round(1))
    print("  best", J.min().round(1), "worst", J.max().round(1))
    near = int((J < 1.01 * J.min()).sum())
    print("  runs within 1% of best:", near)

# 7. Choosing K on the seven points
for K in range(1, 5):
    km = KMeans(K, n_init=20, random_state=0).fit(X)
    s = silhouette_score(X, km.labels_) if K > 1 else float("nan")
    print("K", K, "J", round(km.inertia_, 3), "silhouette",
          round(float(s), 3))
```

*Output:*

```text
T 37.071 W 8.525 B 28.546 W+B 37.071
raw d(A,.) [    0.   2000.1 40000. ]
z-score d(A,.) [0.   2.36 2.25]
min-max d(A,.) [0.    1.001 1.031]
origin->a, origin->b Euclid 2.83 2.83
origin->a, origin->b Mahal  1.02 4.5
cosine(a, b) 0.0
min over grid 0.625 at mean 0.625
D^2 [ 1.25  0.    6.25 37.25 13.   18.   10.25] sum 86.0
P(next) [0.015 0.    0.073 0.433 0.151 0.209 0.119]
random mean J 1352.7
  best 890.1 worst 3442.5
  runs within 1% of best: 32
k-means++ mean J 970.4
  best 890.1 worst 1779.4
  runs within 1% of best: 54
K 1 J 37.071 silhouette nan
K 2 J 8.525 silhouette 0.645
K 3 J 2.5 silhouette 0.539
K 4 J 1.292 silhouette 0.36
```

**Reading the output.** $T=37.071$ splits into $W=8.525$ and $B=28.546$. Raw distances from $A$ are $(2000.1,40000)$ and z-scored ones $(2.36,2.25)$; min-max gives $(1.001,1.031)$. For correlated data $\mathbf{a}=(2,2)$ and $\mathbf{b}=(2,-2)$ are equally far in Euclidean terms ($2.83$) but Mahalanobis gives $1.02$ and $4.5$; their cosine is $0$. The minimum of the sum of squares of the points $(1,1)$ and $(1.5,2)$ is $0.625$ at their mean. The k-means++ probabilities are $(0.015,0,0.073,0.433,0.151,0.209,0.119)$. With one start each, random initialization has mean $J=1352.7$ (best $890.1$, worst $3442.5$) and only $32$ of $60$ runs within $1\%$ of the best, while k-means++ has mean $970.4$ (worst $1779.4$) and $54$ of $60$ near the best. For the seven points the inertia is $37.071, 8.525, 2.5, 1.292$ for $K=1..4$ and the silhouette $0.645$ ($K=2$), $0.539$, $0.36$.

**Complexity.** One k-means iteration $O(nKd)$; silhouette $O(n^2d)$; grid search $O(G^2n)$. **Edge cases:** the silhouette is undefined for $K=1$ (printed as nan); a good start does not make k-means global, only less variable.

### 5.2 Lloyd's algorithm, Ward cost, linkage heights, DBSCAN, crescents and BIC

**Pseudocode.**

```text
Lloyd: assign to nearest centroid, update to the mean, until stable
silhouette(i) = (b - a) / max(a, b) from the distance matrix
Ward: increase in W when merging A and B versus the formula
scipy linkage heights for single, complete, average on 1-D data
DBSCAN for several eps; distance to the 3rd neighbour
crescents: k-means, 3 linkages, DBSCAN, GMM scored by ARI
Gaussian mixture BIC for K = 1..5 on three blobs
```

```python
import numpy as np
from scipy.cluster.hierarchy import linkage, fcluster
from sklearn.cluster import KMeans, DBSCAN, AgglomerativeClustering
from sklearn.datasets import make_moons, make_blobs
from sklearn.metrics import adjusted_rand_score as ari
from sklearn.mixture import GaussianMixture
from sklearn.neighbors import NearestNeighbors

def kmeans(X, C, max_iter=50):
    C = C.astype(float).copy()
    for it in range(1, max_iter + 1):
        d2 = ((X[:, None, :] - C[None, :, :]) ** 2).sum(axis=2)
        lab = d2.argmin(axis=1)
        newC = np.array([X[lab == k].mean(axis=0)
                         if (lab == k).any() else C[k]
                         for k in range(len(C))])
        J = ((X - newC[lab]) ** 2).sum()
        print(f"iter {it}: labels={lab} J={J:.4f}")
        if np.allclose(newC, C):
            return lab, newC, J
        C = newC
    return lab, C, J

def silhouette(X, lab):
    D = np.linalg.norm(X[:, None] - X[None], axis=2)
    s = np.zeros(len(X))
    for i in range(len(X)):
        same = (lab == lab[i]) & (np.arange(len(X)) != i)
        if not same.any():
            continue
        a = D[i, same].mean()
        b = min(D[i, lab == c].mean() for c in set(lab) - {lab[i]})
        s[i] = (b - a) / max(a, b)
    return s

# 1. Lloyd's algorithm on the seven points (initial centres B, D)
X = np.array([[1, 1], [1.5, 2], [3, 4], [5, 7],
              [3.5, 5], [4.5, 5], [3.5, 4.5]])
lab, C, J = kmeans(X, X[[1, 3]])
print(C.round(3).tolist(), round(J, 3))
s = silhouette(X, lab)
print(s.round(3), round(s.mean(), 3))

# 2. Ward merge cost equals |A||B|/(|A|+|B|) ||muA - muB||^2
A = np.array([[0, 0], [2, 0.0]])
B = np.array([[5, 4.0]])
def sse(P):
    return ((P - P.mean(0)) ** 2).sum()
rise = sse(np.vstack([A, B])) - sse(A) - sse(B)
form = len(A) * len(B) / (len(A) + len(B)) * \
    ((A.mean(0) - B.mean(0)) ** 2).sum()
print("W increase", round(rise, 4), "formula", round(form, 4))

# 3. Linkage on 1-D data (merge heights from scipy)
x = np.array([3, 8, 9, 13, 15, 18.0])[:, None]
for m in ("single", "complete", "average"):
    Z = linkage(x, m)
    print(m, Z[:, 2].round(3))

# 4. DBSCAN: parameters and the k-distance values
P = np.array([[1, 1], [1.5, 1], [1, 1.6], [2, 1.4], [2.9, 2],
              [6, 6], [6.5, 6], [6, 6.6], [7, 6.3], [4, 9]])
for eps in (0.55, 1.0, 1.5, 3.2):
    db = DBSCAN(eps=eps, min_samples=3).fit(P)
    n_noise = int((db.labels_ == -1).sum())
    n_core = len(db.core_sample_indices_)
    print("eps", eps, "labels", db.labels_, "core", n_core,
          "noise", n_noise)
nn = NearestNeighbors(n_neighbors=3).fit(P)
kd = np.sort(nn.kneighbors(P)[0][:, -1])
print("3-dist", kd.round(2))

# 5. Different methods on two crescents (ARI against truth)
M, y = make_moons(300, noise=0.06, random_state=0)
res = {
 "kmeans": KMeans(2, n_init=10, random_state=0).fit_predict(M),
 "complete": AgglomerativeClustering(2, linkage="complete")
     .fit_predict(M),
 "ward": AgglomerativeClustering(2, linkage="ward").fit_predict(M),
 "single": AgglomerativeClustering(2, linkage="single")
     .fit_predict(M),
 "dbscan": DBSCAN(eps=0.2, min_samples=5).fit_predict(M),
 "gmm": GaussianMixture(2, random_state=0).fit(M).predict(M)}
for k, v in res.items():
    print(k, round(ari(y, v), 3))

# 6. BIC over K for a Gaussian mixture on three blobs
Bx, _ = make_blobs(400, centers=3, cluster_std=0.8, random_state=2)
for K in range(1, 6):
    g = GaussianMixture(K, random_state=0, n_init=3).fit(Bx)
    print("K", K, "BIC", round(g.bic(Bx), 1))
```

*Output:*

```text
iter 1: labels=[0 0 0 1 1 1 1] J=12.2083
iter 2: labels=[0 0 1 1 1 1 1] J=8.5250
iter 3: labels=[0 0 1 1 1 1 1] J=8.5250
[[1.25, 1.5], [3.9, 5.1]] 8.525
[0.778 0.716 0.408 0.584 0.693 0.687 0.651] 0.645
W increase 21.3333 formula 21.3333
single [1. 2. 3. 4. 5.]
complete [ 1.  2.  5.  6. 15.]
average [1.    2.    4.    5.5   8.667]
eps 0.55 labels [-1 -1 -1 -1 -1 -1 -1 -1 -1 -1] core 0 noise 10
eps 1.0 labels [ 0  0  0  0 -1  1  1  1  1 -1] core 6 noise 2
eps 1.5 labels [ 0  0  0  0  0  1  1  1  1 -1] core 8 noise 1
eps 3.2 labels [0 0 0 0 0 1 1 1 1 1] core 9 noise 0
3-dist [0.58 0.6  0.6  0.64 0.78 0.78 1.02 1.04 1.72 3.61]
kmeans 0.234
complete 0.197
ward 0.297
single 1.0
dbscan 1.0
gmm 0.461
K 1 BIC 3494.2
K 2 BIC 2975.3
K 3 BIC 2882.9
K 4 BIC 2909.6
K 5 BIC 2945.6
```

**Reading the output.** Lloyd's algorithm reproduces Worked Example 1: labels $[0,0,0,1,1,1,1]$ with $J=12.2083$, then $[0,0,1,1,1,1,1]$ with $J=8.525$, then no change; centroids $(1.25,1.5)$ and $(3.9,5.1)$; mean silhouette $0.645$. The Ward increase ($21.3333$) equals the formula. The linkage heights are $(1,2,3,4,5)$ (single), $(1,2,5,6,15)$ (complete) and $(1,2,4,5.5,8.667)$ (average). DBSCAN gives all noise at $\varepsilon=0.55$, two clusters with noise at $1.0$ and $1.5$, none noise at $3.2$; the sorted 3-distances $(0.58,\dots,1.72,3.61)$ jump after the eighth value, the knee that suggests $\varepsilon\approx1$ to $1.7$. On the crescents the ARI is $0.234$ (k-means), $0.197$ (complete), $0.297$ (Ward), $0.461$ (GMM) and $1.0$ for both single linkage and DBSCAN. The BIC is lowest at $K=3$ ($2882.9$).

**Complexity.** Lloyd $O(nKd)$ per iteration; scipy linkage $O(n^2)$ to $O(n^3)$; DBSCAN with a neighbour index $O(n\log n)$; GMM $O(nKd^2)$ per EM iteration. **Edge cases:** DBSCAN border points reachable from two clusters go to the first found; the GMM result depends on initialization (here fixed seed); single linkage success on crescents depends on the absence of noise bridges.

### 5.3 Distance concentration, noise features, external indices, validation limits and stability

**Pseudocode.**

```text
200 uniform points in [0,1]^d: relative contrast for d = 2..1000
2 informative dims + m noise dims: k-means ARI raw, PCA(2), oracle
RI and ARI from the contingency table; check against sklearn
ARI of 2000 shuffled labelings (should be near 0)
crescents: silhouette, CH, Davies-Bouldin per labeling
stability: ARI between k-means on the full data and 80% subsamples
```

```python
import numpy as np
from math import comb
from sklearn.cluster import KMeans, DBSCAN
from sklearn.datasets import make_moons, make_blobs
from sklearn.decomposition import PCA
from sklearn.metrics import (adjusted_rand_score as ari,
    silhouette_score, calinski_harabasz_score,
    davies_bouldin_score, rand_score)

# 1. Distance concentration
rng = np.random.default_rng(0)
for d in (2, 10, 100, 1000):
    Z = rng.random((200, d))
    q = rng.random(d)
    r = np.linalg.norm(Z - q, axis=1)
    print(d, round(r.min(), 3), round(r.max(), 3),
          round((r.max() - r.min()) / r.min(), 3))

# 2. Irrelevant features hide clusters; PCA recovers them
Xb, yb = make_blobs(300, centers=3, n_features=2,
                    cluster_std=0.7, random_state=4)
rg = np.random.default_rng(1)
for m in (0, 10, 100, 500):
    noise = rg.normal(0, 3.0, (300, m))
    Xn = np.hstack([Xb, noise])
    lab = KMeans(3, n_init=10, random_state=0).fit_predict(Xn)
    lab2 = KMeans(3, n_init=10, random_state=0).fit_predict(
        PCA(2, random_state=0).fit_transform(Xn))
    lab3 = KMeans(3, n_init=10, random_state=0).fit_predict(
        Xn[:, :2])
    print("noise dims", m, "ARI raw", round(ari(yb, lab), 3),
          "PCA(2)", round(ari(yb, lab2), 3),
          "informative only", round(ari(yb, lab3), 3))

# 3. External indices from the contingency table
def rand_ari(a, b):
    a, b = np.asarray(a), np.asarray(b)
    n = len(a)
    ca, cb = sorted(set(a)), sorted(set(b))
    N = np.array([[((a == i) & (b == j)).sum() for j in cb]
                  for i in ca])
    sij = sum(comb(int(v), 2) for v in N.ravel())
    sa = sum(comb(int(v), 2) for v in N.sum(1))
    sb = sum(comb(int(v), 2) for v in N.sum(0))
    tot = comb(n, 2)
    ri = (tot + 2 * sij - sa - sb) / tot
    exp = sa * sb / tot
    return ri, (sij - exp) / (0.5 * (sa + sb) - exp)
a = [0, 0, 0, 1, 1, 1, 2, 2]
b = [0, 0, 1, 1, 1, 1, 2, 2]
ri, ar = rand_ari(a, b)
print("RI", round(ri, 3), "ARI", round(ar, 3))
print("sklearn", round(rand_score(a, b), 3), round(ari(a, b), 3))
rs = np.random.default_rng(3)
vals = [ari(a, rs.permutation(b)) for _ in range(2000)]
mv = float(np.mean(vals))
print("ARI of shuffled labels: mean", round(mv, 3))
print("purity-style: singletons ARI", round(ari(a, range(8)), 3))

# 4. Internal indices prefer convex shapes (two crescents)
M, y = make_moons(300, noise=0.06, random_state=0)
km = KMeans(2, n_init=10, random_state=0).fit_predict(M)
db = DBSCAN(eps=0.2, min_samples=5).fit_predict(M)
for name, lab in (("kmeans", km), ("dbscan", db), ("truth", y)):
    print(name, "silhouette", round(silhouette_score(M, lab), 3),
          "CH", round(calinski_harabasz_score(M, lab), 1),
          "DB", round(davies_bouldin_score(M, lab), 3))
print("ARI kmeans", round(ari(y, km), 3), "dbscan",
      round(ari(y, db), 3))

# 5. Stability of k-means under resampling
rb = np.random.default_rng(5)
Xs, _ = make_blobs(300, centers=4, cluster_std=1.6, random_state=7)
base = KMeans(4, n_init=10, random_state=0).fit(Xs)
sc = []
for t in range(20):
    idx = rb.choice(300, 240, replace=False)
    sub = KMeans(4, n_init=10, random_state=t).fit(Xs[idx])
    sc.append(ari(base.labels_[idx], sub.labels_))
print("stability ARI mean", round(float(np.mean(sc)), 3),
      "min", round(float(np.min(sc)), 3))
```

*Output:*

```text
2 0.005 1.152 230.608
10 0.687 1.862 1.709
100 3.35 4.814 0.437
1000 12.197 13.545 0.11
noise dims 0 ARI raw 0.98 PCA(2) 0.98 informative only 0.98
noise dims 10 ARI raw 0.5 PCA(2) 0.497 informative only 0.98
noise dims 100 ARI raw 0.462 PCA(2) 0.473 informative only 0.98
noise dims 500 ARI raw 0.024 PCA(2) 0.173 informative only 0.98
RI 0.821 ARI 0.545
sklearn 0.821 0.545
ARI of shuffled labels: mean 0.001
purity-style: singletons ARI 0.0
kmeans silhouette 0.488 CH 440.7 DB 0.781
dbscan silhouette 0.327 CH 193.5 DB 1.167
truth silhouette 0.327 CH 193.5 DB 1.167
ARI kmeans 0.234 dbscan 1.0
stability ARI mean 0.998 min 0.988
```

**Reading the output.** Relative contrast falls $230.608,1.709,0.437,0.11$ for $d=2,10,100,1000$. With noise dimensions $0,10,100,500$ the raw k-means ARI is $0.98,0.50,0.462,0.024$, PCA(2) gives $0.98,0.497,0.473,0.173$ and the informative columns alone $0.98$ throughout: dimension reduction that keeps variance does not rescue clusters hidden by high-variance noise. The hand-written indices agree with sklearn ($\text{RI}=0.821$, $\text{ARI}=0.545$), shuffled labelings have mean ARI $0.001$. On the crescents the wrong k-means partition has silhouette $0.488$, CH $440.7$, DB $0.781$ whereas the true crescents (identical to DBSCAN's result) have $0.327$, $193.5$, $1.167$: every internal index prefers the wrong answer. The k-means stability on four blobs ($\sigma=1.6$) is high (mean ARI $0.998$, min $0.988$).

**Complexity.** Contingency-table indices $O(n+K_1K_2)$; silhouette $O(n^2)$; stability $O(R\cdot\text{cost of one fit})$ for $R$ resamples. **Edge cases:** ARI can be slightly negative; internal indices with noise labels should exclude the noise points or treat them separately.

### 5.4 Hand-written agglomerative clustering, DBSCAN and one EM step

**Pseudocode.**

```text
agglomerative: find the cluster pair with the smallest linkage
  distance, merge, record (id, id, height, size); repeat
dbscan: core test with neighbour counts; grow clusters by queue
EM: E-step responsibilities; M-step weighted n, means, variances
log-likelihood before and after one iteration
GMM -> k-means: responsibilities for shrinking sigma^2
```

```python
import numpy as np

# 1. Naive agglomerative clustering of 1-D points
def agglomerative(x, linkage="single"):
    clusters = {i: [v] for i, v in enumerate(x)}
    agg = {"single": min, "complete": max,
           "average": lambda d: sum(d) / len(d)}[linkage]
    merges, nxt = [], len(x)
    while len(clusters) > 1:
        best = None
        for a in clusters:
            for b in clusters:
                if a < b:
                    d = [abs(p - q) for p in clusters[a]
                         for q in clusters[b]]
                    h = agg(d)
                    if best is None or h < best[0]:
                        best = (h, a, b)
        h, a, b = best
        clusters[nxt] = clusters.pop(a) + clusters.pop(b)
        merges.append((a, b, round(h, 4), len(clusters[nxt])))
        nxt += 1
    return merges

x = [3, 8, 9, 13, 15, 18]
for m in ("single", "complete", "average"):
    print(m)
    for t in agglomerative(x, m):
        print("  ", t)

# 2. DBSCAN from scratch
def dbscan(X, eps, min_pts):
    n = len(X)
    D = np.linalg.norm(X[:, None] - X[None], axis=2)
    nbr = [np.where(D[i] <= eps)[0] for i in range(n)]
    core = np.array([len(nb) >= min_pts for nb in nbr])
    lab = np.full(n, -1)
    c = 0
    for i in range(n):
        if lab[i] != -1 or not core[i]:
            continue
        lab[i] = c
        queue = [i]
        while queue:
            j = queue.pop()
            if not core[j]:
                continue
            for m in nbr[j]:
                if lab[m] == -1:
                    lab[m] = c
                    queue.append(m)
        c += 1
    return lab, core

P = np.array([[1, 1], [1.5, 1], [1, 1.6], [2, 1.4], [2.9, 2],
              [6, 6], [6.5, 6], [6, 6.6], [7, 6.3], [4, 9]])
for eps, mp in [(0.55, 3), (1.0, 3), (1.5, 3), (3.2, 3), (7.5, 3)]:
    lab, core = dbscan(P, eps, mp)
    print(eps, mp, lab, np.where(core)[0])

# 3. One EM iteration for a two-component 1-D mixture
xs = np.array([1, 2, 4, 8, 9.0])
mu = np.array([2.0, 8.0])
var = np.array([1.0, 1.0])
pi = np.array([.5, .5])

def pdf(x, m, v):
    return np.exp(-(x - m) ** 2 / (2 * v)) / np.sqrt(2 * np.pi * v)

def loglik(pi, mu, var):
    return np.log(sum(pi[k] * pdf(xs, mu[k], var[k])
                      for k in range(2))).sum()

w = np.stack([pi[k] * pdf(xs, mu[k], var[k]) for k in range(2)], 1)
r = w / w.sum(1, keepdims=True)
Nk = r.sum(0)
mu2 = (r * xs[:, None]).sum(0) / Nk
var2 = (r * (xs[:, None] - mu2) ** 2).sum(0) / Nk
print(r.round(4)[:, 0])
print(Nk.round(4), (Nk / len(xs)).round(4))
print(mu2.round(3), var2.round(4))
print(round(loglik(pi, mu, var), 3),
      round(loglik(Nk / 5, mu2, var2), 3))

# 4. GMM to k-means: responsibilities harden as sigma^2 -> 0
pts = np.array([1.0, 2.0, 4.0, 8.0, 9.0])
cent = np.array([2.0, 8.0])
for s2 in (4.0, 1.0, 0.25, 0.05):
    g = np.exp(-(pts[:, None] - cent[None]) ** 2 / (2 * s2))
    g /= g.sum(1, keepdims=True)
    print("sigma2", s2, "P(k=1|x=4)", round(float(g[2, 0]), 4))
```

*Output:*

```text
single
   (1, 2, 1, 2)
   (3, 4, 2, 2)
   (5, 7, 3, 3)
   (6, 8, 4, 5)
   (0, 9, 5, 6)
complete
   (1, 2, 1, 2)
   (3, 4, 2, 2)
   (5, 7, 5, 3)
   (0, 6, 6, 3)
   (8, 9, 15, 6)
average
   (1, 2, 1.0, 2)
   (3, 4, 2.0, 2)
   (5, 7, 4.0, 3)
   (0, 6, 5.5, 3)
   (8, 9, 8.6667, 6)
0.55 3 [-1 -1 -1 -1 -1 -1 -1 -1 -1 -1] []
1.0 3 [ 0  0  0  0 -1  1  1  1  1 -1] [0 1 2 5 6 7]
1.5 3 [ 0  0  0  0  0  1  1  1  1 -1] [0 1 2 3 5 6 7 8]
3.2 3 [0 0 0 0 0 1 1 1 1 1] [0 1 2 3 4 5 6 7 8]
7.5 3 [0 0 0 0 0 0 0 0 0 0] [0 1 2 3 4 5 6 7 8 9]
[1.     1.     0.9975 0.     0.    ]
[2.9975 2.0025] [0.5995 0.4005]
[2.332 8.494] [1.5545 0.2747]
-11.058 -9.741
sigma2 4.0 P(k=1|x=4) 0.8176
sigma2 1.0 P(k=1|x=4) 0.9975
sigma2 0.25 P(k=1|x=4) 1.0
sigma2 0.05 P(k=1|x=4) 1.0
```

**Reading the output.** The merge lists reproduce Solved Question 1 (each tuple: ids of the merged clusters, height, new size). The DBSCAN labelings match Solved Question 2 for $\varepsilon=0.55,1.0,1.5,3.2,7.5$. One EM iteration gives responsibilities $(1,1,0.9975,0,0)$, $N=(2.9975,2.0025)$, $\pi=(0.5995,0.4005)$, means $(2.332,8.494)$, variances $(1.5545,0.2747)$ and raises the log-likelihood from $-11.058$ to $-9.741$ (Solved Question 3). As $\sigma^2$ shrinks the responsibility of component $1$ for $x=4$ moves $0.8176\to0.9975\to1.0$.

**Complexity.** Naive agglomeration $O(n^3)$; DBSCAN here $O(n^2)$ because of the full distance matrix; EM $O(nK)$ per iteration in one dimension. **Edge cases:** a point equidistant from two centroids is assigned by lowest index; an empty cluster keeps its old centroid; ties in linkage are broken by smallest ids.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: k-means and silhouette on seven points

**Problem.** Cluster the points $A=(1,1)$, $B=(1.5,2)$, $C=(3,4)$, $D=(5,7)$, $E=(3.5,5)$, $F=(4.5,5)$, $G=(3.5,4.5)$ into $K=2$ clusters using Lloyd's k-means with initial centroids $B$ and $D$. (a) Run to convergence, tracking $J$. (b) Compute the silhouette of every point and the mean. (c) Compare with other values of $K$.

**Given.** $n=7$, $d=2$, $K=2$, Euclidean distance, $\boldsymbol\mu_1=(1.5,2)$, $\boldsymbol\mu_2=(5,7)$. **Approach.** Alternate assignment and update until stable, then evaluate.

**Iteration 1.** Distances to the centroids:

| Point | $d(\cdot,\boldsymbol\mu_1)$ | $d(\cdot,\boldsymbol\mu_2)$ | Cluster |
|:--|:--|:--|:--|
| A | 1.118 | 7.211 | 1 |
| B | 0.000 | 6.103 | 1 |
| C | 2.500 | 3.606 | 1 |
| D | 6.103 | 0.000 | 2 |
| E | 3.606 | 2.500 | 2 |
| F | 4.243 | 2.062 | 2 |
| G | 3.202 | 2.915 | 2 |

Clusters $\{A,B,C\}$ and $\{D,E,F,G\}$. With the *initial* centroids $J=26.5$. Update: $\boldsymbol\mu_1=(1.833,2.333)$, $\boldsymbol\mu_2=(4.125,5.375)$; after the update $J=12.208$.

**Iteration 2.**

| Point | $d(\cdot,\boldsymbol\mu_1)$ | $d(\cdot,\boldsymbol\mu_2)$ | Cluster |
|:--|:--|:--|:--|
| A | 1.572 | 5.376 | 1 |
| B | 0.471 | 4.276 | 1 |
| C | 2.034 | 1.777 | **2** |
| D | 5.640 | 1.846 | 2 |
| E | 3.145 | 0.729 | 2 |
| F | 3.771 | 0.530 | 2 |
| G | 2.734 | 1.075 | 2 |

$C$ moves to cluster 2. With the old centroids and new assignment $J=11.226$. Update: $\boldsymbol\mu_1=(1.25,1.5)$, $\boldsymbol\mu_2=(3.9,5.1)$, giving $J=8.525$.

**Iteration 3.** Assignments are unchanged ($C$ is $1.421$ from $\boldsymbol\mu_2$, $3.052$ from $\boldsymbol\mu_1$), so the algorithm stops. The objective values $26.5\to12.208\to11.226\to8.525\to8.525$ are non-increasing (Section 4.2). Final clusters $\{A,B\}$ and $\{C,D,E,F,G\}$, $J=8.525$.

**Silhouette (b).** Worked cases: $A$: $a=d(A,B)=1.118$, $b=\frac{3.606+7.211+4.717+5.315+4.301}{5}=5.030$, $s=0.778$. $C$: $a=\frac{3.606+1.118+1.803+0.707}{4}=1.808$ (distances to $D,E,F,G$), $b=\frac{3.606+2.500}2=3.053$, $s=0.408$.

| Point | A | B | C | D | E | F | G | Mean |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| $s(i)$ | 0.778 | 0.716 | 0.408 | 0.584 | 0.693 | 0.687 | 0.651 | **0.645** |

**Different $K$ (c).** Best-of-restarts $J=37.07,\ 8.525,\ 2.50,\ 1.29,\ 0.67$ for $K=1..5$: a sharp elbow at $K=2$. Silhouette means $K=2$: $0.645$, $K=3$: $0.539$, $K=4$: $0.360$. Both criteria select $K=2$.

**Interpretation.** $C$ is the least well clustered point ($0.41$): it lies in the gap between the groups and is exactly the point that switched clusters. $J$ alone cannot choose $K$ since it always decreases; the silhouette penalizes splitting a compact group. **Complexity:** $O(nKd)$ per iteration, $O(n^2d)$ for the silhouette.

### Worked Example 2: scaling changes the answer

**Problem.** For $A=(25,50000)$, $B=(45,52000)$, $C=(30,90000)$ find which person is nearest to $A$ before and after z-scoring.

**Solution.** Raw: $d(A,B)=\sqrt{20^2+2000^2}=2000.1$ and $d(A,C)=\sqrt{5^2+40000^2}=40000$, so $B$. The column means are $(33.33,\ 64000)$ and the population standard deviations $(8.50,\ 18403)$, so the z-scores are $A=(-0.98,-0.76)$, $B=(1.37,-0.65)$, $C=(-0.39,1.41)$ and $d(A,B)=2.36$, $d(A,C)=2.25$: now $C$ is nearest. **Interpretation:** the nearest neighbour, and therefore any distance-based clustering, flips because income in dollars swamped age in years; the choice of scaling is part of the model, and min-max scaling gives yet another near-tie ($1.001$ versus $1.031$).

### Worked Example 3: the Ward merge cost by hand

**Problem.** Compute the increase in within-cluster scatter $W$ when $A=\{(0,0),(2,0)\}$ is merged with $B=\{(5,4)\}$ and compare with the Ward formula.

**Solution.** $\text{SSE}(A)=1+1=2$ (the mean is $(1,0)$), $\text{SSE}(B)=0$. The merged mean is $(7/3,4/3)$ and the squared deviations are $5.444+1.778=7.222$, $0.111+1.778=1.889$, $7.111+7.111=14.222$, total $23.333$. The increase is $23.333-2-0=21.333$. Formula: $\dfrac{2\cdot1}{2+1}\lVert(1,0)-(5,4)\rVert^2=\dfrac23\cdot32=21.333$. **Interpretation:** the cost of merging grows with the squared distance of the means and with the product of the sizes; Ward always merges the cheapest pair, which keeps the clusters compact (Section 5.2).

---

## 7. Comparative Analysis

**Algorithms** are compared in the table of Section 2.9 (shape, noise, $K$, parameters, cost, assignment, new points) and the linkages in Section 2.4. The following adds the practical dimension.

| Aspect | k-means | Ward / average linkage | Single linkage | DBSCAN | GMM |
|:--|:--|:--|:--|:--|:--|
| Crescents (ARI) | 0.234 | 0.297 (Ward) | 1.0 | 1.0 | 0.461 |
| Needs $K$? | yes | cut afterwards | cut afterwards | no | yes |
| Sensitive to noise bridges | no | little | very | no (noise label) | little |
| Scales to $10^6$ points | yes | no | no | with an index | moderately |
| Internal index likes it | yes | yes | no | no | yes |

**Validation indices compared.**

| Index | Needs labels | Prefers | Fails when |
|:--|:--|:--|:--|
| Inertia $J$ | no | many clusters | $K$ larger always better |
| Silhouette | no | convex compact clusters | non-convex shapes, noise points |
| Calinski-Harabasz | no | compact, separated blobs | non-convex shapes |
| Davies-Bouldin | no | compact, separated blobs | non-convex shapes |
| Rand | yes | agreement (inflated by many small clusters) | chance agreement |
| ARI | yes | agreement beyond chance | labels not the target structure |

**Commonly confused pairs.** *k-means versus k-medoids:* means versus actual points. *Soft versus hard assignment:* GMM responsibilities versus k-means labels. *Single versus complete linkage:* nearest versus farthest member. *Rand index versus ARI:* chance-uncorrected versus corrected. *Noise label $-1$ versus a cluster.* *Elbow versus silhouette:* decreasing curve with a bend versus a score to maximize.

---

## 8. Real-World Applications and Case Studies

- **Customer segmentation.** Standardize purchase recency, frequency and spend, run k-means with k-means++ and restarts, choose $K$ with silhouette and business interpretability. *Limitation:* skewed spend needs a log transform first.
- **Document and embedding clustering.** Cluster normalized sentence embeddings with cosine (equivalently Euclidean on unit vectors, Module 5); reduce dimension first; hierarchical clustering gives a topic tree.
- **Geospatial and sensor data.** DBSCAN groups GPS pings into hotspots and flags isolated readings as noise; $\varepsilon$ has a physical meaning (metres).
- **Anomaly detection.** Points with low GMM likelihood or labelled DBSCAN noise are outlier candidates.
- **Image colour quantization.** k-means on pixel colours with $K=16$ gives a palette.
- **Case study, combining concepts.** A telecom operator groups subscribers by usage. Features (monthly minutes, data volume, tenure, plan price) are log-transformed and standardized; k-means++ with restarts proposes $K$ via elbow and silhouette; a GMM (BIC) checks whether overlapping elliptical segments fit better; ARI against the existing plan categories gives an external sanity check; stability under resampling and a profile of each segment confirm that the groups are usable by the marketing team.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Treating the k-means result as *the* clustering. It is only a local minimum that depends on initialization, so different seeds give different $J$. Run several restarts (or k-means++) and keep the lowest $J$; and a smaller $J$ for larger $K$ does **not** mean a better model because $J\to0$ as $K\to n$.

> **Watch Out:** Forgetting feature scaling or using the wrong distance. With raw (age, income) data the income axis alone decides every distance. For DBSCAN, $\varepsilon$ is expressed in the *scaled* units, and the neighbourhood count **includes the point itself**, which shifts which points are core.

> **Watch Out:** Using an internal index to "prove" an algorithm is right. Silhouette, Calinski-Harabasz and Davies-Bouldin reward convex compact clusters, so they favour k-means-shaped answers even when the true clusters are crescents. DBSCAN's noise points (label $-1$) must not be treated as a cluster of their own when computing indices.

> **Watch Out:** Reading a dendrogram height as comparable across linkages: single-linkage heights are minimum gaps, complete-linkage heights are diameters, and centroid linkage can produce inversions. Also remember that merges are greedy and irreversible.

> **Watch Out:** Assuming dimension reduction always rescues clustering in high dimensions. PCA keeps high-variance directions, which may be noise (Section 5.3: ARI $0.17$ after PCA with $500$ noise dimensions); relative contrast shrinks with $d$, so test whether your distances still discriminate.

> **Watch Out:** Quoting the Rand index as evidence of quality. It is inflated by the many pairs that are apart in both labelings; ARI corrects for chance ($\text{RI}=0.821$ but $\text{ARI}=0.545$ in the example). Purity is trivially $1$ with $n$ singleton clusters.

> **Watch Out:** Using one global $\varepsilon$ for clusters of very different density, or choosing GMM components without a likelihood regularizer. DBSCAN then merges the dense clusters or marks the sparse ones as noise, and a mixture component can collapse onto one point (singular covariance, infinite likelihood).

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (hierarchical clustering).** Cluster the one-dimensional data $3,8,9,13,15,18$ with single, complete and average linkage. (a) List the merge heights. (b) Give the two-cluster cut for each. (c) Explain the difference.

*Solution.* Label the points $p_0..p_5=3,8,9,13,15,18$. The closest pair $8,9$ is at $1$, then $13,15$ at $2$ for all three linkages.

*Single linkage (min distance):* merge $\{13,15\}$ with $18$ at $\min(5,3)=3$; merge $\{8,9\}$ with $\{13,15,18\}$ at $13-9=4$; merge $3$ with the rest at $8-3=5$. Heights $1,2,3,4,5$. Two-cluster cut: $\{3\}$ and $\{8,9,13,15,18\}$.

*Complete linkage (max distance):* $18$ joins $\{13,15\}$ at $\max(5,3)=5$; $3$ joins $\{8,9\}$ at $\max(5,6)=6$; the final merge at $18-3=15$. Heights $1,2,5,6,15$. Cut: $\{3,8,9\}$ and $\{13,15,18\}$.

*Average linkage:* $18$ joins $\{13,15\}$ at $(5+3)/2=4$; $3$ joins $\{8,9\}$ at $(5+6)/2=5.5$; final merge at the mean of nine cross distances $(10+12+15+5+7+10+4+6+9)/9=78/9=8.667$. Heights $1,2,4,5.5,8.667$. Cut: $\{3,8,9\}$ and $\{13,15,18\}$.

(c) Single linkage only looks at the *nearest* members, so the gap $9\to13$ ($=4$) is smaller than $3\to8$ ($=5$) and it keeps chaining $8,9,13,15,18$, leaving $3$ as an outlier. Complete and average linkage account for the whole cluster extent, so the balanced split with the larger overall gap wins. Section 5.4 prints the merge lists (tuples: ids of the merged clusters, height, new size; leaves $0..5$, new clusters numbered $6,7,\dots$).

**Question 2 (DBSCAN).** Points: $P_0=(1,1)$, $P_1=(1.5,1)$, $P_2=(1,1.6)$, $P_3=(2,1.4)$, $P_4=(2.9,2)$, $P_5=(6,6)$, $P_6=(6.5,6)$, $P_7=(6,6.6)$, $P_8=(7,6.3)$, $P_9=(4,9)$. Apply DBSCAN with $\varepsilon=1.0$, $\text{MinPts}=3$ (neighbourhood includes the point). (a) Classify every point. (b) What happens for $\varepsilon=0.55$, $1.5$, $3.2$ and $7.5$?

*Solution.* (a) Counts within $1.0$ (including self): $P_0$: $\{P_0,P_1,P_2\}=3$ ($d(P_0,P_3)=1.08>1$); $P_1$: $\{P_0,P_1,P_2,P_3\}=4$; $P_2$: $\{P_0,P_1,P_2\}=3$ ($d(P_2,P_3)=1.02$); $P_3$: $\{P_1,P_3\}=2$; $P_4$: $1$; $P_5$: $\{P_5,P_6,P_7\}=3$; $P_6$: $4$; $P_7$: $3$ ($d(P_7,P_8)=1.04$); $P_8$: $\{P_6,P_8\}=2$; $P_9$: $1$. **Core:** $P_0,P_1,P_2,P_5,P_6,P_7$. **Border:** $P_3$ (within $0.64$ of core $P_1$) and $P_8$ (within $0.58$ of core $P_6$). **Noise:** $P_4,P_9$. Clusters $\{P_0,P_1,P_2,P_3\}$ and $\{P_5,P_6,P_7,P_8\}$.

(b)

| $\varepsilon$ | Result |
|:--|:--|
| 0.55 | no point has $\ge3$ neighbours: **everything is noise** |
| 1.0 | two clusters as above; $P_4,P_9$ noise |
| 1.5 | $P_3$ becomes core and $P_4$ a border point of cluster 1; still two clusters, $P_9$ noise |
| 3.2 | $P_9$ ($3.12$ from $P_7$) becomes a border point of cluster 2; two clusters, no noise |
| 7.5 | every point is core and all lie in one cluster |

Raising MinPts to $4$ at $\varepsilon=1.0$ leaves only $P_1$ and $P_6$ as cores but the same two clusters and noise. Section 5.4 (and scikit-learn in Section 5.2) reproduce these labelings.

**Question 3 (mixture model and external validation).** (a) For the 1-D data $x=(1,2,4,8,9)$ run one EM iteration of a two-component Gaussian mixture starting from $\mu=(2,8)$, $\sigma^2=(1,1)$, $\pi=(0.5,0.5)$. (b) Two labelings of eight points are $a=(0,0,0,1,1,1,2,2)$ (truth) and $b=(0,0,1,1,1,1,2,2)$ (clustering). Compute the Rand index and ARI.

*Solution.* (a) *E-step:* for $x=4$, $\mathcal N(4\mid2,1)=0.0540$, $\mathcal N(4\mid8,1)=0.000134$, so $\gamma_{31}=0.0540/(0.0540+0.000134)=0.9975$. Responsibilities for component 1: $(1.000,1.000,0.9975,0.000,0.000)$. *M-step:* $N_1=2.9975$, $N_2=2.0025$, so $\pi=(0.5995,0.4005)$; $\mu_1=\frac{1+2+0.9975\cdot4}{2.9975}=2.332$, $\mu_2=\frac{0.0025\cdot4+8+9}{2.0025}=8.494$; variances $\sigma_1^2=1.5545$, $\sigma_2^2=0.2747$. The log-likelihood rises from $-11.058$ to $-9.741$, confirming EM's monotone improvement (Section 5.4). The point $x=4$ goes to the left component, but as a soft assignment it keeps a small probability of belonging to the right one.

(b) Contingency counts $n_{ij}$ (truth $i$, cluster $j$): $(0,0)=2$, $(0,1)=1$, $(1,1)=3$, $(2,2)=2$; truth sizes $(3,3,2)$, cluster sizes $(2,4,2)$; $\binom82=28$. Pairs together in both $=\sum\binom{n_{ij}}2=1+0+3+1=5$; truth-together $\sum\binom{a_i}2=7$; cluster-together $\sum\binom{b_j}2=8$. Pairs apart in both $=28-7-8+5=18$, so $\text{RI}=(5+18)/28=0.821$. Expected agreement $7\cdot8/28=2$, so $\text{ARI}=\dfrac{5-2}{\frac12(7+8)-2}=\dfrac3{5.5}=0.545$. RI looks high because most pairs are apart in both; ARI corrects for chance (Section 5.3 confirms both numbers).

**Question 4 (internal versus external validation).** On two crescents a k-means partition has silhouette $0.488$ and the true partition $0.327$. Which clustering is better, and how do you explain the numbers?

*Solution.* The true crescents are the better clustering: against the truth k-means has ARI $0.234$ (almost chance) and DBSCAN $1.0$. The silhouette prefers k-means because it rewards compactness: in a crescent, points at the two ends are far from each other (large $a$) and may be close to the other crescent (small $b$), which lowers their silhouette even though the clustering is right. Calinski-Harabasz ($440.7$ versus $193.5$) and Davies-Bouldin ($0.781$ versus $1.167$) fail the same way. Internal indices measure agreement with the algorithm's own assumptions (convex compact clusters), so they cannot arbitrate between algorithms with different assumptions; use a density-aware criterion, domain knowledge and stability.

**Question 5 (choosing $K$ for a mixture with BIC).** For three well separated blobs the BIC of Gaussian mixtures with $K=1..5$ is $3494.2,\ 2975.3,\ 2882.9,\ 2909.6,\ 2945.6$. Choose $K$ and explain why the likelihood alone would not.

*Solution.* BIC $=p\ln n-2\ln\hat L$ with lower being better, so choose $K=3$ (minimum $2882.9$). The likelihood never decreases when components are added, so maximizing $\ln\hat L$ would always pick the largest $K$; the term $p\ln n$ penalizes parameters. With full covariances in 2-D, $p=6K-1$ ($2$ mean and $3$ covariance values plus a weight per component, minus one for the weights summing to one), which for $K=3$ is $17$ and $17\ln400=101.9$. The rise from $2882.9$ to $2909.6$ at $K=4$ shows the extra component improves the fit by less than its penalty.

**Question 6 (elbow and silhouette together).** Best inertias for $K=1..4$ are $37.071,\ 8.525,\ 2.5,\ 1.292$ and silhouettes $\text{nan},\ 0.645,\ 0.539,\ 0.36$. Which $K$ is supported?

*Solution.* The inertia drops by $28.55$ from $K=1$ to $2$, by $6.03$ from $2$ to $3$ and by $1.21$ from $3$ to $4$: the biggest gain is at $K=2$ and the curve flattens afterwards (the elbow). The silhouette is defined only for $K\ge2$ and is highest at $K=2$ ($0.645$). Both criteria agree on $K=2$. If they disagreed one would examine cluster stability and interpretability, since neither is a proof.

---

## 11. Independent Practice Questions

1. Prove that the increase in the within-cluster sum of squares when two clusters $A$ and $B$ are merged equals $\dfrac{\lvert A\rvert\lvert B\rvert}{\lvert A\rvert+\lvert B\rvert}\lVert\boldsymbol\mu_A-\boldsymbol\mu_B\rVert^2$ (the Ward criterion). Then verify it numerically for the one-dimensional clusters $A=\{1,2,3\}$ and $B=\{7,9\}$, and state which linkage-based method this formula defines.

2. The points $(0,0)$, $(0,1)$, $(1,0)$, $(5,5)$, $(5,6)$, $(6,5)$ are to be clustered. Compute the Euclidean distance matrix, run agglomerative clustering with single, complete and average linkage and list the merge heights, cut each tree into two clusters, and compute the silhouette score of the resulting two-cluster solution. Then add a seventh point $(3,3)$ and discuss how each linkage's result may change.

3. A dataset has $10{,}000$ customers described by $5{,}000$ sparse behavioural features of very different scales, with two interleaved crescent-shaped segments and about $5\%$ outliers. Propose a complete clustering pipeline (scaling, dimension reduction, algorithm, parameter selection, validation), justify each choice using the failure modes of k-means, hierarchical clustering and DBSCAN, and explain how you would decide whether the final clusters are trustworthy when no labels exist.

4. The one-dimensional data are $1,2,3,10,11,12,30$. (a) With first centre $2$, compute the k-means++ probability of each other point being chosen as the second centre. (b) Run Lloyd's algorithm with $K=2$ from the initial centres $2$ and $30$ until convergence and give $J$ at each stage. (c) Compute the silhouette of the points $30$ and $12$ for the final clustering. (d) Say what the run with $K=3$ would be expected to do and which $K$ the elbow and silhouette would favour.

5. (a) Run DBSCAN with $\varepsilon=1.0$ and MinPts $=4$ on the points $(0,0),(0,0.8),(0.8,0),(0.8,0.8),(1.6,0.8),(5,5),(5,5.9),(9,0)$ and classify each point as core, border or noise. (b) Repeat with $\varepsilon=1.7$ and describe what changes. (c) The true classes are $(0,0,0,0,0,1,1,2)$ and a k-means run with $K=2$ gives $(0,0,0,0,0,1,1,1)$: compute the contingency table, the Rand index and the adjusted Rand index. (d) Explain why DBSCAN can label a point noise although k-means must assign it to a cluster.

---

## 12. Quick Revision Sheet

**Formulation and distances**

| Item | Key fact |
|:--|:--|
| Clustering | partition unlabelled data; no ground truth, so the objective defines the answer |
| Scatter | $T=W+B$; minimizing $W$ equals maximizing $B$ |
| Euclidean / Manhattan / cosine | continuous / outlier-robust / direction only |
| Mahalanobis | $\sqrt{(x-y)^\top\Sigma^{-1}(x-y)}$; handles correlated features |
| Scaling | z-score or min-max; large-unit features dominate otherwise |
| Unit vectors | $\lVert x-y\rVert^2=2-2\cos\theta$ |

**k-means**

| Item | Key fact |
|:--|:--|
| Objective | $J=\sum_k\sum_{i\in C_k}\lVert x_i-\mu_k\rVert^2$ (NP-hard) |
| Steps | assign to nearest centroid; centroid = mean (minimizer, Section 4.2) |
| Convergence | $J$ non-increasing, finite partitions, local minimum |
| Cost | $O(nKdI)$ time, $O((n+K)d)$ memory |
| Initialization | k-means++: $P(x)\propto D(x)^2$; use restarts |
| Choosing $K$ | elbow, silhouette, gap statistic |
| Weaknesses | needs $K$, convex equal-size clusters, outliers, scale, local optima |
| Relations | k-medoids (robust), mini-batch, GMM limit $\sigma^2\to0$ |

**Hierarchical**

| Item | Key fact |
|:--|:--|
| Agglomerative | merge closest pair until one cluster; $O(n^3)$ naive, $O(n^2\log n)$ heap, $O(n^2)$ memory |
| Linkage | single = min (chaining), complete = max, average = mean, Ward = least increase in $W$, centroid (inversions) |
| Dendrogram | height = linkage distance; cut for $K$ clusters; greedy and irreversible |

**DBSCAN**

| Item | Key fact |
|:--|:--|
| Parameters | $\varepsilon$, MinPts (neighbourhood includes the point) |
| Point types | core ($\ge$ MinPts), border (near a core), noise |
| Cluster | maximal density-connected set |
| Choosing | MinPts $\ge d+1$; $\varepsilon$ at the k-distance knee |
| Cost | $O(n\log n)$ with an index, $O(n^2)$ otherwise |
| Weaknesses | one density level, high $d$, parameter sensitivity |

**Mixtures (supplementary)**

| Item | Key fact |
|:--|:--|
| Model | $p(x)=\sum_k\pi_k\mathcal N(x\mid\mu_k,\Sigma_k)$ |
| E-step | $\gamma_{ik}=\pi_k\mathcal N_k/\sum_j\pi_j\mathcal N_j$ |
| M-step | $N_k=\sum\gamma_{ik}$, $\pi_k=N_k/n$, weighted mean and covariance |
| Properties | likelihood never decreases, local maximum, $K$ by BIC $=p\ln n-2\ln\hat L$ |

**High dimensions and validation**

| Item | Key fact |
|:--|:--|
| Curse | $(d_{\max}-d_{\min})/d_{\min}\to0$; remedies: select features, reduce dimension (PCA keeps variance not clusters), cosine, subspace clustering |
| Silhouette | $s=(b-a)/\max(a,b)\in[-1,1]$, mean over points |
| Other internal | Calinski-Harabasz (high), Davies-Bouldin (low), WCSS (elbow) |
| External | $\text{RI}=(a+d)/\binom n2$; ARI corrected for chance (0 random, 1 perfect); purity, NMI |
| Limits | internal indices favour convex clusters; use several indices and stability |

**Algorithm comparison**

| | Shape | Noise | $K$ needed | Scale |
|:--|:--|:--|:--|:--|
| k-means | convex | no | yes | best |
| Hierarchical | by linkage | single linkage chains | no | poor ($n^2$) |
| DBSCAN | arbitrary | yes | no | good with index |
| GMM | ellipsoid | no | yes | $O(nKd^2)$ |

**Decision rules and traps:** scale first; k-means for round clusters at large $n$; DBSCAN for arbitrary shapes plus noise; Ward or average linkage for a tree; GMM for overlapping ellipsoids and soft membership; validate with more than one index; internal indices cannot prove an algorithm right; RI is inflated, use ARI.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** Module 1 (maximum likelihood, Gaussians, PCA) supplies the mathematics; Module 5 (embeddings, cosine similarity) supplies the representations that are most often clustered; Module 3 and 4 latent codes (autoencoders, VAEs) support deep clustering; Module 6 (mixture densities, BIC) and Module 8 (applications) build on mixtures and anomaly detection.

**Established knowledge.** Lloyd's algorithm, k-means++, linkage criteria, DBSCAN, EM for Gaussian mixtures, silhouette and ARI are standard textbook material. The relative merit of deep clustering is an active research question.

**Suggested resources.**

- Hastie, Tibshirani and Friedman, *The Elements of Statistical Learning*, chapter 14 (unsupervised learning, clustering).
- Bishop, *Pattern Recognition and Machine Learning*, chapter 9 (mixture models and EM).
- Arthur and Vassilvitskii, "k-means++: The Advantages of Careful Seeding".
- Ester, Kriegel, Sander and Xu, "A Density-Based Algorithm for Discovering Clusters" (DBSCAN).
- Rousseeuw, "Silhouettes: a graphical aid to the interpretation and validation of cluster analysis".
- Hubert and Arabie, "Comparing Partitions" (the adjusted Rand index).
- Campello, Moulavi and Sander, "Density-Based Clustering Based on Hierarchical Density Estimates" (HDBSCAN).
- Scikit-learn user guide, section on clustering.

**Optional advanced material.** Spectral clustering, deep clustering, subspace clustering and consensus clustering are research-level or specialized topics beyond the syllabus.
