# Problem-Solving Strategies

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** Knowing a few algorithms is like owning a few recipes; knowing *strategies* is like knowing how to cook. A strategy is a reusable way of attacking a whole family of problems: split the problem and combine the answers (divide and conquer), always grab the best-looking option (greedy), remember answers to sub-questions you will meet again (dynamic programming), try choices and undo them when they fail (backtracking), or try them while using a quick estimate to skip hopeless branches (branch and bound). Recursion is the language in which most of these are written.

**The problem.** Given a new problem, how do we find an algorithm for it, and how do we know it is correct and efficient? Each strategy comes with a *pattern of design*, a *pattern of proof*, and a *pattern of analysis*.

**Scope (core syllabus).** 4.1 Recursion, 4.2 Divide and conquer, 4.3 Greedy algorithms, 4.4 Dynamic programming, 4.5 Backtracking, 4.6 Branch and bound. The explanatory problems named in the breakdown (Fibonacci, knapsack, matrix-chain multiplication, longest common subsequence, N-Queens, subset sum, graph colouring, permutations) are treated in full; Karatsuba multiplication and the Catalan-number remark are *supplementary*.

**Prerequisites.** Recursion and recurrences, asymptotic notation and the Master Theorem (Topic 2), sorting and searching (Topic 3), trees and graphs (Topic 1).

```mermaid
flowchart TD
  P["Problem-solving strategies"] --> R["4.1 Recursion<br/>the language"]
  P --> DC["4.2 Divide and conquer<br/>independent subproblems"]
  P --> G["4.3 Greedy<br/>locally best choice"]
  P --> DP["4.4 Dynamic programming<br/>overlapping subproblems"]
  P --> BT["4.5 Backtracking<br/>search with undo"]
  P --> BB["4.6 Branch and bound<br/>search with bounds"]
  R --> DC
  R --> DP
  R --> BT
```

**Choosing a strategy.**

```mermaid
flowchart TD
  Q["New problem"] --> A{"Subproblems<br/>independent?"}
  A -->|yes| DC["Divide and conquer"]
  A -->|no, they overlap| B{"Greedy choice<br/>provably safe?"}
  B -->|yes| G["Greedy"]
  B -->|no| C{"Optimal substructure and<br/>polynomially many subproblems?"}
  C -->|yes| DP["Dynamic programming"]
  C -->|no| D{"Optimisation<br/>problem?"}
  D -->|"no (find or count)"| BT["Backtracking"]
  D -->|yes| BB["Branch and bound"]
```

*Reading the diagram.* The tests are asked in the order shown; later strategies are the more expensive fall-backs. Greedy is the cheapest but needs a proof; dynamic programming is exact but needs a small state space; backtracking and branch and bound search exponential spaces and rely on pruning.

## 2. Fundamental Concepts and Definitions

### 2.1 Recursion (4.1)

**Definition.** A function is **recursive** if its definition refers to itself. A recursive solution reduces a problem to one or more **smaller instances of the same problem** plus a little extra work, and stops at instances small enough to answer directly.

**Intuition.** Russian dolls: to count the dolls, count the outer one and then the dolls inside it, stopping when you reach the smallest doll that contains nothing.

**Purpose.** Many problems (trees, divide and conquer, backtracking, mathematical definitions such as $n!$) are *naturally* defined in terms of smaller versions of themselves; recursion expresses the solution in the same shape as the definition.

**Parts of every correct recursion.**

1. **Base case(s):** inputs answered directly, without recursion.
2. **Recursive case:** reduces to one or more calls on *smaller* inputs, then combines the results.
3. **Progress toward termination:** each call must move strictly closer to a base case (a measure such as $n$, the interval length, or $b$ in $\gcd(a,b)$ strictly decreases and is bounded below).

```python
def fact(n):
    if n == 0:                  # base case
        return 1
    return n * fact(n - 1)      # recursive case: n shrinks by 1
```

**Call stack.** Each active call occupies a **stack frame** holding its parameters, local variables and return address; the frames are pushed as calls are made and popped as they return, so the most recent call finishes first (LIFO). `fact(3)` pushes frames for $n=3,2,1,0$, then returns $1,1,2,6$ as the frames pop. The maximum stack depth is the *space cost* of the recursion: $O(n)$ for `fact(n)`, $O(\log n)$ for binary search. Most languages limit the depth (1000 by default in Python); exceeding it raises `RecursionError` (stack overflow).

**Recursion tree.** Drawing each call as a node, with its recursive calls as children, shows the *total work* (the sum over all nodes) and any **repeated subproblems**.

```mermaid
flowchart TD
  F4["fib(4)"] --> F3["fib(3)"]
  F4 --> F2a["fib(2)"]
  F3 --> F2b["fib(2)"]
  F3 --> F1a["fib(1)"]
  F2a --> F1b["fib(1)"]
  F2a --> F0a["fib(0)"]
  F2b --> F1c["fib(1)"]
  F2b --> F0b["fib(0)"]
```

*Reading the diagram.* The calls for $n=4$ form a tree of 9 nodes; `fib(2)` is computed twice and `fib(1)` three times. For larger $n$ this repetition makes the tree exponential in size: `fib(25)` makes 242,785 calls although only 26 different values exist (Section 5.1).

**Types of recursion.**

| Type | Meaning | Example |
|---|---|---|
| Direct | a function calls itself | `fact`, `gcd` |
| Indirect (mutual) | $f$ calls $g$, $g$ calls $f$ | `is_even`/`is_odd` |
| Linear | at most one recursive call per invocation | `fact`, binary search |
| Binary / tree | two (or more) recursive calls | merge sort, `fib` |
| Tail | the recursive call is the last action; no work after it returns | `gcd` |
| Nested | an argument of the recursive call is itself a recursive call | Ackermann function *(supplementary)* |

**Correctness by induction.** To show a recursive function is correct, prove by (strong) induction on the input size: (1) *base case:* it returns the right answer for the smallest inputs; (2) *inductive step:* assuming the recursive calls return the right answers for all smaller inputs, the combination step produces the right answer for the current one; (3) *termination:* the size measure strictly decreases, so a base case is reached. (Worked out in Section 4.1.)

**Recursion to iteration.** Every recursion can be replaced by iteration: (1) **tail recursion** becomes a loop that updates the parameters; (2) **linear recursion with a pending operation** becomes a loop with an accumulator (`fact` as a running product); (3) **tree recursion** needs an **explicit stack** (depth-first traversal) or a **table** (dynamic programming, `fib` as two running variables); (4) breadth-first patterns use a queue.

**Common pitfalls.**

| Pitfall | Effect |
|---|---|
| Missing or unreachable base case | infinite recursion, stack overflow |
| No progress toward the base case (`depth(n+1)`) | same |
| Recomputing overlapping subproblems | exponential time (`fib`) |
| Deep recursion on large inputs | stack overflow where a loop is safe |
| Wrong combination step or off-by-one in the argument | silent wrong answer |
| Mutable shared state not undone between calls | corrupted results (see backtracking) |

### 2.2 Divide and conquer (4.2)

**Definition.** **Divide and conquer** solves a problem by (1) **dividing** it into $a$ smaller subproblems of the same kind, (2) **conquering** each recursively (solving directly when small enough), and (3) **combining** the sub-solutions into the solution of the original.

**Intuition.** To sort a huge pile of exam papers, split it among helpers, let each sort their share, then merge the sorted piles.

**Purpose.** It turns a hard problem into several easier ones, often reducing the cost (merge sort $n\log n$ versus $n^2$) and mapping naturally onto parallel hardware.

**Recurrence formulation.** If dividing into $a$ subproblems of size $n/b$ costs $D(n)$ and combining costs $C(n)$:

$$T(n)=aT(n/b)+D(n)+C(n)=aT(n/b)+f(n),\qquad f(n)=D(n)+C(n)$$

solved by the Master Theorem or recursion tree (Topic 2).

```mermaid
flowchart TD
  P["Problem of size n"] --> D["Divide into a subproblems of size n/b"]
  D --> C1["Conquer subproblem 1"]
  D --> C2["Conquer subproblem 2 ... a"]
  C1 --> M["Combine, cost f(n)"]
  C2 --> M
  M --> S["Solution"]
```

**Examples.** *Merge sort:* divide by index ($O(1)$), combine by merging ($\Theta(n)$): $T(n)=2T(n/2)+n=\Theta(n\log n)$. *Quick sort:* divide by partitioning ($\Theta(n)$), combine is free ($O(1)$): average $\Theta(n\log n)$, worst $\Theta(n^2)$. *Binary search:* divide to one half, no combine: $T(n)=T(n/2)+1=\Theta(\log n)$. *Fast exponentiation:* $x^n=(x^{n/2})^2$ (times $x$ if $n$ odd): $T(n)=T(n/2)+1=\Theta(\log n)$. *Maximum subarray:* best of left half, right half, and the best crossing the midpoint: $T(n)=2T(n/2)+\Theta(n)=\Theta(n\log n)$. *Strassen and Karatsuba (supplementary):* reduce the number of recursive multiplications from 8 to 7 (matrices) and from 4 to 3 (integers), giving $\Theta(n^{\log_27})=\Theta(n^{2.81})$ and $\Theta(n^{\log_23})=\Theta(n^{1.585})$.

**When it works well.**

- The subproblems must be **independent** (they share no sub-subproblems). If they overlap, divide and conquer recomputes them: naive Fibonacci is a "divide and conquer" with *overlapping* subproblems, hence exponential, and dynamic programming is the cure.
- **Combine cost decides the complexity.** With two half-size subproblems, a combine cost of $O(1)$ gives $\Theta(n)$, $O(n)$ gives $\Theta(n\log n)$, and $O(n^2)$ gives $\Theta(n^2)$ (verified in Section 5.2: $T(2^{12})=8191$, $53248$, $33550336$).
- The subproblems should be **balanced**; a split of $1$ versus $n-1$ gives linear recursion depth and (for linear combine) $\Theta(n^2)$.

### 2.3 Greedy algorithms (4.3)

**Definition.** A **greedy algorithm** builds a solution step by step, at each step making the choice that looks best *at that moment* (the locally optimal choice) and never reconsidering it.

**Intuition.** Making change by always giving the largest coin that fits, or packing a suitcase by taking the best value per kilogram first.

**Purpose.** When it works, greedy is the simplest and fastest strategy (usually a sort followed by one pass, $O(n\log n)$). The difficulty is *proving* that local choices lead to a global optimum.

**Two properties that make a greedy algorithm correct.**

1. **Greedy-choice property:** some optimal solution contains the greedy choice; a globally optimal solution can be reached by making a locally optimal choice.
2. **Optimal substructure:** after making the greedy choice, what remains is a smaller instance of the same problem whose optimal solution, combined with the choice, gives an optimal solution of the original.

**Local choice versus global optimum.** The local rule optimises one step; the global objective concerns the whole solution. They agree only when the greedy-choice property holds. For fractional knapsack ("best value per weight first") they agree; for 0/1 knapsack they do not.

**Proof techniques.**

- **Exchange argument:** take any optimal solution $O$; show that the first greedy choice $g$ can replace the corresponding element of $O$ without making $O$ worse, so an optimal solution exists that begins with $g$; repeat inductively. (Used for activity selection, Section 4.3, and scheduling.)
- **Stays-ahead argument:** show that after each step the greedy partial solution is at least as good as the corresponding partial solution of any other algorithm (by an invariant measured step by step), and conclude greedy ends at least as well. (Used for interval scheduling by finish times: after $k$ choices, the greedy finish time is $\le$ the $k$-th finish time of any other schedule.)

**Counterexamples where greedy fails.**

| Problem | Greedy rule | Counterexample |
|---|---|---|
| 0/1 knapsack | best value/weight first | items $(60,10),(100,20),(120,30)$, capacity 50: greedy takes the first two (value 160), optimum is the last two (220) |
| Coin change | largest coin first | coins $\{1,3,4\}$, amount 6: greedy $4+1+1$ (3 coins), optimum $3+3$ (2 coins) |
| Shortest path with negative edges | closest vertex first | Dijkstra can fail with negative weights |

For the coin system $\{1,5,10,25\}$ greedy *is* optimal (63 cents needs 6 coins), so correctness depends on the instance structure.

**Applications connected to the syllabus.**

- **Scheduling:** activity selection (earliest finish time), shortest-job-first (minimum total waiting time), job sequencing with deadlines.
- **Minimum spanning trees:** Kruskal's algorithm (always add the cheapest edge that joins two different components) and Prim's algorithm (always add the cheapest edge leaving the tree); both are greedy and correct because of the *cut property* (the cheapest edge crossing any cut belongs to some MST). The MST algorithms are developed in a later topic; Section 5.3 uses Kruskal as an example.

```mermaid
flowchart LR
  S["Sort candidates<br/>by greedy key"] --> L["Take next candidate"]
  L --> F{"Feasible with<br/>choices so far?"}
  F -->|yes| A["Add it, never undo"]
  F -->|no| X["Skip it"]
  A --> N{"More candidates?"}
  X --> N
  N -->|yes| L
  N -->|no| R["Output the solution"]
```

### 2.4 Dynamic programming (4.4)

**Definition.** **Dynamic programming (DP)** solves a problem by breaking it into **overlapping subproblems**, solving each subproblem **once**, storing its answer in a table, and combining stored answers according to a **recurrence**. It applies to problems with **optimal substructure**.

**Intuition.** Divide and conquer with a notebook: the first time you solve a sub-question, write the answer down; afterwards, look it up instead of recomputing.

**Purpose.** It converts exponential recursion into polynomial time when the number of *distinct* subproblems is polynomial (for example `fib(25)`: 242,785 calls become 26 distinct values).

**The two required properties.**

1. **Optimal substructure:** an optimal solution to the problem contains optimal solutions to its subproblems.
2. **Overlapping subproblems:** the same subproblems are needed many times (otherwise plain divide and conquer suffices).

**Design recipe.**

1. **State:** define what a subproblem is and what its parameters are (for knapsack, $K[i][w]$ = best value using the first $i$ items with capacity $w$).
2. **Recurrence (transition):** express a state in terms of smaller states.
3. **Base cases:** the smallest states, answered directly.
4. **Evaluation order:** an order in which every state's dependencies are already computed (increasing $i$, increasing length).
5. **Answer:** which state holds the final result.
6. **Reconstruction:** if the actual solution (not just its value) is needed, record the choice made at each state, or retrace the table backwards.

**Memoization versus tabulation.**

| | Memoization (top-down) | Tabulation (bottom-up) |
|---|---|---|
| Form | recursion plus a cache | iterative loops filling a table |
| Order | automatic, driven by the recursion | must be chosen by the programmer |
| Computes | only the subproblems actually needed | all subproblems in the table |
| Overhead | recursion calls and stack depth | none; easy to reduce space |
| Risk | recursion-depth limit | computing unneeded states |

Both have the same asymptotic cost: (number of states) $\times$ (cost per transition).

**Classic problems (as explanatory examples).**

| Problem | State | Recurrence | Time | Space |
|---|---|---|---|---|
| Fibonacci | $F[i]$ | $F[i]=F[i-1]+F[i-2]$ | $\Theta(n)$ | $\Theta(n)$ ($O(1)$ with two variables) |
| 0/1 knapsack | $K[i][w]$ | $K[i][w]=\max\big(K[i-1][w],\ K[i-1][w-w_i]+v_i\big)$ | $\Theta(nW)$ | $\Theta(nW)$ |
| Longest common subsequence | $L[i][j]$ for prefixes $x_{1..i}$, $y_{1..j}$ | match: $L[i-1][j-1]+1$; else $\max(L[i-1][j],L[i][j-1])$ | $\Theta(mn)$ | $\Theta(mn)$ |
| Matrix-chain multiplication | $m[i][j]$ for the chain $A_i\cdots A_j$ | $\min_{i\le k<j}\ m[i][k]+m[k+1][j]+p_{i-1}p_kp_j$ | $\Theta(n^3)$ | $\Theta(n^2)$ |
| Minimum-coin change | $dp[a]$ | $\min_c\ dp[a-c]+1$ | $\Theta(nA)$ | $\Theta(A)$ |

$nW$ is **pseudo-polynomial**: polynomial in the *value* of the capacity $W$ but exponential in the number of bits needed to write it down.

```mermaid
flowchart LR
  A["K[i-1][w-w_i]"] --> K["K[i][w]"]
  B["K[i-1][w]"] --> K
  K --> Z["answer: K[n][W]"]
```

*Reading the diagram.* Each knapsack cell depends only on two cells in the previous row, so rows can be filled in increasing order of $i$; the answer is the bottom-right cell.

### 2.5 Backtracking (4.5)

**Definition.** **Backtracking** searches for solutions by building a candidate **one choice at a time**, checking **constraints** after each choice, and **undoing** (backtracking from) a choice as soon as it cannot lead to a valid solution.

**Intuition.** Exploring a maze: at every junction pick a corridor; if it ends in a dead end, return to the junction and try the next corridor.

**Purpose.** For problems where the solution is a sequence of choices (place queens, pick subset members, colour vertices) and no formula or polynomial method is known, backtracking explores the space *systematically* but avoids the parts that cannot succeed.

**State-space tree.** The root is the empty partial solution; each edge is a choice; each node is a partial solution; leaves are complete (valid or invalid) solutions. Backtracking is a **depth-first** traversal of this tree that **prunes** a whole subtree when a node is infeasible.

**Generic template.**

```text
solve(partial):
    if partial is a complete solution:
        record it (or return success)
        return
    for each choice c available at this level:
        if c is feasible with partial:      # prune here
            apply c to partial              # choose
            solve(partial)                  # explore
            undo c                          # backtrack
```

**Feasibility checks and pruning.** A *constraint check* rejects a node that already violates a rule (two queens attacking each other); a *bound check* rejects a node that cannot reach a goal (a subset sum already exceeding the target when the numbers are positive and sorted). Early pruning removes whole subtrees, which is the entire gain over brute force.

**Illustrative problems.**

| Problem | Choice at each level | Constraint | Search space (worst case) |
|---|---|---|---|
| N-Queens | column for the queen in row $r$ | no shared column or diagonal | $n!$ placements (after fixing one per row) |
| Subset sum | include or exclude item $i$ | running sum $\le$ target | $2^n$ subsets |
| Graph colouring | colour of vertex $v$ from $m$ colours | adjacent vertices differ | $m^n$ colourings |
| Permutations | next unused element | not used already | $n!$ permutations |

```mermaid
flowchart TD
  R["[] "] --> A["[1]"]
  R --> B["[2]"]
  R --> C["[3]"]
  A --> A1["[1,2]"]
  A --> A2["[1,3]"]
  A1 --> A12["[1,2,3]"]
  A2 --> A21["[1,3,2]"]
  B --> B1["[2,1]"]
  B --> B2["[2,3]"]
```

*Reading the diagram.* The first part of the permutation state-space tree for $\{1,2,3\}$: each level appends an unused element. A depth-first walk visits $[1],[1,2],[1,2,3]$, records the leaf, **undoes** the last choice, and tries the next branch.

**Worst-case complexity and practical pruning.** In the worst case no pruning happens and the cost is the size of the whole tree: $\Theta(n!)$ for permutations and $N$-queens, $\Theta(2^n)$ for subset sum, $\Theta(m^n)$ for colouring. In practice pruning shrinks this drastically: for 8 queens the search visits only **2057 nodes**, against $8^8=16{,}777{,}216$ unconstrained placements or $8!=40{,}320$ permutations. Good heuristics (try the most constrained variable first, order choices well, sort the input) strengthen the pruning.

### 2.6 Branch and bound (4.6)

**Definition.** **Branch and bound (B&B)** solves **optimisation** problems by exploring a state-space tree (**branching**: splitting a node into sub-cases) while computing, at each node, a **bound** on the best value any solution in its subtree could reach, and **pruning** the node if that bound cannot beat the best complete solution found so far.

**Intuition.** Backtracking asks "is this branch *infeasible*?"; branch and bound also asks "even in the best case, is this branch *worth* exploring?"

**Formulation.** For a maximisation problem: maximise $f(x)$ subject to constraints. Keep an **incumbent** (the best feasible solution found so far, with value $f^*$). For a node $N$, compute an **upper bound** $UB(N)$ such that no solution below $N$ has value $>UB(N)$.

- **Prune** $N$ if $UB(N)\le f^*$ (it cannot improve the incumbent), or if $N$ is infeasible.
- For **minimisation** use a **lower bound** $LB(N)$ and prune if $LB(N)\ge f^*$.
- A good bound is cheap to compute and as tight as possible; a standard source is the **relaxation** of the problem (for 0/1 knapsack, allow fractions: the fractional-knapsack value is an upper bound on the integer optimum).

**Exploration orders.**

| Order | Data structure | Behaviour |
|---|---|---|
| Depth-first | stack (recursion) | low memory; finds feasible incumbents early; may explore poor branches first |
| Breadth-first | queue | explores level by level; high memory |
| Best-first | priority queue keyed on the bound | expands the most promising node first; usually fewest nodes expanded; larger memory |

**Contrast with backtracking.**

| | Backtracking | Branch and bound |
|---|---|---|
| Problem type | find any / all feasible solutions, decision problems | optimisation (best feasible solution) |
| Pruning rule | node violates a constraint (infeasible) | infeasible **or** bound cannot beat the incumbent |
| Extra information | none | bounding function, incumbent value |
| Traversal | depth-first | depth-first, breadth-first or best-first |
| Examples | N-Queens, subset sum, colouring | 0/1 knapsack, travelling salesman, assignment |

```mermaid
flowchart TD
  R["root: UB 76"] --> T["take item 1: UB 76"]
  R --> S["skip item 1: UB 57 (pruned later)"]
  T --> T2["take item 2: infeasible"]
  T --> T3["skip item 2: UB 69"]
  T3 --> U["take item 3: value 65, incumbent = 65"]
  T3 --> V["skip item 3: UB 52 (pruned)"]
```

*Reading the diagram.* Knapsack instance of Section 5.6 (items sorted by value per weight): the incumbent becomes 65 at the third level, after which every open node with bound $\le65$ ($57$ and $52$) is discarded without being expanded.

## 3. Detailed Theory and Working Mechanisms

**How the call stack executes `fact(3)`.** `fact(3)` pushes a frame and calls `fact(2)`, which pushes a frame and calls `fact(1)`, then `fact(0)` returns 1 (base case). The frames now pop in reverse order: `fact(1)` returns $1\cdot1=1$, `fact(2)` returns $2\cdot1=2$, `fact(3)` returns $3\cdot2=6$. The pending multiplications waited on the stack, which is why a tail-recursive rewrite (accumulator parameter) can run in constant stack space where the language supports it (Python does not optimise tail calls).

**Why dynamic programming works.** In a recursion tree with overlapping subproblems the number of nodes is exponential but the number of *distinct* nodes is polynomial. Storing each distinct node's answer replaces repeated work by lookups: the total work is $(\text{number of states})\times(\text{work per state})$.

**Why greedy needs a proof, and DP does not.** Dynamic programming considers *all* options at each state and takes the best, so it is correct by construction whenever the recurrence is correct. Greedy considers *one* option and is correct only if a theorem says that option is safe. This is why greedy is faster and also why it can silently give wrong answers.

**Backtracking as depth-first search with a state.** The mutable state (the partial solution, plus helper sets such as occupied columns) is modified when a choice is made and restored when the call returns; failing to restore it is the most common backtracking bug.

**Branch and bound correctness.** The bound must be *valid* (never underestimate the best value reachable for maximisation, never overestimate for minimisation); a tighter valid bound prunes more, an invalid bound can discard the optimum. The fractional relaxation is valid for 0/1 knapsack because every integer selection is also a feasible fractional selection, so the fractional optimum is at least as large.

## 4. Mathematical Foundations and Derivations

### 4.1 Induction proofs for recursion

**(a) `fact(n)` returns $n!$.** *Base:* $n=0$ returns $1=0!$. *Step:* assume `fact(k)` $=k!$ for all $k<n$ ($n\ge1$); then `fact(n)` $=n\cdot$`fact(n-1)` $=n\cdot(n-1)!=n!$. *Termination:* $n$ strictly decreases through the naturals to 0. $\square$

**(b) Euclid's `gcd(a, b)` terminates and is correct.** The recursion is $\gcd(a,b)=\gcd(b,\ a\bmod b)$ for $b>0$ and $\gcd(a,0)=a$. *Termination:* $a\bmod b<b$, so the second argument strictly decreases through the non-negative integers. *Correctness:* any common divisor of $a$ and $b$ divides $a-qb=a\bmod b$, and any common divisor of $b$ and $a\bmod b$ divides $qb+(a\bmod b)=a$; the two pairs have the same common divisors, hence the same gcd. Example: $\gcd(48,18)=\gcd(18,12)=\gcd(12,6)=\gcd(6,0)=6$. $\square$

**(c) Number of moves in Tower of Hanoi.** Moving $n$ disks takes $T(n)=2T(n-1)+1$ with $T(0)=0$, so $T(n)=2^n-1$ (Topic 2); for $n=3$ the program prints $7$ moves.

### 4.2 Greedy correctness proofs

**(a) Activity selection by earliest finish time (exchange argument).** *Problem:* choose the maximum number of mutually compatible activities (non-overlapping intervals). *Claim:* some optimal solution contains the activity $a_1$ with the earliest finish time. *Proof:* take any optimal solution $O$ with activities sorted by finish time, and let $a_k$ be its first. Since $a_1$ finishes no later than $a_k$ ($f_1\le f_k$), replacing $a_k$ by $a_1$ cannot create an overlap with the rest of $O$ (all other activities in $O$ start at or after $f_k\ge f_1$). The new solution $O'$ has the same size, so it is also optimal and contains $a_1$. *Optimal substructure:* after choosing $a_1$, the remaining problem is the same problem on the activities starting at or after $f_1$; by induction the greedy rule is optimal on it. $\square$ *Time:* $O(n\log n)$ for the sort, $O(n)$ for the scan. *Check:* on the 11-activity instance of Section 5.3 greedy selects 4 activities and brute force confirms 4 is the maximum.

**(b) Shortest job first minimises total waiting time (exchange argument).** For jobs executed in the order $t_{\sigma(1)},\dots,t_{\sigma(n)}$ the total waiting time is $W=\sum_{i=1}^{n}(n-i)\,t_{\sigma(i)}$ (job in position $i$ delays the $n-i$ jobs behind it). *Claim:* $W$ is minimal when $t_{\sigma(1)}\le\dots\le t_{\sigma(n)}$. *Proof:* suppose two adjacent jobs $x$ (first) and $y$ (second) with $x>y$. Swapping them changes $W$ by $(n-i)y+(n-i-1)x-\big[(n-i)x+(n-i-1)y\big]=y-x<0$, so the swap strictly reduces $W$; repeated swaps give sorted order, which is therefore optimal (this is the rearrangement inequality). $\square$ *Check:* jobs $\{6,8,7,3\}$: sorted order waits $0+3+9+16=28$, and brute force over all $24$ orders also gives a minimum of 28.

**(c) Why fractional knapsack greedy is optimal and 0/1 is not.** *Fractional:* if an optimal solution takes less of an item with a higher ratio $v/w$ while holding some of a lower-ratio item, shifting capacity from the lower-ratio to the higher-ratio item increases value with no loss: so an optimal solution fills the highest-ratio items first. *0/1:* the exchange cannot be done in fractions; in the counterexample $(60,10),(100,20),(120,30)$, capacity 50, the ratios $6,5,4$ make greedy take items 1 and 2 (value 160, using 30 of 50) and the remaining capacity 20 cannot hold item 3; the optimum $100+120=220$ requires *rejecting* the best-ratio item.

### 4.3 Deriving the dynamic-programming recurrences

**(a) 0/1 knapsack.** Let $K[i][w]$ be the best value using items $1..i$ with capacity $w$. For item $i$ there are two options: *skip* it, value $K[i-1][w]$; or *take* it (only if $w_i\le w$), value $v_i+K[i-1][w-w_i]$. Since an optimal solution does one of these and its remainder must itself be optimal for the smaller instance (optimal substructure):

$$K[i][w]=\begin{cases}K[i-1][w]&w_i>w\\ \max\big(K[i-1][w],\ K[i-1][w-w_i]+v_i\big)&w_i\le w\end{cases},\qquad K[0][w]=K[i][0]=0$$

where $v_i,w_i$ are the value and weight of item $i$ and $W$ the capacity. The table has $(n+1)(W+1)$ cells, each $O(1)$: time and space $\Theta(nW)$. *Reconstruction:* start at $K[n][W]$; if $K[i][w]\ne K[i-1][w]$ item $i$ was taken: record it and set $w\leftarrow w-w_i$; move to $i-1$.

**(b) Longest common subsequence.** For sequences $X$ ($m$ symbols) and $Y$ ($n$), let $L[i][j]$ be the LCS length of the prefixes $X_i$ and $Y_j$. If $x_i=y_j$, the last symbols can be matched, and the rest must be an LCS of $X_{i-1},Y_{j-1}$: $L[i][j]=L[i-1][j-1]+1$. Otherwise at least one of $x_i,y_j$ is not in the LCS: $L[i][j]=\max(L[i-1][j],L[i][j-1])$. Base: $L[0][j]=L[i][0]=0$. Time and space $\Theta(mn)$.

**(c) Matrix-chain multiplication.** Multiplying $A_i\cdots A_j$ ($A_k$ is $p_{k-1}\times p_k$) with the last multiplication splitting at $k$ costs $m[i][k]+m[k+1][j]+p_{i-1}p_kp_j$ (the two sub-products, then multiplying a $p_{i-1}\times p_k$ matrix by a $p_k\times p_j$ one). Taking the best $k$:

$$m[i][j]=\min_{i\le k<j}\Big(m[i][k]+m[k+1][j]+p_{i-1}\,p_k\,p_j\Big),\qquad m[i][i]=0$$

There are $\Theta(n^2)$ subproblems and each tries $O(n)$ splits: $\Theta(n^3)$ time, $\Theta(n^2)$ space. *(Supplementary)* The number of ways to parenthesise $n$ matrices is the Catalan number $C_{n-1}=\dfrac1n\binom{2n-2}{n-1}\sim4^n/n^{1.5}$, so brute force is exponential while DP is cubic.

**(d) Fibonacci.** $F[n]=F[n-1]+F[n-2]$ needs the $n+1$ distinct values $F[0..n]$, each $O(1)$: $\Theta(n)$ time, versus $\Theta(\varphi^n)$ for plain recursion (the call count $C(n)=2F_{n+1}-1$: $242{,}785$ for $n=25$, but only $2n-1=49$ calls with memoisation).

### 4.4 Size of the backtracking search space

Permutations: level $k$ of the tree has $n!/(n-k)!$ nodes, so the whole tree has $\sum_{k=0}^{n}\dfrac{n!}{(n-k)!}=n!\sum_{j=0}^{n}\dfrac1{j!}\approx e\cdot n!$ nodes. Subset sum / subsets: a binary tree with $2^{n+1}-1$ nodes. $m$-colouring: $\sum_{k=0}^{n}m^k=\dfrac{m^{n+1}-1}{m-1}$ nodes. Pruning does not change these worst-case bounds but changes what is typical: 8-queens visits 2057 nodes (including all recursive calls), 4-queens 17, 6-queens 153.

## 5. Executable Models

All programs are standard-library Python and were run; the outputs shown are the actual outputs.

### 5.1 Recursion

**Algorithm.** `fact` and `gcd` (direct recursion), `is_even`/`is_odd` (indirect), `fib` with and without memoisation (call counts), Tower of Hanoi (move list), an explicit stack replacing recursion in a pre-order traversal, and a deliberately non-terminating recursion.

```python
import sys

def fact(n):                            # direct recursion
    if n == 0:                          # base case
        return 1
    return n * fact(n - 1)              # recursive case, n shrinks

def gcd(a, b):                          # Euclid: b shrinks to 0
    return a if b == 0 else gcd(b, a % b)

def is_even(n):                         # indirect recursion
    return True if n == 0 else is_odd(n - 1)

def is_odd(n):
    return False if n == 0 else is_even(n - 1)

print("fact(5) =", fact(5), " gcd(48, 18) =", gcd(48, 18))
print("is_even(10) =", is_even(10), " is_odd(7) =", is_odd(7))

# call counts: plain recursion vs memoisation
calls = [0]
def fib(n):
    calls[0] += 1
    return n if n < 2 else fib(n - 1) + fib(n - 2)

memo, mcalls = {}, [0]
def fib_memo(n):
    mcalls[0] += 1
    if n not in memo:
        memo[n] = n if n < 2 else fib_memo(n - 1) + fib_memo(n - 2)
    return memo[n]

print("fib(25) =", fib(25), "calls", calls[0],
      "| memo calls", (fib_memo(25), mcalls[0])[1])

def fib_iter(n):                        # recursion -> iteration
    a, b = 0, 1
    for _ in range(n):
        a, b = b, a + b
    return a
print("fib_iter(25) =", fib_iter(25))

def hanoi(n, src, dst, tmp, moves):
    if n == 0:
        return
    hanoi(n - 1, src, tmp, dst, moves)
    moves.append((src, dst))
    hanoi(n - 1, tmp, dst, src, moves)

mv = []
hanoi(3, "A", "C", "B", mv)
print(len(mv), "moves:", " ".join(f"{s}{d}" for s, d in mv))

# explicit stack replaces the call stack (pre-order of a tree)
tree = {1: (2, 3), 2: (4, 5), 3: (None, 6), 4: (None, None),
        5: (None, None), 6: (None, None)}
def pre_rec(n):
    return [] if n is None else [n] + pre_rec(tree[n][0]) \
        + pre_rec(tree[n][1])
def pre_iter(root):
    out, st = [], [root]
    while st:
        n = st.pop()
        if n is None:
            continue
        out.append(n)
        st.append(tree[n][1])           # right first, so left pops
        st.append(tree[n][0])
    return out
print(pre_rec(1), pre_iter(1))

def depth(n):                           # never reaches base case
    return depth(n + 1)
try:
    depth(0)
except RecursionError:
    print("RecursionError, limit =", sys.getrecursionlimit())
```

Output:

```text
fact(5) = 120  gcd(48, 18) = 6
is_even(10) = True  is_odd(7) = True
fib(25) = 75025 calls 242785 | memo calls 49
fib_iter(25) = 75025
7 moves: AC AB CB AC BA BC AC
[1, 2, 4, 5, 3, 6] [1, 2, 4, 5, 3, 6]
RecursionError, limit = 1000
```

`fib(25)` makes 242,785 calls without memoisation and 49 with it ($2n-1$); the explicit-stack traversal gives the same order as the recursive one (right child pushed first so the left child is popped first); the runaway recursion stops at Python's limit of 1000 frames.

### 5.2 Divide and conquer

**Algorithm.** Exponentiation by squaring (one subproblem of half size), maximum subarray by divide and conquer (checked against the linear-time Kadane scan on 200 random arrays), Karatsuba multiplication (three recursive products), and the cost of $T(n)=2T(n/2)+c(n)$ for three combine costs.

```python
import random

def power(x, n):
    """x**n by repeated squaring: T(n) = T(n/2) + O(1)."""
    if n == 0:
        return 1
    half = power(x, n // 2)             # one subproblem, reused
    return half * half if n % 2 == 0 else half * half * x

print("2^30 =", power(2, 30), " 3^13 =", power(3, 13))

def max_subarray(a, lo, hi):
    """Divide and conquer: T(n) = 2T(n/2) + O(n)."""
    if lo == hi:
        return a[lo]
    mid = (lo + hi) // 2
    left = max_subarray(a, lo, mid)
    right = max_subarray(a, mid + 1, hi)
    s, best_l = 0, float("-inf")        # ends at mid
    for i in range(mid, lo - 1, -1):
        s += a[i]
        best_l = max(best_l, s)
    s, best_r = 0, float("-inf")        # starts at mid+1
    for i in range(mid + 1, hi + 1):
        s += a[i]
        best_r = max(best_r, s)
    return max(left, right, best_l + best_r)   # combine step

def kadane(a):
    best = cur = a[0]
    for x in a[1:]:
        cur = max(x, cur + x)
        best = max(best, cur)
    return best

A = [13, -3, -25, 20, -3, -16, -23, 18, 20,
     -7, 12, -5, -22, 15, -4, 7]
print("max subarray D&C:", max_subarray(A, 0, len(A) - 1),
      " Kadane:", kadane(A))
random.seed(2)
ok = all(max_subarray(B, 0, 39) == kadane(B)
         for B in ([random.randint(-9, 9) for _ in range(40)]
                   for _ in range(200)))
print("200 random arrays agree:", ok)

def karatsuba(x, y):
    """Three recursive products instead of four: 3T(n/2) + O(n)."""
    if x < 10 or y < 10:
        return x * y
    m = max(len(str(x)), len(str(y))) // 2
    p = 10 ** m
    a, b = divmod(x, p)
    c, d = divmod(y, p)
    ac, bd = karatsuba(a, c), karatsuba(b, d)
    mid = karatsuba(a + b, c + d) - ac - bd   # = ad + bc
    return ac * p * p + mid * p + bd

x, y = 1234567890123, 9876543210987
print("karatsuba correct:", karatsuba(x, y) == x * y)
import math
print("exponents: naive n^2 vs Karatsuba n^%.3f" % math.log2(3))

# merge-sort combine cost: T(n) = 2T(n/2) + c(n)
def cost(n, combine):
    return 1 if n <= 1 else 2 * cost(n // 2, combine) + combine(n)
for name, f in (("O(1)", lambda n: 1), ("O(n)", lambda n: n),
                ("O(n^2)", lambda n: n * n)):
    print(f"combine {name:7s}",
          [cost(2 ** m, f) for m in (4, 8, 12)])
```

Output:

```text
2^30 = 1073741824  3^13 = 1594323
max subarray D&C: 43  Kadane: 43
200 random arrays agree: True
karatsuba correct: True
exponents: naive n^2 vs Karatsuba n^1.585
combine O(1)    [31, 511, 8191]
combine O(n)    [80, 2304, 53248]
combine O(n^2)  [496, 130816, 33550336]
```

The three cost rows confirm that the combine cost decides the total: for $n=2^{12}=4096$, $O(1)$ combine gives $8191=2n-1$, $O(n)$ gives $53248=n\log_2n+n$, and $O(n^2)$ gives $33{,}550{,}336\approx2n^2$.

### 5.3 Greedy algorithms

**Algorithm.** Activity selection by earliest finish (checked against brute force), fractional versus 0/1 knapsack, the coin-change counterexample, Kruskal's minimum spanning tree with union-find, and shortest-job-first compared with all permutations.

```python
from itertools import combinations, permutations

def activity_selection(acts):
    """acts: (start, finish). Greedy: earliest finish time first."""
    chosen, last = [], float("-inf")
    for s, f in sorted(acts, key=lambda a: a[1]):
        if s >= last:
            chosen.append((s, f)); last = f
    return chosen

acts = [(1, 4), (3, 5), (0, 6), (5, 7), (3, 9), (5, 9), (6, 10),
        (8, 11), (8, 12), (2, 14), (12, 16)]
g = activity_selection(acts)
print("selected:", g, "count", len(g))

def best_by_brute_force(acts):
    for r in range(len(acts), 0, -1):
        for sub in combinations(acts, r):
            ss = sorted(sub, key=lambda a: a[1])
            if all(ss[i][1] <= ss[i + 1][0]
                   for i in range(len(ss) - 1)):
                return r
print("brute-force optimum:", best_by_brute_force(acts))

def fractional_knapsack(items, cap):
    """items: (value, weight). Greedy by value/weight is optimal."""
    total = 0.0
    for v, w in sorted(items, key=lambda t: t[0] / t[1],
                       reverse=True):
        take = min(w, cap)
        total += v * take / w
        cap -= take
        if cap == 0:
            break
    return total

items = [(60, 10), (100, 20), (120, 30)]
print("fractional (cap 50):", fractional_knapsack(items, 50))

def knapsack01_greedy(items, cap):      # same rule, no fractions
    total = 0
    for v, w in sorted(items, key=lambda t: t[0] / t[1],
                       reverse=True):
        if w <= cap:
            total += v; cap -= w
    return total

def knapsack01_best(items, cap):        # brute force
    best = 0
    for r in range(len(items) + 1):
        for sub in combinations(items, r):
            if sum(w for _, w in sub) <= cap:
                best = max(best, sum(v for v, _ in sub))
    return best
print("0/1 (cap 50): greedy", knapsack01_greedy(items, 50),
      "optimal", knapsack01_best(items, 50))

def greedy_coins(coins, amount):
    n = 0
    for c in sorted(coins, reverse=True):
        n += amount // c
        amount %= c
    return n
print("coins {1,5,10,25}, 63:", greedy_coins([1, 5, 10, 25], 63))
print("coins {1,3,4}, 6: greedy", greedy_coins([1, 3, 4], 6),
      "(4+1+1), optimal 2 (3+3)")

# Kruskal's MST with union-find
def kruskal(n, edges):
    parent = list(range(n))
    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x
    mst, total = [], 0
    for w, u, v in sorted(edges):
        ru, rv = find(u), find(v)
        if ru != rv:                    # edge joins two components
            parent[ru] = rv
            mst.append((u, v, w)); total += w
    return mst, total

E = [(7, 0, 1), (5, 0, 3), (8, 1, 2), (9, 1, 3), (7, 1, 4),
     (5, 2, 4), (15, 3, 4), (6, 3, 5), (8, 4, 5), (9, 4, 6),
     (11, 5, 6)]
mst, total = kruskal(7, E)
print("MST edges (u, v, w):")
for e in mst:
    print(" ", e)
print("MST weight:", total)

# scheduling: shortest job first minimises total waiting time
jobs = [6, 8, 7, 3]
def total_wait(order):
    t = w = 0
    for j in order:
        w += t; t += j
    return w
best = min(total_wait(p) for p in permutations(jobs))
print("SJF order", sorted(jobs), "wait", total_wait(sorted(jobs)),
      "| best of all", best)
```

Output:

```text
selected: [(1, 4), (5, 7), (8, 11), (12, 16)] count 4
brute-force optimum: 4
fractional (cap 50): 240.0
0/1 (cap 50): greedy 160 optimal 220
coins {1,5,10,25}, 63: 6
coins {1,3,4}, 6: greedy 3 (4+1+1), optimal 2 (3+3)
MST edges (u, v, w):
  (0, 3, 5)
  (2, 4, 5)
  (3, 5, 6)
  (0, 1, 7)
  (1, 4, 7)
  (4, 6, 9)
MST weight: 39
SJF order [3, 6, 7, 8] wait 28 | best of all 28
```

Greedy matches the brute-force optimum for activity selection (4) and for job ordering (28), and gives the fractional knapsack optimum of 240, but yields 160 against the true 220 for the 0/1 knapsack and 3 coins against 2 for the coin system $\{1,3,4\}$. The MST has 6 edges for 7 vertices and weight 39.

### 5.4 Dynamic programming

**Algorithm.** Fibonacci (memoised and tabulated), 0/1 knapsack with reconstruction, LCS with reconstruction, matrix-chain multiplication with the optimal parenthesisation, and minimum-coin change.

```python
from functools import lru_cache

# 1. Fibonacci: memoisation (top-down) and tabulation (bottom-up)
@lru_cache(None)
def fib_memo(n):
    return n if n < 2 else fib_memo(n - 1) + fib_memo(n - 2)

def fib_tab(n):
    t = [0, 1] + [0] * max(0, n - 1)
    for i in range(2, n + 1):
        t[i] = t[i - 1] + t[i - 2]
    return t[n]
print("fib(50):", fib_memo(50), fib_tab(50))

# 2. 0/1 knapsack: K[i][w] = best value using first i items, cap w
def knapsack(vals, wts, cap):
    n = len(vals)
    K = [[0] * (cap + 1) for _ in range(n + 1)]
    for i in range(1, n + 1):
        for w in range(cap + 1):
            K[i][w] = K[i - 1][w]                    # skip item i
            if wts[i - 1] <= w:                      # take item i
                K[i][w] = max(K[i][w], vals[i - 1]
                              + K[i - 1][w - wts[i - 1]])
    picked, w = [], cap                      # reconstruction
    for i in range(n, 0, -1):
        if K[i][w] != K[i - 1][w]:
            picked.append(i)
            w -= wts[i - 1]
    return K, sorted(picked)

K, picked = knapsack([60, 100, 120], [10, 20, 30], 50)
print("knapsack value", K[3][50], "items", picked)
K2, p2 = knapsack([40, 42, 25, 12], [4, 7, 5, 3], 10)
print("table rows for cap 0..10:")
for row in K2:
    print(" ", row)
print("value", K2[4][10], "items", p2)

# 3. Longest common subsequence
def lcs(x, y):
    m, n = len(x), len(y)
    L = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            if x[i - 1] == y[j - 1]:
                L[i][j] = L[i - 1][j - 1] + 1
            else:
                L[i][j] = max(L[i - 1][j], L[i][j - 1])
    out, i, j = [], m, n                             # walk back
    while i and j:
        if x[i - 1] == y[j - 1]:
            out.append(x[i - 1]); i -= 1; j -= 1
        elif L[i - 1][j] >= L[i][j - 1]:
            i -= 1
        else:
            j -= 1
    return L[m][n], "".join(reversed(out)), L

n, s, L = lcs("ABCBDAB", "BDCABA")
print("LCS length", n, "one LCS", s)
for row in L:
    print(" ", row)

# 4. Matrix-chain multiplication: dims p, matrix i is p[i-1] x p[i]
def matrix_chain(p):
    n = len(p) - 1
    m = [[0] * (n + 1) for _ in range(n + 1)]
    s = [[0] * (n + 1) for _ in range(n + 1)]
    for length in range(2, n + 1):
        for i in range(1, n - length + 2):
            j = i + length - 1
            m[i][j] = float("inf")
            for k in range(i, j):
                c = m[i][k] + m[k + 1][j] + p[i - 1] * p[k] * p[j]
                if c < m[i][j]:
                    m[i][j], s[i][j] = c, k
    def paren(i, j):
        if i == j:
            return f"A{i}"
        return f"({paren(i, s[i][j])}{paren(s[i][j] + 1, j)})"
    return m[1][n], paren(1, n)

print(matrix_chain([30, 35, 15, 5, 10, 20, 25]))
print(matrix_chain([10, 100, 5, 50]))

# 5. Coin change: DP succeeds where greedy fails
def min_coins(coins, amount):
    INF = float("inf")
    dp = [0] + [INF] * amount
    for a in range(1, amount + 1):
        for c in coins:
            if c <= a and dp[a - c] + 1 < dp[a]:
                dp[a] = dp[a - c] + 1
    return dp[amount]
print("coins {1,3,4}, 6 ->", min_coins([1, 3, 4], 6), "coins")
```

Output:

```text
fib(50): 12586269025 12586269025
knapsack value 220 items [2, 3]
table rows for cap 0..10:
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
  [0, 0, 0, 0, 40, 40, 40, 40, 40, 40, 40]
  [0, 0, 0, 0, 40, 40, 40, 42, 42, 42, 42]
  [0, 0, 0, 0, 40, 40, 40, 42, 42, 65, 65]
  [0, 0, 0, 12, 40, 40, 40, 52, 52, 65, 65]
value 65 items [1, 3]
LCS length 4 one LCS BCBA
  [0, 0, 0, 0, 0, 0, 0]
  [0, 0, 0, 0, 1, 1, 1]
  [0, 1, 1, 1, 1, 2, 2]
  [0, 1, 1, 2, 2, 2, 2]
  [0, 1, 1, 2, 2, 3, 3]
  [0, 1, 2, 2, 2, 3, 3]
  [0, 1, 2, 2, 3, 3, 4]
  [0, 1, 2, 2, 3, 4, 4]
(15125, '((A1(A2A3))((A4A5)A6))')
(7500, '((A1A2)A3)')
coins {1,3,4}, 6 -> 2 coins
```

The knapsack table shows how values only change at "break-even" capacities (for example $K[3][9]=65$ appears when items 1 and 3 fit together, weight $4+5=9$). The matrix-chain result 15125 for dimensions $30,35,15,5,10,20,25$ and the LCS length 4 are the textbook answers.

### 5.5 Backtracking

**Algorithm.** N-Queens with column and diagonal sets, subset sum on sorted numbers with pruning, $m$-colouring of a small graph, and permutation generation, all following the choose-explore-undo template.

```python
# Generic template:  solve(state)
#   if complete: record;  else for each choice:
#       if feasible: choose -> recurse -> UNDO (backtrack)

def n_queens(n):
    cols, d1, d2 = set(), set(), set()
    board, sols, nodes = [], [], [0]
    def place(r):
        nodes[0] += 1
        if r == n:
            sols.append(board[:]); return
        for c in range(n):
            if c in cols or r - c in d1 or r + c in d2:
                continue                       # prune: attacked
            cols.add(c); d1.add(r - c); d2.add(r + c)
            board.append(c)                    # choose
            place(r + 1)                       # explore
            board.pop()                        # undo
            cols.remove(c); d1.remove(r - c); d2.remove(r + c)
    place(0)
    return sols, nodes[0]

for n in (4, 6, 8):
    sols, nodes = n_queens(n)
    print(f"{n}-queens: {len(sols)} solutions, {nodes} nodes;"
          f" first {sols[0]}")
print("naive placements for n=8: 8^8 =", 8 ** 8,
      "| permutations 8! =", 40320)

def subset_sum(nums, target):
    nums = sorted(nums)
    res, chosen, nodes = [], [], [0]
    def go(i, remaining):
        nodes[0] += 1
        if remaining == 0:
            res.append(chosen[:]); return
        if i == len(nums) or nums[i] > remaining:
            return                             # prune (sorted)
        chosen.append(nums[i])
        go(i + 1, remaining - nums[i])         # include
        chosen.pop()
        go(i + 1, remaining)                   # exclude
    go(0, target)
    return res, nodes[0]
print(subset_sum([10, 7, 5, 18, 12, 20, 15], 35))
print("all subsets of 7 items: 2^7 =", 2 ** 7)

def graph_coloring(adj, m):
    n, color, sols = len(adj), [0] * len(adj), []
    def go(v):
        if v == n:
            sols.append(color[:]); return
        for c in range(1, m + 1):
            if all(not (adj[v][u] and color[u] == c)
                   for u in range(v)):         # feasibility check
                color[v] = c
                go(v + 1)
                color[v] = 0                   # undo
    go(0)
    return sols
# 4-cycle plus one chord (vertices 0-1-2-3-0 and 0-2)
adj = [[0, 1, 1, 1], [1, 0, 1, 0], [1, 1, 0, 1], [1, 0, 1, 0]]
print("3-colourings:", len(graph_coloring(adj, 3)),
      "| 2-colourings:", len(graph_coloring(adj, 2)))

def permutations(items):
    res, cur, used = [], [], [False] * len(items)
    def go():
        if len(cur) == len(items):
            res.append(cur[:]); return
        for i, x in enumerate(items):
            if not used[i]:
                used[i] = True; cur.append(x)
                go()
                cur.pop(); used[i] = False     # undo
    go()
    return res
print(permutations([1, 2, 3]))
```

Output:

```text
4-queens: 2 solutions, 17 nodes; first [1, 3, 0, 2]
6-queens: 4 solutions, 153 nodes; first [1, 3, 5, 0, 2, 4]
8-queens: 92 solutions, 2057 nodes; first [0, 4, 7, 5, 2, 6, 1, 3]
naive placements for n=8: 8^8 = 16777216 | permutations 8! = 40320
([[5, 10, 20], [5, 12, 18], [7, 10, 18], [15, 20]], 87)
all subsets of 7 items: 2^7 = 128
3-colourings: 6 | 2-colourings: 0
[[1, 2, 3], [1, 3, 2], [2, 1, 3], [2, 3, 1], [3, 1, 2], [3, 2, 1]]
```

Pruning is dramatic: 8-queens finds all 92 solutions visiting 2057 nodes, against $16.8$ million unconstrained placements. The graph (two triangles sharing an edge) has exactly 6 three-colourings and none with two colours.

### 5.6 Branch and bound

**Algorithm.** 0/1 knapsack by best-first branch and bound: items sorted by value per weight; the bound at a node fills the remaining capacity fractionally; a max-heap keyed on the bound chooses the next node; nodes whose bound is $\le$ the incumbent are discarded.

```python
import heapq

# 0/1 knapsack (maximise). Items sorted by value/weight, descending.
vals = [40, 42, 25, 12]
wts = [4, 7, 5, 3]
cap = 10
order = sorted(range(4), key=lambda i: vals[i] / wts[i],
               reverse=True)
v = [vals[i] for i in order]
w = [wts[i] for i in order]
n = len(v)

def bound(level, value, weight):
    """Optimistic upper bound: fill the rest fractionally."""
    if weight > cap:
        return 0
    b, room, i = value, cap - weight, level
    while i < n and w[i] <= room:
        room -= w[i]; b += v[i]; i += 1
    if i < n:
        b += v[i] * room / w[i]             # fractional part
    return b

def bnb_best_first():
    best, explored = 0, 0
    heap = [(-bound(0, 0, 0), 0, 0, 0)]     # max-heap on bound
    while heap:
        negb, level, value, weight = heapq.heappop(heap)
        if -negb <= best:
            continue                         # prune: cannot beat
        explored += 1
        if level == n:
            continue
        # branch 1: take item `level`
        nw, nv = weight + w[level], value + v[level]
        if nw <= cap:
            best = max(best, nv)             # feasible: update
            heapq.heappush(heap, (-bound(level + 1, nv, nw),
                                  level + 1, nv, nw))
        # branch 2: skip item `level`
        heapq.heappush(heap, (-bound(level + 1, value, weight),
                              level + 1, value, weight))
    return best, explored

def exhaustive():
    nodes = [0]
    def go(level, value, weight):
        nodes[0] += 1
        if weight > cap:
            return 0
        if level == n:
            return value
        return max(go(level + 1, value + v[level],
                      weight + w[level]),
                   go(level + 1, value, weight))
    return go(0, 0, 0), nodes[0]

print("order by ratio (value, weight):", list(zip(v, w)))
print("root bound:", bound(0, 0, 0))
print("branch and bound (best, nodes expanded):", bnb_best_first())
print("exhaustive (best, nodes visited):", exhaustive())

# larger instance: pruning power
import random
random.seed(11)
n = 18
vals = [random.randint(10, 60) for _ in range(n)]
wts = [random.randint(5, 30) for _ in range(n)]
cap = sum(wts) // 3
order = sorted(range(n), key=lambda i: vals[i] / wts[i],
               reverse=True)
v = [vals[i] for i in order]
w = [wts[i] for i in order]
print("n = 18:", bnb_best_first(), "| full tree nodes:",
      2 ** (n + 1) - 1)
```

Output:

```text
order by ratio (value, weight): [(40, 4), (42, 7), (25, 5), (12, 3)]
root bound: 76.0
branch and bound (best, nodes expanded): (65, 4)
exhaustive (best, nodes visited): (65, 23)
n = 18: (358, 82) | full tree nodes: 524287
```

On the four-item instance only 4 nodes are expanded against 23 for exhaustive search. For 18 items the search expands 82 nodes out of a full tree of $524{,}287$ and returns 358, which equals the dynamic-programming optimum.

## 6. Worked Examples

### Example 1: Recursion trace and induction

**Problem.** Trace `fact(4)` and prove it correct.

**Solution.** Calls: `fact(4)`$\to$`fact(3)`$\to$`fact(2)`$\to$`fact(1)`$\to$`fact(0)`. The base case returns 1; returns unwind as $1\cdot1=1$, $2\cdot1=2$, $3\cdot2=6$, $4\cdot6=24$. Stack depth 5, time $\Theta(n)$ multiplications. The proof is Section 4.1(a). **Interpretation:** the pending multiplications live in stack frames; an iterative loop with a running product gives the same answer in $O(1)$ space.

### Example 2: Tower of Hanoi with 3 disks

**Problem.** Move 3 disks from A to C using B.

**Solution.** `hanoi(3, A, C, B)` = `hanoi(2, A, B, C)`, move A$\to$C, `hanoi(2, B, C, A)`. Expanding gives the 7 moves: A$\to$C, A$\to$B, C$\to$B, A$\to$C, B$\to$A, B$\to$C, A$\to$C (the program's list `AC AB CB AC BA BC AC`). $T(n)=2T(n-1)+1=2^n-1=7$.

### Example 3: Greedy activity selection

**Problem.** Select the maximum set of compatible activities from $(1,4),(3,5),(0,6),(5,7),(3,9),(5,9),(6,10),(8,11),(8,12),(2,14),(12,16)$.

**Solution.** The list is already sorted by finish time. Take $(1,4)$ (last finish $=4$). $(3,5)$ starts at $3<4$: skip. $(0,6)$: skip. $(5,7)$ starts at $5\ge4$: take (last finish $=7$). $(3,9),(5,9),(6,10)$ start before 7: skip. $(8,11)$ starts at $8\ge7$: take (last $=11$). $(8,12),(2,14)$: skip. $(12,16)$ starts at $12\ge11$: take. **Result:** $\{(1,4),(5,7),(8,11),(12,16)\}$, 4 activities, matching brute force.

### Example 4: 0/1 knapsack by dynamic programming

**Problem.** Items $(v,w)$: $(40,4),(42,7),(25,5),(12,3)$; capacity 10. Find the maximum value and the chosen items.

**Solution.** The table $K[i][w]$ (columns $w=0..10$):

| $i$ | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1 | 0 | 0 | 0 | 0 | 40 | 40 | 40 | 40 | 40 | 40 | 40 |
| 2 | 0 | 0 | 0 | 0 | 40 | 40 | 40 | 42 | 42 | 42 | 42 |
| 3 | 0 | 0 | 0 | 0 | 40 | 40 | 40 | 42 | 42 | 65 | 65 |
| 4 | 0 | 0 | 0 | 12 | 40 | 40 | 40 | 52 | 52 | 65 | 65 |

Example cell: $K[3][9]=\max(K[2][9],\ K[2][9-5]+25)=\max(42,\ 40+25)=65$. *Reconstruction:* $K[4][10]=K[3][10]$, so item 4 is not taken; $K[3][10]=65\ne K[2][10]=42$: take item 3, $w=10-5=5$; $K[2][5]=K[1][5]=40$: skip item 2; $K[1][5]=40\ne K[0][5]$: take item 1. **Answer: value 65 with items 1 and 3 (weight 9).** The cost is $(n+1)(W+1)=55$ cells.

### Example 5: Longest common subsequence

**Problem.** Find an LCS of $X=ABCBDAB$ and $Y=BDCABA$.

**Solution.** Fill $L[i][j]$ with the recurrence of Section 4.3(b); the last row of the table is $[0,1,2,2,3,4,4]$, so $L[7][6]=4$. Tracing back from the corner (diagonal when symbols match, otherwise toward the larger neighbour) gives the subsequence $BCBA$ (length 4; $BDAB$ is another LCS). **Check:** $BCBA$ occurs in $X=ABCBDAB$ at positions 2, 3, 4, 6 and in $Y=BDCABA$ at positions 1, 3, 5, 6. Time and space $\Theta(mn)=\Theta(42)$.

### Example 6: Matrix-chain multiplication

**Problem.** Matrices $A_1,A_2,A_3$ of sizes $10\times100$, $100\times5$, $5\times50$: best parenthesisation.

**Solution.** $((A_1A_2)A_3)$: $10\cdot100\cdot5+10\cdot5\cdot50=5000+2500=7500$ multiplications. $(A_1(A_2A_3))$: $100\cdot5\cdot50+10\cdot100\cdot50=25000+50000=75000$. The DP gives $m[1][3]=\min(7500,75000)=7500$, attained at the split $k=2$, that is $(A_1A_2)$ followed by $A_3$, which the program prints as `((A1A2)A3)`. **Interpretation:** the order changes the cost by a factor of 10; for the six-matrix chain with dimensions $30,35,15,5,10,20,25$ the optimum is $15125$ with $((A_1(A_2A_3))((A_4A_5)A_6))$.

### Example 7: 4-Queens by backtracking

**Problem.** Place 4 queens on a $4\times4$ board with no two attacking.

**Solution.** Place one queen per row, trying columns left to right and pruning columns and diagonals already attacked. Row 0, column 0: row 1 can use only columns 2 or 3; column 2 leaves no safe square in row 2 (dead end, **backtrack**); column 3 allows row 2 column 1, then row 3 has no safe square (dead end). So column 0 fails in row 0. Row 0, column 1: row 1 must use column 3; row 2, column 0 is safe; row 3, column 2 is safe: **solution** $[1,3,0,2]$. Continuing, the other solution is $[2,0,3,1]$ (its mirror image). The whole search visits **17 nodes** and finds exactly 2 solutions, against $4^4=256$ unconstrained placements.

### Example 8: Subset sum

**Problem.** Find all subsets of $\{10,7,5,18,12,20,15\}$ with sum 35.

**Solution.** Sort to $[5,7,10,12,15,18,20]$ and explore include/exclude, pruning when the next number exceeds the remaining target (valid because the numbers are sorted and positive). The solutions are $\{5,10,20\}$, $\{5,12,18\}$, $\{7,10,18\}$ and $\{15,20\}$; the search visits 87 nodes versus the $2^7=128$ subsets (255 nodes of the full tree).

### Example 9: Branch and bound for knapsack

**Problem.** The instance of Example 4, solved by best-first branch and bound with the fractional bound (items sorted by $v/w$: $(40,4),(42,7),(25,5),(12,3)$, capacity 10).

**Solution.**

| Node (decisions) | Value | Weight | Bound | Action |
|---|---|---|---|---|
| root | 0 | 0 | 76 | expand (root bound: $40+42\cdot\tfrac67=76$) |
| take 1 | 40 | 4 | 76 | expand |
| skip 1 | 0 | 0 | 57 | kept in the heap |
| take 1, take 2 | 82 | 11 | n/a | infeasible, discarded |
| take 1, skip 2 | 40 | 4 | 69 | expand |
| take 1, skip 2, take 3 | 65 | 9 | 69 | feasible, **incumbent = 65**; expand |
| take 1, skip 2, skip 3 | 40 | 4 | 52 | bound $52\le65$: pruned |
| take 1, skip 2, take 3, skip 4 | 65 | 9 | 65 | bound $\le65$: pruned |
| skip 1 | 0 | 0 | 57 | bound $\le65$: pruned |

**Result:** optimum 65, with 4 nodes expanded (root, take 1, take 1/skip 2, and the 65-node), matching the program. *Interpretation:* a good incumbent found early lets every remaining bound ($57$, $52$, $65$) be rejected without exploring below it. Exhaustive search with only the capacity check visits 23 nodes.

## 7. Comparative Analysis

| Strategy | Core idea | Key property needed | Typical cost | Gives optimum? |
|---|---|---|---|---|
| Divide and conquer | split, solve independently, combine | independent subproblems | $\Theta(n\log n)$, $\Theta(\log n)$ etc. by recurrence | yes (when correct) |
| Greedy | best local choice, never undo | greedy-choice + optimal substructure | $O(n\log n)$ (sort + scan) | only with proof |
| Dynamic programming | tabulate overlapping subproblems | optimal substructure + overlap | (states) $\times$ (transition cost) | yes |
| Backtracking | choose, explore, undo, prune infeasible | solution built incrementally with constraints | exponential worst case, often much less | finds all or one valid solution |
| Branch and bound | backtracking + bounds on the objective | a valid bounding function | exponential worst case, often much less | yes (optimum) |

| | Divide and conquer | Dynamic programming | Greedy |
|---|---|---|---|
| Subproblems | independent | overlapping | one remaining subproblem |
| Choices examined | all splits combined | all options per state | one option per step |
| Memory | recursion stack | table of states | $O(1)$ extra after sorting |
| Failure mode | recomputation if subproblems overlap | huge state space | wrong answer if choice unsafe |
| Example | merge sort | knapsack, LCS | activity selection |

| Problem | Right strategy | Wrong-looking shortcut |
|---|---|---|
| Fractional knapsack | greedy by value/weight | DP (works, slower) |
| 0/1 knapsack | DP $\Theta(nW)$ or branch and bound | greedy by ratio (wrong) |
| Minimum coins, arbitrary coin set | DP | greedy (wrong in general) |
| Minimum spanning tree | greedy (Kruskal, Prim) | DP (unnecessary) |
| All solutions of N-Queens | backtracking | brute force over $n^n$ |
| Best tour/assignment under bounds | branch and bound | enumeration |

**Commonly confused.** *Divide and conquer vs DP:* both use recursion; D&C subproblems are independent, DP subproblems overlap, and DP stores answers. *Memoization vs tabulation:* the same recurrence, evaluated top-down with a cache or bottom-up with loops. *Backtracking vs branch and bound:* the latter prunes also by *objective bound*, and applies to optimisation. *Greedy vs DP for knapsack-like problems:* greedy is correct for the fractional version only.

## 8. Real-World Applications and Case Studies

- **Recursion and divide and conquer:** parsing and compilers (recursive descent), file-system traversal, FFT (signal processing), merge sort in libraries, parallel map-reduce style algorithms.
- **Greedy:** Huffman and similar compression codes, network design (MST for cabling or circuit layout), CPU and job scheduling (shortest job first, earliest deadline first), making change in cash registers.
- **Dynamic programming:** diff and version control (LCS), spelling correction (edit distance), sequence alignment in bioinformatics, resource allocation and budgeting (knapsack), query optimisation in databases (join ordering is matrix-chain-like), speech recognition and Viterbi decoding.
- **Backtracking:** Sudoku and constraint solvers, compiler register and timetable colouring, puzzle generation, parsing with ambiguity, exploring game positions.
- **Branch and bound:** integer linear programming solvers, travelling-salesman routing, vehicle scheduling, and any industrial optimisation that must prove optimality.
- **Case study: why the strategy matters.** Computing the 50th Fibonacci number by plain recursion needs about $4\times10^{10}$ calls (hours); memoisation needs 99 calls (microseconds). Making change for 6 units with coins $\{1,3,4\}$ by greedy gives 3 coins, but a 3-line DP gives the optimal 2; and 8-queens by naive enumeration examines $16.8$ million boards, against 2057 nodes with pruning.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** A recursion needs *both* a base case and progress toward it. `depth(n)` that calls `depth(n+1)` has a base case missing; a recursion that shrinks the wrong argument terminates only by crashing with a stack overflow. Check that every call path reaches a base case and that the measure strictly decreases.

> **Watch Out:** Greedy algorithms give *plausible* answers even when wrong, so "it passed my examples" is not proof. Always test the greedy rule against a counterexample search (coins $\{1,3,4\}$, 0/1 knapsack) and justify it with an exchange or stays-ahead argument. Greedy by value/weight is optimal for the fractional knapsack but **not** for 0/1.

> **Watch Out:** Dynamic programming requires *optimal substructure and overlapping subproblems*, and a correct definition of the *state*. A state that omits information the recurrence needs (for example forgetting the remaining capacity in knapsack) silently gives wrong answers. Also remember $\Theta(nW)$ is pseudo-polynomial: it is not polynomial in the input length when $W$ is huge.

> **Watch Out:** In backtracking, forgetting to *undo* the choice (not removing the queen's column and diagonals, not popping the chosen element) corrupts later branches. Choose, explore and undo must be symmetric. Pruning checks also must be *sound*: pruning a branch that could still hold a solution loses answers.

> **Watch Out:** Do not confuse backtracking with branch and bound. Backtracking prunes only infeasible partial solutions; branch and bound also discards feasible ones whose bound cannot beat the incumbent, which needs a *valid* bound (never optimistic in the wrong direction). An invalid bound can prune the optimum.

## 10. Exam-Oriented Solved Problems

### Q1 Definition

*State the two properties a problem must have for dynamic programming and give one example where each fails.* Optimal substructure and overlapping subproblems. Overlap fails for merge sort (independent halves: divide and conquer suffices); optimal substructure fails for the longest *simple* path in a graph (sub-paths of a longest path need not be longest).

### Q2 Recurrence from a program

*Write and solve the recurrence for* `power(x, n)` *(squaring)*. $T(n)=T(\lfloor n/2\rfloor)+O(1)$, so $T(n)=\Theta(\log n)$ (Master Theorem case 2 with $a=1,b=2$). It performs about $\log_2n$ squarings instead of $n-1$ multiplications.

### Q3 Greedy proof

*Prove that choosing the earliest-finishing activity first is optimal.* Section 4.2(a): replace the first activity of any optimal solution by the greedy one (it finishes no later, so no conflict is created), then repeat on the remaining problem by induction.

### Q4 Greedy failure

*Show that greedy by value/weight fails for 0/1 knapsack.* Items $(60,10),(100,20),(120,30)$, capacity 50: ratios $6,5,4$; greedy takes items 1 and 2, value 160; the optimum takes items 2 and 3, value 220.

### Q5 Numerical DP

*Compute the LCS length of* $X=ABCB$ *and* $Y=BCAB$. Table rows (for $X$ prefixes) over $Y=B,C,A,B$: $A:[0,0,0,1,1]$; $AB:[0,1,1,1,2]$; $ABC:[0,1,2,2,2]$; $ABCB:[0,1,2,2,3]$. The length is **3**, for example $BCB$.

### Q6 Memoization

*Why does memoisation reduce `fib(n)` from exponential to linear?* The recursion tree has $\Theta(\varphi^n)$ nodes but only $n+1$ distinct arguments. With a cache each argument is computed once (two lookups each afterwards), so $2n-1$ calls ($49$ for $n=25$) instead of $242{,}785$.

### Q7 Backtracking

*How many solutions does the 4-queens problem have and how does pruning help?* Two ($[1,3,0,2]$ and $[2,0,3,1]$). Without pruning there are $4^4=256$ placements ($4!=24$ with one queen per column); the pruned search visits only 17 nodes.

### Q8 Complexity of matrix-chain

*Why is the matrix-chain DP $\Theta(n^3)$?* There are $\binom n2+n=\Theta(n^2)$ subchains $(i,j)$; each tries $j-i\le n-1$ split points at $O(1)$ cost each, so $\Theta(n^3)$ time and $\Theta(n^2)$ space for the tables $m$ and $s$.

### Q9 Branch and bound versus backtracking

*Why does branch and bound expand fewer nodes than backtracking on knapsack?* After the incumbent 65 is found, nodes with bound $\le65$ ($57$, $52$, $65$) are pruned although they are feasible; backtracking prunes only capacity violations and visits all 23 nodes.

### Q10 Choosing a strategy

*Which strategy: (a) minimum spanning tree; (b) minimum coins for arbitrary denominations; (c) listing all arrangements of 8 queens; (d) best tour in a small travelling-salesman instance with a pruning bound?* (a) Greedy (Kruskal or Prim), by the cut property. (b) Dynamic programming; greedy fails in general. (c) Backtracking. (d) Branch and bound with a lower bound on tour length.

## 11. Independent Practice Questions

1. Write a recursive function that returns the number of paths from the top-left to the bottom-right of an $m\times n$ grid moving only right or down; give its recurrence and recursion tree for a $3\times3$ grid, show the repeated subproblems, and rewrite it with memoisation and then with a table; state the time and space of each version.

2. Given activities with start and finish times $(1,3),(2,5),(4,7),(1,8),(5,9),(8,10),(9,11),(11,14),(13,16)$, apply the greedy algorithm, list the selected set, and prove using an exchange argument that the first greedy choice is safe. Then give a small instance where choosing the *shortest-duration* activity first (a different greedy rule) fails.

3. Solve the 0/1 knapsack with items $(v,w)$: $(10,5),(40,4),(30,6),(50,3)$ and capacity 10: fill the DP table, reconstruct the chosen items, and compare with the greedy value-per-weight answer and with the fractional-knapsack value.

4. Use dynamic programming to find the minimum number of multiplications for the matrix chain with dimensions $5,10,3,12,5,50,6$, giving the cost table $m$, the split table $s$ and the optimal parenthesisation. Explain why the number of subproblems is $\Theta(n^2)$ and the total time $\Theta(n^3)$.

5. Using the backtracking template, list the first two solutions of the 3-colouring of a 5-cycle in the order the algorithm finds them, count the nodes of the state-space tree visited until the first solution, and explain how a branch-and-bound version differs when the task is changed to "minimise the number of colours used".

## 12. Quick Revision Sheet

| Strategy | Pattern | Proof / analysis | Examples |
|---|---|---|---|
| Recursion | base case + smaller recursive case + progress | induction on size; stack depth = space | factorial, gcd, Hanoi $2^n-1$ |
| Divide and conquer | divide, conquer, combine | $T(n)=aT(n/b)+f(n)$, Master Theorem | merge sort, binary search, quick sort, power |
| Greedy | locally best choice, no undo | exchange argument, stays-ahead; needs greedy-choice property + optimal substructure | activity selection, fractional knapsack, Kruskal, SJF |
| DP | state, recurrence, base, order, answer, reconstruct | (#states) $\times$ (transition cost) | Fibonacci, knapsack $nW$, LCS $mn$, matrix chain $n^3$ |
| Backtracking | choose, explore, undo, prune infeasible | tree size: $n!$, $2^n$, $m^n$ | N-Queens, subset sum, colouring, permutations |
| Branch and bound | backtracking + bound vs incumbent | valid bound; prune if $UB\le$ best (max) | knapsack, TSP |

**Key formulas and facts.**

- Hanoi $T(n)=2^n-1$; naive `fib` calls $C(n)=2F_{n+1}-1$; memoised calls $2n-1$.
- Combine cost with $a=b=2$: $O(1)\to\Theta(n)$, $O(n)\to\Theta(n\log n)$, $O(n^2)\to\Theta(n^2)$.
- Knapsack: $K[i][w]=\max(K[i-1][w],\ K[i-1][w-w_i]+v_i)$.
- LCS: match $\to L[i-1][j-1]+1$; else $\max(L[i-1][j],L[i][j-1])$.
- Matrix chain: $m[i][j]=\min_k\ m[i][k]+m[k+1][j]+p_{i-1}p_kp_j$.
- Total waiting time of a job order: $\sum(n-i)t_i$; minimised by increasing $t$.
- Verified values: 8-queens 92 solutions, 2057 nodes; 4-queens 2 solutions, 17 nodes; knapsack example 65; MST weight 39; chain 15125; LCS 4.

**Traps.** Missing base case; greedy without proof (0/1 knapsack, coins $\{1,3,4\}$); DP state missing information; not undoing in backtracking; invalid bounds in branch and bound; $\Theta(nW)$ is pseudo-polynomial.

## 13. Further Reading and Knowledge Connections

**Connections.** Topic 1 (stack and call frames, trees as recursive structures, graphs for MST and colouring); Topic 2 (recurrences and the Master Theorem analyse divide and conquer; the Fibonacci and Hanoi recurrences); Topic 3 (merge sort, quick sort, binary search and quickselect are divide-and-conquer instances; sorting is the first step of most greedy algorithms); later topics (minimum spanning trees and shortest paths use greedy and DP, string algorithms use DP, NP-complete problems motivate backtracking and branch and bound with exponential worst cases).

**Sources.**

- T. H. Cormen, C. E. Leiserson, R. L. Rivest and C. Stein, *Introduction to Algorithms* (chapters on divide and conquer, dynamic programming including LCS and matrix-chain multiplication, and greedy algorithms including activity selection).
- J. Kleinberg and E. Tardos, *Algorithm Design* (greedy exchange and stays-ahead arguments, dynamic programming).
- S. Dasgupta, C. Papadimitriou and U. Vazirani, *Algorithms* (divide and conquer, greedy, dynamic programming, backtracking and branch and bound).
- A. Levitin, *Introduction to the Design and Analysis of Algorithms* (backtracking, branch and bound, the knapsack instance used here).
- A. Karatsuba and Y. Ofman, 1962; V. Strassen, 1969. *Historical context, optional.*
