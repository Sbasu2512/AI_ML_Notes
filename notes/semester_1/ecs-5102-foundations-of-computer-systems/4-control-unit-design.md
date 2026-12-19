# Control-Unit Design

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** The datapath is an orchestra that can play every note but never starts on its own. The **control unit** is the conductor: on every clock tick it raises exactly the right batons, so that one register opens its gate onto the bus, another one listens, and the ALU performs the right operation. There are two ways to build a conductor. Either wire the score into logic gates (**hardwired** control: fast but fixed), or write the score as a tiny program stored in a memory and read it out line by line (**microprogrammed** control: slightly slower but easy to edit).

**What the topic is about.** The **control unit** decides, in every clock step, which control signals of the datapath are 1. This topic shows what those signals are, derives them for a concrete machine, and builds the control unit in the two classical ways: hardwired logic and a microprogrammed control store, including the horizontal and vertical microinstruction formats.

**Why it matters.** The datapath of Topic 3 only moves and transforms values when told to. The control unit determines the number of cycles per instruction (CPI), the clock period, how easily an instruction set can be extended, and how complex a processor is to verify. RISC and CISC designs (Topic 6) differ in large part in how their control is built.

**The problem it addresses.** Given an instruction in the IR and the current step, produce, within one clock period, the right combination of control signals; and do so with logic that is fast, small and (ideally) easy to modify.

**The machine used throughout** is the single-bus processor of Topic 3 (registers $PC, MAR, MDR, IR, Y, Z, R_0\ldots$), extended with three instructions: `ADD Rd,Rs1,Rs2`, `LOAD Rd,(Rs1)` and `JMP offset`. All instructions are 4 bytes.

**Prerequisites.** Micro-operations and the single-bus datapath (Topic 3), Boolean algebra (AND, OR, decoders), finite-state machines and ROMs.

```mermaid
flowchart TD
    C["Control-unit design"]
    C --> S["Control signals<br/>what the datapath needs"]
    C --> H["Hardwired control<br/>step counter, decoders, AND-OR logic"]
    C --> M["Microprogrammed control<br/>control store, muPC, mapping ROM"]
    M --> F["Microinstruction formats<br/>horizontal and vertical"]
    S --> H
    S --> M
    H --> X["Comparison and hybrid designs"]
    M --> X
    F --> X
```

The topic map shows that both designs implement the same set of control signals; they differ in how the signals are produced, which leads to the comparison at the end.

## 2. Fundamental Concepts and Definitions

### 2.1 Control Signals and the Micro-operation Table

**Definition.** A **control signal** is a single binary line that the control unit drives into the datapath. A value moves or an operation happens only in a clock step in which the relevant signals are 1. The datapath has no initiative of its own.

**Intuition.** Each signal is a light switch on the conductor's panel: "let the PC speak", "let MAR listen", "make the ALU add". Executing an instruction means flipping the right switches, a few at a time, step by step.

**Purpose and significance.** Control signals are the interface between the control unit and the datapath. The whole job of the control unit is to produce them correctly, in the right step, for the right instruction.

**Detailed explanation and types.**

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

**Mathematical or technical formulation.** Formally, the control unit computes a function

$$\text{signals}=f(\text{step},\ \text{opcode},\ \text{flags}),$$

where step $\in\{T_1,\dots,T_6\}$ here, opcode $\in\{\text{ADD},\text{LOAD},\text{JMP}\}$ and flags are condition bits. With 17 signals, the output is a 17-bit vector. Hardwired and microprogrammed control are two implementations of this same function: the first as logic, the second as a look-up table. Example: $f(T_4,\text{LOAD})=\{\text{Rs1out},\text{MARin},\text{Read}\}$.

**The micro-operation sequences (what must be produced).**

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

**Short example.** In step $T_5$ of `ADD`, the signals `Rs2out Add Zin` are 1: register $R_{s2}$ drives the bus, the ALU adds it to $Y$, and the result is latched into $Z$.

**Visual representation.**

```mermaid
flowchart LR
    IR["IR opcode and fields"] --> CU["Control unit"]
    ST["Step T1 .. T6"] --> CU
    FL["Flags, interrupt request"] --> CU
    CU -->|"PCout, MARin, Add, Read ..."| DP["Datapath<br/>registers, ALU, bus"]
    DP -->|"flags"| FL
```

Three kinds of input (instruction, step, condition) go in; a vector of control signals comes out; the datapath may feed condition flags back.

**Practical relevance.** Every processor has a control signal table like this one; the size of the table (number of signals times steps times instructions) is a proxy for the complexity of the control unit.

### 2.2 Hardwired Control

**Definition.** In **hardwired control** the micro-operation table is turned into **combinational logic**: each control signal is a Boolean function of the step and the instruction.

**Intuition.** The score of the music is built into the stage lights: a fixed wiring decides which light comes on at which beat. It is very fast, but to change the music you must rewire the stage.

**Purpose and significance.** Hardwired control gives the shortest delay between the opcode and the control signals (a few gate delays), so it supports the fastest clocks. It is the traditional choice for RISC processors with simple instruction sets.

**Detailed explanation.**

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

**Types and classifications.** Hardwired control can be implemented as **random logic** (hand-optimised gates), as a **PLA** (programmable logic array: a regular AND plane and OR plane) or as a **state-table** machine with one flip-flop per state (one-hot). All implement the same equations.

**Mathematical or technical formulation (the control equations).** Rule: for each signal, list every (step, instruction) pair in which it appears in the table; AND each pair; OR the results. Steps $T_1$ to $T_3$ are common to all instructions, so **no instruction term** appears for them. Take `Yin`. It appears in $T_2$ (fetch), in $T_4$ of `ADD` (`Rs1out Yin`) and in $T_4$ of `JMP` (`PCout Yin`):

$$Y_{in} = T_2 + T_4\cdot ADD + T_4\cdot JMP = T_2 + T_4\cdot(ADD+JMP)$$

where $+$ is OR, $\cdot$ is AND, $T_k$ is true during step $k$ and $ADD$, $JMP$ are true when IR holds that opcode. Applying the same rule to every signal gives the full table (Section 4.1). The program in Section 5.1 derives it mechanically from the micro-operation table and prints exactly these equations.

**Short example.** `Rs2out` fires only in step $T_5$ of `ADD`: $Rs2_{out}=ADD\cdot T_5$.

**Visual representation.** Hardwired control as a finite-state machine whose state is the step $T_k$:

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

**Practical relevance.** Hardwired controllers are used in RISC cores (MIPS, early ARM, RISC-V implementations) and in the simple, frequently used instructions of modern CPUs.

### 2.3 Microprogrammed Control

**Definition.** In **microprogrammed control** the micro-operation table is stored in a memory. Each row (the set of signals for one step) is a **microinstruction**; the sequence for one machine instruction is a **microroutine**; the memory is the **control store** (a ROM). A **microprogram counter** ($\mu PC$) holds the address of the next microinstruction.

**Intuition.** Instead of wiring the music into the stage, write it on a scroll (the control store) and have an assistant (the $\mu PC$) read it out line by line. To change the show, change the scroll. The whole scheme is "a computer inside the computer".

**Purpose and significance.** Microprogramming makes the control design systematic (it is a programming task), makes complex instructions easy to implement (just more microinstructions), and allows fixes and new instructions to be added by changing the contents of the store.

**Detailed explanation.**

| Term | Meaning |
|---|---|
| Microinstruction | one word of the control store; its bits are (or encode) control signals |
| Microroutine | the microinstructions that implement one machine instruction (the fetch routine is shared) |
| Control store | ROM (or writable RAM) holding all microinstructions |
| $\mu PC$ | address register of the control store |
| Microinstruction register ($\mu IR$) | latches the word being executed so its bits stay stable for the step |
| Mapping ROM | converts the opcode in IR into the start address of its microroutine |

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

**Types and classifications.** By whether the store is read-only or writable: **ROM** (fixed, cheap, fast) and **writable control store** (microcode can be patched or replaced, allowing emulation of other machines). By format: horizontal or vertical (Section 2.4). By sequencing: fixed increment (as here) or explicit next-address fields.

**Mathematical or technical formulation.** The control store is a table $\text{CS}[\mu PC]\to\text{signals}$ and the sequencing is

$$\mu PC_{\text{next}}=\begin{cases}\text{MAP}[\text{opcode}]&\text{if IRin}\\0&\text{if End}\\\mu PC+1&\text{otherwise.}\end{cases}$$

Example: after address 2 (which asserts `IRin`) with opcode `LOAD`, $\mu PC_{\text{next}}=\text{MAP}[\text{LOAD}]=20$.

**The control store for our machine.** Fetch occupies addresses 0 to 2; microroutines start at 10 (`ADD`), 20 (`LOAD`) and 30 (`JMP`). **Horizontal** bits are in the order `PCout PCin MARin MDRout IRin Yin Zin Zout Read WMFC Select4 Add Rs1out Rs2out Rdin Offsetout End`.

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

Mapping ROM: `ADD` $\to$ 10, `LOAD` $\to$ 20, `JMP` $\to$ 30. The 12 words are exactly the 12 distinct rows of the table in Section 2.1 (Section 5.1 prints the same words).

**Short example.** To run `JMP`, the $\mu PC$ visits $0,1,2,30,31,32$ and then returns to 0.

**Visual representation.**

```mermaid
flowchart LR
    F0["0: fetch 1"] --> F1["1: fetch 2"] --> F2["2: fetch 3<br/>IRin"]
    F2 -->|"ADD"| A["10, 11, 12"]
    F2 -->|"LOAD"| L["20, 21, 22"]
    F2 -->|"JMP"| J["30, 31, 32"]
    A -->|"End"| F0
    L -->|"End"| F0
    J -->|"End"| F0
```

The shared fetch routine (addresses 0 to 2) ends with a three-way dispatch; every microroutine ends with `End`, which returns to address 0.

**Practical relevance.** Microprogramming was the dominant technique for complex-instruction machines from the 1960s onward, and microcode is still used for the rarer, more complex instructions of today's x86 processors.

### 2.4 Horizontal and Vertical Microinstruction Formats

**Definition.** In a **horizontal** microinstruction there is one bit per control signal. In a **vertical** microinstruction, signals that are never asserted together (mutually exclusive) are grouped into a **field**; each field stores a binary code that a **decoder** expands into signals.

**Intuition.** Horizontal is a control panel with one switch per light: very flexible, very wide. Vertical is a panel with a few dials: each dial selects *one* light from a group, so the panel is narrow, but you cannot light two lights of the same dial at once, and the dial must be decoded.

**Purpose and significance.** The width of the control store is $\text{words}\times\text{width}$ bits; vertical encoding reduces the width (cost) at the price of decoder delay and lost parallelism.

**Detailed explanation.**

- **Horizontal:** a word has no decoding, so it is **wide and fast**, and any combination of signals (maximum parallelism) is possible. Width $=17$ bits here.
- **Vertical:** words are **narrow**, but the decoder adds delay and parallelism is limited to one signal per field.

**Types.** Pure horizontal, pure vertical, and **mixed** (some fields encoded, some bits left as direct signals), which is the usual compromise.

**Mathematical or technical formulation.** A field with $m$ mutually exclusive signals needs

$$\lceil\log_2(m+1)\rceil \text{ bits}$$

where the extra $+1$ is the code for "no signal in this field" (Section 4.2 derives it). Fields for our machine (a design choice that groups by function):

| Field | Codes | Bits |
|---|---|---|
| Source (gate-out) | 1 `PCout`, 2 `Zout`, 3 `MDRout`, 4 `Rs1out`, 5 `Rs2out`, 6 `Offsetout` (0 none) | $\lceil\log_2 7\rceil=3$ |
| Destination (load-in) | 1 `PCin`, 2 `MARin`, 3 `IRin`, 4 `Yin`, 5 `Rdin`, 6 `PCin+Yin` (0 none) | 3 |
| ALU | 1 `Add`+`Zin`, 2 `Select4`+`Add`+`Zin` (0 none) | 2 |
| Memory | 1 `Read`, 2 `WMFC` (0 none) | 2 |
| End | 1 `End` | 1 |

Vertical width $=3+3+2+2+1=11$ bits, against 17 horizontal: a $35\%$ saving per word. In this encoding `Zin` rides along with the ALU code (it always accompanies `Add` in our machine). Examples: word 0 is `001 010 10 01 0` (source `PCout`, destination `MARin`, ALU `Select4+Add+Zin`, memory `Read`), and word 1 is `010 110 00 10 0` (`Zout`, `PCin+Yin`, no ALU, `WMFC`).

**Cost of the compromise.** Because `PCin+Yin` had to be given its own code, a vertical format cannot assert arbitrary pairs of destinations; combinations that are not encoded would need an extra microinstruction (more steps).

**Short example.** Word 21 is the single signal `WMFC`: horizontal `00000000010000000`; vertical `000 000 00 10 0`.

**Visual representation.**

```mermaid
flowchart LR
    subgraph H["Horizontal word: 17 bits"]
        direction LR
        h1["PCout"] --- h2["PCin"] --- h3["MARin"] --- h4["..."] --- h5["Offsetout"] --- h6["End"]
    end
    subgraph V["Vertical word: 11 bits"]
        direction LR
        v1["src<br/>3"] --- v2["dst<br/>3"] --- v3["alu<br/>2"] --- v4["mem<br/>2"] --- v5["end<br/>1"]
    end
    V -->|"decoders expand fields to signals"| H
```

The vertical word is about a third narrower; its fields pass through decoders that regenerate the individual lines of the horizontal word.

**Practical relevance.** Real microprograms use mixed formats; the choice trades control-store size against speed and the ability to do several things in one step.

## 3. Detailed Theory and Working Mechanisms

### 3.1 Timing of one control step

In each clock step three things happen one after the other: the control signals become valid (after the step counter, decoders and logic, or after the control-store access), the datapath operation takes place (register output, bus, ALU), and the destination register latches the result at the clock edge. The step time must therefore cover the whole chain:

- Hardwired: $t_{step}\ge t_{dec}+t_{logic}+t_{dp}$, where $t_{dec}$ is the decoder delay, $t_{logic}$ the AND-OR delay and $t_{dp}$ the datapath delay (Topic 3).
- Microprogrammed: $t_{step}\ge t_{ROM}+t_{\mu IR}+t_{dp}$, where $t_{ROM}$ is the control-store access time and $t_{\mu IR}$ the setup of the microinstruction register.

An instruction needs (number of steps) $\times$ (step time). Both designs here use 6 steps, so the only difference in speed comes from the step time. The microprogrammed unit can hide part of the ROM access by *pipelining* it: the next microinstruction is read while the current one executes, at the cost of a more complex sequencer.

### 3.2 Handling external conditions

Control signals may also depend on condition flags or an interrupt request. In hardwired control the flag is simply another input to the AND-OR network: a conditional branch would load the PC only if the condition flag is true, e.g. $PC_{in}=T_2+BEQ\cdot Z_{flag}\cdot T_6+\dots$. In microprogrammed control a **conditional microbranch** (a next-address field plus a condition select) is needed, because the next microinstruction depends on the flag. Interrupts are checked at the end of the instruction, when `End` is asserted: if a request is pending and enabled, the next "instruction" is the interrupt sequence (Topic 3) instead of the next fetch.

### 3.3 Why the fetch steps carry no opcode term

During $T_1$ to $T_3$ the IR does not yet contain the new instruction (it is loaded at the end of $T_3$), so the instruction-decoder lines are meaningless. This is why the fetch equations have only $T_k$ terms, and why the dispatch in microprogrammed control happens only after the microinstruction that asserts `IRin`.

### 3.4 Hybrid and modern designs

Many modern processors use both. Simple, frequent instructions are decoded by hardwired logic (into one or a few internal micro-operations); rare and complex instructions are expanded by a **microcode ROM** into longer sequences. Some designs also add **nanoprogramming** (a second level of control store to share repeated microinstruction patterns) *(supplementary)*. Microcode held in writable storage can be patched by a firmware update.

### 3.5 Assumptions and limitations

- The sequences assume the single-bus datapath of Topic 3 and a memory that answers within the WMFC wait.
- The instruction set here is tiny; real instruction sets have hundreds of instructions, thousands of microinstructions and many conditions.
- Timing figures used in the examples are illustrative.
- The microprogrammed design assumes read-only sequencing without conditional branches, which is enough for these three instructions.

## 4. Mathematical Foundations and Derivations

### 4.1 Deriving the hardwired control equations

**Statement (procedure).** For each control signal $s$, let $P_s$ be the set of pairs $(T_k,i)$ such that $s$ is asserted in step $k$ of instruction $i$. Then

$$s=\sum_{k}T_k\cdot\Big(\sum_{i:(T_k,i)\in P_s}i\Big),$$

where, if a step contains $s$ for *every* instruction, the inner sum is dropped (it equals 1).

**Origin and intuition.** A control signal is 1 exactly when one of the cases in which it is needed occurs; each case is "this step AND this instruction", and the cases are OR-ed together. This is a sum-of-products form read directly off the table.

**Symbols.** $T_k$: step line; $i$: instruction line ($ADD$, $LOAD$, $JMP$); $+$ is OR, $\cdot$ is AND.

**Derivation of two equations.**

1. `Yin`: from the table, $Y_{in}$ occurs in $T_2$ for all instructions, in $T_4$ for $ADD$ and $JMP$. So $Y_{in}=T_2+T_4\cdot ADD+T_4\cdot JMP=T_2+T_4\cdot(ADD+JMP)$ by factoring out $T_4$.
2. `MDRout`: it occurs in $T_3$ for all instructions (fetch) and in $T_6$ for $LOAD$ only. So $MDR_{out}=T_3+LOAD\cdot T_6$.

**Full result.**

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

**Interpretation.** `Zin` and `Add` have identical equations in this small machine, so one wire can drive both. In a larger machine the generator also takes branch conditions. Every instruction added adds product terms to every signal it uses, which is why hardwired designs become irregular as the instruction set grows.

**Worked example.** At step $T_5$ with opcode `JMP` the lines $T_5=1$, $JMP=1$, $ADD=LOAD=0$ give $Zin=T_1+(ADD+JMP)T_5=0+(0+1)\cdot1=1$, $Add=1$, $Offsetout=JMP\cdot T_5=1$ and $Rs2out=ADD\cdot T_5=0$: the signals `Offsetout Add Zin` of the table.

### 4.2 Width of a vertical field

**Statement.** A field that must distinguish $m$ mutually exclusive signals plus the case "none" needs

$$w=\lceil\log_2(m+1)\rceil\ \text{bits}.$$

**Derivation.**

1. The field must hold one of $m+1$ different cases: signal $1,\dots,m$ or none.
2. A $w$-bit field has $2^w$ distinct codes, so we need $2^w\ge m+1$.
3. Taking logarithms, $w\ge\log_2(m+1)$, and since $w$ is an integer the smallest choice is $\lceil\log_2(m+1)\rceil$.

**Interpretation.** Forgetting the "none" case would give $\lceil\log_2m\rceil$, which is wrong whenever $m$ is a power of two (for $m=4$ it would give 2 bits, which cannot also encode "none"). For $m=6$: $\lceil\log_27\rceil=3$; for $m=2$: $\lceil\log_23\rceil=2$; for $m=1$: $1$.

**Which signals may share a field?** Only signals that are **never asserted together**. From the 12 words of the control store: `PCout` and `Zout` never co-occur (both drive the bus), nor do `MARin` and `Yin`, nor `Read` and `WMFC`, so each pair may share a field; but `Add` and `Zin` always co-occur, so they are combined, and `PCin` and `Yin` co-occur in word 1, so the destination field needs the combined code `PCin+Yin`.

**Worked example.** Our five fields have $m=6,6\text{ (counting the combined code)},2\text{ (ALU codes)},2,1$, and widths $3,3,2,2,1=11$ bits; the horizontal word has 17. The saving is $(17-11)/17=35.3\%$.

### 4.3 Size of the control store

**Statement.** If the machine has $N$ instructions, each needing on average $\bar\mu$ microinstructions, plus a fetch routine of $f$ microinstructions, then

$$\text{words}=f+N\bar\mu,\qquad a=\lceil\log_2\text{words}\rceil,\qquad \text{bits}=2^{a}\times\text{width}.$$

**Derivation.** The routines are stored back to back (or with gaps), so the number of words is the sum of the routine lengths. The $\mu PC$ needs $a$ bits to address them, and a ROM with $a$ address lines contains $2^a$ words of the given width, whether all are used or not.

**Worked example.** $N=64$, $\bar\mu=5$, $f=3$: words $=323$, $a=9$, $512$ words. With width 40: $20480$ bits ($2560$ bytes); with width 22: $11264$ bits ($1408$ bytes), a saving of $45\%$ (Section 5.2 computes both).

### 4.4 Instruction time and the hybrid average

**Statement.** For an instruction needing $s$ steps with step time $t_{step}$:

$$t_{\text{instr}}=s\cdot t_{step},\qquad \overline{t}=\sum_jp_j\,s_j\,t_{step,j}.$$

**Derivation.** Steps are executed one per clock; the average over a mix with fractions $p_j$ is the usual weighted mean, as for CPI (Topic 1).

**Worked example.** `ADD` takes $6\times8=48$ ns on the hardwired unit ($t_{dec}+t_{logic}+t_{dp}=1+2+5$ ns) and $6\times11=66$ ns on the microprogrammed unit ($t_{ROM}+t_{\mu IR}+t_{dp}=5+1+5$ ns), a ratio of $1.375$. For a hybrid design *(supplementary, illustrative assumptions)* with $90\%$ simple instructions (6 steps, hardwired, 8 ns) and $10\%$ complex ones (30 microinstructions at 11 ns): $\overline t=0.9\cdot48+0.1\cdot330=76.2$ ns, against $0.9\cdot66+0.1\cdot330=92.4$ ns when everything is microprogrammed, a speedup of $1.21$.

### 4.5 Sizes of the counter and decoder

**Statement.** A control unit with $S$ steps needs a step counter of $\lceil\log_2S\rceil$ bits and an $\lceil\log_2S\rceil$-to-$2^{\lceil\log_2S\rceil}$ decoder. An ISA with $O$ opcodes needs an opcode decoder with $\lceil\log_2O\rceil$ inputs.

**Derivation.** To label $S$ states one needs $2^w\ge S$ codes, i.e. $w=\lceil\log_2S\rceil$.

**Worked example.** $S=6$ steps: a 3-bit counter and a 3-to-8 decoder (two of the eight outputs unused), as in Section 2.2.


## 5. Executable Models (Python)

### 5.1 Both controllers agree

The first program implements both controllers and checks that they produce identical signals, step by step. `hardwired` is the AND-OR equation set of Section 4.1; `micro` follows the $\mu PC$ through the control store using the three sequencing rules; `derive` reads the equations off the micro-operation table mechanically.

**Pseudocode.**

```text
hardwired(T, op):  for each signal, evaluate its equation
micro(op):
    upc <- 0
    repeat:
        sig <- CS[upc]; emit sig
        if End in sig: stop                      (rule 3)
        upc <- MAP[op] if IRin in sig else upc+1 (rules 2, 1)
check: micro(op) = [hardwired(T, op) for T = 1..6]
derive(s): for each step k, list the ops whose step k contains s
```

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
    upc, out, path = 0, [], []
    while True:
        sig = set(CS[upc].split())
        out.append(sig)
        path.append(upc)
        if "End" in sig:                 # rule 3: uPC <- 0
            return out, path
        upc = MAP[op] if "IRin" in sig else upc + 1

def horizontal(sig):                     # 17-bit word
    return "".join("1" if s in sig else "0" for s in SIGS)

seq = {}
for op in MAP:
    m, path = micro(op)
    h = [hardwired(T, op) for T in range(1, 7)]
    seq[op] = m
    print(op, len(m), "steps; identical:", m == h,
          "| uPC path", path)

print("horizontal words (", len(SIGS), "bits ):")
for a, s in CS.items():
    print(f"{a:3d} {horizontal(set(s.split()))}  {s}")

def derive(sig):
    """Sum of products read off the micro-operation table."""
    terms = []
    for k in range(1, 7):
        ops = [o for o in MAP if sig in seq[o][k - 1]]
        if len(ops) == len(MAP):
            terms.append(f"T{k}")
        elif ops:
            terms.append(f"T{k}.({'+'.join(ops)})")
    return " + ".join(terms)

print("derived equations:")
for s in SIGS:
    print(f"  {s:9s} = {derive(s)}")
```

Output:

```text
ADD 6 steps; identical: True | uPC path [0, 1, 2, 10, 11, 12]
LOAD 6 steps; identical: True | uPC path [0, 1, 2, 20, 21, 22]
JMP 6 steps; identical: True | uPC path [0, 1, 2, 30, 31, 32]
horizontal words ( 17 bits ):
  0 10100010101100000  PCout MARin Read Select4 Add Zin
  1 01000101010000000  Zout PCin Yin WMFC
  2 00011000000000000  MDRout IRin
 10 00000100000010000  Rs1out Yin
 11 00000010000101000  Rs2out Add Zin
 12 00000001000000101  Zout Rdin End
 20 00100000100010000  Rs1out MARin Read
 21 00000000010000000  WMFC
 22 00010000000000101  MDRout Rdin End
 30 10000100000000000  PCout Yin
 31 00000010000100010  Offsetout Add Zin
 32 01000001000000001  Zout PCin End
derived equations:
  PCout     = T1 + T4.(JMP)
  PCin      = T2 + T6.(JMP)
  MARin     = T1 + T4.(LOAD)
  MDRout    = T3 + T6.(LOAD)
  IRin      = T3
  Yin       = T2 + T4.(ADD+JMP)
  Zin       = T1 + T5.(ADD+JMP)
  Zout      = T2 + T6.(ADD+JMP)
  Read      = T1 + T4.(LOAD)
  WMFC      = T2 + T5.(LOAD)
  Select4   = T1
  Add       = T1 + T5.(ADD+JMP)
  Rs1out    = T4.(ADD+LOAD)
  Rs2out    = T5.(ADD)
  Rdin      = T6.(ADD+LOAD)
  Offsetout = T5.(JMP)
  End       = T6
```

The sequencing rules handle the edge cases: `IRin` triggers the dispatch exactly once per instruction, and `End` resets to the fetch routine. The derived equations are identical to the table of Section 4.1 (for example `Yin = T2 + T4.(ADD+JMP)`). Complexity: simulating one instruction is $O(s)$ for $s$ steps; the control store needs $O(\text{words}\times\text{width})$ bits, while hardwired logic needs $O(\text{signals}\times\text{product terms})$ gates.

### 5.2 Vertical encoding and control-store size

```python
from math import ceil, log2

CS = {0: "PCout MARin Read Select4 Add Zin",
      1: "Zout PCin Yin WMFC", 2: "MDRout IRin",
      10: "Rs1out Yin", 11: "Rs2out Add Zin",
      12: "Zout Rdin End",
      20: "Rs1out MARin Read", 21: "WMFC",
      22: "MDRout Rdin End",
      30: "PCout Yin", 31: "Offsetout Add Zin",
      32: "Zout PCin End"}

SRC = ["PCout", "Zout", "MDRout", "Rs1out", "Rs2out", "Offsetout"]
DST = ["PCin", "MARin", "IRin", "Yin", "Rdin"]   # code 6 = PCin+Yin
ALU = ["Add", "Select4"]                          # Zin rides along
MEM = ["Read", "WMFC"]
WIDTH = (3, 3, 2, 2, 1)

def width(m):
    """Bits for a field of m mutually exclusive signals."""
    return ceil(log2(m + 1))

def encode(sig):
    s = set(sig.split())
    src = next((i + 1 for i, x in enumerate(SRC) if x in s), 0)
    if {"PCin", "Yin"} <= s:
        dst = 6
    else:
        dst = next((i + 1 for i, x in enumerate(DST) if x in s), 0)
    alu = 2 if "Select4" in s else (1 if "Add" in s else 0)
    mem = next((i + 1 for i, x in enumerate(MEM) if x in s), 0)
    return src, dst, alu, mem, int("End" in s)

def decode(f):
    src, dst, alu, mem, end = f
    s = set()
    if src: s.add(SRC[src - 1])
    if dst == 6: s |= {"PCin", "Yin"}
    elif dst: s.add(DST[dst - 1])
    if alu: s |= {"Add", "Zin"}
    if alu == 2: s.add("Select4")
    if mem: s.add(MEM[mem - 1])
    if end: s.add("End")
    return s

print("field widths for m = 1, 2, 6, 7:",
      [width(m) for m in (1, 2, 6, 7)], "-> m=6 gives", width(6))
ok = True
for a, sig in CS.items():
    f = encode(sig)
    word = " ".join(format(v, f"0{w}b") for v, w in zip(f, WIDTH))
    back = decode(f) == set(sig.split())
    ok &= back
    print(f"{a:3d} {word}  round-trip {back}")
print("all round trips ok:", ok)
h, v = len(CS) * 17, len(CS) * sum(WIDTH)
print("bits: horizontal", h, "vertical", v,
      "saving %.1f%%" % (100 * (h - v) / h))

def store(n_instr, avg, fetch, hw, vw):
    words = fetch + n_instr * avg
    size = 2 ** ceil(log2(words))
    return words, size, size * hw, size * vw

w, size, hb, vb = store(64, 5, 3, 40, 22)
print("words", w, "-> store", size, "words")
print("horizontal", hb, "bits =", hb // 8, "bytes")
print("vertical  ", vb, "bits =", vb // 8, "bytes")
print("saving %.0f%%" % (100 * (hb - vb) / hb))
```

Output:

```text
field widths for m = 1, 2, 6, 7: [1, 2, 3, 3] -> m=6 gives 3
  0 001 010 10 01 0  round-trip True
  1 010 110 00 10 0  round-trip True
  2 011 011 00 00 0  round-trip True
 10 100 100 00 00 0  round-trip True
 11 101 000 01 00 0  round-trip True
 12 010 101 00 00 1  round-trip True
 20 100 010 00 01 0  round-trip True
 21 000 000 00 10 0  round-trip True
 22 011 101 00 00 1  round-trip True
 30 001 100 00 00 0  round-trip True
 31 110 000 01 00 0  round-trip True
 32 010 001 00 00 1  round-trip True
all round trips ok: True
bits: horizontal 204 vertical 132 saving 35.3%
words 323 -> store 512 words
horizontal 20480 bits = 2560 bytes
vertical   11264 bits = 1408 bytes
saving 45%
```

The vertical words reproduce the examples of Section 2.4 (words 0 and 1). The round-trip test `decode(encode(w)) = w` passes for all 12 microinstructions, so the field design loses nothing for this microprogram. The last two lines reproduce $204\to132$ bits ($35.3\%$) and the $323$-word store of Section 4.3.

### 5.3 Timing of the two designs

```python
HW, MP = 8.0, 11.0            # ns per step (illustrative)
print("ADD: hardwired", 6 * HW, "ns, microprogrammed", 6 * MP,
      "ns, ratio", MP / HW)

# supplementary: hybrid, 90% simple instructions (6 steps) and
# 10% complex ones needing 30 microinstructions
simple, cplx, p = 6, 30, 0.9
all_micro = p * simple * MP + (1 - p) * cplx * MP
hybrid = p * simple * HW + (1 - p) * cplx * MP
print("average time: all microprogrammed %.1f ns" % all_micro)
print("average time: hybrid               %.1f ns" % hybrid)
print("hybrid speedup %.3f" % (all_micro / hybrid))
```

Output:

```text
ADD: hardwired 48.0 ns, microprogrammed 66.0 ns, ratio 1.375
average time: all microprogrammed 92.4 ns
average time: hybrid               76.2 ns
hybrid speedup 1.213
```

## 6. Worked Examples and Problem Solving

### Example 1: tracing `LOAD R4,(R5)` in both designs

**Problem.** The machine has $PC=104$, $R_5=200$, $R_4=0$, memory $M[104]=\text{LOAD R4,(R5)}$ and $M[200]=42$. Trace the execution of `LOAD R4,(R5)` and (a) list the control signals in each step, (b) show which hardwired product terms produce them, (c) show the $\mu PC$ sequence and the 17-bit microinstruction words, (d) give the final state and the number of steps.

**Given.** Equations of Section 4.1, control store and mapping ROM of Section 2.3; `LOAD` start address 20.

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

**(d) Result.** $R_4=42$, $PC=108$, 6 steps (CPI $=6$ for this instruction). The signals in (b) and (c) match exactly, as the program in Section 5.1 confirms (the path $0,1,2,20,21,22$ is printed there).

**Interpretation.** The two designs differ only in *how* the same 6 signal sets are produced: by gates firing on $T_k\cdot LOAD$, or by reading 6 words from the control store. Complexity per instruction: $O(1)$ steps each, since the number of steps is fixed.

### Example 2: deriving an equation from the table

**Problem.** Derive the equation of `Rdin` and of `Zout`, then evaluate both at $(T_6,\text{LOAD})$ and $(T_6,\text{JMP})$.

**Approach.** Apply Section 4.1: list the (step, instruction) pairs.

**Solution.** `Rdin` appears in $T_6$ of `ADD` (`Zout Rdin End`) and of `LOAD` (`MDRout Rdin End`), but not of `JMP` (`Zout PCin End`). So $Rd_{in}=T_6\cdot(ADD+LOAD)$. `Zout` appears in $T_2$ (fetch), and in $T_6$ of `ADD` and `JMP`: $Z_{out}=T_2+T_6\cdot(ADD+JMP)$.

*Evaluation.* At $(T_6,LOAD)$: $Rd_{in}=1\cdot(0+1)=1$ and $Z_{out}=0+1\cdot(0+0)=0$, so the loaded value $MDR$ (not $Z$) goes to $R_d$. At $(T_6,JMP)$: $Rd_{in}=1\cdot(0+0)=0$ and $Z_{out}=1\cdot(0+1)=1$, so $Z$ goes to the PC (via $PC_{in}=T_2+JMP\cdot T_6=1$) and no general register is written.

**Interpretation.** Opposite settings of the same step line, selected only by the opcode, give different behaviour: this is how one set of hardware executes different instructions.

### Example 3: vertical encoding and decoding

**Problem.** Encode microinstructions 12 and 22 in the 11-bit vertical format, and decode the word `100 100 00 00 0`.

**Given.** Field layout and codes of Section 2.4 (source 3, destination 3, ALU 2, memory 2, end 1).

**Solution.** Word 12 is `Zout Rdin End`: source `Zout`=2 (`010`), destination `Rdin`=5 (`101`), ALU none (`00`), memory none (`00`), end 1: `010 101 00 00 1`. Word 22 is `MDRout Rdin End`: source `MDRout`=3 (`011`), destination `Rdin` (`101`): `011 101 00 00 1`. Decode `100 100 00 00 0`: source code 4 is `Rs1out`, destination code 4 is `Yin`, nothing else, end 0: `Rs1out Yin`, which is microinstruction 10. The program of Section 5.2 prints all three words.

**Interpretation.** Each code is meaningful only inside its field; the same bit pattern `100` means `Rs1out` in the source field and `Yin` in the destination field.

### Example 4: hardwired or microprogrammed, by time

**Problem.** Compare the execution time of `ADD` on the two designs, and the effect of a hybrid design on a mix with 10% complex instructions.

**Solution.** From Section 4.4: $48$ ns against $66$ ns for `ADD` (ratio $1.375$); for the illustrative mix the hybrid is $76.2$ ns against $92.4$ ns, a speedup of $1.21$ (Section 5.3 confirms the numbers).

**Interpretation.** The hybrid wins because the common instructions avoid the control-store delay while the rare, complex ones keep the flexibility of microcode.

## 7. Comparative Analysis

### 7.1 Hardwired versus microprogrammed control

| Aspect | Hardwired | Microprogrammed |
|---|---|---|
| Implementation | AND-OR logic, counters, decoders | Control store (ROM) with $\mu PC$ |
| Speed | Fast (only gate delays) | Slower (memory access per step) |
| Flexibility | Rigid; change means new logic | Flexible; change means new microcode |
| Design effort | High for large ISAs | Systematic; lower for complex ISAs |
| Debugging | Hard (irregular logic) | Easier (microprogram can be traced) |
| Complex instructions | Costly in gates | Easy (just more microinstructions) |
| Typical users | RISC processors | CISC processors (and many modern CPUs use both: hardwired for common simple instructions, microcode for rare complex ones) |

| Advantages (hardwired) | Limitations (hardwired) |
|---|---|
| Fastest control path (a few gate delays) | Design is ad hoc; hard to verify for large ISAs |
| Few extra storage elements | Any change to an instruction means redesigning logic |
| Natural for simple RISC-style ISAs | Complex instructions (e.g. string moves) are expensive in gates |
| Easy to reduce to a PLA or optimised logic | Wiring is irregular; hard to lay out; slow to debug |

| Advantages (microprogrammed) | Limitations (microprogrammed) |
|---|---|
| Regular, systematic design; the microprogram is just data | Extra delay: control-store access each step |
| Easy to change, fix bugs or add instructions (rewrite the ROM) | Control store costs area |
| Complex instructions are natural (many microinstructions) | Slower clock step than hardwired logic |
| Writable control store allows emulation and field updates | Overhead is wasted on very simple instructions |

### 7.2 Horizontal versus vertical microinstructions

| Aspect | Horizontal | Vertical |
|---|---|---|
| Encoding | one bit per signal | encoded fields plus decoders |
| Width | wide (17 bits here) | narrow (11 bits here) |
| Speed | fast (no decoding) | slower (decoder delay) |
| Parallelism | any combination of signals | one signal per field |
| Control-store size | larger | smaller (45% smaller in the Section 5.2 example of 512 words) |
| Flexibility to add signals | easy (add a bit) | may need re-encoding |

### 7.3 Pairs that are commonly confused

| A | B | Difference |
|---|---|---|
| $\mu PC$ | PC | $\mu PC$ addresses microinstructions in the control store; PC addresses machine instructions in memory |
| Microinstruction | Machine instruction | a set of signals for one step, versus an opcode with operands that needs a whole microroutine |
| Mapping ROM | Control store | the first converts an opcode to a start address (a few bits per entry); the second holds the signals |
| Microprogram | Program | the first is fixed firmware of the processor; the second is user software |
| Step counter | $\mu PC$ | the first counts ticks within an instruction; the second addresses the next word, which may jump |

## 8. Real-World Applications and Case Studies

- **RISC processors** (classic MIPS, early ARM, many RISC-V cores) use hardwired control because each instruction is simple and regular, so the control logic is small and fast.
- **CISC processors and microcode.** Microprogramming was introduced by Wilkes (1951) and made practical in the 1960s for machines such as the IBM System/360 family, where one instruction set was implemented over very different hardware. Modern x86 processors decode most instructions directly into internal micro-operations by hardwired logic, and fetch the rare, complex ones from a microcode ROM.
- **Microcode updates.** Processor vendors can ship microcode patches through firmware or operating-system updates to correct errata or to change behaviour (including mitigations for some security vulnerabilities), without changing the silicon. This is the flexibility advantage of Section 7.1 in action.
- **Writable control stores and emulation.** Some earlier machines let users load their own microcode to add instructions or to emulate another computer.
- **Implementation technologies.** Hardwired controllers are synthesised from hardware description languages into gates, PLAs or FPGAs; control stores are implemented as ROM or SRAM blocks.

**Case study: adding an instruction after release.** A processor family is released with a hardwired core. Two years later, customers need a new string-compare instruction. In a purely hardwired design this means new silicon (a new stepping). In a hybrid design the instruction is added as a microroutine in the writable part of the control store and delivered by a firmware update: the common instructions keep their fast path (8 ns steps in the example of Section 4.4), and only the new instruction pays the microprogrammed step time. **Benefits:** speed for common instructions plus flexibility for rare ones. **Limitations:** the added control-store and sequencing hardware, and the need to verify the microcode.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** In the hardwired equations, signals for the fetch steps $T_1$ to $T_3$ have **no opcode term**, because IR does not contain the new instruction yet. Writing $PC_{out}=ADD\cdot T_1+\dots$ is wrong: the decoder outputs are meaningless until $T_3$ completes.

> **Watch Out:** "Microprogrammed is always slower than hardwired" and "vertical is always better because it is smaller" are over-simplifications. Microprogramming costs one control-store access per step but wins on flexibility and cost for complex ISAs; vertical saves bits but adds decoder delay and restricts parallelism. State the trade-off, not a verdict.

> **Watch Out:** The $\mu PC$ is **not** the program counter. The PC addresses machine instructions in main memory; the $\mu PC$ addresses microinstructions in the control store. Likewise, a microinstruction (a set of signals for one step) is not a machine instruction (an opcode with operands).

> **Watch Out:** Forgetting the "none" code in a vertical field. A field of $m$ exclusive signals needs $\lceil\log_2(m+1)\rceil$ bits, not $\lceil\log_2m\rceil$: six source signals plus "no source" need 3 bits, but four signals plus "none" need 3 bits, not 2.

> **Watch Out:** Putting signals that co-occur into one vertical field. `PCin` and `Yin` are both asserted in the second fetch step, and `Add` always accompanies `Zin`. Such signals must be in different fields or get a combined code; if they share a field without one, the microinstruction cannot be expressed.

> **Watch Out:** Triggering the dispatch or the reset by the wrong signal. The mapping-ROM jump happens on the microinstruction with `IRin` (end of fetch), the return to address 0 on `End`. Dispatching one microinstruction earlier would use the opcode of the *previous* instruction.

> **Watch Out:** Counting the step total wrongly. Each instruction here takes 6 steps *including* the 3 fetch steps; a statement such as "ADD takes 3 steps" refers to its execute part only. CPI and instruction time use the total.

> **Watch Out:** Assuming equal equations mean one wire is always enough. `Zin` and `Add` have the same equation in this machine, but in a larger machine one of them (for example `Add` with `Zin` suppressed during a compare) may be needed alone; the equations must be derived afresh whenever the instruction set changes.

## 10. Exam-Oriented Solved Problems

### Q1 (Boolean equations and gate count)

*Derive $Y_{in}$, $Z_{in}$ and $Rs1_{out}$ for the machine, and count the 2-input gates for $Y_{in}$ if $T_k$ and the opcode lines are available.*

From the table in Section 2.1: $Y_{in}$ appears in $T_2$ (fetch), $T_4$ of `ADD`, $T_4$ of `JMP`, so $Y_{in}=T_2+T_4\cdot(ADD+JMP)$. $Z_{in}$ appears in $T_1$ (fetch), $T_5$ of `ADD` and $T_5$ of `JMP`: $Z_{in}=T_1+T_5\cdot(ADD+JMP)$. $Rs1_{out}$ appears in $T_4$ of `ADD` and `LOAD` only: $Rs1_{out}=T_4\cdot(ADD+LOAD)$.

Gates for $Y_{in}$: one OR for $(ADD+JMP)$, one AND with $T_4$, one OR with $T_2$: **3 gates**. (Sharing $(ADD+JMP)$ with $Z_{in}$ saves one more gate, since the same sum appears there; this is why optimised hardwired logic is hard to modify.) Note $Z_{in}$ and `Add` coincide, as stated in Section 4.1.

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

### Q4 (trace `JMP` in both designs)

*$PC=300$ when `JMP -16` (offset $-16$) is fetched. Give the signals, the $\mu PC$ path and the final PC.*

**Solution.** Hardwired: $T_1$ to $T_3$ as for every instruction; $T_4$: $PC_{out}=JMP\cdot T_4$ and $Y_{in}$; $T_5$: $Offset_{out}=JMP\cdot T_5$, $Add$, $Z_{in}$; $T_6$: $Z_{out}$, $PC_{in}=JMP\cdot T_6$, $End$. Microprogrammed: the $\mu PC$ path is $0,1,2,30,31,32$ (the program of Section 5.1 prints it) with horizontal words `10000100000000000`, `00000010000100010` and `01000001000000001` for the execute part. After the fetch $PC=300+4=304$, so the jump computes $304+(-16)=288$: final $PC=288$ (6 steps). No general register is written because $Rd_{in}=T_6(ADD+LOAD)=0$.

### Q5 (vertical word: encode and decode)

*Give the vertical word of microinstruction 31 and decode `010 001 00 00 1`.*

**Solution.** Microinstruction 31 is `Offsetout Add Zin`: source `Offsetout`=6 (`110`), destination none (`000`), ALU `Add+Zin`=1 (`01`), memory none (`00`), end 0: `110 000 01 00 0`. The word `010 001 00 00 1` has source 2 (`Zout`), destination 1 (`PCin`), no ALU, no memory, end 1: `Zout PCin End`, which is microinstruction 32, the last step of `JMP`.

### Q6 (which signals may share a field?)

*Using the control store of Section 2.3, decide whether (a) `Read` and `WMFC`, (b) `PCout` and `Zout`, (c) `PCin` and `Yin`, (d) `Add` and `Zin` can be placed in the same vertical field.*

**Solution.** A pair can share a field only if it is never asserted in the same microinstruction. (a) `Read` appears in words 0 and 20, `WMFC` in 1 and 21: never together, so yes (this is the memory field). (b) `PCout` is in words 0 and 30, `Zout` in 1, 12 and 32: never together (both drive the bus), so yes (source field). (c) Word 1 asserts both `PCin` and `Yin`: **no**; the design needs the combined code `PCin+Yin` (or a separate field). (d) `Add` and `Zin` appear together in words 0, 11 and 31: they are always together, so they are combined into one ALU code rather than separate fields.

### Q7 (step time and clock rate)

*Decoder 1 ns, AND-OR logic 2 ns, datapath 5 ns (hardwired); ROM 5 ns, $\mu IR$ 1 ns, datapath 5 ns (microprogrammed). Find the clock rates and the ROM access time needed to match the hardwired clock.*

**Solution.** Hardwired: $t_{step}=1+2+5=8$ ns, $f=125$ MHz. Microprogrammed: $5+1+5=11$ ns, $f=90.9$ MHz. To reach $8$ ns the ROM must have $t_{ROM}\le8-1-5=2$ ns, i.e. be $3$ ns faster. (These are the step times used in Q3.)

### Q8 (hybrid average)

*A processor has 90% simple instructions (6 steps) and 10% complex ones (30 microinstructions); hardwired steps take 8 ns and microprogrammed steps 11 ns. Compare an all-microprogrammed design with a hybrid.*

**Solution.** All microprogrammed: $0.9\times66+0.1\times330=92.4$ ns. Hybrid: $0.9\times48+0.1\times330=76.2$ ns. Speedup $92.4/76.2=1.21$. The hybrid helps because the simple instructions dominate the mix.

### Q9 (mapping ROM and short answers)

(a) *A machine has 40 opcodes (6-bit field) and a control store of $2^{12}$ words. Size the mapping ROM.* It is addressed by the 6-bit opcode ($2^6=64$ entries) and each entry is a 12-bit start address: $64\times12=768$ bits. (b) *Why does hardwired control need a step counter, while microprogrammed does not?* The microprogrammed unit keeps its position in the $\mu PC$; the hardwired unit has no other record of which step is current. (c) *What does the `End` signal do in each design?* Hardwired: reset the step counter to $T_1$. Microprogrammed: load $\mu PC$ with 0. (d) *Why can a vertical field never assert two signals?* It stores one code, which selects one signal (or none).

### Q10 (design extension: a conditional branch)

*Add `BZ offset` ($PC\leftarrow PC+\text{offset}$ if the zero flag is set) with the same steps as `JMP`. Give the changed hardwired equations and describe the microprogram.* *(supplementary)*

**Solution.** The signals are those of `JMP` for $T_4$, $T_5$, and $T_6$ except that the PC is loaded only if the flag is set. Hardwired: $PC_{out}=T_1+(JMP+BZ)T_4$; $Y_{in}=T_2+(ADD+JMP+BZ)T_4$; $Offset_{out}=(JMP+BZ)T_5$; $Z_{in}=Add=T_1+(ADD+JMP+BZ)T_5$; $PC_{in}=T_2+(JMP+BZ\cdot Z_{flag})T_6$; $Z_{out}=T_2+(ADD+JMP+BZ)T_6$ (harmless when $PC_{in}=0$); $End=T_6$. Microprogrammed: the microroutine for `BZ` has the same three words, but the third needs a conditional microbranch: if the flag is 0, a variant of word 32 without `PCin` is used (so a next-address field with a flag test is needed, as noted in Section 2.3). The change is a few product terms in hardwired control, and one new microroutine plus sequencer support in microprogrammed control.

## 11. Independent Practice Questions

1. Extend the machine with `MOVE Rd,Rs1` ($R_d\leftarrow R_{s1}$, executed in one step after fetch). Write the new hardwired equations that change, add the new microroutine and mapping-ROM entry, and give the new horizontal word.

2. A control unit has 24 control signals: five groups of mutually exclusive signals of sizes 7, 5, 3, 3 and 2, plus 4 signals that may be asserted together with anything. Compute the vertical word width and the saving over a horizontal format, and discuss what parallelism may be lost.

3. A processor family must support a new complex instruction after release and must keep the same clock rate on its common instructions. Argue which control-unit design (or combination) is best, discussing speed, flexibility and verification cost.

4. Suppose `STORE Rs1,(Rs2)` is added with the execute steps $T_4$: `Rs2out MARin`; $T_5$: `Rs1out MDRin Write`; $T_6$: `WMFC End`. List the new signals, give the new or changed hardwired equations (including `MARin`, `WMFC` and `End`), the new microroutine with its horizontal words (add the new signals to the bit order), and state how the vertical fields of Section 2.4 would have to change.

5. Explain, with a diagram, how the mapping ROM and the next-address logic dispatch from the shared fetch routine to a microroutine and back. For an instruction set of 48 opcodes and a control store of 1024 words, size the mapping ROM, and discuss what happens if two opcodes share one microroutine, and what a conditional microbranch adds to the microinstruction format.

## 12. Quick Revision Sheet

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

| Rule | Legend |
|---|---|
| Signal equation $=\sum_kT_k\cdot(\text{instructions using it in step }k)$ | fetch steps carry no opcode term |
| $Y_{in}=T_2+T_4(ADD+JMP)$, $MDR_{out}=T_3+LOAD\cdot T_6$ | examples |
| Field width $\lceil\log_2(m+1)\rceil$ | $m$ exclusive signals, $+1$ for "none" |
| words $=f+N\bar\mu$, address bits $\lceil\log_2\text{words}\rceil$, size $=2^a\times$width | $f$ fetch words, $N$ instructions, $\bar\mu$ average microinstructions |
| Step time: hardwired $t_{dec}+t_{logic}+t_{dp}$; micro $t_{ROM}+t_{\mu IR}+t_{dp}$ | instruction time $=s\times t_{step}$ |
| Counter bits $\lceil\log_2S\rceil$ | $S$ steps |

### Sequencing

- Default $\mu PC\leftarrow\mu PC+1$; `IRin` $\Rightarrow$ load start address from mapping ROM; `End` $\Rightarrow$ $\mu PC\leftarrow0$ (hardwired: counter reset to $T_1$).
- Fetch (3 steps) is common; `ADD`, `LOAD`, `JMP` each take 3 more (6 in all).
- $\mu PC$ paths: ADD $0,1,2,10,11,12$; LOAD $0,1,2,20,21,22$; JMP $0,1,2,30,31,32$.

### Comparison

| | Hardwired | Microprogrammed |
|---|---|---|
| Speed | faster | slower (ROM access) |
| Flexibility | low | high |
| Complex ISA | costly | natural |
| Debug / modify | hard | easier |
| Typical | RISC | CISC (and hybrid) |

| | Horizontal | Vertical |
|---|---|---|
| Width | wide (17) | narrow (11) |
| Speed | fast | decoder delay |
| Parallelism | full | one per field |

### Exam decision rules

- "Trace control signals": write fetch $T_1$ to $T_3$, then the three exec steps, one signal set per step.
- "Which control unit": simple ISA and speed priority $\to$ hardwired; large or evolving ISA $\to$ microprogrammed; say it is a trade-off.
- "Which format": size and cost $\to$ vertical; speed and parallelism $\to$ horizontal.
- Common traps: no opcode term in fetch; $\mu PC\ne$ PC; field width needs the "none" code; co-occurring signals cannot share a field.

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Boolean algebra and decoders, finite-state machines, ROMs and PLAs, the single-bus datapath of Topic 3.

**Connections within the course.**

- Topic 1: instruction time $=$ steps $\times$ step time is the CPI and clock period of the performance equation.
- Topic 3: the micro-operation sequences and the control signals named there are exactly what this topic generates.
- Topic 5: pipelined processors use hardwired control per stage, because every stage must be ready in a clock cycle.
- Topic 6: RISC designs favour hardwired control (simple, uniform instructions); CISC designs rely on microcode for complex instructions.
- Topic 8: memory timing determines the WMFC wait, which stretches steps $T_2$ and $T_5$.

**Suggested resources.** Hamacher, Vranesic and Zaky, *Computer Organization and Embedded Systems* (hardwired and microprogrammed control, microinstruction formats); Stallings, *Computer Organization and Architecture* (control unit operation, microprogrammed control); Patterson and Hennessy, *Computer Organization and Design* (finite-state control and microprogramming appendix); Wilkes, M. V. (1951), "The Best Way to Design an Automatic Calculating Machine", as the historical origin of microprogramming. Established material: the equations, sequencing rules and format trade-offs; the timing figures, the hybrid mix and the conditional-branch extension (marked *supplementary*) are illustrations.
