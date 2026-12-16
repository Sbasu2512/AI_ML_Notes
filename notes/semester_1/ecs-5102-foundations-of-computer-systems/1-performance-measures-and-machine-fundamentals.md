# Performance Measures and Machine Fundamentals

*ECS 5102 – Foundations of Computer Systems*

> **Intuition:** A computer is a very fast, very literal clerk: it repeatedly fetches one tiny instruction from memory, works out what it asks for, does it, and moves on. How fast the clerk gets through a job depends on only three things: how many instructions the job needs, how many clock ticks the clerk spends on each, and how long each tick lasts. Everything else in computer architecture, from pipelines to caches, is a trick to change one of those three numbers. This topic sets up the vocabulary (memory, addresses, instructions, addressing modes) and the single equation used to measure speed.

## 1. Computer-System Components and the Instruction-Execution Viewpoint

### The five classic components

| Component | Role |
|---|---|
| **Input** | brings data and programs in (keyboard, disk, network) |
| **Output** | sends results out (display, disk, network) |
| **Memory** | holds both the program (instructions) and its data |
| **Datapath** | the arithmetic/logic unit (ALU), registers and the wires between them that perform operations |
| **Control** | the unit that tells the datapath, memory and I/O what to do and when |

Datapath and control together form the **processor (CPU)**.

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

### Stored-program concept

Instructions and data live in the same memory as binary numbers. The processor does not "know" a program; it just keeps fetching whatever the **program counter (PC)** points to. Changing the program means changing the contents of memory, not rewiring hardware. This is the von Neumann model.

### Instruction-execution (fetch-decode-execute) cycle

```mermaid
flowchart LR
    F["Fetch: read instruction at address PC<br/>into the instruction register; PC = PC + 4"] --> D["Decode: find opcode and operands,<br/>read registers"]
    D --> E["Execute: ALU operation,<br/>address calculation or branch"]
    E --> M["Memory access<br/>(load/store only)"]
    M --> W["Write back result<br/>to register"]
    W --> F
```

Every program, however large, is executed as a long sequence of such cycles. Performance is therefore a question of how many cycles, and how long each lasts.

### Levels of abstraction

High-level language $\rightarrow$ (compiler) assembly language $\rightarrow$ (assembler) machine language (binary) $\rightarrow$ executed by the hardware organization $\rightarrow$ logic gates. The **instruction set architecture (ISA)** is the interface between software and hardware: the instructions, registers, memory model and addressing modes visible to the programmer. The **organization** (how the ISA is implemented: datapath, pipeline, cache) can change without altering the ISA, which is how one program runs on successive generations of processors.

## 2. Performance Measures

### Basic terms

| Term | Meaning |
|---|---|
| **Execution (response) time** | time from start to completion of one task (also **latency**) |
| **Throughput** | number of tasks completed per unit time |
| **CPU time** | time the CPU spends executing the program (excludes waiting for I/O or other programs) |
| **Clock cycle time** $T$ | duration of one clock tick (seconds) |
| **Clock rate** $f=1/T$ | ticks per second (Hz): $2\ \text{GHz}\Rightarrow T=0.5$ ns |
| **Clock cycles** | total ticks the program needs |
| **Instruction count (IC)** | number of instructions *executed* (dynamic count), not lines of code |
| **CPI** | average clock cycles per instruction |

Latency and throughput are different goals: a faster single processor reduces latency (and usually raises throughput); adding more processors, or pipelining, mainly raises throughput. "Faster" must always say which.

**Relative performance.** Performance $=1/\text{execution time}$. "A is $n$ times faster than B" means

$$n=\frac{\text{Perf}_A}{\text{Perf}_B}=\frac{T_B}{T_A}.$$

### The CPU performance equation

$$\boxed{\text{CPU time}=\text{IC}\times\text{CPI}\times T=\frac{\text{IC}\times\text{CPI}}{f}}$$

Derivation: $\text{CPU time}=\text{clock cycles}\times T$ and $\text{clock cycles}=\text{IC}\times\text{CPI}$ (by definition of average CPI). Units check: $\frac{\text{instructions}}{\text{program}}\times\frac{\text{cycles}}{\text{instruction}}\times\frac{\text{seconds}}{\text{cycle}}=\frac{\text{seconds}}{\text{program}}$.

**Average CPI with an instruction mix.** If class $i$ makes up a fraction $F_i$ of executed instructions and takes $\text{CPI}_i$ cycles,

$$\text{CPI}=\sum_iF_i\,\text{CPI}_i=\frac{\sum_i\text{IC}_i\,\text{CPI}_i}{\text{IC}}.$$

(CPI is a weighted average, so weights must be fractions of *instructions*, not of time.)

### What influences each factor

| Factor | Determined mainly by | Example change |
|---|---|---|
| **IC** | algorithm, compiler, ISA | better compiler, richer instructions: lower IC |
| **CPI** | ISA, organization (pipeline, cache), instruction mix | pipelining, faster memory: lower CPI |
| **Clock rate** $f$ | hardware technology, organization (length of the critical path) | smaller transistors, shorter pipeline stages: higher $f$ |

The three factors interact: a richer instruction set may cut IC but raise CPI or lengthen the clock cycle. No factor can be judged alone.

### MIPS and why it can mislead

$$\text{MIPS}=\frac{\text{IC}}{\text{execution time}\times10^6}=\frac{f}{\text{CPI}\times10^6}.$$

MIPS (millions of instructions per second) ignores what each instruction accomplishes: a machine with simple instructions needs more of them, so it can post a higher MIPS rating yet run the program slower. Compare machines only by **execution time of the same programs**.

### Amdahl's law *(Supplementary)*

If a fraction $p$ of execution time is sped up by a factor $s$, the overall speedup is

$$\text{Speedup}=\frac{1}{(1-p)+p/s},$$

so the unimproved part limits the gain: even $s\to\infty$ gives at most $1/(1-p)$.

## 3. Memory Locations, Addresses and Operations

- **Bit**: one binary digit; **byte**: 8 bits; **word**: the natural unit of data the processor handles at once (commonly 32 or 64 bits, i.e. 4 or 8 bytes).
- Memory is a large array of **locations**, each with a numeric **address**. In a **byte-addressable** memory every byte has its own address; a word occupies consecutive addresses.
- With $n$-bit addresses the **address space** has $2^n$ locations (e.g. $n=16$: $2^{16}=65{,}536$ bytes $=64$ KB; $n=32$: 4 GB).
- **Alignment:** a word of $w$ bytes is usually stored at an address divisible by $w$; word addresses are then $0,4,8,\dots$ for 32-bit words.
- **Endianness:** the order in which the bytes of a multi-byte word are stored. **Big-endian** stores the most significant byte at the lowest address; **little-endian** stores the least significant byte there.

*Example:* the 32-bit value $\texttt{0x12345678}$ stored at address $\texttt{0x100}$:

| Address | 0x100 | 0x101 | 0x102 | 0x103 |
|---|---|---|---|---|
| Big-endian | 12 | 34 | 56 | 78 |
| Little-endian | 78 | 56 | 34 | 12 |

### Memory read and write operations

The processor uses two registers to talk to memory: the **memory address register (MAR)** holds the address and the **memory data register (MDR)** holds the data being moved. Width of MAR $=$ address bits $n$; width of MDR $=$ word size.

| Operation | Steps |
|---|---|
| **Read (load)** | 1. place address in MAR; 2. activate the *Read* control line; 3. wait until the memory signals completion; 4. data appears in MDR |
| **Write (store)** | 1. place address in MAR and data in MDR; 2. activate the *Write* line; 3. wait for completion |

Memory is much slower than the processor, which is why registers and caches (Topic 8) matter.

## 4. Instruction-Set Concepts

An **instruction** has an **opcode** (what to do) and **operands** (what to do it on). Typical classes:

| Class | Examples |
|---|---|
| Data transfer | load, store, move |
| Arithmetic and logic | add, sub, and, or, shift, compare |
| Control flow | jump, conditional branch, call, return |
| I/O and system | input/output, interrupt, halt |

### Number of addresses per instruction

Compute $Z=(A+B)\times C$ on four machine styles ($A,B,C,Z$ are memory locations):

| Style | Code | Instructions |
|---|---|---|
| 3-address | `ADD T,A,B` ; `MUL Z,T,C` | 2 |
| 2-address (result overwrites a source) | `MOV T,A` ; `ADD T,B` ; `MUL T,C` ; `MOV Z,T` | 4 |
| 1-address (accumulator) | `LOAD A` ; `ADD B` ; `MUL C` ; `STORE Z` | 4 |
| 0-address (stack) | `PUSH A` ; `PUSH B` ; `ADD` ; `PUSH C` ; `MUL` ; `POP Z` | 6 |

More operands per instruction means fewer, but longer and more complex, instructions. Load-store (register) machines such as RISC processors allow memory operands only in load and store instructions.

### Instruction formats

An **instruction format** divides the instruction word into fields. A fixed-length, MIPS-like 32-bit teaching format:

| Format | Fields (bits) |
|---|---|
| **R-type** (register) | opcode (6) · rs (5) · rt (5) · rd (5) · shamt (5) · funct (6) |
| **I-type** (immediate/memory) | opcode (6) · rs (5) · rt (5) · immediate (16) |
| **J-type** (jump) | opcode (6) · target address (26) |

Register fields of 5 bits address $2^5=32$ registers; a 6-bit opcode gives $2^6=64$ primary opcodes (the funct field extends R-type operations).

**Fixed vs variable length.** Fixed-length instructions are simple to fetch and decode (good for pipelines) but waste bits and limit immediates; variable-length instructions give compact code at the cost of more complex decoding.

**Design constraints** are counted in bits: with $r$ registers, each register operand needs $\lceil\log_2r\rceil$ bits; $k$ distinct operations need $\lceil\log_2k\rceil$ opcode bits; a direct address into $2^n$ locations needs $n$ bits.

## 5. Addressing Modes

An **addressing mode** specifies how an instruction finds its operand. The **effective address (EA)** is the memory address finally used.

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

(PC holds the address of the *next* instruction when the offset is added.) Modes trade instruction size, number of memory accesses (speed) and flexibility: immediate and register modes are fastest; indirect modes are the most flexible but need extra memory reads.

```python
M = {100: 500, 104: 900, 200: 300, 300: 40, 500: 700, 1100: 60}
R1, X, PC, D = 200, 4, 1000, 100   # PC: next-instruction address

modes = {
    "immediate":         lambda: D,
    "direct":            lambda: M[D],
    "indirect":          lambda: M[M[D]],
    "register":          lambda: R1,
    "register indirect": lambda: M[R1],
    "indexed":           lambda: M[D + X],
    "relative":          lambda: M[PC + D],
    "base/displacement": lambda: M[R1 + D],
}
for name, get in modes.items():
    print(f"{name:18s}{get()}")
# immediate 100, direct 500, indirect 700, register 200,
# register indirect 300, indexed 900, relative 60,
# base/displacement 40
```

The script gives the operand for each mode when the instruction contains the value $D=100$ (the same numbers are traced by hand in the worked example below).

## 6. Putting Numbers on Performance

```python
mix = {"ALU": (0.5, 1), "Load/Store": (0.3, 3), "Branch": (0.2, 2)}
cpi = sum(frac * c for frac, c in mix.values())
IC, f = 2e9, 2e9               # instructions, clock in Hz
t = IC * cpi / f
print(round(cpi, 2), round(t, 2), round(f / cpi / 1e6))
# 1.8 1.8 1111      (CPI, seconds, MIPS)
```

## Worked Example

**Problem.** A program executes $2\times10^9$ instructions on machine A (clock $2$ GHz) with the following mix:

| Class | Fraction | CPI |
|---|---|---|
| ALU | $50\%$ | 1 |
| Load/store | $30\%$ | 3 |
| Branch | $20\%$ | 2 |

(a) Find the average CPI, execution time and MIPS rating of A. (b) Machine B ($2.5$ GHz) runs a recompiled program that needs $10\%$ fewer instructions but has average CPI $2.0$. Which is faster and by how much? (c) Instead, a cache improvement on A lowers the load/store CPI from 3 to 2. Find the speedup. (d) For an instruction with the value $D=100$, registers $R_1=200$, $X=4$, $\text{PC}=1000$ and memory $M[100]=500$, $M[104]=900$, $M[200]=300$, $M[300]=40$, $M[500]=700$, $M[1100]=60$, find the operand for every addressing mode.

**Approach.** Use the CPU performance equation with a weighted CPI; compare machines by execution time, never by clock rate or MIPS alone; evaluate each effective address.

**(a) Machine A.**

$$\text{CPI}=0.5(1)+0.3(3)+0.2(2)=0.5+0.9+0.4=1.8.$$

$$\text{CPU time}=\frac{\text{IC}\times\text{CPI}}{f}=\frac{2\times10^9\times1.8}{2\times10^9}=1.8\ \text{s}.$$

$$\text{MIPS}=\frac{f}{\text{CPI}\times10^6}=\frac{2000}{1.8}=1111.$$

**(b) Machine B.** $\text{IC}_B=0.9\times2\times10^9=1.8\times10^9$.

$$T_B=\frac{1.8\times10^9\times2.0}{2.5\times10^9}=1.44\ \text{s}.$$

Speedup of B over A $=1.8/1.44=1.25$: B is $25\%$ faster even though its CPI is higher, because it uses fewer instructions and a faster clock. Check: the MIPS of B is $2500/2.0=1250$, higher than A's $1111$, which agrees here, but see Q1 for a case where MIPS disagrees with time.

**(c) Cache improvement.** New CPI $=0.5(1)+0.3(2)+0.2(2)=1.5$. Time $=2\times10^9\times1.5/(2\times10^9)=1.5$ s.

$$\text{Speedup}=\frac{1.8}{1.5}=1.2.$$

Cross-check with Amdahl: load/store takes $0.9/1.8=50\%$ of the time, and is sped up by $3/2=1.5$, so $1/(0.5+0.5/1.5)=1/0.8333=1.2$, which agrees.

**(d) Operands.**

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

**Interpretation.** Performance gains came from three different factors: instruction count (compiler), clock rate (technology) and CPI (cache). The same operand field $D=100$ produced eight different operands depending only on the addressing mode, which shows that the mode, not the number, defines the meaning of an operand. Complexity: the performance computation is $O(\text{number of classes})$.

## Common Mistakes

> **Watch Out:** Judging speed by clock rate or MIPS alone. Execution time $=\text{IC}\times\text{CPI}/f$ involves all three. A machine with a higher clock but a higher CPI (or needing more instructions) can be slower. MIPS depends on the instruction mix and ISA and does not compare machines with different instruction sets fairly. Always compare execution times on the same program.

> **Watch Out:** Averaging CPI incorrectly. CPI is the weighted average of per-class CPI with weights equal to the **fraction of instructions** in each class (not a simple mean of the CPIs, and not fractions of time). For the mix above the simple mean $(1+3+2)/3=2$ is wrong; the correct value is $1.8$. Also, the instruction count in the equation is the number of instructions *executed*, not the size of the program text.

> **Watch Out:** Confusing the addressing modes: *indirect* (memory holds the address, two memory reads) versus *register indirect* (register holds the address, one read), and *immediate* (the operand is the field) versus *direct* (the field is the address). In relative mode the offset is added to the PC value **after** the fetch (the next instruction), and endianness changes byte order only, never the numeric value of the word.

## Solved Practice Questions

### Q1 (comparing machines; MIPS fallacy)

Machine P has a $3$ GHz clock and CPI $2.0$ on a program; machine Q has a $2$ GHz clock and CPI $1.2$ on the same program with the same instruction count. (a) Which is faster and by what factor? (b) Compute their MIPS ratings. (c) What do you conclude about clock rate?

**Solution.** Time per instruction $=\text{CPI}/f$:

(a) P: $2.0/(3\times10^9)=0.667$ ns; Q: $1.2/(2\times10^9)=0.600$ ns. IC is equal, so Q is faster by $0.667/0.600=1.11$.

(b) $\text{MIPS}_P=3000/2.0=1500$; $\text{MIPS}_Q=2000/1.2=1667$. (Here MIPS agrees because the instruction counts are equal; it would not if ISAs differed.)

(c) P has the higher clock rate but is the slower machine: clock rate is only one of three factors.

### Q2 (addresses, words, endianness)

A byte-addressable memory has $16$-bit addresses and $32$-bit words. (a) How large is the address space, how many words does it hold, and what are the widths of MAR and MDR? (b) Show how $\texttt{0x12345678}$ is stored at address $\texttt{0x100}$ in little-endian order and give the addresses of the next three words. (c) How many address bits would be needed for $16$ GB?

**Solution.**

(a) $2^{16}=65{,}536$ bytes $=64$ KB; words $=65{,}536/4=16{,}384$; $\text{MAR}=16$ bits, $\text{MDR}=32$ bits.

(b) Little-endian: address $\texttt{0x100}=\texttt{78}$, $\texttt{0x101}=\texttt{56}$, $\texttt{0x102}=\texttt{34}$, $\texttt{0x103}=\texttt{12}$. Aligned word addresses go up in steps of 4: $\texttt{0x104},\ \texttt{0x108},\ \texttt{0x10C}$.

(c) $16\ \text{GB}=2^{34}$ bytes, so $34$ address bits.

### Q3 (instruction format: encode and decode)

Using the MIPS-like 32-bit formats of Section 4: (a) encode `add $8,$17,$18` (R-type, opcode $0$, funct $32$, shamt $0$, destination $rd=8$, sources $rs=17$, $rt=18$). (b) Decode $\texttt{0x8E0B0004}$, given that opcode $35$ means load word (`lw rt, imm(rs)`).

**Solution.**

(a) Fields: $000000\ |\ 10001\ |\ 10010\ |\ 01000\ |\ 00000\ |\ 100000$. Concatenated: $0000\,0010\,0011\,0010\,0100\,0000\,0010\,0000=\texttt{0x02324020}$.

(b) $\texttt{0x8E0B0004}=1000\,1110\,0000\,1011\,0000\,0000\,0000\,0100_2$. Opcode $=100011_2=35$ (lw); $rs=10000_2=16$; $rt=01011_2=11$; immediate $=4$. Instruction: `lw $11, 4($16)`, i.e. load the word at address $R_{16}+4$ (base/displacement mode) into register $11$.

A short script confirms both:

```python
def encode_r(rs, rt, rd, funct, shamt=0, op=0):
    return ((op << 26) | (rs << 21) | (rt << 16)
            | (rd << 11) | (shamt << 6) | funct)

w = encode_r(17, 18, 8, 32)        # add $8, $17, $18
print(hex(w), format(w, "032b"))
# 0x2324020 00000010001100100100000000100000

def decode_i(w):
    return w >> 26, (w >> 21) & 31, (w >> 16) & 31, w & 0xFFFF
print(decode_i(0x8E0B0004))        # (35, 16, 11, 4)
```

## Unsolved Practice Set

1. A program has $5\times10^8$ instructions: $40\%$ ALU (CPI 1), $25\%$ loads (CPI 2), $15\%$ stores (CPI 2), $20\%$ branches (CPI 3), on a $2.5$ GHz processor. (a) Compute the average CPI, CPU time and MIPS. (b) A redesign makes branches take 2 cycles but lengthens the clock period by $5\%$. Is it an improvement? (c) State which of IC, CPI and clock rate each of the following mainly affects: a better optimising compiler, a deeper pipeline, a larger cache.

2. A processor has $24$-bit addresses, $32$ general-purpose registers and a fixed $32$-bit instruction word. (a) How many bytes can it address, and what widths do MAR and PC need? (b) A load/store-style instruction format uses a 6-bit opcode, two register fields and an immediate field: how many bits remain for the immediate? What range of signed offsets can it express? (c) Evaluate $Z=A\times B+C\times D$ using 3-address, 1-address (accumulator) and 0-address (stack) machines, counting instructions.

3. Registers and memory hold: $R_2=40$, $R_3=8$, $\text{PC}=2000$, $M[40]=12$, $M[108]=75$, $M[100]=40$, $M[140]=19$, $M[2100]=7$, and the instruction contains the value $100$. (a) Find the operand for the immediate, direct, indirect, register-indirect (using $R_2$), indexed (index register $R_3$), relative and base ($R_2$ as base) modes. (b) Count the memory accesses for each. (c) Explain which of these modes would you choose for iterating over an array and for implementing a local variable in a stack frame, and why.

## One-Page Revision Sheet

### Performance

| Item | Formula / fact |
|---|---|
| CPU time | $\text{IC}\times\text{CPI}\times T=\text{IC}\times\text{CPI}/f$ |
| Average CPI | $\sum_iF_i\,\text{CPI}_i$ (weights: instruction fractions) |
| Clock | $f=1/T$; 1 GHz $\Rightarrow$ 1 ns |
| Relative performance | "A is $n$ times faster than B": $n=T_B/T_A$ |
| MIPS | $\text{IC}/(T_{\text{exec}}\times10^6)=f/(\text{CPI}\times10^6)$ (can mislead) |
| Amdahl *(suppl.)* | $1/\big[(1-p)+p/s\big]$ |
| Latency vs throughput | time of one task vs tasks per unit time |

| Factor | Affected by |
|---|---|
| IC | algorithm, compiler, ISA |
| CPI | ISA, organization, instruction mix |
| $f$ | technology, critical-path length |

### Machine fundamentals

- Components: input, output, memory, datapath, control (datapath + control $=$ CPU).
- Stored program: code and data share memory; PC points to next instruction.
- Cycle: fetch, decode, execute, (memory), write back.
- $n$ address bits $\Rightarrow2^n$ locations; MAR width $=n$, MDR width $=$ word size.
- Big-endian: MSB at lowest address; little-endian: LSB at lowest address.
- Read: address to MAR, Read, wait, data in MDR. Write: address to MAR, data to MDR, Write.

### Addressing modes (EA and operand)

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

- Operand count: 3-, 2-, 1-, 0-address (stack) trade fewer instructions against longer ones.
- Fixed length: simple decode, pipeline friendly; variable length: compact code.
- Field widths: registers $\lceil\log_2r\rceil$ bits, opcodes $\lceil\log_2k\rceil$ bits, direct address $n$ bits.
- MIPS-like R-type: $6/5/5/5/5/6$; I-type: $6/5/5/16$; J-type: $6/26$.

### Decision rules

1. Compare machines by execution time of the same program, not clock rate or MIPS.
2. Weight CPI by fractions of instructions.
3. Identify which of IC, CPI, $f$ an improvement changes, then recompute time.
4. Trace addressing modes by writing the effective address first, then reading memory.
