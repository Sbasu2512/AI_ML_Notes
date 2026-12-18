# Sorting, Searching, and Order Statistics

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** Sorting is arranging things so that questions become cheap to answer: once a shelf of books is in order you can find one by flipping to the right region instead of scanning every spine. Every good sorting method is a different answer to one question: *how do I use each comparison to learn as much as possible?* Quick sort splits the pile around a pivot, merge sort splits it in half and zips the halves back together, heap sort keeps the largest item always on top, and counting-style sorts skip comparisons altogether by using the keys themselves as addresses. Searching and order statistics then ask what you can do *without* a full sort: find one item, or the median.

**The problem.** *Sorting:* given a sequence $a_1,\dots,a_n$ of keys drawn from a totally ordered set, output a permutation $a_{\pi(1)}\le\dots\le a_{\pi(n)}$. *Searching:* decide whether a key $x$ occurs and where. *Selection:* find the $i$-th smallest element (the **$i$-th order statistic**) of an unsorted collection.

**Scope (core syllabus).** 3.1 Quick sort, 3.2 Merge sort, 3.3 Heap sort, 3.4 Sorting in linear time (counting, radix, bucket), 3.5 Searching and order statistics (linear and binary search, selection, Quickselect). Items marked *(supplementary)* go beyond the breakdown and are not claimed to be prescribed by the university.

**Prerequisites.** Arrays and binary trees (Topic 1), recurrences, asymptotic notation and average-case analysis (Topic 2), divide and conquer (Topic 4).

**Vocabulary used throughout.**

- **Comparison sort:** an algorithm that learns about the order of the keys *only* by comparing two of them (quick, merge, heap sort).
- **In place:** uses $O(1)$ extra memory beyond the input array, apart possibly from the recursion stack. (This note states the stack separately: quick sort uses $O(\log n)$ stack when coded carefully.)
- **Stable:** records with equal keys appear in the output in the same relative order as in the input.
- **Auxiliary space:** extra memory beyond the input.
- $n$ is the number of keys; $k$ is the key range in counting sort; $d$ is the number of digits in radix sort.

| Item | Algorithm | Idea in one line |
|---|---|---|
| 3.1 | Quick sort | partition around a pivot, recurse on both sides |
| 3.2 | Merge sort | sort halves, merge two sorted lists |
| 3.3 | Heap sort | build a max-heap, repeatedly remove the maximum |
| 3.4 | Counting / radix / bucket | use key values as array indices, no comparisons |
| 3.5 | Binary search, Quickselect | halve the range; partition but recurse on one side only |

```mermaid
flowchart TD
  T["Sorting, searching and order statistics"] --> C["Comparison sorts<br/>lower bound n log n"]
  T --> L["Linear-time sorts<br/>need key structure"]
  T --> S["Searching and selection"]
  C --> Q["3.1 Quick sort<br/>partition"]
  C --> M["3.2 Merge sort<br/>divide and merge"]
  C --> H["3.3 Heap sort<br/>heap property"]
  L --> CS["Counting sort<br/>keys 0..k"]
  L --> R["Radix sort<br/>digit by digit"]
  L --> B["Bucket sort<br/>uniform keys"]
  S --> LS["Linear search<br/>any array"]
  S --> BS["Binary search<br/>sorted array"]
  S --> SEL["Selection<br/>Quickselect"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Quick sort (3.1)

**Definition.** **Quick sort** is a divide-and-conquer sorting algorithm that chooses a **pivot** element, **partitions** the array into the elements $\le$ pivot and the elements $>$ pivot with the pivot placed in its final position between them, and then sorts the two parts recursively.

**Intuition.** To sort a class by height, call one student out, ask everyone shorter to stand on the left and everyone taller on the right. That student is now in the correct place for good, and the left and right groups can be sorted independently, in the same way.

**Purpose.** It sorts in place with very little overhead, and on typical data it is the fastest comparison sort in practice: the inner loop is a sequential scan with few instructions, which is kind to caches.

**Working.**

1. *Base case:* a part with $\le1$ element is already sorted.
2. *Choose a pivot* and move it to the end (the Lomuto scheme below uses the last element).
3. *Partition:* rearrange so that all elements before the pivot's final position are $\le$ pivot and all after are $>$ pivot. The pivot is now **in its final sorted place**.
4. *Recurse* on the left part and on the right part. There is no combine step: when both recursive calls return, the whole range is sorted.

**Partition (Lomuto scheme).** Scan $j$ from the left; keep an index $i$ so that the prefix $A[lo..i]$ holds elements $\le$ pivot, the middle $A[i{+}1..j{-}1]$ holds elements $>$ pivot and $A[j..hi{-}1]$ is unexamined. For each $A[j]\le$ pivot, increment $i$ and swap $A[i]\leftrightarrow A[j]$. Finally swap the pivot into position $i+1$.

```text
PARTITION(A, lo, hi):
    pivot <- A[hi]
    i <- lo - 1
    for j <- lo to hi - 1:
        if A[j] <= pivot:
            i <- i + 1
            swap A[i], A[j]
    swap A[i + 1], A[hi]
    return i + 1

QUICKSORT(A, lo, hi):
    if lo < hi:
        p <- PARTITION(A, lo, hi)
        QUICKSORT(A, lo, p - 1)
        QUICKSORT(A, p + 1, hi)
```

**Partition invariant (correctness intuition).** At the start of each loop iteration, for every index $t$ in $[lo,hi]$:

- if $lo\le t\le i$ then $A[t]\le$ pivot,
- if $i<t<j$ then $A[t]>$ pivot,
- if $t=hi$ then $A[t]=$ pivot.

Initially $i=lo-1$ and $j=lo$ so the first two ranges are empty. Each iteration either extends the "$\le$" region (swap) or extends the "$>$" region (no swap), keeping the invariant. When the loop ends $j=hi$, the array is split into "$\le$" and "$>$" regions plus the pivot, and the last swap puts the pivot between them. A formal proof is in Section 4.1.

**Pivot selection.** The pivot decides how balanced the split is.

| Strategy | Idea | Behaviour |
|---|---|---|
| Last (or first) element | simplest | quadratic on already sorted or reverse-sorted input |
| Random element | swap a random element into the pivot slot | expected $O(n\log n)$ on **every** input; no bad input exists, only bad luck |
| Median of three | median of first, middle, last | avoids the sorted-input trap; adversarial inputs still exist |
| *(supplementary)* Median of medians | guaranteed good split | worst case $O(n\log n)$ but large constants, rarely used |

**Time complexity.** Partitioning $m$ elements costs $\Theta(m)$.

- **Best case:** every pivot is the median, $T(n)=2T(n/2)+\Theta(n)=\Theta(n\log n)$.
- **Average case:** $\Theta(n\log n)$; about $2n\ln n\approx1.39\,n\log_2 n$ comparisons for random order or a random pivot (derived in Section 4.2).
- **Worst case:** the pivot is always the smallest or largest, $T(n)=T(n-1)+\Theta(n)=\Theta(n^2)$. With the last element as pivot this happens on sorted input and on reverse-sorted input (and when all keys are equal with the $\le$ test above).

**Space, in-place behaviour and stability.** Quick sort needs no auxiliary array: it rearranges the input in place. The recursion stack is $O(\log n)$ *if* the recursive call on the **smaller** part is made first and the larger part is handled by looping (tail-call elimination); with naive recursion the stack can reach $\Theta(n)$ in the worst case. Quick sort as written is **not stable**: the long-distance swaps in partitioning can jump an element over equal keys (demonstrated in Section 5.1).

**Randomized quick sort.** Choose the pivot uniformly at random from $A[lo..hi]$. The expected running time is $O(n\log n)$ for *every* input, because the running time depends on the random choices rather than on the order of the input.

```mermaid
flowchart TD
  A["2 8 7 1 3 5 6 4<br/>pivot 4"] --> B["2 1 3<br/>pivot 3"]
  A --> P["4 is final"]
  A --> C["7 5 6 8<br/>pivot 8"]
  B --> B1["2 1<br/>pivot 1"]
  B --> B2["3 is final"]
  C --> C1["7 5 6<br/>pivot 6"]
  C --> C2["8 is final"]
  B1 --> B11["1 is final, 2 is final"]
  C1 --> C11["5, 6, 7 are final"]
```

*Reading the diagram.* The recursion tree for the array $[2,8,7,1,3,5,6,4]$ with the last element as pivot (full trace in Example 1). Every pivot becomes final when it is placed; the tree depth (3 levels of partitioning here) times the work per level gives the running time. A balanced tree means $O(n\log n)$; a chain (one child empty at every level) means $O(n^2)$.

**Applications.** The default general-purpose in-memory sort in many runtime libraries (usually as a hybrid, see Section 8), and the partition step reused by Quickselect (Section 2.5).

### 2.2 Merge sort (3.2)

**Definition.** **Merge sort** divides the array into two halves, sorts each half recursively, and **merges** the two sorted halves into one sorted sequence.

**Intuition.** Two players each hold a sorted stack of cards. Repeatedly look at the top card of each stack and take the smaller one. In one pass over both stacks you get one sorted stack, and each card was looked at only a constant number of times.

**Purpose.** It guarantees $\Theta(n\log n)$ time on *every* input, is naturally **stable**, and works with sequential access (linked lists, files on disk, data streams), which makes it the basis of external sorting.

**Working.**

1. *Divide:* split $A[lo..hi]$ at $mid=\lfloor(lo+hi)/2\rfloor$.
2. *Conquer:* sort $A[lo..mid]$ and $A[mid+1..hi]$ recursively (a part of size $\le1$ is already sorted).
3. *Combine:* merge the two sorted halves.

```text
MERGE-SORT(A, lo, hi):
    if lo < hi:
        mid <- floor((lo + hi) / 2)
        MERGE-SORT(A, lo, mid)
        MERGE-SORT(A, mid + 1, hi)
        MERGE(A, lo, mid, hi)

MERGE(A, lo, mid, hi):
    L <- copy of A[lo..mid];  R <- copy of A[mid+1..hi]
    i <- 0;  j <- 0;  k <- lo
    while i < |L| and j < |R|:
        if L[i] <= R[j]:   A[k] <- L[i];  i <- i + 1
        else:              A[k] <- R[j];  j <- j + 1
        k <- k + 1
    copy the remaining part of L, or of R, into A[k..hi]
```

**Merge procedure and correctness.** The invariant: before each iteration the output prefix $A[lo..k-1]$ contains the $k-lo$ smallest elements of $L\cup R$ in sorted order, and $L[i]$ and $R[j]$ are the smallest elements not yet copied. Because $L$ and $R$ are sorted, the overall smallest remaining element is $\min(L[i],R[j])$, so appending it preserves the invariant. When one list is exhausted the rest of the other is already sorted and not smaller than anything copied, so it is appended as is. The test is $L[i]\le R[j]$ (not $<$) so that on ties the element from the **left** half, which came first in the input, is output first: this is what makes merge sort **stable**.

**Recurrence and time.** Merging $m$ elements takes at most $m-1$ comparisons and $\Theta(m)$ time:

$$T(n)=2\,T(n/2)+\Theta(n)\quad\Longrightarrow\quad T(n)=\Theta(n\log n).$$

The recursion tree has $\lceil\log_2 n\rceil+1$ levels and every level does $\Theta(n)$ work, regardless of the input order, so best, average and worst cases are all $\Theta(n\log n)$. (The number of comparisons does vary: between about $\tfrac12 n\log_2 n$ and $n\log_2 n-n+1$; see Section 5.2.)

**Auxiliary space and stability.** The array version needs an auxiliary buffer of up to $n$ elements: $\Theta(n)$ extra space plus $O(\log n)$ stack, so it is **not in place**. A single buffer of size $n$ allocated once (instead of per merge) is the standard implementation. On linked lists, merging can be done by relinking nodes with $O(1)$ extra space (supplementary). With the $\le$ rule above, merge sort is **stable**.

*(Supplementary)* **Bottom-up merge sort** removes recursion: merge runs of length 1 into runs of 2, then 4, 8, and so on, $\lceil\log_2 n\rceil$ passes in all. **Natural merge sort** starts from the runs already present in the input and is the idea behind Timsort.

```mermaid
flowchart TD
  A["38 27 43 3 9 82 10"] --> B["38 27 43"]
  A --> C["3 9 82 10"]
  B --> B1["38"]
  B --> B2["27 43"]
  C --> C1["3 9"]
  C --> C2["82 10"]
  B2 --> B21["27"]
  B2 --> B22["43"]
  C1 --> C11["3"]
  C1 --> C12["9"]
  C2 --> C21["82"]
  C2 --> C22["10"]
```

*Reading the diagram.* The **divide** phase for the array traced in Example 3: the array is halved until single elements remain ($\lceil\log_2 7\rceil=3$ levels of splitting). The **combine** phase then climbs back up, merging sorted pairs into sorted quadruples and so on; each level of the climb touches every element once, which is the $\Theta(n)$ per level in the recurrence.

**Applications.** Stable sorting of records by multiple keys, sorting linked lists, external sorting of data larger than memory (merge sorted runs from disk), counting inversions in $O(n\log n)$, and the standard library sort for objects in several languages (Section 8).

### 2.3 Heap sort (3.3)

**Definition.** A **binary heap** is a complete binary tree stored in an array in which every node satisfies the **heap property**: in a **max-heap** every parent is $\ge$ its children, so the root is the maximum; in a **min-heap** every parent is $\le$ its children, so the root is the minimum. **Heap sort** builds a max-heap from the input and then repeatedly moves the maximum to the end of the array and restores the heap on the remaining prefix.

**Intuition.** A tournament bracket where the champion sits at the top. Remove the champion, let the best of the rest bubble up to the top by replaying only the games along one path, and repeat. Each removal costs one path, which is at most the height of the tree, $\log n$.

**Purpose.** It gives a **guaranteed $O(n\log n)$** worst case *and* uses $O(1)$ extra space: the only comparison sort with both properties. The heap is also the data structure behind priority queues.

**Array representation of a binary heap.** A complete binary tree has no gaps (all levels full except possibly the last, which fills from the left), so it fits an array without pointers. With 0-based indexing:

$$\text{parent}(i)=\left\lfloor\frac{i-1}{2}\right\rfloor,\qquad \text{left}(i)=2i+1,\qquad \text{right}(i)=2i+2.$$

(With 1-based indexing the formulas are $\lfloor i/2\rfloor$, $2i$, $2i+1$.) A heap with $n$ nodes has height $\lfloor\log_2 n\rfloor$, and the leaves are the nodes with index $\ge\lfloor n/2\rfloor$, so the internal nodes are indices $0..\lfloor n/2\rfloor-1$.

**Working.** Three operations:

```text
MAX-HEAPIFY(A, i, n):          # sift A[i] down; both subtrees are heaps
    l <- 2i + 1;  r <- 2i + 2;  largest <- i
    if l < n and A[l] > A[largest]: largest <- l
    if r < n and A[r] > A[largest]: largest <- r
    if largest != i:
        swap A[i], A[largest]
        MAX-HEAPIFY(A, largest, n)

BUILD-MAX-HEAP(A):
    for i <- floor(n / 2) - 1 downto 0:
        MAX-HEAPIFY(A, i, n)

HEAPSORT(A):
    BUILD-MAX-HEAP(A)
    for end <- n - 1 downto 1:
        swap A[0], A[end]          # maximum goes to its final place
        MAX-HEAPIFY(A, 0, end)     # heap is now A[0..end-1]
```

- **Heapify** repairs a single violation at node $i$ by swapping it with its larger child and continuing down, costing $O(\text{height of the node})\le O(\log n)$.
- **Build-heap** calls heapify on every internal node from the last one up to the root, so that when heapify runs at a node both of its subtrees are already heaps.
- **Extract maximum** swaps the root with the last heap element, shrinks the heap by one and heapifies the root.

**Why build-heap is $O(n)$ and heap sort $O(n\log n)$.** A node at height $h$ costs $O(h)$ to heapify, and at most $\lceil n/2^{h+1}\rceil$ nodes have height $h$. Most nodes are near the bottom where $h$ is tiny, so the total is $\sum_h \lceil n/2^{h+1}\rceil\cdot O(h)=O\!\left(n\sum_h h/2^h\right)=O(n)$ (derivation in Section 4.5). The sorting phase performs $n-1$ extractions each costing $O(\log n)$, so heap sort is $O(n)+O(n\log n)=O(n\log n)$ in **all** cases.

**In-place property and stability.** Heap sort rearranges the array itself and needs only $O(1)$ extra memory (the loops are iterative or tail-recursive), so it is **in place**. It is **not stable**: the swap of the root with the last element and the sift-down moves equal keys across each other (Section 5.3 gives a three-element counterexample). In practice it is usually slower than quick sort because heap accesses jump between distant indices (poor cache locality).

```mermaid
flowchart TD
  N0["16"] --> N1["14"]
  N0 --> N2["10"]
  N1 --> N3["8"]
  N1 --> N4["7"]
  N2 --> N5["9"]
  N2 --> N6["3"]
  N3 --> N7["2"]
  N3 --> N8["4"]
  N4 --> N9["1"]
```

*Reading the diagram.* The max-heap obtained by build-heap from $[4,1,3,2,16,9,10,14,8,7]$ (Example 4). In array form it is $[16,14,10,8,7,9,3,2,4,1]$: node $i$ has children $2i+1$ and $2i+2$ (for example node 3, value 8, has children at indices 7 and 8, values 2 and 4). Each parent is at least as large as its children, but siblings are unordered (14 and 10, 9 and 3).

**Applications.** Guaranteed-time in-place sorting; priority queues (operating-system schedulers, event simulation, Dijkstra and Prim from Topic 5); selecting the top $k$ items of a stream with a heap of size $k$; the fallback phase of introsort (Section 8).

### 2.4 Sorting in linear time (3.4)

**The comparison lower bound in one paragraph.** Every comparison sort needs $\Omega(n\log n)$ comparisons in the worst case (proved in Section 4.6 with a decision tree). So an algorithm that sorts in $o(n\log n)$ time **must not be a comparison sort**: it has to exploit extra knowledge about the keys, such as "they are integers between $0$ and $k$". Counting, radix and bucket sort do exactly this. Their linear running times do not contradict the lower bound, because they inspect key *values* (use them as indices) rather than only compare pairs.

**Counting sort.**

*Definition.* **Counting sort** sorts $n$ records whose keys are integers in the range $0..k$ by counting how many records have each key and using the counts to compute the final position of every record.

*Intuition.* To sort exam papers by marks out of 100, put out 101 labelled trays, drop each paper in its tray, then collect the trays in order. The "tray sizes" tell you exactly where each mark's block begins in the final pile.

*Working.* Three passes:

1. **Frequency:** $count[v]=$ number of records with key $v$.
2. **Prefix sums:** $count[v]\leftarrow count[v]+count[v-1]$, so $count[v]$ becomes the number of records with key $\le v$. This is one past the last output slot reserved for key $v$.
3. **Stable output construction:** scan the input **from right to left**; for record $x$ decrement $count[key(x)]$ and write $x$ to that slot of the output.

```text
COUNTING-SORT(A, n, k):
    C[0..k] <- 0
    for i <- 1 to n:          C[key(A[i])] <- C[key(A[i])] + 1
    for v <- 1 to k:          C[v] <- C[v] + C[v - 1]
    for i <- n downto 1:
        C[key(A[i])] <- C[key(A[i])] - 1
        B[C[key(A[i])]] <- A[i]
    return B
```

*Complexity and conditions.* $\Theta(n+k)$ time and $\Theta(n+k)$ space (the count array of size $k+1$ and the output array of size $n$). It is linear when $k=O(n)$. It is **stable** *because* the output pass runs right to left, so among equal keys the last one in the input takes the highest slot. It is not in place and not comparison-based. *Key-range assumption:* if $k$ is huge compared with $n$ (say $n=10^3$ keys in $0..10^9$) the count array dominates and counting sort is the wrong tool.

**Radix sort.**

*Definition.* **Radix sort** sorts keys of $d$ digits (in base $b$) by sorting the whole sequence on one digit at a time, using a **stable** sort for each pass. **LSD (least-significant-digit-first)** radix sort starts with the lowest digit and moves to the highest.

*Intuition.* Sorting a deck of dated cards: sort by day, then (keeping the order) by month, then by year. The final pass dominates, but the earlier passes break ties inside it, and stability ensures that earlier work is never undone.

*Working.* For digit position $i=1,\dots,d$ (lowest first): stably sort all keys by digit $i$ (usually counting sort with $k=b-1$).

*Why a stable subroutine is required.* After the pass on digit $i$ the array is sorted by the lowest $i$ digits. The pass on digit $i+1$ must reorder only by digit $i+1$ and leave keys with equal digit $i+1$ in their current order (which is already by lower digits). If the subroutine were unstable, that order would be destroyed and the array would no longer be sorted by the lower digits (demonstrated in Section 5.4).

*Complexity.* $\Theta(d(n+b))$ time using counting sort per pass; $\Theta(n+b)$ space. For $n$ integers of $w$ bits, choosing digits of $r=\log_2 n$ bits (base $b=n$) gives $d=\lceil w/r\rceil$ passes of $\Theta(n)$ each: **$\Theta(n)$ when $w=O(\log n)$**, that is when keys are polynomial in $n$ (for instance $n$ numbers up to $n^3$ need $d=3$ passes).

**Bucket sort.**

*Definition.* **Bucket sort** distributes $n$ keys, assumed to be drawn **uniformly** from $[0,1)$, into $n$ equal-width buckets, sorts each bucket (typically with insertion sort), and concatenates the buckets in order.

*Intuition.* Sorting a pile of names by first letter into 26 boxes, then sorting each small box. It is fast only if the boxes end up small, that is, if the names spread evenly over the letters.

*Working.* (1) Create $n$ empty buckets. (2) Put key $x$ into bucket $\lfloor n\,x\rfloor$. (3) Sort each bucket. (4) Concatenate buckets $0,1,\dots,n-1$.

*Distribution assumption and expected behaviour.* If the keys are uniform and independent, each bucket receives on average one key, and the **expected** total cost of sorting the buckets is $\Theta(n)$, so the expected running time is $\Theta(n)$ (proved in Section 4.7). If the keys cluster, most of them fall into a few buckets: with insertion sort inside the buckets the worst case is $\Theta(n^2)$, or $O(n\log n)$ if a merge sort is used for the buckets. Section 5.4 shows 1974 versus 179320 for a uniform and a clustered input of 1000 keys.

**Conditions under which linear-time sorting is possible.** There is no free lunch: each linear-time method pays for its speed with an assumption.

| Method | Condition | Time | Stable | Space |
|---|---|---|---|---|
| Counting sort | integer keys in $0..k$, $k=O(n)$ | $\Theta(n+k)$ | yes | $\Theta(n+k)$ |
| Radix sort (LSD) | fixed-width keys, $d$ digits, stable digit sort | $\Theta(d(n+b))$ | yes | $\Theta(n+b)$ |
| Bucket sort | keys uniformly distributed (expected case) | expected $\Theta(n)$, worst $\Theta(n^2)$ | yes if bucket sort is stable | $\Theta(n)$ |

**Comparison with comparison-based sorting.** Comparison sorts are *general*: they work for any keys that can be compared (strings, records under a custom order) but cannot beat $\Omega(n\log n)$. Linear-time sorts are *specialised*: they need integer-like or bounded keys, extra memory proportional to $n$ or $k$, and (for bucket sort) a distribution assumption, but then they win asymptotically.

```mermaid
flowchart LR
  I["Input keys"] --> Q{"Can only<br/>compare keys?"}
  Q -- "yes" --> CMP["Comparison sort<br/>at least n log n"]
  Q -- "no, integer keys 0..k" --> K{"k = O of n?"}
  K -- "yes" --> CS["Counting sort<br/>n + k"]
  K -- "no, fixed width" --> RS["Radix sort<br/>d (n + b)"]
  Q -- "no, uniform reals" --> BS["Bucket sort<br/>expected n"]
```

*Reading the diagram.* A decision aid, not an algorithm: start from what you know about the keys. If only comparisons are possible, $n\log n$ is unavoidable; if the keys are small integers use counting sort, if they are wide fixed-size integers or strings use radix sort, and if they are real numbers spread evenly use bucket sort.

**Applications.** Counting sort for small integer keys (ages, exam marks, pixel intensities) and as the digit sorter in radix sort; radix sort for fixed-width integer keys, IP addresses, dates and fixed-length strings; bucket sort for uniformly distributed floating-point data and as the distribution step in parallel and external sorts.

### 2.5 Searching and order statistics (3.5)

**Searching.**

**Linear search.** *Definition:* scan the elements one by one until the key is found or the end is reached. *Precondition:* none (works on unsorted arrays and linked lists). *Complexity:* $\Theta(1)$ best case (key first), $\Theta(n)$ worst and average case ($\approx n/2$ comparisons when the key is present), $O(1)$ space.

**Binary search.** *Definition:* in a **sorted array** compare the key with the middle element and discard the half that cannot contain it; repeat on the remaining half.

```text
BINARY-SEARCH(A, n, x):           # A[0..n-1] sorted ascending
    lo <- 0;  hi <- n - 1
    while lo <= hi:
        mid <- lo + floor((hi - lo) / 2)
        if A[mid] = x:   return mid
        if A[mid] < x:   lo <- mid + 1
        else:            hi <- mid - 1
    return NOT-FOUND
```

*Preconditions:* the array must be **sorted** and must allow **constant-time random access** (an array, not a linked list). Without sortedness the discarded half may contain the key (Section 5.5 shows a failure). *Invariant:* if $x$ occurs in $A$ it lies in $A[lo..hi]$. *Complexity:* each iteration halves the range $hi-lo+1$, so at most $\lfloor\log_2 n\rfloor+1$ iterations: $O(\log n)$ time worst and average case, $O(1)$ best case, $O(1)$ space (the iterative version). Computing $mid$ as $lo+\lfloor(hi-lo)/2\rfloor$ avoids integer overflow of $lo+hi$ in fixed-width arithmetic.

| | Linear search | Binary search |
|---|---|---|
| Precondition | none | sorted, random access |
| Worst-case comparisons | $n$ | $\lfloor\log_2 n\rfloor+1$ |
| Extra cost | none | sorting once, $O(n\log n)$ |
| Best when | one-off search, unsorted or tiny data | many searches on the same data |

**Order statistics and the selection problem.**

**Definition.** The **$i$-th order statistic** of $n$ distinct elements is the $i$-th smallest: the minimum is the 1st, the maximum is the $n$-th, and the **median** is the $\lceil n/2\rceil$-th (lower median). The **selection problem** asks for the $i$-th order statistic of an unsorted array without necessarily sorting all of it.

**Minimum and maximum.** Finding the minimum takes exactly $n-1$ comparisons, and this is optimal (Section 4.9). Finding **both** minimum and maximum: comparing elements in pairs first (the smaller of each pair against the running minimum, the larger against the running maximum) uses $3$ comparisons per $2$ elements, **$\lceil 3n/2\rceil-2$** in total instead of the naive $2n-2$ (Section 5.5).

**Sorting-based selection.** Sort, then read position $i$: $O(n\log n)$ regardless of $i$. Simple, and good when many different statistics of the same data are needed (after sorting, each is $O(1)$).

**Quickselect (partition-based selection).**

*Definition.* Quickselect finds the $i$-th smallest by partitioning exactly as quick sort does, but then recurses into **only the one side** that contains the answer.

```text
QUICKSELECT(A, lo, hi, i):          # i-th smallest of A[lo..hi], 1-based i
    if lo = hi: return A[lo]
    p <- RANDOMIZED-PARTITION(A, lo, hi)
    r <- p - lo + 1                  # rank of the pivot within the range
    if i = r:  return A[p]
    if i < r:  return QUICKSELECT(A, lo, p - 1, i)
    else:      return QUICKSELECT(A, p + 1, hi, i - r)
```

*Complexity.* With a random pivot the **expected** time is $\Theta(n)$: the expected sizes of the remaining ranges decrease geometrically ($n+\tfrac34n+\dots$, proved in Section 4.9). The **worst** case is $\Theta(n^2)$ when every pivot is an extreme element (for example, always the last element of sorted input), exactly as in quick sort. Space $O(1)$ for the loop version.

*(Supplementary)* **Median of medians** (BFPRT): choose the pivot as the median of the medians of groups of 5. This guarantees that at least about $30\%$ of the elements lie on each side of the pivot, giving a **worst-case $\Theta(n)$** selection algorithm (Section 4.9), at the price of a large constant factor. It is mainly of theoretical interest; randomized Quickselect is what is used in practice (for example C++ `nth_element` is typically introselect, a Quickselect/heap hybrid).

| Approach | Time | Notes |
|---|---|---|
| Sort, then index | $\Theta(n\log n)$ | reusable for many queries |
| Min or max | $n-1$ comparisons | optimal |
| Heap of size $k$ for the $k$ smallest *(supplementary)* | $O(n\log k)$ | streaming friendly |
| Quickselect | expected $\Theta(n)$, worst $\Theta(n^2)$ | in place, simple |
| Median of medians *(supplementary)* | worst $\Theta(n)$ | large constant |

```mermaid
flowchart TD
  A["7 10 4 3 20 15<br/>find the 3rd smallest<br/>pivot 15"] --> B["7 10 4 3<br/>pivot 3 final at index 0"]
  A --> C["20 on the right<br/>ignored"]
  B --> D["10 4 7<br/>pivot 7<br/>lands at index 2"]
  D --> E["answer 7"]
```

*Reading the diagram.* Quickselect for the 3rd smallest of $[7,10,4,3,20,15]$ (Example 7). Unlike quick sort, only one child is ever expanded: after the first partition the pivot 15 is at index 4, so the 3rd smallest lies in the left part, and the right part is never touched. That is why the cost is a geometric sum $\approx cn$ instead of $n\log n$.

**Applications of order statistics.** The **median** (a robust "typical value" that, unlike the mean, is not distorted by outliers), percentiles and quantiles for monitoring latency, trimmed statistics, median filtering in image processing, choosing a balanced pivot or splitting point (k-d tree construction), and "top-$k$" queries.

## 3. Detailed Theory and Working Mechanisms

**Why partitioning is the heart of quick sort.** After a partition the pivot is in its final position and everything to its left is $\le$ everything to its right. The two sides can therefore be sorted *independently* and no merge is needed. All the work is in the partition; the recursion only decides how evenly the work is divided.

**Why a bad pivot is costly and a random pivot is safe.** If the split is $0:n-1$ the problem shrinks by one element at a cost of $n-1$ comparisons, which gives the quadratic sum $(n-1)+(n-2)+\dots+1=n(n-1)/2$. Any split with a constant fraction on each side, even $1:9$, gives $O(n\log n)$. A random pivot lands in the middle half of the sorted order with probability $1/2$, so bad splits are rare and the expected cost does not depend on how the input is arranged. This is why the *adversary* in worst-case analysis is replaced by *chance*.

**Why quick sort is not stable.** Partitioning swaps $A[i]$ with $A[j]$ across a stretch of intermediate elements; an element can jump over another element with an equal key. Making quick sort stable needs extra memory (or a different scheme), which loses its main advantage.

**Why merge sort needs extra space but gains stability.** Merging two sorted halves in place would force elements to shift; writing into a separate buffer lets each output position be filled exactly once, and the "$\le$, take left first" rule keeps equal keys in order. The price is the buffer.

**Why the heap sort sorting phase works.** The max-heap invariant guarantees that the root is the largest of the *remaining* elements. Swapping it to position $end$ places it in its final location, the heap region shrinks by one, and the only possible violation is at the new root, which a single heapify (one root-to-leaf path) repairs.

**Why build-heap is cheaper than $n$ insertions.** Repeated insertion sifts each new element *up*, and half of all nodes are leaves that may travel $\log n$ levels: $\Theta(n\log n)$. Build-heap sifts *down* from the bottom: the many nodes near the leaves move a tiny distance and only the few nodes near the root can move far. The costs are weighted by how many nodes have each height, and that weighted sum converges (Section 4.5).

**Why counting sort runs its last pass backwards.** After the prefix-sum pass $count[v]$ points one past the last slot reserved for key $v$. Scanning right to left and decrementing before writing places the *last* equal record in the *last* slot, the second last in the one before, and so on, which reproduces the input order within equal keys.

**Why radix sort goes from the least significant digit.** The final pass decides the primary ordering; earlier passes only matter for breaking ties, and stability keeps their effect. Going most-significant-first would require sorting each group separately, with bookkeeping of the groups.

**Why binary search needs sorted data and random access.** Each probe discards half of the range on the *assumption* that everything left of the middle is smaller and everything right is larger. Without sortedness the assumption is false; without random access the middle cannot be reached in $O(1)$ and the $O(\log n)$ advantage disappears (on a linked list each probe costs $O(n)$).

**Why Quickselect beats sorting.** Sorting solves $n$ subproblems of ordering; selection only needs to know *which side* of a pivot the answer is on and can ignore the other side forever. Work is $n+\tfrac12n+\tfrac14n+\cdots=O(n)$ in the good case, rather than $n$ per level for $\log n$ levels.

## 4. Mathematical Foundations and Derivations

### 4.1 Correctness of partition (loop invariant)

**Claim.** `PARTITION(A, lo, hi)` returns an index $q$ such that $A[lo..q-1]\le A[q]<A[q+1..hi]$, where $A[q]$ is the original pivot.

*Proof.* Let $x=A[hi]$ be the pivot. The loop invariant (at the start of iteration $j$): (I1) every $A[t]$ with $lo\le t\le i$ is $\le x$; (I2) every $A[t]$ with $i<t<j$ is $>x$; (I3) $A[hi]=x$.

*Initialisation.* Before the first iteration $i=lo-1$ and $j=lo$, so the ranges in I1 and I2 are empty and I3 holds by definition of $x$.

*Maintenance.* Consider iteration $j$. If $A[j]>x$ nothing moves and $j$ increases: $A[j]$ joins the range $i<t<j+1$ of elements $>x$, so I2 holds. If $A[j]\le x$, $i$ is incremented and $A[i]$ is swapped with $A[j]$. The element that was at position $i+1$ (if $i+1<j$, an element $>x$ by I2) moves to position $j$, which joins the "$>x$" range; the element $A[j]\le x$ moves to position $i+1$, which joins the "$\le x$" range. I1 and I2 hold for the next iteration. (If $i+1=j$ the swap is a no-op and the conclusion is the same.) I3 holds because $j$ never reaches $hi$ inside the loop.

*Termination.* The loop ends with $j=hi$: positions $lo..i$ hold elements $\le x$, positions $i+1..hi-1$ hold elements $>x$, and $A[hi]=x$. Swapping $A[i+1]$ and $A[hi]$ moves the pivot to $q=i+1$ and moves one element $>x$ to position $hi$, so $A[lo..q-1]\le x<A[q+1..hi]$. $\square$

*Correctness of quick sort* then follows by induction on the length: the pivot is in its final position, and by the induction hypothesis the two (strictly shorter) parts are sorted by the recursive calls; since every element of the left part is $\le$ pivot $<$ every element of the right part, the whole range is sorted.

### 4.2 Quick sort running time

**Worst case.** If the partition always puts the pivot at an end, the subproblem sizes are $n-1$ and $0$:

$$T(n)=T(n-1)+\Theta(n)\ \Longrightarrow\ T(n)=\sum_{m=1}^{n}\Theta(m)=\Theta(n^2).$$

Counting comparisons exactly, $(n-1)+(n-2)+\dots+1=\tfrac{n(n-1)}2$, for example $10$ for $n=5$ and $4950$ for $n=100$ (Section 5.1).

**Best case.** The pivot is the median every time: $T(n)=2T(n/2)+\Theta(n)=\Theta(n\log n)$.

**Any constant-proportion split.** Suppose every partition splits into sizes $\alpha n$ and $(1-\alpha)n$ for a fixed $0<\alpha\le\tfrac12$ (for instance $1:9$). Draw the recursion tree: every level costs at most $cn$ (the sub-problems at one level are disjoint), and the longest path shrinks the size by the factor $(1-\alpha)$ each step, so its depth is $\log_{1/(1-\alpha)}n$. For $1:9$ this is $\log_{10/9}n\approx6.6\log_2n$. Hence $T(n)\le cn\log_{1/(1-\alpha)}n+O(n)=O(n\log n)$: **quick sort is fast whenever the split is not extremely unbalanced**, which is why its average case is close to its best case.

**Average case (exact).** Let $C(n)$ be the expected number of comparisons when the pivot rank is uniform over $0..n-1$ (random input order, or a random pivot). Partitioning uses $n-1$ comparisons and splits into parts of sizes $k$ and $n-1-k$:

$$C(n)=(n-1)+\frac1n\sum_{k=0}^{n-1}\big[C(k)+C(n-1-k)\big]=(n-1)+\frac2n\sum_{k=0}^{n-1}C(k),\qquad C(0)=C(1)=0.$$

Multiply by $n$: $nC(n)=n(n-1)+2\sum_{k<n}C(k)$. Write the same for $n-1$ and subtract; the sums collapse:

$$nC(n)-(n-1)C(n-1)=2(n-1)+2C(n-1)\ \Longrightarrow\ nC(n)=(n+1)C(n-1)+2(n-1).$$

Divide by $n(n+1)$ and unroll (with $C(1)=0$):

$$\frac{C(n)}{n+1}=\frac{C(n-1)}{n}+\frac{2(n-1)}{n(n+1)}=\sum_{k=2}^{n}\frac{2(k-1)}{k(k+1)}.$$

Partial fractions give $\dfrac{k-1}{k(k+1)}=\dfrac2{k+1}-\dfrac1k$, and summing with the harmonic number $H_n=\sum_{k=1}^n\frac1k$ yields $\frac{C(n)}{n+1}=2H_n+\frac4{n+1}-4$, that is

$$\boxed{C(n)=2(n+1)H_n-4n}\ \approx\ 2n\ln n\ \approx\ 1.39\,n\log_2n,$$

using $H_n=\ln n+O(1)$. So on average quick sort makes only about $39\%$ more comparisons than the information-theoretic minimum $n\log_2n$ (Section 4.6). *Check:* the formula gives $C(2)=1$, $C(3)=8/3$, $C(5)=7.4$, which agree with the recurrence, and $C(100)\approx647.9$ and $C(400)\approx3669.1$, against the measured $628$ and $3788$ for single random runs in Section 5.1.

### 4.3 Randomized quick sort: expected time for every input

Let $z_1<z_2<\dots<z_n$ be the elements in sorted order. **Two elements are compared at most once** (only when one of them is the pivot of a partition, after which the pivot is never involved again). Look at the set $\{z_i,z_{i+1},\dots,z_j\}$. As long as no element of this set is chosen as a pivot they all stay in the same part; the **first** pivot chosen from the set decides. If it is $z_i$ or $z_j$, then $z_i$ and $z_j$ are compared; if it is strictly between, they are separated and never compared. All $j-i+1$ elements are equally likely to be the first chosen, so

$$\Pr[z_i\text{ and }z_j\text{ are compared}]=\frac{2}{j-i+1}.$$

By linearity of expectation the expected number of comparisons is

$$\sum_{i=1}^{n-1}\sum_{j=i+1}^{n}\frac2{j-i+1}=\sum_{i=1}^{n-1}\sum_{m=2}^{n-i+1}\frac2m<\sum_{i=1}^{n-1}2H_n=O(n\log n).$$

This holds for **every** input, since the only randomness used is the pivot choice.

### 4.4 Merge sort: correctness and exact comparison count

**Correctness.** By induction on $n$. A part of size $\le1$ is sorted. For larger parts the two recursive calls return sorted halves (induction hypothesis) and, by the merge invariant of Section 2.2, `MERGE` outputs their union in sorted order, so the result is sorted and contains the same elements.

**Time.** For $n=2^k$ the recursion tree has $k+1$ levels. Level $i$ contains $2^i$ merges of size $n/2^i$ costing $c\,n/2^i$ each, so each level costs $cn$, and the root-to-leaf base cases add $\Theta(n)$:

$$T(n)=cn\log_2n+\Theta(n)=\Theta(n\log n).$$

By the Master theorem: $a=2$, $b=2$, $f(n)=\Theta(n)=\Theta(n^{\log_b a})$, case 2, so $T(n)=\Theta(n\log n)$. The same bound holds for every $n$ (floors and ceilings do not change the order).

**Comparisons.** A merge of sizes $p$ and $q$ makes between $\min(p,q)$ and $p+q-1$ comparisons. Summing over the tree, the worst case is exactly

$$W(n)=n\lceil\log_2n\rceil-2^{\lceil\log_2n\rceil}+1,$$

and the best case (every merge ends as soon as one list is exhausted) is about $\tfrac12n\log_2n$. *Check against the exhaustive count in Section 5.6:* $W(5)=5\cdot3-8+1=8$, $W(6)=11$, $W(7)=14$, $W(8)=8\cdot3-8+1=17$, and the best cases for $n=4$ and $n=8$ are $4$ and $12$, equal to $\tfrac12n\log_2n$.

### 4.5 Heap: build-heap is $O(n)$, heap sort is $O(n\log n)$

**Height facts.** A heap on $n$ nodes has height $\lfloor\log_2n\rfloor$. The number of nodes of height $h$ is at most $\lceil n/2^{h+1}\rceil\le n/2^h$ (for $0\le h\le\lfloor\log_2n\rfloor$).

**Cost of build-heap.** Heapify at a node of height $h$ does at most $c\,h$ work, so

$$T_{\text{build}}(n)\le\sum_{h=0}^{\lfloor\log_2n\rfloor}\frac n{2^h}\,c\,h=c\,n\sum_{h=0}^{\lfloor\log_2n\rfloor}\frac h{2^h}\le c\,n\sum_{h=0}^{\infty}\frac h{2^h}.$$

The series is evaluated by differentiating the geometric series. For $|x|<1$: $\sum_{h\ge0}x^h=\frac1{1-x}$. Differentiating and multiplying by $x$ gives $\sum_{h\ge0}h\,x^h=\frac x{(1-x)^2}$. At $x=\tfrac12$ this is $\dfrac{1/2}{1/4}=2$. Therefore

$$T_{\text{build}}(n)\le 2c\,n=O(n),$$

and since every element must be inspected, $T_{\text{build}}(n)=\Theta(n)$. (Concretely, the sum of all node heights is less than $n$, so heapify makes fewer than $2n$ comparisons in total; Section 5.3 measures $1887$ for $n=1000$ and $188304$ for $n=10^5$.)

**Cost of heap sort.** Build-heap: $\Theta(n)$. Then $n-1$ extractions, each a swap plus a heapify from the root costing at most $2\lfloor\log_2n\rfloor$ comparisons:

$$T(n)=\Theta(n)+(n-1)\cdot O(\log n)=O(n\log n).$$

Heap sort is $\Theta(n\log n)$ in the worst and average case. For distinct keys the best case is also $\Theta(n\log n)$, because the element moved to the root is a former leaf and typically sinks almost to the bottom; only with many equal keys can the extraction phase become cheap.

### 4.6 The $\Omega(n\log n)$ lower bound for comparison sorting

**Decision-tree model.** Any comparison sort on $n$ distinct keys can be drawn as a binary tree: each internal node is a comparison $a_i\le a_j$ with two outcomes, and each leaf is a final output permutation. The running time on an input is the length of the root-to-leaf path it follows.

**Claim.** Every comparison sort needs at least $\lceil\log_2n!\rceil$ comparisons in the worst case, which is $\Omega(n\log n)$.

*Proof.* The algorithm must be able to produce every one of the $n!$ permutations of the input, so the tree has at least $n!$ reachable leaves. A binary tree of height $h$ has at most $2^h$ leaves, so $2^h\ge n!$ and $h\ge\log_2n!$. To see the order of growth, the product $n!=n(n-1)\cdots1$ has its upper $n/2$ factors each $\ge n/2$, so $n!\ge(n/2)^{n/2}$ and

$$\log_2n!\ \ge\ \frac n2\log_2\frac n2=\Omega(n\log n).$$

Also $n!\le n^n$ gives $\log_2n!\le n\log_2n$, so $\log_2n!=\Theta(n\log n)$. Stirling's formula sharpens this to $\log_2n!=n\log_2n-n\log_2e+O(\log n)$. $\square$

*Average case.* In a binary tree with $n!$ leaves the average leaf depth is also at least $\log_2n!$, so the average-case bound is $\Omega(n\log n)$ as well.

| $n$ | $n!$ | $\lceil\log_2n!\rceil$ | merge sort worst | merge sort best |
|---|---|---|---|---|
| 3 | 6 | 3 | 3 | 2 |
| 4 | 24 | 5 | 5 | 4 |
| 5 | 120 | 7 | 8 | 5 |
| 6 | 720 | 10 | 11 | 7 |
| 7 | 5040 | 13 | 14 | 9 |
| 8 | 40320 | 16 | 17 | 12 |

(All entries computed by exhaustive enumeration in Section 5.6. For $n=5$ the bound $7$ is achievable by a cleverer algorithm, *supplementary*: merge insertion.)

**Consequences.** (i) Merge sort and heap sort are **asymptotically optimal** comparison sorts; quick sort is optimal in expectation. (ii) The bound is about the *worst* case: a single input can need fewer comparisons (merge sort used only 15 comparisons on one 8-element input in Section 5.2, below the worst-case bound of 16). (iii) The bound does not apply to algorithms that are not comparison-based, so counting, radix and bucket sort are not contradicting it.

### 4.7 Counting, radix and bucket sort

**Counting sort: correctness and stability.** After the prefix pass, $count[v]$ equals the number $m_v$ of records with key $\le v$, so the records with key exactly $v$ must occupy the output slots $m_{v-1},\dots,m_v-1$ (0-based). Scanning the input from the right and writing to the decremented counter fills these slots from the top: the rightmost record with key $v$ gets slot $m_v-1$, the next one slot $m_v-2$, and so on. Hence each key's records occupy exactly their block, in their original relative order: the output is sorted and the sort is stable. **Time:** three loops of lengths $n$, $k$, $n$: $\Theta(n+k)$.

**Radix sort: correctness by induction.** Let the digits be numbered $1$ (lowest) to $d$. Claim: after the pass on digit $i$ the array is sorted by the number formed by its lowest $i$ digits. For $i=1$ the first pass sorts by digit $1$, which is the claim. Assume it holds after pass $i-1$. For two keys $x,y$: if their digit $i$ differ, pass $i$ orders them correctly by digit $i$, the most significant of the lowest $i$ digits; if digit $i$ is equal, then by stability their relative order from pass $i-1$ (sorted by the lowest $i-1$ digits) is kept, which is the correct order. So the claim holds after pass $d$, when all digits are considered.

**Radix sort: complexity and the choice of digit size.** $d$ passes, each a counting sort on $n$ keys with range $b$: $\Theta(d(n+b))$. For keys of $w$ bits split into digits of $r$ bits: $b=2^r$ and $d=\lceil w/r\rceil$, so

$$T(n)=\Theta\!\left(\frac wr\,(n+2^r)\right).$$

Increasing $r$ reduces the number of passes until $2^r$ exceeds $n$, after which the count array dominates. The best choice is $r\approx\log_2n$, giving $T(n)=\Theta(wn/\log n)$, which is $\Theta(n)$ for $w=O(\log n)$ (keys polynomial in $n$).

**Bucket sort: expected linear time.** Let $n_i$ be the number of keys in bucket $i$. With $n$ independent uniform keys, each key lands in bucket $i$ with probability $1/n$, so $n_i$ is binomial with parameters $n$ and $p=1/n$: $E[n_i]=1$ and $\operatorname{Var}[n_i]=n\cdot\frac1n(1-\frac1n)=1-\frac1n$. Insertion sort on a bucket costs $\Theta(n_i^2)$, so the expected total is

$$E\!\left[\sum_{i=0}^{n-1}\Theta(n_i^2)\right]=\Theta\!\left(\sum_iE[n_i^2]\right),\qquad E[n_i^2]=\operatorname{Var}[n_i]+E[n_i]^2=\Big(1-\frac1n\Big)+1=2-\frac1n.$$

Thus the expected sorting cost is $\Theta\big(n(2-\tfrac1n)\big)=\Theta(n)$, and adding the $\Theta(n)$ for distributing and concatenating gives **expected $\Theta(n)$**. *Check (Section 5.4):* for $n=1000$ uniform keys $\sum n_i^2=1974\approx2n-1=1999$. The worst case occurs when all keys fall in one bucket: $\Theta(n^2)$ with insertion sort (the clustered input of Section 5.4 gives $179320$).

### 4.8 Binary search

**Correctness.** Invariant: if $x$ occurs in $A$ then it occurs in $A[lo..hi]$. Initially $lo=0$, $hi=n-1$ so the range is everything. If $A[mid]<x$ then, because $A$ is sorted, $x$ cannot be at or before $mid$, so $lo\leftarrow mid+1$ keeps the invariant; the case $A[mid]>x$ is symmetric. When $lo>hi$ the range is empty, so $x$ does not occur.

**Time.** The range length $m=hi-lo+1$ becomes at most $\lfloor m/2\rfloor$ after each unsuccessful probe, so after $t$ probes it is at most $n/2^t$. The loop stops at the latest when the length reaches $0$, which needs $t\ge\lfloor\log_2n\rfloor+1$ probes: $O(\log n)$. *Check:* $n=10^6$ gives at most $\lfloor19.93\rfloor+1=20$ probes (Section 5.5).

**Optimality.** A decision tree for searching a sorted array has at least $n+1$ distinct outcomes (found at one of $n$ positions, or not found in a gap), so any comparison-based search needs at least $\lceil\log_2(n+1)\rceil$ comparisons in the worst case: binary search is optimal.

### 4.9 Selection

**Finding the minimum needs $n-1$ comparisons.** Every element except the minimum must **lose** at least one comparison (otherwise it could be the minimum for all the algorithm knows). Each comparison produces exactly one loser, so at least $n-1$ comparisons are needed. A simple scan achieves it.

**Minimum and maximum together.** Process elements in pairs: one comparison within the pair, then the smaller against the running minimum and the larger against the running maximum: $3$ comparisons per $2$ elements, with a special start for odd $n$, for a total of $\lceil3n/2\rceil-2$. This is also optimal (matching adversary argument, not proved here). Section 5.5 shows $13,15,1498$ comparisons for $n=10,11,1000$.

**Expected time of Quickselect.** Let $E(n)$ be the expected comparisons. The partition costs $n-1<n$ comparisons, the pivot rank is uniform, and the algorithm continues in the larger side in the worst case, whose size is at least $\lfloor n/2\rfloor$:

$$E(n)\le n+\frac2n\sum_{k=\lfloor n/2\rfloor}^{n-1}E(k).$$

Guess $E(k)\le ck$ and verify by substitution. Since $\sum_{k=\lfloor n/2\rfloor}^{n-1}k\le\tfrac38n^2$ (the sum is $\tfrac12n^2-\tfrac18n^2$ up to lower-order terms),

$$E(n)\le n+\frac2n\cdot c\cdot\frac38n^2=n+\frac34cn=cn-\Big(\frac c4-1\Big)n\le cn\quad\text{whenever }c\ge4.$$

So $E(n)\le4n=O(n)$. *Check:* Section 5.5 measures $658$, $2158$, $11415$ comparisons for $n=200,800,3200$, that is between $2.7n$ and $3.6n$. **Worst case:** if every pivot is the largest remaining element, $T(n)=T(n-1)+\Theta(n)=\Theta(n^2)$ (Section 5.5 shows $15049$ comparisons for sorted input with $n=200$).

**Median of medians (supplementary): why it is linear.** Split the $n$ elements into $\lceil n/5\rceil$ groups of five, take each group's median, and recursively find the median $x$ of these medians, then partition around $x$. About half of the group medians are $\le x$, and each such group contributes $3$ elements $\le x$ (its median and the two below it), so at least $3\left(\tfrac12\cdot\tfrac n5\right)-O(1)=\tfrac{3n}{10}-O(1)$ elements are $\le x$; symmetrically for $\ge x$. Therefore the recursive call on one side has at most $\tfrac{7n}{10}+O(1)$ elements, and

$$T(n)\le T\!\left(\lceil n/5\rceil\right)+T\!\left(\tfrac{7n}{10}+6\right)+O(n).$$

Because $\tfrac15+\tfrac7{10}=\tfrac9{10}<1$, substitution with $T(m)\le c'm$ shows $T(n)=O(n)$: the two recursive calls together are on a *shrinking* fraction of the input. With groups of $3$ the fractions would be $\tfrac13+\tfrac23=1$ and the recurrence gives only $O(n\log n)$, which is why the group size is $5$.

## 5. Executable Models (Python)

Each program is self-contained (standard library only). The printed output is shown under each program and is quoted in Section 6. Counters such as `cnt` count **key comparisons** so that measured costs can be set against the formulas of Section 4.

### 5.1 Quick sort: partition trace, worst case, random pivot, stability

```python
import random

def partition(a, lo, hi, key=lambda x: x, trace=False, cnt=None):
    """Lomuto: pivot a[hi]; returns the final pivot index."""
    pivot = key(a[hi])
    i = lo - 1                      # a[lo..i] <= pivot
    for j in range(lo, hi):
        if cnt is not None:
            cnt[0] += 1             # one key comparison
        if key(a[j]) <= pivot:
            i += 1
            a[i], a[j] = a[j], a[i]
        if trace:
            print(f"  j={j}: {a}  i={i}")
    a[i + 1], a[hi] = a[hi], a[i + 1]
    if trace:
        print(f"  place pivot: {a}  -> index {i + 1}")
    return i + 1

def quicksort(a, lo=0, hi=None, key=lambda x: x,
              randomised=False, cnt=None, d=1, depth=None):
    if hi is None:
        hi = len(a) - 1
    if depth is not None:
        depth[0] = max(depth[0], d)
    if lo < hi:
        if randomised:              # random pivot -> a[hi]
            k = random.randint(lo, hi)
            a[k], a[hi] = a[hi], a[k]
        p = partition(a, lo, hi, key, cnt=cnt)
        quicksort(a, lo, p - 1, key, randomised, cnt, d + 1, depth)
        quicksort(a, p + 1, hi, key, randomised, cnt, d + 1, depth)

print("== partition trace (CLRS array) ==")
a = [2, 8, 7, 1, 3, 5, 6, 4]
print("start:", a)
p = partition(a, 0, len(a) - 1, trace=True)
print("pivot index:", p, "| left:", a[:p], "| right:", a[p+1:])

print("\n== comparisons and recursion depth ==")
def run(n, kind, randomised, seed=1):
    random.seed(seed)
    a = list(range(n)) if kind == "sorted" else random.sample(range(n), n)
    cnt, depth = [0], [0]
    quicksort(a, randomised=randomised, cnt=cnt, depth=depth)
    assert a == sorted(a)
    return cnt[0], depth[0]

for n in (100, 400):
    print(f"n={n}: n(n-1)/2 = {n*(n-1)//2}")
    for kind, rnd in (("sorted", False), ("sorted", True),
                      ("random", False)):
        c, d = run(n, kind, rnd)
        pv = "random pivot" if rnd else "last pivot  "
        print(f"  {kind:6s} {pv}: comparisons={c:6d} depth={d}")

print("\n== stability ==")
recs = [(3, 'a'), (1, 'b'), (3, 'c'), (2, 'd'), (3, 'e'), (1, 'f')]
r = recs[:]
quicksort(r, key=lambda t: t[0])
print("input :", recs)
print("output:", r)
same = [x for x in r if x[0] == 3] == [x for x in recs if x[0] == 3]
print("equal keys keep their order?", same)
```

Output:

```text
== partition trace (CLRS array) ==
start: [2, 8, 7, 1, 3, 5, 6, 4]
  j=0: [2, 8, 7, 1, 3, 5, 6, 4]  i=0
  j=1: [2, 8, 7, 1, 3, 5, 6, 4]  i=0
  j=2: [2, 8, 7, 1, 3, 5, 6, 4]  i=0
  j=3: [2, 1, 7, 8, 3, 5, 6, 4]  i=1
  j=4: [2, 1, 3, 8, 7, 5, 6, 4]  i=2
  j=5: [2, 1, 3, 8, 7, 5, 6, 4]  i=2
  j=6: [2, 1, 3, 8, 7, 5, 6, 4]  i=2
  place pivot: [2, 1, 3, 4, 7, 5, 6, 8]  -> index 3
pivot index: 3 | left: [2, 1, 3] | right: [7, 5, 6, 8]

== comparisons and recursion depth ==
n=100: n(n-1)/2 = 4950
  sorted last pivot  : comparisons=  4950 depth=100
  sorted random pivot: comparisons=   765 depth=15
  random last pivot  : comparisons=   628 depth=12
n=400: n(n-1)/2 = 79800
  sorted last pivot  : comparisons= 79800 depth=400
  sorted random pivot: comparisons=  3690 depth=18
  random last pivot  : comparisons=  3788 depth=20

== stability ==
input : [(3, 'a'), (1, 'b'), (3, 'c'), (2, 'd'), (3, 'e'), (1, 'f')]
output: [(1, 'b'), (1, 'f'), (2, 'd'), (3, 'c'), (3, 'e'), (3, 'a')]
equal keys keep their order? False
```

*Implementation notes.* `partition` is the Lomuto scheme of Section 2.1; the trace shows $i$ advancing only when an element $\le4$ is found, and the final swap placing the pivot at index 3 with $[2,1,3]$ on its left and $[7,5,6,8]$ on its right. The experiment sorts the same data three ways. On **already sorted input with the last element as pivot** the comparison count is exactly $n(n-1)/2$ ($4950$ for $n=100$, $79800$ for $n=400$) and the recursion depth equals $n$: the quadratic worst case, and also a $\Theta(n)$ call stack (for much larger $n$ Python would raise `RecursionError`). With a **random pivot** the same sorted input needs $765$ and $3690$ comparisons and depth $15$ and $18$, close to the average-case formula $2(n+1)H_n-4n$ ($648$ and $3669$). Ordinary random input with the last-element pivot behaves the same way ($628$ and $3788$ comparisons). The stability test shows the records $(3,\text{a})$, $(3,\text{c})$, $(3,\text{e})$ coming out as c, e, a: equal keys were **reordered**, so this quick sort is not stable.

### 5.2 Merge sort: split and merge trace, comparison counts, stability

```python
import math, random

def merge(left, right, cnt=None):
    """Merge two sorted lists; takes from LEFT on ties (stable)."""
    out, i, j = [], 0, 0
    while i < len(left) and j < len(right):
        if cnt is not None:
            cnt[0] += 1             # one key comparison
        if left[i] <= right[j]:     # <=  keeps equal keys in order
            out.append(left[i]); i += 1
        else:
            out.append(right[j]); j += 1
    out.extend(left[i:])            # at most one of these is non-empty
    out.extend(right[j:])
    return out

def merge_sort(a, cnt=None, trace=False, depth=0):
    if len(a) <= 1:
        return a[:]
    mid = len(a) // 2
    L = merge_sort(a[:mid], cnt, trace, depth + 1)
    R = merge_sort(a[mid:], cnt, trace, depth + 1)
    out = merge(L, R, cnt)
    if trace:
        print("  " * depth + f"merge {L} + {R} -> {out}")
    return out

print("== split and merge trace ==")
a = [38, 27, 43, 3, 9, 82, 10]
print("input:", a)
print("sorted:", merge_sort(a, trace=True))

print("\n== comparison counts vs n log2 n ==")
print(f"{'n':>6} {'comparisons':>12} {'n*log2(n)':>10} {'ceil(log2 n!)':>14}")
for n in (8, 64, 512, 4096):
    random.seed(n)
    data = random.sample(range(10 * n), n)
    c = [0]
    out = merge_sort(data, c)
    assert out == sorted(data)
    lb = math.ceil(math.lgamma(n + 1) / math.log(2))
    print(f"{n:6d} {c[0]:12d} {n * math.log2(n):10.0f} {lb:14d}")

print("\n== best and worst case for the merge step ==")
c = [0]; merge(list(range(5)), list(range(5, 10)), c)
print("all of left < all of right: comparisons =", c[0], "(= n/2)")
c = [0]; merge([1, 3, 5, 7, 9], [2, 4, 6, 8, 10], c)
print("perfectly interleaved:      comparisons =", c[0], "(= n-1)")

print("\n== stability ==")
recs = [(3, 'a'), (1, 'b'), (3, 'c'), (2, 'd'), (3, 'e'), (1, 'f')]
class K:                          # compare by key only
    def __init__(s, r): s.r = r
    def __le__(s, o): return s.r[0] <= o.r[0]
out = [k.r for k in merge_sort([K(r) for r in recs])]
print("input :", recs)
print("output:", out)
print("equal keys keep their order?",
      [x for x in out if x[0] == 3] == [x for x in recs if x[0] == 3])
```

Output:

```text
== split and merge trace ==
input: [38, 27, 43, 3, 9, 82, 10]
    merge [27] + [43] -> [27, 43]
  merge [38] + [27, 43] -> [27, 38, 43]
    merge [3] + [9] -> [3, 9]
    merge [82] + [10] -> [10, 82]
  merge [3, 9] + [10, 82] -> [3, 9, 10, 82]
merge [27, 38, 43] + [3, 9, 10, 82] -> [3, 9, 10, 27, 38, 43, 82]
sorted: [3, 9, 10, 27, 38, 43, 82]

== comparison counts vs n log2 n ==
     n  comparisons  n*log2(n)  ceil(log2 n!)
     8           15         24             16
    64          308        384            296
   512         3956       4608           3876
  4096        43925      49152          43251

== best and worst case for the merge step ==
all of left < all of right: comparisons = 5 (= n/2)
perfectly interleaved:      comparisons = 9 (= n-1)

== stability ==
input : [(3, 'a'), (1, 'b'), (3, 'c'), (2, 'd'), (3, 'e'), (1, 'f')]
output: [(1, 'b'), (1, 'f'), (2, 'd'), (3, 'a'), (3, 'c'), (3, 'e')]
equal keys keep their order? True
```

*Implementation notes.* `merge` uses `<=` and takes from the left list on ties, which is what makes the sort stable (the output keeps $(3,\text{a}),(3,\text{c}),(3,\text{e})$ in input order). The trace shows the bottom-up order in which merges happen for the 7-element array. The measured comparison counts sit just above $\lceil\log_2n!\rceil$ and below $n\log_2n$ ($43925$ against the bound $43251$ for $n=4096$), which shows that merge sort is almost information-theoretically optimal. For $n=8$ this particular input needed only $15$ comparisons, *below* the worst-case bound of $16$: the lower bound is about the worst input, not every input. The last block shows the best and worst case of one merge step: $n/2=5$ comparisons when all of the left list is smaller, $n-1=9$ when the lists interleave perfectly. The copies `a[:mid]` and `a[mid:]` make this version use $\Theta(n)$ extra space per level; production code allocates one buffer once.

### 5.3 Heap sort: build-heap, extraction, linear build, instability

```python
import math, random

# 0-based array: parent(i)=(i-1)//2, left=2i+1, right=2i+2
def max_heapify(a, i, n, cnt=None):
    """Sift a[i] down in the heap a[0..n-1]; children are heaps."""
    while True:
        l, r, big = 2 * i + 1, 2 * i + 2, i
        if l < n:
            if cnt is not None: cnt[0] += 1
            if a[l] > a[big]: big = l
        if r < n:
            if cnt is not None: cnt[0] += 1
            if a[r] > a[big]: big = r
        if big == i:
            return
        a[i], a[big] = a[big], a[i]
        i = big

def build_max_heap(a, cnt=None):
    n = len(a)
    for i in range(n // 2 - 1, -1, -1):     # last internal node .. root
        max_heapify(a, i, n, cnt)

def heap_sort(a, cnt=None, trace=False):
    build_max_heap(a, cnt)
    if trace:
        print("after build-heap:", a)
    for end in range(len(a) - 1, 0, -1):
        a[0], a[end] = a[end], a[0]          # max goes to its place
        max_heapify(a, 0, end, cnt)          # heap is now a[0..end-1]
        if trace:
            print(f"extract -> {a[:end]} | {a[end:]}")

print("== build-heap and sort (CLRS array) ==")
a = [4, 1, 3, 2, 16, 9, 10, 14, 8, 7]
print("input:", a)
heap_sort(a, trace=True)
print("sorted:", a)

print("\n== is it a max-heap? ==")
h = [4, 1, 3, 2, 16, 9, 10, 14, 8, 7]
build_max_heap(h)
ok = all(h[(i - 1) // 2] >= h[i] for i in range(1, len(h)))
print(h, "heap property holds:", ok)

print("\n== build-heap is linear: comparisons stay below 2n ==")
print(f"{'n':>7} {'build-heap cmp':>15} {'2n':>8} {'sort cmp':>10}"
      f" {'2 n log2 n':>11}")
for n in (1000, 10000, 100000):
    random.seed(n)
    d = random.sample(range(10 * n), n)
    c = [0]; build_max_heap(d[:], c)
    c2 = [0]; x = d[:]; heap_sort(x, c2)
    assert x == sorted(d)
    print(f"{n:7d} {c[0]:15d} {2 * n:8d} {c2[0]:10d}"
          f" {2 * n * math.log2(n):11.0f}")

print("\n== heap sort is not stable ==")
recs = [(2, 'a'), (2, 'b'), (1, 'c')]
class K:
    def __init__(s, r): s.r = r
    def __gt__(s, o): return s.r[0] > o.r[0]
ks = [K(r) for r in recs]
heap_sort(ks)
print("input :", recs)
print("output:", [k.r for k in ks])
```

Output:

```text
== build-heap and sort (CLRS array) ==
input: [4, 1, 3, 2, 16, 9, 10, 14, 8, 7]
after build-heap: [16, 14, 10, 8, 7, 9, 3, 2, 4, 1]
extract -> [14, 8, 10, 4, 7, 9, 3, 2, 1] | [16]
extract -> [10, 8, 9, 4, 7, 1, 3, 2] | [14, 16]
extract -> [9, 8, 3, 4, 7, 1, 2] | [10, 14, 16]
extract -> [8, 7, 3, 4, 2, 1] | [9, 10, 14, 16]
extract -> [7, 4, 3, 1, 2] | [8, 9, 10, 14, 16]
extract -> [4, 2, 3, 1] | [7, 8, 9, 10, 14, 16]
extract -> [3, 2, 1] | [4, 7, 8, 9, 10, 14, 16]
extract -> [2, 1] | [3, 4, 7, 8, 9, 10, 14, 16]
extract -> [1] | [2, 3, 4, 7, 8, 9, 10, 14, 16]
sorted: [1, 2, 3, 4, 7, 8, 9, 10, 14, 16]

== is it a max-heap? ==
[16, 14, 10, 8, 7, 9, 3, 2, 4, 1] heap property holds: True

== build-heap is linear: comparisons stay below 2n ==
      n  build-heap cmp       2n   sort cmp  2 n log2 n
   1000            1887     2000      16863       19932
  10000           18713    20000     235292      265754
 100000          188304   200000    3019651     3321928

== heap sort is not stable ==
input : [(2, 'a'), (2, 'b'), (1, 'c')]
output: [(1, 'c'), (2, 'b'), (2, 'a')]
```

*Implementation notes.* The array is 0-based, so the last internal node is $\lfloor n/2\rfloor-1$ and `max_heapify` is written as a loop (no recursion, $O(1)$ extra space). After `build_max_heap` the array is $[16,14,10,8,7,9,3,2,4,1]$ and the heap property is verified for every parent. Each "extract" line shows the shrinking heap on the left of the bar and the growing sorted suffix on the right. The counting table confirms Section 4.5: build-heap makes **fewer than $2n$ comparisons** ($1887$ for $n=1000$, $188304$ for $n=10^5$, a ratio that stays below $2$), while the full sort makes between $1.7\,n\log_2n$ and $1.8\,n\log_2n$ comparisons, below the bound $2n\log_2n$. The last block is a three-element counterexample to stability: the two records with key $2$ come out as b then a.

### 5.4 Counting sort, radix sort and bucket sort

```python
import random

def counting_sort(a, k, key=lambda x: x, trace=False):
    """Stable sort of records whose key is an int in 0..k."""
    count = [0] * (k + 1)
    for x in a:                          # 1. frequencies
        count[key(x)] += 1
    if trace: print("frequency:", count)
    for v in range(1, k + 1):            # 2. prefix sums
        count[v] += count[v - 1]         #    count[v] = #keys <= v
    if trace: print("prefix   :", count)
    out = [None] * len(a)
    for x in reversed(a):                # 3. right-to-left => stable
        count[key(x)] -= 1
        out[count[key(x)]] = x
    return out

def radix_sort(a, base=10, trace=False):
    """LSD radix sort of non-negative ints; stable pass per digit."""
    a = a[:]
    exp, m = 1, max(a)
    while m // exp > 0:
        a = counting_sort(a, base - 1, key=lambda x: (x // exp) % base)
        if trace: print(f"digit weight {exp:>3}: {a}")
        exp *= base
    return a

def bucket_sort(a, trace=False):
    """Keys uniformly distributed in [0,1)."""
    n = len(a)
    buckets = [[] for _ in range(n)]
    for x in a:
        buckets[int(n * x)].append(x)
    if trace:
        for i, b in enumerate(buckets):
            print(f"  bucket {i}: {b}")
    out = []
    for b in buckets:
        out.extend(sorted(b))            # insertion sort in theory
    return out

print("== counting sort (CLRS array, keys 0..5) ==")
a = [2, 5, 3, 0, 2, 3, 0, 3]
print("input    :", a)
print("output   :", counting_sort(a, 5, trace=True))

print("\n== counting sort is stable (records with keys) ==")
recs = [(3, 'a'), (1, 'b'), (3, 'c'), (2, 'd'), (3, 'e'), (1, 'f')]
out = counting_sort(recs, 3, key=lambda t: t[0])
print("input :", recs)
print("output:", out)

print("\n== radix sort (LSD), 3-digit numbers ==")
r = [329, 457, 657, 839, 436, 720, 355]
print("input:", r)
print("final:", radix_sort(r, trace=True))

print("\n== radix needs a STABLE digit sort ==")
def bad_digit_sort(a, key):               # unstable: sorts by key, ties
    return sorted(a, key=lambda x: (key(x), -x))   # reversed on ties
x = [329, 457, 657, 839, 436, 720, 355]
exp = 1
while max(x) // exp > 0:
    x = bad_digit_sort(x, lambda v: (v // exp) % 10)
    exp *= 10
print("unstable digit sort gives:", x, "| sorted?", x == sorted(x))

print("\n== bucket sort on uniform data ==")
b = [0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68]
print("input :", b)
print("output:", bucket_sort(b, trace=True))

print("\n== bucket sort: uniform versus clustered input ==")
def bucket_cost(a):
    n = len(a)
    bs = [[] for _ in range(n)]
    for x in a:
        bs[min(int(n * x), n - 1)].append(x)
    return sum(len(b) ** 2 for b in bs), max(len(b) for b in bs)
random.seed(7)
n = 1000
uni = [random.random() for _ in range(n)]
clu = [random.random() ** 8 for _ in range(n)]     # piles up near 0
for name, d in (("uniform  ", uni), ("clustered", clu)):
    cost, big = bucket_cost(d)
    print(f"{name}: sum(len^2) = {cost:7d}  largest bucket = {big}")
```

Output:

```text
== counting sort (CLRS array, keys 0..5) ==
input    : [2, 5, 3, 0, 2, 3, 0, 3]
frequency: [2, 0, 2, 3, 0, 1]
prefix   : [2, 2, 4, 7, 7, 8]
output   : [0, 0, 2, 2, 3, 3, 3, 5]

== counting sort is stable (records with keys) ==
input : [(3, 'a'), (1, 'b'), (3, 'c'), (2, 'd'), (3, 'e'), (1, 'f')]
output: [(1, 'b'), (1, 'f'), (2, 'd'), (3, 'a'), (3, 'c'), (3, 'e')]

== radix sort (LSD), 3-digit numbers ==
input: [329, 457, 657, 839, 436, 720, 355]
digit weight   1: [720, 355, 436, 457, 657, 329, 839]
digit weight  10: [720, 329, 436, 839, 355, 457, 657]
digit weight 100: [329, 355, 436, 457, 657, 720, 839]
final: [329, 355, 436, 457, 657, 720, 839]

== radix needs a STABLE digit sort ==
unstable digit sort gives: [355, 329, 457, 436, 657, 720, 839] | sorted? False

== bucket sort on uniform data ==
input : [0.78, 0.17, 0.39, 0.26, 0.72, 0.94, 0.21, 0.12, 0.23, 0.68]
  bucket 0: []
  bucket 1: [0.17, 0.12]
  bucket 2: [0.26, 0.21, 0.23]
  bucket 3: [0.39]
  bucket 4: []
  bucket 5: []
  bucket 6: [0.68]
  bucket 7: [0.78, 0.72]
  bucket 8: []
  bucket 9: [0.94]
output: [0.12, 0.17, 0.21, 0.23, 0.26, 0.39, 0.68, 0.72, 0.78, 0.94]

== bucket sort: uniform versus clustered input ==
uniform  : sum(len^2) =    1974  largest bucket = 5
clustered: sum(len^2) =  179320  largest bucket = 419
```

*Implementation notes.* Counting sort prints the frequency array $[2,0,2,3,0,1]$ and the prefix sums $[2,2,4,7,7,8]$: for example key $3$ owns the slots $4,5,6$ (the slots below the prefix sum $7$ and above $4$). The right-to-left output pass keeps $(3,\text{a}),(3,\text{c}),(3,\text{e})$ in order, so the sort is **stable**. Radix sort applies this stable pass to the ones, tens and hundreds digits and returns $[329,355,436,457,657,720,839]$; replacing the digit sort by an order-reversing one (`bad_digit_sort`, which reverses the order of ties) leaves the array unsorted, showing why stability is required. Bucket sort puts the ten keys into ten buckets (three of them hold two or more keys) and each tiny bucket is sorted by Python's `sorted` (insertion sort in the textbook version). The final experiment contrasts the cost $\sum n_i^2$ for $1000$ uniform keys ($1974$, largest bucket $5$) with $1000$ clustered keys ($179320$, largest bucket $419$): the speed of bucket sort depends entirely on the distribution assumption.

### 5.5 Linear and binary search, minimum and maximum, Quickselect, median of medians

```python
import math, random

def linear_search(a, x):
    for i, v in enumerate(a):
        if v == x:
            return i
    return -1

def binary_search(a, x, trace=False):
    """a must be sorted. Invariant: x, if present, is in a[lo..hi]."""
    lo, hi, steps = 0, len(a) - 1, 0
    while lo <= hi:
        steps += 1
        mid = (lo + hi) // 2
        if trace: print(f"  lo={lo} hi={hi} mid={mid} a[mid]={a[mid]}")
        if a[mid] == x:
            return mid, steps
        if a[mid] < x:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1, steps

print("== binary search trace ==")
s = [3, 9, 10, 27, 38, 43, 82, 90, 95]
print("array:", s)
print("search 82 ->", binary_search(s, 82, trace=True))
print("search 11 ->", binary_search(s, 11, trace=True))

print("\n== precondition: sorted input ==")
u = [38, 27, 43, 3, 9, 82, 10]
print("array:", u)
print("binary search for 27 ->", binary_search(u, 27)[0],
      "(wrong: 27 is present)")
print("linear search for 27 ->", linear_search(u, 27))

print("\n== steps: worst case is floor(log2 n) + 1 ==")
for n in (10, 1000, 10**6):
    a = list(range(n))
    worst = max(binary_search(a, v)[1] for v in
                random.sample(range(-1, n + 1), min(n, 2000)))
    print(f"n={n:8d}: floor(log2 n)+1 = {int(math.log2(n)) + 1:2d},"
          f" max steps seen = {worst}")

print("\n== min and max together: 3n/2 comparisons ==")
def min_max(a):
    c = 0
    n = len(a)
    if n % 2:
        lo = hi = a[0]; i = 1
    else:
        c += 1
        lo, hi = (a[0], a[1]) if a[0] < a[1] else (a[1], a[0]); i = 2
    while i + 1 < n:
        c += 1
        x, y = (a[i], a[i + 1]) if a[i] < a[i + 1] else (a[i + 1], a[i])
        c += 2
        lo = min(lo, x); hi = max(hi, y)
        i += 2
    return lo, hi, c
for n in (10, 11, 1000):
    a = random.sample(range(10 * n), n)
    lo, hi, c = min_max(a)
    assert (lo, hi) == (min(a), max(a))
    print(f"n={n:5d}: comparisons={c:5d}  ceil(3n/2)-2={math.ceil(3*n/2)-2}"
          f"  naive 2n-2={2*n-2}")

def quickselect(a, k, cnt, randomised=True):
    """k-th smallest (k=1 is the minimum). Works on a copy."""
    a = a[:]
    lo, hi = 0, len(a) - 1
    while True:
        if lo == hi:
            return a[lo]
        if randomised:
            r = random.randint(lo, hi); a[r], a[hi] = a[hi], a[r]
        pivot, i = a[hi], lo - 1
        for j in range(lo, hi):
            cnt[0] += 1
            if a[j] <= pivot:
                i += 1; a[i], a[j] = a[j], a[i]
        a[i + 1], a[hi] = a[hi], a[i + 1]
        p = i + 1
        if k - 1 == p:
            return a[p]
        if k - 1 < p:
            hi = p - 1
        else:
            lo = p + 1

print("\n== quickselect ==")
random.seed(3)
a = random.sample(range(1, 100), 15)
print("array :", a)
srt = sorted(a)
for k in (1, 8, 15):
    c = [0]
    v = quickselect(a, k, c)
    assert v == srt[k - 1]
    print(f"k={k:2d}: value {v:2d}  (sorted[{k-1}]={srt[k-1]})")

print("\n== expected O(n) versus worst-case O(n^2) ==")
print(f"{'n':>6} {'random pivot':>13} {'last pivot, sorted':>19}"
      f" {'n(n-1)/2':>9}")
for n in (200, 800, 3200):
    random.seed(n)
    data = random.sample(range(10 * n), n)
    tot = 0
    for _ in range(20):
        c = [0]; quickselect(data, n // 2, c); tot += c[0]
    c2 = [0]
    quickselect(list(range(n)), n // 2, c2, randomised=False)
    print(f"{n:6d} {tot / 20:13.0f} {c2[0]:19d} {n*(n-1)//2:9d}")

def mom_select(a, k, cnt):
    """Median of medians (groups of 5): worst-case O(n). k is 1-based."""
    if len(a) <= 5:
        cnt[0] += len(a) * (len(a) - 1) // 2
        return sorted(a)[k - 1]
    groups = [a[i:i + 5] for i in range(0, len(a), 5)]
    meds = []
    for g in groups:
        cnt[0] += len(g) * (len(g) - 1) // 2     # sort <= 5 items
        meds.append(sorted(g)[(len(g) - 1) // 2])
    pivot = mom_select(meds, (len(meds) + 1) // 2, cnt)
    cnt[0] += len(a)
    lows = [x for x in a if x < pivot]
    eq = [x for x in a if x == pivot]
    highs = [x for x in a if x > pivot]
    if k <= len(lows):
        return mom_select(lows, k, cnt)
    if k <= len(lows) + len(eq):
        return pivot
    return mom_select(highs, k - len(lows) - len(eq), cnt)

print("\n== median of medians (supplementary) ==")
print(f"{'n':>6} {'comparisons':>12} {'per element':>12}")
for n in (1000, 8000, 64000):
    random.seed(n)
    data = random.sample(range(10 * n), n)
    c = [0]
    v = mom_select(data, n // 2, c)
    assert v == sorted(data)[n // 2 - 1]
    print(f"{n:6d} {c[0]:12d} {c[0] / n:12.1f}")
```

Output:

```text
== binary search trace ==
array: [3, 9, 10, 27, 38, 43, 82, 90, 95]
  lo=0 hi=8 mid=4 a[mid]=38
  lo=5 hi=8 mid=6 a[mid]=82
search 82 -> (6, 2)
  lo=0 hi=8 mid=4 a[mid]=38
  lo=0 hi=3 mid=1 a[mid]=9
  lo=2 hi=3 mid=2 a[mid]=10
  lo=3 hi=3 mid=3 a[mid]=27
search 11 -> (-1, 4)

== precondition: sorted input ==
array: [38, 27, 43, 3, 9, 82, 10]
binary search for 27 -> -1 (wrong: 27 is present)
linear search for 27 -> 1

== steps: worst case is floor(log2 n) + 1 ==
n=      10: floor(log2 n)+1 =  4, max steps seen = 4
n=    1000: floor(log2 n)+1 = 10, max steps seen = 10
n= 1000000: floor(log2 n)+1 = 20, max steps seen = 20

== min and max together: 3n/2 comparisons ==
n=   10: comparisons=   13  ceil(3n/2)-2=13  naive 2n-2=18
n=   11: comparisons=   15  ceil(3n/2)-2=15  naive 2n-2=20
n= 1000: comparisons= 1498  ceil(3n/2)-2=1498  naive 2n-2=1998

== quickselect ==
array : [31, 76, 70, 17, 48, 78, 61, 81, 75, 9, 2, 34, 71, 30, 25]
k= 1: value  2  (sorted[0]=2)
k= 8: value 48  (sorted[7]=48)
k=15: value 81  (sorted[14]=81)

== expected O(n) versus worst-case O(n^2) ==
     n  random pivot  last pivot, sorted  n(n-1)/2
   200           658               15049     19900
   800          2158              240199    319600
  3200         11415             3840799   5118400

== median of medians (supplementary) ==
     n  comparisons  per element
  1000         8606          8.6
  8000        68938          8.6
 64000       622323          9.7
```

*Implementation notes.* Binary search for $82$ in the 9-element array takes $2$ probes; the unsuccessful search for $11$ takes $4$ probes, the bound $\lfloor\log_29\rfloor+1=4$. On an **unsorted** array binary search for $27$ returns $-1$ although $27$ is present at index $1$, while linear search finds it: the sortedness precondition is essential. The observed maximum number of probes equals $\lfloor\log_2n\rfloor+1$ ($4,10,20$ for $n=10,10^3,10^6$). The simultaneous min-max uses $13,15,1498$ comparisons, exactly $\lceil3n/2\rceil-2$ and well below $2n-2$. Quickselect returns the correct order statistics (the minimum, the 8th and the 15th smallest of the 15 values). The experiment contrasts a random pivot (average of 20 runs: $658$, $2158$, $11415$ comparisons, about $3n$) with the last-element pivot on sorted input ($15049$, $240199$, $3840799$, growing about $16$ times when $n$ grows $4$ times: quadratic). The median-of-medians version is also linear (about $9$ comparisons per element with this counting convention, which charges $\binom m2$ comparisons for sorting a group of $m\le5$ elements), but the constant is much larger than for random Quickselect.

### 5.6 The comparison lower bound, checked by brute force

```python
import itertools, math

def merge_sort_count(a):
    """Return (sorted list, number of key comparisons)."""
    if len(a) <= 1:
        return a, 0
    mid = len(a) // 2
    L, cl = merge_sort_count(a[:mid])
    R, cr = merge_sort_count(a[mid:])
    out, i, j, c = [], 0, 0, 0
    while i < len(L) and j < len(R):
        c += 1
        if L[i] <= R[j]:
            out.append(L[i]); i += 1
        else:
            out.append(R[j]); j += 1
    out += L[i:] + R[j:]
    return out, cl + cr + c

print("== comparison lower bound: ceil(log2 n!) ==")
print(f"{'n':>3} {'n!':>8} {'ceil(log2 n!)':>14}"
      f" {'merge sort worst':>17} {'merge sort best':>16}")
for n in range(1, 9):
    counts = [merge_sort_count(list(p))[1]
              for p in itertools.permutations(range(n))]
    lb = math.ceil(math.log2(math.factorial(n)))
    print(f"{n:3d} {math.factorial(n):8d} {lb:14d}"
          f" {max(counts):17d} {min(counts):16d}")

print("\n== growth of the bound ==")
print(f"{'n':>9} {'log2(n!)':>14} {'n log2 n':>14} {'ratio':>6}")
for e in (3, 6, 9):
    n = 10 ** e
    lg = math.lgamma(n + 1) / math.log(2)
    nl = n * math.log2(n)
    print(f"{n:9d} {lg:14.0f} {nl:14.0f} {lg / nl:6.3f}")
```

Output:

```text
== comparison lower bound: ceil(log2 n!) ==
  n       n!  ceil(log2 n!)  merge sort worst  merge sort best
  1        1              0                 0                0
  2        2              1                 1                1
  3        6              3                 3                2
  4       24              5                 5                4
  5      120              7                 8                5
  6      720             10                11                7
  7     5040             13                14                9
  8    40320             16                17               12

== growth of the bound ==
        n       log2(n!)       n log2 n  ratio
     1000           8529           9966  0.856
  1000000       18488885       19931569  0.928
1000000000    28454657829    29897352854  0.952
```

*Implementation notes.* The first table enumerates **all** $n!$ input permutations ($n\le8$) and records the minimum and maximum number of comparisons that merge sort uses. The worst case never falls below $\lceil\log_2n!\rceil$ (it equals it for $n\le4$, and is one more for $n=5,\dots,8$), as the decision-tree argument demands; the worst-case counts $0,1,3,5,8,11,14,17$ equal the formula $n\lceil\log_2n\rceil-2^{\lceil\log_2n\rceil}+1$ of Section 4.4. The second table shows $\log_2n!/(n\log_2n)\to1$ slowly ($0.856$, $0.928$, $0.952$), consistent with Stirling's $\log_2n!=n\log_2n-1.44\,n+O(\log n)$.

## 6. Worked Examples

### Example 1: Quick sort, full recursion trace

**Problem.** Sort $A=[2,8,7,1,3,5,6,4]$ with quick sort (Lomuto partition, last element as pivot) and count the comparisons. **Given:** the array. **Required:** the partition at every level, the final order, the number of key comparisons. **Concept:** partition invariant (Section 4.1); a partition of a range of $m$ elements makes $m-1$ comparisons.

**Solution.**

1. $A[0..7]$, pivot $4$. Scanning $j=0..6$: the elements $2,1,3$ are $\le4$ and are collected at the front (swaps at $j=3$: $8\leftrightarrow1$, and at $j=4$: $7\leftrightarrow3$). The pivot is swapped into index $3$: $[2,1,3,\mathbf4,7,5,6,8]$. Comparisons: $7$.
2. Left part $A[0..2]=[2,1,3]$, pivot $3$: both $2$ and $1$ are $\le3$, the pivot stays at index $2$. Comparisons: $2$. Then $A[0..1]=[2,1]$, pivot $1$: $2>1$, so the pivot is swapped to index $0$: $[1,2]$. Comparisons: $1$. The remaining one-element parts need no work.
3. Right part $A[4..7]=[7,5,6,8]$, pivot $8$: all smaller, the pivot stays at index $7$. Comparisons: $3$. Then $A[4..6]=[7,5,6]$, pivot $6$: only $5\le6$, giving $[5,6,7]$ with the pivot at index $5$. Comparisons: $2$.
4. Result $[1,2,3,4,5,6,7,8]$. Total comparisons $7+2+1+3+2=15$.

**Interpretation.** Five partitions were enough; every pivot ($4,3,1,8,6$) was fixed in its final place when it was used, and the remaining elements ($2,7,5$) were fixed as one-element parts. The part sizes produced were $(3,4)$, $(2,0)$, $(0,1)$, $(3,0)$ and $(1,1)$: fairly lopsided in places, yet the total of $15$ is below the worst case $n(n-1)/2=28$ for $n=8$. (The program output of Section 5.1 shows the first partition step by step.)

### Example 2: Quick sort's worst case and the effect of a random pivot

**Problem.** How many comparisons does quick sort with the last element as pivot need for the already sorted array $[1,2,3,4,5]$? **Solution.** Each pivot is the maximum of its range, so the partition produces parts of sizes $m-1$ and $0$:

| Range | Pivot | Comparisons | Parts |
|---|---|---|---|
| $[1,2,3,4,5]$ | 5 | 4 | $[1,2,3,4]$ and $[\ ]$ |
| $[1,2,3,4]$ | 4 | 3 | $[1,2,3]$ and $[\ ]$ |
| $[1,2,3]$ | 3 | 2 | $[1,2]$ and $[\ ]$ |
| $[1,2]$ | 2 | 1 | $[1]$ and $[\ ]$ |

Total $4+3+2+1=10=n(n-1)/2$ and the recursion depth is $n-1=4$ (levels of partitioning), the quadratic worst case. **Fix.** Choosing the pivot at random makes the split sizes independent of the input order: Section 5.1 measures $765$ comparisons for $n=100$ instead of $4950$. *Interpretation:* sorted input is the *most* common real-world input, so a fixed end-of-array pivot is a poor default.

### Example 3: Merge sort, split and merge with comparison count

**Problem.** Sort $[38,27,43,3,9,82,10]$ with merge sort and count comparisons. **Solution.**

1. *Divide:* $[38,27,43]$ and $[3,9,82,10]$; further $[38]$, $[27,43]$ and $[3,9]$, $[82,10]$.
2. *Merge (bottom-up):*
   - $[27]+[43]\to[27,43]$ (1 comparison).
   - $[38]+[27,43]\to[27,38,43]$ (2 comparisons: $38$ vs $27$, $38$ vs $43$).
   - $[3]+[9]\to[3,9]$ (1 comparison).
   - $[82]+[10]\to[10,82]$ (1 comparison).
   - $[3,9]+[10,82]\to[3,9,10,82]$ (2 comparisons: $3$ vs $10$, $9$ vs $10$; the rest of the right list is copied).
   - $[27,38,43]+[3,9,10,82]\to[3,9,10,27,38,43,82]$ (6 comparisons: $27$ vs $3$, vs $9$, vs $10$, then $27$ vs $82$, $38$ vs $82$, $43$ vs $82$).
3. Total $1+2+1+1+2+6=13$ comparisons, matching the program.

**Interpretation.** The depth of the recursion is $3$ for $7$ elements and each level performs at most $n-1=6$ comparisons, an upper bound of about $n\lceil\log_2n\rceil=21$; the actual $13$ reflects partly one-sided merges. The formula $W(7)=14$ of Section 4.4 is the worst case over all inputs of size $7$.

### Example 4: Heap sort: build-heap and the first extractions

**Problem.** Build a max-heap from $[4,1,3,2,16,9,10,14,8,7]$ and perform the first extraction. **Given:** $n=10$, internal nodes are indices $4,3,2,1,0$ ($\lfloor n/2\rfloor-1=4$). **Solution.** Heapify from index $4$ down to $0$:

| Step | Node (value) | Children | Action | Array |
|---|---|---|---|---|
| start | | | | $[4,1,3,2,16,9,10,14,8,7]$ |
| heapify(4) | $16$ | $7$ | $16\ge7$, no change | $[4,1,3,2,16,9,10,14,8,7]$ |
| heapify(3) | $2$ | $14,8$ | swap with $14$ | $[4,1,3,14,16,9,10,2,8,7]$ |
| heapify(2) | $3$ | $9,10$ | swap with $10$ | $[4,1,10,14,16,9,3,2,8,7]$ |
| heapify(1) | $1$ | $14,16$ | swap with $16$, then with $7$ | $[4,16,10,14,7,9,3,2,8,1]$ |
| heapify(0) | $4$ | $16,10$ | swap with $16$, then $14$, then $8$ | $[16,14,10,8,7,9,3,2,4,1]$ |

*First extraction.* Swap the root $16$ with the last element $1$: $[1,14,10,8,7,9,3,2,4\mid\mathbf{16}]$. Heapify the root: $1$ sinks below $14$ (children $14,10$), then below $8$ (children $8,7$), then below $4$ (child $4$): $[14,8,10,4,7,9,3,2,1\mid16]$. The program prints exactly this array. Repeating nine more times produces the sorted array $[1,2,3,4,7,8,9,10,14,16]$.

**Interpretation.** Five heapify calls built the heap, and none had to move a node more than two levels, which illustrates why build-heap is linear. Each extraction costs one root-to-leaf path.

### Example 5: Counting sort, output construction

**Problem.** Sort $A=[2,5,3,0,2,3,0,3]$ (keys in $0..5$, $k=5$) with counting sort and show where each element goes. **Solution.** Frequencies $count=[2,0,2,3,0,1]$ (keys $0,1,2,3,4,5$). Prefix sums $count=[2,2,4,7,7,8]$: for example, there are $4$ keys $\le2$, so the keys equal to $2$ end in slots $2$ and $3$. Scan right to left:

| Input element | Counter after decrement | Output slot |
|---|---|---|
| $A[7]=3$ | $count[3]=6$ | $6$ |
| $A[6]=0$ | $count[0]=1$ | $1$ |
| $A[5]=3$ | $count[3]=5$ | $5$ |
| $A[4]=2$ | $count[2]=3$ | $3$ |
| $A[3]=0$ | $count[0]=0$ | $0$ |
| $A[2]=3$ | $count[3]=4$ | $4$ |
| $A[1]=5$ | $count[5]=7$ | $7$ |
| $A[0]=2$ | $count[2]=2$ | $2$ |

Output $[0,0,2,2,3,3,3,5]$. **Interpretation.** The last $3$ in the input ($A[7]$) goes to the highest slot of the $3$-block and the first $3$ ($A[2]$) to the lowest, so equal keys keep their order: stability. Time $\Theta(n+k)=\Theta(8+6)$.

### Example 6: Radix sort on three-digit numbers

**Problem.** Sort $[329,457,657,839,436,720,355]$ by LSD radix sort (base 10). **Solution.** Three stable passes:

| Pass (digit) | Result |
|---|---|
| ones | $[720,355,436,457,657,329,839]$ |
| tens | $[720,329,436,839,355,457,657]$ |
| hundreds | $[329,355,436,457,657,720,839]$ |

In the tens pass the keys $720$ and $329$ are ordered by their tens digits ($2<2$ is a tie, so the ones-pass order is kept: $720$ stays before $329$; in the same way $436$ precedes $839$). In the hundreds pass keys with equal hundreds digits would keep the order produced by the tens pass. **Interpretation.** After each pass the array is sorted on the lowest digits (Section 4.7); $d=3$ passes, $\Theta(d(n+b))=\Theta(3\,(7+10))$ operations. With an unstable digit sort the final array is wrong (Section 5.4).

### Example 7: Quickselect, the 3rd smallest element

**Problem.** Find the 3rd smallest of $[7,10,4,3,20,15]$. **Solution.** Rank $i=3$.

1. Partition around $15$: $[7,10,4,3,\mathbf{15},20]$; the pivot is at index $4$, rank $5$. Since $3<5$, continue in the left part $[7,10,4,3]$ only; $20$ is never looked at again.
2. Partition $[7,10,4,3]$ around $3$: nothing is smaller, so the pivot goes to the front: $[\mathbf3,10,4,7]$, rank $1$. Since $3>1$, continue on the right of the pivot, looking for the $3-1=2$nd smallest of $[10,4,7]$.
3. Partition $[10,4,7]$ around $7$: only $4$ is smaller: $[4,\mathbf7,10]$; the pivot has rank $2$, equal to the required rank. Answer $7$.

Check: sorted array $[3,4,7,10,15,20]$, third element $7$. **Interpretation.** Only three partitions on shrinking ranges ($6$, $4$, $3$ elements) were needed, against fully sorting the array.

### Example 8: A decision tree for sorting three elements

**Problem.** Show that three elements can be sorted with at most $3$ comparisons and that $3$ is necessary. **Solution.** There are $3!=6$ outcomes, and $\lceil\log_23!\rceil=\lceil2.58\rceil=3$, so $3$ comparisons are necessary. The tree below uses at most $3$:

- Compare $a:b$. If $a\le b$, compare $b:c$: if $b\le c$ the order is $a,b,c$ (2 comparisons); otherwise compare $a:c$, giving $a,c,b$ (if $a\le c$) or $c,a,b$.
- If $a>b$, compare $a:c$: if $a\le c$ the order is $b,a,c$ (2 comparisons); otherwise compare $b:c$, giving $b,c,a$ (if $b\le c$) or $c,b,a$.

All six orders appear as leaves, and no path has more than $3$ comparisons. **Interpretation.** The lower bound and an algorithm meet at $3$, so $3$ is exactly the worst-case number of comparisons needed for three keys.

## 7. Comparative Analysis

**Sorting algorithms.**

| Algorithm | Best | Average | Worst | Extra space | Stable | In place |
|---|---|---|---|---|---|---|
| Quick sort (last pivot) | $\Theta(n\log n)$ | $\Theta(n\log n)$ | $\Theta(n^2)$ | $O(\log n)$ stack | no | yes |
| Randomized quick sort | $\Theta(n\log n)$ | $\Theta(n\log n)$ | $\Theta(n^2)$, very unlikely | $O(\log n)$ expected stack | no | yes |
| Merge sort | $\Theta(n\log n)$ | $\Theta(n\log n)$ | $\Theta(n\log n)$ | $\Theta(n)$ | yes | no |
| Heap sort | $\Theta(n\log n)$ | $\Theta(n\log n)$ | $\Theta(n\log n)$ | $O(1)$ | no | yes |
| Counting sort | $\Theta(n+k)$ | $\Theta(n+k)$ | $\Theta(n+k)$ | $\Theta(n+k)$ | yes | no |
| Radix sort (LSD) | $\Theta(d(n+b))$ | $\Theta(d(n+b))$ | $\Theta(d(n+b))$ | $\Theta(n+b)$ | yes | no |
| Bucket sort | $\Theta(n)$ | expected $\Theta(n)$ | $\Theta(n^2)$ | $\Theta(n)$ | yes (stable bucket sort) | no |
| *(Insertion sort, supplementary)* | $\Theta(n)$ | $\Theta(n^2)$ | $\Theta(n^2)$ | $O(1)$ | yes | yes |

**Quick sort versus merge sort versus heap sort.**

| Aspect | Quick sort | Merge sort | Heap sort |
|---|---|---|---|
| Core idea | partition around a pivot | split, then merge sorted halves | keep the maximum at the root |
| Worst-case time | $\Theta(n^2)$ | $\Theta(n\log n)$ | $\Theta(n\log n)$ |
| Typical speed in memory | fastest (cache friendly, small constant) | slower (copying) | slowest (jumps across the array) |
| Memory | in place | $\Theta(n)$ buffer | in place |
| Stability | not stable | stable | not stable |
| Sequential-access data (lists, files) | poor | excellent | poor |
| Use when | average speed matters and memory is tight | stability or guaranteed time or external data | guaranteed time and no extra memory |

**Searching and selection.**

| Task | Method | Time | Requirement |
|---|---|---|---|
| Find a key | linear search | $\Theta(n)$ | none |
| Find a key | binary search | $\Theta(\log n)$ | sorted array, random access |
| Minimum or maximum | scan | $n-1$ comparisons | none |
| Minimum and maximum | pairwise scan | $\lceil3n/2\rceil-2$ | none |
| $i$-th smallest, once | Quickselect | expected $\Theta(n)$, worst $\Theta(n^2)$ | in-memory array |
| $i$-th smallest, guaranteed | median of medians *(supplementary)* | worst $\Theta(n)$ | large constant |
| Many different order statistics | sort once, then index | $\Theta(n\log n)+O(1)$ each | pays off when queries $\gtrsim\log n$ |

**Which sort should I use?**

| Situation | Choice | Reason |
|---|---|---|
| general data, speed matters | (randomized) quick sort or a library hybrid | fastest on average |
| records with several sort keys, order of ties must be kept | merge sort (stable) | stability |
| hard real-time bound, no extra memory | heap sort | $O(n\log n)$ worst case, $O(1)$ space |
| small integers (marks, ages) | counting sort | $\Theta(n+k)$ |
| fixed-width integers, IP addresses, fixed-length strings | radix sort | $\Theta(d(n+b))$ |
| uniform real numbers in a known range | bucket sort | expected linear |
| data larger than memory | external merge sort | sequential passes |
| only the median or top-$k$ is needed | Quickselect or a heap of size $k$ | avoids the full sort |

**Commonly confused pairs.** *Merge sort vs quick sort:* merge sort does the work in the *combine* step (merging), quick sort in the *divide* step (partitioning); that is why merge sort needs a buffer and quick sort does not. *Stable vs in place:* unrelated properties (merge sort is stable but not in place, heap sort is in place but not stable). *Counting sort vs radix sort:* counting sort sorts by one small-range key; radix sort calls it once per digit to handle wide keys. *Quick sort vs Quickselect:* both partition, but Quickselect follows only one side and so runs in expected linear time.

## 8. Real-World Applications and Case Studies

**Library sorting routines.** Real implementations are usually hybrids that combine the algorithms of this topic (the exact choice varies by language, version and element type, so the following is typical rather than guaranteed). Python's `list.sort` and `sorted` use **Timsort**, a stable merge sort that exploits already sorted runs and uses insertion sort on short runs. C++ `std::sort` is usually **introsort**: quick sort that switches to heap sort when recursion becomes too deep (restoring the $O(n\log n)$ worst case) and to insertion sort for small parts, while `std::stable_sort` is a merge sort. Java sorts primitive arrays with a dual-pivot quick sort and object arrays with Timsort (stability matters for objects). The design lesson: use the algorithm that is fastest on average, protect against the worst case, and use a stable method where ties carry meaning.

**Stable multi-key sorting.** To order a table by *department*, then by *salary* within each department, sort by salary first and then stably by department; this is LSD radix sort with attributes as "digits". It only works because the second sort is stable.

**External sorting.** A file larger than memory is cut into runs that fit, each run is sorted in memory (with quick sort or heap sort), and the runs are merged $k$ at a time with a heap of size $k$: merge sort's sequential access pattern is the reason it dominates here. Database engines use the same idea for sort-merge joins and `ORDER BY`.

**Priority queues.** The heap is the standard implementation of a priority queue: operating-system schedulers pick the highest-priority ready task, event-driven simulators pop the earliest event, and Dijkstra's and Prim's algorithms (Topic 5) repeatedly extract the minimum. Each operation costs $O(\log n)$, and building a queue from $n$ items costs $O(n)$.

**Radix and counting sort in practice.** Sorting millions of fixed-width integer keys (IPv4 addresses, timestamps, database row ids) is faster with radix sort than with comparison sorts, and GPUs use radix sort because the digit passes parallelise well. Counting sort sorts students by exam mark (a small range $0..100$) in $\Theta(n+101)$ and builds histograms and cumulative distributions in image processing.

**Binary search beyond arrays.** Database indexes (B-trees) apply the same halving idea at every node; `git bisect` binary-searches the commit history for the commit that introduced a bug in $O(\log n)$ builds; the same technique finds a threshold in any monotone predicate (the smallest value of a parameter that makes a test pass).

**Order statistics.** The **median** is the robust summary of skewed data such as house prices or response times (the mean is dragged up by outliers); percentiles ($p50$, $p95$, $p99$ latency) are order statistics computed with Quickselect or streaming approximations; median filtering removes noise from images and signals; and the median is the best split point when building a balanced k-d tree. **Complete scenario.** A service must report the $99$th percentile response time of $10^7$ logged requests: sorting costs about $10^7\log_2 10^7\approx2.3\times10^8$ comparisons, whereas Quickselect needs roughly $3$ to $4$ times $10^7$ (Section 5.5 measured about $3n$), a saving of about a factor of seven.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** "Quick sort is $O(n\log n)$." That is its *average* (or expected, with a random pivot) running time. The worst case is $\Theta(n^2)$, reached by sorted input with a fixed end pivot. Always say which case you mean; randomization changes *which input* is bad into *which random choices* are bad, it does not remove the worst case.

> **Watch Out:** "No sorting algorithm can beat $n\log n$." The bound $\Omega(n\log n)$ holds only for **comparison** sorts. Counting sort ($\Theta(n+k)$), radix sort and bucket sort run in linear time because they use key values directly, under assumptions on the keys.

> **Watch Out:** Running the counting-sort output pass **left to right**. The sort still produces a sorted array, but it is no longer stable, and radix sort built on it then fails. The pass must run right to left (or the counters must be built to fill slots from the start of each block).

> **Watch Out:** "Build-heap is $O(n\log n)$ because there are $n$ heapify calls of $O(\log n)$." This bound is correct but not tight. Heapify at a node of height $h$ costs $O(h)$, and most nodes have a small height, giving $\sum_hn/2^h\cdot h=O(n)$. Also, build-heap must go **bottom-up** from index $\lfloor n/2\rfloor-1$ to the root: starting from the root violates the precondition that both subtrees are heaps.

> **Watch Out:** Binary search on data that is not sorted, or on a linked list. The algorithm silently returns a wrong answer (Section 5.5) or loses its $O(\log n)$ cost. Other classic slips: computing $mid=(lo+hi)/2$ with fixed-width integers (overflow, use $lo+(hi-lo)/2$), updating $lo\leftarrow mid$ instead of $mid+1$ (infinite loop), and forgetting that with duplicates the algorithm returns *some* occurrence, not the first one.

> **Watch Out:** Claiming merge sort is in place, or using $<$ instead of $\le$ in the merge test. Merge sort needs $\Theta(n)$ auxiliary space; and with $<$, equal elements are taken from the right half first, which destroys stability.

> **Watch Out:** Recursing into *both* sides in Quickselect, which turns it into quick sort, and quoting its time as $O(n)$ without the word "expected". Quickselect is $\Theta(n)$ in expectation and $\Theta(n^2)$ in the worst case; only the median-of-medians variant is worst-case linear.

> **Watch Out:** Off-by-one errors in `partition` (returning $i$ instead of $i+1$, or looping up to $hi$ instead of $hi-1$), and assuming bucket sort is linear for any data: its $\Theta(n)$ bound relies on a roughly uniform distribution.

## 10. Exam-Oriented Solved Problems

**Q1 (definitions).** Define *stable* and *in-place* sorting and classify merge sort, quick sort and heap sort. *Answer.* A sort is **stable** if records with equal keys keep their input order in the output; it is **in place** if it uses only $O(1)$ extra memory (beyond the input, usually ignoring the recursion stack). Merge sort: stable, not in place ($\Theta(n)$ buffer). Quick sort: in place, not stable. Heap sort: in place, not stable.

**Q2 (quick sort recurrence).** Write and solve the recurrence for quick sort when every pivot is the smallest element. *Solution.* The partition costs $\Theta(n)$ and leaves parts of sizes $0$ and $n-1$: $T(n)=T(n-1)+\Theta(n)$. Unrolling, $T(n)=\Theta(n)+\Theta(n-1)+\dots+\Theta(1)=\Theta(n^2)$; with exact counts $T(n)=n(n-1)/2$ comparisons.

**Q3 (merge sort).** Derive the running time of merge sort. *Solution.* Dividing takes $O(1)$, the two recursive calls take $2T(n/2)$ and merging $\Theta(n)$: $T(n)=2T(n/2)+\Theta(n)$. By the Master theorem ($a=2$, $b=2$, $n^{\log_22}=n$, $f(n)=\Theta(n)$, case 2) $T(n)=\Theta(n\log n)$. Equivalently the recursion tree has $\log_2n+1$ levels with total cost $cn$ per level.

**Q4 (heap construction).** Build a max-heap from $[5,3,8,1,9,2]$. *Solution.* $n=6$; internal nodes $i=2,1,0$. heapify(2): $8$ vs child $2$: no change. heapify(1): $3$ with children $1,9$: swap with $9$: $[5,9,8,1,3,2]$. heapify(0): $5$ with children $9,8$: swap with $9$: $[9,5,8,1,3,2]$, then $5$ with children $1,3$: no change. Result $[9,5,8,1,3,2]$; every parent is at least its children ($9\ge5,8$; $5\ge1,3$; $8\ge2$).

**Q5 (build-heap analysis).** Why is build-heap $O(n)$? *Answer.* At most $\lceil n/2^{h+1}\rceil$ nodes have height $h$ and heapify at such a node costs $O(h)$, so the cost is $\sum_{h=0}^{\lfloor\log n\rfloor}\frac n{2^h}\,O(h)=O\!\left(n\sum_{h\ge0}\frac h{2^h}\right)=O(2n)=O(n)$, using $\sum_{h\ge0}h/2^h=2$.

**Q6 (counting sort).** Sort $[4,1,3,4,3]$ (keys $0..4$) with counting sort. *Solution.* Frequencies $[0,1,0,2,2]$; prefix sums $[0,1,1,3,5]$. Scan right to left: $A[4]=3$: $count[3]$ becomes $2$, slot $2$; $A[3]=4$: $count[4]$ becomes $4$, slot $4$; $A[2]=3$: $count[3]$ becomes $1$, slot $1$; $A[1]=1$: $count[1]$ becomes $0$, slot $0$; $A[0]=4$: $count[4]$ becomes $3$, slot $3$. Output $[1,3,3,4,4]$.

**Q7 (radix sort).** Sort $[170,45,75,90,802,24,2,66]$ with LSD radix sort. *Solution.* Ones digit: $[170,90,802,2,24,45,75,66]$. Tens digit: $[802,2,24,45,66,170,75,90]$. Hundreds digit: $[2,24,45,66,75,90,170,802]$. Each pass is a stable counting sort with $k=9$; $d=3$ passes: $\Theta(3(8+10))$.

**Q8 (lower bound).** Prove that sorting $5$ elements by comparisons needs at least $7$ comparisons in the worst case, and say whether $4$ elements can be sorted with $4$. *Answer.* A decision tree for $5$ elements has at least $5!=120$ leaves, and a binary tree of height $h$ has at most $2^h$ leaves; $2^6=64<120\le128=2^7$, so $h\ge7$. For $4$ elements $4!=24>16=2^4$, so $4$ comparisons are not enough; $\lceil\log_224\rceil=5$.

**Q9 (binary search).** How many comparisons does binary search need on a sorted array of $10^6$ elements, and how would you find the *first* occurrence of a key that appears several times? *Answer.* At most $\lfloor\log_210^6\rfloor+1=20$ probes. For the first occurrence, when $A[mid]=x$ do not stop: record $mid$ as a candidate and continue in the **left** half ($hi\leftarrow mid-1$); the last recorded candidate is the first occurrence. The cost stays $O(\log n)$.

**Q10 (selection versus sorting).** To find the median of $10^6$ numbers, compare sorting with Quickselect. *Answer.* Sorting costs $\Theta(n\log n)\approx n\log_2n\approx2\times10^7$ comparisons. Quickselect with a random pivot needs expected $\le4n=4\times10^6$ (about $3n$ in practice, Section 5.5). Its expected time is linear but its worst case is $\Theta(n^2)$; the median-of-medians rule guarantees $\Theta(n)$ at a larger constant.

**Q11 (proof).** Show that any algorithm that finds the minimum of $n$ distinct numbers by comparisons needs $n-1$ comparisons. *Proof.* Every element other than the minimum must lose at least one comparison, otherwise the algorithm has no evidence that it is not the minimum. Each comparison has exactly one loser, so at least $n-1$ comparisons are needed. $\square$

**Q12 (choice).** A company must sort $10^7$ customer records by *last name* and keep the earlier *city* ordering for equal names. Which algorithm? *Answer.* A **stable** sort: merge sort (or Timsort); quick sort and heap sort do not keep the order of equal keys.

## 11. Independent Practice Questions

1. Trace quick sort (Lomuto partition, last element as pivot) on $[9,4,7,3,10,5,1,8]$, showing the array after every partition, and count the comparisons. Then explain, with a recurrence, which input orders of $n$ distinct keys make this version take $\Theta(n^2)$ time, and how choosing the pivot at random changes the guarantee.
2. Show the complete split and merge steps of merge sort on $[14,3,27,10,35,1,19,8]$ and count the comparisons made by each merge. Prove that the merge procedure is correct using a loop invariant, and explain exactly which line of the procedure would have to change to make it unstable.
3. Build a max-heap from $[3,9,2,1,4,5,15,12]$ using build-heap (show the array after each heapify), perform the first three extractions of heap sort, and prove that build-heap runs in $O(n)$ time by evaluating $\sum_hh/2^h$. Why is heap sort not stable? Give a counterexample with three records.
4. (a) Sort $[3,6,4,1,3,4,1,4]$ (keys $0..6$) with counting sort, showing the frequency array, the prefix sums and the stable right-to-left placement. (b) Sort $[802,24,2,66,170,45,75,90]$ by LSD radix sort in base 10, showing the array after each pass, and explain why replacing each digit pass by an unstable sort can give a wrong answer. (c) State two conditions under which bucket sort is linear in expectation and one input that makes it quadratic.
5. Prove that every comparison-based sorting algorithm needs $\Omega(n\log n)$ comparisons in the worst case using a decision tree. Then (a) find the 4th smallest element of $[12,3,5,7,19,26,4,1]$ with Quickselect (last element as pivot, showing each partition), and (b) explain why Quickselect has expected linear time but worst-case quadratic time, and what median of medians changes.

## 12. Quick Revision Sheet

**Definitions.**

- **Comparison sort:** learns order only by comparing keys; worst case $\ge\lceil\log_2n!\rceil=\Omega(n\log n)$ comparisons.
- **Stable:** equal keys keep input order. **In place:** $O(1)$ extra memory.
- **Partition (Lomuto):** pivot $=A[hi]$; $i$ marks the end of the "$\le$ pivot" prefix; return $i+1$ after swapping the pivot in. Invariant: $A[lo..i]\le x$, $A[i+1..j-1]>x$.
- **Heap (max):** complete binary tree with parent $\ge$ children; 0-based: parent $\lfloor(i-1)/2\rfloor$, children $2i+1,2i+2$; leaves start at index $\lfloor n/2\rfloor$.
- **$i$-th order statistic:** $i$-th smallest; median $=\lceil n/2\rceil$-th.

**Algorithm summary.**

| Algorithm | Key step | Time (best / avg / worst) | Space | Stable |
|---|---|---|---|---|
| Quick sort | partition around pivot, recurse on both sides | $n\log n$ / $n\log n$ / $n^2$ | $O(\log n)$ | no |
| Merge sort | split, sort halves, merge (take left on ties) | $n\log n$ in all cases | $\Theta(n)$ | yes |
| Heap sort | build max-heap, swap root to end, heapify | $n\log n$ in all cases | $O(1)$ | no |
| Counting sort | counts, prefix sums, place right to left | $\Theta(n+k)$ | $\Theta(n+k)$ | yes |
| Radix sort (LSD) | stable sort per digit, lowest digit first | $\Theta(d(n+b))$ | $\Theta(n+b)$ | yes |
| Bucket sort | distribute into $n$ buckets, sort each | $n$ / expected $n$ / $n^2$ | $\Theta(n)$ | yes if stable inner sort |
| Linear search | scan | $1$ / $n$ / $n$ | $O(1)$ | n/a |
| Binary search | halve a sorted range | $1$ / $\log n$ / $\lfloor\log_2n\rfloor+1$ | $O(1)$ | n/a |
| Quickselect | partition, follow one side | $n$ / expected $n$ / $n^2$ | $O(1)$ | n/a |

**Formulas and constants.**

- Quick sort: worst $T(n)=T(n-1)+\Theta(n)=n(n-1)/2$ comparisons; average $C(n)=2(n+1)H_n-4n\approx1.39\,n\log_2n$.
- Merge sort: $T(n)=2T(n/2)+\Theta(n)$; worst comparisons $n\lceil\log_2n\rceil-2^{\lceil\log_2n\rceil}+1$.
- Heap: height $\lfloor\log_2n\rfloor$; build-heap $\Theta(n)$ because $\sum_{h\ge0}h/2^h=2$; heap sort $\Theta(n\log n)$.
- Lower bound: leaves $\ge n!$, so height $\ge\lceil\log_2n!\rceil$; $\log_2n!=n\log_2n-1.44\,n+O(\log n)$.
- Radix with $w$-bit keys and $r$-bit digits: $\Theta\!\left(\frac wr(n+2^r)\right)$; best $r\approx\log_2n$.
- Bucket sort: $E[n_i^2]=2-1/n$, so expected cost $\Theta(n)$.
- Searching: binary search $\le\lfloor\log_2n\rfloor+1$ probes; min $=n-1$ comparisons; min and max $=\lceil3n/2\rceil-2$; Quickselect expected $\le4n$.

**Assumptions and decision rules.**

- Counting sort: integer keys $0..k$ with $k=O(n)$. Radix sort: fixed-width keys and a **stable** digit sort. Bucket sort: roughly uniform keys.
- Binary search: sorted array with random access.
- Need stability $\Rightarrow$ merge sort (or counting/radix). Need worst-case guarantee and no extra memory $\Rightarrow$ heap sort. Need the average-case winner $\Rightarrow$ randomized quick sort.
- Only the $i$-th smallest or the median $\Rightarrow$ Quickselect (expected linear), not a full sort.

**Traps.** Quick sort is $\Theta(n^2)$ worst case; the $n\log n$ lower bound is only for comparison sorts; counting sort must scan right to left; build-heap is $O(n)$ and bottom-up; binary search needs sorted data; use $\le$ in merge for stability; Quickselect is expected, not worst-case, linear.

## 13. Further Reading and Knowledge Connections

**Connections.** Heaps and the array representation of trees come from Topic 1, and the heap reappears as the priority queue of Dijkstra's and Prim's algorithms in Topic 5. Quick sort and merge sort are the standard examples of divide and conquer (Topic 4), and their recurrences are solved with the techniques of Topic 2 (Master theorem, recursion trees). Quickselect and median of medians show how the same partition idea gives a different complexity when only one side is followed. The decision-tree lower bound is the first example of a *lower bound on a problem* rather than an upper bound on an algorithm, preparing the ground for the hardness ideas of NP-completeness (Topic 6). Counting and radix sort anticipate hashing-style "use the key as an address" thinking.

**Established references.**

- Cormen, Leiserson, Rivest, Stein, *Introduction to Algorithms* (CLRS): chapters on heapsort, quicksort, sorting in linear time, and medians and order statistics (the example arrays in this note follow its standard examples).
- Mark Allen Weiss, *Data Structures and Algorithms in C++*, and Aho, Hopcroft and Ullman, *Data Structures and Algorithms* (readings listed in the curriculum): sorting and searching chapters.
- Donald Knuth, *The Art of Computer Programming*, Vol. 3, *Sorting and Searching* (supplementary, definitive reference for comparison counts and lower bounds).
- *(Supplementary, optional advanced):* introsort, Timsort, dual-pivot quick sort, merge insertion (Ford-Johnson) for the fewest comparisons, the BFPRT median-of-medians algorithm (Blum, Floyd, Pratt, Rivest, Tarjan), sorting networks and parallel sorting.
