# STL Containers

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** A container is a storage strategy with a price list. A `vector` is a row of lockers in one hallway: finding locker number 7 is instant and walking along the row is fast, but making room in the middle means shifting everyone. A `list` is a treasure hunt where each locker holds the address of the next: inserting is just rewriting two notes, but you must follow the trail to find anything. A `map` is a library catalogue kept in sorted order, a hash table is a coat-check where a ticket number tells you the hook directly, and the adaptors (`stack`, `queue`, `priority_queue`) are rules about *who may be served next*. Choosing a container means choosing which operations should be cheap.

**Scope.** This is topic 7 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the ten bullets of "STL Containers": `vector` and `array`; `deque`, `list` and `forward_list`; `map` and `multimap`; `set` and `multiset`; `unordered_map` and `unordered_set`; hash functions and collisions; load factor and rehashing; flat associative containers; the `stack` and `queue` adaptors; and `priority_queue` with heaps. It builds on topic 6 (iterators, categories, invalidation, templates, comparators) and topic 4 (move semantics). Algorithms over these containers are topic 8, and the full complexity theory and cache behaviour are topics 9 and 10. All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, libstdc++, x86-64 Linux) and run. Values that belong to the library implementation (growth factors, bucket counts, chunk sizes) are labelled as such. `std::flat_map` and `std::flat_set` are C++23 and are not available in GCC 13, so the flat container of Section 5.6 is a hand-written sorted-vector model *(supplementary for the C++23 names)*.

---

## 1. Introduction and Overview

**What the topic is about.** The sequence containers (`vector`, `array`, `deque`, `list`, `forward_list`), the ordered associative containers (`map`, `multimap`, `set`, `multiset`), the hash-based unordered containers, the sorted-vector "flat" alternatives, and the container adaptors (`stack`, `queue`, `priority_queue`) together with the heap algorithms that implement the last.

**Why it matters.** The container decides the asymptotic cost, the memory layout and the invalidation behaviour of almost every operation in a program. A wrong choice (a `list` where a `vector` would do, a `map` where a hash table is needed, a poor hash function) costs factors of ten to a hundred, which no later micro-optimisation recovers.

**Problem addressed.** No single data structure is best for all access patterns: arrays give $O(1)$ indexing but $O(n)$ middle insertion; linked structures give $O(1)$ relinking but $O(n)$ search; trees give ordered access in $O(\log n)$; hash tables give $O(1)$ average lookup without order. The STL offers one tuned implementation of each with documented guarantees.

**Relevance within the roadmap.** Topic 8 runs algorithms on these containers; topic 9 analyses their complexity; topic 10 explains why contiguous containers win in practice; the networking and pricing topics use `unordered_map`, `map` and `priority_queue` directly (order books, event queues, caches).

**Prerequisites.** Topic 6 (iterator categories and invalidation, comparators, templates), topic 4 (move semantics, structured bindings, `emplace`), topic 3 (heap memory, ownership).

**Overview of the components.**

```mermaid
flowchart TD
    A["STL containers"] --> S["Sequence"]
    A --> O["Ordered associative"]
    A --> U["Unordered associative"]
    A --> F["Flat associative"]
    A --> D["Adaptors"]
    S --> S1["vector, array<br/>deque, list, forward_list"]
    O --> O1["map, multimap<br/>set, multiset"]
    U --> U1["unordered_map, unordered_set<br/>hash function, load factor, rehash"]
    F --> F1["sorted vector: flat_map, flat_set"]
    D --> D1["stack, queue<br/>priority_queue (heap)"]
```

*Figure 1. Topic hierarchy. The ten bullets group into five families, distinguished by memory layout and by whether elements are kept in order.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 `vector` and `array`

**Definition.** A **`std::vector<T>`** is a sequence container that stores its elements contiguously in a dynamically allocated array which grows as needed. A **`std::array<T, N>`** is a fixed-size sequence container whose $N$ elements live inside the object itself (no heap allocation); $N$ is a compile-time constant.

**Intuition.** `array` is a plain C array with a proper interface (`size()`, iterators, copy by value). `vector` is that same array plus a *size* and a *capacity*, so it can add elements at the end, reallocating to a larger block when the reserved room runs out.

**Purpose and significance.** Contiguous storage gives $O(1)$ random access, the best cache behaviour of any container and pointer compatibility with C APIs (`v.data()`). It is the default container: choose another one only for a specific reason.

**Detailed explanation.** A `vector` holds three pointers (24 bytes on this platform: the beginning, the end of the elements and the end of the storage). `size()` is the number of elements, `capacity()` the number that fit without reallocation. `reserve(n)` raises the capacity without creating elements (Program 1: after `reserve(10)`, size 0 and capacity 10); `resize(n)` creates or destroys elements; `shrink_to_fit()` *requests* that the capacity drop to the size (it became 5 here); `clear()` destroys the elements but keeps the capacity. `operator[]` does no range check, while `at(i)` throws `std::out_of_range` (Program 1 caught it). `push_back` is amortised $O(1)$ (topic 6, Section 4.2); `insert` and `erase` in the middle are $O(n)$ because the tail must shift (inserting 99 at index 2 and erasing the first element are visible in the output). Adding at the end may reallocate and then invalidates every iterator, pointer and reference. A two-dimensional grid is usually stored as one vector with the index `row * cols + col` (Program 1: `grid[1][2]` is `grid[1 * 4 + 2]` $= 6$). `std::array` has no capacity: its size is part of its type, `sizeof` is $N \cdot \mathrm{sizeof}(T)$ (16 bytes for four `int`s, against 24 for any vector) and copying it copies all elements, so the copy is independent. **`std::vector<bool>`** is a special space-optimised specialization that packs one bit per element; its `operator[]` returns a *proxy object*, not a `bool&`, so `auto x = flags[1]` does not give a `bool` and `&flags[1]` does not compile (Section 9).

**Types and classifications.**

| Property | `std::vector<T>` | `std::array<T, N>` | C array `T[N]` |
|---|---|---|---|
| Size | dynamic | fixed at compile time | fixed |
| Storage | heap | inside the object (stack or member) | inside the object |
| Copy | deep, $O(n)$ | deep, $O(N)$ | not assignable as a whole |
| Knows its size | yes | yes | no (decays to pointer) |
| Bounds-checked access | `at()` | `at()` | no |
| Iterators | random access (contiguous) | random access (contiguous) | pointers |

| Operation on `vector` | Cost |
|---|---|
| `v[i]`, `at(i)`, `front()`, `back()` | $O(1)$ |
| `push_back`, `emplace_back` | amortised $O(1)$ |
| `pop_back` | $O(1)$ |
| `insert`, `erase` at position $k$ | $O(n - k)$ |
| `find` (unsorted) | $O(n)$ |
| `reserve(n)` | $O(\text{size})$ if it reallocates |

**Formulation.** The address of element $i$ is
$$\mathrm{addr}(v[i]) = \mathrm{addr}(v[0]) + i \cdot \mathrm{sizeof}(T),$$
and for a row-major matrix stored in a vector with $C$ columns, element $(r, c)$ is at index $r \cdot C + c$. *Legend:* $i$ index; $\mathrm{sizeof}(T)$ element size in bytes; $r$, $c$ row and column; $C$ number of columns. *Meaning:* indexing is one multiplication and one addition, with no pointer chasing. *Reasoning:* the elements are adjacent in memory. *Assumptions:* $0 \le i < \mathrm{size}$ (not checked by `[]`); $r < R$ and $c < C$. *Use:* implementing grids and understanding iterator arithmetic. *Example:* $(r, c) = (1, 2)$ with $C = 4$ gives index $6$, which is the value printed in Program 1.

**Short example.**

```text
std::vector<int> v;
v.reserve(100);          // one allocation, no element yet
v.push_back(7);          // size 1, capacity 100
std::array<int, 3> a{1, 2, 3};   // no heap allocation
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph V["vector object (3 pointers)"]
      B["begin"]
      E["end"]
      C["end of storage"]
    end
    B --> H0["heap block: [10][20][30][40][50] ... spare capacity"]
    E -.-> H0
    C -.-> H0
    subgraph A["array object"]
      X["[4][3][2][1] inside the object"]
    end
```

*Figure 2. Layout. The vector object is small and points at a heap block that contains the elements followed by unused capacity; the array holds its elements directly.*

**Practical relevance.** `vector` is the default for price series, order buffers and matrices; `array` for small fixed-size data such as coordinates, where avoiding the heap matters.

### 2.2 `deque`, `list` and `forward_list`

**Definition.** A **`std::deque<T>`** (double-ended queue) supports $O(1)$ insertion and removal at both ends and random access, and stores its elements in several fixed-size *chunks* indexed by a central table. A **`std::list<T>`** is a doubly linked list of separately allocated nodes. A **`std::forward_list<T>`** is a singly linked list with the smallest possible overhead.

**Intuition.** A `deque` is a bookcase made of several short shelves (chunks): adding a new shelf at either end never moves the existing books. A `list` is a chain of paper clips: each element is a node that knows its neighbour(s), so you can cut and splice the chain anywhere without moving elements, but you must walk the chain to reach position $k$.

**Purpose and significance.** `deque` fits queues and sliding windows (fast at both ends without the end-only restriction of `vector`). Lists offer *stable* iterators and references and $O(1)$ splicing, at the price of poor cache behaviour and a heap allocation per element.

**Detailed explanation.** In Program 2 the deque received `push_back(1..3)` and `push_front(1..3)` (as $-1, -2, -3$) and printed `-3 -2 -1 1 2 3`; `d[2]` is $-1$ because indexing is supported. A reference taken to `d[1]` stayed valid after further `push_back` and `push_front`: end insertions invalidate *iterators* but not *references* to elements, because elements never move (only the table of chunks may grow). By measuring the addresses of 1000 consecutive elements, the program found the first storage boundary after 128 elements: libstdc++ allocates 512-byte chunks, so a chunk holds $512 / \mathrm{sizeof}(\mathrm{int}) = 128$ ints (a library detail). For `list`, `sort()` is a member function (the algorithm `std::sort` needs random access), `unique()` removes *consecutive* duplicates (so it is applied after sorting), `remove(x)` erases every element equal to $x$, and `splice(pos, other)` moves all nodes of `other` before `pos` in $O(1)$ without copying: in the program `b` ended with `size() == 0` and `a` held `1 9 9 2 4 5`. `forward_list` has `push_front` and `insert_after` (it can only insert *after* a position, because there is no back pointer), has no `size()` member (to save space), and offers `reverse()`; the `forward_list` object occupies 8 bytes, against 24 for a `list` and 80 for a `deque` object (which holds the chunk-table pointer and two position iterators).

**Types and classifications.**

| Property | `deque` | `list` | `forward_list` |
|---|---|---|---|
| Storage | chunks plus index table | one heap node per element | one heap node per element |
| Random access `d[i]` | $O(1)$ | no | no |
| Insert or erase at either end | $O(1)$ | $O(1)$ | front only, $O(1)$ |
| Insert or erase in the middle (given iterator) | $O(n)$ | $O(1)$ | $O(1)$ (after position) |
| `size()` | $O(1)$ | $O(1)$ | not provided |
| Iterator category | random access | bidirectional | forward |
| Iterator invalidation | end insertion: iterators, not references | none (only erased node) | none (only erased node) |
| Per-element overhead | small (chunk) | two pointers plus allocator header | one pointer plus header |

**Formulation.** In a deque with chunk size $B$ elements and an offset $o$ of the first element in its chunk, element $i$ is found at
$$\mathrm{chunk} = \left\lfloor \frac{o + i}{B} \right\rfloor,\qquad \mathrm{slot} = (o + i) \bmod B.$$
*Legend:* $B$ elements per chunk (128 for `int` in libstdc++); $o$ number of unused slots before the first element in its chunk; $i$ logical index. *Meaning:* indexing is two arithmetic operations and two pointer loads (the table, then the chunk). *Reasoning:* the logical sequence is cut into blocks of $B$. *Assumptions:* $0 \le i < \mathrm{size}$. *Use:* explaining why deque indexing is slightly slower than vector indexing, yet $O(1)$. *Example:* with $B = 128$ and $o = 0$, element 128 is the first in the second chunk, which is the boundary measured in Program 2.

**Short example.**

```text
std::list<int> a{1, 4, 5}, b{9, 9, 2};
a.splice(std::next(a.begin()), b);   // O(1); b is now empty
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Deque
      M["chunk table"] --> K1["chunk 1: 128 ints"]
      M --> K2["chunk 2: 128 ints"]
      M --> K3["chunk 3 ..."]
    end
    subgraph List
      N1["1"] <--> N2["4"] <--> N3["5"]
    end
    subgraph ForwardList
      F1["2"] --> F2["99"] --> F3["3"]
    end
```

*Figure 3. Three layouts. The deque is a table of equal chunks; the list has two links per node, the forward list one.*

**Practical relevance.** A deque backs `std::stack` and `std::queue` by default; lists are justified mainly when iterator stability or splicing is required; in most benchmarks a `vector` beats a `list` even for middle insertions of moderate size, because of cache effects (topic 10).

### 2.3 `map` and `multimap`

**Definition.** A **`std::map<K, V>`** is an ordered associative container that stores unique keys, each with a mapped value, sorted by a comparator on the keys (default `std::less<K>`). A **`std::multimap<K, V>`** is the same but allows several elements with equivalent keys. Elements are of type `std::pair<const K, V>`.

**Intuition.** A map is a dictionary kept in alphabetical order: you can look a word up quickly, list all words in order, or ask for "the first word not before 'M'". A multimap is a dictionary in which a word may have several entries.

**Purpose and significance.** Ordered lookup in $O(\log n)$ plus ordered iteration and range queries (`lower_bound`, `upper_bound`, `equal_range`), which hash tables cannot offer. Typical uses are price ladders, event timelines and sorted indexes.

**Detailed explanation.** The implementation is a self-balancing binary search tree (a red-black tree in libstdc++): each element lives in a separately allocated node holding three pointers and a colour bit, so a pair of `int` and `char` (8 bytes) costs a node of more than 40 bytes. The tree stays balanced, so `find`, `insert` and `erase` are $O(\log n)$ (Section 4.1). The key is `const`: changing it would break the ordering, which is why the element type is `pair<const K, V>`. Insertion has several forms. `m.insert({k, v})` returns `pair<iterator, bool>` and does *nothing* if the key exists (Program 3: `inserted=0`, the old value 30 remained). `m[k]` returns a reference to the mapped value and **inserts a default-constructed value if the key is missing** (Program 3: `stock["TSLA"]` created an entry with value 0, so the size became 4). `m.at(k)` throws if the key is missing; `find(k)` returns `end()` if missing; `try_emplace(k, args...)` constructs the value only if the key is new. `lower_bound(k)` returns the first element with key $\ge k$ and `upper_bound(k)` the first element with key $> k$ (Program 3: for keys 10 to 40, `lower_bound(20)` is 20, `upper_bound(20)` is 30 and `lower_bound(25)` is 30). In a `multimap`, `equal_range(k)` returns the pair of iterators delimiting all entries with key $k$; they come out in insertion order (Program 3: alice's orders `5 9 2`), `count(k)` gives their number, and there is no `operator[]`. Since C++17, `extract` detaches a *node handle* so that a key can be changed and the node reinserted without copying the value (Program 3 renamed `IBM` to `IBM2`).

**Types and classifications.**

| Operation | `map` | `multimap` | Cost |
|---|---|---|---|
| `insert`, `emplace` | no effect if key exists | always inserts | $O(\log n)$ |
| `operator[]`, `at` | yes | no | $O(\log n)$ |
| `find` | one element or `end()` | some element with that key | $O(\log n)$ |
| `count(k)` | 0 or 1 | number of matches | $O(\log n + c)$ |
| `lower_bound`, `upper_bound`, `equal_range` | yes | yes | $O(\log n)$ |
| `erase(key)` | removes 0 or 1 | removes all with that key | $O(\log n + c)$ |
| Iteration | sorted by key | sorted by key | $O(n)$ total |

**Formulation.** A red-black tree with $n$ nodes has height $h$ bounded by
$$h \le 2 \log_2 (n + 1),$$
so every lookup visits at most $2\log_2(n+1)$ nodes. *Legend:* $n$ number of elements; $h$ height (longest root-to-leaf path in nodes). *Meaning:* the tree cannot degenerate into a chain. *Reasoning:* Section 4.1 derives it from the colouring rules. *Assumptions:* a correct red-black implementation (the standard does not mandate the structure, only the $O(\log n)$ bounds). *Use:* estimating lookup cost. *Example:* $n = 10^6$ gives $h \le 2 \cdot \log_2(1000001) \approx 39.9$, that is at most 39 comparisons.

**Short example.**

```text
std::map<std::string, int> m;
m["IBM"] = 30;                       // inserts, then assigns
auto r = m.insert({"IBM", 999});   // r.second false; stays 30
```

**Visual representation.**

```mermaid
flowchart TD
    N30["30"] --> N20["20"]
    N30 --> N40["40"]
    N20 --> N10["10"]
    N20 --> N25["25"]
    N40 --> N35["35"]
    N40 --> N50["50"]
```

*Figure 4. A binary search tree. Every key in a node's left subtree is smaller and every key in its right subtree larger, so a search discards half of the remaining tree at each step; `lower_bound(25)` follows 30, 20, 25.*

**Practical relevance.** Use a `map` when ordering matters (a price-level book, a time-indexed log) or when range queries are needed; use the unordered version for pure lookup.

### 2.4 `set` and `multiset`

**Definition.** A **`std::set<T>`** is an ordered associative container of unique elements, each element being its own key. A **`std::multiset<T>`** allows equivalent elements. Both keep the elements sorted by a comparator (default `std::less<T>`) and are implemented, like `map`, as balanced trees.

**Intuition.** A set is a guest list kept in order, with no duplicates; a multiset is a tally sheet that keeps repeats.

**Purpose and significance.** Membership tests, duplicate removal and ordered iteration in $O(\log n)$, and the set-algebra algorithms (`set_union`, `set_intersection`, `set_difference`) that run in linear time on sorted ranges.

**Detailed explanation.** The elements of a set are **immutable** (the iterator gives a `const T&`) because a modification could break the order; to change an element, erase it and insert the new value (or `extract` the node). The interface mirrors `map`: `insert` returns whether it succeeded, `find`, `count`, `lower_bound`, `upper_bound` and `equal_range` work as before. Program 3 inserted `{5, 1, 4, 1, 5, 9}` into a set and got size 4, while the multiset of the same values has size 6 and `count(5) == 2`. Two sorted sets can be combined with the algorithms of `<algorithm>`: `std::set_intersection` of `{1, 4, 5, 9}` and `{4, 5, 6, 7}` produced `4 5`. A custom ordering is the *second* template argument (`std::set<std::string, std::greater<>>` kept strings in descending order, so `*begin()` was `pear`). Equivalence rather than equality decides duplicates: two elements are the same if neither compares less than the other (topic 6, Section 4.1), so the comparator must be a strict weak ordering.

**Types and classifications.**

| Property | `set` | `multiset` | `map` | `multimap` |
|---|---|---|---|---|
| Duplicates | no | yes | keys unique | keys repeat |
| Stored | $T$ | $T$ | $(K, V)$ | $(K, V)$ |
| `operator[]` | no | no | yes | no |
| Element mutable | no | no | value only | value only |
| Typical use | membership, dedupe | counting with order | dictionary | one-to-many index |

**Formulation.** For sorted ranges of sizes $m$ and $n$, the set algorithms perform at most
$$2(m + n) - 1$$
comparisons (for `set_union` and `set_intersection`). *Legend:* $m$, $n$ sizes of the two input ranges. *Meaning:* one linear merge pass. *Reasoning:* the algorithm advances the iterator of the smaller current element, so each comparison consumes at least one element. *Assumptions:* both ranges sorted by the same comparator. *Use:* choosing sorted-merge set operations over repeated `find`. *Example:* $4 + 4$ elements need at most $15$ comparisons.

**Short example.**

```text
std::set<int> s{5, 1, 4, 1, 5, 9};   // 4 elements: 1 4 5 9
bool has4 = s.contains(4);           // C++20, O(log n)
```

**Visual representation.**

```mermaid
flowchart LR
    I["insert 5, 1, 4, 1, 5, 9"] --> S["set: 1 4 5 9<br/>duplicates rejected"]
    I --> M["multiset: 1 1 4 5 5 9<br/>duplicates kept"]
```

*Figure 5. The same input in a set and a multiset. Both iterate in sorted order; only the multiset keeps repeated values.*

**Practical relevance.** Deduplicating identifiers, maintaining sorted unique symbol lists, and finding the nearest key (`lower_bound`) in an ordered collection.

### 2.5 `unordered_map` and `unordered_set`

**Definition.** A **`std::unordered_map<K, V>`** and **`std::unordered_set<T>`** are associative containers implemented as **hash tables**: an element's position is computed from a **hash** of its key, so that lookup, insertion and erasure take $O(1)$ *on average*. They have no useful order. The `multi` variants allow equivalent keys.

**Intuition.** A hash table is a coat-check room. Instead of searching through all coats you convert your name into a hook number (the hash) and go straight to that hook. If two people map to the same hook (a *collision*), a short chain of coats hangs there and you check each one.

**Purpose and significance.** When the order of keys does not matter, hashing gives constant-time membership and lookup, which is why `unordered_map` is the default dictionary for counting, caching and indexing.

**Detailed explanation.** libstdc++ implements the table with **separate chaining**: an array of *buckets*, each the head of a singly linked chain of nodes, with all nodes also reachable in one global list. To find a key $k$ the table computes the hash $h = \mathrm{hash}(k)$, the bucket index $b = h \bmod m$, and then compares $k$ with the keys in that chain using the **equality predicate** (`std::equal_to<K>`). The interface mirrors the ordered one (`insert`, `emplace`, `find`, `at`, `operator[]`, `erase`, `count`, and `contains` since C++20), but the iteration order is **unspecified** and can change after any insertion (Program 4 therefore copied the entries to a vector and sorted them before printing the word counts `be=2 not=1 or=1 to=2`). There are no `lower_bound` or `upper_bound`, since no order exists. `operator[]` inserts a default value for a missing key, exactly as in `map`. The key must be hashable (`std::hash<K>` exists for integers, pointers, strings and a few other library types; for your own types you supply a hash, Section 2.6) and equality-comparable, and the two must agree: **equal keys must have equal hashes**. Because elements are nodes that never move, **pointers and references to elements remain valid** after a rehash (Program 4: the pointer taken to `m[1]` still read 10 after 200 insertions), whereas **iterators are invalidated** by a rehash.

**Types and classifications.**

| Operation | Average | Worst case | Note |
|---|---|---|---|
| `find`, `insert`, `erase`, `count` | $O(1)$ | $O(n)$ | worst case: all keys in one bucket |
| Iteration | $O(n + m)$ | same | visits buckets and nodes |
| `rehash`, `reserve` | $O(n)$ | $O(n)$ | rebuilds the bucket array |
| Memory | $n$ nodes plus $m$ buckets | | one allocation per node |

| Property | `map` / `set` | `unordered_map` / `unordered_set` |
|---|---|---|
| Order of iteration | sorted by key | unspecified |
| Lookup | $O(\log n)$ | $O(1)$ average |
| Requirements on key | strict weak ordering | hash and equality |
| Range queries | yes | no |
| Iterator category | bidirectional | forward |
| Worst-case lookup | $O(\log n)$ guaranteed | $O(n)$ possible |

**Formulation.** The bucket of a key is
$$b(k) = \mathrm{hash}(k) \bmod m,$$
and under the *simple uniform hashing* assumption the expected length of a chain is the **load factor** $\alpha = n/m$. *Legend:* $k$ key; $n$ number of elements; $m$ number of buckets; $b$ bucket index. *Meaning:* each key is equally likely to fall into any bucket, independently of the others. *Reasoning:* then each of the $n$ keys falls into a given bucket with probability $1/m$, so the expected chain length is $n/m$ (Section 4.2). *Assumptions:* a good hash function; $m$ adjusted so that $\alpha$ stays bounded. *Use:* estimating lookup cost. *Example:* Program 4 reports $\alpha \approx 0.79$ for 100 integers in 127 buckets.

**Short example.**

```text
std::unordered_map<std::string, int> freq;
for (const std::string& w : words) ++freq[w];  // O(1) each
```

**Visual representation.**

```mermaid
flowchart LR
    K["key 'be'"] -->|"hash, mod m"| B2["bucket 2"]
    B0["bucket 0"] --> C0["(empty)"]
    B1["bucket 1"] --> N1["'to' : 2"]
    B2 --> N2["'be' : 2"] --> N3["'or' : 1"]
    B3["bucket 3"] --> N4["'not' : 1"]
```

*Figure 6. Separate chaining. The key is reduced to a bucket number; the chain of that bucket (here two entries, a collision) is searched with the equality predicate.*

**Practical relevance.** Word counts, symbol-to-record maps, de-duplication, memoisation and caches. Prefer `reserve(n)` when the size is known.

### 2.6 Hash functions and collisions

**Definition.** A **hash function** maps a key to a fixed-width integer (`std::size_t`) so that equal keys give equal values and, ideally, different keys give values that look random. A **collision** occurs when two *different* keys land in the same bucket (they may have equal or different full hash values). A **`std::hash<K>`** specialization supplies the default hash for a type.

**Intuition.** A hash function is a deliberate scrambler: it should spread keys evenly over the buckets, as a shuffled deck spreads cards. A hash function that always returns the same number is legal but turns the hash table into a linked list.

**Purpose and significance.** The quality of the hash decides whether `unordered_map` is fast (chains of length about $\alpha$) or catastrophically slow (chains of length $n$). Collisions are unavoidable: with more keys than buckets, by the pigeonhole principle, some bucket holds two.

**Detailed explanation.** The standard library provides `std::hash` for integers (on libstdc++ the *identity*: `hash<int>(7) == 7`, Program 5), pointers, `std::string`, `std::string_view` and others. For a user-defined key type you must give the container two things: a hash function object (third template argument) and equality (`operator==` or the fourth argument). A good composite hash combines the hashes of all fields that take part in equality, with a mixing step so that `(x, y)` and `(y, x)` differ: the usual recipe is `h ^= hash(next) + 0x9e3779b97f4a7c15 + (h << 6) + (h >> 2)` (a `hash_combine`). Program 5 inserted the 400 points $(x, y)$, $0 \le x, y < 20$, into two maps. With the combining hash the 400 entries spread over 350 of the 541 buckets with a longest chain of 2. With a hash returning the constant 42, *all 400 went into one bucket*: 1 non-empty bucket, chain length 400, so each lookup compares up to 400 keys. Both maps returned correct results (`12`): a bad hash costs *speed*, not *correctness*. Collisions are resolved in libstdc++ by chaining; other designs (open addressing with linear probing, Robin Hood, Swiss tables) store elements in the array itself, giving better cache behaviour but not the reference stability of node-based chains. Hashes for sensitive input (user-supplied keys on a server) can be attacked with deliberately colliding keys; randomised or keyed hashes (SipHash) defend against that *(supplementary)*.

**Types and classifications.**

| Collision strategy | Idea | Examples | Stability of references |
|---|---|---|---|
| Separate chaining | a list of nodes per bucket | `std::unordered_map` (libstdc++, libc++, MSVC) | stable |
| Open addressing, linear probing | next free slot in the array | many third-party tables | not stable |
| Robin Hood / Swiss tables | probing with metadata | Abseil, Rust `HashMap` *(supplementary)* | not stable |

| Hash quality | Chain length | Lookup |
|---|---|---|
| Uniform, good | about $\alpha$ | $O(1)$ |
| Clustering | long chains in some buckets | degrades |
| Constant | $n$ | $O(n)$ |

**Formulation.** For $n$ keys hashed uniformly into $m$ buckets, the expected number of **colliding pairs** is
$$E[\text{pairs}] = \binom{n}{2}\cdot\frac{1}{m} = \frac{n(n-1)}{2m},$$
and the expected number of non-empty buckets is $m\bigl(1 - (1 - 1/m)^n\bigr) \approx m\,(1 - e^{-\alpha})$. *Legend:* $\binom{n}{2}$ number of key pairs; $1/m$ probability that a given pair falls into the same bucket; $\alpha = n/m$. *Meaning:* collisions grow with the square of the number of keys unless $m$ grows with $n$. *Reasoning:* linearity of expectation over all pairs; for the second formula, a given bucket is empty with probability $(1 - 1/m)^n$. *Assumptions:* independent, uniform hash values. *Use:* sizing tables and understanding the birthday paradox. *Example:* $n = 400$, $m = 541$ gives $400 \cdot 399 / (2 \cdot 541) \approx 147$ colliding pairs and about $541(1 - e^{-0.739}) \approx 283$ non-empty buckets for a *random* hash; the structured keys of Program 5 did better (350 non-empty), because the combined hash spreads regular patterns very evenly.

**Short example.**

```text
struct PointHash {
    std::size_t operator()(const Point& p) const {
        return std::hash<int>{}(p.x) * 31 + std::hash<int>{}(p.y);
    }
};
std::unordered_map<Point, int, PointHash> grid;
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Good["good hash, 400 keys"]
      G1["541 buckets<br/>350 used<br/>longest chain 2"]
    end
    subgraph Bad["constant hash, 400 keys"]
      B1["541 buckets<br/>1 used<br/>longest chain 400"]
    end
```

*Figure 7. Effect of the hash function on the same data and the same table size (the measured values of Program 5). The data structure is identical; only the spread of the keys differs.*

**Practical relevance.** Every custom key type used in an `unordered_map` needs a hash; the cost of a mistake is invisible in tests with a few keys and severe at scale.

### 2.7 Load factor and rehashing

**Definition.** The **load factor** is the average number of elements per bucket, $\alpha = n/m$. The container keeps it below a limit, the **maximum load factor** $\alpha_{\max}$ (default 1.0). **Rehashing** reallocates a larger bucket array and redistributes every element when an insertion would push $\alpha$ above $\alpha_{\max}$.

**Intuition.** It is the coat-check again: when the room is so full that every hook carries a pile of coats, the attendant builds a bigger room with more hooks and rehangs all the coats once. The occasional big move keeps everyday lookups quick.

**Purpose and significance.** Rehashing bounds the chain length by about $\alpha_{\max}$, preserving the $O(1)$ average cost, and makes insertion amortised $O(1)$ even though a single insertion can cost $O(n)$.

**Detailed explanation.** Program 4 printed the history of `bucket_count()` while inserting 1 to 100: the empty set had 1 bucket; the first insertion allocated 13 buckets; the table rehashed to 29 buckets when the 14th element was inserted (size $14 > 13 \cdot 1.0$), to 59 at size 30, and to 127 at size 60, ending with 100 elements, 127 buckets and $\alpha \approx 0.787$. libstdc++ picks prime bucket counts, growing roughly by a factor of two; the exact sequence is an implementation detail. The members are `load_factor()` (the current $\alpha$), `max_load_factor()` (get or set the limit), `bucket_count()`, `bucket_size(b)`, `rehash(m)` (request at least $m$ buckets) and `reserve(n)` (prepare for $n$ elements without exceeding $\alpha_{\max}$). After `reserve(100)` the bucket count was 103 and stayed 103 through 100 insertions: no rehash occurred. A rehash **invalidates iterators** (the iteration order may change) but, as noted, **not pointers or references** to elements. Lowering $\alpha_{\max}$ buys shorter chains for more memory; raising it saves memory but lengthens chains.

**Types and classifications.**

| Setting | Effect on speed | Effect on memory |
|---|---|---|
| Lower $\alpha_{\max}$ (for example 0.5) | shorter chains, fewer comparisons | more buckets |
| Default $\alpha_{\max} = 1$ | balanced | balanced |
| Higher $\alpha_{\max}$ | longer chains | fewer buckets |
| `reserve(n)` before filling | avoids all rehashes | one allocation up front |

**Formulation.** A rehash is triggered when an insertion makes
$$n + 1 > \alpha_{\max} \cdot m.$$
*Legend:* $n$ current size; $m$ current bucket count; $\alpha_{\max}$ the limit. *Meaning:* the table grows exactly when the next element would break the load-factor limit. *Reasoning:* it keeps $n/m \le \alpha_{\max}$ at all times. *Assumptions:* the new bucket count is chosen at least proportional to the old one, which makes the total rehash work geometric. *Use:* predicting when a rehash (and iterator invalidation) occurs. *Example:* with $m = 13$ and $\alpha_{\max} = 1$, inserting the 14th element triggers the rehash, as printed by Program 4 (`rehash at size 14`).

**Short example.**

```text
std::unordered_set<int> s;
s.reserve(1000);   // no rehash while size <= 1000
```

**Visual representation.**

```mermaid
flowchart LR
    A["13 buckets<br/>size 13, load 1.0"] -->|"insert #14:<br/>14 > 13 x 1.0"| B["rehash"]
    B --> C["29 buckets<br/>size 14, load 0.48"]
    C -->|"... grows ..."| D["59 buckets at size 30"]
    D --> E["127 buckets at size 60"]
```

*Figure 8. The rehash chain measured in Program 4. Each step roughly doubles the bucket count, so rehashes become exponentially rarer.*

**Practical relevance.** Call `reserve` when the final size is known to avoid repeated rehashes; remember that a rehash may change iteration order and invalidates iterators held across insertions.

### 2.8 Flat associative containers

**Definition.** A **flat associative container** stores its elements in sorted order in one contiguous array (typically a `std::vector`) and finds them by binary search. C++23 standardises `std::flat_map`, `std::flat_set`, `std::flat_multimap` and `std::flat_multiset`; before that the idea is available in libraries such as Boost (`boost::container::flat_map`) and as a hand-made sorted vector.

**Intuition.** Instead of a tree of scattered nodes, keep a *sorted list in one array*. Lookup is a binary search (the same $O(\log n)$ comparisons), but every step touches neighbouring memory, so the CPU cache helps; insertion is slow because later elements must shift.

**Purpose and significance.** For read-mostly maps and sets the flat layout is smaller (no per-node pointers and allocator headers) and often much faster than a tree because of cache locality (topic 10). It trades cheap updates for fast reads and compact storage.

**Detailed explanation.** The compiler available here (GCC 13) does not provide `<flat_map>`, so Program 6 implements the idea: a `FlatMap<K, V>` holding a `std::vector<std::pair<K, V>>` kept sorted, with `operator[]` that finds the position with `std::lower_bound` and inserts there if the key is absent, and a `find` that returns a pointer or `nullptr`. Inserting keys 30, 10, 20, 40 gave the sorted sequence `10b 20c 30d 40e`; `find(20)` returned the value `c`. The program also compared the layouts. In the flat map consecutive elements are exactly `sizeof(pair<int, char>)` $= 8$ bytes apart; in a `std::map` consecutive elements are separate heap nodes at different, non-adjacent addresses. An iterator into a `std::map` survived an insertion (`keep->second` was still `d`); in a flat map every insertion may shift elements and invalidate all iterators, pointers and references, just as in a vector. Cost: lookup $O(\log n)$ comparisons on contiguous data; insertion or erasure $O(n)$ element moves; bulk construction from sorted data $O(n)$ (and sort once, then `unique`, for unsorted data). The C++23 `std::flat_map` stores keys and values in *two* parallel containers *(supplementary)*; its interface follows `std::map` but its iterators are invalidated like a vector's.

**Types and classifications.**

| Property | `std::map` | sorted-vector flat map | `std::unordered_map` |
|---|---|---|---|
| Lookup | $O(\log n)$, pointer chasing | $O(\log n)$, contiguous | $O(1)$ average |
| Insert / erase | $O(\log n)$ | $O(n)$ moves | $O(1)$ average |
| Memory per element | payload plus at least 32 bytes of node bookkeeping | payload only | payload plus a pointer and bucket share |
| Iteration | sorted, slow (cache misses) | sorted, fastest | unordered |
| Iterator / reference stability | stable | invalidated by insert and erase | references stable, iterators not (rehash) |
| Best for | frequent updates, ordered | build once, read often, ordered | pure lookup |

**Formulation.** Lookup on a sorted array of $n$ elements with binary search needs at most
$$\lceil \log_2 (n + 1) \rceil$$
comparisons, and inserting a key at position $k$ costs $n - k$ element moves, so on average (uniform positions) about $n/2$. *Legend:* $n$ size; $k$ insertion index. *Meaning:* the comparison count equals that of a balanced tree, while the moves are the price of contiguity. *Reasoning:* each comparison halves the interval; shifting the tail is a block move. *Assumptions:* random-access storage. *Use:* deciding between tree and flat. *Example:* $n = 10^6$: about 20 comparisons per lookup in both structures, but an insertion moves about 500 000 elements in the flat structure against $O(\log n)$ pointer updates in the tree.

**Short example.**

```text
std::vector<std::pair<int, char>> v;   // kept sorted by key
auto it = std::lower_bound(v.begin(), v.end(), key,
    [](auto& e, int k) { return e.first < k; });
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Tree["std::map: scattered nodes"]
      T1["30"] --> T2["10"]
      T1 --> T3["40"]
      T2 --> T4["20"]
    end
    subgraph Flat["flat map: one array"]
      F["[10][20][30][40]"]
    end
```

*Figure 9. The same four keys. The tree needs a pointer hop per level, each possibly a cache miss; the flat array is searched inside one memory region.*

**Practical relevance.** Configuration tables, symbol dictionaries and any structure built once and queried millions of times are better as flat containers; a continuously updated order book is not.

### 2.9 `stack` and `queue` adaptors

**Definition.** A **container adaptor** is a class template that gives an existing container a restricted interface. **`std::stack<T, C>`** provides **LIFO** (last in, first out) access through `push`, `pop`, `top`; **`std::queue<T, C>`** provides **FIFO** (first in, first out) through `push`, `pop`, `front`, `back`. The underlying container `C` defaults to `std::deque<T>`.

**Intuition.** A stack is a pile of plates: you add and remove only at the top. A queue is a line at a counter: you join at the back and are served from the front.

**Purpose and significance.** Restricting the interface *documents intent* and prevents misuse (no random access to the middle of a stack), while reusing a tuned container underneath.

**Detailed explanation.** Both adaptors hold a container as a data member (`c`) and forward their operations to it: `stack::push` calls `c.push_back`, `stack::top` returns `c.back()`, `queue::push` calls `c.push_back`, `queue::pop` calls `c.pop_front`. A stack can use any container with `back`, `push_back`, `pop_back` (`vector`, `deque`, `list`); a queue needs `front`, `back`, `push_back`, `pop_front` (`deque` or `list`, but **not** `vector`, which has no `pop_front`). The adaptors provide `empty()`, `size()`, `emplace` and `swap`, but *no iterators* and no way to see the middle. `pop()` returns `void` (so that an exception in copying the removed value cannot lose it); read first with `top()` or `front()`, then `pop()`. Calling `top`, `front` or `pop` on an empty adaptor is undefined behaviour. Program 7 pushed 1, 2, 3: the stack's top was 3 and it popped in the order `3 2 1`; the queue's front was 1, back 3, and it popped `1 2 3`. Classic uses of a stack are expression evaluation, undo history, depth-first search and the call stack itself; a queue serves breadth-first search, buffering and task scheduling.

**Types and classifications.**

| Adaptor | Discipline | Operations | Default container | Allowed containers |
|---|---|---|---|---|
| `stack` | LIFO | `push`, `pop`, `top` | `deque` | `vector`, `deque`, `list` |
| `queue` | FIFO | `push`, `pop`, `front`, `back` | `deque` | `deque`, `list` |
| `priority_queue` | highest priority first | `push`, `pop`, `top` | `vector` | `vector`, `deque` (random access) |

**Formulation.** If the $k$ elements $x_1, x_2, \dots, x_k$ are pushed in this order, the pop order is
$$\text{stack: } x_k, x_{k-1}, \dots, x_1 \qquad \text{queue: } x_1, x_2, \dots, x_k.$$
*Legend:* $x_i$ the $i$-th pushed element. *Meaning:* a stack reverses the order, a queue preserves it. *Reasoning:* the stack removes from the end where it adds; the queue removes from the opposite end. *Assumptions:* only pushes, then only pops, and a non-empty adaptor. *Use:* predicting the output of simulations and tracing algorithms. *Example:* $x = (1, 2, 3)$ gives `3 2 1` and `1 2 3`, as in Program 7. All operations are $O(1)$ (amortised for a vector-based stack).

**Short example.**

```text
std::stack<int> st;  st.push(1);  st.push(2);
int top = st.top();  st.pop();   // top == 2; pop returns void
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Stack["stack (LIFO)"]
      direction TB
      S3["3 (top)"] --> S2["2"] --> S1["1"]
    end
    subgraph Queue["queue (FIFO)"]
      direction LR
      Q1["1 (front)"] --> Q2["2"] --> Q3["3 (back)"]
    end
```

*Figure 10. Access points. The stack has one open end; the queue is entered at the back and served from the front.*

**Practical relevance.** Tokenising and parsing, graph traversal, producer-consumer buffers and simulations.

### 2.10 `priority_queue` and heaps

**Definition.** A **heap** is a binary tree stored in an array that satisfies the **heap property**: in a *max-heap* every parent is $\ge$ its children, so the largest element is at the root. **`std::priority_queue<T, C, Compare>`** is the adaptor that keeps its elements in a heap inside a container `C` (default `vector`), giving $O(1)$ access to the *highest-priority* element and $O(\log n)$ insertion and removal. The heap algorithms `std::make_heap`, `push_heap`, `pop_heap`, `sort_heap` and `is_heap` operate on any random-access range.

**Intuition.** A priority queue is an emergency room: patients are served by urgency, not by arrival. A heap achieves this without fully sorting: it only guarantees that the most urgent one is at the front, and rearranges a few elements after every change.

**Purpose and significance.** Schedulers, event simulations, Dijkstra's shortest-path algorithm, "top $k$" queries and merging sorted streams all need "give me the next-best element, repeatedly".

**Detailed explanation.** In the array layout the root is index 0, and the node at index $i$ has its parent at $\lfloor (i-1)/2 \rfloor$ and its children at $2i + 1$ and $2i + 2$ (Section 4.5). `push` appends at the end and **sifts up** (swap with the parent while larger); `pop` moves the last element to the root and **sifts down** (swap with the larger child while smaller). Each walks one root-to-leaf path of length $\lfloor \log_2 n \rfloor$. By default `priority_queue<int>` is a **max-heap** because the default comparator is `std::less` (the "largest" element is on top), so to get the *smallest* element first you supply `std::greater<>`: `priority_queue<int, vector<int>, greater<>>`. In Program 7 the max-heap popped `9 8 5 3 2 1` and the min-heap `1 2 3 5 8 9` from the same input; a custom comparator `ByPriority` ranked `Task` objects so that the task with priority 9 (`fix outage`) came first. `top()` returns a `const` reference to the root; there are no iterators, no `find` and no way to change an element in place. The heap algorithms show the mechanism on a plain vector: `make_heap` turned `{4, 10, 3, 5, 1, 8, 7}` into `10 5 8 4 1 3 7` in $O(n)$; `push_heap` after appending 11 produced `11 10 8 5 1 3 7 4`; `pop_heap` moved the maximum 11 to the back (which `pop_back` removed) and left a valid heap; `sort_heap` then produced the ascending order `1 3 4 5 7 8 10` in $O(n \log n)$. A heap is *not* fully sorted: only the parent-child relation holds. The classic "top $k$" pattern keeps a **min-heap of size $k$**: after each new element, pop the smallest when the size exceeds $k$; the survivors are the $k$ largest (Program 7 kept `9 10 11` from a stream of eight numbers) in $O(n \log k)$.

**Types and classifications.**

| Operation | Complexity | Mechanism |
|---|---|---|
| `top()` | $O(1)$ | root |
| `push(x)` | $O(\log n)$ | append, sift up |
| `pop()` | $O(\log n)$ | last to root, sift down |
| `make_heap` (build) | $O(n)$ | sift down from the last parent |
| `sort_heap` | $O(n \log n)$ | repeated `pop_heap` |
| Search for an arbitrary element | $O(n)$ | heap is not searchable |
| Change priority of an element | not supported | pop and re-push, or use another structure |

| Comparator | Heap type | `top()` is |
|---|---|---|
| `std::less<T>` (default) | max-heap | largest |
| `std::greater<T>` | min-heap | smallest |
| custom strict weak ordering | by your rule | the element that no other is "greater" than |

**Formulation.** For a complete binary tree stored in an array with 0-based indices,
$$\mathrm{parent}(i) = \left\lfloor \frac{i - 1}{2} \right\rfloor,\quad \mathrm{left}(i) = 2i + 1,\quad \mathrm{right}(i) = 2i + 2,$$
and the max-heap property is $a[\mathrm{parent}(i)] \ge a[i]$ for every $i > 0$. The height of a heap of $n$ elements is $\lfloor \log_2 n \rfloor$. *Legend:* $i$ array index; $a$ the array. *Meaning:* the tree is implicit; no pointers are stored. *Reasoning:* filling a binary tree level by level assigns indices $0$; $1, 2$; $3, 4, 5, 6$; $\dots$, which satisfy these formulas. *Assumptions:* the tree is complete (all levels full except possibly the last, filled left to right). *Use:* tracing heap operations by hand. *Example:* in `10 5 8 4 1 3 7`, element 3 at index 5 has parent index $\lfloor 4/2 \rfloor = 2$, whose value 8 is $\ge 3$.

**Short example.**

```text
std::priority_queue<int, std::vector<int>, std::greater<>> pq;
pq.push(5); pq.push(1); pq.push(8);
// pq.top() == 1 (min-heap)
```

**Visual representation.**

```mermaid
flowchart TD
    R["10 (index 0)"] --> A["5 (1)"]
    R --> B["8 (2)"]
    A --> C["4 (3)"]
    A --> D["1 (4)"]
    B --> E["3 (5)"]
    B --> F["7 (6)"]
```

*Figure 11. The max-heap `10 5 8 4 1 3 7` produced by `make_heap` in Program 7. Each parent is at least as large as its children; the array order is the level-by-level reading of the tree.*

**Practical relevance.** Event-driven simulation, order matching by price and time priority, task scheduling, and "$k$ best" selection in streaming data.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Memory layouts side by side

| Container | Layout | Allocations | Pointer hops to reach element $k$ |
|---|---|---|---|
| `array` | inside the object | 0 | 0 |
| `vector` | one contiguous heap block | 1 per growth | 1 |
| `deque` | table of chunks | 1 per chunk plus the table | 2 |
| `list`, `forward_list` | one node per element | $n$ | up to $k$ |
| `map`, `set` | one tree node per element | $n$ | up to $2\log_2 n$ |
| `unordered_*` | bucket array plus one node per element | $n + 1$ | about $1 + \alpha$ |
| flat map | one (or two) contiguous blocks | 1 per growth | 1 |
| adaptors | those of the wrapped container | | |

The count of allocations and pointer hops is a better predictor of real speed than the big-O notation alone (topic 10).

### 3.2 Choosing a container

```mermaid
flowchart TD
    A["Need key lookup?"] -->|no| B["Need insert/erase at both ends?"]
    A -->|yes| C["Need sorted order or ranges?"]
    B -->|yes| D["deque"]
    B -->|no| E["vector (default)<br/>or array if size is fixed"]
    C -->|yes| F["frequent updates?"]
    C -->|no| G["unordered_map / unordered_set"]
    F -->|yes| H["map / set"]
    F -->|no| I["flat map (sorted vector)"]
    E --> J["Need stable iterators and splicing?<br/>then list"]
```

*Figure 12. A decision procedure. Start from `vector`, leave it only for a reason: key lookup, ordering, both-ends access or iterator stability.*

### 3.3 Complexity summary

| Container | Index | Search by value or key | Insert middle | Insert end | Erase middle |
|---|---|---|---|---|---|
| `vector` | $O(1)$ | $O(n)$ (sorted: $O(\log n)$) | $O(n)$ | amortised $O(1)$ | $O(n)$ |
| `deque` | $O(1)$ | $O(n)$ | $O(n)$ | $O(1)$ | $O(n)$ |
| `list` | $O(n)$ | $O(n)$ | $O(1)$ at iterator | $O(1)$ | $O(1)$ at iterator |
| `map`, `set` | n/a | $O(\log n)$ | $O(\log n)$ | $O(\log n)$ | $O(\log n)$ |
| `unordered_map` | n/a | $O(1)$ avg, $O(n)$ worst | $O(1)$ avg | $O(1)$ avg | $O(1)$ avg |
| flat map | n/a | $O(\log n)$ | $O(n)$ | $O(n)$ unless largest | $O(n)$ |
| `priority_queue` | n/a | top $O(1)$ | push $O(\log n)$ | | pop $O(\log n)$ |

### 3.4 Exceptions, moves and the strong guarantee

Insertion into a `vector` with reallocation moves elements with `std::move_if_noexcept`: if the element's move constructor is `noexcept` the elements are moved, otherwise copied so that an exception cannot leave the old buffer half-emptied (topic 4, topic 6). All containers support `emplace`-style construction in place; map-like containers also offer `try_emplace` and `insert_or_assign`. Containers own their elements and destroy them on destruction; element types stored by value must be destructible and, for most operations, copyable or movable.

### 3.5 Assumptions and boundary conditions

- Complexity of unordered containers assumes a good hash; the worst case is $O(n)$.
- `vector` growth factor, deque chunk size, hash bucket sequence and the red-black tree implementation are library choices; the standard fixes only complexities and validity rules.
- Iterator invalidation for these containers is summarised in topic 6, Section 2.8; the rule for every container is "did an element move or was a node removed?".
- Sorted-range algorithms (`lower_bound`, `set_intersection`) need the *same* ordering that built the range.
- Keys of ordered containers and unordered containers are effectively `const`; changing a key through a `const_cast` is undefined behaviour.
- Empty-container operations on adaptors (`top`, `front`, `pop`) are undefined.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Height of a red-black tree

**Statement.** A red-black tree with $n$ internal nodes has height $h \le 2\log_2(n + 1)$.

**Assumptions.** The red-black rules: every node is red or black; the root is black; a red node has only black children; every path from a node to a leaf passes through the same number of black nodes (the *black height* $bh$).

**Derivation.**

1. Because red nodes cannot be adjacent, on any root-to-leaf path at least half of the nodes are black, so $h \le 2\,bh$ where $bh$ is the black height of the root.
2. A subtree whose root has black height $b$ contains at least $2^{b} - 1$ internal nodes: by induction, for $b = 0$ it has $0 = 2^0 - 1$ nodes, and a node of black height $b$ has two children of black height at least $b - 1$ (a red child keeps $b$, a black child has $b - 1$), so it has at least $1 + 2(2^{b-1} - 1) = 2^b - 1$ nodes.
3. Hence $n \ge 2^{bh} - 1$, so $bh \le \log_2(n + 1)$.
4. Combining with step 1: $h \le 2\,bh \le 2\log_2(n + 1)$.

**Interpretation.** The tree is never more than twice as tall as a perfectly balanced one, so every lookup, insertion and erasure is $O(\log n)$.

**Worked check.** $n = 10^6$: $\log_2(1000001) \approx 19.93$, so $h \le 39.9$, at most 39 comparisons per lookup against 20 for a perfect tree. For $n = 7$: $2\log_2 8 = 6$, while the perfectly balanced tree has height 3.

### 4.2 Expected chain length under chaining

**Statement.** With $n$ keys hashed uniformly and independently into $m$ buckets, an *unsuccessful* search examines $\alpha$ keys on average and a *successful* search about $1 + \alpha/2$ keys.

**Assumptions.** Simple uniform hashing; $\alpha = n/m$.

**Derivation.**

1. The length of the chain of a given bucket is the sum of $n$ indicator variables, each equal to 1 with probability $1/m$, so its expected value is $n/m = \alpha$.
2. An unsuccessful search walks the whole chain of the bucket of the missing key: expected $\alpha$ comparisons (plus the constant cost of computing the hash).
3. For a successful search for the $i$-th inserted key (if new keys are added at the end of a chain), the keys before it in the same chain are those inserted earlier that hash to the same bucket: expected $(i - 1)/m$. So it examines $1 + (i - 1)/m$ keys.
4. Averaging over $i = 1, \dots, n$: $\frac{1}{n}\sum_{i=1}^{n}\left(1 + \frac{i - 1}{m}\right) = 1 + \frac{n - 1}{2m} \approx 1 + \frac{\alpha}{2}$.

**Interpretation.** Cost depends on $\alpha$, not on $n$: keeping $\alpha$ bounded by $\alpha_{\max}$ makes lookups $O(1)$. A bad hash breaks the assumption in step 1.

**Worked check.** Program 5, good hash: $\alpha = 400/541 \approx 0.74$, so $\approx 0.74$ comparisons for a miss and $1 + 0.37 = 1.37$ for a hit. Constant hash: a single chain of 400; a successful search compares on average $(400 + 1)/2 = 200.5$ keys and a miss compares 400.

### 4.3 Expected colliding pairs and occupied buckets

**Statement.** For $n$ keys in $m$ buckets (uniform hashing) the expected number of colliding pairs is $n(n-1)/(2m)$ and the expected number of occupied buckets is $m\bigl(1 - (1 - 1/m)^n\bigr)$.

**Derivation.**

1. There are $\binom{n}{2}$ pairs of keys; each pair falls into the same bucket with probability $1/m$ (the second key must hit the bucket of the first).
2. By linearity of expectation, $E[\text{pairs}] = \binom{n}{2}/m = n(n-1)/(2m)$.
3. A fixed bucket stays empty if none of the $n$ keys hits it: probability $(1 - 1/m)^n$. By linearity, the expected number of empty buckets is $m(1 - 1/m)^n$, and of occupied ones $m\bigl(1 - (1 - 1/m)^n\bigr) \approx m(1 - e^{-\alpha})$.

**Interpretation.** Collisions are frequent even at low load: with $\alpha = 0.74$ about 52 per cent of the buckets are occupied and many keys share a bucket. Chaining makes this harmless; open addressing must resolve it by probing.

**Worked check.** $n = 400$, $m = 541$: $E[\text{pairs}] = 400 \cdot 399/1082 \approx 147.5$; $E[\text{occupied}] \approx 541 \times (1 - e^{-0.7394}) \approx 541 \times 0.5226 \approx 283$. Measured with the combined hash: 350 occupied, better than random. Constant hash: 1 occupied bucket and $\binom{400}{2} = 79800$ colliding pairs.

### 4.4 Amortised cost of rehashing

**Statement.** If each rehash multiplies the bucket count by a constant factor $g > 1$, then $n$ insertions cost $O(n)$ in total.

**Assumptions.** A rehash costs $O(\text{size})$ (every element is re-bucketed); $\alpha_{\max} = 1$ and growth factor $g \approx 2$ (13, 29, 59, 127 in libstdc++).

**Derivation.**

1. Rehashes occur at sizes $s_1 < s_2 < \dots < s_r$ with $s_{j+1} \approx g\,s_j$ (the table is full again when the size reaches the bucket count).
2. The total rehash work is $\sum_j s_j \le s_r \left(1 + \frac{1}{g} + \frac{1}{g^2} + \dots\right) = s_r \frac{g}{g - 1}$.
3. Since $s_r \le n$, the total is at most $\frac{g}{g-1}\,n$; for $g = 2$ this is at most $2n$.
4. Adding the $n$ ordinary insertions gives $O(n)$ in all, so $O(1)$ amortised per insertion.

**Interpretation.** Exactly the argument of the vector (topic 6): geometric growth makes the occasional full rebuild cheap on average. `reserve` removes the rebuilds altogether.

**Worked check.** Program 4: rehashes at sizes 1, 14, 30, 60 (re-bucketing 0, 13, 29, 59 existing elements, 101 moves in total) for 100 insertions: $101 \le 2 \cdot 100$. The ratios of bucket counts $29/13$, $59/29$, $127/59$ are all about 2.2.

### 4.5 Heap indices and the cost of building a heap

**Statement.** In an array-stored complete binary tree, $\mathrm{parent}(i) = \lfloor (i-1)/2 \rfloor$; building a heap bottom-up with sift-down takes $O(n)$ time.

**Derivation (indices).** Level $\ell$ (root is level 0) holds indices $2^\ell - 1, \dots, 2^{\ell+1} - 2$. The children of index $i$ on level $\ell$ are the indices $2i + 1$ and $2i + 2$ on level $\ell + 1$: the $j$-th node of level $\ell$ ($i = 2^\ell - 1 + j$) has children $2^{\ell+1} - 1 + 2j$ and $2^{\ell+1} + 2j$, and $2i + 1 = 2^{\ell+1} - 1 + 2j$. Inverting gives the parent formula.

**Derivation (build in $O(n)$).**

1. Sift-down is applied to every non-leaf node, from the last parent (index $\lfloor n/2 \rfloor - 1$) down to the root.
2. A node at height $k$ (distance to the deepest leaf below it) costs at most $c\,k$ swaps.
3. There are at most $\lceil n / 2^{k+1} \rceil$ nodes of height $k$.
4. Total: $\sum_{k=0}^{\lfloor \log_2 n \rfloor} \frac{n}{2^{k+1}} \cdot c\,k = c\,\frac{n}{2}\sum_{k \ge 0} \frac{k}{2^k} = c\,\frac{n}{2}\cdot 2 = c\,n$, using $\sum_{k \ge 0} k/2^k = 2$.

**Interpretation.** Building by repeated `push` is $O(n \log n)$; `make_heap` on existing data is $O(n)$. Most nodes are near the leaves and move little.

**Worked check.** `make_heap` of $[4, 10, 3, 5, 1, 8, 7]$: the last parent is index $\lfloor 7/2 \rfloor - 1 = 2$. Sift down index 2 (value 3, children 8 and 7): swap with 8, giving $[4, 10, 8, 5, 1, 3, 7]$. Index 1 (value 10, children 5 and 1): no change. Index 0 (value 4, children 10 and 8): swap with 10, giving $[10, 4, 8, 5, 1, 3, 7]$; then 4 at index 1 has children 5 and 1: swap with 5, giving $[10, 5, 8, 4, 1, 3, 7]$, which is the output of Program 7. `push_heap` of 11: appended at index 7, parent index 3 (value 4) is smaller, swap; parent index 1 (value 5) smaller, swap; parent index 0 (value 10) smaller, swap; the final array is $[11, 10, 8, 5, 1, 3, 7, 4]$, again as printed.

### 4.6 Cost of `deque` indexing and of a middle insertion

**Statement.** A deque element is located with one division and one modulus; a middle insertion costs at most $n/2$ element moves.

**Derivation.**

1. With chunk size $B$ and first-element offset $o$, element $i$ is in chunk $\lfloor (o + i)/B \rfloor$ at slot $(o + i) \bmod B$ (Section 2.2): $O(1)$.
2. Inserting at position $k$ shifts either the $k$ elements before it towards the front or the $n - k$ elements after it towards the back, whichever is fewer: at most $\min(k, n - k) \le n/2$ moves.
3. Insertion at either end moves nothing (a new chunk is allocated when the end chunk is full).

**Interpretation.** A deque is a vector without the cost of end insertion at the front, at the price of an extra indirection on each access.

**Worked check.** Program 2 found the first chunk boundary at index 128 $= 512/\mathrm{sizeof}(\mathrm{int})$.



---

## 5. Executable Models (C++)

All programs are complete, were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, libstdc++, x86-64 Linux, no warnings) and run; the outputs are the real captured outputs. Values that belong to the implementation (bucket counts, deque chunk size, `sizeof` of containers, `hash<int>`) are specific to libstdc++ and may differ elsewhere.

### 5.1 `vector` and `array`

**Pseudocode.**

```text
v: reserve(10); push_back 10..50; insert 99 at index 2; erase first
shrink_to_fit; clear; print size and capacity at each step
w.at(7) on a 3-element vector -> catch out_of_range
grid of 3 x 4 in one vector: element (1, 2) is index 1 * 4 + 2
array<int, 4>: size, sizeof; copy and modify the copy
vector<bool>: element is a proxy; sizeof(bool)
```

```cpp
#include <array>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <vector>

int main() {
    std::vector<int> v;
    v.reserve(10);
    std::cout << "reserve(10): size=" << v.size()
              << " capacity=" << v.capacity() << '\n';
    for (int i = 1; i <= 5; ++i) v.push_back(i * 10);
    v.insert(v.begin() + 2, 99);
    v.erase(v.begin());
    for (int x : v) std::cout << x << ' ';
    std::cout << "| size=" << v.size() << '\n';

    v.shrink_to_fit();
    std::cout << "shrink_to_fit: capacity=" << v.capacity()
              << '\n';
    v.clear();
    std::cout << "clear: size=" << v.size()
              << " capacity=" << v.capacity() << '\n';

    std::vector<int> w{1, 2, 3};
    try {
        std::cout << w.at(7) << '\n';
    } catch (const std::out_of_range& e) {
        std::cout << "at(7) threw out_of_range\n";
    }

    std::vector<int> grid(3 * 4);
    std::iota(grid.begin(), grid.end(), 0);
    std::cout << "grid[1][2] = " << grid[1 * 4 + 2] << '\n';

    std::array<int, 4> a{4, 3, 2, 1};
    std::cout << "array size=" << a.size()
              << " sizeof=" << sizeof(a)
              << " vs vector sizeof=" << sizeof(w) << '\n';
    std::array<int, 4> b = a;
    b[0] = 100;
    std::cout << "copy is independent: a[0]=" << a[0]
              << " b[0]=" << b[0] << '\n';

    std::vector<bool> flags(3, false);
    flags[1] = true;
    auto proxy = flags[1];
    std::cout
        << "vector<bool> element size is one bit; sizeof(bool)="
        << sizeof(bool) << '\n';
    std::cout << "flags[1]=" << proxy << '\n';
}
```

*Output:*

```text
reserve(10): size=0 capacity=10
20 99 30 40 50 | size=5
shrink_to_fit: capacity=5
clear: size=0 capacity=5
at(7) threw out_of_range
grid[1][2] = 6
array size=4 sizeof=16 vs vector sizeof=24
copy is independent: a[0]=4 b[0]=100
vector<bool> element size is one bit; sizeof(bool)=1
flags[1]=1
```

**Reading the output.** After `reserve(10)` the size is 0 and the capacity 10; five pushes, the insertion of 99 at index 2 and the erase of the first element leave `20 99 30 40 50`. `shrink_to_fit` reduced the capacity to the size 5, and `clear` set the size to 0 while the capacity stayed 5: the storage is kept for reuse. The out-of-range access through `at` threw `out_of_range`; `operator[]` with the same index would have been undefined behaviour. The grid element is 6. The array occupies 16 bytes (four ints, no pointers) and the vector object 24 (three pointers), and the array copy is independent of the original. The last two lines concern `vector<bool>`, whose elements are bits, so no `bool&` exists.

**Complexity and edge cases.** `insert` and `erase` in the middle: $O(n)$; the rest of the operations shown: $O(1)$ or amortised $O(1)$. Edge cases: `shrink_to_fit` is a request, not a guarantee; an empty vector's `front()` and `back()` are undefined; `reserve` never shrinks.

### 5.2 `deque`, `list` and `forward_list`

**Pseudocode.**

```text
deque: push_back 1,2,3; push_front -1,-2,-3; index d[2]
  keep a reference to d[1]; add at both ends; read the reference
  big deque of 1000 ints: find the first address gap
list a{5,1,4,1,5}, b{9,9,2}: sort, unique; splice b into a; remove 9
forward_list{3,4,5}: push_front 2, insert_after the first, reverse
print sizeof of the three container objects
```

```cpp
#include <cstdint>
#include <deque>
#include <forward_list>
#include <iostream>
#include <list>

template <typename C>
void show(const char* label, const C& c) {
    std::cout << label << ':';
    for (const auto& x : c) std::cout << ' ' << x;
    std::cout << '\n';
}

int main() {
    // deque: O(1) at both ends, random access, chunked storage
    std::deque<int> d;
    for (int i = 1; i <= 3; ++i) d.push_back(i);
    for (int i = 1; i <= 3; ++i) d.push_front(-i);
    show("deque", d);
    std::cout << "d[2]=" << d[2] << " size=" << d.size() << '\n';

    int& ref = d[1];
    d.push_back(100);
    d.push_front(-100);
    std::cout << "reference still valid after end insertions: "
              << ref << '\n';

    std::deque<int> big;
    for (int i = 0; i < 1000; ++i) big.push_back(i);
    int chunk = 0;
    for (int i = 0; i + 1 < 1000; ++i) {
        auto a = reinterpret_cast<std::intptr_t>(&big[i]);
        auto b = reinterpret_cast<std::intptr_t>(&big[i + 1]);
        if (b - a != static_cast<std::intptr_t>(sizeof(int))) {
            chunk = i + 1;
            break;
        }
    }
    std::cout << "storage boundary after element " << chunk
              << " (512-byte chunks)\n";

    // list: O(1) splice, sort, unique, remove
    std::list<int> a{5, 1, 4, 1, 5};
    std::list<int> b{9, 9, 2};
    a.sort();
    a.unique();
    show("list sorted+unique", a);
    auto it = a.begin();
    ++it;
    a.splice(it, b);
    show("after splice", a);
    std::cout << "b.size()=" << b.size() << '\n';
    a.remove(9);
    show("after remove(9)", a);

    // forward_list: singly linked, insert_after, no size()
    std::forward_list<int> f{3, 4, 5};
    f.push_front(2);
    auto p = f.begin();
    f.insert_after(p, 99);
    show("forward_list", f);
    f.reverse();
    show("reversed", f);
    std::cout << "sizeof list, forward_list, deque: "
              << sizeof(std::list<int>) << " "
              << sizeof(std::forward_list<int>) << " "
              << sizeof(std::deque<int>) << '\n';
}
```

*Output:*

```text
deque: -3 -2 -1 1 2 3
d[2]=-1 size=6
reference still valid after end insertions: -2
storage boundary after element 128 (512-byte chunks)
list sorted+unique: 1 4 5
after splice: 1 9 9 2 4 5
b.size()=0
after remove(9): 1 2 4 5
forward_list: 2 99 3 4 5
reversed: 5 4 3 99 2
sizeof list, forward_list, deque: 24 8 80
```

**Reading the output.** The deque shows both-end growth and random access. The reference to `d[1]` still reads $-2$ after four more end insertions, because no element moved. Comparing the addresses of neighbours, the first gap occurs after element 128, i.e. 128 ints per chunk (512 bytes in libstdc++). The list became `1 4 5` after `sort` and `unique` (the duplicates were adjacent after sorting), splicing `{9, 9, 2}` before the second element gave `1 9 9 2 4 5` and emptied `b` (a move of nodes, not of values), and `remove(9)` erased both 9s. The forward list printed `2 99 3 4 5` (99 inserted *after* the first element) and `5 4 3 99 2` after `reverse`. The container objects have sizes 24, 8 and 80 bytes.

**Complexity and edge cases.** `sort` on the list is $O(n \log n)$ with no element copies; `splice`, `insert_after`, `push_front`: $O(1)$; `reverse`, `unique`, `remove`: $O(n)$. Edge cases: `unique` removes only *adjacent* duplicates; `std::sort` does not compile for lists; a forward list has no `size()`.

### 5.3 `map`, `multimap`, `set` and `multiset`

**Pseudocode.**

```text
map<string,int> stock: operator[] assign, insert, duplicate insert,
  operator[] on a missing key, try_emplace; print; find a miss
map<int,char>: lower_bound(20), upper_bound(20), lower_bound(25)
multimap: three entries for "alice"; equal_range, count
set and multiset from {5,1,4,1,5,9}; set_intersection with {4,5,6,7}
set<string, greater<>>: first element
extract the node "IBM", change its key, reinsert
```

```cpp
#include <algorithm>
#include <iostream>
#include <iterator>
#include <map>
#include <set>
#include <string>
#include <vector>

int main() {
    std::map<std::string, int> stock;
    stock["IBM"] = 30;
    stock["AAPL"] = 100;
    stock.insert({"MSFT", 50});
    auto r = stock.insert({"IBM", 999});  // key exists: no change
    std::cout << "insert existing: inserted=" << r.second
              << " value=" << r.first->second << '\n';
    std::cout << "operator[] on a missing key inserts: "
              << stock["TSLA"] << " (size now " << stock.size()
              << ")\n";
    stock.try_emplace("NVDA", 80);
    for (const auto& [k, v] : stock)
        std::cout << k << '=' << v << ' ';
    std::cout << '\n';
    std::cout << "find(\"XYZ\") == end: "
              << (stock.find("XYZ") == stock.end()) << '\n';

    // lower_bound / upper_bound on an ordered map
    std::map<int, char> m{
        {10, 'a'}, {20, 'b'}, {30, 'c'}, {40, 'd'}};
    std::cout << "lower_bound(20)=" << m.lower_bound(20)->first
              << " upper_bound(20)=" << m.upper_bound(20)->first
              << " lower_bound(25)=" << m.lower_bound(25)->first
              << '\n';

    // multimap: several values per key
    std::multimap<std::string, int> orders;
    orders.insert({"alice", 5});
    orders.insert({"bob", 7});
    orders.insert({"alice", 9});
    orders.insert({"alice", 2});
    auto [lo, hi] = orders.equal_range("alice");
    std::cout << "alice orders (" << orders.count("alice")
              << "):";
    for (auto it = lo; it != hi; ++it)
        std::cout << ' ' << it->second;
    std::cout << '\n';

    // set and multiset
    std::set<int> s{5, 1, 4, 1, 5, 9};
    std::cout << "set size=" << s.size()
              << " (duplicates dropped)\n";
    std::multiset<int> ms{5, 1, 4, 1, 5, 9};
    std::cout << "multiset size=" << ms.size()
              << ", count(5)=" << ms.count(5) << '\n';
    std::set<int> t{4, 5, 6, 7};
    std::vector<int> common;
    std::set_intersection(s.begin(), s.end(), t.begin(), t.end(),
                          std::back_inserter(common));
    std::cout << "intersection:";
    for (int x : common) std::cout << ' ' << x;
    std::cout << '\n';

    // custom ordering and node extraction (C++17)
    std::set<std::string, std::greater<>> desc{"pear", "fig",
                                               "kiwi"};
    std::cout << "descending first: " << *desc.begin() << '\n';
    auto node = stock.extract("IBM");
    node.key() = "IBM2";
    stock.insert(std::move(node));
    std::cout << "renamed key without copying value: "
              << stock.count("IBM") << stock.count("IBM2")
              << '\n';
}
```

*Output:*

```text
insert existing: inserted=0 value=30
operator[] on a missing key inserts: 0 (size now 4)
AAPL=100 IBM=30 MSFT=50 NVDA=80 TSLA=0 
find("XYZ") == end: 1
lower_bound(20)=20 upper_bound(20)=30 lower_bound(25)=30
alice orders (3): 5 9 2
set size=4 (duplicates dropped)
multiset size=6, count(5)=2
intersection: 4 5
descending first: pear
renamed key without copying value: 01
```

**Reading the output.** The duplicate `insert` left the value 30 (`inserted=0`); `stock["TSLA"]` *created* an entry with value 0, raising the size from 3 to 4, which is why `operator[]` should not be used for a mere lookup. The ordered iteration prints keys alphabetically, including `TSLA=0` and the later `NVDA=80`. `find("XYZ") == end` is true (1). The bound queries behave as defined: `lower_bound(20)` is the key 20 itself, `upper_bound(20)` the next one (30), and `lower_bound(25)` also 30. `equal_range("alice")` yields the three entries in insertion order. The set has 4 elements, the multiset 6 with two 5s, the intersection `4 5`, and the descending set starts with `pear`. After `extract` and reinsertion the old key `IBM` is gone and `IBM2` exists (printed as `0` then `1`), with no copy of the mapped value.

**Complexity and edge cases.** All lookups and insertions: $O(\log n)$; `set_intersection`: $O(m + n)$; `extract` and reinsertion: $O(\log n)$ without allocation. Edge cases: `operator[]` needs a default-constructible value; `lower_bound` may return `end()`, and dereferencing it is undefined; changing a key in place is impossible by design.

### 5.4 `unordered_map`, `unordered_set`, load factor and rehashing

**Pseudocode.**

```text
count words with ++freq[w]; copy to a vector and sort for printing
unordered_set<int>: print buckets and max_load_factor when empty
insert 1..100; whenever bucket_count changes, print
  size, buckets and load factor
second set: reserve(100); compare bucket count
  before and after filling
unordered_map<int,int>: take a pointer to m[1]
  insert 200 keys; read the pointer
```

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

int main() {
    std::unordered_map<std::string, int> freq;
    for (const char* w : {"to", "be", "or", "not", "to", "be"})
        ++freq[w];
    std::vector<std::pair<std::string, int>> out(freq.begin(),
                                                 freq.end());
    std::sort(out.begin(), out.end());
    for (const auto& [w, n] : out)
        std::cout << w << '=' << n << ' ';
    std::cout << "(iteration order is unspecified, so sorted)\n";
    std::cout << "count(\"be\")=" << freq.count("be")
              << " contains(\"xyz\")=" << freq.contains("xyz")
              << '\n';

    std::unordered_set<int> s;
    std::cout << "initial: buckets=" << s.bucket_count()
              << " max_load_factor=" << s.max_load_factor()
              << '\n';
    std::size_t last = s.bucket_count();
    for (int i = 1; i <= 100; ++i) {
        s.insert(i);
        if (s.bucket_count() != last) {
            last = s.bucket_count();
            std::cout << "  rehash at size " << s.size()
                      << ": buckets=" << last
                      << " load_factor=" << s.load_factor()
                      << '\n';
        }
    }
    std::cout << "final: size=" << s.size()
              << " buckets=" << s.bucket_count()
              << " load_factor=" << s.load_factor() << '\n';

    std::unordered_set<int> t;
    t.reserve(100);
    std::size_t before = t.bucket_count();
    for (int i = 1; i <= 100; ++i) t.insert(i);
    std::cout << "with reserve(100): buckets " << before << " -> "
              << t.bucket_count() << " (no rehash)\n";

    std::unordered_map<int, int> m{{1, 10}, {2, 20}};
    int* p = &m[1];
    for (int i = 3; i < 200; ++i) m[i] = i;
    std::cout << "pointer to value survives rehash: " << *p
              << '\n';
}
```

*Output:*

```text
be=2 not=1 or=1 to=2 (iteration order is unspecified, so sorted)
count("be")=1 contains("xyz")=0
initial: buckets=1 max_load_factor=1
  rehash at size 1: buckets=13 load_factor=0.0769231
  rehash at size 14: buckets=29 load_factor=0.482759
  rehash at size 30: buckets=59 load_factor=0.508475
  rehash at size 60: buckets=127 load_factor=0.472441
final: size=100 buckets=127 load_factor=0.787402
with reserve(100): buckets 103 -> 103 (no rehash)
pointer to value survives rehash: 10
```

**Reading the output.** The counts are exact but the iteration order is unspecified, so the program sorts before printing. The empty set has 1 bucket and the default `max_load_factor` 1. The table rehashed four times: to 13 buckets at the first insertion, to 29 when the 14th element arrived, to 59 at size 30 and to 127 at size 60, ending at 100 elements with $\alpha = 0.787$. With `reserve(100)` the table started with 103 buckets and never rehashed. The pointer to a mapped value survived all later rehashes.

**Complexity and edge cases.** Average $O(1)$ per operation, total $O(n)$ for $n$ insertions with rehashing (Section 4.4); a single insertion that triggers a rehash costs $O(n)$. Edge cases: iterators do not survive a rehash; `operator[]` inserts; the bucket sequence is implementation specific.

### 5.5 Hash functions and collisions

**Pseudocode.**

```text
Point{x, y} with equality
GoodHash: combine hash(x) and hash(y) with a mixing step
BadHash:  return 42 for every key
insert the 400 points (x, y), 0 <= x, y < 20, into one map per hash
for each map: count non-empty buckets and the longest chain
look up (3, 4) in both; compare hash values of strings and an int
```

```cpp
#include <algorithm>
#include <cstddef>
#include <functional>
#include <iostream>
#include <string>
#include <unordered_map>

struct Point {
    int x, y;
    bool operator==(const Point& o) const {
        return x == o.x && y == o.y;
    }
};

// Good: mixes both fields (boost-style hash_combine).
struct GoodHash {
    std::size_t operator()(const Point& p) const {
        std::size_t h = std::hash<int>{}(p.x);
        h ^= std::hash<int>{}(p.y) + 0x9e3779b97f4a7c15ULL +
             (h << 6) + (h >> 2);
        return h;
    }
};

// Bad: every key lands in the same bucket.
struct BadHash {
    std::size_t operator()(const Point&) const { return 42; }
};

template <typename Map>
void report(const char* name, Map& m) {
    std::size_t longest = 0, used = 0;
    for (std::size_t b = 0; b < m.bucket_count(); ++b) {
        longest = std::max(longest, m.bucket_size(b));
        if (m.bucket_size(b) > 0) ++used;
    }
    std::cout << name << ": size=" << m.size()
              << " buckets=" << m.bucket_count()
              << " non-empty=" << used
              << " longest chain=" << longest << '\n';
}

int main() {
    std::unordered_map<Point, int, GoodHash> good;
    std::unordered_map<Point, int, BadHash> bad;
    for (int x = 0; x < 20; ++x)
        for (int y = 0; y < 20; ++y) {
            good[{x, y}] = x * y;
            bad[{x, y}] = x * y;
        }
    report("GoodHash", good);
    report("BadHash ", bad);
    std::cout << "lookup works in both: " << good[{3, 4}] << " "
              << bad[{3, 4}] << '\n';

    std::hash<std::string> hs;
    std::cout << "hash(\"abc\") == hash(\"abc\"): "
              << (hs("abc") == hs("abc")) << '\n';
    std::cout << "hash(\"abc\") == hash(\"abd\"): "
              << (hs("abc") == hs("abd")) << '\n';
    std::cout << "std::hash<int>(7) = " << std::hash<int>{}(7)
              << " (identity on libstdc++)\n";
}
```

*Output:*

```text
GoodHash: size=400 buckets=541 non-empty=350 longest chain=2
BadHash : size=400 buckets=541 non-empty=1 longest chain=400
lookup works in both: 12 12
hash("abc") == hash("abc"): 1
hash("abc") == hash("abd"): 0
std::hash<int>(7) = 7 (identity on libstdc++)
```

**Reading the output.** Both maps hold the same 400 entries in 541 buckets. The mixing hash occupied 350 buckets with at most two entries per bucket; the constant hash used a single bucket whose chain has 400 entries, so every operation degenerates into a linear scan. Lookups return the same value (12) in both: a bad hash costs time, not correctness. The string hash is deterministic within a run and distinguishes `abc` from `abd`; the integer hash is the identity on this library.

**Complexity and edge cases.** Good hash: $O(1)$ average per operation; constant hash: $O(n)$, so filling the bad map is $O(n^2)$ comparisons in total. Edge cases: equal keys must hash equally (the key equality and hash must be consistent); never hash only part of the data that takes part in equality unless it is also used consistently; `std::hash` values may differ between runs or platforms (do not persist them).

### 5.6 A flat associative container (sorted vector)

**Pseudocode.**

```text
FlatMap<K, V> keeps a vector<pair<K, V>> sorted by key
operator[](key): position = lower_bound(key);
  insert {key, V{}} there if the key is absent; return the value
find(key): binary search; pointer to the value or nullptr
compare element spacing with that of std::map nodes
keep a map iterator across an insertion
```

```cpp
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <map>
#include <utility>
#include <vector>

// A minimal sorted-vector map: the idea behind std::flat_map
// (C++23).
template <typename K, typename V>
class FlatMap {
public:
    using value_type = std::pair<K, V>;

    V& operator[](const K& key) {
        auto it = lower(key);
        if (it == data_.end() || it->first != key)
            it = data_.insert(it, {key, V{}});
        return it->second;
    }
    const V* find(const K& key) const {
        auto it = lower(key);
        return (it != data_.end() && it->first == key)
                   ? &it->second
                   : nullptr;
    }
    std::size_t size() const { return data_.size(); }
    auto begin() const { return data_.begin(); }
    auto end() const { return data_.end(); }

private:
    typename std::vector<value_type>::const_iterator lower(
        const K& key) const {
        return std::lower_bound(
            data_.begin(), data_.end(), key,
            [](const value_type& e, const K& k) {
                return e.first < k;
            });
    }
    typename std::vector<value_type>::iterator lower(
        const K& key) {
        return std::lower_bound(
            data_.begin(), data_.end(), key,
            [](const value_type& e, const K& k) {
                return e.first < k;
            });
    }
    std::vector<value_type> data_;
};

int main() {
    FlatMap<int, char> f;
    for (int k : {30, 10, 20, 40})
        f[k] = static_cast<char>('a' + k / 10);
    for (const auto& [k, v] : f) std::cout << k << v << ' ';
    std::cout << "\nfind(20)=" << *f.find(20)
              << " find(25)=" << (f.find(25) ? "found" : "null")
              << '\n';

    auto a0 = reinterpret_cast<std::intptr_t>(&*f.begin());
    auto a1 = reinterpret_cast<std::intptr_t>(&*(f.begin() + 1));
    std::cout << "flat: element stride = " << (a1 - a0)
              << " bytes (sizeof pair = "
              << sizeof(std::pair<int, char>) << ")\n";

    std::map<int, char> m{
        {10, 'b'}, {20, 'c'}, {30, 'd'}, {40, 'e'}};
    auto b0 = reinterpret_cast<std::intptr_t>(&*m.begin());
    auto b1 =
        reinterpret_cast<std::intptr_t>(&*std::next(m.begin()));
    std::cout << "std::map: node spacing is "
              << ((b1 - b0) == (a1 - a0) ? "the same"
                                         : "different")
              << " (separate heap nodes)\n";

    auto keep = m.find(30);
    m[5] = 'z';
    std::cout << "map iterator survives insertion: "
              << keep->second << '\n';
    std::cout << "flat insert below all " << f.size()
              << " keys shifts all " << f.size() << " entries\n";
}
```

*Output:*

```text
10b 20c 30d 40e 
find(20)=c find(25)=null
flat: element stride = 8 bytes (sizeof pair = 8)
std::map: node spacing is different (separate heap nodes)
map iterator survives insertion: d
flat insert below all 4 keys shifts all 4 entries
```

**Reading the output.** The four keys inserted in the order 30, 10, 20, 40 come out sorted. `find(20)` gives `c` and `find(25)` finds nothing. In the flat map the second element is exactly 8 bytes (one `pair<int, char>`) after the first, whereas map nodes are individual allocations with larger and irregular distances. The map iterator `keep` remained valid after inserting key 5, which a vector-based structure cannot promise; the last line states the cost of the flat design, element shifting on insertion.

**Complexity and edge cases.** Lookup $O(\log n)$ comparisons on contiguous memory; insertion $O(n)$ moves; building from sorted input $O(n)$. Edge cases: the model returns a pointer into the vector that is invalidated by the next insertion; `std::flat_map` (C++23) offers a full interface but the same invalidation rules.

### 5.7 `stack`, `queue`, `priority_queue` and the heap algorithms

**Pseudocode.**

```text
stack: push 1,2,3; pop all while printing top
queue: push 1,2,3; print front and back; pop all
priority_queue<int> (max) and with greater<> (min): push 5 1 8 3 9 2
priority_queue of Task ordered by priority
vector heap: make_heap, push_heap(11), pop_heap, is_heap, sort_heap
top 3 of a stream with a min-heap of size 3
```

```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <queue>
#include <stack>
#include <string>
#include <vector>

struct Task {
    int priority;
    std::string name;
};
struct ByPriority {
    bool operator()(const Task& a, const Task& b) const {
        return a.priority < b.priority;  // max-heap on priority
    }
};

void show(const char* label, const std::vector<int>& v) {
    std::cout << label << ':';
    for (int x : v) std::cout << ' ' << x;
    std::cout << '\n';
}

int main() {
    std::stack<int> st;
    for (int i = 1; i <= 3; ++i) st.push(i);
    std::cout << "stack top=" << st.top() << ", pops:";
    while (!st.empty()) {
        std::cout << ' ' << st.top();
        st.pop();
    }
    std::cout << '\n';

    std::queue<int> q;
    for (int i = 1; i <= 3; ++i) q.push(i);
    std::cout << "queue front=" << q.front()
              << " back=" << q.back() << ", pops:";
    while (!q.empty()) {
        std::cout << ' ' << q.front();
        q.pop();
    }
    std::cout << '\n';

    std::priority_queue<int> maxh;
    std::priority_queue<int, std::vector<int>, std::greater<>>
        minh;
    for (int x : {5, 1, 8, 3, 9, 2}) {
        maxh.push(x);
        minh.push(x);
    }
    std::cout << "max-heap pops:";
    while (!maxh.empty()) {
        std::cout << ' ' << maxh.top();
        maxh.pop();
    }
    std::cout << "\nmin-heap pops:";
    while (!minh.empty()) {
        std::cout << ' ' << minh.top();
        minh.pop();
    }
    std::cout << '\n';

    std::priority_queue<Task, std::vector<Task>, ByPriority>
        tasks;
    tasks.push({2, "report"});
    tasks.push({9, "fix outage"});
    tasks.push({5, "review"});
    std::cout << "first task: " << tasks.top().name << '\n';

    // The heap algorithms behind priority_queue, on a plain
    // vector.
    std::vector<int> v{4, 10, 3, 5, 1, 8, 7};
    std::make_heap(v.begin(), v.end());
    show("make_heap  ", v);
    v.push_back(11);
    std::push_heap(v.begin(), v.end());
    show("push_heap 11", v);
    std::pop_heap(v.begin(), v.end());
    std::cout << "pop_heap moved the max to the back: "
              << v.back() << '\n';
    v.pop_back();
    std::cout << "is_heap after pop: "
              << std::is_heap(v.begin(), v.end()) << '\n';
    std::sort_heap(v.begin(), v.end());
    show("sort_heap  ", v);

    // Top-3 largest of a stream with a size-3 min-heap.
    std::priority_queue<int, std::vector<int>, std::greater<>>
        top3;
    for (int x : {7, 2, 9, 4, 11, 6, 3, 10}) {
        top3.push(x);
        if (top3.size() > 3) top3.pop();
    }
    std::cout << "top 3 kept (smallest first):";
    while (!top3.empty()) {
        std::cout << ' ' << top3.top();
        top3.pop();
    }
    std::cout << '\n';
}
```

*Output:*

```text
stack top=3, pops: 3 2 1
queue front=1 back=3, pops: 1 2 3
max-heap pops: 9 8 5 3 2 1
min-heap pops: 1 2 3 5 8 9
first task: fix outage
make_heap  : 10 5 8 4 1 3 7
push_heap 11: 11 10 8 5 1 3 7 4
pop_heap moved the max to the back: 11
is_heap after pop: 1
sort_heap  : 1 3 4 5 7 8 10
top 3 kept (smallest first): 9 10 11
```

**Reading the output.** The stack returns `3 2 1`, the queue `1 2 3`. The max-heap yields `9 8 5 3 2 1` and the min-heap (with `std::greater<>`) the reverse. The custom comparator put the priority-9 task first. The heap-algorithm lines match the hand trace of Section 4.5: `make_heap` gives `10 5 8 4 1 3 7`; after appending 11, `push_heap` gives `11 10 8 5 1 3 7 4`; `pop_heap` moved the maximum 11 to the last position (`v.back()`), which `pop_back` then removed leaving a valid heap (`is_heap` is 1); `sort_heap` finally produces the ascending order. The size-3 min-heap kept `9 10 11` from the stream.

**Complexity and edge cases.** `push` and `pop`: $O(\log n)$; `top`: $O(1)$; `make_heap`: $O(n)$; `sort_heap`: $O(n \log n)$; top-$k$ of a stream: $O(n \log k)$ time and $O(k)$ memory. Edge cases: `top`, `front` and `pop` on empty adaptors are undefined; the default `priority_queue` is a *max*-heap; `sort_heap` requires an existing heap; elements cannot be updated in place.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: Choosing a container from the requirements

**Problem.** Pick a container for each requirement and state the cost of the critical operation. (a) A matrix of $500 \times 500$ doubles that is read by row and column index. (b) A FIFO buffer of incoming messages: add at the back, remove from the front, a million per second. (c) An autocomplete index: a sorted set of 200 000 words, queried for "all words starting with `pre`". (d) A set of 10 million user ids, queried only for membership.

**Given.** The container tables of Sections 2 and 3.

**Required.** Container and cost for each case.

**Concept.** Match the dominant operation to the container's cheap operations.

**Approach.** Identify the dominant operation, then eliminate containers where it is $O(n)$ or has poor locality.

**Solution.**

1. (a) Index arithmetic with no insertions: a single `std::vector<double>` of $250\,000$ elements accessed at `r * 500 + c` ($O(1)$, contiguous); or `std::array` if $500 \times 500$ doubles ($2$ MB) fit where it is declared (a stack array of that size would be risky, so a vector).
2. (b) Both-end access: `std::queue<Message>` on its default `std::deque` ($O(1)$ push and pop, no element shifting).
3. (c) Ordered keys plus a range query: `std::set<std::string>`; the words with prefix `pre` form the range `[lower_bound("pre"), lower_bound("prf"))`, found in $O(\log n)$ and then iterated. A sorted `vector` with the same bounds is a better read-only choice (Section 2.8).
4. (d) No order, pure membership: `std::unordered_set<std::uint64_t>` with `reserve(10'000'000)`: $O(1)$ average lookup and no rehashing while filling; a sorted vector with `binary_search` is the compact alternative.

**Answer.** (a) `vector` with index arithmetic; (b) `queue` over `deque`; (c) `set` (or sorted vector) with `lower_bound`; (d) `unordered_set` with `reserve`.

**Interpretation.** None of the choices needed a linked list: the question was always "which operation dominates, and do I need order?".

### Worked Example 2: Lookup cost in a tree and in a sorted array

**Problem.** For $n = 1000$ and $n = 10^6$ elements, bound the number of nodes visited in a red-black tree `std::map` lookup and compare with the comparisons of binary search in a sorted vector.

**Given.** $h \le 2\log_2(n+1)$ (Section 4.1); binary search needs at most $\lceil \log_2(n + 1) \rceil$ comparisons.

**Required.** The two bounds for each $n$.

**Concept.** Tree height versus halving.

**Approach.** Substitute and round.

**Solution.**

1. $n = 1000$: $\log_2 1001 \approx 9.97$, so tree height $\le 2 \times 9.97 = 19.9$, at most 19 nodes; binary search $\lceil 9.97 \rceil = 10$ comparisons.
2. $n = 10^6$: $\log_2(1000001) \approx 19.93$; tree $\le 39$; binary search $\lceil 19.93 \rceil = 20$.
3. In practice the red-black tree is usually not worst-case: the height is typically between $\log_2 n$ and $1.5 \log_2 n$; the bound is the guarantee.

**Answer.** Tree: at most 19 and 39 node visits; sorted array: 10 and 20 comparisons.

**Interpretation.** The comparison counts are equal in order of magnitude; the difference in practice is that each tree step is a pointer dereference (possible cache miss) while a binary search stays in one contiguous array, which is the argument for flat containers on read-mostly data.

### Worked Example 3: A hash table by hand

**Problem.** A table with $m = 7$ buckets and $\mathrm{hash}(k) = k \bmod 7$ uses chaining, appending to the end of a chain. Insert $10, 3, 17, 24, 8, 15$. Give the buckets, the load factor, the longest chain and the number of comparisons to find $24$, to fail to find $31$ and to fail to find $5$.

**Given.** Keys and $m = 7$.

**Required.** The table and the three search costs.

**Concept.** Bucket index and chaining (Section 2.5).

**Approach.** Compute each key's bucket, append to the chain, then count comparisons along chains.

**Solution.**

1. Buckets: $10 \bmod 7 = 3$, $3 \bmod 7 = 3$, $17 \bmod 7 = 3$, $24 \bmod 7 = 3$, $8 \bmod 7 = 1$, $15 \bmod 7 = 1$.
2. Table: bucket 1: $8 \to 15$; bucket 3: $10 \to 3 \to 17 \to 24$; the other buckets (0, 2, 4, 5, 6) are empty.
3. Load factor $\alpha = 6/7 \approx 0.857$ (below the limit 1.0, so no rehash); longest chain 4.
4. Find 24: bucket 3, position 4 of the chain: 4 comparisons.
5. Find 31: $31 \bmod 7 = 3$; walk the whole chain, 4 comparisons, then report absent.
6. Find 5: $5 \bmod 7 = 5$, an empty bucket: 0 comparisons.
7. Average successful search: positions are $1 + 2 + 3 + 4$ in bucket 3 and $1 + 2$ in bucket 1, total 13 over 6 keys: $13/6 \approx 2.17$ comparisons.

**Answer.** Chains as above; $\alpha \approx 0.857$; costs 4, 4 and 0.

**Interpretation.** The expectation $1 + \alpha/2 \approx 1.43$ (Section 4.2) is below the observed 2.17 because these particular keys are not "random" modulo 7: four of them share one residue. A prime $m$ helps with structured keys, but a poor hash can always cluster.

### Worked Example 4: Tracing `pop_heap` and the cost of top-$k$

**Problem.** The max-heap array is $[11, 10, 8, 5, 1, 3, 7, 4]$. Trace `pop_heap` (which moves the maximum to the end and restores the heap in the first seven positions) and then count the work to keep the 3 largest of 1000 numbers with a min-heap.

**Given.** Heap indices of Section 2.10.

**Required.** The array after `pop_heap`, and the cost of top-3.

**Concept.** Sift-down; $O(n \log k)$ selection.

**Approach.** Swap root and last, then sift the new root down in the shortened heap.

**Solution.**

1. Swap positions 0 and 7: $[4, 10, 8, 5, 1, 3, 7 \mid 11]$; the heap is now the first seven elements.
2. The root 4 has children 10 (index 1) and 8 (index 2); swap with the larger, 10: $[10, 4, 8, 5, 1, 3, 7 \mid 11]$.
3. The element 4 is now at index 1 with children at indices 3 (value 5) and 4 (value 1); swap with 5: $[10, 5, 8, 4, 1, 3, 7 \mid 11]$.
4. Index 3 has children at indices 7 and 8, which are outside the heap of 7 elements, so sifting stops.
5. Result: heap $[10, 5, 8, 4, 1, 3, 7]$ and the maximum 11 at the end; two swaps, at most $\lfloor \log_2 7 \rfloor = 2$ levels.
6. Top-3 of $n = 1000$: each element is pushed ($O(\log 3)$) and, when the size exceeds 3, the smallest is popped ($O(\log 3)$): about $1000 \times 2 \times \log_2 3 \approx 3200$ elementary steps, against $1000 \log_2 1000 \approx 10\,000$ to sort everything.

**Answer.** $[10, 5, 8, 4, 1, 3, 7]$ with 11 parked at the end; top-3 costs $O(n \log k)$ time and $O(k)$ memory.

**Interpretation.** The result equals the array `make_heap` produced from the original data in Program 7, which is the heap after removing its maximum: a valid heap is not unique, but the set of values is.

### Worked Example 5: Set algebra and `equal_range` by hand

**Problem.** For the sorted sets $A = \{1, 3, 5, 7, 9\}$ and $B = \{3, 4, 5, 6\}$ compute union, intersection, difference $A \setminus B$ and symmetric difference, and bound the comparisons. For a multimap with entries $(\mathrm{a}, 1), (\mathrm{b}, 2), (\mathrm{a}, 3), (\mathrm{c}, 4), (\mathrm{a}, 5)$, give `count("a")`, the values delivered by `equal_range("a")` and the effect of `erase("a")`.

**Given.** `set_union`, `set_intersection`, `set_difference`, `set_symmetric_difference` on sorted ranges; multimap semantics.

**Required.** Results and the bound.

**Concept.** Merge-style algorithms; equivalent keys in a multimap.

**Approach.** Walk both sorted sequences in step.

**Solution.**

1. Union: $\{1, 3, 4, 5, 6, 7, 9\}$ (7 elements).
2. Intersection: $\{3, 5\}$.
3. $A \setminus B$: $\{1, 7, 9\}$.
4. Symmetric difference: $\{1, 4, 6, 7, 9\}$.
5. With $m = 5$ and $n = 4$, each algorithm does at most $2(m + n) - 1 = 17$ comparisons, one linear merge.
6. Multimap: `count("a")` is 3; `equal_range("a")` delivers the values $1, 3, 5$ in insertion order; `erase("a")` removes all three entries and returns 3, leaving `b` and `c`.

**Answer.** As listed; at most 17 comparisons; `erase` returns 3.

**Interpretation.** Because both ranges are sorted, set operations are linear, whereas calling `find` for every element of $A$ in $B$ would be $O(m \log n)$ on a `set`.

---

## 7. Comparative Analysis

### 7.1 Sequence containers

| Aspect | `vector` | `array` | `deque` | `list` | `forward_list` |
|---|---|---|---|---|---|
| Storage | contiguous heap | inside object | chunks | nodes | nodes |
| `operator[]` | $O(1)$ | $O(1)$ | $O(1)$ | no | no |
| Push/pop front | $O(n)$ | no | $O(1)$ | $O(1)$ | $O(1)$ |
| Push/pop back | amortised $O(1)$ | no | $O(1)$ | $O(1)$ | no |
| Insert middle (iterator known) | $O(n)$ | no | $O(n)$ | $O(1)$ | $O(1)$ after |
| Cache behaviour | best | best | good | poor | poor |
| Overhead per element | none | none | small | two pointers plus header | one pointer plus header |
| Iterator category | contiguous | contiguous | random access | bidirectional | forward |
| Reference stability on growth | no | n/a | yes at the ends | yes | yes |

### 7.2 Ordered, unordered and flat associative containers

| Aspect | `map` / `set` | `unordered_map` / `unordered_set` | flat (sorted vector) |
|---|---|---|---|
| Key requirement | strict weak ordering | hash and equality | strict weak ordering |
| Lookup | $O(\log n)$ | $O(1)$ average | $O(\log n)$, contiguous |
| Insert | $O(\log n)$ | $O(1)$ average | $O(n)$ |
| Iteration order | sorted | unspecified | sorted |
| Range queries | yes | no | yes |
| Worst case | $O(\log n)$ | $O(n)$ | $O(\log n)$ lookup |
| Pointer/reference stability | yes | yes | no |
| Iterator stability | yes | no (rehash) | no |
| Memory | high (nodes) | high (nodes plus buckets) | low |

### 7.3 Adaptors and their underlying containers

| Adaptor on | Operation cost | Memory | Remark |
|---|---|---|---|
| `stack` on `vector` | amortised $O(1)$ push | compact | fastest in practice; reallocation moves elements |
| `stack` on `deque` (default) | $O(1)$ | chunked | no big reallocation |
| `stack` on `list` | $O(1)$ | one node per element | allocation per push |
| `queue` on `deque` (default) | $O(1)$ both ends | chunked | the standard choice |
| `queue` on `list` | $O(1)$ | nodes | allowed |
| `queue` on `vector` | not allowed | | no `pop_front` |
| `priority_queue` on `vector` (default) | $O(\log n)$ push and pop | compact | heap in an array |

### 7.4 Ways to put an element into a map

| Call | Key exists | Key absent | Constructs value when key exists? |
|---|---|---|---|
| `m[k] = v` | assigns `v` | default-inserts, then assigns | n/a (needs default constructor) |
| `m.insert({k, v})` | no change | inserts | builds the pair first |
| `m.emplace(k, v)` | no change | inserts | may build the node first |
| `m.try_emplace(k, args...)` | no change | inserts | no (arguments untouched) |
| `m.insert_or_assign(k, v)` | assigns `v` | inserts | n/a |

### 7.5 Commonly confused operations

| Pair | Difference |
|---|---|
| `m[k]` and `m.at(k)` | `[]` inserts a default value when missing; `at` throws `out_of_range` |
| `m.find(k)` and `m.count(k)` | iterator to the element versus 0 or 1; use `contains` (C++20) for a boolean |
| `lower_bound` and `upper_bound` | first element not less than $k$ versus first element greater than $k$ |
| `list::remove(x)` and `std::remove` | the member erases; the algorithm only moves |
| `erase(it)` and `erase(key)` | one position (returns next iterator) versus all elements with the key (returns a count) |
| `size()` and `bucket_count()` | number of elements versus number of buckets |
| `reserve` and `rehash` (unordered) | reserve for $n$ elements at the current load limit; rehash sets a bucket count |
| `set::iterator` and element mutability | the element is `const`; erase and reinsert to change it |
| `queue::front` and `stack::top` | the next element to be removed in each discipline |
| `priority_queue::top` and `pop` | `top` reads the root; `pop` removes it and returns nothing |

---

## 8. Real-World Applications and Case Studies

The scenarios are illustrative workflows built from this note's techniques.

### 8.1 Case study: word frequencies and the top $k$

A text analyser counts how often each word appears (`unordered_map<std::string, int>`, $O(1)$ per word with `reserve`), then reports the $k$ most frequent with a min-heap of size $k$ (Program 7), $O(n + u \log k)$ for $n$ words with $u$ distinct. Sorting all $u$ entries would cost $O(u \log u)$. *Benefits:* linear counting, small memory for the selection. *Limitations:* the iteration order of the map is unspecified, so ties must be broken explicitly (for example, alphabetically) for reproducible output.

### 8.2 Case study: a limit order book

An order book keeps, per side, the price levels sorted: a `std::map<Price, std::deque<Order>>` (bids with `std::greater<>`, asks with the default order). The best price is `begin()`, an order is appended to the deque at its level in $O(1)$ (price-time priority: first in, first out), and a level is erased when its queue empties. Lookups by price are $O(\log L)$ for $L$ levels, typically a few hundred, which is fast; the stability of map iterators allows an order handle to survive other insertions. *Benefits:* sorted access to the best price and stable iterators. *Limitations:* node allocation per level, so latency-critical systems often replace the map by flat or array-indexed structures, trading update cost for cache behaviour (Section 2.8).

### 8.3 Case study: a least-recently-used cache

A cache of $N$ entries keeps a `std::list<Entry>` ordered by recency and an `unordered_map<Key, std::list<Entry>::iterator>` pointing into it. A hit splices the entry to the front of the list in $O(1)$ without invalidating any iterator (`list::splice`), and an eviction removes the list's back and erases its key from the map. *Benefits:* $O(1)$ for lookup, update and eviction, which is possible only because list iterators stay valid. *Limitations:* two containers to keep consistent and a node allocation per entry; intrusive or array-based designs are faster.

### 8.4 Case study: an event-driven simulation

A simulator holds pending events in a `std::priority_queue<Event, std::vector<Event>, Later>` where `Later` compares timestamps so that the earliest event is on top. The main loop pops the earliest event, handles it (possibly pushing new events) and repeats: $O(\log n)$ per event. *Benefits:* simple and fast scheduling. *Limitations:* no cancellation or rescheduling of an event already queued (the usual workaround is a *tombstone* flag checked when the event is popped).

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** *Using `operator[]` on a map for a lookup.* `m[k]` inserts a value-initialised element when `k` is missing, which grows the map, changes `size()` and does not compile on a `const` map (Program 3: the size went from 3 to 4). Use `find`, `contains`, `count` or `at` for lookups, and `try_emplace` or `insert_or_assign` for deliberate insertion.

> **Watch Out:** *Erasing in a loop with a stale iterator.* After `c.erase(it)` the iterator `it` is invalid; `for (auto it = c.begin(); it != c.end(); ++it) if (p(*it)) c.erase(it);` is undefined behaviour. Write `it = c.erase(it)` in the erase branch and `++it` only in the other (for `vector`, `list`, `map`, `set` and `unordered_*`, since C++11 the erase functions all return the next iterator), or use `std::erase_if` (C++20).

> **Watch Out:** *Assuming that an unordered container has an order, or giving it a hash and equality that disagree.* The iteration order of `unordered_map` is unspecified and may change after an insertion, so output that depends on it is not reproducible (sort or use `map`). Equal keys *must* hash equally; a hash that uses fewer fields than equality is legal, one that uses *more* is a bug (equal keys land in different buckets and lookups fail). A constant or poorly mixed hash turns the table into a list (Program 5: chain of 400).

> **Watch Out:** *Treating `std::vector<bool>` as a vector of `bool`.* It packs bits and returns a proxy: `&v[i]` does not compile, `auto x = v[i]` gives a proxy object tied to the vector, and element access is slower than for `vector<char>` (Program 1). If you need real `bool` elements use `std::vector<char>`, `std::deque<bool>` or `std::bitset` for a fixed size.

> **Watch Out:** *Misreading `priority_queue`.* The default is a *max*-heap (`std::less`), so the smallest element needs `std::greater<>`; `top()` and `pop()` on an empty queue are undefined; `pop()` returns nothing, so read `top()` first; elements cannot be updated in place, and iteration over the queue is impossible. A comparator that is not a strict weak ordering corrupts the heap exactly as it corrupts a sort.

> **Watch Out:** *Choosing a container by big-O alone, in particular reaching for `list` or `map` by reflex.* A `list` does an $O(1)$ insertion but needs $O(n)$ pointer chasing to *find* the position and one allocation per element; for sizes up to many thousands a `vector` with $O(n)$ shifts is typically faster because of contiguous memory (topic 10). Start with `vector` and change only when measurement or a stability requirement says so.

> **Watch Out:** *Holding iterators or references across operations that invalidate them.* Growth of a `vector`, a rehash of an `unordered_map` (iterators only; pointers and references survive), an insertion into a flat container and `deque` insertion in the middle all invalidate (topic 6, Section 2.8). Keys of ordered and unordered containers are effectively `const`; to change one, `extract` the node, edit its key and reinsert it (Program 3), never `const_cast`.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Definition and classification).** State the four families of STL containers, one example and one defining guarantee for each, and say when you would choose an ordered container over an unordered one.

*Solution.* **Sequence containers** keep the insertion order (`vector`: contiguous, $O(1)$ indexing; `list`: $O(1)$ insertion at a known position). **Ordered associative containers** keep the keys sorted (`map`, `set`: $O(\log n)$ operations, ordered iteration, range queries). **Unordered associative containers** hash the keys (`unordered_map`: $O(1)$ average lookup, no order). **Adaptors** restrict an interface (`stack`: LIFO; `priority_queue`: highest priority first). Choose an *ordered* container when order matters (sorted output, `lower_bound`, range or nearest-key queries), when a worst-case guarantee is needed ($O(\log n)$ instead of a possible $O(n)$), or when the key has an ordering but no good hash. Choose an *unordered* container for pure lookup of many items, where average $O(1)$ matters. *Why this is correct:* these are the classifications and the guarantees of Sections 2.1 to 2.10.

**Question 2 (Numerical).** An `unordered_map` with `max_load_factor` 1.0 holds $10^6$ elements. Give the minimum number of buckets, the load factor, and the expected number of key comparisons for a successful and an unsuccessful lookup. Repeat for `max_load_factor` 4.0 and explain the trade-off.

*Solution.* With $\alpha_{\max} = 1$ the table needs $m \ge n/\alpha_{\max} = 10^6$ buckets, so $\alpha \le 1$ (after the final rehash, between about 0.4 and 1 in practice). Using Section 4.2: unsuccessful $\le \alpha = 1$ comparison, successful $\le 1 + \alpha/2 = 1.5$. With $\alpha_{\max} = 4$ the table needs only $m \ge 250\,000$ buckets, so $\alpha \le 4$: unsuccessful $\le 4$ comparisons and successful $\le 1 + 4/2 = 3$. The trade-off: a fourfold smaller bucket array (saving $750\,000$ pointers, about 6 MB on a 64-bit machine) against two to three times more comparisons per lookup; note that each comparison follows a pointer to a separately allocated node, so lookups become noticeably slower. Calling `reserve(1000000)` before inserting avoids all rehashes in either case. *Why correct:* the expected chain length is $\alpha$ under uniform hashing.

**Question 3 (Trace).** For `std::list<int> L{1, 2, 3, 4, 5}; std::list<int> M{7, 8};` perform: `auto it = std::next(L.begin(), 2);` (points at 3) `auto jt = L.erase(it);` then `L.push_front(0);` `L.splice(L.end(), M);` `L.reverse();`. Give the list after each step, the value `*jt` and the size of `M`, and state which iterators remain valid.

*Solution.* After `erase(it)` (removes 3): $1, 2, 4, 5$ and `jt` points at $4$ (the returned iterator is the next element). After `push_front(0)`: $0, 1, 2, 4, 5$. After `splice(L.end(), M)`: $0, 1, 2, 4, 5, 7, 8$ and $M$ is empty (size 0): the two nodes were relinked, not copied. After `reverse()`: $8, 7, 5, 4, 2, 1, 0$. The iterator `jt` is still valid and still designates the element 4 after every step (list operations invalidate only iterators to erased elements; `splice` and `reverse` keep iterators valid, and iterators to spliced elements now refer into `L`), so `*jt == 4`. `it` is invalid after the erase. *Why correct:* nodes never move in memory (Section 2.2).

**Question 4 (Program prediction).** Predict the contents and size of `m`:

```text
std::map<std::string, int> m;
m["a"] = 1;
m.insert({"a", 2});
m.insert_or_assign("a", 3);
m.try_emplace("b", 4);
m.try_emplace("b", 5);
int x = m["c"];
```

*Solution.* `m["a"] = 1` inserts `a` and assigns 1. `insert({"a", 2})` does nothing because the key exists (value stays 1). `insert_or_assign("a", 3)` assigns 3. `try_emplace("b", 4)` inserts `b = 4`; the second `try_emplace` does nothing and does not even construct the value 5. `m["c"]` inserts `c` with the value 0, so `x == 0`. The final map is `{a: 3, b: 4, c: 0}` with size 3, iterated in key order. *Why correct:* the behaviours of Section 7.4.

**Question 5 (Priority queue).** For `std::priority_queue<std::pair<int, std::string>, std::vector<std::pair<int, std::string>>, std::greater<>> pq;` push $(3, \text{c})$, $(1, \text{b})$, $(1, \text{a})$, $(2, \text{z})$ and list the pops. Why can the string decide an order?

*Solution.* With `std::greater<>` the heap is a *min*-heap, and pairs compare lexicographically: first by the integer, and by the string when the integers are equal. The smallest pair is $(1, \text{a})$, then $(1, \text{b})$, then $(2, \text{z})$ and finally $(3, \text{c})$. The strings decide only between $(1, \text{a})$ and $(1, \text{b})$, because their first components are equal. The pops are therefore `(1,a) (1,b) (2,z) (3,c)`. Each push and pop costs $O(\log n)$. *Why correct:* `std::pair`'s `operator<` is lexicographic; `greater` reverses it.

**Question 6 (Design judgement).** A program loads a 5 000-entry configuration table at start-up (keys are strings) and then performs 50 million lookups; the table never changes. Choose the container and justify it with costs.

*Solution.* The data is built once and only read, which favours a *flat* container: read the entries into a `vector<pair<string, Value>>`, `std::sort` it once ($O(n \log n)$, with $n = 5000$ that is microseconds), and answer each lookup with `std::lower_bound` (about $\lceil \log_2 5001 \rceil = 13$ string comparisons on contiguous memory). A `std::map` needs the same 13 comparisons but each step follows a pointer to a separate node; an `unordered_map` needs about $1 + \alpha/2 \approx 1.5$ comparisons but must hash the key (cost proportional to its length) and also follows pointers. For 5 000 small entries the sorted vector fits in cache and is usually the fastest and smallest; the unordered map is a close second, and `map` is the slowest of the three. There are no updates, so the $O(n)$ insertion cost of the flat container does not matter. *Why correct:* the judgement uses the cost model of Section 2.8 and the cache argument of topic 10; it should be confirmed by a measurement.

---

## 11. Independent Practice Questions

1. Choose a container (or combination) for each situation and state the cost of the critical operation: (a) a log keeps only the most recent 1000 messages, dropping the oldest when a new one arrives; (b) a table maps $10^7$ stock symbols to their latest price, with almost only lookups; (c) a collection of unique integer ids must support insertion and the query "list all ids between $a$ and $b$"; (d) a text editor buffer receives many insertions in the middle while other parts of the program hold positions into it; (e) a job scheduler must always run the job with the highest priority next.

2. A hash table has $m = 11$ buckets, $\mathrm{hash}(k) = k \bmod 11$ and uses chaining with appending at the end of the chain. Insert $5, 16, 27, 8, 19, 30, 3$. Draw the table, give the load factor and the longest chain, and compute the number of comparisons for a successful search of $27$ and an unsuccessful search of $38$. Repeat the table construction for $m = 13$ and say which size is better for these keys and why.

3. The array $[3, 9, 2, 7, 6, 5, 1]$ is to be turned into a max-heap by the `make_heap` procedure (sift-down from the last parent). Write the array after each sift-down step, then perform two `pop_heap` operations and write the heap and the parked elements after each. State the complexity of the build and of one `pop_heap`.

4. Write a complete C++20 program that merges three sorted `std::vector<int>` into one sorted vector using a `std::priority_queue` that holds the triple (value, source index, position), and prints the result for the inputs `{1, 4, 9}`, `{2, 3, 10}` and `{5, 6, 7, 8}`. Give the time complexity in terms of the total number $N$ of elements and the number $k$ of vectors, and explain why the queue must be a min-heap.

5. Show that inserting $n$ elements one by one into a max-heap with `push_heap` can take $\Theta(n \log n)$ swaps in total, whereas `make_heap` needs only $O(n)$. For the ascending input $1, 2, 3, 4, 5, 6, 7$ pushed one at a time into an initially empty max-heap, count the number of swaps performed by each push, and compare the total with the build-by-sift-down cost of the same seven values.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Definition |
|---|---|
| Sequence container | keeps insertion order (`vector`, `array`, `deque`, `list`, `forward_list`) |
| Ordered associative | sorted keys in a balanced tree (`map`, `set`, multi variants) |
| Unordered associative | hash table, no order (`unordered_map`, `unordered_set`) |
| Flat container | sorted array searched by binary search (`flat_map`, C++23) |
| Adaptor | restricted interface over another container (`stack`, `queue`, `priority_queue`) |
| Hash function | maps a key to `size_t`; equal keys give equal values |
| Collision | two different keys in one bucket |
| Load factor | $\alpha = n/m$, elements per bucket |
| Rehash | rebuild with more buckets when $n/m$ would exceed $\alpha_{\max}$ |
| Heap | complete binary tree in an array with parent $\ge$ children (max-heap) |

### 12.2 Formulas

| Formula | Statement |
|---|---|
| Vector element address | $\mathrm{addr}(v[0]) + i \cdot \mathrm{sizeof}(T)$; matrix index $r \cdot C + c$ |
| Deque position | chunk $\lfloor (o + i)/B \rfloor$, slot $(o + i) \bmod B$ |
| Red-black height | $h \le 2\log_2(n + 1)$ |
| Binary search | at most $\lceil \log_2(n + 1) \rceil$ comparisons |
| Bucket | $b = \mathrm{hash}(k) \bmod m$ |
| Chaining cost | miss $\approx \alpha$; hit $\approx 1 + \alpha/2$ |
| Colliding pairs | $n(n - 1)/(2m)$ |
| Rehash trigger | $n + 1 > \alpha_{\max}\, m$ |
| Heap indices | parent $\lfloor (i-1)/2 \rfloor$; children $2i + 1$, $2i + 2$ |
| Set algorithms | at most $2(m + n) - 1$ comparisons |

Legend: $n$ elements; $m$ buckets (or size of the second range); $\alpha$ load factor; $B$ chunk size; $o$ offset; $i$ index; $h$ tree height; $r, c, C$ row, column, number of columns.

### 12.3 Complexity and properties

| Container | Lookup | Insert | Erase | Order | Iterator stability |
|---|---|---|---|---|---|
| `vector` | $O(1)$ by index | amortised $O(1)$ end | $O(n)$ middle | insertion | no on growth |
| `deque` | $O(1)$ by index | $O(1)$ ends | $O(n)$ middle | insertion | ends: refs stay |
| `list` | $O(n)$ | $O(1)$ at iterator | $O(1)$ at iterator | insertion | yes |
| `map`, `set` | $O(\log n)$ | $O(\log n)$ | $O(\log n)$ | sorted | yes |
| `unordered_*` | $O(1)$ avg | $O(1)$ avg | $O(1)$ avg | none | refs yes, iterators no on rehash |
| flat map | $O(\log n)$ | $O(n)$ | $O(n)$ | sorted | no |
| `priority_queue` | top $O(1)$ | $O(\log n)$ | $O(\log n)$ | by priority | no iterators |

### 12.4 Operation checklist

- `vector`: `reserve` for known size; `at` for checked access; `shrink_to_fit` is a request.
- `list`: member `sort`, `unique` (adjacent only), `remove`, `splice`; `forward_list` has `insert_after` and no `size()`.
- `map`: `[]` inserts; `insert` does not overwrite; `try_emplace`, `insert_or_assign`; `lower_bound`, `upper_bound`, `equal_range`; `extract` to change a key.
- `unordered_*`: needs hash and equality; `reserve(n)`; iteration order unspecified; rehash keeps references, breaks iterators.
- Adaptors: `pop()` returns `void`; never on empty; `priority_queue` is a max-heap by default, use `greater<>` for a min-heap.
- Heap algorithms: `make_heap` $O(n)$, `push_heap`/`pop_heap` $O(\log n)$, `sort_heap` $O(n \log n)$.

### 12.5 Assumptions and traps

- Unordered bounds hold only for a good hash (worst case $O(n)$).
- Equal keys must hash equally; equivalence in ordered containers needs a strict weak ordering.
- `vector<bool>` is not a container of `bool`.
- Erase in a loop with `it = c.erase(it)`.
- Start from `vector`; move to `list`, `map` or `unordered_map` only for a measured or structural reason.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and related topics.** Topic 6 (iterator categories, invalidation, comparators, templates, function objects), topic 4 (move semantics, structured bindings, `emplace`), topic 3 (heap memory and ownership). Next: topic 8 (algorithms and iterator adaptors that operate on these containers), topic 9 (the complexity analysis behind the bounds used here, and core data structures such as trees, heaps and hash tables) and topic 10 (cache locality, which explains why `vector` and flat containers beat node-based ones in practice).

**Established references.**

- Nicolai Josuttis, *The C++ Standard Library: A Tutorial and Reference* (2nd ed.): complete container interfaces and complexities.
- Scott Meyers, *Effective STL*: container selection and pitfalls (items on `erase`, `vector<bool>`, and choosing containers).
- Thomas Cormen, Charles Leiserson, Ronald Rivest, Clifford Stein, *Introduction to Algorithms*: red-black trees, hash tables with chaining, heaps and the derivations of Sections 4.1 to 4.5.
- The ISO C++ standard (containers library clauses) and cppreference.com for the exact complexity and invalidation tables.
- The C++23 proposal for `flat_map` and `flat_set` (P0429, P1222) *(supplementary)*; Abseil and Boost.Container documentation for open-addressing and flat containers *(supplementary)*.

**Optional advanced material (not part of this topic's syllabus).** Allocators and polymorphic memory resources (`std::pmr`), `std::span` and `std::mdspan` for views over contiguous data, open-addressing hash tables (Swiss tables), intrusive containers, concurrent containers, and B-trees as a cache-friendly alternative to red-black trees *(supplementary)*.

**How this connects.** The container decides the iterator category (and hence which algorithms apply), the invalidation rules (and hence which loops are safe), and the memory layout (and hence the real speed). The hash table, the balanced tree and the heap of this topic are the core data structures of topic 9.
