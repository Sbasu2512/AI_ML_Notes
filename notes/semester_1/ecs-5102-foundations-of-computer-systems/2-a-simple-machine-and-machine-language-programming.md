# A Simple Machine and Machine-Language Programming

*ECS 5102 – Foundations of Computer Systems*

> **Intuition:** Strip a computer down to its bones and you find a tiny loop: look in memory at the address in the program counter, work out what the instruction says, do it, and move on. To see this loop clearly we use a deliberately small teaching machine, **SM-16**, with four registers and nine instructions. Once you can encode an instruction into 16 bits by hand, decode one back, and trace a short program step by step, the idea behind every real processor (including the pipelines and caches of later topics) is within reach.

> **Note:** SM-16 is a teaching machine invented for these notes (it is not a commercial ISA). Real processors differ in detail, but all the concepts below (stored program, registers, fetch–decode–execute, encoding, two-pass assembly) carry over directly.

## 1. Components of a Simple Stored-Program Machine

| Component | Role in SM-16 |
|---|---|
| **Memory** | 256 words $\times$ 16 bits; holds instructions and data; addressed by an 8-bit address |
| **Program counter (PC)** | 8-bit register holding the address of the next instruction |
| **Instruction register (IR)** | 16-bit register holding the instruction being executed |
| **Memory address register (MAR)** / **memory data register (MDR)** | 8-bit and 16-bit registers that interface to memory |
| **General-purpose registers** | $R0$ to $R3$, 16 bits each |
| **Flag (status) register** | Z flag: set if the last ALU result was zero |
| **ALU** | performs add and subtract on 16-bit values and sets Z |
| **Control unit** | decodes IR and issues control signals to sequence the other parts |
| **Buses** | an address bus (8 bits), data bus (16 bits) and control lines carrying read/write and register-select signals |

```mermaid
flowchart LR
    subgraph CPU["Processor"]
        CU["Control unit<br/>(decoder + sequencer)"]
        PC["PC"]
        IR["IR"]
        RF["Registers R0-R3"]
        ALU["ALU + Z flag"]
        MAR["MAR"]
        MDR["MDR"]
    end
    MEM["Memory 256 x 16"]
    PC --> MAR
    MAR -->|"address bus"| MEM
    MEM <-->|"data bus"| MDR
    MDR --> IR
    IR --> CU
    RF <--> ALU
    MDR <--> RF
    CU -.->|"control signals"| RF
    CU -.-> ALU
    CU -.-> MEM
```

The diagram is conceptual: the IR feeds the control unit, which sends control signals (dotted) to registers, ALU and memory. A concrete datapath and control design is the subject of Topics 3 and 4.

## 2. Instruction Fetch, Decode, Execute and Write-Back

Every instruction goes through the same overall steps:

| Step | What happens | Register transfers (SM-16) |
|---|---|---|
| **Fetch** | read the instruction addressed by PC and advance PC | $\text{MAR}\leftarrow\text{PC}$; $\text{MDR}\leftarrow M[\text{MAR}]$; $\text{IR}\leftarrow\text{MDR}$; $\text{PC}\leftarrow\text{PC}+1$ |
| **Decode** | split IR into opcode and operand fields; select registers | opcode $\leftarrow\text{IR}[15{:}12]$, etc. |
| **Execute** | do the work: ALU operation, address calculation, or branch decision | e.g. $\text{R}_d\leftarrow\text{R}_s+\text{R}_t$ |
| **Memory access** | (load/store only) read or write the data word | $\text{MAR}\leftarrow\text{addr}$; $\text{MDR}\leftarrow M[\text{MAR}]$ |
| **Write-back** | place the result in the destination register | $\text{R}_d\leftarrow\text{MDR}$ or ALU output |

PC is incremented during fetch, so a branch simply overwrites PC with the target address. The Z flag is updated by ALU instructions (ADD, SUB, ADDI), and `BZ` consults it.

## 3. Instruction Set, Mnemonics, Operands and Formats

**Assembly syntax:** one instruction per line, `[label:] MNEMONIC operand, operand ; comment`. Operands are register names (`R0` to `R3`), numbers (decimal, or hexadecimal with `0x`), or labels. Immediates are 8-bit signed values ($-128$ to $127$); addresses are 8-bit unsigned.

| Opcode | Mnemonic | Operands | Meaning |
|---|---|---|---|
| 0 | `HALT` | none | stop the machine |
| 1 | `LOAD` | `Rd, addr` | $R_d\leftarrow M[\text{addr}]$ |
| 2 | `STORE` | `Rs, addr` | $M[\text{addr}]\leftarrow R_s$ |
| 3 | `ADD` | `Rd, Rs, Rt` | $R_d\leftarrow R_s+R_t$; set Z |
| 4 | `SUB` | `Rd, Rs, Rt` | $R_d\leftarrow R_s-R_t$; set Z |
| 5 | `ADDI` | `Rd, imm` | $R_d\leftarrow R_d+\text{imm}$; set Z |
| 6 | `JMP` | `addr` | $\text{PC}\leftarrow\text{addr}$ |
| 7 | `BZ` | `addr` | if $Z=1$ then $\text{PC}\leftarrow\text{addr}$ |
| 8 | `MOVI` | `Rd, imm` | $R_d\leftarrow\text{imm}$ (does not change Z) |

### Instruction formats (16 bits)

| Format | Bits 15 to 12 | 11 to 10 | 9 to 8 | 7 to 6 | 5 to 0 | Used by |
|---|---|---|---|---|---|---|
| **Register** | opcode | $rd$ | $rs$ | $rt$ | 000000 | ADD, SUB |
| **Memory / immediate** | opcode | $r$ | 00 | address or immediate (bits 7 to 0) | | LOAD, STORE, ADDI, MOVI |
| **Branch** | opcode | 0000 | | address (bits 7 to 0) | | JMP, BZ |
| **Halt** | 0000 | 0000 | | 00000000 | | HALT |

(For the memory/immediate and branch formats the low eight bits form a single field.)

A 4-bit opcode allows up to $2^4=16$ instructions (9 used), a 2-bit register field selects one of $2^2=4$ registers, and an 8-bit address reaches $2^8=256$ words.

## 4. Machine-Language Representation and Encoding

**Encoding procedure.** Convert opcode and each operand to binary in its field, concatenate, and write the 16 bits as four hexadecimal digits. Negative immediates use 8-bit two's complement ($-1=\texttt{FF}$, $-3=\texttt{FD}$).

| Assembly | Fields | Binary | Hex |
|---|---|---|---|
| `ADD R3,R1,R2` | op 3, rd 3, rs 1, rt 2 | `0011 11 01 10 000000` | `3D80` |
| `LOAD R2,0x3C` | op 1, r 2, addr 0x3C | `0001 10 00 00111100` | `183C` |
| `BZ 0x40` | op 7, addr 0x40 | `0111 0000 01000000` | `7040` |
| `MOVI R1,-3` | op 8, r 1, imm FD | `1000 01 00 11111101` | `84FD` |

**Decoding** reverses this: take bits 15 to 12 as the opcode, read the format from the opcode, and extract the fields. A program in machine language is simply a sequence of such words stored from address $0$ upward, so that the PC starting at $0$ executes them in order.

## 5. Assembly Language and the Assembler

An **assembler** translates mnemonics and labels into machine words. Labels need a **two-pass** process because a branch may refer to a label defined later:

```mermaid
flowchart LR
    S["Assembly source"] --> P1["Pass 1: scan lines,<br/>record label to address table"]
    P1 --> P2["Pass 2: encode each instruction,<br/>replace labels by addresses"]
    P2 --> O["Machine words<br/>(memory image)"]
```

The assembler also offers **directives** (not machine instructions), such as placing data or setting the origin of the program (not needed in the examples below, where data are loaded into memory by the simulator).

### Translating high-level operations

| High-level | Assembly pattern |
|---|---|
| `C = A + B` | `LOAD R0,A` ; `LOAD R1,B` ; `ADD R2,R0,R1` ; `STORE R2,C` |
| `X = X + 5` | `LOAD R0,X` ; `ADDI R0,5` ; `STORE R0,X` |
| `if (A == B) ... else ...` | subtract; `BZ` to the "then" block; fall through for "else"; `JMP` to the end |
| `while (n != 0) {...; n--;}` | loop label; body; `ADDI Rn,-1` sets Z; branch out when $Z=1$, otherwise `JMP` back |

Remember the machine has no multiply, compare or "branch if not zero" instruction: these are built from the nine primitives.

## 6. A Complete Assembler and Simulator

The following Python program implements SM-16: a two-pass assembler and a fetch–decode–execute loop that prints a trace (instruction address, IR, registers, PC, Z) for every executed instruction except the final `HALT`.

```python
OPS = {"HALT": 0, "LOAD": 1, "STORE": 2, "ADD": 3, "SUB": 4,
       "ADDI": 5, "JMP": 6, "BZ": 7, "MOVI": 8}
REG = lambda s: int(s.strip().lstrip("Rr"))
num = lambda x: int(str(x), 0)

def assemble(lines):
    """Two passes: collect labels, then encode each line."""
    labels, prog = {}, []
    for ln in lines:                      # pass 1
        ln = ln.split(";")[0].strip()
        if not ln:
            continue
        if ln.endswith(":"):
            labels[ln[:-1]] = len(prog)
        else:
            prog.append(ln)
    words = []
    for ln in prog:                       # pass 2
        op, *rest = ln.replace(",", " ").split()
        a = [labels.get(x, x) for x in rest]
        o = OPS[op]
        if op == "HALT":
            w = 0
        elif op in ("LOAD", "STORE", "ADDI", "MOVI"):
            w = (o << 12) | (REG(a[0]) << 10) | (num(a[1]) & 255)
        elif op in ("ADD", "SUB"):
            w = ((o << 12) | (REG(a[0]) << 10)
                 | (REG(a[1]) << 8) | (REG(a[2]) << 6))
        else:                             # JMP, BZ
            w = (o << 12) | (num(a[0]) & 255)
        words.append(w)
    return words

def run(words, mem=None, trace=True):
    M = [0] * 256
    M[:len(words)] = words
    for k, v in (mem or {}).items():
        M[k] = v
    R, PC, Z, n = [0] * 4, 0, 0, 0
    while True:
        at, IR = PC, M[PC]                # fetch
        PC += 1; n += 1
        op, d = IR >> 12, (IR >> 10) & 3  # decode
        s, t, ad = (IR >> 8) & 3, (IR >> 6) & 3, IR & 255
        imm = ad - 256 if ad > 127 else ad
        if op == 0: break
        elif op == 1: R[d] = M[ad]
        elif op == 2: M[ad] = R[d]
        elif op in (3, 4, 5):
            R[d] = (R[s] + R[t] if op == 3 else
                    R[s] - R[t] if op == 4 else R[d] + imm)
            Z = int(R[d] == 0)
        elif op == 6: PC = ad
        elif op == 7 and Z: PC = ad
        elif op == 8: R[d] = imm
        if trace:
            print(f"{at:2d} IR={IR:04X} R={R} PC={PC} Z={Z}")
    return R, M, n
```

Complexity: assembly is $O(L)$ for $L$ source lines (two linear passes, dictionary look-ups); simulation is $O(n)$ for $n$ executed instructions. The function returns the final registers, the memory and the number $n$ of instructions executed (including `HALT`).

## Worked Example

**Problem.** Write an SM-16 program that computes $\text{sum}=5+4+3+2+1$ using a loop and stores the result at address $\texttt{0x20}$. Assemble it, then trace the registers, PC and Z flag. State the number of instructions executed.

**Given.** SM-16 as defined above. Use $R0$ as the loop counter $n$ and $R1$ as the running sum. There is no "branch if not zero", so the loop tests Z after decrementing: `ADDI R0,-1` sets Z when $n$ reaches 0, and `BZ done` exits.

**Approach.** High-level logic: `n = 5; sum = 0; do { sum += n; n -= 1; } while (n != 0); M[0x20] = sum`.

**Program, addresses and machine code.**

| Addr | Source | Binary fields | Hex |
|---|---|---|---|
| 0 | `MOVI R0, 5` | `1000 00 00 00000101` | `8005` |
| 1 | `MOVI R1, 0` | `1000 01 00 00000000` | `8400` |
| 2 | `loop: ADD R1,R1,R0` | `0011 01 01 00 000000` | `3500` |
| 3 | `ADDI R0, -1` | `0101 00 00 11111111` | `50FF` |
| 4 | `BZ done` (done $=6$) | `0111 0000 00000110` | `7006` |
| 5 | `JMP loop` (loop $=2$) | `0110 0000 00000010` | `6002` |
| 6 | `done: STORE R1,0x20` | `0010 01 00 00100000` | `2420` |
| 7 | `HALT` | `0000 0000 00000000` | `0000` |

The first pass records the labels $\text{loop}=2$ and $\text{done}=6$; the second pass substitutes them (the forward reference `done` is why two passes are needed).

**Trace.** After each iteration (the table shows values after the `BZ` decision):

| Iteration | $R0$ ($n$) | $R1$ (sum) | Z after `ADDI` | `BZ` | Next PC |
|---|---|---|---|---|---|
| initial | 5 | 0 | 0 | | 2 |
| 1 | 4 | $0+5=5$ | 0 | not taken | 5 then `JMP` to 2 |
| 2 | 3 | $5+4=9$ | 0 | not taken | 2 |
| 3 | 2 | $9+3=12$ | 0 | not taken | 2 |
| 4 | 1 | $12+2=14$ | 0 | not taken | 2 |
| 5 | 0 | $14+1=15$ | **1** | **taken** | 6 |

Then `STORE R1,0x20` writes $M[\texttt{0x20}]=15$ and `HALT` stops the machine. The simulator confirms this: the final registers are $R=[0,15,0,0]$ and $M[\texttt{0x20}]=15$.

**Instructions executed.** Two `MOVI`, then five iterations of (`ADD`, `ADDI`, `BZ`) $=15$, plus four `JMP` (the last iteration branches out instead), one `STORE` and one `HALT`:

$$2+15+4+1+1=23.$$

```python
from sm_sim import assemble, run      # the code of Section 6
src = """
    MOVI R0, 5
    MOVI R1, 0
loop:
    ADD  R1, R1, R0
    ADDI R0, -1
    BZ   done
    JMP  loop
done:
    STORE R1, 0x20
    HALT
"""
w = assemble(src.splitlines())
print([f"{x:04X}" for x in w])
# ['8005','8400','3500','50FF','7006','6002','2420','0000']
R, M, n = run(w, trace=False)
print(R, M[0x20], n)               # [0, 15, 0, 0] 15 23
```

**Interpretation.** The loop is just the PC being overwritten by `JMP` (back to address 2) until `BZ` redirects it. If the machine ran at $1$ cycle per instruction at $1$ GHz, the program would take $23$ ns (CPU time $=\text{IC}\times\text{CPI}/f$, Topic 1). Note that sums of this kind are fully determined by the program and memory contents, which is what makes a stored-program machine general-purpose.

## Common Mistakes

> **Watch Out:** Mis-handling PC and branch targets. PC is incremented during fetch, so inside the execute step it already points to the *next* instruction; a branch **replaces** PC rather than adding to it, and labels are addresses (instruction indices here), counted from $0$. Also, the Z flag reflects the **last** ALU instruction: `MOVI`, `LOAD` and `STORE` do not change it, so a `BZ` placed after them tests a stale value.

> **Watch Out:** Encoding errors. Check field order (opcode, $rd$, $rs$, $rt$), use 2-bit register numbers, and write negative immediates in 8-bit two's complement ($-1=\texttt{FF}$, not $\texttt{81}$). A decimal address must be written in binary and hex consistently (`0x20` is 32, not 20). Mixing hex digits of different fields (opcode is the top nibble) is a common slip when decoding.

> **Watch Out:** Confusing the roles of registers and memory in a load/store machine. ALU instructions work only on registers; `C = A + B` therefore needs two loads, one add and one store. The machine does not "know" whether a word is an instruction or data: running off the end of a program (no `HALT`) makes the PC fetch data words as instructions.

## Solved Practice Questions

### Q1 (translate, encode and trace `C = A + B`)

Memory holds $A=7$ at $\texttt{0x10}$ and $B=5$ at $\texttt{0x11}$. Write, encode and trace a program for $C=A+B$ with $C$ at $\texttt{0x12}$.

**Solution.**

| Addr | Instruction | Hex | Effect |
|---|---|---|---|
| 0 | `LOAD R0,0x10` | `1010` | $R0\leftarrow7$ |
| 1 | `LOAD R1,0x11` | `1411` | $R1\leftarrow5$ |
| 2 | `ADD R2,R0,R1` | `3840` | $R2\leftarrow12$, Z$=0$ |
| 3 | `STORE R2,0x12` | `2812` | $M[\texttt{0x12}]\leftarrow12$ |
| 4 | `HALT` | `0000` | stop |

Encoding check for address 2: opcode $3=0011$, $rd=2=10$, $rs=0=00$, $rt=1=01$, then $000000$: $0011\,1000\,0100\,0000=\texttt{3840}$. The simulator trace shows $R=[7,0,0,0]$, then $[7,5,0,0]$, then $[7,5,12,0]$; five instructions are executed (including `HALT`) and $M[\texttt{0x12}]=12$.

### Q2 (decode machine words)

Decode the words $\texttt{2C12}$, $\texttt{4E40}$, $\texttt{50FE}$ and $\texttt{7009}$.

**Solution.**

- $\texttt{2C12}=0010\,1100\,0001\,0010$: opcode $2$ = `STORE`, register field $11_2=3$, address $\texttt{12}$: `STORE R3, 0x12`.
- $\texttt{4E40}=0100\,1110\,0100\,0000$: opcode $4$ = `SUB`, $rd=11_2=3$, $rs=10_2=2$, $rt=01_2=1$: `SUB R3,R2,R1`.
- $\texttt{50FE}=0101\,0000\,1111\,1110$: opcode $5$ = `ADDI`, $r=0$, immediate $\texttt{FE}=-2$: `ADDI R0,-2`.
- $\texttt{7009}=0111\,0000\,0000\,1001$: opcode $7$ = `BZ`, address $9$: `BZ 9`.

### Q3 (if/else with a branch: trace two cases)

Write a program that sets $M[\texttt{0x12}]=1$ if $M[\texttt{0x10}]=M[\texttt{0x11}]$ and $0$ otherwise. Trace it for $(9,9)$ and $(9,4)$.

**Solution.** Idea: subtract and use the Z flag.

| Addr | Instruction | Hex |
|---|---|---|
| 0 | `LOAD R0,0x10` | `1010` |
| 1 | `LOAD R1,0x11` | `1411` |
| 2 | `SUB R2,R0,R1` | `4840` |
| 3 | `BZ same` (same $=6$) | `7006` |
| 4 | `MOVI R3,0` | `8C00` |
| 5 | `JMP end` (end $=7$) | `6007` |
| 6 | `same: MOVI R3,1` | `8C01` |
| 7 | `end: STORE R3,0x12` | `2C12` |
| 8 | `HALT` | `0000` |

*Case $(9,9)$:* $R2=0$, $Z=1$, `BZ` is taken to address 6, so $R3=1$ and the `JMP` is skipped: executed addresses $0,1,2,3,6,7,8$ (7 instructions), result $1$.

*Case $(9,4)$:* $R2=5$, $Z=0$, `BZ` falls through to address 4 ($R3=0$), `JMP` goes to 7: executed $0,1,2,3,4,5,7,8$ (8 instructions), result $0$.

The `JMP end` is essential: without it the "else" path would fall into the "then" instruction and overwrite $R3$ with $1$. Both traces are confirmed by the simulator.

## Unsolved Practice Set

1. Encode each of these SM-16 instructions into hexadecimal, showing the binary fields: `LOAD R1,0x2A`, `SUB R0,R3,R2`, `ADDI R2,-5`, `JMP 0x0F`. Then decode $\texttt{3C80}$ and $\texttt{88F0}$ and state the effect of each instruction.

2. Write an SM-16 program that computes $Y=3X+2$ using only addition (no multiplication), where $X$ is at address $\texttt{0x30}$ and $Y$ is stored at $\texttt{0x31}$. Give the program with addresses, its machine code, and a register/memory trace for $X=4$. State how many instructions are executed.

3. Write a program that computes the product $P=A\times B$ for non-negative integers by repeated addition ($A$ at $\texttt{0x40}$, $B$ at $\texttt{0x41}$, result at $\texttt{0x42}$), handling the case $B=0$ correctly. Explain the role of the Z flag, trace the program for $A=3$, $B=2$ and discuss how many instructions are executed as a function of $B$.

## One-Page Revision Sheet

### SM-16 summary

| Item | Detail |
|---|---|
| Word / memory | 16-bit words; 256 words; 8-bit addresses |
| Registers | R0 to R3 (16-bit), PC (8), IR (16), MAR (8), MDR (16), Z flag |
| Formats | Register: op(4) rd(2) rs(2) rt(2) 0(6). Memory/immediate: op(4) r(2) 00 field(8). Branch: op(4) 0000 addr(8) |
| Opcodes | 0 HALT, 1 LOAD, 2 STORE, 3 ADD, 4 SUB, 5 ADDI, 6 JMP, 7 BZ, 8 MOVI |
| Immediates | 8-bit two's complement ($-128$ to $127$); $-1=\texttt{FF}$ |
| Flag | Z set by ADD, SUB, ADDI; read by BZ |

### Machine cycle

1. Fetch: MAR $\leftarrow$ PC; MDR $\leftarrow$ M[MAR]; IR $\leftarrow$ MDR; PC $\leftarrow$ PC + 1.
2. Decode: opcode $=$ IR[15:12]; fields by format.
3. Execute: ALU op, address calculation, or branch (PC $\leftarrow$ target).
4. Memory access (load/store), then write-back to the register.

### Programming rules

| Task | Pattern |
|---|---|
| Add two memory values | load, load, add, store |
| Compare for equality | subtract; test Z with BZ |
| if/else | compare, BZ to "then", else code, JMP end, then code, end |
| Loop with counter | init; label; body; ADDI counter,-1; BZ exit; JMP label |
| Count executed instructions | sum over the dynamic trace (including HALT) |

### Assembler

- Pass 1: build the label table (label $\to$ address of next instruction).
- Pass 2: encode each instruction, replacing labels with addresses (forward references need pass 1 first).
- Complexity: $O(L)$ for $L$ lines.

### Common checks

1. PC already points to the next instruction while executing; branches overwrite it.
2. Z reflects the last ALU instruction only (MOVI, LOAD, STORE leave it unchanged).
3. ALU operations act on registers only; memory is touched only by LOAD and STORE.
4. Convert negative immediates to two's complement; keep hex and decimal addresses distinct.
5. Without HALT the machine keeps fetching words as instructions.
