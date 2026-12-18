# NP-Completeness

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** Some problems are easy to *check* but seem hard to *solve*. Given a filled Sudoku you can verify it in seconds; finding the solution from scratch may take far longer. NP-completeness is the theory of this gap: it classifies problems by how hard they are *relative to each other*, and identifies a large family of problems that are all equally hard, so that a fast algorithm for one would give a fast algorithm for all.

**The problem it addresses.** Up to Topic 5 we designed efficient algorithms. Many natural problems (scheduling, routing, packing, satisfiability) resist every attempt at a polynomial-time algorithm. NP-completeness gives a principled way to say *this problem is as hard as thousands of well-studied ones* and to change strategy accordingly: stop looking for an exact fast algorithm and use exponential exact search on small inputs, heuristics, or approximation.

**Where it fits.** Topic 2 defined polynomial and exponential growth; Topic 4 showed the exponential search strategies (backtracking, branch and bound); Topic 5 provided graphs. This topic explains *why* those exponential strategies are often unavoidable in practice.

**Prerequisites.** Asymptotic notation and polynomial versus exponential growth, graphs, Boolean formulas, the idea of reducing one problem to another.

**Scope (core).** Decision and optimization problems, polynomial-time verification, the classes P, NP, NP-hard and NP-complete, polynomial-time reductions and their direction, how to prove NP-completeness, canonical problems (SAT, 3-SAT, clique, vertex cover, Hamiltonian cycle, subset sum), and the practical consequences. The Cook-Levin theorem is stated, not proved (supplementary).

```mermaid
flowchart TD
  A["NP-completeness"] --> B["Problem forms"]
  A --> C["Classes"]
  A --> D["Reductions"]
  A --> E["Canonical problems"]
  A --> F["Coping strategies"]
  B --> B1["decision vs optimization"]
  B --> B2["certificate + verifier"]
  C --> C1["P"]
  C --> C2["NP"]
  C --> C3["NP-hard"]
  C --> C4["NP-complete = NP and NP-hard"]
  D --> D1["A reduces to B: A <=p B"]
  D --> D2["direction matters"]
  E --> E1["SAT, 3-SAT"]
  E --> E2["Clique, Vertex Cover, Independent Set"]
  E --> E3["Hamiltonian cycle, Subset sum"]
  F --> F1["exact exponential search"]
  F --> F2["heuristics"]
  F --> F3["approximation"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Decision problems, optimization problems and verification

**Definition.** A **decision problem** asks a yes/no question about an input (*Does this graph contain a clique of size $k$?*). An **optimization problem** asks for the best object (*What is the largest clique?*). A **certificate** (witness) for a yes-instance is a piece of evidence, and a **verifier** is an algorithm that takes the input *and* a certificate and checks it. A problem has **polynomial-time verification** if the verifier runs in time polynomial in the size of the input.

**Intuition.** A certificate is the "proof of yes". For satisfiability the certificate is a truth assignment; to *check* it we evaluate the formula, which is fast, even though *finding* it may mean searching $2^n$ assignments.

**Purpose.** The theory is built on decision problems because yes/no answers make classes and reductions precise. This costs little: an optimization problem is at most polynomially harder than its decision version, since (for example) we can binary search on $k$ in "is there a clique of size $\ge k$?". If the decision version is hard, so is the optimization version.

**Working.**

1. Convert the problem to a decision version by adding a threshold $k$.
2. Identify what a certificate for "yes" looks like and how large it is (it must be polynomial in the input size).
3. Write a verifier and bound its running time.

| Problem (decision form) | Certificate | Verification time |
|---|---|---|
| SAT: is the formula satisfiable? | a truth assignment | $O(\text{formula size})$ |
| Clique: is there a clique of size $\ge k$? | $k$ vertices | check $\binom k2$ pairs: $O(k^2)$ |
| Vertex cover: is there a cover of size $\le k$? | the $\le k$ vertices | check every edge: $O(E)$ |
| Hamiltonian cycle: is there a cycle visiting every vertex once? | the vertex order | check $V$ adjacencies: $O(V)$ |
| Subset sum: does a subset sum to $T$? | the chosen elements | add them up: $O(n)$ |

**Important asymmetry.** A certificate proves a *yes*. There is no short certificate known for a *no* (proving that a formula is unsatisfiable seems to need much more than one assignment); this is why NP and its "complement" class are believed to differ.

**Short example.** Program 5.1 verifies each certificate; for the formula $(x_1\lor\neg x_2\lor x_3)(\neg x_1\lor x_2)(x_2\lor x_3)(\neg x_3\lor\neg x_2\lor x_1)$ the assignment $x_1=x_2=\text{T},x_3=\text{F}$ is accepted and $x_1=\text{F},x_2=x_3=\text{T}$ is rejected.

```mermaid
flowchart LR
  I["input x"] --> V{"verifier<br/>poly time"}
  C["certificate c<br/>poly size"] --> V
  V -->|accept| Y["x is a yes-instance"]
  V -->|reject| N["this c proves nothing"]
```

*Reading the diagram.* The verifier receives the instance *and* a candidate proof. Acceptance proves the answer is yes; rejection says only that this particular certificate fails (another might work).

**Practical relevance.** Checking a proposed schedule, circuit configuration or route is routine engineering; the classes below formalise when *finding* one is the hard part.

### 2.2 The classes P, NP, NP-hard and NP-complete

**Definitions.**

- **P** is the class of decision problems solvable by an algorithm in polynomial time, $O(n^c)$ for a constant $c$, where $n$ is the input size.
- **NP** ("nondeterministic polynomial time") is the class of decision problems whose yes-instances have a certificate that can be **verified in polynomial time**. (Equivalently: solvable in polynomial time by a nondeterministic machine that guesses the certificate. The name comes from this machine model, *not* from "non-polynomial".)
- A problem $B$ is **NP-hard** if *every* problem in NP reduces to $B$ in polynomial time. It is at least as hard as everything in NP; it need not be in NP itself and need not be a decision problem (optimization versions such as "find the largest clique" are NP-hard).
- A problem is **NP-complete (NPC)** if it is **both in NP and NP-hard**.

**Intuition.** P is "easy to solve", NP is "easy to check", NP-complete problems are the "hardest problems in NP": all of NP can be translated into any one of them. Solving one NP-complete problem quickly would solve all of NP quickly.

**Purpose and significance.** Because an NP-complete problem is a *universal* hard problem, evidence that it is hard (decades of failed attempts to find fast algorithms) applies to every NP-complete problem at once.

**Properties and relations.**

1. $\mathrm P\subseteq\mathrm{NP}$: if you can solve a problem in polynomial time you can verify by ignoring the certificate and solving it.
2. If *any* NP-complete problem is in P, then $\mathrm P=\mathrm{NP}$. If $\mathrm P\ne\mathrm{NP}$, no NP-complete problem is in P.
3. NP-complete $=\mathrm{NP}\cap\text{NP-hard}$.

**The P versus NP question.** Is $\mathrm P=\mathrm{NP}$? That is, can every problem whose solution is quickly checkable also be quickly solved? **This is unresolved**. Most researchers believe $\mathrm P\ne\mathrm{NP}$, but there is no proof either way; it is one of the Clay Millennium Prize problems. Be careful with the wording (Section 3.3): NP does **not** mean "not solvable", and NP-complete problems *are* solvable, just with no known polynomial-time algorithm.

```mermaid
flowchart TD
  subgraph NPH["NP-hard"]
    subgraph NP["NP"]
      P["P: solvable in polynomial time"]
      NPC["NP-complete = NP and NP-hard"]
    end
    X["NP-hard but not in NP<br/>e.g. optimization versions"]
  end
```

*Reading the diagram.* Assuming $\mathrm P\ne\mathrm{NP}$: P sits inside NP; NP-complete problems are the part of NP that is also NP-hard; NP-hard problems outside NP (such as "find a maximum clique", which is not a yes/no question) lie only in the outer region. If $\mathrm P=\mathrm{NP}$ the P and NP-complete regions would coincide.

**Practical relevance.** Knowing a problem is NP-complete tells you not to waste effort on a polynomial exact algorithm for general instances and to pick a different tool.

### 2.3 Polynomial-time reductions

**Definition.** A **polynomial-time (many-one) reduction** from problem $A$ to problem $B$, written $A\le_pB$, is a function $f$ computable in polynomial time that maps every instance $x$ of $A$ to an instance $f(x)$ of $B$ such that

$$x\in A\iff f(x)\in B$$

(yes-instances map to yes-instances, **no-instances to no-instances**).

**Intuition.** "I can solve $A$ using a solver for $B$": convert my $A$-instance into a $B$-instance, ask the $B$ solver, and report its answer.

**Direction.** $A\le_pB$ means *$B$ is at least as hard as $A$*. Consequences:

- If $B\in\mathrm P$ then $A\in\mathrm P$ (a fast $B$ solver plus a fast conversion gives a fast $A$ solver).
- If $A$ is NP-hard then $B$ is NP-hard (everything reduces to $A$, and $A$ reduces to $B$; reductions compose).

**Working: what to reduce from what.** To show a *new* problem $B$ is hard, reduce a **known NP-complete** problem $A$ **to** $B$ ($A\le_pB$). Reducing in the other direction ($B\le_pA$) only shows that $B$ is no harder than $A$, which proves nothing about hardness.

**Properties.** Reductions are transitive: $A\le_pB$ and $B\le_pC$ give $A\le_pC$ (compose the two polynomial functions; the composition is polynomial). The size of $f(x)$ is polynomial in $|x|$ because computing it takes polynomial time.

**Example.** Finding a *maximum independent set* reduces to finding a *maximum clique*: build the **complement graph** (join exactly the pairs that were not joined); independent sets of $G$ are exactly cliques of the complement.

```mermaid
flowchart LR
  A["instance x of A<br/>(known hard)"] -->|"f: poly-time<br/>conversion"| B["instance f(x) of B"]
  B --> S["solver for B"]
  S --> R["answer for f(x)"]
  R -->|"same answer"| ANS["answer for x"]
```

*Reading the diagram.* A solver for $B$ combined with the conversion $f$ solves $A$. Hence a fast $B$ would make $A$ fast; contrapositively, if $A$ is hard, so is $B$.

### 2.4 Establishing NP-completeness

**Method (two steps).** To prove that a decision problem $B$ is NP-complete:

1. **Membership in NP:** describe a certificate of polynomial size and a polynomial-time verifier.
2. **NP-hardness:** choose a *known* NP-complete problem $A$ and give a polynomial-time reduction $A\le_pB$, proving that it maps yes-instances to yes-instances **and** no-instances to no-instances.

**The starting point (Cook-Levin theorem).** Some first NP-complete problem is needed to start the chain. **Cook-Levin (1971):** SAT is NP-complete. *(Idea, supplementary: any polynomial-time verifier can be encoded as a Boolean circuit/formula that is satisfiable exactly when a good certificate exists.)* Karp (1972) then showed 21 further problems NP-complete by reductions.

```mermaid
flowchart TD
  SAT["SAT (Cook-Levin)"] --> S3["3-SAT"]
  S3 --> CL["Clique"]
  CL --> IS["Independent set"]
  IS --> VC["Vertex cover"]
  S3 --> SS["Subset sum"]
  S3 --> HC["Hamiltonian cycle"]
```

*Reading the diagram.* An arrow $A\to B$ means $A\le_pB$ (a standard textbook chain). Each problem inherits hardness from its parent. Section 4 proves the SAT$\to$3-SAT, 3-SAT$\to$Clique and Clique/Independent set/Vertex cover links; the reductions to Subset sum and Hamiltonian cycle are stated only (their gadgets are long; *supplementary*).

**Common pitfall.** Showing that a problem is *in NP* proves nothing about hardness (every problem in P is in NP), and showing it is *NP-hard* does not place it in NP (membership still needs a verifier).

### 2.5 Canonical NP-complete problems

**SAT and 3-SAT.** A **Boolean formula in conjunctive normal form (CNF)** is an AND of **clauses**, each an OR of **literals** (a variable or its negation). **SAT:** is there a truth assignment making the CNF true? **3-SAT:** the same with exactly 3 literals per clause. SAT and 3-SAT are NP-complete; **2-SAT is in P** (solvable in linear time by implication graphs), a reminder that the clause size matters: the jump from 2 to 3 is the jump from easy to NP-complete. Example: $(x_1\lor x_2\lor x_3)(\neg x_1\lor\neg x_2\lor x_3)(x_1\lor x_2\lor\neg x_3)$ is satisfiable by $x_1=\text{T},x_2=\text{F},x_3=\text{T}$.

**Clique.** Is there a set of $k$ vertices that are pairwise adjacent (a complete subgraph $K_k$)? NP-complete. In NP via the $k$-vertex certificate.

**Independent set.** Is there a set of $k$ pairwise *non-adjacent* vertices? NP-complete; the clique problem on the complement graph.

**Vertex cover.** Is there a set of at most $k$ vertices touching every edge? NP-complete. In a graph on $n$ vertices, $S$ is an independent set iff $V\setminus S$ is a vertex cover, so $\alpha(G)+\tau(G)=n$ (maximum independent set size plus minimum vertex cover size).

**Hamiltonian cycle.** Is there a cycle visiting every vertex exactly once? NP-complete. Contrast with the **Eulerian cycle** (every *edge* exactly once), which is in P (check that all degrees are even and the graph is connected). The related **travelling salesman problem (TSP)** (shortest Hamiltonian tour) is NP-hard.

**Subset sum.** Given integers $a_1,\dots,a_n$ and a target $T$, is there a subset adding to exactly $T$? NP-complete. It has a dynamic-programming algorithm of time $O(nT)$, but this is **pseudo-polynomial**: polynomial in the *value* $T$, exponential in the number of *bits* of $T$ (Section 3.4). The input size is $\Theta(n\log T)$, so $T=2^{b}$ makes the table $2^{b}$ cells large. (Contrast with 0/1 knapsack in Topic 4, which has the same behaviour.)

| Problem | Decision question | Certificate | Notes |
|---|---|---|---|
| 3-SAT | satisfiable? | assignment | 2-SAT is in P |
| Clique | clique of size $\ge k$? | the $k$ vertices | |
| Independent set | independent set of size $\ge k$? | the $k$ vertices | clique on complement |
| Vertex cover | cover of size $\le k$? | the cover | complement of an independent set |
| Hamiltonian cycle | cycle through all vertices? | the tour | Euler cycle is in P |
| Subset sum | subset adds to $T$? | the subset | pseudo-polynomial DP |

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why "polynomial time" is the dividing line

Polynomial time is closed under composition (a polynomial algorithm calling a polynomial subroutine a polynomial number of times is polynomial), independent of the machine model (any two reasonable models simulate each other with polynomial overhead), and in practice separates feasible from infeasible growth: for $n=50$ an $n^3$ algorithm does $1.25\times10^5$ steps, a $2^n$ algorithm about $10^{15}$. The table below uses program 5.1's brute-force counts.

| $n$ | $2^n$ assignments to try |
|---|---|
| 10 | 1,024 |
| 20 | 1,048,576 |
| 30 | 1,073,741,824 |
| 40 | 1,099,511,627,776 |

At $10^9$ steps per second, $n=40$ takes about 18 minutes, $n=60$ about 36 years, which is why brute force is not an answer.

### 3.2 How a reduction is built and checked

Every reduction proof has the same three parts, shown in Section 4 for each reduction:

1. **Construction:** describe the polynomial-time map $x\mapsto f(x)$ (and bound the size of $f(x)$).
2. **Forward direction:** if $x$ is a yes-instance, exhibit a solution of $f(x)$.
3. **Backward direction:** if $f(x)$ is a yes-instance, extract a solution of $x$. (Forgetting this direction is the most common mistake: it is what guarantees no-instances map to no-instances.)

### 3.3 What P versus NP does and does not say

- NP problems are **solvable**: brute-force search over all certificates always works, in exponential time. NP stands for *nondeterministic polynomial*, not "non-polynomial" or "not solvable". Problems that are genuinely unsolvable by any algorithm (the halting problem) are a different matter.
- "NP-complete" does **not** mean "requires exponential time": that is unproven, because $\mathrm P=\mathrm{NP}$ has not been ruled out.
- Hardness is about the **worst case** of general instances. Many instances of NP-complete problems (and SAT in particular, via modern solvers) are solved routinely.
- If $\mathrm P=\mathrm{NP}$, then cryptosystems that rely on hard-to-invert functions would be endangered; if $\mathrm P\ne\mathrm{NP}$, fast exact algorithms for NP-complete problems cannot exist. Neither is known.

### 3.4 Pseudo-polynomial time (why subset sum is not a counterexample)

The DP for subset sum fills a table of size $n\times(T+1)$. Its running time $O(nT)$ is polynomial in the *numeric value* of $T$ but the input encodes $T$ in $b=\lceil\log_2T\rceil$ bits, so the time is $O(n\,2^b)$: exponential in the input size. When numbers are small (bounded by a polynomial in $n$) it is genuinely fast; problems like this are called **weakly NP-complete**, while problems that stay hard even when all numbers are small (like clique, SAT) are **strongly NP-complete**.

### 3.5 Coping with NP-hardness (implications)

| Strategy | Idea | Guarantee | Example |
|---|---|---|---|
| Exact exponential search | backtracking, branch and bound, DP over subsets | optimal, but exponential worst case | Topic 4; $O(2^n)$ subset enumeration |
| Special structure | restrict instances | polynomial on the subclass | 2-SAT; vertex cover on trees; bipartite graphs |
| Heuristics | greedy rules, local search, metaheuristics | none (fast, good in practice) | nearest-neighbour TSP |
| Approximation algorithms | polynomial time with a proven bound on $|\text{answer}|/\text{OPT}$ | ratio $\rho$ | 2-approximation for vertex cover |
| Parameterised algorithms | exponential only in a small parameter $k$ | exact | vertex cover in $O(2^kE)$ *(supplementary)* |
| Pseudo-polynomial DP | polynomial in numeric value | exact | subset sum, knapsack |
| SAT/ILP solvers | clause learning, branch and cut | exact, instance-dependent | industrial verification |

A **$\rho$-approximation** algorithm for a minimisation problem returns a solution of cost at most $\rho\cdot\mathrm{OPT}$ in polynomial time. For vertex cover, take both ends of every edge of a maximal matching: at least one end of each matching edge must be in any cover, so $|C|=2|M|\le2\,\mathrm{OPT}$ (proof in Section 4.5; program 5.4 shows it on 200 random graphs, with a worst observed ratio of 2.0). Some problems (general TSP) cannot be approximated within any constant factor unless $\mathrm P=\mathrm{NP}$ *(supplementary)*.

```mermaid
flowchart TD
  Q["Hard (NP-complete) problem arrives"] --> S{"small instance<br/>or special structure?"}
  S -->|yes| EX["exact: backtracking, DP, solver"]
  S -->|no| G{"need a guarantee?"}
  G -->|yes| AP["approximation algorithm"]
  G -->|no| HE["heuristic / local search"]
```

*Reading the diagram.* A practical decision procedure once NP-completeness is known: exact methods when the instance allows, approximation when a quality guarantee is needed, heuristics when speed matters most.

## 4. Mathematical Foundations and Derivations

### 4.1 $\mathrm P\subseteq\mathrm{NP}$ and consequences of reductions

**Theorem.** $\mathrm P\subseteq\mathrm{NP}$. *Proof.* Let $L\in\mathrm P$ be decided by a polynomial-time algorithm $M$. A verifier for $L$ ignores its certificate and runs $M$ on the input; it runs in polynomial time and accepts exactly the yes-instances. $\square$

**Theorem (transitivity).** If $A\le_pB$ via $f$ and $B\le_pC$ via $g$ then $A\le_pC$ via $g\circ f$. *Proof.* If $f$ runs in $O(n^a)$ then $|f(x)|=O(n^a)$, and $g$ on that input takes $O((n^a)^b)=O(n^{ab})$; and $x\in A\iff f(x)\in B\iff g(f(x))\in C$. $\square$

**Theorem.** If $B$ is NP-complete and $B\in\mathrm P$ then $\mathrm P=\mathrm{NP}$. *Proof.* For any $L\in\mathrm{NP}$, $L\le_pB$; a polynomial algorithm for $B$ composed with the polynomial reduction decides $L$ in polynomial time. $\square$

### 4.2 SAT $\le_p$ 3-SAT

**Claim.** Every CNF formula can be converted in polynomial time to an equisatisfiable formula with exactly 3 literals per clause. **Construction** (one clause $C=(l_1\lor\dots\lor l_k)$ at a time, using fresh variables):

- $k=3$: keep $C$.
- $k=2$: replace with $(l_1\lor l_2\lor a)(l_1\lor l_2\lor\neg a)$.
- $k=1$: replace with $(l_1\lor a\lor b)(l_1\lor a\lor\neg b)(l_1\lor\neg a\lor b)(l_1\lor\neg a\lor\neg b)$.
- $k>3$: replace with the chain
$$(l_1\lor l_2\lor y_1)\,(\neg y_1\lor l_3\lor y_2)\,(\neg y_2\lor l_4\lor y_3)\cdots(\neg y_{k-3}\lor l_{k-1}\lor l_k)$$
where $l_i$ are literals and $y_j$ are new variables (one per link, $k-3$ in total).

**Why it works.** For $k=1,2$ the added clauses cover all assignments of the new variables, so they are satisfied exactly when $l_1\lor l_2$ (or $l_1$) is. For $k>3$: ($\Rightarrow$) if $C$ is satisfied by some $l_i$, set $y_1,\dots,y_{i-2}$ true and $y_{i-1},\dots,y_{k-3}$ false: clauses before the one holding $l_i$ are satisfied by a true $y$, clauses after by a true $\neg y$, and that clause by $l_i$ itself. ($\Leftarrow$) if all literals $l_i$ were false, the first clause forces $y_1$ true, the second then forces $y_2$ true, and so on up to $y_{k-3}$, which makes the last clause $(\neg y_{k-3}\lor l_{k-1}\lor l_k)$ false, a contradiction. So the chain is satisfiable iff $C$ is. The new formula has at most $\max(4,k-2)$ clauses per original clause, so it is polynomial in size. $\square$ *Check (program 5.3):* the clause $(l_1\lor\dots\lor l_5)$ becomes $(1,2,y_6)(\neg y_6,3,y_7)(\neg y_7,4,5)$, and satisfiability was preserved on all 60 random formulas tested.

### 4.3 3-SAT $\le_p$ Clique

**Construction.** Given a 3-CNF formula $\varphi$ with $m$ clauses, build a graph $G$ with one vertex for every *literal occurrence* (a pair: clause number, literal), $3m$ vertices in total. Join two vertices by an edge **iff** (a) they belong to **different clauses**, and (b) the literals are **not contradictory** (not $x$ and $\neg x$). Set $k=m$. This takes $O(m^2)$ time.

**Proof of equivalence.**

- ($\Rightarrow$) If $\varphi$ is satisfiable, pick in every clause one literal that is true under a satisfying assignment. The $m$ chosen vertices lie in different clauses and cannot contradict (all true under one assignment), so they are pairwise adjacent: a clique of size $m$.
- ($\Leftarrow$) If $G$ has a clique of size $m$, its vertices lie in different clauses (no edges inside a clause), so it holds exactly one vertex per clause. No two chosen literals contradict, so set each chosen literal true (consistent) and the remaining variables arbitrarily: every clause has a true literal. $\square$

*Check (program 5.2):* the example $(x_1\lor x_2\lor x_3)(\neg x_1\lor\neg x_2\lor x_3)(x_1\lor x_2\lor\neg x_3)$ gives 9 vertices and 21 edges ($27$ cross-clause pairs minus 6 contradictory pairs), and both the formula and the graph answer yes; the formula and graph answers agreed on 40 of 40 random formulas (37 satisfiable, 3 not), and on the unsatisfiable formula made of all 8 sign patterns.

### 4.4 Clique, Independent Set and Vertex Cover

**Complement graph.** $\bar G$ has the same vertices and exactly the edges absent from $G$. Then $S$ is a clique in $G$ iff $S$ is an independent set in $\bar G$ (a pair is joined in $G$ iff it is not joined in $\bar G$). So Clique $\le_p$ Independent Set (and conversely) in $O(V^2)$ time.

**Independent set and vertex cover.** *Claim:* $S$ is an independent set of $G$ iff $V\setminus S$ is a vertex cover. *Proof.* ($\Rightarrow$) Every edge $(u,v)$ has at most one endpoint in $S$ (else $S$ would contain an edge), so at least one endpoint lies in $V\setminus S$: the set covers the edge. ($\Leftarrow$) If $V\setminus S$ covers every edge, no edge has both ends in $S$. $\square$ Hence $G$ has an independent set of size $\ge k$ iff it has a vertex cover of size $\le n-k$, so Independent set $\le_p$ Vertex cover with the instance $(G,n-k)$ (and Vertex cover is in NP, so it is NP-complete). *Check (program 5.2):* on the 6-vertex graph, maximum independent set 2 and minimum vertex cover 4 add up to $n=6$.

### 4.5 The 2-approximation for vertex cover

**Algorithm.** Repeatedly pick an edge $(u,v)$ whose endpoints are both uncovered, put **both** $u$ and $v$ in the cover $C$, and continue (the chosen edges form a **maximal matching** $M$: no two share a vertex).

**Claim.** $C$ is a vertex cover and $|C|\le2\,\mathrm{OPT}$. *Proof.* Every edge is covered: if an edge were uncovered when the scan ended it could have been added to $M$, contradicting maximality. Since the edges of $M$ are vertex-disjoint and every cover must contain at least one endpoint of each of them, $\mathrm{OPT}\ge|M|$, while $|C|=2|M|$, so $|C|\le2\,\mathrm{OPT}$. $\square$ The bound is tight: in a perfect matching on 8 vertices (4 disjoint edges) the algorithm takes all 8 vertices and $\mathrm{OPT}=4$ (program 5.4).

### 4.6 Pseudo-polynomial subset sum

**Recurrence.** Let $R[s]$ be true if some subset of the elements considered so far sums to $s$. Initially $R[0]=\text{true}$. For each element $a$, update for $s=T$ down to $a$: $R[s]\leftarrow R[s]\ \lor\ R[s-a]$ (descending $s$ so that $a$ is used at most once). The answer is $R[T]$. *Time:* $n$ passes over $T$ cells: $O(nT)$. *Check:* with $\{3,34,4,12,5,2\}$, $T=9$ is reachable ($4+5$ or $3+4+2$), $T=14$ ($12+2$), and $T=30$ is not (the elements $\le30$ sum to 26).

## 5. Executable Models (Python)

The programs use only the standard library. Output is shown below each program and quoted in Section 6.

### 5.1 Certificate verifiers and brute-force growth

```python
from itertools import combinations, product

# Formula = list of clauses; literal +i is x_i, -i is not x_i
def verify_sat(clauses, assign):
    """Certificate: assignment {i: bool}. Time O(#literals)."""
    return all(any(assign[abs(l)] == (l > 0) for l in c)
               for c in clauses)

def verify_clique(adj, S, k):
    S = list(S)
    return len(set(S)) >= k and all(
        v in adj[u] for u, v in combinations(S, 2))

def verify_vc(edges, C, k):
    C = set(C)
    return len(C) <= k and all(u in C or v in C for u, v in edges)

def verify_ham(adj, tour):
    n = len(adj)
    return (sorted(tour) == sorted(adj) and len(tour) == n and
            all(tour[(i + 1) % n] in adj[tour[i]]
                for i in range(n)))

def verify_subset(nums, idx, target):
    return sum(nums[i] for i in set(idx)) == target

F = [[1, -2, 3], [-1, 2], [2, 3], [-3, -2, 1]]
print("SAT ok  :", verify_sat(F, {1: True, 2: True, 3: False}))
print("SAT bad :", verify_sat(F, {1: False, 2: True, 3: True}))
adj = {1: {2, 3}, 2: {1, 3, 4}, 3: {1, 2, 4}, 4: {2, 3}}
print("clique 3:", verify_clique(adj, [1, 2, 3], 3))
print("clique 4:", verify_clique(adj, [1, 2, 3, 4], 4))
E = [(1, 2), (1, 3), (2, 3), (2, 4), (3, 4)]
print("VC {2,3}:", verify_vc(E, [2, 3], 2))
print("VC {1,4}:", verify_vc(E, [1, 4], 2))
print("HC 1-2-4-3:", verify_ham(adj, [1, 2, 4, 3]))
print("HC 1-2-3-4:", verify_ham(adj, [1, 2, 3, 4]))
nums = [3, 34, 4, 12, 5, 2]
print("subset sum 9 {3,4,2}:", verify_subset(nums, [0, 2, 5], 9))

def brute_sat(clauses, n):
    """Search 2^n assignments; count how many were tried."""
    tried = 0
    for bits in product([False, True], repeat=n):
        tried += 1
        if verify_sat(clauses, dict(enumerate(bits, 1))):
            return dict(enumerate(bits, 1)), tried
    return None, tried

print("brute SAT:", brute_sat(F, 3))
print("unsat    :", brute_sat([[1], [-1]], 1))
for n in (10, 20, 30, 40):
    print(f"n={n}: 2^n = {2**n:,} assignments")
```

Output:

```text
SAT ok  : True
SAT bad : False
clique 3: True
clique 4: False
VC {2,3}: True
VC {1,4}: False
HC 1-2-4-3: True
HC 1-2-3-4: False
subset sum 9 {3,4,2}: True
brute SAT: ({1: False, 2: False, 3: True}, 2)
unsat    : (None, 2)
n=10: 2^n = 1,024 assignments
n=20: 2^n = 1,048,576 assignments
n=30: 2^n = 1,073,741,824 assignments
n=40: 2^n = 1,099,511,627,776 assignments
```

*Implementation notes.* Every verifier is a short loop over the certificate: this is "membership in NP" made concrete. `brute_sat` tries all $2^n$ assignments, each checked by the same verifier: guess-and-verify costs $O(2^n\cdot|\varphi|)$.

### 5.2 Reductions: 3-SAT to Clique, complements, pseudo-polynomial DP

```python
import random
from itertools import combinations, product

def sat3(clauses, n):
    return any(all(any(a[abs(l) - 1] == (l > 0) for l in c)
                   for c in clauses)
               for a in product([False, True], repeat=n))

def three_sat_to_clique(clauses):
    """Vertex = (clause index, literal). Edge between literals of
    different clauses unless they contradict. k = #clauses."""
    V = [(i, l) for i, c in enumerate(clauses) for l in c]
    E = {(u, v) for u, v in combinations(V, 2)
         if u[0] != v[0] and u[1] != -v[1]}
    return V, E, len(clauses)

def has_clique(V, E, k):
    """Clique of size k = one vertex from each of the k clauses
    (vertices of one clause are never adjacent)."""
    groups = [[v for v in V if v[0] == i] for i in range(k)]
    return any(all((u, v) in E or (v, u) in E
                   for u, v in combinations(S, 2))
               for S in product(*groups))

random.seed(7)
agree = sats = 0
for _ in range(40):
    n, m = 3, 10
    cl = [[random.choice([1, -1]) * v
           for v in random.sample(range(1, n + 1), 3)]
          for _ in range(m)]
    V, E, k = three_sat_to_clique(cl)
    ok = sat3(cl, n)
    sats += ok
    agree += ok == has_clique(V, E, k)
print("3-SAT <=> clique agree on", agree, "of 40;",
      sats, "satisfiable,", 40 - sats, "unsatisfiable")

# All 8 sign patterns on x1,x2,x3: unsatisfiable by design
allc = [[a * 1, b * 2, c * 3] for a, b, c in
        product([1, -1], repeat=3)]
V8, E8, k8 = three_sat_to_clique(allc)
print("all-8 formula: satisfiable =", sat3(allc, 3),
      "| clique of size 8 =", has_clique(V8, E8, k8))

# Example: (x1|x2|x3)(~x1|~x2|x3)(x1|x2|~x3)
ex = [[1, 2, 3], [-1, -2, 3], [1, 2, -3]]
V, E, k = three_sat_to_clique(ex)
print("example: |V| =", len(V), " |E| =", len(E), " k =", k)
print("example satisfiable:", sat3(ex, 3), "| clique:",
      has_clique(V, E, k))

# Clique / independent set / vertex cover on one graph
def comp(n, edges):
    return {(u, v) for u, v in combinations(range(n), 2)
            if (u, v) not in edges and (v, u) not in edges}

n = 6
G = {(0, 1), (0, 2), (1, 2), (2, 3), (3, 4), (4, 5), (3, 5), (1, 3)}
def max_clique(n, E):
    for k in range(n, 0, -1):
        for S in combinations(range(n), k):
            if all((u, v) in E or (v, u) in E
                   for u, v in combinations(S, 2)):
                return k, S
def min_vc(n, E):
    for k in range(n + 1):
        for C in combinations(range(n), k):
            if all(u in C or v in C for u, v in E):
                return k, C
w, S = max_clique(n, G)
alpha, I = max_clique(n, comp(n, G))
tau, C = min_vc(n, G)
print("max clique", w, S)
print("max independent set", alpha, I)
print("min vertex cover", tau, C)
print("alpha + tau = n:", alpha + tau, "==", n)
print("clique of G = independent set of complement; "
      "VC = V minus IS")

# Subset sum: pseudo-polynomial DP vs input size in bits
def subset_sum(nums, T):
    reach = [True] + [False] * T
    for x in nums:
        for s in range(T, x - 1, -1):
            reach[s] = reach[s] or reach[s - x]
    return reach[T]

nums = [3, 34, 4, 12, 5, 2]
print("subset sum 9:", subset_sum(nums, 9), "| 30:",
      subset_sum(nums, 30), "| 14:", subset_sum(nums, 14))
for bits in (10, 20, 30):
    print(f"T has {bits} bits -> table size about 2^{bits} ="
          f" {2**bits:,}")
```

Output:

```text
3-SAT <=> clique agree on 40 of 40; 37 satisfiable, 3 unsatisfiable
all-8 formula: satisfiable = False | clique of size 8 = False
example: |V| = 9  |E| = 21  k = 3
example satisfiable: True | clique: True
max clique 3 (0, 1, 2)
max independent set 2 (0, 3)
min vertex cover 4 (0, 1, 3, 4)
alpha + tau = n: 6 == 6
clique of G = independent set of complement; VC = V minus IS
subset sum 9: True | 30: False | 14: True
T has 10 bits -> table size about 2^10 = 1,024
T has 20 bits -> table size about 2^20 = 1,048,576
T has 30 bits -> table size about 2^30 = 1,073,741,824
```

*Implementation notes.* `three_sat_to_clique` builds the graph exactly as in Section 4.3. Because vertices of one clause are never adjacent, a $k$-clique must take one vertex from each clause, which the checker exploits (`product` over the clause groups). The agreement count is the forward and backward direction tested together.

### 5.3 SAT to 3-SAT clause conversion

```python
import random
from itertools import product

def to_3sat(clause, nxt):
    """Split one clause into 3-literal clauses. nxt = first unused
    variable number. Returns (clauses, next unused variable)."""
    k = len(clause)
    if k == 1:
        a, b = nxt, nxt + 1
        l = clause[0]
        return ([[l, a, b], [l, a, -b], [l, -a, b], [l, -a, -b]],
                nxt + 2)
    if k == 2:
        a = nxt
        return [clause + [a], clause + [-a]], nxt + 1
    if k == 3:
        return [clause], nxt
    ys = list(range(nxt, nxt + k - 3))
    out = [[clause[0], clause[1], ys[0]]]
    for i in range(1, k - 3):
        out.append([-ys[i - 1], clause[i + 1], ys[i]])
    out.append([-ys[-1], clause[-2], clause[-1]])
    return out, nxt + k - 3

def sat(cls, n):
    return any(all(any(a[abs(l) - 1] == (l > 0) for l in c)
                   for c in cls)
               for a in product([False, True], repeat=n))

print("(l1 l2 l3 l4 l5) ->", to_3sat([1, 2, 3, 4, 5], 6)[0])
random.seed(11)
same = 0
for _ in range(60):
    n = 4
    cls = [[random.choice([1, -1]) * random.randint(1, n)
            for _ in range(random.randint(1, 5))]
           for _ in range(random.randint(3, 8))]
    out, nxt = [], n + 1
    for c in cls:
        t, nxt = to_3sat(c, nxt)
        out += t
    assert all(len(c) == 3 for c in out)
    same += sat(cls, n) == sat(out, nxt - 1)
print("satisfiability preserved on", same, "of 60 formulas")
```

Output:

```text
(l1 l2 l3 l4 l5) -> [[1, 2, 6], [-6, 3, 7], [-7, 4, 5]]
satisfiability preserved on 60 of 60 formulas
```

### 5.4 2-approximation for vertex cover

```python
import random
from itertools import combinations

def vc_2approx(edges):
    """Take both ends of any uncovered edge (a maximal matching)."""
    C, matching = set(), []
    for u, v in edges:
        if u not in C and v not in C:
            C |= {u, v}
            matching.append((u, v))
    return C, matching

def vc_opt(n, edges):
    for k in range(n + 1):
        for C in combinations(range(n), k):
            if all(u in C or v in C for u, v in edges):
                return k

random.seed(3)
worst = 0
for _ in range(200):
    n = 8
    E = [e for e in combinations(range(n), 2)
         if random.random() < 0.35]
    if not E:
        continue
    C, M = vc_2approx(E)
    assert all(u in C or v in C for u, v in E)
    opt = vc_opt(n, E)
    assert len(C) == 2 * len(M) <= 2 * opt
    worst = max(worst, len(C) / opt)
print("200 random graphs: cover valid, |C| <= 2*OPT always")
print("worst observed ratio:", round(worst, 2))

# The bound can be tight: a perfect matching on 2m vertices
E = [(2 * i, 2 * i + 1) for i in range(4)]
C, M = vc_2approx(E)
print("matching graph: |C| =", len(C), "OPT =", vc_opt(8, E))
```

Output:

```text
200 random graphs: cover valid, |C| <= 2*OPT always
worst observed ratio: 2.0
matching graph: |C| = 8 OPT = 4
```

**Complexity summary.**

| Task | Time |
|---|---|
| Verify SAT / clique / VC / Hamiltonian / subset sum | $O(|\varphi|)$, $O(k^2)$, $O(E)$, $O(V)$, $O(n)$ |
| Brute-force SAT | $O(2^n|\varphi|)$ |
| 3-SAT $\to$ Clique construction | $O(m^2)$ for $m$ clauses |
| Complement graph | $O(V^2)$ |
| Vertex cover 2-approximation | $O(V+E)$ |
| Subset sum DP | $O(nT)$ (pseudo-polynomial) |

## 6. Worked Examples

### Example 1: Writing a verifier

**Problem.** Show that Hamiltonian cycle is in NP. **Solution.** The certificate is a sequence $v_1,\dots,v_n$ of vertices. The verifier checks that it is a permutation of $V$ (sort and compare, $O(n\log n)$) and that every consecutive pair, including $v_n$ to $v_1$, is an edge ($O(n)$ with an adjacency matrix). Total polynomial. For the graph $1\!-\!2,1\!-\!3,2\!-\!3,2\!-\!4,3\!-\!4$ the tour $1,2,4,3$ is accepted and $1,2,3,4$ is rejected because $4$ and $1$ are not adjacent (program 5.1).

### Example 2: 3-SAT to Clique on a concrete formula

**Problem.** Reduce $\varphi=(x_1\lor x_2\lor x_3)(\neg x_1\lor\neg x_2\lor x_3)(x_1\lor x_2\lor\neg x_3)$ and recover a satisfying assignment from a clique.

**Solution.**

1. *Vertices:* 3 per clause, 9 in all. *Edges:* a pair from different clauses is joined unless contradictory. Of the 27 cross-clause pairs, $x_1/\neg x_1$ and $x_2/\neg x_2$ clash between clauses 1 and 2 (2 pairs); $x_3/\neg x_3$ clashes between clauses 1 and 3 (1 pair); clauses 2 and 3 clash on $\neg x_1/x_1$, $\neg x_2/x_2$, $x_3/\neg x_3$ (3 pairs). That removes 6, leaving $27-6=21$ edges (program output: 21). Target $k=3$.
2. *Find a triangle:* choose $x_1$ from clause 1, $\neg x_2$ from clause 2, $x_1$ from clause 3. No two clash, so they are pairwise adjacent: a clique of size 3.
3. *Extract the assignment:* set $x_1=\text{T}$, $x_2=\text{F}$ (from $\neg x_2$), $x_3$ arbitrary. Check: clause 1 has $x_1$, clause 2 has $\neg x_2$, clause 3 has $x_1$. Satisfied.

**Interpretation.** The clique selects one "witness" literal per clause and the edges forbid inconsistent choices; finding a clique is therefore equivalent to finding a satisfying assignment.

### Example 3: Converting a long clause to 3-SAT

**Problem.** Convert $(l_1\lor l_2\lor l_3\lor l_4\lor l_5)$. **Solution.** With $k=5$ we need $k-3=2$ new variables $y_1,y_2$:

$$(l_1\lor l_2\lor y_1)(\neg y_1\lor l_3\lor y_2)(\neg y_2\lor l_4\lor l_5)$$

If only $l_3$ is true: set $y_1=\text{T}$ (needed by clause 1), clause 2 holds by $l_3$, and $y_2=\text{F}$ (needed by clause 3, where $\neg y_2$ is then true). If all $l_i$ are false then clause 1 forces $y_1=\text{T}$, clause 2 forces $y_2=\text{T}$, and clause 3 becomes false: unsatisfiable, as required.

### Example 4: Independent set, clique and vertex cover on one graph

**Problem.** Graph on vertices $0..5$ with edges $01,02,12,13,23,34,35,45$. Find the maximum clique, maximum independent set and minimum vertex cover and verify $\alpha+\tau=n$. **Solution (program 5.2).** The largest clique is $\{0,1,2\}$ (size 3; there is no $K_4$). The largest independent set is $\{0,3\}$ (size 2). The minimum vertex cover has size 4, for example $\{0,1,3,4\}$. $\alpha+\tau=2+4=6=n$. The complement of the independent set, $\{1,2,4,5\}$, is itself a valid cover (check: $01$ by 1, $02$ by 2, $12$, $13$ by 1, $23$ by 2, $34$ by 4, $35$ by 5, $45$), another cover of the minimum size 4.

### Example 5: Subset sum certificate and the DP table

**Problem.** For $\{3,34,4,12,5,2\}$ decide targets 9, 14, 30. **Solution.** *Certificates:* $9=3+4+2$ (also $4+5$), $14=12+2$. *Target 30:* only the elements $3,4,12,5,2$ can be used (34 exceeds the target) and they sum to 26 $<30$, so it is impossible; the DP table reports False. *Cost:* the table has $6\times31$ cells. If the target had 30 bits the table would have about $10^9$ cells, though the input is only 30 bits long: the DP is pseudo-polynomial.

### Example 6: Vertex cover 2-approximation, step by step

**Problem.** Edges $12,23,34,45$ (a path on 5 vertices). **Solution.** Scan: take $12$, add $\{1,2\}$. Edge $23$: 2 is covered, skip. Edge $34$: both uncovered, add $\{3,4\}$. Edge $45$: 4 covered, skip. $C=\{1,2,3,4\}$, $|C|=4$; the matching has 2 edges. The optimum is $\{2,4\}$ of size 2, so the ratio is 2: the bound $|C|\le2\,\mathrm{OPT}$ is attained.

## 7. Comparative Analysis

| Class | Definition | Example | Known to be easy? |
|---|---|---|---|
| P | solvable in polynomial time | sorting, shortest paths, MST, 2-SAT, Euler cycle | yes |
| NP | yes-answers verifiable in polynomial time | SAT, clique, composite numbers | contains P; rest unknown |
| NP-complete | in NP and NP-hard | 3-SAT, clique, vertex cover, Hamiltonian cycle, subset sum | no known polynomial algorithm |
| NP-hard | every NP problem reduces to it | NP-complete problems, TSP optimisation, halting problem | not necessarily in NP |

**Confusions to separate.**

| Pair | Difference |
|---|---|
| NP vs NP-hard | NP-hard problems need not be in NP or be yes/no questions; NP-complete requires both |
| NP vs "not polynomial" | NP means *verifiable* in polynomial time; P is inside NP |
| Verify vs solve | verification takes a certificate; solving does not |
| $A\le_pB$ vs $B\le_pA$ | the target problem is the harder one; reduce *from* a known hard problem *to* the new one |
| Easy vs hard look-alikes | Eulerian cycle (P) vs Hamiltonian cycle (NPC); 2-SAT (P) vs 3-SAT (NPC); shortest path (P) vs longest simple path (NPC); MST (P) vs TSP (NP-hard) |
| Pseudo-polynomial vs polynomial | polynomial in the numeric value of the input vs in its bit length |
| Approximation vs heuristic | approximation has a proven worst-case ratio; a heuristic does not |

## 8. Real-World Applications and Case Studies

| Area | Hard problem | What practitioners do |
|---|---|---|
| Hardware/software verification | SAT | CDCL SAT solvers handle millions of variables on structured instances |
| Logistics, delivery | TSP / vehicle routing | heuristics (local search, 2-opt), integer programming, approximation |
| Timetabling, exam scheduling | graph colouring / scheduling | constraint solvers, heuristics |
| Network design, monitoring | vertex cover, set cover | greedy and 2-approximation algorithms (place monitors on both ends of an uncovered link) |
| Cryptography | integer factoring, subset sum variants | security assumes some problems are hard (factoring is in NP but not known NP-complete) |
| Resource allocation | knapsack, bin packing | pseudo-polynomial DP, approximation schemes *(supplementary)* |
| Bioinformatics | clique and related subgraph problems | exact solvers on small graphs, heuristics on large ones |

**Case study: scheduling with conflicts.** Exams are vertices and an edge joins two exams that share a student; assigning slots so that no conflicting exams share a slot is graph colouring (NP-complete). A university facing 2000 exams does not search $k^{2000}$ assignments: it uses greedy colouring or a solver, accepting that the number of slots may not be provably minimum. Recognising NP-completeness is what justifies this choice.

**Case study: monitoring a network with a 2-approximation.** To watch every link of a network, pick an unmonitored link and install monitors at both ends. The result uses at most twice the minimum number of monitors (Section 4.5), in linear time; exact minimisation is NP-hard.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Thinking NP means "not polynomial" or "unsolvable". NP means *nondeterministic polynomial*: yes-answers can be **verified** in polynomial time. All of P is inside NP, and every NP problem is solvable by exhaustive search in exponential time.

> **Watch Out:** Reducing in the wrong direction. To prove a new problem $B$ NP-hard you must reduce a *known NP-complete* problem to $B$ ($A\le_pB$). Reducing $B$ to $A$ shows only that $B$ is no harder than $A$. Reducing 3-SAT to clique makes clique hard; reducing clique to 3-SAT does not.

> **Watch Out:** Proving only one direction of a reduction. You must show that yes-instances map to yes-instances **and** no-instances map to no-instances (equivalently, a solution of $f(x)$ gives a solution of $x$). A map that sends everything to a yes-instance proves nothing.

> **Watch Out:** Claiming "NP-complete means exponential time". It is not proved that NP-complete problems need exponential time; that is exactly what $\mathrm P\ne\mathrm{NP}$ would imply, and it is unresolved. Say "no polynomial-time algorithm is known".

> **Watch Out:** Calling the $O(nT)$ subset-sum DP "polynomial". It is polynomial in the *value* $T$ but exponential in the *bit length* of $T$, so it does not put subset sum in P and does not contradict NP-completeness.

> **Watch Out:** Forgetting membership in NP. NP-hardness alone does not make a problem NP-complete; optimisation versions ("find the maximum clique") and TSP-as-optimisation are NP-hard but are not decision problems in NP.

> **Watch Out:** Assuming a restriction stays hard. 2-SAT, Euler cycle, bipartite vertex cover and vertex cover on trees are in P even though their general versions (3-SAT, Hamiltonian cycle, vertex cover) are NP-complete. Always check whether the instance class is special.

## 10. Exam-Oriented Solved Problems

**Q1 (definitions).** Define P, NP, NP-hard and NP-complete. *Answer.* P: decision problems solvable in polynomial time. NP: decision problems whose yes-instances have certificates verifiable in polynomial time. NP-hard: every problem in NP reduces to it in polynomial time. NP-complete: in NP and NP-hard.

**Q2 (verifier).** Write a polynomial-time verifier for vertex cover (instance: graph $G$, integer $k$). *Answer.* Certificate: a set $C$ of vertices. Check $|C|\le k$ and that every edge $(u,v)$ has $u\in C$ or $v\in C$: time $O(E+V)$ with a hash set. (Program 5.1.)

**Q3 (direction).** Given that 3-SAT is NP-complete, a student shows clique $\le_p$ 3-SAT and concludes clique is NP-complete. Is the argument valid? *Answer.* No. The reduction goes the wrong way: it shows 3-SAT is at least as hard as clique, which says nothing new about clique's hardness. The valid argument reduces 3-SAT to clique (Section 4.3) and also shows clique is in NP.

**Q4 (3-SAT to clique).** For $\varphi=(a\lor b\lor c)(\neg a\lor\neg b\lor\neg c)$ build the graph size and decide the answer. *Solution.* $3m=6$ vertices, $k=2$. Cross-clause pairs: 9; contradictory ones: $a/\neg a$, $b/\neg b$, $c/\neg c$, so 3 are removed and 6 edges remain. Any edge is a clique of size 2, so the answer is yes; e.g. choosing $a$ and $\neg b$ gives $a=\text{T},b=\text{F}$.

**Q5 (complement).** If a graph on 10 vertices has a maximum clique of size 4, what is the maximum independent set size in its complement, and the minimum vertex cover of the complement? *Answer.* An independent set of the complement is a clique of $G$: 4. The minimum vertex cover of the complement is $10-4=6$.

**Q6 (reduction chain).** Show that vertex cover is NP-complete given that independent set is. *Solution.* In NP: certificate is the cover, checked in $O(E)$. Hardness: reduce independent set $(G,k)$ to vertex cover $(G,n-k)$, since $S$ is independent iff $V\setminus S$ is a cover; the conversion is linear.

**Q7 (approximation proof).** Prove that the maximal-matching algorithm gives a 2-approximation for vertex cover. *Answer.* See Section 4.5: the matched edges are disjoint, any cover needs one endpoint from each, so $\mathrm{OPT}\ge|M|$, while the algorithm outputs $2|M|$ vertices; maximality ensures every edge is covered.

**Q8 (pseudo-polynomial).** Subset sum has an $O(nT)$ algorithm. Why does this not show $\mathrm P=\mathrm{NP}$? *Answer.* The input size is about $n\log T$ bits. $T$ can be exponential in its bit length, so $O(nT)$ is exponential in the input size. The algorithm is polynomial only when the numbers are bounded by a polynomial in $n$.

**Q9 (consequence of P = NP).** Suppose someone finds a polynomial-time algorithm for Hamiltonian cycle. What follows? *Answer.* Hamiltonian cycle is NP-complete, so every NP problem would reduce to it in polynomial time and be solvable in polynomial time: $\mathrm P=\mathrm{NP}$. Conversely, an unconditional proof that it needs superpolynomial time would show $\mathrm P\ne\mathrm{NP}$.

**Q10 (choose a strategy).** A company must pick the minimum set of warehouses so every road is adjacent to a chosen warehouse (vertex cover on a road graph with 5000 junctions). What do you recommend? *Answer.* The problem is NP-hard, so exact polynomial algorithms are not expected. Use the matching-based 2-approximation for a guaranteed bound, then improve by local search or an ILP solver; if the road graph is a tree or bipartite, solve exactly in polynomial time.

## 11. Independent Practice Questions

1. Define a decision problem, a certificate and a polynomial-time verifier. Explain why a certificate is meaningful for a *yes* answer but not obviously for a *no* answer, using SAT as the example.
2. Show that Subset sum is in NP, and explain precisely why the $O(nT)$ dynamic program does not prove $\mathrm P=\mathrm{NP}$. Give an input family on which the DP takes time exponential in the input size.
3. Prove that the 3-SAT $\le_p$ Clique reduction is correct in both directions, and compute the number of vertices and edges the construction produces for $(x\lor y\lor z)(\neg x\lor y\lor\neg z)(x\lor\neg y\lor z)$.
4. A graph on 12 vertices has a minimum vertex cover of size 7. State the size of its maximum independent set, and the size of the maximum clique in its complement. Then show how Independent set reduces to Vertex cover for $k=4$ on this graph.
5. For the graph with edges $ab,bc,cd,de,ef,fa$ (a 6-cycle), run the maximal-matching 2-approximation for vertex cover taking edges in the order listed, give the cover and compare it with a minimum cover; then discuss why this algorithm cannot be used to prove that vertex cover is in P.

## 12. Quick Revision Sheet

**Definitions.**

- **Decision problem:** yes/no. **Certificate:** short proof of a yes. **Verifier:** polynomial-time checker of (input, certificate).
- **P:** solvable in polynomial time. **NP:** verifiable in polynomial time. **NP-hard:** all of NP reduces to it. **NP-complete:** NP $\cap$ NP-hard.
- **Reduction** $A\le_pB$: polynomial function $f$ with $x\in A\iff f(x)\in B$. $B$ is at least as hard as $A$.

**Rules.**

| Fact | Statement |
|---|---|
| Inclusion | $\mathrm P\subseteq\mathrm{NP}$ |
| Transitivity | $A\le_pB,\ B\le_pC\Rightarrow A\le_pC$ |
| Hardness transfer | $A$ NP-hard and $A\le_pB\Rightarrow B$ NP-hard |
| Collapse | an NP-complete problem in P $\Rightarrow\mathrm P=\mathrm{NP}$ |
| Proving NPC | (1) in NP via verifier; (2) reduce a known NPC problem **to** it, both directions |
| Start | Cook-Levin: SAT is NP-complete |
| Open | $\mathrm P\overset?=\mathrm{NP}$: unresolved |

**Reduction chain:** SAT $\to$ 3-SAT $\to$ Clique $\to$ Independent set $\to$ Vertex cover; 3-SAT $\to$ Subset sum; 3-SAT $\to$ Hamiltonian cycle (last two stated only).

**Key constructions.**

- Clause split: $(l_1\lor\dots\lor l_k)\to(l_1\lor l_2\lor y_1)(\neg y_1\lor l_3\lor y_2)\cdots(\neg y_{k-3}\lor l_{k-1}\lor l_k)$.
- 3-SAT $\to$ Clique: vertex per literal occurrence, edge between different clauses unless contradictory, $k=m$.
- Independent set $S$ $\iff$ $V\setminus S$ vertex cover; clique in $G$ $\iff$ independent set in $\bar G$; $\alpha+\tau=n$.
- Vertex cover 2-approximation: both ends of a maximal matching; $|C|=2|M|\le2\,\mathrm{OPT}$.
- Subset sum DP $O(nT)$: pseudo-polynomial.

**Easy vs hard pairs:** 2-SAT (P) / 3-SAT (NPC); Euler (P) / Hamiltonian (NPC); MST (P) / TSP (NP-hard); shortest path (P) / longest simple path (NPC).

**Traps:** NP $\ne$ "not polynomial"; reduce *from* known hard *to* new; prove both directions; do not claim NPC means exponential; pseudo-polynomial is not polynomial; membership in NP is required for NPC.

## 13. Further Reading and Knowledge Connections

**Connections.** Polynomial versus exponential growth comes from Topic 2; backtracking and branch and bound (Topic 4) are the exact exponential strategies used on NP-hard problems; the 0/1 knapsack DP of Topic 4 shares the pseudo-polynomial behaviour of subset sum; graph problems use the representations of Topics 1 and 5. The next topic (Topic 7, advanced topics) continues with approximation and randomised ideas.

**Established references.**

- Cormen, Leiserson, Rivest, Stein, *Introduction to Algorithms*: chapter on NP-completeness (verification, reductions, the clique, vertex cover, Hamiltonian cycle and subset sum proofs, approximation of vertex cover).
- Garey and Johnson, *Computers and Intractability: A Guide to the Theory of NP-Completeness* (the classic catalogue).
- Sipser, *Introduction to the Theory of Computation*: formal treatment with Turing machines.
- Kleinberg and Tardos, *Algorithm Design*: NP-completeness and coping strategies.
- *(Supplementary, optional advanced):* the Cook-Levin proof, Karp's 21 problems, strong versus weak NP-completeness, inapproximability (PCP theorem), fixed-parameter tractability.
