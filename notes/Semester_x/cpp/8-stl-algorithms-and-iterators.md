# STL Algorithms and Iterators

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** The algorithms of the standard library are a toolbox of named verbs for sequences: *sort* them, *search* them, *copy* them through a filter, *squeeze out* the unwanted ones, *fold* them into a single number. Each verb works on any sequence that can be walked in the way the verb needs, and the iterator is the handle that lets the verb walk. Learning the toolbox means learning three things about every verb: what it promises (its result), what it costs (its complexity) and what it demands (the kind of iterator and ordering it needs). With them, a loop of ten lines becomes one line that says what it means.

**Scope.** This is topic 8 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the nine bullets of "STL Algorithms and Iterators": `sort`, `stable_sort`, `partial_sort`, `nth_element`; `lower_bound`, `upper_bound`, `binary_search`; `find` and `find_if`; `transform`, `copy` and `copy_if`; `remove`, `remove_if` and the erase-remove idiom; `replace`, `unique` and `partition`; `accumulate`, `reduce` and `count_if`; iterator types and adapters; and ranges and views. It builds on topic 6 (iterator categories, function objects, comparators) and topic 7 (the containers on which the algorithms run). Complexity analysis in general is topic 9. All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, libstdc++, x86-64 Linux) and run; library-specific numbers (such as comparison counts of `std::sort`) are labelled as such. Features newer than C++20 (for example `std::ranges::to`) are marked *(supplementary)*, and the parallel execution policies of `<execution>` are only mentioned *(supplementary)*, because libstdc++ needs an external library for them.

---

## 1. Introduction and Overview

**What the topic is about.** The algorithm library in `<algorithm>` and `<numeric>`: sorting and selection, binary search on sorted ranges, linear search, transformation and copying, removal and rearrangement, replacement, de-duplication and partitioning, folding and counting; the iterator adapters (`reverse_iterator`, the insert iterators, stream iterators, `move_iterator`) and iterator utilities; and the C++20 ranges library with its lazy *views*.

**Why it matters.** Choosing the right algorithm turns a $O(n^2)$ hand-written loop into $O(n \log n)$ or $O(n)$ and, equally important, states the intent: `std::partition_point` says "find the boundary of a partitioned sequence" where a raw loop makes the reader reverse-engineer it. Algorithms are also heavily tested: they are well specified, so an exam or an interviewer can ask exactly what they return and what they cost.

**Problem addressed.** Hand-written loops repeat the same mistakes (off-by-one errors, wrong end condition, invalidated iterators). The algorithms are written once, tested and tuned; they work on any container through iterators (topic 6, Section 2.1). C++20 ranges address the remaining pain: verbose `begin()/end()` pairs, eager intermediate containers and mismatched iterator pairs.

**Relevance within the roadmap.** Topic 9 analyses the complexity of these algorithms and the data structures behind them; topic 10 shows why algorithms on contiguous data are fast; the performance and capstone topics build data pipelines (filter, transform, aggregate) from exactly these pieces.

**Prerequisites.** Topic 6 (iterators, categories, invalidation, function objects, strict weak ordering), topic 7 (containers and their iterators), topic 4 (lambdas, concepts, `constexpr`).

**Overview of the components.**

```mermaid
flowchart TD
    A["Algorithms and Iterators"] --> O["Order"]
    A --> S["Search"]
    A --> M["Modify"]
    A --> N["Numeric"]
    A --> I["Iterators and ranges"]
    O --> O1["sort, stable_sort<br/>partial_sort, nth_element"]
    S --> S1["lower_bound, upper_bound<br/>binary_search, find, find_if"]
    M --> M1["transform, copy, copy_if<br/>remove, replace, unique, partition"]
    N --> N1["accumulate, reduce, count_if"]
    I --> I1["adapters: reverse, inserters, streams, move<br/>ranges and views (C++20)"]
```

*Figure 1. Topic hierarchy. The nine bullets form five groups: ordering, searching, modifying, numeric folds, and the iterator machinery (including C++20 ranges) that connects them.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 `sort`, `stable_sort`, `partial_sort` and `nth_element`

**Definition.** **`std::sort(first, last[, comp])`** rearranges a range into non-decreasing order according to a comparator (default `operator<`). **`std::stable_sort`** does the same but keeps equivalent elements in their original relative order. **`std::partial_sort(first, middle, last)`** rearranges so that the first $k = \mathrm{middle} - \mathrm{first}$ positions hold the $k$ smallest elements in sorted order, and the rest are in unspecified order. **`std::nth_element(first, nth, last)`** rearranges so that the element at position `nth` is the one that would be there if the range were fully sorted, with no larger element before it and no smaller element after it, and neither side sorted.

**Intuition.** `sort` is "put everything in order". `stable_sort` is "put in order but do not shuffle ties", as when you sort a spreadsheet by grade and want students of equal grade to stay in alphabetical order. `partial_sort` is "I only need the podium": it sorts just the first $k$. `nth_element` is "I only need the median": it finds the one element that belongs at position $n$ and sorts nothing else.

**Purpose and significance.** Full sorting costs $O(n \log n)$. When less than a full order is needed, partial and selection algorithms are asymptotically cheaper: $O(n \log k)$ for the $k$ best and $O(n)$ on average for a single quantile.

**Detailed explanation.** All four need **random-access iterators** and a comparator that is a strict weak ordering (topic 6, Section 4.1). `std::sort` is not stable: libstdc++ uses *introsort*, quicksort with a depth limit that switches to heapsort, followed by insertion sort for short runs; the worst case is $O(n \log n)$ since C++11. In Program 1 the sort of 1000 shuffled values made 11 320 comparisons, above the information-theoretic minimum of 8 529 (Section 4.1), because real algorithms pay constants. `std::stable_sort` is a merge sort; it needs $O(n)$ extra memory to reach $O(n \log n)$ and degrades to $O(n \log^2 n)$ without it, so use it only when stability is required. In Program 1 the grades `2 1 2 1 2 1` sorted stably by grade gave `bob1 dan1 fay1 ann2 cat2 eve2`: within each grade the original order (ann, cat, eve and bob, dan, fay) is preserved; `std::sort` would be free to produce any order within a grade. `partial_sort` keeps a heap of the $k$ best candidates seen so far (Section 4.4), so it makes about $n \log k$ comparisons; in the program, $k = 3$ gave `0 1 2` as the first three of ten values. `nth_element` is a quickselect: it partitions around a pivot and recurses into only the side that contains the target position, so the average cost is $O(n)$ (Section 4.3); for the ten values with `nth` $= 5$ it put the value 5 at position 5, with every element before it $\le 5$ and every element after it $\ge 5$ (both checks printed 1). `std::is_sorted` tests an order in $O(n)$.

**Types and classifications.**

| Algorithm | Result | Stable | Time | Extra memory | Typical use |
|---|---|---|---|---|---|
| `sort` | fully sorted | no | $O(n \log n)$ | $O(\log n)$ stack | default sort |
| `stable_sort` | fully sorted, ties kept | yes | $O(n \log n)$ with buffer ($O(n \log^2 n)$ without) | $O(n)$ | multi-key sort by passes |
| `partial_sort` | first $k$ sorted | no | $\approx n \log k$ | $O(1)$ | top-$k$ in order |
| `nth_element` | element $n$ in place, partitioned | no | $O(n)$ average | $O(1)$ | median, percentile, top-$k$ unordered |
| `is_sorted`, `is_sorted_until` | test | n/a | $O(n)$ | $O(1)$ | preconditions |
| `list::sort` (member) | sorted nodes | yes | $O(n \log n)$ | $O(1)$ | lists (no random access) |

**Formulation.** Any comparison-based sort of $n$ distinct elements needs at least
$$\lceil \log_2 (n!) \rceil \;\approx\; n \log_2 n - 1.4427\,n$$
comparisons in the worst case. *Legend:* $n$ number of elements; $n!$ number of possible orders. *Meaning:* each comparison gives one bit of information, and $n!$ orders must be distinguished. *Reasoning:* a decision tree with $n!$ leaves has height at least $\log_2 n!$; Stirling's approximation gives the closed form (Section 4.1). *Assumptions:* comparison sorts only (not radix or counting sort). *Use:* judging how close an implementation is to optimal. *Example:* $n = 1000$ gives $\log_2(1000!) \approx 8529$; `std::sort` used 11 320 on this input.

**Short example.**

```text
std::sort(v.begin(), v.end());                         // all of it
std::partial_sort(v.begin(), v.begin() + 3, v.end());  // 3 smallest
std::nth_element(v.begin(), v.begin() + n / 2, v.end());  // median
```

**Visual representation.**

```mermaid
flowchart LR
    I["unsorted: 9 4 7 1 8 2 6 3 5 0"] --> S["sort:<br/>0 1 2 3 4 5 6 7 8 9"]
    I --> P["partial_sort k=3:<br/>0 1 2 | rest unspecified"]
    I --> N["nth_element n=5:<br/>smaller or equal | 5 | larger or equal"]
```

*Figure 2. Three levels of ordering applied to the data of Program 1. Each does only the work that its guarantee needs; the weaker the guarantee, the cheaper the algorithm.*

**Practical relevance.** Rankings, leaderboards (partial sort), percentiles and medians (`nth_element`), reports ordered by several keys (stable sort by passes, or a single multi-key comparator).

### 2.2 `lower_bound`, `upper_bound` and `binary_search`

**Definition.** For a range sorted with respect to the comparator, **`std::lower_bound(first, last, x)`** returns an iterator to the first element that is *not less than* $x$ (the first position where $x$ could be inserted keeping the order); **`std::upper_bound`** returns an iterator to the first element *greater than* $x$; **`std::equal_range`** returns the pair of both; **`std::binary_search`** returns `bool`, whether an element equivalent to $x$ exists.

**Intuition.** It is looking a word up in a dictionary by repeatedly opening the middle: each look halves the pages that remain. `lower_bound` answers "where does this word start?" and `upper_bound` "where does it end?"; their difference is the number of copies.

**Purpose and significance.** Logarithmic search on sorted data, and the building block for ordered insertion, counting, nearest-key and range queries.

**Detailed explanation.** The range *must be sorted* by the same comparator; otherwise the result is undefined. The algorithms take $O(\log n)$ comparisons, but only for random-access iterators do they take $O(\log n)$ *steps*: on a list they still make $O(\log n)$ comparisons but advance iterators linearly. In Program 2, for the vector `10 20 20 20 30 40 50`, `lower_bound(20)` is at index 1, `upper_bound(20)` at index 4, hence there are $4 - 1 = 3$ twenties; `equal_range` returns that pair. `binary_search(30)` is true and `binary_search(35)` false. Because `lower_bound` marks the insertion point, `v.insert(lower_bound(v.begin(), v.end(), 35), 35)` keeps the vector sorted (an $O(n)$ insertion, the shift of the tail dominating). The *floor* of 33 (the largest element $\le 33$) is the element just before `upper_bound(33)`, here 30. The comparator may compare *heterogeneous* types: Program 2 searches a vector of `Quote` records sorted by symbol with the key `std::string("MSFT")` and a comparator `(const Quote&, const std::string&)`. For ordered containers (`map`, `set`) use the member functions with the same names, which exploit the tree structure; calling the free function on a `std::set` iterator range would walk linearly.

**Types and classifications.**

| Algorithm | Returns | Equivalent statement | Cost |
|---|---|---|---|
| `lower_bound(x)` | first element $\ge x$ | first position where `!(e < x)` | $O(\log n)$ comparisons |
| `upper_bound(x)` | first element $> x$ | first position where `x < e` | $O(\log n)$ |
| `equal_range(x)` | `(lower_bound, upper_bound)` | all elements equivalent to $x$ | $O(\log n)$ |
| `binary_search(x)` | `bool` | `lower_bound` found an equivalent element | $O(\log n)$ |
| `partition_point(pred)` | first element where `pred` fails | binary search for the boundary | $O(\log n)$ |

**Formulation.** On a sorted range of $n$ elements, `lower_bound` makes at most
$$\lceil \log_2 (n + 1) \rceil$$
comparisons, and the count of an element is $\mathrm{count}(x) = \mathrm{upper\_bound}(x) - \mathrm{lower\_bound}(x)$ (an $O(\log n)$ count, for random access). *Legend:* $n$ range size. *Meaning:* each comparison halves the candidate interval. *Reasoning:* Section 4.2. *Assumptions:* sorted input, random access for logarithmic running time. *Use:* counting duplicates without scanning. *Example:* for $n = 7$ at most $\lceil \log_2 8 \rceil = 3$ comparisons; for the example vector the count of 20 is $4 - 1 = 3$.

**Short example.**

```text
auto lo = std::lower_bound(v.begin(), v.end(), 20);
auto hi = std::upper_bound(v.begin(), v.end(), 20);
auto copies = hi - lo;               // number of 20s
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Vector["sorted: 10 20 20 20 30 40 50"]
      direction LR
      a["10"] --- b["20"] --- c["20"] --- d["20"] --- e["30"] --- f["40"] --- g["50"]
    end
    LB["lower_bound(20)<br/>index 1"] -.-> b
    UB["upper_bound(20)<br/>index 4"] -.-> e
```

*Figure 3. The half-open interval $[\mathrm{lower\_bound}, \mathrm{upper\_bound})$ delimits the equivalent elements; its length is the count.*

**Practical relevance.** Time-series lookups ("last price at or before $t$"), sorted indexes, interval queries, and keeping a sorted vector as a compact map.

### 2.3 `find` and `find_if`

**Definition.** **`std::find(first, last, x)`** returns an iterator to the first element equal to $x$, or `last` if there is none. **`std::find_if(first, last, pred)`** returns the first element for which the predicate is true; **`find_if_not`** the first for which it is false. They are *linear searches* on any range of input iterators.

**Intuition.** Walk along the sequence and stop at the first match. The *result* is a position, not a value, so that you can read it, modify it or erase it; "not found" is the end iterator, never a null pointer.

**Purpose and significance.** The general-purpose search for unsorted data, for non-equality conditions and for containers without a faster member search (a vector, a list).

**Detailed explanation.** All run in $O(n)$ comparisons or predicate calls in the worst case and stop at the first match. Program 2 found `9` at index 4 in `3 8 8 2 9 5`, the first element greater than 8 at index 4, and the first element *not* less than 8 at index 1. Related algorithms: `adjacent_find` returns the first position where an element equals its neighbour (index 1 for `8 8`); `find_first_of(range, candidates)` the first element equal to any candidate; `search(range, pattern)` the first occurrence of a *subsequence* (found `{2, 9}` at index 3), in $O(nm)$; `find_end` the last occurrence; `mismatch` the first difference of two ranges. For *yes/no* questions use `any_of`, `all_of`, `none_of` (they stop early too), and `std::count` / `count_if` when the number is needed. A result must always be compared with `last` before it is dereferenced: Program 2 checks `find(77) == end`. For sorted data, prefer the binary-search family; for associative containers, prefer the member `find` ($O(\log n)$ or $O(1)$), since the free function would scan.

**Types and classifications.**

| Algorithm | Finds | Cost | Needs |
|---|---|---|---|
| `find(x)` | first element `== x` | $O(n)$ | input iterators, `==` |
| `find_if(pred)` | first with `pred` true | $O(n)$ | input iterators |
| `find_if_not(pred)` | first with `pred` false | $O(n)$ | input iterators |
| `adjacent_find` | first equal neighbours | $O(n)$ | forward iterators |
| `search(pat)` | first occurrence of a subrange | $O(nm)$ | forward iterators |
| `any_of`, `all_of`, `none_of` | `bool` | $O(n)$ with early exit | input iterators |

**Formulation.** If the first match is at index $k$ (0-based), `find_if` calls the predicate exactly $k + 1$ times; if there is no match it calls it $n$ times and returns `last`:
$$\text{calls} = \begin{cases} k + 1 & \text{match at index } k\\ n & \text{no match}\end{cases}$$
*Legend:* $k$ index of the first match; $n$ range size. *Meaning:* cost depends on where the match is, so the average over uniformly placed matches is about $n/2$. *Reasoning:* the algorithm tests elements in order and stops at the first success. *Assumptions:* the predicate has no side effects that depend on call counts. *Use:* counting work in a search. *Example:* topic 6, Program 5: finding the value 777 at index 777 took 778 predicate calls.

**Short example.**

```text
auto it = std::find_if(v.begin(), v.end(),
                       [](int x) { return x > 8; });
if (it != v.end()) use(*it);
```

**Visual representation.**

```mermaid
flowchart LR
    S["3"] --> A["8"] --> B["8"] --> C["2"] --> D["9"] --> E["5"] --> End["end()"]
    D -->|"find(9) stops here: index 4"| R["returned iterator"]
    End -->|"find(77) returns this: not found"| NF["== end()"]
```

*Figure 4. A linear search. The result is an iterator into the sequence; the end iterator is the "not found" signal.*

**Practical relevance.** Locating a record by a condition, validating input (`all_of`), and the first step of many erase and replace operations.

### 2.4 `transform`, `copy` and `copy_if`

**Definition.** **`std::copy(first, last, out)`** assigns every element of the input range to successive positions starting at `out`. **`std::copy_if`** copies only those for which a predicate is true. **`std::transform(first, last, out, f)`** applies a function to each element and writes the results to `out`; the binary form `transform(first1, last1, first2, out, f)` combines two ranges element by element.

**Intuition.** `copy` is a conveyor belt that moves items to another belt; `copy_if` adds a gate that lets only some through; `transform` adds a machine that changes each item on the way.

**Purpose and significance.** They express "map" and "filter" over any sequence, and (with an inserter, Section 2.8) can build a new container of any type from any source.

**Detailed explanation.** Each processes the range in order with exactly $n$ applications of the operation (for `copy_if`, $n$ predicate calls and as many assignments as items accepted). The destination is an **output iterator**: the algorithm *writes through* it and never grows the container, so the destination must already have room or the iterator must be an inserter such as `std::back_inserter`. Program 3 shows both. `transform(v, sq, x*x)` produced `1 4 9 16 25 36`; the binary form gave `x + x*x`; transforming `v` onto itself (output iterator equal to the input start) is allowed and negated it in place. `copy_if(x > 10)` into an *empty* vector worked only because of `back_inserter`, giving `16 25 36`. `copy_n` copies a given count; `copy_backward` copies from the end and is the right choice when the destination overlaps the source *to the right* (it shifted `1 4 9` by two positions to give `1 4 1 4 9 0 0 0`; plain `copy` with an overlapping destination to the right would corrupt the data). `std::transform` over strings can also change the *type* of the elements (a vector of `string` to a vector of lengths). Related: `generate` (fill from a function), `fill`, `iota`, `for_each` (apply a function with side effects; with a reference parameter it modifies in place), `move`, `swap_ranges`.

**Types and classifications.**

| Algorithm | Effect | Destination | Predicate / function calls |
|---|---|---|---|
| `copy` | copy all | output iterator, must have room | none |
| `copy_if` | copy accepted | output iterator (usually an inserter) | $n$ predicate calls |
| `copy_n` | copy a count | output iterator | none |
| `copy_backward` | copy from the end | end of destination | none |
| `transform` (unary) | $\mathrm{out}_i = f(a_i)$ | output iterator | $n$ calls of $f$ |
| `transform` (binary) | $\mathrm{out}_i = f(a_i, b_i)$ | output iterator | $n$ calls of $f$ |
| `for_each` | call $f$ on each element | none | $n$ calls |

**Formulation.** Treating the input as a sequence $(a_1, \dots, a_n)$:
$$\mathrm{transform}\bigl(a, f\bigr) = \bigl(f(a_1), \dots, f(a_n)\bigr),\qquad \mathrm{copy\_if}\bigl(a, p\bigr) = \bigl(a_i : p(a_i)\bigr)_{i=1}^{n}$$
the second being the subsequence of accepted elements in their original order (so $\mathrm{copy\_if}$ is stable). *Legend:* $f$ a function, $p$ a predicate. *Meaning:* "map" and "filter" of functional programming. *Reasoning:* each output element depends only on its input element(s). *Assumptions:* output range has room for the result; for `transform`, $f$ should not depend on evaluation order. *Use:* data pipelines. *Example:* `copy_if(x > 10)` of $(1, 4, 9, 16, 25, 36)$ yields $(16, 25, 36)$.

**Short example.**

```text
std::vector<int> out;
std::transform(in.begin(), in.end(), std::back_inserter(out),
               [](int x) { return x * 2; });
```

**Visual representation.**

```mermaid
flowchart LR
    IN["input range<br/>1 4 9 16 25 36"] --> F{"copy_if<br/>x > 10"}
    F -->|"accepted"| T["transform<br/>x + 1"]
    T --> OUT["back_inserter(out)<br/>17 26 37"]
    F -->|"rejected"| X["dropped"]
```

*Figure 5. A small pipeline built from three components: filter, map and an inserter that grows the destination. Each algorithm sees only iterators.*

**Practical relevance.** Extracting and converting columns of records, preparing data before a numeric fold, serialising ranges to a stream with `ostream_iterator`.

### 2.5 `remove`, `remove_if` and the erase-remove idiom

**Definition.** **`std::remove(first, last, x)`** and **`std::remove_if(first, last, pred)`** move the elements that are *not* removed to the front of the range, preserving their order, and return an iterator to the new logical end; the elements after it are valid but unspecified. The **erase-remove idiom** `c.erase(std::remove_if(c.begin(), c.end(), pred), c.end())` then shrinks the container. C++20 adds `std::erase(c, x)` and `std::erase_if(c, pred)`, which do both steps and return the number of removed elements.

**Intuition.** `remove` is a conveyor belt worker who slides the good items to the front of the table without throwing anything away; the leftover junk remains at the back of the table until the container's own `erase` actually discards it.

**Purpose and significance.** Algorithms cannot change a container's size, because they see only iterators (topic 6, Section 2.1). `remove` is the best an algorithm can do: it reorganises so that the container's `erase` can finish the job in one cheap step.

**Detailed explanation.** `remove_if` keeps a *write position* and scans with a *read position*: each element that must be kept is moved to the write position, which then advances (Section 4.5). Its cost is exactly $n$ predicate calls and at most $n$ moves, and it is **stable** (kept elements stay in order). In Program 4 the vector `4 1 4 4 2 2 3 1` with `remove_if(x == 4)` returned the position 5 and became `1 2 2 3 1 2 3 1` with size still 8; the last three values are leftovers. After `erase(new_end, end)` the vector was `1 2 2 3 1` with size 5. `std::erase_if(u, even)` did both steps and returned 5, the number of elements removed. For `std::list` and `std::forward_list` prefer the member functions `remove` and `remove_if`, which unlink nodes without moving any value; for `map`, `set` and the unordered containers there is no sensible `std::remove` (it needs assignable elements) and the right tools are `erase` by key or iterator and `erase_if`.

**Types and classifications.**

| Operation | Effect on size | Order of kept elements | Cost |
|---|---|---|---|
| `std::remove(x)` / `remove_if(p)` | none | preserved | $O(n)$ |
| `container.erase(first, last)` | shrinks | n/a | $O(\text{tail})$ |
| erase-remove idiom (both) | shrinks | preserved | $O(n)$ |
| `std::erase_if(c, p)` (C++20) | shrinks | preserved | $O(n)$ |
| `list::remove`, `list::remove_if` | shrinks | preserved | $O(n)$, no moves |
| `std::remove_copy`, `remove_copy_if` | none (writes to a new range) | preserved | $O(n)$ |

**Formulation.** If $k$ of $n$ elements satisfy the removal condition, then after `remove_if`
$$\text{new\_end} - \text{begin} = n - k,\qquad \text{size is unchanged},$$
and after the erase, $\mathrm{size} = n - k$. *Legend:* $n$ original size; $k$ number of removed elements. *Meaning:* the logical end moves left by $k$. *Reasoning:* each kept element is assigned once to the write position. *Assumptions:* assignable (or movable) elements. *Use:* computing the final size beforehand. *Example:* removing the $k = 3$ fours from $n = 8$ elements gives new end at index $5$, as printed.

**Short example.**

```text
v.erase(std::remove_if(v.begin(), v.end(), is_bad), v.end());
std::erase_if(v, is_bad);          // C++20, same effect
```

**Visual representation.**

```mermaid
flowchart LR
    A["4 1 4 4 2 2 3 1<br/>size 8"] -->|"remove_if(x == 4)"| B["1 2 2 3 1 | 2 3 1<br/>logical end at 5, size 8"]
    B -->|"erase(new_end, end)"| C["1 2 2 3 1<br/>size 5"]
```

*Figure 6. The two steps of the erase-remove idiom. The elements to the right of the bar after the first step are leftovers whose values must not be relied upon.*

**Practical relevance.** Deleting records that match a condition from a vector, cleaning input, and filtering in place without allocating a second container.

### 2.6 `replace`, `unique` and `partition`

**Definition.** **`std::replace(first, last, old, new)`** and **`std::replace_if(first, last, pred, new)`** assign a new value to every element equal to `old` (or satisfying `pred`). **`std::unique(first, last)`** removes *consecutive* duplicates (elements equal to their predecessor), returning the new logical end like `remove`. **`std::partition(first, last, pred)`** rearranges the range so that all elements satisfying `pred` come first; it returns an iterator to the first element of the second group. **`std::stable_partition`** does so preserving the relative order within each group.

**Intuition.** `replace` is find-and-replace. `unique` squeezes runs of repeated values to one, but only runs that are *next to each other*: to remove all duplicates you must sort first. `partition` is a sorting hat with two houses: it does not order within a house, it only separates the two kinds.

**Purpose and significance.** They are the standard in-place rearrangements: normalising values, de-duplication (`sort` then `unique` then `erase`), and splitting data by a property in linear time, which is also the core step of quicksort.

**Detailed explanation.** In Program 4, `replace(4, 40)` followed by `replace_if(x < 3, 0)` turned `4 1 4 4 2 2 3 1` into `40 0 40 40 0 0 3 0`. `unique` performs $n - 1$ comparisons and, like `remove`, leaves the tail unspecified, so it is followed by `erase`. On the *unsorted* input it removed only the run `4 4` and the run `2 2`, leaving `4 1 4 2 3 1` (6 elements, still containing duplicates of 4 and 1); after `sort`, `unique` and `erase` the vector was `1 2 3 4`, the distinct values. `partition(even)` ran in $O(n)$ with at most $n/2$ swaps and found 5 even elements, but gives no guarantee about the order inside either group; `stable_partition` produced `4 4 4 2 2 1 3 1` (the evens in their original order, then the odds in theirs) at the price of $O(n)$ extra memory or $O(n \log n)$ time. `partition_point` is the binary-search relative: for a range *already partitioned* by the predicate it finds the boundary in $O(\log n)$ (here the boundary of `x < 5` in `1..8` is at index 4). Related rearrangements: `rotate` (a left rotation by three gave `4 5 6 7 8 1 2 3`), `reverse`, `shuffle`, `next_permutation`, `unique_copy`, `is_partitioned`.

**Types and classifications.**

| Algorithm | Effect | Stable | Cost | Follow-up |
|---|---|---|---|---|
| `replace`, `replace_if` | overwrite matching values | n/a | $n$ comparisons | none |
| `unique` | collapse adjacent duplicates | yes | $n - 1$ comparisons | `erase(new_end, end)` |
| `sort` + `unique` | all distinct values | n/a | $O(n \log n)$ | `erase` |
| `partition` | satisfying first | no | $O(n)$, $\le n/2$ swaps | none |
| `stable_partition` | satisfying first, order kept | yes | $O(n)$ with buffer, else $O(n \log n)$ | none |
| `partition_point` | boundary of a partitioned range | n/a | $O(\log n)$ | none |
| `rotate` | cyclic shift | n/a | $O(n)$ | none |

**Formulation.** `partition` establishes the postcondition
$$\forall\, i < p:\ \mathrm{pred}(a_i) \ \wedge\ \forall\, j \ge p:\ \lnot \mathrm{pred}(a_j),$$
where $p$ is the returned position, and `unique` guarantees that in the kept prefix $a'_i \ne a'_{i+1}$ for all consecutive pairs. *Legend:* $a_i$ elements of the rearranged range, $p$ the partition point. *Meaning:* a boundary exists after which the predicate is never true. *Reasoning:* a two-pointer scan swaps a misplaced element on the left with a misplaced one on the right until the pointers meet. *Assumptions:* `unique` presupposes a sorted range if global uniqueness is wanted. *Use:* separating valid from invalid records; pivoting in quicksort. *Example:* for `4 1 4 4 2 2 3 1` and `pred = even`, $p = 5$.

**Short example.**

```text
std::sort(v.begin(), v.end());
v.erase(std::unique(v.begin(), v.end()), v.end());  // distinct
auto mid = std::partition(v.begin(), v.end(), is_even);
```

**Visual representation.**

```mermaid
flowchart LR
    A["4 1 4 4 2 2 3 1"] -->|"sort + unique + erase"| B["1 2 3 4"]
    A -->|"stable_partition(even)"| C["4 4 4 2 2 | 1 3 1"]
    A -->|"unique only (no sort)"| D["4 1 4 2 3 1"]
```

*Figure 7. Three rearrangements of the same data. Only the sorted-then-unique path yields distinct values; the stable partition keeps both groups in their original order.*

**Practical relevance.** De-duplicating identifier lists, separating accepted from rejected items before processing, and the partition step that underlies `nth_element`.

### 2.7 `accumulate`, `reduce` and `count_if`

**Definition.** **`std::accumulate(first, last, init[, op])`** computes the left fold $(\dots((\mathrm{init} \oplus a_1) \oplus a_2) \dots) \oplus a_n$, by default with `+`. **`std::reduce(first, last, init[, op])`** (C++17) computes the same kind of fold but may group and reorder the operands in any way, which is why it permits parallel execution. **`std::count(first, last, x)`** and **`std::count_if(first, last, pred)`** return the number of elements equal to $x$ or satisfying the predicate.

**Intuition.** A fold collapses a sequence into one value: a running total, a product, a joined string. `accumulate` always processes left to right and is exactly the loop you would write. `reduce` is the "split the pile between workers and combine" version, which is correct only if combining in any order gives the same result.

**Purpose and significance.** Aggregation: sums, products, means, counts of matches, joined strings, maxima. Together with `transform` (map) and `copy_if` (filter) it completes the map-filter-reduce toolkit.

**Detailed explanation.** The result *type* of `accumulate` is the type of `init`, and every intermediate value is converted to that type. Program 5 sums four `double` values 0.5 and obtains `0` with the integer `init` `0` (each partial sum $0.5$ is truncated back to $0$) but `2` with `0.0`: always write the literal in the desired result type. The operation may be any binary function: `std::multiplies<>` with init 1 gave the product 120 of `1..5`; a lambda taking and returning a `std::string` joined `a`, `b`, `c` into `>a,b,c,` (taking the accumulator by value; the cost is $O(n^2)$ characters for long ranges). For `reduce`, the operation must be **associative and commutative**; for such operations (integer addition) the result equals that of `accumulate`; for others the result may differ because of the grouping: for `minus` on `10, 3, 2` the left fold is $(10 - 3) - 2 = 5$ but a different grouping gives $10 - (3 - 2) = 9$ (Program 5), so `reduce` with `minus` is not meaningful. The overloads of `reduce` and the numeric algorithms that take an execution policy (`std::execution::par`) need a parallel runtime (TBB in libstdc++) *(supplementary)*. Companion algorithms in `<numeric>`: `inner_product` and `transform_reduce` (map then reduce; both computed the dot product $1\cdot4 + 2\cdot5 + 3\cdot6 = 32$), `partial_sum` (running totals `1 3 6 10 15`), `adjacent_difference` (the inverse: `1 2 3 4 5`), `iota`, `gcd`, `lcm`. In `<algorithm>`: `min_element`, `max_element` (the *first* of equal maxima), `minmax_element` (first smallest, *last* largest). `count_if` makes exactly $n$ predicate calls; it returns a signed difference type.

**Types and classifications.**

| Algorithm | Computes | Order of evaluation | Requirement on `op` | Parallel policy |
|---|---|---|---|---|
| `accumulate` | left fold | sequential, left to right | any binary function | no |
| `reduce` | fold in unspecified grouping | unspecified | associative and commutative | yes |
| `transform_reduce` | reduce of mapped values | unspecified | associative and commutative | yes |
| `inner_product` | sequential dot product | left to right | any | no |
| `partial_sum` | running totals | sequential | any | no (`inclusive_scan` yes) |
| `count`, `count_if` | number of matches | sequential | predicate | with policy |

**Formulation.** The left fold satisfies the recurrence
$$s_0 = \mathrm{init},\qquad s_i = s_{i-1} \oplus a_i,\qquad \mathrm{result} = s_n,$$
and `reduce` is guaranteed to equal it only if $\oplus$ is associative, $(x \oplus y) \oplus z = x \oplus (y \oplus z)$, and commutative, $x \oplus y = y \oplus x$. *Legend:* $s_i$ partial result after $i$ elements; $\oplus$ the operation. *Meaning:* accumulate is one specific bracketing; reduce allows any. *Reasoning:* a parallel reduction splits the range into blocks, folds each and combines the block results in arbitrary order. *Assumptions:* exact arithmetic; for floating-point `+` the results may differ in the last digits because rounding makes addition only approximately associative. *Use:* choosing between the two. *Example:* with $\oplus$ = minus and operands $(10, 3, 2)$ two bracketings give 5 and 9; integer plus gives 15 either way.

**Short example.**

```text
double total = std::accumulate(p.begin(), p.end(), 0.0);
long evens = std::count_if(v.begin(), v.end(),
                           [](int x) { return x % 2 == 0; });
```

**Visual representation.**

```mermaid
flowchart LR
    I["init"] --> P1["+ a1"] --> P2["+ a2"] --> P3["+ a3"] --> R["result"]
    subgraph Reduce["reduce: any grouping"]
      B1["a1 + a2"] --> C["combine"]
      B2["a3 + a4"] --> C
    end
```

*Figure 8. Accumulate is a single chain; reduce may form independent partial sums and combine them, which is correct only for associative and commutative operations.*

**Practical relevance.** Totals and averages, dot products and norms, histograms (`count_if`), and joining strings, as the last stage of a data pipeline.

### 2.8 Iterator types and adapters

**Definition.** The **iterator types** are the categories of topic 6, Section 2.8 (input, output, forward, bidirectional, random access, and C++20's contiguous), described by `std::iterator_traits<It>` (`iterator_category`, `value_type`, `difference_type`, `pointer`, `reference`) and, in C++20, by the concepts `std::input_iterator`, `std::forward_iterator`, `std::random_access_iterator` and so on. An **iterator adapter** is a class template that wraps another iterator or an object and gives it a different behaviour: `std::reverse_iterator`, the insert iterators (`back_insert_iterator`, `front_insert_iterator`, `insert_iterator`), the stream iterators (`istream_iterator`, `ostream_iterator`) and `std::move_iterator`. **Iterator utilities** are `std::advance`, `std::distance`, `std::next` and `std::prev`.

**Intuition.** An adapter is a pair of glasses for an iterator. Reverse glasses make the sequence run backwards; insert glasses turn "assign to this position" into "insert here"; stream glasses make a file or a console look like a sequence; move glasses turn reading into stealing.

**Purpose and significance.** Adapters let existing algorithms work in situations their signature does not seem to allow: copy *into* an empty container, process a sequence backwards, read numbers straight from text, or transfer elements without copying.

**Detailed explanation.** A `reverse_iterator` holds a normal iterator `i` and dereferences `*(i - 1)`; consequently `v.rbegin().base() == v.end()` and `*rbegin == *(end - 1)` (Program 6: `*rbegin = 5`, `*(rbegin+1) = 4`). The conversion back, `r.base()`, designates the element *after* the one that `*r` shows. The consequence for erasing: to remove the element a reverse iterator `r` refers to, use `v.erase(std::next(r).base())` (Program 6 erased the last 2 of `2 7 2 9`, giving `2 7 9`); `v.erase(r.base())` would erase the wrong neighbour. `std::back_inserter(c)` calls `c.push_back` on assignment; `std::front_inserter(c)` calls `c.push_front` (so copying `1..5` into a deque produced `5 4 3 2 1`); `std::inserter(c, pos)` calls `c.insert(pos, value)` (copying `1 2` into the middle of the list `100 200` gave `100 1 2 200`). An `istream_iterator<int>` reads whitespace-separated integers from a stream until end of input; constructing a vector from the pair `(istream_iterator<int>(in), istream_iterator<int>())` read `12 7 30 4`. The extra parentheses around the first argument avoid the "most vexing parse" (the declaration of a function). `ostream_iterator<int>(std::cout, ",")` writes each value followed by a separator. `std::make_move_iterator` yields rvalues, so that a copy algorithm *moves* elements: after constructing `dst` from move iterators over `src`, `src[0]` was empty (a moved-from string). `std::advance(it, n)` moves in place, `std::next(it, n)` and `std::prev(it, n)` return a moved copy, and `std::distance(a, b)` counts the steps; all are $O(1)$ for random-access iterators and $O(n)$ otherwise. Note that C++20 also brings **sentinels**: the end of a range need not be an iterator of the same type (for example, "until a zero element").

**Types and classifications.**

| Adapter | Wraps | Dereferencing or assigning does | Typical algorithm use |
|---|---|---|---|
| `reverse_iterator` | a bidirectional iterator | walks backwards, `*r` is `*(base - 1)` | search from the end |
| `back_insert_iterator` | a container with `push_back` | appends | `copy`, `transform` into an empty vector |
| `front_insert_iterator` | a container with `push_front` | prepends (reverses order) | into a deque or list |
| `insert_iterator` | a container and a position | inserts at the position | into sets, maps, middle of a list |
| `istream_iterator<T>` | an input stream | reads one `T` | construct from text |
| `ostream_iterator<T>` | an output stream | writes `T` and a separator | printing a range |
| `move_iterator` | any input iterator | yields rvalue references | move instead of copy |
| `counted_iterator`, `common_iterator` (C++20) | iterator plus count; unify iterator/sentinel | | ranges machinery |

**Formulation.** For a reverse iterator constructed from a normal iterator $i$:
$$r = \mathrm{reverse\_iterator}(i):\quad r.\mathrm{base}() = i,\quad *r = *(i - 1),$$
so $\mathrm{rbegin} = \mathrm{reverse\_iterator}(\mathrm{end})$ and $\mathrm{rend} = \mathrm{reverse\_iterator}(\mathrm{begin})$, and the element shown by $r$ is erased with `erase(std::next(r).base())`. *Legend:* $i$ the wrapped iterator. *Meaning:* the adapter is shifted by one position relative to the underlying iterator. *Reasoning:* a sequence of $n$ elements has $n + 1$ valid forward positions $[\mathrm{begin}, \mathrm{end}]$ but only $n$ dereferenceable ones; shifting by one lets `rbegin` correspond to `end` (which cannot be dereferenced) while `*rbegin` still shows the last element. *Assumptions:* bidirectional iterator. *Use:* converting between reverse and forward positions. *Example:* for `v = 1 2 3 4 5`, `*rbegin` is 5 and `rbegin().base() == end()`.

**Short example.**

```text
std::vector<int> out;
std::copy_if(in.begin(), in.end(), std::back_inserter(out), p);
auto last2 = std::find(v.rbegin(), v.rend(), 2);   // from the end
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Forward["forward positions"]
      direction LR
      b["begin"] --> e1["1"] --> e2["2"] --> e3["3"] --> e4["4"] --> e5["5"] --> en["end"]
    end
    R["rbegin = reverse_iterator(end)<br/>*rbegin = 5"] -.-> en
    RE["rend = reverse_iterator(begin)"] -.-> b
```

*Figure 9. Reverse iterators sit one position to the right of the element they show. `base()` returns the forward position that the reverse iterator wraps.*

**Practical relevance.** Building result containers with inserters, parsing numbers from text, reading and printing ranges, and searching from the back of a sequence.

### 2.9 Ranges and views

**Definition.** A **range** (C++20) is anything with `begin()` and `end()` (formally, the concept `std::ranges::range`): containers, arrays, strings and views. The **constrained algorithms** in `std::ranges` (`std::ranges::sort`, `find`, `count_if`, `copy`, and so on) take a range directly instead of an iterator pair and accept **projections**. A **view** is a lightweight range with $O(1)$ copy and move that does not own its elements; the **view adaptors** in `std::views` (`filter`, `transform`, `take`, `drop`, `reverse`, `iota`, `take_while`, `join`, `split`) build views that are evaluated **lazily**, and are chained with the pipe operator `|`.

**Intuition.** A classic algorithm call takes two iterators and does its work immediately. A view is a *recipe*: `v | filter(p) | transform(f) | take(3)` describes "the first three of the doubled elements that pass the test" but does nothing until someone iterates over it, at which point elements flow through the recipe one at a time. Nothing is copied and no intermediate container is built.

**Purpose and significance.** Ranges remove the verbosity and mistake risk of iterator pairs, compose operations without temporary containers, allow *infinite* sequences (`iota(1)`), and give clearer error messages through concepts.

**Detailed explanation.** `std::ranges::sort(staff, std::greater<>{}, &Emp::salary)` sorts a vector of records by a *projection*: the third argument is applied to each element before the comparator sees it, which replaces a hand-written comparator lambda. `std::ranges::find(staff, "cat", &Emp::name)` searches by name, and `std::ranges::count_if(staff, pred, &Emp::salary)` counts by salary (Program 7). **Laziness** is visible in the call counts: building the pipeline `v | filter(x > 10) | transform(x * 2) | take(3)` executed no predicate and no transformation (both counters were 0); iterating it produced `24 40 36` and ran the predicate 8 times and the transformation 3 times. The 8 is not 6 (the position of the third match in `5 12 7 20 3 18 ...` ) because after delivering the third element the iteration advances once more, and `filter` searches ahead for the next matching element (Section 4.7). `iota(1)` is an unbounded range of integers, and `iota(1) | transform(sq) | filter(odd) | take(4)` produced `1 9 25 49` and then stopped. `drop(2) | reverse | take(3)` composes without any copy. A view **observes** its source: after `v[0] = 100` the filter view over `v` showed 100 as its first even element, so the source must outlive the view and must not be modified in ways that invalidate its iterators (a `filter_view` also *caches* its begin iterator, so it should not be modified between the first `begin()` and its use; it is not `const`-iterable). Algorithms that would return an iterator into a temporary return `std::ranges::dangling` instead of a dangling iterator, which turns a classic bug into a compile error. `std::ranges::minmax` returned the pair `1 100`. Not yet in C++20: `std::ranges::to` (materialise a view into a container), `views::zip`, `views::enumerate` *(C++23, supplementary)*.

**Types and classifications.**

| Item | Kind | Example | Evaluated |
|---|---|---|---|
| Range algorithm | eager, takes a range | `std::ranges::sort(v)` | at the call |
| View adaptor | lazy | `views::filter(p)`, `views::transform(f)` | on iteration |
| Source view | generates elements | `views::iota(1)`, `views::single(x)` | on iteration |
| Pipe | composition | `v | views::filter(p) | views::take(3)` | n/a |
| Projection | argument of range algorithms | `&Emp::salary` | per comparison |
| Concepts | requirements | `range`, `input_range`, `random_access_range`, `sized_range`, `view` | compile time |

**Formulation.** For a pipeline of views, the work is driven by the consumer: producing one output element of $\mathrm{take}(k)$ asks the upstream views for elements until one passes each filter, so the total number of predicate calls is
$$C_{\mathrm{filter}} = (\text{index of the last element examined}) + 1,$$
where the last element examined is the next match after the $k$-th one (the read-ahead) or the end of the data. *Legend:* $k$ number of elements requested. *Meaning:* the cost is proportional to the *prefix* of the data that is needed, not to the whole range. *Reasoning:* views pull elements on demand. *Assumptions:* single pass, no caching of results. *Use:* estimating the cost of pipelines on large or infinite sources. *Example:* in Program 7 the third match (18) is the sixth element; the loop then looks ahead to the eighth element (25), so 8 calls; Section 6 repeats this count on a second data set.

**Short example.**

```text
auto top = staff | std::views::filter(rich) | std::views::take(3);
std::ranges::sort(staff, std::greater<>{}, &Emp::salary);
```

**Visual representation.**

```mermaid
flowchart LR
    SRC["source range v"] -->|"pull"| F["filter(x > 10)"]
    F -->|"pull"| T["transform(x * 2)"]
    T -->|"pull"| K["take(3)"]
    K -->|"one element at a time"| C["consumer: for loop"]
```

*Figure 10. Demand-driven evaluation. The consumer pulls an element from `take`, which pulls from `transform`, which pulls from `filter`, which pulls from the source until a match arrives. Nothing flows until the consumer asks.*

**Practical relevance.** Readable data pipelines over large inputs without temporaries, working with infinite or generated sequences, and replacing hand-written comparators by projections.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Anatomy of an algorithm contract

Every algorithm specifies four things, and exam and interview questions are almost always about one of them.

| Part | Question | Example (`std::lower_bound`) |
|---|---|---|
| Precondition | what must hold on the input? | range sorted by the same comparator |
| Iterator requirement | which category? | forward (fast with random access) |
| Result | what is returned and what is "not found"? | iterator to first element $\ge x$; `last` if none |
| Complexity | how many comparisons, steps, memory? | $O(\log n)$ comparisons |

Violating a precondition (searching an unsorted range, giving a comparator that is not a strict weak ordering, overlapping the output of `copy` with the input) is undefined behaviour, not an error message.

### 3.2 Algorithms never change the size of a container

Because an algorithm sees only iterators, it can move, copy, swap and assign elements but cannot insert or erase them. This single fact explains `remove` (it returns the new end for `erase`), `unique`, the need for `back_inserter` when copying into an empty container, and the member functions `list::remove`, `list::sort`, `list::unique` that *can* unlink nodes. Algorithms that need new storage take an output iterator, and the caller decides how it grows (a pre-sized destination or an inserter).

### 3.3 Return value conventions

| Convention | Meaning | Examples |
|---|---|---|
| Iterator to the found element, `last` if none | position, never null | `find`, `find_if`, `lower_bound`, `search` |
| New logical end | boundary between kept and leftover | `remove`, `remove_if`, `unique` |
| Partition point | first element of the second group | `partition`, `stable_partition` |
| One past the last written | end of the output | `copy`, `transform`, `copy_if` |
| Number or boolean | counts and tests | `count_if`, `any_of`, `binary_search` |
| Value (the result) | fold | `accumulate`, `reduce` |

### 3.4 Choosing among order-related algorithms

| Need | Algorithm | Cost for $n = 10^6$ (rough) |
|---|---|---|
| Everything in order | `sort` | $\approx 20 \cdot 10^6$ comparisons |
| Order with ties in original order | `stable_sort` | $\approx 20 \cdot 10^6$, extra memory |
| The $k$ best, in order, $k = 10$ | `partial_sort` | $\approx 3.3 \cdot 10^6$ |
| The $k$ best, unordered | `nth_element` | $O(n)$, a few million |
| Median or any single quantile | `nth_element` | $O(n)$ |
| Membership in sorted data | `binary_search` | 20 comparisons |
| Membership in unsorted data | `find` | up to $10^6$ |

### 3.5 Execution model and side effects

Algorithms take function objects by value and may copy them (topic 6, Section 3.2); predicates and comparators must be pure functions of their arguments, and `transform` must not use a function that modifies the elements being iterated (`for_each` is the algorithm for that). The standard does not specify the order in which `transform` calls the function for *different* elements with parallel policies. C++17 execution policies (`std::execution::par`, `par_unseq`) exist for many algorithms but require a parallel backend *(supplementary)*.

### 3.6 Assumptions and boundary conditions

- Ranges are half-open and both iterators must belong to the same container (or the second must be reachable from the first).
- Sorted-range algorithms need the same ordering that sorted the data.
- The output range must have room, or an inserter must be used; output ranges must not overlap the input except in the cases the standard allows (`copy` to the left, `copy_backward` to the right, in-place `transform`).
- `remove`, `unique` and `partition` leave unspecified values in the tail or an unspecified order; do not read the tail.
- Comparison counts such as 11 320 are properties of libstdc++'s implementation; the standard guarantees only the $O$-bounds.

---

## 4. Mathematical Foundations and Derivations

### 4.1 The lower bound for comparison sorting

**Statement.** Any algorithm that sorts $n$ distinct elements using only pairwise comparisons performs at least $\lceil \log_2 n! \rceil \approx n \log_2 n - 1.4427 n$ comparisons in the worst case.

**Assumptions.** Distinct keys; each comparison has two outcomes.

**Derivation.**

1. The algorithm must distinguish all $n!$ possible orderings of the input, because each ordering needs a different sequence of data movements.
2. Model the algorithm as a binary decision tree: each internal node is one comparison, each leaf one result. A correct algorithm has at least $n!$ leaves.
3. A binary tree of height $h$ has at most $2^h$ leaves, so $2^h \ge n!$ and $h \ge \log_2 n!$.
4. By Stirling's approximation, $\ln n! = n \ln n - n + O(\log n)$, so $\log_2 n! = n \log_2 n - n \log_2 e + O(\log n) = n \log_2 n - 1.4427\,n + O(\log n)$.

**Interpretation.** No comparison sort can beat $\Omega(n \log n)$; `std::sort` is asymptotically optimal and the remaining differences are constant factors. Radix and counting sorts avoid the bound by not comparing elements.

**Worked check.** $n = 1000$: $\log_2(1000!) = \ln(1000!)/\ln 2 = 5912.13/0.6931 \approx 8529$. Program 1 printed 8529 (computed with `lgamma`) and measured 11 320 comparisons for `std::sort`, a factor of 1.33 above the bound. For $n = 10^6$: $10^6 \cdot 19.93 - 1.4427 \cdot 10^6 \approx 18.5 \cdot 10^6$.

### 4.2 Comparisons in a binary search

**Statement.** `lower_bound` on $n$ sorted elements makes at most $\lceil \log_2 (n + 1) \rceil$ comparisons.

**Derivation.**

1. Let $T(n)$ be the maximum number of comparisons for a range of size $n$. With $T(0) = 0$.
2. Compare with the middle element (index $\lfloor n/2 \rfloor$). The search continues in the left part of size $\lfloor n/2 \rfloor$ or in the right part of size at most $n - \lfloor n/2 \rfloor - 1 \le \lfloor n/2 \rfloor$.
3. Hence $T(n) \le 1 + T(\lfloor n/2 \rfloor)$.
4. Unrolling $j$ times: $T(n) \le j + T(\lfloor n/2^j \rfloor)$; the size reaches 0 after $j = \lfloor \log_2 n \rfloor + 1$ halvings, which equals $\lceil \log_2 (n+1) \rceil$.

**Interpretation.** Doubling the data adds one comparison: $10^3$ elements need 10, $10^6$ need 20, $10^9$ need 30.

**Worked check.** $n = 7$: $T(7) \le 1 + T(3) \le 1 + 1 + T(1) \le 1 + 1 + 1 + T(0) = 3 = \lceil \log_2 8 \rceil$. Topic 6 measured 10 comparisons for $n = 1024$ (bound $\lceil \log_2 1025 \rceil = 11$).

### 4.3 Expected linear time of `nth_element` (quickselect)

**Statement.** Selecting the element of rank $r$ by partitioning around a random pivot and recursing into one side takes $O(n)$ expected comparisons.

**Assumptions.** Pivot chosen so that every rank is equally likely; partition costs $n - 1$ comparisons.

**Derivation.**

1. Call a pivot *good* if its rank lies between $n/4$ and $3n/4$: this happens with probability $1/2$. After a good pivot the remaining subproblem has at most $3n/4$ elements; after any pivot it has at most $n$.
2. Let $T(n)$ be the expected cost: $T(n) \le n + \tfrac12 T(3n/4) + \tfrac12 T(n)$.
3. Rearranging: $\tfrac12 T(n) \le n + \tfrac12 T(3n/4)$, so $T(n) \le 2n + T(3n/4)$.
4. Unrolling: $T(n) \le 2n\,(1 + \tfrac34 + (\tfrac34)^2 + \dots) = 2n \cdot \dfrac{1}{1 - 3/4} = 8n$.

**Interpretation.** The sizes shrink geometrically, so the total is a constant multiple of $n$: finding the median needs no sort. (Median-of-medians variants give a worst-case $O(n)$; libstdc++ uses introselect, falling back to a heap-based method to bound the worst case.)

**Worked check.** For $n = 10^6$ the bound is $8 \cdot 10^6$ comparisons, against $18.5 \cdot 10^6$ for the information-theoretic minimum of a full sort (Section 4.1); in practice quickselect uses about $2n$ to $3n$.

### 4.4 Cost of `partial_sort`

**Statement.** Selecting the $k$ smallest of $n$ elements in sorted order costs about $n \log_2 k$ comparisons.

**Derivation.**

1. Build a max-heap of the first $k$ elements: $O(k)$.
2. For each of the remaining $n - k$ elements compare with the heap's maximum (the largest of the $k$ best so far): if the new element is not smaller, discard it ($1$ comparison); otherwise replace the maximum and sift down ($\le 2\log_2 k$ comparisons).
3. Worst case (every element enters the heap): $(n - k)\cdot 2\log_2 k$; in the typical case most elements are rejected after one comparison.
4. Finally `sort_heap` on the $k$ elements costs $O(k \log k)$.
5. Total $O(n \log k)$.

**Interpretation.** When $k \ll n$ this is much cheaper than $O(n \log n)$; for $k = n$ it equals a heap sort.

**Worked check.** $n = 10^6$, $k = 10$: $n \log_2 k \approx 3.3 \cdot 10^6$ against $n \log_2 n \approx 19.9 \cdot 10^6$, about six times fewer comparisons. For Program 1 ($n = 10$, $k = 3$) the first three outputs were `0 1 2`.

### 4.5 Why the erase-remove idiom is linear and stable

**Statement.** `remove_if` over $n$ elements makes exactly $n$ predicate calls and at most $n$ moves, preserving the order of the kept elements.

**Derivation (loop invariant).**

1. Maintain two indices, a read index $r$ and a write index $w \le r$. Invariant: positions $[0, w)$ contain, in original order, exactly the kept elements among the first $r$ examined.
2. Initially $r = w = 0$: the invariant holds trivially.
3. At each step test $a_r$: if kept, move it to position $w$ and increment $w$ (the invariant extends by one element at the end, so the order is preserved); if removed, do nothing. Increment $r$ in both cases.
4. At the end $r = n$: positions $[0, w)$ hold all kept elements in order and $w = n - k$; the return value is the iterator at $w$.
5. Each element causes one predicate call and at most one move: $n$ calls, $\le n$ moves.

For `unique`, the invariant compares each new element with the last element *kept*, $n - 1$ comparisons in all.

**Interpretation.** The idiom needs one pass and no extra memory, and the order of survivors is guaranteed; the *leftover* tail is unspecified because the algorithm never writes to positions $\ge w$.

**Worked check.** Program 4: for `4 1 4 4 2 2 3 1` with `remove_if(x == 4)`: reads 8 elements, writes the five kept values `1 2 2 3 1` to positions $0..4$, so $w = 5$ (printed); positions 5 to 7 still hold the original `2 3 1`, exactly the tail shown by the program.

### 4.6 Fold order, associativity and the accumulator type

**Statement.** `accumulate` computes one specific bracketing, and every partial result is converted to the type of `init`; `reduce` equals it only for associative and commutative operations.

**Derivation.**

1. For $\oplus$ = integer addition: $(a \oplus b) \oplus c = a \oplus (b \oplus c)$ and $a \oplus b = b \oplus a$, so every bracketing and order give the same sum.
2. For $\oplus$ = subtraction: $(10 - 3) - 2 = 5$, but $10 - (3 - 2) = 9$ and $(2 - 3) - 10 = -11$ for a different order. Hence the result of any parallel or reordered reduction is not determined.
3. For string concatenation, which is associative but *not commutative*, a reordering gives a different string; so `reduce` is also wrong for it.
4. Accumulator type: with `init` of type `int` the recurrence is $s_i = \mathrm{int}(s_{i-1} + a_i)$, where the conversion truncates toward zero. For $a_i = 0.5$: $s_1 = \mathrm{int}(0.5) = 0$, and so on: $s_4 = 0$. With $\mathrm{init} = 0.0$: $s_4 = 2.0$.

**Interpretation.** Write `0.0` for double sums, `0LL` for sums that may exceed the `int` range, and use `reduce` only when the operation qualifies.

**Worked check.** Program 5: `accumulate(..., 0)` printed `0` and `accumulate(..., 0.0)` printed `2`; the fold of `10 3 2` with `minus` printed 5 (the left fold) against the alternative grouping 9.

### 4.7 Cost of a lazy pipeline

**Statement.** Producing the first $k$ outputs of `filter | transform | take(k)` examines the prefix of the source up to and including the *next* match after the $k$-th one.

**Derivation.**

1. `take(k)` counts the elements it hands out; to deliver the $k$-th it pulls one element from `transform`, which pulls one from `filter`, which scans the source to the $k$-th match, calling the predicate once per element examined.
2. The range-`for` loop then increments the iterator. Incrementing the iterator of `take` advances the underlying `transform` iterator, which advances the `filter` iterator, which scans to the *next* match (or the end) before `take` can compare its count with $k$ and report the end.
3. The transformation is called once per element delivered, $k$ times in all, since the read-ahead only searches, it does not transform.
4. So if the $j$-th element of the source is the $k$-th match and the next match is at position $j'$, the predicate is called $j'$ times and the transformation $k$ times.

**Interpretation.** The pipeline never touches the rest of the data (for 10 million elements it still examines a short prefix), but the one-element read-ahead is real and matters when the predicate has side effects.

**Worked check.** Program 7: `5 12 7 20 3 18 9 25 ...`: the third match 18 is at position 6, the next match 25 at position 8, so 8 predicate calls and 3 transformations were counted, as printed.

### 4.8 Reverse iterators and `base()`

**Statement.** If $r = \mathrm{reverse\_iterator}(i)$ then $r.\mathrm{base}() = i$ and $*r = *(i - 1)$; the element designated by $r$ is erased by `erase(std::next(r).base())`.

**Derivation.**

1. By definition `rbegin() = reverse_iterator(end())`, because `end()` is the first position that is *not* dereferenceable and cannot be the target of `*`; dereferencing a reverse iterator therefore reads `*(base - 1)`.
2. Let $r$ designate element $e$ at forward position $p$ (so $*r = *p$ and $r.\mathrm{base}() = p + 1$).
3. To erase $e$ we need the forward position $p$, which is $r.\mathrm{base}() - 1$. Since `reverse_iterator` supports `+`, write $r.\mathrm{base}() - 1 = (r + 1).\mathrm{base}()$, because $(r + 1)$ wraps $p$, giving base $= p$.
4. Hence `erase(std::next(r).base())` removes $e$; and after the erase, $r$ is invalid.

**Interpretation.** The off-by-one of reverse iterators is by design: it keeps `[rbegin, rend)` a valid half-open range mirrored over `[begin, end)`.

**Worked check.** Program 6: in `2 7 2 9` the reverse search for 2 found the last 2 (position 2 in forward terms, wrapped with base at position 3); `erase(next(r).base())` removed it and left `2 7 9`.



---

## 5. Executable Models (C++)

All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` without warnings; the outputs shown were captured from real runs.

### 5.1 The sort family

**Pseudocode.**

```text
stable_sort(records by grade): merge sort, ties keep input order
partial_sort(first, mid, last): k-heap over the range, then sort it
nth_element(first, nth, last): quickselect around a pivot
is_sorted(first, last): every neighbour pair is in order
count comparisons by wrapping the comparator in a counter
```

```cpp
#include <algorithm>
#include <cmath>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>

struct Rec {
    std::string name;
    int grade;
};

void show(const char* label, const std::vector<Rec>& v) {
    std::cout << label << ':';
    for (const Rec& r : v) std::cout << ' ' << r.name << r.grade;
    std::cout << '\n';
}

int main() {
    std::vector<Rec> v{{"ann", 2}, {"bob", 1}, {"cat", 2},
                       {"dan", 1}, {"eve", 2}, {"fay", 1}};
    auto by_grade = [](const Rec& a, const Rec& b) {
        return a.grade < b.grade;
    };
    auto s = v;
    std::stable_sort(s.begin(), s.end(), by_grade);
    show("stable_sort by grade", s);
    std::cout << "stable keeps ann<cat<eve and bob<dan<fay\n";

    std::vector<int> a{9, 4, 7, 1, 8, 2, 6, 3, 5, 0};
    auto b = a;
    std::partial_sort(b.begin(), b.begin() + 3, b.end());
    std::cout << "partial_sort k=3, first three sorted:";
    for (int i = 0; i < 3; ++i) std::cout << ' ' << b[i];
    std::cout << '\n';

    auto c = a;
    std::nth_element(c.begin(), c.begin() + 5, c.end());
    std::cout << "nth_element(5): c[5]=" << c[5]
              << " all before <= it: "
              << std::all_of(c.begin(), c.begin() + 5,
                             [&](int x) { return x <= c[5]; })
              << " all after >= it: "
              << std::all_of(c.begin() + 6, c.end(),
                             [&](int x) { return x >= c[5]; })
              << '\n';

    std::cout << "is_sorted before/after sort: "
              << std::is_sorted(a.begin(), a.end());
    std::sort(a.begin(), a.end(), std::greater<>{});
    std::cout << ' '
              << std::is_sorted(a.begin(), a.end(),
                                std::greater<>{})
              << " (descending)\n";

    // Count the comparisons std::sort makes on 1000 shuffled
    // values.
    std::vector<int> big(1000);
    for (int i = 0; i < 1000; ++i) big[i] = (i * 7919) % 1009;
    long cmp = 0;
    std::sort(big.begin(), big.end(), [&](int x, int y) {
        ++cmp;
        return x < y;
    });
    double lower = std::lgamma(1001.0) / std::log(2.0);
    std::cout << "sort of 1000: " << cmp << " comparisons; "
              << "log2(1000!) = " << static_cast<long>(lower)
              << "\n";
}
```

*Output:*

```text
stable_sort by grade: bob1 dan1 fay1 ann2 cat2 eve2
stable keeps ann<cat<eve and bob<dan<fay
partial_sort k=3, first three sorted: 0 1 2
nth_element(5): c[5]=5 all before <= it: 1 all after >= it: 1
is_sorted before/after sort: 0 1 (descending)
sort of 1000: 11320 comparisons; log2(1000!) = 8529
```

**Reading the output.** Records with equal grades keep their input order after `stable_sort`. `partial_sort` puts the three smallest values in order at the front and leaves the rest unspecified. After `nth_element(5)`, element 5 is in its sorted position, with everything before it not greater and everything after it not smaller. The comparison counter reports 11 320 for `sort` on 1000 values, against the lower bound of 8529 (Section 4.1).

**Complexity and edge cases.** `sort`, `stable_sort`: $O(n \log n)$ (the second needs $O(n)$ extra memory to reach this); `partial_sort`: $O(n \log k)$; `nth_element`: $O(n)$ on average. A comparator that is not a strict weak ordering (for example `<=`) is undefined behaviour; an empty range is valid for all of them.

### 5.2 Binary search and linear search

**Pseudocode.**

```text
lower_bound(v, x): first position with v[i] >= x, else end
upper_bound(v, x): first position with v[i] > x, else end
count of x = upper_bound - lower_bound
floor(x) = element before upper_bound(x), if it exists
find_if(v, p): scan left to right, stop at the first p true
```

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

struct Quote {
    std::string sym;
    double px;
};

int main() {
    std::vector<int> v{10, 20, 20, 20, 30, 40, 50};
    auto lo = std::lower_bound(v.begin(), v.end(), 20);
    auto hi = std::upper_bound(v.begin(), v.end(), 20);
    std::cout << "lower_bound(20) index " << (lo - v.begin())
              << ", upper_bound(20) index " << (hi - v.begin())
              << ", count of 20 = " << (hi - lo) << '\n';
    auto [a, b] = std::equal_range(v.begin(), v.end(), 20);
    std::cout << "equal_range gives the same pair: "
              << (a == lo && b == hi) << '\n';
    std::cout << "binary_search 30: "
              << std::binary_search(v.begin(), v.end(), 30)
              << ", 35: "
              << std::binary_search(v.begin(), v.end(), 35)
              << '\n';

    // Keep a sorted vector sorted: insert at lower_bound.
    v.insert(std::lower_bound(v.begin(), v.end(), 35), 35);
    std::cout << "after inserting 35:";
    for (int x : v) std::cout << ' ' << x;
    std::cout << '\n';

    // Largest element <= 33 (floor): step back from upper_bound.
    auto ub = std::upper_bound(v.begin(), v.end(), 33);
    std::cout << "floor(33) = " << *(ub - 1) << '\n';

    // Searching records by a key of a different type.
    std::vector<Quote> q{{"AAPL", 190.5},
                         {"IBM", 170.0},
                         {"MSFT", 410.0},
                         {"NVDA", 480.0}};
    auto it = std::lower_bound(
        q.begin(), q.end(), std::string("MSFT"),
        [](const Quote& e, const std::string& key) {
            return e.sym < key;
        });
    std::cout << "lower_bound by symbol: " << it->sym << ' '
              << it->px << '\n';

    // Linear searches.
    std::vector<int> w{3, 8, 8, 2, 9, 5};
    auto f1 = std::find(w.begin(), w.end(), 9);
    auto f2 = std::find_if(w.begin(), w.end(),
                           [](int x) { return x > 8; });
    auto f3 = std::find_if_not(w.begin(), w.end(),
                               [](int x) { return x < 8; });
    auto f4 = std::adjacent_find(w.begin(), w.end());
    std::vector<int> pat{2, 9};
    auto f5 =
        std::search(w.begin(), w.end(), pat.begin(), pat.end());
    std::cout << "find 9 at " << (f1 - w.begin())
              << ", find_if >8 at " << (f2 - w.begin()) << '\n';
    std::cout << "find_if_not <8 at " << (f3 - w.begin())
              << ", adjacent_find at " << (f4 - w.begin())
              << '\n';
    std::cout << "search {2,9} at " << (f5 - w.begin()) << '\n';
    auto none = std::find(w.begin(), w.end(), 77);
    std::cout << "find 77 == end: " << (none == w.end()) << '\n';
    std::cout << "any_of >8: "
              << std::any_of(w.begin(), w.end(),
                             [](int x) { return x > 8; })
              << ", all_of >1: "
              << std::all_of(w.begin(), w.end(),
                             [](int x) { return x > 1; })
              << ", none_of <0: "
              << std::none_of(w.begin(), w.end(),
                              [](int x) { return x < 0; })
              << '\n';
}
```

*Output:*

```text
lower_bound(20) index 1, upper_bound(20) index 4, count of 20 = 3
equal_range gives the same pair: 1
binary_search 30: 1, 35: 0
after inserting 35: 10 20 20 20 30 35 40 50
floor(33) = 30
lower_bound by symbol: MSFT 410
find 9 at 4, find_if >8 at 4
find_if_not <8 at 1, adjacent_find at 1
search {2,9} at 3
find 77 == end: 1
any_of >8: 1, all_of >1: 1, none_of <0: 1
```

**Reading the output.** For `10 20 20 20 30 40 50` the value 20 occupies indices 1 to 3, so `lower_bound` gives 1, `upper_bound` gives 4 and the count is 3. Inserting 35 at its `lower_bound` position kept the vector sorted. The heterogeneous comparator found a `Quote` by symbol alone. The linear searches return the first match, and `end()` signals a miss.

**Complexity and edge cases.** Binary searches: $O(\log n)$ comparisons on sorted data; linear searches: $O(n)$. Edge cases: value larger than all elements (result is `end()`), value smaller than all (result is `begin()`), empty range, and a range not sorted by the same comparator.

### 5.3 `transform`, `copy` and friends

**Pseudocode.**

```text
transform(in, out, f): out[i] = f(in[i]) for each i
copy_if(in, out, p): write in[i] to out only when p(in[i])
copy_n(in, n, out): copy exactly n elements
copy_backward(first, last, d_last): copy right-to-left, so an
    overlap towards the right is safe
```

```cpp
#include <algorithm>
#include <iostream>
#include <iterator>
#include <numeric>
#include <string>
#include <vector>

int main() {
    std::vector<int> v(6);
    std::iota(v.begin(), v.end(), 1);  // 1 2 3 4 5 6

    // unary transform: write to a different range
    std::vector<int> sq(v.size());
    std::transform(v.begin(), v.end(), sq.begin(),
                   [](int x) { return x * x; });
    // binary transform: combine two ranges
    std::vector<int> sums(v.size());
    std::transform(v.begin(), v.end(), sq.begin(), sums.begin(),
                   [](int x, int y) { return x + y; });
    // in-place transform: output iterator equals the input
    std::transform(v.begin(), v.end(), v.begin(),
                   [](int x) { return -x; });
    std::ostream_iterator<int> out(std::cout, " ");
    std::cout << "squares:  ";
    std::copy(sq.begin(), sq.end(), out);
    std::cout << "\nx + x*x:  ";
    std::copy(sums.begin(), sums.end(), out);
    std::cout << "\nnegated:  ";
    std::copy(v.begin(), v.end(), out);
    std::cout << '\n';

    // copy_if into an empty vector needs back_inserter
    std::vector<int> big;
    std::copy_if(sq.begin(), sq.end(), std::back_inserter(big),
                 [](int x) { return x > 10; });
    std::cout << "copy_if >10 (" << big.size() << " items):";
    for (int x : big) std::cout << ' ' << x;
    std::cout << '\n';

    // copy_n and copy_backward (overlapping ranges)
    std::vector<int> d(8, 0);
    std::copy_n(sq.begin(), 3, d.begin());
    std::cout << "copy_n 3:";
    for (int x : d) std::cout << ' ' << x;
    std::cout << '\n';
    std::copy_backward(d.begin(), d.begin() + 3, d.begin() + 5);
    std::cout << "copy_backward shifts right by 2:";
    for (int x : d) std::cout << ' ' << x;
    std::cout << '\n';

    // the classic bug: writing past the end of an empty
    // destination
    std::vector<int> room;
    room.resize(3);
    std::copy_n(sq.begin(), 3, room.begin());
    std::cout << "resize first, then copy: size=" << room.size()
              << '\n';

    // transform strings, generate and fill
    std::vector<std::string> words{"gcc", "clang", "gdb"};
    std::vector<std::size_t> lens;
    std::transform(words.begin(), words.end(),
                   std::back_inserter(lens),
                   [](const std::string& s) { return s.size(); });
    std::cout << "lengths:";
    for (auto n : lens) std::cout << ' ' << n;
    int k = 0;
    std::vector<int> g(5);
    std::generate(g.begin(), g.end(), [&] { return k += 3; });
    std::fill(g.begin() + 1, g.begin() + 3, -1);
    std::cout << "\ngenerate+fill:";
    for (int x : g) std::cout << ' ' << x;
    std::cout << '\n';
    std::for_each(g.begin(), g.end(), [](int& x) { x *= 2; });
    std::cout << "for_each *2:";
    for (int x : g) std::cout << ' ' << x;
    std::cout << '\n';
}
```

*Output:*

```text
squares:  1 4 9 16 25 36 
x + x*x:  2 6 12 20 30 42 
negated:  -1 -2 -3 -4 -5 -6 
copy_if >10 (3 items): 16 25 36
copy_n 3: 1 4 9 0 0 0 0 0
copy_backward shifts right by 2: 1 4 1 4 9 0 0 0
resize first, then copy: size=3
lengths: 3 5 3
generate+fill: 3 -1 -1 12 15
for_each *2: 6 -2 -2 24 30
```

**Reading the output.** `transform` produced squares, sums of two ranges, and in-place negation. `copy_if` through a `back_inserter` grew an empty vector to exactly the three matching elements. `copy_n` into a pre-sized vector left the remaining zeros untouched, and `copy_backward` shifted the prefix to the right without corrupting the source.

**Complexity and edge cases.** All are $O(n)$ with one function call per element. Edge cases: an output range that is too short (undefined behaviour; use an inserter), `copy` with an output that overlaps the input on its right (use `copy_backward`), and an empty input.

### 5.4 `remove`, `replace`, `unique` and `partition`

**Pseudocode.**

```text
remove_if(first, last, p):
    w = first
    for r in [first, last):
        if not p(*r): *w = move(*r); ++w
    return w            // new logical end; the size is unchanged
erase(w, last)          // the container shrinks
unique: same loop, keep *r only if it differs from the last kept
```

```cpp
#include <algorithm>
#include <iostream>
#include <vector>

void show(const char* label, const std::vector<int>& v) {
    std::cout << label << ':';
    for (int x : v) std::cout << ' ' << x;
    std::cout << "  (size " << v.size() << ")\n";
}

int main() {
    std::vector<int> v{4, 1, 4, 4, 2, 2, 3, 1};
    show("start", v);

    // remove_if only moves; the size is unchanged until erase
    auto w = v;
    auto new_end = std::remove_if(w.begin(), w.end(),
                                  [](int x) { return x == 4; });
    std::cout << "remove_if returned index "
              << (new_end - w.begin()) << '\n';
    show("after remove_if", w);
    w.erase(new_end, w.end());
    show("after erase", w);

    // C++20 does both steps in one call
    auto u = v;
    auto n = std::erase_if(u, [](int x) { return x % 2 == 0; });
    std::cout << "erase_if removed " << n << " even values\n";
    show("odd values", u);

    // replace and replace_if
    auto r = v;
    std::replace(r.begin(), r.end(), 4, 40);
    std::replace_if(
        r.begin(), r.end(), [](int x) { return x < 3; }, 0);
    show("replaced", r);

    // unique removes only ADJACENT duplicates
    auto k = v;
    auto e1 = std::unique(k.begin(), k.end());
    k.erase(e1, k.end());
    show("unique without sort", k);
    auto m = v;
    std::sort(m.begin(), m.end());
    m.erase(std::unique(m.begin(), m.end()), m.end());
    show("sort + unique", m);

    // partition: evens first (order not preserved),
    // stable_partition
    auto p = v;
    auto mid = std::partition(p.begin(), p.end(),
                              [](int x) { return x % 2 == 0; });
    std::cout << "partition: " << (mid - p.begin())
              << " evens, first group all even: "
              << std::all_of(p.begin(), mid,
                             [](int x) { return x % 2 == 0; })
              << '\n';
    auto q = v;
    std::stable_partition(q.begin(), q.end(),
                          [](int x) { return x % 2 == 0; });
    show("stable_partition", q);
    std::vector<int> s{1, 2, 3, 4, 5, 6, 7, 8};
    auto pp = std::partition_point(s.begin(), s.end(),
                                   [](int x) { return x < 5; });
    std::cout << "partition_point of x<5 at index "
              << (pp - s.begin()) << '\n';
    std::rotate(s.begin(), s.begin() + 3, s.end());
    show("rotate left by 3", s);
    std::reverse(s.begin(), s.end());
    show("reverse", s);
}
```

*Output:*

```text
start: 4 1 4 4 2 2 3 1  (size 8)
remove_if returned index 5
after remove_if: 1 2 2 3 1 2 3 1  (size 8)
after erase: 1 2 2 3 1  (size 5)
erase_if removed 5 even values
odd values: 1 3 1  (size 3)
replaced: 40 0 40 40 0 0 3 0  (size 8)
unique without sort: 4 1 4 2 3 1  (size 6)
sort + unique: 1 2 3 4  (size 4)
partition: 5 evens, first group all even: 1
stable_partition: 4 4 4 2 2 1 3 1  (size 8)
partition_point of x<5 at index 4
rotate left by 3: 4 5 6 7 8 1 2 3  (size 8)
reverse: 3 2 1 8 7 6 5 4  (size 8)
```

**Reading the output.** After `remove_if` the vector still had 8 elements, with the five kept values at the front and an unspecified tail; only `erase` brought the size to 5. `std::erase_if` did both in one call. `unique` without a prior sort removed only adjacent repeats; `sort`, `unique`, `erase` gave the distinct values. `partition` separated the evens without fixing their order, `stable_partition` preserved it, and `partition_point` located the boundary by binary search.

**Complexity and edge cases.** `remove`, `unique`, `partition`: $O(n)$; `stable_partition`: $O(n)$ with a buffer; `partition_point`: $O(\log n)$. Edge cases: nothing matches (the new end equals `end()`), everything matches (the new end equals `begin()`), and never reading the unspecified tail.

### 5.5 Numeric algorithms

**Pseudocode.**

```text
accumulate(first, last, init, op):
    s = init
    for x in range: s = op(s, x)
    return s
reduce: same result only if op is associative and commutative
count_if: n = number of x with p(x) true
partial_sum: out[i] = a[0] + ... + a[i]
```

```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>

int main() {
    std::vector<double> v{0.5, 0.5, 0.5, 0.5};
    std::cout << "accumulate with init 0   (int):    "
              << std::accumulate(v.begin(), v.end(), 0) << '\n';
    std::cout << "accumulate with init 0.0 (double): "
              << std::accumulate(v.begin(), v.end(), 0.0) << '\n';

    std::vector<int> n{1, 2, 3, 4, 5};
    std::cout << "sum=" << std::accumulate(n.begin(), n.end(), 0)
              << " product="
              << std::accumulate(n.begin(), n.end(), 1,
                                 std::multiplies<>{})
              << '\n';

    std::vector<std::string> w{"a", "b", "c"};
    std::cout << "join: "
              << std::accumulate(
                     w.begin(), w.end(), std::string(">"),
                     [](std::string acc, const std::string& s) {
                         return acc + s + ",";
                     })
              << '\n';

    // reduce may group the operands in any order: use it only
    // with an associative and commutative operation.
    std::cout << "reduce sum="
              << std::reduce(n.begin(), n.end(), 0) << '\n';
    std::vector<int> d{10, 3, 2};
    std::cout << "accumulate(minus) from 10: "
              << std::accumulate(d.begin() + 1, d.end(), d[0],
                                 std::minus<>{})
              << " ; ((10-3)-2) = " << ((10 - 3) - 2)
              << " ; (10-(3-2)) = " << (10 - (3 - 2)) << '\n';

    std::cout << "count=" << std::count(n.begin(), n.end(), 3)
              << " count_if(odd)="
              << std::count_if(n.begin(), n.end(),
                               [](int x) { return x % 2 == 1; })
              << '\n';

    std::vector<int> a{1, 2, 3}, b{4, 5, 6};
    std::cout << "dot product (inner_product)="
              << std::inner_product(a.begin(), a.end(), b.begin(),
                                    0)
              << " transform_reduce="
              << std::transform_reduce(a.begin(), a.end(),
                                       b.begin(), 0)
              << '\n';

    std::vector<int> ps(n.size());
    std::partial_sum(n.begin(), n.end(), ps.begin());
    std::vector<int> df(n.size());
    std::adjacent_difference(ps.begin(), ps.end(), df.begin());
    std::cout << "partial_sum:";
    for (int x : ps) std::cout << ' ' << x;
    std::cout << "\nadjacent_difference of that:";
    for (int x : df) std::cout << ' ' << x;
    std::cout << '\n';

    std::vector<int> m{7, 2, 9, 2, 9};
    auto [lo, hi] = std::minmax_element(m.begin(), m.end());
    std::cout << "min " << *lo << " at " << (lo - m.begin())
              << ", max " << *hi << " at " << (hi - m.begin())
              << " (first min, last max)\n";
    std::cout << "max_element returns first of equals: index "
              << (std::max_element(m.begin(), m.end()) -
                  m.begin())
              << '\n';
}
```

*Output:*

```text
accumulate with init 0   (int):    0
accumulate with init 0.0 (double): 2
sum=15 product=120
join: >a,b,c,
reduce sum=15
accumulate(minus) from 10: 5 ; ((10-3)-2) = 5 ; (10-(3-2)) = 9
count=1 count_if(odd)=3
dot product (inner_product)=32 transform_reduce=32
partial_sum: 1 3 6 10 15
adjacent_difference of that: 1 2 3 4 5
min 2 at 1, max 9 at 4 (first min, last max)
max_element returns first of equals: index 2
```

**Reading the output.** With an integer `init` the four additions of 0.5 are lost (result 0), and with `0.0` the sum is 2. The left fold of `minus` from 10 gives 5, whereas the other bracketing gives 9, which is why `reduce` is not suitable for `minus`. `transform_reduce` and `inner_product` agree on the dot product, `partial_sum` and `adjacent_difference` are inverses, and `minmax_element` reports the first smallest and the last largest element.

**Complexity and edge cases.** All $O(n)$. Edge cases: an empty range returns `init`, integer overflow in the accumulator (use `long long`), and floating-point sums that differ slightly under reordering.

### 5.6 Iterator adapters

**Pseudocode.**

```text
reverse_iterator(i): *r means *(i - 1); r.base() is i
back_inserter(c): assignment calls c.push_back(value)
front_inserter(c): assignment calls c.push_front(value)
inserter(c, pos): assignment calls c.insert(pos, value)
istream_iterator<T>: read a T from the stream on each ++
move_iterator(i): *m yields an rvalue, so copy becomes move
```

```cpp
#include <algorithm>
#include <deque>
#include <iostream>
#include <iterator>
#include <list>
#include <sstream>
#include <string>
#include <vector>

int main() {
    std::vector<int> v{1, 2, 3, 4, 5};

    // reverse_iterator and base()
    auto r = v.rbegin();
    std::cout << "*rbegin = " << *r
              << ", *(rbegin+1) = " << *(r + 1) << '\n';
    auto fwd = r.base();
    std::cout << "rbegin().base() == end(): " << (fwd == v.end())
              << ", *(base()-1) = " << *(fwd - 1) << '\n';
    // erase the last element equal to 2 via a reverse iterator
    std::vector<int> t{2, 7, 2, 9};
    auto rit = std::find(t.rbegin(), t.rend(), 2);
    t.erase(std::next(rit).base());
    std::cout << "erase last 2 via reverse_iterator:";
    for (int x : t) std::cout << ' ' << x;
    std::cout << '\n';

    // inserters
    std::deque<int> dq;
    std::copy(v.begin(), v.end(), std::front_inserter(dq));
    std::cout << "front_inserter reverses order:";
    for (int x : dq) std::cout << ' ' << x;
    std::cout << '\n';
    std::list<int> li{100, 200};
    std::copy(v.begin(), v.begin() + 2,
              std::inserter(li, std::next(li.begin())));
    std::cout << "inserter in the middle:";
    for (int x : li) std::cout << ' ' << x;
    std::cout << '\n';

    // stream iterators
    std::istringstream in("12 7 30 4");
    std::vector<int> nums((std::istream_iterator<int>(in)),
                          std::istream_iterator<int>());
    std::cout << "read " << nums.size() << " ints from a stream:";
    std::copy(nums.begin(), nums.end(),
              std::ostream_iterator<int>(std::cout, ","));
    std::cout << '\n';

    // move_iterator: steal elements instead of copying
    std::vector<std::string> src{"alpha", "beta"};
    std::vector<std::string> dst(
        std::make_move_iterator(src.begin()),
        std::make_move_iterator(src.end()));
    std::cout << "after move: dst[0]=" << dst[0] << ", src[0] is "
              << (src[0].empty() ? "empty" : "still full")
              << '\n';

    // advance, distance, next, prev
    auto it = v.begin();
    std::advance(it, 3);
    std::cout << "advance 3 -> " << *it
              << ", distance to begin = "
              << std::distance(v.begin(), it) << ", prev -> "
              << *std::prev(it) << ", next(it) -> "
              << *std::next(it) << '\n';
}
```

*Output:*

```text
*rbegin = 5, *(rbegin+1) = 4
rbegin().base() == end(): 1, *(base()-1) = 5
erase last 2 via reverse_iterator: 2 7 9
front_inserter reverses order: 5 4 3 2 1
inserter in the middle: 100 1 2 200
read 4 ints from a stream:12,7,30,4,
after move: dst[0]=alpha, src[0] is empty
advance 3 -> 4, distance to begin = 3, prev -> 3, next(it) -> 5
```

**Reading the output.** The first two lines confirm that `*rbegin` is the last element and `rbegin().base()` equals `end()`. The erase through `std::next(r).base()` removed the last 2 and not the first. `front_inserter` reversed the order of insertion, `inserter` placed the new elements in the middle, the stream iterator parsed four integers, and the move iterator emptied the source.

**Complexity and edge cases.** Adapters add $O(1)$ per step. Edge cases: a reverse iterator is invalidated by the erase, `front_inserter` needs a container with `push_front` (not `vector`), and an `istream_iterator` stops silently at the first parse failure.

### 5.7 Ranges and views (C++20)

**Pseudocode.**

```text
view = recipe(source, filter p, transform f, take k)
for x in view:                 // pulls one element at a time
    next element of take <- transform <- filter <- source
ranges::sort(r, comp, proj): sort r by comp(proj(a), proj(b))
```

```cpp
#include <algorithm>
#include <iostream>
#include <ranges>
#include <string>
#include <vector>

namespace rv = std::views;

struct Emp {
    std::string name;
    int salary;
};

int main() {
    std::vector<int> v{5, 12, 7, 20, 3, 18, 9, 25, 14, 1};

    // A lazy pipeline: nothing runs until we iterate.
    int pred_calls = 0, map_calls = 0;
    auto pipeline = v | rv::filter([&](int x) {
                        ++pred_calls;
                        return x > 10;
                    }) |
                    rv::transform([&](int x) {
                        ++map_calls;
                        return x * 2;
                    }) |
                    rv::take(3);
    std::cout << "built pipeline: filter calls=" << pred_calls
              << " transform calls=" << map_calls << '\n';
    std::cout << "result:";
    for (int x : pipeline) std::cout << ' ' << x;
    std::cout << "\nafter iterating: filter calls=" << pred_calls
              << " transform calls=" << map_calls << '\n';

    // An infinite range, made finite by take
    auto squares = rv::iota(1) |
                   rv::transform([](int x) { return x * x; }) |
                   rv::filter([](int x) { return x % 2 == 1; }) |
                   rv::take(4);
    std::cout << "first odd squares:";
    for (int x : squares) std::cout << ' ' << x;
    std::cout << '\n';

    // views compose with take_while, drop, reverse
    std::cout << "drop 2, reverse, take 3:";
    for (int x : v | rv::drop(2) | rv::reverse | rv::take(3))
        std::cout << ' ' << x;
    std::cout << '\n';

    // range algorithms and projections
    std::vector<Emp> staff{{"ann", 52}, {"bob", 71}, {"cat", 60}};
    std::ranges::sort(staff, std::greater<>{}, &Emp::salary);
    std::cout << "sorted by salary desc:";
    for (const Emp& e : staff) std::cout << ' ' << e.name;
    std::cout << '\n';
    auto it = std::ranges::find(staff, "cat", &Emp::name);
    std::cout << "find by projection: " << it->salary << '\n';
    std::cout << "ranges::count_if > 55: "
              << std::ranges::count_if(
                     staff, [](int s) { return s > 55; },
                     &Emp::salary)
              << '\n';

    // a view does not own its elements: it observes the vector
    auto evens = v | rv::filter([](int x) { return x % 2 == 0; });
    v[0] = 100;
    std::cout << "view sees the change: first even is "
              << *evens.begin() << '\n';
    auto [mn, mx] = std::ranges::minmax(v);
    std::cout << "ranges::minmax: " << mn << ' ' << mx << '\n';
}
```

*Output:*

```text
built pipeline: filter calls=0 transform calls=0
result: 24 40 36
after iterating: filter calls=8 transform calls=3
first odd squares: 1 9 25 49
drop 2, reverse, take 3: 1 14 25
sorted by salary desc: bob cat ann
find by projection: 60
ranges::count_if > 55: 2
view sees the change: first even is 100
ranges::minmax: 1 100
```

**Reading the output.** Building the pipeline called nothing (0 and 0); iterating it gave `24 40 36` with 8 predicate calls and 3 transformations (Section 4.7). `iota(1)` is infinite and `take` cut it to four values. The projection `&Emp::salary` replaced a hand-written comparator, and the filter view reflected the change `v[0] = 100` made after it was created.

**Complexity and edge cases.** Each pulled element costs $O(1)$ per stage. Edge cases: a view that outlives its source (dangling), a `filter_view` that is not `const`-iterable, and using a temporary range with an algorithm that returns an iterator (`ranges::dangling`).

## 6. Worked Examples and Problem Solving

### Worked Example 1: Tracing `lower_bound` and `upper_bound` by hand

**Problem.** Find the range of the value 20 in a sorted array and count the comparisons, using the halving loop of libstdc++.

**Given.** $a = [10, 20, 20, 20, 30, 40, 50, 60]$, $n = 8$, target $x = 20$.

**Required.** `lower_bound`, `upper_bound`, the count of 20s and the comparisons made.

**Concept.** `lower_bound` keeps a window `(first, len)`: with `half = len/2` and `mid = first + half`, if `a[mid] < x` the window becomes `(mid+1, len-half-1)`, otherwise `(first, half)`. `upper_bound` is the same with the test `x < a[mid]` choosing the left half.

**Approach.** Run both loops, recording each probe.

**Solution.** `lower_bound(20)`:

| Step | first | len | half | mid | $a[\mathrm{mid}]$ | $a[\mathrm{mid}] < 20$? | New window |
|---|---|---|---|---|---|---|---|
| 1 | 0 | 8 | 4 | 4 | 30 | no | (0, 4) |
| 2 | 0 | 4 | 2 | 2 | 20 | no | (0, 2) |
| 3 | 0 | 2 | 1 | 1 | 20 | no | (0, 1) |
| 4 | 0 | 1 | 0 | 0 | 10 | yes | (1, 0) |

The loop ends with `first = 1` after 4 comparisons. `upper_bound(20)`:

| Step | first | len | half | mid | $a[\mathrm{mid}]$ | $20 < a[\mathrm{mid}]$? | New window |
|---|---|---|---|---|---|---|---|
| 1 | 0 | 8 | 4 | 4 | 30 | yes | (0, 4) |
| 2 | 0 | 4 | 2 | 2 | 20 | no | (3, 1) |
| 3 | 3 | 1 | 0 | 3 | 20 | no | (4, 0) |

The loop ends with `first = 4` after 3 comparisons.

**Answer.** `lower_bound` is index 1, `upper_bound` is index 4, so there are $4 - 1 = 3$ copies of 20; the searches took 4 and 3 comparisons.

**Interpretation.** Both are within the bound $\lceil \log_2 9 \rceil = 4$ of Section 4.2. `equal_range` returns the pair (1, 4) and `binary_search` would answer true because the range is non-empty.

### Worked Example 2: De-duplicating with and without sorting

**Problem.** Remove the duplicates from a vector using `unique`, and show why the sort matters.

**Given.** $v = [3, 3, 1, 2, 2, 3]$.

**Required.** The result of `unique` + `erase` directly, and after `sort`.

**Concept.** `unique` keeps an element if it differs from the last kept element (Section 4.5).

**Approach.** Trace the kept list for both inputs.

**Solution.** Without sorting: keep 3; the second 3 equals the last kept, skip; 1 differs, keep; 2 differs, keep; the second 2 is skipped; the final 3 differs from the last kept 2, keep. Result $[3, 1, 2, 3]$ after `erase`, with $n - 1 = 5$ comparisons. With sorting: `sort` gives $[1, 2, 2, 3, 3, 3]$; keep 1; keep 2; skip 2; keep 3; skip 3; skip 3. Result $[1, 2, 3]$.

**Answer.** $[3, 1, 2, 3]$ without the sort (3 still appears twice), $[1, 2, 3]$ with it.

**Interpretation.** `unique` only compares neighbours. If the original order of first occurrences matters, a sort is not allowed and a hash set or a `std::set` of seen values must be used instead.

### Worked Example 3: `stable_partition` and `partition_point`

**Problem.** Split the values at the threshold 5 and locate the boundary by binary search.

**Given.** $v = [5, 2, 8, 1, 9, 4]$ and $\mathrm{pred}(x) = (x < 5)$.

**Required.** The stable partition, the returned point, and the probes of `partition_point`.

**Concept.** `stable_partition` keeps both groups in their original order; `partition_point` finds the first element for which the predicate is false in a partitioned range.

**Approach.** Collect the elements satisfying `pred` in order, then the others.

**Solution.** The satisfying elements, in input order, are $2, 1, 4$; the others are $5, 8, 9$. The result is $[2, 1, 4, 5, 8, 9]$ and the returned point is index 3. A plain `partition` is also correct with $\{1, 2, 4\}$ in the first three places in any order. Now `partition_point` on the stable result, with the halving window as in Worked Example 1:

| Step | first | len | mid | $v[\mathrm{mid}]$ | pred | New window |
|---|---|---|---|---|---|---|
| 1 | 0 | 6 | 3 | 5 | false | (0, 3) |
| 2 | 0 | 3 | 1 | 1 | true | (2, 1) |
| 3 | 2 | 1 | 2 | 4 | true | (3, 0) |

**Answer.** Partition point 3 after 3 predicate calls.

**Interpretation.** A linear scan would use 4 predicate calls to find the boundary; for large inputs the difference is $O(n)$ against $O(\log n)$, but the range must already be partitioned.

### Worked Example 4: The accumulator type and partial sums

**Problem.** Sum a vector of doubles correctly and show what an integer `init` does.

**Given.** $d = [1.5, 2.5, 3.0]$.

**Required.** `accumulate(d, 0)`, `accumulate(d, 0.0)`, `partial_sum`, and the number of elements above 2.

**Concept.** Each step stores $s_i = \mathrm{conv}(s_{i-1} + a_i)$ in the type of `init` (Section 4.6).

**Approach.** Evaluate the recurrence with truncation toward zero for the integer case.

**Solution.** With `int` init: $s_1 = \mathrm{int}(0 + 1.5) = 1$; $s_2 = \mathrm{int}(1 + 2.5) = \mathrm{int}(3.5) = 3$; $s_3 = \mathrm{int}(3 + 3.0) = 6$. With `0.0`: $s_1 = 1.5$, $s_2 = 4.0$, $s_3 = 7.0$. `partial_sum` yields $[1.5, 4.0, 7.0]$. `count_if(x > 2)` counts 2.5 and 3.0, so 2.

**Answer.** 6 (wrong), 7.0 (right), $[1.5, 4.0, 7.0]$, 2.

**Interpretation.** The integer version silently lost $1.0$. `reduce` with `+` on these exactly representable doubles would also give 7.0, but only because the values are exact in binary.

### Worked Example 5: Counting calls in a lazy pipeline

**Problem.** Predict the number of predicate and transformation calls of a view pipeline.

**Given.** $v = [4, 9, 2, 11, 6, 15, 8]$; pipeline `v | filter(x > 5) | transform(x * x) | take(2)`, iterated once with a range-`for`.

**Required.** The output, the filter calls and the transform calls.

**Concept.** Section 4.7: the filter runs up to the next match after the last element delivered.

**Approach.** Walk through the source with a position counter.

**Solution.** The loop begins: the filter examines 4 (call 1, fails) and 9 (call 2, passes); the transform squares it: 81 (transform call 1). The loop increments: the filter examines 2 (call 3, fails) and 11 (call 4, passes): 121 (transform call 2). The loop increments again: `take` has delivered 2 elements, but moving the underlying iterator first makes the filter examine 6 (call 5, passes; it is not transformed because `take` is finished once its count reaches 2, and the transformation is lazy).

**Answer.** Output `81 121`, filter calls 5, transform calls 2 (this was confirmed by running the program).

**Interpretation.** Elements 15 and 8 were never looked at; had `take(2)` been `take(3)`, the loop would have continued to 15. The read-ahead of one element is why the count is 5, not 4.

---

## 7. Comparative Analysis

### 7.1 Sorting and selection algorithms

| Aspect | `sort` | `stable_sort` | `partial_sort` | `nth_element` |
|---|---|---|---|---|
| Result | fully ordered | fully ordered, ties in input order | first $k$ ordered, rest unspecified | element at position $k$ correct, partitioned around it |
| Method | introsort (quick + heap + insertion) | merge sort | heap of size $k$ | quickselect (introselect) |
| Time | $O(n \log n)$ | $O(n \log n)$ with buffer | $O(n \log k)$ | $O(n)$ average |
| Extra memory | $O(\log n)$ stack | $O(n)$ | $O(1)$ | $O(1)$ |
| Stable | no | yes | no | no |
| Use when | everything is needed in order | ties must keep their order (multi-key sorts in passes) | a ranked top list | a median or a percentile, or the $k$ best without order |

The most common confusion is between `partial_sort` and `nth_element`: the first delivers an *ordered* prefix at $O(n \log k)$; the second delivers the *right set* in the prefix, unordered, at $O(n)$. Sort the prefix afterwards if an order is needed (`nth_element` followed by `sort` of the first $k$ costs $O(n + k \log k)$).

### 7.2 Searching

| Aspect | `find` / `find_if` | `binary_search`, `lower_bound`, `upper_bound`, `equal_range` | Container lookup (`set::find`, `unordered_set::find`) |
|---|---|---|---|
| Precondition | none | sorted by the same ordering | none (the container maintains it) |
| Cost | $O(n)$ | $O(\log n)$ comparisons | $O(\log n)$ or $O(1)$ average |
| Result | iterator, or `end()` | bool, position, or both bounds | iterator |
| Range queries (count in $[a, b)$) | no | yes (two bounds) | `set`: yes, with bounds; hash: no |
| Memory behaviour | sequential, cache-friendly | jumping, but compact | pointer-based or hashed |

### 7.3 Removing elements

| Approach | Container | Effect | Cost |
|---|---|---|---|
| `remove_if` + `erase` | vector, deque, string | removes in one pass, keeps order | $O(n)$ |
| `std::erase_if(c, p)` (C++20) | most containers | same, one call | $O(n)$ |
| `list::remove_if` | list | unlinks nodes, no moves | $O(n)$ |
| `erase` in a loop | vector | each erase shifts the tail | $O(n^2)$ |
| swap with last, `pop_back` | vector, order irrelevant | $O(1)$ per element | $O(1)$ each |
| `remove_if` alone | any | does not shrink the container | $O(n)$ |

### 7.4 Classic algorithms versus ranges

| Aspect | Iterator-pair algorithm | `std::ranges` algorithm | View pipeline |
|---|---|---|---|
| Call | `std::sort(v.begin(), v.end())` | `std::ranges::sort(v)` | `v | views::filter(p) | views::take(3)` |
| Projection | write a comparator | `proj` argument | lambda in the adaptor |
| Temporary containers | needed between steps | needed between steps | none |
| Evaluation | eager | eager | lazy |
| Safe against dangling | no | yes (`ranges::dangling`) | the user must keep the source alive |
| Standard | C++98 and later | C++20 | C++20 |

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: a sorted catalogue index

An online shop keeps its product records in a `std::vector` sorted by SKU after each nightly import. A lookup uses `std::lower_bound` with a heterogeneous comparator (record against SKU string), and "all variants of one SKU prefix" use `equal_range`. Compared with a `std::map`, the sorted vector has no per-node allocation, is contiguous (so the binary-search probes and the scan of equal-range results are cache-friendly), and is cheaper to copy and serialise. The price is that an insertion shifts the tail, which is acceptable because changes arrive in nightly batches (sort the batch, then `std::inplace_merge` it into the main vector in $O(n)$).

### 8.2 Case study: a percentile report with `nth_element`

A service reports the 95th percentile of response sizes for each minute. The sample has up to a few million values, and only one order statistic is needed. Instead of sorting, the code calls `std::nth_element(v.begin(), v.begin() + idx, v.end())` with `idx = ceil(0.95 * n) - 1` and reads `v[idx]`: expected $O(n)$ instead of $O(n \log n)$. The vector is reused for the next percentile (the data are already partially ordered, which helps further selections) and `nth_element` modifies the order, so the caller works on a copy when the original order matters. Several percentiles can be found by calling `nth_element` on progressively smaller sub-ranges.

### 8.3 Case study: a lazy sensor-data pipeline

A monitoring tool reads a very large file of sensor readings and must show the first five readings that are above a threshold, converted to engineering units. A classic implementation first copies the matches into a vector and then transforms them, touching the whole file. The ranges version, `readings | views::filter(above) | views::transform(convert) | views::take(5)`, stops at the fifth match plus one read-ahead (Section 4.7). With a lazily parsed source (a custom view or an `istream_view`) the file is not even read beyond that point. The designer must keep the source alive for the life of the view and treat the view as single-pass.

### 8.4 Case study: building a batch of distinct IDs

A batch job gathers customer IDs from several files into one vector, then needs the distinct IDs in sorted order and a count per ID. The code appends all IDs, calls `std::sort`, then uses a loop over `std::equal_range` (or `std::upper_bound` to skip each run) to produce `(id, count)` pairs, with `unique` + `erase` for the plain distinct list. The result is $O(n \log n)$ in total and uses one contiguous vector; a hash map would be $O(n)$ on average but allocates heavily and does not give the sorted order for free.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Calling `remove` or `remove_if` and believing the container is smaller. The algorithm only moves the kept elements forward and returns the new end; the size is unchanged and the tail holds unspecified values. Always `erase(new_end, end)` (or use `std::erase_if` in C++20).

> **Watch Out:** Using a comparator that is not a strict weak ordering, typically `<=` instead of `<`. It may crash or loop in `sort`. A related slip is expecting `sort` to keep equal elements in their input order: that is guaranteed only by `stable_sort`.

> **Watch Out:** Calling `binary_search`, `lower_bound`, `upper_bound` or `equal_range` on data that are not sorted (or sorted with a different comparator than the one passed). The answer is meaningless. They also do not make a `std::list` or `std::set` fast through iterator-based calls: the comparisons are logarithmic, but the iterator steps are linear (use the member `set::lower_bound`).

> **Watch Out:** Writing `std::accumulate(v.begin(), v.end(), 0)` over doubles, which truncates each partial sum to `int`; and using `std::reduce` with a non-associative or non-commutative operation (`minus`, string concatenation), whose result is unspecified. Pass `0.0` and check the algebra of the operation.

> **Watch Out:** Copying into a destination that is too small (`std::copy(a.begin(), a.end(), out.begin())` on an empty vector) is undefined behaviour; the algorithm does not resize. Use `std::back_inserter`, or resize first. Overlapping ranges are another trap: use `copy_backward` when the destination starts inside the source on its right side.

> **Watch Out:** Expecting `unique` to remove all duplicates without sorting (it removes only *adjacent* ones), and dereferencing the result of `find` without comparing it with `end()`. Both give silently wrong or undefined results.

> **Watch Out:** Treating a view as a container. A view does not own its data, so it must not outlive the source (a view over a temporary vector dangles). A `filter_view` caches its first position, so the source must not change after the first `begin()`; and, being lazy, a view re-runs its predicates every time it is iterated, and `take` after `filter` examines one element beyond the last delivered.

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Definition and concept).** What is the difference between `std::sort` and `std::stable_sort`? When is the stable version needed, and what does it cost?

**Solution.** Both sort a random-access range in $O(n \log n)$ comparisons with a strict weak ordering. `sort` (introsort) gives no promise about elements that compare equal; `stable_sort` (merge sort) preserves their original relative order, but needs $O(n)$ extra memory to reach $O(n \log n)$ (with less memory it falls back to $O(n \log^2 n)$). Stability is required when sorting in several passes by different keys: sort first by the minor key, then `stable_sort` by the major key, and the minor order survives inside each major group (Program 1 sorted records by grade and kept the input order inside each grade). It is also required whenever the order of equal elements carries meaning, such as arrival order. If the comparator already contains all keys, a total order, `sort` is enough and faster.

**Question 2 (Algorithm selection with numbers).** A vector holds $n = 100\,000$ numbers. Which algorithm should be used for (a) the 5 smallest values in order, (b) the median, (c) all values in order? Estimate the comparisons.

**Solution.** (a) `partial_sort` with $k = 5$: about $n \log_2 k = 100\,000 \cdot 2.32 \approx 2.3 \cdot 10^5$ comparisons. (b) `nth_element` at the middle position: expected $O(n)$, at most about $8n = 8 \cdot 10^5$ by the bound of Section 4.3, typically $2n$ to $3n$; it does not sort, so the median is `v[n/2]` and, for even $n$, the other middle value is the maximum of the first half. (c) `sort`: about $n \log_2 n \approx 100\,000 \cdot 16.6 = 1.66 \cdot 10^6$. The selection algorithms are 2 to 7 times cheaper, and the gap widens with $n$ because the sort has an extra $\log n$ factor.

**Question 3 (Code review).** Find the faults.

```text
// (a)
std::remove_if(v.begin(), v.end(), is_bad);
std::cout << v.size();           // expects the new size
// (b)
auto it = std::unique(w.begin(), w.end());   // w = {3, 1, 3, 1}
// expects the distinct values {3, 1}
// (c)
std::vector<int> out;
std::copy(in.begin(), in.end(), out.begin());
```

**Solution.** (a) The return value is discarded and no `erase` follows, so the size is unchanged and the tail has unspecified values. Fix: `v.erase(std::remove_if(...), v.end());`. (b) The data have no adjacent duplicates, so `unique` removes nothing (it returns `end()`); distinct values need `sort` first (giving $\{1, 3\}$), or a set when the order must be kept. (c) The destination is empty, so the writes go past its end: undefined behaviour. Fix: `std::back_inserter(out)`, or `out.resize(in.size())`, or `out.reserve` together with an inserter.

**Question 4 (Rewrite with ranges).** Rewrite with C++20 ranges: sort a vector of `Emp{name, salary}` by salary, descending, and then find the first employee earning below 50.

**Solution.**

```text
std::ranges::sort(staff, std::greater<>{}, &Emp::salary);
auto it = std::ranges::find_if(staff, [](int s) { return s < 50; },
                               &Emp::salary);
```

The third argument is a projection: the comparator `std::greater<>` sees `a.salary` and `b.salary` only, and the predicate of `find_if` is applied to the salary only. The call takes the container instead of two iterators and returns an iterator that is compared with `staff.end()`. As the vector is sorted descending, the first salary below 50 marks the boundary, and `std::ranges::partition_point` could find it in $O(\log n)$.

**Question 5 (Prediction).** For `v = {1, 2, 3, 4, 5}` and `auto r = v.rbegin();` give `*r`, `*(r + 2)`, `*r.base()` safe or not, and the vector after `v.erase(std::next(r).base());`.

**Solution.** `*r` is 5 (`rbegin` wraps `end`, and it shows `*(end - 1)`). `*(r + 2)` is 3. `r.base()` equals `v.end()`, so `*r.base()` is undefined behaviour (it must not be dereferenced). `std::next(r)` shows 4 and its `base()` is the forward position of 5 minus 0, that is the position of 5; wait: `std::next(r).base() = (r + 1).base() = end - 1`, the position of the element 5. Therefore the erase removes the element that `r` itself shows (5), not 4: the rule of Section 4.8 is that `erase(std::next(r).base())` erases the element *shown by `r`*. The vector becomes $\{1, 2, 3, 4\}$.

**Question 6 (Validity of `reduce`).** For which of these may `std::reduce` replace `std::accumulate`: (a) integer sum, (b) integer maximum with `std::max`, (c) subtraction, (d) string concatenation, (e) floating-point sum?

**Solution.** The operation must be associative and commutative. (a) Yes. (b) Yes: `max` is both. (c) No: subtraction is neither (Section 4.6 gave 5 against 9). (d) No: concatenation is associative but not commutative, so a reordering changes the string. (e) Allowed by the interface, but the result may differ in the last digits from the sequential sum because rounding makes floating-point addition only approximately associative; acceptable when a small relative error is tolerated, not when a bit-exact result is required.

---

## 11. Independent Practice Questions

1. A record has a department (ascending), a salary (descending) and a name (ascending). Write one comparator, using `std::tie`, that sorts a vector of records by all three keys with a single `std::sort`. Show how the same order can be reached with two or three `stable_sort` passes, and say in which situation stability is truly required. For a list of $10^6$ records, which algorithm gives the ten best-paid records and which gives the median salary, and what are their complexities?

2. A sorted vector holds event times. Using only standard algorithms, explain how to (a) count the events in the half-open interval $[t_1, t_2)$, (b) insert a new event and keep the vector sorted, (c) test whether an event exists at exactly time $t$, and (d) find the nearest event not earlier than $t$. State the cost of each and compare with using a `std::list` for the same task.

3. For the vector $v = \{6, 2, 6, 6, 5, 5, 1, 2\}$, give the contents after each of: (a) `v.erase(std::remove_if(..., odd), v.end())`; (b) `sort`, `unique`, `erase`; (c) `stable_partition` with the predicate $x > 3$, and the possible contents after `partition`; (d) `std::rotate` so that the element at index 2 becomes the first. Give the returned iterators as indices where relevant.

4. A `vector<string>` called `lines` is processed by `lines | views::filter(starts_with_hash) | views::transform(length) | views::take(3)`. For an input of seven lines, of which the first, third, fourth, sixth and seventh start with `#`, state how many times the filter predicate and the transform function are called during one loop over the result. Then write the equivalent with `copy_if` and `transform` into temporary vectors and compare the work done.

5. For $n = 65\,536$ values, compute the information-theoretic minimum number of comparisons for sorting, using Stirling's approximation. Then estimate and compare the comparisons of a full `sort`, of `partial_sort` with $k = 32$, and of `nth_element`, and say when each is the right tool.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Meaning |
|---|---|
| Algorithm | function template working on iterator ranges $[first, last)$; never changes a container's size |
| Strict weak ordering | irreflexive, asymmetric, transitive, with transitive equivalence; use `<`, never `<=` |
| Projection | function applied to each element before a `ranges` algorithm compares or tests it |
| View | non-owning, $O(1)$-copyable, lazy range |
| Sentinel | end marker that need not be an iterator of the same type (C++20) |

### 12.2 Complexity and properties

| Algorithm | Cost | Stable | Needs sorted input | Min. iterator |
|---|---|---|---|---|
| `sort` | $O(n \log n)$ | no | no | random access |
| `stable_sort` | $O(n \log n)$, $O(n)$ memory | yes | no | random access |
| `partial_sort` | $O(n \log k)$ | no | no | random access |
| `nth_element` | $O(n)$ average | no | no | random access |
| `lower_bound`, `upper_bound`, `equal_range`, `binary_search` | $O(\log n)$ comparisons | n/a | yes | forward |
| `find`, `find_if`, `count_if`, `accumulate` | $O(n)$ | n/a | no | input |
| `remove`, `remove_if`, `unique` | $O(n)$ | yes | `unique`: effectively | forward |
| `partition` / `stable_partition` | $O(n)$ | no / yes | no | bidirectional / bidirectional |
| `partition_point` | $O(\log n)$ | n/a | partitioned | forward |
| `reduce` | $O(n)$ | n/a | no | input |

### 12.3 Formulas and rules

| Item | Formula or rule | Symbols |
|---|---|---|
| Comparison-sort bound | $\lceil \log_2 n! \rceil \approx n \log_2 n - 1.4427\,n$ | $n$ elements |
| Binary search | $\le \lceil \log_2 (n+1) \rceil$ comparisons | $n$ sorted elements |
| Quickselect | expected $\le 8n$, typically $2n$ to $3n$ | $n$ elements |
| `partial_sort` | about $n \log_2 k$ | $k$ elements kept |
| Count of value | `upper_bound - lower_bound` | sorted range |
| Left fold | $s_i = s_{i-1} \oplus a_i$ | $s_0$ = init |
| Reverse iterator | $*r = *(r.\mathrm{base}() - 1)$ | $r$ reverse iterator |
| Erase through `r` | `erase(std::next(r).base())` | |
| Pipeline cost | predicate calls until the next match after the last delivered | views |

### 12.4 Steps to remember

- Erase-remove: `v.erase(std::remove_if(v.begin(), v.end(), p), v.end());`, or `std::erase_if(v, p);` in C++20.
- De-duplicate: `sort`, then `v.erase(std::unique(v.begin(), v.end()), v.end());`.
- Copy into an empty container: `std::back_inserter`.
- Sum doubles: `std::accumulate(b, e, 0.0)`.
- Median: `std::nth_element`; top $k$ in order: `partial_sort`.
- Search sorted data: `lower_bound`, and compare with `end()` and with the value.

### 12.5 Traps

- `remove` without `erase`; `unique` without `sort`; searching unsorted data.
- `<=` as a comparator; assuming `sort` is stable.
- Integer `init` in `accumulate`; non-associative `reduce`.
- Dereferencing `end()`; too small an output range; dangling views.
- `r.base()` points one past the element shown by `r`.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** The algorithms are the third leg of the STL after the containers (topic 7) and the iterator and function-object machinery (topic 6): the container decides which iterator category is available, and the category decides which algorithm is cheap. The complexity arguments connect to the analysis of algorithms (topic 9), sorting and selection are the subject of data-structures courses, and the lazy-evaluation ideas of views connect to functional programming and to stream processing. The move iterators and the output-range rules link back to move semantics and object lifetime (topics 2 and 3), and ranges build on the concepts of C++20 (topic 4).

**Established references.** ISO C++ standard, clauses on algorithms, iterators and ranges (`[algorithms]`, `[iterators]`, `[ranges]`); the cppreference.com pages for `<algorithm>`, `<numeric>` and `<ranges>`; Scott Meyers, *Effective STL* (items on algorithms and the erase-remove idiom); Nicolai Josuttis, *The C++ Standard Library*; Cormen, Leiserson, Rivest and Stein, *Introduction to Algorithms* (lower bounds, quickselect, heaps). *(Established knowledge.)*

**Optional advanced material *(supplementary)*.** Execution policies (`std::execution::par`, needing a parallel backend such as TBB with libstdc++); `std::ranges::to`, `views::zip` and `views::enumerate` (C++23); introsort and introselect implementation details; `std::inplace_merge` and `std::merge`; `std::set_union` and the other set algorithms on sorted ranges; `std::next_permutation`.
