# Pipelining and Parallel Processing

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** Washing, drying and folding laundry for ten loads does not require finishing a whole load before starting the next: while load 1 is in the dryer, load 2 is already in the washer. A **pipeline** applies the same trick to instructions. Each instruction still takes the same time from start to finish, but because different instructions occupy different stages at the same moment, one instruction completes every clock cycle once the line is full. The catch is that instructions depend on each other: a later instruction may need a result that an earlier one has not produced yet, and then the line must wait (a **hazard**).

**What the topic is about.** How a processor overlaps the execution of several instructions (pipelining), how fast this makes it, what prevents the ideal speed (structural, data and control hazards), what hardware and software techniques recover the lost speed (stalling, forwarding, scheduling, branch prediction), and how true parallel hardware (SIMD, MIMD, multicore) extends the idea.

**Why it matters.** Pipelining is the main reason that processors complete close to one instruction per cycle at high clock rates. It turns the long multi-cycle instruction of Topics 3 and 4 into a steady flow, so it directly lowers CPI in the performance equation of Topic 1, $T=\text{IC}\times\text{CPI}\times\tau$.

**The problem it addresses.** In the multi-cycle processor of Topic 3 most hardware is idle most of the time: while the ALU computes, the instruction-fetch unit waits. Pipelining keeps every unit busy by letting each work on a different instruction.

**Prerequisites.** The instruction cycle and datapath (Topics 2 to 4), CPI and speedup (Topic 1), registers and multiplexers.

**Overview.**

```mermaid
flowchart TD
    P["Pipelining and parallel processing"]
    P --> A["Pipeline structure<br/>5 stages, pipeline registers, clock"]
    P --> B["Performance<br/>latency, throughput, speedup, efficiency"]
    P --> C["Hazards<br/>structural, data, control"]
    P --> D["Remedies<br/>stall, forwarding, scheduling, prediction"]
    P --> E["Parallel processing<br/>Flynn, Amdahl"]
    A --> B
    C --> D
    D --> B
    B --> E
```

The structure sets the ideal speed, hazards reduce it, the remedies win some of it back, and parallel hardware extends beyond one pipeline.

## 2. Fundamental Concepts and Definitions

### 2.1 Instruction-Level Parallelism and Pipeline Stages

**Definition.** **Instruction-level parallelism (ILP)** is the overlap of the execution of several instructions from one program. **Pipelining** is the simplest form of ILP: the instruction cycle is cut into $k$ stages, each handled by its own hardware, separated by **pipeline registers** that hold the values passed from one stage to the next.

**Intuition.** An assembly line: each worker does one small job and passes the work along, so many items are in progress at once.

**Purpose and significance.** A program is a sequence, but most consecutive instructions are largely independent, so parts of them can run at the same time. Pipelining exploits this to raise throughput without a faster logic technology.

**Detailed explanation.** We use the classic five-stage pipeline.

| Stage | Name | Work done |
|---|---|---|
| IF | Instruction fetch | read the instruction at PC, $PC\leftarrow PC+4$ |
| ID | Instruction decode / register read | decode, read source registers, detect hazards |
| EX | Execute | ALU operation, compute address, evaluate branch condition |
| MEM | Memory access | load reads, store writes the data memory |
| WB | Write back | write the result into the destination register |

**Types and classifications.** By depth: shallow (3 to 5 stages), deep ("superpipelined", 10 to 30 stages). By issue: **scalar** (at most one instruction per cycle) and **superscalar** (several per cycle) *(supplementary)*. By ordering: **in-order** and **out-of-order**.

**Technical formulation.** If stage $i$ takes $\tau_i$ the pipeline clock is $\max_i\tau_i+d$ (Section 4.2), and in the ideal case one instruction completes per clock. Example: five stages of 10 ns each with $d=0$ give one result every 10 ns instead of every 50 ns.

**Short example.** While $I_1$ executes in EX, $I_2$ is being decoded in ID and $I_3$ fetched in IF.

**Visual representation.**

```mermaid
flowchart LR
  IF["IF<br/>fetch"] --> R1["IF/ID<br/>register"] --> ID["ID<br/>decode, read regs"]
  ID --> R2["ID/EX<br/>register"] --> EX["EX<br/>ALU"]
  EX --> R3["EX/MEM<br/>register"] --> MEM["MEM<br/>data memory"]
  MEM --> R4["MEM/WB<br/>register"] --> WB["WB<br/>write register"]
```

The diagram shows hardware, not time: each stage always has its own unit, and a pipeline register is a bank of flip-flops that captures the stage output at every clock edge. Because every stage works on a different instruction in the same cycle, the stage hardware must not be shared (this is what the structural-hazard discussion in Section 2.4 is about).

**Practical relevance.** Essentially all modern processors, from microcontrollers (3 stages) to server cores, are pipelined.

### 2.2 Overlapped Execution and the Clock Cycle

**Definition.** A **space-time diagram** shows time across and instructions down; the cell shows which stage the instruction occupies in that cycle. The **pipeline clock cycle** is the common period of all stages.

**Intuition.** The diagram is a timetable: each instruction is a train that moves one station per tick, one tick behind the train in front.

**Purpose and significance.** It makes overlaps, fill time and stalls visible, and it is the standard way to count cycles in examinations.

**Detailed explanation.** In a non-pipelined machine instruction $I_2$ would start only after $I_1$ finished (cycle 6 below). In the pipeline it starts one cycle later.

| Instr | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| $I_1$ | IF | ID | EX | MEM | WB | | | |
| $I_2$ | | IF | ID | EX | MEM | WB | | |
| $I_3$ | | | IF | ID | EX | MEM | WB | |
| $I_4$ | | | | IF | ID | EX | MEM | WB |

From cycle 5 on, all five stages are busy (the pipeline is **full**) and one instruction completes per cycle. The first four cycles are the **fill** time.

**Types and classifications.** A pipeline is **balanced** if all stages take about the same time; otherwise the slowest stage (the bottleneck) sets the clock.

**Mathematical or technical formulation.** All stages share one clock, so the cycle time must accommodate the slowest stage plus the register overhead:

$$\tau_{pipe} = \max_i \tau_i + d$$

where $\tau_i$ is the delay of stage $i$ and $d$ is the setup and propagation delay of a pipeline register. A non-pipelined machine has one cycle of length $T_{seq}=\sum_i\tau_i$ (no register overhead). Pipelining therefore works best when stages are **balanced**; one slow stage sets the clock for all. Example: stages of $10,8,12,9,11$ ns with $d=1$ give $\tau_{pipe}=13$ ns against $T_{seq}=50$ ns.

**Short example.** Four instructions finish in 8 cycles in the table above instead of $4\times5=20$.

**Visual representation.** The table above; it is also produced by the program of Section 5.1 for any instruction sequence.

**Practical relevance.** Designers balance the stages (for example by splitting a slow stage in two) to lower $\tau_{pipe}$.

### 2.3 Pipeline Performance Measures

**Definition.**

| Measure | Definition |
|---|---|
| **Latency** | time for one instruction to pass through the whole pipeline $=k\,\tau_{pipe}$ |
| **Throughput** | instructions completed per unit time, ideally $1/\tau_{pipe}$ |
| **Speedup** $S$ | time without pipelining divided by time with pipelining |
| **Efficiency** $E$ | fraction of the $k$ stages' time that is used $=S/k$ |

**Intuition.** Latency is how long one load of laundry takes; throughput is how many loads come out per hour. Pipelining improves the second, not the first.

**Purpose and significance.** These measures allow pipelines to be compared with each other and with unpipelined machines.

**Detailed explanation.** Note that pipelining improves throughput, **not** latency: a single instruction is no faster (usually slightly slower, due to register overhead).

**Types and classifications.** Ideal measures (no hazards) and practical measures (with stalls).

**Mathematical or technical formulation.** Take $n$ instructions, $k$ stages and equal stage time $\tau$ (ignoring register overhead).

$$S=\frac{T_{seq}}{T_{pipe}}=\frac{n\,k}{k+n-1},\qquad E=\frac{S}{k}=\frac{n}{k+n-1},\qquad \text{Throughput}=\frac{n}{(k+n-1)\tau}$$

Here $n$ is the number of instructions, $k$ the number of stages and $\tau$ the clock period. The derivation is in Section 4.1. As $n\to\infty$: $S\to k$, $E\to1$, throughput $\to 1/\tau$. Example: $k=5$, $n=4$ gives $S=20/8=2.5$.

**Short example.** For $k=5$: $n=10$ gives $S=3.57$, $n=100$ gives $S=4.81$ (Section 5.2).

**Visual representation.**

```mermaid
flowchart LR
    I["Ideal"] -->|"stalls, imbalance, register overhead"| R["Real"]
    I --> I1["CPI = 1, S = k"]
    R --> R1["CPI = 1 + stalls per instruction,<br/>S = k / (1 + s) at best"]
```

Real pipelines fall short of the ideal through three losses: stalls (hazards), imbalance of stages and the register overhead $d$.

**Practical relevance.** The speedup formula is the standard quantitative answer to "how good is this pipeline?".

### 2.4 Pipeline Hazards

**Definition.** A **hazard** is a situation that prevents the next instruction from executing in its assigned cycle. The simplest remedy is a **stall** (a **bubble**): the dependent instruction and all those behind it wait, while bubbles flow down the pipeline.

**Intuition.** The assembly line stops because a part is missing (data), two workers need the same tool (resource), or the line was sent the wrong way (branch).

**Purpose and significance.** Hazards are the reason real CPI exceeds 1; understanding them is the core of pipeline design and of examinations on this topic.

**Detailed explanation and types.**

```mermaid
flowchart TD
  H["Pipeline hazards"] --> S["Structural<br/>resource conflict"]
  H --> D["Data<br/>dependence on a result"]
  H --> C["Control<br/>branch changes PC"]
  D --> RAW["RAW<br/>true dependence"]
  D --> WAR["WAR<br/>anti dependence"]
  D --> WAW["WAW<br/>output dependence"]
```

*Structural hazards.* Two instructions need the same hardware in the same cycle. Example: with a **single memory port**, the IF of a later instruction collides with the MEM of a `LW`/`SW`. Remedies: separate instruction and data memories (caches), or stall one cycle. Cost without remedy: one stall for every load and store.

*Data hazards (instruction dependency and data dependency).* An **instruction dependency** exists when one instruction needs something produced by another. When the two are close enough to overlap, it becomes a data hazard. Three kinds, named after the order of access that must be preserved:

| Hazard | Meaning | Example | In a 5-stage in-order pipeline |
|---|---|---|---|
| **RAW** (read after write) | true dependence: reads a value an earlier instruction writes | `ADD R3,R1,R2` then `SUB R4,R3,R5` | the only hazard that occurs |
| **WAR** (write after read) | anti-dependence: writes a register an earlier instruction still has to read | `SUB R4,R3,R5` then `ADD R3,R1,R2` | cannot occur (reads happen in ID, early) |
| **WAW** (write after write) | output dependence: two writes to the same register | `ADD R3,...` then `SUB R3,...` | cannot occur (all write in WB, in order) |

WAR and WAW arise in out-of-order or multi-cycle (e.g. floating-point) pipelines. They are **name** dependences, removable by register renaming, whereas RAW is a genuine flow of data.

*Why RAW stalls.* In `ADD R3,R1,R2` followed immediately by `SUB R4,R3,R5`, the sum is computed in EX but written to the register file only in WB, three cycles after the `ADD` entered ID. If `SUB` reads $R_3$ in its own ID, one cycle after the `ADD`'s ID, it sees the old value. Without further hardware `SUB` must wait until the `ADD` has written it (register file written in the first half of WB and read in the second half of the same cycle): **2 stall cycles** for back-to-back dependence.

*Control hazards.* A branch changes the PC, but the pipeline has already fetched the next sequential instructions before the branch is resolved in EX. If the branch is taken, those instructions are wrong and are **flushed**; each lost cycle is a **branch penalty** (2 cycles when the condition is resolved in EX, as in our model).

**Technical formulation.** Every stall adds one cycle in which no instruction completes. With $s_{tot}$ stall cycles in a program of $n$ instructions (Section 4.3): $T_{pipe}=(k+n-1+s_{tot})\tau$ and $\text{CPI}\approx1+s_{tot}/n$.

**Short example.** `LW R1,0(R2)` followed by `ADD R3,R1,R4` is a load-use RAW hazard; `BEQ` followed by wrongly fetched instructions is a control hazard.

**Visual representation.** The classification tree above; the stall patterns are drawn in Section 6.

**Practical relevance.** Compilers schedule code to avoid hazards; hardware has hazard-detection units, forwarding paths and branch predictors.

### 2.5 Methods to Reduce Stalls

**Definition.** Techniques that remove or hide hazard stalls: **stalling** (interlock), **forwarding** (bypassing), **instruction scheduling** and **branch handling** (prediction, delayed branches).

**Intuition.** Instead of waiting for the part to be delivered by the slow route, hand it over directly (forwarding); or give the worker something else to do meanwhile (scheduling); or guess which way the line will go (prediction).

**Purpose and significance.** Together they bring the CPI of a real pipeline close to 1.

**Detailed explanation.**

*Stalling (interlock).* A **hazard detection unit** compares the destination register of instructions ahead with the source registers of the instruction in ID and holds the IF and ID stages (inserting bubbles into EX) until the data is in the register file. Correct but slow: 2 cycles per back-to-back RAW.

*Forwarding (bypassing).* The result already exists at the end of EX (ALU result) or end of MEM (loaded data); only the register file is late. **Forwarding** adds paths from the EX/MEM and MEM/WB pipeline registers back to the ALU inputs through multiplexers.

```mermaid
flowchart LR
  EX["EX stage<br/>ALU"] --> EM["EX/MEM register"]
  EM --> MEM["MEM stage"] --> MW["MEM/WB register"]
  EM -->|"forward ALU result"| MUX["ALU input<br/>multiplexers"]
  MW -->|"forward load data or older result"| MUX
  RF["Register file value"] --> MUX
  MUX --> EX
```

The **forwarding unit** checks: if `EX/MEM.RegWrite` and `EX/MEM.Rd` equals a source register of the instruction in EX, take the ALU input from EX/MEM (the newest value); else if the same holds for MEM/WB, take it from MEM/WB; otherwise use the register-file value.

Forwarding removes the stall for an ALU result consumed by the very next instruction (**0 stalls**). It cannot remove the **load-use hazard**: loaded data exists only at the end of MEM, so a consumer in the next slot would need it at the start of its EX, one cycle earlier. The hazard detection unit inserts **exactly 1 stall** if the instruction in EX is a load whose destination is a source of the instruction in ID.

| Dependence (consumer right behind producer) | Stalls without forwarding | Stalls with forwarding |
|---|---|---|
| ALU result $\to$ next instruction | 2 | 0 |
| Load $\to$ next instruction (load-use) | 2 | 1 |

*Instruction scheduling.* The compiler **reorders independent instructions** into the slot after a load so that no stall is needed. Example (each load result used immediately costs a stall):

```text
LW  R1,0(R2)         LW  R1,0(R2)
ADD R3,R1,R4         LW  R5,4(R2)
LW  R5,4(R2)   -->   ADD R3,R1,R4
SUB R6,R5,R7         SUB R6,R5,R7
(2 load-use stalls)  (0 stalls)
```

The reordering preserves all true dependences (each consumer is still after its producer).

*Branch handling (conceptual).*

| Technique | Idea | Cost |
|---|---|---|
| Stall | stop fetching until the branch is resolved | penalty on every branch |
| Predict not taken | keep fetching sequentially, flush if taken | penalty only when taken |
| Predict taken | fetch from the target, flush if not taken | needs the target early |
| **Delayed branch** | execute the instruction(s) after the branch regardless, compiler fills the slot with useful work | no flush, slot sometimes wasted |
| Dynamic prediction (*Supplementary*) | hardware remembers each branch's past outcome (history bits) to predict | accuracy above 90% typical, needs extra hardware |

**Types and classifications.** Hardware methods (interlock, forwarding, prediction) and software methods (scheduling, delay-slot filling).

**Mathematical or technical formulation.** The effect of branches on CPI is

$$\text{CPI}=1+f_b\cdot p\cdot \text{penalty}$$

where $f_b$ is the fraction of instructions that are branches, $p$ is the probability that a branch is mispredicted (under predict-not-taken, the probability it is taken) and the penalty is in cycles. Example: $f_b=0.2$, $p=0.6$, penalty $=2$ gives $\text{CPI}=1.24$.

**Short example.** `LW R1; ADD R3,R1,R4`: with forwarding, one bubble; after scheduling an independent instruction in between, none.

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> SNT
    SNT: Strongly not taken (0)
    WNT: Weakly not taken (1)
    WT: Weakly taken (2)
    ST: Strongly taken (3)
    SNT --> SNT: not taken
    SNT --> WNT: taken
    WNT --> SNT: not taken
    WNT --> WT: taken
    WT --> WNT: not taken
    WT --> ST: taken
    ST --> WT: not taken
    ST --> ST: taken
```

A two-bit saturating counter *(supplementary)*: predict taken in states 2 and 3. One surprising outcome moves the counter but does not flip the prediction from a strong state, so a loop-exit branch is mispredicted only once per loop, not twice (Section 5.3).

**Practical relevance.** Forwarding and branch prediction are in every modern CPU; scheduling is done by every optimising compiler.

### 2.6 Parallel Processing Overview

**Definition.** **Parallel processing** means executing several computations at the same time, on **replicated hardware**. **Flynn's taxonomy** classifies machines by the number of instruction streams and data streams.

**Intuition.** Pipelining is one assembly line with many workers in sequence; parallel processing is many assembly lines side by side.

**Purpose and significance.** Pipelining is limited by the number of stages; replicated hardware scales with the number of units, subject to the serial fraction of the work.

**Detailed explanation.**

| | Pipelining | Parallel processing |
|---|---|---|
| Kind of parallelism | temporal: overlap in time, different stages | spatial: several complete units at once |
| Hardware | one pipeline, stages used by different instructions | multiple ALUs, cores or processors |
| Speedup limit | number of stages $k$ | number of units $p$ (and the serial fraction) |
| Main obstacles | hazards, unbalanced stages | communication, synchronisation, serial code |

**Types and classifications (Flynn).**

| Class | Instruction streams | Data streams | Example |
|---|---|---|---|
| SISD | 1 | 1 | classic uniprocessor (a pipelined CPU is still SISD) |
| SIMD | 1 | many | vector units, GPU lanes (one instruction on many data) |
| MISD | many | 1 | rare, fault-tolerant systems |
| MIMD | many | many | multicore CPUs, clusters |

**Mathematical or technical formulation.** *(Supplementary)* **Amdahl's law:** if a fraction $f$ of the work can be parallelised over $p$ units, the speedup is

$$S=\frac{1}{(1-f)+f/p}\ \le\ \frac{1}{1-f}$$

where $1-f$ is the serial fraction that no number of units can accelerate (derived in Section 4.5). Example: $f=0.9$, $p=8$: $S=4.71$.

**Short example.** A vector add of 1000 elements on a SIMD unit with 8 lanes needs about 125 instructions instead of 1000.

**Visual representation.**

```mermaid
flowchart TD
    F["Flynn's taxonomy"]
    F --> SISD["SISD<br/>1 instruction, 1 data"]
    F --> SIMD["SIMD<br/>1 instruction, many data"]
    F --> MISD["MISD<br/>many instructions, 1 data"]
    F --> MIMD["MIMD<br/>many instructions, many data"]
    SISD --> E1["pipelined uniprocessor"]
    SIMD --> E2["vector unit, GPU"]
    MIMD --> E3["multicore, cluster"]
```

**Practical relevance.** Every phone and laptop is MIMD (several cores), each core is pipelined, and each core also contains SIMD units.

## 3. Detailed Theory and Working Mechanisms

### 3.1 Pipelined datapath with hazard control

Each pipeline register carries the data *and* the control signals of the instruction that is in the next stage, so that the right operation happens in each stage. Two extra units watch the registers:

- The **forwarding unit** sits beside EX. It compares the source registers of the instruction in EX with the destination registers held in EX/MEM and MEM/WB, and steers the ALU-input multiplexers: from EX/MEM if the newest match is there, otherwise from MEM/WB, otherwise from the register file. A write to register $R_0$ (hard-wired zero in MIPS-style machines) is never forwarded.
- The **hazard detection unit** sits beside ID. If the instruction in EX is a load whose destination equals a source of the instruction in ID, it holds the PC and the IF/ID register for one cycle and inserts a bubble (all control signals zero) into ID/EX.

```mermaid
flowchart LR
    IF["IF"] --> FD["IF/ID"] --> ID["ID"] --> DE["ID/EX"] --> EX["EX"] --> EM["EX/MEM"] --> MEM["MEM"] --> MW["MEM/WB"] --> WB["WB"]
    HD["Hazard detection unit"] -.->|"stall PC, IF/ID, bubble into ID/EX"| FD
    FW["Forwarding unit"] -.->|"select ALU inputs"| EX
    EM -.->|"Rd, RegWrite"| FW
    MW -.->|"Rd, RegWrite"| FW
    DE -.->|"MemRead, Rt"| HD
```

The solid path is the instruction flow; the dotted arrows are control: the hazard unit freezes the front of the pipeline, and the forwarding unit chooses where the ALU gets its operands.

### 3.2 Control hazards in more detail

The branch condition is resolved in EX, so two instructions behind the branch have been fetched by then. With **predict-not-taken**, they are simply allowed to continue, and if the branch is taken they are **flushed** (turned into bubbles). The penalty is thus 2 cycles, on taken branches only. Resolving the branch earlier (a comparator in ID) reduces the penalty to 1 cycle; a **delayed branch** hides it with an instruction that always executes; a **branch predictor** (Section 2.5) guesses the direction and also the target (via a branch-target buffer) *(supplementary)*.

```mermaid
flowchart TD
    B["Branch fetched"] --> P{"Predict taken?"}
    P -- "no" --> N["Fetch sequential instructions"]
    P -- "yes" --> T["Fetch from target"]
    N --> R["Branch resolved in EX"]
    T --> R
    R --> C{"Prediction correct?"}
    C -- "yes" --> OK["No penalty"]
    C -- "no" --> F["Flush wrong-path instructions, penalty cycles, refetch"]
```

### 3.3 Why deeper pipelines do not scale freely *(supplementary)*

Splitting stages shortens $\tau_{pipe}$ but (i) the register overhead $d$ does not shrink, so the gain per extra stage falls, (ii) hazard and branch penalties are measured in cycles and grow with depth, so CPI rises, and (iii) power rises. Processors with 20 or more stages (some designs of the early 2000s) were followed by shallower, wider designs.

### 3.4 Assumptions and limitations

- The five-stage model assumes one cycle per stage, a register file written in the first half and read in the second half of a cycle, and branches resolved in EX.
- Memory is assumed to respond within one cycle (caches; Topic 8); a cache miss stalls the whole pipeline.
- Only in-order, single-issue execution is modelled; superscalar and out-of-order execution add renaming, reorder buffers and WAR/WAW handling.
- The performance formulas assume a large number of instructions for the limit values.

## 4. Mathematical Foundations and Derivations

### 4.1 Speedup, efficiency and throughput of an ideal pipeline

**Statement.**

$$S=\frac{nk}{k+n-1},\qquad E=\frac{n}{k+n-1},\qquad \text{Throughput}=\frac{n}{(k+n-1)\tau}.$$

**Origin and intuition.** The first instruction needs the whole pipeline length to complete; every later instruction completes one cycle after its predecessor.

**Symbols.** $n$ instructions, $k$ stages, $\tau$ stage time (clock period), $T_{seq}$ and $T_{pipe}$ the total times.

**Assumptions.** Equal stage times, no hazards, register overhead ignored.

**Derivation.**

1. Without pipelining, each instruction takes $k\tau$, so $T_{seq}=n\,k\,\tau$.
2. With pipelining, the first instruction needs $k$ cycles to leave the pipeline.
3. After that, one instruction completes per cycle, so the remaining $n-1$ need $n-1$ more cycles: $T_{pipe}=(k+n-1)\,\tau$.
4. Dividing: $S=T_{seq}/T_{pipe}=nk/(k+n-1)$.
5. Efficiency is speedup per stage: $E=S/k=n/(k+n-1)$.
6. Throughput is the number of instructions divided by time: $n/T_{pipe}$.

**Interpretation.** As $n\to\infty$: $S\to k$, $E\to1$, throughput $\to 1/\tau$. So the **maximum speedup equals the number of stages**; short programs (small $n$) do not reach it because of the fill time.

**Worked example.** $k=5$, $n=4$: $S=20/8=2.5$ (the 8-cycle table of Section 2.2). For $n=100$: $S=500/104=4.81$; for $n=1000$: $4.98$.

### 4.2 Clock period and speedup with unbalanced stages

**Statement.** $\tau_{pipe}=\max_i\tau_i+d$ and, for large $n$, $S_\infty=T_{seq}/\tau_{pipe}$ with $T_{seq}=\sum\tau_i$.

**Derivation.** All stages work in lock step, so each cycle must be long enough for the slowest stage and the register that follows. The unpipelined machine needs $\sum_i\tau_i$ per instruction. For large $n$ the pipeline completes one instruction per $\tau_{pipe}$.

**Interpretation.** $S_\infty$ equals $k$ only if $\tau_i=\tau$ for all $i$ and $d=0$.

**Worked example.** Stages $10,8,12,9,11$ ns and $d=1$: $\tau_{pipe}=13$, $T_{seq}=50$, $S_\infty=3.85$ (below $k=5$).

### 4.3 Stalls, CPI and speedup

**Statement.** With $s_{tot}$ stall cycles,

$$T_{pipe}=(k+n-1+s_{tot})\,\tau,\qquad \text{CPI}_{pipe}=1+\frac{s_{tot}}{n}\ \ (n\text{ large}),\qquad S\approx\frac{k}{1+s}$$

where $s$ is the average number of stall cycles per instruction.

**Derivation.** Each stall inserts one cycle in which no instruction completes, so it adds $\tau$ to the total. Dividing by $n$ for large $n$ (where $k-1$ is negligible) gives $T_{pipe}/n\approx(1+s)\tau$, and the unpipelined time per instruction is $k\tau$, so $S\approx k/(1+s)$.

| | Ideal pipeline | Practical pipeline |
|---|---|---|
| Stages | perfectly balanced | slowest stage sets the clock, $d$ added |
| Instructions | independent | dependences cause stalls |
| CPI | 1 | $1+$ stalls per instruction |
| Speedup | $k$ | $<k$ ($k/(1+s)$ with clock effects) |
| Branches | no cost | flushed instructions |

**Worked example.** 6 stalls in 5 instructions: $T=(5+5-1+6)=15$ cycles, CPI $=3.0$, speedup over 25 cycles $=1.67$ (Section 6, Example 1).

### 4.4 Branch penalty

**Statement.** $\text{CPI}=1+f_b\,p\,\text{penalty}$.

**Derivation.** A fraction $f_b$ of instructions are branches; a fraction $p$ of those are mispredicted and each costs the penalty in cycles. The expected stall per instruction is the product $f_b\,p\,\text{penalty}$.

**Worked example.** $f_b=0.2$, penalty 2: with $p=0.6$ (predict not taken, 60% taken) $\text{CPI}=1.24$; with $p=0.1$ (a 90% accurate predictor) $\text{CPI}=1.04$, so the better predictor makes the machine $1.24/1.04=1.19$ times faster.

### 4.5 Amdahl's law *(supplementary)*

**Statement.** If a fraction $f$ of the execution time is accelerated by a factor $p$:

$$S=\frac{1}{(1-f)+f/p}.$$

**Derivation.**

1. Let the original time be 1. The serial part takes $1-f$ and is unchanged.
2. The parallel part takes $f$ on one unit and $f/p$ on $p$ units.
3. New time $=(1-f)+f/p$, so the speedup is its reciprocal.
4. As $p\to\infty$, $f/p\to0$ and $S\to1/(1-f)$.

**Interpretation.** The serial fraction caps the benefit: for $f=0.9$ the limit is $10$ no matter how many processors are used.

**Worked example.** $f=0.9$: $p=2$: $1.82$; $p=8$: $4.71$; $p=64$: $8.77$; $p=1024$: $9.91$ (Section 5.2).


## 5. Executable Models (Python)

### 5.1 Pipeline timing with hazards

The simulator places each instruction in the earliest ID slot allowed by the hazard rules (forwarding on or off), counts total cycles and prints the space-time diagram (`F`=IF, `D`=ID, `X`=EX, `M`=MEM, `W`=WB, a star marks a repeated, stalled cycle).

**Pseudocode.**

```text
ID[i] <- ID[i-1] + 1       (+ branch penalty after a branch)
for each source register r produced earlier at ID cycle p:
    no forwarding: need <- p + 3        (producer's WB cycle)
    forwarding, load producer: need <- p + 2   (one bubble)
    forwarding, ALU producer:  need <- p + 1   (no bubble)
    ID[i] <- max(ID[i], need)
total cycles <- ID[last] + 3            (EX, MEM, WB follow)
```

```python
def simulate(prog, forwarding, branch_penalty=0):
    """prog: list of (text, dest, sources, kind); kind is
    'lw', 'alu' or 'br'. Returns (total cycles, ID cycles)."""
    ready, ids, prev, extra = {}, [], 1, 0
    for text, dest, srcs, kind in prog:
        s = prev + 1 + extra            # earliest ID cycle
        for r in srcs:
            if r in ready:
                p, pk = ready[r]        # producer's ID cycle
                if not forwarding:
                    need = p + 3        # wait for its WB
                elif pk == "lw":
                    need = p + 2        # load-use: 1 bubble
                else:
                    need = p + 1        # forwarded: no bubble
                s = max(s, need)
        ids.append(s)
        prev = s
        extra = branch_penalty if kind == "br" else 0
        if dest:
            ready[dest] = (s, kind)
    return ids[-1] + 3, ids            # WB is 3 cycles after ID

def diagram(prog, ids):
    """Space-time diagram. F=IF D=ID X=EX M=MEM W=WB, * = repeat."""
    total = ids[-1] + 3
    print(f"{'instr':<14}" + "".join(f"{c:>3}" for c in
                                     range(1, total + 1)))
    f_prev, last = None, None
    for (text, *_), l in zip(prog, ids):
        f = 2 if f_prev is None else last + 1
        s = 1 if f_prev is None else f_prev
        row = {}
        for c in range(s, f):
            row[c] = "F" if c == s else "F*"
        for c in range(f, l + 1):
            row[c] = "D" if c == f else "D*"
        for c, n in zip(range(l + 1, l + 4), "XMW"):
            row[c] = n
        print(f"{text:<14}" + "".join(f"{row.get(c, ''):>3}"
                                      for c in range(1, total + 1)))
        f_prev, last = f, l

P1 = [("LW  R1,0(R2)", "R1", ["R2"], "lw"),
      ("ADD R3,R1,R4", "R3", ["R1", "R4"], "alu"),
      ("SUB R5,R3,R6", "R5", ["R3", "R6"], "alu"),
      ("AND R7,R5,R8", "R7", ["R5", "R8"], "alu"),
      ("OR  R9,R1,R10", "R9", ["R1", "R10"], "alu")]
for fw in (True, False):
    total, ids = simulate(P1, fw)
    print("== forwarding", fw, "total cycles", total, "ID", ids)
    diagram(P1, ids)

P2 = [("LW  R1,0(R2)", "R1", ["R2"], "lw"),
      ("ADD R3,R1,R4", "R3", ["R1", "R4"], "alu"),
      ("LW  R5,4(R2)", "R5", ["R2"], "lw"),
      ("SUB R6,R5,R7", "R6", ["R5", "R7"], "alu")]
P3 = [P2[0], P2[2], P2[1], P2[3]]        # reordered
print("== scheduling (forwarding on)")
print("original :", simulate(P2, True)[0], "cycles")
print("reordered:", simulate(P3, True)[0], "cycles")

P4 = [("ADD R3,R1,R2", "R3", ["R1", "R2"], "alu"),
      ("SUB R4,R3,R5", "R4", ["R3", "R5"], "alu"),
      ("AND R6,R3,R4", "R6", ["R3", "R4"], "alu"),
      ("OR  R7,R3,R6", "R7", ["R3", "R6"], "alu")]
print("== forwarding chain")
for fw in (True, False):
    print("forwarding", fw, simulate(P4, fw)[0], "cycles")
```

Output:

```text
== forwarding True total cycles 10 ID [2, 4, 5, 6, 7]
instr           1  2  3  4  5  6  7  8  9 10
LW  R1,0(R2)    F  D  X  M  W               
ADD R3,R1,R4       F  D D*  X  M  W         
SUB R5,R3,R6          F F*  D  X  M  W      
AND R7,R5,R8                F  D  X  M  W   
OR  R9,R1,R10                  F  D  X  M  W
== forwarding False total cycles 15 ID [2, 5, 8, 11, 12]
instr           1  2  3  4  5  6  7  8  9 10 11 12 13 14 15
LW  R1,0(R2)    F  D  X  M  W                              
ADD R3,R1,R4       F  D D* D*  X  M  W                     
SUB R5,R3,R6          F F* F*  D D* D*  X  M  W            
AND R7,R5,R8                   F F* F*  D D* D*  X  M  W   
OR  R9,R1,R10                           F F* F*  D  X  M  W
== scheduling (forwarding on)
original : 10 cycles
reordered: 8 cycles
== forwarding chain
forwarding True 8 cycles
forwarding False 14 cycles
```

The first diagram is the worked example of Section 6 with forwarding (10 cycles); the second shows what happens without it (15 cycles: each of the three dependent instructions waits two cycles and the instruction behind it is held in IF). The scheduling run confirms that reordering two instructions saves 2 cycles (10 to 8), and the last run shows a chain of RAW dependences costing 0 stalls with forwarding ($k+n-1=8$ cycles) and 6 stalls without (14 cycles). Edge cases handled: an instruction independent of all earlier ones never waits, a producer far enough ahead causes no stall, and `branch_penalty` delays the instruction after a branch. Complexity: one pass over $n$ instructions with $O(1)$ work per source register: $O(n)$ time, $O(r)$ space for $r$ registers.

### 5.2 Speedup, CPI and Amdahl's law

```python
def speedup(n, k):
    """Ideal pipeline, equal stages, no hazards."""
    return n * k / (k + n - 1)

print("ideal speedup, k = 5")
for n in (4, 10, 100, 1000, 10**6):
    s = speedup(n, 5)
    print(f"  n={n:8d}  S={s:.3f}  E={s/5:.3f}")

# clock period with unbalanced stages (Q1)
st, d, n = [10, 8, 12, 9, 11], 1, 100
tau, tseq = max(st) + d, sum(st)
tp = (len(st) + n - 1) * tau
print(f"tau={tau} ns  Tseq={tseq} ns  Tpipe={tp} ns")
print(f"S={n*tseq/tp:.2f}  limit={tseq/tau:.2f}  "
      f"E={n*tseq/tp/5:.2f}")
print(f"throughput={n/tp*1000:.0f} MIPS  latency={5*tau} ns")

# worked example 1: CPI, speedup over 25 cycles, efficiency
for name, cyc in (("ideal", 9), ("forwarding", 10), ("none", 15)):
    print(f"{name:11s} cycles={cyc:2d} CPI={cyc/5:.2f} "
          f"S={25/cyc:.2f} E={25/cyc/5:.2f}")

# Q2: CPI with load-use and branch stalls
lu = 0.25 * 0.40 * 1
br = 0.20 * 0.60 * 2
cpi = 1 + lu + br
print(f"stalls/instr: load-use {lu:.2f} branch {br:.2f}")
print(f"CPI={cpi:.2f}  time={cpi*13:.2f} ns  S={50/(cpi*13):.2f}")

# branch CPI for two predictors (f_b = 0.2, penalty 2)
for name, p in (("predict not taken, 60% taken", 0.6),
                ("dynamic, 90% accurate", 0.1)):
    print(f"{name}: CPI = {1 + 0.2 * p * 2:.2f}")
print("ratio %.2f" % ((1 + 0.2 * 0.6 * 2) / (1 + 0.2 * 0.1 * 2)))

# structural hazard: one memory port, 30% loads/stores
print("one memory port: CPI = %.2f" % (1 + 0.30 * 1))

def amdahl(f, p):
    return 1 / ((1 - f) + f / p)

print("Amdahl f=0.9, p=8: S=%.2f limit=%.0f" %
      (amdahl(0.9, 8), 1 / 0.1))
f = (1 - 1 / 6) / (1 - 1 / 8)      # S=6 on p=8
print("f for S=6 on 8 processors: %.3f, limit %.1f" %
      (f, 1 / (1 - f)))
print("check:", round(amdahl(f, 8), 3))
for p in (2, 8, 64, 1024):
    print(f"  f=0.9 p={p:5d} S={amdahl(0.9, p):.2f}")
```

Output:

```text
ideal speedup, k = 5
  n=       4  S=2.500  E=0.500
  n=      10  S=3.571  E=0.714
  n=     100  S=4.808  E=0.962
  n=    1000  S=4.980  E=0.996
  n= 1000000  S=5.000  E=1.000
tau=13 ns  Tseq=50 ns  Tpipe=1352 ns
S=3.70  limit=3.85  E=0.74
throughput=74 MIPS  latency=65 ns
ideal       cycles= 9 CPI=1.80 S=2.78 E=0.56
forwarding  cycles=10 CPI=2.00 S=2.50 E=0.50
none        cycles=15 CPI=3.00 S=1.67 E=0.33
stalls/instr: load-use 0.10 branch 0.24
CPI=1.34  time=17.42 ns  S=2.87
predict not taken, 60% taken: CPI = 1.24
dynamic, 90% accurate: CPI = 1.04
ratio 1.19
one memory port: CPI = 1.30
Amdahl f=0.9, p=8: S=4.71 limit=10
f for S=6 on 8 processors: 0.952, limit 21.0
check: 6.0
  f=0.9 p=    2 S=1.82
  f=0.9 p=    8 S=4.71
  f=0.9 p=   64 S=8.77
  f=0.9 p= 1024 S=9.91
```

The numbers are the ones used in Sections 4.1 to 4.5 and in the solved problems: the ideal speedup approaches $k=5$ slowly (4.81 at $n=100$); the unbalanced pipeline reaches only $3.70$; the CPI and branch figures match $1.34$ and $1.24$ versus $1.04$.

### 5.3 Branch predictors on a loop branch *(supplementary)*

```python
def run(outcomes, kind):
    """Branch predictors. outcomes: list of 1 (taken) / 0."""
    state = {"nt": 0, "t": 1, "1bit": 0, "2bit": 0}[kind]
    hits = 0
    for o in outcomes:
        if kind == "nt":
            pred = 0
        elif kind == "t":
            pred = 1
        elif kind == "1bit":
            pred = state
        else:                           # 2-bit saturating counter
            pred = int(state >= 2)
        hits += pred == o
        if kind == "1bit":
            state = o
        elif kind == "2bit":
            state = min(3, state + 1) if o else max(0, state - 1)
    return hits / len(outcomes)

loop = ([1] * 9 + [0]) * 100       # 9 taken, then 1 exit
print("loop branch, 1000 executions (90% taken)")
acc = {}
for k in ("nt", "t", "1bit", "2bit"):
    acc[k] = run(loop, k)
    cpi = 1 + 0.2 * (1 - acc[k]) * 2
    print(f"  {k:5s} accuracy {acc[k]:.3f}  CPI {cpi:.3f}")
```

Output:

```text
loop branch, 1000 executions (90% taken)
  nt    accuracy 0.100  CPI 1.360
  t     accuracy 0.900  CPI 1.040
  1bit  accuracy 0.800  CPI 1.080
  2bit  accuracy 0.898  CPI 1.041
```

A loop branch that is taken 9 times and then falls through is the pattern of a 10-iteration loop. Always-taken and the two-bit counter reach 90% (the loop exit is the single misprediction); the one-bit predictor mispredicts the exit *and* the next first iteration, so only 80%; predict-not-taken is wrong 90% of the time. With $f_b=0.2$ and penalty 2, the CPI is $1.36$, $1.04$, $1.08$ and $1.04$ respectively.

## 6. Worked Examples and Problem Solving

### Example 1: dependences, stalls and speedup of a five-instruction sequence

**Problem.** A 5-stage pipeline (IF, ID, EX, MEM, WB, one cycle each; register file written in the first half and read in the second half of a cycle) runs

```text
I1: LW  R1,0(R2)
I2: ADD R3,R1,R4
I3: SUB R5,R3,R6
I4: AND R7,R5,R8
I5: OR  R9,R1,R10
```

(a) Find all dependences and the hazards they cause. (b) Draw the space-time diagram and total cycles **with forwarding**. (c) Find the total cycles **without forwarding**. (d) Compare with a non-pipelined machine (5 cycles per instruction), and compute CPI, speedup and efficiency.

**Given.** $k=5$, $n=5$; ideal time $k+n-1=9$ cycles.

**Approach.** Locate each RAW dependence between a producer and its nearest consumer, then count the stalls from the table in Section 2.5.

**(a) Dependences.**

| Producer $\to$ consumer | Register | Distance | Type |
|---|---|---|---|
| $I_1\to I_2$ | $R_1$ | adjacent | load-use (RAW) |
| $I_2\to I_3$ | $R_3$ | adjacent | ALU RAW |
| $I_3\to I_4$ | $R_5$ | adjacent | ALU RAW |
| $I_1\to I_5$ | $R_1$ | 4 instructions apart | RAW but far enough: no stall |

**(b) With forwarding.** Only the load-use pair $I_1\to I_2$ stalls (1 cycle). `ID*` marks the repeated ID cycle (the bubble).

| Instr | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| $I_1$ LW | IF | ID | EX | MEM | WB | | | | | |
| $I_2$ ADD | | IF | ID | ID* | EX | MEM | WB | | | |
| $I_3$ SUB | | | IF | IF* | ID | EX | MEM | WB | | |
| $I_4$ AND | | | | | IF | ID | EX | MEM | WB | |
| $I_5$ OR | | | | | | IF | ID | EX | MEM | WB |

Total $=9+1=10$ cycles (matches the simulator of Section 5.1). $I_2$ gets the loaded value forwarded from MEM/WB at the start of its EX (cycle 5); $I_3$ and $I_4$ receive ALU results from EX/MEM without delay.

**(c) Without forwarding.** Each of $I_2$, $I_3$, $I_4$ must wait for its producer's WB: 2 stalls each, i.e. 6 stalls. $I_5$ needs $R_1$, written long before: 0 stalls. Total $=9+6=15$ cycles.

**(d) Comparison.** Non-pipelined: $5\times5=25$ cycles.

| | Cycles | CPI | Speedup over 25 | Efficiency $S/k$ |
|---|---|---|---|---|
| Ideal pipeline | 9 | $9/5=1.8$ | $2.78$ | $0.56$ |
| With forwarding | 10 | $10/5=2.0$ | $2.50$ | $0.50$ |
| Without forwarding | 15 | $15/5=3.0$ | $1.67$ | $0.33$ |

(The CPI is above 1 even for the ideal pipeline because $n=5$ is small: fill time dominates; for large $n$ the ideal CPI tends to 1.)

**Interpretation.** Forwarding recovers 5 of the 6 lost cycles; the one remaining stall is the load-use hazard, which only instruction scheduling can remove (e.g. by moving an independent instruction between $I_1$ and $I_2$). Complexity of the timing model: $O(n)$.

### Example 2: scheduling removes load-use stalls

**Problem.** The code `LW R1,0(R2); ADD R3,R1,R4; LW R5,4(R2); SUB R6,R5,R7` runs on the pipeline with forwarding. Find the cycles, reorder it, and compare.

**Solution.** Each load is immediately followed by its consumer: two load-use hazards, 2 stalls, $4+4+2=10$ cycles. Moving the second `LW` before the `ADD` gives `LW R1; LW R5; ADD R3,R1,R4; SUB R6,R5,R7`: each consumer now has one instruction between it and its producer, so no stall: $4+4=8$ cycles. The program of Section 5.1 prints `10` and `8`.

**Interpretation.** Scheduling gives a 20% reduction in time at no hardware cost; it is legal because the two loads and the `ADD` are independent, so every true dependence is kept.

### Example 3: choosing a branch predictor for a loop

**Problem.** A loop branch is taken 9 times and not taken once, repeatedly. $f_b=0.2$, penalty 2. Compare the predictors.

**Solution (Section 5.3).** Accuracy: predict-not-taken $10\%$, always-taken $90\%$, one-bit $80\%$, two-bit $89.8\%$ (steady state $90\%$). CPI $=1+0.2(1-\text{acc})\cdot2$: $1.36$, $1.04$, $1.08$, $1.04$.

**Interpretation.** A one-bit predictor flips its prediction after every exit and so is wrong twice per loop; the two-bit counter needs two surprises to flip, which suits loops. A static always-taken rule happens to do well for loops but poorly for `if` branches, which is why dynamic prediction is used.

### Example 4: the fill-time effect

**Problem.** How many instructions are needed before a 5-stage pipeline reaches 95% of its maximum speedup?

**Solution.** $S=nk/(k+n-1)\ge0.95k$ requires $n\ge0.95(k+n-1)$, i.e. $0.05n\ge0.95(k-1)=3.8$, so $n\ge76$. Check: $n=76$ gives $S=380/80=4.75=0.95\times5$. The table of Section 5.2 shows $S=4.81$ at $n=100$.

**Interpretation.** Short code sequences (for example loops with few iterations) never see the full benefit; branches that flush the pipeline restart the fill.

## 7. Comparative Analysis

### 7.1 Pipelining versus parallel processing

| | Pipelining | Parallel processing |
|---|---|---|
| Kind of parallelism | temporal: overlap in time, different stages | spatial: several complete units at once |
| Hardware | one pipeline, stages used by different instructions | multiple ALUs, cores or processors |
| Speedup limit | number of stages $k$ | number of units $p$ (and the serial fraction, Amdahl) |
| Main obstacles | hazards, unbalanced stages | communication, synchronisation, serial code |
| Programmer visibility | invisible (hardware keeps program order) | visible (threads, vectors) |

### 7.2 The three hazards

| Hazard | Cause | Typical cost | Remedies |
|---|---|---|---|
| Structural | shared resource (one memory port) | 1 stall per conflict | separate I and D memory, more units |
| Data (RAW) | needs an earlier result | 0 to 2 stalls | forwarding, interlock, scheduling |
| Control | branch changes PC | 1 to 3 cycles per mispredicted branch | prediction, delayed branch, early resolution |

### 7.3 Ways to handle a data hazard

| Method | Stalls (ALU to next) | Stalls (load to next) | Hardware | Software |
|---|---|---|---|---|
| Interlock only | 2 | 2 | hazard detection | none |
| Forwarding | 0 | 1 | forwarding unit and multiplexers | none |
| Forwarding and scheduling | 0 | 0 if an independent instruction exists | as above | compiler reordering |

### 7.4 Branch strategies

| Strategy | Penalty per branch | Needs | Note |
|---|---|---|---|
| Stall until resolved | always 2 | nothing | simplest, slowest |
| Predict not taken | 2 if taken, 0 if not | flush logic | good if most branches are not taken |
| Predict taken | 2 if not taken (needs the target early) | target address in ID | good for loops |
| Delayed branch | 0 if the slot is filled | compiler support | exposes the pipeline in the ISA |
| Dynamic (two-bit) | about 2 on mispredictions only | history table | typically above 90% accuracy |

### 7.5 Commonly confused ideas

- **Latency versus throughput:** pipelining raises throughput and leaves latency unchanged or slightly worse.
- **Stall versus flush:** a stall holds instructions in place and inserts bubbles; a flush discards wrongly fetched instructions.
- **Pipelining versus SIMD or multicore:** the first overlaps *different* instructions in time, the others do *the same or independent* work in space.
- **WAR/WAW versus RAW:** the first two are about *names* and vanish with renaming; RAW is a true flow of data.

## 8. Real-World Applications and Case Studies

- **Embedded and RISC cores.** The classic MIPS design and many ARM and RISC-V cores use the five-stage pipeline of this note (or a three-stage variant in the smallest microcontrollers), with forwarding and simple branch handling.
- **High-performance CPUs.** Desktop and server processors use deeper pipelines (roughly 12 to 20 stages), multiple instructions issued per cycle (superscalar), out-of-order execution and sophisticated dynamic branch prediction. Some designs of the early 2000s (for example the Intel Pentium 4 family) pushed the depth to 20 to 31 stages for high clock rates, and were followed by shallower, more efficient designs.
- **Compilers.** Optimising compilers schedule instructions to separate loads from their uses and fill delay slots, exactly as in Example 2.
- **GPUs and vector units.** SIMD execution applies one instruction to many data lanes; machine learning workloads are dominated by such operations.
- **Multicore and clusters.** MIMD systems run many threads; Amdahl's law (Section 4.5) explains why adding cores gives diminishing returns when part of the program is serial.

**Case study: speeding up a loop.** A loop whose body is `LW`, `ADD`, `SW` with a counter and a back branch runs on a five-stage pipeline with forwarding. Per iteration: the load-use pair costs 1 stall and a taken back branch costs 2 flush cycles under predict-not-taken, so a 6-instruction iteration takes about $6+1+2=9$ cycles (CPI $1.5$). Scheduling an independent instruction (such as the counter update) into the load-use slot removes one stall; a predict-taken or dynamic predictor removes the flush. After both, the iteration takes about 6 cycles (CPI near 1), a $1.5\times$ speedup without changing the clock. **Benefits:** large gains from small hardware and compiler changes. **Limitations:** the remaining losses (cache misses, long dependence chains) need other techniques.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Pipelining does **not** reduce the time of an individual instruction; it increases throughput. Latency is $k\tau_{pipe}$, which is slightly **worse** than the unpipelined time because of register overhead $d$ and because $\tau_{pipe}$ is set by the slowest stage.

> **Watch Out:** Forwarding does not eliminate all data stalls. The **load-use** case still costs one cycle, because loaded data does not exist before the end of MEM. Quoting "forwarding $\Rightarrow$ zero stalls" loses marks.

> **Watch Out:** Speedup $S=k$ is a limit for $n\to\infty$ with no hazards and perfectly balanced stages. With $n$ instructions the exact ideal speedup is $nk/(k+n-1)$, and a practical pipeline has CPI $>1$. Also do not confuse the stage count with the speedup when the clock period changes: use the actual $\tau_{pipe}=\max\tau_i+d$.

> **Watch Out:** Counting stalls for a dependence that is not adjacent. A producer three or more instructions ahead of its consumer causes no stall even without forwarding (the register file has been written by then). Count the *distance*, not just the existence of a dependence.

> **Watch Out:** Calling every dependence a RAW hazard. WAR and WAW only matter when instructions can be reordered or finish out of order; in the in-order five-stage pipeline only RAW causes stalls.

> **Watch Out:** Forgetting the register-file timing assumption. The "2 stalls without forwarding" result depends on writing in the first half and reading in the second half of the WB cycle. Without it, the figure becomes 3.

> **Watch Out:** Applying the branch penalty to every branch. Under predict-not-taken the penalty is paid only when the branch is taken; use $\text{CPI}=1+f_b\,p\,\text{penalty}$ with $p$ the misprediction probability, not the branch frequency alone.

> **Watch Out:** Using Amdahl's law with the *speedup* instead of the *fraction*. $f$ is the fraction of the **original execution time** that can be improved; a program that is "90% parallel" in lines of code may not be 90% in time.

## 10. Exam-Oriented Solved Problems

### Q1 (unbalanced stages and speedup)

*A 5-stage pipeline has stage delays 10, 8, 12, 9 and 11 ns and a pipeline-register delay of 1 ns. Find the clock period, the time for $n=100$ instructions, the speedup over the unpipelined machine, the efficiency, the throughput and the single-instruction latency.*

- $\tau_{pipe}=\max(10,8,12,9,11)+1=13$ ns. Unpipelined time per instruction $T_{seq}=10+8+12+9+11=50$ ns.
- $T_{pipe}=(k+n-1)\tau_{pipe}=(5+99)\times13=1352$ ns. Unpipelined: $100\times50=5000$ ns.
- $S=5000/1352=3.70$; the limit for $n\to\infty$ is $50/13=3.85$, well below $k=5$ because of imbalance and register overhead.
- Efficiency $E=S/k=0.74$.
- Throughput $=100/1352=0.0740$ instructions/ns $=74$ MIPS.
- Latency $=5\times13=65$ ns, **worse** than 50 ns unpipelined.

### Q2 (CPI with load-use and branch stalls)

*A pipelined processor (with forwarding) runs a mix with 25% loads, 20% branches. 40% of loads are immediately followed by a dependent instruction (1 stall). 60% of branches are taken; predict-not-taken is used with a 2-cycle penalty on taken branches. The pipelined clock period is 13 ns and the unpipelined instruction time is 50 ns. Find CPI and the speedup.*

- Load-use stalls per instruction: $0.25\times0.40\times1=0.10$.
- Branch stalls per instruction: $0.20\times0.60\times2=0.24$.
- $\text{CPI}=1+0.10+0.24=1.34$.
- Time per instruction (pipelined) $=1.34\times13=17.42$ ns.
- Speedup $=50/17.42=2.87$.

The stalls cost about 34% of the ideal throughput, and branches are the bigger source here: a better predictor (smaller $p$) is the first improvement to consider.

### Q3 (scheduling, and Amdahl's law)

*(a) For `LW R1,0(R2); ADD R3,R1,R4; LW R5,4(R2); SUB R6,R5,R7` with forwarding, find the stalls; reorder to remove them. (b) 90% of a program can be parallelised on 8 processors; find the speedup and the limit.*

(a) Each load is immediately followed by its consumer: two load-use hazards, **2 stalls**, so $4+4+2=10$ cycles (the simulator confirms this). Reorder to `LW R1,0(R2); LW R5,4(R2); ADD R3,R1,R4; SUB R6,R5,R7`: now the second `LW` sits between the first `LW` and `ADD`, and `ADD` sits between the second `LW` and `SUB`. The `ADD` is not directly behind `LW R1` and `SUB` is not directly behind `LW R5`, so each consumer is at least one instruction away from its producer: **0 stalls**, $4+4=8$ cycles. All true dependences are preserved (each consumer still follows its load).

(b) $S=1/(0.1+0.9/8)=1/0.2125=4.71$. The limit as $p\to\infty$ is $1/0.1=10$; with 8 processors only about 47% of the 10x potential is reached, because the 10% serial part dominates.

### Q4 (forwarding decisions in a dependence chain)

*For `ADD R3,R1,R2; SUB R4,R3,R5; AND R6,R3,R4; OR R7,R3,R6` on the forwarding pipeline, state, for each consumer, where each operand comes from and the total cycles.*

**Solution.** `SUB` uses $R_3$ from the immediately preceding `ADD`: forwarded from EX/MEM. `AND` uses $R_3$ from the `ADD` two instructions earlier (forwarded from MEM/WB) and $R_4$ from `SUB` (EX/MEM). `OR` uses $R_3$ from the `ADD` three instructions earlier: it is read from the register file (written in the first half of WB, read in the second half of the same cycle), and $R_6$ from `AND` (EX/MEM). No load is involved, so there are 0 stalls and the total is $k+n-1=5+4-1=8$ cycles. Without forwarding there would be 6 stalls and 14 cycles (Section 5.1 prints both).

### Q5 (structural hazard)

*A pipeline with a single memory port has 30% loads and stores. Each load or store makes the instruction fetch two cycles later wait one cycle. Find the CPI and how much faster a design with separate instruction and data memories is.*

**Solution.** Stalls per instruction $=0.30\times1=0.30$, so $\text{CPI}=1.30$. The separate-memory design has CPI $=1$, assuming equal clocks, so it is $1.30\times$ faster (30% more throughput).

### Q6 (branch strategies)

*With $f_b=0.2$ and a 2-cycle penalty, compare predict-not-taken with 60% of branches taken against a dynamic predictor of 90% accuracy.*

**Solution.** Predict-not-taken: $p=0.6$, $\text{CPI}=1+0.2\times0.6\times2=1.24$. Dynamic: $p=0.1$, $\text{CPI}=1+0.2\times0.1\times2=1.04$. The dynamic predictor is $1.24/1.04=1.19$ times faster, at the cost of the predictor hardware.

### Q7 (Amdahl: how parallel must the program be?)

*What fraction of a program must be parallelisable to obtain a speedup of 6 on 8 processors? What is then the limit of the speedup?*

**Solution.** Solve $1/((1-f)+f/8)=6$: $(1-f)+f/8=1/6$, so $1-\tfrac78f=\tfrac16$, giving $f=\tfrac56\cdot\tfrac87=0.952$. The limit is $1/(1-f)=21$. Even a 95% parallel program reaches only $6$ out of $8$ on 8 processors (75% efficiency).

### Q8 (flush or stall? short answers)

(a) *Difference between a stall and a flush.* A stall freezes the front of the pipeline and inserts bubbles; a flush discards instructions already fetched on the wrong path. (b) *Why does the load-use hazard need a stall even with forwarding?* The data exist only at the end of MEM, but the consumer needs them at the start of its EX, which is the same cycle as the load's MEM: one cycle too early. (c) *Why can't WAR occur in the five-stage pipeline?* Reads happen in ID and writes in WB, so a later instruction can never write before an earlier one has read. (d) *Define throughput and latency.* Throughput is instructions per unit time; latency is the time for one instruction from start to finish.

### Q9 (Flynn classification)

*Classify: (a) a single-core pipelined CPU, (b) a GPU executing one instruction on 32 lanes, (c) a quad-core processor running four different programs, (d) three redundant processors running the same input through different programs for fault detection.*

**Solution.** (a) SISD; (b) SIMD; (c) MIMD; (d) MISD (several instruction streams, one data stream).

### Q10 (identify the hazards in code)

*For `I1: ADD R1,R2,R3; I2: SUB R4,R1,R5; I3: ADD R5,R6,R7; I4: MUL R1,R8,R9`, list the RAW, WAR and WAW dependences, and say which would cause stalls in the in-order five-stage pipeline.*

**Solution.** RAW: $I_1\to I_2$ on $R_1$. WAR: $I_2$ reads $R_5$ and $I_3$ writes $R_5$; $I_2$ reads $R_1$ and $I_4$ writes $R_1$. WAW: $I_1$ and $I_4$ both write $R_1$. In the in-order pipeline only the RAW dependence matters: with forwarding it costs 0 stalls (ALU result to the next instruction). The WAR and WAW dependences are name dependences; they would matter only in an out-of-order or multi-cycle pipeline, and register renaming would remove them.

## 11. Independent Practice Questions

1. A 6-stage pipeline has stage delays 8, 7, 10, 9, 6 and 8 ns, with 1 ns register overhead. (a) Compute the clock period, the latency of one instruction, and the speedup for $n=1000$ over the unpipelined machine. (b) State which stage should be split to improve the clock and estimate the new period, assuming it can be split into two equal halves.

2. Using the forwarding and no-forwarding rules of Section 2.5, trace `LW R1,0(R2); SUB R4,R1,R5; AND R6,R1,R7; OR R8,R1,R9` through the five-stage pipeline both with and without forwarding. Give the space-time diagram in each case and the total cycles. Then say which RAW hazards, if any, remain with forwarding.

3. A designer proposes doubling the pipeline depth from 5 to 10 stages to double performance. Argue, using CPI, clock period, hazards and branch penalties, why the real speedup is likely much less than 2, and name one workload where the deeper pipeline would hurt.

4. A loop branch is taken 7 times and then not taken, and the pattern repeats many times. Work out the steady-state accuracy of a one-bit predictor and of a two-bit saturating counter, and the CPI of each when $f_b=0.15$ and the misprediction penalty is 3 cycles.

5. A program spends 20% of its time in a serial part. Find the speedup on 4, 16 and 64 processors under Amdahl's law, the number of processors needed to reach 80% of the maximum possible speedup, and explain two reasons why a real program would achieve less than these values.

## 12. Quick Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Pipeline | instruction cycle split into $k$ stages with registers between them, one instruction completes per cycle when full |
| ILP | overlap of independent instructions of one program |
| Hazard / stall (bubble) | condition preventing the next instruction from proceeding / a lost cycle |
| RAW, WAR, WAW | read-after-write (true), write-after-read (anti), write-after-write (output) |
| Forwarding | routing results from EX/MEM or MEM/WB straight to ALU inputs |
| Load-use hazard | consumer immediately after a load, needs 1 stall even with forwarding |

### Formulas

| Formula | Legend |
|---|---|
| $\tau_{pipe}=\max\tau_i+d$ | stage delays $\tau_i$, register overhead $d$ |
| latency $=k\tau_{pipe}$, throughput $=1/\tau_{pipe}$ | ideal |
| $T_{seq}=nk\tau$, $T_{pipe}=(k+n-1)\tau$ (plus stalls) | $n$ instructions, $k$ stages |
| $S=\dfrac{nk}{k+n-1}\to k$, $E=S/k=\dfrac{n}{k+n-1}$ | speedup, efficiency |
| $\text{CPI}_{pipe}=1+s$, $S\approx k/(1+s)$ | $s$ stall cycles per instruction |
| $\text{CPI}=1+f_b\,p\,\text{penalty}$ | $f_b$ branch fraction, $p$ misprediction probability |
| $S=1/((1-f)+f/p)\le1/(1-f)$ | Amdahl, $f$ improved fraction of time, $p$ speedup of that part |

### Stall counts (consumer directly behind producer)

| | No forwarding | Forwarding |
|---|---|---|
| ALU $\to$ use | 2 | 0 |
| Load $\to$ use | 2 | 1 |
| Taken branch (resolved in EX) | 2 | 2 |

### Hazards and remedies

| Hazard | Cause | Remedies |
|---|---|---|
| Structural | shared resource | separate I and D memory, more units, stall |
| Data (RAW) | needs earlier result | stall, forwarding, instruction scheduling |
| Control | branch changes PC | predict, delayed branch, early resolution |

### Pipelining versus parallel processing, Flynn

- Pipelining: temporal overlap, speedup limit $k$. Parallel processing: replicated hardware, limit $p$ and serial fraction.
- SISD (uniprocessor, pipelined CPU), SIMD (vector/GPU), MISD (rare), MIMD (multicore).
- Two-bit counter: states 0 to 3, predict taken when $\ge2$.

### Exam decision rules

- "Find speedup": write $T_{seq}$ and $T_{pipe}$ with the true $\tau_{pipe}$ including $d$, then divide.
- "Count cycles": ideal $k+n-1$, add the stalls from the table above.
- "Pipelining effect": throughput up, latency not improved.
- Identify producer-consumer pairs first, then decide which are adjacent.

## 13. Further Reading and Knowledge Connections

**Prerequisites.** The datapath and control of Topics 3 and 4; CPI and speedup (Topic 1).

**Connections within the course.**

- Topic 1: the CPI of Section 4.3 is the CPI of the performance equation; Amdahl's law is the same law used there for improving one part of a system.
- Topics 3 and 4: the five stages are the instruction cycle cut into pieces; control is hardwired per stage, which is why pipelined processors favour hardwired control.
- Topic 6: RISC instruction sets (fixed length, load/store, few formats) were designed to make pipelining easy; CISC processors translate complex instructions into RISC-like micro-operations before pipelining them.
- Topic 8: cache misses stall the pipeline; separate instruction and data caches remove the structural hazard of Section 2.4.
- Topic 7: interrupts must be handled precisely in a pipeline: the instructions behind the faulting one are flushed.

**Suggested resources.** Patterson and Hennessy, *Computer Organization and Design* (the pipelined datapath, forwarding and hazard units); Hennessy and Patterson, *Computer Architecture: A Quantitative Approach* (pipelining appendix, branch prediction, ILP, Amdahl's law); Hamacher, Vranesic and Zaky, *Computer Organization and Embedded Systems* (pipelining chapter); Flynn, M. J. (1966), "Very high-speed computing systems", for the taxonomy. Established material: the formulas, the hazard classification and the stall counts under the stated assumptions; the branch-predictor details, the depth discussion and the superscalar remarks (marked *supplementary*) are optional extensions.
