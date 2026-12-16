# Pipelining and Parallel Processing

*ECS 5102 – Foundations of Computer Systems*

> **Intuition:** Washing, drying and folding laundry for ten loads does not require finishing a whole load before starting the next: while load 1 is in the dryer, load 2 is already in the washer. A **pipeline** applies the same trick to instructions. Each instruction still takes the same time from start to finish, but because different instructions occupy different stages at the same moment, one instruction completes every clock cycle once the line is full. The catch is that instructions depend on each other: a later instruction may need a result that an earlier one has not produced yet, and then the line must wait (a **hazard**).

## 1. Instruction-Level Parallelism and Pipeline Stages

**Instruction-level parallelism (ILP)** is the overlap of the execution of several instructions from one program. A program is a sequence, but most consecutive instructions are largely independent, so parts of them can run at the same time.

**Pipelining** is the simplest form of ILP: the instruction cycle is cut into $k$ stages, each handled by its own hardware, separated by **pipeline registers** that hold the values passed from one stage to the next. We use the classic five-stage pipeline.

| Stage | Name | Work done |
|---|---|---|
| IF | Instruction fetch | read the instruction at PC; $PC\leftarrow PC+4$ |
| ID | Instruction decode / register read | decode; read source registers; detect hazards |
| EX | Execute | ALU operation; compute address; evaluate branch condition |
| MEM | Memory access | load reads, store writes the data memory |
| WB | Write back | write the result into the destination register |

```mermaid
flowchart LR
  IF["IF<br/>fetch"] --> R1["IF/ID<br/>register"] --> ID["ID<br/>decode, read regs"]
  ID --> R2["ID/EX<br/>register"] --> EX["EX<br/>ALU"]
  EX --> R3["EX/MEM<br/>register"] --> MEM["MEM<br/>data memory"]
  MEM --> R4["MEM/WB<br/>register"] --> WB["WB<br/>write register"]
```

The diagram shows hardware, not time: each stage always has its own unit, and a pipeline register is a bank of flip-flops that captures the stage output at every clock edge. Because every stage works on a different instruction in the same cycle, the stage hardware must not be shared (this is what the structural-hazard discussion in Section 4 is about).

## 2. Pipeline Architecture and Overlapped Execution

### 2.1 Space-time diagram

Time runs across, instructions run down. In a non-pipelined machine instruction $I_2$ would start only after $I_1$ finished (cycle 6 below). In the pipeline it starts one cycle later.

| Instr | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| $I_1$ | IF | ID | EX | MEM | WB | | | |
| $I_2$ | | IF | ID | EX | MEM | WB | | |
| $I_3$ | | | IF | ID | EX | MEM | WB | |
| $I_4$ | | | | IF | ID | EX | MEM | WB |

From cycle 5 on, all five stages are busy (the pipeline is **full**) and one instruction completes per cycle. The first four cycles are the **fill** time.

### 2.2 The clock cycle

All stages share one clock, so the cycle time must accommodate the slowest stage plus the register overhead:

$$\tau_{pipe} = \max_i \tau_i + d$$

where $\tau_i$ is the delay of stage $i$ and $d$ is the setup and propagation delay of a pipeline register. A non-pipelined machine has one cycle of length $T_{seq}=\sum_i\tau_i$ (no register overhead). Pipelining therefore works best when stages are **balanced**; one slow stage sets the clock for all.

## 3. Pipeline Performance Measures

### 3.1 Definitions

| Measure | Definition |
|---|---|
| **Latency** | time for one instruction to pass through the whole pipeline $=k\,\tau_{pipe}$ |
| **Throughput** | instructions completed per unit time, ideally $1/\tau_{pipe}$ |
| **Speedup** $S$ | time without pipelining divided by time with pipelining |
| **Efficiency** $E$ | fraction of the $k$ stages' time that is used $=S/k$ |

Note that pipelining improves throughput, **not** latency: a single instruction is no faster (usually slightly slower, due to register overhead).

### 3.2 Derivation of speedup and efficiency

Take $n$ instructions, $k$ stages and equal stage time $\tau$ (ignoring register overhead).

- **Without pipelining**, each instruction takes $k\tau$, so $T_{seq}=n\,k\,\tau$.
- **With pipelining**, the first instruction needs $k$ cycles to leave the pipeline. After that, one instruction completes per cycle, so the remaining $n-1$ need $n-1$ more cycles: $T_{pipe}=(k+n-1)\,\tau$.

$$S=\frac{T_{seq}}{T_{pipe}}=\frac{n\,k}{k+n-1},\qquad E=\frac{S}{k}=\frac{n}{k+n-1},\qquad \text{Throughput}=\frac{n}{(k+n-1)\tau}$$

where $n$ is the number of instructions, $k$ the number of stages and $\tau$ the clock period. As $n\to\infty$: $S\to k$, $E\to1$, throughput $\to 1/\tau$. So the **maximum speedup equals the number of stages**; short programs (small $n$) do not reach it because of the fill time. For example, $k=5$, $n=4$ gives $S=20/8=2.5$ (the table above: 8 cycles instead of 20).

### 3.3 Stalls and the practical pipeline

Every stall adds one cycle in which no instruction completes. If a program of $n$ instructions suffers $s_{tot}$ stall cycles,

$$T_{pipe}=(k+n-1+s_{tot})\,\tau,\qquad \text{CPI}_{pipe}=1+\frac{s_{tot}}{n}\ \ (n\text{ large})$$

and the speedup over an unpipelined machine of equal clock period per stage is, for large $n$,

$$S\approx\frac{k}{1+s}$$

where $s$ is the average number of stall cycles per instruction.

| | Ideal pipeline | Practical pipeline |
|---|---|---|
| Stages | perfectly balanced | slowest stage sets the clock; $d$ added |
| Instructions | independent | dependences cause stalls |
| CPI | 1 | $1+$ stalls per instruction |
| Speedup | $k$ | $<k$ ($k/(1+s)$ with clock effects) |
| Branches | no cost | flushed instructions |

## 4. Pipeline Hazards

A **hazard** is a situation that prevents the next instruction from executing in its assigned cycle. The simplest remedy is a **stall** (a **bubble**): the dependent instruction and all those behind it wait, while bubbles flow down the pipeline.

```mermaid
flowchart TD
  H["Pipeline hazards"] --> S["Structural<br/>resource conflict"]
  H --> D["Data<br/>dependence on a result"]
  H --> C["Control<br/>branch changes PC"]
  D --> RAW["RAW<br/>true dependence"]
  D --> WAR["WAR<br/>anti dependence"]
  D --> WAW["WAW<br/>output dependence"]
```

### 4.1 Structural hazards

Two instructions need the same hardware in the same cycle. Example: with a **single memory port**, the IF of a later instruction collides with the MEM of a `LW`/`SW`. Remedies: separate instruction and data memories (caches), or stall one cycle. Cost without remedy: one stall for every load and store.

### 4.2 Data hazards (instruction dependency and data dependency)

An **instruction dependency** exists when one instruction needs something produced by another. When the two are close enough to overlap, it becomes a data hazard. Three kinds, named after the order of access that must be preserved:

| Hazard | Meaning | Example | In a 5-stage in-order pipeline |
|---|---|---|---|
| **RAW** (read after write) | true dependence: reads a value an earlier instruction writes | `ADD R3,R1,R2` then `SUB R4,R3,R5` | the only hazard that occurs |
| **WAR** (write after read) | anti-dependence: writes a register an earlier instruction still has to read | `SUB R4,R3,R5` then `ADD R3,R1,R2` | cannot occur (reads happen in ID, early) |
| **WAW** (write after write) | output dependence: two writes to the same register | `ADD R3,...` then `SUB R3,...` | cannot occur (all write in WB, in order) |

WAR and WAW arise in out-of-order or multi-cycle (e.g. floating-point) pipelines. They are **name** dependences, removable by register renaming, whereas RAW is a genuine flow of data.

**Why RAW stalls.** In `ADD R3,R1,R2` followed immediately by `SUB R4,R3,R5`, the sum is computed in EX but written to the register file only in WB, three cycles after the `ADD` entered ID. If `SUB` reads $R_3$ in its own ID, one cycle after the `ADD`'s ID, it sees the old value. Without further hardware `SUB` must wait until the `ADD` has written it (register file written in the first half of WB and read in the second half of the same cycle): **2 stall cycles** for back-to-back dependence.

### 4.3 Control hazards

A branch changes the PC, but the pipeline has already fetched the next sequential instructions before the branch is resolved in EX. If the branch is taken, those instructions are wrong and are **flushed**; each lost cycle is a **branch penalty** (2 cycles when the condition is resolved in EX, as in our model).

## 5. Methods to Reduce Stalls

### 5.1 Stalling (interlock)

A **hazard detection unit** compares the destination register of instructions ahead with the source registers of the instruction in ID and holds the IF and ID stages (inserting bubbles into EX) until the data is in the register file. Correct but slow: 2 cycles per back-to-back RAW.

### 5.2 Forwarding (bypassing)

The result already exists at the end of EX (ALU result) or end of MEM (loaded data); only the register file is late. **Forwarding** adds paths from the EX/MEM and MEM/WB pipeline registers back to the ALU inputs through multiplexers.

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

### 5.3 Instruction scheduling

The compiler **reorders independent instructions** into the slot after a load so that no stall is needed. Example (each load result used immediately costs a stall):

```text
LW  R1,0(R2)         LW  R1,0(R2)
ADD R3,R1,R4         LW  R5,4(R2)
LW  R5,4(R2)   -->   ADD R3,R1,R4
SUB R6,R5,R7         SUB R6,R5,R7
(2 load-use stalls)  (0 stalls)
```

The reordering preserves all true dependences (each consumer is still after its producer).

### 5.4 Branch handling (conceptual)

| Technique | Idea | Cost |
|---|---|---|
| Stall | stop fetching until the branch is resolved | penalty on every branch |
| Predict not taken | keep fetching sequentially; flush if taken | penalty only when taken |
| Predict taken | fetch from the target; flush if not taken | needs the target early |
| **Delayed branch** | execute the instruction(s) after the branch regardless; compiler fills the slot with useful work | no flush; slot sometimes wasted |
| Dynamic prediction (*Supplementary*) | hardware remembers each branch's past outcome (history bits) to predict | accuracy above 90% typical; needs extra hardware |

The effect on CPI is

$$\text{CPI}=1+f_b\cdot p\cdot \text{penalty}$$

where $f_b$ is the fraction of instructions that are branches, $p$ is the probability that a branch is mispredicted (under predict-not-taken, the probability it is taken) and the penalty is in cycles.

## 6. Parallel Processing Overview

**Parallel processing** means executing several computations at the same time, on **replicated hardware**.

| | Pipelining | Parallel processing |
|---|---|---|
| Kind of parallelism | temporal: overlap in time, different stages | spatial: several complete units at once |
| Hardware | one pipeline, stages used by different instructions | multiple ALUs, cores or processors |
| Speedup limit | number of stages $k$ | number of units $p$ (and the serial fraction) |
| Main obstacles | hazards, unbalanced stages | communication, synchronisation, serial code |

Flynn's taxonomy classifies machines by the number of instruction streams and data streams.

| Class | Instruction streams | Data streams | Example |
|---|---|---|---|
| SISD | 1 | 1 | classic uniprocessor (a pipelined CPU is still SISD) |
| SIMD | 1 | many | vector units, GPU lanes (one instruction on many data) |
| MISD | many | 1 | rare; fault-tolerant systems |
| MIMD | many | many | multicore CPUs, clusters |

*(Supplementary)* **Amdahl's law:** if a fraction $f$ of the work can be parallelised over $p$ units, the speedup is

$$S=\frac{1}{(1-f)+f/p}\ \le\ \frac{1}{1-f}$$

where $1-f$ is the serial fraction that no number of units can accelerate.

## 7. Executable Model: Pipeline Timing with Hazards

The simulator below places each instruction in the earliest ID slot allowed by the hazard rules (forwarding on or off) and counts total cycles.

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

prog = [("LW  R1,0(R2)", "R1", ["R2"], "lw"),
        ("ADD R3,R1,R4", "R3", ["R1", "R4"], "alu"),
        ("SUB R5,R3,R6", "R5", ["R3", "R6"], "alu"),
        ("AND R7,R5,R8", "R7", ["R5", "R8"], "alu"),
        ("OR  R9,R1,R10", "R9", ["R1", "R10"], "alu")]
for fw in (False, True):
    print("forwarding", fw, simulate(prog, fw))
```

Sample output (cycle numbers start at 1; the first instruction's ID is cycle 2):

```text
forwarding False (15, [2, 5, 8, 11, 12])
forwarding True (10, [2, 4, 5, 6, 7])
```

Edge cases handled: an instruction independent of all earlier ones never waits; a producer far enough ahead causes no stall; `branch_penalty` delays the instruction after a branch. Complexity: one pass over $n$ instructions with $O(1)$ work per source register: $O(n)$ time, $O(r)$ space for $r$ registers.

## Worked Example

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

**Approach.** Locate each RAW dependence between a producer and its nearest consumer, then count the stalls from the table in Section 5.2.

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

Total $=9+1=10$ cycles (matches the simulator). $I_2$ gets the loaded value forwarded from MEM/WB at the start of its EX (cycle 5); $I_3$ and $I_4$ receive ALU results from EX/MEM without delay.

**(c) Without forwarding.** Each of $I_2$, $I_3$, $I_4$ must wait for its producer's WB: 2 stalls each, i.e. 6 stalls. $I_5$ needs $R_1$, written long before: 0 stalls. Total $=9+6=15$ cycles.

**(d) Comparison.** Non-pipelined: $5\times5=25$ cycles.

| | Cycles | CPI | Speedup over 25 | Efficiency $S/k$ |
|---|---|---|---|---|
| Ideal pipeline | 9 | $9/5=1.8$ | $2.78$ | $0.56$ |
| With forwarding | 10 | $10/5=2.0$ | $2.50$ | $0.50$ |
| Without forwarding | 15 | $15/5=3.0$ | $1.67$ | $0.33$ |

(The CPI is above 1 even for the ideal pipeline because $n=5$ is small: fill time dominates; for large $n$ the ideal CPI tends to 1.)

**Interpretation.** Forwarding recovers 5 of the 6 lost cycles; the one remaining stall is the load-use hazard, which only instruction scheduling can remove (e.g. by moving an independent instruction between $I_1$ and $I_2$). Complexity of the timing model: $O(n)$.

## Common Mistakes

> **Watch Out:** Pipelining does **not** reduce the time of an individual instruction; it increases throughput. Latency is $k\tau_{pipe}$, which is slightly **worse** than the unpipelined time because of register overhead $d$ and because $\tau_{pipe}$ is set by the slowest stage.

> **Watch Out:** Forwarding does not eliminate all data stalls. The **load-use** case still costs one cycle, because loaded data does not exist before the end of MEM. Quoting "forwarding $\Rightarrow$ zero stalls" loses marks.

> **Watch Out:** Speedup $S=k$ is a limit for $n\to\infty$ with no hazards and perfectly balanced stages. With $n$ instructions the exact ideal speedup is $nk/(k+n-1)$, and a practical pipeline has CPI $>1$. Also do not confuse the stage count with the speedup when the clock period changes: use the actual $\tau_{pipe}=\max\tau_i+d$.

## Solved Practice Questions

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

## Unsolved Practice Set

1. A 6-stage pipeline has stage delays 8, 7, 10, 9, 6 and 8 ns, with 1 ns register overhead. (a) Compute the clock period, the latency of one instruction, and the speedup for $n=1000$ over the unpipelined machine. (b) State which stage should be split to improve the clock and estimate the new period, assuming it can be split into two equal halves.

2. Using the forwarding and no-forwarding rules of Section 5.2, trace `LW R1,0(R2); SUB R4,R1,R5; AND R6,R1,R7; OR R8,R1,R9` through the five-stage pipeline both with and without forwarding. Give the space-time diagram in each case and the total cycles. Then say which RAW hazards, if any, remain with forwarding.

3. A designer proposes doubling the pipeline depth from 5 to 10 stages to double performance. Argue, using CPI, clock period, hazards and branch penalties, why the real speedup is likely much less than 2, and name one workload where the deeper pipeline would hurt.

## One-Page Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Pipeline | instruction cycle split into $k$ stages with registers between them; one instruction completes per cycle when full |
| ILP | overlap of independent instructions of one program |
| Hazard / stall (bubble) | condition preventing the next instruction from proceeding / a lost cycle |
| RAW, WAR, WAW | read-after-write (true), write-after-read (anti), write-after-write (output) |
| Forwarding | routing results from EX/MEM or MEM/WB straight to ALU inputs |
| Load-use hazard | consumer immediately after a load; needs 1 stall even with forwarding |

### Formulas

- $\tau_{pipe}=\max\tau_i+d$; latency $=k\tau_{pipe}$; throughput $=1/\tau_{pipe}$ (ideal).
- $T_{seq}=nk\tau$; $T_{pipe}=(k+n-1)\tau$ (plus stalls).
- $S=\dfrac{nk}{k+n-1}\to k$; $E=S/k=\dfrac{n}{k+n-1}$.
- $\text{CPI}_{pipe}=1+$ stalls per instruction; $S\approx k/(1+s)$.
- Branch: $\text{CPI}=1+f_b\,p\,\text{penalty}$.
- Amdahl: $S=1/((1-f)+f/p)\le1/(1-f)$.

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

### Exam decision rules

- "Find speedup": write $T_{seq}$ and $T_{pipe}$ with the true $\tau_{pipe}$ including $d$, then divide.
- "Count cycles": ideal $k+n-1$, add the stalls from the table above.
- "Pipelining effect": throughput up, latency not improved.
- Identify producer-consumer pairs first, then decide which are adjacent.
