# Practical Implementation and Lab Scope

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** An algorithm you cannot run, test and measure is only a hypothesis. The lab turns every idea of Topics 1 to 7 into working code and then *tries to break it*: with empty inputs, duplicates, disconnected graphs and negative cycles, and by comparing it against a trusted answer. A lab-quality implementation comes with five companions: a precise input/output contract, pseudocode, tests, a list of edge cases, and a short argument for why it is correct and how fast it is.

**The problem it addresses.** Examinations ask for algorithms on paper, but the curriculum also requires **implementation** of all the earlier topics. Typical lab failures are not "the idea is wrong" but off-by-one errors, unhandled empty inputs, forgetting a visited set, using Dijkstra on negative weights, or not noticing that a recursive solution is exponential. This topic gives a repeatable method plus a reference implementation of each required algorithm.

**Required implementations (breakdown scope).**

| Group | Algorithms |
|---|---|
| A. Data structures | linked list, stack, queue, binary search tree, heap, hash table |
| B. Sorting and searching | insertion, merge, quick, heap, counting sort; binary search; quickselect |
| C. Design paradigms | recursion, divide and conquer, greedy, dynamic programming, backtracking, branch and bound |
| D. Graph algorithms | BFS, DFS/topological sort, Dijkstra, Bellman-Ford, Kruskal, Prim, network flow |
| E. Advanced | string matching, FFT/DFT demonstration, randomized and approximation examples |

**For every implementation** this note states: input format, output format, pseudocode, test cases, edge cases, complexity, and a short correctness explanation (the checklist in the curriculum).

**Prerequisites.** All previous topics of this subject (1 to 7) and basic Python (functions, lists, dictionaries, classes, `assert`). Topics 1 to 7 hold the theory and proofs; this topic keeps the correctness arguments short and points back to them.

**Language and conventions.** Python 3, standard library only, code lines at most 68 characters. The programs validate themselves with `assert`, so a clean run printing the summary lines means every test passed.

```mermaid
flowchart LR
  S["1 Specify<br/>input, output, constraints"] --> P["2 Pseudocode<br/>and invariant"]
  P --> C["3 Code"]
  C --> T["4 Test<br/>normal, edge, oracle"]
  T --> M["5 Measure<br/>operation counts"]
  M --> R["6 Explain<br/>correctness + complexity"]
  T -->|"failure"| C
```

*Reading the diagram.* The lab cycle: write the contract and pseudocode before coding, loop between code and tests until all pass, then measure the running time empirically and write the correctness and complexity explanation.

## 2. Fundamental Concepts and Definitions

### 2.1 Specification: the input/output contract

**Definition.** A **specification** states the **input format** (types, ranges, representation: for graphs an adjacency list or an edge list), the **output format** (what is returned, in what order, what is returned when no answer exists), and the **preconditions** (e.g. "weights non-negative", "array sorted"). Behaviour outside the preconditions is undefined unless the code validates it.

**Intuition.** The contract is what a test can check. Without it "the code works" has no meaning.

**Purpose.** Most bugs in algorithm code are *mismatches of contract*: a function returning `-1` for "absent" while the caller expects an exception; a graph given as edge list to a function expecting adjacency lists.

**Working.** For each implementation fix: (1) input representation; (2) output representation including the "no answer" case; (3) preconditions; (4) whether the input may be modified (here the functions copy their input or document in-place behaviour).

| Choice | Typical conventions used in the lab |
|---|---|
| Graph input | adjacency dictionary `{u: [v, ...]}` or `{u: [(v, w), ...]}`; edge list `[(u, v, w)]` for Bellman-Ford and Kruskal |
| Unreachable vertex | absent from the result dictionary (BFS, Dijkstra) or `inf` (Bellman-Ford) |
| Not found | `-1` for binary search; `None` for "negative cycle" or "graph has a cycle" |
| Empty input | defined result, not an exception, for sort, search and traversal |
| Invalid operation | explicit exception (`IndexError` on pop from empty heap, `OverflowError` on full queue) |

### 2.2 Pseudocode

**Definition.** Pseudocode is a language-neutral description of the steps, with the control structure of a program but without syntax details. **Purpose:** it separates the *idea* from the *language*, so correctness and complexity can be argued about before debugging. **Conventions used here:** indentation shows blocks, `<-` is assignment, arrays are 0-indexed, `for i <- a to b` is inclusive, and the name of a loop invariant is given where it matters.

### 2.3 Test design

**Definition.** A **test case** is an input with an expected output. A **test suite** should cover the categories below.

| Category | What it checks | Examples |
|---|---|---|
| Typical | the main path | the textbook example of the lecture |
| **Boundary / edge** | smallest and largest legal inputs | empty list, single element, $n=1$, target at first or last position |
| **Degenerate structure** | unusual shapes | all-equal elements, sorted and reverse-sorted input, a path-shaped tree, a complete graph, a graph with no edges |
| **Absent answer** | "does not exist" | key not in array, unreachable vertex, disconnected graph, no augmenting path |
| **Precondition limit** | where the algorithm's assumptions end | negative edge for Dijkstra, negative cycle for Bellman-Ford |
| **Oracle (cross-check)** | agreement with an independent trusted method | compare with `sorted()`, brute force, Python slicing, a second algorithm |
| **Randomised** | many unpredictable inputs | 200 random lists compared with the oracle |
| **Invariant / property** | a property that must always hold | output is sorted and a permutation of the input; flow conservation; cover touches every edge |

**Intuition.** A *normal* test shows the code works once; *edge* and *oracle* tests find the bugs. An **oracle** is any slower but obviously correct implementation (for sorting: `sorted`; for max flow on tiny graphs: brute-force cut enumeration).

```mermaid
flowchart TD
  T["Test suite"] --> N["Typical examples"]
  T --> E["Edge cases<br/>empty, single, duplicates"]
  T --> D["Degenerate shapes<br/>sorted, chain, disconnected"]
  T --> A["Absent answers<br/>not found, unreachable"]
  T --> O["Oracle cross-checks<br/>random inputs"]
  T --> L["Precondition limits<br/>negative edge, negative cycle"]
```

*Reading the diagram.* Six families of tests; the program of Section 5 uses each of them.

### 2.4 Correctness explanations: invariants

**Definition.** A **loop invariant** is a statement that is true before the loop, stays true after each iteration, and, together with the exit condition, yields the postcondition. A short correctness argument names the invariant and checks three things: **initialisation**, **maintenance**, **termination**.

| Algorithm | Invariant (informal) |
|---|---|
| Insertion sort | after $i$ iterations the first $i$ elements are the sorted version of the original first $i$ |
| Binary search / `lower_bound` | the answer index always lies in $[lo,hi]$; everything left of $lo$ is $<x$, everything from $hi$ on is $\ge x$ |
| Heap `push`/`pop` | the heap-order property holds for every parent-child pair outside the one position being repaired |
| Merge | `out` holds the smallest $i+j$ elements of $L\cup R$ in order |
| BFS | when a vertex is dequeued its `dist` is final; the queue holds vertices of two consecutive levels |
| Dijkstra | each extracted vertex has its final shortest distance (needs $w\ge0$) |
| Kruskal | the chosen edges form a forest contained in some MST |
| Ford-Fulkerson / Edmonds-Karp | the flow is always feasible; it is maximum when no residual path remains |
| DP | $dp[i][j]$ equals the optimum of the subproblem defined by $i,j$ (verified by the recurrence) |
| KMP | $k$ is the length of the longest prefix of $P$ that is a suffix of the text read so far |

### 2.5 Empirical complexity

**Definition.** **Empirical complexity analysis** counts a chosen basic operation (comparisons, relaxations) for growing input sizes and checks the growth against theory. **Method (doubling experiment):** run at $n,2n,4n,\dots$ and look at the ratio $r=\text{ops}(2n)/\text{ops}(n)$.

| Growth | $r$ when $n$ doubles |
|---|---|
| $\Theta(n)$ | $\approx2$ |
| $\Theta(n\log n)$ | slightly above 2 (e.g. 2.2) |
| $\Theta(n^2)$ | $\approx4$ |
| $\Theta(n^3)$ | $\approx8$ |
| $\Theta(2^n)$ | grows without bound ($r=2^n$) |

```mermaid
flowchart TD
  R["measure ops at n, 2n, 4n, ..."] --> Q{"ratio r = ops(2n)/ops(n)"}
  Q -->|"about 2"| L["Theta(n)"]
  Q -->|"slightly above 2"| NL["Theta(n log n)"]
  Q -->|"about 4"| Q2["Theta(n^2)"]
  Q -->|"about 8"| C3["Theta(n^3)"]
  Q -->|"keeps growing"| EX["exponential"]
```

*Reading the diagram.* Compute the ratio for each doubling and read off the growth class; a ratio that drifts downwards towards 2 (2.26, 2.23, 2.20) is the $n\log n$ pattern.

**Why counts, not seconds.** Operation counts are exact and reproducible; wall-clock time includes the interpreter, caches and machine load. Counting is done by wrapping values in an object whose comparison operators increment a counter (Section 5.6). In general $r\approx2^k$ for $\Theta(n^k)$, because $(2n)^k/n^k=2^k$.

### 2.6 Choosing representations

| Need | Representation | Why |
|---|---|---|
| Sparse graph traversal | adjacency lists | $O(V+E)$; matrix would cost $O(V^2)$ |
| Dense graph, edge lookup | matrix | $O(1)$ edge test |
| Kruskal | edge list sorted by weight | scans edges in order |
| Priority queue | binary heap (`heapq`) | $O(\log n)$ push and pop |
| "Have I seen this?" | `set` / dictionary | $O(1)$ expected |
| FIFO | `collections.deque` | `list.pop(0)` is $O(n)$ |

## 3. Detailed Theory and Working Mechanisms

This section gives, for each implementation of Section 5: its contract (input, output), pseudocode, the edge cases the tests cover, complexity, and a short correctness explanation. Proofs are in the topic cited.

```mermaid
flowchart LR
  A["Group A<br/>data structures"] --> T1["Topic 1"]
  B["Group B<br/>sorting, searching"] --> T3["Topic 3"]
  C["Group C<br/>paradigms"] --> T4["Topic 4"]
  D["Group D<br/>graphs, flow"] --> T5["Topic 5"]
  E["Group E<br/>strings, FFT, approx, random"] --> T7["Topic 7"]
  T1 --> L["Lab programs 5.1 to 5.6"]
  T3 --> L
  T4 --> L
  T5 --> L
  T7 --> L
```

*Reading the diagram.* Each lab group implements the algorithms of one earlier topic; the theory and proofs are in the topic notes, the code and tests are in the programs of Section 5.

### 3.1 Group A: data structures (program 5.1; theory in Topic 1)

| Structure / operation | Input | Output | Time | Edge cases tested |
|---|---|---|---|---|
| Linked list `push_front`, `delete(v)`, `reverse` | value | list contents via `to_list` | $O(1)$, $O(n)$, $O(n)$ | delete absent value, delete head, reverse empty list |
| Stack: `balanced(s)` | string of brackets | `True`/`False` | $O(n)$ | empty string, only a closer, unclosed opener, mismatched pair |
| Circular queue `enqueue`/`dequeue` | value | value or exception | $O(1)$ | wrap-around, full queue, empty queue |
| BST `insert`, `contains`, `inorder`, `height` | key | sorted keys, bool, int | $O(h)$ | duplicates ignored, sorted input gives a chain ($h=n$) |
| Min-heap `push`, `pop` | value | smallest value | $O(\log n)$ | duplicates, pop from empty (error) |
| Hash table `put`, `get` | key, value | value or default | $O(1)$ expected, amortised | overwrite, missing key with default, resize |

```text
BALANCED(s):                      ENQUEUE(q, v):
  st <- empty stack                 if size = cap: error "full"
  for ch in s:                      a[(head+size) mod cap] <- v
    if ch is opener: push ch        size <- size + 1
    else if ch is closer:         DEQUEUE(q):
      if st empty or                  if size = 0: error "empty"
         pop(st) != match(ch):        v <- a[head]
        return false                  head <- (head+1) mod cap
  return st is empty                  size <- size - 1; return v

HEAP-PUSH(x): append x; i <- last index
  while i > 0 and parent(i) > a[i]: swap with parent; i <- parent(i)
HEAP-POP(): top <- a[0]; move last element to a[0]
  sift down: swap with the smaller child while a child is smaller
BST-INSERT(n, k): if n nil: new node; if k<n.key go left;
  if k>n.key go right; else ignore (duplicate)
```

**Correctness (short).** *Stack:* the top of the stack is always the most recent unmatched opener, so a closer must match it; the string is balanced iff nothing is left over. *Queue:* indices are taken modulo `cap`, so after the array end the next element goes to index 0; `size` distinguishes full from empty (head $=$ tail is ambiguous otherwise). *Heap:* each repair step swaps only with a parent or smaller child, which restores heap order locally and moves the defect one level, so $\le\lfloor\log_2n\rfloor$ steps. *BST:* an in-order traversal visits keys in increasing order by the search-tree property. *Hash table:* a key always hashes to the same bucket, so lookup scans one chain; doubling the table when load factor exceeds 1 keeps chains short, and the total cost of resizes is $O(n)$ over $n$ insertions (amortised $O(1)$).

### 3.2 Group B: sorting and searching (program 5.2; theory in Topic 3)

| Implementation | Input | Output | Time | Space | Stable | Edge cases tested |
|---|---|---|---|---|---|---|
| `insertion_sort` | list | new sorted list | $O(n^2)$, best $O(n)$ | $O(n)$ copy | yes | empty, single, sorted, reverse |
| `merge_sort(a, key)` | list | new sorted list | $O(n\log n)$ | $O(n)$ | yes | duplicates, stability check |
| `quick_sort` | list | new sorted list | expected $O(n\log n)$ | $O(n)$ here | no | all equal (three-way partition), reverse |
| `heap_sort` | list | new sorted list | $O(n\log n)$ | $O(1)$ extra in place | no | empty, duplicates |
| `counting_sort(a, k)` | ints in $[0,k)$ | sorted list | $O(n+k)$ | $O(n+k)$ | yes | duplicates, $\min=0$ |
| `lower_bound(a, x)` | sorted list, key | first index with $a[i]\ge x$ | $O(\log n)$ | $O(1)$ | | $x$ below all, above all, duplicates |
| `binary_search(a, x)` | sorted list, key | index or $-1$ | $O(\log n)$ | $O(1)$ | | empty list, absent key |
| `quickselect(a, k)` | list, $1\le k\le n$ | $k$-th smallest | expected $O(n)$ | $O(n)$ | | first, middle and last rank |

```text
INSERTION-SORT(A): for i <- 1 to n-1:
    x <- A[i]; j <- i-1
    while j >= 0 and A[j] > x: A[j+1] <- A[j]; j <- j-1
    A[j+1] <- x
MERGE(L, R): while both non-empty: take the smaller front
    (take from L when equal -> stable); append the remainder
QUICK-SORT(A): if |A|<=1 return A; pick random pivot p
    return QS(items < p) + (items = p) + QS(items > p)
HEAP-SORT(A): build max-heap; for end <- n-1 downto 1:
    swap A[0], A[end]; sift A[0] down within A[0..end-1]
COUNTING-SORT(A, k): cnt[x]++ ; prefix-sum cnt;
    for x in A from the END: cnt[x]--; out[cnt[x]] <- x
LOWER-BOUND(A, x): lo <- 0; hi <- n
    while lo < hi: mid <- (lo+hi)/2
        if A[mid] < x: lo <- mid+1 else hi <- mid
    return lo
QUICKSELECT(A, k): pick random pivot p; L=items<p; E=items=p
    if k <= |L| recurse on L; if k <= |L|+|E| return p
    else recurse on items>p with k - |L| - |E|
```

**Correctness (short).** *Insertion sort:* invariant "prefix sorted" (initially one element; each pass inserts into place). *Merge sort:* induction on size; merge correctness by the invariant that `out` holds the smallest elements in order; taking from the left on ties preserves stability. *Quick sort:* the three-way partition places all elements $<p$ before and $>p$ after the block of elements equal to $p$, so the pivot block is in final position; recursion sorts the rest. *Heap sort:* after building, the root is the maximum; swapping it to the end fixes one element in final place, and sifting restores the heap. *Counting sort:* the prefix sums give the final index range of each key; scanning from the end places equal keys in input order (stable). *`lower_bound`:* invariant: all indices $<lo$ hold values $<x$ and all $\ge hi$ hold values $\ge x$; at exit $lo=hi$ is the boundary. *Quickselect:* the rank of the pivot decides which side holds the $k$-th element.

### 3.3 Group C: design paradigms (program 5.3; theory in Topics 2 and 4)

| Implementation | Paradigm | Input | Output | Time | Edge cases tested |
|---|---|---|---|---|---|
| `fast_pow(b, e)` | recursion | base, exponent $\ge0$ | $b^e$ | $O(\log e)$ | $e=0$ |
| `hanoi(n)` | recursion | disks | list of moves | $2^n-1$ moves | $n=1$ |
| `max_subarray(a)` | divide and conquer | non-empty list | max slice sum | $O(n\log n)$ | all negative, single element |
| `activity_selection(acts)` | greedy | `(start, finish)` pairs | chosen list | $O(n\log n)$ | empty, touching intervals ($s=$ end allowed) |
| `fractional_knapsack(items, cap)` | greedy | `(value, weight)` | best value (float) | $O(n\log n)$ | capacity smaller than first item |
| `lcs(x, y)` | DP | two strings | length | $O(nm)$ | empty string |
| `knapsack01(items, cap)` | DP | items, integer capacity | best value | $O(nW)$ | capacity below every weight |
| `edit_distance(s, t)` | DP | two strings | distance | $O(nm)$ | empty strings, identical strings |
| `n_queens(n)` | backtracking | board size | number of solutions | exponential, pruned | $n=1,4,6,8$ |
| `subset_sum_bt(nums, T)` | backtracking | list, target | `True`/`False` | $O(2^n)$ worst | empty list, target 0 |
| `knapsack_bb(items, cap)` | branch and bound | items, capacity | (best value, nodes expanded) | exponential worst, usually far less | compared with the DP |

```text
FAST-POW(b, e): if e = 0 return 1
    h <- FAST-POW(b, e div 2); return h*h*(b if e odd else 1)
HANOI(n, a, b, c): if n>0: HANOI(n-1, a, c, b); move a->c;
    HANOI(n-1, b, a, c)
MAX-SUBARRAY(lo, hi): if lo = hi return A[lo]
    mid <- (lo+hi)/2; best crossing = (best sum ending at mid)
       + (best sum starting at mid+1)
    return max(left half, right half, crossing)
ACTIVITY-SELECTION: sort by finish; keep an activity if its start
    >= finish of the last chosen
LCS: dp[i][j] <- dp[i-1][j-1]+1 if x[i]=y[j]
                  else max(dp[i-1][j], dp[i][j-1])
KNAPSACK-01: for each item (v,w): for c <- W downto w:
    best[c] <- max(best[c], best[c-w] + v)
EDIT: dp[i][j] <- min(dp[i-1][j]+1, dp[i][j-1]+1,
                      dp[i-1][j-1] + [s_i != t_j])
N-QUEENS(r): if r = n: count++ ; for each column c:
    if column c and diagonals (r-c),(r+c) are free:
        place; recurse; undo
B&B: priority queue ordered by upper bound (fractional relaxation);
    pop best node; discard if bound <= best known; branch take/skip
```

**Correctness (short).** *Fast power:* $b^e=(b^{\lfloor e/2\rfloor})^2\cdot b^{e\bmod2}$. *Hanoi:* move $n-1$ disks aside, the largest disk once, then $n-1$ back: $T(n)=2T(n-1)+1=2^n-1$. *Max subarray:* an optimal slice lies in the left half, the right half, or crosses the midpoint; the crossing case is a best left extension plus a best right extension. *Activity selection:* the earliest-finishing activity can replace the first activity of any optimal schedule (exchange argument). *Fractional knapsack:* taking the best value-per-weight first is optimal because items are divisible. *DP:* optimal substructure and overlapping subproblems; the recurrences are proved in Topic 4. *0/1 knapsack:* iterating capacity downwards prevents using an item twice. *Backtracking:* explores all partial solutions, cutting a branch only when a constraint is already violated (never cuts a valid solution). *Branch and bound:* the fractional relaxation is an **upper** bound, so pruning when bound $\le$ best never discards a better solution (tested against the DP optimum).

### 3.4 Group D: graph algorithms (program 5.4; theory in Topic 5)

| Implementation | Input | Output | Time | Edge cases tested |
|---|---|---|---|---|
| `bfs(adj, s)` | adjacency dict, source | `{vertex: edges from s}` | $O(V+E)$ | isolated source, unreachable vertex absent |
| `topo_sort(adj)` | adjacency dict of a directed graph | vertex order or `None` | $O(V+E)$ | 2-cycle returns `None` |
| `dijkstra(adj, s)` | `{u: [(v, w)]}`, $w\ge0$ | `{vertex: distance}` | $O((V+E)\log V)$ | source only, stale heap entries |
| `bellman_ford(nodes, edges, s)` | vertex list, `(u,v,w)` list | distances or `None` | $O(VE)$ | negative edges, negative cycle |
| `kruskal(n, edges)` | $n$, `(w,u,v)` list | (weight, tree edges) | $O(E\log E)$ | disconnected graph gives a forest |
| `prim(adj, root)` | undirected adjacency dict | (weight, vertices reached) | $O(E\log V)$ | agrees with Kruskal |
| `max_flow(cap, s, t)` | `{u: {v: capacity}}` | flow value | $O(VE^2)$ | zero capacity, sink unreachable |

```text
BFS(s): dist[s] <- 0; enqueue s
    while queue: u <- dequeue; for v in adj[u]:
        if v unvisited: dist[v] <- dist[u]+1; enqueue v
TOPO(G): DFS; a gray neighbour = back edge -> report cycle;
    push vertex on finish; answer = reverse finish order
DIJKSTRA(s): d[s] <- 0; heap <- {(0,s)}
    while heap: (du,u) <- pop-min; skip if du > d[u]
        for (v,w): if du+w < d[v]: d[v] <- du+w; push
BELLMAN-FORD: repeat V-1 times: relax every edge;
    one more pass: any relaxation => negative cycle
KRUSKAL: sort edges; for each (u,v): if FIND(u) != FIND(v):
    UNION; add edge
PRIM(r): heap <- {(0,r)}; pop min; skip if in tree;
    add its weight; push edges to vertices outside the tree
EDMONDS-KARP: while BFS finds an s-t path in the residual graph:
    b <- min residual on the path; push b (reverse edges += b)
```

**Correctness (short).** *BFS:* first discovery happens from the shallowest vertex, so distances are minimal. *Topological sort:* a gray neighbour means a back edge, i.e. a cycle; in a DAG every edge $u\to v$ has $f[v]<f[u]$, so reversed finish order is topological. *Dijkstra:* extracted distances are final when $w\ge0$; skipping `du > d[u]` discards outdated copies. *Bellman-Ford:* after $i$ passes all shortest paths of at most $i$ edges are exact. *Kruskal and Prim:* each step adds the lightest edge crossing some cut (cut property). *Max flow:* augmenting along residual paths keeps the flow feasible; no residual path means a cut of equal capacity (max-flow min-cut).

### 3.5 Group E: advanced (program 5.5; theory in Topic 7)

| Implementation | Input | Output | Time | Edge cases tested |
|---|---|---|---|---|
| `failure(P)` | pattern | prefix function list | $O(m)$ | `ababaca` |
| `kmp(T, P)` | text, pattern | list of shifts | $O(n+m)$ | overlapping matches, pattern longer than text, empty text, empty pattern |
| `rabin_karp(T, P)` | text, pattern | list of shifts | expected $O(n+m)$ | verified hits, cross-checked with KMP and slicing on 300 random strings |
| `fft` / `poly_mul(p, q)` | coefficient lists | product coefficients | $O(n\log n)$ | scalars, unequal lengths, 50 random pairs vs schoolbook |
| `vc_approx(edges)` | edge list | cover set | $O(V+E)$ | cover valid, size $\le2\,\mathrm{OPT}$ |
| `rand_quicksort(a, rnd)` | list, random source | sorted list | expected $O(n\log n)$ | duplicates, empty |
| `freivalds(A, B, C, k, rnd)` | three $n\times n$ matrices | `True`/`False` | $O(kn^2)$ | correct product never rejected; wrong one rejected with probability $\ge1-2^{-k}$ |

```text
FAILURE(P): pi[0] <- 0; k <- 0
    for i <- 1 to m-1: while k>0 and P[i]!=P[k]: k <- pi[k-1]
        if P[i]=P[k]: k++ ; pi[i] <- k
KMP(T,P): k <- 0; for each text char c:
    while k>0 and c != P[k]: k <- pi[k-1]
    if c = P[k]: k++ ; if k = m: report; k <- pi[k-1]
RABIN-KARP: hash pattern and first window; for each shift:
    if hashes equal AND characters equal: report
    roll: t <- (d*(t - T[s]*h) + T[s+m]) mod q
FFT(a): if n=1 return a; y_even, y_odd <- FFT of halves
    for k < n/2: y[k] <- e[k] + w^k o[k]
                 y[k+n/2] <- e[k] - w^k o[k]
POLY-MUL: pad to power of 2; FFT both; multiply pointwise;
    inverse FFT (conjugate root, divide by n); round
FREIVALDS: repeat k times: r <- random 0/1 vector;
    if A(Br) != Cr: return false ;  return true
```

**Correctness (short).** *KMP:* invariant "$k$ = longest prefix of $P$ that is a suffix of the text read so far" (Topic 7, 4.1). *Rabin-Karp:* equal strings always have equal hashes and each hit is verified, so no match is missed or invented. *FFT product:* evaluation at roots of unity, pointwise multiplication, interpolation by the inverse transform (Topic 7, 4.3 and 4.4). *Vertex cover:* the output touches every edge and $|C|=2|M|\le2\,\mathrm{OPT}$. *Randomized sort:* correct for every pivot choice; only the running time is random. *Freivalds:* if $AB=C$ both sides always agree; otherwise one random vector exposes the difference with probability at least $\frac12$.

## 4. Mathematical Foundations and Derivations

### 4.1 Why the doubling ratio reveals the exponent

If the work is $f(n)=cn^k$ then $f(2n)/f(n)=\dfrac{c(2n)^k}{cn^k}=2^k$, independent of $c$. Hence a ratio near 4 means $k=2$ and near 8 means $k=3$. For $f(n)=cn\log_2n$: $\dfrac{f(2n)}{f(n)}=\dfrac{2n(\log_2n+1)}{n\log_2n}=2\Big(1+\dfrac1{\log_2n}\Big)$, slightly above 2, approaching 2 as $n$ grows ($n=1000$: $\log_2n\approx10$, ratio about $2.2$).

### 4.2 Expected comparison counts to compare with the experiment

Insertion sort on random input makes about $\dfrac{n^2}4$ comparisons on average (each of the $\binom n2$ pairs is an inversion with probability $\frac12$, and each inversion costs one comparison, plus at most one extra comparison per element): for $n=1000$ this is about 250,000 (the experiment gives 258,029). Merge sort makes between $\frac12n\log_2n$ and $n\log_2n-n+1$ comparisons: for $n=1000$ the upper bound is $9966-1000+1\approx8967$ (experiment 8,721).

### 4.3 Amortised cost of the hash-table resize

Resizing at load factor 1 and doubling the table copies at most $1+2+4+\dots+n/2<n$ elements across all resizes during $n$ insertions, so the total resize cost is $O(n)$ and the amortised cost per insertion is $O(1)$ (plus $O(1)$ expected for the chain scan with a good hash function).

### 4.4 Validity of oracle testing

A test that compares a fast algorithm $f$ with an oracle $g$ on $N$ random inputs cannot *prove* $f=g$ (the input space is infinite), but it detects any bug that affects a fraction $p$ of inputs with probability $1-(1-p)^N$. For $N=200$ and $p=0.02$ this is $1-0.98^{200}\approx0.98$. Bugs on rare inputs (empty list, all equal) are therefore tested *explicitly* as edge cases rather than left to chance.

### 4.5 Correctness argument template

```mermaid
flowchart LR
  I["state invariant"] --> N["initialisation"]
  N --> M["maintenance"]
  M --> X["termination"]
  X --> P["invariant + exit condition<br/>= postcondition"]
  P --> C["count dominant operation<br/>= complexity"]
```

*Reading the diagram.* The five steps of a short correctness-and-complexity argument, in the order they are written.

1. **State** the invariant or the induction hypothesis.
2. **Initialisation:** it holds before the first iteration / for the base case.
3. **Maintenance:** one iteration / recursive step keeps it true (name the exact line that does so).
4. **Termination:** the loop ends because a quantity decreases (distance to the end, interval length) and, on exit, invariant plus exit condition give the required output.
5. **Complexity:** count the dominant operation, either by loop bounds or by a recurrence.

*Example (`lower_bound`).* Invariant: indices $<lo$ hold values $<x$; indices $\ge hi$ hold values $\ge x$. Initially $lo=0,hi=n$: both ranges are empty. If $a[mid]<x$, then all indices $\le mid$ hold values $<x$ (sorted), so $lo\leftarrow mid+1$ keeps the invariant; otherwise all indices $\ge mid$ hold values $\ge x$, so $hi\leftarrow mid$. The interval $hi-lo$ shrinks by at least half each step, so there are $\le\lceil\log_2(n+1)\rceil$ iterations; at exit $lo=hi$ is the first index with $a[i]\ge x$.

## 5. Executable Models (Python)

Each program is self-contained (standard library only) and validates itself with `assert` statements covering normal cases, edge cases and oracle cross-checks. A run that prints the summary lines has passed every test. Complexity of each function is in the tables of Section 3.

### 5.1 Group A: data structures

```python
class Node:
    def __init__(self, val, nxt=None):
        self.val, self.next = val, nxt

class LinkedList:
    def __init__(self):
        self.head = None
    def push_front(self, v):                    # O(1)
        self.head = Node(v, self.head)
    def delete(self, v):                        # O(n)
        prev, cur = None, self.head
        while cur and cur.val != v:
            prev, cur = cur, cur.next
        if cur is None:
            return False                        # value absent
        if prev:
            prev.next = cur.next
        else:
            self.head = cur.next
        return True
    def reverse(self):                          # O(n), in place
        prev, cur = None, self.head
        while cur:
            cur.next, prev, cur = prev, cur, cur.next
        self.head = prev
    def to_list(self):
        out, cur = [], self.head
        while cur:
            out.append(cur.val)
            cur = cur.next
        return out

def balanced(s):
    """Stack: are the brackets in s balanced?"""
    pair, st = {")": "(", "]": "[", "}": "{"}, []
    for ch in s:
        if ch in "([{":
            st.append(ch)
        elif ch in pair:
            if not st or st.pop() != pair[ch]:
                return False
    return not st

class CircularQueue:
    def __init__(self, cap):
        self.a, self.cap = [None] * cap, cap
        self.head = self.size = 0
    def enqueue(self, v):                       # O(1)
        if self.size == self.cap:
            raise OverflowError("queue full")
        self.a[(self.head + self.size) % self.cap] = v
        self.size += 1
    def dequeue(self):                          # O(1)
        if self.size == 0:
            raise IndexError("queue empty")
        v = self.a[self.head]
        self.head = (self.head + 1) % self.cap
        self.size -= 1
        return v

class BST:
    def __init__(self):
        self.root = None
    def insert(self, k):                        # O(h)
        def go(n):
            if n is None:
                return [k, None, None]
            if k < n[0]:
                n[1] = go(n[1])
            elif k > n[0]:
                n[2] = go(n[2])                 # duplicates ignored
            return n
        self.root = go(self.root)
    def contains(self, k):
        n = self.root
        while n and n[0] != k:
            n = n[1] if k < n[0] else n[2]
        return n is not None
    def inorder(self):
        def go(n):
            return go(n[1]) + [n[0]] + go(n[2]) if n else []
        return go(self.root)
    def height(self):
        def go(n):
            return 0 if n is None else 1 + max(go(n[1]), go(n[2]))
        return go(self.root)

class MinHeap:
    def __init__(self):
        self.a = []
    def push(self, x):                          # O(log n)
        a = self.a
        a.append(x)
        i = len(a) - 1
        while i and a[(i - 1) // 2] > a[i]:
            a[(i - 1) // 2], a[i] = a[i], a[(i - 1) // 2]
            i = (i - 1) // 2
    def pop(self):                              # O(log n)
        a = self.a
        if not a:
            raise IndexError("heap empty")
        top, last = a[0], a.pop()
        if a:
            a[0], i = last, 0
            while True:
                c = 2 * i + 1
                if c + 1 < len(a) and a[c + 1] < a[c]:
                    c += 1
                if c >= len(a) or a[i] <= a[c]:
                    break
                a[i], a[c] = a[c], a[i]
                i = c
        return top

class HashTable:
    """Separate chaining; resizes at load factor 1."""
    def __init__(self):
        self.b, self.n = [[] for _ in range(4)], 0
    def put(self, k, v):                        # O(1) expected
        bucket = self.b[hash(k) % len(self.b)]
        for pair in bucket:
            if pair[0] == k:
                pair[1] = v
                return
        bucket.append([k, v])
        self.n += 1
        if self.n > len(self.b):
            old = [p for bk in self.b for p in bk]
            self.b = [[] for _ in range(2 * len(self.b))]
            for k2, v2 in old:
                self.b[hash(k2) % len(self.b)].append([k2, v2])
    def get(self, k, default=None):
        for kk, v in self.b[hash(k) % len(self.b)]:
            if kk == k:
                return v
        return default

# ---- tests (normal cases and edge cases) ----
L = LinkedList()
for x in (3, 2, 1):
    L.push_front(x)
assert L.to_list() == [1, 2, 3]
L.reverse()
assert L.to_list() == [3, 2, 1]
assert L.delete(2) and L.to_list() == [3, 1]
assert not L.delete(99)                          # absent value
assert L.delete(3) and L.delete(1) and L.to_list() == []
L.reverse()                              # empty list is fine
assert balanced("{[()]}") and balanced("")
assert not balanced("(]") and not balanced("((")
assert not balanced(")")
q = CircularQueue(3)
for x in (1, 2, 3):
    q.enqueue(x)
assert q.dequeue() == 1
q.enqueue(4)                                     # wraps around
assert [q.dequeue() for _ in range(3)] == [2, 3, 4]
for bad in (q.dequeue, lambda: [q.enqueue(i) for i in range(4)]):
    try:
        bad()
        raise AssertionError("expected an error")
    except (IndexError, OverflowError):
        pass
t = BST()
for k in (50, 30, 70, 20, 40, 60, 80, 30):       # 30 is a duplicate
    t.insert(k)
assert t.inorder() == [20, 30, 40, 50, 60, 70, 80]
assert t.contains(60) and not t.contains(65) and t.height() == 3
chain = BST()
for k in range(1, 8):
    chain.insert(k)
assert chain.height() == 7               # sorted input: chain
h = MinHeap()
for x in (5, 3, 8, 1, 9, 2, 2):
    h.push(x)
assert [h.pop() for _ in range(7)] == [1, 2, 2, 3, 5, 8, 9]
ht = HashTable()
for i in range(100):
    ht.put(i, i * i)
ht.put(7, "seven")                               # overwrite
assert ht.get(7) == "seven" and ht.get(99) == 9801
assert ht.get(1000, "none") == "none" and ht.n == 100
print("tests passed: list, stack, queue, BST, heap, hash table")
print("BST height: balanced 3 keys=7 ->", t.height(),
      "| sorted keys=7 ->", chain.height())
```

Output:

```text
tests passed: list, stack, queue, BST, heap, hash table
BST height: balanced 3 keys=7 -> 3 | sorted keys=7 -> 7
```

*Implementation notes.* The BST stores nodes as `[key, left, right]` lists to keep the code short. `CircularQueue` keeps `head` and `size` (rather than head and tail) so full and empty are distinguishable. `HashTable.put` rebuilds the table when the load factor exceeds 1.

### 5.2 Group B: sorting and searching

```python
import random

def insertion_sort(a):                           # O(n^2), stable
    a = a[:]
    for i in range(1, len(a)):
        x, j = a[i], i - 1
        while j >= 0 and a[j] > x:
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = x
    return a

def merge_sort(a, key=lambda x: x):          # O(n log n), stable
    if len(a) <= 1:
        return a[:]
    mid = len(a) // 2
    L, R = merge_sort(a[:mid], key), merge_sort(a[mid:], key)
    out, i, j = [], 0, 0
    while i < len(L) and j < len(R):
        if key(L[i]) <= key(R[j]):         # <= keeps stability
            out.append(L[i])
            i += 1
        else:
            out.append(R[j])
            j += 1
    return out + L[i:] + R[j:]

def quick_sort(a, rnd=random.Random(0)):
    """Random pivot, 3-way partition. Expected O(n log n)."""
    if len(a) <= 1:
        return a[:]
    p = a[rnd.randrange(len(a))]
    lo = [x for x in a if x < p]
    eq = [x for x in a if x == p]
    hi = [x for x in a if x > p]
    return quick_sort(lo, rnd) + eq + quick_sort(hi, rnd)

def heap_sort(a):                            # O(n log n), in place
    a = a[:]
    n = len(a)
    def sift(i, end):
        while 2 * i + 1 < end:
            c = 2 * i + 1
            if c + 1 < end and a[c + 1] > a[c]:
                c += 1
            if a[i] >= a[c]:
                return
            a[i], a[c] = a[c], a[i]
            i = c
    for i in range(n // 2 - 1, -1, -1):          # build max-heap
        sift(i, n)
    for end in range(n - 1, 0, -1):
        a[0], a[end] = a[end], a[0]
        sift(0, end)
    return a

def counting_sort(a, k):                         # keys in 0..k-1
    cnt = [0] * k
    for x in a:
        cnt[x] += 1
    for i in range(1, k):
        cnt[i] += cnt[i - 1]
    out = [None] * len(a)
    for x in reversed(a):                        # reversed: stable
        cnt[x] -= 1
        out[cnt[x]] = x
    return out

def lower_bound(a, x):
    """First index i with a[i] >= x (len(a) if none)."""
    lo, hi = 0, len(a)
    while lo < hi:
        mid = (lo + hi) // 2
        if a[mid] < x:
            lo = mid + 1
        else:
            hi = mid
    return lo

def binary_search(a, x):
    i = lower_bound(a, x)
    return i if i < len(a) and a[i] == x else -1

def quickselect(a, k, rnd=random.Random(1)):
    """k-th smallest (1-based). Expected O(n)."""
    p = a[rnd.randrange(len(a))]
    lo = [x for x in a if x < p]
    eq = [x for x in a if x == p]
    if k <= len(lo):
        return quickselect(lo, k, rnd)
    if k <= len(lo) + len(eq):
        return p
    rest = [x for x in a if x > p]
    return quickselect(rest, k - len(lo) - len(eq), rnd)

# ---- tests ----
cases = [[], [7], [2, 1], [3, 3, 3], list(range(10)),
         list(range(10, 0, -1)), [5, -1, 5, 0, -1, 9, 2]]
rnd = random.Random(42)
cases += [[rnd.randint(-50, 50) for _ in range(rnd.randint(0, 60))]
          for _ in range(200)]
for a in cases:
    ref = sorted(a)
    for f in (insertion_sort, merge_sort, quick_sort, heap_sort):
        assert f(a) == ref, (f.__name__, a)
    if a and min(a) >= 0:
        assert counting_sort(a, max(a) + 1) == ref
print("sorting: 4 sorts agree with sorted() on",
      len(cases), "inputs")
s = [1, 3, 3, 3, 5, 8]
assert binary_search(s, 5) == 4 and binary_search(s, 4) == -1
assert lower_bound(s, 3) == 1 and lower_bound(s, 0) == 0
assert lower_bound(s, 9) == 6 and binary_search([], 1) == -1
data = [rnd.randint(0, 99) for _ in range(101)]
for k in (1, 51, 101):
    assert quickselect(data, k) == sorted(data)[k - 1]
print("searching: binary search, lower_bound, quickselect ok")
recs = [(2, "a"), (1, "b"), (2, "c"), (1, "d")]
got = [r[1] for r in merge_sort(recs, key=lambda r: r[0])]
assert got == ["b", "d", "a", "c"]       # equal keys keep order
print("merge sort is stable; equal keys keep order:", got)
```

Output:

```text
sorting: 4 sorts agree with sorted() on 207 inputs
searching: binary search, lower_bound, quickselect ok
merge sort is stable; equal keys keep order: ['b', 'd', 'a', 'c']
```

*Implementation notes.* The 207 inputs are 7 hand-written edge cases (empty, single, two elements, all equal, sorted, reversed, with negatives) plus 200 random lists, each compared with Python's `sorted()` as the oracle. `merge_sort` takes a `key` so that stability can be tested on records.

### 5.3 Group C: design paradigms

```python
from functools import lru_cache
from heapq import heappush, heappop

def fast_pow(b, e):                      # recursion, O(log e)
    if e == 0:
        return 1
    half = fast_pow(b, e // 2)
    return half * half * (b if e % 2 else 1)

def hanoi(n, a="A", b="B", c="C", moves=None):   # 2^n - 1 moves
    moves = [] if moves is None else moves
    if n:
        hanoi(n - 1, a, c, b, moves)
        moves.append((a, c))
        hanoi(n - 1, b, a, c, moves)
    return moves

def max_subarray(a):                     # divide and conquer
    """Max sum of a non-empty contiguous slice. O(n log n)."""
    def go(lo, hi):
        if lo == hi:
            return a[lo]
        mid = (lo + hi) // 2
        best_l, s = -float("inf"), 0
        for i in range(mid, lo - 1, -1):
            s += a[i]
            best_l = max(best_l, s)
        best_r, s = -float("inf"), 0
        for i in range(mid + 1, hi + 1):
            s += a[i]
            best_r = max(best_r, s)
        return max(go(lo, mid), go(mid + 1, hi), best_l + best_r)
    return go(0, len(a) - 1)

def activity_selection(acts):            # greedy, O(n log n)
    """acts = [(start, finish)]; earliest-finish-time first."""
    chosen, end = [], -float("inf")
    for s, f in sorted(acts, key=lambda x: x[1]):
        if s >= end:
            chosen.append((s, f))
            end = f
    return chosen

def fractional_knapsack(items, cap):             # greedy by v/w
    total = 0.0
    for v, w in sorted(items, key=lambda x: -x[0] / x[1]):
        take = min(w, cap)
        total += v * take / w
        cap -= take
        if cap == 0:
            break
    return total

def lcs(x, y):                                   # DP, O(nm)
    dp = [[0] * (len(y) + 1) for _ in range(len(x) + 1)]
    for i in range(1, len(x) + 1):
        for j in range(1, len(y) + 1):
            dp[i][j] = (dp[i - 1][j - 1] + 1 if x[i - 1] == y[j - 1]
                        else max(dp[i - 1][j], dp[i][j - 1]))
    return dp[-1][-1]

def knapsack01(items, cap):                      # DP, O(nW)
    best = [0] * (cap + 1)
    for v, w in items:
        for c in range(cap, w - 1, -1):
            best[c] = max(best[c], best[c - w] + v)
    return best[cap]

def edit_distance(s, t):                         # DP, O(nm)
    prev = list(range(len(t) + 1))
    for i in range(1, len(s) + 1):
        cur = [i]
        for j in range(1, len(t) + 1):
            cur.append(min(prev[j] + 1, cur[j - 1] + 1,
                           prev[j - 1] + (s[i - 1] != t[j - 1])))
        prev = cur
    return prev[-1]

def n_queens(n):                                 # backtracking
    count, cols, d1, d2 = 0, set(), set(), set()
    def place(r):
        nonlocal count
        if r == n:
            count += 1
            return
        for c in range(n):
            if c in cols or r - c in d1 or r + c in d2:
                continue                         # prune
            cols.add(c); d1.add(r - c); d2.add(r + c)
            place(r + 1)
            cols.remove(c); d1.remove(r - c); d2.remove(r + c)
    place(0)
    return count

def subset_sum_bt(nums, target):                 # backtracking
    def go(i, left):
        if left == 0:
            return True
        if i == len(nums) or left < 0:
            return False
        return go(i + 1, left - nums[i]) or go(i + 1, left)
    return go(0, target)

def knapsack_bb(items, cap):                     # branch and bound
    """Best-first search; bound = fractional relaxation."""
    items = sorted(items, key=lambda x: -x[0] / x[1])
    def bound(i, val, room):
        for v, w in items[i:]:
            if w <= room:
                val, room = val + v, room - w
            else:
                return val + v * room / w
        return val
    best, nodes = 0, 0
    pq = [(-bound(0, 0, cap), 0, 0, cap)]
    while pq:
        nb, i, val, room = heappop(pq)
        nodes += 1
        if -nb <= best or i == len(items):
            continue                     # pruned by the bound
        v, w = items[i]
        if w <= room:
            best = max(best, val + v)
            heappush(pq, (-bound(i + 1, val + v, room - w),
                          i + 1, val + v, room - w))
        heappush(pq, (-bound(i + 1, val, room), i + 1, val, room))
    return best, nodes

# ---- tests ----
assert fast_pow(2, 10) == 1024 and fast_pow(5, 0) == 1
assert len(hanoi(5)) == 31 and hanoi(1) == [("A", "C")]
assert max_subarray([-2, 1, -3, 4, -1, 2, 1, -5, 4]) == 6
assert max_subarray([-3, -1, -2]) == -1 and max_subarray([5]) == 5
acts = [(1, 4), (3, 5), (0, 6), (5, 7), (3, 9), (5, 9), (6, 10),
        (8, 11), (8, 12), (2, 14), (12, 16)]
pick = activity_selection(acts)
assert pick == [(1, 4), (5, 7), (8, 11), (12, 16)]
assert activity_selection([]) == []
assert abs(fractional_knapsack([(60, 10), (100, 20), (120, 30)],
                               50) - 240) < 1e-9
assert lcs("ABCBDAB", "BDCABA") == 4 and lcs("", "abc") == 0
items = [(60, 10), (100, 20), (120, 30)]
assert knapsack01(items, 50) == 220 and knapsack01(items, 5) == 0
assert edit_distance("kitten", "sitting") == 3
assert edit_distance("", "abc") == 3
assert edit_distance("a", "a") == 0
assert [n_queens(n) for n in (1, 4, 6, 8)] == [1, 2, 4, 92]
assert subset_sum_bt([3, 34, 4, 12, 5, 2], 9)
assert not subset_sum_bt([3, 34, 4, 12, 5, 2], 30)
assert subset_sum_bt([], 0) and not subset_sum_bt([], 1)
opt, nodes = knapsack_bb([(40, 2), (30, 5), (50, 10), (10, 5)], 16)
assert opt == 90, opt
vals = (60, 100, 120, 80, 90, 30, 70, 55)
wts = (10, 20, 30, 25, 15, 8, 22, 12)
big = list(zip(vals, wts))
assert knapsack_bb(big, 60)[0] == knapsack01(big, 60)
print("paradigm tests passed: recursion, D&C, greedy, DP,")
print("  backtracking, branch and bound")
print("n-queens, n=4,6,8:", [n_queens(n) for n in (4, 6, 8)])
print("knapsack 0/1 (cap 50) =", knapsack01(items, 50),
      "| fractional =", fractional_knapsack(items, 50))
print("B&B result", opt, "after expanding", nodes, "nodes")
```

Output:

```text
paradigm tests passed: recursion, D&C, greedy, DP,
  backtracking, branch and bound
n-queens, n=4,6,8: [2, 4, 92]
knapsack 0/1 (cap 50) = 220 | fractional = 240.0
B&B result 90 after expanding 9 nodes
```

*Implementation notes.* `knapsack_bb` uses the fractional-knapsack value as an optimistic bound and a heap ordered by that bound; its answer is compared with `knapsack01` (the DP oracle). `n_queens` undoes every placement after the recursive call (the "backtrack" step).

### 5.4 Group D: graph algorithms

```python
from collections import deque
from heapq import heappush, heappop

INF = float("inf")

def bfs(adj, s):                                 # O(V + E)
    dist, q = {s: 0}, deque([s])
    while q:
        u = q.popleft()
        for v in adj.get(u, []):
            if v not in dist:
                dist[v] = dist[u] + 1
                q.append(v)
    return dist                      # unreachable: absent

def topo_sort(adj):
    """DFS finish order reversed; None if a cycle exists."""
    color, order = {}, []
    def dfs(u):
        color[u] = 1                             # gray
        for v in adj.get(u, []):
            if color.get(v) == 1:
                return False                     # back edge
            if v not in color and not dfs(v):
                return False
        color[u] = 2
        order.append(u)
        return True
    nodes = set(adj) | {v for vs in adj.values() for v in vs}
    for u in sorted(nodes):
        if u not in color and not dfs(u):
            return None
    return order[::-1]

def dijkstra(adj, s):                            # weights >= 0
    dist, pq = {s: 0}, [(0, s)]
    while pq:
        d, u = heappop(pq)
        if d > dist.get(u, INF):
            continue                             # stale entry
        for v, w in adj.get(u, []):
            if d + w < dist.get(v, INF):
                dist[v] = d + w
                heappush(pq, (d + w, v))
    return dist

def bellman_ford(nodes, edges, s):               # O(VE)
    dist = {v: INF for v in nodes}
    dist[s] = 0
    for _ in range(len(nodes) - 1):
        for u, v, w in edges:
            if dist[u] + w < dist[v]:
                dist[v] = dist[u] + w
    for u, v, w in edges:
        if dist[u] + w < dist[v]:
            return None                          # negative cycle
    return dist

def kruskal(n, edges):                           # O(E log E)
    p = list(range(n))
    def find(x):
        while p[x] != x:
            p[x] = p[p[x]]
            x = p[x]
        return x
    tree, total = [], 0
    for w, u, v in sorted(edges):
        ru, rv = find(u), find(v)
        if ru != rv:
            p[ru] = rv
            tree.append((u, v, w))
            total += w
    return total, tree      # forest if disconnected

def prim(adj, root):                             # O(E log V)
    seen, total, pq = set(), 0, [(0, root)]
    while pq:
        w, u = heappop(pq)
        if u in seen:
            continue
        seen.add(u)
        total += w
        for v, wt in adj[u]:
            if v not in seen:
                heappush(pq, (wt, v))
    return total, len(seen)

def max_flow(cap, s, t):                         # Edmonds-Karp
    res = {u: dict(vs) for u, vs in cap.items()}
    for u, vs in cap.items():
        for v in vs:
            res.setdefault(v, {}).setdefault(u, 0)
    flow = 0
    while True:
        par, q = {s: None}, deque([s])
        while q and t not in par:
            u = q.popleft()
            for v, c in res[u].items():
                if c > 0 and v not in par:
                    par[v] = u
                    q.append(v)
        if t not in par:
            return flow
        path, v = [], t
        while par[v] is not None:
            path.append((par[v], v))
            v = par[v]
        b = min(res[u][v] for u, v in path)
        for u, v in path:
            res[u][v] -= b
            res[v][u] += b
        flow += b

# ---- tests ----
g = {"s": ["r", "w"], "r": ["v"], "w": ["t", "x"], "t": ["u"],
     "x": ["y"], "u": [], "v": [], "y": []}
d = bfs(g, "s")
assert d["y"] == 3 and d["v"] == 2 and "zz" not in d
assert bfs({"a": []}, "a") == {"a": 0}
order = topo_sort({"a": ["b", "c"], "b": ["d"], "c": ["d"],
                   "d": ["e"], "e": []})
assert order.index("a") < order.index("c") < order.index("d")
assert topo_sort({"a": ["b"], "b": ["a"]}) is None
G = {"s": [("t", 10), ("y", 5)], "t": [("x", 1), ("y", 2)],
     "x": [("z", 4)], "y": [("t", 3), ("x", 9), ("z", 2)],
     "z": [("s", 7), ("x", 6)]}
assert dijkstra(G, "s") == {"s": 0, "t": 8, "y": 5, "x": 9, "z": 7}
assert dijkstra({"a": []}, "a") == {"a": 0}
E = [("t", "x", 5), ("t", "y", 8), ("t", "z", -4), ("x", "t", -2),
     ("y", "x", -3), ("y", "z", 9), ("z", "s", 2), ("z", "x", 7),
     ("s", "t", 6), ("s", "y", 7)]
V = ["s", "t", "x", "y", "z"]
assert bellman_ford(V, E, "s") == {"s": 0, "t": 2, "x": 4,
                                   "y": 7, "z": -2}
assert bellman_ford(V, E + [("x", "t", -6)], "s") is None
K = [(4, 0, 1), (8, 0, 7), (8, 1, 2), (11, 1, 7), (7, 2, 3),
     (4, 2, 5), (2, 2, 8), (9, 3, 4), (14, 3, 5), (10, 4, 5),
     (2, 5, 6), (1, 6, 7), (6, 6, 8), (7, 7, 8)]
assert kruskal(9, K)[0] == 37 and len(kruskal(9, K)[1]) == 8
assert kruskal(4, [(1, 0, 1), (2, 2, 3)])[0] == 3     # forest
adj = {i: [] for i in range(9)}
for w, u, v in K:
    adj[u].append((v, w))
    adj[v].append((u, w))
assert prim(adj, 0) == (37, 9)
net = {"s": {"v1": 16, "v2": 13}, "v1": {"v3": 12},
       "v2": {"v1": 4, "v4": 14}, "v3": {"v2": 9, "t": 20},
       "v4": {"v3": 7, "t": 4}, "t": {}}
assert max_flow(net, "s", "t") == 23
assert max_flow({"s": {"t": 0}, "t": {}}, "s", "t") == 0
assert max_flow({"s": {"a": 5}, "a": {}, "t": {}}, "s", "t") == 0
print("graph tests passed: BFS, topological sort, Dijkstra,")
print("  Bellman-Ford, Kruskal, Prim, max flow = 23")
```

Output:

```text
graph tests passed: BFS, topological sort, Dijkstra,
  Bellman-Ford, Kruskal, Prim, max flow = 23
```

*Implementation notes.* Kruskal takes edges as `(weight, u, v)` so `sorted` orders them by weight. `max_flow` adds a zero-capacity reverse edge for every edge so that augmentation can cancel flow. The tests reuse the textbook graphs of Topic 5, so expected values (distances, MST weight 37, flow 23) are known independently.

### 5.5 Group E: string matching, FFT, approximation, randomization

```python
import cmath
import math
import random
from itertools import combinations

def failure(P):
    pi, k = [0] * len(P), 0
    for i in range(1, len(P)):
        while k and P[i] != P[k]:
            k = pi[k - 1]
        k += P[i] == P[k]
        pi[i] = k
    return pi

def kmp(T, P):                                   # O(n + m)
    if not P:
        return list(range(len(T) + 1))           # empty pattern
    pi, k, hits = failure(P), 0, []
    for i, c in enumerate(T):
        while k and c != P[k]:
            k = pi[k - 1]
        k += c == P[k]
        if k == len(P):
            hits.append(i - k + 1)
            k = pi[k - 1]
    return hits

def rabin_karp(T, P, base=256, mod=1_000_003):   # expected O(n + m)
    n, m = len(T), len(P)
    if m == 0 or m > n:
        return [] if m else list(range(n + 1))
    h = pow(base, m - 1, mod)
    hp = ht = 0
    for i in range(m):
        hp = (hp * base + ord(P[i])) % mod
        ht = (ht * base + ord(T[i])) % mod
    out = []
    for s in range(n - m + 1):
        if hp == ht and T[s:s + m] == P:         # verify the hit
            out.append(s)
        if s < n - m:
            ht = ((ht - ord(T[s]) * h) * base + ord(T[s + m])) % mod
    return out

def fft(a, inv=False):                           # O(n log n)
    n = len(a)
    if n == 1:
        return a[:]
    w_n = cmath.exp((-2j if inv else 2j) * cmath.pi / n)
    ev, od = fft(a[0::2], inv), fft(a[1::2], inv)
    y, w = [0] * n, 1
    for k in range(n // 2):
        y[k] = ev[k] + w * od[k]
        y[k + n // 2] = ev[k] - w * od[k]
        w *= w_n
    return y

def poly_mul(p, q):
    size = 1
    while size < len(p) + len(q) - 1:
        size *= 2
    fp = fft(p + [0] * (size - len(p)))
    fq = fft(q + [0] * (size - len(q)))
    r = fft([x * y for x, y in zip(fp, fq)], inv=True)
    return [round(z.real / size) for z in r[:len(p) + len(q) - 1]]

def vc_approx(edges):                            # ratio 2
    C = set()
    for u, v in edges:
        if u not in C and v not in C:
            C |= {u, v}
    return C

def rand_quicksort(a, rnd):                      # Las Vegas
    if len(a) <= 1:
        return a[:]
    p = a[rnd.randrange(len(a))]
    return (rand_quicksort([x for x in a if x < p], rnd)
            + [x for x in a if x == p]
            + rand_quicksort([x for x in a if x > p], rnd))

def freivalds(A, B, C, rounds, rnd):             # Monte Carlo
    n = len(A)
    mv = lambda M, v: [sum(M[i][j] * v[j] for j in range(n))
                       for i in range(n)]
    for _ in range(rounds):
        r = [rnd.randint(0, 1) for _ in range(n)]
        if mv(A, mv(B, r)) != mv(C, r):
            return False
    return True

# ---- tests ----
assert failure("ababaca") == [0, 0, 1, 2, 3, 0, 1]
assert kmp("abababacabababaca", "ababaca") == [2, 10]
assert kmp("aaaa", "aa") == [0, 1, 2]    # overlapping matches
assert kmp("abc", "abcd") == [] and kmp("", "a") == []
assert kmp("abc", "") == [0, 1, 2, 3]
assert rabin_karp("abababacabababaca", "ababaca") == [2, 10]
assert rabin_karp("aaaa", "aa") == [0, 1, 2]
assert rabin_karp("abc", "abcd") == []
rnd = random.Random(9)
for _ in range(300):                     # cross-check vs slicing
    T = "".join(rnd.choice("ab") for _ in range(rnd.randint(0, 30)))
    P = "".join(rnd.choice("ab") for _ in range(rnd.randint(1, 4)))
    ref = [i for i in range(len(T) - len(P) + 1)
           if T[i:i + len(P)] == P]
    assert kmp(T, P) == ref == rabin_karp(T, P)
assert poly_mul([1, 2], [3, 1]) == [3, 7, 2]
assert poly_mul([5], [4]) == [20]
for _ in range(50):
    p = [rnd.randint(0, 9) for _ in range(rnd.randint(1, 8))]
    q = [rnd.randint(0, 9) for _ in range(rnd.randint(1, 8))]
    ref = [0] * (len(p) + len(q) - 1)
    for i, x in enumerate(p):
        for j, y in enumerate(q):
            ref[i + j] += x * y
    assert poly_mul(p, q) == ref
E = [(1, 2), (2, 3), (3, 4), (4, 5)]
C = vc_approx(E)
assert all(u in C or v in C for u, v in E) and len(C) <= 2 * 2
data = [rnd.randint(0, 20) for _ in range(200)] + [3, 3, 3]
assert rand_quicksort(data, rnd) == sorted(data)
assert rand_quicksort([], rnd) == []
A = [[1, 2], [3, 4]]
B = [[5, 6], [7, 8]]
good = [[19, 22], [43, 50]]
bad = [[19, 22], [43, 51]]
assert freivalds(A, B, good, 20, rnd)    # never rejects
assert not freivalds(A, B, bad, 30, rnd)   # error <= 2^-30
print("advanced tests passed: KMP, Rabin-Karp, FFT product,")
print("  vertex-cover approximation, randomized sort, Freivalds")
```

Output:

```text
advanced tests passed: KMP, Rabin-Karp, FFT product,
  vertex-cover approximation, randomized sort, Freivalds
```

*Implementation notes.* KMP and Rabin-Karp are cross-checked with each other and with direct slicing on 300 random binary strings. `poly_mul` is cross-checked with schoolbook multiplication on 50 random pairs. Freivalds' final test relies on the error bound: a wrong product survives 30 rounds with probability at most $2^{-30}$.

### 5.6 Empirical complexity (doubling experiment)

```python
import random

class Counter:
    """Wraps a value so every comparison is counted."""
    n = 0
    def __init__(self, v):
        self.v = v
    def __lt__(self, o):
        Counter.n += 1
        return self.v < o.v
    def __le__(self, o):
        Counter.n += 1
        return self.v <= o.v

def insertion(a):
    for i in range(1, len(a)):
        x, j = a[i], i - 1
        while j >= 0 and x < a[j]:
            a[j + 1] = a[j]
            j -= 1
        a[j + 1] = x

def merge(a):
    if len(a) <= 1:
        return a
    m = len(a) // 2
    L, R, out = merge(a[:m]), merge(a[m:]), []
    i = j = 0
    while i < len(L) and j < len(R):
        if L[i] <= R[j]:
            out.append(L[i])
            i += 1
        else:
            out.append(R[j])
            j += 1
    return out + L[i:] + R[j:]

def count(f, n, seed=0):
    rnd = random.Random(seed)
    a = [Counter(rnd.random()) for _ in range(n)]
    Counter.n = 0
    f(a)
    return Counter.n

print(f"{'n':>6} {'insertion':>10} {'ratio':>6} {'merge':>8} "
      f"{'ratio':>6}")
prev = None
for n in (500, 1000, 2000, 4000):
    i, m = count(insertion, n), count(merge, n)
    r = ("-", "-") if prev is None else (f"{i / prev[0]:.2f}",
                                         f"{m / prev[1]:.2f}")
    print(f"{n:>6} {i:>10} {r[0]:>6} {m:>8} {r[1]:>6}")
    prev = (i, m)
print("doubling n: ratio ~4 = Theta(n^2), ~2 = Theta(n log n)")
```

Output:

```text
     n  insertion  ratio    merge  ratio
   500      64024      -     3854      -
  1000     258029   4.03     8721   2.26
  2000     996868   3.86    19419   2.23
  4000    3974497   3.99    42793   2.20
doubling n: ratio ~4 = Theta(n^2), ~2 = Theta(n log n)
```

*Reading the table.* Insertion sort's ratio stays near 4 (quadratic), merge sort's near 2.2 (just above 2, as $n\log n$ predicts). Counting comparisons makes the result exact and repeatable.

## 6. Worked Examples

### Example 1: Tracing the circular queue (wrap-around)

**Problem.** A queue of capacity 3 receives `enqueue(1), enqueue(2), enqueue(3)`, then `dequeue()`, `enqueue(4)`, then three dequeues. **Solution.** After the three enqueues the array is `[1,2,3]`, `head=0`, `size=3` (full). `dequeue()` returns 1, `head=1`, `size=2`. `enqueue(4)` writes at index $(1+2)\bmod3=0$: array `[4,2,3]`, `size=3`. The next three dequeues read indices $1,2,0$ and return $2,3,4$: FIFO order is kept even though 4 sits physically before 2. A fourth enqueue on a full queue raises `OverflowError`; a dequeue on an empty queue raises `IndexError` (both tested).

### Example 2: Tracing `lower_bound` and `binary_search`

**Problem.** On $a=[1,3,3,3,5,8]$ compute `lower_bound(a, 3)`, `lower_bound(a, 4)` and `binary_search(a, 4)`. **Solution.** For $x=3$: $lo=0,hi=6$, $mid=3$, $a[3]=3\not<3$ so $hi=3$; $mid=1$, $a[1]=3\not<3$, $hi=1$; $mid=0$, $a[0]=1<3$, $lo=1$; $lo=hi=1$: the **first** 3 is at index 1 (this is why `lower_bound` is better than a plain binary search when duplicates exist). For $x=4$: $mid=3$, $3<4$, $lo=4$; $mid=5$, $8\ge4$, $hi=5$; $mid=4$, $5\ge4$, $hi=4$: result 4. `binary_search(a, 4)` checks $a[4]=5\ne4$ and returns $-1$. Three iterations for $n=6$, consistent with $\lceil\log_2 7\rceil=3$.

### Example 3: Activity selection by earliest finish time

**Problem.** Activities (start, finish): $(1,4),(3,5),(0,6),(5,7),(3,9),(5,9),(6,10),(8,11),(8,12),(2,14),(12,16)$. **Solution.** Already sorted by finish. Keep $(1,4)$ (end 4); $(3,5)$ starts at $3<4$: skip; $(0,6)$: skip; $(5,7)$: $5\ge4$ keep (end 7); $(3,9),(5,9),(6,10)$ all start before 7: skip; $(8,11)$: keep (end 11); $(8,12)$, $(2,14)$: skip; $(12,16)$: $12\ge11$ keep. Result $\{(1,4),(5,7),(8,11),(12,16)\}$, four activities, as asserted by the test. The test with the empty list returns `[]`.

### Example 4: Reading the precondition tests for shortest paths

**Problem.** What should a test suite say about Dijkstra and Bellman-Ford? **Solution.** *Dijkstra's contract* requires non-negative weights, so the suite uses non-negative graphs (the textbook graph gives $s0,t8,y5,x9,z7$). *Bellman-Ford's contract* allows negative edges (the 5-vertex graph gives $s0,t2,x4,y7,z{-2}$) and requires reporting a negative cycle: adding $x\to t$ of weight $-6$ makes the cycle $t\to x\to t$ weigh $5-6=-1$ and the function returns `None`. **Note on this Dijkstra.** The lab version skips only *stale heap entries*; it has no "finalised" set. On the tiny graph $a\to b$ (2), $a\to c$ (3), $c\to b$ ($-2$) it happens to print the right answer ($b=1$) because $b$ is improved again when $c$ is processed. That is luck, not a guarantee (such label-correcting behaviour can need exponentially many re-insertions), so tests must not use negative edges to "validate" Dijkstra: the contract excludes them.

### Example 5: Edit distance of "kitten" and "sitting"

**Problem.** Minimum number of insertions, deletions and substitutions to turn `kitten` into `sitting`. **Solution.** The DP table gives 3. One optimal edit sequence: substitute `k` $\to$ `s`, substitute `e` $\to$ `i`, insert `g` at the end. The tests also check the boundaries $d(\text{""},\text{"abc"})=3$ (insert everything) and $d(a,a)=0$.

### Example 6: Doubling experiment

**Problem.** Interpret the table of program 5.6. **Solution.** Insertion sort: comparisons 64,024, 258,029, 996,868, 3,974,497 for $n=500,1000,2000,4000$: ratios 4.03, 3.86, 3.99, i.e. $2^2$, so $\Theta(n^2)$. Merge sort: 3,854, 8,721, 19,419, 42,793: ratios 2.26, 2.23, 2.20, slightly above 2 and falling towards it, the signature of $\Theta(n\log n)$ ($2(1+1/\log_2n)$ is 2.2 at $n=1000$). At $n=4000$ merge sort needs about 93 times fewer comparisons than insertion sort.

### Example 7: Choosing test cases for a new function

**Problem.** List test cases for `kruskal(n, edges)`. **Solution.** Typical: the 9-vertex graph (weight 37, 8 edges). Edge: $n=1$ with no edges (weight 0); two vertices and one edge. Degenerate: all edges equal weight (any spanning tree is minimal, so compare only the weight); a graph that is already a tree (all edges chosen). Absent answer: disconnected graph (the program returns a spanning *forest*: weight 3 for two separate edges of weights 1 and 2). Oracle: compare with `prim` on the same graph (both give 37). Property: result has $V-1$ edges iff the graph is connected and contains no cycle.

## 7. Comparative Analysis

**Which implementation choice for which situation.**

| Decision | Option A | Option B | Prefer when |
|---|---|---|---|
| Recursion vs iteration | recursive (DFS, merge sort, backtracking) | explicit stack/loop | recursion depth could exceed about 1000 in Python, or speed matters |
| Hand-written vs library | own `MinHeap`, own sort | `heapq`, `sorted` | the lab asks to *implement*; otherwise use libraries (tested, faster) |
| Adjacency list vs matrix | list | matrix | sparse vs dense graphs; see Topic 5 |
| Dijkstra heap vs array | binary heap | array scan | $E\ll V^2$ vs dense |
| Merge sort vs quick sort | stable, guaranteed $O(n\log n)$, $O(n)$ space | in place (in array form), expected $O(n\log n)$, fast constants | stability or worst-case bound vs speed |
| Backtracking vs branch and bound | feasibility/enumeration with pruning | optimisation with bounds | satisfaction vs optimisation |
| DP vs greedy | table of subproblems | one local choice | greedy-choice property fails vs holds (0/1 vs fractional knapsack: 220 vs 240) |
| Exact vs approximate | exact algorithm | 2-approximation, heuristic | instance small vs NP-hard and large |

**Unit test styles.**

| Style | Strength | Weakness |
|---|---|---|
| Hand-picked examples | clear, document the contract | only the cases you thought of |
| Edge-case list | catches boundary bugs | needs discipline to enumerate |
| Oracle cross-check on random inputs | finds unexpected bugs | needs a trusted slow method |
| Property checks (sorted, permutation, feasibility) | work without an oracle | may not pin down the full answer |
| Empirical complexity | exposes accidental $O(n^2)$ | counts one operation only |

## 8. Real-World Applications and Case Studies

| Practice | Link to this lab |
|---|---|
| Unit testing frameworks (`unittest`, `pytest`) | the `assert` blocks turn directly into test functions; one function per contract |
| Regression suites in CI | the same tests run on every commit (the PDF pipeline of this repository is built the same way) |
| Performance regression tests | the doubling experiment detects a change from $O(n\log n)$ to $O(n^2)$ without timing noise |
| Library selection | knowing the contracts (stability, worst case, preconditions) explains why `sorted` is stable and `heapq` is a min-heap |
| Competitive programming and interviews | the same edge-case checklist (empty, single, duplicates, disconnected) is the difference between accepted and rejected solutions |
| Code review | a reviewer asks for the contract, the invariant and the edge cases, exactly the lab checklist |

**Case study: a silent bug caught by an edge case.** A binary search written as `while lo < hi` with `hi = len(a) - 1` skips the last element, so searching for the largest key fails only when it is at the end. The typical examples pass; the edge case "key is the last element" fails. This is why every search test includes the first and last position and an absent key.

**Case study: the all-equal input.** A quick sort that partitions into `< pivot` and `>= pivot` is $O(n^2)$ on a list of identical values, since one side is always empty. The three-way partition used in the lab keeps all equal elements in one block and makes that input linear. The degenerate-structure tests ("all equal", "sorted", "reversed") exist for exactly this reason.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Testing only the textbook example. Typical inputs pass almost any plausible code. Bugs live at the boundaries: empty input, one element, duplicates, absent keys, disconnected graphs, zero capacities. A lab submission without edge cases is incomplete.

> **Watch Out:** Marking vertices visited when they are *dequeued* (BFS) or forgetting a visited set altogether (DFS on a cyclic graph). The first causes repeated enqueuing and breaks $O(V+E)$; the second loops forever. Mark on discovery.

> **Watch Out:** Using `list.pop(0)` as a queue. It is $O(n)$ per call, silently making BFS $O(V^2)$ or worse. Use `collections.deque`.

> **Watch Out:** Off-by-one errors in binary search and DP tables. Fix the interval convention first ($[lo,hi)$ here) and write the invariant; for DP tables allocate $(n+1)\times(m+1)$ so index 0 represents the empty prefix.

> **Watch Out:** Comparing floating-point results with `==` (FFT, fractional knapsack). Round FFT outputs to integers when the true result is integral, and compare floats with a tolerance.

> **Watch Out:** Letting tests depend on luck. A randomized algorithm tested once may pass by chance; fix the random seed for reproducibility and loop over many inputs. Likewise Dijkstra returning a correct answer on one negative-edge graph does not show it handles negative edges (Example 4).

> **Watch Out:** Mutating the caller's data by accident (sorting in place when the contract says "returns a new list"). The lab functions copy their input; document in-place behaviour explicitly.

> **Watch Out:** Declaring an implementation "$O(n\log n)$" because the algorithm is, when a hidden step is not: slicing `a[:mid]` copies $O(n)$ elements, string concatenation in a loop is quadratic, and `x in list` is $O(n)$. Measure with the doubling experiment.

## 10. Exam-Oriented Solved Problems

**Q1.** State the input format, output format, edge cases and complexity of binary search. *Answer.* Input: sorted list and a key. Output: an index with $a[i]=x$, or $-1$. Edge cases: empty list, key smaller than all, larger than all, duplicates (which one is returned), key at the first and last position. Time $O(\log n)$, space $O(1)$.

**Q2.** Write the invariant of insertion sort and prove it. *Answer.* After processing index $i$ the prefix $A[0..i]$ holds the original $A[0..i]$ in sorted order. Initially $i=0$ (one element). The inner loop shifts larger elements one step right and drops $x$ into the gap, keeping the prefix sorted and extending it by one. After $i=n-1$ the whole array is sorted. Worst case $O(n^2)$ (reverse input), best case $O(n)$.

**Q3.** Why does counting sort scan the input from the end? *Answer.* After prefix sums `cnt[x]` is the index just past the last slot of key $x$. Scanning from the end and decrementing places the last occurrence in the last slot, so equal keys keep their input order: the sort is stable, which radix sort needs.

**Q4.** Why is `if d > dist[u]: continue` needed in heap-based Dijkstra? *Answer.* Instead of decrease-key, the algorithm pushes a new pair whenever a distance improves, so older, larger pairs for the same vertex stay in the heap. When popped they are outdated; skipping them avoids repeating the relaxations (otherwise work could exceed $O((V+E)\log V)$).

**Q5.** Give a test plan for Bellman-Ford. *Answer.* Typical: the 5-vertex graph with negative edges (expected $s0,t2,x4,y7,z{-2}$). Edge: single vertex; unreachable vertex (`inf`). Absent/limit: a reachable negative cycle must return `None`. Oracle: on graphs with non-negative weights compare with Dijkstra. Property: after the run no edge can still be relaxed (otherwise the result would have been `None`).

**Q6.** Show the amortised cost of the hash-table resize. *Answer.* The table doubles when the load factor exceeds 1. The copies done by all resizes during $n$ insertions total $\le1+2+4+\dots+n<2n$, so the average extra cost per insertion is $O(1)$ (Section 4.3).

**Q7.** Interpret the ratios 3.99 and 2.20 when $n$ doubles. *Answer.* A ratio near $2^k$ indicates $\Theta(n^k)$: 3.99 is $\Theta(n^2)$ (insertion sort), and 2.20 (slightly above 2 and decreasing) is $\Theta(n\log n)$ (merge sort).

**Q8.** How do you verify FFT-based multiplication? *Answer.* Property: compare with the $O(n^2)$ schoolbook product on random polynomials (oracle, 50 trials in the lab); edge cases: scalars (length 1), unequal lengths, padding to a power of two; numerical care: round real parts because of floating-point error. Result of `poly_mul([1,2],[3,1])` is `[3,7,2]`.

**Q9.** Which tests would catch an implementation of `n_queens` that forgets to undo a placement? *Answer.* Known counts: $n=4\to2$, $n=6\to4$, $n=8\to92$. An implementation without undo reports too few solutions (blocked columns and diagonals stay blocked), so the $n=4$ test already fails.

**Q10.** Write the pseudocode and correctness argument for activity selection. *Answer.* Sort by finish time; keep an activity if its start $\ge$ the finish of the last kept one. *Correctness (exchange argument):* some optimal schedule contains the earliest-finishing activity $a_1$ (swap it for the optimum's first activity; it finishes no later, so nothing conflicts); remove $a_1$ and activities overlapping it and repeat on the remainder. The lab test gives 4 activities for the 11-activity example.

## 11. Independent Practice Questions

1. Implement a stack using two queues (or a queue using two stacks). Give the input/output contract, pseudocode, the cost of each operation (amortised if relevant), at least six test cases including the empty-structure edge cases, and a short correctness argument.
2. Write `count_inversions(a)` using a modified merge sort. State the contract and the invariant, derive its time complexity, list edge cases, and validate it against an $O(n^2)$ oracle on random lists; explain what the doubling experiment should show for each of the two implementations.
3. Implement Dijkstra's algorithm so that it also returns the shortest path itself (predecessor pointers). Provide tests for an unreachable vertex, a source-only graph, equal-cost paths and a graph with a zero-weight edge, and explain exactly what happens if a negative edge is supplied and why the contract must exclude it.
4. Design a test suite (list the inputs and expected outputs) for an implementation of Kruskal's algorithm with union-find, covering typical, boundary, degenerate, absent-answer and oracle categories, and explain which defects each category is designed to expose.
5. Perform a doubling experiment on two implementations of your choice (for example a quadratic and an $O(n\log n)$ method for the same task): choose the operation to count, specify the input sizes, state the expected ratios, and explain how you would conclude from the ratios which complexity class each implementation belongs to.

## 12. Quick Revision Sheet

**Lab checklist (for every implementation).** (1) Input format; (2) output format including "no answer"; (3) preconditions; (4) pseudocode; (5) tests: typical, edge, degenerate, absent, limit, oracle; (6) complexity; (7) correctness: invariant, initialisation, maintenance, termination.

**Complexity table.**

| Implementation | Time | Notes |
|---|---|---|
| Linked list push/delete/reverse | $O(1)$, $O(n)$, $O(n)$ | |
| Circular queue, heap push/pop | $O(1)$; $O(\log n)$ | |
| BST ops | $O(h)$ | $h=n$ for sorted input |
| Hash table | $O(1)$ expected, amortised | doubling on load $>1$ |
| Insertion / merge / quick / heap sort | $O(n^2)$ / $O(n\log n)$ / exp. $O(n\log n)$ / $O(n\log n)$ | merge stable |
| Counting sort | $O(n+k)$ | stable, scan from the end |
| Binary search, `lower_bound` | $O(\log n)$ | invariant on $[lo,hi)$ |
| Quickselect | expected $O(n)$ | |
| LCS, edit distance | $O(nm)$ | |
| 0/1 knapsack DP | $O(nW)$ | pseudo-polynomial |
| N-queens, subset sum (backtracking) | exponential, pruned | undo after recursion |
| BFS, DFS, topological sort | $O(V+E)$ | |
| Dijkstra / Bellman-Ford | $O((V+E)\log V)$ / $O(VE)$ | $w\ge0$ / negative edges ok |
| Kruskal / Prim | $O(E\log E)$ / $O(E\log V)$ | MST weight 37 on the test graph |
| Edmonds-Karp | $O(VE^2)$ | flow 23 on the test network |
| KMP / Rabin-Karp | $O(n+m)$ / expected $O(n+m)$ | RK verifies hits |
| FFT multiplication | $O(n\log n)$ | round the outputs |
| Vertex cover approx / Freivalds | $O(V+E)$ ratio 2 / $O(kn^2)$ error $2^{-k}$ | |

**Doubling ratios:** $\Theta(n)\to2$, $\Theta(n\log n)\to$ just above 2, $\Theta(n^2)\to4$, $\Theta(n^3)\to8$.

**Test categories:** typical, edge (empty, single), degenerate (equal, sorted, chain, disconnected), absent answer, precondition limit, oracle, random, property.

**Traps:** only textbook tests; mark-visited-at-dequeue; `pop(0)` queue; off-by-one; float equality; unreproducible randomness; accidental in-place mutation; hidden $O(n)$ steps (slicing, `in list`).

## 13. Further Reading and Knowledge Connections

**Connections.** This topic implements Topic 1 (data structures), Topic 3 (sorting, searching, selection), Topic 4 (paradigms), Topic 5 (graphs and flow), Topic 6 (verifiers, approximation) and Topic 7 (string matching, FFT, randomization); Topic 2's analysis tools justify the empirical complexity method. The correctness arguments here are summaries of the proofs in those notes.

**Established references (from the curriculum).**

- Mark Allen Weiss, *Data Structures and Algorithms in C++*, Addison Wesley, 2003.
- Adam Drozdek, *Data Structures and Algorithms in C++*, Brooks and Cole, 2001.
- Aho, Hopcroft and Ullman, *Data Structures and Algorithms*, Addison Wesley, 1984.
- Cormen, Leiserson, Rivest and Stein, *Introduction to Algorithms*.

**Additional.**

- Python documentation for `heapq`, `collections.deque`, `bisect` and `unittest`/`pytest` (to compare with the hand-written versions).
- Sedgewick and Wayne, *Algorithms*, for implementation-oriented treatments and test clients.
- *(Supplementary):* the lab programs are written in Python; porting to C++ (the language of the recommended texts) is a useful exercise: replace lists by arrays or `std::vector`, `heapq` by `std::priority_queue`, and re-run the same test inputs and expected outputs.
