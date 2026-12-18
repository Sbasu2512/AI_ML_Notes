# Advanced Topics: String Matching, FFT, Approximation and Randomization

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** The earlier topics gave general design strategies. This topic shows specialised ideas that each change what is achievable: *remember what you already matched* (KMP), *compare fingerprints instead of strings* (Rabin-Karp), *change the representation of a polynomial* so multiplication becomes cheap (FFT), *accept a provably near-optimal answer* when the best is out of reach (approximation), and *flip coins* to defeat bad inputs or save time (randomization).

**The problems addressed.**

- **Finding a pattern in a text** faster than re-scanning after every mismatch.
- **Multiplying two degree-$n$ polynomials** (or convolving two signals, multiplying large integers) in $O(n\log n)$ instead of $O(n^2)$.
- **Solving NP-hard optimisation problems** (Topic 6) in polynomial time with a guaranteed quality.
- **Using randomness** to obtain simple, fast algorithms whose behaviour does not depend on the input order, or that trade a tiny error probability for large speed.

**Prerequisites.** Divide and conquer and recurrences (Topics 2 and 4), the Master Theorem, sorting and quick sort (Topic 3), minimum spanning trees (Topic 5), NP-hardness and vertex cover (Topic 6), complex numbers, basic probability and expectation.

**Scope (core).** 7.1 String matching (naive, KMP, Rabin-Karp), 7.2 DFT and FFT, 7.3 Approximation algorithms (vertex cover, metric TSP), 7.4 Randomized algorithms (Las Vegas and Monte Carlo, randomized quick sort). Items marked *(supplementary)* go beyond the breakdown.

```mermaid
flowchart TD
  A["Advanced topics"] --> S["7.1 String matching"]
  A --> F["7.2 DFT and FFT"]
  A --> P["7.3 Approximation"]
  A --> R["7.4 Randomization"]
  S --> S1["Naive O(nm)"]
  S --> S2["KMP O(n+m)"]
  S --> S3["Rabin-Karp: rolling hash"]
  F --> F1["coefficients to point values"]
  F --> F2["roots of unity"]
  F --> F3["FFT O(n log n)"]
  P --> P1["approximation ratio"]
  P --> P2["vertex cover, metric TSP"]
  R --> R1["Las Vegas"]
  R --> R2["Monte Carlo"]
  R --> R3["randomized quick sort"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 String matching (7.1)

**Definition.** Let the **text** $T[0..n-1]$ and the **pattern** $P[0..m-1]$ be strings over an alphabet $\Sigma$ with $m\le n$. The pattern **occurs with shift** $s$ if $T[s..s+m-1]=P[0..m-1]$ (a **valid shift**). **Exact string matching** asks for all valid shifts $s\in\{0,\dots,n-m\}$ (or the first).

**Intuition.** Searching a word in a document: slide the word along the text and check where it fits.

**Purpose.** Text editors, search engines, intrusion detection, DNA sequence search and plagiarism detection all run this on huge inputs, so the constant factors and the worst case matter.

**Notation.** A **prefix** of $P$ is $P[0..k-1]$ and a **suffix** is $P[m-k..m-1]$. A **proper** prefix or suffix is one shorter than the whole string.

#### 2.1.1 Naive matching

**Working.** For every shift $s=0,\dots,n-m$, compare $P$ with $T[s..s+m-1]$ character by character, stopping at the first mismatch.

**Complexity.** Each shift costs up to $m$ comparisons: $O((n-m+1)\,m)=O(nm)$ in the worst case. Worst input: $T=a^n$, $P=a^{m-1}b$ (every shift matches almost fully before failing). For $n=1000$, $m=10$ the program in Section 5.1 counts $(1000-10+1)\times10=9910$ comparisons. Space $O(1)$, no preprocessing. On typical text mismatches come early, so the naive method is often fast in practice.

**Weakness.** After a mismatch it throws away everything it learnt about the text characters it just matched.

#### 2.1.2 Knuth-Morris-Pratt (KMP)

**Definition.** KMP precomputes the **prefix (failure) function** $\pi$ of the pattern:

$$\pi[i]=\max\{\,k<i+1:\ P[0..k-1]\text{ is a suffix of }P[0..i]\,\}$$

where $\pi[i]$ is the length of the longest *proper* prefix of $P[0..i]$ that is also a suffix of $P[0..i]$.

**Intuition.** When a mismatch occurs after matching $j$ characters, the matched text part equals $P[0..j-1]$. Instead of restarting, KMP asks: *what is the longest prefix of $P$ that is also a suffix of what I just matched?* That much is already matched, so the pattern is shifted to align it, and the text pointer never moves backwards.

**Working.**

1. **Preprocess:** compute $\pi[0..m-1]$ (itself a matching of $P$ against itself).
2. **Scan:** keep $k$ = number of pattern characters currently matched. For each text character $c=T[i]$: while $k>0$ and $c\ne P[k]$, set $k\leftarrow\pi[k-1]$ (fall back); if $c=P[k]$ then $k\leftarrow k+1$. If $k=m$, report the shift $i-m+1$ and set $k\leftarrow\pi[k-1]$ (to allow overlapping matches).

**Complexity.** $\Theta(m)$ preprocessing plus $O(n)$ matching: **$O(n+m)$ in the worst case**, via the amortised argument in Section 4.1. Space $O(m)$.

**Example (failure function).** For $P=\texttt{ababaca}$: $\pi=[0,0,1,2,3,0,1]$ (e.g. $\pi[4]=3$ because $\texttt{aba}$ is both a prefix and a suffix of $\texttt{ababa}$). For $P=\texttt{aabaaab}$: $\pi=[0,1,0,1,2,2,3]$.

| $i$ | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| $P[i]$ | a | b | a | b | a | c | a |
| $\pi[i]$ | 0 | 0 | 1 | 2 | 3 | 0 | 1 |

```mermaid
stateDiagram-v2
  direction LR
  [*] --> q0
  q0 --> q1: a
  q1 --> q2: b
  q2 --> q3: a
  q3 --> q4: b
  q4 --> q5: a
  q5 --> q6: c
  q6 --> q7: a
  q4 --> q2: mismatch, pi=2
  q5 --> q3: mismatch, pi=3
  q7 --> q1: after a match, pi=1
```

*Reading the diagram.* The states are the number of characters of $\texttt{ababaca}$ matched so far. Forward arrows consume the pattern; the *failure links* (labelled by $\pi$) drop to a shorter matched prefix instead of restarting from 0. Only a few links are drawn; every state $q_j$ falls back to $q_{\pi[j-1]}$ on a mismatch.

**Practical relevance.** KMP reads the text strictly left to right, which suits streaming input, and guarantees linear time regardless of the pattern.

#### 2.1.3 Rabin-Karp

**Definition.** Rabin-Karp compares a numeric **fingerprint (hash)** of the pattern with the hash of each text window, and only on equal hashes verifies the characters. The hash of a window is computed with a **rolling hash** so each new window costs $O(1)$.

**Intuition.** Reading a window of $m$ digits as a number in base $d$: sliding by one position removes the leading digit and appends a new trailing digit, which is a constant amount of arithmetic.

**Formulas.** Interpret characters as digits in base $d$ (e.g. $d=256$) and reduce modulo a prime $q$. With $t_s$ the hash of $T[s..s+m-1]$:

$$t_s=\Big(\sum_{j=0}^{m-1}T[s+j]\,d^{\,m-1-j}\Big)\bmod q,\qquad t_{s+1}=\big(d\,(t_s-T[s]\,h)+T[s+m]\big)\bmod q,\quad h=d^{\,m-1}\bmod q$$

where $T[\cdot]$ denotes the numeric code of the character, $h$ is the weight of the leading digit, $d$ is the base and $q$ the modulus. The first term removes the leading character, multiplying by $d$ shifts the rest left, and $T[s+m]$ is the new last digit.

**Collisions and verification.** Equal windows always have equal hashes, but **different windows can collide** (a *spurious hit* or false positive). So every hash match is **verified** by comparing the $m$ characters. This keeps the algorithm correct (always exact) at the cost of an occasional extra $O(m)$ check.

**Complexity.** Preprocessing $O(m)$; the hash scan $O(n)$; verifications cost $O(m)$ each. **Expected $O(n+m)$** if $q$ is large enough that spurious hits are rare (about a $1/q$ chance per shift for well-behaved hashes), plus $O(m)$ per true match; **worst case $O(nm)$** (for example if all windows collide or if the pattern occurs at almost every shift, as for $a^n$ and $a^m$). Space $O(1)$.

**Short demonstration (program 5.1).** Searching for `lazy` in a text with 5 occurrences: modulus $7$ gives 24 hash hits of which 19 are false; modulus $101$ gives 5 hash hits and no false ones; modulus $1\,000\,003$ the same 5. The answer is the same in all cases: only the cost changes.

**Advantages.** It extends naturally to **multiple patterns** (store pattern hashes in a set) and to 2-D matching.

| Algorithm | Preprocessing | Matching (worst) | Matching (typical) | Space |
|---|---|---|---|---|
| Naive | none | $O(nm)$ | near $O(n)$ | $O(1)$ |
| KMP | $\Theta(m)$ | $O(n)$ | $O(n)$ | $O(m)$ |
| Rabin-Karp | $O(m)$ | $O(nm)$ | $O(n+m)$ expected | $O(1)$ |

### 2.2 Polynomials, the DFT and the FFT (7.2)

**Polynomial representation.** A polynomial of degree-bound $n$ (degree $<n$) is $A(x)=\sum_{j=0}^{n-1}a_jx^j$.

- **Coefficient form:** the vector $(a_0,\dots,a_{n-1})$. Evaluation at one point costs $O(n)$ (Horner's rule); **multiplication** of two polynomials, $C(x)=A(x)B(x)$ with $c_k=\sum_{i+j=k}a_ib_j$ (a **convolution** of the coefficient vectors), costs $\Theta(n^2)$.
- **Point-value form:** the values $(A(x_0),\dots,A(x_{n-1}))$ at $n$ distinct points determine a polynomial of degree-bound $n$ uniquely. **Multiplication is then pointwise, $O(n)$:** $C(x_k)=A(x_k)B(x_k)$ (using $2n$ points to hold the degree-bound $2n-1$ product).

**Idea.** Convert to point-value form, multiply pointwise, convert back. Done with arbitrary points, the conversions cost $O(n^2)$ (evaluation) and $O(n^2)$ (interpolation) and nothing is gained. Choosing the points to be the **complex roots of unity** makes both conversions cost only $O(n\log n)$.

**Complex roots of unity.** The $n$-th roots of unity are the $n$ complex numbers $\omega$ with $\omega^n=1$, namely $\omega_n^k=e^{2\pi ik/n}$ for $k=0,\dots,n-1$, where $\omega_n=e^{2\pi i/n}$ is the **principal root**. They are equally spaced on the unit circle.

| Property | Statement | Meaning |
|---|---|---|
| Cancellation | $\omega_{dn}^{dk}=\omega_n^k$ | collapsing a finer circle onto a coarser one |
| Halving | $\omega_n^{n/2}=-1$, and the squares of the $n$ roots are the $n/2$ roots of $\omega_{n/2}$ ($n$ even) | what makes the recursion work |
| Summation | $\sum_{j=0}^{n-1}\omega_n^{jk}=0$ for integer $k\not\equiv0\pmod n$, and $=n$ if $k\equiv0$ | what makes the inverse work |

**Definition (DFT).** The **discrete Fourier transform** of $(a_0,\dots,a_{n-1})$ is the vector $y=(y_0,\dots,y_{n-1})$ of values of $A$ at the $n$-th roots of unity:

$$y_k=A(\omega_n^k)=\sum_{j=0}^{n-1}a_j\,\omega_n^{jk},\qquad k=0,\dots,n-1$$

where $a_j$ are the coefficients (or signal samples), $y_k$ is the $k$-th transform value (the strength of frequency $k$ in the signal), and $n$ is the length. **Intuition:** $y_k$ measures how strongly the sequence oscillates $k$ times around the circle; for signals the DFT converts time samples to frequency components. **Direct evaluation** needs $n$ products per output, so $\Theta(n^2)$.

**Inverse DFT.** The coefficients are recovered by

$$a_j=\frac1n\sum_{k=0}^{n-1}y_k\,\omega_n^{-jk}$$

(proof in Section 4.3): the same transform with $\omega_n^{-1}$ and a factor $1/n$.

**Fast Fourier Transform (FFT).** A divide-and-conquer algorithm computing the DFT in $\Theta(n\log n)$ when $n$ is a power of 2 (radix-2). Split by even and odd index:

$$A(x)=A^{[0]}(x^2)+x\,A^{[1]}(x^2),\quad A^{[0]}=a_0+a_2x+a_4x^2+\cdots,\ A^{[1]}=a_1+a_3x+a_5x^2+\cdots$$

Then each half is a DFT of size $n/2$ (because squares of $n$-th roots are $(n/2)$-th roots), and the full transform is assembled with the **butterfly**

$$y_k=y^{[0]}_k+\omega_n^k\,y^{[1]}_k,\qquad y_{k+n/2}=y^{[0]}_k-\omega_n^k\,y^{[1]}_k,\qquad k=0,\dots,\tfrac n2-1$$

where $y^{[0]},y^{[1]}$ are the DFTs of the even- and odd-indexed coefficients and $\omega_n^k$ is called the **twiddle factor**. Recurrence: $T(n)=2T(n/2)+\Theta(n)$, so $T(n)=\Theta(n\log n)$ by the Master Theorem (Case 2).

**Complexity comparison.**

| $n$ | Direct DFT $\sim n^2$ | FFT $\sim n\log_2n$ |
|---|---|---|
| 8 | 64 | 24 |
| 64 | 4,096 | 384 |
| 1,024 | 1,048,576 | 10,240 |
| 1,048,576 | 1,099,511,627,776 | 20,971,520 |

(Counts, not seconds; constants are ignored.) For $n=2^{20}$ the FFT is about $52{,}000$ times fewer operations.

**Fast polynomial multiplication.** Pad both coefficient vectors with zeros to length $N$ = the next power of 2 with $N\ge\deg A+\deg B+1$; compute $\mathrm{FFT}(A)$, $\mathrm{FFT}(B)$; multiply pointwise; apply the inverse FFT. Total $O(n\log n)$ against $O(n^2)$.

```mermaid
flowchart LR
  A["coefficients of A, B<br/>(padded to N)"] -->|"FFT: O(N log N)"| B["point values<br/>at roots of unity"]
  B -->|"pointwise product: O(N)"| C["point values of C"]
  C -->|"inverse FFT: O(N log N)"| D["coefficients of C = A*B"]
```

*Reading the diagram.* The detour through point-value form replaces the quadratic convolution; the two transforms are the only super-linear steps.

```mermaid
flowchart TD
  F8["FFT of size 8"] --> E4["FFT of size 4<br/>even-index coefficients"]
  F8 --> O4["FFT of size 4<br/>odd-index coefficients"]
  E4 --> E2a["size 2"]
  E4 --> E2b["size 2"]
  O4 --> O2a["size 2"]
  O4 --> O2b["size 2"]
  E2a --> L1["size 1 (base case)"]
```

*Reading the diagram.* The recursion tree has $\log_2n$ levels, each doing $\Theta(n)$ butterfly work in total: hence $\Theta(n\log n)$.

**Applications.** Convolution (filtering a signal, probability distributions of sums), signal and audio processing (spectrum analysis, compression such as MP3 and JPEG variants use related transforms), multiplication of very large integers (treat digits as polynomial coefficients), polynomial and string-matching problems with wildcards, solving PDEs. Practical caveat: floating-point rounding means integer results must be rounded (as in the program), and the numbers must stay within the precision range *(number-theoretic transforms avoid this; supplementary)*.

### 2.3 Approximation algorithms (7.3)

**Motivation.** For NP-hard optimisation problems (Topic 6) no polynomial exact algorithm is known, and exact exponential algorithms become unusable beyond small inputs. An approximation algorithm runs in polynomial time and **guarantees** how far its answer can be from the best.

**Definitions.**

- A **feasible solution** satisfies all the constraints of the problem (a vertex cover is any vertex set touching every edge; a tour is any cycle through all cities). An **optimal solution** is a feasible solution of best cost; $\mathrm{OPT}$ denotes its cost.
- For a minimisation problem, an algorithm is a **$\rho$-approximation** ($\rho\ge1$) if for every instance it runs in polynomial time and returns a feasible solution of cost $C$ with $C\le\rho\cdot\mathrm{OPT}$. For maximisation the condition is $C\ge\mathrm{OPT}/\rho$. The number $\rho$ is the **approximation ratio** (guarantee); it holds for the *worst case* instance.
- The **performance ratio** on a specific instance is $C/\mathrm{OPT}$ (minimisation); it is usually well below the worst-case $\rho$.

**Working: how a guarantee is proved.** Since $\mathrm{OPT}$ is unknown, the proof compares the algorithm's cost with an easily computed **lower bound** $L\le\mathrm{OPT}$ (a matching size, an MST weight, ...) and shows $C\le\rho L\le\rho\,\mathrm{OPT}$.

**Example 1: vertex cover, ratio 2.** Take both endpoints of every edge of a maximal matching $M$. Lower bound: $\mathrm{OPT}\ge|M|$ (each matching edge needs a distinct cover vertex). Cost: $2|M|\le2\,\mathrm{OPT}$ (proof in Topic 6, Section 4.5, recalled in Section 4.5 below).

**Example 2: metric TSP, ratio 2.** *Assumptions (state them!):* the cities form a **complete** graph, distances are **symmetric**, and satisfy the **triangle inequality** $d(u,w)\le d(u,v)+d(v,w)$ (a **metric**, as for Euclidean distances). Under them the algorithm is: (1) compute an MST of the cities; (2) walk it in **preorder** (depth-first order, listing each vertex once); (3) return to the start. The resulting tour has length at most $2\cdot w(\mathrm{MST})\le2\,\mathrm{OPT}$ (proof in Section 4.5).

```mermaid
flowchart LR
  P["points / cities"] --> M["MST (Prim or Kruskal)"]
  M --> W["preorder walk of the tree"]
  W --> T["tour: visit in first-seen order,<br/>shortcut repeated vertices"]
  T --> G["length <= 2 x MST <= 2 x OPT"]
```

*Reading the diagram.* The tree gives a lower bound (every tour minus one edge is a spanning tree). Walking the tree twice would revisit vertices; shortcutting them never lengthens the route because of the triangle inequality.

**Approximation vs heuristic vs exact.**

| | Exact algorithm | Approximation algorithm | Heuristic |
|---|---|---|---|
| Answer quality | optimal | within proven ratio $\rho$ | no guarantee |
| Running time | possibly exponential | polynomial, proven | usually fast, often no bound |
| Example | backtracking, branch and bound, DP | matching-based vertex cover, MST-based metric TSP | nearest neighbour, simulated annealing |
| Use when | small or structured instances | need a certified quality | any answer quickly; guarantee not needed |

**Limits** *(supplementary)*: not every problem has a good ratio. General TSP (without the triangle inequality) cannot be approximated within any constant factor unless $\mathrm P=\mathrm{NP}$; vertex cover is conjectured not to admit a ratio better than 2; Christofides' algorithm gives 1.5 for metric TSP; knapsack has a fully polynomial-time approximation scheme (FPTAS) with ratio $1+\varepsilon$ for any $\varepsilon>0$.

### 2.4 Randomized algorithms (7.4)

**Definition.** A **randomized algorithm** makes random choices (reads random bits) during execution, so its behaviour on a fixed input varies from run to run. Its running time and/or its output are then **random variables**; analysis is by probability over the algorithm's own coin flips, *not* over a distribution of inputs.

**Two classes.**

| | **Las Vegas** | **Monte Carlo** |
|---|---|---|
| Correctness | **always correct** | may be wrong with probability $\le\varepsilon$ |
| Running time | random (analysed by **expected** time) | fixed (or bounded) |
| Failure | never wrong, only sometimes slow | wrong answer with small probability |
| Examples | randomized quick sort, randomized selection | Freivalds' matrix-product check, Miller-Rabin primality test, Karger's min cut *(supplementary)* |

A Monte Carlo algorithm has **one-sided error** if it errs in only one direction (Freivalds: if it says "wrong" the product is certainly wrong; if it says "right" it may be mistaken). **Conversions:** a Monte Carlo algorithm whose answer can be *checked* quickly becomes Las Vegas by repeating until the check passes; a Las Vegas algorithm becomes Monte Carlo by stopping after a time limit (Markov's inequality bounds the failure probability).

**Random variables and expected running time.** A **random variable** $X$ maps outcomes to numbers; its **expectation** is $E[X]=\sum_xx\Pr[X=x]$. Two tools do most of the work:

- **Linearity of expectation:** $E[\sum_iX_i]=\sum_iE[X_i]$, **even when the $X_i$ are dependent**.
- **Indicator variables:** $X_A=1$ if event $A$ happens and $0$ otherwise; then $E[X_A]=\Pr[A]$. The total count of events is the sum of indicators.

**Randomized quick sort.** Choose the pivot **uniformly at random** from the subarray. The worst case $\Theta(n^2)$ still exists but no *input* triggers it systematically (no adversary can prepare a bad input without knowing our coin flips); the **expected** number of comparisons is $2(n+1)H_n-4n\approx2n\ln n=\Theta(n\log n)$ for every input, where $H_n=1+\frac12+\dots+\frac1n$ (derivation in Section 4.6). With $n=500$ and sorted input: the first-element-pivot version makes $124{,}750$ comparisons, the randomized version averaged 4,799 (theory: 4,806; program 5.4).

**Error probability and confidence amplification.** If a Monte Carlo algorithm errs with probability $p<1$ (one-sided) and the runs are independent, then $k$ repetitions all err with probability $p^k$, which falls **exponentially** in $k$. Example: $p=\tfrac12$ per round: $k=10$ gives $2^{-10}\approx0.001$, $k=20$ about $10^{-6}$. For two-sided error, take the **majority vote** of $k$ runs; Chernoff bounds show the error again falls exponentially *(supplementary)*. A Las Vegas algorithm can be made to run fast with high probability by restarting.

**Benefits.** Simplicity, no bad inputs (worst case moved to unlucky coin flips), often big speed-ups, and tiny error probabilities (smaller than hardware failure probability).

**Limitations.** Needs a good source of randomness (pseudo-random generators in practice); correct for Monte Carlo only with high probability, not certainty; bounds are **expected** or probabilistic, not worst case; results are harder to reproduce (fix a seed when debugging); unsuitable where an incorrect answer is intolerable unless amplified enough.

```mermaid
flowchart TD
  R["Randomized algorithm"] --> LV["Las Vegas"]
  R --> MC["Monte Carlo"]
  LV --> LV1["always correct"]
  LV --> LV2["running time random:<br/>analyse E[time]"]
  MC --> MC1["fixed running time"]
  MC --> MC2["answer wrong with prob. p"]
  MC2 --> AMP["repeat k times: error p^k"]
```

*Reading the diagram.* The two classes trade exactly one resource: Las Vegas spends unpredictable time to be always correct; Monte Carlo spends predictable time to be probably correct, and repetition drives its error towards zero.

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why KMP never moves the text pointer backwards

When a mismatch occurs with $j$ pattern characters matched at text position $i$, the last $j$ text characters equal $P[0..j-1]$. Any new alignment that could still produce a match must have a prefix of $P$ lying inside that stretch as a suffix of what was matched: the longest such is $\pi[j-1]$. All shorter alignments are impossible and all longer ones were impossible by definition of $\pi$. So only the pattern pointer moves (back to $\pi[j-1]$); the text pointer $i$ always moves forward. The failure function is computed by the same technique matching $P$ against itself.

### 3.2 Choosing a string-matching algorithm

- Short pattern, short text, or random text: naive is simplest and fast.
- Adversarial or repetitive text (DNA, logs): KMP's worst-case guarantee matters.
- Many patterns at once or plagiarism-style fingerprinting: Rabin-Karp (hash set of patterns).
- *(Supplementary)* Boyer-Moore skips ahead using the pattern's end and is often fastest in practice for long patterns; the Aho-Corasick automaton handles many patterns in $O(n+\text{total length})$; suffix arrays/trees index the *text* for repeated queries.

### 3.3 Why a power of two, and what the FFT really computes

The even/odd split needs $n$ even at every level, so $n$ is padded to a power of 2 (padding with zero coefficients does not change the polynomial). The FFT is **exact** in exact arithmetic; it is not an approximation of the DFT. It needs only $O(n\log n)$ operations because the $n$ outputs share sub-computations: the DFT matrix $\big[\omega_n^{jk}\big]$ has a recursive structure in which the same size-$n/2$ transforms serve two halves of the output.

### 3.4 Approximation: the role of assumptions

The ratio 2 for metric TSP depends on the triangle inequality in exactly one step (shortcutting). If a shortcut can *increase* the length, the guarantee is lost; indeed, for arbitrary weights no constant ratio is achievable unless $\mathrm P=\mathrm{NP}$. Always state the assumptions with the guarantee.

### 3.5 Randomization: expected versus worst case

The $O(n\log n)$ bound of randomized quick sort is an *expectation over the random pivots*. It holds for every fixed input, which is different from "average-case analysis over random inputs". Individual runs can be slow (in the program the maximum over 200 runs was 6,404 comparisons against a mean of 4,799), but runs near the worst case $n(n-1)/2$ have vanishingly small probability.

## 4. Mathematical Foundations and Derivations

### 4.1 KMP running time $O(n+m)$ (amortised)

**Claim.** The matching loop does $O(n)$ operations; the same argument gives $O(m)$ for computing $\pi$. *Proof.* Let $k$ be the number of matched characters (the "potential"). Each text character causes at most **one increase** of $k$ (by 1). Each fall-back $k\leftarrow\pi[k-1]$ strictly decreases $k$ (since $\pi[k-1]<k$) and $k\ge0$ always. Therefore the total number of decreases over the whole scan cannot exceed the total number of increases, which is at most $n$. Hence total fall-backs $\le n$ and total work $\le2n$. $\square$ *Check (program 5.1):* on $n=1000$ the program uses 1,991 comparisons, within the bound $2n=2000$, while the naive method needs 9,910.

### 4.2 Computing the failure function

The recurrence follows from: if $P[0..k-1]$ is a proper prefix that is also a suffix of $P[0..i-1]$ and $P[k]=P[i]$, then $P[0..k]$ is a prefix-suffix of $P[0..i]$. The set of candidate lengths for $P[0..i-1]$ is $\pi[i-1],\ \pi[\pi[i-1]-1],\dots$ (the chain of borders). So for $i=1,\dots,m-1$: start with $k=\pi[i-1]$; while $k>0$ and $P[i]\ne P[k]$, set $k\leftarrow\pi[k-1]$; if $P[i]=P[k]$ then $k\leftarrow k+1$; set $\pi[i]=k$. The amortised argument of 4.1 gives $O(m)$.

### 4.3 The inverse DFT

**Claim.** If $y_k=\sum_{j}a_j\omega_n^{jk}$ then $a_j=\frac1n\sum_ky_k\omega_n^{-jk}$. *Proof.* Substitute:
$$\frac1n\sum_{k=0}^{n-1}y_k\,\omega_n^{-jk}=\frac1n\sum_{k=0}^{n-1}\Big(\sum_{l=0}^{n-1}a_l\,\omega_n^{lk}\Big)\omega_n^{-jk}=\frac1n\sum_{l=0}^{n-1}a_l\sum_{k=0}^{n-1}\omega_n^{(l-j)k}.$$
By the summation lemma the inner sum is $n$ when $l=j$ and $0$ otherwise (then $l-j\not\equiv0\bmod n$ since $|l-j|<n$). Hence the whole expression equals $\frac1n\cdot a_j\cdot n=a_j$. $\square$ *Summation lemma proof:* for $\omega=\omega_n^m\ne1$ the sum is a geometric series: $\sum_{k=0}^{n-1}\omega^k=\frac{\omega^n-1}{\omega-1}=0$ because $\omega^n=1$.

### 4.4 Correctness and cost of the FFT

**Derivation of the butterfly.** From $A(x)=A^{[0]}(x^2)+xA^{[1]}(x^2)$, evaluate at $x=\omega_n^k$ for $k<n/2$:
$$y_k=A^{[0]}(\omega_n^{2k})+\omega_n^kA^{[1]}(\omega_n^{2k})=A^{[0]}(\omega_{n/2}^k)+\omega_n^kA^{[1]}(\omega_{n/2}^k)=y^{[0]}_k+\omega_n^ky^{[1]}_k,$$
using cancellation $\omega_n^{2k}=\omega_{n/2}^k$. For $k+n/2$: $\omega_n^{2(k+n/2)}=\omega_n^{2k}\omega_n^{n}=\omega_n^{2k}$, so the sub-transforms are the same values, while $\omega_n^{k+n/2}=\omega_n^k\omega_n^{n/2}=-\omega_n^k$ by halving. Therefore $y_{k+n/2}=y^{[0]}_k-\omega_n^ky^{[1]}_k$. $\square$

**Cost.** Two subproblems of size $n/2$ plus $n/2$ butterflies of constant cost: $T(n)=2T(n/2)+\Theta(n)$. By the Master Theorem ($a=2,b=2,f(n)=\Theta(n)=\Theta(n^{\log_ba})$, Case 2), $T(n)=\Theta(n\log n)$. The inverse FFT is the same algorithm with $\omega_n^{-1}$ and a final division by $n$. *Check:* the program's FFT matches the direct DFT to $2.6\times10^{-14}$ for $n=8$ and the round trip returns the original coefficients.

### 4.5 Approximation proofs

**Vertex cover (recalled).** The matched edges are disjoint, so any cover has at least $|M|$ vertices: $\mathrm{OPT}\ge|M|$. The output $C$ (both ends of each matched edge) has $|C|=2|M|\le2\,\mathrm{OPT}$, and is a cover because a maximal matching leaves no edge with both ends outside $C$. $\square$

**Metric TSP.** *Step 1: $w(\mathrm{MST})\le\mathrm{OPT}$.* Remove any one edge from an optimal tour: the result is a spanning tree of weight $\le\mathrm{OPT}$ (weights are non-negative), and the MST is no heavier. *Step 2: the full walk.* Traversing the MST around its boundary (each tree edge twice) is a closed walk of length $2w(\mathrm{MST})$ visiting every city. *Step 3: shortcutting.* The preorder tour skips already-visited vertices; by the triangle inequality replacing a path $u\to\dots\to w$ by the direct edge $u\to w$ cannot increase the length. So the tour length $L\le2w(\mathrm{MST})\le2\,\mathrm{OPT}$. $\square$ *Check (program 5.3):* on 100 random 8-city Euclidean instances the MST weight never exceeded the optimum, the tour never exceeded twice the MST, and the worst observed tour/OPT ratio was 1.338.

### 4.6 Expected comparisons of randomized quick sort

Let $z_1<z_2<\dots<z_n$ be the sorted elements (distinct for simplicity) and $X_{ij}$ the indicator that $z_i$ and $z_j$ ($i<j$) are ever compared. Total comparisons $X=\sum_{i<j}X_{ij}$, so by linearity $E[X]=\sum_{i<j}\Pr[z_i\text{ compared with }z_j]$.

*Key fact:* $z_i$ and $z_j$ are compared **iff** the first pivot chosen from the set $Z_{ij}=\{z_i,z_{i+1},\dots,z_j\}$ is $z_i$ or $z_j$. (If a pivot strictly between them is chosen first, they are separated and never compared; before any element of $Z_{ij}$ is chosen as pivot they stay in the same subarray.) All $j-i+1$ elements of $Z_{ij}$ are equally likely to be that first pivot, so
$$\Pr[X_{ij}=1]=\frac2{j-i+1}.$$
Then, with $k=j-i+1$,
$$E[X]=\sum_{i=1}^{n-1}\sum_{j=i+1}^n\frac2{j-i+1}=\sum_{i=1}^{n-1}\sum_{k=2}^{n-i+1}\frac2k<\sum_{i=1}^{n-1}2\,(H_n-1)<2nH_n=O(n\log n),$$
where $H_n=\sum_{k=1}^n\frac1k\le1+\ln n$. The exact value is $2(n+1)H_n-4n$. *Check:* $n=3$: pairs $(1,2)$ and $(2,3)$ are compared with probability $\frac22=1$, pair $(1,3)$ with probability $\frac23$, total $2\tfrac23$, and the formula gives $2\cdot4\cdot\frac{11}6-12=2\tfrac23$. $\square$

### 4.7 Freivalds' algorithm and error amplification

**Task.** Check whether $AB=C$ for $n\times n$ matrices without multiplying them ($O(n^3)$ or $O(n^{2.4})$). **Algorithm:** pick a random vector $r\in\{0,1\}^n$; compute $A(Br)$ and $Cr$ (each $O(n^2)$ via matrix-vector products); if they differ answer "$AB\ne C$" (certainly correct); otherwise answer "equal". Repeat $k$ times with independent $r$.

**Error bound.** If $AB=C$ the algorithm always answers "equal". If $AB\ne C$, let $D=AB-C\ne0$ and pick a row $d$ of $D$ with a nonzero entry $d_t$. The check passes in that row only if $d\cdot r=0$, i.e. $r_t=-\frac1{d_t}\sum_{s\ne t}d_sr_s$. Fix all other coordinates of $r$: at most **one** of the two values of $r_t\in\{0,1\}$ satisfies this, so $\Pr[\text{pass}]\le\frac12$. With $k$ independent rounds the error is $\le2^{-k}$. $\square$ *Check (program 5.4):* for a product with one wrong entry, the wrong $C$ was wrongly accepted in 993/2000 trials with $k=1$ (bound 0.5), 504/2000 with $k=2$ (bound 0.25), 50/2000 with $k=5$ (bound 0.031) and 1/2000 with $k=10$ (bound 0.001): exactly the exponential decay predicted.

## 5. Executable Models (Python)

The programs use only the standard library. Output is shown under each program and quoted in Section 6.

### 5.1 Naive, KMP and Rabin-Karp

```python
def naive(T, P):
    """Return (matches, character comparisons)."""
    n, m, hits, cmp_ = len(T), len(P), [], 0
    for s in range(n - m + 1):
        j = 0
        while j < m:
            cmp_ += 1
            if T[s + j] != P[j]:
                break
            j += 1
        if j == m:
            hits.append(s)
    return hits, cmp_

def failure(P):
    """pi[i] = length of longest proper prefix of P[:i+1] that is
    also a suffix of it."""
    pi, k = [0] * len(P), 0
    for i in range(1, len(P)):
        while k and P[i] != P[k]:
            k = pi[k - 1]
        if P[i] == P[k]:
            k += 1
        pi[i] = k
    return pi

def kmp(T, P):
    pi, k, hits, cmp_ = failure(P), 0, [], 0
    for i, c in enumerate(T):
        while k:
            cmp_ += 1
            if c == P[k]:
                break
            k = pi[k - 1]
        else:
            cmp_ += 1
        if c == P[k]:
            k += 1
        if k == len(P):
            hits.append(i - k + 1)
            k = pi[k - 1]
    return hits, cmp_

def rabin_karp(T, P, base=256, mod=101):
    """Return (matches, hash hits, false positives)."""
    n, m = len(T), len(P)
    if m > n:
        return [], 0, 0
    h = pow(base, m - 1, mod)
    hp = ht = 0
    for i in range(m):
        hp = (hp * base + ord(P[i])) % mod
        ht = (ht * base + ord(T[i])) % mod
    hits, equal, false_pos = [], 0, 0
    for s in range(n - m + 1):
        if hp == ht:
            equal += 1
            if T[s:s + m] == P:
                hits.append(s)
            else:
                false_pos += 1
        if s < n - m:
            ht = ((ht - ord(T[s]) * h) * base
                  + ord(T[s + m])) % mod
    return hits, equal, false_pos

P = "ababaca"
print("failure(ababaca) =", failure(P))
print("failure(aabaaab) =", failure("aabaaab"))
T = "abababacabababaca"
print("T =", T)
print("naive:", naive(T, P))
print("kmp  :", kmp(T, P))
print("rk   :", rabin_karp(T, P))
assert naive(T, P)[0] == kmp(T, P)[0] == rabin_karp(T, P)[0]

n = 1000
Tw, Pw = "a" * n, "a" * 9 + "b"
print("worst case, n=1000, m=10:")
print("  naive comparisons:", naive(Tw, Pw)[1])
print("  kmp comparisons  :", kmp(Tw, Pw)[1])

# Rabin-Karp with a tiny modulus: many false positives
T2 = "the quick brown fox jumps over the lazy dog " * 5
for mod in (7, 101, 1_000_003):
    h, e, f = rabin_karp(T2, "lazy", mod=mod)
    print(f"mod={mod}: matches={h} hash hits={e} false={f}")
```

Output:

```text
failure(ababaca) = [0, 0, 1, 2, 3, 0, 1]
failure(aabaaab) = [0, 1, 0, 1, 2, 2, 3]
T = abababacabababaca
naive: ([2, 10], 37)
kmp  : ([2, 10], 19)
rk   : ([2, 10], 3, 1)
worst case, n=1000, m=10:
  naive comparisons: 9910
  kmp comparisons  : 1991
mod=7: matches=[35, 79, 123, 167, 211] hash hits=24 false=19
mod=101: matches=[35, 79, 123, 167, 211] hash hits=5 false=0
mod=1000003: matches=[35, 79, 123, 167, 211] hash hits=5 false=0
```

*Implementation notes.* `failure` is KMP's preprocessing (the pattern matched against itself). In `kmp` the `while k:` loop with its `else` counts one comparison per character test; after a full match `k` falls back to `pi[k-1]` so overlapping matches are found. `rabin_karp` rolls the hash with `(ht - T[s]*h)*base + T[s+m]` and **always verifies** equal hashes, so false positives cost time but never correctness.

### 5.2 DFT, FFT and polynomial multiplication

```python
import cmath
import random

def dft_naive(a):
    n = len(a)
    w = cmath.exp(2j * cmath.pi / n)
    return [sum(a[j] * w ** (j * k) for j in range(n))
            for k in range(n)]

def fft(a, invert=False):
    """Recursive radix-2 FFT; len(a) must be a power of 2."""
    n = len(a)
    if n == 1:
        return a[:]
    sign = -1 if invert else 1
    w_n = cmath.exp(sign * 2j * cmath.pi / n)
    ev, od = fft(a[0::2], invert), fft(a[1::2], invert)
    y, w = [0] * n, 1
    for k in range(n // 2):
        t = w * od[k]
        y[k] = ev[k] + t               # butterfly
        y[k + n // 2] = ev[k] - t
        w *= w_n
    return y

def ifft(y):
    n = len(y)
    return [v / n for v in fft(y, invert=True)]

def short(v):
    out = []
    for z in v:
        r, i = round(z.real, 4), round(z.imag, 4)
        out.append(f"{r:g}" if i == 0 else f"{r:g}{i:+g}i")
    return out

# Small example: (1 + 2x)(3 + x) = 3 + 7x + 2x^2, padded to n = 4
A, B = [1, 2, 0, 0], [3, 1, 0, 0]
FA, FB = fft(A), fft(B)
print("DFT(A) =", short(FA))
print("DFT(B) =", short(FB))
FC = [x * y for x, y in zip(FA, FB)]
print("A*B pointwise =", short(FC))
C = ifft(FC)
print("inverse =", short(C))
print("coefficients =", [round(z.real) for z in C])

# Check against direct DFT and direct convolution
rnd = random.Random(5)
a = [rnd.randint(-5, 5) for _ in range(8)]
d1, d2 = dft_naive(a), fft(a)
print("max |naive - fft| (n=8):",
      f"{max(abs(x - y) for x, y in zip(d1, d2)):.1e}")
print("round trip ok:", [round(z.real) for z in ifft(fft(a))] == a)

def poly_mul(p, q):
    n = 1
    while n < len(p) + len(q) - 1:
        n *= 2
    fp = fft(p + [0] * (n - len(p)))
    fq = fft(q + [0] * (n - len(q)))
    r = ifft([x * y for x, y in zip(fp, fq)])
    return [round(z.real) for z in r[:len(p) + len(q) - 1]]

def school(p, q):
    r = [0] * (len(p) + len(q) - 1)
    for i, x in enumerate(p):
        for j, y in enumerate(q):
            r[i + j] += x * y
    return r

p = [rnd.randint(0, 9) for _ in range(6)]
q = [rnd.randint(0, 9) for _ in range(5)]
print("p =", p, " q =", q)
print("FFT product   :", poly_mul(p, q))
print("school product:", school(p, q))
assert poly_mul(p, q) == school(p, q)

print(f"{'n':<9}{'n^2':<18}{'n*log2(n)'}")
for n in (8, 64, 1024, 2**20):
    print(f"{n:<9}{n * n:<18,}{n * (n.bit_length() - 1):,}")
```

Output:

```text
DFT(A) = ['3', '1+2i', '-1', '1-2i']
DFT(B) = ['4', '3+1i', '2', '3-1i']
A*B pointwise = ['12', '1+7i', '-2', '1-7i']
inverse = ['3', '7', '2', '0']
coefficients = [3, 7, 2, 0]
max |naive - fft| (n=8): 2.6e-14
round trip ok: True
p = [0, 2, 1, 5, 7, 3]  q = [6, 8, 1, 9, 3]
FFT product   : [0, 12, 22, 40, 101, 94, 79, 81, 48, 9]
school product: [0, 12, 22, 40, 101, 94, 79, 81, 48, 9]
n        n^2               n*log2(n)
8        64                24
64       4,096             384
1024     1,048,576         10,240
1048576  1,099,511,627,776 20,971,520
```

*Implementation notes.* `fft` is the recursive radix-2 algorithm with the butterfly `y[k] = ev[k] + t`, `y[k + n//2] = ev[k] - t`; the inverse reuses it with the conjugate root and a division by $n$. `poly_mul` pads to a power of two and rounds the real parts, since floating-point results are only approximately integral.

### 5.3 Approximation: metric TSP and vertex cover

```python
import math
import random
from itertools import permutations

def vc_approx(edges):
    C = set()
    for u, v in edges:
        if u not in C and v not in C:
            C |= {u, v}
    return C

def dist(p, q):
    return math.hypot(p[0] - q[0], p[1] - q[1])

def tour_len(pts, order):
    return sum(dist(pts[order[i]], pts[order[(i + 1) % len(order)]])
               for i in range(len(order)))

def mst_prim(pts):
    n, inT, par = len(pts), {0}, {}
    best = {v: (dist(pts[0], pts[v]), 0) for v in range(1, n)}
    while len(inT) < n:
        v = min(best, key=lambda x: best[x][0])
        par[v] = best.pop(v)[1]
        inT.add(v)
        for u in best:
            d = dist(pts[v], pts[u])
            if d < best[u][0]:
                best[u] = (d, v)
    return par

def tsp_2approx(pts):
    """MST + preorder walk (shortcuts). Needs the triangle ineq."""
    par = mst_prim(pts)
    kids = {v: [] for v in range(len(pts))}
    for v, p in par.items():
        kids[p].append(v)
    order, stack = [], [0]
    while stack:
        v = stack.pop()
        order.append(v)
        stack.extend(reversed(kids[v]))
    mst_w = sum(dist(pts[v], pts[p]) for v, p in par.items())
    return order, mst_w

def tsp_opt(pts):
    n = len(pts)
    return min(tour_len(pts, (0,) + p)
               for p in permutations(range(1, n)))

rnd = random.Random(2)
worst = 0.0
for _ in range(100):
    pts = [(rnd.random() * 100, rnd.random() * 100)
           for _ in range(8)]
    order, w = tsp_2approx(pts)
    L, opt = tour_len(pts, order), tsp_opt(pts)
    assert w <= opt + 1e-9 and L <= 2 * w + 1e-9
    worst = max(worst, L / opt)
print("100 random 8-city instances: MST <= OPT, tour <= 2*MST")
print("worst observed tour/OPT ratio:", round(worst, 3))

# Vertex cover on a path 1-2-3-4-5 (optimum {2, 4}, size 2)
E = [(1, 2), (2, 3), (3, 4), (4, 5)]
C = vc_approx(E)
print("vertex cover approx:", sorted(C), "size", len(C),
      "| optimum 2 -> ratio", len(C) / 2)
```

Output:

```text
100 random 8-city instances: MST <= OPT, tour <= 2*MST
worst observed tour/OPT ratio: 1.338
vertex cover approx: [1, 2, 3, 4] size 4 | optimum 2 -> ratio 2.0
```

*Implementation notes.* `tsp_2approx` builds a Prim MST, then lists vertices in DFS preorder; the closing edge returns to the start. The assertion checks both proof steps: $w(\mathrm{MST})\le\mathrm{OPT}$ and $L\le2\,w(\mathrm{MST})$.

### 5.4 Randomized quick sort and Freivalds' check

```python
import math
import random

def quicksort(a, rnd, counter):
    """Randomized quick sort; counter[0] counts comparisons."""
    if len(a) <= 1:
        return a
    p = a[rnd.randrange(len(a))]       # random pivot
    lo, eq, hi = [], [], []
    counter[0] += len(a) - 1           # pivot is not compared
    for x in a:
        (lo if x < p else eq if x == p else hi).append(x)
    return quicksort(lo, rnd, counter) + eq + quicksort(hi, rnd,
                                                        counter)

def det_first_pivot(a, counter):
    if len(a) <= 1:
        return a
    p, rest = a[0], a[1:]
    counter[0] += len(rest)
    lo = [x for x in rest if x < p]
    hi = [x for x in rest if x >= p]
    return det_first_pivot(lo, counter) + [p] + det_first_pivot(
        hi, counter)

n = 500
rnd = random.Random(1)
data = list(range(n))          # sorted: worst for a[0] pivot
c = [0]
det_first_pivot(data, c)
print(f"first-element pivot, sorted n={n}: {c[0]} comparisons")
runs = []
for _ in range(200):
    c = [0]
    out = quicksort(data[:], rnd, c)
    assert out == sorted(data)
    runs.append(c[0])
mean = sum(runs) / len(runs)
print(f"randomized, same input: mean {mean:.0f}, "
      f"min {min(runs)}, max {max(runs)}")
H = sum(1 / i for i in range(1, n + 1))
print(f"theory 2(n+1)H_n - 4n = {2 * (n + 1) * H - 4 * n:.0f}"
      f" | n(n-1)/2 = {n * (n - 1) // 2}")

# Monte Carlo: Freivalds' check of a matrix product
def matmul(A, B):
    n = len(A)
    return [[sum(A[i][k] * B[k][j] for k in range(n))
             for j in range(n)] for i in range(n)]

def freivalds(A, B, C, rounds, rnd):
    n = len(A)
    for _ in range(rounds):
        r = [rnd.randint(0, 1) for _ in range(n)]
        Br = [sum(B[i][j] * r[j] for j in range(n))
              for i in range(n)]
        ABr = [sum(A[i][j] * Br[j] for j in range(n))
               for i in range(n)]
        Cr = [sum(C[i][j] * r[j] for j in range(n))
              for i in range(n)]
        if ABr != Cr:
            return False               # certainly wrong
    return True                        # probably right

rnd = random.Random(4)
n = 6
A = [[rnd.randint(0, 9) for _ in range(n)] for _ in range(n)]
B = [[rnd.randint(0, 9) for _ in range(n)] for _ in range(n)]
C = matmul(A, B)
Cbad = [row[:] for row in C]
Cbad[2][3] += 1                        # one wrong entry
print("correct C accepted:", freivalds(A, B, C, 10, rnd))
for k in (1, 2, 5, 10):
    miss = sum(freivalds(A, B, Cbad, k, rnd) for _ in range(2000))
    print(f"k={k:<2}: wrong C accepted {miss:>4}/2000 times"
          f" (bound 2^-k = {2 ** -k:.4f})")
```

Output:

```text
first-element pivot, sorted n=500: 124750 comparisons
randomized, same input: mean 4799, min 4207, max 6404
theory 2(n+1)H_n - 4n = 4806 | n(n-1)/2 = 124750
correct C accepted: True
k=1 : wrong C accepted  993/2000 times (bound 2^-k = 0.5000)
k=2 : wrong C accepted  504/2000 times (bound 2^-k = 0.2500)
k=5 : wrong C accepted   50/2000 times (bound 2^-k = 0.0312)
k=10: wrong C accepted    1/2000 times (bound 2^-k = 0.0010)
```

*Implementation notes.* The comparison counter adds `len(a) - 1` per call (the pivot is not compared with itself), matching the analysis. Freivalds uses 0/1 random vectors and returns `False` as soon as a round fails (a certain answer); `True` means "probably equal".

**Complexity summary.**

| Algorithm | Time | Space |
|---|---|---|
| Naive matching | $O((n-m+1)m)$ | $O(1)$ |
| KMP | $\Theta(m)+O(n)$ | $O(m)$ |
| Rabin-Karp | expected $O(n+m)$, worst $O(nm)$ | $O(1)$ |
| Direct DFT | $\Theta(n^2)$ | $O(n)$ |
| FFT | $\Theta(n\log n)$ | $O(n)$ |
| Vertex cover 2-approx | $O(V+E)$ | $O(V)$ |
| Metric TSP 2-approx | $O(n^2)$ with Prim on a complete graph | $O(n)$ |
| Randomized quick sort | expected $O(n\log n)$, worst $O(n^2)$ | $O(\log n)$ expected stack |
| Freivalds | $O(kn^2)$ | $O(n)$ |

## 6. Worked Examples

### Example 1: KMP failure function, step by step

**Problem.** Compute $\pi$ for $P=\texttt{ababaca}$. **Solution.** $\pi[0]=0$ by definition. $i=1$ ($b$): $k=0$, $b\ne P[0]=a$, so $\pi[1]=0$. $i=2$ ($a$): $k=0$, $a=P[0]$, $k=1$, $\pi[2]=1$. $i=3$ ($b$): $k=1$, $b=P[1]$, $k=2$, $\pi[3]=2$. $i=4$ ($a$): $k=2$, $a=P[2]$, $k=3$, $\pi[4]=3$. $i=5$ ($c$): $k=3$, $c\ne P[3]=b$: fall back $k=\pi[2]=1$; $c\ne P[1]=b$: $k=\pi[0]=0$; $c\ne a$, so $\pi[5]=0$. $i=6$ ($a$): $k=0$, $a=P[0]$, $\pi[6]=1$. Result $[0,0,1,2,3,0,1]$, matching the program.

### Example 2: KMP versus naive on a text

**Problem.** Find $\texttt{ababaca}$ in $T=\texttt{abababacabababaca}$ ($n=17$, $m=7$). **Solution.** Matches occur at shifts **2** and **10**. The naive algorithm needs **37** character comparisons; KMP needs **19** (program 5.1). Intuition at the first attempt (shift 0): $P=\texttt{ababaca}$ matches the first 5 text characters $\texttt{ababa}$, then $T[5]=\texttt b$ fails against $P[5]=\texttt c$. The naive algorithm restarts at shift 1; KMP sets $k=\pi[4]=3$ (the matched $\texttt{aba}$ is a prefix) and continues comparing $T[5]$ with $P[3]$, never re-reading the text.

### Example 3: Rabin-Karp rolling hash by hand

**Problem.** Search $P=\texttt{35}$ in $T=\texttt{2359}$ (digits as characters) with base $d=10$ and modulus $q=7$. **Solution.** $h=d^{m-1}\bmod q=10\bmod7=3$. Pattern hash $=35\bmod7=0$. First window $23$: $t_0=23\bmod7=2$. Roll to the next window using $t_1=\big(10\,(t_0-2\cdot3)+5\big)\bmod7=(10\cdot(-4)+5)\bmod7=-35\bmod7=0$ (agrees with $35\bmod7=0$): hash hit; verify: $T[1..2]=\texttt{35}=P$, a **true match at shift 1**. Roll again: $t_2=\big(10\,(0-3\cdot3)+9\big)\bmod7=-81\bmod7=3$ (and $59\bmod7=3$): no hit. Note that $\texttt{14}$ or $\texttt{70}$ would also hash to 0: equal hashes do not prove equality, hence the verification step.

### Example 4: FFT on a 4-point example without skipping steps

**Problem.** Multiply $A(x)=1+2x$ and $B(x)=3+x$ using the FFT with $n=4$ (degree-bound of the product is 3, so $n=4$ suffices). Principal root $\omega_4=e^{2\pi i/4}=i$; powers: $\omega^0=1,\ \omega^1=i,\ \omega^2=-1,\ \omega^3=-i$.

**Solution.**

1. *Pad:* $a=(1,2,0,0)$, $b=(3,1,0,0)$.
2. *FFT of $a$ by recursion.* Even-index part $(1,0)$, odd-index part $(2,0)$. A size-2 transform uses $\omega_2=-1$: $\mathrm{FFT}(1,0)=(1+0,\ 1-0)=(1,1)$; $\mathrm{FFT}(2,0)=(2,2)$. Butterflies with $\omega_4^k$: $y_0=1+1\cdot2=3$; $y_1=1+i\cdot2=1+2i$; $y_2=1-1\cdot2=-1$; $y_3=1-i\cdot2=1-2i$. So $\mathrm{DFT}(a)=(3,\ 1+2i,\ -1,\ 1-2i)$. *Direct check:* $A(i)=1+2i$, $A(-1)=-1$ ✓.
3. *FFT of $b$:* even $(3,0)\to(3,3)$, odd $(1,0)\to(1,1)$; $y_0=3+1=4$; $y_1=3+i=3+i$; $y_2=3-1=2$; $y_3=3-i$. $\mathrm{DFT}(b)=(4,\ 3+i,\ 2,\ 3-i)$.
4. *Pointwise product:* $y_0=3\cdot4=12$; $y_1=(1+2i)(3+i)=3+i+6i+2i^2=1+7i$; $y_2=(-1)(2)=-2$; $y_3=(1-2i)(3-i)=1-7i$. So $\hat c=(12,\ 1+7i,\ -2,\ 1-7i)$.
5. *Inverse DFT* $c_j=\frac14\sum_k\hat c_k\,\omega^{-jk}$, using $\omega^{-1}=-i$: $c_0=\frac14(12+1+7i-2+1-7i)=\frac{12}4=3$; $c_1=\frac14\big(12+(1+7i)(-i)+(-2)(-1)+(1-7i)(i)\big)=\frac14(12+7-i+2+7+i)=\frac{28}4=7$; $c_2=\frac14\big(12-(1+7i)-2-(1-7i)\big)=\frac84=2$; $c_3=\frac14\big(12+(1+7i)\,i+(-2)(-1)+(1-7i)(-i)\big)=\frac14\big(12+(i-7)+2+(-i-7)\big)=0$ (here $\omega^{-3}=i$, $\omega^{-6}=-1$, $\omega^{-9}=-i$).

**Result:** $C(x)=3+7x+2x^2$, equal to $(1+2x)(3+x)=3+x+6x+2x^2$ ✓ (program 5.2 prints the same).

### Example 5: Cost of multiplying two large polynomials

**Problem.** Multiply two polynomials of 1024 coefficients each. **Solution.** Coefficient method: about $1024^2=1{,}048{,}576$ multiplications. FFT: pad to $N=2048$ and do three transforms of $N\log_2N=2048\times11=22{,}528$ butterfly-level steps each plus $2048$ pointwise products, roughly $7\times10^4$ operations, about 15 times fewer (constants ignored); the gap grows with $n$ (for $n=2^{20}$ the single-transform counts differ by a factor of about $5\times10^4$, table in Section 2.2).

### Example 6: Metric TSP, 2-approximation

**Problem.** Four cities at $(0,0),(0,2),(2,2),(2,0)$ (corners of a square, Euclidean distances). **Solution.** The MST uses three sides of length 2: weight 6 (a lower bound for OPT). Rooted at $(0,0)$ with the tree path $(0,0)\!-\!(0,2)\!-\!(2,2)\!-\!(2,0)$, the preorder tour is $(0,0),(0,2),(2,2),(2,0)$ and back: length $2+2+2+2=8=\mathrm{OPT}$. The guarantee only promises $\le2\cdot6=12$; the real ratio is 1. A bad case needs a tree whose preorder shortcuts are long (random instances in program 5.3 reach ratio 1.338).

### Example 7: Randomized quick sort expectation for $n=3$

**Problem.** Compute the expected number of comparisons for three distinct elements. **Solution.** Rank the elements $z_1<z_2<z_3$. By Section 4.6: $\Pr[z_1,z_2\text{ compared}]=\frac2{2}=1$, $\Pr[z_2,z_3]=1$, $\Pr[z_1,z_3]=\frac23$. Expected comparisons $=1+1+\frac23=2\frac23$. Direct check: with probability $\frac13$ the pivot is the median (2 comparisons, both halves trivial); with probability $\frac23$ the pivot is an extreme: 2 comparisons, then the remaining two elements need 1 more (3 total): $\frac13\cdot2+\frac23\cdot3=\frac83$ ✓.

### Example 8: Confidence amplification

**Problem.** A Monte Carlo test wrongly answers "yes" with probability at most $\frac12$ on a "no" instance and never errs on "yes" instances. How many independent repetitions give error below $10^{-6}$? **Solution.** Need $2^{-k}<10^{-6}$, i.e. $k>6\log_210\approx19.93$, so $k=20$ ($2^{-20}\approx9.5\times10^{-7}$). Program 5.4: for Freivalds the empirical error with $k=10$ was 1/2000 against the bound $2^{-10}\approx0.001$.

## 7. Comparative Analysis

| | Naive | KMP | Rabin-Karp |
|---|---|---|---|
| Idea | try every shift | reuse matched prefix via $\pi$ | compare rolling hashes, verify hits |
| Worst case | $O(nm)$ | $O(n+m)$ | $O(nm)$ |
| Typical | near linear | linear | linear |
| Extra space | none | $O(m)$ | none |
| Strength | simplicity | guaranteed linear, streaming | multiple patterns, 2-D |
| Error | none | none | none (verified), only extra work |

| Task | Direct | With transform |
|---|---|---|
| Polynomial multiplication | $\Theta(n^2)$ | $\Theta(n\log n)$ via FFT |
| DFT | $\Theta(n^2)$ | $\Theta(n\log n)$ |

**Approximation, heuristic, exact, randomized: how they differ.**

| Approach | Output | Guarantee | Typical use |
|---|---|---|---|
| Exact | optimal | optimal, time may be exponential | small or structured instances |
| Approximation | feasible, near-optimal | proven ratio $\rho$, polynomial time | NP-hard optimisation with certified quality |
| Heuristic | feasible, usually good | none | speed over guarantees |
| Las Vegas | always correct | expected time | quick sort, selection |
| Monte Carlo | correct with high probability | error $\le\varepsilon$, fixed time | primality tests, verification |

**Easily confused ideas.**

| Pair | Difference |
|---|---|
| Randomized algorithm vs average-case analysis | randomization is in the algorithm's coin flips and holds for *every input*; average-case assumes a random *input* distribution |
| Las Vegas vs Monte Carlo | correct-always/random-time vs random-answer/fixed-time |
| Approximation ratio vs actual ratio | ratio is a worst-case guarantee; actual ratios are usually smaller |
| Hash collision vs true match | equal hashes need verification (Rabin-Karp) |
| DFT vs FFT | the DFT is the *transform*; the FFT is a fast *algorithm* for it |

## 8. Real-World Applications and Case Studies

| Area | Technique | Use |
|---|---|---|
| Text editors, `grep`, search | Boyer-Moore, KMP-style automata | find-in-document |
| Plagiarism and malware scans | Rabin-Karp, multi-pattern hashing | fingerprints of many signatures |
| Bioinformatics | KMP, suffix structures | locate DNA motifs in genomes |
| Audio, images, communications | FFT | spectrum analysis, filtering, compression, OFDM in Wi-Fi/LTE |
| Big-number arithmetic | FFT multiplication | cryptography and computer algebra libraries |
| Logistics and network design | approximation | vehicle routing, monitor placement, facility location |
| Cryptography | Miller-Rabin (Monte Carlo) | generating large primes |
| Sorting libraries, databases | randomized pivots/hashing | robust performance on any input order |
| Verification of computations | Freivalds-style checks | detect errors in matrix products cheaply |

**Case study: audio filtering.** A signal of 1 million samples is convolved with a 1 million-tap filter. Direct convolution is about $10^{12}$ multiplications. With the FFT the cost is three transforms of size $2^{21}\approx2.1$ million, about $2^{21}\times21\approx4.4\times10^7$ butterfly-level steps each, so around $10^8$ operations in total (constants ignored): minutes versus a fraction of a second.

**Case study: virus signature search.** An antivirus must check a file against 10,000 signatures of equal length $m$. Rabin-Karp hashes each signature once into a set; one pass computes the rolling hash of every window of the file and looks it up in $O(1)$; only hash hits are verified. Total about $O(n+10{,}000\,m)$ expected, against $10{,}000$ separate scans.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Skipping verification in Rabin-Karp. Equal hashes do not imply equal strings; with a small modulus the program found 19 false positives against 5 true matches. The verified version is always correct; an unverified one is only probably correct and is a different (Monte Carlo) algorithm.

> **Watch Out:** Defining the KMP failure value as *any* prefix-suffix or counting the whole string. $\pi[i]$ is the longest **proper** prefix of $P[0..i]$ that is also a suffix (so $\pi[i]<i+1$). For $\texttt{aaaa}$, $\pi=[0,1,2,3]$, never $4$ at the last position.

> **Watch Out:** Forgetting to pad to a power of two, or to allocate $\deg A+\deg B+1$ points. Too few points make the product wrap around (circular convolution) and give wrong coefficients. Remember also to divide by $n$ in the inverse and to use $\omega^{-1}$.

> **Watch Out:** Quoting the approximation ratio without its assumptions. The metric-TSP ratio of 2 requires symmetric distances satisfying the triangle inequality; for general weights no constant ratio exists unless $\mathrm P=\mathrm{NP}$. Also an approximation ratio is a worst-case promise, not the typical performance.

> **Watch Out:** Confusing expected-time analysis with average-case over inputs. Randomized quick sort is $O(n\log n)$ **in expectation on every input** because the algorithm picks the pivot randomly; a fixed-pivot quick sort is only fast on average over random inputs (and took 124,750 comparisons on sorted input in program 5.4).

> **Watch Out:** Thinking a Monte Carlo "yes" is certain. One-sided Freivalds can only prove *inequality* with certainty; "equal" holds with probability $\ge1-2^{-k}$. Conversely a Las Vegas algorithm is never wrong, only occasionally slow.

> **Watch Out:** Assuming repeated runs help when they are not independent. The $p^k$ bound needs independent random choices in each repetition; reusing the same random bits repeats the same error.

## 10. Exam-Oriented Solved Problems

**Q1 (failure function).** Compute $\pi$ for $P=\texttt{abcabcab}$. *Answer.* $[0,0,0,1,2,3,4,5]$: positions 3 to 7 continue the repeating block $\texttt{abc}$ so each extends the border by one ($\texttt{a},\texttt{ab},\texttt{abc},\texttt{abca},\texttt{abcab}$).

**Q2 (KMP shift).** With $P=\texttt{ababaca}$, a mismatch occurs after matching 5 characters. Where does the comparison resume? *Answer.* $k=\pi[4]=3$: the text character that failed is compared with $P[3]$; the text pointer does not move back.

**Q3 (naive worst case).** Give an input on which the naive algorithm does $\Theta(nm)$ work and count it for $n=1000$, $m=10$. *Answer.* $T=a^{1000}$, $P=a^9b$; each of the $991$ shifts costs 10 comparisons: $9{,}910$. KMP uses $1{,}991\le2n$.

**Q4 (Rabin-Karp).** Explain false positives and how the algorithm stays correct. State its expected and worst-case times. *Answer.* Different windows may share a hash modulo $q$; on each hash hit the $m$ characters are compared, so the output is exact. Expected $O(n+m)$ (few spurious hits for large $q$); worst case $O(nm)$ (many hits, e.g. all-equal text).

**Q5 (DFT by hand).** Compute the 4-point DFT of $(1,2,3,4)$. *Solution.* $\omega=i$: $y_0=10$; $y_1=1+2i+3i^2+4i^3=1+2i-3-4i=-2-2i$; $y_2=1-2+3-4=-2$; $y_3=1-2i-3+4i=-2+2i$ (via FFT: even $(1,3)\to(4,-2)$, odd $(2,4)\to(6,-2)$, then $y_0=4+6$, $y_1=-2+i(-2)$, $y_2=4-6$, $y_3=-2-i(-2)$).

**Q6 (complexity of FFT).** Derive $T(n)=\Theta(n\log n)$. *Answer.* Two half-size transforms plus $n/2$ butterflies: $T(n)=2T(n/2)+\Theta(n)$; Master Theorem Case 2 with $a=b=2$, $f(n)=\Theta(n)$ gives $\Theta(n\log n)$. The recursion tree has $\log_2n$ levels of $\Theta(n)$ work each.

**Q7 (roots of unity).** Why does the recursion work only for $n$ even and with $n$-th roots of unity? *Answer.* The squares of the $n$ roots of unity are the $n/2$ roots of unity, each hit twice (halving lemma), so a size-$n$ evaluation reduces to size-$n/2$ evaluations at *half as many points*; with arbitrary points squaring would not shrink the set and no work would be saved.

**Q8 (approximation).** Prove the 2-approximation for vertex cover and for metric TSP in two sentences each. *Answer.* *VC:* the matching edges are disjoint so any cover needs $\ge|M|$ vertices, and we output $2|M|$. *TSP:* an optimal tour minus an edge is a spanning tree, so $w(\mathrm{MST})\le\mathrm{OPT}$; the preorder shortcut tour is no longer than twice the MST walk by the triangle inequality, so $L\le2\,\mathrm{OPT}$.

**Q9 (Las Vegas vs Monte Carlo).** Classify: randomized quick sort, Freivalds, Miller-Rabin, randomized selection. *Answer.* Randomized quick sort and randomized selection are Las Vegas (always correct, random time). Freivalds and Miller-Rabin are Monte Carlo (fixed time, small error probability, one-sided).

**Q10 (expected comparisons).** Why is the probability that $z_i$ and $z_j$ are compared $\frac2{j-i+1}$? *Answer.* They are compared iff the first pivot chosen among the $j-i+1$ elements $z_i,\dots,z_j$ is $z_i$ or $z_j$; each element of that set is equally likely to be first. Summing and using linearity of expectation gives $2(n+1)H_n-4n=O(n\log n)$.

**Q11 (amplification).** An algorithm errs with probability $\le\frac13$ per run (one-sided). How many runs bring the error below $0.001$? *Answer.* $3^{-k}<0.001\iff k>\log_3 1000\approx6.29$, so $k=7$ ($3^{-7}\approx0.00046$).

## 11. Independent Practice Questions

1. Compute the KMP failure function of $\texttt{aabaaab}$ and trace KMP on the text $\texttt{aabaabaaab}$, listing every fall-back of $k$ and the shifts at which the pattern is found. Then explain why the text pointer never moves backward.
2. Show the rolling-hash update for $T=\texttt{31415}$, $P=\texttt{41}$, $d=10$, $q=7$: compute the pattern hash, the hash of every window, mark hash hits and spurious hits, and state the expected and worst-case running time of Rabin-Karp with justification.
3. Using the radix-2 FFT, multiply $A(x)=2+x$ and $B(x)=1+3x$. Show all four DFT values of $A$ and of $B$, the pointwise products, and the inverse transform, and check against direct multiplication. Explain what goes wrong if only $n=2$ points are used.
4. State the approximation ratio and the assumptions of the MST-based algorithm for metric TSP. Prove the ratio, and construct (or explain) why dropping the triangle inequality breaks the proof.
5. Define Las Vegas and Monte Carlo algorithms and give one example of each. For randomized quick sort derive $\Pr[z_i,z_j\text{ compared}]$ and use it to obtain the expected number of comparisons for $n=4$; then explain how many independent repetitions of a one-sided Monte Carlo algorithm with error $\frac12$ are needed to reach error below $10^{-9}$.

## 12. Quick Revision Sheet

**Definitions.**

- **Valid shift** $s$: $T[s..s+m-1]=P$. **Failure function** $\pi[i]$: longest proper prefix of $P[0..i]$ that is also its suffix.
- **Rolling hash:** $t_{s+1}=\big(d(t_s-T[s]h)+T[s+m]\big)\bmod q$, $h=d^{m-1}\bmod q$.
- **DFT:** $y_k=\sum_ja_j\omega_n^{jk}$, $\omega_n=e^{2\pi i/n}$. **Inverse:** $a_j=\frac1n\sum_ky_k\omega_n^{-jk}$.
- **Butterfly:** $y_k=y^{[0]}_k+\omega_n^ky^{[1]}_k$, $y_{k+n/2}=y^{[0]}_k-\omega_n^ky^{[1]}_k$.
- **$\rho$-approximation (min):** $C\le\rho\,\mathrm{OPT}$ in polynomial time.
- **Las Vegas:** always correct, random time. **Monte Carlo:** fixed time, may err; error after $k$ independent runs $p^k$.

**Complexities.**

| Algorithm | Time |
|---|---|
| Naive | $O(nm)$ |
| KMP | $O(n+m)$ |
| Rabin-Karp | expected $O(n+m)$, worst $O(nm)$ |
| DFT / FFT | $\Theta(n^2)$ / $\Theta(n\log n)$ |
| Polynomial product (FFT) | $O(n\log n)$ |
| Vertex cover (matching) | ratio 2, $O(V+E)$ |
| Metric TSP (MST + preorder) | ratio 2 |
| Randomized quick sort | expected $2(n+1)H_n-4n\approx1.39\,n\log_2n$ |
| Freivalds | $O(kn^2)$, error $\le2^{-k}$ |

**Key facts.**

- KMP: amortised argument (increases of $k$ $\le n$, so fall-backs $\le n$).
- Roots of unity: $\omega_n^{n/2}=-1$; squares of $n$-th roots are $(n/2)$-th roots; $\sum_j\omega_n^{jk}=0$ for $k\not\equiv0$.
- FFT recurrence $T(n)=2T(n/2)+\Theta(n)$; pad to a power of two with $\ge\deg A+\deg B+1$ points.
- Metric TSP: $\mathrm{MST}\le\mathrm{OPT}$, tour $\le2\,\mathrm{MST}$; needs the triangle inequality.
- $\Pr[z_i,z_j\text{ compared}]=\frac2{j-i+1}$; linearity of expectation.

**Traps:** unverified Rabin-Karp hits; improper vs proper prefix in $\pi$; forgetting padding or the $1/n$ factor; approximation ratio without assumptions; confusing expected time over coin flips with average over inputs; non-independent repetitions.

## 13. Further Reading and Knowledge Connections

**Connections.** KMP's amortised analysis uses the technique of Topic 2; the FFT is a textbook divide-and-conquer algorithm solved by the Master Theorem (Topics 2 and 4); metric-TSP approximation uses the MST of Topic 5 and the NP-hardness of Topic 6; randomized quick sort extends Topic 3; and the Monte Carlo and Las Vegas ideas return in hashing and probabilistic data structures. The final topic (8) turns to practical implementation and lab scope.

**Established references.**

- Cormen, Leiserson, Rivest, Stein, *Introduction to Algorithms*: chapters on string matching, polynomials and the FFT, approximation algorithms, and probabilistic analysis and randomized algorithms.
- Motwani and Raghavan, *Randomized Algorithms*; Mitzenmacher and Upfal, *Probability and Computing*.
- Vazirani, *Approximation Algorithms*; Williamson and Shmoys, *The Design of Approximation Algorithms*.
- Gusfield, *Algorithms on Strings, Trees and Sequences* (string matching in depth).
- *(Supplementary, optional advanced):* Boyer-Moore and Aho-Corasick, suffix arrays, number-theoretic transforms, Christofides' algorithm, polynomial-time approximation schemes, Karger's min-cut algorithm, derandomization.
