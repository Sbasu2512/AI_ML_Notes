# Cache Locality and Data-Oriented Design

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** A processor is a very fast cook working at a small counter (the cache) beside a distant warehouse (main memory). Fetching one ingredient from the warehouse takes as long as chopping a hundred onions, so the cook always brings a whole crate (a cache line) and hopes to use everything in it. A program is fast not only when it does few steps, but when the steps use data that is already on the counter. Data-oriented design is the habit of arranging data, in memory, in the order and the groupings in which the program actually consumes it.

**Scope.** This is topic 10 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the eight bullets of "Cache Locality and Data-Oriented Design": the CPU cache hierarchy and cache lines; spatial and temporal locality; pointer chasing and cache misses; data-oriented design; array of structures versus structure of arrays; alignment and padding; an introduction to false sharing; and benchmarking data-layout choices. It builds on topic 9 (the data structures whose *constant factors* this topic explains: why `vector` beats `list`) and topic 3 (memory layout, pointers). Hardware numbers are typical orders of magnitude (they differ between processors) and are labelled as such. Operation counts such as cache misses come from a small, deterministic cache *model* written for this note (32 KiB, 8-way, 64-byte lines, LRU), so that they can be reproduced exactly; wall-clock timings were measured once on a two-core x86-64 server (Intel Xeon at 2.3 GHz, GCC 13 with `-O2`) and are reported as *measurements*, which will differ on other machines. All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic`. Material beyond the syllabus (prefetching, NUMA, SIMD) is marked *(supplementary)*.

---

## 1. Introduction and Overview

**What the topic is about.** Why two programs with identical operation counts can differ by an order of magnitude in speed, and how to design data so the machine is helped, not hindered: the memory hierarchy, the cache line as the unit of transfer, locality as the property that makes caches work, the cost of following pointers, the data-oriented way of organising programs, the two classic layouts (array of structures and structure of arrays), the rules of alignment and padding, the multi-threaded trap of false sharing, and the discipline of measuring.

**Why it matters.** Processor speed has outrun memory speed for decades. A modern core can execute hundreds of instructions in the time one main-memory access takes, so for many programs the *memory system*, not arithmetic, sets the speed. Big-O analysis (topic 9) counts operations; it cannot see that sweeping a matrix by columns can be almost 40 times slower than sweeping it by rows (Section 5.5).

**The problem it addresses.** Memory accesses are not equally cheap: an access served from the small, fast cache is orders of magnitude cheaper than one that goes to main memory. The problem is to make most accesses hit the cache, by arranging data and traversal order to match the way the hardware loads memory.

**Relevance within the subject.** It explains the constant factors behind the container choices of topic 7 and the data structures of topic 9, it is the practical side of memory layout (topic 3), and it leads to concurrency (false sharing, in a later topic) and to performance engineering generally.

**Prerequisites.** Pointers, `struct` and `sizeof` (topics 1 to 3), arrays and linked lists (topic 9), threads at the level of "two threads run at the same time".

**Major components.**

```mermaid
flowchart TD
    T["Cache Locality and Data-Oriented Design"] --> H["Hardware"]
    T --> A["Access patterns"]
    T --> L["Layout"]
    T --> M["Measurement"]
    H --> H1["Cache hierarchy, cache lines"]
    H --> H2["False sharing"]
    A --> A1["Spatial and temporal locality"]
    A --> A2["Pointer chasing"]
    L --> L1["Data-oriented design"]
    L --> L2["AoS versus SoA"]
    L --> L3["Alignment and padding"]
    M --> M1["Benchmarking layouts"]
```

*Figure 1. Topic hierarchy: hardware facts (what the machine does), access patterns (what the program does), layout (what the programmer controls) and measurement (how to check).*

---

## 2. Fundamental Concepts and Definitions

### 2.1 CPU cache hierarchy and cache lines

**Definition.** The **memory hierarchy** is a series of storage levels, each larger and slower than the one before: registers, the L1, L2 and L3 **caches** (small, fast memories on or near the processor that hold copies of recently used main-memory data), main memory (DRAM) and storage. A **cache line** is the fixed-size block, typically 64 bytes on x86-64, in which data moves between memory and the cache; the cache never loads a single byte. A **cache hit** finds the data in the cache; a **cache miss** does not and must fetch the line from the next level.

**Intuition.** The hierarchy is a desk, a bookshelf, a library and a warehouse. The desk (L1) holds a few pages you are working with; the bookshelf (L2, L3) holds the books you used today; the warehouse (DRAM) holds everything. Each trip to a farther level takes much longer and brings back a whole box (a line) rather than a single page.

**Purpose and significance.** Fast memory is expensive and small; large memory is cheap and slow. The hierarchy gives the illusion of a large, fast memory, provided the program has locality (Section 2.2). Without caches a modern processor would spend nearly all of its time waiting.

**Detailed explanation.** Typical orders of magnitude *(they vary by processor)*:

| Level | Typical size | Typical latency | Shared by |
|---|---|---|---|
| Register | tens of values | 0 to 1 cycle | one core |
| L1 data cache | 32 to 48 KiB | about 4 to 5 cycles (about 1 ns) | one core |
| L2 cache | 256 KiB to 2 MiB | about 12 to 15 cycles | one core (often) |
| L3 cache | several MiB to tens of MiB | about 40 to 50 cycles | all cores |
| Main memory (DRAM) | gigabytes | about 200 or more cycles (60 to 100 ns) | all cores |

A cache is organised in **sets** of **ways**. A line of memory can be stored only in the set selected by its address; within the set it may occupy any of the *ways* (the **associativity**). The address is split into three fields: the **offset** (the byte within the line), the **index** (selects the set), and the **tag** (identifies which line occupies a way). A lookup reads the set, compares the tags of its ways with the tag of the address, and hits if one matches. On a miss, the line is loaded and, if the set is full, a **replacement policy** (usually an approximation of *least recently used*, LRU) evicts one line. Misses are classified as **compulsory** (first access to a line), **capacity** (the working set exceeds the cache) and **conflict** (too many lines map to the same set). Program 1 builds this model and counts misses; the model used here has 64 sets, 8 ways and 64-byte lines: $64 \cdot 8 \cdot 64 = 32\,768$ bytes. Real caches add **hardware prefetchers**, which detect sequential patterns and load lines in advance *(supplementary)*, and **write-back** policies; the model ignores both, which is why it explains the miss *counts* well but not every timing.

**Types and classifications.**

| Mapping | Where a line may go | Lookup cost | Conflict misses |
|---|---|---|---|
| Direct-mapped | exactly one slot | cheapest | many |
| Set-associative ($w$-way) | any of $w$ slots in one set | moderate | few |
| Fully associative | any slot | most expensive | none |

| Miss type | Cause | Cure |
|---|---|---|
| Compulsory | first touch of a line | prefetch, better reuse |
| Capacity | working set larger than the cache | blocking, smaller data |
| Conflict | many lines in one set | change strides or padding |
| Coherence | another core wrote the line | avoid sharing (Section 2.7) |

**Formulation.** The geometry and the address decomposition:
$$\text{sets} = \frac{C}{L \cdot w}, \qquad \text{offset} = a \bmod L, \qquad \text{index} = \left\lfloor \frac{a}{L} \right\rfloor \bmod \text{sets}, \qquad \text{tag} = \left\lfloor \frac{a}{L \cdot \text{sets}} \right\rfloor .$$
*Legend:* $C$ cache capacity in bytes, $L$ line size, $w$ number of ways, $a$ byte address. *Meaning:* the offset locates the byte inside its line, the index picks the set, the tag distinguishes lines that map to the same set. *Reasoning:* memory is divided into lines of $L$ bytes; consecutive lines are assigned to consecutive sets, wrapping around. *Assumptions:* $L$ and the number of sets are powers of two, so the fields are bit slices of the address. *Use:* predicting which addresses compete for the same set (Section 4.4). *Example:* $C = 32\,768$, $L = 64$, $w = 8$ give $64$ sets; address $a = 4160$ has offset $0$, line $65$, index $65 \bmod 64 = 1$, tag $1$.

**Short example.**

```text
a 64-byte line holds 16 ints: reading a[0] loads a[0..15];
a[1] .. a[15] then hit in L1 without a new memory trip
```

**Visual representation.**

```mermaid
flowchart LR
    CPU["Core: registers"] --> L1["L1: 32-48 KiB, ~1 ns"]
    L1 --> L2["L2: 256 KiB-2 MiB, ~4 ns"]
    L2 --> L3["L3: MiBs, ~15 ns"]
    L3 --> RAM["DRAM: GiBs, ~70 ns"]
```

*Figure 2. The memory hierarchy: each level is larger and slower than the one on its left. Data moves between levels in 64-byte lines; a miss at one level is served by the next.*

**Practical relevance.** Every performance discussion of containers rests on it: a `std::vector` walk is a stream of line hits; a `std::list` walk may be a sequence of DRAM trips. Tools such as `perf stat` and Valgrind's `cachegrind` report cache misses *(supplementary)*.

### 2.2 Spatial and temporal locality

**Definition.** **Spatial locality** is the tendency of a program that has accessed an address to soon access *nearby* addresses. **Temporal locality** is the tendency to access the *same* address again soon. Together they are the **principle of locality**; caches are effective because real programs obey it.

**Intuition.** Spatial: reading a book page by page rather than skipping around; the next word is next to the last. Temporal: a recipe you keep returning to is left open on the counter instead of being returned to the shelf each time.

**Purpose and significance.** Locality is the property that the cache exploits. A program with good locality runs mostly out of L1; one without locality gets no benefit from the cache and runs at memory speed. Programmers influence locality by loop order, data structure choice and data layout.

**Detailed explanation.** Spatial locality is rewarded because a miss loads a whole line: if the program uses all 16 ints of a 64-byte line, one miss pays for 16 accesses. Program 1 measured the miss rate of a fixed number of reads (16 384) as the *stride* grew: stride 1 gave 6.25 percent misses (one per 16 ints), stride 2 gave 12.5, stride 4 gave 25, stride 8 gave 50, and from stride 16 on (64 bytes, one new line per access) every access missed, 100 percent. Temporal locality is rewarded when a working set fits in the cache: four passes over a 16 KiB array had 256 misses (only the first pass misses), while four passes over a 64 KiB array, larger than the 32 KiB cache, missed on every line of every pass (4096 misses), because with LRU replacement the line needed next had always just been evicted. Loop order matters: traversing a row-major matrix by rows is sequential (6.25 percent misses), by columns jumps a whole row each step (Section 4.4). **Blocking** (tiling) reorganises a computation to finish all uses of a small block of data before moving on, increasing temporal locality *(supplementary)*.

**Types and classifications.**

| Locality | Pattern | Example | Cache effect |
|---|---|---|---|
| Spatial, sequential | next address | array scan | one miss per line |
| Spatial, strided | fixed gap | every 4th element, column of a matrix | one miss per access when stride $\ge$ line |
| Temporal | same address again | loop variable, hot lookup table | hit while the data stays cached |
| None (random) | unpredictable | pointer chasing, hash lookups | mostly misses |

**Formulation.** For stride $s$ (in elements of size $e$ bytes) over a large array with line size $L$, the miss rate of a cold sequence is
$$m(s) = \min\left(1, \frac{s \cdot e}{L}\right).$$
*Legend:* $s$ stride in elements, $e$ element size in bytes, $L$ line size, $m$ misses per access. *Meaning:* each access advances $s \cdot e$ bytes, so a new line is needed once every $L/(s e)$ accesses, or on every access when $s e \ge L$. *Reasoning:* a line serves the accesses that fall inside it. *Assumptions:* cold cache, no reuse of lines, no prefetching. *Use:* predicting the cost of strided loops. *Example:* $e = 4$, $L = 64$: $s = 4$ gives $16/64 = 25$ percent, matching Program 1.

**Short example.**

```text
for i in 0..n-1: sum += a[i]         // stride 1: 1 miss per 16 ints
for i in 0..n-1: sum += a[16 * i]    // stride 16: 1 miss per access
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Line1["cache line 0 (64 B)"]
      direction LR
      e0["a0"] --- e1["a1"] --- e2["..."] --- e15["a15"]
    end
    subgraph Line2["cache line 1 (64 B)"]
      direction LR
      f16["a16"] --- f17["a17"] --- f18["..."] --- f31["a31"]
    end
    Line1 --- Line2
```

*Figure 3. Sixteen consecutive ints share one cache line. Sequential access uses all sixteen per miss (spatial locality); a stride of sixteen touches one int per line and wastes the rest.*

**Practical relevance.** Loop interchange, choosing row-major or column-major access, processing data in blocks, and keeping the working set of an inner loop smaller than the cache.

### 2.3 Pointer chasing and cache misses

**Definition.** **Pointer chasing** is traversal of a data structure in which the address of the next element is read from the current one (linked lists, trees, graphs with node objects). It is a sequence of **dependent loads**: the next address is unknown until the previous load completes.

**Intuition.** A treasure hunt where each clue is in a different house across town: you cannot start walking to the next house until you have read the clue. Contrast an array: the address list is known in advance, so many fetches can be in flight at once.

**Purpose and significance.** Pointer-based structures have excellent operation counts on paper (topic 9) but poor memory behaviour. Understanding why explains the standard advice "prefer `std::vector`" and when a pointer-based structure is still justified.

**Detailed explanation.** Two effects combine. First, *poor line utilisation*: each node is a separate allocation, so a line loaded for one node holds little else the traversal needs. Program 1 compared 4096 ints packed in an array (256 misses, 6.25 percent) with 4096 nodes with one per cache line (4096 misses, 100 percent): a sixteen-fold difference in memory traffic for the same data. Second, *no memory-level parallelism*: the processor and its prefetcher can overlap and predict array accesses, but a dependent chain serialises the full memory latency. Program 5 measured a walk of one million steps over the same cycle in two layouts: when the next node is the neighbouring element (sequential) the walk took 1.7 ms (about 1.6 ns per step), when the nodes were linked in a random order it took 24 ms (about 23 ns per step), 14 times slower, with identical operation counts. Allocators often place consecutively allocated nodes close together, so a fresh list is better than an old one that has been shuffled by many insertions and deletions; arenas and pool allocators, and index-based links into a `vector`, restore locality. A large pointer also wastes space: an 8-byte pointer per 4-byte int.

**Types and classifications.**

| Structure | Pointer chasing | Locality | Remedy |
|---|---|---|---|
| `std::vector`, array | none | excellent | n/a |
| `std::deque` | between blocks | good | n/a |
| `std::list`, `forward_list` | every step | poor | `vector`, arena allocation |
| `std::map`, `std::set` | tree descent | poor to moderate | sorted `vector`, B-tree |
| `std::unordered_map` (chaining) | bucket to node | poor | open addressing *(supplementary)* |
| Graph with node pointers | every edge | poor | adjacency arrays (CSR) *(supplementary)* |

| Layout of a linked structure | Neighbours in memory | Walk speed |
|---|---|---|
| Nodes allocated in traversal order | yes | close to an array |
| Nodes allocated in random order | no | memory-latency bound |
| Nodes in a pre-sized `vector`, linked by index | by construction | good, and half-size links |

**Formulation.** The average memory access time (AMAT):
$$\mathrm{AMAT} = t_{\text{hit}} + r_{\text{miss}} \cdot t_{\text{penalty}} .$$
*Legend:* $t_{\text{hit}}$ time of a cache hit, $r_{\text{miss}}$ miss rate, $t_{\text{penalty}}$ extra time of a miss. *Meaning:* the expected time per access. *Reasoning:* every access pays the hit time; the fraction that miss also pay the penalty. *Assumptions:* one cache level; accesses are served one after another (no overlap), which is exactly the case for a dependent chain. *Use:* comparing layouts. *Example:* with the illustrative values $t_{\text{hit}} = 4$ and $t_{\text{penalty}} = 100$ cycles, a miss rate of 6.25 percent gives $4 + 6.25 = 10.25$ cycles per access; 100 percent gives 104 cycles (Section 4.2).

**Short example.**

```text
for (Node* p = head; p; p = p->next) sum += p->value;
// each p->next must be loaded before the next iteration can start
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Scattered["list nodes scattered in memory"]
      direction LR
      n1["node A<br/>line 912"] --> n2["node B<br/>line 17"] --> n3["node C<br/>line 4803"]
    end
    subgraph Packed["array elements packed"]
      direction LR
      a1["e0"] --- a2["e1"] --- a3["e2"] --- a4["e3 ... same line"]
    end
```

*Figure 4. Pointer chasing visits three different cache lines in an order known only one step at a time; an array of the same elements sits in one line and in a predictable order.*

**Practical relevance.** `std::vector` is usually faster than `std::list` even for insertions in the middle at moderate sizes; trees and hash maps are sped up by flat layouts; a linked structure is chosen only when its other properties (stable addresses, $O(1)$ splicing) are really needed.

### 2.4 Data-oriented design

**Definition.** **Data-oriented design** (DOD) is a way of structuring programs around the *data and its transformations* rather than around objects: decide what data a computation reads and writes, lay it out in memory in the order and the groups in which the computation uses it, and process it in bulk with simple loops over arrays.

**Intuition.** Object-oriented design asks "what is a Particle and what can it do?" and stores each particle's fields together. Data-oriented design asks "what does the update loop read?" and stores those fields together, in contiguous arrays, so the loop streams through memory. It optimises for the access pattern that dominates run time.

**Purpose and significance.** Bulk operations on many similar items are the typical hot path (simulations, games, databases, numerical code), and their speed is set by memory traffic. DOD attacks that directly and also makes the code easier to parallelise and vectorise.

**Detailed explanation.** The main principles: (1) *Know the access pattern*: which fields are read together, how often, over how many items. (2) *Group by use, not by concept*: fields used together live together; rarely used fields are moved out (**hot/cold splitting**). (3) *Prefer arrays of values to graphs of pointers*; refer to other items by **index** (smaller than a pointer, stable when the array is moved). (4) *Process in batches*: one loop per transformation over all items, instead of one virtual call per item. (5) *Keep records small*: the fewer bytes per item, the more items per cache line. (6) *Measure*, since the benefit depends on the data size and the machine (Section 2.8). DOD does not forbid classes; it changes what the central data structure is. Its costs are less natural code and the need to maintain several arrays in parallel. A data layout can be changed later at much lower cost if the access to the data is encapsulated behind an interface from the start.

**Types and classifications.**

| Technique | What changes | Benefit |
|---|---|---|
| Structure of arrays (SoA) | one array per field | only used fields are loaded; vectorisable |
| Hot/cold splitting | rarely used fields moved to a side structure | smaller hot records |
| Index instead of pointer | 4-byte index into an array | smaller links, relocatable |
| Batch processing | loop over all items per step | streaming access, fewer branches |
| Sorting by use | items processed in memory order | sequential access |
| Flat containers | sorted `vector` or open-addressing table | fewer pointer hops |

| Object-oriented layout | Data-oriented layout |
|---|---|
| Object owns all its fields | Arrays own fields, items are indices |
| Behaviour by virtual calls per object | Behaviour by loops over arrays |
| Memory order = creation order | Memory order = processing order |
| Easy to read per item | Easy to stream per field |

**Formulation.** The quantity DOD minimises is the memory traffic per useful byte:
$$\text{efficiency} = \frac{\text{bytes used by the computation}}{\text{bytes transferred in cache lines}} .$$
*Legend:* numerator, bytes of fields the loop actually reads or writes; denominator, bytes of the lines that had to be loaded (multiples of 64). *Meaning:* the fraction of each loaded line that was useful, 1 being ideal. *Reasoning:* the cache loads whole lines, so any unused byte in a loaded line is wasted bandwidth. *Assumptions:* data not already in the cache. *Use:* comparing layouts (Section 4.6). *Example:* summing one 4-byte field stored in a 32-byte record uses 4 of every 32 bytes loaded: efficiency $4/32 = 12.5$ percent.

**Short example.**

```text
OOP: struct Particle { pos, vel, mass, name, history }
     stored as vector<Particle>
DOD: vector<float> px, py, pz, vx, vy, vz;   (hot data)
     cold data kept elsewhere
update loop streams px, vx; name and history are never loaded
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph OOP["object-oriented: vector of objects"]
      direction LR
      o1["x y z vx vy vz name hist"] --- o2["x y z vx vy vz name hist"]
    end
    subgraph DOD["data-oriented: arrays of fields"]
      direction TB
      d1["x x x x x x ..."]
      d2["vx vx vx vx ..."]
      d3["cold: name, hist (elsewhere)"]
    end
```

*Figure 5. Two ways to store the same particles. A loop that updates positions from velocities reads whole objects in the first layout (loading names and histories it never uses) and exactly the hot arrays in the second.*

**Practical relevance.** Game engines (entity-component systems), physics and simulation, column-oriented databases and dataframes (a column store is a structure of arrays), and machine-learning tensors.

### 2.5 Array of Structures versus Structure of Arrays

**Definition.** In an **array of structures (AoS)** an array holds records, each containing all the fields of one item (`std::vector<Particle>`). In a **structure of arrays (SoA)** a record holds one array per field (`struct { vector<float> x, y, z; }`), so the $i$-th item is spread across the arrays at index $i$. A hybrid, **AoSoA**, stores small blocks of items in SoA form *(supplementary)*.

**Intuition.** A deck of playing cards sorted by card (AoS: each card carries its suit and number together) versus two stacks, one listing all the suits and one all the numbers (SoA). If you want to count the hearts, the suits stack is all you need; but if you need the suit and number of one particular card, the first deck is handier.

**Purpose and significance.** The choice determines how many cache lines a loop must load and whether the compiler can vectorise it. It is the first decision of data-oriented design.

**Detailed explanation.** AoS is the natural layout of the language and keeps all fields of an item adjacent, so access to *all* fields of one item touches a single line, which suits random access to whole items and code that uses most fields. SoA keeps each field contiguous, so a loop over *some* fields loads only those fields and uses every byte of every loaded line, and the contiguous same-type data suits SIMD vector instructions *(supplementary)*. Program 3 uses a 32-byte particle of eight floats and $N = 100\,000$ particles. The model counted the cache-line misses for one pass: summing only `x`, AoS loaded 50 000 lines but SoA only 6 250, a factor of 8 ($32/4$). Updating six fields (positions from velocities), AoS loaded 50 000 lines and SoA 37 500, since six separate arrays are touched ($6 \cdot 6250$): the advantage shrinks to $8/6$, and with all eight fields used it vanishes. The timings in Program 3 (100 000 particles, 3.2 MiB, which fit in the L2 cache, and a floating-point sum bound by the latency of its dependent additions) were almost equal (about 11 ms for 50 repetitions either way), so the model's factor of 8 did not show; on 4 million particles (128 MiB, in main memory, Program 5) summing one field took 7.2 to 7.5 ms for AoS and 4.7 to 5.7 ms for SoA. The lesson is that line traffic predicts the *potential*, and the measured gain depends on whether memory bandwidth is the bottleneck (Section 2.8). SoA's costs: adding or removing an item touches every array, passing "an item" around needs a proxy or an index, and code is less readable.

**Types and classifications.**

| Layout | Memory order | Best when | Worst when |
|---|---|---|---|
| AoS | $x_0 y_0 z_0 x_1 y_1 z_1 \dots$ | access whole items, random access | loops touch one or two fields of large records |
| SoA | $x_0 x_1 \dots\ y_0 y_1 \dots\ z_0 z_1 \dots$ | bulk loops over a few fields, SIMD | many fields per item, frequent insertion |
| AoSoA *(supplementary)* | blocks of 8 or 16 items in SoA | SIMD with item locality | complex code |
| Hot/cold split AoS | small hot record plus cold side array | few hot fields, large cold data | uniform access |

| Operation | AoS lines per pass | SoA lines per pass |
|---|---|---|
| Read 1 field of $N$ items ($S$-byte record, $e$-byte field) | $N S / L$ | $N e / L$ |
| Read $k$ fields | $N S / L$ | $k N e / L$ |
| Read all fields | $N S / L$ | $N S / L$ |
| Access all fields of one random item | 1 to 2 | $F$ lines (one per field) |

**Formulation.** Lines touched (cold, sequential) for $N$ items with record size $S$, field size $e$, $k$ fields used, line size $L$:
$$\text{AoS: } \frac{N S}{L}, \qquad \text{SoA: } \frac{k\, N\, e}{L}, \qquad \text{SoA wins when } k\, e < S .$$
*Legend:* $N$ items, $S$ bytes per record, $e$ bytes per field (equal sizes assumed), $k$ fields used, $L$ line size. *Meaning:* the AoS loop must stream the whole record array whatever fields it uses; the SoA loop streams only the $k$ arrays it needs. *Reasoning:* line count equals bytes streamed divided by $L$. *Assumptions:* records at least a line fraction in size; a sequential pass; no reuse. *Use:* choosing a layout from the field usage. *Example:* $S = 32$, $e = 4$: SoA wins when $k < 8$; for $k = 1$ it is 8 times better, as counted in Program 3.

**Short example.**

```text
AoS: for (auto& p : ps) total += p.x;     // reads 32 B per particle
SoA: for (float v : xs)  total += v;      // reads  4 B per particle
```

**Visual representation.**

```mermaid
flowchart TD
    subgraph AoS["AoS: lines hold whole particles"]
      A1["x0 y0 z0 m0 | x1 y1 z1 m1"]
      A2["x2 y2 z2 m2 | x3 y3 z3 m3"]
    end
    subgraph SoA["SoA: lines hold one field"]
      S1["x0 x1 x2 x3 x4 x5 x6 x7 ..."]
      S2["y0 y1 y2 y3 y4 y5 y6 y7 ..."]
    end
```

*Figure 6. A loop over only `x` loads every line of the AoS array (three quarters of each line is wasted) but only the `x` lines of the SoA layout (every byte is used).*

**Practical relevance.** Entity-component systems, particle systems, columnar databases, numerical libraries (separate real and imaginary parts), and any loop that sweeps millions of records for one or two fields.

### 2.6 Alignment and padding

**Definition.** The **alignment** of a type is the power-of-two number $a$ such that objects of the type must be stored at addresses divisible by $a$ (`alignof(T)`). **Padding** is the unused bytes the compiler inserts between members, and after the last member, so that every member is correctly aligned and every element of an array of the struct is aligned.

**Intuition.** Parking spaces of different sizes in a lot: a double wants a space that starts at a multiple of 8, a char fits anywhere. Placing a double after a single char leaves a gap of 7 empty bytes, as a long bus leaves empty spaces behind a motorbike.

**Purpose and significance.** Aligned access is required or faster on most hardware, and an access that straddles two cache lines costs two line transfers. Padding therefore wastes memory, and the wasted bytes reduce the number of objects per cache line, which matters at scale.

**Detailed explanation.** The compiler lays members in declaration order, placing each at the next offset that is a multiple of its alignment; the struct's alignment is the largest member alignment, and its size is rounded up to a multiple of that alignment. Program 2 shows `Bad {char a; double b; char c; int d;}`: offsets 0, 8, 16, 20 and size 24 although the members need only 14 bytes; `Good`, the same members ordered by decreasing alignment (`double b; int d; char a; char c;`), has offsets 0, 8, 12, 13 and size 16. Per 64-byte line this is 2 objects of `Bad` against 4 of `Good`; 1000 objects occupy 24 000 against 16 000 bytes. `Particle` of seven 4-byte values and a char occupies 32 bytes (29 used). Ordering members by decreasing alignment is the standard way to reduce padding; compilers do not reorder members (the standard requires declaration order for standard-layout types). `alignas(N)` raises the alignment of a type or variable: `alignas(64) struct Padded { int value; }` has size 64 and alignment 64 (each element of an array starts on a line boundary, as Program 2 verified). `#pragma pack` removes padding but may cause misaligned, slower or even faulting accesses, and its use is non-standard *(supplementary)*. `alignof(std::max_align_t)` is 16 on x86-64, the alignment guaranteed by `operator new`. Over-aligned types (alignment above that) are supported by `new` since C++17.

**Types and classifications.**

| Type | `sizeof` | `alignof` (x86-64) |
|---|---|---|
| `char` | 1 | 1 |
| `short` | 2 | 2 |
| `int`, `float` | 4 | 4 |
| `double`, `long`, pointer | 8 | 8 |
| `std::max_align_t` | 16 | 16 |
| struct | multiple of its alignment | largest member alignment |

| Specifier | Effect |
|---|---|
| `alignof(T)` | query the alignment |
| `alignas(N)` | require alignment of at least $N$ |
| `std::aligned_alloc`, `operator new(size, align_val_t)` | allocate aligned storage |
| `offsetof(S, m)` | offset of member `m` (standard-layout types) |

**Formulation.** For a member of alignment $a$ placed after offset $o$, and for the struct size:
$$\text{offset} = \left\lceil \frac{o}{a} \right\rceil a, \qquad \text{size}(S) = \left\lceil \frac{o_{\text{end}}}{a_{\max}} \right\rceil a_{\max}, \qquad \text{waste} = \text{size}(S) - \sum_i \text{size}(m_i) .$$
*Legend:* $o$ the first free offset, $a$ the member's alignment, $o_{\text{end}}$ the offset after the last member, $a_{\max}$ the largest member alignment. *Meaning:* each member starts at the next multiple of its alignment; the total is rounded up so arrays stay aligned. *Reasoning:* if the struct size is a multiple of $a_{\max}$, every array element starts aligned. *Assumptions:* members in declaration order, no packing. *Use:* computing `sizeof` by hand and choosing member order. *Example:* `Bad`: $o_{\text{end}} = 24$, $a_{\max} = 8$: size 24, waste $24 - 14 = 10$ bytes; `Good`: $o_{\text{end}} = 14$ rounds up to 16, waste 2.

**Short example.**

```text
struct S { char a; double b; };   // a@0, 7 padding bytes, b@8
sizeof(S) == 16, alignof(S) == 8   // not 9
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Bad["Bad: size 24"]
      direction LR
      b0["a (1)"] --- bp1["pad 7"] --- b1["b (8)"] --- b2["c (1)"] --- bp2["pad 3"] --- b3["d (4)"]
    end
    subgraph Good["Good: size 16"]
      direction LR
      g0["b (8)"] --- g1["d (4)"] --- g2["a (1)"] --- g3["c (1)"] --- gp["pad 2"]
    end
```

*Figure 7. The same four members laid out in two orders. Declaring them by decreasing alignment removes 8 of the 10 padding bytes, shrinking the struct by a third.*

**Practical relevance.** Sizing hot structs so that they divide a cache line, avoiding false sharing with `alignas(64)`, SIMD loads that require 16- or 32-byte alignment, and binary file or network formats (where layout must be explicit).

### 2.7 False sharing: introduction

**Definition.** **False sharing** is a performance problem of multi-core programs in which threads write to *different* variables that happen to lie in the *same* cache line. The line is then repeatedly handed between the cores' caches although no data is logically shared.

**Intuition.** Two clerks keep their own tally on separate halves of one sheet of paper. Only one may hold the sheet at a time, so every time one writes, the other has to wait and fetch the sheet back, though neither ever touches the other's half.

**Purpose and significance.** It silently destroys the scaling of parallel code: adding threads makes a program slower. It is a direct consequence of the cache line being the unit of coherence, and it is cured by a layout change, not by an algorithmic one.

**Detailed explanation.** Each core has its own private L1 and L2. To keep them consistent, the hardware runs a **cache coherence protocol** (typically MESI): before a core may write a line it must hold it exclusively, which invalidates every other core's copy. If two threads alternately write to two variables in one line, each write finds the line owned by the other core and must wait for its transfer, which takes many times longer than a normal L1 write. Program 4 runs two threads, each incrementing its own counter 20 million times. In `Shared`, the two counters are 8 bytes apart and in the same 64-byte line; in `Separate`, each is `alignas(64)`, so they are 64 bytes apart (the struct is 128 bytes). Both runs produce identical results (20 000 000 each) but, measured on this two-core machine, the shared layout took 61 to 96 ms and the separate layout 20 to 44 ms in repeated runs: false sharing made the program roughly two to four times slower, about 3.0 ns against 1.0 ns per increment in one run. The fix is to keep data written by different threads on different lines: pad or align (`alignas(64)`, or `std::hardware_destructive_interference_size` where the library supports it), or accumulate in a local variable and write the result once. Read-only sharing is harmless: lines can be held by many cores in the shared state. *True* sharing (threads really using the same variable) needs synchronisation and is a different problem. This section introduces the effect; synchronisation (atomics and mutexes) belongs to the concurrency topic.

**Types and classifications.**

| Situation | Same line? | Written by | Cost |
|---|---|---|---|
| Independent counters, adjacent | yes | different threads | false sharing: slow |
| Independent counters, padded | no | different threads | fast |
| Read-only data, adjacent | yes | none | none |
| One variable updated by many threads | yes | many | true sharing (needs atomics, slow) |
| Per-thread data in an array of structs | depends on `sizeof` | one thread per element | false sharing unless $\ge$ line |

| Remedy | Memory cost | Notes |
|---|---|---|
| `alignas(64)` on each element | 64 bytes per element | portable in practice |
| Pad struct to a multiple of 64 | up to 63 bytes | same effect |
| Thread-local accumulation, merge at end | none | often best |
| Reorganise data per thread | none | also improves locality |

**Formulation.** A simple model of the coherence traffic for $T$ threads each doing $n$ writes to a shared line with strictly alternating ownership:
$$\text{transfers} \approx T \cdot n \quad(\text{shared line}), \qquad \text{transfers} \approx T \quad(\text{padded: one initial transfer per line}).$$
*Legend:* $T$ number of threads, $n$ writes per thread. *Meaning:* with alternation almost every write must first fetch the line from another core. *Reasoning:* a write requires exclusive ownership; the other core's write invalidates it. *Assumptions:* worst-case interleaving; real hardware batches some writes, so the observed slowdown is smaller than the transfer count suggests. *Use:* explaining why the cost grows with the number of writers. *Example:* Program 4: $T = 2$, $n = 2 \cdot 10^7$: up to $4 \cdot 10^7$ transfers against 2.

**Short example.**

```text
struct Counters { long a; long b; };     // both in one line
struct Counters { alignas(64) long a;
                  alignas(64) long b; };   // fixed
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph C0["core 0 cache"]
      L0["line: a b"]
    end
    subgraph C1["core 1 cache"]
      L1["line: a b"]
    end
    T0["thread 0 writes a"] --> L0
    T1["thread 1 writes b"] --> L1
    L0 <-->|"invalidate / transfer on every write"| L1
```

*Figure 8. Thread 0 writes `a` and thread 1 writes `b`, which share one line. Each write invalidates the other core's copy, so the line bounces between the caches.*

**Practical relevance.** Per-thread counters and statistics, per-thread slots in a thread pool, producer and consumer indices of a queue, and any array indexed by thread number.

### 2.8 Benchmarking data-layout choices

**Definition.** **Benchmarking** is the controlled measurement of the run time (or another resource) of a piece of code to compare alternatives. A **microbenchmark** times a small piece of code in isolation; a **macrobenchmark** times a realistic whole program.

**Intuition.** A fair race: the same course, the same starting line, several runs, and a timer that measures the runners and not the starting gun. Layout questions are decided by the stopwatch, because the effect depends on the data size and on the machine.

**Purpose and significance.** Cache effects are not reliably predictable from source code alone: the model of Section 2.1 predicts line counts, not times (Program 3's timings showed almost no difference where the model predicted 8 times fewer lines). Only measurement says whether a change helps on the target machine and workload.

**Detailed explanation.** A trustworthy benchmark follows a discipline. (1) *Build as in production*: optimisation on (`-O2`); an unoptimised build measures nothing useful. (2) *Defeat dead-code elimination*: the compiler may delete work whose result is unused, so the result must be consumed (Program 5 uses an empty `asm volatile` with a memory clobber, the idea behind `benchmark::DoNotOptimize` in Google Benchmark). (3) *Warm up*: run once before timing to load pages and caches. (4) *Repeat and take the median* (or minimum), not a single run; report the spread. (5) *Use realistic sizes*: a working set that fits in L1 hides all memory effects, one in DRAM shows them; test several sizes (Program 3 at 3.2 MiB versus Program 5 at 128 MiB gave different gaps). (6) *Keep the workload identical*: same data and same results; verify with a checksum (the programs print equal checksums for both layouts). (7) *Exclude setup*: time only the operation, not allocation and initialisation. (8) *Control the environment*: no other load, fixed CPU frequency if possible, the same machine. (9) *Prefer a measured ratio over absolute times*. Program 5 measured, with `-O2` on this machine (medians of five runs; they will differ elsewhere): a $2048 \times 2048$ int matrix summed by rows in 0.67 ms and by columns in 25.5 to 26.2 ms (about 38 times slower); a one-million-step pointer walk in 1.7 ms sequentially and 24.3 ms in random order (14 times); and a one-field sum over 4 million particles in 7.2 to 7.5 ms (AoS) against 4.7 to 5.7 ms (SoA).

**Types and classifications.**

| Pitfall | Effect | Remedy |
|---|---|---|
| Unoptimised build | wrong ranking | benchmark with `-O2` or `-O3` |
| Result unused | work deleted, time near zero | consume the result (`DoNotOptimize`, volatile sink) |
| Single run | noise, one-off effects | repeat, median, spread |
| Cold start | page faults and cold caches counted | warm-up run |
| Tiny working set | everything in L1, no layout effect | realistic sizes, several sizes |
| Timing setup code | wrong totals | time only the measured region |
| Different work in variants | unfair | checksums must match |
| Noisy machine | large variance | idle machine, many repetitions |

| Tool | Use |
|---|---|
| `std::chrono::steady_clock` | monotonic wall-clock timing |
| Google Benchmark, Catch2 benchmarks *(supplementary)* | repetition and statistics handled for you |
| `perf stat`, `cachegrind` *(supplementary)* | counts cache misses, instructions, branches |

**Formulation.** Speed-up and per-item cost:
$$\text{speed-up} = \frac{t_{\text{baseline}}}{t_{\text{variant}}}, \qquad t_{\text{item}} = \frac{t}{N}, \qquad t_{\text{reported}} = \operatorname{median}(t_1, \dots, t_k) .$$
*Legend:* $t$ measured time of the whole operation, $N$ number of items processed, $t_1, \dots, t_k$ repeated measurements. *Meaning:* ratios compare layouts independent of the machine's speed; the per-item time exposes the cost of a memory access; the median resists outliers. *Reasoning:* the median ignores a few disturbed runs, a mean does not. *Assumptions:* identical work in both variants. *Use:* reporting layout results. *Example:* the pointer walk: $24.3\ \text{ms}/2^{20} \approx 23$ ns per step against $1.7\ \text{ms}/2^{20} \approx 1.6$ ns; speed-up of the sequential layout $\approx 14$.

**Short example.**

```text
warm up once; repeat 5 times; time only the loop;
sink the result so it cannot be removed; report the median
```

**Visual representation.**

```mermaid
flowchart TD
    A["Define workload and data size"] --> B["Build with -O2"]
    B --> C["Warm-up run"]
    C --> D["Repeat k times, time the region only"]
    D --> E["Check results are equal"]
    E --> F["Report median and ratio"]
    F --> G{"Gain on realistic sizes?"}
    G -->|"yes"| H["Adopt the layout"]
    G -->|"no"| I["Keep the simpler code"]
```

*Figure 9. A benchmarking procedure. The decision at the end is made on the measured ratio at realistic sizes, not on the predicted line counts.*

**Practical relevance.** Deciding whether SoA, padding or a flat container is worth its complexity, regression-testing performance in continuous integration, and communicating results in a way others can reproduce.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 What happens on a memory access

1. The core computes the address and looks in L1 (a few cycles). On a hit the data is returned.
2. On an L1 miss the request goes to L2, then L3, then the memory controller; each level that misses adds its latency.
3. The line (64 bytes) is returned and installed in the caches on the way back, evicting an older line if the set is full (a dirty line is written back).
4. Meanwhile an *out-of-order* core keeps executing instructions that do not depend on the pending load; independent loads overlap (**memory-level parallelism**). A dependent chain (pointer chasing) cannot overlap.
5. A **hardware prefetcher** watches the addresses; on a sequential or constant-stride pattern it starts loading the following lines before they are requested *(supplementary)*, which is why sequential access does far better than the model's miss counts alone predict, and why random access gains nothing.

### 3.2 Why the cache works: working sets

The **working set** of a code region is the set of lines it touches repeatedly. If it fits in a cache level, the region runs at that level's speed after the first pass; if it is larger, LRU replacement can evict each line just before reuse and every pass misses (Program 1: 64 KiB over a 32 KiB cache). The practical rules: keep the working set of the innermost loops below the L1 or L2 size, process data in blocks, and shrink the data (smaller types, fewer fields).

### 3.3 Row-major layout and loop order

C++ stores a two-dimensional array in **row-major** order: element $(i, j)$ of an $R \times W$ matrix of $e$-byte elements is at $\text{base} + (i W + j)\, e$. Consecutive $j$ are adjacent; consecutive $i$ are $W e$ bytes apart. Therefore the loop with $j$ innermost is sequential and the loop with $i$ innermost has stride $W e$ bytes. Exchanging the loops (**loop interchange**) is the cheapest locality optimisation, and legal whenever the iterations are independent.

### 3.4 Where size, alignment and layout interact

A struct larger than a line spans several lines; a small struct that is not a divisor of 64 straddles line boundaries (a 24-byte `Bad` object starts inside one line and may end in the next: the third object in a line, at byte 48, ends at byte 72). Sizing hot structs to 16, 32 or 64 bytes (or padding them) gives whole numbers of objects per line, so that no object is split. Splitting costs two line accesses and, in multi-threaded code, can make two threads share a line.

### 3.5 Data-oriented trade-offs

| Gain | Price |
|---|---|
| Fewer cache lines per pass | more arrays to keep in step |
| Vectorisable loops | item identity becomes an index |
| Smaller records | insertion and deletion touch several arrays |
| Predictable access | less encapsulation by default |

The rule of thumb: optimise the layout of the *few* data sets that dominate run time, as shown by a profile, and leave the rest in the clearest form.

### 3.6 Assumptions and boundary conditions

- Line size 64 bytes is typical of x86-64 and many ARM cores; some processors use 128 bytes. Use `std::hardware_destructive_interference_size` where available rather than hard-coding.
- The cache model (LRU, fixed geometry) predicts miss *counts*; it ignores prefetching, write-back, other cores and the TLB. Timings can differ from the model.
- Small data sets fit in L1 or L2, where layout hardly matters. The advice applies to data larger than the cache.
- Measurements here are from one machine and vary between machines and runs.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Cache geometry and address decomposition

**Statement.** For a cache of capacity $C$ bytes, line size $L$ and associativity $w$, the number of sets is $C/(L w)$, and an address $a$ maps to set $\lfloor a/L \rfloor \bmod \text{sets}$.

**Assumptions.** $C$, $L$, $w$ such that sets is a power of two.

**Derivation.**

1. The cache holds $C/L$ lines.
2. They are arranged in sets of $w$ lines each, so there are $C/(L w)$ sets.
3. A byte address $a$ belongs to line number $\lfloor a/L \rfloor$; byte $a \bmod L$ within it.
4. Consecutive line numbers are assigned to consecutive sets cyclically: set $= \text{line} \bmod \text{sets}$.
5. The remaining high bits, $\lfloor \text{line} / \text{sets} \rfloor$, form the tag.

**Interpretation.** Two addresses compete for the same set exactly when their line numbers are congruent modulo the number of sets, that is, when they are a multiple of $L \cdot \text{sets}$ bytes apart.

**Worked check.** $C = 32\,768$, $L = 64$, $w = 8$: sets $= 64$, offset 6 bits, index 6 bits. Two addresses $64 \cdot 64 = 4096$ bytes apart map to the same set; Program 1's stride experiment saw eight 4 KiB-apart lines fit and a ninth evict the oldest.

### 4.2 Average memory access time

**Statement.** $\mathrm{AMAT} = t_{\text{hit}} + r\, t_{\text{penalty}}$; with two levels, $\mathrm{AMAT} = t_1 + r_1 (t_2 + r_2\, t_{\text{mem}})$.

**Derivation.**

1. Every access pays the L1 hit time $t_1$ (to find out whether it hits).
2. With probability $r_1$ it misses and pays the time $t_2$ to look in L2.
3. With probability $r_2$ (the local L2 miss rate) it also misses there and pays memory time $t_{\text{mem}}$.
4. Expected time is the sum of these terms, by linearity of expectation.

**Interpretation.** A small miss rate multiplied by a large penalty dominates: going from 6.25 percent to 100 percent misses multiplies the access time by about ten.

**Worked check.** With the illustrative numbers $t_1 = 4$, penalty 100 cycles: stride 1 (6.25 percent): $4 + 0.0625 \cdot 100 = 10.25$ cycles; stride 16 (100 percent): $4 + 100 = 104$ cycles, a ratio of 10.1. Measured ratios are larger for random access (14 times in Program 5, where prefetching helps the sequential case) and smaller where other costs dominate.

### 4.3 Miss rate of a strided scan

**Statement.** A cold scan with stride $s$ elements of $e$ bytes over a large array has miss rate $m = \min(1, s e / L)$ per access.

**Derivation.**

1. Successive accesses are $s e$ bytes apart.
2. If $s e < L$, a line of $L$ bytes serves $L/(s e)$ consecutive accesses on average, so one in every $L/(s e)$ accesses misses: $m = s e / L$.
3. If $s e \ge L$ every access falls in a new line: $m = 1$.

**Interpretation.** Spatial locality is lost linearly as the stride grows and is gone entirely once the stride reaches a line.

**Worked check.** $e = 4$, $L = 64$: $s = 1, 2, 4, 8, 16$ give $1/16 = 6.25$, $12.5$, $25$, $50$, $100$ percent. Program 1 printed 1024, 2048, 4096, 8192, 16 384 misses for 16 384 accesses, exactly these.

### 4.4 Power-of-two strides and conflict misses

**Statement.** Column-wise traversal of a matrix with row length $W$ elements uses only $\text{sets}/\gcd(W e / L, \text{sets})$ distinct cache sets when $W e$ is a multiple of $L$, and thrashes if the column has more lines than $w$ times that number of sets.

**Assumptions.** Row stride in lines $r = W e / L$ an integer; column of $R$ rows.

**Derivation.**

1. Row $i$ of a given column starts at line $i \cdot r$ (relative to the column's first line), which maps to set $(i r) \bmod \text{sets}$.
2. The values $(i r) \bmod \text{sets}$, $i = 0, 1, \dots$, repeat with period $\text{sets}/\gcd(r, \text{sets})$, so only that many sets are used.
3. The cache can then retain at most $w \cdot \text{sets}/\gcd(r, \text{sets})$ lines of the column.
4. If the column has more rows than that capacity, each pass of the column evicts the lines before the next column (which reuses them) can use them: every access misses.

**Interpretation.** Powers of two are the worst strides: they map many rows to few sets.

**Worked check.** $R = 256$, $W = 256$, $e = 4$: row stride is $1024/64 = 16$ lines, $\gcd(16, 64) = 16$, so only $64/16 = 4$ sets are used and at most $8 \cdot 4 = 32$ lines are retained, far fewer than the 256 rows: Program 1 counted 65 536 misses in 65 536 accesses (100 percent). With $W = 257$ the row stride is $1028/64$ bytes, which spreads rows over nearly all 64 sets; the 256 lines of a column fit in the 512-line cache, the next column reuses them, and the misses fell to 4336 (6.6 percent). Padding the row length by one element cured the conflict.

### 4.5 Computing struct size and waste

**Statement.** For members placed in order, each at the next offset that is a multiple of its alignment, the struct size is the end offset rounded up to the largest alignment.

**Derivation (for `Bad`: `char a; double b; char c; int d;`).**

1. `a` (align 1) at offset 0; end offset 1.
2. `b` (align 8): next multiple of 8 at or after 1 is 8; end 16.
3. `c` (align 1) at 16; end 17.
4. `d` (align 4): next multiple of 4 at or after 17 is 20; end 24.
5. $a_{\max} = 8$: size $= \lceil 24/8 \rceil \cdot 8 = 24$. Members need $1 + 8 + 1 + 4 = 14$ bytes: padding 10 bytes (7 after `a`, 3 after `c`).
6. Reordered (`double b; int d; char a; char c;`): offsets 0, 8, 12, 13; end offset 14; size $\lceil 14/8 \rceil \cdot 8 = 16$; padding 2.

**Interpretation.** Descending alignment order places each member where no gap is needed, leaving only the tail padding.

**Worked check.** Program 2 printed offsets $a = 0, b = 8, c = 16, d = 20$ and size 24, and $b = 0, d = 8, a = 12, c = 13$ with size 16.

### 4.6 Line traffic of AoS and SoA

**Statement.** For $N$ items, record size $S$, field size $e$, and a loop using $k$ fields, the lines streamed are $N S/L$ for AoS and $k N e/L$ for SoA.

**Derivation.**

1. In AoS the used fields are interleaved with unused ones in every record; since $S \le L$ each line contains several whole records, so every line of the array contains some needed bytes and is loaded: total bytes streamed $N S$, lines $N S / L$.
2. In SoA the $k$ needed arrays are each contiguous with $N e$ bytes; the other arrays are never touched: lines $k \cdot N e / L$.
3. The ratio AoS/SoA is $S/(k e)$; SoA is better whenever $k e < S$.

**Interpretation.** The advantage is the ratio of the record size to the bytes actually used per record; it vanishes as the loop uses more fields.

**Worked check.** $N = 100\,000$, $S = 32$, $e = 4$, $L = 64$: AoS $100\,000 \cdot 32/64 = 50\,000$ lines for any $k$; SoA $k \cdot 6250$: $k = 1$ gives 6250 (ratio 8), $k = 6$ gives 37 500 (ratio 1.33), $k = 8$ gives 50 000 (ratio 1). Program 3's model printed exactly 50 000 and 6 250, and 50 000 and 37 500.

### 4.7 The cost model of false sharing

**Statement.** If two cores alternately write to one line, nearly every write requires a coherence transfer; if the variables lie on separate lines, each core transfers its line once.

**Derivation.**

1. A write requires the line in the *exclusive* (or modified) state in the writer's cache.
2. After core A writes, A holds the line modified and B's copy is invalid.
3. When B writes, it must request the line: the line moves A to B and A's copy becomes invalid.
4. If the writes alternate, each of the $2n$ writes causes a transfer: about $2n$ transfers, each costing tens to hundreds of cycles, against $n$ cheap L1 writes per core when the lines are separate.
5. Real cores do not strictly alternate, so each transfer serves a short burst of writes; the observed slowdown is a few times, not hundreds.

**Interpretation.** The slowdown is set by the ratio of transfer time to L1 write time and by how often ownership changes.

**Worked check.** Program 4: $n = 2 \cdot 10^7$ increments per thread; measured 61 to 96 ms shared against 20 to 44 ms separate: a factor of 2 to 4 (one run: 3.0 against 1.0 ns per increment). The padded structure costs $128 - 16 = 112$ extra bytes per pair.

### 4.8 Median and per-item cost in benchmarking

**Statement.** The median of $k$ repeated timings is robust to outliers (up to $\lfloor (k-1)/2 \rfloor$ arbitrarily wrong values), and per-item time $t/N$ puts different sizes on one scale.

**Derivation.**

1. Sort the $k$ timings; the median is the middle one (odd $k$).
2. Replacing fewer than half of the values with arbitrary numbers cannot move the middle value outside the range spanned by the uncorrupted ones, so a few disturbed runs (an interrupt, a page fault) do not affect it; a mean can be moved arbitrarily by one outlier.
3. Dividing by the number of processed items converts a total time to a cost per item, comparable across data sizes.

**Interpretation.** Use the median for the point estimate and report the spread (minimum and maximum) so readers see the noise.

**Worked check.** Program 5's pointer walk: $t_{\text{seq}} = 1.7$ ms and $t_{\text{rnd}} = 24.3$ ms for $2^{20} = 1\,048\,576$ steps: $1.6$ ns and $23$ ns per step, a ratio of 14. For the matrix: $2048^2 = 4\,194\,304$ elements; rows 0.67 ms is $0.16$ ns per element (vectorised), columns 25.5 ms is $6.1$ ns per element.



---

## 5. Executable Models (C++)

All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` without warnings, and the outputs shown (written to standard output) were captured from real runs. Programs 3 to 5 also print timings, to standard error, which are *not* shown below because they differ from run to run; the measured values are quoted in the text, as measurements from one machine compiled with `-O2`.

### 5.1 A cache simulator: locality in numbers

**Pseudocode.**

```text
Cache(32 KiB, line 64, ways 8) -> 64 sets, LRU inside each set
access(addr): line = addr / 64; set = line mod 64
    hit: move the line to the front of its set
    miss: count it, insert at front, evict the last if > 8 lines
run access patterns and print the miss counts
```

```cpp
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>

// A small set-associative cache model with LRU replacement.
struct Cache {
    int line, sets, ways;
    std::vector<std::vector<std::uint64_t>> tags;  // MRU first
    long accesses = 0, misses = 0;
    Cache(int size_bytes = 32768, int line_bytes = 64, int w = 8)
        : line(line_bytes),
          sets(size_bytes / line_bytes / w),
          ways(w),
          tags(sets) {}
    void access(std::uint64_t addr) {
        ++accesses;
        std::uint64_t ln = addr / line;
        auto& set = tags[ln % sets];
        for (std::size_t i = 0; i < set.size(); ++i)
            if (set[i] == ln) {
                set.erase(set.begin() + i);
                set.insert(set.begin(), ln);
                return;
            }
        ++misses;
        set.insert(set.begin(), ln);
        if ((int)set.size() > ways) set.pop_back();
    }
    void reset() {
        for (auto& s : tags) s.clear();
        accesses = misses = 0;
    }
};

void report(const std::string& name, const Cache& c) {
    std::cout << name << ": " << c.accesses << " accesses, "
              << c.misses << " misses ("
              << 100.0 * c.misses / c.accesses << "%)\n";
}

int main() {
    Cache c;  // 32 KiB, 64-byte lines, 8-way, LRU
    std::cout << "cache: " << c.sets << " sets x " << c.ways
              << " ways x " << c.line
              << " B = " << c.sets * c.ways * c.line << " B\n";

    // Spatial locality: stride in a 1 MiB array of 4-byte ints
    for (int stride : {1, 2, 4, 8, 16}) {
        c.reset();
        for (int i = 0; i < 16384; ++i)
            c.access(std::uint64_t(i) * stride * 4);
        report("stride " + std::to_string(stride) + " ints", c);
    }

    // Temporal locality: re-reading a small vs large working set
    for (int ints : {4096, 16384}) {  // 16 KiB and 64 KiB
        c.reset();
        for (int pass = 0; pass < 4; ++pass)
            for (int i = 0; i < ints; ++i)
                c.access(std::uint64_t(i) * 4);
        report("4 passes over " +
                   std::to_string(ints * 4 / 1024) + " KiB",
               c);
    }

    // Row-major versus column-major traversal of a 256 x W matrix
    for (int w : {256, 257}) {
        for (int colmajor = 0; colmajor < 2; ++colmajor) {
            c.reset();
            for (int a = 0; a < 256; ++a)
                for (int b = 0; b < 256; ++b) {
                    int r = colmajor ? b : a,
                        col = colmajor ? a : b;
                    c.access((std::uint64_t(r) * w + col) * 4);
                }
            report(std::string(colmajor ? "column" : "row") +
                       "-major, width " + std::to_string(w),
                   c);
        }
    }

    // Line utilisation: 4096 ints packed versus one per cache
    // line
    c.reset();
    for (int i = 0; i < 4096; ++i) c.access(std::uint64_t(i) * 4);
    report("array of 4096 ints", c);
    c.reset();
    for (int i = 0; i < 4096; ++i)
        c.access(std::uint64_t(i) * 64);
    report("4096 nodes, one per line", c);
}
```

*Output:*

```text
cache: 64 sets x 8 ways x 64 B = 32768 B
stride 1 ints: 16384 accesses, 1024 misses (6.25%)
stride 2 ints: 16384 accesses, 2048 misses (12.5%)
stride 4 ints: 16384 accesses, 4096 misses (25%)
stride 8 ints: 16384 accesses, 8192 misses (50%)
stride 16 ints: 16384 accesses, 16384 misses (100%)
4 passes over 16 KiB: 16384 accesses, 256 misses (1.5625%)
4 passes over 64 KiB: 65536 accesses, 4096 misses (6.25%)
row-major, width 256: 65536 accesses, 4096 misses (6.25%)
column-major, width 256: 65536 accesses, 65536 misses (100%)
row-major, width 257: 65536 accesses, 4112 misses (6.27441%)
column-major, width 257: 65536 accesses, 4336 misses (6.61621%)
array of 4096 ints: 4096 accesses, 256 misses (6.25%)
4096 nodes, one per line: 4096 accesses, 4096 misses (100%)
```

**Reading the output.** The stride experiment reproduces $m = \min(1, s e / L)$ exactly: 6.25, 12.5, 25, 50 and 100 percent. The working-set experiment shows temporal locality: a 16 KiB array is reread from the cache (256 misses in four passes), a 64 KiB array is not (4096). Column-major traversal with a power-of-two row length misses on every access (conflict misses), and a row length of 257 repairs it almost completely. The last pair shows line utilisation: the same 4096 reads cost 256 misses when packed and 4096 when each value sits in its own line.

**Complexity and edge cases.** Each access costs $O(w)$ for the set search (a vector of at most eight tags). The model ignores prefetching, the other levels and writes, so it predicts *miss counts*, not times. Edge cases: addresses are plain numbers (no memory is touched), the first access of every line is a compulsory miss, and an unaligned object that crosses a line would need two `access` calls.

### 5.2 Layout, alignment and padding

**Pseudocode.**

```text
for each struct: print sizeof, alignof and offsetof of its members
offset(member) = next multiple of alignof(member)
    at or after the end of the previous member
size(struct) = end offset rounded up to the largest alignment
check that alignas(64) objects start on 64-byte boundaries
```

```cpp
#include <cstddef>
#include <cstdint>
#include <iostream>
#include <vector>

struct Bad {  // members in an unlucky order
    char a;
    double b;
    char c;
    int d;
};
struct Good {  // same members, largest alignment first
    double b;
    int d;
    char a;
    char c;
};
struct alignas(64) Padded {
    int value;
};
struct Packed2 {
    char tag;
    short s;
};
struct Particle {
    float x, y, z;
    float vx, vy, vz;
    int id;
    char alive;
};

int main() {
    std::cout << "Bad:  size " << sizeof(Bad) << " align "
              << alignof(Bad) << " offsets a=" << offsetof(Bad, a)
              << " b=" << offsetof(Bad, b)
              << " c=" << offsetof(Bad, c)
              << " d=" << offsetof(Bad, d) << '\n';
    std::cout << "Good: size " << sizeof(Good) << " align "
              << alignof(Good)
              << " offsets b=" << offsetof(Good, b)
              << " d=" << offsetof(Good, d)
              << " a=" << offsetof(Good, a)
              << " c=" << offsetof(Good, c) << '\n';
    std::cout << "payload bytes in Bad/Good: "
              << sizeof(char) * 2 + sizeof(double) + sizeof(int)
              << '\n';
    std::cout << "Packed2: size " << sizeof(Packed2) << " align "
              << alignof(Packed2) << '\n';
    std::cout << "Particle: size " << sizeof(Particle)
              << " align " << alignof(Particle) << " (fields use "
              << 7 * 4 + 1 << " bytes)\n";
    std::cout << "Padded: size " << sizeof(Padded) << " align "
              << alignof(Padded) << '\n';

    Padded p[3];
    bool all64 = true;
    for (auto& q : p)
        all64 &= (reinterpret_cast<std::uintptr_t>(&q) % 64 == 0);
    std::cout
        << "array of Padded: each starts on a 64-byte boundary: "
        << all64 << '\n';

    std::vector<Bad> vb(1000);
    std::vector<Good> vg(1000);
    std::cout << "1000 Bad = " << vb.size() * sizeof(Bad)
              << " bytes, 1000 Good = "
              << vg.size() * sizeof(Good) << " bytes\n";
    std::cout << "Bad per 64-byte line: " << 64 / sizeof(Bad)
              << ", Good per line: " << 64 / sizeof(Good) << '\n';

    std::cout << "alignof: char " << alignof(char) << ", int "
              << alignof(int) << ", double " << alignof(double)
              << ", void* " << alignof(void*) << ", max_align_t "
              << alignof(std::max_align_t) << '\n';
}
```

*Output:*

```text
Bad:  size 24 align 8 offsets a=0 b=8 c=16 d=20
Good: size 16 align 8 offsets b=0 d=8 a=12 c=13
payload bytes in Bad/Good: 14
Packed2: size 4 align 2
Particle: size 32 align 4 (fields use 29 bytes)
Padded: size 64 align 64
array of Padded: each starts on a 64-byte boundary: 1
1000 Bad = 24000 bytes, 1000 Good = 16000 bytes
Bad per 64-byte line: 2, Good per line: 4
alignof: char 1, int 4, double 8, void* 8, max_align_t 16
```

**Reading the output.** `Bad` and `Good` hold the same 14 bytes of data and differ only in member order: 24 and 16 bytes, so 2 against 4 objects per cache line. `Particle` wastes 3 of its 32 bytes. `alignas(64)` raised both the size and the alignment of `Padded` to 64, and each array element begins on a line boundary.

**Complexity and edge cases.** All results are compile-time constants (`sizeof`, `alignof`, `offsetof`); there is no run-time cost. Edge cases: `offsetof` is defined for standard-layout types only, the results are platform-specific (x86-64 here; a 32-bit target gives other sizes), and the order of members, not the compiler, determines the padding.

### 5.3 AoS versus SoA

**Pseudocode.**

```text
AoS: vector of 32-byte records     SoA: eight vectors of float
op1: sum one field over N items
op2: x += vx * dt (and y, z) over N items
model: count the cache lines each layout touches per pass
check that both layouts give equal checksums
```

```cpp
#include <chrono>
#include <cstdint>
#include <iostream>
#include <vector>

// A small set-associative cache model with LRU replacement.
struct Cache {
    int line, sets, ways;
    std::vector<std::vector<std::uint64_t>> tags;  // MRU first
    long accesses = 0, misses = 0;
    Cache(int size_bytes = 32768, int line_bytes = 64, int w = 8)
        : line(line_bytes),
          sets(size_bytes / line_bytes / w),
          ways(w),
          tags(sets) {}
    void access(std::uint64_t addr) {
        ++accesses;
        std::uint64_t ln = addr / line;
        auto& set = tags[ln % sets];
        for (std::size_t i = 0; i < set.size(); ++i)
            if (set[i] == ln) {
                set.erase(set.begin() + i);
                set.insert(set.begin(), ln);
                return;
            }
        ++misses;
        set.insert(set.begin(), ln);
        if ((int)set.size() > ways) set.pop_back();
    }
    void reset() {
        for (auto& s : tags) s.clear();
        accesses = misses = 0;
    }
};

const int N = 100000;

struct ParticleAoS {  // 8 floats = 32 bytes
    float x, y, z, vx, vy, vz, mass, charge;
};
struct ParticlesSoA {
    std::vector<float> x, y, z, vx, vy, vz, mass, charge;
};

template <class F>
double ms(F f) {
    auto t0 = std::chrono::steady_clock::now();
    f();
    auto t1 = std::chrono::steady_clock::now();
    return std::chrono::duration<double, std::milli>(t1 - t0)
        .count();
}

int main() {
    std::vector<ParticleAoS> a(N);
    ParticlesSoA s;
    for (auto* v : {&s.x, &s.y, &s.z, &s.vx, &s.vy, &s.vz,
                    &s.mass, &s.charge})
        v->assign(N, 0.0f);
    for (int i = 0; i < N; ++i) {
        float v = float(i % 100) * 0.5f;
        a[i] = {v, v, v, 1, 1, 1, 2, 3};
        s.x[i] = s.y[i] = s.z[i] = v;
        s.vx[i] = s.vy[i] = s.vz[i] = 1;
        s.mass[i] = 2;
        s.charge[i] = 3;
    }
    std::cout << "sizeof(ParticleAoS) = " << sizeof(ParticleAoS)
              << " bytes, N = " << N << '\n';

    // Operation 1: read one field (x) of every particle
    double sa = 0, ss = 0;
    double t_a1 = ms([&] {
        for (int rep = 0; rep < 50; ++rep)
            for (auto& p : a) sa += p.x;
    });
    double t_s1 = ms([&] {
        for (int rep = 0; rep < 50; ++rep)
            for (float v : s.x) ss += v;
    });
    std::cout << "sum x: AoS " << sa << ", SoA " << ss << '\n';

    // Operation 2: update positions from velocities (6 fields)
    double t_a2 = ms([&] {
        for (int rep = 0; rep < 50; ++rep)
            for (auto& p : a) {
                p.x += p.vx * 0.01f;
                p.y += p.vy * 0.01f;
                p.z += p.vz * 0.01f;
            }
    });
    double t_s2 = ms([&] {
        for (int rep = 0; rep < 50; ++rep)
            for (int i = 0; i < N; ++i) {
                s.x[i] += s.vx[i] * 0.01f;
                s.y[i] += s.vy[i] * 0.01f;
                s.z[i] += s.vz[i] * 0.01f;
            }
    });
    double ca = 0, cs = 0;
    for (auto& p : a) ca += p.x + p.y + p.z;
    for (int i = 0; i < N; ++i) cs += s.x[i] + s.y[i] + s.z[i];
    std::cout << "positions checksum: AoS " << ca << ", SoA "
              << cs << '\n';

    // Cache-line traffic from the model (one pass each)
    Cache c(32768, 64, 8);
    for (int i = 0; i < N; ++i)
        c.access(std::uint64_t(i) * sizeof(ParticleAoS));
    long m_a1 = c.misses;
    c.reset();
    for (int i = 0; i < N; ++i) c.access(std::uint64_t(i) * 4);
    long m_s1 = c.misses;
    std::cout << "op1 (one field) line misses: AoS " << m_a1
              << ", SoA " << m_s1 << '\n';

    c.reset();
    for (int i = 0; i < N; ++i)
        for (int f : {0, 1, 2, 3, 4, 5})
            c.access(std::uint64_t(i) * sizeof(ParticleAoS) +
                     4 * f);
    long m_a2 = c.misses;
    c.reset();
    for (int i = 0; i < N; ++i)
        for (int f = 0; f < 6; ++f)
            c.access(std::uint64_t(f) * N * 4 +
                     std::uint64_t(i) * 4);
    long m_s2 = c.misses;
    std::cout << "op2 (six fields) line misses: AoS " << m_a2
              << ", SoA " << m_s2 << '\n';

    std::cerr << "timings ms: op1 AoS " << t_a1 << " SoA " << t_s1
              << " | op2 AoS " << t_a2 << " SoA " << t_s2 << '\n';
}
```

*Output:*

```text
sizeof(ParticleAoS) = 32 bytes, N = 100000
sum x: AoS 1.2375e+08, SoA 1.2375e+08
positions checksum: AoS 7.57499e+06, SoA 7.57499e+06
op1 (one field) line misses: AoS 50000, SoA 6250
op2 (six fields) line misses: AoS 50000, SoA 37500
```

**Reading the output.** The checksums agree, so both layouts compute the same thing. The line model gives the potential: one field, 8 times fewer lines for SoA (6 250 against 50 000); six fields, 1.33 times fewer (37 500 against 50 000). The measured timings (not shown) for this small data set were almost equal, for example op1 11.0 ms (AoS) against 10.5 ms (SoA) for 50 passes with `-O2`: the 3.2 MiB array is in the L2 cache and the floating-point sum is limited by its dependent additions, not by memory. Layout wins appear when memory is the bottleneck (Program 5).

**Complexity and edge cases.** Each pass is $O(N)$ either way; the layouts differ in bytes moved. Edge cases: $N$ not a multiple of the line capacity (a partial last line), padding inside the record, and the fact that adding a field to the AoS record increases the size and the traffic of every loop, while adding an SoA array affects only the loops that use it.

### 5.4 False sharing

**Pseudocode.**

```text
Shared: two counters 8 bytes apart (same 64-byte line)
Separate: each counter alignas(64) (different lines)
thread 1 increments a 20 million times; thread 2 increments b
print the distance between the counters and the final values
```

```cpp
#include <chrono>
#include <cstdint>
#include <iostream>
#include <thread>

// Two counters in the same cache line versus separate lines.
struct Shared {
    volatile long a = 0;
    volatile long b = 0;
};
struct Separate {
    alignas(64) volatile long a = 0;
    alignas(64) volatile long b = 0;
};

template <class T>
double run(T& t, long iters) {
    auto t0 = std::chrono::steady_clock::now();
    std::thread x([&] {
        for (long i = 0; i < iters; ++i) t.a = t.a + 1;
    });
    std::thread y([&] {
        for (long i = 0; i < iters; ++i) t.b = t.b + 1;
    });
    x.join();
    y.join();
    auto t1 = std::chrono::steady_clock::now();
    return std::chrono::duration<double, std::milli>(t1 - t0)
        .count();
}

template <class T>
void describe(const char* name, T& t) {
    auto pa = reinterpret_cast<std::uintptr_t>(&t.a);
    auto pb = reinterpret_cast<std::uintptr_t>(&t.b);
    std::cout << name << ": sizeof " << sizeof(T) << ", distance "
              << (pb - pa) << " bytes, same 64-byte line: "
              << (pa / 64 == pb / 64) << '\n';
}

int main() {
    const long iters = 20000000;
    Shared s;
    Separate p;
    describe("Shared  ", s);
    describe("Separate", p);
    double t_s = run(s, iters);
    double t_p = run(p, iters);
    std::cout << "Shared counts:   " << s.a << " " << s.b << '\n';
    std::cout << "Separate counts: " << p.a << " " << p.b << '\n';
    std::cerr << "timings ms: shared " << t_s << ", separate "
              << t_p << '\n';
}
```

*Output:*

```text
Shared  : sizeof 16, distance 8 bytes, same 64-byte line: 1
Separate: sizeof 128, distance 64 bytes, same 64-byte line: 0
Shared counts:   20000000 20000000
Separate counts: 20000000 20000000
```

**Reading the output.** The layout report shows the two counters 8 bytes apart in one line for `Shared`, and 64 bytes apart in different lines for `Separate` (whose size is 128). The results are identical. The timings (not shown, repeated runs on this two-core machine) were 61 to 96 ms for `Shared` and 20 to 44 ms for `Separate`: the same work, two to four times slower, because the cores took turns owning the line.

**Complexity and edge cases.** Both versions perform $2 \cdot 20 \cdot 10^6$ increments; only the memory behaviour differs. Each thread writes only its own counter, so there is no data race (the `volatile` keeps the loop from being optimised into one addition; it does *not* make the counters thread-safe, which is irrelevant here because they are not shared). Edge cases: on a single-core machine there is no false sharing; the line size is assumed to be 64 bytes; and the result depends on the scheduler placing the threads on different cores.

### 5.5 A benchmark harness and three layout experiments

**Pseudocode.**

```text
median_ms(f): run f once (warm-up); time it 5 times; return median
keep(x): empty asm volatile with a memory clobber (no dead code)
matrix: sum by rows, then by columns (2048 x 2048 ints)
chase: follow 2^20 next-indices in sequential order, then random
fields: sum x over 2^22 particles, AoS then SoA
```

```cpp
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <iostream>
#include <numeric>
#include <random>
#include <vector>

// Median of several timed repetitions, after one warm-up run.
template <class F>
double median_ms(F f, int reps = 5) {
    f();  // warm-up: page faults, caches, branch predictors
    std::vector<double> t;
    for (int i = 0; i < reps; ++i) {
        auto t0 = std::chrono::steady_clock::now();
        f();
        auto t1 = std::chrono::steady_clock::now();
        t.push_back(
            std::chrono::duration<double, std::milli>(t1 - t0)
                .count());
    }
    std::sort(t.begin(), t.end());
    return t[t.size() / 2];
}

// Prevent the compiler from deleting the measured work.
template <class T>
void keep(T& v) {
    asm volatile("" : "+m"(v) : : "memory");
}

struct P {
    float x, y, z, vx, vy, vz, mass, charge;
};

int main() {
    const int R = 2048;  // R x R ints = 16 MiB
    std::vector<int> m(R * R);
    std::iota(m.begin(), m.end(), 0);
    long row = 0, col = 0;
    double t_row = median_ms([&] {
        long s = 0;
        for (int i = 0; i < R; ++i)
            for (int j = 0; j < R; ++j) s += m[i * R + j];
        row = s;
        keep(row);
    });
    double t_col = median_ms([&] {
        long s = 0;
        for (int j = 0; j < R; ++j)
            for (int i = 0; i < R; ++i) s += m[i * R + j];
        col = s;
        keep(col);
    });
    std::cout << "matrix sums equal: " << (row == col) << " ("
              << row << ")\n";

    // Pointer chasing: the same 1M-node cycle laid out two ways.
    const int N = 1 << 20;
    std::vector<int> seq_next(N), rnd_next(N);
    for (int i = 0; i < N; ++i) seq_next[i] = (i + 1) % N;
    std::vector<int> perm(N);
    std::iota(perm.begin(), perm.end(), 0);
    std::mt19937 g(42);
    std::shuffle(perm.begin(), perm.end(), g);
    for (int i = 0; i < N; ++i)
        rnd_next[perm[i]] = perm[(i + 1) % N];
    auto chase = [&](const std::vector<int>& nx) {
        int cur = 0;
        for (int i = 0; i < N; ++i) cur = nx[cur];
        return cur;
    };
    int end_seq = 0, end_rnd = 0;
    double t_seq = median_ms([&] {
        end_seq = chase(seq_next);
        keep(end_seq);
    });
    double t_rnd = median_ms([&] {
        end_rnd = chase(rnd_next);
        keep(end_rnd);
    });
    std::cout << "chase: " << N
              << " steps each; both end at node 0: "
              << (end_seq == 0 && end_rnd == 0) << '\n';

    // AoS versus SoA, summing one field over 4M particles
    const int M = 1 << 22;
    std::vector<P> aos(M);
    std::vector<float> xs(M);
    for (int i = 0; i < M; ++i) aos[i].x = xs[i] = float(i % 7);
    double sa = 0, ss = 0;
    double t_aos = median_ms([&] {
        double s = 0;
        for (auto& p : aos) s += p.x;
        sa = s;
        keep(sa);
    });
    double t_soa = median_ms([&] {
        double s = 0;
        for (float v : xs) s += v;
        ss = s;
        keep(ss);
    });
    std::cout << "field sums equal: " << (sa == ss) << " (" << sa
              << ")\n";

    std::cerr << "ms: matrix row " << t_row << " col " << t_col
              << " | chase seq " << t_seq << " rnd " << t_rnd
              << " | field AoS " << t_aos << " SoA " << t_soa
              << '\n';
}
```

*Output:*

```text
matrix sums equal: 1 (8796090925056)
chase: 1048576 steps each; both end at node 0: 1
field sums equal: 1 (1.25829e+07)
```

**Reading the output.** The printed lines are the sanity checks: both orders of the matrix sum agree, both walks of the cycle end at node 0, and both field sums agree. The measurements (medians of five runs, `-O2`, this machine, repeated twice): matrix rows 0.67 ms, columns 25.5 to 26.0 ms (about 38 times); pointer walk 1.7 ms sequential, 24.3 ms random (14 times, about 1.6 ns against 23 ns per step); one-field sum 7.2 to 7.5 ms (AoS) against 4.7 to 5.7 ms (SoA).

**Complexity and edge cases.** The matrix sums and the walks do the same number of operations in both variants ($4.2 \cdot 10^6$ and $2^{20}$); only their memory order differs. Edge cases: without `-O2` the compiler does not vectorise the row loop and the gaps shrink; a result that is not consumed may be deleted by the compiler (hence `keep`); and the numbers depend on the machine and on the other load on it.

## 6. Worked Examples and Problem Solving

### Worked Example 1: Decomposing an address

**Problem.** Find the offset, set index and tag of an address in a given cache, and find another address that competes for the same set.

**Given.** Cache of 32 KiB, 8-way, 64-byte lines; address $a = \texttt{0x1A2C4} = 107\,204$.

**Required.** Offset, line number, set, tag, and a second address in the same set with a different tag.

**Concept.** Section 4.1: sets $= C/(L w)$; offset $= a \bmod L$; index $= \lfloor a/L \rfloor \bmod \text{sets}$; tag $= \lfloor a/(L \cdot \text{sets}) \rfloor$.

**Approach.** Compute the number of sets, then divide.

**Solution.** Sets $= 32\,768/(64 \cdot 8) = 64$. Line number $= \lfloor 107\,204/64 \rfloor = 1675$ (since $64 \cdot 1675 = 107\,200$), so the offset is $107\,204 - 107\,200 = 4$. Index $= 1675 \bmod 64 = 1675 - 26 \cdot 64 = 1675 - 1664 = 11$. Tag $= \lfloor 1675/64 \rfloor = 26$. Addresses in the same set differ by a multiple of $64 \cdot 64 = 4096$ bytes: $107\,204 + 4096 = 111\,300$ has line $1739$, index $1739 \bmod 64 = 11$, tag 27.

**Answer.** Offset 4, set 11, tag 26; the address $111\,300$ is in the same set with tag 27.

**Interpretation.** Up to eight lines with different tags can live in set 11 at the same time; a ninth address of the form $107\,204 + 4096 k$ evicts the least recently used of them, which is the mechanism of the conflict misses in Section 4.4.

### Worked Example 2: Predicting misses of a strided loop

**Problem.** Predict the cache misses of reading 10 000 doubles with three strides.

**Given.** `double` $= 8$ bytes; line 64 bytes; cold cache; array much larger than the cache; 10 000 reads at stride $s = 1$, $3$ and $8$ elements.

**Required.** The number of misses for each stride.

**Concept.** $m(s) = \min(1, s e / L)$ (Section 4.3).

**Approach.** Compute $s e$ for each stride and apply the formula.

**Solution.** $s = 1$: $s e = 8$ bytes, $m = 8/64 = 1/8$, so $10\,000/8 = 1250$ misses. $s = 3$: $s e = 24$, $m = 24/64 = 3/8$, so $3750$ misses. $s = 8$: $s e = 64 \ge L$, $m = 1$, so $10\,000$ misses.

**Answer.** 1250, 3750 and 10 000 misses.

**Interpretation.** Reading every 8th double touches one-eighth of the data but loads every line: the same number of lines as reading the whole array would have, with the useful bytes per line down from 64 to 8 (efficiency 12.5 percent).

### Worked Example 3: Reordering a struct

**Problem.** Compute `sizeof` of a struct by hand and reduce it by reordering.

**Given.** `struct S { char a; short b; double c; char d; float e; };` with alignments 1, 2, 8, 1, 4 on x86-64.

**Required.** Offsets, `sizeof(S)`, the padding, and a better order.

**Concept.** Section 4.5: each member at the next multiple of its alignment; size rounded up to the largest alignment.

**Approach.** Place the members one by one.

**Solution.** `a` at 0 (end 1). `b` (align 2): next multiple of 2 at or after 1 is 2 (end 4). `c` (align 8): next multiple of 8 at or after 4 is 8 (end 16). `d` at 16 (end 17). `e` (align 4): next multiple of 4 at or after 17 is 20 (end 24). Size: $\lceil 24/8 \rceil \cdot 8 = 24$. The members need $1 + 2 + 8 + 1 + 4 = 16$ bytes, so the padding is 8 bytes. Reordered by decreasing alignment, `double c; float e; short b; char a; char d;`: offsets 0, 8, 12, 14, 15, end 16, size 16, padding 0.

**Answer.** 24 bytes with 8 bytes of padding; reordered, 16 bytes with none.

**Interpretation.** One million objects take 24 MB against 16 MB, a third less memory to stream, and a 64-byte line holds 4 objects instead of 2, with no object straddling a line boundary.

### Worked Example 4: Choosing AoS or SoA from the field usage

**Problem.** Estimate the memory traffic of three loops over a particle array in each layout.

**Given.** $N = 10^6$ particles of 8 floats (32 bytes, $e = 4$); cold cache; $L = 64$. Loop A reads 1 field; loop B reads 3 fields; loop C reads all 8.

**Required.** Cache lines loaded in AoS and SoA for each loop, and the preferred layout.

**Concept.** AoS: $N S/L$; SoA: $k N e/L$ (Section 4.6).

**Approach.** Evaluate both formulas.

**Solution.** AoS for every loop: $10^6 \cdot 32/64 = 500\,000$ lines (32 MB). SoA: $N e / L = 62\,500$ lines per field. Loop A ($k = 1$): $62\,500$ lines (4 MB). Loop B ($k = 3$): $187\,500$ lines (12 MB). Loop C ($k = 8$): $500\,000$ lines (32 MB).

**Answer.** Loop A: SoA moves 8 times fewer lines. Loop B: 2.7 times fewer. Loop C: equal.

**Interpretation.** SoA is better whenever $k e < S$, here $k < 8$. If the three loops run equally often, SoA wins overall; a program that mostly touches whole records at random would prefer AoS.

### Worked Example 5: Cost of false sharing for four workers

**Problem.** Estimate the effect of padding per-thread counters.

**Given.** Four threads each increment their own `long` counter $5 \cdot 10^7$ times in parallel on four cores. Assume the per-increment costs measured in Program 4 for two threads sharing a line and not sharing: 3.0 ns and 1.0 ns.

**Required.** The approximate run times and the memory of each layout.

**Concept.** Section 4.7: writes to a shared line force ownership transfers.

**Approach.** Threads run in parallel, so the wall time is that of one thread: $n \cdot t_{\text{inc}}$.

**Solution.** Unpadded: the four counters occupy $4 \cdot 8 = 32$ bytes, in one line (if the array is line-aligned); time $\approx 5 \cdot 10^7 \cdot 3.0$ ns $= 0.15$ s, and more with four contending cores than with two. Padded with `alignas(64)`: each counter has its own line, memory $4 \cdot 64 = 256$ bytes, time $\approx 5 \cdot 10^7 \cdot 1.0$ ns $= 0.05$ s.

**Answer.** About 0.15 s against 0.05 s (a factor of 3 or more for the shared layout); 32 against 256 bytes.

**Interpretation.** The 224 extra bytes are irrelevant next to the three-fold slowdown. The estimate is conservative: with more cores contending, the shared-line cost grows.

---

## 7. Comparative Analysis

### 7.1 Data layouts for records

| Aspect | AoS | SoA | Hot/cold AoS | AoSoA *(supplementary)* |
|---|---|---|---|---|
| Memory order | whole records | one array per field | small hot records; cold data elsewhere | blocks of items in SoA |
| Loop over 1 or 2 fields | loads all fields | loads only those | loads hot part only | loads those fields per block |
| Loop over all fields | optimal | equal | equal | equal |
| Random access to one item | 1 or 2 lines | one line per field | 1 line for the hot part | 1 line per field in a block |
| Add or remove an item | one place | every array | two places | per block |
| SIMD friendliness | poor | good | poor | good |
| Code readability | natural | needs index or proxy | moderate | complex |

### 7.2 Containers and their cache behaviour

| Container | Memory layout | Traversal | Typical cache behaviour |
|---|---|---|---|
| `std::vector` | one contiguous block | sequential | excellent; prefetcher helps |
| `std::deque` | blocks of contiguous items | mostly sequential | good |
| `std::list` | one allocation per node | pointer chasing | poor; 2 pointers overhead per item |
| `std::map`, `std::set` | node per item | tree descent | poor to moderate: $O(\log n)$ hops |
| `std::unordered_map` | bucket array plus nodes | bucket then node | two or more misses per lookup |
| Sorted `vector` + `lower_bound` | one block | binary search | few misses, small constant |
| Open-addressing table *(supplementary)* | one block | probe sequence | usually one or two misses |

The ranking by Big-O ($O(1)$ hash, $O(\log n)$ tree or binary search) can invert in practice for small and medium $n$: constants set by cache misses dominate. Measure with the real data.

### 7.3 Locality patterns

| Pattern | Spatial | Temporal | Example | Typical cost |
|---|---|---|---|---|
| Sequential scan | excellent | none (single pass) | sum of an array | memory bandwidth bound |
| Strided scan | falls with stride | none | column of a matrix | near one miss per access when stride $\ge L$ |
| Blocked reuse | good | good | tiled computation | mostly cache hits |
| Random access, small set | none | good if it fits | lookup in a small table | hits |
| Random access, large set | none | none | big hash table, linked structure | memory latency per access |

### 7.4 Ways of evaluating a layout

| Method | Measures | Strength | Weakness |
|---|---|---|---|
| Reasoning with $m(s)$, line counts | predicted traffic | fast, machine-independent | ignores prefetch and bottlenecks |
| Cache simulator (Program 1) | exact counts for an ideal cache | reproducible | not real hardware |
| Wall-clock microbenchmark | time of an isolated loop | real machine | may not reflect the full program |
| Hardware counters (`perf stat`) *(supplementary)* | real misses, instructions | explains why | needs tooling and privileges |
| Macrobenchmark / profiler | time in the real program | realistic | noisy, slower to run |

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: a column store for analytics

An analytics query computes the average of one numeric column in a table of 100 million rows with 40 columns. In a row store (AoS) every row is contiguous, so scanning one column loads all 40 columns' bytes; in a column store (SoA) the column is a contiguous array and only that array is read, with a traffic reduction roughly equal to the ratio of the row size to the column size (Section 4.6). Columns of one type also compress well and allow SIMD aggregation. The price shows when a transaction needs a whole row (it must gather 40 arrays) or inserts a row (40 appends), which is why operational databases usually keep row stores and analytical ones column stores, and why some systems keep both.

### 8.2 Case study: graph traversal with flat arrays

A graph algorithm (topic 9) over a network of $10^7$ edges stores adjacency as a `vector<list<int>>` or with a heap-allocated node per edge. Each neighbour step is a pointer hop, typically a cache miss. The **compressed sparse row** (CSR) layout stores all neighbour indices in one `vector<int>` and an `offsets` array where the neighbours of vertex $u$ lie between `offsets[u]` and `offsets[u+1]`. Traversing the neighbours of a vertex becomes a sequential scan; links are 4 bytes instead of 16 or more. The graph is built once and read many times, which suits the layout; a graph that changes often needs a different structure. This is a data-oriented design applied to a pointer structure: *indices into arrays instead of pointers between nodes*.

### 8.3 Case study: a single-producer, single-consumer queue

A lock-free ring buffer passes messages from one thread to another. The producer writes the `head` index and the consumer writes the `tail` index. If both indices are members of one object, they share a cache line and every message bounces the line between the two cores (false sharing, Section 2.7) even though each index has a single writer. Declaring each index with `alignas(64)` (and keeping the buffer storage on its own lines) removes the bouncing; implementations also *cache* the other side's index in a local variable and re-read it only when the queue looks full or empty, cutting true sharing as well. This is a standard example of a correct concurrent algorithm whose speed is decided by layout.

### 8.4 Case study: a symbol table with flat storage

A compiler looks up identifiers in a hash table millions of times. With `std::unordered_map` (separate chaining) each lookup reads the bucket array and then follows a pointer to a node, often two cache misses; strings stored as separate allocations add a third. A table with *open addressing* *(supplementary)* stores keys and values in one contiguous array and probes neighbouring slots, usually one or two misses, with the hash of each key stored alongside to avoid string comparisons. Interning identifiers (mapping each name once to a small integer id) turns later comparisons into integer comparisons. The asymptotic costs are the same, and the measured difference is a small constant factor, which in a tight loop is the difference that matters.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Trusting Big-O alone. Two algorithms with the same operation count can differ by an order of magnitude because of memory behaviour (Program 5: identical work, 14 times apart for a pointer walk, 38 times for a matrix sum), and an $O(\log n)$ structure can beat an $O(1)$ one at moderate $n$. Complexity is the first filter, not the last word.

> **Watch Out:** Choosing `std::list` because "insertion is $O(1)$". Finding the position is $O(n)$ with a cache miss at every node, each node is a separate allocation with two pointers of overhead, and for moderate sizes `std::vector` is usually faster even for insertion in the middle. Use a list only when stable addresses or $O(1)$ splicing are really required.

> **Watch Out:** Traversing a matrix against its layout, or using power-of-two row lengths without thought. C++ is row-major: the inner loop should run over the last index. A stride of 1024 bytes maps 256 rows to only 4 cache sets (Program 1: 100 percent misses), and one extra element of padding removed the conflict.

> **Watch Out:** Believing SoA is always faster, or changing layout without a profile. SoA wins only when a loop uses fewer fields than the record has ($k e < S$) and memory is the bottleneck; with all fields used, or random access to whole items, AoS is as good or better, and for small data sets in the cache nothing changes (Program 3: no timing difference at 3.2 MiB). Optimise what a profile shows to be hot.

> **Watch Out:** Assuming `sizeof(struct)` is the sum of its members, or that the compiler will reorder members. It will not (declaration order is the layout); padding is inserted to satisfy alignment (`Bad` is 24 bytes for 14 bytes of data). Order members by decreasing alignment, check with `static_assert(sizeof(T) == ...)`, and avoid `#pragma pack` on hot data, as misaligned access is slower and may fault on some processors.

> **Watch Out:** Thinking that "no shared variables" means "no sharing". Variables written by different threads that sit in one cache line are falsely shared and slow each other down (Program 4: 2 to 4 times). `volatile` does not make code thread-safe and does not prevent the problem; the cure is separate lines (`alignas(64)`, padding, or thread-local accumulation). Do not hard-code 64 where `std::hardware_destructive_interference_size` is available, and do not pad read-only data.

> **Watch Out:** Benchmarking badly: an unoptimised build, a result that is never used (the compiler may remove the loop), a single run, a working set that fits in L1, or timing the setup. Such a benchmark produces numbers that are precise and wrong. Use `-O2`, consume the result, warm up, repeat and take the median, test realistic sizes, and check that the variants compute equal results.

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Definition and concept).** What is a cache line, and what are compulsory, capacity and conflict misses? How does a set-associative cache differ from a direct-mapped one?

**Solution.** A cache line is the fixed-size block (64 bytes on x86-64) in which memory is copied into the cache; a miss on one byte loads the whole line. A *compulsory* miss is the first access to a line, a *capacity* miss happens because the working set is larger than the cache (the line was evicted before reuse), and a *conflict* miss happens because too many lines map to the same set although the cache as a whole has room (Program 1: column traversal with a 1024-byte row stride). In a direct-mapped cache a line can be stored in exactly one place, so two lines that map to the same slot evict each other constantly; in a $w$-way set-associative cache a line may use any of the $w$ slots of its set, which removes most conflict misses at the price of comparing $w$ tags per lookup. A fully associative cache is the limiting case with one set.

**Question 2 (Analysis).** A program sums a $2048 \times 2048$ `int` matrix stored row-major, with the loop over `j` (columns) outside and the loop over `i` (rows) inside. Explain why it is slow and give two repairs.

**Solution.** The element $(i, j)$ is at $i \cdot 2048 + j$, so the inner loop over `i` has a stride of $2048 \cdot 4 = 8192$ bytes: every access is in a different cache line (stride $\ge 64$ bytes: miss rate $m = 1$) and 8192 is a multiple of the set-mapping period, so the rows also compete for the same few sets (conflict misses, Section 4.4). Only 4 of the 64 bytes of each loaded line are used (efficiency 6.25 percent). Program 5 measured this order at about 26 ms against 0.67 ms for the row order. Repair 1: **loop interchange**: put `j` in the inner loop, which makes the access sequential (stride 4 bytes, one miss per 16 elements) and lets the compiler vectorise. Repair 2, when the order cannot change: pad the row length (for example 2049 columns) so that successive rows map to different sets and the conflict misses disappear, as the row length 257 did in Program 1; this does not repair the poor line utilisation, only the conflicts.

**Question 3 (Pointer chasing).** Why is summing a `std::vector<int>` of $10^6$ elements typically much faster than summing a `std::list<int>` of the same values, although both are $O(n)$?

**Solution.** The vector is one contiguous block: 16 ints per cache line, so one miss serves 16 elements, and the hardware prefetcher recognises the sequential pattern and loads lines ahead; the loads are independent and overlap. The list stores each element in a separate node of at least 24 bytes (value, padding and two pointers for `std::list`), so the same data occupies several times more memory (more lines to load), the next node's address is known only after the current node has been loaded (a dependent chain: no overlap), and if the nodes are scattered every step is a cache miss. Program 5's walk over one million linked elements took 1.7 ms when the order matched memory and 24.3 ms when it did not (about 1.6 ns against 23 ns per step), and a freshly built list is usually at the fast end while a list that has been through many insertions and deletions is at the slow end.

**Question 4 (Layout).** Compute `sizeof` and the offsets for `struct T { int a; char b; int c; char d; };` on x86-64, and find an order with the smallest size.

**Solution.** `a` (align 4) at 0, end 4. `b` at 4, end 5. `c` (align 4): next multiple of 4 at or after 5 is 8, end 12. `d` at 12, end 13. $a_{\max} = 4$: size $= \lceil 13/4 \rceil \cdot 4 = 16$; the members need 10 bytes, so 6 bytes are padding. Reordered as `int a; int c; char b; char d;`: offsets 0, 4, 8, 9, end 10, size $\lceil 10/4 \rceil \cdot 4 = 12$, padding 2. The smaller struct fits 5 objects in a 64-byte line instead of 4, and there is no better order because the minimum is $\lceil 10/4 \rceil \cdot 4 = 12$.

**Question 5 (Design choice).** For each case choose AoS or SoA, and justify with the line-count rule. (a) A simulation updates the positions and velocities (6 floats) of $10^6$ bodies that also carry 6 other floats of seldom-used data. (b) A server fetches one customer's whole record by id, 20 times per second. (c) A report averages one column of a table with 30 columns.

**Solution.** The rule is that SoA wins when the loop uses $k$ fields with $k e < S$ (Section 4.6). (a) The record is 12 floats (48 bytes); the loop uses 6 (24 bytes): $k e = 24 < 48$, so SoA (or at least separating the 6 hot floats from the 6 seldom-used ones) halves the traffic; the loop runs over all $10^6$ items every step, so it is the hot path. (b) One whole record is read, rarely: all fields are used and only one item is touched; AoS reads it from one or two lines; SoA would read 20 lines from 20 arrays. AoS. (c) One field of 30: $k = 1$, so SoA (a column store) reads about one thirtieth of the bytes.

**Question 6 (Benchmark critique).** A programmer times `for (auto& p : v) sum += p.x;` once with `clock()` on a debug build and reports that AoS and SoA are equally fast. List the problems and the corrected procedure.

**Solution.** Problems: (1) debug (`-O0`) build, so the code measures unoptimised loops, not the layout; (2) `sum` is never used afterwards, so an optimising build may delete the loop entirely; (3) a single run, with cold caches and page faults counted, and no estimate of noise; (4) possibly a small array that fits in the cache, which hides memory effects; (5) the process time `clock()` has coarse resolution; (6) no check that both layouts compute the same value. Corrected: build with `-O2`; consume the result (print it, or a `DoNotOptimize`-style sink); run once as a warm-up; time with `steady_clock` only the loop; repeat five or more times and report the median and range; use at least two sizes, one larger than the last-level cache; compare the checksums; report the ratio.

---

## 11. Independent Practice Questions

1. A cache has 64 KiB capacity, 4-way associativity and 128-byte lines. Compute the number of sets and the number of bits in the offset, index and tag fields for 32-bit addresses. Decompose the address $\texttt{0x2B7D5}$ into offset, index and tag, and give one other address that maps to the same set with a different tag.

2. With a cold 32 KiB cache of 64-byte lines and LRU replacement, predict the misses of: (a) reading 1 000 000 `double` values of a large array at stride 5 elements; (b) two sequential passes over a 48 KiB array of ints; (c) transposing a $1024 \times 1024$ `float` matrix with the simple double loop `out[j][i] = in[i][j]`, explaining which of the two accesses is the strided one and how processing the matrix in $32 \times 32$ blocks would change the line reuse.

3. For `struct R { bool f; double d; short s; char c; long long id; float w; };` on x86-64, compute the offset of every member and `sizeof(R)`. Find an order that minimises the size, give the new size, and state how many objects fit in a 64-byte line in each case. What does adding `alignas(32)` to the struct do to its size and to an array of 1000 objects?

4. A simulation stores entities as `struct Entity { int id; std::string name; float x, y, z; int health; float armor; Inventory* inv; }` in a `std::vector<Entity>`. Each frame it updates only `x`, `y`, `z` and `health` of $10^5$ entities. Propose a data-oriented redesign (hot and cold data, layout) and compute the bytes streamed per frame before and after, assuming `sizeof(std::string)` is 32 and the pointer is 8 bytes.

5. Six threads each repeatedly update their own element of `std::array<Stat, 6> stats`, where `struct Stat { long hits; long misses; };`. Explain which elements share cache lines, why the program scales badly, and give two distinct fixes with their memory costs. Say what changes if the threads only read the array.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Meaning |
|---|---|
| Cache line | 64-byte block moved between memory and cache |
| Hit / miss | data found / not found in the cache |
| Spatial locality | nearby addresses used together |
| Temporal locality | same address reused soon |
| Working set | lines a code region reuses |
| Pointer chasing | dependent loads through pointers |
| AoS / SoA | array of records / record of arrays |
| Alignment | address divisible by a power of two (`alignof`) |
| Padding | unused bytes inserted for alignment |
| False sharing | different variables, same line, written by different cores |

### 12.2 Formulas

| Item | Formula | Symbols |
|---|---|---|
| Sets | $C/(L\,w)$ | capacity $C$, line $L$, ways $w$ |
| Address fields | offset $a \bmod L$; index $\lfloor a/L \rfloor \bmod \text{sets}$; tag $\lfloor a/(L\,\text{sets}) \rfloor$ | address $a$ |
| Strided miss rate | $\min(1, s e/L)$ | stride $s$, element $e$ |
| AMAT | $t_{\text{hit}} + r\,t_{\text{penalty}}$ | miss rate $r$ |
| Struct size | end offset rounded up to max alignment | |
| Lines, AoS / SoA | $N S/L$ / $k N e/L$ | record $S$, $k$ fields |
| SoA wins | $k\,e < S$ | |
| Speed-up | $t_{\text{base}}/t_{\text{variant}}$ | |

### 12.3 Rules and procedures

- Loop over the last index innermost (row-major); avoid power-of-two row strides in column walks.
- Order struct members by decreasing alignment; check with `sizeof`, `offsetof`, `static_assert`.
- Use `alignas(64)` (or `std::hardware_destructive_interference_size`) for data written by different threads.
- Prefer `vector` and flat containers; use indices instead of pointers for large linked data.
- Benchmark: `-O2`, consume the result, warm up, repeat and take the median, several sizes, compare checksums.

### 12.4 Typical numbers (orders of magnitude)

| Level | Size | Latency |
|---|---|---|
| L1 | 32 to 48 KiB | about 1 ns |
| L2 | 256 KiB to 2 MiB | about 4 ns |
| L3 | MiBs | about 15 ns |
| DRAM | GiBs | about 70 ns |

### 12.5 Traps

- Big-O says nothing about cache misses; `list` is rarely faster.
- Column-wise walks, stride equal to a power of two.
- SoA is not always better; no change without a profile.
- Padding is real: `sizeof` is not the sum of the members.
- False sharing is invisible in the source; `volatile` does not fix it.
- Unoptimised or single-run benchmarks, unused results, tiny working sets.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic explains the constant factors behind topic 7 (why `vector` is the default container) and topic 9 (the cost of pointer-based lists, trees and chained hash tables), and it builds on topic 3 (object layout, pointers, `sizeof`). It leads on to concurrency (false sharing is the first of many memory-ordering and coherence issues), to vectorisation and SIMD, and to performance profiling. The same ideas appear in database design (row stores and column stores), operating systems (paging and the TLB), graphics and game engines (entity-component systems) and machine learning (tensor layouts and memory-bound kernels).

**Established references.** Hennessy and Patterson, *Computer Architecture: A Quantitative Approach* (memory hierarchy, cache coherence); Drepper, *What Every Programmer Should Know About Memory* (2007); Bryant and O'Hallaron, *Computer Systems: A Programmer's Perspective* (chapters on the memory hierarchy and cache-friendly code); Fog, *Optimizing software in C++*; the C++ standard (`[basic.align]`, `std::hardware_destructive_interference_size`); Google Benchmark documentation for measurement practice. *(Established knowledge.)*

**Optional advanced material *(supplementary)*.** Hardware prefetching and software prefetch intrinsics; the TLB and huge pages; NUMA and thread placement; SIMD and auto-vectorisation; cache-oblivious algorithms; the MESI and MOESI protocols in detail; lock-free queues and memory ordering; `perf` and `cachegrind` workflows.
