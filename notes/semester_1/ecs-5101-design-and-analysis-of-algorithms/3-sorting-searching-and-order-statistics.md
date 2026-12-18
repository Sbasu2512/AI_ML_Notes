# Sorting, Searching, and Order Statistics

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** Sorting is arranging a shelf of books by title; searching is finding one book; selection is asking "which is the 5th book alphabetically?" without arranging the whole shelf. Sorting makes everything after it cheaper (binary search, merging, duplicate detection), so it is among the most studied problems in computing. The surprising result of this topic is how many *different* good answers exist: quicksort is fastest in practice, merge sort is stable and predictable, heap sort needs no extra memory, and counting, radix and bucket sort beat the "$n\log n$ barrier" by not comparing elements at all.

**The problem.**

- *Sorting:* given a sequence $a_1,\dots,a_n$, output a permutation $a'_1\le a'_2\le\dots\le a'_n$.
- *Searching:* decide whether a key $x$ occurs in the data and where.
- *Selection (order statistics):* find the $k$-th smallest element, the minimum ($k=1$), the maximum ($k=n$) or the median ($k=\lceil n/2\rceil$).

**Scope (core syllabus).** 3.1 Quick sort, 3.2 Merge sort, 3.3 Heap sort, 3.4 Sorting in linear time (counting, radix, bucket, and the comparison lower bound), 3.5 Searching and order statistics (linear and binary search, selection, quickselect). Items marked *(supplementary)* (Hoare partition, three-way partitioning, median-of-medians, simultaneous min and max) go beyond the breakdown.

**Prerequisites.** Arrays, recursion, binary trees (Topic 1), asymptotic notation and recurrences including the Master Theorem (Topic 2).

```mermaid
flowchart TD
  S["Sorting, searching,<br/>order statistics"] --> CB["Comparison sorts<br/>Omega(n log n)"]
  S --> NC["Non-comparison sorts<br/>linear time under assumptions"]
  S --> SE["Searching and selection"]
  CB --> Q["3.1 Quick sort<br/>divide, in place"]
  CB --> M["3.2 Merge sort<br/>divide, stable"]
  CB --> H["3.3 Heap sort<br/>heap, in place"]
  NC --> C["Counting sort"]
  NC --> R["Radix sort"]
  NC --> B["Bucket sort"]
  SE --> LB["Linear and binary search"]
  SE --> QS["Quickselect<br/>expected O(n)"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Properties used to compare sorting algorithms

**Definitions.**

| Property | Meaning |
|---|---|
| **Comparison sort** | determines order only by comparing pairs of elements ($a_i\le a_j$?) |
| **In place** | uses $O(1)$ (or $O(\log n)$) auxiliary memory besides the input array |
| **Stable** | elements with equal keys keep their original relative order |
| **Adaptive** | runs faster on partially sorted input |
| **Internal vs external** | data fits in memory vs does not (external sorting is beyond this topic) |

**Why stability matters.** Sort a list of students first by name and then (stably) by grade: students with the same grade remain in name order. An unstable second sort would destroy the name ordering. Radix sort depends on this property (Section 2.5).

### 2.2 Quick sort (3.1)

**Definition.** **Quick sort** (Hoare, 1960) is a divide-and-conquer sorting algorithm: choose a **pivot**, **partition** the array so that every element before the pivot's final position is $\le$ the pivot and every element after it is $\ge$ the pivot, then sort the two parts recursively.

**Intuition.** To alphabetise a pile of cards, pick one card, make a "before" pile and an "after" pile, and sort each pile the same way. After one partition the pivot is already in its final place.

**Purpose.** It sorts in place with a very small inner loop, which makes it the fastest comparison sort on typical data despite its poor worst case.

**Working (Lomuto partition, pivot = last element).**

1. Choose $a[hi]$ as the pivot; let $i=lo-1$ mark the end of the "$\le$ pivot" region.
2. Scan $j=lo,\dots,hi-1$: if $a[j]\le$ pivot, increment $i$ and swap $a[i]\leftrightarrow a[j]$.
3. Finally swap the pivot into position $i+1$ and return $i+1$.
4. Recurse on $a[lo..p-1]$ and $a[p+1..hi]$.

**Partition invariant (correctness).** At the start of each iteration of the scan:

$$a[lo..i]\le\text{pivot},\qquad a[i+1..j-1]>\text{pivot},\qquad a[hi]=\text{pivot}$$

*Initialisation:* before the first iteration both regions are empty, so the claim holds vacuously. *Maintenance:* if $a[j]>$ pivot it simply joins the "$>$" region by incrementing $j$; if $a[j]\le$ pivot, swapping it with $a[i+1]$ (the first element of the "$>$" region) and incrementing $i$ extends the "$\le$" region and keeps the "$>$" region contiguous. *Termination:* when $j=hi$ every element is in one of the two regions, and swapping the pivot with $a[i+1]$ places it between them. Correctness of the whole sort follows by induction on the array length: after partitioning, the pivot is in its final sorted position, and the two sub-arrays are strictly smaller and are sorted by the induction hypothesis.

**Pivot selection.**

| Strategy | Effect |
|---|---|
| Last / first element | simple; **worst case on already sorted input** (pivot is the extreme every time) |
| Random element | no fixed bad input; expected $O(n\log n)$ for every input (**randomized quick sort**) |
| Median-of-three (first, middle, last) *(supplementary)* | avoids the sorted-input trap in practice |
| True median | guarantees balanced splits but costs $O(n)$ to find (Section 2.7) |

**Complexity.**

| Case | Situation | Recurrence | Time |
|---|---|---|---|
| Best | pivot always the median | $T(n)=2T(n/2)+\Theta(n)$ | $\Theta(n\log n)$ |
| Average | random pivot / random input | expected splits unbalanced but not extreme | $\Theta(n\log n)$ (about $1.39\,n\log_2n$ comparisons) |
| Worst | pivot always the minimum or maximum (sorted input with last-element pivot) | $T(n)=T(n-1)+\Theta(n)$ | $\Theta(n^2)$ |

*Even a lopsided split is fine:* if every partition splits 9:1, $T(n)=T(9n/10)+T(n/10)+\Theta(n)$ has $\log_{10/9}n$ levels each costing at most $n$, so $T(n)=O(n\log n)$. Only a split of constant size versus the rest ($0{:}n-1$) is bad.

**In-place, stability, space.** The partition rearranges the array by swaps, so quick sort is **in place** apart from the recursion stack: $O(\log n)$ on average, $O(n)$ in the worst case (reducible to $O(\log n)$ by recursing into the smaller part first and looping over the larger one). It is **not stable**: partition swaps jump over equal elements (shown in Section 5.1).

```mermaid
flowchart TD
  A["[9 4 7 3 10 1 8 2]<br/>pivot 2"] --> B["[1] 2 [7 3 10 9 8 4]<br/>pivot 4"]
  B --> C["[3] 4 [10 9 8 7]<br/>pivot 7"]
  C --> D["7 [9 8 10]<br/>pivot 10"]
  D --> E["[8 9] 10<br/>pivot 8"]
```

*Reading the diagram.* Each node shows a sub-array with its pivot. The bracketed parts are the sub-problems created by partitioning (with the last element as pivot, this input produces a lopsided but short chain). The pivots 2, 4, 7, 10, 8 each end in their final sorted positions.

### 2.3 Merge sort (3.2)

**Definition.** **Merge sort** (von Neumann, 1945) is a divide-and-conquer algorithm that splits the array into two halves, sorts each recursively, and **merges** the two sorted halves into one sorted sequence.

**Intuition.** Two sorted stacks of exam papers are combined into one sorted stack by repeatedly taking the smaller top paper. Sorting a big stack: split it in half, sort the halves the same way, then combine.

**Purpose.** It gives a guaranteed $\Theta(n\log n)$ running time on every input and is stable, at the price of $\Theta(n)$ extra memory.

**Merge procedure.** Maintain indices $i$ into the left run $L$ and $j$ into the right run $R$. While both runs have elements, append the smaller of $L[i]$ and $R[j]$ to the output (taking $L[i]$ when equal, which makes the sort stable) and advance that index. When one run is exhausted, append the rest of the other. *Correctness (loop invariant):* the output holds the $i+j$ smallest elements of $L\cup R$ in sorted order, and $L[i]$, $R[j]$ are the smallest remaining elements of their runs, so the smaller of the two is the smallest remaining element overall.

**Recurrence and complexity.** Splitting is $O(1)$ (index arithmetic) and merging $n$ elements takes at most $n-1$ comparisons and $n$ moves:

$$T(n)=2T(n/2)+\Theta(n)\ \Rightarrow\ T(n)=\Theta(n\log n)$$

by case 2 of the Master Theorem ($a=2$, $b=2$, $f(n)=n=n^{\log_22}$); equivalently the recursion tree has $\log_2n+1$ levels each costing $n$. The count of comparisons lies between $\tfrac n2\log_2n$ (best) and $n\lceil\log_2n\rceil-2^{\lceil\log_2n\rceil}+1$ (worst, $=n\log_2n-n+1$ for powers of two).

**Space and stability.** The merge needs an auxiliary array of size up to $n$: $\Theta(n)$ auxiliary space (plus $O(\log n)$ recursion stack). It is **stable** because equal elements are taken from the left run first. It is not in place.

```mermaid
flowchart TD
  A["38 27 43 3 9 82 10"] --> B["38 27 43"]
  A --> C["3 9 82 10"]
  B --> D["38"]
  B --> E["27 43"]
  C --> F["3 9"]
  C --> G["82 10"]
  E --> H["merge: 27 43"]
  D --> I["merge: 27 38 43"]
  H --> I
  F --> J["merge: 3 9"]
  G --> K["merge: 10 82"]
  J --> L["merge: 3 9 10 82"]
  K --> L
  I --> M["merge: 3 9 10 27 38 43 82"]
  L --> M
```

*Reading the diagram.* The top half splits (divide); the merge nodes combine sorted runs bottom-up (combine). The final merge produces the sorted array; compare with the printed trace in Section 5.2.

### 2.4 Heap sort (3.3)

**Definition.** A **binary heap** is a complete binary tree stored in an array that satisfies the **heap property**: in a **max-heap** every node is $\ge$ its children (so the root is the maximum); in a **min-heap** every node is $\le$ its children (the root is the minimum). **Heap sort** builds a max-heap from the array and then repeatedly extracts the maximum.

**Intuition.** A tournament bracket where the winner is always at the top: remove the champion, replay the matches along one path, and a new champion appears. Repeating this yields the elements in order.

**Array representation (0-based).** Because the tree is complete it is stored without pointers: node $i$ has left child $2i+1$, right child $2i+2$ and parent $\lfloor(i-1)/2\rfloor$. A heap of $n$ elements has height $\lfloor\log_2n\rfloor$; the leaves are the indices $\lfloor n/2\rfloor,\dots,n-1$, so the last internal node is $\lfloor n/2\rfloor-1$.

```mermaid
flowchart TD
  N0["10 (i=0)"] --> N1["5 (i=1)"]
  N0 --> N2["8 (i=2)"]
  N1 --> N3["4 (i=3)"]
  N1 --> N4["1 (i=4)"]
  N2 --> N5["3 (i=5)"]
  N2 --> N6["7 (i=6)"]
```

*Reading the diagram.* This is the max-heap $[10,5,8,4,1,3,7]$ drawn as a tree; every parent is at least as large as its children. The array order is the level-by-level (left-to-right) reading of the tree.

**Operations.**

- **Heapify (sift-down)** at node $i$ (assuming both subtrees are already heaps): swap $a[i]$ with its larger child if that child is larger, and continue down until the heap property holds. Cost $O(h_i)$, the height of node $i$, at most $O(\log n)$.
- **Build-heap:** call heapify for $i=\lfloor n/2\rfloor-1$ down to $0$ (bottom-up). Cost $O(n)$ (Section 4.2).
- **Extract-max:** swap the root with the last element, shrink the heap by one, heapify the root. Cost $O(\log n)$.
- **Heap sort:** build the max-heap; then for $end=n-1,\dots,1$ swap $a[0]\leftrightarrow a[end]$ (the maximum goes to its final place) and heapify the root on $a[0..end-1]$.

**Complexity.** Build-heap $O(n)$ plus $n-1$ extractions of $O(\log n)$ each: $T(n)=O(n)+O(n\log n)=\Theta(n\log n)$ in the best, average and worst cases. **Space:** $O(1)$ auxiliary: **in place**. **Stability:** **not stable** (long-distance swaps with the root move equal keys past each other).

### 2.5 Sorting in linear time (3.4)

**The comparison lower bound.** Every comparison sort needs $\Omega(n\log n)$ comparisons in the worst case (proved in Section 4.3). To beat it an algorithm must use information other than pairwise comparisons, for example that the keys are small integers.

**Counting sort.**

- **Definition.** Sorts $n$ integers with keys in $\{0,1,\dots,k\}$ by counting how many times each key occurs and using those counts to place elements directly.
- **Working.** (1) *Frequency:* $count[v]=$ number of elements with key $v$. (2) *Prefix sums:* $count[v]\leftarrow count[v]+count[v-1]$, so $count[v]$ is the number of keys $\le v$, that is, one past the last output position for key $v$. (3) *Place elements scanning the input from right to left:* decrement $count[key]$ and write the element at that index. Scanning right to left makes the sort **stable**.
- **Complexity.** $\Theta(n+k)$ time and $\Theta(n+k)$ space. It is linear when $k=O(n)$ and hopeless when $k\gg n$ (for example 64-bit keys).

**Radix sort.**

- **Definition.** Sorts $n$ numbers of $d$ digits (base $b$) by sorting on one digit at a time with a **stable** sort, starting from the **least significant digit** (LSD).
- **Why a stable subroutine is mandatory.** After sorting by the lower digits, the order among numbers that tie on the current digit must be preserved, because that order carries the work of the earlier passes. An unstable subroutine would scramble it.
- **Complexity.** $d$ passes of counting sort with $k=b-1$: $\Theta(d\,(n+b))$. For $n$ integers below $n^c$ (so $d=c$ digits in base $n$) this is $\Theta(n)$.

**Bucket sort.**

- **Definition.** Assumes the input is drawn from a distribution that spreads evenly over an interval, say uniformly over $[0,1)$. Distribute the $n$ elements into $n$ equal-width buckets, sort each bucket (insertion sort), and concatenate.
- **Expected time $\Theta(n)$** under the uniformity assumption (Section 4.4); worst case $\Theta(n^2)$ (all elements in one bucket) or $\Theta(n\log n)$ with a better bucket sort.

**Conditions for linear-time sorting.** Counting sort: integer keys in a range $k=O(n)$. Radix sort: keys of a bounded number of digits. Bucket sort: keys uniformly distributed (or any known distribution that can be flattened). If none of these assumptions holds, use a comparison sort.

| | Counting | Radix (LSD) | Bucket |
|---|---|---|---|
| Time | $\Theta(n+k)$ | $\Theta(d(n+b))$ | $\Theta(n)$ expected |
| Space | $\Theta(n+k)$ | $\Theta(n+b)$ | $\Theta(n)$ |
| Stable | yes | yes (if each pass is) | depends on the bucket sort |
| Needs | integer keys in $0..k$ | fixed-length digit keys | uniform distribution |

### 2.6 Searching (3.5)

**Linear search.** Scan the elements one by one until the key is found or the data ends. *Precondition:* none (works on unsorted data and linked lists). *Time:* best $O(1)$, worst and average $\Theta(n)$ (average $(n+1)/2$ comparisons if the key is present). *Space:* $O(1)$.

**Binary search.** Repeatedly compare the key with the middle element of a sorted range and discard the half that cannot contain it. *Preconditions:* the data is **sorted** and supports **random access** (an array, not a linked list). *Time:* worst $\lfloor\log_2n\rfloor+1$ comparisons, $\Theta(\log n)$ (recurrence $T(n)=T(n/2)+1$); best $O(1)$. *Space:* $O(1)$ iteratively. Searching once in an unsorted array is cheaper with linear search than sorting first ($O(n)<O(n\log n)$); sorting pays off when many searches follow: $k$ binary searches cost $O(n\log n+k\log n)$ versus $O(kn)$.

### 2.7 Selection and order statistics (3.5)

**Definition.** The **$k$-th order statistic** of a set is its $k$-th smallest element; the minimum is the 1st, the maximum the $n$-th, the **median** the $\lceil n/2\rceil$-th. The **selection problem** asks for the $k$-th order statistic.

**Approaches.**

| Method | Idea | Time |
|---|---|---|
| Minimum or maximum | one scan; $n-1$ comparisons, which is optimal | $\Theta(n)$ |
| Min and max together *(supplementary)* | compare elements in pairs, then compare winners with the running min and max: $\lceil3n/2\rceil-2$ comparisons | $\Theta(n)$ |
| **Sorting-based** | sort, then return $a[k-1]$ | $\Theta(n\log n)$ |
| **Quickselect** | partition around a pivot as in quick sort, then recurse into **one** side only | expected $\Theta(n)$, worst $\Theta(n^2)$ |
| Median of medians *(supplementary)* | choose the pivot as the median of the medians of groups of 5, guaranteeing a balanced split | worst case $\Theta(n)$ |

**Quickselect working.** Partition around a pivot; if the pivot's final index $p$ equals $k-1$ it is the answer; if $p>k-1$ search the left part for the same $k$; otherwise search the right part for $k-(p+1)$. Unlike quick sort it follows only one branch, so the work shrinks geometrically.

**Applications.** Median and percentiles (statistics), outlier removal and trimmed means, finding the top-$k$ items, threshold selection in nearest-neighbour and ranking systems, and choosing pivots for balanced partitioning.

```mermaid
flowchart TD
  S["Find k-th smallest"] --> P["Partition around a pivot,<br/>pivot lands at index p"]
  P --> C{"p compared with k-1"}
  C -->|"p = k-1"| A["Answer: the pivot"]
  C -->|"p > k-1"| L["Recurse left, same k"]
  C -->|"p < k-1"| R["Recurse right,<br/>k minus (p+1)"]
```

## 3. Detailed Theory and Working Mechanisms

**Why partition and merge are mirror images.** Quick sort does the hard work *before* the recursion (partitioning) and none after; merge sort does none before (splitting by index) and the hard work *after* (merging). Quick sort's difficulty is getting balanced splits; merge sort's splits are perfectly balanced by construction but it needs a buffer to merge.

**Why quick sort is fast in practice.** Its inner loop is a sequential scan with a comparison and an occasional swap, which is cache-friendly, and no extra array is needed. The $\Theta(n\log n)$ expectation holds with small constants (about $1.39\,n\log_2n$ comparisons), and random pivots make the worst case astronomically unlikely.

**Heap sort versus the others.** Heap sort has the best worst-case guarantee among in-place sorts but poor locality (it jumps between parent and child indices), so it is usually slower than quick sort in practice. It is useful when memory is tight and a guarantee is required.

**Why counting sort scans backwards.** After the prefix-sum step $count[v]$ points one past the last slot for key $v$. Writing the last element with key $v$ first, at $count[v]-1$, then decrementing, keeps equal keys in their original relative order.

**Stability checks.** Merge sort (taking the left element on ties) and counting sort (backward scan) are stable; quick sort (partition swaps) and heap sort (root swaps) are not, though any sort can be made stable by adding the original index as a tie-breaker key at the cost of extra space.

## 4. Mathematical Foundations and Derivations

### 4.1 Average-case comparisons of quick sort

**Claim.** With a uniformly random pivot, the expected number of comparisons is $E[C_n]\approx2n\ln n\approx1.39\,n\log_2n$.

*Derivation.* Let $z_1<z_2<\dots<z_n$ be the sorted elements. Two elements $z_i$ and $z_j$ are compared **at most once** (only when one of them is the pivot, after which the pivot is removed from further partitioning) and are compared **if and only if** one of them is the *first* element chosen as pivot among $\{z_i,z_{i+1},\dots,z_j\}$. (If a pivot between them is chosen first, they are separated and never compared; if neither end is chosen first they stay together until an end is.) Each of the $j-i+1$ elements of this set is equally likely to be the first pivot chosen from it, so

$$\Pr[z_i,z_j\text{ compared}]=\frac{2}{j-i+1}$$

where the 2 counts the two favourable choices ($z_i$ or $z_j$). Summing over all pairs (indicator random variables and linearity of expectation):

$$E[C_n]=\sum_{i=1}^{n-1}\sum_{j=i+1}^{n}\frac{2}{j-i+1}=\sum_{i=1}^{n-1}\sum_{k=2}^{n-i+1}\frac2k<2n\sum_{k=2}^{n}\frac1k=2n(H_n-1)\approx2n\ln n$$

where $k=j-i+1$ and $H_n=1+\tfrac12+\dots+\tfrac1n\approx\ln n+0.577$ is the harmonic number. Since $\ln n=\ln2\cdot\log_2n$, $2n\ln n=1.386\,n\log_2n$. *Exact value:* $E[C_n]=2(n+1)H_n-4n$; for $n=200$ this is $1563$, and the measured count on a random input of that size in Section 5.1 is $1600$.

### 4.2 Why build-heap is $O(n)$

A node at height $h$ (distance to the deepest leaf below it) costs $O(h)$ to heapify. A heap of $n$ nodes has at most $\lceil n/2^{h+1}\rceil$ nodes at height $h$ (half the nodes are leaves at height 0, a quarter at height 1, and so on). Hence

$$T_{build}\le\sum_{h=0}^{\lfloor\log_2n\rfloor}\left\lceil\frac n{2^{h+1}}\right\rceil O(h)=O\!\left(n\sum_{h=0}^{\infty}\frac h{2^h}\right)=O(2n)=O(n)$$

using the series $\sum_{h=0}^{\infty}h\,x^h=\dfrac{x}{(1-x)^2}$ at $x=\tfrac12$, which equals 2. *Intuition:* most nodes are near the bottom, where heapify is cheap; only the few near the root pay $\log n$. (Inserting the elements one at a time with sift-up would cost $\Theta(n\log n)$.) *Numerical check:* measured comparisons for build-heap are $1853$ for $n=1000$ and $18851$ for $n=10000$, below $2n$ and far below $n\log_2n$ ($9965$ and $132877$).

### 4.3 The $\Omega(n\log n)$ lower bound for comparison sorting

**Theorem.** Any comparison sort needs at least $\lceil\log_2(n!)\rceil=\Omega(n\log n)$ comparisons in the worst case.

*Proof.* Model the algorithm as a **decision tree**: each internal node is a comparison $a_i\le a_j$ with two outcomes, each leaf is an output order (a permutation). A correct algorithm must be able to produce every one of the $n!$ permutations of the input, so the tree has at least $n!$ leaves. A binary tree of height $h$ has at most $2^h$ leaves, so $2^h\ge n!$, giving $h\ge\log_2(n!)$. By $\log(n!)\ge\tfrac n2\log\tfrac n2$ (Topic 2) this is $\Omega(n\log n)$. The height $h$ is the worst-case number of comparisons. $\square$

```mermaid
flowchart TD
  R["a < b ?"] -->|yes| A["b < c ?"]
  R -->|no| B["a < c ?"]
  A -->|yes| L1["a b c"]
  A -->|no| C["a < c ?"]
  C -->|yes| L2["a c b"]
  C -->|no| L3["c a b"]
  B -->|yes| L4["b a c"]
  B -->|no| D["b < c ?"]
  D -->|yes| L5["b c a"]
  D -->|no| L6["c b a"]
```

*Reading the diagram.* The decision tree for sorting three elements has $3!=6$ leaves and depth $3=\lceil\log_26\rceil$, so three comparisons are necessary and sufficient. Merge sort and heap sort are therefore **asymptotically optimal** comparison sorts. *Numbers* (verified in Section 5.6): $\lceil\log_2n!\rceil=3,5,7,10,16,22$ for $n=3,4,5,6,8,10$.

### 4.4 Expected linear time of bucket sort

Let $n_i$ be the number of elements in bucket $i$; under the uniformity assumption $n_i$ is binomial with $n$ trials and success probability $1/n$. Sorting a bucket by insertion sort costs $O(n_i^2)$, so the expected total is $\sum_iE[O(n_i^2)]$. For a binomial variable $E[n_i^2]=\mathrm{Var}(n_i)+E[n_i]^2=n\cdot\tfrac1n\left(1-\tfrac1n\right)+1^2=2-\tfrac1n$. Therefore

$$E[T(n)]=\Theta(n)+n\cdot O\!\left(2-\frac1n\right)=\Theta(n)$$

*Interpretation:* most buckets hold 0, 1 or 2 elements, so the per-bucket sorting is $O(1)$ on average. If the distribution is skewed (many elements in one bucket) the bound is lost.

### 4.5 Expected time of quickselect and worst-case linear selection

*Quickselect.* A pivot in the middle half of the sorted order (probability $\tfrac12$) leaves a subproblem of size at most $\tfrac34n$. Each round costs $\le n$ comparisons and on average two rounds are needed for a good pivot, so $E[T(n)]\le E[T(3n/4)]+2n$, which sums to $2n\left(1+\tfrac34+\tfrac9{16}+\dots\right)=8n=O(n)$. The worst case (always the extreme pivot, one element removed per round) is $(n-1)+(n-2)+\dots+1=\Theta(n^2)$.

*Median of medians (supplementary).* Split the array into groups of 5, take each group's median ($O(n)$ total), and recursively find the median $x$ of these $n/5$ medians. At least $\tfrac3{10}n$ elements are $\le x$ and at least $\tfrac3{10}n$ are $\ge x$, so the larger side has at most $\tfrac7{10}n$ elements. Hence $T(n)\le T(n/5)+T(7n/10)+O(n)$. Since $\tfrac15+\tfrac7{10}=\tfrac9{10}<1$, the recursion tree's levels cost $n,\ \tfrac9{10}n,\ \left(\tfrac9{10}\right)^2n,\dots$, a geometric series, so $T(n)=O(n)$ in the **worst case**. The constant is large, so quickselect with a random pivot is used in practice.

### 4.6 Cost of simultaneous minimum and maximum *(supplementary)*

Finding the minimum and the maximum separately costs $2(n-1)$ comparisons. Processing elements in pairs costs 3 comparisons per pair (pair against itself, the smaller against the running minimum, the larger against the running maximum): for even $n$, $1+3\left(\tfrac n2-1\right)=\tfrac{3n}2-2$. For $n=100$ this is $148$ (verified in Section 5.5), against $198$.

## 5. Executable Models

All programs are standard-library Python and were run; the outputs shown are the actual outputs.

### 5.1 Quick sort

**Algorithm.** `partition` (Lomuto, pivot $=a[hi]$) returns the pivot's final index; `quicksort` recurses on both sides, optionally swapping a random element into the pivot position first. `comparisons` counts element comparisons. Time: $\Theta(n\log n)$ expected, $\Theta(n^2)$ worst; space $O(\log n)$ expected stack.

```python
import random

def partition(a, lo, hi, trace=False):
    """Lomuto: pivot = a[hi]. Invariant: a[lo..i] <= pivot,
    a[i+1..j-1] > pivot, a[hi] = pivot."""
    pivot, i = a[hi], lo - 1
    for j in range(lo, hi):
        if a[j] <= pivot:
            i += 1
            a[i], a[j] = a[j], a[i]
        if trace:
            print(f"  j={j} i={i} {a}")
    a[i + 1], a[hi] = a[hi], a[i + 1]
    return i + 1

def quicksort(a, lo=0, hi=None, pick="last"):
    if hi is None:
        hi = len(a) - 1
    if lo < hi:
        if pick == "random":
            r = random.randint(lo, hi)
            a[r], a[hi] = a[hi], a[r]
        p = partition(a, lo, hi)
        quicksort(a, lo, p - 1, pick)
        quicksort(a, p + 1, hi, pick)

A = [2, 8, 7, 1, 3, 5, 6, 4]
print("partition trace, pivot =", A[-1], A)
p = partition(A, 0, len(A) - 1, trace=True)
print("pivot index", p, "->", A)
print("left", A[:p], "pivot", A[p], "right", A[p + 1:])

B = [9, 4, 7, 3, 10, 1, 8, 2]
quicksort(B)
print("sorted:", B)

def comparisons(n, data, pick="last"):
    """Count element comparisons made by quicksort."""
    cnt = [0]
    def part(a, lo, hi):
        pv, i = a[hi], lo - 1
        for j in range(lo, hi):
            cnt[0] += 1
            if a[j] <= pv:
                i += 1
                a[i], a[j] = a[j], a[i]
        a[i + 1], a[hi] = a[hi], a[i + 1]
        return i + 1
    def qs(a, lo, hi):
        if lo < hi:
            if pick == "random":
                r = random.randint(lo, hi)
                a[r], a[hi] = a[hi], a[r]
            p = part(a, lo, hi)
            qs(a, lo, p - 1); qs(a, p + 1, hi)
    qs(data[:], 0, len(data) - 1)
    return cnt[0]

n = 200
random.seed(1)
rnd = random.sample(range(n), n)
print("n =", n, "sorted input, last pivot:",
      comparisons(n, list(range(n))),
      "n(n-1)/2 =", n * (n - 1) // 2)
print("sorted input, random pivot:",
      comparisons(n, list(range(n)), "random"))
print("random input, last pivot:", comparisons(n, rnd))

# instability: equal keys change relative order
recs = [("b", 2), ("a", 2), ("c", 1)]
keys = recs[:]
def qs_rec(a, lo, hi):
    if lo < hi:
        pv, i = a[hi][1], lo - 1
        for j in range(lo, hi):
            if a[j][1] <= pv:
                i += 1; a[i], a[j] = a[j], a[i]
        a[i + 1], a[hi] = a[hi], a[i + 1]
        qs_rec(a, lo, i); qs_rec(a, i + 2, hi)
qs_rec(keys, 0, 2)
print("input ", recs)
print("output", keys)
```

Output:

```text
partition trace, pivot = 4 [2, 8, 7, 1, 3, 5, 6, 4]
  j=0 i=0 [2, 8, 7, 1, 3, 5, 6, 4]
  j=1 i=0 [2, 8, 7, 1, 3, 5, 6, 4]
  j=2 i=0 [2, 8, 7, 1, 3, 5, 6, 4]
  j=3 i=1 [2, 1, 7, 8, 3, 5, 6, 4]
  j=4 i=2 [2, 1, 3, 8, 7, 5, 6, 4]
  j=5 i=2 [2, 1, 3, 8, 7, 5, 6, 4]
  j=6 i=2 [2, 1, 3, 8, 7, 5, 6, 4]
pivot index 3 -> [2, 1, 3, 4, 7, 5, 6, 8]
left [2, 1, 3] pivot 4 right [7, 5, 6, 8]
sorted: [1, 2, 3, 4, 7, 8, 9, 10]
n = 200 sorted input, last pivot: 19900 n(n-1)/2 = 19900
sorted input, random pivot: 1450
random input, last pivot: 1600
input  [('b', 2), ('a', 2), ('c', 1)]
output [('c', 1), ('a', 2), ('b', 2)]
```

The trace shows the invariant at work: after $j=3$ the "$\le4$" region is $[2,1]$; after $j=4$ it is $[2,1,3]$; the final swap puts 4 at index 3. On the sorted input of 200 elements with a last-element pivot, comparisons equal $n(n-1)/2=19900$ (the worst case); a random pivot cuts this to 1450; a random input gives 1600 comparisons (the theory predicts about 1563; the counts for random pivot and random input depend on the seed). The last lines show **instability**: the two records with key 2 appear as $(b),(a)$ in the input and $(a),(b)$ in the output.

### 5.2 Merge sort

**Algorithm.** Split at the middle, sort both halves recursively, `merge` them taking the left element on ties. Records are `(key, original_position)` pairs so stability can be checked. Time $\Theta(n\log n)$, auxiliary space $\Theta(n)$.

```python
def merge(left, right, counter):
    """Stable merge of two sorted lists; counts comparisons."""
    out, i, j = [], 0, 0
    while i < len(left) and j < len(right):
        counter[0] += 1
        if left[i][0] <= right[j][0]:      # <= keeps it stable
            out.append(left[i]); i += 1
        else:
            out.append(right[j]); j += 1
    out.extend(left[i:])                   # only one is non-empty
    out.extend(right[j:])
    return out

def merge_sort(a, counter, depth=0, trace=False):
    if len(a) <= 1:
        return a
    mid = len(a) // 2
    if trace:
        print("  " * depth + "split", [x[0] for x in a])
    L = merge_sort(a[:mid], counter, depth + 1, trace)
    R = merge_sort(a[mid:], counter, depth + 1, trace)
    m = merge(L, R, counter)
    if trace:
        print("  " * depth + "merge", [x[0] for x in m])
    return m

data = [(k, i) for i, k in enumerate([38, 27, 43, 3, 9, 82, 10])]
c = [0]
out = merge_sort(data, c, trace=True)
print("sorted:", [x[0] for x in out], "comparisons:", c[0])

# stability: equal keys keep their input order (second field)
recs = [(2, "b"), (1, "x"), (2, "a"), (1, "y")]
print(merge_sort(recs, [0]))

import math, random
random.seed(7)
for n in (16, 256, 4096):
    c = [0]
    merge_sort([(v, 0) for v in random.sample(range(n), n)], c)
    print(n, "comparisons", c[0],
          "n log2 n =", int(n * math.log2(n)))
```

Output:

```text
split [38, 27, 43, 3, 9, 82, 10]
  split [38, 27, 43]
    split [27, 43]
    merge [27, 43]
  merge [27, 38, 43]
  split [3, 9, 82, 10]
    split [3, 9]
    merge [3, 9]
    split [82, 10]
    merge [10, 82]
  merge [3, 9, 10, 82]
merge [3, 9, 10, 27, 38, 43, 82]
sorted: [3, 9, 10, 27, 38, 43, 82] comparisons: 13
[(1, 'x'), (1, 'y'), (2, 'b'), (2, 'a')]
16 comparisons 47 n log2 n = 64
256 comparisons 1724 n log2 n = 2048
4096 comparisons 43958 n log2 n = 49152
```

The trace reproduces the diagram of Section 2.3. The stability test keeps $(2,b)$ before $(2,a)$ and $(1,x)$ before $(1,y)$. The comparison counts (47, 1724, 43958) stay below the worst-case formula $n\log_2n-n+1$ (49, 1793, 45057) and above $\tfrac n2\log_2n$.

### 5.3 Heap sort

**Algorithm.** `heapify` sifts a node down; `build_heap` calls it from the last internal node to the root; `heap_sort` swaps the root with the last element of the shrinking heap and re-heapifies. A counter records comparisons.

```python
def heapify(a, n, i, stat):
    """Sift a[i] down in a max-heap of size n."""
    while True:
        l, r, big = 2 * i + 1, 2 * i + 2, i
        if l < n:
            stat[0] += 1
            if a[l] > a[big]:
                big = l
        if r < n:
            stat[0] += 1
            if a[r] > a[big]:
                big = r
        if big == i:
            return
        a[i], a[big] = a[big], a[i]
        i = big

def build_heap(a, stat):
    n = len(a)
    for i in range(n // 2 - 1, -1, -1):    # last internal node down
        heapify(a, n, i, stat)

def heap_sort(a, stat=None, trace=False):
    stat = stat or [0]
    build_heap(a, stat)
    if trace:
        print("max-heap:", a)
    for end in range(len(a) - 1, 0, -1):
        a[0], a[end] = a[end], a[0]        # move max to its place
        heapify(a, end, 0, stat)           # restore on a[0..end-1]
        if trace:
            print(f"  after extract, end={end}: {a}")
    return a

A = [4, 10, 3, 5, 1, 8, 7]
print(heap_sort(A, trace=True))

import math, random
random.seed(3)
print("build-heap comparisons vs insert-one-by-one bound")
for n in (100, 1000, 10000):
    s = [0]
    build_heap(random.sample(range(n), n), s)
    print(n, "build:", s[0], "<= 2n =", 2 * n,
          "| n log2 n =", int(n * math.log2(n)))
for n in (1000, 10000):
    s = [0]
    heap_sort(random.sample(range(n), n), s)
    print(n, "heapsort comparisons", s[0],
          "~ 2 n log2 n =", int(2 * n * math.log2(n)))
```

Output:

```text
max-heap: [10, 5, 8, 4, 1, 3, 7]
  after extract, end=6: [8, 5, 7, 4, 1, 3, 10]
  after extract, end=5: [7, 5, 3, 4, 1, 8, 10]
  after extract, end=4: [5, 4, 3, 1, 7, 8, 10]
  after extract, end=3: [4, 1, 3, 5, 7, 8, 10]
  after extract, end=2: [3, 1, 4, 5, 7, 8, 10]
  after extract, end=1: [1, 3, 4, 5, 7, 8, 10]
[1, 3, 4, 5, 7, 8, 10]
build-heap comparisons vs insert-one-by-one bound
100 build: 171 <= 2n = 200 | n log2 n = 664
1000 build: 1853 <= 2n = 2000 | n log2 n = 9965
10000 build: 18851 <= 2n = 20000 | n log2 n = 132877
1000 heapsort comparisons 16860 ~ 2 n log2 n = 19931
10000 heapsort comparisons 235516 ~ 2 n log2 n = 265754
```

Build-heap of $[4,10,3,5,1,8,7]$: heapify node 2 (3 swaps with 8), then node 1 (already fine), then node 0 (4 sinks past 10 and 5), giving $[10,5,8,4,1,3,7]$. The comparison counts confirm that build-heap stays within $2n$ while heap sort overall is close to $2n\log_2n$.

### 5.4 Counting, radix and bucket sort

**Algorithm.** Counting sort performs frequency, prefix sum and right-to-left placement; radix sort applies it digit by digit from the least significant; bucket sort distributes values in $[0,1)$ into $n$ buckets.

```python
def counting_sort(a, k, key=lambda x: x):
    """Stable. Keys are integers in 0..k. Time O(n + k)."""
    count = [0] * (k + 1)
    for x in a:                            # 1. frequencies
        count[key(x)] += 1
    for v in range(1, k + 1):              # 2. prefix sums:
        count[v] += count[v - 1]           # #keys <= v
    out = [None] * len(a)
    for x in reversed(a):                  # 3. right to left
        count[key(x)] -= 1
        out[count[key(x)]] = x
    return out

A = [2, 5, 3, 0, 2, 3, 0, 3]
cnt = [0] * 6
for x in A:
    cnt[x] += 1
print("frequency   ", cnt)
pre = cnt[:]
for v in range(1, 6):
    pre[v] += pre[v - 1]
print("prefix sums ", pre)
print("sorted      ", counting_sort(A, 5))
recs = [(2, "a"), (1, "b"), (2, "c"), (1, "d")]
print("stable      ", counting_sort(recs, 2, key=lambda r: r[0]))

def radix_sort(a, base=10):
    """LSD radix sort, non-negative ints, one stable pass/digit."""
    if not a:
        return a
    exp, m = 1, max(a)
    while m // exp > 0:
        a = counting_sort(a, base - 1,
                          key=lambda x: (x // exp) % base)
        print(f"  after digit {exp}: {a}")
        exp *= base
    return a

print(radix_sort([329, 457, 657, 839, 436, 720, 355]))

def bucket_sort(a):
    """Keys uniformly distributed in [0, 1)."""
    n = len(a)
    buckets = [[] for _ in range(n)]
    for x in a:
        buckets[int(n * x)].append(x)      # distribute
    for b in buckets:
        b.sort()                           # small buckets
    return [x for b in buckets for x in b]

B = [0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68]
print(bucket_sort(B))
```

Output:

```text
frequency    [2, 0, 2, 3, 0, 1]
prefix sums  [2, 2, 4, 7, 7, 8]
sorted       [0, 0, 2, 2, 3, 3, 3, 5]
stable       [(1, 'b'), (1, 'd'), (2, 'a'), (2, 'c')]
  after digit 1: [720, 355, 436, 457, 657, 329, 839]
  after digit 10: [720, 329, 436, 839, 355, 457, 657]
  after digit 100: [329, 355, 436, 457, 657, 720, 839]
[329, 355, 436, 457, 657, 720, 839]
[0.12, 0.17, 0.21, 0.23, 0.26, 0.39, 0.68, 0.72, 0.78, 0.94]
```

The prefix-sum array $[2,2,4,7,7,8]$ means that 2 keys are $\le0$, 4 are $\le2$ and 7 are $\le3$. Radix sort shows the typical pattern: after the units pass only the last digit is ordered; after the hundreds pass the whole list is.

### 5.5 Searching and selection

**Algorithm.** Binary search on a sorted array; quickselect with a random pivot; a fixed-pivot version on an adversarial input to show the worst case; median of medians (supplementary); simultaneous min and max.

```python
import random

def binary_search(a, x):
    lo, hi = 0, len(a) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        if a[mid] == x:
            return mid
        if a[mid] < x:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1

def partition(a, lo, hi):
    r = random.randint(lo, hi)
    a[r], a[hi] = a[hi], a[r]
    pivot, i = a[hi], lo - 1
    for j in range(lo, hi):
        if a[j] <= pivot:
            i += 1
            a[i], a[j] = a[j], a[i]
    a[i + 1], a[hi] = a[hi], a[i + 1]
    return i + 1

def quickselect(a, k):
    """k-th smallest (k = 1 is the minimum). Expected O(n)."""
    a, lo, hi = a[:], 0, len(a) - 1
    while True:
        p = partition(a, lo, hi)
        if p == k - 1:
            return a[p]
        if p > k - 1:
            hi = p - 1
        else:
            lo = p + 1

def min_max(a):
    """About 3n/2 comparisons by processing elements in pairs."""
    comps = 0
    if len(a) % 2:
        lo = hi = a[0]; i = 1
    else:
        comps += 1
        lo, hi = (a[0], a[1]) if a[0] < a[1] else (a[1], a[0])
        i = 2
    while i < len(a):
        x, y = (a[i], a[i + 1]) if a[i] < a[i + 1] \
            else (a[i + 1], a[i])
        comps += 3                         # x<y, x<lo, y>hi
        lo, hi = min(lo, x), max(hi, y)
        i += 2
    return lo, hi, comps

random.seed(5)
D = [7, 10, 4, 3, 20, 15]
print("sorted:", sorted(D))
print("k-th smallest:", [quickselect(D, k) for k in range(1, 7)])
print("median:", quickselect(D, (len(D) + 1) // 2))
print("binary search 15 in sorted:", binary_search(sorted(D), 15))
big = random.sample(range(10**6), 1001)
print("median of 1001:", quickselect(big, 501) == sorted(big)[500])
print("min,max,comparisons for n=100:",
      min_max(random.sample(range(1000), 100)), "| 3n/2 - 2 = 148")

# worst case of a fixed-pivot quickselect: sorted input, k = 1
def qs_worst(n):
    a, lo, hi, comps = list(range(1, n + 1)), 0, n - 1, 0
    while lo < hi:
        pivot, i = a[hi], lo - 1           # last element as pivot
        for j in range(lo, hi):
            comps += 1
            if a[j] <= pivot:
                i += 1
                a[i], a[j] = a[j], a[i]
        a[i + 1], a[hi] = a[hi], a[i + 1]
        p = i + 1
        hi = p - 1                          # target k=1 lies left
    return comps
print("fixed pivot, bad input n=200:", qs_worst(200),
      "~ n^2/2 =", 200 * 199 // 2)

def mom_select(a, k):
    """Median of medians: worst-case O(n) selection."""
    if len(a) <= 5:
        return sorted(a)[k - 1]
    groups = [sorted(a[i:i + 5]) for i in range(0, len(a), 5)]
    meds = [g[len(g) // 2] for g in groups]
    pivot = mom_select(meds, (len(meds) + 1) // 2)
    lows = [x for x in a if x < pivot]
    eq = [x for x in a if x == pivot]
    if k <= len(lows):
        return mom_select(lows, k)
    if k <= len(lows) + len(eq):
        return pivot
    highs = [x for x in a if x > pivot]
    return mom_select(highs, k - len(lows) - len(eq))

data = random.sample(range(10**5), 2001)
print("median-of-medians correct:",
      all(mom_select(data, k) == sorted(data)[k - 1]
          for k in (1, 500, 1001, 2001)))
```

Output:

```text
sorted: [3, 4, 7, 10, 15, 20]
k-th smallest: [3, 4, 7, 10, 15, 20]
median: 7
binary search 15 in sorted: 4
median of 1001: True
min,max,comparisons for n=100: (0, 990, 148) | 3n/2 - 2 = 148
fixed pivot, bad input n=200: 19900 ~ n^2/2 = 19900
median-of-medians correct: True
```

### 5.6 The comparison lower bound

```python
import math

print(" n        n!  ceil(log2 n!)  n log2 n")
for n in (3, 4, 5, 6, 8, 10, 12):
    f = math.factorial(n)
    print(f"{n:2d} {f:9d} {math.ceil(math.log2(f)):9d} "
          f"{n * math.log2(n):14.1f}")

# decision tree for 3 elements: leaves = 3! = 6, depth >= 3
from itertools import permutations
def sort3_comparisons(a):
    c = 0
    c += 1
    if a[0] > a[1]:
        a[0], a[1] = a[1], a[0]
    c += 1
    if a[1] > a[2]:
        a[1], a[2] = a[2], a[1]
        c += 1
        if a[0] > a[1]:
            a[0], a[1] = a[1], a[0]
    return c
perms = permutations(range(3))
worst = max(sort3_comparisons(list(p)) for p in perms)
print("3 elements: worst case =", worst,
      "; ceil(log2 6) =", math.ceil(math.log2(6)))
```

Output:

```text
 n        n!  ceil(log2 n!)  n log2 n
 3         6         3            4.8
 4        24         5            8.0
 5       120         7           11.6
 6       720        10           15.5
 8     40320        16           24.0
10   3628800        22           33.2
12 479001600        29           43.0
3 elements: worst case = 3 ; ceil(log2 6) = 3
```

Three elements need at least $\lceil\log_26\rceil=3$ comparisons and a simple method achieves exactly 3. The bound $\lceil\log_2n!\rceil$ grows like $n\log_2n$: at $n=12$ it is 29 against $n\log_2n=43.0$ (the bound is smaller because $\log_2n!\approx n\log_2n-1.44n$).

## 6. Worked Examples

### Example 1: Trace quick-sort partitioning

**Problem.** Partition $A=[2,8,7,1,3,5,6,4]$ with the last element as pivot and give the result.

**Given and required.** Pivot $=4$; produce the final pivot index and the partitioned array.

**Solution.** Start with $i=-1$. $j=0$: $2\le4$, $i=0$, swap $a[0],a[0]$. $j=1$: $8>4$, no change. $j=2$: $7>4$, no change. $j=3$: $1\le4$, $i=1$, swap $a[1]\leftrightarrow a[3]$: $[2,1,7,8,3,5,6,4]$. $j=4$: $3\le4$, $i=2$, swap $a[2]\leftrightarrow a[4]$: $[2,1,3,8,7,5,6,4]$. $j=5,6$: $5,6>4$. Finally swap $a[i+1]=a[3]$ with the pivot: $[2,1,3,4,7,5,6,8]$, returning $p=3$. **Result:** left part $[2,1,3]$ ($\le4$), pivot 4 in its final place, right part $[7,5,6,8]$ ($>4$). The pivot's index tells us that 4 is the 4th smallest element.

### Example 2: Full quick sort recursion

**Problem.** Sort $[9,4,7,3,10,1,8,2]$ with quick sort (last-element pivot) and list the pivots.

**Solution.** Pivot 2: partition gives $[1,2,7,3,10,9,8,4]$ ($p=1$). Right part $[7,3,10,9,8,4]$, pivot 4: $[3,4,10,9,8,7]$ ($p=3$). Right part $[10,9,8,7]$, pivot 7: $[7,9,8,10]$ ($p=4$, left part empty). Right part $[9,8,10]$, pivot 10: unchanged ($p=7$). Left $[9,8]$, pivot 8: $[8,9]$. Result $[1,2,3,4,7,8,9,10]$ with five pivots of the sequence 2, 4, 7, 10, 8 (singletons need no work). **Interpretation:** the chain of lopsided splits (1 element versus the rest) hints at the worst-case behaviour; with random pivots such chains are unlikely to persist.

### Example 3: Merge two sorted arrays

**Problem.** Merge $L=[3,9]$ and $R=[10,82]$ and count comparisons.

**Solution.** Compare $3$ and $10$: take 3. Compare $9$ and $10$: take 9. $L$ is exhausted: append $[10,82]$. Output $[3,9,10,82]$ with **2 comparisons**. *Worst case* for two runs of length $n/2$ is $n-1=3$ comparisons (when the runs interleave, e.g. $[1,3]$ and $[2,4]$).

### Example 4: Heap sort trace

**Problem.** Heap-sort $[4,10,3,5,1,8,7]$ in ascending order.

**Solution.** *Build max-heap:* last internal node is $i=\lfloor7/2\rfloor-1=2$: $3$ has children $8,7$; swap with 8: $[4,10,8,5,1,3,7]$. $i=1$: $10$ has children $5,1$: fine. $i=0$: $4$ has children $10,8$: swap with 10 then (at index 1, children 5, 1) swap with 5: $[10,5,8,4,1,3,7]$. *Extract:* swap $10\leftrightarrow7$ and heapify the first six: $[8,5,7,4,1,3,\mathbf{10}]$; swap $8\leftrightarrow3$ and heapify: $[7,5,3,4,1,\mathbf{8,10}]$; then $[5,4,3,1,\mathbf{7,8,10}]$; $[4,1,3,\mathbf{5,7,8,10}]$; $[3,1,\mathbf{4,5,7,8,10}]$; $[1,\mathbf{3,4,5,7,8,10}]$. Final $[1,3,4,5,7,8,10]$, matching the program. **Interpretation:** each extraction places the current maximum at the end of the shrinking heap; the sorted suffix (bold) grows by one per step.

### Example 5: Counting sort, step by step

**Problem.** Sort $A=[2,5,3,0,2,3,0,3]$ ($k=5$) with counting sort and show the stable placement.

**Solution.** *Frequencies* of keys $0..5$: $[2,0,2,3,0,1]$. *Prefix sums:* $[2,2,4,7,7,8]$. *Placement, scanning $A$ from the right:* $3$: $count[3]=7\to6$, write at index 6; $0$: $2\to1$, index 1; $3$: $6\to5$, index 5; $2$: $4\to3$, index 3; $0$: $1\to0$, index 0; $3$: $5\to4$, index 4; $5$: $8\to7$, index 7; $2$: $3\to2$, index 2. Output indices $0..7$: $[0,0,2,2,3,3,3,5]$. **Stability:** the last 3 of the input lands at index 6 and the first 3 at index 4, preserving their order. Time $\Theta(n+k)=\Theta(8+6)$.

### Example 6: Radix sort

**Problem.** Radix-sort $[329,457,657,839,436,720,355]$.

**Solution.** Pass 1 (units digit): $[720,355,436,457,657,329,839]$. Pass 2 (tens): $[720,329,436,839,355,457,657]$. Pass 3 (hundreds): $[329,355,436,457,657,720,839]$. In pass 2, $720$ and $329$ come out in the order $720,329$ because their tens digits are $2,2$ and the stable sort kept their pass-1 order. **Complexity:** $d=3$ passes of counting sort with base 10: $\Theta(3(n+10))$.

### Example 7: Quickselect for the median

**Problem.** Find the 3rd smallest element of $[7,10,4,3,20,15]$ with last-element pivots.

**Solution.** Pivot 15: partition gives $[7,10,4,3,15,20]$, $p=4$. Since $k-1=2<4$, recurse on the left part $[7,10,4,3]$. Pivot 3: nothing is smaller, so it stays first: $[3,10,4,7]$, $p=0<2$, recurse on the right part $[10,4,7]$ (positions 1 to 3). Pivot 7: $[4,7,10]$, $p$ lands at global index $2=k-1$. **Answer: 7**, confirmed by the sorted list $[3,4,7,10,15,20]$. Only one part was examined at each step: $5+3+2=10$ comparisons in total, and for large $n$ the work shrinks geometrically instead of repeating at every level.

### Example 8: Choosing an algorithm

**Problem.** Pick a sorting method for (a) 10 million 32-bit unsigned integers; (b) a million student records sorted by marks (0 to 100), ties in name order; (c) records in a constrained embedded device with a worst-case deadline.

**Solution.** (a) Radix sort in base $2^{8}$ (4 passes) gives $\Theta(4(n+256))$, beating $n\log n\approx2.3\times10^8$ comparisons; or quick sort if memory is tight. (b) Counting sort with $k=100$: stable, $\Theta(n+101)$, and keeps the name order. (c) Heap sort: $O(1)$ extra space and a guaranteed $\Theta(n\log n)$ worst case.

## 7. Comparative Analysis

| Algorithm | Best | Average | Worst | Aux space | Stable | In place |
|---|---|---|---|---|---|---|
| Quick sort | $n\log n$ | $n\log n$ (1.39 $n\log_2n$) | $n^2$ | $O(\log n)$ | no | yes |
| Randomized quick sort | $n\log n$ | $n\log n$ | $n^2$ (very unlikely) | $O(\log n)$ | no | yes |
| Merge sort | $n\log n$ | $n\log n$ | $n\log n$ | $\Theta(n)$ | yes | no |
| Heap sort | $n\log n$ | $n\log n$ | $n\log n$ | $O(1)$ | no | yes |
| Counting sort | $n+k$ | $n+k$ | $n+k$ | $\Theta(n+k)$ | yes | no |
| Radix sort | $d(n+b)$ | $d(n+b)$ | $d(n+b)$ | $\Theta(n+b)$ | yes | no |
| Bucket sort | $n$ | $n$ | $n^2$ | $\Theta(n)$ | depends | no |

| Searching/selection | Precondition | Time |
|---|---|---|
| Linear search | none | $O(n)$ |
| Binary search | sorted, random access | $O(\log n)$ |
| Sort then index | none | $O(n\log n)$ |
| Quickselect | none | expected $O(n)$, worst $O(n^2)$ |
| Median of medians | none | worst $O(n)$ (large constant) |

**Fundamental differences.** *Quick sort vs merge sort:* quick sort works before recursing (partition) and is in place but its balance depends on the pivot; merge sort works after recursing (merge), is always balanced and stable, but needs a buffer. *Merge sort vs heap sort:* both $\Theta(n\log n)$ worst case; merge sort stable with $O(n)$ space, heap sort in place and unstable. *Comparison vs non-comparison sorts:* the lower bound $\Omega(n\log n)$ applies only to algorithms that learn the order solely by comparisons; counting, radix and bucket sort exploit key structure instead. *Sorting vs selection:* selection needs only $\Theta(n)$, so sorting to find a median is wasteful.

## 8. Real-World Applications and Case Studies

- **Library sorts.** Many standard libraries use hybrids: quick sort with a switch to heap sort when recursion becomes too deep (guaranteeing $O(n\log n)$) and insertion sort on tiny ranges; others use merge-sort variants where stability is required (Python's and Java's object sorts use Timsort, a stable merge-based hybrid).
- **Databases and external sorting.** Merge-based sorts handle data larger than memory; `ORDER BY` and sort-merge joins rely on stable merging.
- **Radix and counting sort** sort IP addresses, fixed-width keys, ages, grades and pixel values in image processing (histogram equalisation is counting sort in disguise).
- **Heaps** implement priority queues (CPU schedulers, Dijkstra's algorithm, event simulation), and heap sort suits systems with strict memory limits.
- **Selection** computes medians and percentiles in statistics, trimmed means, and top-$k$ queries (find the $k$-th largest, then filter).
- **Case study: sorted input.** Quick sort with a first- or last-element pivot on already sorted data takes $n(n-1)/2$ comparisons ($19{,}900$ for $n=200$, about $5\times10^{11}$ for $n=10^6$), a classic production bug; randomizing or median-of-three pivots removes the trap.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Quick sort is $\Theta(n\log n)$ only on average. With a fixed pivot rule on sorted or reverse-sorted input it is $\Theta(n^2)$. "Quick sort is $O(n\log n)$" without the word "average" or "expected" is an incorrect worst-case claim; randomizing the pivot makes the *expected* time $O(n\log n)$ for every input, not the worst case.

> **Watch Out:** Do not confuse in place with stable, or stable with fast. Quick sort and heap sort are in place but not stable; merge sort is stable but not in place; counting sort is stable and not in place. Radix sort is correct only if each digit pass is stable.

> **Watch Out:** Build-heap is $O(n)$, not $O(n\log n)$. Bounding every heapify by $\log n$ is valid but loose; the tight analysis weights each node by its *height*, and most nodes are near the leaves. Heap sort as a whole is still $\Theta(n\log n)$ because of the $n-1$ extractions.

> **Watch Out:** Linear-time sorts are not free: counting sort is $\Theta(n+k)$ and becomes useless when the range $k$ is much larger than $n$; bucket sort's $O(n)$ is an *expected* time that assumes a uniform distribution. The $\Omega(n\log n)$ bound applies only to comparison sorts.

> **Watch Out:** Binary search requires a sorted array with random access. On an unsorted array it silently returns wrong answers, and on a linked list its $O(\log n)$ bound is lost because finding the middle costs $O(n)$. Also, quickselect recurses into **one** side only (unlike quick sort); recursing into both turns an $O(n)$ algorithm into an $O(n\log n)$ one.

## 10. Exam-Oriented Solved Problems

### Q1 Definition and invariant

*State the loop invariant of the Lomuto partition and use it to argue correctness.* Before each iteration, $a[lo..i]\le$ pivot, $a[i+1..j-1]>$ pivot and $a[hi]=$ pivot (Section 2.2). The invariant holds initially (empty regions), is preserved by each iteration (a swap extends one region by one element), and at exit ($j=hi$) it says all elements are classified, so swapping the pivot with $a[i+1]$ puts it in its final position with smaller-or-equal elements to its left and larger ones to its right.

### Q2 Worst case

*For which input does quick sort with a last-element pivot take $\Theta(n^2)$ comparisons, and what is the exact count?* Sorted (or reverse-sorted, or all-equal with $\le$ partitioning) input: each partition removes only the pivot, giving $(n-1)+(n-2)+\dots+1=n(n-1)/2$ comparisons ($19{,}900$ for $n=200$, as measured).

### Q3 Recurrences

*Write and solve the recurrences for merge sort and for quick sort in the best and worst cases.* Merge sort: $T(n)=2T(n/2)+\Theta(n)$, so $\Theta(n\log n)$ (Master Theorem case 2). Quick sort best: the same recurrence. Quick sort worst: $T(n)=T(n-1)+\Theta(n)$, which unrolls to $\Theta(n^2)$.

### Q4 Heap operations

*In the max-heap $[16,14,10,8,7,9,3,2,4,1]$, which are the children of index 1 and what happens when the root is extracted?* Children of index 1 are indices 3 and 4: values 8 and 7. Extraction: swap the root with the last element 1: $[1,14,10,8,7,9,3,2,4,\mathbf{16}]$; heapify the root: swap 1 with 14, then with 8 (children of index 1 are 8 and 7), then with 4 (children of index 3 are 2 and 4): $[14,8,10,4,7,9,3,2,1]$, which is a valid max-heap.

### Q5 Why build-heap is linear

*Prove that building a heap by bottom-up heapify takes $O(n)$.* Section 4.2: at most $\lceil n/2^{h+1}\rceil$ nodes have height $h$ and each costs $O(h)$, so the total is $O\!\left(n\sum_{h\ge0}h/2^h\right)=O(2n)$.

### Q6 Counting sort

*Counting sort is applied to $[4,1,3,4,3]$ with $k=4$. Give the prefix-sum array and the output, and explain stability.* Frequencies $[0,1,0,2,2]$; prefix sums $[0,1,1,3,5]$. Scanning from the right: the last 3 goes to index $count[3]-1=2$ (then $count[3]=2$); the last 4 goes to index $4$; the first 3 goes to index $1$; the 1 goes to index $0$; the first 4 goes to index $3$. Output $[1,3,3,4,4]$. Of two equal keys the later one in the input is written first, at the higher index, so their original order is preserved.

### Q7 Lower bound

*What is the minimum number of comparisons needed in the worst case to sort 5 elements?* At least $\lceil\log_25!\rceil=\lceil\log_2120\rceil=7$ (because $2^6=64<120\le128=2^7$).

### Q8 Quickselect expectation

*Why is quickselect expected linear but quick sort $n\log n$?* Quickselect continues into one side only, so with a good pivot the sizes form the geometric series $n+\tfrac34n+\left(\tfrac34\right)^2n+\dots=4n$; quick sort recurses into both sides, so every level costs about $n$ and there are $\log n$ levels.

### Q9 Algorithm choice

*Sort 10 million integers each in $0..999$ stably.* Counting sort with $k=999$: $\Theta(n+k)\approx10^7$ steps, stable, versus about $2.3\times10^8$ comparisons for a comparison sort.

### Q10 Application

*Find the median of 1001 numbers without sorting, and state the expected cost.* Quickselect with $k=501$ and a random pivot; expected $O(n)$, at most about $8n$ comparisons by the argument of Section 4.5; verified against the sorted order in Section 5.5.

## 11. Independent Practice Questions

1. Trace the Lomuto partition of $[12,5,9,20,3,17,8,10]$ with the last element as pivot, writing the array after every iteration, and state which sub-arrays are sorted recursively. Then explain which input orderings make this pivot rule give $\Theta(n^2)$.

2. Sort $[27,13,45,8,36,19,52,2]$ with merge sort, showing every split and every merge with the number of comparisons used, and justify why the algorithm is stable by pointing at the line of the merge that decides ties.

3. Build a max-heap from $[3,9,2,1,4,5,8,7]$ using bottom-up heapify, showing the array after each heapify call; then perform the first three extract-max steps. State the total number of swaps in the build phase.

4. Radix-sort the numbers $[170,45,75,90,802,24,2,66]$ and show the list after each digit pass. Explain what goes wrong if the digit sort used in each pass is not stable, using a concrete pair of numbers from this list.

5. The 7th smallest element of 15 distinct numbers is required. Compare the cost of sorting, quickselect and median of medians (give the recurrence for the last), and explain under which conditions quickselect degrades to $\Theta(n^2)$. Also prove that any comparison sort of 6 elements needs at least 10 comparisons in the worst case.

## 12. Quick Revision Sheet

| Algorithm | Idea | Time (best / avg / worst) | Space | Stable |
|---|---|---|---|---|
| Quick | partition around pivot, recurse both sides | $n\log n$ / $n\log n$ / $n^2$ | $O(\log n)$ | no |
| Merge | split, sort halves, merge | $n\log n$ all | $\Theta(n)$ | yes |
| Heap | build max-heap, extract max repeatedly | $n\log n$ all | $O(1)$ | no |
| Counting | count, prefix sums, place from right | $n+k$ | $\Theta(n+k)$ | yes |
| Radix (LSD) | stable sort per digit | $d(n+b)$ | $\Theta(n+b)$ | yes |
| Bucket | distribute into $n$ buckets, sort each | $n$ expected | $\Theta(n)$ | depends |

**Formulas.**

- Heap indices (0-based): children $2i+1$, $2i+2$; parent $\lfloor(i-1)/2\rfloor$; leaves $\lfloor n/2\rfloor..n-1$; height $\lfloor\log_2n\rfloor$.
- Build-heap: $\sum_h\lceil n/2^{h+1}\rceil h=O(n)$; $\sum_{h\ge0}h/2^h=2$.
- Quick sort average comparisons: $2(n+1)H_n-4n\approx1.39\,n\log_2n$; worst $n(n-1)/2$.
- Merge sort: $T(n)=2T(n/2)+n$; at most $n\log_2n-n+1$ comparisons.
- Lower bound: comparisons $\ge\lceil\log_2n!\rceil=\Omega(n\log n)$; $n=3,4,5$: $3,5,7$.
- Binary search: $\lfloor\log_2n\rfloor+1$ comparisons; precondition sorted + random access.
- Quickselect: expected $\le8n$; worst $n(n-1)/2$; median of medians $T(n)\le T(n/5)+T(7n/10)+O(n)=O(n)$.
- Min and max together: $\lceil3n/2\rceil-2$ comparisons.

**Partition invariant.** $a[lo..i]\le p$; $a[i+1..j-1]>p$; $a[hi]=p$.

**Conditions for linear sorting.** Counting: integer keys, $k=O(n)$. Radix: bounded digits, stable passes. Bucket: uniform distribution.

**Traps.** Quick sort is $n^2$ worst case; stable $\ne$ in place; build-heap is $O(n)$; binary search needs sorted array; counting sort scans from the right; quickselect follows one side.

## 13. Further Reading and Knowledge Connections

**Connections.** Topic 1 (heaps are complete binary trees stored in arrays; BST in-order traversal sorts; queues feed bucket sort); Topic 2 (the Master Theorem solves the merge sort and quick sort recurrences; $\log n!$ appears in the lower bound); later topics (divide and conquer, priority queues in graph algorithms such as Dijkstra and Prim, greedy algorithms that sort edges or tasks first, randomized algorithms and expectation arguments).

**Sources.**

- T. H. Cormen, C. E. Leiserson, R. L. Rivest and C. Stein, *Introduction to Algorithms* (chapters on heapsort, quicksort, sorting in linear time, medians and order statistics; the partition and decision-tree arguments follow its treatment).
- D. E. Knuth, *The Art of Computer Programming, Vol. 3: Sorting and Searching* (comprehensive analysis of sorting methods). *Optional advanced material.*
- R. Sedgewick and K. Wayne, *Algorithms* (practical quick sort, merge sort and heap sort variants).
- C. A. R. Hoare, "Quicksort", *The Computer Journal*, 1962; M. Blum, R. Floyd, V. Pratt, R. Rivest and R. Tarjan, "Time bounds for selection", 1973 (median of medians). *Historical context, optional.*
