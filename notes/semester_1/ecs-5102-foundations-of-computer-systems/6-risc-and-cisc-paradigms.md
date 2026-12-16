# RISC and CISC Paradigms

*ECS 5102 – Foundations of Computer Systems*

> **Intuition:** Imagine two kitchens. One has a few simple, standard tools, and every dish is made by a longer series of simple steps that any cook can perform quickly. The other has a gadget for every job, so a dish needs only one or two operations, but each gadget is complicated and slower to operate. The first is the **RISC** philosophy (Reduced Instruction Set Computer): many simple instructions, each executed fast. The second is **CISC** (Complex Instruction Set Computer): fewer, richer instructions, each doing more work. Neither kitchen is faster for every dish; what matters is the total time, which is (number of steps) $\times$ (time per step).

## 1. The Two Paradigms

**CISC** processors provide a large set of instructions of varied length and complexity, many of which combine memory access with computation and support many addressing modes (examples: VAX, Intel x86).

**RISC** processors provide a small set of simple, uniform instructions that each execute in about one pipeline cycle, with memory touched only by explicit load and store instructions (examples: MIPS, ARM, RISC-V, SPARC).

"Reduced" refers to the **complexity** of each instruction, not strictly to how many instructions exist: modern RISC instruction sets contain hundreds of instructions.

### 1.1 Instruction complexity: one task, two styles

Compute $C\leftarrow A+B$ with all three variables in memory (generic assembly; opcode 1 byte, register field 1 byte, memory address 4 bytes in CISC-style encodings; fixed 4-byte instructions in the RISC form, with addresses formed from a base register).

| ISA style | Code | Instructions | Code bytes | Data-memory accesses |
|---|---|---|---|---|
| Memory-to-memory CISC | `ADD C,A,B` | 1 | $1+3\times4=13$ | 3 |
| Register-memory CISC (x86-like) | `LOAD R1,A` / `ADD R1,B` / `STORE C,R1` | 3 | $3\times6=18$ | 3 |
| Load-store RISC | `LW R1,A` / `LW R2,B` / `ADD R3,R1,R2` / `SW R3,C` | 4 | $4\times4=16$ | 3 |

The CISC form needs the fewest instructions but each is long and does several things; the RISC form needs more instructions, each simple and regular. The data accesses are the same, because the data must be fetched and stored anyway.

## 2. Design Dimensions

| Dimension | RISC | CISC |
|---|---|---|
| **Instruction complexity** | simple; one basic operation | complex; may do load, compute, store, or loop (string copy) in one |
| **Instruction length** | fixed (typically 32 bits) | variable (x86: 1 to 15 bytes) |
| **Instruction formats** | few (3 to 4), fields in fixed positions | many, with prefixes and optional fields |
| **Addressing modes** | few: register, immediate, base+displacement | many: indirect, indexed, scaled, auto-increment, memory-indirect |
| **Memory access** | **load-store** architecture: only `LOAD`/`STORE` touch memory | ALU instructions may take memory operands |
| **Register use** | large register file (32 or more GPRs) to avoid memory | fewer registers (x86-32 has 8, x86-64 has 16) |
| **Control design** | hardwired (decode is trivial) | traditionally microprogrammed; today a hybrid |
| **Pipelining** | easy: uniform length and stage use | harder: variable length, memory operands |
| **Code size** | larger (more instructions) | smaller (denser code) |
| **Compiler** | simple code generation, more optimisation burden on the compiler | more instruction choices, harder to exploit them all |

### Why each choice matters

- **Fixed length** lets the fetch stage find instruction boundaries instantly and decode in parallel; variable length forces sequential length decoding before the next instruction can even be located.
- **Load-store** keeps the stage usage uniform (MEM only for loads/stores), so the pipeline of Topic 5 has no structural conflicts and no memory-operand ALU hazards.
- **Many registers** reduce memory traffic: values stay in the fastest storage.
- **Few addressing modes** keep the address computation in a single EX-stage add.
- **Hardwired control** (Topic 4) is feasible and fast because few distinct control patterns exist; a complex ISA with hundreds of irregular instructions favoured microcode.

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

## 3. Performance: Why Neither Is "Always Faster"

Using the CPU performance equation (Topic 1):

$$T=IC\times CPI\times\tau=\frac{IC\times CPI}{f}$$

where $IC$ is the instruction count, $CPI$ the average cycles per instruction, $\tau$ the clock period and $f=1/\tau$ the clock frequency.

| Factor | RISC | CISC |
|---|---|---|
| $IC$ | higher | lower |
| $CPI$ | lower (close to 1 when pipelined) | higher (multi-cycle, memory operands) |
| $f$ | often higher (simple stages) | often limited by decode complexity |

**Break-even condition.** RISC is faster exactly when $T_R<T_C$:

$$\frac{IC_R}{IC_C}<\frac{CPI_C/f_C}{CPI_R/f_R}$$

where subscripts $R$ and $C$ denote the RISC and CISC machines. The right-hand side is how much cheaper (in time) a RISC instruction is than a CISC instruction. If a RISC program needs 1.5 times as many instructions, RISC still wins whenever each instruction is more than 1.5 times cheaper. No general claim about the winner follows from the ISA alone; it depends on the programs, the compilers and especially the **microarchitecture** (pipeline depth, caches, branch prediction).

## 4. Historical Motivations and Modern Convergence

### 4.1 Why CISC came first (1960s to 1970s)

- Main memory was small, slow and expensive, so **dense code** (fewer, longer instructions) saved memory and fetch time.
- Compilers were weak and assembly programming was common, so a large **semantic gap** between high-level languages and machine instructions encouraged powerful instructions (procedure call, string operations, polynomial evaluation).
- Microprogrammed control stores (Topic 4) were much faster than main memory, so adding an instruction cost only microcode.

### 4.2 Why RISC appeared (1980s)

- Studies of compiled programs showed that a small subset of simple instructions (loads, stores, moves, adds, branches) accounted for most executed instructions; complex instructions were rarely used.
- Microcode overhead slowed even simple instructions; a complex decoder took chip area that could instead hold registers and cache.
- Faster memory (caches) removed the argument for dense code, and better compilers could use simple, regular instructions.
- Simple fixed-format instructions fit the **pipelining** of Topic 5: CPI near 1.

### 4.3 Modern convergence

| Trend | Effect |
|---|---|
| Modern x86 processors **decode CISC instructions into simple micro-operations** ($\mu$-ops) executed by a RISC-like internal pipeline | CISC at the interface, RISC inside |
| RISC ISAs have grown (vector extensions, compressed 16-bit encodings, more addressing and complex instructions) | RISC at the interface, richer than "reduced" |
| Both use caches, deep pipelines, branch prediction, superscalar and out-of-order execution | microarchitecture dominates performance |
| Dense encodings still help instruction-cache efficiency | code size matters again |

```mermaid
flowchart LR
  X["Variable-length<br/>CISC instructions"] --> DEC["Decoder<br/>translator"]
  DEC --> UOP["Micro-operations<br/>fixed, simple"]
  UOP --> PIPE["RISC-style pipeline<br/>and execution units"]
  PIPE --> RES["Results in order"]
```

The decoder pays a translation cost once (often cached) and then the back end enjoys the RISC benefits; this is why the old slogan "RISC is faster" is no longer a safe exam statement.

## 5. Executable Model: Comparing Two Designs

The program computes execution time, speedup, code size and the break-even instruction-count ratio for two machines.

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
```

Sample output:

```text
CISC 1.60 ms, RISC 0.80 ms, speedup 2.00
RISC code is 1.83x larger; break-even IC ratio 3.20
```

Edge cases: if the CISC CPI falls (a better microarchitecture) the break-even ratio falls with it and RISC's advantage vanishes (see the worked example, part (c)); if the clocks differ, include them via the ratio formula. Complexity: $O(1)$ arithmetic.

## Worked Example

**Problem.** The same program is compiled for a CISC machine and a RISC machine, both at 2.5 GHz. CISC: $IC=1.0\times10^6$, $CPI=4.0$, average instruction length 3.5 bytes. RISC: $IC=1.6\times10^6$, $CPI=1.25$, fixed 4-byte instructions. (a) Find both execution times and the speedup. (b) Compare code sizes. (c) A newer CISC implementation (same ISA, same $IC$) achieves $CPI=1.8$ at the same clock. Which machine is now faster? (d) What is the break-even instruction-count ratio in (a)?

**Given.** $f=2.5$ GHz, so $\tau=0.4$ ns.

**Approach.** Apply $T=IC\times CPI\times\tau$ to each machine; compare sizes as $IC\times$ bytes; use the break-even formula.

**(a) Execution times.**

$$T_C=10^6\times4.0\times0.4\text{ ns}=1.6\text{ ms},\qquad T_R=1.6\times10^6\times1.25\times0.4\text{ ns}=0.8\text{ ms}$$

Speedup of RISC over CISC $=T_C/T_R=1.6/0.8=2.0$. RISC needs 60% more instructions but each costs only $1.25/4.0$ of the cycles.

**(b) Code size.** CISC: $10^6\times3.5=3.5$ MB. RISC: $1.6\times10^6\times4=6.4$ MB. The RISC code is $6.4/3.5=1.83$ times larger, which raises instruction-cache pressure and fetch bandwidth.

**(c) Improved CISC.**

$$T_C'=10^6\times1.8\times0.4\text{ ns}=0.72\text{ ms}<0.8\text{ ms}=T_R$$

The CISC machine is now faster by $0.8/0.72=1.11$. The ISA did not change; the microarchitecture (a pipelined, micro-op based core) did.

**(d) Break-even.** $\dfrac{CPI_C/f_C}{CPI_R/f_R}=\dfrac{4.0}{1.25}=3.2$ (same clock). RISC wins while $IC_R/IC_C<3.2$; here the ratio is $1.6$, so RISC wins by a margin of 2.

**Interpretation.** Instruction count and CPI trade off against each other, and the winner flips when CPI changes. A claim that one paradigm is always faster is therefore unsound. Complexity: $O(1)$.

## Common Mistakes

> **Watch Out:** "RISC means fewer instructions" is a misreading. **Reduced** means each instruction is simpler (uniform, single-cycle in a pipeline). A RISC program usually needs **more** instructions than the CISC program, and modern RISC ISAs contain hundreds of opcodes.

> **Watch Out:** Writing "RISC is faster than CISC" without qualification loses marks. State $T=IC\times CPI\times\tau$ and show that the result depends on all three factors, and that modern CISC processors translate to micro-operations and run on RISC-like cores.

> **Watch Out:** Do not equate RISC with "hardwired, no microcode" and CISC with "microcode" as an absolute rule. These are **typical** tendencies; real processors mix both, and a RISC instruction may still be microcoded (rare complex ones) while x86 common instructions are decoded directly.

## Solved Practice Questions

### Q1 (CPI from an instruction mix, then comparison)

*A RISC machine has this mix: ALU 50% (CPI 1), loads 25% (CPI 1.4 including load-use stalls), stores 10% (CPI 1), branches 15% (CPI 1.6). Its clock is 2.5 GHz and the program needs $1.2\times10^6$ instructions. The CISC version needs $0.8\times10^6$ instructions at $CPI=3.0$ and 2.0 GHz. Which is faster and by how much?*

$CPI_R=0.50(1)+0.25(1.4)+0.10(1)+0.15(1.6)=0.5+0.35+0.1+0.24=1.19$.

$T_R=1.2\times10^6\times1.19/(2.5\times10^9)=0.571$ ms. $T_C=0.8\times10^6\times3.0/(2.0\times10^9)=1.2$ ms.

RISC is faster by $1.2/0.571=2.10$. The break-even ratio is $(3.0/2.0)/(1.19/2.5)=3.15$ against the actual ratio $1.2/0.8=1.5$, confirming RISC wins comfortably here.

### Q2 (code size and instruction fetch for $C=A+B$)

*Using the encodings of Section 1.1, compare instruction count, code size and data accesses for the three styles, and say which uses least code memory and which least instructions.*

From the table: memory-to-memory 1 instruction, 13 bytes, 3 data accesses; register-memory 3 instructions, 18 bytes; load-store 4 instructions, 16 bytes. **Least instructions and least code bytes: memory-to-memory** (denser code). **Most instructions: load-store**, but its instructions are uniform and pipeline-friendly. Note that the register-memory form is larger than the load-store form in bytes here (18 against 16) because each instruction carries a 4-byte address, showing that "CISC is always denser" is also not guaranteed.

### Q3 (conceptual and MCQ)

*(a) Why do modern x86 processors convert instructions to micro-operations? (b) MCQ: Which is NOT a typical RISC characteristic? (i) fixed instruction length, (ii) load-store architecture, (iii) many complex addressing modes, (iv) large register file.*

(a) A variable-length, multi-operation instruction is hard to pipeline directly. Translating each into one or more fixed, simple micro-operations lets the processor use a RISC-style pipeline, out-of-order execution and aggressive scheduling while remaining compatible with the existing x86 software. The decode cost is paid at the front end and is partly hidden by caching decoded micro-operations.

(b) **(iii).** Many complex addressing modes are a CISC trait; RISC keeps only a few (register, immediate, base+displacement).

## Unsolved Practice Set

1. A program has $2\times10^6$ instructions on a CISC machine with $CPI=5$ at 1.6 GHz. On a RISC machine it needs $3.4\times10^6$ instructions at $CPI=1.3$ and 2 GHz. Find both execution times and the speedup, the break-even instruction-count ratio, and the code-size ratio if the CISC average instruction is 3 bytes and RISC instructions are 4 bytes.

2. Write the RISC-style (load-store, fixed length) and a register-memory CISC-style instruction sequence for $X\leftarrow Y+Z\times W$ with all four variables in memory, and compare the instruction counts, number of memory references for data, and approximate code size under assumptions that you state.

3. Explain why fixed-length instructions and a load-store architecture make pipelining easier, and discuss how a modern CISC processor retains compatibility yet still benefits from RISC techniques. Discuss whether the original RISC-versus-CISC debate still matters today.

## One-Page Revision Sheet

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

- $T=IC\times CPI\times\tau=\dfrac{IC\times CPI}{f}$.
- RISC faster iff $\dfrac{IC_R}{IC_C}<\dfrac{CPI_C/f_C}{CPI_R/f_R}$.
- Weighted $CPI=\sum_i(\text{fraction}_i\times CPI_i)$.
- Code size $=IC\times$ average bytes per instruction.

### History in one line each

- CISC: slow, small memory, weak compilers, microcode, dense code.
- RISC: caches and compilers improved; 80% of time in 20% of simple instructions; pipelining.
- Today: x86 translates to micro-ops; RISC ISAs add complex features; microarchitecture decides.

### Exam decision rules

- Never write "RISC is faster": compare $IC$, $CPI$ and clock.
- "Reduced" means simpler instructions, not necessarily fewer.
- Justify RISC features by pipelining: fixed length, load-store, few modes, many registers.
- Mention micro-op translation when asked about modern convergence.
