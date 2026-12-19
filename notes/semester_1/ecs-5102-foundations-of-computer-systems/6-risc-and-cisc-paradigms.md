# RISC and CISC Paradigms

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** Imagine two kitchens. One has a few simple, standard tools, and every dish is made by a longer series of simple steps that any cook can perform quickly. The other has a gadget for every job, so a dish needs only one or two operations, but each gadget is complicated and slower to operate. The first is the **RISC** philosophy (Reduced Instruction Set Computer): many simple instructions, each executed fast. The second is **CISC** (Complex Instruction Set Computer): fewer, richer instructions, each doing more work. Neither kitchen is faster for every dish; what matters is the total time, which is (number of steps) $\times$ (time per step).

**What the topic is about.** Two design philosophies for an instruction set architecture (ISA): CISC, with a large set of complex, variable-length instructions, and RISC, with a small set of simple, uniform instructions and a load-store architecture. The topic compares them on instruction complexity, length, formats, addressing modes, registers, control and pipelining, and explains the performance trade-off and the modern convergence.

**Why it matters.** The ISA is the contract between software and hardware (Topic 2), and the main decisions behind it (instruction length, addressing modes, memory operands) determine how easily the control unit (Topic 4) can be built and the pipeline (Topic 5) kept full. The question "which is faster?" is a direct application of the performance equation of Topic 1.

**The problem it addresses.** Given the technology available (memory speed, compilers, silicon area), which ISA gives the lowest execution time and cost? The answer changed between the 1970s and the 1980s, and changed again with caches, deep pipelines and micro-operation translation.

**Prerequisites.** The performance equation and CPI (Topic 1), instruction formats and addressing (Topic 2), hardwired versus microprogrammed control (Topic 4), pipelines and hazards (Topic 5).

```mermaid
flowchart TD
    T["RISC and CISC paradigms"]
    T --> D["Definitions<br/>complexity, length, formats"]
    T --> M["Design dimensions<br/>addressing, load-store, registers, control"]
    T --> P["Performance<br/>T = IC x CPI x tau, break-even"]
    T --> H["History and convergence<br/>micro-operations"]
    D --> M
    M --> P
    H --> P
```

The map shows the logic of the topic: define the two styles, compare them along the design dimensions, judge them by the performance equation, and see how history and technology moved the answer.

## 2. Fundamental Concepts and Definitions

### 2.1 The Two Paradigms and Instruction Complexity

**Definition.** A **CISC** (Complex Instruction Set Computer) processor provides a large set of instructions of varied length and complexity, many of which combine memory access with computation and support many addressing modes (examples: VAX, Intel x86). A **RISC** (Reduced Instruction Set Computer) processor provides a small set of simple, uniform instructions that each execute in about one pipeline cycle, with memory touched only by explicit load and store instructions (examples: MIPS, ARM, RISC-V, SPARC).

**Intuition.** CISC moves complexity into the hardware (one instruction, much work); RISC moves it into software (many instructions, little work each) and relies on the compiler.

**Purpose and significance.** "Reduced" refers to the **complexity** of each instruction, not strictly to how many instructions exist: modern RISC instruction sets contain hundreds of instructions. The aim of RISC is to make every instruction cheap enough to pipeline at close to one per cycle.

**Detailed explanation.** The central difference is how much one instruction does. Consider $C\leftarrow A+B$ with all three variables in memory (generic assembly; opcode 1 byte, register field 1 byte, memory address 4 bytes in CISC-style encodings; fixed 4-byte instructions in the RISC form, with addresses formed from a base register).

| ISA style | Code | Instructions | Code bytes | Data-memory accesses |
|---|---|---|---|---|
| Memory-to-memory CISC | `ADD C,A,B` | 1 | $1+3\times4=13$ | 3 |
| Register-memory CISC (x86-like) | `LOAD R1,A` / `ADD R1,B` / `STORE C,R1` | 3 | $3\times6=18$ | 3 |
| Load-store RISC | `LW R1,A` / `LW R2,B` / `ADD R3,R1,R2` / `SW R3,C` | 4 | $4\times4=16$ | 3 |

The CISC form needs the fewest instructions but each is long and does several things; the RISC form needs more instructions, each simple and regular. The data accesses are the same, because the data must be fetched and stored anyway (the program in Section 5.2 prints this table).

**Types and classifications.** ISAs are classified by where operands may live: **memory-to-memory**, **register-memory** and **load-store (register-register)**; and by length: fixed or variable. RISC means load-store and fixed length; CISC allows memory operands and variable length.

**Mathematical or technical formulation.** Instruction count and code size are related by $\text{size}=IC\times\bar b$, where $\bar b$ is the average instruction length in bytes (Section 4.3). Example: 1 instruction of 13 bytes versus 4 instructions of 4 bytes: 13 versus 16 bytes.

**Short example.** The memory-to-memory form is densest (13 bytes), but the register-memory form is *larger* than the load-store form (18 bytes against 16) because each of its instructions carries a 4-byte address; "CISC always means denser code" is not a theorem.

**Visual representation.**

```mermaid
flowchart LR
    ST["Statement C = A + B"] --> C1["CISC, memory-to-memory<br/>1 instruction, 13 bytes"]
    ST --> C2["CISC, register-memory<br/>3 instructions, 18 bytes"]
    ST --> R["RISC load-store<br/>4 instructions, 16 bytes"]
```

The same statement, three encodings; the number of instructions and bytes differ, the data traffic does not.

**Practical relevance.** Compilers for RISC machines produce longer instruction sequences but with regular patterns that the pipeline handles at full speed.

### 2.2 Design Dimensions

**Definition.** The **design dimensions** are the ISA properties along which RISC and CISC differ: instruction complexity, length, formats, addressing modes, memory access style, register file size, control design, pipelining ease, code size and compiler burden.

**Intuition.** Each choice is a bet: RISC bets that simplicity makes the machine so fast that more instructions cost less than they save; CISC bets that denser, richer instructions save memory and instruction-fetch time.

**Purpose and significance.** Knowing *why* each property goes with each paradigm turns a table into an argument, which is what examinations ask for.

**Detailed explanation.**

| Dimension | RISC | CISC |
|---|---|---|
| **Instruction complexity** | simple, one basic operation | complex, may do load, compute, store, or loop (string copy) in one |
| **Instruction length** | fixed (typically 32 bits) | variable (x86: 1 to 15 bytes) |
| **Instruction formats** | few (3 to 4), fields in fixed positions | many, with prefixes and optional fields |
| **Addressing modes** | few: register, immediate, base+displacement | many: indirect, indexed, scaled, auto-increment, memory-indirect |
| **Memory access** | **load-store** architecture: only `LOAD`/`STORE` touch memory | ALU instructions may take memory operands |
| **Register use** | large register file (32 or more GPRs) to avoid memory | fewer registers (x86-32 has 8, x86-64 has 16) |
| **Control design** | hardwired (decode is trivial) | traditionally microprogrammed, today a hybrid |
| **Pipelining** | easy: uniform length and stage use | harder: variable length, memory operands |
| **Code size** | larger (more instructions) | smaller (denser code) |
| **Compiler** | simple code generation, more optimisation burden on the compiler | more instruction choices, harder to exploit them all |

*Why each choice matters.*

- **Fixed length** lets the fetch stage find instruction boundaries instantly and decode in parallel; variable length forces sequential length decoding before the next instruction can even be located (Section 2.3).
- **Load-store** keeps the stage usage uniform (MEM only for loads/stores), so the pipeline of Topic 5 has no structural conflicts and no memory-operand ALU hazards.
- **Many registers** reduce memory traffic: values stay in the fastest storage.
- **Few addressing modes** keep the address computation in a single EX-stage add.
- **Hardwired control** (Topic 4) is feasible and fast because few distinct control patterns exist; a complex ISA with hundreds of irregular instructions favoured microcode.

**Types and classifications.** The dimensions group into **encoding** (length, formats), **operands** (addressing modes, memory access, registers) and **implementation** (control, pipelining).

**Mathematical or technical formulation.** For a RISC-style format with $r$ registers, the register field needs $\lceil\log_2 r\rceil$ bits; for a 32-bit instruction with a 6-bit opcode and three 5-bit register fields the remaining $32-6-15=11$ bits hold a function code and shift amount, and an immediate format has $32-6-10=16$ bits for the constant. The width of each field follows from $2^{w}\ge$ number of choices (Topic 2). Example: 32 registers need 5 bits, so an R-type instruction uses $6+3\cdot5=21$ bits plus 11 spare.

**Short example.** MIPS-style `ADD R3,R1,R2`: opcode, three register numbers and a function code, all at the same bit positions in every R-type instruction, so decode is a fixed wiring.

**Visual representation.**

```mermaid
flowchart LR
  S["Simple, uniform<br/>instructions"] --> D["Easy, fast decode"]
  S --> H["Hardwired control"]
  S --> L["Load-store<br/>architecture"]
  D --> P["Deep, efficient<br/>pipeline"]
  H --> P
  L --> P
  P --> C["Low CPI, high clock rate"]
  S --> I["More instructions<br/>per program"]
  I --> IC["Higher instruction count"]
```

The diagram shows the RISC chain of reasoning: simplicity buys easy pipelining (low CPI and a fast clock) but costs a higher instruction count. The performance question is whether the first gain outweighs the second.

**Practical relevance.** These properties explain why embedded and mobile devices (power-sensitive, simple pipelines) adopted RISC cores, while PC software compatibility kept x86 alive.

### 2.3 Instruction Length and Decoding

**Definition.** A **fixed-length** ISA has all instructions the same size (for example 4 bytes). A **variable-length** ISA has instructions of different sizes, so the size is known only after the first byte or bytes have been decoded.

**Intuition.** Fixed length is a bookshelf of identical boxes: box $i$ is at position $4i$. Variable length is a row of boxes of different widths: to find box $i$ you must measure all the boxes before it.

**Purpose and significance.** Locating instruction boundaries is the first job of the fetch and decode stages. Parallel decoding of several instructions per cycle (needed for superscalar speed) is easy for fixed length and hard for variable length.

**Detailed explanation.** In a variable-length stream the start of instruction $i+1$ is the start of $i$ plus the length of $i$, and that length depends on decoding $i$. The boundary computation is therefore a **serial dependence chain**. Real x86 decoders therefore use length-predecode bits or caches of already-decoded instructions to break the chain.

**Types and classifications.** Fixed (MIPS, classic ARM, RISC-V base), variable (x86, VAX), and **mixed** (RISC-V and ARM Thumb with optional 16-bit compressed forms: two lengths, easy to identify from the first bits).

**Mathematical or technical formulation.** For fixed length $L$, the start of instruction $i$ is $s_i=iL$ (computed directly). For variable lengths $\ell_1,\ell_2,\dots$: $s_i=\sum_{j<i}\ell_j$, which needs $i$ dependent additions (a chain of depth $i$). Example: lengths $3,1,5,2,4,2,3,1$ give starts $0,3,4,9,11,15,17,20$ (Section 5.2).

**Short example.** A 32-byte fetch block holds exactly 8 fixed 4-byte instructions, all of whose starts are known without decoding; the same block may hold the 8 instructions above in only 21 bytes, but their starts need the chain.

**Visual representation.**

```mermaid
flowchart LR
    subgraph FIX["Fixed length: 4 bytes each"]
        direction LR
        f0["I0 at 0"] --- f1["I1 at 4"] --- f2["I2 at 8"] --- f3["I3 at 12"]
    end
    subgraph VAR["Variable length"]
        direction LR
        v0["I0 at 0<br/>3 bytes"] --> v1["I1 at 3<br/>1 byte"] --> v2["I2 at 4<br/>5 bytes"] --> v3["I3 at 9"]
    end
```

In the fixed case the boxes are independent; in the variable case each arrow is a dependence: the next start is known only after decoding the previous length.

**Practical relevance.** This is one of the main reasons x86 front ends are large and power-hungry, and one reason RISC-V and ARM keep their encodings regular.

### 2.4 Addressing Modes and the Load-Store Architecture

**Definition.** An **addressing mode** is a rule for computing the location of an operand. A **load-store architecture** allows only load and store instructions to access memory; all other instructions operate on registers.

**Intuition.** In a load-store machine, memory is a warehouse reached only by delivery trucks (`LOAD`, `STORE`); all the work happens at the workbench (registers).

**Purpose and significance.** Restricting memory access separates address computation and memory access from arithmetic. Each instruction then uses a predictable subset of the pipeline stages with predictable timing.

**Detailed explanation.** RISC ISAs usually provide register, immediate and base+displacement modes only. CISC ISAs add indirect, indexed, scaled-index, auto-increment/decrement and even memory-indirect modes, so one instruction may need several memory accesses and several address additions.

**Types and classifications.**

| Mode | Operand location | Typical in |
|---|---|---|
| Register | in a register | both |
| Immediate | in the instruction | both |
| Base + displacement | $M[R+d]$ | both |
| Indexed / scaled index | $M[R_b+R_i\cdot s+d]$ | CISC (x86), some RISC |
| Auto-increment | $M[R]$, then $R\leftarrow R+s$ | CISC (VAX), ARM |
| Memory indirect | $M[M[a]]$ | CISC (VAX) |

**Mathematical or technical formulation.** The effective address for base+displacement is $EA=[R_b]+\text{sext}(d)$, one addition in EX. For scaled index it is $EA=[R_b]+[R_i]\cdot s+d$, one multiplication by a power of two (a shift) and two additions. Example: with $R_b=1000$, $R_i=3$, $s=4$, $d=8$, $EA=1000+12+8=1020$.

**Short example.** `LW R1,8(R2)` loads $M[R_2+8]$; the CISC form `ADD R1,8(R2)` adds the loaded value to $R_1$ in one instruction.

**Visual representation.**

```mermaid
flowchart LR
    subgraph RISC["RISC: separate steps"]
        direction LR
        L1["LW R1,A"] --> L2["LW R2,B"] --> AD["ADD R3,R1,R2"] --> S1["SW R3,C"]
    end
    subgraph CISC["CISC: one instruction"]
        direction LR
        C1["ADD C,A,B<br/>3 memory references"]
    end
```

Both perform the same three data accesses; RISC exposes them as separate instructions, which lets the compiler schedule and reuse loaded values.

**Practical relevance.** The load-store restriction is the single most important RISC property for pipelining and for compiler optimisation.

### 2.5 Control Design and Pipelining

**Definition.** Control design is the choice between hardwired and microprogrammed control (Topic 4); pipelining is the overlapped execution of Topic 5.

**Intuition.** Few and regular instructions have few and regular control patterns, so a small hardwired logic block suffices. Many irregular, multi-step instructions are easier to write as short microprograms.

**Purpose and significance.** The ISA decides how hard it is to control and to pipeline the machine, and therefore the achievable clock rate and CPI.

**Detailed explanation.** RISC instructions use the five stages uniformly, so one instruction can start every cycle. CISC instructions may need an address computation, one or two memory reads, an ALU operation and a memory write, in variable numbers of cycles; the pipeline stages are used unevenly and hazards are more complex.

**Types and classifications.** Typical tendencies (not absolute rules): RISC with hardwired control; CISC with microcode for complex instructions and hardwired decode for simple ones.

**Mathematical or technical formulation.** An ideal pipeline reaches $\text{CPI}=1$; a multi-cycle CISC implementation has $\text{CPI}=\sum_ip_ic_i$ with $c_i\ge3$ for many instructions. Example: an instruction mix whose average takes 4 cycles has $\text{CPI}=4$, against about $1.2$ for a RISC pipeline.

**Short example.** A string-copy instruction (`REP MOVS`) in microcode runs a loop of micro-operations without further instruction fetches.

**Visual representation.** See the diagram of the RISC reasoning chain in Section 2.2 and the micro-operation diagram in Section 2.6.

**Practical relevance.** This is why the "RISC versus CISC" question became a question about *microarchitecture* once both sides adopted pipelines, caches and branch prediction.

### 2.6 Micro-operations and Modern Convergence

**Definition.** A **micro-operation ($\mu$-op)** is a simple, fixed-format internal operation into which a complex instruction is translated by the decoder. **Convergence** is the tendency of CISC and RISC designs to resemble each other internally.

**Intuition.** The x86 chip is a translator in front of a RISC engine: it accepts the old complex instructions (for compatibility) and converts them into simple ones (for speed).

**Purpose and significance.** It allows an old, complex ISA to benefit from RISC techniques (fixed length, pipelining, out-of-order execution) without breaking software compatibility.

**Detailed explanation.** A decoder converts each instruction into one or more micro-operations. Simple instructions become one $\mu$-op; instructions with a memory operand become a load $\mu$-op plus an ALU $\mu$-op; rare complex instructions are produced by a microcode ROM as long sequences. The back end executes the $\mu$-ops in a RISC-like pipeline.

**Types and classifications.**

| Trend | Effect |
|---|---|
| Modern x86 processors **decode CISC instructions into simple micro-operations** executed by a RISC-like internal pipeline | CISC at the interface, RISC inside |
| RISC ISAs have grown (vector extensions, compressed 16-bit encodings, more addressing and complex instructions) | RISC at the interface, richer than "reduced" |
| Both use caches, deep pipelines, branch prediction, superscalar and out-of-order execution | microarchitecture dominates performance |
| Dense encodings still help instruction-cache efficiency | code size matters again |

**Mathematical or technical formulation.** If a CISC program averages $u$ micro-operations per instruction and the back end executes $\text{CPI}_\mu$ cycles per micro-operation (plus stalls), then $\text{CPI}_{\text{CISC}}=u\cdot\text{CPI}_\mu\cdot(1+\sigma)$, where $\sigma$ is the fractional stall overhead. Example: $u=1.83$, $\text{CPI}_\mu=1$, $\sigma=0$ gives $1.83$ (Section 5.3); with $\sigma=0.2$, $2.20$.

**Short example.** `ADD [M],R` becomes three $\mu$-ops: load, add, store.

**Visual representation.**

```mermaid
flowchart LR
  X["Variable-length<br/>CISC instructions"] --> DEC["Decoder<br/>translator"]
  DEC --> UOP["Micro-operations<br/>fixed, simple"]
  UOP --> PIPE["RISC-style pipeline<br/>and execution units"]
  PIPE --> RES["Results in order"]
```

The decoder pays a translation cost once (often cached) and then the back end enjoys the RISC benefits; this is why the old slogan "RISC is faster" is no longer a safe exam statement.

**Practical relevance.** It explains why a modern x86 processor and a modern ARM processor have similar internal structure even though their interfaces are very different.

## 3. Detailed Theory and Working Mechanisms

### 3.1 Performance: why neither is "always faster"

Using the CPU performance equation (Topic 1):

$$T=IC\times CPI\times\tau=\frac{IC\times CPI}{f}$$

where $IC$ is the instruction count, $CPI$ the average cycles per instruction, $\tau$ the clock period and $f=1/\tau$ the clock frequency.

| Factor | RISC | CISC |
|---|---|---|
| $IC$ | higher | lower |
| $CPI$ | lower (close to 1 when pipelined) | higher (multi-cycle, memory operands) |
| $f$ | often higher (simple stages) | often limited by decode complexity |

No general claim about the winner follows from the ISA alone; it depends on the programs, the compilers and especially the **microarchitecture** (pipeline depth, caches, branch prediction). The formal break-even condition is derived in Section 4.1.

### 3.2 Why CISC came first (1960s to 1970s)

- Main memory was small, slow and expensive, so **dense code** (fewer, longer instructions) saved memory and fetch time.
- Compilers were weak and assembly programming was common, so a large **semantic gap** between high-level languages and machine instructions encouraged powerful instructions (procedure call, string operations, polynomial evaluation).
- Microprogrammed control stores (Topic 4) were much faster than main memory, so adding an instruction cost only microcode.

### 3.3 Why RISC appeared (1980s)

- Studies of compiled programs showed that a small subset of simple instructions (loads, stores, moves, adds, branches) accounted for most executed instructions; complex instructions were rarely used.
- Microcode overhead slowed even simple instructions; a complex decoder took chip area that could instead hold registers and cache.
- Faster memory (caches) removed the argument for dense code, and better compilers could use simple, regular instructions.
- Simple fixed-format instructions fit the **pipelining** of Topic 5: CPI near 1.

```mermaid
timeline
    title Rough history of the debate
    1960s-70s : Small slow memory : weak compilers : microcode : CISC dominant
    Early 1980s : Studies of compiled code : simple instructions dominate : RISC research
    Late 1980s-90s : RISC pipelines, caches : x86 adds micro-op translation
    2000s onward : Mobile and embedded favour RISC cores : microarchitecture decides
```

### 3.4 Further RISC techniques *(supplementary)*

Some RISC designs add **register windows** (SPARC: overlapping register sets to make procedure calls cheap), **delayed branches** (Topic 5) and a hardwired zero register. Some CISC designs add instructions that are easy to decode into $\mu$-ops. These details differ between machines; the examinable core is the table of Section 2.2.

### 3.5 Assumptions and limitations

- The comparison assumes the same program and compiler quality; compilers differ for the two styles.
- CPI figures are averages over a mix; a different workload changes them.
- Power, area and design cost also matter in practice but are outside the performance equation.
- The history is a simplification; designs overlapped in time and ideas moved between the two camps.

## 4. Mathematical Foundations and Derivations

### 4.1 Break-even condition

**Statement.** RISC is faster than CISC if and only if

$$\frac{IC_R}{IC_C}<\frac{CPI_C/f_C}{CPI_R/f_R}.$$

**Origin and intuition.** RISC executes more instructions, each cheaper; it wins when the extra instructions cost less than the per-instruction saving.

**Symbols.** Subscripts $R$ and $C$ denote the RISC and CISC machines; $IC$, $CPI$ and $f$ as above.

**Assumptions.** The same program, so the two instruction counts are different encodings of the same work; execution time is the only criterion.

**Derivation.**

1. $T_R=IC_R\cdot CPI_R/f_R$ and $T_C=IC_C\cdot CPI_C/f_C$.
2. RISC is faster when $T_R<T_C$: $IC_R\cdot CPI_R/f_R<IC_C\cdot CPI_C/f_C$.
3. Divide both sides by $IC_C\cdot CPI_R/f_R>0$: $IC_R/IC_C<(CPI_C/f_C)/(CPI_R/f_R)$. $\blacksquare$

**Interpretation.** The right-hand side is how much cheaper (in time) a RISC instruction is than a CISC instruction. If a RISC program needs 1.5 times as many instructions, RISC still wins whenever each instruction is more than 1.5 times cheaper.

**Worked example.** $CPI_C=4.0$, $CPI_R=1.25$, equal clocks: the right-hand side is $3.2$; with $IC_R/IC_C=1.6$ RISC wins by a factor $3.2/1.6=2$.

### 4.2 Weighted CPI and the flip point

**Statement.** $\text{CPI}=\sum_ip_i\,c_i$, and for equal clocks the two machines tie when

$$CPI_C^*=\frac{IC_R}{IC_C}\,CPI_R.$$

**Derivation.** CPI is the expectation of cycles over the instruction mix with probabilities $p_i$. For equal clocks, $T_R=T_C$ gives $IC_R\,CPI_R=IC_C\,CPI_C$, so $CPI_C^*=(IC_R/IC_C)CPI_R$; CISC wins when its CPI is below this value.

**Worked example.** $IC_R/IC_C=1.6$ and $CPI_R=1.25$ give $CPI_C^*=2.0$. A CISC machine with $CPI<2.0$ beats the RISC machine; with $CPI=4.0$ it loses. Section 5.1 prints the winner for several CPI values.

### 4.3 Code size and instruction-fetch bandwidth

**Statement.** $\text{size}=IC\times\bar b$ and $\text{bandwidth}=\text{size}/T$.

**Derivation.** Each executed instruction (assuming straight-line code, no re-use) must be fetched once, so the bytes fetched equal the code size traversed; dividing by the run time gives the average fetch bandwidth.

**Worked example.** CISC: $10^6\times3.5=3.5$ MB in $1.6$ ms: $2.19$ GB/s. RISC: $1.6\times10^6\times4=6.4$ MB in $0.8$ ms: $8.0$ GB/s. RISC needs about $3.7$ times the instruction bandwidth, one reason it needs a good instruction cache.

### 4.4 CPI of a micro-op machine

**Statement.** $\text{CPI}=u\cdot\text{CPI}_\mu\cdot(1+\sigma)$ with $u=\sum_ip_iu_i$ the average number of micro-operations per instruction.

**Derivation.** Each instruction produces $u_i$ micro-operations, so the average is $\sum p_iu_i$. If the back end spends $\text{CPI}_\mu$ cycles per micro-operation, the base CPI is $u\,\text{CPI}_\mu$, and stalls add a fraction $\sigma$.

**Worked example.** With the mix of Section 5.3, $u=1.83$; at $\text{CPI}_\mu=1$ and $\sigma=0$, $\text{CPI}=1.83$, which is close to the 1.8 of the "newer CISC" in Example 1 and below the flip point of 2.0.

### 4.5 Fixed versus variable length boundary computation

**Statement.** Finding the start of the $i$-th instruction needs $O(1)$ time for fixed length and $\Theta(i)$ dependent steps for variable length (without help from predecode information).

**Derivation.** Fixed: $s_i=iL$. Variable: $s_i=s_{i-1}+\ell_{i-1}$, where $\ell_{i-1}$ is known only after decoding instruction $i-1$, so each start depends on the previous one: a chain of $i$ steps.

**Worked example.** For 8 instructions, the fixed starts are produced in 1 step and the variable ones in 8 sequential steps (Section 5.2).


## 5. Executable Models (Python)

### 5.1 Comparing two designs

The program computes execution time, speedup, code size, the break-even instruction-count ratio, the CPI at which the winner flips, the weighted CPI of a mix, and the instruction-fetch bandwidth.

**Pseudocode.**

```text
T(machine) <- IC * CPI / f
breakeven <- (CPI_C / f_C) / (CPI_R / f_R)
RISC wins  iff  IC_R / IC_C < breakeven
flip CPI_C <- IC_R * CPI_R / IC_C       (equal clocks)
CPI(mix) <- sum of fraction * CPI over the classes
```

```python
def run_time(ic, cpi, ghz):
    """Execution time in milliseconds."""
    return ic * cpi / (ghz * 1e9) * 1e3

def compare(cisc, risc):
    """Each machine = (IC, CPI, GHz, avg bytes per instruction)."""
    tc, tr = run_time(*cisc[:3]), run_time(*risc[:3])
    size_c = cisc[0] * cisc[3]
    size_r = risc[0] * risc[3]
    ratio = (cisc[1] / cisc[2]) / (risc[1] / risc[2])
    return tc, tr, tc / tr, size_r / size_c, ratio

cisc = (1.0e6, 4.0, 2.5, 3.5)
risc = (1.6e6, 1.25, 2.5, 4.0)
tc, tr, sp, size, be = compare(cisc, risc)
print(f"CISC {tc:.2f} ms, RISC {tr:.2f} ms, speedup {sp:.2f}")
print(f"RISC code is {size:.2f}x larger; "
      f"break-even IC ratio {be:.2f}")
print(f"code: CISC {cisc[0]*cisc[3]/1e6:.1f} MB, "
      f"RISC {risc[0]*risc[3]/1e6:.1f} MB")

# (c) newer CISC implementation, CPI 1.8
c2 = (1.0e6, 1.8, 2.5, 3.5)
tc2, tr, sp2, _, be2 = compare(c2, risc)
print(f"CISC CPI 1.8: {tc2:.2f} ms vs RISC {tr:.2f} ms,",
      f"CISC faster by {tr/tc2:.2f}")

# where does the winner flip? equal times at CPI_C = IC_R*CPI_R/IC_C
flip = risc[0] * risc[1] / cisc[0]
print(f"winner flips at CISC CPI = {flip:.2f}")
for cpi in (1.5, 2.0, 2.5, 4.0):
    t = run_time(cisc[0], cpi, 2.5)
    who = "tie" if abs(t - tr) < 1e-9 else (
        "CISC wins" if t < tr else "RISC wins")
    print(f"  CISC CPI {cpi:.1f}: {t:.2f} ms  {who}")

# instruction-mix CPI (RISC), then compare with a CISC machine
mix = [(0.50, 1.0), (0.25, 1.4), (0.10, 1.0), (0.15, 1.6)]
cpi_r = sum(p * c for p, c in mix)
tr = run_time(1.2e6, cpi_r, 2.5)
tc = run_time(0.8e6, 3.0, 2.0)
be = (3.0 / 2.0) / (cpi_r / 2.5)
print(f"mix CPI {cpi_r:.2f}: RISC {tr:.3f} ms, CISC {tc:.2f} ms")
print(f"speedup {tc/tr:.2f}, break-even {be:.2f}, actual 1.50")

# instruction-fetch bandwidth = code size / run time (Example 1)
for name, mb, ms in (("CISC", 3.5, 1.6), ("RISC", 6.4, 0.8)):
    print(f"{name} fetch bandwidth {mb / ms:.2f} GB/s")

# Q: flip point for IC_R = 2.4e6, CPI_R = 1.2, IC_C = 1.5e6
print("flip CPI = %.2f" % (2.4e6 * 1.2 / 1.5e6))
# compressed encoding: 40% of RISC instructions are 2 bytes
avg = 0.4 * 2 + 0.6 * 4
print(f"compressed average {avg:.1f} B,",
      f"size {1.5e6 * avg / 1e6:.1f} MB",
      f"vs {1.5e6 * 4 / 1e6:.1f} MB")
```

Output:

```text
CISC 1.60 ms, RISC 0.80 ms, speedup 2.00
RISC code is 1.83x larger; break-even IC ratio 3.20
code: CISC 3.5 MB, RISC 6.4 MB
CISC CPI 1.8: 0.72 ms vs RISC 0.80 ms, CISC faster by 1.11
winner flips at CISC CPI = 2.00
  CISC CPI 1.5: 0.60 ms  CISC wins
  CISC CPI 2.0: 0.80 ms  tie
  CISC CPI 2.5: 1.00 ms  RISC wins
  CISC CPI 4.0: 1.60 ms  RISC wins
mix CPI 1.19: RISC 0.571 ms, CISC 1.20 ms
speedup 2.10, break-even 3.15, actual 1.50
CISC fetch bandwidth 2.19 GB/s
RISC fetch bandwidth 8.00 GB/s
flip CPI = 1.92
compressed average 3.2 B, size 4.8 MB vs 6.0 MB
```

The first lines reproduce Example 1 (parts a, b, d), the next lines part (c) and the flip point of Section 4.2: the sweep shows that CISC wins below $CPI=2.0$, ties at $2.0$ and loses above. The mix computation reproduces Q1 of Section 10; the final lines give the numbers of Sections 4.3 and Q4, Q5. Edge cases: if the clocks differ, the break-even ratio carries the ratio of frequencies; equal times print as a tie. Complexity: $O(1)$ arithmetic per comparison.

### 5.2 Code size and instruction boundaries

```python
# code size of C = A + B in three styles (bytes per instruction:
# opcode 1, register 1, address 4; RISC instructions are 4 bytes)
styles = [("memory-to-memory", [1 + 3 * 4], 3),
          ("register-memory", [1 + 1 + 4] * 3, 3),
          ("load-store RISC", [4] * 4, 3)]
print(f"{'style':18s}{'instr':>6s}{'bytes':>7s}{'data refs':>10s}")
for name, sizes, refs in styles:
    print(f"{name:18s}{len(sizes):6d}{sum(sizes):7d}{refs:10d}")

# finding instruction boundaries in a 32-byte fetch block
lengths = [3, 1, 5, 2, 4, 2, 3, 1]     # variable length, bytes

def boundaries(lens):
    """Each start depends on the previous instruction's length."""
    starts, pos = [], 0
    for n in lens:
        starts.append(pos)
        pos += n                     # serial dependence chain
    return starts, pos

starts, end = boundaries(lengths)
print("variable starts:", starts)
print("  chain of", len(lengths), "dependent steps")
print("fixed starts   :", [4 * i for i in range(8)])
print("  computed in parallel, 1 step")
print("bytes used:", end, "variable vs", 4 * len(lengths), "fixed")
```

Output:

```text
style              instr  bytes data refs
memory-to-memory       1     13         3
register-memory        3     18         3
load-store RISC        4     16         3
variable starts: [0, 3, 4, 9, 11, 15, 17, 20]
  chain of 8 dependent steps
fixed starts   : [0, 4, 8, 12, 16, 20, 24, 28]
  computed in parallel, 1 step
bytes used: 21 variable vs 32 fixed
```

The first table is the table of Section 2.1. The last block shows the boundary problem of Section 2.3: the eight variable-length instructions occupy 21 bytes instead of 32, but their start addresses form a chain of 8 dependent steps, while the fixed-length starts are computed independently.

### 5.3 Translation into micro-operations *(illustrative)*

```python
# toy CISC instruction -> micro-operation translation
UOPS = {
    "ADD R,R":    ["add"],
    "MOV R,[M]":  ["load"],
    "ADD R,[M]":  ["load", "add"],
    "ADD [M],R":  ["load", "add", "store"],
    "PUSH R":     ["sub sp", "store"],
    "CALL f":     ["sub sp", "store pc", "jump"],
}
def rep_movs(n):
    """Copy n words: per element 6 micro-operations."""
    return ["load", "store", "add src", "add dst",
            "dec cnt", "branch"] * n

mix = [("ADD R,R", .35), ("MOV R,[M]", .20), ("ADD R,[M]", .20),
       ("ADD [M],R", .09), ("PUSH R", .08), ("CALL f", .07)]
total = sum(p * len(UOPS[i]) for i, p in mix)
total += 0.01 * len(rep_movs(4))          # 1% REP MOVS, n = 4
print(f"{'instruction':12s}{'uops':>5s}")
for i, _ in mix:
    print(f"{i:12s}{len(UOPS[i]):5d}")
print(f"{'REP MOVS 4':12s}{len(rep_movs(4)):5d}")
print(f"average micro-ops per instruction = {total:.2f}")
print(f"CPI at 1 micro-op per cycle      = {total:.2f}")
print(f"CPI with 20% extra stall cycles   = {total * 1.2:.2f}")
```

Output:

```text
instruction  uops
ADD R,R         1
MOV R,[M]       1
ADD R,[M]       2
ADD [M],R       3
PUSH R          2
CALL f          3
REP MOVS 4     24
average micro-ops per instruction = 1.83
CPI at 1 micro-op per cycle      = 1.83
CPI with 20% extra stall cycles   = 2.20
```

The mix is invented for the illustration (it is not a measurement of any real program). Most instructions yield 1 to 3 micro-operations; the single complex `REP MOVS` yields 24 and, although it is only 1% of the instructions, contributes $0.24$ of the $1.83$ micro-operations per instruction on average.

## 6. Worked Examples and Problem Solving

### Example 1: comparing a CISC and a RISC machine

**Problem.** The same program is compiled for a CISC machine and a RISC machine, both at 2.5 GHz. CISC: $IC=1.0\times10^6$, $CPI=4.0$, average instruction length 3.5 bytes. RISC: $IC=1.6\times10^6$, $CPI=1.25$, fixed 4-byte instructions. (a) Find both execution times and the speedup. (b) Compare code sizes. (c) A newer CISC implementation (same ISA, same $IC$) achieves $CPI=1.8$ at the same clock. Which machine is now faster? (d) What is the break-even instruction-count ratio in (a)?

**Given.** $f=2.5$ GHz, so $\tau=0.4$ ns.

**Approach.** Apply $T=IC\times CPI\times\tau$ to each machine; compare sizes as $IC\times$ bytes; use the break-even formula (Section 4.1).

**(a) Execution times.**

$$T_C=10^6\times4.0\times0.4\text{ ns}=1.6\text{ ms},\qquad T_R=1.6\times10^6\times1.25\times0.4\text{ ns}=0.8\text{ ms}$$

Speedup of RISC over CISC $=T_C/T_R=1.6/0.8=2.0$. RISC needs 60% more instructions but each costs only $1.25/4.0$ of the cycles.

**(b) Code size.** CISC: $10^6\times3.5=3.5$ MB. RISC: $1.6\times10^6\times4=6.4$ MB. The RISC code is $6.4/3.5=1.83$ times larger, which raises instruction-cache pressure and fetch bandwidth.

**(c) Improved CISC.**

$$T_C'=10^6\times1.8\times0.4\text{ ns}=0.72\text{ ms}<0.8\text{ ms}=T_R$$

The CISC machine is now faster by $0.8/0.72=1.11$. The ISA did not change; the microarchitecture (a pipelined, micro-op based core) did.

**(d) Break-even.** $\dfrac{CPI_C/f_C}{CPI_R/f_R}=\dfrac{4.0}{1.25}=3.2$ (same clock). RISC wins while $IC_R/IC_C<3.2$; here the ratio is $1.6$, so RISC wins by a margin of 2.

**Interpretation.** Instruction count and CPI trade off against each other, and the winner flips when CPI changes. A claim that one paradigm is always faster is therefore unsound. Complexity: $O(1)$.

### Example 2: where does the winner flip?

**Problem.** For the machines of Example 1, find the CISC CPI at which they tie and the winner for $CPI_C=1.5,\,2.5$.

**Solution.** By Section 4.2, $CPI_C^*=(1.6\times10^6/10^6)\times1.25=2.0$. $CPI_C=1.5$: $T_C=10^6\times1.5\times0.4=0.60$ ms, so CISC wins; $CPI_C=2.5$: $1.00$ ms, so RISC wins ($0.8$ ms). Section 5.1 prints the same sweep.

**Interpretation.** The RISC advantage is not a property of the ISA but of a *CPI gap*: it disappears as the CISC microarchitecture improves from $CPI=4$ to $CPI=2$.

### Example 3: from an instruction to micro-operations

**Problem.** Translate `ADD R1,[M]`, `ADD [M],R1` and `CALL f` into micro-operations and say what CPI follows for the mix of Section 5.3.

**Solution.** `ADD R1,[M]`: load, add (2 micro-operations). `ADD [M],R1`: load, add, store (3). `CALL f`: subtract from the stack pointer, store the return address, jump (3). With the mix of Section 5.3, $u=1.83$ micro-operations per instruction, so $\text{CPI}=1.83$ at one micro-operation per cycle and $2.20$ with 20% stalls.

**Interpretation.** A "CISC" instruction becomes the same load/compute/store sequence that a RISC compiler would have emitted, which is why the internal machine looks like RISC. The decoder, not the program, creates the sequence.

### Example 4: locating instruction boundaries

**Problem.** A fetch block holds variable-length instructions of $3,1,5,2,4,2,3,1$ bytes. Find the start of each, and compare with a fixed 4-byte ISA.

**Solution.** Cumulative sums: $0,3,4,9,11,15,17,20$; the block of 8 instructions ends at byte 21. Fixed length: $0,4,8,\dots,28$, ending at byte 32. The variable stream is $21/32=66\%$ of the size; but each start depends on the previous length (8 dependent steps), whereas the fixed starts can be formed in parallel (1 step).

**Interpretation.** Density costs decode time: a wide, fast decoder is simple for fixed length and complex for variable length.

## 7. Comparative Analysis

### 7.1 RISC versus CISC summary

| | RISC | CISC |
|---|---|---|
| Instruction count | higher | lower |
| CPI | low (about 1 when pipelined) | higher |
| Length / formats | fixed / few | variable / many |
| Addressing modes | few | many |
| Memory operands | load-store only | allowed in ALU instructions |
| Registers | many (32+) | fewer (8 to 16) |
| Code size | larger | smaller |
| Control | hardwired | microprogrammed or hybrid |
| Pipelining | easy | harder (micro-ops help) |
| Decode hardware | small, parallel | large, sequential parts |
| Examples | MIPS, ARM, RISC-V, SPARC | VAX, x86, IBM z |

### 7.2 Myths versus facts

| Statement | Verdict | Why |
|---|---|---|
| "RISC has fewer instructions" | false | "reduced" refers to complexity; modern RISC ISAs have hundreds of instructions |
| "RISC is always faster" | false | $T=IC\times CPI\times\tau$; Example 1(c) reverses the winner |
| "CISC code is always smaller" | usually, not always | the register-memory form in Section 2.1 is larger than the load-store form |
| "x86 is CISC inside" | false for modern cores | instructions are translated into micro-operations |
| "RISC means hardwired control, CISC means microcode" | tendency only | real designs mix both |

### 7.3 Commonly confused pairs

- **Load-store versus register-memory:** in load-store, memory is touched only by loads and stores; in register-memory an ALU instruction can take one memory operand.
- **Microcode versus micro-operations:** microcode is the stored control program of Topic 4; micro-operations are the internal decoded instructions of the modern front end (microcode may supply them for rare instructions).
- **ISA versus microarchitecture:** the ISA is the visible interface; the microarchitecture (pipeline, caches, predictors) is its implementation. Two processors may share an ISA and differ greatly in speed.

## 8. Real-World Applications and Case Studies

- **Mobile and embedded devices.** ARM cores (RISC) dominate smartphones, tablets and microcontrollers because simple decode and pipelines use little power; ARM-based laptop and desktop chips (for example Apple's M-series) show RISC at high performance.
- **Personal computers and servers.** x86 (CISC interface, micro-op core) dominates because of the enormous installed software base; compatibility, not instruction-set merit, is the main reason.
- **Open RISC-V.** An open, modular RISC ISA with a small base (32-bit fixed instructions) and optional extensions (compressed 16-bit, vector, multiply), used in education, embedded systems and custom chips.
- **Mainframes.** The IBM z architecture is a CISC ISA that has been maintained for decades for compatibility; its implementations are heavily pipelined and use internal translation.
- **Compilers.** A RISC compiler must schedule instructions to avoid load-use stalls (Topic 5), allocate many registers and combine address arithmetic; a CISC compiler selects among many instructions and addressing modes.

**Case study: moving software between ISAs.** A program compiled for x86 is re-compiled for an ARM server. The instruction count rises (more, simpler instructions) while CPI falls; the result depends on the compiler, the cache sizes and the memory system, not on the ISA alone. Binary compatibility is lost, which is why large installed software bases make the ISA of an ecosystem so hard to change. **Benefits:** lower power and a simpler core for ARM, a huge compatible software base for x86. **Limitations:** neither number alone (instruction count or CPI) determines performance.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** "RISC means fewer instructions" is a misreading. **Reduced** means each instruction is simpler (uniform, single-cycle in a pipeline). A RISC program usually needs **more** instructions than the CISC program, and modern RISC ISAs contain hundreds of opcodes.

> **Watch Out:** Writing "RISC is faster than CISC" without qualification loses marks. State $T=IC\times CPI\times\tau$ and show that the result depends on all three factors, and that modern CISC processors translate to micro-operations and run on RISC-like cores.

> **Watch Out:** Do not equate RISC with "hardwired, no microcode" and CISC with "microcode" as an absolute rule. These are **typical** tendencies; real processors mix both, and a RISC instruction may still be microcoded (rare complex ones) while x86 common instructions are decoded directly.

> **Watch Out:** Comparing only the instruction counts or only the CPIs. A lower CPI with a much higher instruction count may or may not win; always compute (or compare) the product $IC\times CPI/f$.

> **Watch Out:** Forgetting the clock rate in the break-even ratio when the two machines have different frequencies. The right-hand side is $(CPI_C/f_C)/(CPI_R/f_R)$, not $CPI_C/CPI_R$ alone.

> **Watch Out:** Assuming code size is the same as instruction count. Code size is $IC\times\bar b$: a RISC program has more instructions but each has a fixed length; a CISC program with fewer, longer instructions is usually (not always) smaller.

> **Watch Out:** Treating the "reduced" instruction set as the cause of RISC speed. The speed comes from what simplicity allows (pipelining, hardwired decode, a fast clock), which only works if the pipeline is kept full; a RISC design with poor scheduling or cache behaviour can lose.

> **Watch Out:** Saying that modern x86 is a RISC processor. It still has a CISC *interface*: the programmer sees variable-length instructions with memory operands; only the internal micro-operations are RISC-like.

## 10. Exam-Oriented Solved Problems

### Q1 (CPI from an instruction mix, then comparison)

*A RISC machine has this mix: ALU 50% (CPI 1), loads 25% (CPI 1.4 including load-use stalls), stores 10% (CPI 1), branches 15% (CPI 1.6). Its clock is 2.5 GHz and the program needs $1.2\times10^6$ instructions. The CISC version needs $0.8\times10^6$ instructions at $CPI=3.0$ and 2.0 GHz. Which is faster and by how much?*

$CPI_R=0.50(1)+0.25(1.4)+0.10(1)+0.15(1.6)=0.5+0.35+0.1+0.24=1.19$.

$T_R=1.2\times10^6\times1.19/(2.5\times10^9)=0.571$ ms. $T_C=0.8\times10^6\times3.0/(2.0\times10^9)=1.2$ ms.

RISC is faster by $1.2/0.571=2.10$. The break-even ratio is $(3.0/2.0)/(1.19/2.5)=3.15$ against the actual ratio $1.2/0.8=1.5$, confirming RISC wins comfortably here.

### Q2 (code size and instruction fetch for $C=A+B$)

*Using the encodings of Section 2.1, compare instruction count, code size and data accesses for the three styles, and say which uses least code memory and which least instructions.*

From the table: memory-to-memory 1 instruction, 13 bytes, 3 data accesses; register-memory 3 instructions, 18 bytes; load-store 4 instructions, 16 bytes. **Least instructions and least code bytes: memory-to-memory** (denser code). **Most instructions: load-store**, but its instructions are uniform and pipeline-friendly. Note that the register-memory form is larger than the load-store form in bytes here (18 against 16) because each instruction carries a 4-byte address, showing that "CISC is always denser" is also not guaranteed.

### Q3 (conceptual and MCQ)

*(a) Why do modern x86 processors convert instructions to micro-operations? (b) MCQ: Which is NOT a typical RISC characteristic? (i) fixed instruction length, (ii) load-store architecture, (iii) many complex addressing modes, (iv) large register file.*

(a) A variable-length, multi-operation instruction is hard to pipeline directly. Translating each into one or more fixed, simple micro-operations lets the processor use a RISC-style pipeline, out-of-order execution and aggressive scheduling while remaining compatible with the existing x86 software. The decode cost is paid at the front end and is partly hidden by caching decoded micro-operations.

(b) **(iii).** Many complex addressing modes are a CISC trait; RISC keeps only a few (register, immediate, base+displacement).

### Q4 (flip point)

*A RISC program needs $2.4\times10^6$ instructions at $CPI=1.2$; the CISC program needs $1.5\times10^6$ instructions; both machines run at the same clock. For which CISC CPI does the CISC machine win?*

**Solution.** $CPI_C^*=(2.4/1.5)\times1.2=1.92$. The CISC machine wins if its CPI is below $1.92$, ties at $1.92$, and loses above (Section 4.2). The program of Section 5.1 prints the same value. The margin is narrow: a CISC machine with $CPI=2$ would already lose by about 4%.

### Q5 (code size with compressed encodings)

*A CISC program has $10^6$ instructions of 3 bytes on average; the RISC program has $1.5\times10^6$ fixed 4-byte instructions. A RISC variant with 16-bit compressed forms encodes 40% of its instructions in 2 bytes. Compare the sizes.*

**Solution.** CISC: $10^6\times3=3.0$ MB. RISC: $1.5\times10^6\times4=6.0$ MB (twice the CISC size). Compressed RISC: average length $0.4\times2+0.6\times4=3.2$ bytes, size $1.5\times10^6\times3.2=4.8$ MB, a 20% reduction. The compressed RISC code is still $1.6$ times larger than the CISC code, but the gap shrinks, which is why modern RISC ISAs offer compressed encodings.

### Q6 (micro-operation CPI)

*In the mix of Section 5.3, a CISC instruction averages 1.83 micro-operations; the back end executes one micro-operation per cycle with 20% stall overhead. The original machine had $CPI=4.0$. By how much is the new design faster, and how does it compare with the RISC machine of Example 1?*

**Solution.** $\text{CPI}=1.83\times1\times1.2=2.20$. Speedup over the old CISC $=4.0/2.20=1.82$. Against the RISC machine of Example 1 (flip point $CPI_C^*=2.0$) the CISC machine with $\text{CPI}=2.20$ is still slightly slower: $T_C=10^6\times2.2\times0.4=0.88$ ms against $0.80$ ms; without stalls ($\text{CPI}=1.83$) it would be faster ($0.73$ ms).

### Q7 (instruction boundaries)

*Variable-length instructions of $2,4,1,3,6$ bytes are stored from byte 0. Find the starts and the total length, and say how many dependent steps are needed to find the fifth start. Compare with fixed 4-byte instructions.*

**Solution.** Starts: $0,2,6,7,10$; the five instructions end at byte $16$. Finding the fifth start (10) needs the lengths of the first four instructions, i.e. a chain of 4 dependent additions (5 steps for the next boundary). Fixed length: starts $0,4,8,12,16$ (total 20 bytes), each computed directly from its index in one step, so all five are ready together. The variable stream is $16/20=80\%$ of the size.

### Q8 (short answers)

(a) *Why does a load-store architecture help pipelining?* Memory is used only by loads and stores, so every other instruction uses the stages in a fixed pattern and memory operands cannot create extra stalls or structural conflicts in the ALU stage. (b) *Why do RISC machines have many registers?* Because operands must be in registers before use; more registers keep values out of memory. (c) *Name two CISC addressing modes absent from most RISC machines.* Memory-indirect and auto-increment (or scaled indexed). (d) *Why is fixed length helpful for superscalar issue?* All starts in a fetch block are known at once, so several instructions can be decoded in parallel.

### Q9 (derive the break-even condition)

*Prove that, for the same program, RISC is faster iff $IC_R/IC_C<(CPI_C/f_C)/(CPI_R/f_R)$, and state the corresponding condition when the clocks are equal.*

**Solution.** Execution times are $T_R=IC_R\,CPI_R/f_R$ and $T_C=IC_C\,CPI_C/f_C$. $T_R<T_C\iff IC_R\,CPI_R/f_R<IC_C\,CPI_C/f_C$. Dividing by the positive quantity $IC_C\,CPI_R/f_R$ gives the stated inequality. For equal clocks the frequencies cancel: $IC_R/IC_C<CPI_C/CPI_R$, i.e. the RISC instruction-count penalty must be smaller than the CISC CPI penalty.

### Q10 (diagram: the front end of a modern x86 core)

*Draw and explain the path from instruction bytes to execution in a modern x86 processor.*

```mermaid
flowchart LR
    IC["Instruction cache<br/>variable-length bytes"] --> PD["Length predecode<br/>find boundaries"]
    PD --> DEC["Decoders<br/>simple: 1 micro-op<br/>complex: several"]
    DEC --> UC["Micro-op cache"]
    UCODE["Microcode ROM<br/>very complex instructions"] --> UQ
    DEC --> UQ["Micro-op queue"]
    UC --> UQ
    UQ --> OOO["Out-of-order<br/>RISC-like core"]
```

**Solution.** Bytes come from the instruction cache; predecode marks instruction boundaries (breaking the serial chain of Section 2.3); the decoders translate simple instructions into one micro-operation and others into several; very complex instructions come from a microcode ROM; a micro-operation cache stores already-decoded sequences so loops bypass the decoders; the micro-operation queue feeds the out-of-order back end, which executes fixed, simple micro-operations in a RISC-like manner. The front end pays the CISC cost; the back end enjoys the RISC benefits.

## 11. Independent Practice Questions

1. A program has $2\times10^6$ instructions on a CISC machine with $CPI=5$ at 1.6 GHz. On a RISC machine it needs $3.4\times10^6$ instructions at $CPI=1.3$ and 2 GHz. Find both execution times and the speedup, the break-even instruction-count ratio, and the code-size ratio if the CISC average instruction is 3 bytes and RISC instructions are 4 bytes.

2. Write the RISC-style (load-store, fixed length) and a register-memory CISC-style instruction sequence for $X\leftarrow Y+Z\times W$ with all four variables in memory, and compare the instruction counts, number of memory references for data, and approximate code size under assumptions that you state.

3. Explain why fixed-length instructions and a load-store architecture make pipelining easier, and discuss how a modern CISC processor retains compatibility yet still benefits from RISC techniques. Discuss whether the original RISC-versus-CISC debate still matters today.

4. A RISC-style 32-bit instruction word has a 6-bit opcode and 16 general registers. Give the field layout (with bit ranges) of a three-register format and of a register-immediate format, the number of spare bits in each, the range of the signed immediate, and the number of distinct opcodes available. State what would change if the register file were doubled.

5. A CISC machine decodes its instructions into micro-operations: 60% of its instructions give 1 micro-operation, 30% give 2 and 10% give 4. The back end executes one micro-operation per cycle and 15% of the cycles are stalls. The same program compiled for a RISC machine (same clock) needs 1.4 times as many instructions at $CPI=1.2$ relative to the CISC instruction count. Compute the CISC CPI and decide which machine is faster and by how much. State the CISC CPI below which the CISC machine would win.

## 12. Quick Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| RISC | small set of simple, fixed-length instructions, load-store architecture, many registers, easily pipelined, hardwired control |
| CISC | large set of complex, variable-length instructions, many addressing modes, memory operands in ALU instructions, microcoded or hybrid control |
| Load-store architecture | only load and store instructions access memory |
| Semantic gap | distance between high-level language operations and machine instructions |
| Micro-operation ($\mu$-op) | simple internal operation into which a CISC instruction is decoded |

### Comparison

| | RISC | CISC |
|---|---|---|
| Instruction count | higher | lower |
| CPI | low (about 1 when pipelined) | higher |
| Length / formats | fixed / few | variable / many |
| Addressing modes | few | many |
| Registers | many (32+) | fewer (8 to 16) |
| Code size | larger | smaller |
| Control | hardwired | microprogrammed or hybrid |
| Pipelining | easy | harder (micro-ops help) |
| Examples | MIPS, ARM, RISC-V, SPARC | VAX, x86 |

### Formulas

| Formula | Legend |
|---|---|
| $T=IC\times CPI\times\tau=\dfrac{IC\times CPI}{f}$ | instruction count, cycles per instruction, clock period or frequency |
| RISC faster iff $\dfrac{IC_R}{IC_C}<\dfrac{CPI_C/f_C}{CPI_R/f_R}$ | break-even condition |
| $CPI_C^*=\dfrac{IC_R}{IC_C}CPI_R$ (equal clocks) | CISC wins below this CPI |
| $\text{CPI}=\sum_ip_ic_i$ | weighted by instruction mix |
| size $=IC\times\bar b$, bandwidth $=\text{size}/T$ | $\bar b$ average bytes |
| $\text{CPI}=u\,\text{CPI}_\mu(1+\sigma)$ | $u$ micro-operations per instruction, $\sigma$ stall fraction |

### History in one line each

- CISC: slow, small memory, weak compilers, microcode, dense code.
- RISC: caches and compilers improved, most executed instructions are simple, pipelining.
- Today: x86 translates to micro-ops, RISC ISAs add complex features, microarchitecture decides.

### Exam decision rules

- Never write "RISC is faster": compare $IC$, $CPI$ and clock.
- "Reduced" means simpler instructions, not necessarily fewer.
- Justify RISC features by pipelining: fixed length, load-store, few modes, many registers.
- Mention micro-op translation when asked about modern convergence.
- Fixed length: boundaries in parallel; variable length: a serial chain.

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Instruction formats and addressing (Topic 2), the performance equation (Topic 1).

**Connections within the course.**

- Topic 1: this topic is the standard application of $T=IC\times CPI\times\tau$ and of the "no single factor decides" lesson.
- Topic 2: the SM-16 instruction set is a tiny load-store (RISC-like) design; its fixed 16-bit format makes decoding trivial.
- Topic 4: hardwired versus microprogrammed control mirrors the RISC versus CISC split, and microcode survives for the complex instructions of CISC.
- Topic 5: the pipelining requirements of Section 2.5 are the reason for RISC's design choices.
- Topic 8: caches removed the memory-speed argument for dense code.

**Suggested resources.** Patterson and Hennessy, *Computer Organization and Design* (RISC-V or MIPS edition), and Hennessy and Patterson, *Computer Architecture: A Quantitative Approach* (ISA principles, appendix on instruction sets); Patterson and Ditzel (1980), "The case for the reduced instruction set computer"; Hamacher, Vranesic and Zaky, *Computer Organization and Embedded Systems*; Stallings, *Computer Organization and Architecture* (RISC and CISC chapters); the RISC-V specification (riscv.org) as an example of a modern open ISA. Established material: the performance equation, the design dimensions and the break-even derivation; the micro-operation mix and the fetch-bandwidth figures are illustrations, and the remarks marked *supplementary* are optional.
