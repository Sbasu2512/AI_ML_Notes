# Complexity Analysis

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** Two cooks can follow the same recipe on different stoves, yet we still want to say which recipe is faster. Complexity analysis does this for algorithms: instead of timing a program on one computer, it counts how the work *grows* as the input grows, in a way that does not depend on the machine, the language or the programmer. A recipe that needs 10 more minutes per extra guest beats one that doubles in time with each extra guest, however fast the stove.

**The problem.** Running time measured in seconds depends on hardware, compiler and input. To compare algorithms fairly, and to predict whether one will survive a larger input, we need a machine-independent measure of cost as a function of the input size $n$.

**Scope (core syllabus).** 2.1 Algorithm-analysis foundations, 2.2 Asymptotic notations ($O$, $\Omega$, $\Theta$), 2.3 Recurrence relations (substitution, iteration, recursion tree, Master Theorem). Items marked *(supplementary)* (little-o and little-omega, the extended Master Theorem, the Akra-Bazzi remark) go beyond the breakdown.

**Prerequisites.** Loops and recursion, logarithms and exponents, summations and geometric series (Topic 1 used the informal $O(\cdot)$ notation; this topic makes it precise).

```mermaid
flowchart TD
  CA["Complexity analysis"] --> F["2.1 Foundations<br/>input size, operations,<br/>best/worst/average"]
  CA --> N["2.2 Asymptotic notations<br/>O, Omega, Theta"]
  CA --> R["2.3 Recurrences"]
  R --> S["Substitution, iteration"]
  R --> T["Recursion tree"]
  R --> M["Master Theorem"]
  F --> N
  N --> R
```

## 2. Fundamental Concepts and Definitions

### 2.1 Input size and primitive operations

**Definition.** The **input size** $n$ is the quantity that determines how much data the algorithm must process: the number of elements of an array, the number of vertices and edges of a graph, or the number of bits of a number. A **primitive operation** is a basic step that takes constant time independent of $n$: an arithmetic operation, a comparison, an assignment, an array access by index, a function call or return.

**Intuition.** Count the *steps* instead of the seconds. Each step costs "one unit"; the total number of units, as a function of $n$, is the cost.

**Purpose.** This is the **RAM (random-access machine) model**: a simple computer with constant-time primitive operations and constant-time access to any memory cell. It hides machine details while keeping enough realism to compare algorithms.

**Counting operation frequency.** Add up how many times each statement executes:

- A simple statement executes once: $1$.
- A loop `for i in range(n)` runs its body $n$ times.
- A nested loop multiplies counts when the inner count is independent of the outer index, and adds a summation when it depends on it: the body of `for i in range(n): for j in range(i)` runs $\sum_{i=0}^{n-1}i=\dfrac{n(n-1)}{2}$ times.
- A loop whose index doubles (`i *= 2`) runs $\lceil\log_2n\rceil$ times.
- Consecutive blocks add: $T=T_1+T_2$; the larger one dominates.
- A recursive call contributes the cost of the smaller instance (a recurrence, Section 2.3).

**Short example.** `for i in range(n): for j in range(i): c += 1` executes the increment $n(n-1)/2$ times, which is $0, 1, 3, 6, 10,\dots$ for $n=1,2,3,4,5,\dots$ and is $496$ for $n=32$ (verified in Section 5).

### 2.2 Time complexity, space complexity and auxiliary space

**Definition.** The **time complexity** $T(n)$ of an algorithm is the number of primitive operations it executes as a function of the input size. The **space complexity** $S(n)$ is the amount of memory it uses as a function of $n$. **Auxiliary space** is the *extra* memory beyond the input itself; an algorithm that needs only $O(1)$ auxiliary space is **in place**.

**Intuition.** Time is how long the cook works; space is how many extra bowls are used besides the ingredients already on the table.

**Detailed explanation.** Merge sort uses $O(n)$ auxiliary space (a temporary array), heap sort $O(1)$ (in place), and recursive depth-first traversal uses $O(h)$ auxiliary space for the call stack, where $h$ is the recursion depth. Space counts recursion stack frames too, which is why a recursion of depth $n$ costs $O(n)$ space even if it allocates nothing else. Time and space often trade against each other: a lookup table (more space) can remove repeated computation (less time), as in memoisation.

### 2.3 Best-case, worst-case and average-case analysis

**Definition.** For inputs of size $n$, the **worst-case** time is the maximum over all inputs, the **best-case** time the minimum, and the **average-case** time the expected value under a stated probability distribution of inputs.

**Intuition.** Looking for a name in an unsorted phone list: you may be lucky and find it first (best), unlucky and find it last or not at all (worst), or find it in the middle on average.

**Formulation.** For linear search over $n$ elements with each position equally likely to hold the key:

$$T_{best}=1,\qquad T_{worst}=n,\qquad T_{avg}=\frac1n\sum_{i=1}^{n}i=\frac{n+1}{2}$$

where $i$ is the number of comparisons if the key is at position $i$. Assumptions: the key is present and every position has probability $1/n$; if the probabilities change (for example, the key is usually near the front), the average changes. *Verified:* for $n=1023$ the best case is 1, the worst case 1023, the measured average 512.0 $=(n+1)/2$.

**Which case to report.** The **worst case** is the standard choice because it is a guarantee: the algorithm never takes longer. The **average case** is useful when the typical input is known (quicksort averages $O(n\log n)$ although its worst case is $O(n^2)$). The **best case** is rarely useful alone and can mislead.

```mermaid
flowchart LR
  subgraph "Linear search comparisons"
    B["Best: key at position 1<br/>1 comparison"]
    A["Average: key in the middle<br/>(n+1)/2 comparisons"]
    W["Worst: last position or absent<br/>n comparisons"]
  end
```

### 2.4 Asymptotic analysis: why constants and lower-order terms are ignored

**Definition.** **Asymptotic analysis** studies the behaviour of a cost function $T(n)$ for *large* $n$, keeping only its growth rate.

**Intuition and reasoning.** Suppose algorithm A takes $T_A(n)=100n$ steps and B takes $T_B(n)=n^2$ steps. For small $n$ B is faster, but from $n=101$ A wins forever, and the gap widens without bound. The constant factor 100 is the price of one machine or one implementation; the exponent decides who wins on large inputs. Likewise in $3n^2+10n+5$ the terms $10n$ and $5$ become negligible: at $n=1000$ the $n^2$ term contributes $3{,}000{,}000$ of $3{,}010{,}005$, over 99.6%.

**Why it is legitimate.** (1) Constants depend on the machine and compiler, so they cannot be part of a portable statement. (2) The cost of small inputs is small anyway; it is large inputs that cause trouble. (3) Lower-order terms are dominated by the leading term. **Limitation.** Constants matter in practice for moderate $n$ (an $O(n\log n)$ algorithm with a huge constant can lose to an $O(n^2)$ one with a tiny constant for $n$ in the thousands), so asymptotic analysis is a first filter, not the last word.

### 2.5 Asymptotic notations: $O$, $\Omega$, $\Theta$

Let $f,g:\mathbb N\to\mathbb R_{\ge0}$ be functions (costs), and "for all $n\ge n_0$" mean for all sufficiently large $n$.

**Big-O (asymptotic upper bound).**

$$f(n)=O(g(n))\iff\exists\,c>0,\ n_0>0:\ 0\le f(n)\le c\,g(n)\ \ \forall n\ge n_0$$

*Intuition:* $f$ grows **no faster than** $g$ (up to a constant). *Use:* "the running time is at most...", upper bounds on the worst case.

**Big-Omega (asymptotic lower bound).**

$$f(n)=\Omega(g(n))\iff\exists\,c>0,\ n_0>0:\ 0\le c\,g(n)\le f(n)\ \ \forall n\ge n_0$$

*Intuition:* $f$ grows **at least as fast as** $g$. *Use:* "any algorithm for this problem needs at least...", lower bounds.

**Big-Theta (tight bound).**

$$f(n)=\Theta(g(n))\iff\exists\,c_1,c_2>0,\ n_0>0:\ c_1g(n)\le f(n)\le c_2g(n)\ \ \forall n\ge n_0$$

*Intuition:* $f$ grows **at the same rate as** $g$. Equivalently, $f=\Theta(g)\iff f=O(g)$ and $f=\Omega(g)$.

*(Supplementary)* **Little-o and little-omega** are the strict versions: $f=o(g)$ if $f/g\to0$ ($f$ is strictly smaller in growth), $f=\omega(g)$ if $f/g\to\infty$.

**Legend.** $f(n)$: the cost function being bounded; $g(n)$: the comparison function (for example $n^2$); $c,c_1,c_2$: positive constants chosen by us; $n_0$: the threshold beyond which the inequality holds.

**Graphical meaning.**

```mermaid
flowchart LR
  subgraph "Big-O"
    O1["f(n) stays below c g(n)<br/>for n >= n0"]
  end
  subgraph "Big-Omega"
    O2["f(n) stays above c g(n)<br/>for n >= n0"]
  end
  subgraph "Big-Theta"
    O3["f(n) is between c1 g(n)<br/>and c2 g(n) for n >= n0"]
  end
```

*Reading the diagram.* All three notations compare $f$ against a constant multiple of $g$ beyond some point $n_0$: $O$ gives the ceiling, $\Omega$ the floor, $\Theta$ both. The behaviour for $n<n_0$ is irrelevant.

**Properties.**

| Property | Statement |
|---|---|
| Reflexivity | $f=\Theta(f)$ |
| Symmetry (Theta only) | $f=\Theta(g)\iff g=\Theta(f)$ |
| Transpose symmetry | $f=O(g)\iff g=\Omega(f)$ |
| Transitivity | $f=O(g)$ and $g=O(h)\Rightarrow f=O(h)$ (same for $\Omega,\Theta$) |
| Sum rule | $f_1=O(g_1),f_2=O(g_2)\Rightarrow f_1+f_2=O(\max(g_1,g_2))$ |
| Product rule | $f_1=O(g_1),f_2=O(g_2)\Rightarrow f_1f_2=O(g_1g_2)$ |
| Constants | $c\cdot f=\Theta(f)$ for $c>0$ |
| Polynomials | $a_dn^d+\dots+a_0=\Theta(n^d)$ if $a_d>0$ |
| Logarithm bases | $\log_an=\Theta(\log_bn)$ (they differ by the constant $\log_ba$) |

**Limit test.** If $L=\lim_{n\to\infty}f(n)/g(n)$ exists: $L=0\Rightarrow f=o(g)$ (so $f=O(g)$ but not $\Theta$); $0<L<\infty\Rightarrow f=\Theta(g)$; $L=\infty\Rightarrow f=\omega(g)$.

**Common orders of growth** (slowest to fastest):

| Class | Function | Typical algorithm |
|---|---|---|
| Constant | $O(1)$ | array access, stack push |
| Logarithmic | $O(\log n)$ | binary search, balanced-tree lookup |
| Linear | $O(n)$ | linear search, one pass |
| Linearithmic | $O(n\log n)$ | merge sort, heap sort |
| Quadratic | $O(n^2)$ | selection and insertion sort, double loop |
| Cubic / polynomial | $O(n^3)$, $O(n^k)$ | naive matrix multiplication |
| Exponential | $O(2^n)$, $O(c^n)$ | all subsets, naive Fibonacci |
| Factorial | $O(n!)$ | all permutations, brute-force travelling salesman |

The ordering of the main classes is

$$1\prec\log\log n\prec\log n\prec\sqrt n\prec n\prec n\log n\prec n^2\prec n^3\prec2^n\prec n!$$

where $f\prec g$ means $f=o(g)$. *Example numbers* (verified in Section 5): at $n=20$, $\log_2n=4.3$, $n\log_2n=86.4$, $n^2=400$, $n^3=8000$, $2^n=1{,}048{,}576$, $n!=2{,}432{,}902{,}008{,}176{,}640{,}000$.

*Practical meaning.* If one step takes a nanosecond, an $O(n)$ algorithm on $n=10^6$ takes 1 ms, $O(n\log n)$ about 20 ms, $O(n^2)$ about 17 minutes, and $O(2^n)$ on $n=60$ about 36 years. Exponential algorithms are hopeless beyond a few dozen inputs; polynomial algorithms are called **tractable** (efficient).

### 2.6 Recurrence relations

**Definition.** A **recurrence relation** expresses the cost $T(n)$ of a recursive algorithm in terms of the cost on smaller inputs, together with a **base case**.

**Intuition.** A recursive algorithm solves a problem by solving smaller copies of it and combining the answers. Its cost is therefore "cost of the smaller copies plus the cost of splitting and combining".

**Purpose.** The recurrence converts the recursive structure into an equation; solving it gives the closed-form running time.

**Examples arising from algorithms.**

| Algorithm | Recurrence | Solution |
|---|---|---|
| Factorial / linear recursion | $T(n)=T(n-1)+1$ | $\Theta(n)$ |
| Binary search | $T(n)=T(n/2)+1$ | $\Theta(\log n)$ |
| Merge sort | $T(n)=2T(n/2)+n$ | $\Theta(n\log n)$ |
| Tower of Hanoi | $T(n)=2T(n-1)+1$ | $2^n-1=\Theta(2^n)$ |
| Naive Fibonacci | $T(n)=T(n-1)+T(n-2)+1$ | $\Theta(\varphi^n)$, $\varphi=1.618$ |
| Strassen matrix multiplication | $T(n)=7T(n/2)+n^2$ | $\Theta(n^{\log_27})=\Theta(n^{2.81})$ |
| Quicksort, worst case | $T(n)=T(n-1)+n$ | $\Theta(n^2)$ |
| Quicksort, balanced | $T(n)=2T(n/2)+n$ | $\Theta(n\log n)$ |

A *divide-and-conquer* recurrence has the form $T(n)=aT(n/b)+f(n)$: $a\ge1$ subproblems, each of size $n/b$ with $b>1$, and $f(n)$ the cost of dividing and combining.

```mermaid
flowchart TD
  P["Problem of size n"] --> D["Divide: a subproblems of size n/b"]
  D --> C["Conquer: solve each recursively, a T(n/b)"]
  C --> M["Combine: f(n)"]
  M --> R["T(n) = a T(n/b) + f(n)"]
```

**Methods of solving.**

1. **Substitution:** guess the form of the solution and prove it by induction.
2. **Iteration (expansion):** unroll the recurrence repeatedly and sum the resulting series.
3. **Recursion tree:** draw the calls as a tree, sum the cost per level, then sum over levels.
4. **Master Theorem:** read the answer directly from $a$, $b$ and $f(n)$ for $T(n)=aT(n/b)+f(n)$.

## 3. Detailed Theory and Working Mechanisms

### 3.1 Substitution method

**Procedure.** (1) Guess the bound, for example $T(n)\le c\,n\log_2n$. (2) Assume it holds for all smaller arguments. (3) Substitute into the recurrence and show it holds for $n$ with a suitable constant $c$. (4) Check the base cases and choose $n_0$ so that the induction starts correctly. **When to use:** to *prove* a bound you already suspect (from the recursion tree, say), or when the Master Theorem does not apply.

**Pitfall: strengthen the hypothesis.** For $T(n)=2T(n/2)+1$, guess $T(n)\le cn$. Induction gives $T(n)\le2c(n/2)+1=cn+1$, which is *not* $\le cn$: the proof fails although the claim is true. Strengthen to $T(n)\le cn-b$: then $T(n)\le2(cn/2-b)+1=cn-2b+1\le cn-b$ whenever $b\ge1$. Subtracting a lower-order term makes the induction close.

### 3.2 Iteration (unrolling) method

Replace $T$ on the right with its own definition repeatedly, spot the pattern after $i$ steps, set $i$ so the argument reaches the base case, and sum. *Example:* $T(n)=T(n-1)+n$, $T(1)=1$:

$$T(n)=T(n-2)+(n-1)+n=\dots=T(1)+2+3+\dots+n=\frac{n(n+1)}{2}=\Theta(n^2)$$

### 3.3 Recursion-tree method

Draw the call tree. Level $i$ has $a^i$ nodes, each working on size $n/b^i$ and costing $f(n/b^i)$, so level $i$ costs $a^if(n/b^i)$. The tree has $\log_bn$ levels above the leaves and $a^{\log_bn}=n^{\log_ba}$ leaves. Add the level costs:

$$T(n)=\underbrace{\sum_{i=0}^{\log_bn-1}a^i\,f\!\left(\frac n{b^i}\right)}_{\text{internal levels}}+\underbrace{\Theta\!\left(n^{\log_ba}\right)}_{\text{leaves}}$$

For merge sort with $n=16$ each of the five levels costs 16, so $T(16)=5\times16=80=n\log_2n+n$ (verified in Section 5).

```mermaid
flowchart TD
  R["T(n): cost n"] --> L["T(n/2): cost n/2"]
  R --> RR["T(n/2): cost n/2"]
  L --> LL["T(n/4)"]
  L --> LR["T(n/4)"]
  RR --> RL["T(n/4)"]
  RR --> RRR["T(n/4)"]
```

*Reading the diagram.* Merge sort's recursion tree: level 0 costs $n$, level 1 two nodes of $n/2$ (total $n$), level 2 four nodes of $n/4$ (total $n$), and so on. Every level costs $n$ and there are $\log_2n+1$ of them: total $\Theta(n\log n)$.

### 3.4 The Master Theorem

**Statement.** Let $a\ge1$, $b>1$ be constants, $f(n)$ asymptotically positive, and $T(n)=aT(n/b)+f(n)$ (where $n/b$ may be rounded up or down). Let $c^*=\log_ba$ be the **critical exponent**, and $n^{c^*}$ the **watershed function** (the number of leaves). Then:

| Case | Condition on $f(n)$ | Result | Who dominates |
|---|---|---|---|
| 1 | $f(n)=O(n^{c^*-\varepsilon})$ for some $\varepsilon>0$ | $T(n)=\Theta(n^{c^*})$ | the leaves (work grows down the tree) |
| 2 | $f(n)=\Theta(n^{c^*})$ | $T(n)=\Theta(n^{c^*}\log n)$ | every level equally |
| 3 | $f(n)=\Omega(n^{c^*+\varepsilon})$ for some $\varepsilon>0$ **and** regularity: $a\,f(n/b)\le k\,f(n)$ for some constant $k<1$ and large $n$ | $T(n)=\Theta(f(n))$ | the root (work shrinks down the tree) |

*(Supplementary)* **Extended case 2:** if $f(n)=\Theta(n^{c^*}\log^pn)$ with $p\ge0$, then $T(n)=\Theta(n^{c^*}\log^{p+1}n)$ (this is what the program of Section 5 uses; $p=0$ is the classical case 2).

**Interpretation.** Compare the root's work $f(n)$ with the leaves' work $n^{c^*}$. If the leaves are polynomially larger, they dominate (case 1); if the two match, all $\log n$ levels contribute equally (case 2); if the root is polynomially larger, it dominates (case 3). The theorem is the geometric-series argument of Section 4.1 packaged as a lookup.

**Regularity condition.** For $f(n)=n^k$ with $k>c^*$ the condition holds automatically, with $a\,f(n/b)=a\,n^k/b^k=(a/b^k)f(n)$ and $a/b^k<1$ because $k>\log_ba$. It can fail for oddly oscillating $f$ (for example $f(n)=n(2-\cos n)$ in $T(n)=T(n/2)+f(n)$ falls in no case).

**Cases where the Master Theorem does not apply.**

| Recurrence | Why it fails | How to solve |
|---|---|---|
| $T(n)=2T(n/2)+n/\log n$ | $f$ is smaller than $n^{c^*}=n$ but not by a polynomial factor $n^\varepsilon$: falls in the gap between cases 1 and 2 | iteration: $T(n)/n=T(n/2)/(n/2)+1/\log n$ gives $T(n)=\Theta(n\log\log n)$ |
| $T(n)=2T(n/2)+n\log n$ | between case 2 and case 3 (not polynomially larger); classical theorem silent | extended case 2: $\Theta(n\log^2n)$ |
| $T(n)=T(n/3)+T(2n/3)+n$ | unequal subproblem sizes (not $aT(n/b)$) | recursion tree: $\Theta(n\log n)$ |
| $T(n)=T(n-1)+n$ | subtract-and-conquer, not divide-and-conquer | iteration: $\Theta(n^2)$ |
| $T(n)=0.5\,T(n/2)+n$ | $a<1$ | iteration: $\Theta(n)$ |
| $T(n)=2^nT(n/2)+n^n$ | $a$ is not a constant | other methods |
| $T(n)=T(n/2)-n$ | $f$ is not positive | invalid for cost |
| $T(n)=T(n/2)+n(2-\cos n)$ | case 3 holds in size but regularity fails | substitution |

*(Supplementary)* The **Akra-Bazzi** theorem generalises the Master Theorem to unequal splits $T(n)=\sum_ia_iT(b_in)+f(n)$.

## 4. Mathematical Foundations and Derivations

### 4.1 Derivation of the Master Theorem (for $f(n)=n^k$)

**Setting.** $T(n)=aT(n/b)+n^k$ with $a\ge1$, $b>1$, $k\ge0$, and $n=b^m$ (so $m=\log_bn$). Unrolling $m$ times gives the level-sum above:

$$T(n)=\sum_{i=0}^{m-1}a^i\left(\frac n{b^i}\right)^k+\Theta(a^m)=n^k\sum_{i=0}^{m-1}r^i+\Theta(n^{c^*}),\qquad r=\frac a{b^k}$$

where $r$ is the common ratio of a geometric series, and $a^m=a^{\log_bn}=n^{\log_ba}=n^{c^*}$.

- **Case $r>1$** ($k<c^*$, because $a>b^k$): the series is dominated by its last term, $\sum_{i<m}r^i=\Theta(r^m)$ and $n^kr^m=n^k\cdot\dfrac{a^m}{b^{km}}=n^k\cdot\dfrac{n^{c^*}}{n^k}=n^{c^*}$, so $T(n)=\Theta(n^{c^*})$ (**case 1**).
- **Case $r=1$** ($k=c^*$): each of the $m$ terms equals 1, so $\sum=m=\log_bn$ and $T(n)=\Theta(n^k\log n)=\Theta(n^{c^*}\log n)$ (**case 2**).
- **Case $r<1$** ($k>c^*$): the series converges, $\sum_{i<m}r^i<\dfrac1{1-r}=O(1)$, and the first term dominates, so $T(n)=\Theta(n^k)=\Theta(f(n))$ (**case 3**; the leaf term $n^{c^*}$ is smaller than $n^k$).

This is exactly the three-way split of the theorem, with the geometric-series ratio $r=a/b^k$ deciding which end of the tree dominates.

### 4.2 Proving asymptotic bounds

**(a) $3n^2+10n+5=\Theta(n^2)$.** *Upper bound:* we need $3n^2+10n+5\le4n^2$, i.e. $n^2-10n-5\ge0$, true for $n\ge10.48$, so $c_2=4$, $n_0=11$. *Lower bound:* $3n^2+10n+5\ge3n^2$ for all $n\ge1$: $c_1=3$. Hence $\Theta(n^2)$ with $(c_1,c_2,n_0)=(3,4,11)$. (The program of Section 5 confirms the inequality holds from $n=11$ and fails at $n=10$.)

**(b) $n^2\neq O(n)$.** Suppose $n^2\le c\,n$ for all $n\ge n_0$. Dividing by $n$ gives $n\le c$ for all large $n$, which is false (take $n>\max(c,n_0)$). Hence no constants exist. $\square$

**(c) $2^{n+1}=O(2^n)$ but $2^{2n}\neq O(2^n)$.** $2^{n+1}=2\cdot2^n$ gives $c=2$. For $2^{2n}=(2^n)^2\le c\,2^n$ we would need $2^n\le c$ for all large $n$, false. Exponent *additions* are constant factors; exponent *multiplications* change the base. $\square$

**(d) $\log_an=\Theta(\log_bn)$.** $\log_an=\dfrac{\log_bn}{\log_ba}$, a constant multiple, so the base is irrelevant inside $O$. $\square$

**(e) $\log(n!)=\Theta(n\log n)$.** *Upper:* $n!\le n^n$, so $\log n!\le n\log n$. *Lower:* the top $n/2$ factors of $n!$ are each at least $n/2$, so $n!\ge(n/2)^{n/2}$ and $\log n!\ge\dfrac n2\log\dfrac n2=\dfrac n2(\log n-1)\ge\dfrac n4\log n$ for $n\ge4$. $\square$ (This is the heart of the $\Omega(n\log n)$ comparison-sorting lower bound met later.)

**(f) Sum rule.** $f_1+f_2\le c_1g_1+c_2g_2\le(c_1+c_2)\max(g_1,g_2)$ for $n\ge\max(n_1,n_2)$. So in a sequence of loops the costliest one decides the total: $O(n)+O(n^2)=O(n^2)$. $\square$

**(g) Polynomial of degree $d$.** For $a_d>0$, $\lim_{n\to\infty}\dfrac{a_dn^d+\dots+a_0}{n^d}=a_d\in(0,\infty)$, so by the limit test it is $\Theta(n^d)$. $\square$

### 4.3 Solving $T(n)=2T(n/2)+n$ by substitution

*Claim.* $T(n)\le2n\log_2n$ for all $n\ge2$ when $T(1)=1$ (so $c=2$, $n_0=2$). *Base cases* (the induction cannot start at $n=1$ because $\log_21=0$ would force $T(1)\le0$): $T(2)=2T(1)+2=4\le2\cdot2\cdot1=4$ and $T(3)\le5\le2\cdot3\cdot1.58=9.5$ using $\lfloor3/2\rfloor=1$. *Step:* assume the claim for all smaller values $\ge2$ and use $\lfloor n/2\rfloor\le n/2$; then

$$T(n)\le2\left[2\cdot\frac n2\log_2\frac n2\right]+n=2n(\log_2n-1)+n=2n\log_2n-n\le2n\log_2n$$

so the claim holds. The exact solution for $n=2^m$ is $T(n)=n\log_2n+n$ (checked numerically for $n=2,8,64,1024$ in Section 5), consistent with the bound.

### 4.4 Naive Fibonacci and Tower of Hanoi

*Hanoi:* $T(n)=2T(n-1)+1$, $T(0)=0$. Unrolling: $T(n)=2^nT(0)+(2^{n-1}+\dots+2+1)=2^n-1$. *Fibonacci:* the number of calls $C(n)=C(n-1)+C(n-2)+1$ with $C(0)=C(1)=1$ follows the Fibonacci recurrence plus 1, so $C(n)=2F_{n+1}-1=\Theta(\varphi^n)$; *verified:* $C(10)=177$, $C(30)=2{,}692{,}537$, and $C(30)/C(29)=1.618$, the golden ratio.

## 5. Executable Models

All programs are standard-library Python and were run; the outputs shown are actual outputs.

### 5.1 Counting operations and best, worst and average cases

**Algorithm.** Instrument linear and binary search to count comparisons; count executions of nested and doubling loops and compare with the formulas $n(n-1)/2$ and $\log_2n$. Each call is $O(n)$ or $O(\log n)$.

```python
import math

def linear_search(a, x):
    """Return (index, comparisons)."""
    comps = 0
    for i, v in enumerate(a):
        comps += 1
        if v == x:
            return i, comps
    return -1, comps

def binary_search(a, x):
    lo, hi, comps = 0, len(a) - 1, 0
    while lo <= hi:
        mid = (lo + hi) // 2
        comps += 1
        if a[mid] == x:
            return mid, comps
        if a[mid] < x:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1, comps

n = 1023
a = list(range(n))
best = linear_search(a, a[0])[1]
worst = linear_search(a, -1)[1]
avg = sum(linear_search(a, x)[1] for x in a) / n
print("linear: best", best, "worst", worst, "avg", avg,
      "(n+1)/2 =", (n + 1) / 2)
bw = max(binary_search(a, x)[1] for x in a + [-1])
print("binary: worst", bw, "floor(log2 n)+1 =",
      math.floor(math.log2(n)) + 1)

def nested(n):                         # counts executions of body
    c = 0
    for i in range(n):
        for j in range(i):
            c += 1
    return c

def doubling(n):
    c, i = 0, 1
    while i < n:
        i *= 2
        c += 1
    return c

for n in (4, 8, 16, 32):
    print(n, "nested", nested(n), "n(n-1)/2 =", n * (n - 1) // 2,
          "| doubling", doubling(n), "log2 n =", int(math.log2(n)))
```

Output:

```text
linear: best 1 worst 1023 avg 512.0 (n+1)/2 = 512.0
binary: worst 10 floor(log2 n)+1 = 10
4 nested 6 n(n-1)/2 = 6 | doubling 2 log2 n = 2
8 nested 28 n(n-1)/2 = 28 | doubling 3 log2 n = 3
16 nested 120 n(n-1)/2 = 120 | doubling 4 log2 n = 4
32 nested 496 n(n-1)/2 = 496 | doubling 5 log2 n = 5
```

The measured binary-search worst case is 10 for $n=1023$, equal to $\lfloor\log_2n\rfloor+1$: at most one comparison per halving.

### 5.2 Growth rates and crossover points

```python
import math

print(f"{'n':>4} {'log n':>6} {'n log n':>8} {'n^2':>6} "
      f"{'n^3':>7} {'2^n':>9} {'n!':>19}")
for n in (1, 2, 4, 8, 16, 20):
    print(f"{n:>4} {math.log2(n):>6.1f} {n * math.log2(n):>8.1f} "
          f"{n**2:>6} {n**3:>7} {2**n:>9} {math.factorial(n):>19}")

def first_cross(f, g, limit=10**6):
    """Smallest n where f(n) > g(n) for good (until limit)."""
    last_fail = 0
    for n in range(1, limit):
        if f(n) <= g(n):
            last_fail = n
    return last_fail + 1

print("100 n  vs n^2        : n^2 wins from n =",
      first_cross(lambda n: n * n, lambda n: 100 * n))
print("100 n log n vs n^2   : n^2 wins from n =",
      first_cross(lambda n: n * n,
                  lambda n: 100 * n * math.log2(n), 10**4))
print("n^10 vs 2^n          : 2^n wins from n =",
      first_cross(lambda n: 2**n, lambda n: n**10, 200))
```

Output:

```text
   n  log n  n log n    n^2     n^3       2^n                  n!
   1    0.0      0.0      1       1         2                   1
   2    1.0      2.0      4       8         4                   2
   4    2.0      8.0     16      64        16                  24
   8    3.0     24.0     64     512       256               40320
  16    4.0     64.0    256    4096     65536      20922789888000
  20    4.3     86.4    400    8000   1048576 2432902008176640000
100 n  vs n^2        : n^2 wins from n = 101
100 n log n vs n^2   : n^2 wins from n = 997
n^10 vs 2^n          : 2^n wins from n = 59
```

The crossover points show why the order beats the constant: $100n$ loses to $n^2$ only for $n\le100$; $100n\log_2n$ loses until $n=996$; and $n^{10}$ is beaten by $2^n$ only from $n=59$, after which $2^n$ never lets go.

### 5.3 Verifying witnesses for $O$, $\Omega$ and $\Theta$

**Algorithm.** For a claimed bound $f\le c\,g$ (or $\ge$) from $n_0$, test every $n$ up to a large limit. A finite test cannot *prove* the inequality (the proofs of Section 4.2 do) but quickly *rejects* false claims and confirms witness choices.

```python
import math

def holds(f, g, c, n0, hi=10**4, lower=False):
    """Check f(n) <= c g(n) (or >= c g(n)) for n0 <= n < hi."""
    if lower:
        return all(f(n) >= c * g(n) for n in range(n0, hi))
    return all(f(n) <= c * g(n) for n in range(n0, hi))

f = lambda n: 3 * n * n + 10 * n + 5
g = lambda n: n * n
print("3n^2+10n+5 = O(n^2): c=4,  n0=11 ->", holds(f, g, 4, 11),
      "| n0=10 ->", holds(f, g, 4, 10))
print("3n^2+10n+5 = Omega(n^2): c=3, n0=1 ->",
      holds(f, g, 3, 1, lower=True))
print("so Theta(n^2) with c1=3, c2=4, n0=11")

h = lambda n: n * math.log2(n)
print("n log n = O(n^2): c=1, n0=1 ->",
      holds(h, g, 1, 1))
print("n^2 = O(n log n)? c=1000, n0=1 ->",
      holds(g, h, 1000, 2, hi=10**5))
print("2^(n+1) = O(2^n): c=2 ->",
      holds(lambda n: 2**(n + 1), lambda n: 2**n, 2, 1, hi=60))
print("2^(2n)  = O(2^n)? c=1000 ->",
      holds(lambda n: 2**(2 * n), lambda n: 2**n, 1000, 1, hi=60))
```

Output:

```text
3n^2+10n+5 = O(n^2): c=4,  n0=11 -> True | n0=10 -> False
3n^2+10n+5 = Omega(n^2): c=3, n0=1 -> True
so Theta(n^2) with c1=3, c2=4, n0=11
n log n = O(n^2): c=1, n0=1 -> True
n^2 = O(n log n)? c=1000, n0=1 -> False
2^(n+1) = O(2^n): c=2 -> True
2^(2n)  = O(2^n)? c=1000 -> False
```

### 5.4 Recurrences: Master Theorem, exact values, recursion tree

**Algorithm.** `master` computes $c^*=\log_ba$ and compares it with $k$ to select the case; `T` evaluates the recurrence exactly for $n=b^m$; `tree_levels` lists nodes, size and cost per level of the recursion tree.

```python
import math
from functools import lru_cache

def master(a, b, k, p=0):
    """T(n) = a T(n/b) + Theta(n^k log^p n); a >= 1, b > 1, p >= 0.
    Returns the Theta bound and the case used."""
    crit = math.log(a, b)                  # log_b a
    eps = 1e-9
    def poly(e, q):
        s = "n" if abs(e - 1) < eps else f"n^{e:.3g}"
        if abs(e) < eps:
            s = ""
        lg = "" if q == 0 else (" log n" if q == 1
                                else f" log^{q} n")
        return "Theta(" + (s + lg).strip() + ")" if (s + lg) \
            else "Theta(1)"
    if k < crit - eps:                     # f grows slower
        return poly(crit, 0) + "  case 1"
    if abs(k - crit) <= eps:               # same polynomial order
        return poly(k, p + 1) + "  case 2"
    return poly(k, p) + "  case 3"

cases = [
    ("T(n) = T(n/2) + 1", 1, 2, 0, 0),
    ("T(n) = 2T(n/2) + n", 2, 2, 1, 0),
    ("T(n) = 7T(n/2) + n^2", 7, 2, 2, 0),
    ("T(n) = 3T(n/4) + n^2", 3, 4, 2, 0),
    ("T(n) = 4T(n/2) + n", 4, 2, 1, 0),
    ("T(n) = 2T(n/2) + n log n", 2, 2, 1, 1),
    ("T(n) = 9T(n/3) + n", 9, 3, 1, 0)]
for name, a, b, k, p in cases:
    print(f"{name:26s} {master(a, b, k, p)}")

def T(n, a, b, f):                         # exact recurrence, n=b^m
    @lru_cache(None)
    def go(m):
        return 1 if m == 0 else a * go(m - 1) + f(b ** m)
    return go(round(math.log(n, b)))

print("merge sort, T(1)=1: T(n) = n log2 n + n")
for n in (2, 8, 64, 1024):
    print(n, T(n, 2, 2, lambda x: x), n * int(math.log2(n)) + n)
print("binary search, T(1)=1: T(n) = log2 n + 1")
for n in (2, 8, 1024):
    print(n, T(n, 1, 2, lambda x: 1), int(math.log2(n)) + 1)

def tree_levels(a, b, n, f):
    """Per-level cost of the recursion tree."""
    rows, size, nodes, lvl = [], n, 1, 0
    while size >= 1:
        rows.append((lvl, nodes, size, nodes * f(size)))
        size, nodes, lvl = size / b, nodes * a, lvl + 1
    return rows

print("level nodes size cost  (T=2T(n/2)+n, n=16)")
tot = 0
for lvl, nodes, size, cost in tree_levels(2, 2, 16, lambda x: x):
    print(f"{lvl:5d} {nodes:5d} {size:4.0f} {cost:6.0f}")
    tot += cost
print("total =", tot, "= n log2 n + n")

# substitution check: T(n) = n log2 n + n <= 2 n log2 n for n >= 2
ok = all(n * math.log2(n) + n <= 2 * n * math.log2(n)
         for n in range(2, 5000))
print("T(n) <= 2 n log2 n for 2 <= n < 5000:", ok)

# iteration (unrolling): T(n) = T(n-1) + n, T(1) = 1
def lin(n):
    return 1 if n == 1 else lin(n - 1) + n
print("T(n)=T(n-1)+n:", [lin(n) for n in (1, 2, 3, 4, 10)],
      "= n(n+1)/2:", [n * (n + 1) // 2 for n in (1, 2, 3, 4, 10)])

# Tower of Hanoi: T(n) = 2T(n-1) + 1, T(0) = 0  ->  2^n - 1
def hanoi(n):
    return 0 if n == 0 else 2 * hanoi(n - 1) + 1
print("hanoi:", [hanoi(n) for n in range(1, 7)],
      "= 2^n - 1:", [2**n - 1 for n in range(1, 7)])

# naive Fibonacci: calls C(n) = C(n-1) + C(n-2) + 1, C(0)=C(1)=1
def calls(n):
    return 1 if n <= 1 else calls(n - 1) + calls(n - 2) + 1
print("fib calls:", [calls(n) for n in (5, 10, 20, 30)])
print("ratio C(30)/C(29) =", round(calls(30) / calls(29), 4),
      "(golden ratio 1.6180)")

# unbalanced split: T(n) = T(n/3) + T(2n/3) + n  (not Master form)
@lru_cache(None)
def U(n):
    return 1 if n <= 2 else U(n // 3) + U(n - n // 3) + n
for n in (10**3, 10**4, 10**5, 10**6):
    print(n, U(n), round(U(n) / (n * math.log2(n)), 3))

# T(n) = 2T(n/2) + n/log2 n  ->  T(n)/n = 1 + H_m, m = log2 n
m, t = 20, 1.0
for j in range(1, m + 1):
    t = 2 * t + 2**j / j
print("T(n)/n =", round(t / 2**m, 3), " 1 + H_m =",
      round(1 + sum(1 / j for j in range(1, m + 1)), 3))
```

Output:

```text
T(n) = T(n/2) + 1          Theta(log n)  case 2
T(n) = 2T(n/2) + n         Theta(n log n)  case 2
T(n) = 7T(n/2) + n^2       Theta(n^2.81)  case 1
T(n) = 3T(n/4) + n^2       Theta(n^2)  case 3
T(n) = 4T(n/2) + n         Theta(n^2)  case 1
T(n) = 2T(n/2) + n log n   Theta(n log^2 n)  case 2
T(n) = 9T(n/3) + n         Theta(n^2)  case 1
merge sort, T(1)=1: T(n) = n log2 n + n
2 4 4
8 32 32
64 448 448
1024 11264 11264
binary search, T(1)=1: T(n) = log2 n + 1
2 2 2
8 4 4
1024 11 11
level nodes size cost  (T=2T(n/2)+n, n=16)
    0     1   16     16
    1     2    8     16
    2     4    4     16
    3     8    2     16
    4    16    1     16
total = 80.0 = n log2 n + n
T(n) <= 2 n log2 n for 2 <= n < 5000: True
T(n)=T(n-1)+n: [1, 3, 6, 10, 55] = n(n+1)/2: [1, 3, 6, 10, 55]
hanoi: [1, 3, 7, 15, 31, 63] = 2^n - 1: [1, 3, 7, 15, 31, 63]
fib calls: [15, 177, 21891, 2692537]
ratio C(30)/C(29) = 1.618 (golden ratio 1.6180)
1000 11145 1.118
10000 147464 1.11
100000 1833807 1.104
1000000 21947039 1.101
T(n)/n = 4.598  1 + H_m = 4.598
```

Reading the output: merge sort's exact $T(n)=n\log_2n+n$ for all tested $n$; every level of the tree for $n=16$ costs 16 and the total is 80; the unbalanced recurrence $T(n/3)+T(2n/3)+n$ behaves like $1.10\,n\log_2n$ (the true constant is $\ln2/H\approx1.09$ with $H=-\tfrac13\ln\tfrac13-\tfrac23\ln\tfrac23$), confirming $\Theta(n\log n)$ although the Master Theorem cannot be applied; and $T(n)/n=1+H_m$ for $T(n)=2T(n/2)+n/\log_2n$ confirms $\Theta(n\log\log n)$ (harmonic sum $H_m\approx\ln m$).

## 6. Worked Examples

### Example 1: Counting operations in a code fragment

**Problem.** Find the running time of

```text
count = 0
for i in 1..n:            # loop A
    for j in 1..n:        # loop B
        count += 1
for k in 1..n:            # loop C
    count += 1
j = n
while j > 1:              # loop D
    j = j // 2
```

**Solution.** Loops A and B give $n\cdot n=n^2$ increments; loop C adds $n$; loop D halves $j$ each time and runs $\lfloor\log_2n\rfloor$ times; the initial assignments cost $O(1)$. Total $T(n)=n^2+n+\log_2n+O(1)$. By the sum rule, $T(n)=\Theta(n^2)$. **Interpretation:** only the double loop matters; the other loops are lower-order.

### Example 2: Ordering functions by growth

**Problem.** Arrange in increasing order of growth: $n\log n$, $2^n$, $n^{2}$, $\log n$, $n!$, $n^{1.5}$, $\sqrt n$, $n^3$.

**Solution.** Powers of $n$ order by exponent ($\sqrt n=n^{0.5}<n^{1.5}<n^2<n^3$); $\log n$ is below every positive power; $n\log n$ lies between $n$ and $n^{1.5}$ (because $\log n=o(n^{0.5})$); exponentials beat polynomials; factorial beats exponentials. Order: $\log n\prec\sqrt n\prec n\log n\prec n^{1.5}\prec n^2\prec n^3\prec2^n\prec n!$. *Check with the limit test:* $\lim\dfrac{n\log n}{n^{1.5}}=\lim\dfrac{\log n}{\sqrt n}=0$.

### Example 3: Proving a Big-O bound with explicit constants

**Problem.** Show $5n^2+3n\log n+7=O(n^2)$ and find $c$ and $n_0$.

**Solution.** For $n\ge1$: $\log_2n\le n$, so $3n\log n\le3n^2$; and $7\le7n^2$. Then $5n^2+3n\log n+7\le5n^2+3n^2+7n^2=15n^2$. So $c=15$, $n_0=1$ works. (Tighter constants exist; any valid pair proves the claim.)

### Example 4: Substitution with a strengthened hypothesis

**Problem.** Solve $T(n)=2T(n/2)+1$, $T(1)=1$, by substitution.

**Solution.** The direct guess $T(n)\le cn$ fails, as shown in Section 3.1. Guess $T(n)\le cn-1$ with $c=2$: base $T(1)=1\le2-1=1$ holds. Step: $T(n)\le2(2\cdot n/2-1)+1=2n-1$. So $T(n)\le2n-1$; the exact solution is $T(n)=2n-1$, hence $\Theta(n)$. **Interpretation:** the recurrence describes visiting all nodes of a perfect binary tree with $n$ leaves, which has $2n-1$ nodes.

### Example 5: Iteration method for Hanoi

**Problem.** Solve $T(n)=2T(n-1)+1$, $T(0)=0$.

**Solution.** $T(n)=2T(n-1)+1=2[2T(n-2)+1]+1=4T(n-2)+2+1=8T(n-3)+4+2+1=\dots=2^nT(0)+\sum_{i=0}^{n-1}2^i=2^n-1$. Values $1,3,7,15,31,63$ for $n=1..6$ match the program. Moving 64 disks needs $2^{64}-1\approx1.8\times10^{19}$ moves: exponential growth is unaffordable.

### Example 6: Recursion tree for $T(n)=3T(n/4)+n^2$

**Problem.** Find the asymptotic solution with a recursion tree, then check with the Master Theorem.

**Solution.** Level $i$ has $3^i$ nodes, each of size $n/4^i$ and cost $(n/4^i)^2$; the level cost is $3^i\,n^2/16^i=(3/16)^in^2$. This is a decreasing geometric series with ratio $3/16<1$, so the sum is at most $\dfrac{n^2}{1-3/16}=\dfrac{16}{13}n^2$, and the root alone is $n^2$: $T(n)=\Theta(n^2)$. *Master Theorem:* $c^*=\log_43=0.79$, $f(n)=n^2=\Omega(n^{0.79+\varepsilon})$; regularity: $3(n/4)^2=\tfrac3{16}n^2\le\tfrac3{16}f(n)$, $k=3/16<1$: case 3, $\Theta(n^2)$. **Agreement** confirms the result.

### Example 7: Master Theorem on a list of recurrences

| Recurrence | $a$ | $b$ | $c^*=\log_ba$ | $f(n)$ | Case | Result |
|---|---|---|---|---|---|---|
| $T(n)=T(n/2)+1$ | 1 | 2 | 0 | $n^0$ | 2 | $\Theta(\log n)$ |
| $T(n)=2T(n/2)+n$ | 2 | 2 | 1 | $n$ | 2 | $\Theta(n\log n)$ |
| $T(n)=4T(n/2)+n$ | 4 | 2 | 2 | $n$, below $n^2$ | 1 | $\Theta(n^2)$ |
| $T(n)=7T(n/2)+n^2$ | 7 | 2 | 2.81 | $n^2$, below $n^{2.81}$ | 1 | $\Theta(n^{2.81})$ |
| $T(n)=3T(n/4)+n^2$ | 3 | 4 | 0.79 | $n^2$, above | 3 | $\Theta(n^2)$ |
| $T(n)=9T(n/3)+n$ | 9 | 3 | 2 | $n$, below $n^2$ | 1 | $\Theta(n^2)$ |
| $T(n)=2T(n/2)+n\log n$ | 2 | 2 | 1 | $n\log n$ | extended 2 | $\Theta(n\log^2n)$ |

The program of Section 5.4 reproduces each row.

### Example 8: A recurrence the Master Theorem cannot solve

**Problem.** Solve $T(n)=T(n/3)+T(2n/3)+n$.

**Solution.** The subproblems have different sizes, so the form $aT(n/b)$ does not apply. In the recursion tree every level costs at most $n$ (the sizes of the children sum to the parent's size). The longest path follows the $2n/3$ branch and has $\log_{3/2}n$ levels, so $T(n)=O(n\log n)$; the shortest path has $\log_3n$ levels, all full cost $n$, so $T(n)=\Omega(n\log n)$. Hence $\Theta(n\log n)$, in agreement with the measured ratio $\approx1.10$.

## 7. Comparative Analysis

| | Substitution | Iteration | Recursion tree | Master Theorem |
|---|---|---|---|---|
| Idea | guess, then prove by induction | unroll and sum | sum the per-level cost | classify by $a$, $b$, $f(n)$ |
| Gives | a proved bound | a closed form | a good guess, almost a proof | $\Theta$ directly |
| Handles unequal splits | yes | sometimes | yes | no |
| Effort | needs a guess; pitfalls with lower-order terms | algebra can be messy | drawing and series | minimal |
| Use when | proving or when other methods fail | simple linear recurrences | to build intuition and find the guess | $T(n)=aT(n/b)+f(n)$ fits |

| | $O$ | $\Omega$ | $\Theta$ |
|---|---|---|---|
| Says | at most (ceiling) | at least (floor) | exactly the same rate |
| Typical use | worst-case guarantee | lower bound for a problem | tight analysis |
| Comparable to | $\le$ | $\ge$ | $=$ |

**Commonly confused.** *$O$ versus worst case:* $O$ bounds a function, worst-case describes an input; one can give an $O$ bound on the best case too. *"$f=O(g)$" does not mean tight:* $n=O(n^2)$ is true but loose; use $\Theta$ for tight statements. *Time versus space; auxiliary versus total space; best-case behaviour versus $\Omega$:* $\Omega$ is a lower bound on a function, not the best-case input.

## 8. Real-World Applications and Case Studies

- **Choosing algorithms:** sorting $10^6$ records with an $O(n^2)$ method takes about $10^{12}$ steps (hours) while $O(n\log n)$ takes about $2\times10^7$ (a fraction of a second); the complexity class predicts which will scale.
- **Capacity planning and performance prediction:** if an $O(n\log n)$ job takes 1 s for $10^6$ items, doubling the data will take about 2.1 s, while an $O(n^2)$ job would take 4 s.
- **Cryptography:** security rests on problems with no known polynomial algorithm (the exponential-looking growth of factoring and brute-force key search).
- **Compilers and libraries** document guarantees in asymptotic terms (for example, the standard ordered map is $O(\log n)$ per operation; hash lookup is $O(1)$ on average).
- **Case study, recursion that looks innocent.** Computing Fibonacci numbers recursively takes 2,692,537 calls for $n=30$ and about $3.7\times10^{9}$ for $n=45$; a loop (or memoisation) takes $n$ steps. The recurrence $C(n)=C(n-1)+C(n-2)+1$ predicts this blow-up before anything is run.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** $O(\cdot)$ is an upper bound, not an exact rate. Saying "the algorithm is $O(n^2)$" does not mean it is slow; linear search is $O(n)$ and also $O(n^2)$ and $O(2^n)$. When the exact rate matters, state $\Theta$, and always say *which case* (best, worst, average) the bound refers to.

> **Watch Out:** Master Theorem case checks need a **polynomial** gap. $T(n)=2T(n/2)+n/\log n$ and $T(n)=2T(n/2)+n\log n$ look close to case 2 but are not covered by the classical statement; do not force them into a case. Always check that $a\ge1$ is a constant, that the subproblems have equal size $n/b$, and, in case 3, the regularity condition.

> **Watch Out:** Do not drop constants too early in an *exponent* or a *base*. $2^{n+1}=O(2^n)$ but $2^{2n}\ne O(2^n)$ and $3^n\ne O(2^n)$; and $\log(n^2)=2\log n=\Theta(\log n)$ but $2^{\log n}=n$. Constant factors can be ignored only when they multiply the whole expression.

> **Watch Out:** In the substitution method, an induction that fails by a lower-order term does not mean the bound is wrong. Strengthen the hypothesis (for example $T(n)\le cn-b$), do not weaken it. Also never "prove" $T(n)=O(n)$ by deducing $T(n)\le cn+O(1)$ and calling it done: the constant must be the *same* $c$ throughout the induction.

> **Watch Out:** The loop `for i in 1..n: for j in 1..i:` is $\Theta(n^2)$ (a sum $n(n+1)/2$), and a loop that doubles its index is $\Theta(\log n)$, not $\Theta(n)$. Read the update rule, not the loop count.

## 10. Exam-Oriented Solved Problems

### Q1 Definition

*Define $O$, $\Omega$ and $\Theta$ formally and relate them.* See Section 2.5: $f=O(g)$ if $f\le cg$ for all $n\ge n_0$; $f=\Omega(g)$ if $f\ge cg$; $f=\Theta(g)$ if $c_1g\le f\le c_2g$. $f=\Theta(g)$ iff $f=O(g)$ and $f=\Omega(g)$.

### Q2 Prove or disprove

*Is $2^{n+1}=O(2^n)$? Is $2^{2n}=O(2^n)$?* The first is true with $c=2$ for all $n\ge1$. The second is false: it would need $2^n\le c$ for all large $n$, which no constant satisfies.

### Q3 Time complexity of a code fragment

*Find the complexity of `i=1; while i<n: for j in 1..i: work(); i=2*i`.* The outer loop runs with $i=1,2,4,\dots,2^{m}<n$; the inner loop costs $i$. Total $=1+2+4+\dots+2^{m}=2^{m+1}-1<2n$, so $\Theta(n)$, not $\Theta(n\log n)$: the geometric sum is dominated by its last term.

### Q4 Master Theorem

*Solve (a) $T(n)=8T(n/2)+n^2$; (b) $T(n)=16T(n/4)+n^2$; (c) $T(n)=2T(n/4)+\sqrt n$; (d) $T(n)=T(n/2)+n$.*
(a) $c^*=\log_28=3$, $f=n^2\ll n^3$: case 1, $\Theta(n^3)$. (b) $c^*=\log_416=2$, $f=n^2$: case 2, $\Theta(n^2\log n)$. (c) $c^*=\log_42=0.5$, $f=n^{0.5}$: case 2, $\Theta(\sqrt n\log n)$. (d) $c^*=\log_21=0$, $f=n=\Omega(n^{\varepsilon})$ and regularity $f(n/2)=n/2\le\tfrac12f(n)$: case 3, $\Theta(n)$.

### Q5 Recursion tree

*Draw the recursion tree for $T(n)=2T(n/2)+n^2$ and solve it.* Level $i$ costs $2^i(n/2^i)^2=n^2/2^i$: a decreasing geometric series with sum $<2n^2$ and first term $n^2$, so $T(n)=\Theta(n^2)$. Master Theorem: $c^*=1<2$, regularity $2(n/2)^2=n^2/2\le\tfrac12n^2$: case 3, agreeing.

### Q6 Not Master form

*Solve $T(n)=T(n-1)+\log n$.* Unrolling, $T(n)=\sum_{i=1}^n\log i=\log n!=\Theta(n\log n)$ by Section 4.2(e).

### Q7 Numerical

*An algorithm takes 2 s for $n=1000$. Estimate the time for $n=4000$ if it is $\Theta(n)$, $\Theta(n\log n)$ and $\Theta(n^2)$.* Linear: $2\times4=8$ s. Linearithmic: $2\times4\times\dfrac{\log_24000}{\log_21000}=8\times\dfrac{11.97}{9.97}\approx9.6$ s. Quadratic: $2\times16=32$ s.

### Q8 Analytical

*Why can an algorithm with $\Theta(n^2)$ worst case outperform one with $\Theta(n\log n)$ worst case on small inputs?* Hidden constants and lower-order terms dominate when $n$ is small: for example $0.5n^2$ is less than $50n\log_2n$ up to roughly $n\approx1000$. Practical sort routines therefore switch to insertion sort for tiny subarrays.

## 11. Independent Practice Questions

1. Using the definitions, prove that $7n^3+2n^2\log n=\Theta(n^3)$, giving explicit constants $c_1$, $c_2$ and $n_0$, and show that $n^3\neq O(n^2)$.

2. Determine the time complexity of each fragment in terms of $n$: (a) `for i in 1..n: for j in 1..n: for k in 1..j: work()`; (b) `i = n; while i >= 1: for j in 1..i: work(); i = i // 2`.

3. Solve by the Master Theorem, stating the case, or explain why it does not apply: (a) $T(n)=3T(n/3)+n$; (b) $T(n)=4T(n/2)+n^3$; (c) $T(n)=T(n/2)+T(n/4)+n$; (d) $T(n)=2T(n/2)+n/\log n$.

4. Using the substitution method, prove that $T(n)=T(\lceil n/2\rceil)+1$ with $T(1)=1$ satisfies $T(n)=O(\log n)$, and show where a naive guess $T(n)\le c\log n$ needs care for the base case.

5. A recursive algorithm for problem size $n$ splits it into 5 subproblems of size $n/2$ and spends $\Theta(n^2)$ time to combine. Write its recurrence, solve it with a recursion tree (showing the per-level cost), and compare its running time with an algorithm that makes 4 subproblems of size $n/2$ with a $\Theta(n^2)$ combine step.

## 12. Quick Revision Sheet

**Definitions.**

| Term | Meaning |
|---|---|
| $O(g)$ | $f\le cg$ for $n\ge n_0$ (upper bound) |
| $\Omega(g)$ | $f\ge cg$ for $n\ge n_0$ (lower bound) |
| $\Theta(g)$ | $c_1g\le f\le c_2g$ (tight) |
| Worst / best / average | max / min / expected cost over inputs of size $n$ |
| Auxiliary space | extra memory beyond the input |

**Formulas and facts.**

| Item | Formula |
|---|---|
| Nested triangular loop | $\sum_{i=1}^{n}i=n(n+1)/2$ |
| Doubling loop | $\lceil\log_2n\rceil$ iterations |
| Geometric sum | $\sum_{i=0}^{m}r^i=\dfrac{r^{m+1}-1}{r-1}$ |
| Linear search | best 1, worst $n$, average $(n+1)/2$ |
| Binary search | worst $\lfloor\log_2n\rfloor+1$ |
| Growth order | $1\prec\log n\prec\sqrt n\prec n\prec n\log n\prec n^2\prec n^3\prec2^n\prec n!$ |
| $\log n!$ | $\Theta(n\log n)$ |

**Master Theorem** for $T(n)=aT(n/b)+f(n)$, $c^*=\log_ba$.

| Case | Condition | Result |
|---|---|---|
| 1 | $f=O(n^{c^*-\varepsilon})$ | $\Theta(n^{c^*})$ |
| 2 | $f=\Theta(n^{c^*})$ | $\Theta(n^{c^*}\log n)$ |
| 3 | $f=\Omega(n^{c^*+\varepsilon})$ and $af(n/b)\le kf(n)$, $k<1$ | $\Theta(f)$ |

**Standard solutions.** $T(n)=T(n/2)+1\to\log n$; $2T(n/2)+n\to n\log n$; $T(n-1)+1\to n$; $T(n-1)+n\to n^2$; $2T(n-1)+1\to2^n$; $7T(n/2)+n^2\to n^{2.81}$; $T(n)=T(n/3)+T(2n/3)+n\to n\log n$.

**Methods.** Substitution (guess and induct; strengthen hypothesis); iteration (unroll and sum); recursion tree (sum the levels); Master Theorem (compare $f(n)$ with $n^{c^*}$).

**Traps.** $O$ is not tight; state the case; Master needs polynomial gap, $a\ge1$ constant, equal splits, regularity; subtract-and-conquer recurrences are not Master form; constants in exponents matter.

## 13. Further Reading and Knowledge Connections

**Connections.** Topic 1 (data-structure costs quoted here with $O$); Topic 3 onward (divide-and-conquer algorithms such as merge sort, quicksort, and Strassen's method are analysed with these recurrences); later topics on sorting lower bounds use $\log n!=\Theta(n\log n)$; amortised analysis and NP-completeness extend the cost model.

**Sources.**

- T. H. Cormen, C. E. Leiserson, R. L. Rivest and C. Stein, *Introduction to Algorithms* (chapters on growth of functions and recurrences; the Master Theorem and regularity condition follow its statement).
- J. Kleinberg and E. Tardos, *Algorithm Design* (asymptotic order of growth, recurrences).
- S. Dasgupta, C. Papadimitriou and U. Vazirani, *Algorithms* (divide and conquer and the Master Theorem).
- M. Akra and L. Bazzi, "On the solution of linear recurrence equations", 1998 (the generalisation to unequal splits). *Optional advanced material.*
