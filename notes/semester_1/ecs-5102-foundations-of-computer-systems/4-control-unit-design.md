# Control-Unit Design

*ECS 5102 – Foundations of Computer Systems*

> **Intuition:** The datapath is an orchestra that can play every note but never starts on its own. The **control unit** is the conductor: on every clock tick it raises exactly the right batons, so that one register opens its gate onto the bus, another one listens, and the ALU performs the right operation. There are two ways to build a conductor. Either wire the score into logic gates (**hardwired** control: fast but fixed), or write the score as a tiny program stored in a memory and read it out line by line (**microprogrammed** control: slightly slower but easy to edit).

The machine used throughout is the single-bus processor of Topic 3 (registers $PC, MAR, MDR, IR, Y, Z, R_0\ldots$), extended with three instructions: `ADD Rd,Rs1,Rs2`, `LOAD Rd,(Rs1)` and `JMP offset`. All instructions are 4 bytes.

## 1. Control Signals and Their Role

A **control signal** is a single binary line that the control unit drives into the datapath. A value moves or an operation happens only in a clock step in which the relevant signals are 1. The datapath has no initiative of its own.

| Kind | Signals in our machine | Effect when 1 |
|---|---|---|
| Register gate-out | `PCout`, `Zout`, `MDRout`, `Rs1out`, `Rs2out`, `Offsetout` | puts that register (or IR offset field) on the bus |
| Register load-in | `PCin`, `MARin`, `IRin`, `Yin`, `Zin`, `Rdin` | the register latches the bus (or ALU output) at the clock edge |
| ALU function | `Add`, `Select4` | ALU adds; `Select4` chooses the constant 4 instead of $Y$ as one operand |
| Memory | `Read`, `WMFC` | start a memory read; wait for Memory Function Complete |
| Sequencing | `End` | the instruction is finished; start the next fetch |

`Rs1out`, `Rs2out` and `Rdin` are **generic**: the register number is taken from the IR fields, so one signal serves any of $R_0,\dots,R_{n-1}$.

**Rules the control unit must respect.**

1. At most one source may drive the single bus in a step (otherwise a bus conflict).
2. A register-in signal is asserted in the same step in which its value is on the bus, so the latch captures it.
3. Signals depend on exactly three things: the current **step**, the **instruction** (opcode in IR), and occasionally **external inputs** (condition flags, interrupt request).

### The micro-operation sequences (what must be produced)

| Step | Fetch (all instructions) | Signals |
|---|---|---|
| $T_1$ | $MAR\leftarrow PC;\ Z\leftarrow PC+4;$ start read | `PCout MARin Read Select4 Add Zin` |
| $T_2$ | $PC\leftarrow Z;\ Y\leftarrow Z;$ wait | `Zout PCin Yin WMFC` |
| $T_3$ | $IR\leftarrow MDR$ | `MDRout IRin` |

| Step | `ADD Rd,Rs1,Rs2` | `LOAD Rd,(Rs1)` | `JMP offset` |
|---|---|---|---|
| $T_4$ | `Rs1out Yin` | `Rs1out MARin Read` | `PCout Yin` |
| $T_5$ | `Rs2out Add Zin` | `WMFC` | `Offsetout Add Zin` |
| $T_6$ | `Zout Rdin End` | `MDRout Rdin End` | `Zout PCin End` |

(`JMP` computes $PC\leftarrow PC+\text{offset}$, where $PC$ has already been incremented in fetch.) Each instruction takes 6 steps, so the control unit must generate $17$ signals over $6$ steps for $3$ instructions. The two designs below are two ways to produce exactly this table.

## 2. Hardwired Control

### 2.1 Idea and structure

In **hardwired control** the table above is turned into **combinational logic**: each control signal is a Boolean function of the step and the instruction.

```mermaid
flowchart LR
  CLK["Clock"] --> SC["Step counter"]
  SC --> SD["Step decoder<br/>T1 ... T6"]
  IR["IR opcode"] --> ID["Instruction decoder<br/>ADD LOAD JMP"]
  FL["Flags, interrupts"] --> CG
  SD --> CG["Control-signal generator<br/>AND-OR logic"]
  ID --> CG
  CG --> DP["Control inputs<br/>of the datapath"]
  CG -->|End| SC
```

The **step counter** counts clock ticks within an instruction; a **step decoder** (3-to-8) turns the count into one-hot lines $T_1,\dots,T_6$. The **instruction decoder** turns the opcode into one-hot lines $ADD$, $LOAD$, $JMP$. The **control-signal generator** is an AND-OR network that combines them. The `End` signal resets the counter to $T_1$, so the next instruction begins with fetch.

### 2.2 Derivation of the control equations

Rule: for each signal, list every (step, instruction) pair in which it appears in the table; AND each pair; OR the results. Steps $T_1$ to $T_3$ are common to all instructions, so **no instruction term** appears for them.

Take `Yin`. It appears in $T_2$ (fetch), in $T_4$ of `ADD` (`Rs1out Yin`) and in $T_4$ of `JMP` (`PCout Yin`):

$$Y_{in} = T_2 + T_4\cdot ADD + T_4\cdot JMP = T_2 + T_4\cdot(ADD+JMP)$$

where $+$ is OR, $\cdot$ is AND, $T_k$ is true during step $k$ and $ADD$, $JMP$ are true when IR holds that opcode. Applying the same rule to every signal:

| Signal | Boolean equation |
|---|---|
| `PCout` | $T_1 + JMP\cdot T_4$ |
| `PCin` | $T_2 + JMP\cdot T_6$ |
| `MARin`, `Read` | $T_1 + LOAD\cdot T_4$ |
| `MDRout` | $T_3 + LOAD\cdot T_6$ |
| `IRin` | $T_3$ |
| `Yin` | $T_2 + (ADD+JMP)\cdot T_4$ |
| `Zin`, `Add` | $T_1 + (ADD+JMP)\cdot T_5$ |
| `Zout` | $T_2 + (ADD+JMP)\cdot T_6$ |
| `WMFC` | $T_2 + LOAD\cdot T_5$ |
| `Select4` | $T_1$ |
| `Rs1out` | $(ADD+LOAD)\cdot T_4$ |
| `Rs2out` | $ADD\cdot T_5$ |
| `Offsetout` | $JMP\cdot T_5$ |
| `Rdin` | $(ADD+LOAD)\cdot T_6$ |
| `End` | $T_6\cdot(ADD+LOAD+JMP)$, i.e. $T_6$ here |

Interpretation: `Zin` and `Add` have identical equations in this small machine, so one wire can drive both. In a larger machine the generator also takes branch conditions: a conditional branch would load the PC only if the condition flag is true, e.g. $PC_{in} = T_2 + BEQ\cdot Z_{flag}\cdot T_6 + \dots$.

### 2.3 Hardwired control as a state machine

The step counter makes the control unit a **finite-state machine** whose state is $T_k$ and whose next state depends on the opcode only after $T_3$.

```mermaid
flowchart LR
  T1["T1"] --> T2["T2"] --> T3["T3"]
  T3 -->|ADD| A4["T4"] --> A5["T5"] --> A6["T6"]
  T3 -->|LOAD| L4["T4"] --> L5["T5"] --> L6["T6"]
  T3 -->|JMP| J4["T4"] --> J5["T5"] --> J6["T6"]
  A6 -->|End| T1
  L6 -->|End| T1
  J6 -->|End| T1
```

In the equations the three branches share the same counter; the opcode lines select which product terms fire. This is a Moore-style machine: the outputs (control signals) depend on the state (and on IR), not on the datapath data, except for flags.

### 2.4 Properties

- **Speed:** the clock step must exceed the delay of the counter/decoder, the AND-OR network and the datapath: $t_{step}\ge t_{dec}+t_{logic}+t_{dp}$.
- **Cost grows with irregularity:** every new instruction adds product terms to many signals.

| Advantages | Limitations |
|---|---|
| Fastest control path (a few gate delays) | Design is ad hoc; hard to verify for large ISAs |
| Few extra storage elements | Any change to an instruction means redesigning logic |
| Natural for simple RISC-style ISAs | Complex instructions (e.g. string moves) are expensive in gates |
| Easy to reduce to a PLA or optimised logic | Wiring is irregular; hard to lay out; slow to debug |

## 3. Microprogrammed Control

### 3.1 Idea and vocabulary

Instead of gates, store the table in a memory. Each row (the set of signals for one step) is a **microinstruction**; the sequence for one machine instruction is a **microroutine**; the memory is the **control store** (a ROM). A **microprogram counter** ($\mu PC$) holds the address of the next microinstruction. The whole scheme is "a computer inside the computer".

| Term | Meaning |
|---|---|
| Microinstruction | one word of the control store; its bits are (or encode) control signals |
| Microroutine | the microinstructions that implement one machine instruction (the fetch routine is shared) |
| Control store | ROM (or writable RAM) holding all microinstructions |
| $\mu PC$ | address register of the control store |
| Microinstruction register ($\mu IR$) | latches the word being executed so its bits stay stable for the step |
| Mapping ROM | converts the opcode in IR into the start address of its microroutine |

### 3.2 Structure and sequencing

```mermaid
flowchart LR
  IR["IR opcode"] --> MAP["Mapping ROM<br/>opcode to start"]
  MAP --> SEL["Next-address<br/>select"]
  INC["muPC + 1"] --> SEL
  Z0["Address 0"] --> SEL
  SEL --> UPC["muPC"]
  UPC --> CS["Control store"]
  CS --> UIR["Microinstruction<br/>register"]
  UIR --> DP["Control signals<br/>to datapath"]
  UIR -->|End| SEL
  UIR -->|IRin| SEL
```

**Microprogram sequencing rules** (the "next address" logic):

1. Default: $\mu PC\leftarrow\mu PC+1$ (sequential microinstructions).
2. When the microinstruction asserts `IRin` (end of fetch), $\mu PC\leftarrow$ the mapping-ROM output: **dispatch** to the microroutine for the opcode just loaded.
3. When it asserts `End`, $\mu PC\leftarrow 0$: start the fetch of the next instruction.

(*Supplementary:* real machines add a **next-address field** and conditional-branch microinstructions that test flags, so a microroutine can loop, e.g. for multiply or string operations.)

### 3.3 The control store for our machine

Fetch occupies addresses 0 to 2; microroutines start at 10 (`ADD`), 20 (`LOAD`) and 30 (`JMP`). **Horizontal** bits are in the order `PCout PCin MARin MDRout IRin Yin Zin Zout Read WMFC Select4 Add Rs1out Rs2out Rdin Offsetout End`.

| Addr | Signals | Horizontal word (17 bits) |
|---|---|---|
| 0 | `PCout MARin Read Select4 Add Zin` | `10100010101100000` |
| 1 | `Zout PCin Yin WMFC` | `01000101010000000` |
| 2 | `MDRout IRin` | `00011000000000000` |
| 10 | `Rs1out Yin` | `00000100000010000` |
| 11 | `Rs2out Add Zin` | `00000010000101000` |
| 12 | `Zout Rdin End` | `00000001000000101` |
| 20 | `Rs1out MARin Read` | `00100000100010000` |
| 21 | `WMFC` | `00000000010000000` |
| 22 | `MDRout Rdin End` | `00010000000000101` |
| 30 | `PCout Yin` | `10000100000000000` |
| 31 | `Offsetout Add Zin` | `00000010000100010` |
| 32 | `Zout PCin End` | `01000001000000001` |

Mapping ROM: `ADD` $\to$ 10, `LOAD` $\to$ 20, `JMP` $\to$ 30. The 12 words are exactly the 12 distinct rows of the table in Section 1.

### 3.4 Microinstruction formats: horizontal versus vertical

- **Horizontal:** one bit per control signal. A word has no decoding, so it is **wide and fast**, and any combination of signals (maximum parallelism) is possible. Width $=17$ bits here.
- **Vertical:** signals that are never asserted together (mutually exclusive) are grouped into a **field**, and each field stores a binary code that a **decoder** expands. Words are **narrow**, but the decoder adds delay and parallelism is limited.

A field with $m$ mutually exclusive signals needs

$$\lceil\log_2(m+1)\rceil \text{ bits}$$

where the extra $+1$ is the code for "no signal in this field". Fields for our machine (a design choice that groups by function):

| Field | Codes | Bits |
|---|---|---|
| Source (gate-out) | 1 `PCout`, 2 `Zout`, 3 `MDRout`, 4 `Rs1out`, 5 `Rs2out`, 6 `Offsetout` (0 none) | $\lceil\log_2 7\rceil=3$ |
| Destination (load-in) | 1 `PCin`, 2 `MARin`, 3 `IRin`, 4 `Yin`, 5 `Rdin`, 6 `PCin+Yin` (0 none) | 3 |
| ALU | 1 `Add`+`Zin`, 2 `Select4`+`Add`+`Zin` (0 none) | 2 |
| Memory | 1 `Read`, 2 `WMFC` (0 none) | 2 |
| End | 1 `End` | 1 |

Vertical width $=3+3+2+2+1=11$ bits, against 17 horizontal: a $35\%$ saving per word. In this encoding `Zin` rides along with the ALU code (it always accompanies `Add` in our machine). Examples: word 0 is `001 010 10 01 0` (source `PCout`, destination `MARin`, ALU `Select4+Add+Zin`, memory `Read`), and word 1 is `010 110 00 10 0` (`Zout`, `PCin+Yin`, no ALU, `WMFC`).

**Cost of the compromise.** Because `PCin+Yin` had to be given its own code, a vertical format cannot assert arbitrary pairs of destinations; combinations that are not encoded would need an extra microinstruction (more steps).

### 3.5 Advantages and limitations

| Advantages | Limitations |
|---|---|
| Regular, systematic design; the microprogram is just data | Extra delay: control-store access each step |
| Easy to change, fix bugs or add instructions (rewrite the ROM) | Control store costs area |
| Complex instructions are natural (many microinstructions) | Slower clock step than hardwired logic |
| Writable control store allows emulation and field updates | Overhead is wasted on very simple instructions |

## 4. Comparison of Hardwired and Microprogrammed Control

| Aspect | Hardwired | Microprogrammed |
|---|---|---|
| Implementation | AND-OR logic, counters, decoders | Control store (ROM) with $\mu PC$ |
| Speed | Fast (only gate delays) | Slower (memory access per step) |
| Flexibility | Rigid; change means new logic | Flexible; change means new microcode |
| Design effort | High for large ISAs | Systematic; lower for complex ISAs |
| Debugging | Hard (irregular logic) | Easier (microprogram can be traced) |
| Complex instructions | Costly in gates | Easy (just more microinstructions) |
| Typical users | RISC processors | CISC processors (and many modern CPUs use both: hardwired for common simple instructions, microcode for rare complex ones) |

## 5. Executable Model: Both Controllers Agree

The program below implements both controllers and checks that they produce identical signals, step by step.

```python
SIGS = ("PCout PCin MARin MDRout IRin Yin Zin Zout Read WMFC "
        "Select4 Add Rs1out Rs2out Rdin Offsetout End").split()

def hardwired(T, op):
    t = lambda k: T == k            # step decoder line T_k
    A, L, J = op == "ADD", op == "LOAD", op == "JMP"
    f = {"PCout": t(1) or (t(4) and J),
         "PCin": t(2) or (t(6) and J),
         "MARin": t(1) or (t(4) and L),
         "MDRout": t(3) or (t(6) and L),
         "IRin": t(3),
         "Yin": t(2) or (t(4) and (A or J)),
         "Zin": t(1) or (t(5) and (A or J)),
         "Zout": t(2) or (t(6) and (A or J)),
         "Read": t(1) or (t(4) and L),
         "WMFC": t(2) or (t(5) and L),
         "Select4": t(1),
         "Add": t(1) or (t(5) and (A or J)),
         "Rs1out": t(4) and (A or L),
         "Rs2out": t(5) and A,
         "Rdin": t(6) and (A or L),
         "Offsetout": t(5) and J,
         "End": t(6)}
    return {s for s in SIGS if f[s]}

CS = {0: "PCout MARin Read Select4 Add Zin",
      1: "Zout PCin Yin WMFC", 2: "MDRout IRin",
      10: "Rs1out Yin", 11: "Rs2out Add Zin",
      12: "Zout Rdin End",
      20: "Rs1out MARin Read", 21: "WMFC",
      22: "MDRout Rdin End",
      30: "PCout Yin", 31: "Offsetout Add Zin",
      32: "Zout PCin End"}
MAP = {"ADD": 10, "LOAD": 20, "JMP": 30}

def micro(op):
    upc, out = 0, []
    while True:
        sig = set(CS[upc].split())
        out.append(sig)
        if "End" in sig:                 # rule 3: uPC <- 0
            return out
        upc = MAP[op] if "IRin" in sig else upc + 1

def horizontal(sig):                     # 17-bit word
    return "".join("1" if s in sig else "0" for s in SIGS)

for op in MAP:
    m = micro(op)
    h = [hardwired(T, op) for T in range(1, 7)]
    print(op, len(m), "steps; identical:", m == h)
print(horizontal(set(CS[0].split())))
```

Sample output:

```text
ADD 6 steps; identical: True
LOAD 6 steps; identical: True
JMP 6 steps; identical: True
10100010101100000
```

The edge cases are handled by the sequencing rules: `IRin` triggers dispatch exactly once per instruction, and `End` resets to the fetch routine. Complexity: simulating one instruction is $O(s)$ for $s$ steps; the control store needs $O(\text{words}\times\text{width})$ bits, while hardwired logic needs $O(\text{signals}\times\text{product terms})$ gates.

## Worked Example

**Problem.** The machine has $PC=104$, $R_5=200$, $R_4=0$, memory $M[104]=\text{LOAD R4,(R5)}$ and $M[200]=42$. Trace the execution of `LOAD R4,(R5)` and (a) list the control signals in each step, (b) show which hardwired product terms produce them, (c) show the $\mu PC$ sequence and the 17-bit microinstruction words, (d) give the final state and the number of steps.

**Given.** Equations of Section 2.2, control store and mapping ROM of Section 3.3; `LOAD` start address 20.

**Approach.** The hardwired unit selects the active step line $T_k$ and the opcode line $LOAD$ and lets the AND-OR network fire. The microprogrammed unit follows $\mu PC$ through the control store. Both must give the same signals.

**(a), (b) Hardwired trace** (the opcode line $LOAD$ is 1 only after $T_3$ loads IR; before that no instruction term is used).

| Step | Active line | Terms that fire | Signals |
|---|---|---|---|
| $T_1$ | $T_1$ | $PC_{out}=T_1$, $MAR_{in}=T_1$, $Read=T_1$, $Select4=T_1$, $Add=T_1$, $Z_{in}=T_1$ | `PCout MARin Read Select4 Add Zin` |
| $T_2$ | $T_2$ | $Z_{out}=T_2$, $PC_{in}=T_2$, $Y_{in}=T_2$, $WMFC=T_2$ | `Zout PCin Yin WMFC` |
| $T_3$ | $T_3$ | $MDR_{out}=T_3$, $IR_{in}=T_3$ | `MDRout IRin` |
| $T_4$ | $T_4\cdot LOAD$ | $Rs1_{out}=(ADD+LOAD)T_4$, $MAR_{in}=LOAD\cdot T_4$, $Read=LOAD\cdot T_4$ | `Rs1out MARin Read` |
| $T_5$ | $T_5\cdot LOAD$ | $WMFC=LOAD\cdot T_5$ | `WMFC` |
| $T_6$ | $T_6\cdot LOAD$ | $MDR_{out}=LOAD\cdot T_6$, $Rd_{in}=(ADD+LOAD)T_6$, $End=T_6$ | `MDRout Rdin End` |

**(c) Microprogrammed trace.**

| Step | $\mu PC$ | Horizontal word | Next $\mu PC$ and reason |
|---|---|---|---|
| 1 | 0 | `10100010101100000` | 1 (increment) |
| 2 | 1 | `01000101010000000` | 2 (increment) |
| 3 | 2 | `00011000000000000` | 20 (`IRin` set: mapping ROM, opcode `LOAD`) |
| 4 | 20 | `00100000100010000` | 21 |
| 5 | 21 | `00000000010000000` | 22 |
| 6 | 22 | `00010000000000101` | 0 (`End` set: back to fetch) |

**Datapath effect, step by step.**

| Step | Register changes |
|---|---|
| 1 | $MAR=104$, $Z=104+4=108$, memory read begins |
| 2 | $PC=108$, $Y=108$; wait; $MDR=\text{LOAD R4,(R5)}$ |
| 3 | $IR=\text{LOAD R4,(R5)}$; decoder asserts $LOAD$, fields give $Rs1=R_5$, $Rd=R_4$ |
| 4 | $R_5=200$ on the bus; $MAR=200$; read begins |
| 5 | wait; $MDR=M[200]=42$ |
| 6 | $MDR=42$ on the bus; $R_4=42$; `End` |

**(d) Result.** $R_4=42$, $PC=108$, 6 steps (CPI $=6$ for this instruction). The signals in (b) and (c) match exactly, as the program in Section 5 confirms.

**Interpretation.** The two designs differ only in *how* the same 6 signal sets are produced: by gates firing on $T_k\cdot LOAD$, or by reading 6 words from the control store. Complexity per instruction: $O(1)$ steps each, since the number of steps is fixed.

## Common Mistakes

> **Watch Out:** In the hardwired equations, signals for the fetch steps $T_1$ to $T_3$ have **no opcode term**, because IR does not contain the new instruction yet. Writing $PC_{out}=ADD\cdot T_1+\dots$ is wrong: the decoder outputs are meaningless until $T_3$ completes.

> **Watch Out:** "Microprogrammed is always slower than hardwired" and "vertical is always better because it is smaller" are over-simplifications. Microprogramming costs one control-store access per step but wins on flexibility and cost for complex ISAs; vertical saves bits but adds decoder delay and restricts parallelism. State the trade-off, not a verdict.

> **Watch Out:** The $\mu PC$ is **not** the program counter. The PC addresses machine instructions in main memory; the $\mu PC$ addresses microinstructions in the control store. Likewise, a microinstruction (a set of signals for one step) is not a machine instruction (an opcode with operands).

## Solved Practice Questions

### Q1 (Boolean equations and gate count)

*Derive $Y_{in}$, $Z_{in}$ and $Rs1_{out}$ for the machine, and count the 2-input gates for $Y_{in}$ if $T_k$ and the opcode lines are available.*

From the table in Section 1: $Y_{in}$ appears in $T_2$ (fetch), $T_4$ of `ADD`, $T_4$ of `JMP`, so $Y_{in}=T_2+T_4\cdot(ADD+JMP)$. $Z_{in}$ appears in $T_1$ (fetch), $T_5$ of `ADD` and $T_5$ of `JMP`: $Z_{in}=T_1+T_5\cdot(ADD+JMP)$. $Rs1_{out}$ appears in $T_4$ of `ADD` and `LOAD` only: $Rs1_{out}=T_4\cdot(ADD+LOAD)$.

Gates for $Y_{in}$: one OR for $(ADD+JMP)$, one AND with $T_4$, one OR with $T_2$: **3 gates**. (Sharing $(ADD+JMP)$ with $Z_{in}$ saves one more gate, since the same sum appears there; this is why optimised hardwired logic is hard to modify.) Note $Z_{in}$ and `Add` coincide, as stated in Section 2.2.

### Q2 (control-store size and encoding)

*A processor has 64 machine instructions, each needing on average 5 microinstructions, plus a 3-word fetch routine. It has 40 control signals; a vertical encoding needs 22 bits. Find the control-store size for horizontal and vertical formats.*

Words $=3+64\times5=323$. The address width is $\lceil\log_2 323\rceil=9$ bits, so the store holds $2^9=512$ words (the extra 189 are spare).

- Horizontal: $512\times40=20480$ bits $=2560$ bytes.
- Vertical: $512\times22=11264$ bits $=1408$ bytes.

Saving $=(20480-11264)/20480=45\%$. The price is the decoders and lost flexibility.

### Q3 (timing, and an MCQ)

*(a) Hardwired step time is 8 ns; the microprogrammed unit needs 11 ns (extra 3 ns for control-store access). Compare the time of `ADD` (6 steps). (b) MCQ: which signal in the microprogram is used by the sequencer to trigger a dispatch through the mapping ROM? (i) `End`, (ii) `IRin`, (iii) `Read`, (iv) `WMFC`.*

(a) Hardwired: $6\times8=48$ ns. Microprogrammed: $6\times11=66$ ns. The microprogrammed unit is $66/48=1.375$ times slower, i.e. $37.5\%$ more time per instruction. Since both take 6 steps, the entire difference comes from the clock step.

(b) **(ii) `IRin`.** `IRin` occurs only in the last fetch microinstruction (address 2), when the opcode has just been loaded; the sequencer then loads $\mu PC$ from the mapping ROM. `End` instead resets $\mu PC$ to 0 (iii and iv are memory control signals).

## Unsolved Practice Set

1. Extend the machine with `MOVE Rd,Rs1` ($R_d\leftarrow R_{s1}$, executed in one step after fetch). Write the new hardwired equations that change, add the new microroutine and mapping-ROM entry, and give the new horizontal word.

2. A control unit has 24 control signals: five groups of mutually exclusive signals of sizes 7, 5, 3, 3 and 2, plus 4 signals that may be asserted together with anything. Compute the vertical word width and the saving over a horizontal format, and discuss what parallelism may be lost.

3. A processor family must support a new complex instruction after release and must keep the same clock rate on its common instructions. Argue which control-unit design (or combination) is best, discussing speed, flexibility and verification cost.

## One-Page Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Control signal | binary line from the control unit that opens a gate, loads a register, selects an ALU function or sequences |
| Hardwired control | control signals generated by combinational logic driven by step counter, IR decoder and flags |
| Microprogrammed control | control signals read from a control store (ROM) addressed by a $\mu PC$ |
| Microinstruction / microroutine | set of signals for one step / sequence for one machine instruction |
| Mapping ROM | opcode $\to$ start address of microroutine |
| Horizontal / vertical | one bit per signal (wide, parallel) / encoded fields plus decoders (narrow, slower) |

### Rules and formulas

- Signal equation: OR over the (step, instruction) pairs in which it occurs; fetch steps carry no opcode term.
- Example: $Y_{in}=T_2+T_4(ADD+JMP)$, $MDR_{out}=T_3+LOAD\cdot T_6$.
- Field width for $m$ exclusive signals: $\lceil\log_2(m+1)\rceil$.
- Control-store size: words $\times$ width; address bits $\lceil\log_2 \text{words}\rceil$.
- Step time: hardwired $t_{dec}+t_{logic}+t_{dp}$; microprogrammed $t_{ROM}+t_{\mu IR}+t_{dp}$.
- Instruction time $=$ steps $\times$ step time.

### Sequencing

- Default $\mu PC\leftarrow\mu PC+1$; `IRin` $\Rightarrow$ load start address from mapping ROM; `End` $\Rightarrow$ $\mu PC\leftarrow0$ (hardwired: counter reset to $T_1$).
- Fetch (3 steps) is common; `ADD`, `LOAD`, `JMP` each take 3 more (6 in all).

### Comparison

| | Hardwired | Microprogrammed |
|---|---|---|
| Speed | faster | slower (ROM access) |
| Flexibility | low | high |
| Complex ISA | costly | natural |
| Debug / modify | hard | easy |
| Typical | RISC | CISC (and hybrid) |

### Exam decision rules

- "Trace control signals": write fetch $T_1$ to $T_3$, then the three exec steps, one signal set per step.
- "Which control unit": simple ISA and speed priority $\to$ hardwired; large or evolving ISA $\to$ microprogrammed; say it is a trade-off.
- "Which format": size and cost $\to$ vertical; speed and parallelism $\to$ horizontal.
