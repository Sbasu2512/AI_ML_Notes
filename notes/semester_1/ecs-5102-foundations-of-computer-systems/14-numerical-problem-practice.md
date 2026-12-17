# Numerical Problem Practice

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** Every numerical question in this course is a short recipe: recognise which of eight problem families it belongs to, write the one or two governing formulas, substitute carefully with units, and sanity-check the answer. This note is a pattern book: one formula box per family, followed by solved examples that show the working in the layout an examiner expects.

**Why it matters.** Computer-systems examinations award most marks for correct method and tidy working on numericals (CPI, speedup, AMAT, address splits, Gantt charts, semaphore traces, Banker's algorithm, page-fault tables). The formulas come from Topics 1, 5, 8, 10, 11, 12 and 13; this note drills them together and reuses the verified data of those notes.

**Prerequisites:** the topics listed above. Each section restates the formula it uses, so the note can be read on its own.

```mermaid
flowchart TD
  N["Numerical problem"] --> A["1 CPU time and CPI"]
  N --> B["2 Pipeline speedup and stalls"]
  N --> C["3 Cache hit/miss and AMAT"]
  N --> D["4 Address translation, page tables"]
  N --> E["5 Scheduling Gantt charts"]
  N --> F["6 Semaphore traces"]
  N --> G["7 Banker's algorithm"]
  N --> H["8 Page-replacement tables"]
```

**Method used in every solution.**

1. Identify the family and write the formula with its symbols defined.
2. Convert units first (GHz to ns, KB to bytes, ms to ns).
3. Substitute, compute, and keep intermediate results.
4. State the answer with units and check it for plausibility (a speedup cannot exceed the number of stages; a hit ratio lies in $[0,1]$).

## 2. Fundamental Concepts and Definitions

The eight families are summarised below; each has its own formula box in Section 3 and solved examples in Section 6.

| # | Family | Governing formulas | Typical unknown |
|---|---|---|---|
| 1 | CPU performance | $T=IC\times CPI\times t_{clk}$; $CPI=\sum f_iC_i$ | time, CPI, MIPS, speedup |
| 2 | Pipelines | $T_k=(k+n-1)t$; $S=\dfrac{nkt}{(k+n-1)t}$ | cycles, speedup, stall impact |
| 3 | Cache | $AMAT=t_h+m\,t_p$; tag/index/offset split | AMAT, bits, miss rate |
| 4 | Address translation | $p=\lfloor a/P\rfloor$, $d=a\bmod P$; $PA=fP+d$ | physical address, table size, EAT |
| 5 | Scheduling | $TAT=CT-AT$; $WT=TAT-BT$ | Gantt chart, averages |
| 6 | Semaphores | $wait:S\leftarrow S-1$ (block if $S<0$); $signal:S\leftarrow S+1$ (wake if $S\le0$) | state after each step |
| 7 | Banker's algorithm | $Need=Max-Alloc$; safety loop | safe sequence, request decision |
| 8 | Page replacement | FIFO / LRU / OPT tables | frames and fault count |

## 3. Detailed Working Mechanisms: Formula Boxes and Methods

### 3.1 CPU performance

$$T_{CPU}=IC\times CPI\times t_{clk}=\frac{IC\times CPI}{f},\qquad CPI=\sum_i f_i\,C_i,\qquad MIPS=\frac{f}{CPI\times10^6}$$

where $IC$ is the instruction count, $CPI$ the average cycles per instruction, $t_{clk}$ the clock period, $f=1/t_{clk}$ the clock rate, $f_i$ the fraction of instructions of class $i$ and $C_i$ its CPI. **Speedup** $=T_{old}/T_{new}$. *Amdahl's law:* $S=\dfrac{1}{(1-F)+F/s}$ for a fraction $F$ of the time sped up by factor $s$. Use these whenever instruction mixes, clock rates or "what if we improve X" appear. Beware: MIPS ignores instruction complexity and cannot compare different instruction sets.

### 3.2 Pipelines

$$T_{pipe}=(k+n-1)\,t_c,\qquad T_{non}=n\,k\,t_c,\qquad S=\frac{nk}{k+n-1}\xrightarrow{n\to\infty}k$$

where $k$ is the number of stages, $n$ the number of instructions and $t_c$ the cycle time (the slowest stage plus latch delay). **Stalls** add cycles: $CPI_{pipe}=1+\text{stall cycles per instruction}$ and, for large $n$, $S\approx k/CPI_{pipe}$. Typical stall sources: a load-use hazard costs 1 stall cycle with forwarding (2 without it for a dependent following instruction under the usual register-file timing); a taken-branch penalty of $b$ cycles gives $stalls=f_{br}\,f_{taken}\,b$.

### 3.3 Cache and AMAT

$$AMAT=t_h+m\,t_p,\qquad AMAT_{2\text{-level}}=t_{h1}+m_1\left(t_{h2}+m_2\,t_{mem}\right)$$

where $t_h$ is the hit time, $m$ the miss rate and $t_p$ the miss penalty; $m_2$ is the **local** miss rate of the second level. *Direct-mapped address split:* offset $=\log_2(\text{block size})$ bits; index $=\log_2(\text{number of lines})$ bits; tag $=$ address bits $-$ index $-$ offset. A line stores $1+\text{tag}+8\times\text{block size}$ bits (valid, tag, data).

### 3.4 Address translation, page tables, and effective access time

$$p=\left\lfloor\frac{a}{P}\right\rfloor,\quad d=a\bmod P,\quad PA=f\cdot P+d,\quad \text{table size}=2^{m-n}\times e$$

with logical address $a$, page size $P=2^n$, frame number $f=PT[p]$, logical space $2^m$ and PTE size $e$. With a TLB of hit ratio $h$, TLB time $t_{tlb}$ and memory time $t_m$ (one-level table):

$$EAT=h\,(t_{tlb}+t_m)+(1-h)\,(t_{tlb}+2t_m)$$

### 3.5 Scheduling

$$TAT=CT-AT,\qquad WT=TAT-BT,\qquad \text{response}=\text{first CPU time}-AT$$

where $CT$ is completion time, $AT$ arrival time and $BT$ burst time. Method: draw the Gantt chart first (time axis with the running process in each interval), read completion times from it, then tabulate $TAT$ and $WT$. Round robin: a process preempted at the same instant a new one arrives joins the queue **after** the new arrival (state the convention).

### 3.6 Semaphore traces

With the classic (negative-count) implementation, $\text{wait}(S)$: $S\leftarrow S-1$, block if $S<0$; $\text{signal}(S)$: $S\leftarrow S+1$, wake one blocked process if $S\le0$. A negative $S$ equals the number of blocked processes. Producer-consumer: $\text{empty}=N$, $\text{full}=0$, $\text{mutex}=1$. Tabulate step, action, semaphore values, and blocked queue.

### 3.7 Banker's algorithm

$$Need=Max-Allocation;\quad\text{safe if some order exists with } Need_i\le Work,\ Work\leftarrow Work+Alloc_i$$

*Request check* for process $i$ asking $Req$: (1) $Req\le Need_i$, else error; (2) $Req\le Available$, else wait; (3) pretend to grant ($Available-=Req$, $Alloc_i+=Req$, $Need_i-=Req$) and run the safety test; keep the grant if safe, else roll back and wait.

### 3.8 Page replacement

For a reference string and $f$ frames, draw one column per reference showing the frame contents, mark each fault, and sum the faults. FIFO evicts the oldest loaded page, LRU the least recently used, OPT the page whose next use is farthest ahead (never-used-again pages go first). Hits leave the frames unchanged (and, for LRU only, refresh recency).

## 4. Mathematical Foundations and Derivations

### 4.1 Pipeline speedup

A non-pipelined machine needs $k\,t_c$ per instruction, so $n$ instructions take $nkt_c$. A $k$-stage pipeline needs $k$ cycles for the first instruction to emerge and then one more cycle for each of the remaining $n-1$, so $(k+n-1)t_c$. Dividing, $S=\dfrac{nk}{k+n-1}$; as $n\to\infty$ the $k-1$ fill cycles become negligible and $S\to k$, the ideal bound. With $s$ stall cycles per instruction on average, the steady-state time per instruction is $(1+s)t_c$, so $S\to k/(1+s)$.

### 4.2 AMAT for two levels

A reference always pays the L1 hit time. With probability $m_1$ it misses and pays the L2 access, which itself hits (time $t_{h2}$) or misses (probability $m_2$, paying $t_{mem}$): $AMAT=t_{h1}+m_1(t_{h2}+m_2t_{mem})$. This is the single-level formula applied recursively, with the L1 miss penalty equal to the AMAT of L2.

### 4.3 TLB effective access time

On a TLB hit (probability $h$): TLB lookup plus one memory access. On a miss: TLB lookup, one memory access for the page-table entry, one for the data. Weighting by probabilities gives the formula of Section 3.4. Page faults add $+p\,t_f$ to the result when included.

### 4.4 Amdahl's law

If a fraction $F$ of execution time is accelerated by factor $s$, the new time is $T\left[(1-F)+F/s\right]$, so the speedup is $1/\left[(1-F)+F/s\right]$. The bound as $s\to\infty$ is $1/(1-F)$: the unimproved part limits the gain.

## 5. Executable Model: Checking the Numbers

The script below recomputes the answers of the solved examples that are pure arithmetic (families 1 to 4 and 7), so any number in Section 6 can be re-checked.

```python
# CPU time and CPI
mix = {"ALU": (0.5, 1), "LS": (0.3, 3), "BR": (0.2, 2)}
cpi = sum(f * c for f, c in mix.values())
t = 1e9 * cpi / 2e9
print("CPI", round(cpi, 2), "time", round(t, 3), "s",
      "MIPS", round(2000 / cpi, 1))
cpi2 = 0.5 * 1 + 0.3 * 2 + 0.2 * 2
print("new CPI", round(cpi2, 2), "speedup", round(cpi / cpi2, 2))

# Pipeline
k, n = 5, 100
print("cycles", k + n - 1, "speedup", round(k * n / (k + n - 1), 3))
cyc = k + n - 1 + 20
print("with stalls", cyc, round(k * n / cyc, 3))
print("branch CPI", round(1 + 0.2 * 0.5 * 2, 2),
      "speedup", round(5 / 1.2, 2))

# Cache and AMAT
print("AMAT", 1 + 0.05 * 100)
print("2-level", 1 + 0.10 * (10 + 0.20 * 100))
lines = 16 * 1024 // 32
print("lines", lines, "bits", lines * (1 + 18 + 256))

# TLB
print("EAT", round(0.98 * (10 + 100) + 0.02 * (10 + 100 + 100), 1))
print("pages", 2 ** 36, "table", 2 ** 36 * 8 / 2 ** 30, "GB")

# Banker (Topic 12 data)
A = [[0,1,0],[2,0,0],[3,0,2],[2,1,1],[0,0,2]]
M = [[7,5,3],[3,2,2],[9,0,2],[2,2,2],[4,3,3]]
av = [3,3,2]
need = [[m - a for m, a in zip(r, s)] for r, s in zip(M, A)]
print("need", need)
w, fin, seq = av[:], [False] * 5, []
while len(seq) < 5:
    for i in range(5):
        if not fin[i] and all(x <= y for x, y in zip(need[i], w)):
            w = [x + y for x, y in zip(w, A[i])]
            fin[i] = True; seq.append(i); break
    else:
        break
print("seq", seq, "work", w)
```

Output:

```text
CPI 1.8 time 0.9 s MIPS 1111.1
new CPI 1.5 speedup 1.2
cycles 104 speedup 4.808
with stalls 124 4.032
branch CPI 1.2 speedup 4.17
AMAT 6.0
2-level 4.0
lines 512 bits 140800
EAT 112.0
pages 68719476736 table 512.0 GB
need [[7, 4, 3], [1, 2, 2], [6, 0, 0], [0, 1, 1], [4, 3, 1]]
seq [1, 3, 0, 2, 4] work [10, 5, 7]
```

The scheduling Gantt charts, semaphore traces and page-replacement tables are traced by hand in Section 6 (and the page-replacement program of Topic 13 reproduces the fault counts).

## 6. Worked Examples

### Example 1 (CPU time, CPI, speedup)

**Problem.** A 2 GHz processor runs $10^9$ instructions: 50% ALU (CPI 1), 30% load/store (CPI 3), 20% branches (CPI 2). Find CPI, execution time and MIPS. A redesign cuts load/store CPI to 2: find the speedup.

**Solution.** $CPI=0.5(1)+0.3(3)+0.2(2)=0.5+0.9+0.4=1.8$. $T=\dfrac{10^9\times1.8}{2\times10^9}=0.9$ s. $MIPS=\dfrac{2000}{1.8}=1111.1$. New $CPI=0.5+0.3(2)+0.4=1.5$; the instruction count and clock are unchanged, so speedup $=1.8/1.5=1.2$.

**Interpretation.** A 33% cut in load/store cycles gives only a 20% speedup because load/stores account for half of the cycles (0.9 of 1.8), as Amdahl's law predicts.

### Example 2 (Pipeline timing, speedup, stalls)

**Problem.** A 5-stage pipeline with 1 ns cycle executes 100 instructions. (a) Find time and speedup against a non-pipelined machine with the same stage delays. (b) Twenty instructions each cause one stall cycle: recompute. (c) With 20% branches, half taken, a taken branch costing 2 cycles, find $CPI$ and the speedup for large $n$.

**Solution.** (a) $T_{pipe}=(5+100-1)\times1=104$ ns; $T_{non}=100\times5=500$ ns; $S=500/104=4.81$. (b) The stalls add $20\times1$ cycles: $124$ ns; $S=500/124=4.03$. (c) stalls per instruction $=0.2\times0.5\times2=0.2$, so $CPI=1.2$ and $S\to5/1.2=4.17$.

**Interpretation.** $S$ stays below $k=5$; stalls (hazards) reduce it directly, the reason forwarding and branch prediction matter.

### Example 3 (Cache AMAT and address split)

**Problem.** (a) Hit time 1 ns, miss rate 5%, miss penalty 100 ns: find AMAT. (b) A two-level cache: L1 hit 1 ns, L1 miss rate 10%; L2 hit 10 ns, local miss rate 20%; memory 100 ns. (c) A 16 KB direct-mapped cache with 32-byte blocks and 32-bit addresses: bit fields and total storage.

**Solution.** (a) $AMAT=1+0.05\times100=6$ ns. (b) $AMAT=1+0.10\,(10+0.20\times100)=1+0.10\times30=4$ ns: the L2 cuts the average from $1+0.10\times100=11$ ns (no L2) to 4 ns. (c) Offset $=\log_232=5$ bits; lines $=16384/32=512$ so index $=9$ bits; tag $=32-9-5=18$ bits. Each line stores $1+18+256=275$ bits, so the total is $512\times275=140{,}800$ bits (about 17.2 KB, 7% more than the 16 KB of data: the tag and valid-bit overhead).

### Example 4 (Address translation, TLB, page-table size)

**Problem.** (a) 16-bit logical addresses, 1 KB pages, page table $0\to5$, $1\to2$, $2\to7$: translate 2652 (0x0A5C). (b) TLB time 10 ns, memory 100 ns, TLB hit ratio 98%: find EAT. (c) A 48-bit address space, 4 KB pages and 8-byte PTEs: size of a single-level page table and the number of levels needed if each table must fit one page.

**Solution.** (a) $p=\lfloor2652/1024\rfloor=2$, $d=2652-2048=604$; frame 7, so $PA=7\times1024+604=7772$. (b) $EAT=0.98(10+100)+0.02(10+100+100)=107.8+4.2=112$ ns. (c) Offset $=12$ bits, so $2^{36}$ pages and $2^{36}\times8\ \text{B}=2^{39}\ \text{B}=512$ GB per process: impossible. One page holds $4096/8=512=2^9$ entries, so 9 index bits per level and $36/9=4$ levels.

**Interpretation.** Multi-level tables only allocate the parts of the table that are used; the price is one extra memory access per level on a TLB miss.

### Example 5 (Scheduling Gantt charts)

**Problem.** Processes (arrival, burst): $P_1(0,8)$, $P_2(1,4)$, $P_3(2,9)$, $P_4(3,5)$. Draw the Gantt chart and find average waiting and turnaround time for FCFS, SRTF (preemptive SJF) and RR with quantum 3 (a new arrival is queued before a preempted process).

```mermaid
flowchart LR
  subgraph FCFS
    direction LR
    a1["P1 0-8"] --> a2["P2 8-12"] --> a3["P3 12-21"] --> a4["P4 21-26"]
  end
  subgraph SRTF
    direction LR
    b1["P1 0-1"] --> b2["P2 1-5"] --> b3["P4 5-10"] --> b4["P1 10-17"] --> b5["P3 17-26"]
  end
```

**Solution.** *FCFS:* completion $8,12,21,26$; $TAT=CT-AT=8,11,19,23$ (average 15.25); $WT=TAT-BT=0,7,10,18$ (average 8.75). *SRTF:* $P_1$ runs 0 to 1; $P_2$ (burst 4) arrives and preempts; after $P_2$ finishes at 5, the remaining times are $P_1=7$, $P_3=9$, $P_4=5$, so $P_4$ runs 5 to 10, then $P_1$ 10 to 17, then $P_3$ 17 to 26. $CT=17,5,26,10$; $TAT=17,4,24,7$ (average 13.0); $WT=9,0,15,2$ (average 6.5). *RR ($q=3$):* order $P_1(0\text{-}3)$, $P_2(3\text{-}6)$, $P_3(6\text{-}9)$, $P_4(9\text{-}12)$, $P_1(12\text{-}15)$, $P_2(15\text{-}16)$, $P_3(16\text{-}19)$, $P_4(19\text{-}21)$, $P_1(21\text{-}23)$, $P_3(23\text{-}26)$. $CT=23,16,26,21$; $TAT=23,15,24,18$ (average 20.0); $WT=15,11,15,13$ (average 13.5).

| Algorithm | Avg WT | Avg TAT |
|---|---|---|
| FCFS | 8.75 | 15.25 |
| SRTF | 6.50 | 13.00 |
| RR ($q=3$) | 13.50 | 20.00 |

**Interpretation.** SRTF minimises the average waiting time (it is provably optimal) but needs the burst lengths; RR gives the best response (every process starts within 12 time units here) at the price of the highest average waiting time.

### Example 6 (Semaphore traces)

**Problem.** (a) A counting semaphore $S=2$ guards two printers; processes A, B, C, D each execute $\text{wait}(S)$, use a printer, then $\text{signal}(S)$, requesting in the order A, B, C, D, and releasing in the order A, B, C, D. Trace $S$ and the blocked queue. (b) A bounded-buffer producer-consumer has $\text{empty}=3$, $\text{full}=0$, $\text{mutex}=1$; the actions are P, P, C, P, P, P (producers P, consumer C). Which action blocks?

**Solution (a).**

| Step | Action | $S$ | Blocked queue |
|---|---|---|---|
| 0 | initial | 2 | empty |
| 1 | A wait | 1 | empty |
| 2 | B wait | 0 | empty |
| 3 | C wait | -1 | C |
| 4 | D wait | -2 | C, D |
| 5 | A signal | -1 | D (C woken) |
| 6 | B signal | 0 | empty (D woken) |
| 7 | C signal | 1 | empty |
| 8 | D signal | 2 | empty |

$|S|$ equals the number of blocked processes while $S<0$; the final value 2 equals the initial value, as it must when every wait is matched by a signal.

**Solution (b).** Track $(\text{empty},\text{full})$, ignoring $\text{mutex}$, which is held only briefly: start $(3,0)$; P: $(2,1)$; P: $(1,2)$; C: $(2,1)$ [wait(full), signal(empty)]; P: $(1,2)$; P: $(0,3)$ (buffer full); the sixth action P executes $\text{wait}(\text{empty})$ with $\text{empty}=0$, giving $-1$: **the producer blocks** until a consumer signals $\text{empty}$.

### Example 7 (Banker's algorithm)

**Problem.** Five processes, three resource types with total $(10,5,7)$. Allocation and Max: $P_0$: $(0,1,0)$, $(7,5,3)$; $P_1$: $(2,0,0)$, $(3,2,2)$; $P_2$: $(3,0,2)$, $(9,0,2)$; $P_3$: $(2,1,1)$, $(2,2,2)$; $P_4$: $(0,0,2)$, $(4,3,3)$. (a) Is the state safe? (b) Should $P_1$'s request $(1,0,2)$ be granted? (c) After that grant, may $P_0$ have $(0,2,0)$?

**Solution.** Available $=(10,5,7)-(7,2,5)=(3,3,2)$. Need $=Max-Alloc$: $P_0(7,4,3)$, $P_1(1,2,2)$, $P_2(6,0,0)$, $P_3(0,1,1)$, $P_4(4,3,1)$.

(a) Safety: $Work=(3,3,2)$. $P_1$: $(1,2,2)\le Work$, run, $Work=(5,3,2)$. $P_3$: $(0,1,1)\le$, $Work=(7,4,3)$. $P_0$: $(7,4,3)\le$, $Work=(7,5,3)$. $P_2$: $(6,0,0)\le$, $Work=(10,5,5)$. $P_4$: $(4,3,1)\le$, $Work=(10,5,7)$. Safe sequence $\langle P_1,P_3,P_0,P_2,P_4\rangle$; the final $Work$ equals the total resources, a useful check.

(b) $Req=(1,0,2)\le Need_1=(1,2,2)$ and $\le Available=(3,3,2)$. Pretend: $Available=(2,3,0)$, $Alloc_1=(3,0,2)$, $Need_1=(0,2,0)$. The safety test succeeds again (for example $P_1,P_3,P_4,P_0,P_2$), so **grant**.

(c) Now $Req=(0,2,0)\le Need_0=(7,4,3)$ and $\le Available=(2,3,0)$. Pretend: $Available=(2,1,0)$, $Alloc_0=(0,3,0)$, $Need_0=(7,2,3)$. Needs $P_1(0,2,0)$, $P_2(6,0,0)$, $P_3(0,1,1)$, $P_4(4,3,1)$, $P_0(7,2,3)$: none is $\le(2,1,0)$ ($P_1$ needs 2 of the second type but only 1 is available; $P_3$ needs one of the third type, none available). **Unsafe: deny** and roll back; $P_0$ must wait.

### Example 8 (Page-replacement frame tables)

**Problem.** Reference string $1,2,3,4,1,2,5,1,2,3,4,5$. Find the faults for FIFO with 3 and 4 frames and for LRU with 3 frames.

**Solution.** `*` marks a fault; frames are in slot order.

| Policy | Frame contents after each reference | Faults |
|---|---|---|
| FIFO, 3 frames | 1\* / 1 2\* / 1 2 3\* / 4 2 3\* / 4 1 3\* / 4 1 2\* / 5 1 2\* / 5 1 2 / 5 1 2 / 5 3 2\* / 5 3 4\* / 5 3 4 | 9 |
| FIFO, 4 frames | 1\* / 1 2\* / 1 2 3\* / 1 2 3 4\* / same / same / 5 2 3 4\* / 5 1 3 4\* / 5 1 2 4\* / 5 1 2 3\* / 4 1 2 3\* / 4 5 2 3\* | 10 |
| LRU, 3 frames | 1\* / 1 2\* / 1 2 3\* / 4 2 3\* / 4 1 3\* / 4 1 2\* / 5 1 2\* / 5 1 2 / 5 1 2 / 3 1 2\* / 3 4 2\* / 3 4 5\* | 10 |

**Interpretation.** FIFO gives 9 faults with 3 frames but **10 with 4 frames**: Belady's anomaly. LRU with 4 frames gives 8 (Topic 13), so the anomaly is specific to FIFO. The 20-reference table of Topic 13 gives FIFO 15, LRU 12, OPT 9 for 3 frames.

## 7. Comparative Analysis

| Family | Formula pitfall | Typical wrong answer | Right check |
|---|---|---|---|
| CPU | CPI is weighted by instruction fraction, not by cycles | simple average of CPIs | fractions must sum to 1 |
| Pipeline | fill time $k-1$ | $S=k$ for finite $n$ | $S<k$ always |
| Cache | miss penalty added to hit time only on a miss | $AMAT=m\,t_p$ alone | $AMAT\ge t_h$ |
| Translation | offset bits from page size, frame bits from physical memory | swapping logical and physical sizes | frame number times page size plus offset |
| Scheduling | waiting time excludes execution | $WT=CT-BT$ | $WT=CT-AT-BT$ |
| Semaphores | block when $S<0$ after decrement | blocking at $S=0$ | final value equals initial |
| Banker | Need, not Max, is compared with Work | using Max | final $Work$ equals the total |
| Paging | initial loads are faults | omitting them | OPT $\ge$ distinct pages |

| Scheduling | Strength | Weakness |
|---|---|---|
| FCFS | simple, no starvation | convoy effect, long waits |
| SJF/SRTF | minimum average waiting | needs burst lengths, starves long jobs |
| RR | good response, fair | high turnaround if $q$ small or large |

## 8. Real-World Applications

- **Performance engineering:** CPI and AMAT break down where cycles go; architects use them to decide whether a larger cache or a wider pipeline pays off.
- **Capacity planning:** page-table sizes and the TLB hit ratio determine the memory overhead and translation cost of an operating system.
- **Operating-system design:** schedulers are tuned with average waiting and response times; resource managers use safety checks of the Banker type (in a simplified form) to avoid deadlock in databases and schedulers.
- **Concurrency debugging:** semaphore traces are the reasoning tool for finding lost wakeups and deadlock in producer-consumer code.
- **Examinations and interviews:** these eight families cover most numerical questions in systems courses and technical interviews.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Units. Convert GHz to ns ($2$ GHz $=0.5$ ns), KB to bytes ($1$ KB $=1024$ B in address calculations) and ms to ns before substituting. A page-fault time in milliseconds mixed with a memory time in nanoseconds is the commonest numerical blunder.

> **Watch Out:** Waiting time is $TAT-BT$, and $TAT$ is measured from **arrival**, not from time 0. In round robin state the convention for a process arriving at the instant another is preempted (new arrival first here); a different convention gives a different but equally valid chart.

> **Watch Out:** In the Banker's algorithm, compare **Need** (not Max) with Work and add the process's **Allocation** (not Need) back. Also check the request against Need and Available before running the safety test; and remember a safe state is a sufficient condition for deadlock freedom, not a prediction that deadlock will occur if the state is unsafe.

> **Watch Out:** In a page-replacement table every first reference to a page is a fault; LRU updates recency on hits while FIFO does not; and the number of frames limits the table width. For OPT, look forward from the **current** position, not from the start of the string.

## 10. Exam-Oriented Solved Problems

### Q1 (mixed CPU and Amdahl)

*A program spends 70% of its time in a routine that a new unit makes 5 times faster. What is the overall speedup, and what is the limit if the routine became infinitely fast?*

$S=\dfrac{1}{0.3+0.7/5}=\dfrac{1}{0.44}=2.27$. Limit: $1/0.3=3.33$. The unimproved 30% caps the gain.

### Q2 (pipeline with load-use hazard)

*A 5-stage pipeline with forwarding runs 10 instructions of which 2 are loads immediately followed by a dependent instruction (1 stall each). Find the cycles and the speedup over a non-pipelined machine ($10\times5$ cycles).*

Cycles $=5+10-1+2=16$; $S=50/16=3.125$.

### Q3 (cache miss rate from a target)

*L1 hit time 1 ns, miss penalty 50 ns. What miss rate keeps AMAT at or below 3 ns?*

$1+50m\le3\Rightarrow m\le0.04$, i.e. a hit rate of at least 96%.

### Q4 (EAT with a page-fault component)

*Memory 100 ns, TLB hit ratio 90% (TLB 10 ns), fault rate $10^{-5}$ per reference, fault service 8 ms. Approximate EAT.*

Translation: $0.9(110)+0.1(210)=120$ ns. The fault term is $10^{-5}\times8\times10^6\ \text{ns}=80$ ns, so $EAT\approx120+80=200$ ns (the page fault, though rare, dominates).

### Q5 (producer-consumer reasoning)

*Why must `wait(empty)` come before `wait(mutex)` in the producer?* If the producer took the mutex first and then blocked on a full buffer, the consumer could never enter its critical section to free a slot: **deadlock**.

### Q6 (LRU stack distance by table)

*Reference string $2,3,2,1,5,2,4,5,3,2,5,2$, 3 frames, LRU. Count faults.*

Frames after each reference (`*` = fault): $2^*$; $2\,3^*$; $2\,3$ (hit); $2\,3\,1^*$; $2\,5\,1^*$ (5 replaces 3, the least recently used); $2\,5\,1$ (hit on 2); $2\,5\,4^*$ (4 replaces 1); $2\,5\,4$ (hit on 5); $3\,5\,4^*$ (3 replaces 2, last used at step 6, before 4 at step 7 and 5 at step 8); $3\,5\,2^*$ (2 replaces 4); $3\,5\,2$ (hit); $3\,5\,2$ (hit). Faults at steps 1, 2, 4, 5, 7, 9, 10: **7 faults**.

## 11. Independent Practice Questions

1. A 1.5 GHz machine runs $4\times10^8$ instructions with 40% ALU (CPI 1), 35% load/store (CPI 4) and 25% branch (CPI 3). Find CPI, execution time and MIPS, and the speedup if the load/store CPI drops to 3.

2. A 6-stage pipeline has a 2 ns cycle. Find the time to execute 200 instructions, the speedup over the non-pipelined version, and the effective CPI if 10% of the instructions suffer a 3-cycle stall.

3. A 32 KB two-way set-associative cache has 64-byte blocks and 32-bit addresses. Find the tag, index and offset widths. With hit time 2 ns, miss rate 4% and miss penalty 80 ns, find AMAT.

4. Processes $P_1(0,6)$, $P_2(2,3)$, $P_3(4,1)$, $P_4(5,4)$ (arrival, burst). Draw the Gantt charts and find the average waiting time for non-preemptive SJF and for round robin with quantum 2.

5. Available $=(3,2,2)$; Allocation $P_0(1,0,0)$, $P_1(5,1,1)$, $P_2(2,1,1)$, $P_3(0,0,2)$; Max $P_0(3,2,2)$, $P_1(6,1,3)$, $P_2(3,1,4)$, $P_3(4,2,2)$. Decide whether the state is safe, giving a safe sequence if one exists.

## 12. Quick Revision Sheet

| Family | Key formulas |
|---|---|
| CPU | $T=IC\cdot CPI/f$; $CPI=\sum f_iC_i$; $MIPS=f/(CPI\cdot10^6)$; Amdahl $S=1/[(1-F)+F/s]$ |
| Pipeline | $T=(k+n-1)t$; $S=nk/(k+n-1)\to k$; $CPI=1+$stalls; branch stalls $=f_{br}f_{taken}b$ |
| Cache | $AMAT=t_h+m\,t_p$; two-level $t_{h1}+m_1(t_{h2}+m_2t_{mem})$; tag$=A-$index$-$offset |
| Translation | $p=\lfloor a/P\rfloor$, $d=a\bmod P$; $PA=fP+d$; table $=2^{m-n}e$; $EAT=h(t_{tlb}+t_m)+(1-h)(t_{tlb}+2t_m)$ |
| Scheduling | $TAT=CT-AT$; $WT=TAT-BT$; SRTF minimises average WT |
| Semaphore | wait: $S{-}{-}$, block if $S<0$; signal: $S{+}{+}$, wake if $S\le0$; $\text{empty}=N$, $\text{full}=0$, $\text{mutex}=1$ |
| Banker | $Need=Max-Alloc$; safe if some order has $Need\le Work$; request: $\le Need$, $\le Avail$, pretend and test |
| Paging | faults counted from the first load; OPT minimum; FIFO may show Belady's anomaly |

**Verified reference values:** CPI 1.8, time 0.9 s; pipeline 104 cycles, speedup 4.81; AMAT 6 ns and 4 ns; EAT 112 ns; scheduling averages FCFS 8.75/15.25, SRTF 6.5/13.0, RR 13.5/20.0 (WT/TAT); safe sequence $\langle P_1,P_3,P_0,P_2,P_4\rangle$; page faults FIFO 15, LRU 12, OPT 9.

**Traps:** units; $WT$ from arrival; Need vs Max; initial page loads count; $S<k$ for pipelines.

## 13. Further Reading and Knowledge Connections

**Connections.** Topic 1 (performance), 5 (pipelining), 8 (cache, virtual memory), 10 (scheduling), 11 (semaphores), 12 (deadlocks), 13 (paging); Topic 15 turns these numericals into runnable programs.

**Sources.**

- J. L. Hennessy and D. A. Patterson, *Computer Architecture: A Quantitative Approach* and *Computer Organization and Design* (CPI, pipeline and cache exercises).
- A. Silberschatz, P. Galvin and G. Gagne, *Operating System Concepts* (scheduling, Banker's algorithm and page-replacement exercises).
- W. Stallings, *Computer Organization and Architecture* (worked numerical problems).
