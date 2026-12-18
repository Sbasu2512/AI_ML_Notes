# Graph Algorithms

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** A graph is a map of connections: cities and roads, web pages and links, tasks and their prerequisites, pipes and their capacities. Graph algorithms answer the questions people actually ask of such maps: *what is reachable* (BFS, DFS), *what is the cheapest route* (shortest paths), *what is the cheapest way to connect everything* (minimum spanning tree), and *how much can flow through* (network flow). Almost every one of these rests on one idea: explore the graph in a controlled order and keep a little bookkeeping about what has been seen.

**The problem.** Given a graph $G=(V,E)$ (Topic 1.6), compute structural facts (connectivity, cycles, ordering) or optimal objects (shortest paths, spanning trees, maximum flows) in time polynomial in $|V|$ and $|E|$.

**Notation.** $V$ is the vertex count and $E$ the edge count when they appear inside $O(\cdot)$ (so $O(V+E)$ means $O(|V|+|E|)$). With adjacency lists the graph occupies $\Theta(V+E)$ space; with a matrix $\Theta(V^2)$.

**Scope (core syllabus).** 5.1 BFS, 5.2 DFS, 5.3 Shortest paths (Dijkstra, Bellman-Ford; Floyd-Warshall as supplementary), 5.4 Minimum spanning trees (Kruskal with disjoint sets, Prim), 5.5 Network flow (Ford-Fulkerson, Edmonds-Karp, max-flow min-cut). Items marked *(supplementary)* go beyond the breakdown.

**Prerequisites.** Graph terminology and representations, queues, stacks and heaps (Topics 1 and 3), asymptotic analysis (Topic 2), greedy strategy and relaxation ideas (Topic 4).

```mermaid
flowchart TD
  G["Graph algorithms"] --> T["Traversal"]
  G --> SP["Shortest paths"]
  G --> MST["Minimum spanning trees"]
  G --> NF["Network flow"]
  T --> BFS["5.1 BFS<br/>queue, levels"]
  T --> DFS["5.2 DFS<br/>stack, times, edge classes"]
  SP --> DJ["Dijkstra<br/>non-negative weights"]
  SP --> BF["Bellman-Ford<br/>negative edges"]
  SP --> FW["Floyd-Warshall<br/>all pairs"]
  MST --> KR["Kruskal<br/>sort + union-find"]
  MST --> PR["Prim<br/>grow a tree"]
  NF --> FF["Ford-Fulkerson<br/>augmenting paths"]
  NF --> EK["Edmonds-Karp<br/>BFS paths"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Breadth-first search (5.1)

**Definition.** **Breadth-first search (BFS)** explores a graph from a **source** vertex $s$ by visiting all vertices at distance 1, then all at distance 2, and so on: in order of increasing number of edges from $s$.

**Intuition.** A stone dropped in a pond: ripples spread outward one ring at a time. Everything on ring $k$ is reached before anything on ring $k+1$.

**Purpose.** It finds every vertex reachable from $s$ and the **fewest-edge path** to each, which is the shortest path in an *unweighted* graph.

**Working.** Maintain a **FIFO queue** of discovered-but-unexplored vertices and a record of which vertices have been discovered (the `dist` entry being undefined, or a colour white/gray/black):

1. Mark $s$ discovered with $dist[s]=0$ and enqueue it.
2. Dequeue a vertex $u$; for each neighbour $v$ of $u$ not yet discovered, set $dist[v]=dist[u]+1$, $parent[v]=u$ and enqueue $v$.
3. Repeat until the queue is empty.

The **visited-state tracking** is essential: without it, every cycle makes the search loop forever.

**BFS tree and levels.** The edges $(parent[v],v)$ form the **BFS tree** rooted at $s$. $dist[v]$ is the **level** of $v$ in this tree and equals the shortest-path length $\delta(s,v)$. Following `parent` pointers from $v$ back to $s$ reconstructs a shortest path. In an undirected graph every non-tree edge joins vertices whose levels differ by at most 1.

**Shortest paths in unweighted graphs.** Since all edges count 1, "fewest edges" is "shortest", so BFS solves the single-source shortest-path problem in $O(V+E)$ with no priority queue. It does *not* work for weighted graphs (a path with fewer edges may cost more).

**Complexity.** Each vertex is enqueued at most once and each adjacency list scanned once: with **adjacency lists** $O(V+E)$ time; with an **adjacency matrix** scanning a row costs $\Theta(V)$ per vertex, so $O(V^2)$. Space $O(V)$ for the queue and distance array. *Example (Section 5.1):* for 8 vertices and 10 edges the list version does $V+2E=28$ steps against $V^2=64$ for the matrix.

```mermaid
flowchart TD
  S["s (level 0)"] --> R["r (1)"]
  S --> W["w (1)"]
  R --> V["v (2)"]
  W --> T["t (2)"]
  W --> X["x (2)"]
  T --> U["u (3)"]
  X --> Y["y (3)"]
```

*Reading the diagram.* The BFS tree of the graph used in Section 5.1 from source $s$. Levels equal the number of edges on the shortest path; the shortest path $s\to y$ is $s,w,x,y$ (3 edges). The remaining graph edges (for example $u$-$x$ and $u$-$y$) are non-tree edges joining vertices whose levels differ by at most 1.

**Applications.** Shortest path by edge count (social "degrees of separation", minimum moves in puzzles and mazes), connected components, testing bipartiteness (2-colour by level parity), crawling the web level by level, and the shortest augmenting path in Edmonds-Karp (Section 2.6).

### 2.2 Depth-first search (5.2)

**Definition.** **Depth-first search (DFS)** explores as far as possible along each branch before backtracking: from the current vertex it moves to an undiscovered neighbour, and only when none remains does it return to the previous vertex.

**Intuition.** Exploring a maze with a ball of string: follow a corridor to its end, retrace your steps to the last junction with unexplored corridors, and continue.

**Implementations.**

- **Recursive:** `visit(u)` marks $u$ discovered, calls `visit(v)` for each undiscovered neighbour, then marks $u$ finished. The call stack is the stack.
- **Explicit stack:** push $(u,\text{iterator over neighbours})$; repeatedly advance the iterator of the top entry, pushing an undiscovered neighbour or popping when the iterator is exhausted. It yields the *same visit order* as the recursion and avoids recursion-depth limits (the shortcut of pushing all neighbours at once gives a valid DFS-like order but different times).

**Discovery and finish times.** A global clock ticks at each event. $d[u]$ is the time $u$ is first discovered (turned gray) and $f[u]$ the time its exploration finishes (turned black), with $1\le d[u]<f[u]\le2V$. The intervals $[d[u],f[u]]$ obey the **parenthesis theorem**: for any two vertices the intervals are either disjoint (neither is a descendant of the other) or one contains the other (descendant). The clock shows how the search nests.

**DFS forest.** If some vertices are unreachable from the first source, DFS restarts from an undiscovered vertex; the result is a **forest** of DFS trees spanning all vertices.

**Edge classification** (directed graph, when exploring edge $(u,v)$ the colour of $v$ decides):

| Class | $v$ is... | Meaning |
|---|---|---|
| **Tree edge** | white (undiscovered) | $v$ is discovered through this edge |
| **Back edge** | gray (an ancestor still open) | edge to an ancestor (or a self-loop): closes a cycle |
| **Forward edge** | black, and $d[u]<d[v]$ | edge to an already-finished descendant |
| **Cross edge** | black, and $d[u]>d[v]$ | edge to a vertex in another subtree or tree |

In an *undirected* graph every edge is a tree edge or a back edge.

**Applications.**

- **Cycle detection:** a directed graph has a cycle **if and only if** DFS finds a back edge; in an undirected graph a cycle exists if DFS meets an already-visited vertex that is not the parent of the current vertex.
- **Connected components:** every DFS tree (from a fresh root) is one component of an undirected graph.
- **Topological ordering:** for a **directed acyclic graph (DAG)**, listing vertices in **decreasing finish time** gives an order in which every edge $u\to v$ has $u$ before $v$. (Kahn's algorithm, which repeatedly removes a vertex of in-degree 0, is the queue-based alternative, *supplementary*.)
- *(Supplementary)* Strongly connected components, articulation points and bridges.

**Complexity.** Every vertex is visited once and every adjacency list scanned once: $O(V+E)$ with lists, $O(V^2)$ with a matrix; space $O(V)$ for the colours and stack (the recursion depth can reach $V$).

```mermaid
flowchart TD
  U["u (1/8)"] -->|tree| V["v (2/7)"]
  V -->|tree| Y["y (3/6)"]
  Y -->|tree| X["x (4/5)"]
  X -.->|back| V
  U -.->|forward| X
  W["w (9/12)"] -->|tree| Z["z (10/11)"]
  W -.->|cross| Y
  Z -.->|"back (self-loop)"| Z
```

*Reading the diagram.* The DFS forest of the directed graph used in Section 5.2, labelled $d/f$. Solid arrows are tree edges, dotted arrows are the other classes. The back edge $x\to v$ shows the cycle $v\to y\to x\to v$, and the intervals nest as parentheses: $[1,8]\supset[2,7]\supset[3,6]\supset[4,5]$, while $[9,12]$ is disjoint from $[1,8]$.

**BFS versus DFS.**

| | BFS | DFS |
|---|---|---|
| Data structure | queue (FIFO) | stack / recursion (LIFO) |
| Order | by distance from the source | along a path to its end, then backtrack |
| Time | $O(V+E)$ | $O(V+E)$ |
| Space | up to the widest level | up to the longest path (depth) |
| Shortest paths (unweighted) | yes | no |
| Cycle detection, topological sort, components | components only | all three |
| Natural fit | nearest, level order, shortest edge count | exhaustive search, ordering, structure |

### 2.3 Shortest-path algorithms (5.3)

**Definitions.** In a weighted directed graph with edge weights $w(u,v)$, the **weight of a path** is the sum of its edge weights. The **shortest-path distance** $\delta(s,v)$ is the minimum weight over all paths from $s$ to $v$ ($\infty$ if none; $-\infty$ if a negative cycle is reachable on the way). A **shortest-path tree** from $s$ is a tree of shortest paths.

**Assumptions and negative edges.**

- *Non-negative weights:* every shortest path can then be taken simple; Dijkstra applies.
- *Negative edge weights* (profits, refunds, currency arbitrage) are allowed in some problems; shortest paths still exist if no **negative cycle** (a cycle of total weight $<0$) is reachable from $s$, because repeating such a cycle would keep lowering the weight without bound.
- A shortest simple path has at most $V-1$ edges.
- *Optimal substructure:* a subpath of a shortest path is itself a shortest path. *Triangle inequality:* $\delta(s,v)\le\delta(s,u)+w(u,v)$.

**Relaxation.** All the algorithms below maintain an estimate $d[v]\ge\delta(s,v)$ (initially $d[s]=0$, others $\infty$) and improve it by **relaxing** an edge $(u,v)$:

$$\text{if } d[u]+w(u,v)<d[v]:\quad d[v]\leftarrow d[u]+w(u,v),\ \ parent[v]\leftarrow u$$

where $d[u]$ is the current best known distance to $u$. They differ only in the *order* in which edges are relaxed.

**Dijkstra's algorithm.**

- **Idea (greedy):** repeatedly select the not-yet-finalised vertex $u$ with the smallest $d[u]$, **finalise** it (its estimate is now exact), and relax all edges leaving $u$.
- **Priority queue:** a min-heap keyed on $d$ gives each selection $O(\log V)$; "decrease-key" is implemented by pushing a new entry and skipping stale ones.
- **Complexity:** $O((V+E)\log V)$ with a binary heap; $O(V^2)$ with an array (better for dense graphs).
- **Limitation:** it requires **non-negative weights**. With a negative edge a finalised vertex can later be improved, but Dijkstra never revisits it. Example: $a\to b$ (2), $a\to c$ (3), $c\to b$ ($-2$): Dijkstra finalises $b$ with distance 2, yet the true distance is $3-2=1$ (Section 5.3).

**Bellman-Ford algorithm.**

- **Idea:** relax *every* edge, $V-1$ times. After round $i$, every shortest path using at most $i$ edges is correct.
- **Negative-cycle detection:** run one more round; if any edge can still be relaxed, a negative cycle is reachable from $s$.
- **Complexity:** $O(VE)$ time, $O(V)$ space. Slower than Dijkstra but handles negative edges; it can stop early if a round changes nothing.

**All-pairs shortest paths (overview).** To find $\delta(u,v)$ for *every* pair: run Dijkstra from each vertex ($O(V(V+E)\log V)$, non-negative weights), run Bellman-Ford from each vertex ($O(V^2E)$), or use **Floyd-Warshall** *(supplementary)*, a dynamic-programming algorithm: let $D^{(k)}[i][j]$ be the shortest $i\to j$ distance using only vertices $1..k$ as intermediates; then

$$D^{(k)}[i][j]=\min\big(D^{(k-1)}[i][j],\ D^{(k-1)}[i][k]+D^{(k-1)}[k][j]\big)$$

in three nested loops: $\Theta(V^3)$ time, $\Theta(V^2)$ space, negative edges allowed, negative cycle shown by a negative diagonal entry. *(Johnson's algorithm, supplementary, reweights edges to use Dijkstra on sparse graphs.)*

**Comparison and applicability.**

| | BFS | Dijkstra | Bellman-Ford | Floyd-Warshall |
|---|---|---|---|---|
| Problem | single source | single source | single source | all pairs |
| Edge weights | unweighted | $\ge0$ | any (no negative cycle for a result) | any (no negative cycle) |
| Time | $O(V+E)$ | $O((V+E)\log V)$ | $O(VE)$ | $\Theta(V^3)$ |
| Negative cycles | n/a | not allowed | **detects** | detects (diagonal $<0$) |
| Technique | queue | greedy + heap | repeated relaxation | dynamic programming |

```mermaid
flowchart LR
  S["s: d=0"] -->|"10"| T["t: 10 -> 8"]
  S -->|"5"| Y["y: 5"]
  Y -->|"3"| T
  Y -->|"2"| Z["z: 7"]
  Y -->|"9"| X["x: 14 -> 13 -> 9"]
  T -->|"1"| X
  Z -->|"6"| X
```

*Reading the diagram.* A subset of the edges of the graph of Section 5.3 with the successive Dijkstra estimates ($\to$ marks an improvement by relaxation). Vertex $t$ first gets 10 directly and later 8 via $y$; vertex $x$ improves from 14 to 13 to 9 as better routes are discovered.

### 2.4 Minimum spanning trees (5.4)

**Definitions.** A **spanning tree** of a connected undirected graph is a subgraph that contains all $V$ vertices, is connected and acyclic, and therefore has exactly $V-1$ edges. Its **weight** is the sum of its edge weights; a **minimum spanning tree (MST)** has the least weight among all spanning trees. (If all edge weights are distinct the MST is unique.)

**Intuition.** Connecting a set of towns with the least total cable: no redundant loop is ever worth paying for.

**Two properties.**

- **Cut property:** for any **cut** (partition of the vertices into two nonempty sets $S$ and $V\setminus S$), the lightest edge crossing the cut belongs to *some* MST (to every MST if it is the unique lightest crossing edge). It justifies choosing edges greedily.
- **Cycle property:** the heaviest edge on any cycle (if unique) belongs to *no* MST: it can always be dropped. It justifies rejecting edges that close cycles.

**Kruskal's algorithm** (edge-centric greedy). Sort edges by weight; scan them in increasing order; **add an edge if it joins two different components** (it creates no cycle), otherwise skip it; stop at $V-1$ edges. Components are tracked with a **disjoint-set union (DSU, union-find)** structure:

- `find(x)`: representative of $x$'s set; `union(a,b)`: merge two sets.
- **Path compression** (flatten the path while searching) and **union by rank** (attach the shallower tree under the deeper) make operations take amortised $O(\alpha(V))$, where $\alpha$ is the inverse Ackermann function ($\le4$ for any practical $V$).
- *Time:* sorting $O(E\log E)=O(E\log V)$ dominates; $E$ `find` pairs add $O(E\,\alpha(V))$. Total $O(E\log V)$.

**Prim's algorithm** (vertex-centric greedy). Start from any root; repeatedly add the **cheapest edge that connects the tree to a vertex outside it** (a min-heap of candidate edges): the growing tree is always a connected subtree. *Time:* $O(E\log V)$ with a binary heap; $O(V^2)$ with an array (good for dense graphs); $O(E+V\log V)$ with a Fibonacci heap *(supplementary)*.

**Correctness intuition.** Both are instances of the generic MST algorithm "maintain a set $A$ of edges that is a subset of some MST; repeatedly add a *safe* edge": by the cut property the edge Kruskal accepts is the lightest edge crossing the cut between its component and the rest, and the edge Prim adds is the lightest crossing the cut between the tree and the other vertices.

| | Kruskal | Prim |
|---|---|---|
| Grows | a forest that merges | a single tree |
| Selection | globally cheapest safe edge | cheapest edge leaving the tree |
| Data structures | sorted edge list + DSU | priority queue (heap) |
| Time | $O(E\log V)$ | $O(E\log V)$ (heap), $O(V^2)$ (array) |
| Best for | sparse graphs, edge list available | dense graphs |
| Handles disconnected graphs | yes (gives a minimum spanning *forest*) | only the component of the root |

**MST versus shortest-path tree.** An MST minimises the *total weight of the tree*; a shortest-path tree (from $s$) minimises the *distance from $s$ to each vertex separately*. They usually differ: in the triangle $a$-$b$ (3), $b$-$c$ (3), $a$-$c$ (4) the MST is $\{ab,bc\}$ of weight 6, but the shortest path from $a$ to $c$ is the direct edge (4), which the MST excludes (in the MST $a$ to $c$ costs $3+3=6$).

```mermaid
flowchart LR
  A((a)) ---|4| B((b))
  A ---|8| H((h))
  C ---|2| I((i))
  C ---|4| F((f))
  C ---|7| D((d))
  D ---|9| E((e))
  F ---|2| G((g))
  G ---|1| H
```

*Reading the diagram.* The eight edges of the tree Kruskal builds on the 9-vertex graph of Section 5.4 (total weight 37). The graph edges $b$-$c$ (8), $b$-$h$ (11), $g$-$i$ (6), $h$-$i$ (7), $d$-$f$ (14) and $e$-$f$ (10) are not in the tree; each would close a cycle. Prim's tree swaps $a$-$h$ (8) for $b$-$c$ (8): the weight is the same, so this MST is not unique (the two edges tie).

### 2.5 Network flow (5.5)

**Definitions.** A **flow network** is a directed graph $G=(V,E)$ with a **source** $s$, a **sink** $t$, and a non-negative **capacity** $c(u,v)$ on every edge. A **flow** $f$ assigns each edge a value $f(u,v)$ satisfying:

1. **Capacity constraint:** $0\le f(u,v)\le c(u,v)$.
2. **Flow conservation:** for every vertex $v\ne s,t$: $\sum_{u}f(u,v)=\sum_{w}f(v,w)$ (inflow equals outflow).

The **value** of the flow is the net flow out of the source, $|f|=\sum_vf(s,v)-\sum_vf(v,s)$. The **maximum flow** problem asks for a flow of largest value.

**Intuition.** Pipes with limited capacity carrying water from a reservoir to a city: no pipe can exceed its capacity and no junction creates or loses water.

**Residual graph.** Given a flow $f$, the **residual graph** $G_f$ has, for each edge $(u,v)$:

- a **forward residual edge** $(u,v)$ with residual capacity $c(u,v)-f(u,v)$ (room left to push more), and
- a **backward residual edge** $(v,u)$ with residual capacity $f(u,v)$ (the ability to *cancel* flow already sent).

An **augmenting path** is a path from $s$ to $t$ in $G_f$ along which every residual capacity is positive. Pushing the **bottleneck** (the minimum residual capacity on the path) along it increases the flow value by that amount. Backward edges are what lets the algorithm *correct earlier choices*.

**Ford-Fulkerson method.**

1. Start with $f=0$.
2. While an augmenting path $P$ exists in $G_f$: find the bottleneck $b$, push $b$ along $P$ (increase flow on forward edges, decrease on the corresponding original edges for backward steps), and add $b$ to the flow value.
3. When no augmenting path exists, the flow is maximum.

With integer capacities each augmentation adds at least 1, so it terminates after at most $|f^*|$ augmentations: time $O(E\,|f^*|)$ (pseudo-polynomial; with irrational capacities and unlucky path choices it may not even terminate).

**Edmonds-Karp variant.** Choose each augmenting path by **BFS**, i.e. a path with the fewest edges. Then the number of augmentations is $O(VE)$ whatever the capacities, so the running time is $O(VE^2)$ (each BFS is $O(E)$): polynomial and independent of the flow value. *Example (Section 5.5):* with capacities of 1000 the algorithm needs only 2 augmentations to push 2000 units, whereas an unlucky path choice that keeps alternating over the middle edge of the network would need 2000.

**Cuts and the max-flow min-cut theorem.** An **$s$-$t$ cut** is a partition $(S,T=V\setminus S)$ with $s\in S$, $t\in T$. Its **capacity** is the sum of capacities of edges from $S$ to $T$:

$$c(S,T)=\sum_{u\in S,\ v\in T}c(u,v)$$

**Theorem (max-flow min-cut).** The value of a maximum flow equals the capacity of a minimum cut. The following are equivalent for a flow $f$: (1) $f$ is a maximum flow; (2) the residual graph $G_f$ has no augmenting path; (3) $|f|=c(S,T)$ for some cut $(S,T)$. *Proof idea:* any flow has $|f|\le c(S,T)$ for every cut (flow crossing the cut cannot exceed its capacity), so $|f|\le$ min cut. When no augmenting path exists let $S$ be the vertices reachable from $s$ in $G_f$; every edge leaving $S$ is saturated and every edge entering $S$ carries zero flow, so $|f|=c(S,T)$, forcing equality (Section 4.5).

**Integrality.** If all capacities are integers there is a maximum flow with integer values on every edge (the augmentations add integers), which makes flow useful for assignment and matching problems.

**Applications.** Bipartite matching (unit capacities; Section 5.5 finds a matching of size 3), project selection and scheduling, network routing and bandwidth, image segmentation (min cut), edge-disjoint paths, airline crew assignment.

```mermaid
flowchart LR
  S(("s")) -->|"16"| V1(("v1"))
  S -->|"13"| V2(("v2"))
  V2 -->|"4"| V1
  V1 -->|"12"| V3(("v3"))
  V3 -->|"9"| V2
  V2 -->|"14"| V4(("v4"))
  V4 -->|"7"| V3
  V3 -->|"20"| T(("t"))
  V4 -->|"4"| T
```

*Reading the diagram.* The flow network of Section 5.5 with edge capacities. The maximum flow is 23 and equals the capacity of the cut $S=\{s,v_1,v_2,v_4\}$: edges $v_1\to v_3$ (12), $v_4\to v_3$ (7) and $v_4\to t$ (4) sum to 23.

## 3. Detailed Theory and Working Mechanisms

**Why BFS yields shortest paths.** The queue always contains vertices of at most two consecutive levels, in non-decreasing order of level. A vertex is discovered the first time it is seen, from a vertex of the lowest possible level, so its level cannot be improved by later paths.

**Why DFS finish times give a topological order.** In a DAG, for any edge $u\to v$ we have $f[v]<f[u]$: if $v$ is white when $u$ explores the edge, $v$ becomes a descendant of $u$ and finishes first; if $v$ is already black it finished earlier; $v$ cannot be gray because that would be a back edge, impossible in a DAG. So sorting by decreasing finish time puts $u$ before $v$.

**Relaxation as the common core.** Every shortest-path algorithm repeatedly lowers over-estimates $d[v]$ through relaxation; estimates never go below the true distance. Dijkstra relaxes edges in order of increasing distance, so each vertex is final when selected; Bellman-Ford relaxes all edges until no more progress can happen.

**Why a heap helps Dijkstra and Prim.** Both repeatedly need "the best candidate": the closest unfinished vertex (Dijkstra) or the cheapest edge leaving the tree (Prim). A binary heap supplies it in $O(\log V)$, and each edge triggers at most one push, giving $O(E\log V)$.

**Kruskal's cycle test via union-find.** An edge $(u,v)$ closes a cycle exactly when $u$ and $v$ are already connected, that is, when `find(u) == find(v)`. Union by rank keeps trees $O(\log V)$ deep; path compression flattens them further.

**Why backward residual edges are needed.** A greedy choice of augmenting paths can send flow along an edge that an optimal flow does not use; the backward edge lets a later path *undo* part of that flow. Without backward edges the algorithm can get stuck at a flow that is maximal but not maximum.

## 4. Mathematical Foundations and Derivations

### 4.1 Correctness of BFS

**Claim.** When BFS ends, $dist[v]=\delta(s,v)$ for every reachable $v$. *Proof.* (i) $dist[v]\ge\delta(s,v)$ because $dist[v]$ is the length of an actual path (the tree path). (ii) Suppose some $v$ had $dist[v]>\delta(s,v)$ and take the one with smallest $\delta$. Let $u$ be the predecessor of $v$ on a shortest path, so $\delta(s,u)=\delta(s,v)-1$ and, by minimality, $dist[u]=\delta(s,u)$. When $u$ is dequeued it examines $v$; if $v$ is undiscovered, it sets $dist[v]=dist[u]+1=\delta(s,v)$, a contradiction; if $v$ was already discovered, it was discovered from some earlier-dequeued vertex whose distance is $\le dist[u]$ (queue order), so $dist[v]\le dist[u]+1=\delta(s,v)$, also a contradiction. $\square$

### 4.2 Parenthesis theorem and cycle detection

For vertices $u,v$ exactly one holds: the intervals $[d[u],f[u]]$ and $[d[v],f[v]]$ are disjoint, or one contains the other. *Proof sketch:* if $d[u]<d[v]$ and $v$ is discovered while $u$ is still gray, then $v$ finishes before $u$ does (the recursion on $v$ returns first), giving containment; otherwise $u$ finished before $v$ was discovered, giving disjointness. **Cycle theorem:** a directed graph has a cycle iff DFS finds a back edge. ($\Leftarrow$) a back edge $u\to v$ with $v$ an ancestor of $u$ closes the tree path $v\leadsto u$ into a cycle. ($\Rightarrow$) If a cycle exists, let $v$ be its first discovered vertex and $u$ its predecessor on the cycle; by the white-path theorem $u$ becomes a descendant of $v$, so the edge $u\to v$ is a back edge.

### 4.3 Correctness and complexity of Dijkstra

**Invariant.** When a vertex $u$ is extracted from the priority queue, $d[u]=\delta(s,u)$. *Proof by contradiction.* Let $u$ be the first vertex extracted with $d[u]>\delta(s,u)$. Consider a shortest path from $s$ to $u$ and the first vertex $y$ on it that is **not yet finalised**, with predecessor $x$ finalised (so $d[x]=\delta(s,x)$ by the choice of $u$, and the edge $(x,y)$ was relaxed). Then $d[y]=\delta(s,y)\le\delta(s,u)$ (because weights are non-negative, the prefix of a shortest path is no longer than the whole). But $u$ was chosen with the smallest $d$, so $d[u]\le d[y]=\delta(s,y)\le\delta(s,u)<d[u]$, a contradiction. $\square$ **Where negative edges break it:** the step "$\delta(s,y)\le\delta(s,u)$" needs non-negative weights.

**Complexity.** Each vertex is extracted once ($V$ extractions of $O(\log V)$) and each edge relaxed once (at most $E$ pushes of $O(\log V)$): $O((V+E)\log V)$. With an unsorted array, $V$ extractions of $O(V)$ plus $E$ $O(1)$ relaxations: $O(V^2+E)=O(V^2)$.

### 4.4 Correctness of Bellman-Ford

**Path-relaxation property.** If the edges of a shortest path $s=v_0\to v_1\to\dots\to v_k$ are relaxed in order (possibly interleaved with other relaxations), then $d[v_k]=\delta(s,v_k)$ afterwards. A round relaxes *all* edges, so after round $i$ the first $i$ edges of every shortest path have been relaxed in order: after round $i$ all shortest paths with at most $i$ edges are exact. A shortest simple path has at most $V-1$ edges, so $V-1$ rounds suffice when no negative cycle exists. If some edge is still relaxable in round $V$, then some path with $\ge V$ edges is strictly shorter than all simple ones, which forces a cycle of negative weight. $\square$ *Check (Section 5.3):* the 5-vertex example converges after 4 rounds and the example with the extra edge $x\to t$ of weight $-6$ (cycle $t\to x\to t$ weighs $5-6=-1$) is rejected.

### 4.5 The cut property and MST correctness

**Cut property.** Let $A$ be a subset of some MST $T$, $(S,V\setminus S)$ a cut that no edge of $A$ crosses, and $e=(u,v)$ a lightest edge crossing the cut. Then $A\cup\{e\}$ is a subset of some MST. *Proof (exchange).* If $e\in T$ we are done. Otherwise $T\cup\{e\}$ contains a cycle; this cycle crosses the cut at $e$ and at least one other edge $e'\in T$. Since $e$ is lightest across the cut, $w(e)\le w(e')$. Then $T'=T-\{e'\}+\{e\}$ is a spanning tree with $w(T')=w(T)-w(e')+w(e)\le w(T)$, so $T'$ is also an MST and contains $A\cup\{e\}$ ($e'\notin A$ because no edge of $A$ crosses the cut). $\square$

**Kruskal and Prim.** When Kruskal accepts the cheapest remaining edge joining two components, take the cut separating one component from everything else: that edge is lightest across it, hence safe. When Prim adds the cheapest edge leaving its tree, it is the lightest across the cut (tree, rest). *Check:* Section 5.4's two algorithms both give 37 on the 9-vertex graph, and brute force over the 8 spanning trees of a small 4-vertex graph gives the same minimum (6) as Kruskal.

### 4.6 Max-flow min-cut

**Lemma (flow across a cut).** For any flow $f$ and any $s$-$t$ cut $(S,T)$: $|f|=f(S,T)-f(T,S)\le c(S,T)$. *Proof.* Sum the conservation equations over all vertices in $S\setminus\{s\}$; flow on edges with both ends in $S$ cancels, leaving the net flow from $S$ to $T$, which equals $|f|$. Since $f(S,T)\le c(S,T)$ and $f(T,S)\ge0$, $|f|\le c(S,T)$. $\square$ **Theorem.** If $G_f$ has no augmenting path, let $S$ be the set of vertices reachable from $s$ in $G_f$ and $T=V\setminus S$ (so $t\in T$). Every edge $(u,v)$ from $S$ to $T$ must be saturated, $f(u,v)=c(u,v)$ (otherwise $v$ would be reachable through a positive forward residual edge), and every edge from $T$ to $S$ carries zero flow (otherwise its backward residual edge would lead from $S$ into $T$ and make that vertex reachable). Hence $|f|=f(S,T)-f(T,S)=c(S,T)$, and by the lemma $f$ is a maximum flow and $(S,T)$ a minimum cut. $\square$ *Check:* in Section 5.5 the reachable set is $S=\{s,v_1,v_2,v_4\}$ with $c(S,T)=12+7+4=23$, the flow value.

**Edmonds-Karp bound (sketch).** Shortest-path distances $\delta_f(s,v)$ in the residual graph never decrease as augmentations proceed. An edge is **critical** on an augmenting path if it is the bottleneck; after being critical it disappears and can reappear only after the distance to its tail has grown by at least 2, so each of the $E$ edges is critical at most $V/2$ times. Each augmentation makes at least one edge critical, so there are $O(VE)$ augmentations, each costing $O(E)$ for the BFS: $O(VE^2)$ in total.

## 5. Executable Models (Python)

Each program is self-contained (standard library only). The printed output is shown under each program and is quoted in Section 6.

### 5.1 BFS with levels and shortest path

```python
from collections import deque

adj = {"r": ["s", "v"], "s": ["r", "w"], "t": ["u", "w", "x"],
       "u": ["t", "x", "y"], "v": ["r"], "w": ["s", "t", "x"],
       "x": ["t", "u", "w", "y"], "y": ["u", "x"]}

def bfs(adj, src):
    dist = {v: None for v in adj}          # None = not discovered
    parent = {src: None}
    dist[src] = 0
    q = deque([src])
    order = []
    while q:
        u = q.popleft()
        order.append(u)
        for v in adj[u]:
            if dist[v] is None:            # first discovery only
                dist[v] = dist[u] + 1
                parent[v] = u
                q.append(v)
    return dist, parent, order

dist, parent, order = bfs(adj, "s")
print("visit order:", order)
ds = " ".join(f"{v}={dist[v]}" for v in sorted(dist))
print("distances  :", ds)
levels = {}
for v, d in dist.items():
    levels.setdefault(d, []).append(v)
for d in sorted(levels):
    print(f"level {d}: {sorted(levels[d])}")

def path(parent, v):
    p = []
    while v is not None:
        p.append(v); v = parent[v]
    return p[::-1]
print("shortest s->y:", path(parent, "y"),
      "edges:", dist["y"])

# adjacency-matrix version: scanning a row costs O(V)
names = sorted(adj)
idx = {v: i for i, v in enumerate(names)}
M = [[0] * len(names) for _ in names]
for u in adj:
    for v in adj[u]:
        M[idx[u]][idx[v]] = 1
def bfs_matrix(src):
    seen, q, ops = {src}, deque([src]), 0
    while q:
        u = q.popleft()
        for j in range(len(names)):        # V checks per vertex
            ops += 1
            if M[idx[u]][j] and names[j] not in seen:
                seen.add(names[j]); q.append(names[j])
    return ops
E2 = sum(len(a) for a in adj.values())
print("list work ~ V + 2E =", len(adj) + E2,
      "| matrix work = V^2 =", bfs_matrix("s"))
```

Output:

```text
visit order: ['s', 'r', 'w', 'v', 't', 'x', 'u', 'y']
distances  : r=1 s=0 t=2 u=3 v=2 w=1 x=2 y=3
level 0: ['s']
level 1: ['r', 'w']
level 2: ['t', 'v', 'x']
level 3: ['u', 'y']
shortest s->y: ['s', 'w', 'x', 'y'] edges: 3
list work ~ V + 2E = 28 | matrix work = V^2 = 64
```

*Implementation notes.* `dist[v] is None` doubles as the visited test, so each vertex is enqueued once. `deque.popleft()` is $O(1)$ (a list's `pop(0)` would be $O(V)$). The work estimate counts one step per vertex plus one per directed adjacency entry ($2E$ for an undirected graph) against a full row scan per vertex for the matrix.

### 5.2 DFS: times, edge classes, cycles, topological order, components

```python
# Directed graph (CLRS DFS example): u,v,w,x,y,z
g = {"u": ["v", "x"], "v": ["y"], "w": ["y", "z"],
     "x": ["v"], "y": ["x"], "z": ["z"]}

def dfs_all(g):
    color = {v: "white" for v in g}        # white/gray/black
    d, f, kind, parent, t = {}, {}, {}, {}, [0]
    def visit(u):
        t[0] += 1; d[u] = t[0]; color[u] = "gray"
        for v in g[u]:
            if color[v] == "white":
                kind[(u, v)] = "tree"
                parent[v] = u
                visit(v)
            elif color[v] == "gray":
                kind[(u, v)] = "back"      # ancestor still open
            elif d[u] < d[v]:
                kind[(u, v)] = "forward"   # finished descendant
            else:
                kind[(u, v)] = "cross"
        color[u] = "black"
        t[0] += 1; f[u] = t[0]
    for u in g:                            # restart => DFS forest
        if color[u] == "white":
            parent[u] = None
            visit(u)
    return d, f, kind, parent

d, f, kind, parent = dfs_all(g)
for v in g:
    print(f"{v}: discovered {d[v]:2d}, finished {f[v]:2d}")
print("edge classes:")
for e, k in kind.items():
    print(f"  {e[0]}->{e[1]}: {k}")
print("has cycle (a back edge):", "back" in kind.values())

def dfs_stack(g, src):                     # explicit stack
    seen, order = {src}, [src]
    st = [(src, iter(g[src]))]
    while st:
        u, it = st[-1]
        for v in it:
            if v not in seen:
                seen.add(v); order.append(v)
                st.append((v, iter(g[v])))
                break
        else:
            st.pop()
    return order
print("iterative DFS from u:", dfs_stack(g, "u"))

# Topological order of a DAG: decreasing finish time
dag = {"shirt": ["tie", "belt"], "tie": ["jacket"],
       "belt": ["jacket"], "socks": ["shoes"],
       "pants": ["shoes", "belt"],
       "shoes": [], "jacket": [], "watch": []}
d2, f2, k2, _ = dfs_all(dag)
topo = sorted(dag, key=lambda v: -f2[v])
print("acyclic:", "back" not in k2.values())
print("topological order:")
print(" ", " ".join(topo))
assert all(topo.index(u) < topo.index(v)
           for u in dag for v in dag[u])

# connected components (undirected)
und = {1: [2], 2: [1, 3], 3: [2], 4: [5], 5: [4], 6: []}
seen, comps = set(), []
for s in und:
    if s not in seen:
        comp, st = [], [s]
        seen.add(s)
        while st:
            u = st.pop(); comp.append(u)
            for v in und[u]:
                if v not in seen:
                    seen.add(v); st.append(v)
        comps.append(sorted(comp))
print("components:", comps)
```

Output:

```text
u: discovered  1, finished  8
v: discovered  2, finished  7
w: discovered  9, finished 12
x: discovered  4, finished  5
y: discovered  3, finished  6
z: discovered 10, finished 11
edge classes:
  u->v: tree
  v->y: tree
  y->x: tree
  x->v: back
  u->x: forward
  w->y: cross
  w->z: tree
  z->z: back
has cycle (a back edge): True
iterative DFS from u: ['u', 'v', 'y', 'x']
acyclic: True
topological order:
  watch pants socks shoes shirt belt tie jacket
components: [[1, 2, 3], [4, 5], [6]]
```

*Implementation notes.* The colour of the target decides the class (white tree, gray back, black forward or cross by comparing discovery times). The iterative version stores an iterator per stack entry so it resumes the neighbour scan exactly where the recursion would.

### 5.3 Dijkstra, Bellman-Ford, Floyd-Warshall

```python
import heapq

INF = float("inf")

def dijkstra(g, src, trace=False):
    """g[u] = [(v, w), ...] with w >= 0."""
    dist = {v: INF for v in g}
    parent = {src: None}
    dist[src] = 0
    pq = [(0, src)]                        # (distance, vertex)
    done = set()
    while pq:
        du, u = heapq.heappop(pq)
        if u in done:
            continue                       # stale queue entry
        done.add(u)
        if trace:
            print(f"  extract {u} (d={du})")
        for v, w in g[u]:
            if v in done:
                continue                   # already final
            if du + w < dist[v]:           # relaxation
                dist[v] = du + w
                parent[v] = u
                heapq.heappush(pq, (dist[v], v))
                if trace:
                    print(f"    relax {u}->{v}: d[{v}] = {dist[v]}")
    return dist, parent

G = {"s": [("t", 10), ("y", 5)], "t": [("x", 1), ("y", 2)],
     "x": [("z", 4)], "y": [("t", 3), ("x", 9), ("z", 2)],
     "z": [("s", 7), ("x", 6)]}
print("Dijkstra from s:")
dist, parent = dijkstra(G, "s", trace=True)
print("distances:", dist)

def bellman_ford(vertices, edges, src):
    dist = {v: INF for v in vertices}
    dist[src] = 0
    for _ in range(len(vertices) - 1):     # V-1 rounds
        changed = False
        for u, v, w in edges:
            if dist[u] + w < dist[v]:
                dist[v] = dist[u] + w
                changed = True
        if not changed:
            break
    for u, v, w in edges:                  # V-th round: any change
        if dist[u] + w < dist[v]:          # means a negative cycle
            return None
    return dist

V = ["s", "t", "x", "y", "z"]
E = [("t", "x", 5), ("t", "y", 8), ("t", "z", -4), ("x", "t", -2),
     ("y", "x", -3), ("y", "z", 9), ("z", "s", 2), ("z", "x", 7),
     ("s", "t", 6), ("s", "y", 7)]
print("Bellman-Ford:", bellman_ford(V, E, "s"))
E_neg = E + [("x", "t", -6)]               # t->x->t now sums to -1
print("with negative cycle:", bellman_ford(V, E_neg, "s"))

# Dijkstra fails with a negative edge
H = {"a": [("b", 2), ("c", 3)], "b": [], "c": [("b", -2)]}
print("Dijkstra, negative edge c->b:", dijkstra(H, "a")[0]["b"],
      "| true shortest:", bellman_ford(["a", "b", "c"],
      [("a", "b", 2), ("a", "c", 3), ("c", "b", -2)], "a")["b"])

def floyd_warshall(n, edges):
    d = [[0 if i == j else INF for j in range(n)] for i in range(n)]
    for u, v, w in edges:
        d[u][v] = w
    for k in range(n):                     # allow k as intermediate
        for i in range(n):
            for j in range(n):
                if d[i][k] + d[k][j] < d[i][j]:
                    d[i][j] = d[i][k] + d[k][j]
    return d

FE = [(0, 1, 3), (0, 3, 7), (1, 0, 8), (1, 2, 2), (2, 0, 5),
      (2, 3, 1), (3, 0, 2)]
for row in floyd_warshall(4, FE):
    print(row)
```

Output:

```text
Dijkstra from s:
  extract s (d=0)
    relax s->t: d[t] = 10
    relax s->y: d[y] = 5
  extract y (d=5)
    relax y->t: d[t] = 8
    relax y->x: d[x] = 14
    relax y->z: d[z] = 7
  extract z (d=7)
    relax z->x: d[x] = 13
  extract t (d=8)
    relax t->x: d[x] = 9
  extract x (d=9)
distances: {'s': 0, 't': 8, 'x': 9, 'y': 5, 'z': 7}
Bellman-Ford: {'s': 0, 't': 2, 'x': 4, 'y': 7, 'z': -2}
with negative cycle: None
Dijkstra, negative edge c->b: 2 | true shortest: 1
[0, 3, 5, 6]
[5, 0, 2, 3]
[3, 6, 0, 1]
[2, 5, 7, 0]
```

*Implementation notes.* The heap holds `(distance, vertex)` pairs; stale entries are skipped through `done`. The negative-edge demonstration returns 2 instead of 1 precisely because $b$ is finalised before $c$ is processed.

### 5.4 Kruskal with union-find, Prim, and a brute-force check

```python
import heapq
from itertools import combinations

# CLRS graph: vertices a..i
W = {("a","b"): 4, ("a","h"): 8, ("b","c"): 8, ("b","h"): 11,
     ("c","d"): 7, ("c","f"): 4, ("c","i"): 2, ("d","e"): 9,
     ("d","f"): 14, ("e","f"): 10, ("f","g"): 2, ("g","h"): 1,
     ("g","i"): 6, ("h","i"): 7}
V = sorted({x for e in W for x in e})

class DSU:
    """Disjoint sets: path halving and union by rank."""
    def __init__(self, items):
        self.p = {x: x for x in items}
        self.r = {x: 0 for x in items}
    def find(self, x):
        while self.p[x] != x:
            self.p[x] = self.p[self.p[x]]  # path halving
            x = self.p[x]
        return x
    def union(self, a, b):
        a, b = self.find(a), self.find(b)
        if a == b:
            return False                   # same set: cycle
        if self.r[a] < self.r[b]:
            a, b = b, a
        self.p[b] = a
        self.r[a] += self.r[a] == self.r[b]
        return True

def kruskal(V, W, trace=False):
    dsu, mst, total = DSU(V), [], 0
    for (u, v), w in sorted(W.items(), key=lambda e: e[1]):
        ok = dsu.union(u, v)
        if trace:
            print(f"  edge {u}{v} w={w}:", "add" if ok else "skip")
        if ok:
            mst.append((u, v, w)); total += w
    return mst, total

def prim(V, W, root, trace=False):
    adj = {v: [] for v in V}
    for (u, v), w in W.items():
        adj[u].append((w, v, u)); adj[v].append((w, u, v))
    seen, mst, total = {root}, [], 0
    pq = list(adj[root]); heapq.heapify(pq)
    while pq and len(seen) < len(V):
        w, v, u = heapq.heappop(pq)
        if v in seen:
            continue                       # edge no longer crosses
        seen.add(v); mst.append((u, v, w)); total += w
        if trace:
            print(f"  add {u}{v} w={w}")
        for e in adj[v]:
            if e[1] not in seen:
                heapq.heappush(pq, e)
    return mst, total

print("Kruskal trace:")
mk, tk = kruskal(V, W, trace=True)
print("Kruskal weight", tk, "edges", len(mk))
print("Prim trace (root a):")
mp, tp = prim(V, W, "a", trace=True)
print("Prim weight", tp, "edges", len(mp))

# brute force on a small graph: all spanning trees
small = {("a","b"): 1, ("a","c"): 4, ("b","c"): 2,
         ("b","d"): 6, ("c","d"): 3}
sv = ["a", "b", "c", "d"]
best, count = None, 0
for sub in combinations(small, len(sv) - 1):
    dsu = DSU(sv)
    if all(dsu.union(u, v) for u, v in sub):   # acyclic, 3 edges
        count += 1
        w = sum(small[e] for e in sub)
        best = w if best is None else min(best, w)
print("small graph: spanning trees", count, "min weight", best,
      "| Kruskal", kruskal(sv, small)[1])

# MST is not a shortest-path tree
tri = {("a","b"): 3, ("b","c"): 3, ("a","c"): 4}
tv = ["a", "b", "c"]
print("MST of triangle:", kruskal(tv, tri)[0])
print("tree path a-c costs 3+3 = 6; direct edge a-c costs 4")
```

Output:

```text
Kruskal trace:
  edge gh w=1: add
  edge ci w=2: add
  edge fg w=2: add
  edge ab w=4: add
  edge cf w=4: add
  edge gi w=6: skip
  edge cd w=7: add
  edge hi w=7: skip
  edge ah w=8: add
  edge bc w=8: skip
  edge de w=9: add
  edge ef w=10: skip
  edge bh w=11: skip
  edge df w=14: skip
Kruskal weight 37 edges 8
Prim trace (root a):
  add ab w=4
  add bc w=8
  add ci w=2
  add cf w=4
  add fg w=2
  add gh w=1
  add cd w=7
  add de w=9
Prim weight 37 edges 8
small graph: spanning trees 8 min weight 6 | Kruskal 6
MST of triangle: [('a', 'b', 3), ('b', 'c', 3)]
tree path a-c costs 3+3 = 6; direct edge a-c costs 4
```

*Implementation notes.* `union` returns `False` when both ends already share a root; that is Kruskal's cycle test. Prim keeps a heap of candidate edges and discards ones whose far end is already in the tree.

### 5.5 Edmonds-Karp, min cut and matching

```python
from collections import deque

def max_flow(cap, s, t, trace=False, bfs=True):
    """cap: dict of dicts. Edmonds-Karp (bfs=True) or DFS-based
    Ford-Fulkerson (bfs=False). Returns (value, flow, rounds)."""
    nodes = set(cap) | {v for u in cap for v in cap[u]}
    res = {u: {} for u in nodes}           # residual capacities
    for u in cap:
        for v, c in cap[u].items():
            res[u][v] = res[u].get(v, 0) + c
            res[v].setdefault(u, 0)        # reverse edge, cap 0
    value, rounds = 0, 0
    while True:
        parent = {s: None}
        frontier = deque([s]) if bfs else [s]
        while frontier and t not in parent:
            u = frontier.popleft() if bfs else frontier.pop()
            for v, r in res[u].items():
                if r > 0 and v not in parent:
                    parent[v] = u
                    frontier.append(v)
        if t not in parent:
            break                          # no augmenting path
        path, v = [], t
        while parent[v] is not None:
            path.append((parent[v], v)); v = parent[v]
        path.reverse()
        b = min(res[u][v] for u, v in path)    # bottleneck
        for u, v in path:
            res[u][v] -= b                 # use forward capacity
            res[v][u] += b                 # allow cancelling later
        value += b; rounds += 1
        if trace:
            names = [path[0][0]] + [v for _, v in path]
            print("  path", "-".join(names),
                  f"bottleneck {b}  total {value}")
    flow = {(u, v): cap[u][v] - res[u][v]
            for u in cap for v in cap[u]}
    reach = set(parent)                    # side S of the min cut
    return value, flow, rounds, reach

cap = {"s": {"v1": 16, "v2": 13}, "v1": {"v3": 12},
       "v2": {"v1": 4, "v4": 14}, "v3": {"v2": 9, "t": 20},
       "v4": {"v3": 7, "t": 4}}
print("Edmonds-Karp:")
val, flow, rounds, reach = max_flow(cap, "s", "t", trace=True)
print("max flow =", val, "in", rounds, "augmentations")
for (u, v), f in flow.items():
    if f:
        print(f"  flow {u}->{v} = {f} / {cap[u][v]}")
cut = sum(c for u in cap for v, c in cap[u].items()
          if u in reach and v not in reach)
print("min cut S =", sorted(reach), " capacity =", cut)
# conservation check at inner nodes
for v in ("v1", "v2", "v3", "v4"):
    inn = sum(f for (a, b), f in flow.items() if b == v)
    out = sum(f for (a, b), f in flow.items() if a == v)
    assert inn == out, v
print("flow conservation holds at v1..v4")
print("DFS Ford-Fulkerson value:",
      max_flow(cap, "s", "t", bfs=False)[0])

# a network where capacity is large but few paths are needed
big = 1000
bad = {"s": {"a": big, "b": big}, "a": {"b": 1, "t": big},
       "b": {"t": big}}
ek = max_flow(bad, "s", "t")
print("big-capacity network: value", ek[0],
      "| Edmonds-Karp rounds", ek[2])

# bipartite matching as max flow (supplementary)
pairs = {"x1": ["y1", "y2"], "x2": ["y1"], "x3": ["y2", "y3"]}
mf = {"s": {x: 1 for x in pairs}}
for x, ys in pairs.items():
    mf[x] = {y: 1 for y in ys}
for y in ("y1", "y2", "y3"):
    mf[y] = {"t": 1}
print("max bipartite matching:", max_flow(mf, "s", "t")[0])
```

Output:

```text
Edmonds-Karp:
  path s-v1-v3-t bottleneck 12  total 12
  path s-v2-v4-t bottleneck 4  total 16
  path s-v2-v4-v3-t bottleneck 7  total 23
max flow = 23 in 3 augmentations
  flow s->v1 = 12 / 16
  flow s->v2 = 11 / 13
  flow v1->v3 = 12 / 12
  flow v2->v4 = 11 / 14
  flow v3->t = 19 / 20
  flow v4->v3 = 7 / 7
  flow v4->t = 4 / 4
min cut S = ['s', 'v1', 'v2', 'v4']  capacity = 23
flow conservation holds at v1..v4
DFS Ford-Fulkerson value: 23
big-capacity network: value 2000 | Edmonds-Karp rounds 2
max bipartite matching: 3
```

*Implementation notes.* Residual capacities are stored in a dictionary indexed by ordered pairs, so a backward edge is just the entry $(v,u)$. BFS returns the shortest augmenting path with parent pointers; the bottleneck is the minimum residual along it. Reaching vertices from $s$ in the final residual graph gives the min cut.

**Complexity summary.**

| Algorithm | Time | Space |
|---|---|---|
| BFS / DFS (lists) | $O(V+E)$ | $O(V)$ |
| BFS / DFS (matrix) | $O(V^2)$ | $O(V)$ extra |
| Dijkstra (binary heap) | $O((V+E)\log V)$ | $O(V)$ |
| Bellman-Ford | $O(VE)$ | $O(V)$ |
| Floyd-Warshall | $\Theta(V^3)$ | $\Theta(V^2)$ |
| Kruskal | $O(E\log V)$ | $O(V+E)$ |
| Prim (binary heap) | $O(E\log V)$ | $O(V+E)$ |
| Edmonds-Karp | $O(VE^2)$ | $O(V+E)$ |

## 6. Worked Examples

### Example 1: BFS levels and shortest path

**Problem.** The undirected graph of program 5.1 has edges $s$-$r$, $s$-$w$, $r$-$v$, $w$-$t$, $w$-$x$, $t$-$u$, $t$-$x$, $u$-$x$, $u$-$y$, $x$-$y$. Run BFS from $s$ and give the level of each vertex and a shortest path from $s$ to $y$. **Given:** the graph and source. **Required:** distances, tree, path. **Concept:** FIFO queue, $dist[v]=dist[u]+1$ on first discovery.

**Solution.**

1. Queue $[s]$, $dist[s]=0$. Dequeue $s$: discover $r$ and $w$ (distance 1). Queue $[r,w]$.
2. Dequeue $r$: discover $v$ (2). Dequeue $w$: discover $t$, $x$ (2). Queue $[v,t,x]$.
3. Dequeue $v$: its only neighbour $r$ is known. Dequeue $t$: discover $u$ (3). Dequeue $x$: discover $y$ (3); $u$ is already known.
4. Dequeue $u$ and $y$: nothing new.

Visit order $s,r,w,v,t,x,u,y$. Levels: $\{s\}$, $\{r,w\}$, $\{t,v,x\}$, $\{u,y\}$. Following parents from $y$: $y\leftarrow x\leftarrow w\leftarrow s$, so the shortest path is $s,w,x,y$ with **3 edges**.

**Interpretation.** No other vertex is reached earlier than its true distance, and $u$-$x$ and $u$-$y$ do not enter the tree because $u$ was found first through $t$.

### Example 2: DFS times and edge classification

**Problem.** For the directed graph with edges $u\to v$, $u\to x$, $v\to y$, $y\to x$, $x\to v$, $w\to y$, $w\to z$, $z\to z$, run DFS (alphabetical neighbour order, roots tried in order $u,v,w,x,y,z$), give $d/f$ times, classify edges and decide whether a cycle exists.

**Solution.**

1. Start $u$ ($d=1$). Visit $v$ (2), then $y$ (3), then $x$ (4). From $x$, edge $x\to v$ points to the gray vertex $v$: **back edge**. $x$ has no further edges, finish ($f=5$). Back at $y$: finish ($f=6$). Back at $v$: finish ($f=7$).
2. Back at $u$: edge $u\to x$ leads to the finished vertex $x$ with $d[u]<d[x]$: **forward edge**. Finish $u$ ($f=8$).
3. Next root $w$ ($d=9$). Edge $w\to y$ goes to the black vertex $y$ in another subtree with $d[w]>d[y]$: **cross edge**. Edge $w\to z$: tree, $z$ ($d=10$); its self-loop $z\to z$ goes to a gray vertex: **back edge**. Finish $z$ ($f=11$), then $w$ ($f=12$).

Result: $u$ 1/8, $v$ 2/7, $y$ 3/6, $x$ 4/5, $w$ 9/12, $z$ 10/11, matching the program. There are back edges, so **the graph has a cycle** ($v\to y\to x\to v$, and the self-loop at $z$).

### Example 3: Topological order of a DAG from finish times

**Problem.** Order the tasks with prerequisites $a\to b$, $a\to c$, $b\to d$, $c\to d$, $d\to e$.

**Solution.** DFS from $a$: $a$ (1), $b$ (2), $d$ (3), $e$ (4), $e$ finishes (5), $d$ finishes (6), $b$ finishes (7); then $c$ (8): its edge to $d$ goes to a black vertex, so $c$ finishes (9); $a$ finishes (10). Finish times: $e5,d6,b7,c9,a10$. In decreasing order: $a,c,b,d,e$. Every edge points forward: $a$ before $b,c$; $b,c$ before $d$; $d$ before $e$. (The program does the same for the "getting dressed" DAG and asserts validity.) A different neighbour order would give another valid order, e.g. $a,b,c,d,e$: topological orders are not unique.

### Example 4: Dijkstra step by step

**Problem.** Directed edges: $s\to t$ (10), $s\to y$ (5), $t\to x$ (1), $t\to y$ (2), $y\to t$ (3), $y\to x$ (9), $y\to z$ (2), $x\to z$ (4), $z\to s$ (7), $z\to x$ (6). Find shortest distances from $s$.

**Solution (table of estimates $d$ after each extraction).**

| Extract | $d[s]$ | $d[t]$ | $d[x]$ | $d[y]$ | $d[z]$ | Relaxations |
|---|---|---|---|---|---|---|
| (start) | 0 | $\infty$ | $\infty$ | $\infty$ | $\infty$ | |
| $s$ (0) | 0 | 10 | $\infty$ | 5 | $\infty$ | $t=10$, $y=5$ |
| $y$ (5) | 0 | 8 | 14 | 5 | 7 | $t=5+3$, $x=5+9$, $z=5+2$ |
| $z$ (7) | 0 | 8 | 13 | 5 | 7 | $x=7+6$ |
| $t$ (8) | 0 | 8 | 9 | 5 | 7 | $x=8+1$ |
| $x$ (9) | 0 | 8 | 9 | 5 | 7 | none |

Final distances $s0,t8,x9,y5,z7$. The path to $x$ is $s\to y\to t\to x$ ($5+3+1=9$); the direct edge $s\to t$ (10) was beaten by $s\to y\to t$ (8).

### Example 5: Bellman-Ford rounds, and a negative cycle

**Problem.** Vertices $s,t,x,y,z$; edges in the order $t\to x$ (5), $t\to y$ (8), $t\to z$ ($-4$), $x\to t$ ($-2$), $y\to x$ ($-3$), $y\to z$ (9), $z\to s$ (2), $z\to x$ (7), $s\to t$ (6), $s\to y$ (7). Source $s$.

**Solution.** Rounds relax all edges in the listed order.

| After round | $t$ | $x$ | $y$ | $z$ | Changes |
|---|---|---|---|---|---|
| 0 | $\infty$ | $\infty$ | $\infty$ | $\infty$ | |
| 1 | 6 | $\infty$ | 7 | $\infty$ | $s\to t$, $s\to y$ |
| 2 | 6 | 4 | 7 | 2 | $y\to x$ ($7-3$), $t\to z$ ($6-4$) |
| 3 | 2 | 4 | 7 | 2 | $x\to t$ ($4-2$) |
| 4 | 2 | 4 | 7 | $-2$ | $t\to z$ ($2-4$) |

A fifth pass changes nothing, so the answer is $t2,x4,y7,z{-2}$ (this is also the $V$-th check round: no negative cycle). Now add the edge $x\to t$ with weight $-6$: the cycle $t\to x\to t$ weighs $5-6=-1<0$ and distances can fall forever, so the $V$-th pass still relaxes an edge and the algorithm reports a negative cycle (the program returns `None`).

### Example 6: Kruskal on the 9-vertex graph

**Problem.** Edges: $ab4,ah8,bc8,bh11,cd7,cf4,ci2,de9,df14,ef10,fg2,gh1,gi6,hi7$. Find an MST.

**Solution.** Sorted: $gh1,ci2,fg2,ab4,cf4,gi6,cd7,hi7,ah8,bc8,de9,ef10,bh11,df14$.

| Edge | Weight | Decision | Reason |
|---|---|---|---|
| $gh$ | 1 | add | joins $\{g\},\{h\}$ |
| $ci$ | 2 | add | joins $\{c\},\{i\}$ |
| $fg$ | 2 | add | joins $\{f\},\{g,h\}$ |
| $ab$ | 4 | add | joins $\{a\},\{b\}$ |
| $cf$ | 4 | add | joins $\{c,i\},\{f,g,h\}$ |
| $gi$ | 6 | skip | $g,i$ already together (cycle) |
| $cd$ | 7 | add | joins $\{d\}$ |
| $hi$ | 7 | skip | cycle |
| $ah$ | 8 | add | joins $\{a,b\}$ with the big set |
| $bc$ | 8 | skip | cycle |
| $de$ | 9 | add | joins $\{e\}$; now 8 edges |

Weight $1+2+2+4+4+7+8+9=37$ with 8 edges $=V-1$. Prim from $a$ adds $ab,bc,ci,cf,fg,gh,cd,de$, also weight 37 (it uses $bc$ instead of $ah$: the tie shows the MST is not unique).

### Example 7: Max flow with residual edges

**Problem.** Network: $s\to v_1$ (16), $s\to v_2$ (13), $v_2\to v_1$ (4), $v_1\to v_3$ (12), $v_3\to v_2$ (9), $v_2\to v_4$ (14), $v_4\to v_3$ (7), $v_3\to t$ (20), $v_4\to t$ (4).

**Solution (Edmonds-Karp: shortest augmenting path each time).**

1. Shortest path $s,v_1,v_3,t$ (3 edges); bottleneck $\min(16,12,20)=12$. Flow 12.
2. Shortest path $s,v_2,v_4,t$ (3 edges); bottleneck $\min(13,14,4)=4$. Flow 16.
3. Residual graph now has $v_1\to v_3$ saturated; path $s,v_2,v_4,v_3,t$; bottleneck $\min(13-4,14-4,7,20-12)=\min(9,10,7,8)=7$. Flow 23.
4. In the residual graph, the vertices reachable from $s$ are $\{s,v_1,v_2,v_4\}$ and $t$ is not reachable: stop.

Maximum flow **23**. Min cut $S=\{s,v_1,v_2,v_4\}$: crossing edges $v_1\to v_3$ (12), $v_4\to v_3$ (7), $v_4\to t$ (4) total 23 (the edge $v_3\to v_2$ goes from $T$ to $S$ and does not count). Final edge flows: $s\to v_1$ 12, $s\to v_2$ 11, $v_1\to v_3$ 12, $v_2\to v_4$ 11, $v_4\to v_3$ 7, $v_4\to t$ 4, $v_3\to t$ 19; at $v_3$: in $12+7=19$, out 19, as conservation requires.

### Example 8: Why capacities of 1000 do not hurt Edmonds-Karp

**Problem.** Network $s\to a$, $s\to b$, $a\to t$, $b\to t$ with capacity 1000 and $a\to b$ with capacity 1. How many augmentations?

**Solution.** The shortest paths $s,a,t$ and $s,b,t$ have 2 edges, so BFS takes them first (1000 each): total 2000 in **2 augmentations** (program output). An unlucky Ford-Fulkerson path rule could instead keep choosing $s,a,b,t$ (bottleneck 1) and then $s,b,a,t$ using the backward edge of $a\to b$ (bottleneck 1), needing up to 2000 augmentations for the same flow: the number of rounds then depends on the capacities, not on the graph size. This is a theoretical bound; the program does not reproduce it.

## 7. Comparative Analysis

**Traversal and shortest path.**

| Question | Use | Why |
|---|---|---|
| Fewest edges from $s$ (unweighted) | BFS | queue order is distance order |
| Cheapest path, weights $\ge0$ | Dijkstra | greedy finalisation is safe |
| Cheapest path, some negative weights | Bellman-Ford | no greedy assumption; detects negative cycles |
| Cheapest paths between all pairs, dense graph | Floyd-Warshall | simple $\Theta(V^3)$ DP |
| Order tasks by dependency | DFS finish times (or Kahn) | DAG only |
| Is there a cycle? | DFS back edge | directed graphs |

**Commonly confused pairs.**

| Pair | Difference |
|---|---|
| Shortest-path tree vs MST | One minimises each root distance, the other the total edge weight; the triangle example shows they differ |
| Dijkstra vs Prim | Both use a heap and pick the cheapest candidate; Dijkstra's key is $d[u]+w$ (distance from the source), Prim's key is $w$ alone (edge weight) |
| Kruskal vs Prim | Forest of components with union-find vs a single growing tree with a heap |
| Ford-Fulkerson vs Edmonds-Karp | Any augmenting path vs a shortest (BFS) one; only the latter has a capacity-independent bound |
| Back vs cross edge | Back: target is a gray ancestor; cross: target is black in another subtree |
| Path and cut | A path carries flow; a cut caps it: max flow = min cut |

**Choosing a heap or an array.** For a dense graph ($E\approx V^2$), Dijkstra and Prim cost $O(V^2\log V)$ with a binary heap but $O(V^2)$ with a plain array, so the array wins; for sparse graphs ($E\approx V$) the heap gives $O(V\log V)$ against $O(V^2)$.

## 8. Real-World Applications and Case Studies

| Area | Algorithm | How it is used |
|---|---|---|
| Social networks | BFS | degrees of separation, friend suggestions within $k$ hops |
| Web crawling | BFS / DFS | discovering pages level by level, or following link chains |
| Build systems (make, package managers) | DFS topological sort | compile or install dependencies before dependents; a back edge reports a circular dependency |
| Route planning (GPS) | Dijkstra, A* (supplementary) | road networks with non-negative travel times |
| Network routing | Dijkstra (OSPF), Bellman-Ford (RIP) | link-state vs distance-vector protocols |
| Currency arbitrage | Bellman-Ford | take logarithms of exchange rates: a negative cycle is a profit loop |
| Network design | Kruskal / Prim | least-cost cabling, clustering (cut the heaviest MST edges) |
| Matching, scheduling | max flow | assigning jobs to workers with unit capacities (Section 5.5 finds 3) |
| Image segmentation | min cut | separate foreground and background pixels |

**Case study: build order.** A project has packages $a\to b$, $a\to c$, $b\to d$, $c\to d$, $d\to e$ (an arrow means "must be built before"). A DFS topological sort gives a valid build sequence (Example 3), and if someone adds $e\to a$ the DFS meets a back edge and the build tool reports the circular dependency. Total cost $O(V+E)$ for the whole project.

**Case study: link-state routing.** Each router learns the full network graph and runs Dijkstra from itself; the resulting shortest-path tree gives the next hop for every destination. Weights are non-negative costs, which is exactly Dijkstra's requirement.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Using BFS for a *weighted* graph. BFS minimises the number of edges, not total weight. A path with two edges of weight 10 beats a path with five edges of weight 1 for BFS but not for the cost. Use Dijkstra when weights differ.

> **Watch Out:** Running Dijkstra with negative edges. Once a vertex is extracted its distance is treated as final. In the example $a\to b$ (2), $a\to c$ (3), $c\to b$ ($-2$) Dijkstra reports 2 for $b$ while the true value is 1. Even one negative edge breaks the proof; "adding a constant to every weight" does not fix it, because paths with more edges get penalised more.

> **Watch Out:** Reading the Bellman-Ford output when a negative cycle is reachable. The distances are then meaningless (they can decrease forever). Always run the extra detection pass and report the cycle instead of the numbers.

> **Watch Out:** Confusing a minimum spanning tree with a shortest-path tree. An MST can make a pair of vertices very far apart (triangle $ab3,bc3,ac4$: the MST path from $a$ to $c$ costs 6 against the edge of 4).

> **Watch Out:** Forgetting the backward residual edges in max flow. Saturated forward edges can leave a flow that cannot be augmented although it is not maximum; the backward edge $(v,u)$ with capacity $f(u,v)$ is what undoes a bad earlier choice.

> **Watch Out:** Marking a vertex as visited when it is *dequeued* rather than when it is *enqueued* in BFS. The same vertex can then enter the queue several times, and the $O(V+E)$ bound is lost.

> **Watch Out:** Applying the undirected cycle test to directed graphs. In an undirected graph meeting a visited non-parent vertex means a cycle; in a directed graph a cross or forward edge to a black vertex is harmless: only an edge to a **gray** vertex (back edge) is a cycle.

## 10. Exam-Oriented Solved Problems

**Q1 (definition).** Define BFS and state its time complexity for lists and matrices. *Answer.* BFS explores vertices in order of increasing edge distance from a source using a FIFO queue and a visited marker. Each vertex is enqueued once and each adjacency list is scanned once: $O(V+E)$ with adjacency lists; with an adjacency matrix a row of $V$ entries is scanned per vertex, giving $O(V^2)$.

**Q2 (edge classification).** In a DFS of a directed graph, an edge $(u,v)$ is explored when $v$ is gray. What class is it, and what does it imply? *Answer.* A back edge ($v$ is an ancestor of $u$ on the current path). It closes a cycle, so the graph is not a DAG and has no topological ordering.

**Q3 (topological sort).** Give a topological order for $a\to b$, $a\to c$, $b\to d$, $c\to d$, $d\to e$ and justify it. *Answer.* $a,c,b,d,e$ by decreasing finish time (Example 3). For each edge the tail precedes the head: $a<b$, $a<c$, $b<d$, $c<d$, $d<e$ in this list.

**Q4 (Dijkstra by hand).** Edges $A\to B$ (4), $A\to C$ (1), $C\to B$ (2), $B\to D$ (1), $C\to D$ (5). Find distances from $A$ and the path to $D$. *Solution.* Extract $A$ (0): $B=4$, $C=1$. Extract $C$ (1): $B=\min(4,1+2)=3$, $D=1+5=6$. Extract $B$ (3): $D=\min(6,3+1)=4$. Extract $D$ (4). Distances $A0,C1,B3,D4$; path $A\to C\to B\to D$ ($1+2+1=4$).

**Q5 (why Dijkstra fails).** Explain with a counterexample why Dijkstra needs non-negative weights. *Answer.* With $a\to b$ (2), $a\to c$ (3), $c\to b$ ($-2$): $b$ (distance 2) is extracted before $c$ (3) and treated as final, but the path $a\to c\to b$ costs 1. The proof step "a longer prefix of a path never weighs less" fails with a negative edge.

**Q6 (Bellman-Ford).** How many rounds are needed, and how is a negative cycle detected? *Answer.* A shortest simple path has at most $V-1$ edges and each round fixes all paths one edge longer, so $V-1$ rounds suffice. A $V$-th round that still relaxes an edge proves a reachable negative cycle. Time $O(VE)$.

**Q7 (Kruskal).** Find the MST weight for $A$-$B$ 1, $B$-$C$ 2, $A$-$C$ 3, $C$-$D$ 4, $B$-$D$ 5. *Solution.* Sorted: $AB1$ add, $BC2$ add, $AC3$ skip (cycle), $CD4$ add (3 edges $=V-1$), $BD5$ not needed. Weight $1+2+4=7$.

**Q8 (max flow).** Network $s\to a$ (3), $s\to b$ (2), $a\to b$ (1), $a\to t$ (2), $b\to t$ (3). Find the maximum flow and a minimum cut. *Solution.* Augment $s,a,t$ by 2; $s,b,t$ by 2; $s,a,b,t$ by 1 (residual $s\to a$ has $3-2=1$, $a\to b$ 1, $b\to t$ $3-2=1$). Total $2+2+1=5$. No path remains: $s\to a$ and $s\to b$ are both saturated. The cut $S=\{s\}$ has capacity $3+2=5$, equal to the flow, so it is a minimum cut and the flow is maximum.

**Q9 (proof).** Prove that the unique heaviest edge of a cycle is not in any MST. *Proof.* Suppose an MST $T$ contains the heaviest edge $e$ of cycle $C$. Removing $e$ splits $T$ into two components; the rest of $C$ is a path joining the two ends of $e$, so some edge $e'\ne e$ of $C$ crosses between the components. $T-e+e'$ is a spanning tree of weight $w(T)-w(e)+w(e')<w(T)$ since $w(e')<w(e)$, contradicting minimality.

**Q10 (complexity choice).** For a dense graph with $E=\Theta(V^2)$, which Dijkstra implementation is better? *Answer.* The array version, $O(V^2)$, beats the binary-heap version $O((V+E)\log V)=O(V^2\log V)$. For a sparse graph with $E=O(V)$ the heap gives $O(V\log V)$.

## 11. Independent Practice Questions

1. Run BFS and DFS (visiting neighbours in alphabetical order) on the undirected graph with edges $a$-$b$, $a$-$c$, $b$-$d$, $c$-$d$, $d$-$e$ from source $a$. Give the BFS visit order and levels and the DFS discovery and finish times, and classify the non-tree edge.
2. Prove that a directed graph is a DAG if and only if a DFS of it produces no back edge, and explain how decreasing finish time then yields a topological order.
3. Using Dijkstra's algorithm on the directed graph $s\to a$ (7), $s\to b$ (2), $b\to a$ (3), $a\to c$ (1), $b\to c$ (8), $c\to d$ (2), find the shortest distances from $s$ and a table of estimates after each extraction. Then explain which step of the correctness proof fails if the edge $b\to a$ were given weight $-6$.
4. Apply Kruskal's algorithm (with a disjoint-set structure, showing the set partition after each step) and then Prim's algorithm from vertex $A$ to the graph $AB3,AC1,BC7,BD5,CD2,CE8,DE4$; compare the two trees and their total weight, and state the time complexity of each.
5. For the flow network $s\to a$ (10), $s\to b$ (5), $a\to b$ (15), $a\to t$ (5), $b\to t$ (10), find a maximum flow using Edmonds-Karp, listing each augmenting path with its bottleneck, and exhibit a minimum cut whose capacity equals the flow value.

## 12. Quick Revision Sheet

**Definitions.**

- **BFS:** queue; level = fewest edges; tree of parents; $O(V+E)$ lists, $O(V^2)$ matrix.
- **DFS:** stack/recursion; colours white/gray/black; $d[u]<f[u]$; parenthesis theorem; $O(V+E)$.
- **Edge classes (directed):** tree (target white), back (gray), forward (black, later discovered), cross (black, earlier discovered). Cycle $\iff$ back edge.
- **Topological order:** decreasing DFS finish time, DAG only.
- **Relaxation:** if $d[u]+w(u,v)<d[v]$ then $d[v]\leftarrow d[u]+w(u,v)$ ($d$ = current estimate, $w$ = edge weight).
- **MST:** spanning tree ($V-1$ edges, acyclic, connected) of minimum total weight.
- **Flow:** $0\le f\le c$ on edges; inflow = outflow at inner vertices; value $|f|$ = net outflow of $s$.

**Algorithm summary.**

| Algorithm | Key idea | Time | Condition |
|---|---|---|---|
| BFS | queue, level order | $O(V+E)$ | unweighted shortest path |
| DFS | go deep, backtrack | $O(V+E)$ | cycles, topological order, components |
| Dijkstra | extract min $d$, relax | $O((V+E)\log V)$ | $w\ge0$ |
| Bellman-Ford | relax all edges $V-1$ times | $O(VE)$ | negative edges ok; detects negative cycle |
| Floyd-Warshall | $D^{(k)}=\min(D^{(k-1)}_{ij},D^{(k-1)}_{ik}+D^{(k-1)}_{kj})$ | $\Theta(V^3)$ | all pairs (supplementary) |
| Kruskal | sort edges, union-find | $O(E\log V)$ | add edge iff it joins two components |
| Prim | grow tree by cheapest crossing edge | $O(E\log V)$ | heap; $O(V^2)$ array |
| Edmonds-Karp | BFS augmenting paths | $O(VE^2)$ | $\le VE/2$ augmentations |

**Theorems and traps.**

- Cut property: lightest edge across a cut is in some MST. Cycle property: unique heaviest cycle edge is in no MST.
- Max-flow min-cut: $\max|f|=\min c(S,T)$; no augmenting path in $G_f$ $\iff$ $f$ maximum.
- DSU: path compression + union by rank gives $O(\alpha(V))$ amortised per operation.
- Traps: BFS on weights, Dijkstra on negative edges, ignoring negative cycles, MST $\ne$ shortest-path tree, forgetting backward residual edges, marking BFS visited at dequeue.

## 13. Further Reading and Knowledge Connections

**Connections.** BFS and DFS use the queue and stack of Topic 1; heaps from Topic 3 power Dijkstra and Prim; Dijkstra and Kruskal are greedy algorithms whose correctness follows the exchange-argument pattern of Topic 4; Bellman-Ford and Floyd-Warshall are dynamic programming over path length or intermediate vertices; the running times use the analysis tools of Topic 2. Flow and cuts lead to linear programming duality and to matching algorithms (supplementary).

**Established references.**

- Cormen, Leiserson, Rivest, Stein, *Introduction to Algorithms* (CLRS): Chapters on elementary graph algorithms, minimum spanning trees, single-source and all-pairs shortest paths, maximum flow (the example graphs here follow its standard examples).
- Kleinberg and Tardos, *Algorithm Design*: network flow and its applications.
- Sedgewick and Wayne, *Algorithms*: practical graph processing.
- *(Supplementary, optional advanced):* strongly connected components (Kosaraju, Tarjan), A* search, Johnson's all-pairs algorithm, Dinic's and push-relabel max-flow algorithms, Fibonacci heaps.
