# Memory Organization

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** A cook keeps the ingredients used every minute on the counter (tiny, instantly reachable), the week's groceries in the fridge (bigger, a few steps away), and bulk supplies in the warehouse (huge, a long trip). Nobody keeps everything on the counter, because the counter is small, and nobody fetches every pinch from the warehouse, because that is slow. A computer does the same with data: **small and fast memories close to the processor hold the data likely to be needed next; large and slow memories hold everything else.** Two mechanisms make this invisible to programs: the **cache** (hardware keeps recently used memory blocks close to the CPU) and **virtual memory** (the operating system lets each program believe it owns a huge private memory, while only the needed parts sit in real memory).

**The problem.** Fast memory is expensive and small; large memory is cheap and slow. A processor that waits about 100 ns for every access would spend most of its time idle. The memory system must deliver *nearly the speed of the fastest level at nearly the cost per byte of the cheapest level*.

**The enabling fact.** Programs do not access memory randomly: they exhibit **locality of reference**. Everything in this topic is an exploitation of it.

**Prerequisites:** binary addresses, bytes and words, the CPU performance equation (Topic 1), the instruction cycle (Topic 3).

```mermaid
flowchart TD
  R["Registers<br/>under 1 ns, bytes to KB"] --> L1["L1 cache<br/>about 1 ns, tens of KB"]
  L1 --> L2["L2 and L3 cache<br/>few to tens of ns, MB"]
  L2 --> MM["Main memory DRAM<br/>about 50-100 ns, GB"]
  MM --> SS["Secondary storage<br/>SSD about 100 us, HDD about 5-10 ms, TB"]
```

Going **down** the diagram: capacity grows, cost per byte falls, but access time grows. Going **up**: faster and costlier per byte. The roadmap of this topic: Section 2 defines the hierarchy, locality, caches and virtual memory; Section 3 shows how they work; Section 4 derives the formulas; Sections 6 and 10 apply them.

## 2. Fundamental Concepts and Definitions

### 2.1 Memory hierarchy

**Definition.** A **memory hierarchy** is an organisation of storage in levels of increasing size and access time, where each level holds a subset of the data of the level below it.

**Intuition.** Counter, fridge, warehouse.

**Purpose.** To give the processor the average speed of the top levels at the average cost of the bottom levels.

| Level | Typical access time | Typical size | Managed by | Unit moved to the level above |
|---|---|---|---|---|
| Registers | under 1 ns | bytes to KB | compiler, programmer | word |
| Cache (L1, L2, L3) | 1 to 40 ns | KB to tens of MB | hardware | cache block (line), 32 to 128 B |
| Main memory (DRAM) | 50 to 100 ns | GB | operating system and hardware | page, 4 KB typical |
| Secondary storage (SSD, HDD) | 0.1 ms (SSD), 5 to 10 ms (HDD) | hundreds of GB to TB | operating system | page or file block |

(The figures are typical orders of magnitude; they vary by technology generation.) The **inclusion** idea: data in a higher level is also present in the lower levels, so a miss at one level is served from the next one down.

### 2.2 Locality of reference

**Definition.** **Locality of reference** is the empirical tendency of programs to access a small portion of their address space at any time. There are two kinds.

- **Temporal locality:** a location used now is likely to be used again soon (loop variables, loop instructions, a counter).
- **Spatial locality:** locations near a recently used location are likely to be used soon (sequential instructions, array elements, struct fields).

**Intuition.** Reading a book: you reread the current page (temporal) and next read the following page (spatial).

**How the hierarchy exploits them.** Temporal locality: **keep** recently used data in the fast level. Spatial locality: on a miss, **fetch a whole block**, not a single word, so the neighbours come along.

**Example (a nested loop).** For a $64\times64$ array of 4-byte integers stored row by row, the program that sums it row by row touches consecutive addresses (good spatial locality): one miss per 16 integers. The same sum column by column jumps 256 bytes at a time (bad spatial locality). Section 5 measures the difference: 256 misses against 4096 for a 1 KB cache.

### 2.3 Cache concepts

**Definition.** A **cache** is a small, fast memory placed between the processor and main memory that holds copies of recently used memory **blocks**.

**Intuition.** A sticky note near your phone with the numbers you dial most often.

**Terms.**

| Term | Meaning |
|---|---|
| **Block (cache line)** | the unit of transfer between cache and memory (e.g. 64 bytes), always aligned |
| **Hit** | requested data is in the cache |
| **Miss** | requested data is not in the cache; the block is fetched from the next level |
| **Hit ratio** $h$ | fraction of accesses that hit: hits / accesses |
| **Miss rate** $m$ | $1-h$ |
| **Hit time** $t_h$ | time to access the cache on a hit |
| **Miss penalty** $t_p$ | extra time to bring the block from the next level on a miss |
| **Valid bit** | says whether a line holds real data |
| **Tag** | the high-order address bits stored with a line to identify which memory block it holds |

**Types of misses (the 3 Cs).**

| Miss | Cause | Remedy |
|---|---|---|
| **Compulsory** (cold) | first access to a block | larger blocks, prefetching |
| **Capacity** | cache too small to hold the working set | larger cache |
| **Conflict** | too many blocks map to the same set in a direct-mapped or low-associativity cache | higher associativity |

### 2.4 Cache mapping: where may a block go?

**Definition.** A **mapping function** decides which cache line(s) a memory block may occupy.

**Address breakdown.** The byte address is split into three fields (tag, index, offset), determined by the cache geometry:

```mermaid
flowchart LR
  A["Address<br/>(a bits)"] --> T["Tag<br/>a - i - o bits<br/>identifies block"]
  A --> I["Index<br/>i = log2 S bits<br/>selects the set"]
  A --> O["Block offset<br/>o = log2 B bits<br/>byte within block"]
```

where $B$ is the block size in bytes, $S$ the number of sets, $a$ the address width. The **offset** picks the byte inside the block, the **index** picks the set to search, the **tag** is compared with the tags stored in that set.

| Mapping | Placement rule | Index bits | Search | Conflict misses |
|---|---|---|---|---|
| **Direct-mapped** | block $j$ goes to exactly one line, $j \bmod L$ ($L$ lines) | $\log_2 L$ | 1 comparison | most |
| **Fully associative** | a block may go in any line | 0 | compare against all $L$ tags | none (only compulsory and capacity) |
| **$n$-way set-associative** | block $j$ goes to set $j \bmod S$ and to any of the $n$ lines in it | $\log_2 S$ | $n$ comparisons | fewer than direct |

Direct-mapped and fully associative are the two extremes of set-associative ($n=1$ and $n=L$).

**Replacement policy.** When a set is full a victim must be chosen (direct-mapped has no choice): **LRU** (least recently used: evict the line unused for longest; good, costly to track exactly), **FIFO** (oldest loaded), **random** (cheap, surprisingly good).

### 2.5 Write policies

When the CPU **writes**, the cache and memory copies can differ. Two questions: when is memory updated, and what happens on a write miss?

**Write hit policies**

| Policy | Behaviour | Pros | Cons |
|---|---|---|---|
| **Write-through** | write both cache and memory on every store | memory always consistent; simple | many memory writes; slow unless a **write buffer** absorbs them |
| **Write-back** | write only the cache and set the line's **dirty bit**; write the block to memory only when the line is evicted | far fewer memory writes (repeated stores to a block cost one write-back) | needs a dirty bit; memory temporarily stale (complicates I/O and multiprocessors) |

**Write miss policies**

| Policy | Behaviour | Usually paired with |
|---|---|---|
| **Write-allocate** | on a write miss, fetch the block into the cache, then write | write-back |
| **No-write-allocate** (write-around) | on a write miss, write directly to memory without loading the block | write-through |

### 2.6 Virtual memory

**Definition.** **Virtual memory** is a technique by which each process uses **virtual addresses** in its own large address space, which the hardware and operating system translate to **physical addresses** in main memory, with secondary storage holding the parts that do not fit.

**Intuition.** A library catalogue: you ask for a book by catalogue number (virtual), and the librarian finds the shelf (physical), fetching it from the archive if it is not on the shelves.

**Purpose.** (1) Programs can be larger than physical memory; (2) each process is isolated and protected from others; (3) simple relocation: a program can be loaded anywhere; (4) memory is used efficiently by loading only what is needed.

**Terminology.**

| Term | Meaning |
|---|---|
| **Virtual address space** | all addresses a process can generate (e.g. $2^{32}$ bytes) |
| **Physical address space** | actual main memory addresses |
| **Page** | fixed-size block of the virtual space (typically 4 KB) |
| **Frame** (page frame) | fixed-size block of physical memory, same size as a page |
| **Page table** | per-process table mapping virtual page number (VPN) to frame number, with a valid bit and protection and dirty bits |
| **Page table entry (PTE)** | one row: frame number, valid, dirty, permission bits |
| **TLB** (translation lookaside buffer) | small, fast cache of recent PTEs, so translation need not read the page table in memory |
| **Page fault** | access to a page that is not in main memory (valid bit 0); the OS must bring it from disk |

**Address structure.** With page size $P=2^{p}$ bytes: the virtual address = (virtual page number, page offset); translation replaces the VPN by the frame number and **keeps the offset unchanged**.

```mermaid
flowchart LR
  VA["Virtual address<br/>VPN | offset"] --> TLB{"TLB hit?"}
  TLB -->|yes| FN["Frame number"]
  TLB -->|no| PT["Read page table<br/>in memory"]
  PT --> V{"Valid bit?"}
  V -->|yes| FN
  V -->|no| PF["Page fault<br/>OS loads page from disk"]
  PF --> PT
  FN --> PA["Physical address<br/>frame | offset"]
```

**Page placement and replacement.** Because a disk access costs millions of cycles, a page may be placed in **any** free frame (fully associative), faults are made rare with an approximation of LRU replacement, and writes use **write-back** (dirty pages are written to disk only when evicted). Write-through to a disk would be hopelessly slow.

### 2.7 Cache miss versus page fault

| | Cache miss | Page fault |
|---|---|---|
| Between which levels | cache and main memory | main memory and disk |
| Handled by | hardware | operating system (exception, software handler) |
| Unit | block, 32 to 128 B | page, 4 KB or more |
| Penalty | tens to hundreds of cycles (about 100 ns) | millions of cycles (about 1 to 10 ms HDD, 0.1 ms SSD) |
| CPU during the delay | stalls (or continues out of order) | process is blocked; OS switches to another process |
| Placement | fixed by mapping (direct or set-associative) | fully associative (any frame) |
| Write policy | write-through or write-back | write-back only |
| Typical miss rate | 1% to 10% | below $10^{-5}$ to $10^{-6}$ |

## 3. Detailed Working Mechanisms

### 3.1 Cache access (set-associative)

```mermaid
flowchart TD
  A["CPU address"] --> S["Split into tag, index, offset"]
  S --> SEL["Read all lines in set 'index'"]
  SEL --> CMP{"valid and tag equal<br/>for some line?"}
  CMP -->|hit| RD["Select word using offset<br/>deliver to CPU"]
  CMP -->|miss| F["Fetch whole block from memory<br/>choose victim, write back if dirty"]
  F --> INS["Place block, set valid, tag"]
  INS --> RD
```

On a hit the cost is $t_h$. On a miss the cache selects a victim (invalid line first, else by the replacement policy), writes it back if it is dirty (write-back cache), loads the new block and then serves the access.

### 3.2 Writes under the two policies

| Event | Write-through + no-allocate | Write-back + write-allocate |
|---|---|---|
| Write hit | update cache and memory (through the write buffer) | update cache, set dirty bit |
| Write miss | update memory only; cache unchanged | fetch block, update cache, set dirty |
| Eviction | nothing to write back | write block to memory if dirty |

### 3.3 Address translation with a TLB

1. Split the virtual address into VPN and offset.
2. Look the VPN up in the **TLB** (done in parallel across entries). On a **TLB hit** the frame number is available at once.
3. On a **TLB miss**, read the PTE from the page table in memory (one extra memory access for a single-level table). If valid, copy it into the TLB.
4. If the valid bit is 0, a **page fault** occurs: the OS picks a free frame (evicting a page, writing it back if dirty, if none is free), reads the needed page from disk, updates the page table, and restarts the instruction.
5. Form the physical address: frame number concatenated with the unchanged offset; access the cache or memory.

The TLB works because of locality: a handful of recent pages cover most accesses, so a small TLB (tens to a few hundred entries) has a hit ratio around 99%.

## 4. Mathematical Foundations and Derivations

### 4.1 Cache geometry and address fields

Let the cache capacity be $C$ bytes, block size $B$, associativity $n$ (lines per set).

$$L=\frac{C}{B},\qquad S=\frac{L}{n}=\frac{C}{B\,n},\qquad o=\log_2 B,\qquad i=\log_2 S,\qquad t=a-i-o$$

where $L$ is the number of lines, $S$ the number of sets, $o$, $i$, $t$ the offset, index and tag bit-widths and $a$ the address width. **Derivation:** there are $L$ lines; grouping them $n$ per set gives $L/n$ sets; selecting one set needs $\log_2 S$ bits; selecting a byte in a block needs $\log_2 B$ bits; the rest of the address must be stored as the tag to tell blocks apart (all blocks with the same index and offset differ only in these bits). Special cases: direct-mapped $n=1$, so $S=L$; fully associative $n=L$, so $S=1$, $i=0$.

**Storage overhead.** Each line stores $t+1$ tag-and-valid bits (plus 1 dirty bit for write-back), so total storage is $L\,(8B+t+1[+1])$ bits.

### 4.2 Average memory access time (AMAT)

Every access pays the hit time; a fraction $m$ (the miss rate) also pays the miss penalty:

$$\text{AMAT}=t_h+m\cdot t_p$$

where $t_h$ is the hit time, $m$ the miss rate and $t_p$ the miss penalty. **Two-level cache.** The miss penalty of L1 is the average access time of L2:

$$\text{AMAT}=t_{h1}+m_1\left(t_{h2}+m_2\,t_{mem}\right)$$

where $m_1$ is the L1 miss rate, $t_{h2}$ the L2 hit time, $m_2$ the **local** L2 miss rate (misses over the accesses that reach L2) and $t_{mem}$ the memory access time.

### 4.3 Effect on CPI

If instructions make $r_i$ instruction fetches (1 per instruction) and $r_d$ data accesses per instruction, with miss rates $m_i$, $m_d$ and a penalty of $P$ cycles:

$$\text{CPI}=\text{CPI}_{base}+r_i\,m_i\,P+r_d\,m_d\,P$$

(the stall cycles per instruction are the added memory stalls).

### 4.4 Virtual memory formulas

With a $v$-bit virtual address, $q$-bit physical address and page size $2^p$:

$$\text{VPN bits}=v-p,\qquad \text{PFN bits}=q-p,\qquad \text{PTEs}=2^{\,v-p},\qquad \text{page table size}=2^{\,v-p}\times\text{PTE size}$$

**Effective access time with a TLB** (single-level page table, TLB lookup $t_{tlb}$, memory $t_m$, TLB hit ratio $h$): a hit costs $t_{tlb}+t_m$ (translation, then the data); a miss costs $t_{tlb}+t_m+t_m$ (extra access to read the PTE):

$$\text{EAT}=h\,(t_{tlb}+t_m)+(1-h)\,(t_{tlb}+2t_m)=t_{tlb}+t_m+(1-h)\,t_m$$

**Effective access time with page faults.** If a fraction $p$ of accesses cause a fault with service time $t_f$:

$$\text{EAT}=(1-p)\,t_m+p\,t_f$$

Because $t_f$ is about $10^5$ to $10^7$ times $t_m$, even a minute $p$ matters: for a slowdown of at most a fraction $\delta$, $p\le\delta\,t_m/(t_f-t_m)$.

## 5. Executable Model: A Cache Simulator

The simulator implements any associativity with LRU replacement and also computes the address breakdown.

```python
def simulate(trace, lines, ways, block=1):
    """Set-associative LRU cache; returns a list of H/M."""
    sets = lines // ways                 # number of sets S
    store = [[] for _ in range(sets)]    # each set: LRU -> MRU
    out = []
    for addr in trace:
        blk = addr // block              # block number
        s, tag = blk % sets, blk // sets
        way = store[s]
        if tag in way:                   # hit: move to MRU end
            way.remove(tag)
            out.append("H")
        else:                            # miss: evict LRU if full
            if len(way) == ways:
                way.pop(0)
            out.append("M")
        way.append(tag)
    return out

def breakdown(addr_bits, size, block, ways):
    """Return (tag, index, offset) bit widths."""
    sets = size // (block * ways)
    off = block.bit_length() - 1
    idx = sets.bit_length() - 1
    return addr_bits - idx - off, idx, off

trace = [0, 8, 0, 6, 8]                  # block numbers
for name, w in (("direct", 1), ("2-way", 2), ("fully", 4)):
    r = simulate(trace, 4, w)
    print(f"{name:7s}", " ".join(r), "misses", r.count("M"))
print(breakdown(32, 32 * 1024, 64, 4))
N = 64                                   # 64 x 64 array of 4-byte ints
rows = [(i * N + j) * 4 for i in range(N) for j in range(N)]
cols = [(i * N + j) * 4 for j in range(N) for i in range(N)]
for nm, t in (("row-major", rows), ("col-major", cols)):
    print(nm, simulate(t, 16, 1, 64).count("M"))
```

Sample output:

```text
direct  M M M M M misses 5
2-way   M M H M M misses 4
fully   M M H M H misses 3
(19, 7, 6)
row-major 256
col-major 4096
```

Explanation: each set is a list ordered from least to most recently used; a hit moves the tag to the end, a miss removes the front entry if the set is full. The last two lines use a 1 KB direct-mapped cache (16 lines of 64 B): row-order traversal misses once per 16 integers (256 misses), while column order uses only 4 of the 16 lines in turn and evicts every block before it is reused (4096 misses): a 16-fold penalty purely from the access order. Edge cases: `ways = lines` gives a fully associative cache; `block=1` treats addresses as block numbers. Complexity: $O(n\cdot\text{ways})$ time for $n$ accesses, $O(\text{lines})$ space.

## 6. Worked Examples

### Worked Example 1: Mapping comparison by trace

**Problem.** A cache has 4 lines, one block per line. The sequence of **block numbers** accessed is $0,8,0,6,8$. Trace it for (a) a direct-mapped cache, (b) a 2-way set-associative cache (LRU), (c) a fully associative cache (LRU). Count hits and misses, and classify the misses.

**Given.** $L=4$; sequence $0,8,0,6,8$; empty (all invalid) at the start.

**Approach.** Compute the set index $=\text{block}\bmod S$ and track the contents.

**(a) Direct-mapped** ($S=4$; index $=\text{block}\bmod4$): blocks $0$ and $8$ and $6$ map to index $0$, $0$ and $2$.

| Access | Index | Cache contents (index 0, 2) afterwards | Result |
|---|---|---|---|
| 0 | 0 | [0], - | miss (compulsory) |
| 8 | 0 | [8], - | miss (compulsory; evicts 0) |
| 0 | 0 | [0], - | miss (**conflict**) |
| 6 | 2 | [0], [6] | miss (compulsory) |
| 8 | 0 | [8], [6] | miss (**conflict**) |

5 misses, 0 hits.

**(b) 2-way** ($S=2$; set $=\text{block}\bmod2$): blocks 0, 8 and 6 all map to set 0.

| Access | Set 0 (LRU -> MRU) afterwards | Result |
|---|---|---|
| 0 | [0] | miss |
| 8 | [0, 8] | miss |
| 0 | [8, 0] | **hit** |
| 6 | [0, 6] (evicts LRU = 8) | miss |
| 8 | [6, 8] (evicts LRU = 0) | miss |

4 misses, 1 hit.

**(c) Fully associative** ($S=1$, 4 lines): contents after each access: [0], [0,8], [0,8] (hit), [0,8,6], [0,8,6] (hit). **3 misses, 2 hits**; all misses are compulsory because only three distinct blocks are used and they fit in the 4 lines.

**Result and interpretation.**

| Mapping | Hits | Misses |
|---|---|---|
| Direct-mapped | 0 | 5 |
| 2-way set-associative | 1 | 4 |
| Fully associative | 2 | 3 |

Increasing associativity removes **conflict** misses (the two conflict misses of (a)): the three compulsory misses (blocks 0, 8, 6) remain in all designs. These counts match the simulator of Section 5. Complexity: $O(n)$ for the trace.

### Worked Example 2: Virtual-to-physical translation

**Problem.** A system has 32-bit virtual addresses, 28-bit physical addresses, a 4 KB page and a single-level page table with 4-byte entries. (a) Give the address split and the page-table size. (b) Translate the virtual address $\text{0x00403A5C}$ if the page table maps virtual page $\text{0x00403}$ to frame $\text{0x0A1}$. (c) What happens if the valid bit of that entry were 0?

**Given.** $v=32$, $q=28$, page $=4\text{ KB}=2^{12}$ bytes, PTE $=4$ bytes.

**(a) Split.** Offset $=12$ bits. VPN $=32-12=20$ bits. Physical frame number (PFN) $=28-12=16$ bits, so memory holds $2^{16}$ frames. Page table: $2^{20}$ entries $\times4$ B $=4$ MB per process.

**(b) Translation.** $\text{0x00403A5C}=0000\,0000\,0100\,0000\,0011\,1010\,0101\,1100_2$. Offset (low 12 bits) $=\text{0xA5C}$; VPN (high 20 bits) $=\text{0x00403}=1027$. The page table gives frame $\text{0x0A1}=161$. Physical address $=\text{frame}\times2^{12}+\text{offset}=\text{0x0A1}\,\text{0xA5C}=\text{0x0A1A5C}$ (a 28-bit address, 24 significant bits shown). The offset is copied unchanged.

**(c) Valid bit 0.** The hardware raises a page-fault exception. The OS (1) finds the page on disk, (2) picks a free frame or evicts a victim (writing it back if its dirty bit is set), (3) reads the page into the frame, (4) sets the PTE valid with the new frame number (and updates the TLB when it next loads), (5) restarts the faulting instruction, which now succeeds. The process was blocked during the roughly millisecond-scale read; another process ran.

**Interpretation.** The 4 MB single-level page table is large for every process, which motivates the multi-level page tables and TLB used in practice. Complexity: $O(1)$ translation (with the TLB) per access.

## 7. Comparative Analysis

### 7.1 Mapping functions

| | Direct-mapped | Set-associative ($n$-way) | Fully associative |
|---|---|---|---|
| Placement | 1 line | any of $n$ lines in one set | any line |
| Comparators per lookup | 1 | $n$ | $L$ |
| Hit time | shortest | moderate | longest |
| Hardware cost | lowest | moderate | highest |
| Conflict misses | highest | low | none |
| Replacement policy | none needed | among $n$ | among all $L$ |
| Typical use | simple or very fast L1 (older), small caches | most L1, L2, L3 caches (4 to 16 ways) | TLBs, very small caches |

Rule of thumb: going from 1-way to 2-way gives the biggest gain; beyond 4 to 8 ways, returns are small.

### 7.2 Write policies

| | Write-through | Write-back |
|---|---|---|
| Memory writes | every store | only on eviction of dirty blocks |
| Memory consistency | always | delayed |
| Hardware | write buffer | dirty bit per line |
| Memory bandwidth | high demand | low demand |
| Write miss policy | usually no-write-allocate | usually write-allocate |

### 7.3 Cache versus virtual memory (see Section 2.7)

The two share the same principle (a fast small level caching a large slow level) but differ by orders of magnitude in penalty, hence in policy: caches are managed by hardware with limited associativity, virtual memory by the OS with full associativity, LRU approximations and write-back.

## 8. Real-World Applications and Case Studies

- **Modern CPUs** have split L1 instruction and data caches (about 32 to 64 KB, 4 to 8-way), a larger private L2 and a shared L3; all fetch 64-byte lines.
- **Operating systems** use virtual memory for process isolation, demand paging (pages loaded on first touch), shared libraries mapped once, and memory-mapped files.
- **Performance tuning:** loop reordering and blocking (tiling) for matrix code exploit spatial and temporal locality (the row-versus-column experiment above is a 16-fold difference with no change in the arithmetic).
- **Thrashing:** if the total working set of the running processes exceeds physical memory, the page-fault rate explodes and throughput collapses; the OS reduces the number of active processes.
- **Databases and file systems** use the same ideas in software: buffer pools are caches over disk, with LRU-like replacement and write-back (dirty pages).

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** The hit **ratio** is not the same as the **miss penalty** in AMAT, and the two-level formula uses the **local** miss rate of L2. Using the global L2 miss rate in $t_{h1}+m_1(t_{h2}+m_2t_{mem})$ understates the AMAT.

> **Watch Out:** Do not confuse the fields of the address. The **index** selects the set, the **tag** is compared, the **offset** selects the byte. Fully associative caches have **no** index; direct-mapped caches have the largest index. The number of index bits is $\log_2(\text{sets})$, **not** $\log_2(\text{lines})$ unless the cache is direct-mapped.

> **Watch Out:** A page fault is not a bigger cache miss handled by hardware. It is an **exception** handled by the operating system, takes millions of cycles, blocks the process, and the page may go to **any** frame (no mapping conflicts). Also, virtual memory does not change the offset: only the page number is translated.

> **Watch Out:** Write-back does not mean "never writes memory": dirty blocks are written on eviction. And write-allocate is about write **misses**, not hits; write-through or write-back is about write **hits**.

## 10. Exam-Oriented Solved Problems

### Q1 (address breakdown and tag storage; numerical)

*A 32-bit address, 32 KB cache with 64-byte blocks. Find the tag, index and offset widths for (a) 4-way, (b) direct-mapped, (c) fully associative. (d) For the 4-way write-back cache, how many bits of tag-and-status storage are needed?*

Offset $=\log_264=6$ bits in all cases. $L=32768/64=512$ lines.

(a) $S=512/4=128$ sets, $i=7$, tag $=32-7-6=19$. (b) $S=512$, $i=9$, tag $=17$. (c) $S=1$, $i=0$, tag $=26$.

(d) Each line holds tag (19) + valid (1) + dirty (1) $=21$ bits; total $=512\times21=10752$ bits $=1344$ bytes, which is $1344/32768=4.1\%$ of the data capacity. The (1344-byte) overhead is the price of identifying blocks; larger blocks reduce it.

### Q2 (AMAT and CPI; numerical)

*L1 hit time 1 ns, L1 miss rate 5%, L2 hit time 10 ns, local L2 miss rate 20%, memory 100 ns. (a) AMAT with only L1 (misses go to memory). (b) AMAT with L2. (c) A 1 GHz processor has base CPI 1.0, one instruction fetch per instruction with a 2% miss rate and 0.3 data accesses per instruction with a 5% miss rate; the miss penalty is 100 cycles. Find the CPI.*

(a) $\text{AMAT}=1+0.05\times100=6$ ns. (b) $\text{AMAT}=1+0.05\,(10+0.2\times100)=1+0.05\times30=2.5$ ns, a 2.4-fold improvement from adding L2. (c) $\text{CPI}=1.0+1\times0.02\times100+0.3\times0.05\times100=1+2+1.5=4.5$: memory stalls dominate, 78% of the cycles.

### Q3 (TLB and page-fault effective access time; numerical)

*TLB lookup 1 ns, memory 100 ns, TLB hit ratio 98%, single-level page table. (a) Find the effective access time. (b) Page-fault service time is 8 ms and the fault rate is $10^{-6}$ per access (ignore the TLB): find the EAT. (c) What fault rate keeps the slowdown below 10%?*

(a) $\text{EAT}=0.98(1+100)+0.02(1+100+100)=98.98+4.02=103$ ns, only 3% above the raw memory time, thanks to the TLB.

(b) $\text{EAT}=(1-10^{-6})\,100+10^{-6}\times8\times10^6=100+8\approx108$ ns, 8% slower from one fault per million accesses.

(c) $p\le0.10\times100/(8\times10^6-100)=1.25\times10^{-6}$: at most about one fault per 800,000 accesses.

### Q4 (write policies; analytical, with MCQ)

*A program stores 10 times to one word of a block already in the cache and then the block is evicted. Count the memory writes for (a) write-through, (b) write-back. (c) MCQ: which pairing is typical? (i) write-back with no-write-allocate, (ii) write-through with write-allocate, (iii) write-back with write-allocate, (iv) write-through with a dirty bit.*

(a) Write-through: **10** word writes to memory (possibly absorbed by a write buffer). (b) Write-back: the cache updates and sets the dirty bit; **1** block write at eviction. (c) **(iii)**: write-back with write-allocate (a block that will be written again is worth loading, since later writes stay in the cache); write-through is usually paired with no-write-allocate (no point loading a block that is written through anyway). The dirty bit is a write-back feature.

## 11. Independent Practice Questions

1. A 64 KB cache, 32-byte blocks and 36-bit physical addresses is organised 8-way set-associative. Give the number of sets and the tag, index and offset widths, and the total tag storage if each line has a valid bit and a dirty bit.

2. A 4-line cache is initially empty. The block-number sequence is $1,5,1,9,5,13,1$. Trace it for a direct-mapped and a 2-way set-associative (LRU) cache, count hits and misses, and classify each miss as compulsory, capacity or conflict.

3. A system has L1 (hit 2 ns, miss rate 8%), L2 (hit 12 ns, local miss rate 25%) and memory (80 ns). Find the AMAT. If the L2 is removed and L1 misses go directly to memory, by what factor does AMAT change? A 2 GHz processor has base CPI 1.2 and 1.4 memory accesses per instruction, all with the L1 miss rate and the penalty from the L2/memory path: find its CPI.

4. A machine has 32-bit virtual addresses, 8 KB pages, 34-bit physical addresses and 4-byte page-table entries. (a) Give the VPN, PFN and offset widths. (b) Find the single-level page table size per process. (c) Translate virtual address $\text{0x0001C3E5}$ if its page maps to frame $\text{0x1A2}$. (d) With a TLB hit ratio of 99%, TLB time 2 ns and memory 80 ns, find the EAT.

5. Explain why a page fault is much more expensive than a cache miss and how this difference leads virtual memory to use full associativity, write-back and software-managed replacement, while caches use limited associativity and hardware replacement. Include the role of locality in both.

## 12. Quick Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Locality | temporal (reuse soon) and spatial (nearby soon) |
| Block / line | unit moved between cache and memory (32 to 128 B) |
| Hit ratio $h$ / miss rate $m$ | hits over accesses / $1-h$ |
| Miss penalty | extra time to fetch from next level |
| Dirty bit | line modified; write back on eviction |
| Page / frame | virtual / physical fixed-size block (4 KB typical) |
| PTE | frame number plus valid, dirty, protection bits |
| TLB | cache of PTEs |
| Page fault | valid bit 0: OS loads page from disk |

### Formulas

- $L=C/B$, $S=L/n$, $o=\log_2B$, $i=\log_2S$, $t=a-i-o$.
- $\text{AMAT}=t_h+m\,t_p$; two-level: $t_{h1}+m_1(t_{h2}+m_2t_{mem})$ with $m_2$ local.
- $\text{CPI}=\text{CPI}_{base}+\sum(\text{accesses/instr})\times m\times P$.
- VPN bits $=v-p$; PFN bits $=q-p$; page table $=2^{v-p}\times$ PTE size.
- $\text{EAT}_{TLB}=h(t_{tlb}+t_m)+(1-h)(t_{tlb}+2t_m)$; $\text{EAT}_{PF}=(1-p)t_m+p\,t_f$.

### Classification

| Mapping | Lines per set | Index bits | Conflicts |
|---|---|---|---|
| Direct | 1 | $\log_2L$ | most |
| $n$-way | $n$ | $\log_2(L/n)$ | fewer |
| Fully associative | $L$ | 0 | none |

- 3 Cs: compulsory, capacity, conflict.
- Replacement: LRU, FIFO, random.
- Write hit: write-through or write-back (dirty bit). Write miss: write-allocate or no-write-allocate. Typical pairs: WB + allocate, WT + no-allocate.

### Cache versus virtual memory

Cache: hardware, block of 64 B, penalty about 100 cycles, limited associativity. Virtual memory: OS, page 4 KB, penalty millions of cycles, fully associative, write-back, process blocked.

### Traps and decision rules

- Index bits depend on **sets**, not lines; fully associative has no index.
- Use the **local** L2 miss rate in AMAT.
- Virtual translation changes the page number only; the offset is copied.
- Tag compare plus valid bit decides a hit.
- Higher associativity removes conflict misses only (compulsory and capacity remain).

## 13. Further Reading and Knowledge Connections

**Connections.** *Topic 1* (CPU performance equation: memory stalls add to CPI); *Topic 3* (the MAR/MDR and memory read/write cycle); *Topic 5* (cache misses and structural hazards stall the pipeline); *Topic 7* (DMA and I/O transfer data through memory; page faults involve disk I/O); *Operating systems* (page replacement, thrashing, process scheduling during faults).

**Established textbook sources.**

- J. L. Hennessy and D. A. Patterson, *Computer Architecture: A Quantitative Approach* (memory hierarchy design, cache and virtual memory appendices).
- D. A. Patterson and J. L. Hennessy, *Computer Organization and Design* (introductory treatment of caches and virtual memory).
- R. E. Bryant and D. R. O'Hallaron, *Computer Systems: A Programmer's Perspective* (cache memories and virtual memory chapters, with locality exercises).
- C. Hamacher, Z. Vranesic and S. Zaky, *Computer Organization and Embedded Systems*.
- A. Silberschatz, P. Galvin and G. Gagne, *Operating System Concepts* (virtual memory and page replacement algorithms).

**Optional advanced material (supplementary).** Multi-level page tables and inverted page tables; physically versus virtually indexed caches; cache coherence in multiprocessors; prefetching and non-blocking caches.
