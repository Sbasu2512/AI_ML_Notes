# Complexity and Core Data Structures

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** A program is a recipe, and two recipes for the same dish can differ enormously in effort. Complexity analysis is the language for saying *how much* effort as the amount of food grows: not in seconds (which depend on the kitchen) but in how the number of steps scales. A data structure is the way the ingredients are stored in the pantry: the same set of items can be laid out in a row, chained by pointers, hashed into drawers, arranged in a tree or connected as a network, and each layout makes some questions cheap (is it there? what is the smallest? who is connected to whom?) and others expensive. Mastery is knowing, for each layout, what it makes cheap, what it makes costly and why.

**Scope.** This is topic 9 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the thirteen bullets of "Complexity and Core Data Structures": Big-O, Big-Omega and Big-Theta; time and space complexity; amortized complexity; arrays and dynamic arrays; linked lists; stacks and queues; hash tables; trees and binary search trees; balanced trees; heaps; tries; graphs; and Disjoint Set Union (DSU). It builds on topic 7 (the STL containers that implement many of these structures) and topic 8 (the algorithms that operate on them), and it prepares topic 10 (cache locality, which explains why constant factors differ). The structures are implemented here from first principles in C++20 (compiled with `g++ -std=c++20 -Wall -Wextra -pedantic`, GCC 13, x86-64 Linux) so the mechanisms are visible; the library equivalents are named where they exist. Operation counts are *measured by counters*, not by clocks, so the outputs are reproducible. Material beyond the syllabus (B-trees, red-black rotations in detail, open addressing) is marked *(supplementary)*.

---

## 1. Introduction and Overview

**What the topic is about.** Two linked ideas. First, a vocabulary of asymptotic notation ($O$, $\Omega$, $\Theta$) and cost models (time, space, worst, average and amortized) for predicting how code scales. Second, the standard catalogue of data structures: contiguous arrays, linked lists, stacks and queues, hash tables, binary search trees and their balanced variants, heaps, tries, graphs and the disjoint-set forest.

**Why it matters.** Almost every performance problem is a mismatch between the operations a program performs and the structure that holds its data. An $O(n)$ lookup inside a loop over $n$ items makes an $O(n^2)$ program that works on a thousand items and fails on a million. Knowing the cost table of each structure lets you choose before writing code, and complexity notation lets you justify the choice, in an interview and in a design review alike.

**The problem it addresses.** There is no best data structure; there are trade-offs. An array gives $O(1)$ indexing but $O(n)$ middle insertion; a linked list the opposite; a hash table gives $O(1)$ expected lookup but no order; a balanced tree gives order at $O(\log n)$. This topic provides the language and the catalogue to navigate these trade-offs.

**Relevance within the subject.** Topic 7's `vector`, `list`, `deque`, `map`, `unordered_map`, `priority_queue` are the library versions of these structures; topic 8's `lower_bound` and heap algorithms rest on the analysis here; topic 10 will show that cache behaviour can reorder the ranking predicted by Big-O.

**Prerequisites.** Pointers and dynamic memory (topic 3), classes and templates (topics 2 and 6), STL containers (topic 7), basic logarithms and summations.

**Major components.**

```mermaid
flowchart TD
    T["Complexity and Core Data Structures"] --> A["Analysis"]
    T --> L["Linear structures"]
    T --> H["Hashing"]
    T --> R["Trees"]
    T --> G["Graphs and sets"]
    A --> A1["O, Omega, Theta"]
    A --> A2["Time and space"]
    A --> A3["Amortized"]
    L --> L1["Arrays, dynamic arrays"]
    L --> L2["Linked lists"]
    L --> L3["Stacks, queues"]
    H --> H1["Hash tables"]
    R --> R1["BST"]
    R --> R2["Balanced trees"]
    R --> R3["Heaps"]
    R --> R4["Tries"]
    G --> G1["Graphs"]
    G --> G2["DSU"]
```

*Figure 1. Topic hierarchy. Analysis provides the language; the other four branches are the catalogue of structures, grouped by how they organise data.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Big-O, Big-Omega and Big-Theta

**Definition.** For functions $f, g : \mathbb{N} \to \mathbb{R}_{\ge 0}$: $f(n) = O(g(n))$ if there exist constants $c > 0$ and $n_0$ such that $f(n) \le c\,g(n)$ for all $n \ge n_0$; $f(n) = \Omega(g(n))$ if there exist $c > 0$ and $n_0$ with $f(n) \ge c\,g(n)$ for all $n \ge n_0$; and $f(n) = \Theta(g(n))$ if both hold, that is, $f$ is sandwiched between two constant multiples of $g$.

**Intuition.** $O$ is "grows no faster than", $\Omega$ is "grows at least as fast as", $\Theta$ is "grows exactly like, up to constants". They compare *growth rates* for large inputs and ignore constant factors and lower-order terms, as one compares the speed of a bicycle, a car and a jet by order of magnitude, not by the exact km/h.

**Purpose and significance.** Exact step counts depend on the compiler, the processor and the data. Asymptotic notation strips these away and keeps the part that dominates when $n$ is large, making algorithms comparable on paper before any code runs.

**Detailed explanation.** Three points are frequently confused. First, the notation describes a *function*; "worst case", "average case" and "best case" describe *which function* (which inputs) is being measured. One can state an upper bound $O$ on the best case, or a lower bound $\Omega$ on the worst case. Second, $O$ is only an upper bound: a linear algorithm is also $O(n^2)$, but the claim is weak; $\Theta$ is the precise statement. Third, constants are discarded in the notation, not in reality: an $O(n)$ algorithm with a constant of 1000 loses to an $O(n^2)$ one with a constant of 1 for $n < 1000$. The standard growth ladder, slowest to fastest, is
$$1 \ll \log n \ll \sqrt{n} \ll n \ll n \log n \ll n^2 \ll n^3 \ll 2^n \ll n!.$$
Program 1 shows the ladder by counting loop iterations: for $n = 1000, 2000, 4000, 8000$ the logarithmic loop ran 9, 10, 11, 12 times, the linear loop $n$ times, the $n \log n$ loop 9000, 20 000, 44 000, 96 000 times and the quadratic loop $10^6$ to $6.4 \cdot 10^7$ times. Doubling $n$ multiplied the work by 2 for linear, about 2.2 for $n \log n$ and 4 for quadratic code: the *doubling ratio* is a practical test of the growth class.

**Types and classifications.**

| Notation | Meaning | Reads as | Bound type | Example |
|---|---|---|---|---|
| $O(g)$ | $f \le c\,g$ eventually | at most | upper | $3n + 5 = O(n^2)$ (true, loose) |
| $\Omega(g)$ | $f \ge c\,g$ eventually | at least | lower | $3n + 5 = \Omega(1)$ (true, loose) |
| $\Theta(g)$ | both | exactly (up to constants) | tight | $3n + 5 = \Theta(n)$ |
| $o(g)$ | $f / g \to 0$ | strictly slower | strict upper | $n = o(n^2)$ |
| $\omega(g)$ | $f / g \to \infty$ | strictly faster | strict lower | $n^2 = \omega(n)$ |

| Class | Name | Typical algorithm |
|---|---|---|
| $O(1)$ | constant | array indexing, hash lookup (expected) |
| $O(\log n)$ | logarithmic | binary search, balanced-tree operations |
| $O(n)$ | linear | scan, building a heap |
| $O(n \log n)$ | linearithmic | merge sort, heap sort |
| $O(n^2)$ | quadratic | nested loops, insertion sort |
| $O(2^n)$, $O(n!)$ | exponential, factorial | subset enumeration, permutations |

**Formulation.** A convenient test uses the limit of the ratio:
$$L = \lim_{n \to \infty} \frac{f(n)}{g(n)}: \quad L = 0 \Rightarrow f = o(g);\ \ 0 < L < \infty \Rightarrow f = \Theta(g);\ \ L = \infty \Rightarrow f = \omega(g).$$
*Legend:* $f$ the cost function, $g$ the comparison function, $L$ the limit. *Meaning:* the limit of the ratio classifies the relative growth. *Reasoning:* if the ratio settles at a positive constant, constants $c_1 < L < c_2$ give the sandwich of the definition. *Assumptions:* the limit exists (otherwise use the definition). *Use:* proving a bound quickly. *Example:* $f = 3n^2 + 5n$, $g = n^2$: $L = 3$, so $f = \Theta(n^2)$.

**Short example.**

```text
for i in 0..n-1:          // outer: n times
    for j in 0..i-1:      // inner: i times
        work()            // total n(n-1)/2 -> Theta(n^2)
```

**Visual representation.**

```mermaid
flowchart LR
    C["1"] --> LG["log n"] --> LN["n"] --> NL["n log n"] --> Q["n^2"] --> E["2^n"] --> F["n!"]
```

*Figure 2. The growth ladder from slowest (left) to fastest (right). Moving one step right is usually the difference between "instant" and "unusable" at large $n$.*

**Practical relevance.** Estimating whether a design scales (for $n = 10^6$ and about $10^8$ simple steps per second, $O(n \log n)$ takes a fraction of a second, $O(n^2)$ about three hours), and communicating costs in documentation, in the standard's complexity guarantees and in interviews.

### 2.2 Time and space complexity

**Definition.** **Time complexity** $T(n)$ is the number of elementary operations an algorithm performs as a function of input size $n$. **Space complexity** $S(n)$ is the amount of memory it needs as a function of $n$; **auxiliary space** excludes the input itself. Each can be stated for the **worst case** (the most expensive input of size $n$), the **best case**, or the **average case** (the expectation over a stated input distribution).

**Intuition.** Time is "how long the recipe takes", space is "how much counter space it needs". Often they trade against each other: a hash set spends $O(n)$ memory to make membership $O(1)$ instead of $O(n)$.

**Purpose and significance.** Both resources are finite. Time decides whether a program answers within a deadline, space whether it fits in memory (or in the cache, topic 10). Worst-case bounds give guarantees; average-case bounds describe typical behaviour but depend on assumptions about the data.

**Detailed explanation.** The *model* of computation counts primitive steps (comparisons, assignments, arithmetic) as unit cost, the **RAM model**. Analysis proceeds by counting: a single statement is $O(1)$; a sequence adds, so the maximum term dominates; a loop multiplies the body's cost by its trip count; nested loops multiply, but only when the inner trip count is independent of the outer, otherwise sum it (Program 1: the triangular loop did $n(n-1)/2 = 499\,500$ steps for $n = 1000$); a recursive algorithm gives a recurrence (for example $T(n) = T(n/2) + O(1)$ gives $O(\log n)$). Space includes the stack of recursion: a recursive sum over $n$ items has $O(n)$ stack depth, the loop $O(1)$. Input size $n$ is measured in the natural unit (items, or bits for numbers).

**Types and classifications.**

| Case | Question | Example: linear search for a value |
|---|---|---|
| Worst | most expensive input | absent value: $n$ comparisons |
| Best | cheapest input | first element: 1 comparison |
| Average | expected over a distribution | present, uniformly placed: about $(n+1)/2$ |
| Amortized | average over a sequence of operations, no probability | Section 2.3 |

| Resource | Counted as | Example |
|---|---|---|
| Time | operations | comparisons, moves, pointer hops |
| Space (total) | words of memory including input | array of $n$ ints: $\Theta(n)$ |
| Auxiliary space | extra memory beyond input | in-place reverse: $O(1)$; merge sort: $O(n)$ |
| Stack space | recursion depth | binary search recursive: $O(\log n)$ |

**Formulation.** For consecutive and nested constructs, with $T_A, T_B$ the costs of fragments:
$$T_{A;B} = T_A + T_B = O(\max(T_A, T_B)), \qquad T_{\text{loop}} = \sum_{i=1}^{m} T_{\text{body}}(i).$$
*Legend:* $m$ trip count, $T_{\mathrm{body}}(i)$ cost of the body at iteration $i$. *Meaning:* sequences add, loops sum. *Reasoning:* each iteration's cost is added, and a sum of equal terms is a product. *Assumptions:* unit-cost primitive operations. *Use:* analysing any loop nest. *Example:* $\sum_{i=0}^{n-1} i = n(n-1)/2 = \Theta(n^2)$.

**Short example.**

```text
// Time O(n), auxiliary space O(1): running maximum
best = a[0]
for i in 1..n-1: best = max(best, a[i])
```

**Visual representation.**

```mermaid
flowchart TD
    P["Problem size n"] --> T["Time: count operations"]
    P --> S["Space: count memory"]
    T --> W["Worst / best / average case"]
    S --> X["Auxiliary space and stack depth"]
    T -.->|"trade-off"| S
```

*Figure 3. Time and space are two cost functions of the same input size; they are measured for a chosen case, and the two often trade against each other.*

**Practical relevance.** Deciding between an in-place and a buffer-based algorithm, sizing memory for a service, and reading the complexity guarantees in the standard (for example `std::sort`: $O(n \log n)$ comparisons).

### 2.3 Amortized complexity

**Definition.** The **amortized cost** of an operation is the average cost per operation over a worst-case *sequence* of operations: if any sequence of $m$ operations costs at most $T(m)$ in total, the amortized cost per operation is $T(m)/m$. It involves no probability and is a guarantee about sequences, not about single operations.

**Intuition.** Pay a little extra on every cheap day to cover the occasional expensive one. A dynamic array's occasional $O(n)$ resize is rare enough that, spread over all the cheap pushes, the average cost per push is a constant.

**Purpose and significance.** Worst-case analysis of one operation is too pessimistic for structures with rare expensive steps (resizing, rehashing, path compression). Amortization shows that the *whole usage* is cheap, which is what programs experience.

**Detailed explanation.** Three equivalent techniques prove amortized bounds. The **aggregate method** sums the total cost of $m$ operations and divides. The **accounting method** charges each cheap operation a bit more than its real cost and stores the surplus as credit that pays for the expensive operation. The **potential method** defines a potential function $\Phi$ of the data-structure state and sets the amortized cost to the actual cost plus the change in potential. Program 2 measures the aggregate view: 1000 pushes into a doubling array caused 1023 element copies in total, 1.02 copies per push, below the bound of 2; growing by a constant step of 10 caused 49 500 copies, 49.5 per push, growing with $n$ (quadratic in total). Amortized does not mean *average case*: a single `push_back` really can cost $O(n)$, which matters for latency-sensitive code and for iterator invalidation.

**Types and classifications.**

| Method | Idea | Typical use |
|---|---|---|
| Aggregate | total cost of $m$ operations divided by $m$ | dynamic array doubling |
| Accounting | overcharge cheap operations, bank credits | stack with multipop, queue from two stacks |
| Potential | $\hat c_i = c_i + \Phi(D_i) - \Phi(D_{i-1})$ | DSU, splay trees |

| Notion | Over what | Needs probability? |
|---|---|---|
| Worst case | one operation, worst input | no |
| Average case | one operation, random input | yes |
| Amortized | a sequence of operations | no |

**Formulation.** The potential method:
$$\hat c_i = c_i + \Phi(D_i) - \Phi(D_{i-1}), \qquad \sum_{i=1}^{m} \hat c_i = \sum_{i=1}^{m} c_i + \Phi(D_m) - \Phi(D_0) \ge \sum_{i=1}^{m} c_i \ \text{ if } \Phi(D_m) \ge \Phi(D_0).$$
*Legend:* $c_i$ actual cost of the $i$-th operation, $\hat c_i$ amortized cost, $D_i$ the structure after it, $\Phi$ the potential (stored credit). *Meaning:* the sum of amortized costs bounds the sum of actual costs. *Reasoning:* the potential terms telescope. *Assumptions:* $\Phi \ge 0$ and $\Phi(D_0) = 0$. *Use:* proving that cheap amortized cost covers rare spikes. *Example:* for doubling, $\Phi = 2\cdot\mathrm{size} - \mathrm{capacity}$ gives amortized cost 3 per push (Section 4.3).

**Short example.**

```text
push 1..9 into an array that doubles (capacity 1, 2, 4, 8, 16):
copies at pushes 2, 3, 5, 9 are 1, 2, 4, 8 -> 15 total < 2 * 9
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Pushes["cost of push number i"]
      direction LR
      p1["1: 1"] --- p2["2: 2"] --- p3["3: 3"] --- p4["4: 1"] --- p5["5: 5"] --- p6["6..8: 1 each"] --- p9["9: 9"]
    end
```

*Figure 4. Actual cost of the first nine pushes into a doubling array (one write plus the copies of a resize): spikes at pushes 2, 3, 5 and 9, cheap otherwise. The total (24) is below 3 times 9, so the amortized cost per push is at most 3.*

**Practical relevance.** `std::vector::push_back` and `std::unordered_map::insert` are amortized $O(1)$; real-time systems that cannot tolerate a spike call `reserve` first.

### 2.4 Arrays and dynamic arrays

**Definition.** An **array** is a contiguous block of $n$ equally sized elements addressed by index: element $i$ lives at address $\mathrm{base} + i \cdot \mathrm{sizeof}(T)$. A **dynamic array** (C++ `std::vector`) adds a *size* and a *capacity* and reallocates to a larger block when the capacity is exhausted.

**Intuition.** A row of numbered lockers of the same size: to open locker $i$ you walk straight to it, but to insert a locker in the middle you must shift all the later ones; when the row is full you rent a bigger row and move everything.

**Purpose and significance.** The array is the default structure: $O(1)$ random access, the best cache behaviour (topic 10) and the least memory overhead. Most other structures are built on it (heaps, hash tables, stacks, queues).

**Detailed explanation.** Indexing computes the address in one multiplication and addition: $O(1)$. Appending at the end is $O(1)$ if capacity remains; when `size == capacity` the container allocates a larger block (growth factor $g$, 2 in the program, implementation-defined in libstdc++), moves the elements and frees the old block. Insertion or erasure in the *middle* shifts the tail: $O(n)$. Search in unsorted data is $O(n)$, in sorted data $O(\log n)$ by binary search. Reallocation **invalidates** all pointers, references and iterators, which is a classic bug. Program 2 implements the doubling array and prints the capacities of `std::vector` on this platform: `1 2 4 8 16 32 64` (factor 2).

**Types and classifications.**

| Type | Size | Growth | Example |
|---|---|---|---|
| Static array | fixed at compile time | none | `int a[10]`, `std::array<int, 10>` |
| Dynamic array | runtime, one block | reallocates | `std::vector<int>` |
| Array of arrays (jagged) | rows of different length | per row | `vector<vector<int>>` |
| Matrix in one block (row-major) | $r \times c$ | none | `a[i * c + j]` |
| Ring buffer (circular array) | fixed capacity | none, wraps indices | queue, Section 2.6 |

| Operation | Cost |
|---|---|
| Access `a[i]` | $O(1)$ |
| `push_back` | amortized $O(1)$, worst $O(n)$ |
| `pop_back` | $O(1)$ |
| Insert or erase at position $i$ | $O(n - i)$ |
| Search unsorted / sorted | $O(n)$ / $O(\log n)$ |

**Formulation.** The address of element $i$ and the growth cost:
$$\mathrm{addr}(i) = \mathrm{base} + i \cdot s, \qquad C_{\text{resize total}}(N) = \sum_{j=0}^{\lfloor \log_g N \rfloor} g^j < \frac{g}{g-1}\,N .$$
*Legend:* $s$ element size in bytes, $N$ number of pushes, $g$ growth factor ($g > 1$). *Meaning:* the first gives constant-time indexing, the second bounds all copying done by growth. *Reasoning:* the last resize copies about $N/g$ elements, the one before about $N/g^2$ and so on, a geometric series. *Assumptions:* geometric growth. *Use:* choosing a growth factor and predicting the cost of building a vector. *Example:* $g = 2$: total copies $< 2N$; Program 2: 1023 copies for $N = 1000$.

**Short example.**

```text
std::vector<int> v;  v.reserve(1000);   // one allocation, no copies
for i in 0..999: v.push_back(i);
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Block["contiguous block, capacity 8, size 5"]
      direction LR
      a0["a0"] --- a1["a1"] --- a2["a2"] --- a3["a3"] --- a4["a4"] --- f5["free"] --- f6["free"] --- f7["free"]
    end
    Ptr["data pointer"] --> a0
```

*Figure 5. A dynamic array with size 5 and capacity 8: elements occupy the first five slots, three slots are reserved. A push fills slot 5; a ninth element forces reallocation to capacity 16.*

**Practical relevance.** `std::vector` is the right first choice in most programs; use `reserve` when the final size is known, and `std::array` when it is fixed.

### 2.5 Linked lists

**Definition.** A **linked list** is a sequence of nodes, each holding a value and a pointer to the next node (**singly linked**), optionally also to the previous node (**doubly linked**). The list is accessed through a pointer to its first node, the **head**; the end is marked by a null pointer.

**Intuition.** A treasure hunt: each clue tells you where the next one is. You cannot jump to clue number 50; but once you stand at a clue, inserting a new one after it needs only two changes of the "next" instructions.

**Purpose and significance.** Constant-time insertion and removal *at a known position* without moving other elements, and growth without reallocation. It is the textbook example of pointer-based structures and the basis of chaining in hash tables and of adjacency lists.

**Detailed explanation.** Access by index requires walking from the head: $O(n)$. Insertion at the front is $O(1)$ (create a node, point it at the old head, move the head; Program 3 builds `4 3 2 1` by pushing 1, 2, 3, 4 at the front). Insertion after a node you already hold is $O(1)$; finding that node is $O(n)$. Reversal rewires each `next` pointer in one pass with three pointers (`prev`, `cur`, `nx`), $O(n)$ time and $O(1)$ space (Program 3 turned `4 3 2 1` into `1 2 3 4`). **Cycle detection** uses Floyd's two pointers: a slow pointer advances one step and a fast one two; if there is a cycle they meet, otherwise the fast one reaches null (Program 3: no cycle, then 1 after linking the tail to the second node). Each node costs an allocation plus a pointer (8 bytes on x86-64) and nodes are scattered in memory, so traversal is cache-unfriendly (topic 10); in practice `vector` often beats `list` even for insert-heavy code. In C++ the list owns its nodes: every node must be deleted (the program frees them in a loop) or held by `unique_ptr`/`std::list`.

**Types and classifications.**

| Type | Links | Traversal | Extra | Example |
|---|---|---|---|---|
| Singly linked | `next` | forward only | least memory | `std::forward_list` |
| Doubly linked | `next`, `prev` | both ways, $O(1)$ erase of a held node | 2 pointers | `std::list` |
| Circular | tail points to head | cyclic | no null end | round-robin schedulers |
| With sentinel | dummy head/tail node | uniform code, no special cases | one node | `std::list` implementation |

| Operation | Singly | Doubly |
|---|---|---|
| Insert/erase at front | $O(1)$ | $O(1)$ |
| Insert/erase at back | $O(n)$ (or $O(1)$ with a tail pointer for insert) | $O(1)$ |
| Insert/erase after a held node | $O(1)$ | $O(1)$ |
| Erase a held node itself | $O(n)$ (need predecessor) | $O(1)$ |
| Access by index, search | $O(n)$ | $O(n)$ |

**Formulation.** Inserting node $x$ after node $p$:
$$x.\mathrm{next} \leftarrow p.\mathrm{next}, \qquad p.\mathrm{next} \leftarrow x \quad (\text{order matters}).$$
*Legend:* $p$ the node after which to insert, $x$ the new node. *Meaning:* two pointer assignments splice $x$ into the chain. *Reasoning:* first link $x$ to the successor, then redirect $p$; the reverse order loses the successor. *Assumptions:* $p$ is a valid node. *Use:* every list insertion. *Example:* inserting 5 after 2 in $1 \to 2 \to 3$: $5 \to 3$, then $2 \to 5$.

**Short example.**

```text
Node* n = new Node{5, p->next};   // x.next = p.next
p->next = n;                      // p.next = x
```

**Visual representation.**

```mermaid
flowchart LR
    H["head"] --> N1["1 | next"] --> N2["2 | next"] --> N3["3 | next"] --> NULL["null"]
```

*Figure 6. A singly linked list. Each box is a separately allocated node; arrows are `next` pointers. Reaching the third node requires following two arrows.*

**Practical relevance.** Free lists in memory allocators, LRU caches (doubly linked list plus hash map), undo histories, and chaining buckets; `std::list::splice` moves nodes between lists in $O(1)$.

### 2.6 Stacks and queues

**Definition.** A **stack** is a collection with *last-in, first-out* (LIFO) access: `push` adds on top, `pop` removes the top, `top` reads it. A **queue** is *first-in, first-out* (FIFO): `push` (enqueue) adds at the back, `pop` (dequeue) removes the front. A **deque** allows both at both ends.

**Intuition.** A stack of plates: you take and add at the top. A queue at a ticket counter: the person who arrived first is served first.

**Purpose and significance.** They restrict access to enforce an order that fits a problem: the stack models nesting and undo (function calls, bracket matching, expression evaluation, depth-first search), the queue models waiting and fairness (task scheduling, breadth-first search, buffering).

**Detailed explanation.** Both are *abstract data types* (ADTs): the interface is fixed, the representation is free. A stack is an array with a `top` index (or a linked list with a head); every operation is $O(1)$ (amortized for a dynamic array). A queue on a linked list keeps head and tail pointers; on an array it uses a **circular buffer** with a `head` index and a `count`, so the elements wrap around and no shifting is needed. Program 3's ring of capacity 4 accepted pushes 1 to 4, rejected 5 (full), popped 1 and 2, then accepted 6 and 7 by wrapping, and drained as `3 4 6 7`. A queue can be built from two stacks (an input stack and an output stack, moved over when the output is empty) with amortized $O(1)$ cost. The bracket checker in Program 3 uses a stack: `([])` is balanced, `([)]` is not, because the closing `)` meets `[` on top. In the STL, `std::stack`, `std::queue` and `std::priority_queue` are *container adapters* over `deque` or `vector`; they expose only the restricted interface and no iterators.

**Types and classifications.**

| Structure | Order | Operations | Implementation | STL |
|---|---|---|---|---|
| Stack | LIFO | push, pop, top | array or list | `std::stack` |
| Queue | FIFO | push, pop, front, back | circular array or list | `std::queue` |
| Deque | both ends | push/pop at both ends | block array | `std::deque` |
| Priority queue | by priority | push, pop max, top | heap (Section 2.10) | `std::priority_queue` |
| Circular buffer | FIFO, fixed size | push, pop, wrap | array | none |

| Operation | Stack (array) | Queue (circular array) | Queue (list) |
|---|---|---|---|
| push | amortized $O(1)$ | $O(1)$ until full | $O(1)$ |
| pop | $O(1)$ | $O(1)$ | $O(1)$ |
| peek | $O(1)$ | $O(1)$ | $O(1)$ |
| Search | $O(n)$ | $O(n)$ | $O(n)$ |

**Formulation.** The circular index arithmetic of the ring buffer:
$$\mathrm{back} = (\mathrm{head} + \mathrm{count}) \bmod C, \qquad \mathrm{head}' = (\mathrm{head} + 1) \bmod C .$$
*Legend:* $C$ capacity, $\mathrm{head}$ index of the front element, $\mathrm{count}$ number of elements. *Meaning:* the slot for a new element is the first free slot after the last element, wrapping at $C$. *Reasoning:* modular arithmetic turns the array into a circle, so popping the front frees a slot that a later push can reuse. *Assumptions:* $\mathrm{count} < C$ for a push. *Use:* bounded queues, audio and network buffers. *Example:* $C = 4$, head 2, count 3: the next push goes to $(2 + 3) \bmod 4 = 1$.

**Short example.**

```text
postfix "2 3 4 * + 5 -": push 2, 3, 4; '*' pops 4 and 3, pushes 12;
'+' pops 12 and 2, pushes 14; push 5; '-' gives 14 - 5 = 9
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Stack["stack (LIFO)"]
      direction TB
      s3["top: 4"] --- s2["3"] --- s1["2"]
    end
    subgraph Queue["queue (FIFO)"]
      direction LR
      q1["front: 1"] --- q2["2"] --- q3["back: 3"]
    end
```

*Figure 7. A stack exposes only its top; a queue serves from the front and adds at the back.*

**Practical relevance.** Call stacks, expression parsing, undo, breadth-first search (queue), depth-first search (stack), producer-consumer buffers, job schedulers.

### 2.7 Hash tables

**Definition.** A **hash table** stores key-value pairs in an array of **buckets**; a **hash function** $h$ maps each key to a bucket index, so lookup, insertion and deletion take $O(1)$ time *on average*. When two keys map to the same bucket, a **collision** occurs and is resolved by **chaining** (each bucket holds a list) or **open addressing** *(supplementary)* (probe other slots in the array).

**Intuition.** A filing cabinet with numbered drawers: compute from the name which drawer it goes in, and go straight there. Different names may land in the same drawer; then you look through that drawer only, which is short if the names are spread evenly.

**Purpose and significance.** The fastest general lookup structure when no order is needed: dictionaries, sets, caches, symbol tables, de-duplication, counting.

**Detailed explanation.** A good hash function is deterministic, fast and spreads keys uniformly. The index is $h(k) \bmod m$ for $m$ buckets. The **load factor** $\alpha = n/m$ controls the cost: the expected chain length is $\alpha$, so a lookup costs $O(1 + \alpha)$. When $\alpha$ exceeds a limit (1.0 in `std::unordered_map`, whose `max_load_factor()` printed 1 in Program 4), the table **rehashes**: it allocates about twice as many buckets and re-inserts every element (all indices change, since $m$ changed). Rehashing is $O(n)$ but happens after geometrically spaced growth, so insertion is amortized $O(1)$ (Section 2.3). Program 4 inserted 100 keys into a table that started with 4 buckets; it rehashed 5 times to 128 buckets (load 0.78) and the longest chain had 3 entries; `unordered_map` grew its buckets 1, 13, 29, 59, 127, 257 over 200 integer keys (libstdc++ picks prime sizes). The **worst case** is $O(n)$: if every key lands in one bucket (a poor hash function, or an adversary) the table degenerates into a list. Unlike a tree, a hash table keeps **no order**, so iteration order is unspecified and range queries are impossible. Keys must not change while stored.

**Types and classifications.**

| Collision strategy | How | Load factor limit | Cache | Deletion |
|---|---|---|---|---|
| Separate chaining | list (or vector) per bucket | can exceed 1 | pointer chasing | easy |
| Open addressing *(supplementary)* | probe next slots in the array | below 1, kept about 0.5 to 0.7 | good | needs special deletion markers |

| STL container | Keys | Duplicates | Order |
|---|---|---|---|
| `unordered_set` | key only | no | none |
| `unordered_map` | key to value | no | none |
| `unordered_multiset`, `unordered_multimap` | as above | yes | none |

| Operation | Average | Worst |
|---|---|---|
| Insert | amortized $O(1)$ | $O(n)$ |
| Find | $O(1 + \alpha)$ | $O(n)$ |
| Erase | $O(1 + \alpha)$ | $O(n)$ |
| Iterate all | $O(n + m)$ | $O(n + m)$ |

**Formulation.** Under *simple uniform hashing* (each key equally likely to hash to any bucket, independently):
$$\alpha = \frac{n}{m}, \qquad E[\text{probes, unsuccessful}] = 1 + \alpha, \qquad E[\text{probes, successful}] \approx 1 + \frac{\alpha}{2}.$$
*Legend:* $n$ stored keys, $m$ buckets, $\alpha$ load factor. *Meaning:* the average cost of a lookup is one bucket access plus the average chain walked. *Reasoning:* an unsuccessful search walks the whole chain, whose expected length is $n/m$; a successful one walks, on average, about half of it. *Assumptions:* uniform independent hashing. *Use:* choosing the maximum load factor and sizing a table. *Example:* $n = 100$, $m = 128$: $\alpha = 0.78$, an unsuccessful lookup expects 1.78 steps.

**Short example.**

```text
h("key42") mod 128 -> bucket 77 (say); scan that chain for "key42"
```

**Visual representation.**

```mermaid
flowchart LR
    K["key"] --> HF["h(key) mod m"]
    HF --> B0["bucket 0: empty"]
    HF --> B1["bucket 1: k1 -> k4"]
    HF --> B2["bucket 2: k2"]
    HF --> B3["bucket 3: empty"]
```

*Figure 8. Separate chaining. A key is hashed to a bucket; colliding keys (k1 and k4) share a chain, which is searched linearly.*

**Practical relevance.** `std::unordered_map` for counting words and caching results, symbol tables in compilers, sets for membership tests; supply a custom hash for user types and consider that a sorted `vector` or `map` may be faster for small $n$ or when order is needed.

### 2.8 Trees and binary search trees

**Definition.** A **tree** is a connected acyclic graph, usually drawn with a distinguished **root**; every other node has exactly one **parent**, and a node's **children** are the nodes below it. A **binary tree** allows at most two children (left, right). A **binary search tree (BST)** is a binary tree in which, for every node, all keys in its left subtree are smaller and all keys in its right subtree are larger than the node's key.

**Intuition.** A tournament bracket or a decision flowchart: at each node one comparison discards half of the remaining possibilities, like the game "guess my number" played by halving.

**Purpose and significance.** A BST keeps keys *in sorted order* while allowing search, insertion and deletion in time proportional to the tree's **height** $h$, which is $O(\log n)$ when the tree is balanced. Hash tables cannot give order, sorted arrays cannot insert cheaply; BSTs do both.

**Detailed explanation.** *Terminology:* the **depth** of a node is its distance from the root; the **height** of the tree is the length of the longest root-to-leaf path (here counted in nodes, so a single node has height 1); a **leaf** has no children. *Search:* compare with the node; go left if smaller, right if larger; stop at a match or a null link: at most $h$ comparisons. *Insert:* search for the key; attach a new leaf where the search ended. *Delete:* a leaf is removed; a node with one child is replaced by that child; a node with two children is replaced by its **in-order successor** (the minimum of the right subtree), which is then removed from its old place. *Traversals:* **in-order** (left, node, right) visits the keys in sorted order (Program 5 printed `20 30 40 50 60 70 80`); pre-order (node first) copies a tree; post-order (node last) deletes one; level-order uses a queue. The weakness: the shape depends on the insertion order. Keys inserted in sorted order produce a chain, height $n$: Program 5 gave a plain BST of height 1000 for the keys 1 to 1000, so search degenerates to $O(n)$.

**Types and classifications.**

| Type | Property | Example |
|---|---|---|
| Binary tree | at most 2 children | expression trees |
| Full | each node has 0 or 2 children | Huffman trees |
| Complete | all levels full except possibly the last, filled left to right | heaps |
| Perfect | all leaves at the same depth, $2^h - 1$ nodes | ideal balanced tree |
| Degenerate | each node has one child, height $n$ | BST from sorted input |
| BST | left $<$ node $<$ right | ordered dictionary |

| Traversal | Order | Use |
|---|---|---|
| In-order | left, node, right | sorted output |
| Pre-order | node, left, right | copying, serialising |
| Post-order | left, right, node | deleting, evaluating expressions |
| Level-order | by depth, with a queue | breadth-first, printing by level |

| Operation | Average (random keys) | Worst (degenerate) |
|---|---|---|
| Search, insert, delete | $O(\log n)$ | $O(n)$ |
| Minimum, maximum | $O(\log n)$ | $O(n)$ |
| In-order traversal | $O(n)$ | $O(n)$ |

**Formulation.** The bounds on the height $h$ of a binary tree with $n$ nodes:
$$\lceil \log_2 (n+1) \rceil \le h \le n .$$
*Legend:* $h$ height in nodes, $n$ node count. *Meaning:* a BST operation costs $O(h)$, between logarithmic and linear. *Reasoning:* level $i$ holds at most $2^{i-1}$ nodes, so $n \le 2^h - 1$ gives the lower bound; a chain gives the upper. *Assumptions:* binary tree. *Use:* judging the effect of balancing. *Example:* $n = 1000$: $h \ge 10$; the degenerate tree has $h = 1000$ (Program 5).

**Short example.**

```text
insert 50 30 70 20 40 60 80 -> perfect tree of height 3
search 60: 50 (go right) -> 70 (go left) -> 60 found, 3 comparisons
```

**Visual representation.**

```mermaid
flowchart TD
    R50["50"] --> L30["30"]
    R50 --> R70["70"]
    L30 --> L20["20"]
    L30 --> L40["40"]
    R70 --> R60["60"]
    R70 --> R80["80"]
```

*Figure 9. A perfect BST on seven keys. Every left descendant is smaller and every right descendant larger than its ancestor; an in-order walk prints `20 30 40 50 60 70 80`.*

**Practical relevance.** The basis of ordered containers, expression trees in compilers, file-system hierarchies, decision trees in machine learning.

### 2.9 Balanced trees

**Definition.** A **balanced tree** is a search tree whose height is kept $O(\log n)$ by an invariant restored after every modification. An **AVL tree** requires that, for every node, the heights of its two subtrees differ by at most 1 (the **balance factor** $\in \{-1, 0, 1\}$). A **red-black tree** colours nodes red or black under rules that bound the longest path to at most twice the shortest.

**Intuition.** A self-righting boat: whenever an insertion tips the tree too far to one side, a local **rotation** rearranges a few pointers to restore the balance without breaking the search order.

**Purpose and significance.** It removes the BST's weakness, so that search, insertion and deletion are $O(\log n)$ in the *worst* case regardless of the insertion order.

**Detailed explanation.** A **rotation** changes the shape of a subtree but keeps the in-order sequence. A right rotation about $y$ with left child $x$ makes $x$ the parent and gives $x$'s former right subtree to $y$ (Program 5's `rot_right`); a left rotation is the mirror image. After inserting into an AVL tree, going back up the path the algorithm recomputes heights; at the first node whose balance factor leaves $[-1, 1]$ one of four cases applies: **left-left** (single right rotation), **right-right** (single left rotation), **left-right** (left rotation of the child, then right rotation), **right-left** (mirror). Inserting 10, 20, 30 produces a right-right case: one left rotation makes 20 the root (Program 5: root 20, height 2, 1 rotation). For the sorted keys 1 to 1000 the AVL tree had height 10 after 990 rotations, against 1000 for the plain BST. AVL trees are more rigidly balanced (faster lookups), red-black trees do fewer rotations on updates (the choice of `std::map` and `std::set` in libstdc++). **B-trees** *(supplementary)* generalise the idea to nodes with many keys, to minimise disk or cache-line accesses, and underlie databases and file systems.

**Types and classifications.**

| Tree | Balance rule | Height bound | Rotations per insert / delete | Used in |
|---|---|---|---|---|
| AVL | subtree heights differ by $\le 1$ | $< 1.44 \log_2 (n+2)$ | $\le 2$ / $O(\log n)$ | lookup-heavy workloads |
| Red-black | colour rules, no red-red, equal black heights | $\le 2 \log_2 (n+1)$ | $\le 2$ / $\le 3$ | `std::map`, `std::set` |
| B-tree *(supplementary)* | all leaves at the same depth, nodes half full | $O(\log_t n)$, $t$ keys per node | splits and merges | databases, file systems |
| Splay *(supplementary)* | recent nodes moved to the root | amortized $O(\log n)$ | many | caches |

| Case | Shape (z unbalanced node) | Fix |
|---|---|---|
| Left-left | new key in left subtree of left child | right rotation at $z$ |
| Right-right | new key in right subtree of right child | left rotation at $z$ |
| Left-right | new key in right subtree of left child | left at child, then right at $z$ |
| Right-left | new key in left subtree of right child | right at child, then left at $z$ |

**Formulation.** For an AVL tree the balance factor and the minimum node count $N(h)$ of a tree of height $h$:
$$b(v) = h(v.\mathrm{left}) - h(v.\mathrm{right}) \in \{-1, 0, 1\}, \qquad N(h) = N(h-1) + N(h-2) + 1 .$$
*Legend:* $b(v)$ balance factor of node $v$, $h(\cdot)$ height of a subtree (0 for empty), $N(h)$ fewest nodes an AVL tree of height $h$ can have. *Meaning:* the recurrence counts the sparsest allowed tree, one whose subtrees have heights $h - 1$ and $h - 2$. *Reasoning:* the sparsest tree has a root and two subtrees of minimal size, the taller being $h - 1$ and the shorter $h - 2$. *Assumptions:* $N(0) = 0$, $N(1) = 1$. *Use:* proving $h = O(\log n)$ (Section 4.5). *Example:* $N(2) = 2$, $N(3) = 4$, $N(4) = 7$, $N(5) = 12$.

**Short example.**

```text
insert 10, 20, 30 (right-right case at 10):
  10             20
    \    ->     /  \
     20        10   30      one left rotation at 10
       \
        30
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Before["before: unbalanced at 10"]
      direction TB
      b10["10"] --> b20["20"] --> b30["30"]
    end
    subgraph After["after left rotation at 10"]
      direction TB
      a20["20"] --> a10["10"]
      a20 --> a30["30"]
    end
    Before ==>|"rotate left"| After
```

*Figure 10. A left rotation turns a right-leaning chain of three nodes into a balanced triple, preserving the in-order sequence 10, 20, 30.*

**Practical relevance.** `std::map`, `std::set`, `std::multimap` (red-black trees) give sorted iteration and $O(\log n)$ operations with worst-case guarantees; databases use B-trees.

### 2.10 Heaps

**Definition.** A **binary heap** is a *complete* binary tree stored in an array that satisfies the **heap property**: in a **min-heap** every node's key is less than or equal to its children's keys (so the root is the minimum); in a **max-heap** every node's key is greater than or equal to its children's (the root is the maximum). A **priority queue** is the abstract type that supports *insert* and *extract the best element*; the heap is its standard implementation.

**Intuition.** A company hierarchy where every manager outranks their direct reports: the top boss is always the highest-ranked person, but two employees on different branches are not compared. Finding the best is instant; fully sorting everyone is not promised.

**Purpose and significance.** Efficient access to the minimum or maximum under a stream of insertions and removals: schedulers, Dijkstra's algorithm, event simulation, top-$k$ selection, heap sort.

**Detailed explanation.** Because the tree is complete, it needs no pointers. With 0-based indices, the children of node $i$ are $2i + 1$ and $2i + 2$ and its parent is $\lfloor (i-1)/2 \rfloor$. **Insert (sift-up):** append at the end, then swap with the parent while smaller than it: at most $h = \lfloor \log_2 n \rfloor$ swaps. **Extract-min (sift-down):** take the root, move the last element to the root, then swap it with the smaller child while it is larger than that child: $O(\log n)$. **Build-heap** from an unsorted array: run sift-down on every non-leaf from the last parent back to the root, in $O(n)$ total (Section 4.6), cheaper than $n$ inserts at $O(n \log n)$. **Heap sort** builds a max-heap and repeatedly moves the maximum to the end: $O(n \log n)$, in place, not stable. Program 6 pushed `5 3 8 1 9 2` and the array became `1 3 2 5 9 8`; popping returned `1 2 3 5 8 9`. Note that the array is *not sorted*; only each parent is no larger than its children. `std::make_heap` on `4 10 3 5 1 7` gave the max-heap array `10 5 7 4 1 3`, `std::sort_heap` then sorted it, and a size-3 min-heap kept the three largest values `23 42 99` of a stream of eight numbers. A heap supports no efficient search or arbitrary deletion, and the standard `priority_queue` is a **max**-heap by default (use `std::greater` for a min-heap).

**Types and classifications.**

| Heap | Order | Peek | Insert | Extract | Notes |
|---|---|---|---|---|---|
| Min-heap | parent $\le$ children | $O(1)$ | $O(\log n)$ | $O(\log n)$ | Dijkstra, schedulers |
| Max-heap | parent $\ge$ children | $O(1)$ | $O(\log n)$ | $O(\log n)$ | default `priority_queue` |
| $d$-ary heap *(supplementary)* | $d$ children | $O(1)$ | $O(\log_d n)$ | $O(d \log_d n)$ | fewer levels, cache-friendly |
| Fibonacci heap *(supplementary)* | lazy trees | $O(1)$ | $O(1)$ amortized | $O(\log n)$ amortized | theory of graph algorithms |

| Operation | Cost |
|---|---|
| `top` | $O(1)$ |
| `push` | $O(\log n)$ |
| `pop` | $O(\log n)$ |
| `make_heap` | $O(n)$ |
| `sort_heap` | $O(n \log n)$ |
| Search for arbitrary key | $O(n)$ |

**Formulation.** Index arithmetic and the heap property for a min-heap:
$$\mathrm{left}(i) = 2i + 1,\quad \mathrm{right}(i) = 2i + 2,\quad \mathrm{parent}(i) = \left\lfloor \frac{i-1}{2} \right\rfloor,\quad a[\mathrm{parent}(i)] \le a[i].$$
*Legend:* $a$ the array, $i$ a 0-based index. *Meaning:* a complete tree is laid out level by level in the array and the formulas navigate it. *Reasoning:* level $k$ occupies indices $2^k - 1$ to $2^{k+1} - 2$, so doubling the index moves one level down. *Assumptions:* complete tree. *Use:* implementing and analysing every heap operation. *Example:* node 4 has parent $\lfloor 3/2 \rfloor = 1$ and children 9 and 10.

**Short example.**

```text
min-heap [1, 3, 2, 5, 9, 8]
parent of index 4 (value 9) is index 1 (value 3): 3 <= 9
extract: 1 leaves, last (8) goes to the root and sifts down
```

**Visual representation.**

```mermaid
flowchart TD
    n1["1"] --> n3["3"]
    n1 --> n2["2"]
    n3 --> n5["5"]
    n3 --> n9["9"]
    n2 --> n8["8"]
```

*Figure 11. The min-heap `[1, 3, 2, 5, 9, 8]` drawn as a tree: each parent is smaller than its children, and the levels fill from the left, so the tree is complete.*

**Practical relevance.** `std::priority_queue`, task schedulers by priority, Dijkstra and Prim, merging $k$ sorted streams, and keeping the top-$k$ of a stream with a size-$k$ heap.

### 2.11 Tries

**Definition.** A **trie** (prefix tree) is a rooted tree in which each edge is labelled with a symbol (a character) and each root-to-node path spells a prefix of the stored strings; a flag on a node marks that the path to it is a complete stored word.

**Intuition.** A dictionary's thumb index taken to the extreme: the first letter picks a section, the second letter a subsection, and so on. Words sharing a beginning share the path, so the common prefix is stored once.

**Purpose and significance.** Operations that depend on the *length of the key*, not on the number of keys: lookup and insertion cost $O(L)$ for a word of length $L$, however many words are stored, and prefix queries (autocomplete, spell-check, IP routing) are natural.

**Detailed explanation.** Each node has one child pointer per alphabet symbol (26 in Program 7, an array of `unique_ptr`) plus an `end` flag; a counter `pass` stores how many words go through the node. *Insert:* walk down creating missing nodes, set `end` at the last node. *Search:* walk down; the word is present if the walk succeeds and `end` is set (so `ca` is not a word although it is a prefix of three: Program 7 reported `contains car: 1, ca: 0, cats: 0`). *Prefix count:* the `pass` counter at the prefix node (4 words start with `ca`, 2 with `do`). *Enumeration:* a depth-first walk from a prefix node visits the completions in alphabetical order: `car care cart`. Program 7 inserted six words totalling 19 characters into only 10 nodes, because `car`, `cart`, `care`, `cat` share `ca` and `dog`, `do` share `do`. The cost is memory: a node with 26 pointers is 208 bytes on x86-64 even if it has one child; alternatives are a hash map or a sorted list of children, or a compressed (radix) trie *(supplementary)*.

**Types and classifications.**

| Variant | Node children | Memory | Use |
|---|---|---|---|
| Array trie | fixed array of $|\Sigma|$ pointers | high, fast | small alphabets |
| Map trie | hash or ordered map per node | proportional to used edges | large alphabets, Unicode |
| Compressed (radix) trie *(supplementary)* | edges labelled with strings | low | routing tables, file paths |
| Binary trie | bits as symbols | moderate | IP prefix matching, XOR maximisation |

| Operation | Time | Notes |
|---|---|---|
| Insert word of length $L$ | $O(L)$ | independent of word count |
| Search | $O(L)$ | compare hash table: $O(L)$ for hashing too |
| Prefix existence / count | $O(L)$ | trie advantage |
| List all words with a prefix | $O(L + \text{output})$ | alphabetical |
| Space | $O(\text{total characters})$ worst case, times alphabet pointers | |

**Formulation.** The size bounds:
$$n_{\text{nodes}} \le 1 + \sum_{w} |w|, \qquad \text{memory} \approx n_{\text{nodes}} \cdot (|\Sigma| \cdot p + c).$$
*Legend:* $w$ a stored word, $|w|$ its length, $|\Sigma|$ alphabet size, $p$ pointer size, $c$ per-node flags and counters. *Meaning:* at most one new node per character, and prefix sharing reduces it. *Reasoning:* inserting a word creates a node only where its path leaves the existing trie. *Assumptions:* array-based nodes. *Use:* estimating memory. *Example:* 19 characters inserted gave 10 nodes including the root, well below $1 + 19 = 20$.

**Short example.**

```text
insert car, cart, care, cat:
  root -c-> -a-> -r-> [car] -t-> [cart]
                        \-e-> [care]
                 \-t-> [cat]
```

**Visual representation.**

```mermaid
flowchart TD
    root(("root")) -->|c| c1["c"]
    c1 -->|a| a1["a"]
    a1 -->|r| r1["r: word car"]
    a1 -->|t| t1["t: word cat"]
    r1 -->|t| t2["t: word cart"]
    r1 -->|e| e1["e: word care"]
    root -->|d| d1["d"]
    d1 -->|o| o1["o: word do"]
    o1 -->|g| g1["g: word dog"]
```

*Figure 12. The trie of the six words of Program 7. Shared prefixes (`ca`, `do`) are stored once; nodes marked "word" have the end flag.*

**Practical relevance.** Autocomplete and spell-check, longest-prefix match in IP routers, T9 and keyboard prediction, word games, and dictionary compression.

### 2.12 Graphs

**Definition.** A **graph** $G = (V, E)$ consists of a set $V$ of **vertices** (nodes) and a set $E$ of **edges**, each connecting two vertices. In a **directed** graph an edge $(u, v)$ goes from $u$ to $v$; in an **undirected** graph it is symmetric. A **weighted** graph attaches a number (cost) to each edge.

**Intuition.** A road map: cities are vertices, roads are edges, distances are weights. Many problems (shortest route, connectivity, scheduling with dependencies, networks, social links) are questions about such a map.

**Purpose and significance.** Graphs model relationships; trees, lists and even grids are special cases. Graph algorithms answer: Is $B$ reachable from $A$? What is the cheapest path? Which cities form one connected region? What is the cheapest way to connect all of them?

**Detailed explanation.** *Representation.* An **adjacency list** stores, for each vertex, the list of its neighbours (with weights): space $O(V + E)$, ideal for sparse graphs (Program 8 uses `vector<vector<pair<int,int>>>`). An **adjacency matrix** is a $V \times V$ table: space $O(V^2)$, $O(1)$ edge test, ideal for dense graphs. *Traversal.* **Breadth-first search (BFS)** explores by layers using a queue and finds the fewest-edge distances in an unweighted graph (Program 8, from vertex 0: order `0 1 2 5 3 4`, levels `0 1 1 2 2 1`). **Depth-first search (DFS)** follows a path as far as possible, then backtracks, using recursion or a stack (order `0 1 2 3 4 5`); it underlies cycle detection, topological sorting and connected components. Both run in $O(V + E)$ with a visited array. *Shortest paths.* **Dijkstra's algorithm** with a min-heap computes shortest distances from one source in a graph with non-negative weights, in $O((V + E) \log V)$; it fails with negative edges (Program 8 gave distances `0 7 9 20 20 11`). *Minimum spanning tree (MST).* **Kruskal's algorithm** sorts the edges and adds each edge that joins two different components, using DSU (Section 2.13): total weight 33 with $V - 1 = 5$ edges. Special classes: a **tree** is a connected acyclic graph; a **DAG** is a directed acyclic graph (topological order exists); a **connected component** is a maximal set of mutually reachable vertices.

**Types and classifications.**

| Property | Variants | Example |
|---|---|---|
| Direction | directed / undirected | follow links / friendships |
| Weights | weighted / unweighted | distances / hops |
| Density | sparse ($E \approx V$) / dense ($E \approx V^2$) | road network / complete graph |
| Cycles | cyclic / acyclic (DAG) | dependencies must be acyclic |
| Connectivity | connected / components | one network / islands |

| Representation | Space | Edge test $(u,v)$ | List neighbours of $u$ | Best for |
|---|---|---|---|---|
| Adjacency list | $O(V + E)$ | $O(\deg u)$ | $O(\deg u)$ | sparse graphs |
| Adjacency matrix | $O(V^2)$ | $O(1)$ | $O(V)$ | dense graphs |
| Edge list | $O(E)$ | $O(E)$ | $O(E)$ | Kruskal, simple input |

| Algorithm | Problem | Time | Data structure |
|---|---|---|---|
| BFS | fewest edges, layers | $O(V + E)$ | queue |
| DFS | reachability, components, cycles, topological order | $O(V + E)$ | stack / recursion |
| Dijkstra | shortest paths, weights $\ge 0$ | $O((V + E)\log V)$ | min-heap |
| Bellman-Ford *(supplementary)* | shortest paths, negative weights | $O(VE)$ | array |
| Kruskal | minimum spanning tree | $O(E \log E)$ | sort + DSU |
| Prim *(supplementary)* | minimum spanning tree | $O(E \log V)$ | min-heap |

**Formulation.** Two fundamental counting facts, and the Dijkstra relaxation:
$$\sum_{v \in V} \deg(v) = 2|E| \ \ (\text{undirected}), \qquad d[v] \leftarrow \min\bigl(d[v],\ d[u] + w(u, v)\bigr).$$
*Legend:* $\deg(v)$ number of edges at $v$, $d[v]$ the best known distance to $v$, $w(u,v)$ the edge weight. *Meaning:* each edge is counted at both endpoints; relaxation improves the distance to $v$ if going through $u$ is shorter. *Reasoning:* a shortest path to $v$ ends with some edge $(u, v)$ and its prefix is a shortest path to $u$ (optimal substructure). *Assumptions:* $w \ge 0$ for Dijkstra. *Use:* sizing adjacency lists; computing shortest paths. *Example:* in Program 8, $d[2] = 9$ and $w(2, 5) = 2$ relax $d[5]$ from 14 to 11.

**Short example.**

```text
edges 0-1, 0-2, 1-3 (undirected), adjacency lists:
0: [1, 2]   1: [0, 3]   2: [0]   3: [1]
(sum of degrees = 6 = 2 * 3 edges)
```

**Visual representation.**

```mermaid
flowchart LR
    v0((0)) ---|7| v1((1))
    v0 ---|9| v2((2))
    v0 ---|14| v5((5))
    v1 ---|10| v2
    v1 ---|15| v3((3))
    v2 ---|11| v3
    v2 ---|2| v5
    v3 ---|6| v4((4))
    v4 ---|9| v5
```

*Figure 13. The weighted undirected graph of Program 8 (6 vertices, 9 edges; edge labels are weights). The cheapest route from 0 to 5 goes through 2 (cost 9 + 2 = 11) rather than directly (14).*

**Practical relevance.** Route planning, network design, social networks, dependency resolution in build systems, web crawling, and recommendation engines.

### 2.13 Disjoint Set Union (DSU)

**Definition.** A **Disjoint Set Union** (also called **union-find**) structure maintains a collection of disjoint sets over elements $0, \dots, n-1$ and supports two operations: **find**$(x)$ returns the representative (root) of the set containing $x$, and **union**$(a, b)$ merges the sets of $a$ and $b$.

**Intuition.** Groups of friends: each group has a leader. To ask "are $a$ and $b$ in the same group?" you follow the chain of "my leader is..." from each to the top and compare the leaders; to merge two groups you make one leader follow the other.

**Purpose and significance.** Answers connectivity questions on a graph that *grows* (edges only added) in nearly constant time: cycle detection while adding edges, Kruskal's algorithm, connected components, grouping equivalent items.

**Detailed explanation.** Represent each set as a tree stored in an array `parent`: `parent[x] == x` for a root. `find` follows parent links to the root; `union` links one root below the other. Two optimisations make it extremely fast. **Union by size** (or rank) attaches the smaller tree under the larger, which keeps the height $O(\log n)$ (Section 4.8). **Path compression** makes every node visited by `find` point directly to the root, flattening the tree for later queries. Program 8 builds the worst-case chain $7 \to 6 \to \dots \to 0$: the first `find(7)` made 8 calls and compressed the path, and the second `find(7)` made 2 calls. Together, the cost per operation is amortized $O(\alpha(n))$, where $\alpha$ is the inverse Ackermann function, below 5 for any practical $n$. Kruskal's algorithm in Program 8 processes the sorted edges and keeps an edge only when `unite` returns true (the ends are in different sets), giving the MST of weight 33 with 5 edges. DSU supports only merging: it cannot split a set.

**Types and classifications.**

| Variant | `find` | `union` | Amortized cost per operation |
|---|---|---|---|
| Naive (no optimisation) | walk to root | link roots | $O(n)$ worst |
| Union by size/rank only | walk to root | smaller under larger | $O(\log n)$ |
| Path compression only | flatten path | link roots | $O(\log n)$ amortized |
| Both | flatten path | smaller under larger | $O(\alpha(n))$, practically constant |
| With rollback *(supplementary)* | no compression | stack of changes | $O(\log n)$ |

| Operation | Meaning | Cost (both optimisations) |
|---|---|---|
| `find(x)` | representative of $x$'s set | $O(\alpha(n))$ amortized |
| `unite(a, b)` | merge two sets, returns whether they differed | $O(\alpha(n))$ amortized |
| `connected(a, b)` | `find(a) == find(b)` | $O(\alpha(n))$ amortized |
| Component count | decremented at each successful union | $O(1)$ |

**Formulation.** The recursive `find` with path compression and the effect of union by size on depth:
$$\mathrm{find}(x) = \begin{cases} x & \text{if } p[x] = x \\ p[x] \leftarrow \mathrm{find}(p[x]) & \text{otherwise,} \end{cases} \qquad \text{depth} \le \log_2 n .$$
*Legend:* $p$ the parent array, $n$ the number of elements. *Meaning:* find returns the root and re-parents every node on the way directly to it; union by size bounds the tree depth. *Reasoning:* a node's depth grows by one only when its tree is attached below a tree at least as large, so its set size at least doubles each time. *Assumptions:* union by size. *Use:* bounding the cost of `find`. *Example:* $n = 8$ means depth at most 3 even without path compression.

**Short example.**

```text
sets {0} {1} {2} {3}: unite(0,1), unite(2,3), unite(1,3)
-> one set; find(0) == find(2); a further unite(0,2) returns false
```

**Visual representation.**

```mermaid
flowchart TD
    subgraph Before["chain before compression"]
      direction TB
      c7["7"] --> c6["6"] --> c5["5"] --> c0["... 0 (root)"]
    end
    subgraph After["after find(7) with path compression"]
      direction TB
      r0["0 (root)"]
      a7["7"] --> r0
      a6["6"] --> r0
      a5["5"] --> r0
    end
    Before ==>|"find(7)"| After
```

*Figure 14. Path compression. The first `find(7)` walks the whole chain and re-parents every node visited to the root; later finds take one step.*

**Practical relevance.** Kruskal's MST, counting connected components (islands in a grid, friend groups), detecting cycles in undirected graphs as edges are added, and image segmentation.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Choosing a structure from the operations

The structure is chosen by the operations the program performs most, not by the data. List the operations, rank them by frequency and read off the cost table.

| Need | Best structure | Cost | Why not the alternatives |
|---|---|---|---|
| Index by position, append, scan | dynamic array | $O(1)$, amortized $O(1)$ | list: $O(n)$ index |
| Insert or erase at a held position, no index | linked list | $O(1)$ | array: shifts $O(n)$ |
| Last-in first-out / first-in first-out | stack / queue | $O(1)$ | general containers expose too much |
| Membership, counting, key to value, no order | hash table | $O(1)$ expected | tree: $O(\log n)$ |
| Keys in sorted order, range queries, floor/ceiling | balanced tree | $O(\log n)$ | hash: no order |
| Repeatedly get the minimum or maximum | heap | $O(\log n)$ | sorted array: $O(n)$ insert |
| Prefix queries and autocomplete on strings | trie | $O(L)$ | hash: no prefix query |
| Relationships, paths, connectivity | graph | by algorithm | tables hide the links |
| Merging groups, "same group?" | DSU | $\approx O(1)$ | graph search $O(V + E)$ |

### 3.2 Cost summary of the core operations

| Structure | Access / search | Insert | Delete | Order kept | Memory per element |
|---|---|---|---|---|---|
| Array | $O(1)$ / $O(n)$ | $O(n)$ (end: amortized $O(1)$) | $O(n)$ | by insertion | value |
| Linked list | $O(n)$ | $O(1)$ at known place | $O(1)$ at known place | by insertion | value + 1 or 2 pointers |
| Hash table | $O(1)$ avg | $O(1)$ avg | $O(1)$ avg | no | value + pointer + slack |
| BST (balanced) | $O(\log n)$ | $O(\log n)$ | $O(\log n)$ | sorted | value + 2 pointers + balance |
| BST (degenerate) | $O(n)$ | $O(n)$ | $O(n)$ | sorted | as above |
| Heap | min/max $O(1)$ | $O(\log n)$ | $O(\log n)$ top | partial | value |
| Trie | $O(L)$ | $O(L)$ | $O(L)$ | lexicographic | $|\Sigma|$ pointers per node |
| DSU | find $O(\alpha(n))$ | union $O(\alpha(n))$ | not supported | no | 2 integers |

### 3.3 Recurrences and the usual solutions

Recursive algorithms are analysed with recurrences. Three patterns cover most of this topic.

| Recurrence | Solution | Appears in |
|---|---|---|
| $T(n) = T(n/2) + O(1)$ | $O(\log n)$ | binary search, BST descent in a balanced tree |
| $T(n) = T(n-1) + O(1)$ | $O(n)$ | list traversal, degenerate BST |
| $T(n) = 2T(n/2) + O(n)$ | $O(n \log n)$ | merge sort |
| $T(n) = T(n-1) + O(n)$ | $O(n^2)$ | worst-case quicksort |

### 3.4 Memory model and pointers

Contiguous structures (array, heap, ring buffer, hash table buckets in open addressing) keep neighbours in neighbouring addresses, so the processor's cache loads several useful elements per memory access. Pointer-based structures (list, tree, trie, chained hash table) store each node separately, so each step may cost a cache miss; topic 10 quantifies this. This is why two $O(\log n)$ structures, a sorted `vector` searched by binary search and a `std::set`, can differ by a large constant factor.

### 3.5 Ownership and lifetime

A hand-written node-based structure must free every node it allocates. The safe options are `std::unique_ptr` for child links (Program 7's trie), `std::vector` of nodes addressed by index, or a destructor that walks the structure (Programs 3 and 5). Raw `new` without a matching `delete` leaks; deleting twice corrupts the heap (topic 3). Recursive destruction of a very deep structure (a degenerate tree of $10^6$ nodes) can overflow the call stack.

### 3.6 Assumptions and boundary conditions

- Big-O statements hold for *large* $n$; for small $n$ constants dominate.
- Hash-table guarantees assume a hash function that spreads keys; adversarial or clustered keys give $O(n)$.
- Tree bounds assume balance; the plain BST gives no such guarantee.
- Dijkstra requires non-negative edge weights; BFS gives shortest paths only for unweighted graphs.
- DSU supports merging only; sets cannot be split.
- Amortized bounds say nothing about a single operation's latency.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Formal definition of $\Theta$ and a proof

**Statement.** $f(n) = 3n^2 + 5n + 7 = \Theta(n^2)$.

**Assumptions.** $n \ge 1$.

**Derivation.**

1. Upper bound: for $n \ge 1$, $5n \le 5n^2$ and $7 \le 7n^2$, so $f(n) \le 3n^2 + 5n^2 + 7n^2 = 15 n^2$. Take $c_2 = 15$, $n_0 = 1$.
2. Lower bound: $f(n) \ge 3n^2$ for all $n \ge 1$ since the other terms are positive. Take $c_1 = 3$.
3. Hence $3n^2 \le f(n) \le 15 n^2$ for all $n \ge 1$, which is the definition of $\Theta(n^2)$.
4. By the limit test, $f(n)/n^2 = 3 + 5/n + 7/n^2 \to 3 \in (0, \infty)$.

**Interpretation.** The leading term decides the class; lower-order terms and the coefficient only change the constants $c_1, c_2$.

**Worked check.** At $n = 10$: $f = 300 + 50 + 7 = 357$, and $3 \cdot 100 = 300 \le 357 \le 1500 = 15 \cdot 100$. As $n$ grows, $f/n^2$ approaches 3.

### 4.2 Sums behind loop analysis

**Statement.** $\sum_{i=1}^{n} i = \dfrac{n(n+1)}{2}$, $\ \sum_{i=0}^{k} 2^i = 2^{k+1} - 1$, and $\ \sum_{i=0}^{\infty} r^i = \dfrac{1}{1 - r}$ for $|r| < 1$.

**Derivation (first sum).**

1. Write the sum forwards and backwards: $S = 1 + 2 + \dots + n$ and $S = n + (n-1) + \dots + 1$.
2. Add the two lines term by term: each pair sums to $n + 1$, and there are $n$ pairs, so $2S = n(n+1)$.
3. Hence $S = n(n+1)/2 = \Theta(n^2)$.

**Derivation (geometric sum).** Let $G = \sum_{i=0}^{k} 2^i$. Then $2G = \sum_{i=1}^{k+1} 2^i = G - 1 + 2^{k+1}$, so $G = 2^{k+1} - 1$. For $r$ with $|r| < 1$, the same argument with $k \to \infty$ gives $1/(1 - r)$.

**Interpretation.** A loop whose inner trip count is the outer index is quadratic, with half the work of the full square; a loop whose work *doubles* each round is dominated by its last round.

**Worked check.** Program 1: the triangular loop for $n = 1000$ counted $\sum_{i=0}^{999} i = 999 \cdot 1000 / 2 = 499\,500$, as printed; for $n = 8000$ it printed 31 996 000 $= 7999 \cdot 8000 / 2$.

### 4.3 Amortized cost of a doubling dynamic array

**Statement.** $N$ `push_back` operations on an array that doubles its capacity cost at most $3N$ element writes in total; the amortized cost per push is $O(1)$.

**Assumptions.** Capacity starts at 1 and doubles when full; a resize copies all current elements.

**Derivation (aggregate).**

1. A push that finds the array full with $s = 2^j$ elements copies $2^j$ elements.
2. The resizes occur at sizes $1, 2, 4, \dots, 2^k$ where $2^k < N$, so the total copying is $\sum_{j=0}^{k} 2^j = 2^{k+1} - 1 < 2N$ (Section 4.2).
3. Every push also writes its own element once: $N$ writes.
4. Total $< 2N + N = 3N$; per push $< 3$.

**Derivation (accounting).** Charge 3 units to each push: 1 pays for writing the element, 1 is stored on the new element, 1 is stored on one old element in the first half of the array. When the array of size $2^j$ fills, each of the $2^{j-1}$ elements of its second half carries 1 unit and each of the $2^{j-1}$ elements of its first half carries 1 unit: $2^j$ units, exactly the cost of copying. The credit never goes negative.

**Derivation (constant growth for contrast).** If the array grows by a fixed step $c$, the resizes occur at sizes $0, c, 2c, \dots$, and the copies total $c(0 + 1 + \dots + (N/c - 1)) = N(N - c)/(2c) = \Theta(N^2)$, so the cost per push is $\Theta(N)$.

**Interpretation.** Geometric growth makes resizing a constant overhead; arithmetic growth makes it quadratic.

**Worked check.** Program 2: $N = 1000$, the last resize at size 512 to capacity 1024, total copies $1 + 2 + \dots + 512 = 1023$, below $2N = 2000$. For the step of 10: $10 \cdot (0 + 1 + \dots + 99) = 10 \cdot 4950 = 49\,500$, as printed.

### 4.4 Expected cost of hashing with chaining

**Statement.** With simple uniform hashing, an unsuccessful lookup inspects $1 + \alpha$ entries on average (bucket access plus chain), where $\alpha = n/m$.

**Assumptions.** Each key is equally likely to hash to any of $m$ buckets, independently.

**Derivation.**

1. Let $X_j$ be the number of keys in bucket $j$. Each of the $n$ keys falls in bucket $j$ with probability $1/m$, so $E[X_j] = n \cdot (1/m) = \alpha$ (linearity of expectation).
2. An unsuccessful search for a new key computes $h(k) = j$ (uniform) and scans the whole chain: expected length $E[X_j] = \alpha$ entries plus the constant cost of reaching the bucket: $1 + \alpha$.
3. A successful search for the $i$-th inserted key scans the keys inserted *before* it in the same chain (they are appended later or earlier depending on the policy; take the average): expected number of earlier keys in the same bucket is $(i - 1)/m$, so the expected probes are $1 + (i-1)/m$. Averaging over $i = 1, \dots, n$ gives $1 + (n-1)/(2m) \approx 1 + \alpha/2$.
4. To keep $\alpha \le \alpha_{\max}$, rehash into $2m$ buckets when the limit is exceeded; the rehash costs $O(n)$ and happens after the number of elements doubles, so by the aggregate argument of Section 4.3 inserts are amortized $O(1)$.

**Interpretation.** Cost depends on the load factor, not on $n$; keeping $\alpha$ bounded by a constant gives $O(1)$ expected operations.

**Worked check.** Program 4: $n = 100$, $m = 128$, $\alpha = 0.78$, so an unsuccessful lookup expects $1.78$ steps; the longest chain observed was 3, consistent with a small expected maximum.

### 4.5 Height bounds of balanced trees

**Statement.** (a) A binary tree with $n$ nodes has height $h \ge \lceil \log_2 (n+1) \rceil$. (b) An AVL tree of height $h$ has $n \ge N(h)$ nodes with $N(h) = N(h-1) + N(h-2) + 1$, hence $h < 1.44 \log_2 (n + 2)$.

**Derivation (a).**

1. Level $i$ ($i = 1, 2, \dots$) holds at most $2^{i-1}$ nodes.
2. So $n \le \sum_{i=1}^{h} 2^{i-1} = 2^h - 1$ (Section 4.2), giving $2^h \ge n + 1$ and $h \ge \log_2 (n+1)$.

**Derivation (b).**

1. The sparsest AVL tree of height $h$ has a root, one subtree of height $h - 1$ and one of height $h - 2$ (both of minimal size), so $N(h) = 1 + N(h-1) + N(h-2)$ with $N(0) = 0$, $N(1) = 1$.
2. Adding 1: $M(h) = N(h) + 1$ satisfies $M(h) = M(h-1) + M(h-2)$, the Fibonacci recurrence with $M(0) = 1$, $M(1) = 2$, so $M(h) = F_{h+2}$.
3. Since $F_k \approx \varphi^k / \sqrt{5}$ with $\varphi = (1 + \sqrt{5})/2 \approx 1.618$, we have $n + 1 \ge N(h) + 1 \approx \varphi^{h+2}/\sqrt{5}$.
4. Taking logarithms: $h \lesssim \log_\varphi (n + 2) = \log_2 (n+2) / \log_2 \varphi \approx 1.44 \log_2 (n+2)$.

**Interpretation.** An AVL tree is at most 44 percent taller than a perfectly packed tree, so all operations are $O(\log n)$ in the worst case.

**Worked check.** $N(1) = 1$, $N(2) = 2$, $N(3) = 4$, $N(4) = 7$, $N(5) = 12$ (Fibonacci minus 1). For $n = 1000$: lower bound $\lceil \log_2 1001 \rceil = 10$ and the AVL upper bound $1.44 \cdot \log_2 1002 \approx 14.4$; Program 5 measured height 10 for the sorted keys 1 to 1000, at the lower bound.

### 4.6 Building a heap in linear time

**Statement.** Bottom-up `build-heap` on $n$ elements takes $O(n)$ time.

**Assumptions.** Sift-down from a node of height $k$ (distance to the deepest leaf below it) costs at most $c\,k$.

**Derivation.**

1. In a complete tree of $n$ nodes there are at most $\lceil n / 2^{k+1} \rceil$ nodes of height $k$.
2. Total cost $T(n) \le \sum_{k=0}^{\lfloor \log_2 n \rfloor} \lceil n/2^{k+1} \rceil\, c\,k \le c\,n \sum_{k=0}^{\infty} \dfrac{k}{2^{k+1}} + (\text{lower-order})$.
3. The series: $\sum_{k \ge 0} k x^k = x/(1-x)^2$; with $x = 1/2$ this is 2, so $\sum_{k \ge 0} k/2^{k+1} = 1$.
4. Therefore $T(n) = O(n)$, with the leading constant about $c\,n$.

**Interpretation.** Most nodes are near the leaves and sift down very little; only the root sifts the full height. This beats the $n$ separate inserts, which cost $O(n \log n)$.

**Worked check.** For $n = 10^6$ the build is on the order of $10^6$ to $2 \cdot 10^6$ comparisons, while $n \log_2 n \approx 2 \cdot 10^7$.

### 4.7 Graph counting facts and the cost of traversals

**Statement.** (a) In an undirected graph, $\sum_v \deg(v) = 2|E|$. (b) A connected graph on $V$ vertices has at least $V - 1$ edges, and a spanning tree has exactly $V - 1$. (c) BFS and DFS with adjacency lists cost $\Theta(V + E)$.

**Derivation.**

1. (a) Each edge $\{u, v\}$ contributes 1 to $\deg(u)$ and 1 to $\deg(v)$.
2. (b) Start with $V$ isolated components. Each edge added can reduce the number of components by at most 1, so connecting $V$ components into one needs at least $V - 1$ edges; a spanning tree uses exactly those edges, and any further edge would create a cycle.
3. (c) A traversal marks each vertex once ($V$ steps) and scans each adjacency list once; the lists have total length $\sum_v \deg(v) = 2|E|$ (undirected). So the work is $V + 2E = \Theta(V + E)$.
4. Dijkstra with a binary heap performs at most $E$ pushes and $E$ relaxations, each $O(\log E) = O(\log V)$, plus $V$ extractions: $O((V + E) \log V)$.

**Interpretation.** Adjacency lists make traversal proportional to the size of the graph; a matrix would cost $\Theta(V^2)$.

**Worked check.** Program 8: $V = 6$, $E = 9$; the degrees sum to 18; Kruskal chose $V - 1 = 5$ edges. For a road network with $V = 1000$, $E = 5000$, Dijkstra costs about $(1000 + 5000) \cdot \log_2 1000 \approx 6 \cdot 10^4$ elementary steps.

### 4.8 Depth bound for union by size

**Statement.** With union by size, any element's depth in its tree is at most $\log_2 n$.

**Derivation.**

1. Consider an element $x$. Its depth increases by 1 only when the root of its tree is attached below another root.
2. Union by size attaches the *smaller* tree under the larger, so the tree containing $x$ then lies in a tree at least twice as big: its size at least doubles.
3. The size can double at most $\log_2 n$ times before reaching $n$, so the depth of $x$ is at most $\log_2 n$.
4. With path compression added, the amortized cost per operation falls to $O(\alpha(n))$, where $\alpha$ is the inverse Ackermann function (a result of Tarjan; the proof is beyond the syllabus *(supplementary)*).

**Interpretation.** Even the plain union-by-size forest is shallow; compression flattens it further.

**Worked check.** $n = 8$: depth at most 3. Program 8's chain of 8 nodes (depth 7) can arise only without union by size; the first `find(7)` cost 8 calls, and after compression the next one 2.



---

## 5. Executable Models (C++)

All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` without warnings; the outputs shown were captured from real runs.

### 5.1 Counting operations: the growth ladder

**Pseudocode.**

```text
for n in 1000, 2000, 4000, 8000:
    count iterations of five loop shapes
    (log n, n, n log n, triangular, n^2)
print the doubling ratios of the largest two sizes
```

```cpp
#include <cmath>
#include <iostream>
#include <vector>

// Count basic operations instead of timing them.
long linear(int n) {
    long ops = 0;
    for (int i = 0; i < n; ++i) ++ops;
    return ops;
}
long quadratic(int n) {
    long ops = 0;
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j) ++ops;
    return ops;
}
long triangular(int n) {
    long ops = 0;
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < i; ++j) ++ops;
    return ops;
}
long logarithmic(int n) {
    long ops = 0;
    for (int k = n; k > 1; k /= 2) ++ops;
    return ops;
}
long nlogn(int n) {
    long ops = 0;
    for (int i = 0; i < n; ++i)
        for (int k = n; k > 1; k /= 2) ++ops;
    return ops;
}

int main() {
    std::cout << "n      log n  n     n log n  n^2/2-ish  n^2\n";
    for (int n : {1000, 2000, 4000, 8000}) {
        std::cout << n << "   " << logarithmic(n) << "      "
                  << linear(n) << "   " << nlogn(n) << "    "
                  << triangular(n) << "    " << quadratic(n)
                  << '\n';
    }
    // Doubling ratios reveal the growth class.
    double r1 = double(quadratic(4000)) / quadratic(2000);
    double r2 = double(linear(4000)) / linear(2000);
    double r3 = double(nlogn(4000)) / nlogn(2000);
    std::cout << "ratio when n doubles: linear " << r2
              << ", n log n " << r3 << ", quadratic " << r1
              << '\n';
    // Space: a recursive sum uses O(n) stack, a loop O(1).
    std::vector<int> v(10, 1);
    int s = 0;
    for (int x : v) s += x;
    std::cout << "sum = " << s << '\n';
}
```

*Output:*

```text
n      log n  n     n log n  n^2/2-ish  n^2
1000   9      1000   9000    499500    1000000
2000   10      2000   20000    1999000    4000000
4000   11      4000   44000    7998000    16000000
8000   12      8000   96000    31996000    64000000
ratio when n doubles: linear 2, n log n 2.2, quadratic 4
sum = 10
```

**Reading the output.** The logarithmic loop grows by one per doubling; the linear loop doubles; the quadratic loop quadruples; the $n \log n$ loop is slightly more than double (ratio 2.2). The triangular loop is about half of the full square. Counting iterations rather than timing makes the result exact and machine-independent.

**Complexity and edge cases.** The measured functions are $\log n$, $n$, $n \log n$, $n^2/2$ and $n^2$. Edge cases: $n = 1$ makes the logarithmic loop run 0 times, and the signed 32-bit `int` loop variable would overflow only for counts beyond $2^{31}$, which is why the counters are `long`.

### 5.2 A doubling dynamic array

**Pseudocode.**

```text
push(x):
    if size == capacity:
        allocate a block of twice the capacity (1 if empty)
        copy the elements, free the old block
    data[size] = x; size = size + 1
```

```cpp
#include <iostream>
#include <vector>

// A minimal dynamic array that doubles its capacity.
struct DynArray {
    int* data = nullptr;
    int size = 0, cap = 0;
    long copies = 0;  // element copies caused by growth
    void push_back(int x) {
        if (size == cap) {
            int newcap = cap == 0 ? 1 : cap * 2;
            int* nd = new int[newcap];
            for (int i = 0; i < size; ++i) {
                nd[i] = data[i];
                ++copies;
            }
            delete[] data;
            data = nd;
            cap = newcap;
        }
        data[size++] = x;
    }
    ~DynArray() { delete[] data; }
};

int main() {
    DynArray a;
    const int N = 1000;
    for (int i = 0; i < N; ++i) a.push_back(i);
    std::cout << "N=" << N << " size=" << a.size
              << " cap=" << a.cap << " copies=" << a.copies
              << '\n';
    std::cout << "copies per push = " << double(a.copies) / N
              << " (bound: < 2)\n";

    // Growth by a constant step is quadratic overall.
    long copies = 0;
    int cap = 0, size = 0;
    for (int i = 0; i < N; ++i) {
        if (size == cap) {
            copies += size;
            cap += 10;
        }
        ++size;
    }
    std::cout << "step +10: copies=" << copies
              << " per push = " << double(copies) / N << '\n';

    // std::vector growth sequence
    std::vector<int> v;
    std::size_t last = 0;
    std::cout << "vector capacities:";
    for (int i = 0; i < 40; ++i) {
        v.push_back(i);
        if (v.capacity() != last) {
            last = v.capacity();
            std::cout << ' ' << last;
        }
    }
    std::cout << '\n';
}
```

*Output:*

```text
N=1000 size=1000 cap=1024 copies=1023
copies per push = 1.023 (bound: < 2)
step +10: copies=49500 per push = 49.5
vector capacities: 1 2 4 8 16 32 64
```

**Reading the output.** 1000 pushes ended with capacity 1024 and 1023 copies, about one copy per push. Growing by a constant step of 10 caused 49.5 copies per push. `std::vector` on this platform grew its capacity by doubling.

**Complexity and edge cases.** Push is amortized $O(1)$, a single push $O(n)$; space is at most twice the size. Edge cases: the first push on an empty array (capacity 0 becomes 1), and the copy constructor, which this simple struct deliberately omits (copying a `DynArray` would double-delete; topic 2's rule of three applies).

### 5.3 Linked list, ring queue and stack

**Pseudocode.**

```text
reverse(head):
    prev = null; cur = head
    while cur: nx = cur.next; cur.next = prev; prev = cur; cur = nx
    return prev
has_cycle: slow moves 1, fast moves 2; equal pointers mean a cycle
ring push: buf[(head + count) % C] = x
balanced(s): push openers; a closer must match the top
```

```cpp
#include <iostream>
#include <queue>
#include <stack>
#include <vector>

struct Node {
    int val;
    Node* next;
};

Node* push_front(Node* head, int v) {
    return new Node{v, head};
}

Node* reverse(Node* head) {
    Node *prev = nullptr, *cur = head;
    while (cur) {
        Node* nx = cur->next;
        cur->next = prev;
        prev = cur;
        cur = nx;
    }
    return prev;
}

bool has_cycle(Node* head) {  // Floyd: slow and fast pointers
    Node *slow = head, *fast = head;
    while (fast && fast->next) {
        slow = slow->next;
        fast = fast->next->next;
        if (slow == fast) return true;
    }
    return false;
}

void print(const char* label, Node* h) {
    std::cout << label;
    for (; h; h = h->next) std::cout << ' ' << h->val;
    std::cout << '\n';
}

// Fixed-capacity circular queue
struct Ring {
    int buf[4];
    int head = 0, count = 0;
    bool push(int x) {
        if (count == 4) return false;
        buf[(head + count) % 4] = x;
        ++count;
        return true;
    }
    int pop() {
        int x = buf[head];
        head = (head + 1) % 4;
        --count;
        return x;
    }
};

bool balanced(const std::string& s) {
    std::stack<char> st;
    for (char c : s) {
        if (c == '(' || c == '[')
            st.push(c);
        else if (c == ')' || c == ']') {
            if (st.empty()) return false;
            char o = st.top();
            st.pop();
            if ((c == ')') != (o == '(')) return false;
        }
    }
    return st.empty();
}

int main() {
    Node* h = nullptr;
    for (int i = 1; i <= 4; ++i) h = push_front(h, i);
    print("list:", h);
    h = reverse(h);
    print("reversed:", h);
    std::cout << "cycle? " << has_cycle(h) << '\n';
    Node* tail = h;
    while (tail->next) tail = tail->next;
    tail->next = h->next;  // make a cycle
    std::cout << "cycle after linking tail: " << has_cycle(h)
              << '\n';
    tail->next = nullptr;
    while (h) {
        Node* n = h->next;
        delete h;
        h = n;
    }

    Ring r;
    for (int i = 1; i <= 5; ++i)
        std::cout << "push " << i << " -> " << r.push(i) << "; ";
    std::cout << '\n';
    std::cout << "pop " << r.pop() << ", pop " << r.pop();
    std::cout << ", push 6 -> " << r.push(6) << ", push 7 -> "
              << r.push(7) << '\n';
    std::cout << "drain:";
    while (r.count) std::cout << ' ' << r.pop();
    std::cout << '\n';

    std::cout << "balanced \"([])\": " << balanced("([])")
              << ", \"([)]\": " << balanced("([)]") << '\n';
    std::queue<int> q;
    for (int i = 1; i <= 3; ++i) q.push(i);
    std::cout << "std::queue front " << q.front() << " back "
              << q.back() << '\n';
}
```

*Output:*

```text
list: 4 3 2 1
reversed: 1 2 3 4
cycle? 0
cycle after linking tail: 1
push 1 -> 1; push 2 -> 1; push 3 -> 1; push 4 -> 1; push 5 -> 0; 
pop 1, pop 2, push 6 -> 1, push 7 -> 1
drain: 3 4 6 7
balanced "([])": 1, "([)]": 0
std::queue front 1 back 3
```

**Reading the output.** The list built by front insertion printed `4 3 2 1` and reversed to `1 2 3 4`; Floyd's check was false, then true after the tail was linked back. The ring accepted four pushes, rejected the fifth, wrapped around after two pops and drained in FIFO order `3 4 6 7`. The stack-based checker accepted `([])` and rejected `([)]`.

**Complexity and edge cases.** Reverse: $O(n)$ time, $O(1)$ space; cycle detection: $O(n)$ time, $O(1)$ space; ring operations $O(1)$; bracket check $O(n)$ time and $O(n)$ space. Edge cases: empty list (reverse returns null), single node, popping an empty ring (the program checks `count` before popping; the function itself does not), and unmatched closers on an empty stack (handled).

### 5.4 A hash table with chaining and rehashing

**Pseudocode.**

```text
put(k, v):
    scan bucket h(k) mod m; if k is found, overwrite and return
    if (n + 1) / m > 1.0: rehash into 2m buckets
    append (k, v) to the bucket; n = n + 1
get(k): scan bucket h(k) mod m
```

```cpp
#include <functional>
#include <iostream>
#include <list>
#include <string>
#include <unordered_map>
#include <vector>

// Hash table with separate chaining and rehashing.
struct HashTable {
    std::vector<std::list<std::pair<std::string, int>>> b;
    std::size_t n = 0;
    int rehashes = 0;
    explicit HashTable(std::size_t cap) : b(cap) {}
    std::size_t idx(const std::string& k, std::size_t cap) const {
        return std::hash<std::string>{}(k) % cap;
    }
    void rehash() {
        std::vector<std::list<std::pair<std::string, int>>> nb(
            b.size() * 2);
        for (auto& chain : b)
            for (auto& kv : chain)
                nb[idx(kv.first, nb.size())].push_back(kv);
        b.swap(nb);
        ++rehashes;
    }
    void put(const std::string& k, int v) {
        for (auto& kv : b[idx(k, b.size())])
            if (kv.first == k) {
                kv.second = v;
                return;
            }
        if (double(n + 1) / b.size() > 1.0) rehash();
        b[idx(k, b.size())].push_back({k, v});
        ++n;
    }
    const int* get(const std::string& k) const {
        for (auto& kv : b[idx(k, b.size())])
            if (kv.first == k) return &kv.second;
        return nullptr;
    }
    std::size_t longest() const {
        std::size_t m = 0;
        for (auto& c : b) m = std::max(m, c.size());
        return m;
    }
};

int main() {
    HashTable t(4);
    for (int i = 0; i < 100; ++i)
        t.put("key" + std::to_string(i), i);
    std::cout << "n=" << t.n << " buckets=" << t.b.size()
              << " rehashes=" << t.rehashes
              << " load=" << double(t.n) / t.b.size() << '\n';
    std::cout << "longest chain = " << t.longest() << '\n';
    const int* p = t.get("key42");
    std::cout << "get key42 = " << (p ? *p : -1)
              << ", get nokey = " << (t.get("nokey") ? 1 : -1)
              << '\n';
    t.put("key42", 4242);
    std::cout << "after update key42 = " << *t.get("key42")
              << ", n=" << t.n << '\n';

    std::unordered_map<int, int> m;
    std::cout << "unordered_map max_load_factor = "
              << m.max_load_factor() << '\n';
    std::size_t last = m.bucket_count();
    std::cout << "bucket counts:" << ' ' << last;
    for (int i = 0; i < 200; ++i) {
        m[i] = i;
        if (m.bucket_count() != last) {
            last = m.bucket_count();
            std::cout << ' ' << last;
        }
    }
    std::cout << '\n';
}
```

*Output:*

```text
n=100 buckets=128 rehashes=5 load=0.78125
longest chain = 3
get key42 = 42, get nokey = -1
after update key42 = 4242, n=100
unordered_map max_load_factor = 1
bucket counts: 1 13 29 59 127 257
```

**Reading the output.** The table started with 4 buckets and rehashed five times (4, 8, 16, 32, 64 to 128) to hold 100 keys at load 0.78 with a longest chain of 3. A missing key returned null, and an update changed the value without changing the count. `std::unordered_map` grows to prime bucket counts and keeps the load factor at most 1.

**Complexity and edge cases.** Average $O(1)$ per operation, worst $O(n)$; each rehash is $O(n)$, amortized $O(1)$ per insert. Edge cases: duplicate keys (update, not insert), an empty table, and bucket indices that change after a rehash (so nothing may cache a bucket position).

### 5.5 BST, AVL rotations and `std::set`

**Pseudocode.**

```text
bst_insert(n, k): null -> new node
    k < key: go left; k > key: go right
avl_insert: bst_insert, then update the height and balance factor
    balance > 1: (left-right? rotate child left); rotate right
    balance < -1: (right-left? rotate child right); rotate left
```

```cpp
#include <algorithm>
#include <iostream>
#include <set>
#include <vector>

struct Node {
    int key, h = 1;
    Node *l = nullptr, *r = nullptr;
    explicit Node(int k) : key(k) {}
};

int height(Node* n) {
    return n ? n->h : 0;
}
void upd(Node* n) {
    n->h = 1 + std::max(height(n->l), height(n->r));
}

// Plain BST insert
Node* bst_insert(Node* n, int k) {
    if (!n) return new Node(k);
    if (k < n->key)
        n->l = bst_insert(n->l, k);
    else if (k > n->key)
        n->r = bst_insert(n->r, k);
    upd(n);
    return n;
}

int rotations = 0;
Node* rot_right(Node* y) {
    Node* x = y->l;
    y->l = x->r;
    x->r = y;
    upd(y);
    upd(x);
    ++rotations;
    return x;
}
Node* rot_left(Node* x) {
    Node* y = x->r;
    x->r = y->l;
    y->l = x;
    upd(x);
    upd(y);
    ++rotations;
    return y;
}
// AVL insert: rebalance when |balance| > 1
Node* avl_insert(Node* n, int k) {
    if (!n) return new Node(k);
    if (k < n->key)
        n->l = avl_insert(n->l, k);
    else if (k > n->key)
        n->r = avl_insert(n->r, k);
    else
        return n;
    upd(n);
    int bal = height(n->l) - height(n->r);
    if (bal > 1) {
        if (k > n->l->key) n->l = rot_left(n->l);
        return rot_right(n);
    }
    if (bal < -1) {
        if (k < n->r->key) n->r = rot_right(n->r);
        return rot_left(n);
    }
    return n;
}

void inorder(Node* n, std::vector<int>& out) {
    if (!n) return;
    inorder(n->l, out);
    out.push_back(n->key);
    inorder(n->r, out);
}
void destroy(Node* n) {
    if (!n) return;
    destroy(n->l);
    destroy(n->r);
    delete n;
}

int main() {
    std::vector<int> keys{50, 30, 70, 20, 40, 60, 80};
    Node* t = nullptr;
    for (int k : keys) t = bst_insert(t, k);
    std::vector<int> out;
    inorder(t, out);
    std::cout << "inorder:";
    for (int x : out) std::cout << ' ' << x;
    std::cout << "  height " << height(t) << '\n';
    destroy(t);

    // Sorted input degenerates a plain BST into a list.
    Node *plain = nullptr, *avl = nullptr;
    const int N = 1000;
    for (int i = 1; i <= N; ++i) {
        plain = bst_insert(plain, i);
        avl = avl_insert(avl, i);
    }
    std::cout << "sorted 1.." << N << ": plain height "
              << height(plain) << ", AVL height " << height(avl)
              << ", AVL rot. " << rotations << '\n';
    destroy(plain);
    destroy(avl);

    // A small AVL case: insert 10, 20, 30 needs one left
    // rotation.
    rotations = 0;
    Node* s = nullptr;
    for (int k : {10, 20, 30}) s = avl_insert(s, k);
    std::cout << "insert 10 20 30: root " << s->key << ", height "
              << height(s) << ", rotations " << rotations << '\n';
    destroy(s);

    std::set<int> st;  // red-black tree in libstdc++
    for (int i = 1; i <= N; ++i) st.insert(i);
    std::cout << "std::set size " << st.size()
              << ", lower_bound(500)=" << *st.lower_bound(500)
              << '\n';
}
```

*Output:*

```text
inorder: 20 30 40 50 60 70 80  height 3
sorted 1..1000: plain height 1000, AVL height 10, AVL rot. 990
insert 10 20 30: root 20, height 2, rotations 1
std::set size 1000, lower_bound(500)=500
```

**Reading the output.** The in-order walk of the BST is sorted, and its height is 3 for seven keys. Inserting the sorted keys 1 to 1000 gave a plain BST of height 1000 but an AVL tree of height 10, at the cost of 990 rotations. The sequence 10, 20, 30 needed exactly one rotation. `std::set` offered the same ordered behaviour with `lower_bound`.

**Complexity and edge cases.** Plain BST: $O(h)$ per operation, $O(n)$ worst case; AVL: $O(\log n)$ worst case; recursion depth equals the height. Edge cases: duplicates (ignored here), empty tree, and the deep recursion of the 1000-node chain.

### 5.6 A binary heap and `priority_queue`

**Pseudocode.**

```text
push(x): append x; while parent > x: swap with parent
pop(): save a[0]; a[0] = last; remove last
    while a child is smaller: swap with the smaller child
top-3 of a stream: min-heap of size 3; push; if size > 3: pop
```

```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <queue>
#include <vector>

// Min-heap stored in an array: parent of i is (i-1)/2.
struct MinHeap {
    std::vector<int> a;
    long swaps = 0;
    void push(int x) {
        a.push_back(x);
        std::size_t i = a.size() - 1;
        while (i > 0 && a[(i - 1) / 2] > a[i]) {
            std::swap(a[(i - 1) / 2], a[i]);
            ++swaps;
            i = (i - 1) / 2;
        }
    }
    int pop() {
        int top = a[0];
        a[0] = a.back();
        a.pop_back();
        std::size_t i = 0, n = a.size();
        for (;;) {
            std::size_t l = 2 * i + 1, r = l + 1, m = i;
            if (l < n && a[l] < a[m]) m = l;
            if (r < n && a[r] < a[m]) m = r;
            if (m == i) break;
            std::swap(a[i], a[m]);
            ++swaps;
            i = m;
        }
        return top;
    }
};

void show(const char* s, const std::vector<int>& v) {
    std::cout << s;
    for (int x : v) std::cout << ' ' << x;
    std::cout << '\n';
}

int main() {
    MinHeap h;
    for (int x : {5, 3, 8, 1, 9, 2}) h.push(x);
    show("array after pushes:", h.a);
    std::cout << "pop order:";
    while (!h.a.empty()) std::cout << ' ' << h.pop();
    std::cout << '\n';

    std::vector<int> v{4, 10, 3, 5, 1, 7};
    std::make_heap(v.begin(), v.end());
    std::cout << "make_heap (max-heap) top = " << v.front()
              << '\n';
    show("heap array:", v);
    std::sort_heap(v.begin(), v.end());
    show("sort_heap:", v);

    std::priority_queue<int, std::vector<int>, std::greater<int>>
        pq;
    for (int x : {7, 2, 9, 4}) pq.push(x);
    std::cout << "priority_queue(min) pops:";
    while (!pq.empty()) {
        std::cout << ' ' << pq.top();
        pq.pop();
    }
    std::cout << '\n';

    // Top-3 of a stream with a size-3 min-heap
    std::priority_queue<int, std::vector<int>, std::greater<int>>
        top;
    for (int x : {15, 4, 42, 8, 23, 16, 99, 1}) {
        top.push(x);
        if (top.size() > 3) top.pop();
    }
    std::cout << "top 3 of stream:";
    while (!top.empty()) {
        std::cout << ' ' << top.top();
        top.pop();
    }
    std::cout << '\n';
}
```

*Output:*

```text
array after pushes: 1 3 2 5 9 8
pop order: 1 2 3 5 8 9
make_heap (max-heap) top = 10
heap array: 10 5 7 4 1 3
sort_heap: 1 3 4 5 7 10
priority_queue(min) pops: 2 4 7 9
top 3 of stream: 23 42 99
```

**Reading the output.** The array `1 3 2 5 9 8` is a valid heap but not sorted; popping yields the ascending order. `make_heap` produced a max-heap with 10 at the root, `sort_heap` turned it into ascending order, and the size-3 min-heap retained the three largest stream values.

**Complexity and edge cases.** Push and pop $O(\log n)$, `top` $O(1)$; the top-3 filter costs $O(n \log 3)$. Edge cases: popping an empty heap (undefined here; the program guards with `empty()`), equal keys, and a single element.

### 5.7 A trie

**Pseudocode.**

```text
insert(w): n = root
    for c in w: create child c if absent; n = child; n.pass += 1
    n.end = true
count_prefix(p): walk p; return the pass counter
    (0 if the walk fails)
collect: depth-first from the prefix node in alphabetical order
```

```cpp
#include <array>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

struct Trie {
    struct Node {
        std::array<std::unique_ptr<Node>, 26> ch;
        bool end = false;
        int pass = 0;  // words passing through this node
    };
    Node root;
    int nodes = 1;
    void insert(const std::string& w) {
        Node* n = &root;
        for (char c : w) {
            auto& nx = n->ch[c - 'a'];
            if (!nx) {
                nx = std::make_unique<Node>();
                ++nodes;
            }
            n = nx.get();
            ++n->pass;
        }
        n->end = true;
    }
    const Node* walk(const std::string& p) const {
        const Node* n = &root;
        for (char c : p) {
            n = n->ch[c - 'a'].get();
            if (!n) return nullptr;
        }
        return n;
    }
    bool contains(const std::string& w) const {
        auto n = walk(w);
        return n && n->end;
    }
    int count_prefix(const std::string& p) const {
        auto n = walk(p);
        return n ? n->pass : 0;
    }
    void collect(const Node* n, std::string& cur,
                 std::vector<std::string>& out) const {
        if (n->end) out.push_back(cur);
        for (int i = 0; i < 26; ++i)
            if (n->ch[i]) {
                cur.push_back('a' + i);
                collect(n->ch[i].get(), cur, out);
                cur.pop_back();
            }
    }
};

int main() {
    Trie t;
    int total_chars = 0;
    for (std::string w :
         {"car", "cart", "care", "cat", "dog", "do"}) {
        t.insert(w);
        total_chars += w.size();
    }
    std::cout << "characters inserted " << total_chars
              << ", trie nodes " << t.nodes << " (incl. root)\n";
    std::cout << "contains car: " << t.contains("car")
              << ", ca: " << t.contains("ca")
              << ", cats: " << t.contains("cats") << '\n';
    std::cout << "words with prefix ca: " << t.count_prefix("ca")
              << ", do: " << t.count_prefix("do")
              << ", x: " << t.count_prefix("x") << '\n';
    std::vector<std::string> out;
    std::string cur = "car";
    t.collect(t.walk("car"), cur, out);
    std::cout << "autocomplete car:";
    for (auto& s : out) std::cout << ' ' << s;
    std::cout << '\n';
}
```

*Output:*

```text
characters inserted 19, trie nodes 10 (incl. root)
contains car: 1, ca: 0, cats: 0
words with prefix ca: 4, do: 2, x: 0
autocomplete car: car care cart
```

**Reading the output.** 19 inserted characters created only 10 nodes thanks to shared prefixes. `ca` is a prefix but not a word, `cats` is absent, four words start with `ca`, and the completions of `car` come out alphabetically.

**Complexity and edge cases.** Insert, search and prefix queries cost $O(L)$; each node holds 26 pointers. Edge cases: the empty prefix (the root's count is not tracked here), characters outside `a` to `z` (undefined index; real code validates), and a word that is a prefix of another (`car` and `cart`).

### 5.8 Graph algorithms and DSU

**Pseudocode.**

```text
BFS: queue; mark when pushed; level[v] = level[u] + 1
DFS: recursion; mark on entry
Dijkstra: heap of (dist, v); skip stale entries; relax each edge
Kruskal: sort edges by weight; take (u, v) if find(u) != find(v)
find(x): root with path compression; union: smaller under larger
```

```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <numeric>
#include <queue>
#include <vector>

using Edge = std::pair<int, int>;  // (neighbour, weight)

struct DSU {
    std::vector<int> p, sz;
    long finds = 0;
    explicit DSU(int n) : p(n), sz(n, 1) {
        std::iota(p.begin(), p.end(), 0);
    }
    int find(int x) {
        ++finds;
        return p[x] == x ? x
                         : p[x] = find(p[x]);  // path compression
    }
    bool unite(int a, int b) {
        a = find(a);
        b = find(b);
        if (a == b) return false;
        if (sz[a] < sz[b]) std::swap(a, b);  // union by size
        p[b] = a;
        sz[a] += sz[b];
        return true;
    }
};

int main() {
    // Undirected weighted graph with 6 vertices
    int n = 6;
    std::vector<std::vector<Edge>> g(n);
    struct E {
        int u, v, w;
    };
    std::vector<E> es{{0, 1, 7},  {0, 2, 9},  {0, 5, 14},
                      {1, 2, 10}, {1, 3, 15}, {2, 3, 11},
                      {2, 5, 2},  {3, 4, 6},  {4, 5, 9}};
    for (auto& e : es) {
        g[e.u].push_back({e.v, e.w});
        g[e.v].push_back({e.u, e.w});
    }

    // BFS (unweighted levels) from 0
    std::vector<int> dist(n, -1);
    std::queue<int> q;
    dist[0] = 0;
    q.push(0);
    std::vector<int> order;
    while (!q.empty()) {
        int u = q.front();
        q.pop();
        order.push_back(u);
        for (auto [v, w] : g[u])
            if (dist[v] < 0) {
                dist[v] = dist[u] + 1;
                q.push(v);
            }
    }
    std::cout << "BFS order:";
    for (int u : order) std::cout << ' ' << u;
    std::cout << "  levels:";
    for (int d : dist) std::cout << ' ' << d;
    std::cout << '\n';

    // DFS (recursive) from 0
    std::vector<bool> seen(n, false);
    std::vector<int> dfs_order;
    std::function<void(int)> dfs = [&](int u) {
        seen[u] = true;
        dfs_order.push_back(u);
        for (auto [v, w] : g[u])
            if (!seen[v]) dfs(v);
    };
    dfs(0);
    std::cout << "DFS order:";
    for (int u : dfs_order) std::cout << ' ' << u;
    std::cout << '\n';

    // Dijkstra with a min-heap
    const int INF = 1 << 30;
    std::vector<int> d(n, INF);
    std::priority_queue<Edge, std::vector<Edge>, std::greater<>>
        pq;
    d[0] = 0;
    pq.push({0, 0});
    while (!pq.empty()) {
        auto [du, u] = pq.top();
        pq.pop();
        if (du > d[u]) continue;
        for (auto [v, w] : g[u])
            if (du + w < d[v]) {
                d[v] = du + w;
                pq.push({d[v], v});
            }
    }
    std::cout << "Dijkstra from 0:";
    for (int x : d) std::cout << ' ' << x;
    std::cout << '\n';

    // Kruskal with DSU
    std::sort(es.begin(), es.end(),
              [](const E& a, const E& b) { return a.w < b.w; });
    DSU dsu(n);
    int total = 0, used = 0;
    for (auto& e : es)
        if (dsu.unite(e.u, e.v)) {
            total += e.w;
            ++used;
        }
    std::cout << "MST weight " << total << " using " << used
              << " edges\n";

    // DSU path compression on a chain
    DSU c(8);
    for (int i = 1; i < 8; ++i)
        c.p[i] = i - 1;  // chain 7->6->...->0
    c.finds = 0;
    c.find(7);
    long first = c.finds;
    c.finds = 0;
    c.find(7);
    std::cout << "find(7) on a chain: " << first
              << " calls, again after compression: " << c.finds
              << '\n';
}
```

*Output:*

```text
BFS order: 0 1 2 5 3 4  levels: 0 1 1 2 2 1
DFS order: 0 1 2 3 4 5
Dijkstra from 0: 0 7 9 20 20 11
MST weight 33 using 5 edges
find(7) on a chain: 8 calls, again after compression: 2
```

**Reading the output.** BFS visits by layers (levels 0, 1, 1, 2, 2, 1), DFS dives along one path first. Dijkstra found 0 to 5 at cost 11 (through vertex 2) rather than 14. Kruskal built a spanning tree of weight 33 with 5 edges. On the 8-node chain the first `find(7)` took 8 calls and left a flat tree, so the next one took 2.

**Complexity and edge cases.** BFS and DFS $O(V + E)$; Dijkstra $O((V + E)\log V)$; Kruskal $O(E \log E)$; DSU amortized $\approx O(1)$. Edge cases: disconnected graphs (unreachable distance stays at the large sentinel, and Kruskal then yields a forest), negative weights (Dijkstra is wrong), self-loops, parallel edges, and the recursion depth of DFS on a long path.

## 6. Worked Examples and Problem Solving

### Worked Example 1: Choosing constants for a bound and comparing growth

**Problem.** Show that $f(n) = 4n^2 + 10n + 3$ is $O(n^2)$ with explicit constants, and compare the running time of an $n^2$ algorithm and an $n \log_2 n$ algorithm for $n = 10^6$ on a machine doing $10^9$ simple steps per second.

**Given.** $f(n) = 4n^2 + 10n + 3$; $n = 10^6$; speed $10^9$ steps/s.

**Required.** Constants $c, n_0$; the two running times.

**Concept.** Definition of $O$ (Section 4.1): find $c$ and $n_0$ with $f(n) \le c\,n^2$ for $n \ge n_0$.

**Approach.** Bound each lower-order term by a multiple of $n^2$ for $n \ge 1$, then evaluate both cost functions.

**Solution.** For $n \ge 1$: $10n \le 10n^2$ and $3 \le 3n^2$, so $f(n) \le 4n^2 + 10n^2 + 3n^2 = 17 n^2$; take $c = 17$, $n_0 = 1$. The lower bound $f(n) \ge 4n^2$ shows $f = \Theta(n^2)$. Running times: $n^2 = 10^{12}$ steps, so $10^{12} / 10^9 = 1000$ s $\approx 17$ minutes. $n \log_2 n = 10^6 \cdot 19.93 \approx 2.0 \cdot 10^7$ steps, so $0.02$ s.

**Answer.** $c = 17$, $n_0 = 1$; about 1000 s against 0.02 s.

**Interpretation.** The ratio is $n / \log_2 n \approx 50\,000$: at this size the choice of growth class matters far more than any constant factor of 17.

### Worked Example 2: Counting copies in a growing array

**Problem.** Count the element copies caused by growth when 9 elements are pushed into an array of initial capacity 1 that doubles, and verify the amortized bound.

**Given.** Capacity starts at 1 (the first push allocates it); doubling when full; $N = 9$.

**Required.** The total number of copies and the bound.

**Concept.** Aggregate analysis (Section 4.3): resizes occur at sizes $1, 2, 4, 8$.

**Approach.** Trace each push.

**Solution.**

| Push | Size before | Capacity before | Resize? | Copies | Capacity after |
|---|---|---|---|---|---|
| 1 | 0 | 0 | yes (0 to 1) | 0 | 1 |
| 2 | 1 | 1 | yes | 1 | 2 |
| 3 | 2 | 2 | yes | 2 | 4 |
| 4 | 3 | 4 | no | 0 | 4 |
| 5 | 4 | 4 | yes | 4 | 8 |
| 6, 7, 8 | 5 to 7 | 8 | no | 0 | 8 |
| 9 | 8 | 8 | yes | 8 | 16 |

Total copies $= 1 + 2 + 4 + 8 = 15$. Including the 9 element writes, 24 writes in total.

**Answer.** 15 copies; 24 writes against the bound $3N = 27$.

**Interpretation.** The cost per push is $24/9 \approx 2.7$, below the amortized bound of 3, even though push 9 alone cost 9 writes.

### Worked Example 3: Hash table with chaining and a rehash

**Problem.** Insert keys into a table with 5 buckets and $h(k) = k \bmod 5$, rehashing into twice as many buckets when the load factor would exceed 1.

**Given.** $m = 5$; keys inserted in the order 12, 7, 22, 19, 3, 8; each new key appended to the end of its chain.

**Required.** The chains after five inserts, the cost of an unsuccessful search for 17, and the table after inserting 8.

**Concept.** Bucket index $k \bmod m$; chain scan; rehash when $(n + 1)/m > 1$ (Section 2.7).

**Approach.** Compute each index, build the chains, then check the load factor before the last insert.

**Solution.** Indices: $12 \bmod 5 = 2$, $7 \bmod 5 = 2$, $22 \bmod 5 = 2$, $19 \bmod 5 = 4$, $3 \bmod 5 = 3$. After five inserts: bucket 2: $12 \to 7 \to 22$; bucket 3: $3$; bucket 4: $19$; buckets 0 and 1 empty. $n = 5$, $m = 5$, $\alpha = 1$. An unsuccessful search for 17 goes to bucket $17 \bmod 5 = 2$ and compares with 12, 7, 22: 3 comparisons. Inserting 8: $(5 + 1)/5 = 1.2 > 1$, so rehash into $m = 10$ first. New indices: $12 \to 2$, $7 \to 7$, $22 \to 2$, $19 \to 9$, $3 \to 3$; then $8 \to 8$. Result: bucket 2: $12 \to 22$; 3: 3; 7: 7; 8: 8; 9: 19.

**Answer.** Chain $12 \to 7 \to 22$ in bucket 2; 3 comparisons for the missing 17; after the rehash the longest chain has length 2.

**Interpretation.** The collision-heavy bucket 2 was spread out by the larger $m$; the rehash moved every element, and showed that a bucket index is only valid for the current $m$.

### Worked Example 4: Building a heap bottom-up and extracting the minimum

**Problem.** Build a min-heap from an array in place, then extract the minimum.

**Given.** $a = [4, 10, 3, 5, 1]$ (0-based indices), $n = 5$.

**Required.** The heap array and the array after one extract-min.

**Concept.** Sift-down from the last parent, index $\lfloor n/2 \rfloor - 1 = 1$, down to the root (Section 4.6).

**Approach.** Sift-down at index 1, then at index 0.

**Solution.** Index 1 (value 10): children at indices 3 and 4 are 5 and 1; the smaller is 1, which is less than 10, so swap: $[4, 1, 3, 5, 10]$; index 4 has no children. Index 0 (value 4): children are 1 and 3; the smaller is 1, less than 4, so swap: $[1, 4, 3, 5, 10]$; continue at index 1 (value 4): children 5 and 10, both larger, stop. Heap: $[1, 4, 3, 5, 10]$. Extract-min: remove 1, move the last element 10 to the root: $[10, 4, 3, 5]$; sift down: children 4 and 3, smaller 3 is less than 10: swap, $[3, 4, 10, 5]$; index 2 has no children (its child index 5 is beyond $n = 4$).

**Answer.** Heap $[1, 4, 3, 5, 10]$; after extract-min, returned 1 and array $[3, 4, 10, 5]$.

**Interpretation.** Build-heap used 2 sift-downs and 3 swaps; the array is not sorted (10 sits before 5 in the index order) but every parent is no larger than its children.

### Worked Example 5: Kruskal's algorithm with DSU

**Problem.** Find a minimum spanning tree of a small weighted graph with DSU.

**Given.** Vertices $A, B, C, D$; edges $AB = 1$, $BC = 2$, $AC = 3$, $CD = 4$, $BD = 5$.

**Required.** The MST edges and weight, and the DSU state after each step.

**Concept.** Kruskal: process edges by increasing weight, accept an edge if its endpoints are in different sets (Section 2.13).

**Approach.** Sorted order is $AB, BC, AC, CD, BD$ (weights 1, 2, 3, 4, 5).

**Solution.**

| Edge | Weight | find(u), find(v) | Action | Sets after |
|---|---|---|---|---|
| $AB$ | 1 | $A$, $B$ differ | accept, unite | $\{A, B\}, \{C\}, \{D\}$ |
| $BC$ | 2 | root of $B$ differs from $C$ | accept, unite | $\{A, B, C\}, \{D\}$ |
| $AC$ | 3 | same root | reject (cycle) | unchanged |
| $CD$ | 4 | differ | accept, unite | $\{A, B, C, D\}$ |
| $BD$ | 5 | same root | reject | unchanged |

Total weight $1 + 2 + 4 = 7$ with $V - 1 = 3$ edges.

**Answer.** MST $\{AB, BC, CD\}$, weight 7.

**Interpretation.** The DSU answers "would this edge close a cycle?" in near-constant time; once $V - 1$ edges are accepted the algorithm may stop, skipping $BD$.

---

## 7. Comparative Analysis

### 7.1 Sequence structures

| Aspect | Array / `vector` | Linked list | Deque |
|---|---|---|---|
| Index access | $O(1)$ | $O(n)$ | $O(1)$ |
| Insert/erase at front | $O(n)$ | $O(1)$ | $O(1)$ |
| Insert/erase at back | amortized $O(1)$ | $O(1)$ with tail | $O(1)$ |
| Insert/erase in the middle (position held) | $O(n)$ shift | $O(1)$ | $O(n)$ |
| Memory overhead | none | pointer per node plus allocation | small blocks plus map |
| Cache behaviour | excellent | poor | good |
| Iterator invalidation | on reallocation | only erased node | on insertion in the middle |

The common error is to choose a list because "insertion is $O(1)$": that is true only after the position is *found*, which costs $O(n)$, and the poor cache behaviour often makes `vector` faster even for middle insertions on moderate sizes.

### 7.2 Lookup structures

| Aspect | Sorted array | Hash table | Balanced BST | Trie |
|---|---|---|---|---|
| Search | $O(\log n)$ | $O(1)$ avg, $O(n)$ worst | $O(\log n)$ worst | $O(L)$ |
| Insert | $O(n)$ | amortized $O(1)$ avg | $O(\log n)$ | $O(L)$ |
| Order / range queries | yes | no | yes | prefix order |
| Worst-case guarantee | yes | no | yes | yes |
| Memory | compact | buckets and slack | node per key | many pointers |
| Key requirement | ordering | hash and equality | ordering | sequence of symbols |
| STL | `vector` + `lower_bound` | `unordered_map` | `map`, `set` | none |

### 7.3 Trees: which one

| Aspect | Plain BST | AVL | Red-black | Heap |
|---|---|---|---|---|
| Invariant | left $<$ node $<$ right | plus balance $\le 1$ | plus colour rules | parent $\le$ children |
| Height | up to $n$ | $\le 1.44 \log_2 n$ | $\le 2 \log_2 n$ | $\lfloor \log_2 n \rfloor$ |
| Search for arbitrary key | $O(h)$ | $O(\log n)$ | $O(\log n)$ | $O(n)$ |
| Minimum | $O(h)$ | $O(\log n)$ | $O(\log n)$ | $O(1)$ |
| Sorted traversal | yes | yes | yes | no |
| Storage | pointers | pointers | pointers | array, no pointers |

A heap is *not* a search tree: it answers "what is the smallest?" instantly but cannot say whether a given key is present without scanning.

### 7.4 Graph algorithms

| Aspect | BFS | DFS | Dijkstra | Kruskal |
|---|---|---|---|---|
| Solves | fewest-edge paths, layers | reachability, components, cycles | cheapest paths, $w \ge 0$ | minimum spanning tree |
| Time | $O(V + E)$ | $O(V + E)$ | $O((V + E)\log V)$ | $O(E \log E)$ |
| Helper | queue | stack or recursion | min-heap | sort and DSU |
| Weights | ignored | ignored | non-negative | any |
| Breaks when | edges have weights | n/a | negative weights | directed graphs |

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: autocomplete in a search box

A search box suggests the ten most popular queries that start with the text typed so far. The queries are stored in a trie whose nodes keep the top candidates of their subtree, so a keystroke costs one step down the trie ($O(1)$ per character typed) and returns the stored suggestions without scanning the whole dictionary. Memory is controlled by compressing single-child chains (a radix trie) and by storing children in a small sorted array rather than 26 pointers. A hash table would answer exact lookups but could not answer "everything starting with `ca`"; a sorted array with `lower_bound` could, in $O(\log n + k)$, but updates would be expensive.

### 8.2 Case study: an event scheduler

A discrete-event simulator and a job scheduler must always run the earliest pending event, and running one event usually schedules several more. A min-heap keyed by event time makes both operations $O(\log n)$: `pop` for the next event, `push` for each new one. The `std::priority_queue` has no *decrease-key* operation, so cancelling or rescheduling an event is done lazily: mark the old entry dead and skip it when it surfaces, the same technique used for stale entries in Dijkstra's algorithm. A sorted list would make `pop` cheap but each `push` $O(n)$.

### 8.3 Case study: route planning on a road network

A map service models intersections as vertices and road segments as weighted edges (travel time), stored as adjacency lists, since a road network is sparse ($E$ is a small multiple of $V$). Dijkstra's algorithm with a binary heap finds the fastest route from the start; for continental networks with tens of millions of vertices plain Dijkstra is too slow, so production systems add goal-directed search (A*) or precomputed hierarchies *(supplementary)*. Traffic changes the weights, but they stay non-negative, so the algorithm remains valid; a negative weight (an "earlier than start" arrival) would not be meaningful.

### 8.4 Case study: an ordered index versus a hash index

A database keeps an index on a customer's registration date. Queries such as "all customers registered between two dates" and "the ten latest" need order, so the index is a B-tree (a balanced tree with wide nodes, chosen to match disk pages), in the same family as `std::map`. A second index on the customer ID, used only for exact lookup, can be a hash table with $O(1)$ expected time. The choice follows the operations: range and order queries need a tree; pure equality needs a hash. An in-memory cache in front of the database often uses both a hash map and a doubly linked list (the LRU cache): the map finds the entry in $O(1)$ and the list reorders it in $O(1)$.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Reading $O(g)$ as "the worst case" or as an exact growth rate. $O$ is only an upper bound (a linear algorithm is also $O(n^2)$); $\Theta$ is the tight bound; and "best", "worst" and "average" are *which input* is measured, independent of the notation. Also remember that constants matter for small $n$: an $O(n)$ method with a large constant can lose to an $O(n^2)$ one.

> **Watch Out:** Confusing amortized with average-case, or forgetting that a single `push_back` may cost $O(n)$. Amortized $O(1)$ is a guarantee over a sequence, with no probability involved, but it allows latency spikes and invalidates iterators, pointers and references when the array reallocates. Call `reserve` when the size is known.

> **Watch Out:** Choosing a linked list because insertion is $O(1)$. That cost applies only at a position you already hold; finding it is $O(n)$; every node is a separate allocation, and cache misses make traversal slow. For most workloads `vector` wins. A hand-written list must also free every node.

> **Watch Out:** Treating a hash table as always $O(1)$ and ordered. The bound is *expected*, it assumes a good hash and a bounded load factor, and the worst case is $O(n)$. Iteration order is unspecified, `operator[]` on a missing key *inserts* it, and keys must not be modified while stored.

> **Watch Out:** Assuming a binary search tree is balanced. A plain BST fed sorted keys becomes a chain with height $n$ (Program 5: height 1000). Use `std::map` or an AVL tree for guarantees. When deleting a node with two children, replace it by its in-order successor, not just a child.

> **Watch Out:** Thinking a heap is sorted, or that `priority_queue` is a min-queue. Only the parent-child relation holds, so the array is not in order and arbitrary search costs $O(n)$. The standard `priority_queue` is a *max*-heap by default; pass `std::greater` for the minimum.

> **Watch Out:** Using the wrong graph algorithm: BFS gives shortest paths only when all edges count equally; Dijkstra fails with negative weights; a visited flag must be set when a vertex is *pushed* (BFS) or entered (DFS), or vertices are queued repeatedly; and a DSU without path compression and union by size loses its near-constant cost.

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Definition and concept).** Define $O$, $\Omega$ and $\Theta$. Insertion sort takes $n - 1$ comparisons on sorted input and about $n^2/2$ on reverse-sorted input. What can be said about its running time in Big-O notation?

**Solution.** $f = O(g)$ if $f \le c\,g$ for all $n \ge n_0$ (an upper bound), $f = \Omega(g)$ if $f \ge c\,g$ for all $n \ge n_0$ (a lower bound), $f = \Theta(g)$ if both hold. For insertion sort the *best case* is $\Theta(n)$ and the *worst case* is $\Theta(n^2)$. For the running time over all inputs: it is $O(n^2)$ (an upper bound valid for every input) and $\Omega(n)$ (a lower bound valid for every input). There is no single $\Theta$ for "the running time on all inputs" because the two bounds differ; one states $\Theta$ per case. The frequent mistake is to say "Big-O is the worst case and Omega the best case": all three notations can describe any case.

**Question 2 (Structure selection).** For $10^6$ integer IDs, choose a structure for each requirement and give the cost: (a) many "is this ID present?" tests, (b) listing IDs in sorted order and counting those in a range, (c) repeatedly removing the smallest ID while new IDs keep arriving, (d) storing $10^6$ words and listing those with a given prefix.

**Solution.** (a) Hash table (`unordered_set`): $O(1)$ expected per test, no order needed. (b) Balanced tree (`set`) or a sorted `vector` with `lower_bound`: $O(\log n)$ per bound, so a range count costs two searches plus nothing for the count if the vector is used with `distance`; a tree needs a walk or an order-statistics extension for the count; a hash table cannot do either. (c) Min-heap (`priority_queue` with `greater`): $O(\log n)$ per insert and per removal, about 20 comparisons at $n = 10^6$; a sorted array would cost $O(n)$ per insert. (d) Trie: $O(L)$ to reach the prefix node and $O(L + k)$ to list $k$ completions; a hash table would need a full scan.

**Question 3 (Analysis of loops).** Give the $\Theta$ class of the number of calls to `work()`.

```text
// (a)
for (i = 0; i < n; i++) for (j = i; j < n; j++) work();
// (b)
for (i = 1; i < n; i *= 2) for (j = 0; j < i; j++) work();
// (c)
for (i = 0; i < n; i++) for (j = 1; j < n; j *= 2) work();
// (d)
while (n > 1) { n /= 2; for (k = 0; k < n; k++) work(); }
```

**Solution.** (a) The inner loop runs $n - i$ times: $\sum_{i=0}^{n-1} (n - i) = n(n+1)/2 = \Theta(n^2)$. (b) The inner loop runs $i = 1, 2, 4, \dots$ times, so the total is the geometric sum $1 + 2 + \dots + 2^{k}$ with $2^k < n$, which is $2^{k+1} - 1 < 2n$: $\Theta(n)$, *not* $n \log n$, because the inner trip count depends on the outer variable and doubles. (c) The inner loop is independent of $i$ and runs $\lceil \log_2 n \rceil$ times: $\Theta(n \log n)$. (d) The inner loop runs $n/2, n/4, \dots$ times: $n/2 + n/4 + \dots < n$, so $\Theta(n)$.

**Question 4 (BST).** Insert 8, 3, 10, 1, 6, 14, 4, 7, 13 into an empty BST. Give the in-order traversal, the height in nodes, and the tree after deleting 3.

**Solution.** Insertion: 8 is the root; 3 goes left; 10 right; 1 is the left child of 3; 6 the right child of 3; 14 the right child of 10; 4 the left child of 6; 7 the right child of 6; 13 the left child of 14. In-order (sorted): `1 3 4 6 7 8 10 13 14`. The longest path is $8 \to 3 \to 6 \to 4$ (or $\to 7$), so the height is 4 nodes. Deleting 3 (two children): the in-order successor is the minimum of its right subtree, found by going from 6 to its left child 4. Replace the key 3 by 4 and remove the old leaf 4. The tree becomes: root 8; left child 4 with left child 1 and right child 6 (whose right child is 7); right subtree unchanged (10, with 14 and 13 below). In-order afterwards: `1 4 6 7 8 10 13 14`.

**Question 5 (Stack and queue).** (a) Evaluate the postfix expression `5 1 2 + 4 * + 3 -` with a stack. (b) Explain how two stacks implement a queue and why dequeue is amortized $O(1)$.

**Solution.** (a) Push 5, 1, 2. `+` pops 2 and 1, pushes 3: stack $[5, 3]$. Push 4: $[5, 3, 4]$. `*` pops 4 and 3, pushes 12: $[5, 12]$. `+` pops 12 and 5, pushes 17. Push 3: $[17, 3]$. `-` pops 3 and 17 and pushes $17 - 3 = 14$. The answer is 14, which equals the infix $5 + (1 + 2) \cdot 4 - 3$. (b) Enqueue pushes onto the *input* stack. Dequeue pops from the *output* stack; if it is empty, first pop everything from the input stack and push it onto the output stack, reversing the order so that the oldest element is on top. Each element is moved at most once from input to output, so $m$ operations cost at most $2m$ pushes and pops: amortized $O(1)$, although one dequeue can cost $O(n)$. Example: enqueue 1, 2, 3; the first dequeue transfers them (output top is 1) and returns 1; the next returns 2 at no transfer cost.

**Question 6 (Graph algorithm selection).** A transit network has $V = 2000$ stations and $E = 10\,000$ links. Which algorithm gives (a) the fewest number of links from one station to all others, (b) the fastest travel time from one station to all others (non-negative minutes), (c) the cheapest set of links connecting every station? Estimate the work for (a) and (b).

**Solution.** (a) BFS: $O(V + E) = 12\,000$ steps. (b) Dijkstra with a binary heap: $O((V + E)\log_2 V) \approx 12\,000 \cdot 11 \approx 1.3 \cdot 10^5$ steps, since $\log_2 2000 \approx 11$. (c) A minimum spanning tree by Kruskal: sort the edges, $O(E \log E) \approx 10^4 \cdot 13 = 1.3 \cdot 10^5$, plus near-constant DSU work, selecting $V - 1 = 1999$ links. If some travel times were negative, Dijkstra would be invalid and Bellman-Ford *(supplementary)* at $O(VE) = 2 \cdot 10^7$ would be needed.

---

## 11. Independent Practice Questions

1. Show that $5n^3 + 2n \log_2 n = \Theta(n^3)$ by giving explicit constants $c_1$, $c_2$ and $n_0$. Then arrange these functions in increasing order of growth: $n!$, $2^n$, $n^2 \log_2 n$, $n^{1.5}$, $100 n$, $\log_2^2 n$, and justify the positions of $n^{1.5}$ and $n^2 \log_2 n$.

2. A dynamic array grows by a factor of 1.5 instead of 2. Derive a bound on the total number of element copies for $N$ pushes in terms of $N$, evaluate it for $N = 3000$ and compare it with the value for a factor of 2. Explain what goes wrong if the array also shrinks by half whenever it becomes half full.

3. A hash table with 7 slots uses the function $h(k) = k \bmod 7$ and open addressing with linear probing. Insert 15, 22, 8, 1, 29 in this order and show the table. Then delete 22 and look up 8: explain why a naive deletion fails and how a tombstone fixes it. State how the expected number of probes depends on the load factor.

4. Build a min-heap from the array $[9, 4, 7, 1, 8, 2]$ with the bottom-up method, showing the array after each sift-down, then perform two extract-min operations. Explain why this construction takes $O(n)$, and say how a heap of fixed size $k$ finds the $k$ largest of $n = 10^5$ numbers, with the cost for $k = 100$.

5. An undirected weighted graph has vertices $A, B, C, D, E, F$ and edges $AB = 4$, $AC = 2$, $BC = 1$, $BD = 5$, $CD = 8$, $CE = 10$, $DE = 2$, $DF = 6$, $EF = 3$. Compute the shortest distances from $A$ with Dijkstra's algorithm (show the order in which vertices are finalised), and find a minimum spanning tree with Kruskal's algorithm and DSU, giving its total weight.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Meaning |
|---|---|
| $O(g)$, $\Omega(g)$, $\Theta(g)$ | $f \le c g$, $f \ge c g$, both, for $n \ge n_0$ |
| Amortized cost | worst-case average over a sequence of operations |
| Load factor $\alpha$ | $n/m$ (keys per bucket) |
| Heap property | parent $\le$ children (min-heap) |
| BST property | left $<$ node $<$ right |
| Balance factor (AVL) | $h(\mathrm{left}) - h(\mathrm{right}) \in \{-1, 0, 1\}$ |
| Trie | prefix tree, one edge per symbol |
| DSU | disjoint sets with `find` and `unite` |

### 12.2 Costs

| Structure | Search | Insert | Delete | Notes |
|---|---|---|---|---|
| Array | $O(n)$ / $O(\log n)$ sorted | $O(n)$, end amortized $O(1)$ | $O(n)$ | index $O(1)$ |
| Linked list | $O(n)$ | $O(1)$ at a node | $O(1)$ at a node | poor cache |
| Hash table | $O(1)$ avg | amortized $O(1)$ | $O(1)$ avg | worst $O(n)$, unordered |
| Balanced BST | $O(\log n)$ | $O(\log n)$ | $O(\log n)$ | sorted |
| Heap | $O(n)$ | $O(\log n)$ | $O(\log n)$ top | min or max $O(1)$ |
| Trie | $O(L)$ | $O(L)$ | $O(L)$ | prefix queries |
| DSU | $O(\alpha(n))$ | $O(\alpha(n))$ | none | merge only |

### 12.3 Formulas

| Item | Formula | Symbols |
|---|---|---|
| Triangular sum | $\sum_{i=1}^{n} i = n(n+1)/2$ | $n$ terms |
| Geometric sum | $\sum_{i=0}^{k} 2^i = 2^{k+1} - 1$ | $k+1$ terms |
| Doubling array | total copies $< 2N$ | $N$ pushes |
| Hash lookup | $1 + \alpha$ (miss), $1 + \alpha/2$ (hit) | $\alpha = n/m$ |
| Tree height | $\lceil \log_2 (n+1) \rceil \le h \le n$ | $n$ nodes |
| AVL height | $h < 1.44 \log_2 (n+2)$ | $n$ nodes |
| Heap indices | children $2i+1$, $2i+2$; parent $\lfloor (i-1)/2 \rfloor$ | 0-based |
| Build-heap | $O(n)$ | $n$ elements |
| Handshake | $\sum \deg(v) = 2\lvert E \rvert$ | undirected |
| Spanning tree | $V - 1$ edges | $V$ vertices |
| BFS, DFS | $O(V + E)$ | lists |
| Dijkstra | $O((V + E)\log V)$ | $w \ge 0$ |
| Kruskal | $O(E \log E)$ | sort + DSU |

### 12.4 Procedures

- Insert in AVL: insert as in BST, update heights upward, rotate at the first node with $|b| > 1$ (LL: right; RR: left; LR: left then right; RL: right then left).
- Delete from BST: leaf, remove; one child, replace by it; two children, replace by in-order successor.
- Sift-up after push; sift-down after pop; build-heap from the last parent to the root.
- Rehash when $\alpha$ exceeds the limit: double $m$ and re-insert every key.
- Kruskal: sort edges; accept an edge when the `find` roots differ.
- Floyd cycle test: slow one step, fast two steps.

### 12.5 Traps

- $O$ is not "worst case"; amortized is not average case.
- List insertion is $O(1)$ only at a held position.
- Hash order is unspecified; hash worst case is $O(n)$.
- Plain BST on sorted input is a chain.
- A heap is not sorted; `priority_queue` is a max-heap by default.
- Dijkstra needs non-negative weights; BFS is shortest-path only for unweighted graphs.
- `unique_ptr` or a destructor is needed to free nodes.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic uses pointers and ownership (topic 3), classes and templates (topics 2 and 6), and it is the theory behind the STL containers of topic 7 (`vector`, `list`, `deque`, `map`, `unordered_map`, `priority_queue`) and the algorithm costs of topic 8 (`lower_bound`, heap algorithms). Topic 10 shows why measured speed can disagree with Big-O: cache locality favours arrays and heaps over node-based lists and trees. The same ideas return in databases (B-trees, hash indexes), operating systems (schedulers, free lists), compilers (symbol tables, expression trees), networks (routing) and machine learning (k-nearest neighbours, decision trees, priority-queue-based search).

**Established references.** Cormen, Leiserson, Rivest and Stein, *Introduction to Algorithms* (asymptotic notation, amortized analysis, hash tables, red-black trees, heaps, graph algorithms, disjoint-set forests); Sedgewick and Wayne, *Algorithms*; Skiena, *The Algorithm Design Manual*; the ISO C++ standard's container requirements (`[containers]`, complexity tables); cppreference.com for `std::vector`, `std::unordered_map`, `std::map`, `std::priority_queue`. *(Established knowledge.)*

**Optional advanced material *(supplementary)*.** Open addressing and cuckoo hashing; B-trees and B+ trees; skip lists; treaps and splay trees; Fibonacci heaps; Bellman-Ford, A*, Prim and topological sorting; the inverse-Ackermann analysis of union-find; persistent and cache-oblivious structures.
