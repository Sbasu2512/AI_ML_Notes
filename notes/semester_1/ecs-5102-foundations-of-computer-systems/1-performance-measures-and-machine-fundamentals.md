# Performance Measures and Machine Fundamentals

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** A computer is a very fast, very literal clerk: it repeatedly fetches one tiny instruction from memory, works out what it asks for, does it, and moves on. How fast the clerk gets through a job depends on only three things: how many instructions the job needs, how many clock ticks the clerk spends on each, and how long each tick lasts. Everything else in computer architecture, from pipelines to caches, is a trick to change one of those three numbers. This topic sets up the vocabulary (memory, addresses, instructions, addressing modes) and the single equation used to measure speed.

**The problem.** To design, buy or improve a computer we need (1) a precise picture of what a computer is made of and how it executes a program, and (2) a trustworthy way to say that one machine, compiler or design change is faster than another. Slogans such as "a higher clock rate is faster" or "more MIPS is faster" are unreliable; the CPU performance equation replaces them with arithmetic.

**Why it matters.** Every later topic of this subject (processing-unit and control-unit design, pipelining, RISC versus CISC, memory hierarchy, I/O) is evaluated with the quantities defined here, and the instruction-set concepts (formats, addressing modes) are the interface to which all of that hardware is built.

**Prerequisites.** Binary numbers and hexadecimal notation; basic algebra.

**Scope (core).** Components of a computer system and the instruction-execution viewpoint; performance measures (execution time, throughput, clock rate, CPI, MIPS, the CPU performance equation); memory locations, addresses and operations; instruction-set concepts and formats; addressing modes. Items marked *(supplementary)* go beyond the breakdown.

```mermaid
flowchart TD
  T["Performance measures and machine fundamentals"] --> A["Components and<br/>execution cycle"]
  T --> P["Performance measures"]
  T --> Mem["Memory: addresses,<br/>endianness, read/write"]
  T --> I["Instruction-set concepts"]
  T --> AM["Addressing modes"]
  P --> P1["execution time, throughput"]
  P --> P2["CPU time = IC x CPI x T"]
  P --> P3["MIPS, Amdahl's law"]
  I --> I1["operands per instruction"]
  I --> I2["formats: R, I, J"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Components of a computer system

**Definition.** A computer system consists of five classic components: **input**, **output**, **memory**, **datapath** and **control**. The datapath (arithmetic/logic unit (ALU), registers and the connections between them) and the control unit together form the **processor (CPU)**.

**Intuition.** Input and output are the senses and the voice; memory is the notebook; the datapath is the calculator; control is the supervisor that tells the calculator what to do next.

**Purpose.** This decomposition lets each part be designed, improved and replaced independently.

| Component | Role |
|---|---|
| **Input** | brings data and programs in (keyboard, disk, network) |
| **Output** | sends results out (display, disk, network) |
| **Memory** | holds both the program (instructions) and its data |
| **Datapath** | ALU, registers and the wires between them that perform operations |
| **Control** | tells the datapath, memory and I/O what to do and when |

```mermaid
flowchart LR
    IN["Input devices"] <--> BUS["System bus<br/>(address, data, control)"]
    OUT["Output devices"] <--> BUS
    MEM["Main memory<br/>(instructions + data)"] <--> BUS
    subgraph CPU["Processor"]
        CU["Control unit"]
        DP["Datapath: ALU + registers"]
    end
    BUS <--> CPU
    CU -->|"control signals"| DP
```

*Reading the diagram.* Everything communicates over the system bus; inside the processor the control unit sends control signals to the datapath, which does the arithmetic.

**Practical relevance.** Every real machine, from a phone to a server, has this organisation; only the sizes and speeds differ.

### 2.2 The stored-program concept

**Definition.** In a **stored-program computer** (the von Neumann model) instructions and data are both kept in the same memory as binary numbers, and the processor fetches instructions in the order given by the **program counter (PC)**.

**Intuition.** The machine does not "know" a program; it only keeps fetching whatever the PC points to.

**Purpose.** Changing the program means changing memory contents, not rewiring hardware, so one machine can run any program, and programs can themselves be produced or modified by other programs (compilers, loaders).

### 2.3 The instruction-execution (fetch-decode-execute) cycle

**Definition.** Executing an instruction takes a fixed sequence of steps: **fetch** (read the instruction at address PC into the instruction register and advance the PC), **decode** (find the opcode and operands, read registers), **execute** (ALU operation, address calculation or branch), **memory access** (loads and stores only), **write back** (store the result in a register).

```mermaid
flowchart LR
    F["Fetch: read instruction at address PC<br/>into the instruction register; PC = PC + 4"] --> D["Decode: find opcode and operands,<br/>read registers"]
    D --> E["Execute: ALU operation,<br/>address calculation or branch"]
    E --> M["Memory access<br/>(load/store only)"]
    M --> W["Write back result<br/>to register"]
    W --> F
```

*Reading the diagram.* The cycle repeats for every instruction. Every program, however large, is a long sequence of such cycles, so performance is a question of how many cycles are needed and how long each lasts.

### 2.4 Levels of abstraction: ISA and organization

**Definition.** A high-level language is translated by a compiler into **assembly language**, by an assembler into **machine language** (binary), which the hardware executes. The **instruction set architecture (ISA)** is the interface between software and hardware: the instructions, registers, memory model and addressing modes visible to the programmer. The **organization** (microarchitecture) is how the ISA is implemented: datapath, pipeline, caches.

**Purpose.** Separating ISA from organization allows the organization to change (faster pipelines, bigger caches) while the same program keeps running: this is how one binary runs on successive generations of processors.

### 2.5 Performance measures

**Definition.** **Execution (response) time** or **latency** is the time from start to completion of one task. **Throughput** is the number of tasks completed per unit time. **CPU time** is the time the CPU spends executing the program, excluding waiting for I/O or for other programs. The **clock cycle time** $T$ is the duration of one clock tick, the **clock rate** $f=1/T$ is the number of ticks per second (a $2$ GHz clock has $T=0.5$ ns). The **instruction count (IC)** is the number of instructions *executed* (the dynamic count), not the number of lines of code. **CPI** is the average number of clock cycles per instruction.

**Intuition.** Latency is how long you wait for your own order; throughput is how many orders the restaurant serves per hour.

**Purpose.** "Faster" is meaningless until one says which: a faster single processor reduces latency (and usually raises throughput); adding processors or pipelining mainly raises throughput.

**Relative performance.** Performance $=1/\text{execution time}$. "A is $n$ times faster than B" means

$$n=\frac{\text{Perf}_A}{\text{Perf}_B}=\frac{T_B}{T_A}$$

where $T_A$ and $T_B$ are the execution times of A and B on the same program.

| Term | Meaning |
|---|---|
| Execution (response) time, latency | time for one task |
| Throughput | tasks per unit time |
| CPU time | time the CPU spends on the program |
| Clock cycle time $T$ | seconds per cycle |
| Clock rate $f=1/T$ | cycles per second |
| Instruction count IC | instructions executed |
| CPI | average cycles per instruction |

### 2.6 The CPU performance equation

**Definition.**

$$\boxed{\text{CPU time}=\text{IC}\times\text{CPI}\times T=\frac{\text{IC}\times\text{CPI}}{f}}$$

where IC is the instruction count, CPI the average cycles per instruction, $T$ the clock period and $f$ the clock rate. **Derivation:** CPU time $=$ clock cycles $\times\,T$, and clock cycles $=\text{IC}\times\text{CPI}$ (by the definition of average CPI). *Units check:* $\frac{\text{instructions}}{\text{program}}\times\frac{\text{cycles}}{\text{instruction}}\times\frac{\text{seconds}}{\text{cycle}}=\frac{\text{seconds}}{\text{program}}$.

**Average CPI with an instruction mix.** If class $i$ makes up a fraction $F_i$ of the executed instructions and takes $\text{CPI}_i$ cycles,

$$\text{CPI}=\sum_iF_i\,\text{CPI}_i=\frac{\sum_i\text{IC}_i\,\text{CPI}_i}{\text{IC}}$$

(CPI is a weighted average, so the weights must be fractions of *instructions*, not of time.)

**What influences each factor.**

| Factor | Determined mainly by | Example change |
|---|---|---|
| **IC** | algorithm, compiler, ISA | better compiler, richer instructions: lower IC |
| **CPI** | ISA, organization (pipeline, cache), instruction mix | pipelining, faster memory: lower CPI |
| **Clock rate** $f$ | hardware technology, organization (length of the critical path) | smaller transistors, shorter pipeline stages: higher $f$ |

The three factors interact: a richer instruction set may cut IC but raise CPI or lengthen the clock cycle. No factor can be judged alone.

```mermaid
flowchart TD
  TIME["CPU time"] --> IC["Instruction count"]
  TIME --> CPI["CPI"]
  TIME --> F["Clock period"]
  IC --> A["algorithm"]
  IC --> C["compiler"]
  IC --> ISA1["ISA"]
  CPI --> ISA2["ISA"]
  CPI --> ORG["organization: pipeline, cache"]
  CPI --> MIX["instruction mix"]
  F --> TECH["technology"]
  F --> CP["critical path length"]
```

*Reading the diagram.* Each of the three factors has its own causes; an improvement is understood by asking which factor it moves.

### 2.7 MIPS, and why it can mislead

**Definition.** MIPS (millions of instructions per second) is

$$\text{MIPS}=\frac{\text{IC}}{\text{execution time}\times10^6}=\frac{f}{\text{CPI}\times10^6}$$

**Why misleading.** MIPS ignores what each instruction accomplishes: a machine with simple instructions needs more of them, so it can post a higher MIPS rating yet run the program slower; and MIPS changes with the instruction mix. Compare machines by **execution time of the same programs** only.

### 2.8 Amdahl's law *(supplementary)*

If a fraction $p$ of the execution time is sped up by a factor $s$, the overall speedup is

$$\text{Speedup}=\frac1{(1-p)+p/s}$$

so the unimproved part limits the gain: even $s\to\infty$ gives at most $1/(1-p)$. (Derived in Section 4.3.)

### 2.9 Memory locations, addresses and operations

**Definition.** A **bit** is one binary digit; a **byte** is 8 bits; a **word** is the natural unit of data the processor handles at once (commonly 32 or 64 bits, i.e. 4 or 8 bytes). Memory is a large array of **locations**, each with a numeric **address**. In a **byte-addressable** memory each byte has its own address and a word occupies consecutive addresses.

**Properties.**

- With $n$-bit addresses the **address space** has $2^n$ locations ($n=16$: $2^{16}=65{,}536$ bytes $=64$ KB; $n=32$: 4 GB).
- **Alignment:** a word of $w$ bytes is usually stored at an address divisible by $w$; word addresses are then $0,4,8,\dots$ for 32-bit words.
- **Endianness** is the order in which the bytes of a multi-byte word are stored: **big-endian** stores the most significant byte at the lowest address, **little-endian** the least significant byte.

*Example:* the 32-bit value $\texttt{0x12345678}$ stored at address $\texttt{0x100}$:

| Address | 0x100 | 0x101 | 0x102 | 0x103 |
|---|---|---|---|---|
| Big-endian | 12 | 34 | 56 | 78 |
| Little-endian | 78 | 56 | 34 | 12 |

**Memory read and write operations.** The processor uses two registers to talk to memory: the **memory address register (MAR)** holds the address and the **memory data register (MDR)** holds the data being moved. The width of MAR is the number of address bits $n$; the width of MDR is the word size.

| Operation | Steps |
|---|---|
| **Read (load)** | 1. place address in MAR; 2. activate the *Read* control line; 3. wait until the memory signals completion; 4. data appears in MDR |
| **Write (store)** | 1. place address in MAR and data in MDR; 2. activate the *Write* line; 3. wait for completion |

Memory is much slower than the processor, which is why registers and caches (Topic 8) matter.

### 2.10 Instruction-set concepts

**Definition.** An **instruction** has an **opcode** (what to do) and **operands** (what to do it on). The classes of instructions are:

| Class | Examples |
|---|---|
| Data transfer | load, store, move |
| Arithmetic and logic | add, sub, and, or, shift, compare |
| Control flow | jump, conditional branch, call, return |
| I/O and system | input/output, interrupt, halt |

**Types by number of addresses.** Compute $Z=(A+B)\times C$ on four machine styles ($A,B,C,Z$ are memory locations):

| Style | Code | Instructions |
|---|---|---|
| 3-address | `ADD T,A,B` ; `MUL Z,T,C` | 2 |
| 2-address (result overwrites a source) | `MOV T,A` ; `ADD T,B` ; `MUL T,C` ; `MOV Z,T` | 4 |
| 1-address (accumulator) | `LOAD A` ; `ADD B` ; `MUL C` ; `STORE Z` | 4 |
| 0-address (stack) | `PUSH A` ; `PUSH B` ; `ADD` ; `PUSH C` ; `MUL` ; `POP Z` | 6 |

More operands per instruction means fewer, but longer and more complex, instructions. Load-store (register) machines such as RISC processors allow memory operands only in load and store instructions.

**Instruction formats.** An **instruction format** divides the instruction word into fields. A fixed-length, MIPS-like 32-bit teaching format:

| Format | Fields (bits) |
|---|---|
| **R-type** (register) | opcode (6) | rs (5) | rt (5) | rd (5) | shamt (5) | funct (6) |
| **I-type** (immediate/memory) | opcode (6) | rs (5) | rt (5) | immediate (16) |
| **J-type** (jump) | opcode (6) | target address (26) |

Register fields of 5 bits address $2^5=32$ registers; a 6-bit opcode gives $2^6=64$ primary opcodes (the funct field extends R-type operations).

```mermaid
flowchart LR
  subgraph R["R-type (32 bits)"]
    R1["opcode 6"] --- R2["rs 5"] --- R3["rt 5"] --- R4["rd 5"] --- R5["shamt 5"] --- R6["funct 6"]
  end
  subgraph I["I-type (32 bits)"]
    I1["opcode 6"] --- I2["rs 5"] --- I3["rt 5"] --- I4["immediate 16"]
  end
  subgraph J["J-type (32 bits)"]
    J1["opcode 6"] --- J2["target address 26"]
  end
```

*Reading the diagram.* The three formats all fill exactly 32 bits (6+5+5+5+5+6, 6+5+5+16 and 6+26), with the opcode always in the same position so the decoder can start work before it knows which format it has.

**Fixed versus variable length.** Fixed-length instructions are simple to fetch and decode (good for pipelines) but waste bits and limit immediates; variable-length instructions give compact code at the cost of more complex decoding.

**Design constraints** are counted in bits: with $r$ registers each register operand needs $\lceil\log_2r\rceil$ bits; $k$ distinct operations need $\lceil\log_2k\rceil$ opcode bits; a direct address into $2^n$ locations needs $n$ bits.

### 2.11 Addressing modes

**Definition.** An **addressing mode** specifies how an instruction finds its operand. The **effective address (EA)** is the memory address finally used.

**Intuition.** The same field in an instruction can mean "the number itself", "the place where the number is", or "the place where the place is": the addressing mode says which.

**Purpose.** Modes let a short instruction reach constants, variables, array elements, pointers and stack frames, trading instruction size, number of memory accesses (speed) and flexibility.

| Mode | Operand obtained as | EA | Memory references (for operand) | Typical use |
|---|---|---|---|---|
| **Immediate** | constant in the instruction | none | 0 | constants |
| **Register** | contents of register $R$ | none | 0 | fast local values |
| **Direct (absolute)** | $M[A]$ | $A$ | 1 | static variables |
| **Indirect** | $M[M[A]]$ | $M[A]$ | 2 | pointers |
| **Register indirect** | $M[R]$ | $R$ | 1 | pointer in a register |
| **Indexed** | $M[A+X]$, $X$ = index register | $A+X$ | 1 | array element access |
| **Relative** | $M[\text{PC}+D]$ | $\text{PC}+D$ | 1 | branches, position-independent code |
| **Base/displacement** | $M[R_b+D]$ | $R_b+D$ | 1 | stack frames, structure fields |

(PC holds the address of the *next* instruction when the offset is added.) Immediate and register modes are fastest; indirect modes are the most flexible but need extra memory reads.

```mermaid
flowchart TD
  AM["Addressing modes"] --> NM["No memory reference<br/>for the operand"]
  AM --> OM["One memory reference"]
  AM --> TM["Two memory references"]
  NM --> IM["immediate"]
  NM --> RG["register"]
  OM --> DI["direct"]
  OM --> RI["register indirect"]
  OM --> IX["indexed"]
  OM --> RL["relative"]
  OM --> BD["base/displacement"]
  TM --> IN["indirect"]
```

*Reading the diagram.* The modes grouped by how many memory reads are needed to obtain the operand; fewer reads means a faster instruction.

## 3. Detailed Theory and Working Mechanisms

### 3.1 How the three factors trade off

The three factors of the CPU equation are coupled by design choices:

- **A richer ISA** (complex instructions, many addressing modes) tends to lower IC but raises CPI and may lengthen the clock cycle because decoding is harder (the CISC side of Topic 6).
- **A simpler ISA** (load-store, fixed length) raises IC but allows a short clock period and CPI close to 1 with pipelining (Topic 5).
- **A bigger cache or faster memory** lowers CPI only (the average number of cycles lost to memory stalls falls) without touching IC or $f$ (Topic 8).
- **A deeper pipeline** raises $f$ but increases the penalty of hazards, which can raise CPI.

An improvement therefore has to be evaluated by recomputing CPU time, never by quoting one factor.

### 3.2 Why a weighted average is required for CPI

CPI is cycles per *instruction*, so each instruction contributes its own cycles once. If 50 percent of the instructions take 1 cycle and 50 percent take 3, the average is $2$; if instead 90 percent took 1 and 10 percent took 3 the average is $1.2$, not $2$. Weighting by instruction fractions is exact (total cycles divided by total instructions); weighting by anything else (time fractions, or no weights) gives a wrong value.

### 3.3 Sequencing of a memory operation

A load first places the address in MAR; the memory takes several clock cycles to respond (memory access time), after which the data appears in MDR; the processor waits for the *memory function complete* signal. Because the processor clock is much faster than this response, memory operations dominate the time of loads and stores, which is why a load or store CPI of 3 or more is typical in the examples while ALU operations take 1.

### 3.4 Instruction encoding: how a decoder reads a word

The control unit extracts fields by shifting and masking: the opcode is always the top 6 bits ($w\gg26$); for R-type the registers are $(w\gg21)\&31$, $(w\gg16)\&31$, $(w\gg11)\&31$, the shift amount $(w\gg6)\&31$ and the function field $w\&63$; for I-type the immediate is $w\&\texttt{0xFFFF}$ (sign-extended when used). Encoding is the reverse: shift each field to its position and OR them together (Section 5.3). Because the opcode sits in the same place in every format, the decoder can begin determining the format before the rest of the word is analysed.

### 3.5 Choosing an addressing mode

| Task | Suitable mode | Reason |
|---|---|---|
| Use a constant | immediate | no memory access |
| Hold a loop counter | register | fastest |
| Global variable at a fixed address | direct | single reference |
| Walk through an array | indexed or register indirect with increment | index or pointer changes, base constant |
| Local variable in a stack frame | base/displacement | frame pointer plus constant offset |
| Pointer to data | indirect or register indirect | address stored in memory or a register |
| Conditional branch | relative | short offset, position independent |

## 4. Mathematical Foundations and Derivations

### 4.1 The CPU time equation

*Statement (identity from definitions).* $\text{CPU time}=\text{IC}\times\text{CPI}\times T$. *Symbols:* IC = executed instructions, CPI = average cycles per instruction, $T$ = seconds per cycle. *Derivation:* (1) CPU time is the number of clock cycles times the cycle time: $\text{CPU time}=N_{cycles}\,T$. (2) By definition $\text{CPI}=N_{cycles}/\text{IC}$, so $N_{cycles}=\text{IC}\times\text{CPI}$. (3) Substituting gives the result; with $f=1/T$ it is $\text{IC}\times\text{CPI}/f$. *Interpretation:* time is linear in each of the three factors. *Example:* $\text{IC}=2\times10^9$, $\text{CPI}=1.8$, $f=2$ GHz give $1.8$ s.

### 4.2 Speedup between two designs

For the same program, $\text{Speedup}=\dfrac{T_{old}}{T_{new}}=\dfrac{\text{IC}_{old}\,\text{CPI}_{old}\,f_{new}}{\text{IC}_{new}\,\text{CPI}_{new}\,f_{old}}$. *Derivation:* divide the two CPU-time equations; each factor appears as a ratio. *Example (Section 6):* machine B has $0.9\,\text{IC}$, CPI $2.0$ against $1.8$ and $f=2.5$ GHz against $2$ GHz: $\dfrac{1\times1.8\times2.5}{0.9\times2.0\times2}=\dfrac{4.5}{3.6}=1.25$.

### 4.3 Amdahl's law

*Statement.* If a fraction $p$ of the original execution time is improved by a factor $s$, the speedup is $S=1/\big[(1-p)+p/s\big]$. *Derivation:* let the original time be $1$. The unaffected part takes $1-p$; the affected part takes $p$ originally and $p/s$ after the improvement. New time $=(1-p)+p/s$, and speedup is old time over new time. *Limits:* $s\to\infty$ gives $1/(1-p)$; $s=1$ gives $1$ (no change). *Example:* load/store instructions take $0.9/1.8=50\%$ of the time in Section 6; making them $1.5$ times faster gives $1/(0.5+0.5/1.5)=1.2$, the same as recomputing the CPI.

### 4.4 Relation between MIPS, CPI and clock rate

$\text{MIPS}=\dfrac{\text{IC}}{t\times10^6}$ with $t=\dfrac{\text{IC}\times\text{CPI}}{f}$ gives $\text{MIPS}=\dfrac{f}{\text{CPI}\times10^6}$. *Interpretation:* MIPS rises with the clock rate and falls with CPI but does not mention IC, which is why it is silent about how many instructions a task needs. Execution time $=\dfrac{\text{IC}}{\text{MIPS}\times10^6}$ recovers the missing information only if IC is known.

### 4.5 Address-space and field-width counting

- $n$ address bits give $2^n$ addresses; $2^{10}=1$ Ki, $2^{20}=1$ Mi, $2^{30}=1$ Gi. A memory of $S$ bytes needs $\lceil\log_2S\rceil$ address bits ($16$ GB $=2^{34}$ needs $34$).
- A fixed 32-bit instruction with a 6-bit opcode and two 5-bit register fields leaves $32-6-5-5=16$ bits for an immediate; a signed 16-bit immediate expresses $-2^{15}\dots2^{15}-1=-32768\dots32767$.
- Word addresses of 4-byte words are multiples of $4$; the byte offset within a word is the low $\log_24=2$ address bits.

### 4.6 Hexadecimal encoding of an instruction

An instruction word is a concatenation of bit fields; converting to hexadecimal groups four bits. Example (Section 6, Example 3): the fields $000000\,|\,10001\,|\,10010\,|\,01000\,|\,00000\,|\,100000$ concatenate to $0000\,0010\,0011\,0010\,0100\,0000\,0010\,0000_2=\texttt{0x02324020}$. Decoding reverses the process: write the hex word in binary and cut it at the field boundaries.

## 5. Executable Models

All programs use only the standard library; every number quoted in Section 6 comes from them.

### 5.1 Addressing-mode evaluator

```python
M = {100: 500, 104: 900, 200: 300, 300: 40, 500: 700, 1100: 60}
R1, X, PC, D = 200, 4, 1000, 100   # PC: next-instruction address

# name: (operand, memory references for the operand)
modes = {
    "immediate":         (D, 0),
    "register":          (R1, 0),
    "direct":            (M[D], 1),
    "indirect":          (M[M[D]], 2),
    "register indirect": (M[R1], 1),
    "indexed":           (M[D + X], 1),
    "relative":          (M[PC + D], 1),
    "base/displacement": (M[R1 + D], 1),
}
print(f"{'mode':<19}{'operand':>8}{'mem refs':>10}")
for name, (val, refs) in modes.items():
    print(f"{name:<19}{val:>8}{refs:>10}")
```

Output:

```text
mode                operand  mem refs
immediate               100         0
register                200         0
direct                  500         1
indirect                700         2
register indirect       300         1
indexed                 900         1
relative                 60         1
base/displacement        40         1
```

*Reading the output.* With the same instruction value $D=100$, eight modes give eight different operands, with 0, 1 or 2 memory references; "relative" uses $\text{PC}+D=1100$ where PC is the address of the next instruction.

### 5.2 Performance calculator

```python
def cpi_of(mix):
    """mix = {class: (fraction of instructions, CPI)}"""
    assert abs(sum(f for f, _ in mix.values()) - 1) < 1e-12
    return sum(f * c for f, c in mix.values())

def cpu_time(ic, cpi, f_hz):
    return ic * cpi / f_hz

def mips(cpi, f_hz):
    return f_hz / (cpi * 1e6)

def amdahl(p, s):
    return 1 / ((1 - p) + p / s)

mix = {"ALU": (0.5, 1), "Load/Store": (0.3, 3), "Branch": (0.2, 2)}
IC, f = 2e9, 2e9
cpi = cpi_of(mix)
tA = cpu_time(IC, cpi, f)
print(f"A: CPI={cpi:.2f} time={tA:.2f} s MIPS={mips(cpi, f):.0f}")
tB = cpu_time(0.9 * IC, 2.0, 2.5e9)
print(f"B: time={tB:.2f} s speedup of B over A={tA / tB:.2f}")
mix2 = dict(mix, **{"Load/Store": (0.3, 2)})
cpi2 = cpi_of(mix2)
t2 = cpu_time(IC, cpi2, f)
print(f"cache fix: CPI={cpi2:.2f} time={t2:.2f} s "
      f"speedup={tA / t2:.2f}")
p = 0.3 * 3 / cpi             # time share of load/store
print(f"Amdahl check: p={p:.2f} s=1.5 -> {amdahl(p, 1.5):.2f}")
print(f"Amdahl limit for p={p:.2f}: {1 / (1 - p):.2f}")

# P (3 GHz, CPI 2.0) against Q (2 GHz, CPI 1.2), equal IC
for name, c, fr in (("P", 2.0, 3e9), ("Q", 1.2, 2e9)):
    print(f"{name}: ns/instr={c / fr * 1e9:.3f} "
          f"MIPS={mips(c, fr):.0f}")
print("simple mean of CPIs (wrong):", (1 + 3 + 2) / 3)
```

Output:

```text
A: CPI=1.80 time=1.80 s MIPS=1111
B: time=1.44 s speedup of B over A=1.25
cache fix: CPI=1.50 time=1.50 s speedup=1.20
Amdahl check: p=0.50 s=1.5 -> 1.20
Amdahl limit for p=0.50: 2.00
P: ns/instr=0.667 MIPS=1500
Q: ns/instr=0.600 MIPS=1667
simple mean of CPIs (wrong): 2.0
```

*Reading the output.* Machine B, with a higher CPI, is $1.25$ times faster than A because of fewer instructions and a faster clock. The Amdahl check reproduces the $1.20$ obtained by recomputing the CPI. P has the higher clock but is slower than Q.

### 5.3 Instruction encoding, endianness and field widths

```python
def encode_r(rs, rt, rd, funct, shamt=0, op=0):
    return ((op << 26) | (rs << 21) | (rt << 16)
            | (rd << 11) | (shamt << 6) | funct)

def encode_i(op, rs, rt, imm):
    return (op << 26) | (rs << 21) | (rt << 16) | (imm & 0xFFFF)

def decode_i(w):
    return w >> 26, (w >> 21) & 31, (w >> 16) & 31, w & 0xFFFF

w = encode_r(17, 18, 8, 32)             # add $8, $17, $18
print(hex(w), format(w, "032b"))
print("decode lw word:", decode_i(0x8E0B0004))
assert encode_i(35, 16, 11, 4) == 0x8E0B0004

v = 0x12345678
print("big-endian   :", v.to_bytes(4, "big").hex(" "))
print("little-endian:", v.to_bytes(4, "little").hex(" "))
assert int.from_bytes(v.to_bytes(4, "little"), "little") == v

# field widths
import math
r, k, n = 32, 100, 24
print("register field bits:", math.ceil(math.log2(r)))
print("opcode bits for 100 ops:", math.ceil(math.log2(k)))
print("address space for n=24:", 2 ** n, "bytes")
print("2^34 bytes = 16 GiB:", 2 ** 34 == 16 * 2 ** 30)
```

Output:

```text
0x2324020 00000010001100100100000000100000
decode lw word: (35, 16, 11, 4)
big-endian   : 12 34 56 78
little-endian: 78 56 34 12
register field bits: 5
opcode bits for 100 ops: 7
address space for n=24: 16777216 bytes
2^34 bytes = 16 GiB: True
```

*Reading the output.* `add $8,$17,$18` encodes to $\texttt{0x02324020}$ (Python prints the leading zero dropped), the word $\texttt{0x8E0B0004}$ decodes to opcode 35, rs 16, rt 11, immediate 4, and the two byte orders of $\texttt{0x12345678}$ are mirror images.

## 6. Worked Examples

### Example 1: Average CPI, execution time, MIPS and two improvements

**Problem.** A program executes $2\times10^9$ instructions on machine A (clock $2$ GHz) with the mix: ALU $50\%$ (CPI 1), load/store $30\%$ (CPI 3), branch $20\%$ (CPI 2). (a) Find the average CPI, execution time and MIPS of A. (b) Machine B ($2.5$ GHz) runs a recompiled program with $10\%$ fewer instructions and average CPI $2.0$: which is faster and by how much? (c) A cache improvement lowers A's load/store CPI from 3 to 2: find the speedup.

**Approach.** CPU performance equation with a weighted CPI; compare by execution time.

**Solution.**

(a) $\text{CPI}=0.5(1)+0.3(3)+0.2(2)=0.5+0.9+0.4=1.8$. $\text{CPU time}=\dfrac{2\times10^9\times1.8}{2\times10^9}=1.8$ s. $\text{MIPS}=\dfrac{2000}{1.8}=1111$.

(b) $\text{IC}_B=1.8\times10^9$; $T_B=\dfrac{1.8\times10^9\times2.0}{2.5\times10^9}=1.44$ s. Speedup of B over A $=1.8/1.44=1.25$: B is $25\%$ faster although its CPI is higher, because it needs fewer instructions and has a faster clock.

(c) New $\text{CPI}=0.5(1)+0.3(2)+0.2(2)=1.5$; time $=1.5$ s; speedup $=1.8/1.5=1.2$. Cross-check with Amdahl: load/store takes $0.9/1.8=50\%$ of the time and is sped up by $3/2=1.5$, so $1/(0.5+0.5/1.5)=1.2$.

**Interpretation.** The gains came from three different factors: instruction count (compiler), clock rate (technology) and CPI (cache).

### Example 2: One value, eight addressing modes

**Problem.** The instruction contains the value $D=100$; registers $R_1=200$, $X=4$, $\text{PC}=1000$; memory $M[100]=500$, $M[104]=900$, $M[200]=300$, $M[300]=40$, $M[500]=700$, $M[1100]=60$. Find the operand for every mode.

| Mode | Computation | Operand | Memory refs |
|---|---|---|---|
| Immediate | $D$ | $100$ | 0 |
| Direct | $M[100]$ | $500$ | 1 |
| Indirect | $M[M[100]]=M[500]$ | $700$ | 2 |
| Register | $R_1$ | $200$ | 0 |
| Register indirect | $M[R_1]=M[200]$ | $300$ | 1 |
| Indexed | $M[D+X]=M[104]$ | $900$ | 1 |
| Relative | $M[\text{PC}+D]=M[1100]$ | $60$ | 1 |
| Base/displacement | $M[R_1+D]=M[300]$ | $40$ | 1 |

**Interpretation.** The same field produced eight different operands depending only on the mode: the mode, not the number, defines the meaning of an operand.

### Example 3: Encoding an R-type instruction

**Problem.** Encode `add $8,$17,$18` (opcode $0$, funct $32$, shamt $0$, $rd=8$, $rs=17$, $rt=18$). **Solution.** Convert each field to binary of its width: opcode $000000$, rs $17=10001$, rt $18=10010$, rd $8=01000$, shamt $00000$, funct $32=100000$. Concatenate: $000000\ 10001\ 10010\ 01000\ 00000\ 100000$. Regroup in fours: $0000\,0010\,0011\,0010\,0100\,0000\,0010\,0000=\texttt{0x02324020}$ (program 5.3).

### Example 4: Decoding a load instruction

**Problem.** Decode $\texttt{0x8E0B0004}$ (opcode 35 means load word). **Solution.** In binary: $1000\,1110\,0000\,1011\,0000\,0000\,0000\,0100$. Opcode (top 6 bits) $100011=35$ (lw); rs $=10000=16$; rt $=01011=11$; immediate $=0000\,0000\,0000\,0100=4$. The instruction is `lw $11, 4($16)`: load the word at address $R_{16}+4$ (base/displacement mode) into register 11.

### Example 5: A memory word, endianness and a read

**Problem.** A byte-addressable memory has $16$-bit addresses and $32$-bit words. How large is the address space, what are the MAR and MDR widths, how is $\texttt{0xA1B2C3D4}$ stored at $\texttt{0x200}$ in little-endian order, and how is it read? **Solution.** Address space $2^{16}=64$ KB $=16{,}384$ words; MAR $=16$ bits, MDR $=32$ bits. Little-endian: $\texttt{0x200}=\texttt{D4}$, $\texttt{0x201}=\texttt{C3}$, $\texttt{0x202}=\texttt{B2}$, $\texttt{0x203}=\texttt{A1}$. *Read:* put $\texttt{0x200}$ in MAR, assert *Read*, wait for the memory-function-complete signal, the word $\texttt{0xA1B2C3D4}$ appears in MDR (the four bytes are returned together; endianness only describes which byte sits at which address).

### Example 6: Counting instructions for $X=(A+B)\times(C+D)$

**Problem.** Write the code for four machine styles and count instructions. **Solution.** *3-address:* `ADD T1,A,B`; `ADD T2,C,D`; `MUL X,T1,T2`: 3 instructions. *2-address:* `MOV T1,A`; `ADD T1,B`; `MOV T2,C`; `ADD T2,D`; `MUL T1,T2`; `MOV X,T1`: 6. *1-address:* `LOAD A`; `ADD B`; `STORE T`; `LOAD C`; `ADD D`; `MUL T`; `STORE X`: 7. *0-address:* `PUSH A`; `PUSH B`; `ADD`; `PUSH C`; `PUSH D`; `ADD`; `MUL`; `POP X`: 8. **Interpretation:** fewer addresses per instruction means more instructions, but each is shorter and simpler.

### Example 7: Amdahl's law with a limit

**Problem.** 60 percent of a program's time can be made 4 times faster. Find the speedup and its upper limit. **Solution.** $S=\dfrac1{0.4+0.6/4}=\dfrac1{0.55}=1.82$. Even an infinitely fast improvement gives at most $\dfrac1{0.4}=2.5$. **Interpretation:** the unimproved $40\%$ dominates, so the next improvement should target it.

## 7. Comparative Analysis

| Comparison | Left | Right | Key difference |
|---|---|---|---|
| Latency vs throughput | time for one task | tasks per unit time | pipelining improves throughput, not one task's latency |
| Clock rate vs CPU time | one factor | all three factors | machine P (3 GHz) was slower than Q (2 GHz) |
| MIPS vs execution time | rate of instructions | time for the same work | MIPS ignores instruction count and instruction power |
| Big-endian vs little-endian | MSB at lowest address | LSB at lowest address | byte order only; the value is identical |
| Fixed vs variable length | simple decode, pipeline friendly | compact code | trade-off between decoder complexity and code size |
| 3-, 2-, 1-, 0-address | fewer instructions, longer words | more instructions, shorter words | for $(A+B)\times(C+D)$: 3, 6, 7, 8 instructions |
| Indirect vs register indirect | two memory reads | one memory read | where the pointer is stored |
| Immediate vs direct | the operand is the field | the field is the operand's address | zero vs one memory reference |
| Instruction count vs program size | executed instructions | static code size | a loop runs many times |

**Which measure answers which question.**

| Question | Use |
|---|---|
| Which machine runs my program faster? | execution time on the same program |
| How does an improvement change CPU time? | recompute IC x CPI x T, or Amdahl |
| How many instructions per second does the hardware complete? | MIPS (with the caveats above) |
| How much total work per hour does a server complete? | throughput |

## 8. Real-World Applications and Case Studies

| Practice | Link to this topic |
|---|---|
| Benchmark suites (SPEC) | report execution time on fixed programs rather than clock rate or MIPS |
| Processor marketing vs reality | a $3$ GHz chip can be slower than a $2$ GHz one with lower CPI (Q1 in Section 10) |
| Compiler optimisation | lowers IC (fewer instructions) and CPI (better scheduling) |
| Performance engineering | use Amdahl's law to decide which part of a system to optimise |
| Networking and file formats | endianness: network byte order is big-endian, x86 stores little-endian, so conversion functions are needed |
| Embedded and assembly programming | choose addressing modes (indexed for arrays, base/displacement for stack frames) |
| Binary compatibility | the same ISA across processor generations, with different organizations |

**Case study: choosing between two designs.** Design 1 has a $10\%$ higher clock rate; Design 2 adds a larger cache that lowers load/store CPI from 3 to 2 on the mix of Example 1. Design 1 gives speedup $1.10$; Design 2 gives $1.2$. Only the CPU-time equation (or Amdahl) lets the two be compared on the same scale; the clock rate alone would have suggested Design 1.

**Case study: endianness at a network boundary.** A little-endian machine sends the 32-bit value $\texttt{0x12345678}$ in memory order $78\ 56\ 34\ 12$; a big-endian receiver reading it as an integer sees $\texttt{0x78563412}$, a completely different number. Protocols therefore fix a byte order (network order, big-endian) and programs convert at the boundary.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Judging speed by clock rate or MIPS alone. Execution time $=\text{IC}\times\text{CPI}/f$ involves all three factors. A machine with a higher clock but a higher CPI (or needing more instructions) can be slower. MIPS depends on the instruction mix and ISA and does not compare machines with different instruction sets fairly. Always compare execution times on the same program.

> **Watch Out:** Averaging CPI incorrectly. CPI is the weighted average of per-class CPI with weights equal to the **fraction of instructions** in each class (not a simple mean of the CPIs, and not fractions of time). For the mix of Example 1 the simple mean $(1+3+2)/3=2$ is wrong; the correct value is $1.8$. Also, IC is the number of instructions *executed*, not the size of the program text.

> **Watch Out:** Confusing the addressing modes: *indirect* (memory holds the address, two memory reads) versus *register indirect* (register holds the address, one read), and *immediate* (the operand is the field) versus *direct* (the field is the address). In relative mode the offset is added to the PC value **after** the fetch (the next instruction).

> **Watch Out:** Thinking endianness changes the value. It changes only the order in which the bytes of a word are placed at consecutive addresses; the numeric value of the word is the same, and a single byte has no endianness.

> **Watch Out:** Quoting Amdahl's law with $p$ as a fraction of the *improved* time instead of the *original* time. $p$ must be measured on the original execution time (Example 1c: $p=0.5$ because load/store took $0.9$ of $1.8$ seconds, not a fraction of the instruction count).

> **Watch Out:** Mixing up latency and throughput. Pipelining a processor does not make one instruction finish sooner; it completes more instructions per second. A statement of "faster" must say which.

> **Watch Out:** Getting field widths wrong by one: $r$ registers need $\lceil\log_2r\rceil$ bits (32 registers need 5, but 33 need 6), and $n$ address bits give $2^n$ locations numbered $0$ to $2^n-1$.

## 10. Exam-Oriented Solved Problems

**Q1 (comparing machines; MIPS fallacy).** Machine P has a $3$ GHz clock and CPI $2.0$; machine Q has a $2$ GHz clock and CPI $1.2$, same program and instruction count. (a) Which is faster and by what factor? (b) Compute the MIPS ratings. (c) Conclusion about clock rate? *Solution.* Time per instruction $=\text{CPI}/f$: P $=0.667$ ns, Q $=0.600$ ns. (a) IC is equal, so Q is faster by $0.667/0.600=1.11$. (b) $\text{MIPS}_P=3000/2.0=1500$, $\text{MIPS}_Q=2000/1.2=1667$ (here MIPS agrees because the instruction counts are equal). (c) P has the higher clock rate but is slower: clock rate is only one of three factors.

**Q2 (addresses, words, endianness).** A byte-addressable memory has $16$-bit addresses and $32$-bit words. (a) Address space, number of words, widths of MAR and MDR? (b) Store $\texttt{0x12345678}$ at $\texttt{0x100}$ in little-endian order and give the next three word addresses. (c) Address bits for $16$ GB? *Solution.* (a) $2^{16}=65{,}536$ bytes $=64$ KB; words $=65{,}536/4=16{,}384$; MAR $=16$ bits, MDR $=32$ bits. (b) $\texttt{0x100}=\texttt{78}$, $\texttt{0x101}=\texttt{56}$, $\texttt{0x102}=\texttt{34}$, $\texttt{0x103}=\texttt{12}$; next word addresses $\texttt{0x104},\texttt{0x108},\texttt{0x10C}$. (c) $16\ \text{GB}=2^{34}$ bytes, so $34$ address bits.

**Q3 (encode and decode).** (a) Encode `add $8,$17,$18`. (b) Decode $\texttt{0x8E0B0004}$ (opcode 35 is load word). *Solution.* (a) $000000\,|\,10001\,|\,10010\,|\,01000\,|\,00000\,|\,100000=\texttt{0x02324020}$. (b) opcode $35$ (lw), $rs=16$, $rt=11$, immediate $4$: `lw $11, 4($16)`.

**Q4 (weighted CPI).** The mix is ALU $40\%$ (CPI 1), loads $30\%$ (CPI 2), stores $10\%$ (CPI 2), branches $20\%$ (CPI 3); IC $=6\times10^9$ and $f=3$ GHz. Find CPI, time and MIPS. *Solution.* $\text{CPI}=0.4+0.6+0.2+0.6=1.8$; time $=6\times10^9\times1.8/(3\times10^9)=3.6$ s; $\text{MIPS}=3000/1.8=1667$.

**Q5 (Amdahl).** A change makes $60\%$ of the time $4$ times faster. What is the overall speedup and the maximum possible? *Solution.* $1/(0.4+0.6/4)=1/0.55=1.82$; maximum $1/0.4=2.5$.

**Q6 (instruction counts).** Compare instruction counts for $X=(A+B)\times(C+D)$ on 3-, 2-, 1- and 0-address machines. *Answer.* $3,\ 6,\ 7,\ 8$ (Example 6); fewer operands per instruction require more instructions.

**Q7 (field widths).** A 32-bit instruction has a 6-bit opcode and two register fields addressing 32 registers. How many bits remain for an immediate, and what signed range does it cover? How many registers could be addressed with 7-bit register fields? *Solution.* $32-6-5-5=16$ bits; range $-32768\dots32767$. With 7 bits: $2^7=128$ registers (but the immediate would shrink to $32-6-7-7=12$ bits).

**Q8 (addressing-mode trace).** $R_2=40$, $M[40]=12$, $M[100]=40$, $M[140]=19$, instruction value $100$. Find the operand for register indirect with $R_2$, direct, indirect and base ($R_2$ as base). *Solution.* Register indirect: $M[R_2]=M[40]=12$. Direct: $M[100]=40$. Indirect: $M[M[100]]=M[40]=12$. Base: $M[R_2+100]=M[140]=19$.

**Q9 (concept).** Why is it wrong to compare processors by MIPS? *Answer.* MIPS counts instructions, not work: a machine with simpler instructions executes more of them for the same program and can show a higher MIPS while taking longer. It also varies with the instruction mix. Only execution time of the same programs is a fair comparison.

## 11. Independent Practice Questions

1. A program has $5\times10^8$ instructions: $40\%$ ALU (CPI 1), $25\%$ loads (CPI 2), $15\%$ stores (CPI 2), $20\%$ branches (CPI 3), on a $2.5$ GHz processor. (a) Compute the average CPI, CPU time and MIPS. (b) A redesign makes branches take 2 cycles but lengthens the clock period by $5\%$. Is it an improvement? (c) State which of IC, CPI and clock rate each of the following mainly affects: a better optimising compiler, a deeper pipeline, a larger cache.
2. A processor has $24$-bit addresses, $32$ general-purpose registers and a fixed $32$-bit instruction word. (a) How many bytes can it address, and what widths do MAR and PC need? (b) A load/store-style instruction format uses a 6-bit opcode, two register fields and an immediate field: how many bits remain for the immediate? What range of signed offsets can it express? (c) Evaluate $Z=A\times B+C\times D$ using 3-address, 1-address (accumulator) and 0-address (stack) machines, counting instructions.
3. Registers and memory hold: $R_2=40$, $R_3=8$, $\text{PC}=2000$, $M[40]=12$, $M[108]=75$, $M[100]=40$, $M[140]=19$, $M[2100]=7$, and the instruction contains the value $100$. (a) Find the operand for the immediate, direct, indirect, register-indirect (using $R_2$), indexed (index register $R_3$), relative and base ($R_2$ as base) modes. (b) Count the memory accesses for each. (c) Explain which of these modes you would choose for iterating over an array and for implementing a local variable in a stack frame, and why.
4. Two machines run the same benchmark. Machine X: $1.5$ GHz, $\text{IC}=8\times10^9$, the instruction mix is $60\%$ CPI 1 and $40\%$ CPI 4. Machine Y: $2$ GHz, $\text{IC}=1.2\times8\times10^9$, average CPI $2.2$. Which is faster and by what factor? Then compute their MIPS ratings and explain whether MIPS ranks the machines in the same order as execution time, and why this does or does not generalise.
5. A 32-bit word $\texttt{0xCAFEBABE}$ is stored at address $\texttt{0x400}$ of a byte-addressable memory. (a) Give the content of each of the four bytes in big-endian and in little-endian order. (b) Which byte is at address $\texttt{0x402}$ in each case? (c) If a program on a little-endian machine reads the four bytes one by one and writes them into a network packet in that order, what 32-bit value does a big-endian receiver compute? Explain how the mismatch is solved in practice.

## 12. Quick Revision Sheet

### Performance

| Item | Formula / fact |
|---|---|
| CPU time | $\text{IC}\times\text{CPI}\times T=\text{IC}\times\text{CPI}/f$ |
| Average CPI | $\sum_iF_i\,\text{CPI}_i$ (weights: instruction fractions) |
| Clock | $f=1/T$; 1 GHz $\Rightarrow$ 1 ns |
| Relative performance | "A is $n$ times faster than B": $n=T_B/T_A$ |
| MIPS | $\text{IC}/(T_{\text{exec}}\times10^6)=f/(\text{CPI}\times10^6)$ (can mislead) |
| Amdahl *(suppl.)* | $1/\big[(1-p)+p/s\big]$, limit $1/(1-p)$ |
| Latency vs throughput | time of one task vs tasks per unit time |

| Factor | Affected by |
|---|---|
| IC | algorithm, compiler, ISA |
| CPI | ISA, organization, instruction mix |
| $f$ | technology, critical-path length |

### Machine fundamentals

- Components: input, output, memory, datapath, control (datapath + control $=$ CPU).
- Stored program: code and data share memory; PC points to the next instruction.
- Cycle: fetch, decode, execute, (memory), write back.
- $n$ address bits $\Rightarrow2^n$ locations; MAR width $=n$, MDR width $=$ word size.
- Big-endian: MSB at lowest address; little-endian: LSB at lowest address.
- Read: address to MAR, Read, wait, data in MDR. Write: address to MAR, data to MDR, Write.

### Addressing modes

| Mode | EA | Operand | Mem refs |
|---|---|---|---|
| Immediate | none | field | 0 |
| Register | none | $R$ | 0 |
| Direct | $A$ | $M[A]$ | 1 |
| Indirect | $M[A]$ | $M[M[A]]$ | 2 |
| Register indirect | $R$ | $M[R]$ | 1 |
| Indexed | $A+X$ | $M[A+X]$ | 1 |
| Relative | $\text{PC}+D$ | $M[\text{PC}+D]$ | 1 |
| Base/displacement | $R_b+D$ | $M[R_b+D]$ | 1 |

### Instruction sets and formats

- Operand count: 3-, 2-, 1-, 0-address (stack) trade fewer instructions against longer ones; $(A+B)\times(C+D)$ takes $3,6,7,8$.
- Fixed length: simple decode, pipeline friendly; variable length: compact code.
- Field widths: registers $\lceil\log_2r\rceil$ bits, opcodes $\lceil\log_2k\rceil$ bits, direct address $n$ bits.
- MIPS-like R-type: $6/5/5/5/5/6$; I-type: $6/5/5/16$; J-type: $6/26$.

### Decision rules and traps

1. Compare machines by execution time of the same program, not clock rate or MIPS.
2. Weight CPI by fractions of instructions.
3. Identify which of IC, CPI, $f$ an improvement changes, then recompute time.
4. Trace addressing modes by writing the effective address first, then reading memory.
5. Traps: simple-mean CPI; indirect vs register indirect; endianness changes order not value; Amdahl's $p$ is a fraction of original time.

## 13. Further Reading and Knowledge Connections

**Connections.** This topic is the foundation of the whole subject. The instruction cycle and datapath reappear in processing-unit and control-unit design (Topics 3 and 4); the CPI factor is what pipelining (Topic 5) tries to push towards 1; the IC and CPI trade-off is the RISC versus CISC question (Topic 6); the memory read/write model and access times lead to I/O (Topic 7) and to the memory hierarchy and caches (Topic 8); processes and scheduling (Topics 9 and 10) rely on the notions of CPU time and throughput.

**Established references.**

- Patterson and Hennessy, *Computer Organization and Design*: performance (the CPU performance equation, MIPS and Amdahl's law), instruction sets and addressing.
- Hamacher, Vranesic, Zaky, *Computer Organization*: basic structure of computers, machine instructions and programs, addressing modes.
- Stallings, *Computer Organization and Architecture*: performance issues, instruction sets: characteristics and functions, addressing modes and formats.
- *(Supplementary, optional):* Gustafson's law, benchmark suites such as SPEC, power and energy as performance limits, Flynn's taxonomy.
