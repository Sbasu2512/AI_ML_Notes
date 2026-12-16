# Modern Clustering Techniques

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** Clustering is sorting a pile of unlabelled objects into groups so that things in the same group look alike and things in different groups look different, without anyone telling the algorithm what the groups are. "Alike" can mean *close to a common centre*, *linked through a chain of neighbours*, or *living in the same crowded region*, and each of these meanings gives a different algorithm and a different answer on the same data.

---

## 7.1 Clustering Problem Formulation and Unsupervised Objectives

**Definition.** Given unlabelled data $X=\{\mathbf{x}_1,\dots,\mathbf{x}_n\}\subset\mathbb{R}^d$, **clustering** finds a grouping $\mathcal{C}=\{C_1,\dots,C_K\}$ such that points in the same cluster are more similar to one another than to points in other clusters. Here $n$ is the number of points, $d$ the number of features and $K$ the number of clusters.

| Output type | Meaning | Example |
|---|---|---|
| **Hard partition** | each point in exactly one cluster; $C_i\cap C_j=\emptyset$, $\bigcup_kC_k=X$ | k-means |
| **Soft / fuzzy** | each point has a membership probability $\gamma_{ik}$ with $\sum_k\gamma_{ik}=1$ | Gaussian mixture |
| **Hierarchical** | a nested tree of partitions | agglomerative clustering |
| **Partial with noise** | some points belong to no cluster | DBSCAN |

**Why clustering is hard to define.** There is no ground-truth label to minimize error against, so the notion of a "good" cluster comes entirely from the *objective* we choose and the *similarity measure* we use. Different objectives encode different assumptions:

| Family | What a cluster is | Objective / principle |
|---|---|---|
| Centroid | points close to a representative centre | minimize within-cluster squared distance |
| Hierarchical | a node in a merge tree | greedy merging by a linkage rule |
| Density | a dense region separated by sparse regions | density-reachability |
| Model-based | samples from one component of a mixture | maximize likelihood |
| Graph/spectral *(Supplementary)* | a well-connected subgraph | minimize graph cut |

```mermaid
flowchart TD
    A["Clustering"] --> B["Partitional"]
    A --> C["Hierarchical"]
    A --> D["Density-based"]
    B --> B1["Centroid:<br/>k-means, k-medoids"]
    B --> B2["Model-based:<br/>Gaussian mixture, EM"]
    C --> C1["Agglomerative<br/>bottom-up"]
    C --> C2["Divisive<br/>top-down"]
    D --> D1["DBSCAN"]
    D --> D2["OPTICS, HDBSCAN"]
```

*Figure 1. Taxonomy of the clustering methods in this module.*

**Scatter decomposition (the core unsupervised objective).** Let $\boldsymbol\mu_k$ be the mean of cluster $C_k$ (with $n_k=\lvert C_k\rvert$ points) and $\boldsymbol\mu$ the global mean. For every point, write $\mathbf{x}_i-\boldsymbol\mu=(\mathbf{x}_i-\boldsymbol\mu_k)+(\boldsymbol\mu_k-\boldsymbol\mu)$ and square:

$$\underbrace{\sum_{k}\sum_{i\in C_k}\lVert\mathbf{x}_i-\boldsymbol\mu\rVert^2}_{T\ \text{(total scatter)}}=\underbrace{\sum_k\sum_{i\in C_k}\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2}_{W\ \text{(within-cluster)}}+\underbrace{\sum_kn_k\lVert\boldsymbol\mu_k-\boldsymbol\mu\rVert^2}_{B\ \text{(between-cluster)}}.$$

The cross term $2\sum_k(\boldsymbol\mu_k-\boldsymbol\mu)^\top\sum_{i\in C_k}(\mathbf{x}_i-\boldsymbol\mu_k)$ vanishes because the deviations from a cluster's own mean sum to zero. $T$ does not depend on the clustering, so **minimizing $W$ is the same as maximizing $B$**: compact and well-separated are one and the same goal under this objective.

---

## 7.2 Similarity, Distance Measures and Feature Scaling

A clustering algorithm only ever sees pairwise (dis)similarities, so the choice of distance is a modelling decision. A **metric** $d$ satisfies $d(\mathbf{x},\mathbf{y})\ge0$, $d(\mathbf{x},\mathbf{y})=0\Leftrightarrow\mathbf{x}=\mathbf{y}$, symmetry, and the triangle inequality $d(\mathbf{x},\mathbf{z})\le d(\mathbf{x},\mathbf{y})+d(\mathbf{y},\mathbf{z})$.

| Measure | Formula | Use when |
|---|---|---|
| Euclidean ($L_2$) | $\sqrt{\sum_j(x_j-y_j)^2}$ | continuous, comparably scaled features; k-means, Ward |
| Manhattan ($L_1$) | $\sum_j\lvert x_j-y_j\rvert$ | outlier-robust, grid-like or high-dimensional data |
| Minkowski ($L_p$) | $\big(\sum_j\lvert x_j-y_j\rvert^p\big)^{1/p}$ | generalizes the two above ($p=1,2,\infty$) |
| Cosine distance | $1-\dfrac{\mathbf{x}^\top\mathbf{y}}{\lVert\mathbf{x}\rVert\lVert\mathbf{y}\rVert}$ | text and embeddings: direction matters, length does not |
| Mahalanobis | $\sqrt{(\mathbf{x}-\mathbf{y})^\top\Sigma^{-1}(\mathbf{x}-\mathbf{y})}$ | correlated features; equals Euclidean when $\Sigma=I$ |
| Hamming / Jaccard | fraction of differing bits / $1-\frac{\lvert A\cap B\rvert}{\lvert A\cup B\rvert}$ | binary, categorical or set data |
| Gower *(Supplementary)* | average of per-feature normalized dissimilarities | mixed numeric and categorical |

Here $\Sigma$ is the covariance matrix of the data. For unit-length vectors, $\lVert\mathbf{x}-\mathbf{y}\rVert^2=2-2\cos\theta$ (Module 5), so cosine and Euclidean clusterings of normalized embeddings coincide.

**Feature scaling.** Distances add up contributions from every feature, so a feature measured in large units dominates. Typical remedies:

- **Standardization (z-score):** $x'_j=(x_j-\bar x_j)/s_j$, zero mean and unit variance.
- **Min-max scaling:** $x'_j=(x_j-\min_j)/(\max_j-\min_j)\in[0,1]$ (sensitive to outliers).
- **Whitening/Mahalanobis:** removes correlations as well.

**Numerical illustration.** Three people described by (age, income): $A=(25,\,50000)$, $B=(45,\,52000)$, $C=(30,\,90000)$. Raw Euclidean distances: $d(A,B)=2000.1$, $d(A,C)=40000$, so $A$ is "closest" to $B$ even though they are 20 years apart, because income swamps age. After z-scoring each feature: $d(A,B)=2.36$, $d(A,C)=2.25$, so $A$ is now closest to $C$. The clustering changes completely, purely through scaling. Scaling statistics must be computed on the data used for fitting (and reused for new points).

---

## 7.3 Centroid-Based Clustering: k-Means

### 7.3.1 Objective

k-means partitions the data into $K$ clusters by minimizing the **within-cluster sum of squares** (WCSS, also called inertia or distortion):

$$J(C,\boldsymbol\mu)=\sum_{k=1}^{K}\sum_{\mathbf{x}_i\in C_k}\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2 ,$$

where $C_k$ is the set of points assigned to cluster $k$ and $\boldsymbol\mu_k$ its centroid. Equivalently with binary assignments $z_{ik}\in\{0,1\}$ ($\sum_kz_{ik}=1$): $J=\sum_i\sum_kz_{ik}\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2$. Finding the global minimum is NP-hard, so we use a local-search heuristic.

### 7.3.2 Lloyd's algorithm (assignment and update steps)

```mermaid
flowchart TD
    S["Initialize K centroids"] --> A["Assignment step:<br/>assign each point to<br/>its nearest centroid"]
    A --> U["Update step:<br/>recompute each centroid<br/>as the mean of its points"]
    U --> Q{"Did any assignment<br/>or centroid change?"}
    Q -- "yes" --> A
    Q -- "no" --> E["Converged: local minimum of J"]
```

*Figure 2. Lloyd's k-means loop alternates between two steps, each of which can only decrease $J$.*

**Derivation of the two steps** (coordinate descent on $J$):

1. *Assignment step* (fix $\boldsymbol\mu$): $J$ is a sum of per-point terms, each minimized by choosing the cluster with the smallest $\lVert\mathbf{x}_i-\boldsymbol\mu_k\rVert^2$. So $z_{ik}=1$ for $k=\arg\min_j\lVert\mathbf{x}_i-\boldsymbol\mu_j\rVert^2$.
2. *Update step* (fix assignments): differentiate $J$ with respect to $\boldsymbol\mu_k$,
$$\frac{\partial J}{\partial\boldsymbol\mu_k}=-2\sum_{i\in C_k}(\mathbf{x}_i-\boldsymbol\mu_k)=0\;\Longrightarrow\;\boldsymbol\mu_k=\frac1{n_k}\sum_{i\in C_k}\mathbf{x}_i .$$
The second derivative is $2n_k>0$, so the mean is a minimum. (With $L_1$ distance the minimizer would be the median, giving k-medians.)

**Convergence.** Each step cannot increase $J$, $J\ge0$, and there are finitely many partitions ($K^n$), so the algorithm stops after finitely many iterations at a **local minimum** (a fixed point). It does not guarantee the global minimum.

```text
Algorithm  K-MEANS(X, K)
  choose initial centroids mu_1..mu_K
  repeat
      for each x_i:  c_i <- argmin_k || x_i - mu_k ||^2     # assign
      for each k:    mu_k <- mean{ x_i : c_i = k }          # update
  until assignments do not change
  return clusters, centroids
```

**Complexity.** One iteration costs $O(nKd)$ time (distances from $n$ points to $K$ centres in $d$ dimensions) and the algorithm needs $I$ iterations, so $O(nKdI)$ in total with $O((n+K)d)$ memory. In practice $I$ is small (tens), so k-means is linear in $n$ and scales to millions of points; **mini-batch k-means** updates the centroids from random subsets for even greater speed.

### 7.3.3 Initialization

The result depends strongly on the starting centroids, because the objective has many local minima.

- **Random / Forgy:** pick $K$ random data points. Cheap but can pick two centres in the same cluster.
- **k-means++:** pick the first centre uniformly; then pick each new centre $\mathbf{x}$ with probability proportional to $D(\mathbf{x})^2$, the squared distance to the nearest centre already chosen. Far-away points are more likely to become centres, which spreads them out. It is $O(\log K)$-competitive with the optimum in expectation.
- **Multiple restarts:** run several initializations and keep the lowest $J$.

For the data of the worked example with first centre $B=(1.5,2)$, the squared distances to $B$ are $(1.25,0,6.25,37.25,13,18,10.25)$ for $A,\dots,G$ with total $86$, so $D$ is chosen next with probability $37.25/86=0.433$ and its near neighbour $A$ with only $0.015$.

### 7.3.4 Choosing $K$ and other practicalities

- **Elbow method:** plot $J$ against $K$; $J$ always decreases with $K$ (it is $0$ at $K=n$), so look for the bend where gains become marginal.
- **Silhouette** (Section 7.8) maximized over $K$; **gap statistic** *(Supplementary)*.
- Empty clusters can occur; re-seed them with the point farthest from its centroid.

### 7.3.5 Limitations

- Requires $K$ in advance and finds only **convex, roughly spherical, similarly sized** clusters (the boundaries between centroids are straight lines).
- Sensitive to **outliers** (a mean is pulled by extreme points), **feature scaling** and **initialization**.
- Defined only for numeric data with Euclidean-like geometry (use **k-medoids/PAM**, which uses actual data points as centres and any distance, at $O(K(n-K)^2)$ cost per iteration, for robustness or categorical data).

**Link to mixtures.** k-means is the **hard-assignment limit** of a Gaussian mixture with equal weights and a shared spherical covariance $\sigma^2I$ as $\sigma^2\to0$: the responsibilities become 0/1 and the M-step becomes the centroid mean (Section 7.6).

---

## 7.4 Hierarchical Clustering

Instead of a single partition at a fixed $K$, hierarchical clustering produces a **tree of nested clusterings** from which any $K$ can be read off.

- **Agglomerative (bottom-up):** start with $n$ singleton clusters and repeatedly merge the two closest clusters until one remains. This is the standard approach.
- **Divisive (top-down):** start with one cluster and recursively split. An exact search over all $2^{n-1}-1$ splits is infeasible, so heuristics are used (e.g. **bisecting k-means** repeatedly splits the cluster with the largest scatter).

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

### 7.4.1 Linkage criteria

Linkage defines the distance between two clusters $A$ and $B$ from point distances $d(\mathbf{a},\mathbf{b})$:

| Linkage | $D(A,B)$ | Behaviour |
|---|---|---|
| **Single** | $\min_{a\in A,b\in B}d(a,b)$ | follows chains; finds elongated or non-convex shapes but suffers from **chaining** and is sensitive to noise bridges |
| **Complete** | $\max_{a\in A,b\in B}d(a,b)$ | compact clusters of similar diameter; sensitive to outliers |
| **Average (UPGMA)** | $\frac1{\lvert A\rvert\lvert B\rvert}\sum_{a,b}d(a,b)$ | compromise between single and complete |
| **Centroid** | $d(\boldsymbol\mu_A,\boldsymbol\mu_B)$ | can produce *inversions* (a later merge at a lower height) |
| **Ward** | $\dfrac{\lvert A\rvert\lvert B\rvert}{\lvert A\rvert+\lvert B\rvert}\lVert\boldsymbol\mu_A-\boldsymbol\mu_B\rVert^2$ | merges the pair that increases total within-cluster variance $W$ the least; produces compact, k-means-like clusters |

**Complexity.** The naive algorithm recomputes distances at each of $n-1$ merges: $O(n^3)$ time. Using a priority queue gives $O(n^2\log n)$; single linkage can be done in $O(n^2)$. Memory is $O(n^2)$ for the distance matrix, which limits use to roughly tens of thousands of points.

### 7.4.2 Dendrograms

A **dendrogram** draws the merge tree: leaves are points, each internal node is a merge, and the **height** of a node is the linkage distance at which the merge happened. Cutting the tree with a horizontal line at height $h$ gives the clusters (the number of branches crossed is $K$). A long vertical gap between successive merge heights suggests a natural cut. Merge order in a dendrogram is deterministic (no random initialization) and no $K$ is needed in advance, but merges are **greedy and irreversible**: a bad early merge is never undone.

**Advantages and limitations.** Works with any distance and gives a multi-scale view; however it is expensive for large $n$, sensitive to the linkage choice and to noise, and gives no direct way to assign new points.

---

## 7.5 Density-Based Clustering: DBSCAN

**Idea.** A cluster is a region where points are packed densely, separated from other clusters by regions of low density. Points in sparse regions are **noise**. This allows arbitrarily shaped clusters and needs no $K$.

**Parameters.**

- $\varepsilon$ (eps): the neighbourhood radius.
- $\text{MinPts}$ (min samples): the number of points required in a neighbourhood for it to count as dense.

**Definitions.** The $\varepsilon$-neighbourhood of $p$ is $N_\varepsilon(p)=\{q\in X: d(p,q)\le\varepsilon\}$ (it **includes $p$ itself**).

| Term | Definition |
|---|---|
| **Core point** | $\lvert N_\varepsilon(p)\rvert\ge\text{MinPts}$ |
| **Border point** | not core, but lies in $N_\varepsilon(c)$ of some core point $c$ |
| **Noise point** | neither core nor border |
| **Directly density-reachable** | $q$ is directly reachable from $p$ if $p$ is core and $q\in N_\varepsilon(p)$ |
| **Density-reachable** | $q$ is reachable from $p$ through a chain of directly reachable steps $p=p_1,\dots,p_m=q$ (all $p_1..p_{m-1}$ core) |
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

*Figure 3. Classification of every point in DBSCAN. Only core points can grow a cluster; border points are on its edge.*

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

**Choosing parameters.** Use $\text{MinPts}\ge d+1$ (commonly $2d$; at least $3$ to $5$ for 2-D data). For $\varepsilon$, plot the sorted distance of every point to its $k$-th nearest neighbour ($k=\text{MinPts}$) and take the "knee" of this **k-distance plot**: a smaller $\varepsilon$ labels more points noise, a larger $\varepsilon$ merges clusters.

**Complexity.** Each point needs one range query. Naively $O(n^2)$; with a spatial index (k-d tree, ball tree) $O(n\log n)$ in low dimensions. Memory $O(n)$.

**Strengths.** Arbitrary shapes, explicit outlier handling, no $K$, deterministic apart from border-point ties. **Weaknesses.** A single global $\varepsilon$ cannot handle clusters of very different density (OPTICS and HDBSCAN address this), degrades in high dimensions where distances concentrate, and a border point reachable from two clusters is assigned to whichever is found first.

---

## 7.6 Model-Based (Probabilistic) Clustering *(Supplementary depth)*

**Generative view.** Assume the data come from a **Gaussian mixture model (GMM)**:

$$p(\mathbf{x})=\sum_{k=1}^{K}\pi_k\,\mathcal{N}(\mathbf{x}\mid\boldsymbol\mu_k,\Sigma_k),\qquad \pi_k\ge0,\ \sum_k\pi_k=1,$$

where $\pi_k$ is the mixing weight (prior probability of component $k$), $\boldsymbol\mu_k$ its mean and $\Sigma_k$ its covariance. Each point is generated by first drawing a hidden label $z\sim\text{Categorical}(\pi)$ and then $\mathbf{x}\mid z=k\sim\mathcal{N}(\boldsymbol\mu_k,\Sigma_k)$. Clustering is inference of $z$.

**Soft assignment (responsibilities).** By Bayes' rule

$$\gamma_{ik}=P(z_i=k\mid\mathbf{x}_i)=\frac{\pi_k\,\mathcal{N}(\mathbf{x}_i\mid\boldsymbol\mu_k,\Sigma_k)}{\sum_{j}\pi_j\,\mathcal{N}(\mathbf{x}_i\mid\boldsymbol\mu_j,\Sigma_j)} .$$

**Expectation-Maximization (EM)** maximizes the log-likelihood $\sum_i\log\sum_k\pi_k\mathcal{N}(\mathbf{x}_i\mid\boldsymbol\mu_k,\Sigma_k)$, which has no closed form because of the sum inside the logarithm.

- **E-step:** compute $\gamma_{ik}$ with the current parameters.
- **M-step:** with $N_k=\sum_i\gamma_{ik}$,
$$\pi_k=\frac{N_k}{n},\quad\boldsymbol\mu_k=\frac1{N_k}\sum_i\gamma_{ik}\mathbf{x}_i,\quad\Sigma_k=\frac1{N_k}\sum_i\gamma_{ik}(\mathbf{x}_i-\boldsymbol\mu_k)(\mathbf{x}_i-\boldsymbol\mu_k)^\top .$$

*Origin of the mean update:* setting $\partial\log L/\partial\boldsymbol\mu_k=\sum_i\gamma_{ik}\Sigma_k^{-1}(\mathbf{x}_i-\boldsymbol\mu_k)=0$ gives the $\gamma$-weighted mean, exactly the k-means update with weights instead of 0/1 membership.

**Properties.** EM never decreases the log-likelihood and converges to a local maximum, so use several restarts (initialize from k-means). Covariance structure ranges from spherical (k-means-like) through diagonal to full (arbitrary ellipsoids), and $K$ can be chosen by the **Bayesian information criterion** $\text{BIC}=p\ln n-2\ln\hat L$ ($p$ = number of free parameters; lower is better). Pitfalls: a component collapsing onto a single point makes $\Sigma_k\to0$ and the likelihood unbounded (add a small regularizer to $\Sigma_k$), and non-Gaussian clusters are poorly modelled.

---

## 7.7 High-Dimensional Clustering Challenges

As $d$ grows, three things go wrong.

1. **Distance concentration.** For $d$ independent coordinates, squared distances to a query point have mean growing like $d$ but standard deviation growing only like $\sqrt d$, so the *relative* spread shrinks: $(d_{\max}-d_{\min})/d_{\min}\to0$. All points become almost equidistant, so "nearest" loses meaning and distance-based clusterings (k-means, linkage, DBSCAN's $\varepsilon$) become unreliable.
2. **Sparsity and irrelevant features.** Data fill a vanishing fraction of the space (the volume of the unit ball inside the unit cube tends to $0$), so density estimates are poor, and many noisy features can hide the few that separate clusters.
3. **Hubness and cost.** A few points become nearest neighbours of many others, and distance computations scale with $d$.

Experiment: 200 uniform points in $[0,1]^d$ and one query point, distances to the query:

```python
import numpy as np

rng = np.random.default_rng(0)
for d in (2, 10, 100, 1000):
    Z = rng.random((200, d))       # 200 uniform points in [0,1]^d
    q = rng.random(d)              # one query point
    r = np.linalg.norm(Z - q, axis=1)      # distances to the query
    print(d, round(r.min(), 3), round(r.max(), 3),
          round((r.max() - r.min()) / r.min(), 3))

A = np.array([[25, 50000], [45, 52000], [30, 90000.0]])
def dist(M):
    return np.linalg.norm(M[:, None] - M[None], axis=2).round(1)
print(dist(A)[0])                  # raw: A is closest to B
Z = (A - A.mean(0)) / A.std(0)     # z-scores (fit on train data)
print(dist(Z)[0])                  # scaled: A is closest to C
```

*Output:*

```text
2 0.005 1.152 230.608
10 0.687 1.862 1.709
100 3.35 4.814 0.437
1000 12.197 13.545 0.11
[    0.  2000.1 40000. ]
[0.  2.4 2.3]
```

The relative contrast falls from $230$ at $d=2$ to $0.11$ at $d=1000$: the farthest point is only $11\%$ farther than the nearest. (The last two lines reproduce the scaling example of Section 7.2.)

**Remedies.** Select or weight features; reduce dimension with PCA or learned embeddings (Modules 4 and 5) and cluster in that space; use cosine or $L_1$ distance; use **subspace/projected clustering** that looks for clusters in different feature subsets; or use **spectral and deep clustering** (clustering the latent code of an autoencoder) *(Supplementary)*.

---

## 7.8 Cluster Validation

Because there are no labels, we need to judge whether a clustering is meaningful.

### 7.8.1 Internal validation (uses only the data and the clustering)

**Silhouette score.** For point $i$ in cluster $C_I$:

- $a(i)=\dfrac1{\lvert C_I\rvert-1}\sum_{j\in C_I,\,j\ne i}d(i,j)$: mean distance to the other points of its own cluster (cohesion).
- $b(i)=\min_{J\ne I}\dfrac1{\lvert C_J\rvert}\sum_{j\in C_J}d(i,j)$: mean distance to the nearest *other* cluster (separation).

$$s(i)=\frac{b(i)-a(i)}{\max\{a(i),b(i)\}}\in[-1,1],$$

and $s(i)=0$ for a singleton cluster. Near $+1$: well matched to its own cluster; near $0$: on a boundary; negative: probably in the wrong cluster. The **silhouette score** is the mean of $s(i)$; choosing $K$ to maximize it is common.

| Internal index | Formula idea | Better when |
|---|---|---|
| Silhouette | $(b-a)/\max(a,b)$ | higher |
| WCSS / inertia | $\sum\lVert x-\mu_k\rVert^2$ | lower, but always falls with $K$ (use elbow) |
| Calinski-Harabasz | $\dfrac{B/(K-1)}{W/(n-K)}$ | higher |
| Davies-Bouldin | mean over clusters of $\max_{j\ne i}\frac{s_i+s_j}{d(\mu_i,\mu_j)}$ ($s_i$ = cluster scatter) | lower |

### 7.8.2 External validation (needs ground-truth labels)

For two labelings of $n$ points, count pairs of points: $a$ pairs together in both, $d$ pairs apart in both.

- **Rand index** $\text{RI}=\dfrac{a+d}{\binom n2}$.
- **Adjusted Rand index** $\text{ARI}=\dfrac{\sum_{ij}\binom{n_{ij}}2-\big[\sum_i\binom{a_i}2\sum_j\binom{b_j}2\big]/\binom n2}{\frac12\big[\sum_i\binom{a_i}2+\sum_j\binom{b_j}2\big]-\big[\sum_i\binom{a_i}2\sum_j\binom{b_j}2\big]/\binom n2}$, where $n_{ij}$ are contingency-table counts and $a_i,b_j$ the row and column sums. It equals $0$ for random labelings and $1$ for identical ones, correcting RI's chance agreement.
- **Purity** (fraction of points in the majority true class of their cluster, trivially $1$ with $n$ clusters) and **normalized mutual information (NMI)**.

### 7.8.3 Limitations

- Internal indices favour the assumption of the algorithm: silhouette and WCSS prefer convex, compact clusters, so they would rate a correct DBSCAN clustering of crescents *worse* than a wrong k-means partition.
- Silhouette needs $O(n^2)$ distances, requires at least two clusters, and is not meaningful with noise points unless handled separately.
- External indices need labels that may not match the structure being sought.
- No index is universally best: combine several indices, visual inspection, stability under resampling and domain knowledge.

---

## 7.9 Comparing Algorithms and Why They Differ

| Property | k-means | Hierarchical (agglomerative) | DBSCAN | GMM (EM) |
|---|---|---|---|---|
| Cluster shape | convex, spherical | depends on linkage (single: arbitrary; complete/Ward: compact) | arbitrary | ellipsoidal |
| Noise / outliers | none; outliers distort means | none; single linkage chains through noise | explicit noise label | none (can add a noise component) |
| Number of clusters | must set $K$ | not needed; choose cut afterwards | not needed | must set $K$ (BIC) |
| Other parameters | initialization, restarts | linkage, distance | $\varepsilon$, MinPts | covariance type, initialization |
| Time | $O(nKdI)$ | $O(n^2\log n)$ to $O(n^3)$ | $O(n\log n)$ to $O(n^2)$ | $O(nKd^2I)$ (full covariance) |
| Memory | $O(nd)$ | $O(n^2)$ | $O(n)$ | $O(nK+Kd^2)$ |
| Assignment | hard | hard, nested | hard + noise | soft |
| Deterministic | no (init) | yes | nearly (border ties) | no (init) |
| High-dimensional | weak | weak | weak | weak (covariance explodes) |
| New points | assign to nearest centroid | no direct rule | via nearest core point | posterior $\gamma$ |

```mermaid
flowchart TD
    Q1{"Know K and expect<br/>round, similar-size clusters?"} -- "yes" --> K["k-means<br/>(or GMM if overlap<br/>or ellipses)"]
    Q1 -- "no" --> Q2{"Arbitrary shapes<br/>or noise points?"}
    Q2 -- "yes" --> D["DBSCAN / HDBSCAN"]
    Q2 -- "no" --> Q3{"Need a multi-scale<br/>tree and n is moderate?"}
    Q3 -- "yes" --> H["Hierarchical<br/>(Ward or average)"]
    Q3 -- "no" --> M["Reduce dimension first,<br/>then try again"]
```

*Figure 4. A rough decision guide; always validate the choice.*

**Why different methods give different structures.** Each algorithm optimizes a different notion of "cluster":

- **k-means** assigns each point to its nearest centroid, so the cluster boundaries are the perpendicular bisectors between centroids, i.e. straight lines/planes (a Voronoi diagram). Two interleaved crescents cannot be separated by a line, so k-means cuts both crescents in half.
- **DBSCAN** follows chains of dense neighbourhoods, so it walks along each crescent and ignores the gap between them.
- **Single linkage** also follows chains (and so also recovers crescents) but one noisy bridge point can merge two clusters; **complete linkage** minimizes cluster diameter and behaves like k-means.
- **GMM** fits ellipsoids and can represent overlapping or elongated blobs that k-means cannot.

Demonstration with two crescents (`make_moons`, 300 points, noise $0.06$), scored by ARI against the true crescents:

```python
from sklearn.cluster import KMeans, DBSCAN
from sklearn.datasets import make_moons
from sklearn.metrics import adjusted_rand_score as ari

X, y = make_moons(300, noise=0.06, random_state=0)
km = KMeans(2, n_init=10, random_state=0).fit_predict(X)
db = DBSCAN(eps=0.2, min_samples=5).fit_predict(X)
print(round(ari(y, km), 3), round(ari(y, db), 3))
```

*Output:* `0.234 1.0`. DBSCAN recovers the crescents exactly while k-means is barely better than chance.

---

## Worked Example: k-Means and Silhouette on Seven Points

**Problem.** Cluster the points $A=(1,1)$, $B=(1.5,2)$, $C=(3,4)$, $D=(5,7)$, $E=(3.5,5)$, $F=(4.5,5)$, $G=(3.5,4.5)$ into $K=2$ clusters using Lloyd's k-means with initial centroids $B$ and $D$. (a) Run the algorithm until convergence, tracking $J$. (b) Compute the silhouette of every point and the mean. (c) Compare with other values of $K$.

**Given.** $n=7$, $d=2$, $K=2$, Euclidean distance, initial centroids $\boldsymbol\mu_1=(1.5,2)$, $\boldsymbol\mu_2=(5,7)$.

**Approach.** Alternate assignment and update until the assignments stop changing; then evaluate the final partition with the silhouette.

**Iteration 1.** Distances to the centroids:

| Point | $d(\cdot,\boldsymbol\mu_1)$ | $d(\cdot,\boldsymbol\mu_2)$ | Cluster |
|---|---|---|---|
| A | 1.118 | 7.211 | 1 |
| B | 0.000 | 6.103 | 1 |
| C | 2.500 | 3.606 | 1 |
| D | 6.103 | 0.000 | 2 |
| E | 3.606 | 2.500 | 2 |
| F | 4.243 | 2.062 | 2 |
| G | 3.202 | 2.915 | 2 |

Clusters $\{A,B,C\}$ and $\{D,E,F,G\}$. With the *initial* centroids, $J=26.5$. Update: $\boldsymbol\mu_1=\big(\frac{1+1.5+3}3,\frac{1+2+4}3\big)=(1.833,2.333)$, $\boldsymbol\mu_2=\big(\frac{5+3.5+4.5+3.5}4,\frac{7+5+5+4.5}4\big)=(4.125,5.375)$. After the update $J=12.208$.

**Iteration 2.** New distances:

| Point | $d(\cdot,\boldsymbol\mu_1)$ | $d(\cdot,\boldsymbol\mu_2)$ | Cluster |
|---|---|---|---|
| A | 1.572 | 5.376 | 1 |
| B | 0.471 | 4.276 | 1 |
| C | 2.034 | 1.777 | **2** |
| D | 5.640 | 1.846 | 2 |
| E | 3.145 | 0.729 | 2 |
| F | 3.771 | 0.530 | 2 |
| G | 2.734 | 1.075 | 2 |

$C$ moves to cluster 2 (it is now closer to $(4.125,5.375)$). With the old centroids and new assignment $J=11.226$. Update: $\boldsymbol\mu_1=(1.25,1.5)$, $\boldsymbol\mu_2=\big(\frac{3+5+3.5+4.5+3.5}5,\frac{4+7+5+5+4.5}5\big)=(3.9,5.1)$, giving $J=8.525$.

**Iteration 3.** Assignments are unchanged ($C$ is $1.421$ from $\boldsymbol\mu_2$ and $3.052$ from $\boldsymbol\mu_1$), so the algorithm stops.

The sequence of objective values $26.5\to12.208\to11.226\to8.525\to8.525$ is non-increasing, as proved in Section 7.3.2. Final clusters: $\{A,B\}$ and $\{C,D,E,F,G\}$ with centroids $(1.25,1.5)$ and $(3.9,5.1)$, and $J=8.525$.

**Silhouette (b).** Pairwise distances needed (rounded to three decimals): $d(A,B)=1.118$, $d(A,C)=3.606$, $d(A,D)=7.211$, $d(A,E)=4.717$, $d(A,F)=5.315$, $d(A,G)=4.301$, and so on. Worked cases:

- $A$: $a=d(A,B)=1.118$; $b=\frac{3.606+7.211+4.717+5.315+4.301}{5}=5.030$; $s=\frac{5.030-1.118}{5.030}=0.778$.
- $C$: $a=\frac{3.606+1.118+1.803+0.707}{4}=1.808$ (distances to $D,E,F,G$); $b=\frac{3.606+2.500}2=3.053$ (to $A,B$); $s=\frac{3.053-1.808}{3.053}=0.408$.

All points:

| Point | A | B | C | D | E | F | G | Mean |
|---|---|---|---|---|---|---|---|---|
| $s(i)$ | 0.778 | 0.716 | 0.408 | 0.584 | 0.693 | 0.687 | 0.651 | **0.645** |

**Different $K$ (c).** The best run of k-means for each $K$ gives $J=37.07,\ 8.525,\ 2.50,\ 1.29,\ 0.67$ for $K=1,\dots,5$, a sharp elbow at $K=2$ (the drop from $37.07$ to $8.525$ is far larger than the later ones). Silhouette means: $K=2$: $0.645$, $K=3$: $0.539$, $K=4$: $0.360$. Both criteria select $K=2$.

**Interpretation.** $C$ is the least well-clustered point (silhouette $0.41$) because it lies in the gap between the two groups, and it is exactly the point that switched clusters during the run. Note that $J$ alone cannot choose $K$ because it always decreases; the silhouette penalizes splitting a genuinely compact group.

**Complexity.** Three iterations each cost $O(nKd)=O(28)$ distance operations here; the silhouette costs $O(n^2d)$.

```python
import numpy as np

def kmeans(X, C, max_iter=50):
    """Lloyd's algorithm. C = initial centroids (k, d)."""
    C = C.astype(float).copy()
    for it in range(1, max_iter + 1):
        # assignment step: nearest centroid for every point
        d2 = ((X[:, None, :] - C[None, :, :]) ** 2).sum(axis=2)
        lab = d2.argmin(axis=1)
        # update step: centroid = mean of its members
        newC = np.array([X[lab == k].mean(axis=0)
                         if (lab == k).any() else C[k]
                         for k in range(len(C))])
        J = ((X - newC[lab]) ** 2).sum()
        print(f"iter {it}: labels={lab} J={J:.4f}")
        if np.allclose(newC, C):           # no centroid moved
            return lab, newC, J
        C = newC
    return lab, C, J

def silhouette(X, lab):
    D = np.linalg.norm(X[:, None] - X[None], axis=2)
    s = np.zeros(len(X))
    for i in range(len(X)):
        same = (lab == lab[i]) & (np.arange(len(X)) != i)
        if not same.any():
            continue                   # singleton: s = 0
        a = D[i, same].mean()
        b = min(D[i, lab == c].mean() for c in set(lab) - {lab[i]})
        s[i] = (b - a) / max(a, b)
    return s

X = np.array([[1, 1], [1.5, 2], [3, 4], [5, 7],
              [3.5, 5], [4.5, 5], [3.5, 4.5]])
lab, C, J = kmeans(X, X[[1, 3]])       # initial centroids B and D
print(C.round(3).tolist(), round(J, 3))
s = silhouette(X, lab)
print(s.round(3), round(s.mean(), 3))
```

*Output:*

```text
iter 1: labels=[0 0 0 1 1 1 1] J=12.2083
iter 2: labels=[0 0 1 1 1 1 1] J=8.5250
iter 3: labels=[0 0 1 1 1 1 1] J=8.5250
[[1.25, 1.5], [3.9, 5.1]] 8.525
[0.778 0.716 0.408 0.584 0.693 0.687 0.651] 0.645
```

Edge cases: a point equidistant from two centroids (a tie, e.g. $C$ is exactly $\sqrt{13}$ from both $A$ and $D$ if those were the initial centroids) is assigned by an arbitrary but fixed rule such as lowest index; a cluster that loses all its points keeps its old centroid here (or is re-seeded); identical points or $K>n$ make the problem degenerate.

---

## Common Mistakes

> **Watch Out:** Treating the k-means result as *the* clustering. It is only a local minimum that depends on initialization, so different seeds can give different $J$. Run several restarts (or k-means++) and keep the lowest $J$; and remember that a smaller $J$ for larger $K$ does **not** mean a better model because $J\to0$ as $K\to n$.

> **Watch Out:** Forgetting feature scaling or using the wrong distance. With raw (age, income) data the income axis alone decides every distance (Section 7.2). Also, for DBSCAN $\varepsilon$ is expressed in the *scaled* units, and the neighbourhood count **includes the point itself**, which shifts which points are core.

> **Watch Out:** Using an internal index to "prove" an algorithm is right. Silhouette and WCSS reward convex compact clusters, so they favour k-means-shaped answers even when the true clusters are crescents. Conversely, DBSCAN's noise points (label $-1$) must not be treated as a cluster of their own when computing indices. In hierarchical clustering, do not read a dendrogram height as comparable between different linkages: single-linkage heights are minimum gaps, complete-linkage heights are diameters.

---

## Solved Practice Questions

**Question 1 (hierarchical clustering).** Cluster the one-dimensional data $3,8,9,13,15,18$ with single, complete and average linkage. (a) List the merge heights. (b) Give the two-cluster cut for each. (c) Explain the difference.

*Solution.* Label the points $p_0..p_5=3,8,9,13,15,18$. The distance matrix gives the closest pair $8,9$ at $1$, then $13,15$ at $2$ for all three linkages.

*Single linkage (min distance):*

- Merge $\{13,15\}$ with $18$ at $\min(5,3)=3$.
- Merge $\{8,9\}$ with $\{13,15,18\}$ at $\min$ over pairs $=13-9=4$.
- Merge $3$ with the rest at $8-3=5$.
- Heights $1,2,3,4,5$. Two-cluster cut: $\{3\}$ and $\{8,9,13,15,18\}$.

*Complete linkage (max distance):*

- $18$ joins $\{13,15\}$ at $\max(5,3)=5$.
- $3$ joins $\{8,9\}$ at $\max(5,6)=6$.
- Final merge of $\{3,8,9\}$ and $\{13,15,18\}$ at the largest pair distance $18-3=15$.
- Heights $1,2,5,6,15$. Two-cluster cut: $\{3,8,9\}$ and $\{13,15,18\}$.

*Average linkage:*

- $18$ joins $\{13,15\}$ at $(5+3)/2=4$.
- $3$ joins $\{8,9\}$ at $(5+6)/2=5.5$.
- Final merge at the mean of the nine cross distances $(10+12+15+5+7+10+4+6+9)/9=78/9=8.667$.
- Heights $1,2,4,5.5,8.667$. Cut: $\{3,8,9\}$ and $\{13,15,18\}$.

(b) Single: $\{3\}\mid\{8,\dots,18\}$; complete and average: $\{3,8,9\}\mid\{13,15,18\}$.

(c) Single linkage only looks at the *nearest* members, so the gap $9\to13$ ($=4$) is smaller than $3\to8$ ($=5$) and it keeps chaining $8,9,13,15,18$ together, leaving $3$ as an outlier. Complete and average linkage account for the *whole* cluster extent, so the balanced split with the larger overall gap wins. The code below reproduces these merge lists; each tuple is (id of first cluster, id of second cluster, merge height, size of the new cluster), with leaves numbered $0..5$ and new clusters numbered $6,7,\dots$ in order of creation.

```python
def agglomerative(x, linkage="single"):
    """Naive O(n^3) agglomerative clustering of 1-D points."""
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
                    h = agg(d)         # cluster-to-cluster distance
                    if best is None or h < best[0]:
                        best = (h, a, b)
        h, a, b = best
        clusters[nxt] = clusters.pop(a) + clusters.pop(b)
        merges.append((a, b, round(h, 4), len(clusters[nxt])))
        nxt += 1
    return merges

x = [3, 8, 9, 13, 15, 18]
for m in ("single", "complete", "average"):
    print(m, agglomerative(x, m))
```

*Output:*

```text
single [(1, 2, 1, 2), (3, 4, 2, 2), (5, 7, 3, 3), (6, 8, 4, 5), (0, 9, 5, 6)]
complete [(1, 2, 1, 2), (3, 4, 2, 2), (5, 7, 5, 3), (0, 6, 6, 3), (8, 9, 15, 6)]
average [(1, 2, 1.0, 2), (3, 4, 2.0, 2), (5, 7, 4.0, 3), (0, 6, 5.5, 3), (8, 9, 8.6667, 6)]
```

**Question 2 (DBSCAN).** Points: $P_0=(1,1)$, $P_1=(1.5,1)$, $P_2=(1,1.6)$, $P_3=(2,1.4)$, $P_4=(2.9,2)$, $P_5=(6,6)$, $P_6=(6.5,6)$, $P_7=(6,6.6)$, $P_8=(7,6.3)$, $P_9=(4,9)$. Apply DBSCAN with $\varepsilon=1.0$, $\text{MinPts}=3$ (neighbourhood includes the point). (a) Classify every point. (b) What happens for $\varepsilon=0.55$, $1.5$, $3.2$ and $7.5$?

*Solution.* (a) Neighbour counts within distance $1.0$ (including self): $P_0$: $\{P_0,P_1,P_2\}=3$ ($d(P_0,P_3)=1.08>1$); $P_1$: $\{P_0,P_1,P_2,P_3\}=4$ ($d=0.5,0.78,0.64$); $P_2$: $\{P_0,P_1,P_2\}=3$ ($d(P_2,P_3)=1.02$); $P_3$: $\{P_1,P_3\}=2$; $P_4$: $1$; $P_5$: $\{P_5,P_6,P_7\}=3$; $P_6$: $\{P_5,P_6,P_7,P_8\}=4$; $P_7$: $3$ ($d(P_7,P_8)=1.04$); $P_8$: $\{P_6,P_8\}=2$; $P_9$: $1$.

- **Core:** $P_0,P_1,P_2,P_5,P_6,P_7$.
- **Border:** $P_3$ (within $0.64$ of core $P_1$) and $P_8$ (within $0.58$ of core $P_6$).
- **Noise:** $P_4$ and $P_9$.
- Clusters: $\{P_0,P_1,P_2,P_3\}$ and $\{P_5,P_6,P_7,P_8\}$.

(b) Effect of $\varepsilon$ (MinPts $=3$):

| $\varepsilon$ | Result |
|---|---|
| 0.55 | no point has $\ge3$ neighbours: **everything is noise** |
| 1.0 | two clusters as above; $P_4,P_9$ noise |
| 1.5 | $P_3$ becomes core ($5$ neighbours) and $P_4$ is now a border point of cluster 1; still two clusters, $P_9$ noise |
| 3.2 | $P_9$ ($3.12$ from $P_7$) becomes a border point of cluster 2; two clusters, no noise |
| 7.5 | every point is core and all lie in one cluster |

Raising MinPts to $4$ at $\varepsilon=1.0$ leaves only $P_1$ and $P_6$ as cores but the same two clusters and noise. The code (`dbscan(P, eps, min_pts)`) produces exactly these labelings:

```python
import numpy as np

def dbscan(X, eps, min_pts):
    n = len(X)
    D = np.linalg.norm(X[:, None] - X[None], axis=2)
    nbr = [np.where(D[i] <= eps)[0] for i in range(n)]  # with self
    core = np.array([len(nb) >= min_pts for nb in nbr])
    lab = np.full(n, -1)                   # -1 = noise (for now)
    c = 0
    for i in range(n):
        if lab[i] != -1 or not core[i]:
            continue
        lab[i] = c                         # start a new cluster
        queue = [i]
        while queue:                       # grow by reachability
            j = queue.pop()
            if not core[j]:
                continue                   # border: join, no expand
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
```

*Output:*

```text
0.55 3 [-1 -1 -1 -1 -1 -1 -1 -1 -1 -1] []
1.0 3 [ 0  0  0  0 -1  1  1  1  1 -1] [0 1 2 5 6 7]
1.5 3 [ 0  0  0  0  0  1  1  1  1 -1] [0 1 2 3 5 6 7 8]
3.2 3 [0 0 0 0 0 1 1 1 1 1] [0 1 2 3 4 5 6 7 8]
7.5 3 [0 0 0 0 0 0 0 0 0 0] [0 1 2 3 4 5 6 7 8 9]
```

**Question 3 (mixture model and external validation).** (a) For the 1-D data $x=(1,2,4,8,9)$ run one EM iteration of a two-component Gaussian mixture starting from $\mu=(2,8)$, $\sigma^2=(1,1)$, $\pi=(0.5,0.5)$. (b) Two labelings of eight points are $a=(0,0,0,1,1,1,2,2)$ (truth) and $b=(0,0,1,1,1,1,2,2)$ (clustering). Compute the Rand index and ARI.

*Solution.* (a) *E-step:* $\gamma_{i1}=\dfrac{\pi_1\mathcal N(x_i\mid2,1)}{\pi_1\mathcal N(x_i\mid2,1)+\pi_2\mathcal N(x_i\mid8,1)}$. For $x=4$: $\mathcal N(4\mid2,1)=0.0540$, $\mathcal N(4\mid8,1)=0.000134$, so $\gamma_{31}=0.0540/(0.0540+0.000134)=0.9975$. Responsibilities for component 1: $(1.000,\,1.000,\,0.9975,\,0.000,\,0.000)$.

*M-step:* $N_1=2.9975$, $N_2=2.0025$, so $\pi=(0.5995,\,0.4005)$. $\mu_1=\frac{1+2+0.9975\cdot4}{2.9975}=2.332$, $\mu_2=\frac{0.0025\cdot4+8+9}{2.0025}=8.494$. Variances: $\sigma_1^2=\frac1{N_1}\sum\gamma_{i1}(x_i-\mu_1)^2=1.5545$, $\sigma_2^2=0.2747$. The log-likelihood rises from $-11.058$ to $-9.741$, confirming EM's monotone improvement. The point $x=4$ is assigned (almost surely) to the left component, but only because that component's variance is larger; as a *soft* assignment it carries a small probability of belonging to the right one.

```python
import numpy as np

x = np.array([1, 2, 4, 8, 9.0])
mu = np.array([2.0, 8.0])
var = np.array([1.0, 1.0])
pi = np.array([.5, .5])

def pdf(x, m, v):                          # 1-D Gaussian density
    return np.exp(-(x - m) ** 2 / (2 * v)) / np.sqrt(2 * np.pi * v)

def loglik(pi, mu, var):
    return np.log(sum(pi[k] * pdf(x, mu[k], var[k])
                      for k in range(2))).sum()

# E-step: responsibilities r[i,k] = P(z=k | x_i)
w = np.stack([pi[k] * pdf(x, mu[k], var[k]) for k in range(2)], 1)
r = w / w.sum(1, keepdims=True)
# M-step: weighted counts, means and variances
Nk = r.sum(0)
mu2 = (r * x[:, None]).sum(0) / Nk
var2 = (r * (x[:, None] - mu2) ** 2).sum(0) / Nk
print(r.round(4)[:, 0])                    # P(k=1 | x_i)
print(Nk.round(4), (Nk / len(x)).round(4))
print(mu2.round(3), var2.round(4))
ll0 = loglik(pi, mu, var)
ll1 = loglik(Nk / 5, mu2, var2)
print(round(ll0, 3), round(ll1, 3))
```

*Output:*

```text
[1.     1.     0.9975 0.     0.    ]
[2.9975 2.0025] [0.5995 0.4005]
[2.332 8.494] [1.5545 0.2747]
-11.058 -9.741
```

(b) Contingency counts $n_{ij}$ (truth $i$, cluster $j$): $(0,0)=2$, $(0,1)=1$, $(1,1)=3$, $(2,2)=2$. Truth sizes $(3,3,2)$ and cluster sizes $(2,4,2)$. $\binom82=28$ pairs.

- Pairs together in both: $\sum\binom{n_{ij}}2=1+0+3+1=5$. Truth-together pairs $\sum\binom{a_i}2=3+3+1=7$; cluster-together $\sum\binom{b_j}2=1+6+1=8$.
- Pairs apart in both $=28-7-8+5=18$. $\text{RI}=(5+18)/28=0.821$.
- Expected agreement $7\cdot8/28=2$; $\text{ARI}=\dfrac{5-2}{\frac12(7+8)-2}=\dfrac{3}{5.5}=0.545$.

RI looks high even for a mediocre clustering because most pairs are "apart in both"; ARI corrects for chance and gives the more honest $0.545$.

---

## Unsolved Practice Set

1. Prove that (i) the point minimizing $\sum_{i\in C}\lVert\mathbf{x}_i-\mathbf{m}\rVert^2$ is the cluster mean, and (ii) Lloyd's algorithm never increases the k-means objective and terminates in finitely many steps. Then show that a Gaussian mixture with equal weights and shared covariance $\sigma^2I$ reduces to k-means as $\sigma^2\to0$.

2. The points $(0,0)$, $(0,1)$, $(1,0)$, $(5,5)$, $(5,6)$, $(6,5)$ are to be clustered. Compute the Euclidean distance matrix, run agglomerative clustering with single, complete and average linkage and list the merge heights, cut each tree into two clusters, and compute the silhouette score of the resulting two-cluster solution. Then add a seventh point $(3,3)$ and discuss how each linkage's result may change.

3. A dataset has $10{,}000$ customers described by $5{,}000$ sparse behavioural features of very different scales, with two interleaved crescent-shaped segments and about $5\%$ outliers. Propose a complete clustering pipeline (scaling, dimension reduction, algorithm, parameter selection, validation), justify each choice using the failure modes of k-means, hierarchical clustering and DBSCAN, and explain how you would decide whether the final clusters are trustworthy when no labels exist.

---

## One-Page Revision Sheet

**Formulation and distances**

| Item | Key fact |
|---|---|
| Clustering | partition unlabelled data so within-group similarity is high; no ground truth, so the objective defines the answer |
| Scatter | $T=W+B$; minimizing within-cluster $W$ is equivalent to maximizing between-cluster $B$ |
| Euclidean / Manhattan / cosine | continuous / outlier-robust / direction only |
| Mahalanobis | $\sqrt{(x-y)^\top\Sigma^{-1}(x-y)}$; handles correlated features |
| Scaling | z-score or min-max; large-unit features dominate otherwise |

**k-means**

| Item | Key fact |
|---|---|
| Objective | $J=\sum_k\sum_{i\in C_k}\lVert x_i-\mu_k\rVert^2$ (NP-hard) |
| Steps | assign to nearest centroid; recompute centroid as the mean |
| Convergence | $J$ non-increasing, finite partitions, local minimum |
| Cost | $O(nKdI)$ time, $O((n+K)d)$ memory |
| Initialization | k-means++: $P(x)\propto D(x)^2$; use restarts |
| Choosing $K$ | elbow on $J$, silhouette |
| Weaknesses | needs $K$, convex/equal-size clusters, outliers, scale, local optima |
| Relations | k-medoids (robust, any distance); equal-weight GMMs with shared spherical covariance approach k-means in the small-variance limit |

**Hierarchical**

| Item | Key fact |
|---|---|
| Agglomerative | start with singletons, merge closest pair until one cluster; $O(n^3)$ naive, $O(n^2\log n)$ heap, $O(n^2)$ memory |
| Linkage | single = min (chaining), complete = max (compact), average = mean, Ward = least increase in $W$ |
| Dendrogram | merge tree; height = linkage distance; cut at height for $K$ clusters |
| Property | deterministic, no $K$ needed, greedy and irreversible |

**DBSCAN**

| Item | Key fact |
|---|---|
| Parameters | $\varepsilon$ (radius), MinPts (neighbourhood includes the point) |
| Point types | core ($\ge$ MinPts), border (near a core), noise |
| Cluster | maximal density-connected set |
| Choosing | MinPts $\ge d+1$ (often $2d$); $\varepsilon$ from the k-distance knee |
| Cost | $O(n\log n)$ with an index, $O(n^2)$ otherwise |
| Weaknesses | single density level, high dimensions, parameter sensitivity |

**Mixture models (supplementary)**

| Item | Key fact |
|---|---|
| Model | $p(x)=\sum_k\pi_k\mathcal N(x\mid\mu_k,\Sigma_k)$ |
| E-step | $\gamma_{ik}=\pi_k\mathcal N_k/\sum_j\pi_j\mathcal N_j$ |
| M-step | $N_k=\sum\gamma_{ik}$, $\pi_k=N_k/n$, weighted mean and covariance |
| Properties | likelihood never decreases, local maximum, choose $K$ by BIC |

**High dimensions and validation**

| Item | Key fact |
|---|---|
| Curse | distance concentration $(d_{\max}-d_{\min})/d_{\min}\to0$; remedies: feature selection, PCA/embeddings, cosine, subspace clustering |
| Silhouette | $s=(b-a)/\max(a,b)\in[-1,1]$; mean over points; maximize over $K$ |
| Other internal | Calinski-Harabasz (high), Davies-Bouldin (low), WCSS (elbow) |
| External | Rand index $=(a+d)/\binom n2$; ARI corrects for chance (0 = random, 1 = perfect); purity, NMI |
| Limits | internal indices favour convex clusters; compare with several indices and stability |

**Algorithm comparison**

| | Shape | Noise | $K$ needed | Scale |
|---|---|---|---|---|
| k-means | convex | no | yes | best |
| Hierarchical | by linkage | single linkage chains | no | poor ($n^2$) |
| DBSCAN | arbitrary | yes | no | good with index |
| GMM | ellipsoid | no | yes | $O(nKd^2)$ |

**Decision rules:** scale features first; use k-means for round clusters at large $n$; DBSCAN for arbitrary shape plus noise; Ward/average linkage when a tree is wanted; GMM for overlapping ellipsoids and soft membership; always validate with more than one index and compare with a simple baseline.
