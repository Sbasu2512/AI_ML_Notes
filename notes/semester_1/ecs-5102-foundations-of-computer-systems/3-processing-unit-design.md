# Processing-Unit Design

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** The processor is a small railway network. Registers are stations that hold values, the ALU is a workshop that transforms them, and buses are the tracks that carry values between stations. An instruction is carried out by opening a few gates, so that a value travels from one station along the track to another, one short hop (a **micro-operation**) per clock tick. Designing the processing unit means deciding which stations exist, how many tracks connect them, and which gates must open on each tick. Interrupts are the doorbell: when a device needs attention, the processor saves its place, answers, and comes back.

**What the topic is about.** The **processing unit** (CPU) is the part of the computer that fetches and executes instructions. This topic describes its building blocks (registers, ALU, multiplexers, buses), how an instruction is broken into register-level steps, how the number of buses changes the steps and the speed, and how the processor responds to interrupts from devices.

**Why it matters.** Topic 2 defined *what* each instruction does. This topic shows *how the hardware does it*, cycle by cycle. The cycle counts found here are the CPI of Topic 1, the control signals found here are what the control unit of Topic 4 must generate, and the idea of splitting work into steps leads directly to pipelining (Topic 5).

**The problem it addresses.** A processor must carry out arbitrary instructions using a limited set of components connected by a limited number of wires. Which values can move at the same time, which must wait for another step, and what happens when an external device suddenly needs attention are the design problems.

**Prerequisites.** The instruction cycle and register transfers (Topic 2), performance equation (Topic 1), basic digital logic (gates, multiplexers, flip-flops), two's complement arithmetic.

**Overview of components.**

```mermaid
flowchart TD
    P["Processing unit design"]
    P --> R["Registers<br/>PC, IR, MAR, MDR, GPRs, flags, Y, Z"]
    P --> D["Datapath<br/>ALU, register file, MUX, buses"]
    P --> I["Instruction execution<br/>cycle, micro-operations, RTL"]
    P --> B["Bus organisations<br/>single bus, multiple buses"]
    P --> T["Interrupts<br/>vector, priority, nesting, masking"]
    R --> D
    D --> B
    I --> B
    B -->|"cycles per instruction"| X["Performance<br/>IC x CPI x T"]
    T --> X
```

The diagram shows the dependency: registers and datapath components define what exists, the instruction cycle defines what must happen, the bus organisation decides how many steps that takes, and interrupts interleave other work. All of it feeds the performance equation.

## 2. Fundamental Concepts and Definitions

### 2.1 CPU Registers and Their Roles

**Definition.** A **register** is a small group of flip-flops inside the processor that stores one word and can be read or loaded in a single clock cycle.

**Intuition.** Registers are the processor's desk: a handful of items within arm's reach, far faster to use than fetching anything from the filing cabinet (memory).

**Purpose and significance.** Registers hold the address of the next instruction, the instruction itself, operands, and temporary results. Keeping values in registers avoids slow memory accesses, so register design strongly affects speed.

**Detailed explanation and types.**

| Register | Role |
|---|---|
| **Program counter (PC)** | address of the next instruction to fetch; incremented during fetch, overwritten by jumps and branches |
| **Instruction register (IR)** | holds the instruction being decoded and executed; its fields feed the control unit |
| **Memory address register (MAR)** | holds the address presented to memory |
| **Memory data register (MDR / MBR)** | holds data read from or about to be written to memory |
| **General-purpose registers** ($R_0,\dots,R_{n-1}$) | programmer-visible operands and temporary results (fast storage) |
| **Status / flag register** | condition bits set by the ALU: Zero (Z), Negative (N), Carry (C), Overflow (V); also interrupt-enable and mode bits; consulted by conditional branches |
| **Temporary registers** ($Y$, $Z$ in the single-bus design) | invisible to the programmer; hold the first ALU operand and the ALU result |
| **Stack pointer (SP)** | address of the top of the stack (calls, interrupts) |

They fall into three classes: **programmer-visible** (general-purpose, SP, flags), **control and addressing** (PC, IR, MAR, MDR) and **internal temporaries** (Y, Z). Note that the temporary register $Z$ and the zero flag Z are different things; the zero flag lives in the status register.

**Technical formulation.** A register loaded on a clock edge obeys $Q(t+1)=\text{in}\cdot D+(1-\text{in})\cdot Q(t)$, where in is the load-enable (the $R_{\text{in}}$ control signal) and $D$ is the bus value. It drives the bus only while the output-enable $R_{\text{out}}$ is asserted. Example: asserting $\text{PC}_{\text{in}}$ with $Z$ on the bus copies $Z$ into PC at the next clock edge.

**Short example.** After `LOAD R4,(R5)` with $R5=200$ and $M[200]=42$, the registers $\text{MAR}=200$, $\text{MDR}=42$ and $R4=42$ have all held the value at some point.

**Visual representation.**

```mermaid
flowchart TD
    REG["CPU registers"]
    REG --> V["Programmer-visible"]
    REG --> C["Control and addressing"]
    REG --> T["Internal temporaries"]
    V --> V1["R0 .. Rn-1"]
    V --> V2["SP"]
    V --> V3["Status flags Z N C V, IE"]
    C --> C1["PC"]
    C --> C2["IR"]
    C --> C3["MAR / MDR"]
    T --> T1["Y (ALU operand)"]
    T --> T2["Z (ALU result)"]
```

The tree classifies registers by who can see them; only the left branch can be named in a program.

**Practical relevance.** The number of general-purpose registers is a major ISA design choice (16 to 32 is typical); the flag register decides how comparisons and branches are done.

### 2.2 Datapath Components

**Definition.** The **datapath** is the set of hardware that stores and transforms data: registers, the ALU, multiplexers, buses and the gates that connect them. The **control unit** (Topic 4) decides which paths are active in each cycle.

**Intuition.** The datapath is the road network and factory; the control unit is the traffic controller.

**Purpose and significance.** All computation happens in the datapath. Its structure determines what can happen in one clock cycle and therefore the cycle count and clock period.

**Detailed explanation.**

| Component | Function |
|---|---|
| **ALU** | arithmetic (add, subtract), logic (and, or, not, xor), shifts, comparison; outputs the result and flag bits |
| **Register file** | array of general registers with read ports (select by register number) and a write port enabled by a control signal |
| **Multiplexers (MUX)** | choose one of several inputs, e.g. ALU input B is either a register or the constant 4 |
| **Buses** | shared sets of wires carrying a value from a selected source to one or more destinations |
| **Tri-state gates / gating signals** | $R_{\text{out}}$ lets a register drive the bus; $R_{\text{in}}$ makes a register latch the bus value on the clock edge (only one source may drive a bus per cycle) |
| **Internal data paths** | direct wires that bypass the bus, e.g. the ALU output going to the Z register |

Control signals such as $\text{PC}_{\text{out}}$, $\text{MAR}_{\text{in}}$, $\text{Add}$ and $\text{Read}$ are generated by the control unit (Topic 4).

**Types and classifications.** Datapath components are **combinational** (ALU, MUX, which have no memory and settle after a propagation delay) or **sequential** (registers, which change only on a clock edge). The distinction matters for timing (Section 4.3): a clock cycle must be long enough for a value to leave a register, pass through combinational logic and be captured by another register.

**Technical formulation.** An $n$-input multiplexer needs $\lceil\log_2n\rceil$ select bits. For example, a MUX that chooses ALU input B among a register, the constant 4 and the sign-extended offset has three inputs and so needs $\lceil\log_2 3\rceil=2$ select bits.

**Short example.** `Select4` in the fetch step makes a MUX pass the constant $4$ to the ALU instead of $Y$, so the ALU computes $\text{PC}+4$.

**Visual representation.**

```mermaid
flowchart LR
    RF["Register file<br/>2 read ports, 1 write port"] -->|"A"| ALU["ALU"]
    RF -->|"B"| MUX["MUX"]
    K["constant 4"] --> MUX
    MUX --> ALU
    ALU -->|"result"| RF
    ALU -->|"Z N C V"| FL["Status register"]
    CU["Control unit"] -.->|"select, op, write enable"| RF
    CU -.-> MUX
    CU -.-> ALU
```

Solid lines are data, dotted lines are control. The control unit chooses what goes into the ALU and where the result goes; the ALU also reports flags.

**Practical relevance.** The ALU and register file are the core of every processor from microcontrollers to server CPUs; the MUX-based selection of operands is repeated everywhere in pipelines (Topic 5).

### 2.3 Instruction Cycle and Control Flow

**Definition.** The **instruction cycle** is the repeated sequence fetch, decode, operand fetch, execute, write result (and, in modern designs, an interrupt check) by which each instruction is carried out. **Control flow** is the order in which instructions are executed, determined by the PC.

**Intuition.** The processor reads a line of the program, understands it, does it, files the result, glances at the doorbell, and moves on.

**Purpose and significance.** The uniform cycle lets one piece of hardware execute any instruction. The interrupt check at the end of each instruction gives the processor a safe place to respond to events.

**Detailed explanation.** The processor repeats the **instruction cycle**; modern designs add an interrupt check at the end of every instruction.

```mermaid
flowchart TD
    F["Fetch<br/>IR = M[PC], PC = PC + 1"] --> D["Decode<br/>identify opcode and operands"]
    D --> O["Operand fetch<br/>(registers / memory)"]
    O --> E["Execute<br/>ALU / address / branch"]
    E --> W["Write result<br/>(register or memory)"]
    W --> I{"Interrupt pending<br/>and enabled?"}
    I -- no --> F
    I -- yes --> S["Interrupt cycle:<br/>save PC and flags, load ISR address"]
    S --> F
```

**Control flow.** Normally $\text{PC}\leftarrow\text{PC}+\text{size}$ (sequential). A jump or taken branch overwrites PC with a new address; a call stores a return address; an interrupt forces PC to the interrupt service routine. All of these are register-transfer operations on PC.

**Types and classifications.** Control-flow changes are of four kinds: **sequential** (default), **branch or jump** (explicit, caused by the program), **call and return** (saves and restores a return address), and **interrupt or exception** (caused by an event, then resumed).

**Technical formulation.** For an instruction of $s$ bytes at address $a$: sequential $\text{PC}=a+s$; absolute jump $\text{PC}=\text{target}$; relative jump $\text{PC}=(a+s)+\text{offset}$ (the PC has already been incremented, Section 4.5). Example: a 4-byte `JMP +20` at address 100 sends control to $104+20=124$.

**Short example.** The program `ADD` at 100, `LOAD` at 104 executes with PC taking the values $100\to104\to108$.

**Practical relevance.** Branch behaviour is the main source of difficulty in pipelines (Topic 5), because the next address is not known until the branch executes.

### 2.4 Instructions, Micro-operations and Register-Transfer Notation

**Definition.** A **micro-operation** is an elementary register-level step: copy one register to another, combine registers in the ALU, or access memory. A machine instruction is realised as a **sequence of micro-operations**. **Register-transfer language (RTL)** is the notation used to describe them.

**Intuition.** An instruction is a recipe; micro-operations are its individual kitchen steps (chop, stir, pour), each simple enough to be done by opening a few gates in one tick.

**Purpose and significance.** Describing an instruction as micro-operations tells the hardware designer exactly which gates are needed and in which order, and it gives the number of cycles per instruction.

**Detailed explanation.** One micro-op normally takes one clock cycle (or less than one, when several independent transfers occur in the same cycle).

| Type | Example |
|---|---|
| Register transfer | $R_1\leftarrow R_2$ |
| Arithmetic | $R_3\leftarrow R_1+R_2$ |
| Logic / shift | $R_1\leftarrow R_1\wedge R_2$; shift left $R_1$ |
| Memory | $\text{MDR}\leftarrow M[\text{MAR}]$; $M[\text{MAR}]\leftarrow\text{MDR}$ |
| Control | $\text{PC}\leftarrow\text{target}$ if $Z=1$ |

**Register-transfer notation (RTL).**

- $A\leftarrow B$: copy the contents of $B$ into $A$ (value of $B$ unchanged).
- $[R]$ denotes the contents of register $R$ and $M[x]$ the memory word at address $x$.
- A condition may guard a transfer: $Z\!:\ \text{PC}\leftarrow\text{PC}+\text{offset}$.
- Transfers separated by commas happen in the same clock cycle (if they use different resources); transfers on successive lines happen in successive cycles (timing steps $T_1,T_2,\dots$).

**Sequencing.** The control unit activates the gating signals for step $T_1$, then $T_2$, and so on, using a step counter. Rule: in one cycle a single bus can carry one value, and every register that is told to latch the bus latches *that* value.

**Types and classifications.** Micro-ops are classified (table above) as transfer, arithmetic or logic, memory and control; the count per instruction depends on the bus organisation.

**Technical formulation.** If an instruction needs $s_f$ fetch steps and $s_e$ execute steps, it takes $s_f+s_e$ cycles (assuming the memory answers within the waiting step). For the single bus, $s_f=3$ and `ADD` has $s_e=3$, giving $6$ cycles.

**Short example.** `ADD R3,R1,R2` in RTL: $\text{IR}\leftarrow M[\text{PC}];\ \text{PC}\leftarrow\text{PC}+4;\ R_3\leftarrow R_1+R_2$.

**Visual representation.**

```mermaid
flowchart LR
    I["Instruction<br/>ADD R3,R1,R2"] --> M1["T1: MAR = PC, Z = PC + 4"]
    M1 --> M2["T2: PC = Z, wait for memory"]
    M2 --> M3["T3: IR = MDR"]
    M3 --> M4["T4: Y = R1"]
    M4 --> M5["T5: Z = Y + R2"]
    M5 --> M6["T6: R3 = Z"]
```

Each box is one clock cycle (one set of control signals). The first three are the fetch common to every instruction; the last three are specific to `ADD`.

**Practical relevance.** Micro-operations are what a microprogrammed control unit stores (Topic 4) and what a pipeline overlaps (Topic 5).

### 2.5 Bus Architectures

**Definition.** A **bus** is a shared set of wires over which values are transferred between components. A **single-bus** processor connects all registers and the ALU to one internal bus; a **multiple-bus** processor has two or more.

**Intuition.** One bus is a one-lane road: only one value can travel per tick, so everything queues. Three buses are a three-lane road: two operands can arrive and a result can leave in the same tick.

**Purpose and significance.** The bus organisation is the main lever for trading hardware cost against cycles per instruction.

**Detailed explanation.** See Section 3.1 (single bus) and 3.2 (multiple buses) for the micro-operation sequences. The central rule is that only one source may drive a bus in one cycle.

**Types and classifications.** Single-bus; two-bus; three-bus (with a register file having two read ports and one write port); and dedicated point-to-point paths as in pipelines.

**Technical formulation.** Execution time is $T_{\text{exec}}=\text{IC}\times\text{CPI}\times T$. Adding buses lowers CPI but may raise the clock period $T$; the net gain is $\text{CPI}_1 T_1/(\text{CPI}_3T_3)$ (Section 4.2).

**Short example.** With one bus, `ADD R3,R1,R2` needs three execute steps; with three buses it needs one.

**Visual representation.**

```mermaid
flowchart LR
    BUS(("Internal bus"))
    PC["PC"] <--> BUS
    MAR["MAR"] --> ADDR["Address lines to memory"]
    BUS --> MAR
    MDR["MDR"] <--> BUS
    MDR <--> DATA["Data lines"]
    BUS --> IR["IR"]
    RF["R0 .. Rn-1"] <--> BUS
    BUS --> Y["Y"]
    Y --> ALU["ALU"]
    BUS --> ALU
    C4["constant 4"] --> ALU
    ALU --> Z["Z"]
    Z --> BUS
```

All registers share one bus. Because only one value travels on it per cycle, an operation with two register operands needs the first operand parked in $Y$ in an earlier cycle, and the ALU result waits in $Z$ before it can go back on the bus.

**Practical relevance.** Small, low-cost cores use few buses; high-performance cores use many parallel paths.

### 2.6 Interrupts

**Definition.** An **interrupt** is a signal that asks the processor to suspend the current program and run a service routine (the **interrupt service routine, ISR**), after which the program resumes exactly where it stopped.

**Intuition.** It is a doorbell. Instead of walking to the door every minute to see whether someone is there (polling), you carry on working and answer only when it rings.

**Purpose and significance.** Interrupts let slow devices, timers and error conditions get attention promptly without the processor wasting time polling them. They are the basis of I/O (Topic 7) and of operating-system scheduling.

**Detailed explanation.** See Section 3.3 for the sequence of events, identification, priority, nesting and masking.

**Types and classifications.**

| Criterion | Kinds |
|---|---|
| Source | hardware (devices, timers), software (trap or system-call instruction), exceptions (illegal instruction, divide by zero, page fault) *(supplementary)* |
| Maskability | maskable (can be disabled with the enable bit or mask register), non-maskable (power failure, hardware fault) |
| Identification | vectored (device supplies an address or index), polled (CPU reads status registers to find the source) |
| Priority | fixed or programmable; higher priority may pre-empt (nest) a running ISR |

**Technical formulation.** If a device interrupts $r$ times per second, each costing ISR time $t_s$ plus entry/exit overhead $t_o$, the CPU fraction spent on it is $r\,(t_s+t_o)$. Variables: $r$ (events per second), $t_s$ and $t_o$ (seconds). It assumes interrupts are never lost or merged. Example: $1000/\text{s}\times55\ \mu\text{s}=5.5\%$.

**Short example.** A key press raises the keyboard interrupt; the CPU finishes its current instruction, saves PC and flags, runs the keyboard ISR, restores them and continues.

**Visual representation.**

```mermaid
flowchart TD
    A["Device asserts interrupt request (INTR)"] --> B["CPU completes the current instruction"]
    B --> C{"Interrupts enabled<br/>and priority high enough?"}
    C -- no --> D["Request stays pending, continue program"]
    C -- yes --> E["Acknowledge (INTA), device identifies itself<br/>(vector or status read)"]
    E --> F["Save context: PC and flags pushed on stack"]
    F --> G["Disable (or mask lower) interrupts,<br/>PC = address of service routine (ISR)"]
    G --> H["ISR runs: saves other registers it uses,<br/>services device, restores registers"]
    H --> I["Return from interrupt (RTI):<br/>pop flags and PC, re-enable interrupts"]
    I --> J["Resume interrupted program exactly where it stopped"]
```

The chart follows one interrupt from request to resumption. Two decisions matter: whether the request is allowed (enable bit and priority) and where to resume (the saved PC).

**Practical relevance.** Keyboards, timers, network cards, disks, and operating-system system calls all depend on this mechanism.

## 3. Detailed Theory and Working Mechanisms

### 3.1 Single-bus organisation

All registers, the ALU input A (via register $Y$) and the ALU output (via register $Z$) connect to one internal bus.

**Micro-operations of the fetch (all instructions):**

| Step | Micro-ops (control signals) | Register transfers |
|---|---|---|
| 1 | $\text{PC}_{\text{out}}$, $\text{MAR}_{\text{in}}$, Read, Select4, Add, $Z_{\text{in}}$ | $\text{MAR}\leftarrow\text{PC}$; start read; $Z\leftarrow\text{PC}+4$ |
| 2 | $Z_{\text{out}}$, $\text{PC}_{\text{in}}$, $Y_{\text{in}}$, WMFC | $\text{PC}\leftarrow Z$; wait for memory (Wait for Memory Function Complete) |
| 3 | $\text{MDR}_{\text{out}}$, $\text{IR}_{\text{in}}$ | $\text{IR}\leftarrow\text{MDR}$ |

(The ALU adds the constant $4$ to PC for a 4-byte instruction; reading memory overlaps with the increment, so the memory latency is hidden behind step 1 and step 2. Step 2 also copies the new PC into $Y$, which is why a relative jump later finds $\text{PC}+4$ already in $Y$.)

**Execution of `ADD R3,R1,R2` ($R_3\leftarrow R_1+R_2$):**

| Step | Micro-ops | Effect |
|---|---|---|
| 4 | $R1_{\text{out}}$, $Y_{\text{in}}$ | $Y\leftarrow R_1$ |
| 5 | $R2_{\text{out}}$, Add, $Z_{\text{in}}$ | $Z\leftarrow Y+R_2$ |
| 6 | $Z_{\text{out}}$, $R3_{\text{in}}$, End | $R_3\leftarrow Z$ |

**Execution of `LOAD R4,(R5)` ($R_4\leftarrow M[R_5]$):** steps 4 to 6: $R5_{\text{out}},\text{MAR}_{\text{in}},\text{Read}$; WMFC; $\text{MDR}_{\text{out}},R4_{\text{in}},\text{End}$.

**Execution of a relative jump `JMP offset`:** step 4: $\text{PC}_{\text{out}},Y_{\text{in}}$; step 5: $\text{Offset-field-of-IR}_{\text{out}}$, Add, $Z_{\text{in}}$; step 6: $Z_{\text{out}},\text{PC}_{\text{in}}$, End. (Since $Y$ already holds the incremented PC from the fetch, step 4 is redundant in this particular design, and an optimised control sequence could drop it for a 5-cycle jump *(supplementary)*.)

**Why the holding registers.** The ALU has two inputs but the bus supplies only one value per cycle. $Y$ holds the first operand while the second arrives over the bus; $Z$ holds the result because the ALU output cannot be put back on the same bus in the cycle in which the bus is busy supplying the operand.

### 3.2 Multiple-bus organisation

Adding buses (for instance three buses A, B and C, with the register file having two read ports and one write port) lets the ALU receive both operands and return its result in the same cycle: no $Y$ or $Z$ holding registers are needed.

| Step | Micro-ops |
|---|---|
| Fetch 1 | $\text{PC}_{\text{out}}$ (to B), pass-through, $\text{MAR}_{\text{in}}$, Read, $\text{IncPC}$ |
| Fetch 2 | WMFC |
| Fetch 3 | $\text{MDR}_{\text{out}}$ (to B), pass-through, $\text{IR}_{\text{in}}$ |
| `ADD R3,R1,R2` | **one step:** $R1_{\text{out}}$ (A), $R2_{\text{out}}$ (B), Add, $R3_{\text{in}}$ (C), End |

The fetch takes 3 cycles and `ADD` only 1 more: 4 cycles versus 6 for the single bus. A dedicated incrementer ($\text{IncPC}$) replaces the use of the ALU to compute $\text{PC}+4$.

```mermaid
flowchart LR
    RF["Register file<br/>(read ports A, B / write port C)"]
    RF -->|"bus A"| ALU["ALU"]
    RF -->|"bus B"| ALU
    ALU -->|"bus C"| RF
    PC["PC + incrementer"] -->|"bus B"| MAR["MAR"]
    MDR["MDR"] -->|"bus B"| IR["IR"]
    ALU -->|"flags"| ST["Status register"]
```

The diagram shows that two operands enter the ALU over buses A and B while the result returns over bus C, all in the same cycle.

### 3.3 Interrupt mechanism in detail

- **Recognition:** the CPU samples the interrupt line at the end of each instruction (never mid-instruction), if the **interrupt-enable** bit is set.
- **Context preservation:** the minimum state (PC, status flags) is saved by hardware; the ISR saves any additional registers it will overwrite, so the interrupted program sees no change.
- **Identifying the source:** **vectored** interrupts supply the ISR address (or an index into an interrupt vector table) directly; with a single interrupt line the CPU **polls** device status registers to find the requester.
- **Priority:** if several devices interrupt together, the highest priority is served first (priority encoder or daisy-chain arbitration); a request of higher priority than the one being served may **nest** (interrupt the running ISR), a lower-priority one waits.
- **Masking:** individual interrupts can be disabled through an interrupt-mask register (and all maskable interrupts through the enable bit), for example to protect a critical section or while a handler runs. **Non-maskable** interrupts (power failure, hardware fault) cannot be disabled.
- **Return:** `RTI` restores flags and PC from the stack and re-enables interrupts.

**Interrupt latency** is the delay from request to first ISR instruction: the remaining part of the current instruction plus the entry sequence (context save and vector fetch).

```mermaid
sequenceDiagram
    participant Dev as Device
    participant CPU
    participant Stack
    participant ISR
    Dev->>CPU: INTR request
    CPU->>CPU: finish current instruction
    CPU->>Dev: INTA acknowledge
    Dev->>CPU: vector or status
    CPU->>Stack: push PC and flags
    CPU->>ISR: PC = ISR address
    ISR->>Dev: service the device
    ISR->>CPU: RTI
    CPU->>Stack: pop flags and PC
    Note over CPU: program resumes
```

The sequence shows who talks to whom: the stack holds the saved context, and the final `RTI` is the mirror image of the entry.

### 3.4 Trade-offs between bus organisations

| | Single bus | Multiple buses |
|---|---|---|
| Hardware cost and wiring | low | higher (more buses, more gates, register-file ports) |
| Cycles per instruction | more (operands serialised through one bus) | fewer (parallel transfers) |
| Clock period | shorter bus, but extra holding registers add delay per step | more capacitive load per bus; longer paths can slow the clock |
| Bus contention | one transfer per cycle; conflicts avoided by design | must ensure two sources never drive the same bus |
| Typical use | small, low-cost processors | performance-oriented designs; pipelines use several parallel paths |

**Timing implications:** execution time $=\text{IC}\times\text{CPI}\times T$ (Topic 1). More buses lower CPI (fewer steps) but may raise $T$; the net effect must be computed (Section 4.2). The clock period must exceed the longest register-to-register delay (register output, bus, ALU, setup of the destination).

### 3.5 Assumptions, boundary conditions and limitations

- Memory is assumed to answer within the WMFC wait; slower memory adds wait cycles to every access (Topic 8).
- Instructions are 4 bytes and byte-addressed, so $\text{PC}+4$ is the next sequential address.
- Only one master drives a bus per cycle: if two $R_{\text{out}}$ signals are active together, the result is undefined and the hardware may be damaged.
- Interrupts are recognised only between instructions, so very long instructions increase latency.
- The sequences shown are for a textbook single-bus design; real processors overlap these steps in a pipeline.

## 4. Mathematical Foundations and Derivations

### 4.1 ALU status flags and the overflow rule

**Statement (definitions).** After an $n$-bit ALU operation with result $r$:

$$N=r_{n-1}\ (\text{the sign bit}),\qquad C=c_n,\qquad V=c_{n-1}\oplus c_n,$$

and $Z=1$ if $r=0$ (every bit of the result is zero) and $Z=0$ otherwise. Here $c_{n-1}$ is the carry *into* the most significant bit and $c_n=C$ the carry *out* of it. Subtraction is performed as $a+\bar b+1$, and with this convention $C=1$ means *no borrow*.

**Theorem.** For two's complement addition, signed overflow occurs if and only if $V=c_{n-1}\oplus c_n=1$.

**Origin and intuition.** The sign bit of the sum is wrong exactly when the true result does not fit in $n$ bits. Looking at the carries around the top bit detects this without comparing signs of operands and result.

**Assumptions.** Operands are $n$-bit two's complement numbers; the result is truncated to $n$ bits.

**Proof.** Let $a_s,b_s$ be the sign bits and $c=c_{n-1}$ the carry into the sign position. The carry out is $c_n=\text{majority}(a_s,b_s,c)$.

1. *$a_s\neq b_s$* (one positive, one negative): the true sum lies between $-2^{n-1}$ and $2^{n-1}-1$, so there is no overflow. The majority of $(1,0,c)$ is $c$, so $c_n=c$ and $V=0$. Consistent.
2. *$a_s=b_s=0$* (two non-negatives): $c_n=0$. If $c=1$, the sum overflowed into the sign bit (positive plus positive gave a negative result), and $V=1\oplus0=1$. If $c=0$ there is no overflow and $V=0$. Consistent.
3. *$a_s=b_s=1$* (two negatives): $c_n=1$. If $c=0$, the sum bit is $1+1+0\to0$, so two negatives gave a non-negative result: overflow, and $V=0\oplus1=1$. If $c=1$ the result keeps sign 1: no overflow, $V=0$. Consistent. $\blacksquare$

**Interpretation.** Overflow is a *signed* concept (the true sum does not fit); carry out is an *unsigned* concept (the true sum is at least $2^n$). The same addition can set one, both or neither.

**Comparison with flags.** After a subtraction $a-b$:

| Relation | Condition |
|---|---|
| $a=b$ | $Z=1$ |
| $a<b$ signed | $N\oplus V=1$ (the true sign of the difference) |
| $a<b$ unsigned | $C=0$ (borrow occurred, with the no-borrow convention) |

**Worked example (8 bits).** $100+50=150$: the pattern is $\texttt{96}$, which as signed is $-106$, so $N=1$; carry into the top bit is 1 and carry out is 0, giving $V=1$, $C=0$: signed overflow but no unsigned carry. The program in Section 5.2 confirms this and checks all $2\times65536$ add and subtract cases against the true overflow condition.

### 4.2 CPI of a bus organisation and when more buses pay off

**Statement.** If a fraction $p_k$ of the instructions takes $c_k$ cycles,

$$\text{CPI}=\sum_kp_kc_k,\qquad T_{\text{exec}}=\text{IC}\cdot\text{CPI}\cdot T.$$

The design with $\text{CPI}_3,T_3$ beats the one with $\text{CPI}_1,T_1$ if and only if $\text{CPI}_3T_3<\text{CPI}_1T_1$.

**Derivation of the break-even clock penalty.**

1. Let the three-bus clock period be $T_3=(1+x)T_1$, where $x$ is the fractional slow-down.
2. The three-bus design wins when $\text{CPI}_3(1+x)T_1<\text{CPI}_1T_1$.
3. Dividing by $\text{CPI}_3T_1$: $1+x<\text{CPI}_1/\text{CPI}_3$.
4. Hence $x<x^*=\text{CPI}_1/\text{CPI}_3-1$.

**Interpretation.** $x^*$ is the largest clock-period penalty the extra buses can cause while still being worthwhile. For $\text{CPI}_1=6$ and $\text{CPI}_3=4.6$ (mix of Section 5.3), $x^*=6/4.6-1=30.4\%$.

**Worked example.** A $10\%$ slower clock gives speedup $6/(4.6\times1.1)=1.186$; with the same clock it is $6/4.6=1.304$.

### 4.3 Clock-period constraint

**Statement.** The clock period must satisfy

$$T\ge t_{\text{reg-out}}+t_{\text{bus}}+t_{\text{ALU}}+t_{\text{setup}}+t_{\text{skew}},\qquad f_{\max}=\frac{1}{T}.$$

**Derivation.** In a single cycle a value leaves a register ($t_{\text{reg-out}}$, the clock-to-output delay), travels on the bus ($t_{\text{bus}}$), is transformed by the ALU ($t_{\text{ALU}}$), and must be stable at the destination register for $t_{\text{setup}}$ before the next clock edge. The sum is the delay of the slowest register-to-register path, and the clock cannot be faster than that path allows. Skew between the clock arrival times can reduce the usable time further.

**Worked example.** With $0.3+0.5+1.2+0.2=2.2$ ns, $f_{\max}=1/2.2\text{ ns}=454.5$ MHz. If a wider datapath raises the bus delay to $0.8$ ns, $T=2.5$ ns and $f_{\max}=400$ MHz.

**Interpretation.** Extra buses reduce the cycle count but lengthen the critical path, which is exactly the trade-off of Section 4.2.

### 4.4 Interrupt overhead, latency and load

**Statement.** For devices $i=1,\dots,m$ with rates $r_i$ (per second), ISR times $t_{s,i}$ and overhead $t_{o,i}$:

$$U_{\text{int}}=\sum_{i=1}^{m}r_i\,(t_{s,i}+t_{o,i}),\qquad t_{\text{latency}}=t_{\text{rest}}+t_{\text{entry}}.$$

**Derivation.** In one second, device $i$ interrupts $r_i$ times and each interruption occupies $t_{s,i}+t_{o,i}$ seconds of CPU time, so the busy time is $r_i(t_{s,i}+t_{o,i})$ seconds per second, which is the fraction of CPU time. Contributions add because the CPU handles one at a time. The remaining fraction $1-U_{\text{int}}$ is available to the program, so it runs at $(1-U_{\text{int}})$ of its normal speed.

**Assumptions.** Events are independent and no request is lost; this requires $U_{\text{int}}<1$ (otherwise interrupts arrive faster than they can be served).

**Worked example.** A device with $r=1000$ s$^{-1}$, $t_s=50\ \mu$s and $t_o=5\ \mu$s has $U=1000\times55\times10^{-6}=0.055=5.5\%$. If the longest instruction is 7 cycles and the entry sequence 6 cycles at $500$ MHz ($2$ ns per cycle), the worst-case latency is $13\times2=26$ ns *(illustrative figures)*.

### 4.5 Target address of a relative jump

**Statement.** For a jump instruction of size $s$ at address $a$ with offset field $d$:

$$\text{target}=a+s+d.$$

**Derivation.** During fetch, $\text{PC}\leftarrow\text{PC}+s$, so when the execute phase runs, $\text{PC}=a+s$. The execute phase computes $\text{PC}\leftarrow\text{PC}+d$, so $\text{target}=(a+s)+d$. The assembler must therefore compute $d=\text{target}-(a+s)$.

**Interpretation.** The offset is measured from the *next* instruction, not from the jump itself. A zero offset means "continue with the next instruction", not "loop to myself".

**Worked example.** A 4-byte jump at $a=100$ with $d=+20$ goes to $100+4+20=124$ (confirmed by the simulator in Section 5.1). To jump back to the jump itself requires $d=-4$.


## 5. Executable Models (Python)

### 5.1 Micro-operation simulator (single bus and three buses)

Each step puts at most one value on the bus (single bus) and latches it into the registers named in the step. `run` models the single bus with the holding registers $Y$ and $Z$; `run3` models three buses (two read, one write per cycle) with an incrementer for the PC. Both print the registers that changed after every step, which is the execution trace used throughout this note.

**Pseudocode.**

```text
for each step (label, source, destinations, alu, wait):
    bus <- value of source (if any)
    if alu then Z <- (4 or Y) + bus        (Select4 or Y operand)
    if wait then MDR <- memory[MAR]        (WMFC)
    for each destination: dest <- bus
    print registers that changed
cycles <- number of steps
```

```python
def run(regs, mem, steps, show=True):
    """Single bus. One step = one clock = one value on the bus."""
    for n, (label, out, ins, alu, wait) in enumerate(steps, 1):
        before = dict(regs)
        bus = regs[out] if out else None
        z = None
        if alu:                     # Z = (4 or Y) + bus value
            z = (4 if alu == "4" else regs["Y"]) + bus
        if wait:                    # WMFC: data arrives in MDR
            regs["MDR"] = mem[regs["MAR"]]
        for r in ins:
            regs[r] = bus
        if z is not None:
            regs["Z"] = z
        if show:
            chg = {k: v for k, v in regs.items() if before[k] != v}
            print(n, label, chg)
    return len(steps)

def run3(regs, mem, steps, show=True):
    """Three buses: A and B read, C writes, all in one clock."""
    for n, st in enumerate(steps, 1):
        label, a, b, op, dests, wait, inc = st
        before = dict(regs)
        va = regs[a] if a else 0
        vb = regs[b] if b else 0
        res = va + vb if op == "add" else vb
        if wait:
            regs["MDR"] = mem[regs["MAR"]]
        for r in dests:
            regs[r] = res
        if inc:                     # incrementer: PC <- PC + 4
            regs["PC"] = before["PC"] + 4
        if show:
            chg = {k: v for k, v in regs.items() if before[k] != v}
            print(n, label, chg)
    return len(steps)

FETCH = [
  ("PCout,MARin,Read,Select4,Add,Zin", "PC", ["MAR"], "4", False),
  ("Zout,PCin,Yin,WMFC", "Z", ["PC", "Y"], None, True),
  ("MDRout,IRin", "MDR", ["IR"], None, False),
]
ADD = [                             # ADD R3,R1,R2
  ("R1out,Yin", "R1", ["Y"], None, False),
  ("R2out,Add,Zin", "R2", [], "Y", False),
  ("Zout,R3in,End", "Z", ["R3"], None, False),
]
LOAD = [                            # LOAD R4,(R5)
  ("R5out,MARin,Read", "R5", ["MAR"], None, False),
  ("WMFC", None, [], None, True),
  ("MDRout,R4in,End", "MDR", ["R4"], None, False),
]
ADDM = [                            # ADD R1,(R3)
  ("R3out,MARin,Read", "R3", ["MAR"], None, False),
  ("R1out,Yin,WMFC", "R1", ["Y"], None, True),
  ("MDRout,Add,Zin", "MDR", [], "Y", False),
  ("Zout,R1in,End", "Z", ["R1"], None, False),
]
JMP = [                             # JMP offset (relative)
  ("PCout,Yin", "PC", ["Y"], None, False),
  ("IRoffout,Add,Zin", "IRoff", [], "Y", False),
  ("Zout,PCin,End", "Z", ["PC"], None, False),
]
FETCH3 = [
  ("PCout,MARin,Read,IncPC", None, "PC", None, ["MAR"],
   False, True),
  ("WMFC", None, None, None, [], True, False),
  ("MDRout,IRin", None, "MDR", None, ["IR"], False, False),
]
ADD3 = [("R1outA,R2outB,Add,R3in,End", "R1", "R2", "add",
         ["R3"], False, False)]

def fresh(**kw):
    r = dict(PC=100, MAR=0, MDR=0, IR=0, Y=0, Z=0, IRoff=0,
             R1=7, R2=5, R3=0, R4=0, R5=200)
    r.update(kw)
    return r

mem = {100: "I0", 104: "I1", 200: 42, 300: 32}
tot = {}
for name, body, kw in (("ADD R3,R1,R2", ADD, {}),
                       ("LOAD R4,(R5)", LOAD, {}),
                       ("ADD R1,(R3)", ADDM, dict(R1=10, R3=300)),
                       ("JMP +20", JMP, dict(IRoff=20))):
    print("==", name)
    r = fresh(**kw)
    tot[name] = run(r, mem, FETCH + body)
    print("   PC", r["PC"], "R1", r["R1"], "R3", r["R3"],
          "R4", r["R4"])
print("== ADD R3,R1,R2 on three buses")
r = fresh()
tot["3bus"] = run3(r, mem, FETCH3 + ADD3)
print("   R3 =", r["R3"], " PC =", r["PC"])
for k, v in tot.items():
    print("cycles", k, "=", v)
```

Output (changed registers after each cycle):

```text
== ADD R3,R1,R2
1 PCout,MARin,Read,Select4,Add,Zin {'MAR': 100, 'Z': 104}
2 Zout,PCin,Yin,WMFC {'PC': 104, 'MDR': 'I0', 'Y': 104}
3 MDRout,IRin {'IR': 'I0'}
4 R1out,Yin {'Y': 7}
5 R2out,Add,Zin {'Z': 12}
6 Zout,R3in,End {'R3': 12}
   PC 104 R1 7 R3 12 R4 0
== LOAD R4,(R5)
1 PCout,MARin,Read,Select4,Add,Zin {'MAR': 100, 'Z': 104}
2 Zout,PCin,Yin,WMFC {'PC': 104, 'MDR': 'I0', 'Y': 104}
3 MDRout,IRin {'IR': 'I0'}
4 R5out,MARin,Read {'MAR': 200}
5 WMFC {'MDR': 42}
6 MDRout,R4in,End {'R4': 42}
   PC 104 R1 7 R3 0 R4 42
== ADD R1,(R3)
1 PCout,MARin,Read,Select4,Add,Zin {'MAR': 100, 'Z': 104}
2 Zout,PCin,Yin,WMFC {'PC': 104, 'MDR': 'I0', 'Y': 104}
3 MDRout,IRin {'IR': 'I0'}
4 R3out,MARin,Read {'MAR': 300}
5 R1out,Yin,WMFC {'MDR': 32, 'Y': 10}
6 MDRout,Add,Zin {'Z': 42}
7 Zout,R1in,End {'R1': 42}
   PC 104 R1 42 R3 300 R4 0
== JMP +20
1 PCout,MARin,Read,Select4,Add,Zin {'MAR': 100, 'Z': 104}
2 Zout,PCin,Yin,WMFC {'PC': 104, 'MDR': 'I0', 'Y': 104}
3 MDRout,IRin {'IR': 'I0'}
4 PCout,Yin {}
5 IRoffout,Add,Zin {'Z': 124}
6 Zout,PCin,End {'PC': 124}
   PC 124 R1 7 R3 0 R4 0
== ADD R3,R1,R2 on three buses
1 PCout,MARin,Read,IncPC {'PC': 104, 'MAR': 100}
2 WMFC {'MDR': 'I0'}
3 MDRout,IRin {'IR': 'I0'}
4 R1outA,R2outB,Add,R3in,End {'R3': 12}
   R3 = 12  PC = 104
cycles ADD R3,R1,R2 = 6
cycles LOAD R4,(R5) = 6
cycles ADD R1,(R3) = 7
cycles JMP +20 = 6
cycles 3bus = 4
```

**Explanation.** Each entry of `FETCH`, `ADD`, `LOAD`, `ADDM` and `JMP` is one clock step; the number of entries is the cycle count ($3+3$, $3+3$, $3+4$ and $3+3$ for the single-bus instructions, and $3+1=4$ for `ADD` on three buses). `mem` is used only by the WMFC step. The step `PCout,Yin` of `JMP` leaves everything unchanged ($Y$ already holds $104$), which confirms the redundancy noted in Section 3.1. **Complexity:** one pass over $s$ steps, $O(s)$ time. **Error handling:** a missing memory address raises `KeyError`, as a bus error would.

### 5.2 ALU flags

```python
def alu(a, b, sub=False, n=8):
    """n-bit add/sub. Returns result and the Z, N, C, V flags.
    Subtract is a + (~b) + 1, and C=1 then means 'no borrow'."""
    m = (1 << n) - 1
    bb = (~b & m) if sub else b
    cin = 1 if sub else 0
    s = a + bb + cin
    res, C = s & m, s >> n
    c_in_msb = ((a & (m >> 1)) + (bb & (m >> 1)) + cin) >> (n - 1)
    V = c_in_msb ^ C                # carry into MSB xor carry out
    return res, int(res == 0), res >> (n - 1), C, V

def signed(x, n=8):
    return x - (1 << n) if x >> (n - 1) else x

def show(a, b, sub=False):
    r, Z, N, C, V = alu(a & 255, b & 255, sub)
    op = "-" if sub else "+"
    print(f"{signed(a&255):5d} {op} {signed(b&255):5d} = "
          f"0x{r:02X} ({signed(r):5d})  Z={Z} N={N} C={C} V={V}")

for a, b, s in ((100, 50, 0), (200, 100, 0), (-128, -1, 0),
                (5, 5, 1), (3, 5, 1), (-100, 100, 1)):
    show(a, b, s)

# exhaustive check: V is exactly signed overflow
bad = 0
for a in range(256):
    for b in range(256):
        for s in (0, 1):
            r, Z, N, C, V = alu(a, b, bool(s))
            sa, sb = signed(a), signed(b)
            t = sa - sb if s else sa + sb
            bad += V != int(not -128 <= t <= 127)
print("V disagrees with true overflow in", bad, "of", 2*65536)
```

Output:

```text
  100 +    50 = 0x96 ( -106)  Z=0 N=1 C=0 V=1
  -56 +   100 = 0x2C (   44)  Z=0 N=0 C=1 V=0
 -128 +    -1 = 0x7F (  127)  Z=0 N=0 C=1 V=1
    5 -     5 = 0x00 (    0)  Z=1 N=0 C=1 V=0
    3 -     5 = 0xFE (   -2)  Z=0 N=1 C=0 V=0
 -100 -   100 = 0x38 (   56)  Z=0 N=0 C=1 V=1
V disagrees with true overflow in 0 of 131072
```

The first column shows the signed values of the 8-bit operands (the second row, $200+100$, is shown as $-56+100$ because $200=\texttt{C8}$ is $-56$ as a signed byte). The last line is an exhaustive check: over all $256\times256$ operand pairs for both addition and subtraction, $V=c_{n-1}\oplus c_n$ agrees with true signed overflow in every case, confirming the theorem of Section 4.1.

### 5.3 CPI, speedup and clock period for bus organisations

```python
def cpi(mix, cyc):
    return sum(mix[k] * cyc[k] for k in mix)

mix = dict(alu=.5, load=.2, store=.1, br=.2)
one = dict(alu=6, load=6, store=6, br=6)
three = dict(alu=4, load=6, store=6, br=4)
c1, c3 = cpi(mix, one), cpi(mix, three)
print("CPI single %.2f  three-bus %.2f" % (c1, c3))
print("speedup, same clock      %.3f" % (c1 / c3))
print("speedup, clock 10%% longer %.3f" % (c1 / (c3 * 1.1)))
print("break-even clock penalty %.1f%%" % ((c1 / c3 - 1) * 100))

def period(*delays):
    """Clock period = longest register-to-register path (ns)."""
    t = sum(delays)
    return t, 1000 / t

for name, d in (("single bus", (0.3, 0.5, 1.2, 0.2)),
                ("three bus ", (0.3, 0.8, 1.2, 0.2)),
                ("with skew ", (0.4, 0.6, 1.5, 0.1, 0.1))):
    t, f = period(*d)
    print(f"{name} T = {t:.1f} ns  fmax = {f:.1f} MHz")
```

Output:

```text
CPI single 6.00  three-bus 4.60
speedup, same clock      1.304
speedup, clock 10% longer 1.186
break-even clock penalty 30.4%
single bus T = 2.2 ns  fmax = 454.5 MHz
three bus  T = 2.5 ns  fmax = 400.0 MHz
with skew  T = 2.7 ns  fmax = 370.4 MHz
```

The speedups $1.304$ and $1.186$ and the break-even penalty $30.4\%$ are the values quoted in Section 4.2 and Q1; the three periods illustrate Section 4.3.

### 5.4 Interrupt overhead, latency and nesting

```python
def overhead(r, ts, to):
    """CPU fraction used by one device (times in microseconds)."""
    return r * (ts + to) / 1e6

print("keyboard-like: %.1f%%" % (100 * overhead(1000, 50, 5)))
print("latency: %d ns" % ((7 + 6) * 2),
      "(7-cycle instruction + 6-cycle entry, 500 MHz)")

def sim(events, nested=True):
    """events: name -> (priority, arrival, duration).
    Larger priority wins. Steps of 1 us.
    Returns start times, end times and the maximum stack depth."""
    left = {k: v[2] for k, v in events.items()}
    start, end, stack, depth, t = {}, {}, [], 0, 0
    while len(end) < len(events):
        arr = [k for k, v in events.items()
               if v[1] <= t and k not in end and k not in stack]
        for k in sorted(arr, key=lambda k: -events[k][0]):
            if not stack or (nested and
                             events[k][0] > events[stack[-1]][0]):
                stack.append(k)
                start.setdefault(k, t)
        if not nested:              # waiting: highest first
            if not stack and arr:
                k = max(arr, key=lambda k: events[k][0])
                stack.append(k)
                start.setdefault(k, t)
        depth = max(depth, len(stack))
        if stack:
            top = stack[-1]
            left[top] -= 1
            if left[top] == 0:
                end[top] = t + 1
                stack.pop()
        t += 1
    return start, end, depth

ev = {"D3": (1, 0, 100), "D2": (2, 30, 60), "D1": (3, 50, 40)}
for nested in (True, False):
    s, e, d = sim(ev, nested)
    print("nested" if nested else "no nesting",
          "| max stack depth", d)
    for k in sorted(ev):
        print(f"  {k}: request {ev[k][1]:3d} start {s[k]:3d} "
              f"end {e[k]:3d} wait {s[k]-ev[k][1]:3d}")
```

Output:

```text
keyboard-like: 5.5%
latency: 26 ns (7-cycle instruction + 6-cycle entry, 500 MHz)
nested | max stack depth 3
  D1: request  50 start  50 end  90 wait   0
  D2: request  30 start  30 end 130 wait   0
  D3: request   0 start   0 end 200 wait   0
no nesting | max stack depth 1
  D1: request  50 start 100 end 140 wait  50
  D2: request  30 start 140 end 200 wait 110
  D3: request   0 start   0 end 100 wait   0
```

`sim` steps time in $1\ \mu$s units. With nesting, a higher-priority arrival is pushed on top of the stack and runs at once, so the stack depth reaches 3 and all requests start with zero wait; the low-priority D3 finishes last (200 $\mu$s, which is its own $100$ plus the $60+40$ taken by the others). Without nesting, the running ISR is never interrupted, so D1 (highest priority) waits $50\ \mu$s and D2 waits $110\ \mu$s, and the total completion time is unchanged ($200\ \mu$s): nesting changes *who waits*, not the total work.

## 6. Worked Examples and Problem Solving

### Example 1: micro-operation trace of `ADD` and `LOAD` on a single bus

**Problem.** A single-bus processor has registers $PC=100$, $R1=7$, $R2=5$, $R5=200$, memory $M[100]=\text{ADD}$ (the instruction `ADD R3,R1,R2`), $M[104]=\text{LOAD}$ (`LOAD R4,(R5)`), $M[200]=42$; instructions are 4 bytes. (a) Give the micro-operation sequence and the register contents after every cycle for the two instructions. (b) How many cycles do they take? (c) How would a three-bus design change this? (d) State the register-transfer view of the whole program.

**Given.** Fetch is three steps; execution as in Section 3.1.

**Concept.** Micro-operations with one value on the bus per cycle (Sections 2.4, 3.1).

**(a) Trace** (changes after each step; this is the output of the simulator in Section 5.1).

*Instruction 1 at address 100: `ADD R3,R1,R2`*

| Cycle | Micro-ops | Register changes |
|---|---|---|
| 1 | $\text{PC}_{\text{out}},\text{MAR}_{\text{in}},\text{Read},\text{Select4},\text{Add},Z_{\text{in}}$ | $\text{MAR}=100$, $Z=100+4=104$ |
| 2 | $Z_{\text{out}},\text{PC}_{\text{in}},Y_{\text{in}},\text{WMFC}$ | $\text{PC}=104$, $Y=104$, $\text{MDR}=\text{ADD}$ |
| 3 | $\text{MDR}_{\text{out}},\text{IR}_{\text{in}}$ | $\text{IR}=\text{ADD}$ |
| 4 | $R1_{\text{out}},Y_{\text{in}}$ | $Y=7$ |
| 5 | $R2_{\text{out}},\text{Add},Z_{\text{in}}$ | $Z=7+5=12$ |
| 6 | $Z_{\text{out}},R3_{\text{in}},\text{End}$ | $R3=12$ |

*Instruction 2 at address 104: `LOAD R4,(R5)`*

| Cycle | Micro-ops | Register changes |
|---|---|---|
| 1 | $\text{PC}_{\text{out}},\text{MAR}_{\text{in}},\text{Read},\text{Select4},\text{Add},Z_{\text{in}}$ | $\text{MAR}=104$, $Z=108$ |
| 2 | $Z_{\text{out}},\text{PC}_{\text{in}},Y_{\text{in}},\text{WMFC}$ | $\text{PC}=108$, $Y=108$, $\text{MDR}=\text{LOAD}$ |
| 3 | $\text{MDR}_{\text{out}},\text{IR}_{\text{in}}$ | $\text{IR}=\text{LOAD}$ |
| 4 | $R5_{\text{out}},\text{MAR}_{\text{in}},\text{Read}$ | $\text{MAR}=200$ |
| 5 | WMFC | $\text{MDR}=42$ |
| 6 | $\text{MDR}_{\text{out}},R4_{\text{in}},\text{End}$ | $R4=42$ |

**(b) Cycles.** $6+6=12$ cycles for the two instructions (CPI $=6$ for each, assuming the memory responds in one wait cycle). Final state: $\text{PC}=108$, $R3=12$, $R4=42$.

**(c) Three-bus design.** Fetch still takes 3 cycles (memory latency is unchanged) but `ADD` executes in 1 cycle ($R1$ and $R2$ read onto buses A and B, ALU result written to $R3$ over bus C): 4 cycles. `LOAD` needs the memory access: $R5\to\text{MAR}$ and Read, then wait, then $\text{MDR}\to R4$: still 3 execution cycles, $6$ in all, so memory-bound instructions gain nothing from extra buses.

**(d) RTL summary.** `ADD`: $\text{IR}\leftarrow M[\text{PC}];\ \text{PC}\leftarrow\text{PC}+4;\ R_3\leftarrow R_1+R_2$. `LOAD`: $\text{IR}\leftarrow M[\text{PC}];\ \text{PC}\leftarrow\text{PC}+4;\ R_4\leftarrow M[R_5]$.

**Interpretation.** Every cycle moved a single value along the bus; the temporary registers $Y$ and $Z$ exist only because one bus cannot supply two ALU operands at once. Complexity: the simulator runs one pass over $s$ steps, $O(s)$.

### Example 2: a relative jump

**Problem.** A 4-byte `JMP +20` is stored at address 100. Give its micro-operations and the final PC.

**Approach.** Use $\text{target}=a+s+d$ (Section 4.5): after the fetch, PC is already $104$, and the offset field $d=20$ is taken from the IR.

**Solution.** Steps 1 to 3 are the standard fetch. Then step 4: $\text{PC}_{\text{out}},Y_{\text{in}}$ ($Y\leftarrow104$, no change as noted); step 5: $\text{Offset}_{\text{out}},\text{Add},Z_{\text{in}}$ ($Z=104+20=124$); step 6: $Z_{\text{out}},\text{PC}_{\text{in}},\text{End}$ ($\text{PC}=124$). The simulator trace in Section 5.1 shows the same: 6 cycles and $\text{PC}=124$.

**Interpretation.** The next instruction is fetched from $124$. If the programmer had thought the offset was relative to the jump itself, the target would have been wrong by 4 bytes.

### Example 3: reading the flags after an 8-bit operation

**Problem.** Explain the flags for $100+50$, $200+100$, $-128+(-1)$, $5-5$, $3-5$ and $(-100)-100$ (8-bit operations, taken from the program in Section 5.2).

**Solution.**

| Operation | Result | Z N C V | Reading |
|---|---|---|---|
| $100+50$ | $\texttt{96}=-106$ | 0 1 0 1 | signed overflow (150 does not fit in 8 bits); no unsigned carry |
| $200+100$ ($\texttt{C8}+\texttt{64}$) | $\texttt{2C}=44$ | 0 0 1 0 | unsigned carry ($300\ge256$); signed: $-56+100=44$ is correct, no overflow |
| $-128+(-1)$ | $\texttt{7F}=127$ | 0 0 1 1 | signed overflow ($-129$ does not fit); carry also set |
| $5-5$ | $0$ | 1 0 1 0 | equal ($Z=1$); $C=1$ means no borrow |
| $3-5$ | $\texttt{FE}=-2$ | 0 1 0 0 | signed less ($N\oplus V=1$) and unsigned less ($C=0$) |
| $(-100)-100$ | $\texttt{38}=56$ | 0 0 1 1 | overflow ($-200$ does not fit); $N=0$ but $N\oplus V=1$, so $-100<100$ correctly |

**Interpretation.** The same bit pattern is interpreted by *different* flags depending on whether the program treats numbers as signed or unsigned. The last row shows why a signed comparison must use $N\oplus V$, not $N$ alone.

### Example 4: nested interrupts with three priorities

**Problem.** D3 (priority 1) starts at $t=0$ with a $100\ \mu$s ISR, D2 (priority 2) arrives at $30$ with a $60\ \mu$s ISR, D1 (priority 3) arrives at $50$ with a $40\ \mu$s ISR. Find start and end times with and without nesting.

**Solution (Section 5.4).** *With nesting:* D3 runs $0$ to $30$ and is pre-empted by D2 ($30$ to $50$); D1 pre-empts D2 and runs $50$ to $90$; D2 resumes $90$ to $130$ (its remaining $40\ \mu$s); D3 resumes $130$ to $200$ (its remaining $70\ \mu$s). The stack has three contexts at its deepest. *Without nesting:* D3 runs to completion ($100$), then D1 (highest waiting priority) runs $100$ to $140$, then D2 $140$ to $200$. Waits: D1 $50\ \mu$s, D2 $110\ \mu$s.

**Interpretation.** All work finishes at $t=200$ in both cases; nesting gives the most urgent device the shortest latency at the cost of stack space and more complex context handling. A time-critical device should therefore have the highest priority.

## 7. Comparative Analysis

### 7.1 Single bus versus three buses, instruction by instruction

| Instruction | Single bus (cycles) | Three buses (cycles) | Why |
|---|---|---|---|
| Fetch | 3 | 3 | memory latency, unchanged; incrementer replaces ALU for $\text{PC}+4$ |
| `ADD R3,R1,R2` (execute) | 3 | 1 | operands and result move in parallel |
| `ADD R3,R1,R2` (total) | 6 | 4 | |
| `LOAD R4,(R5)` (execute) | 3 | 3 | memory-bound |
| `LOAD R4,(R5)` (total) | 6 | 6 | no gain |

### 7.2 Interrupt concepts that are commonly confused

| Concept A | Concept B | Difference |
|---|---|---|
| Polling | Interrupts | polling checks status in a loop (CPU time wasted when idle); interrupts make the device call the CPU (overhead only when events occur); Topic 7 compares the cost |
| Vectored | Polled identification | the device supplies the ISR address or index, versus the CPU reading each device's status register to find the requester |
| Mask | Priority | mask disables selected sources; priority orders enabled ones |
| Maskable | Non-maskable | can be disabled by software, versus cannot (power failure, hardware fault) |
| Nested | Non-nested | a higher-priority request may pre-empt a running ISR, versus it waits |
| Interrupt | Exception or trap *(supplementary)* | interrupts come from outside and are asynchronous; exceptions and traps are caused by the instruction being executed, so they are synchronous |

### 7.3 Carry versus overflow

| | Carry (C) | Overflow (V) |
|---|---|---|
| Meaning | unsigned result needs more than $n$ bits | signed result does not fit in $n$ bits |
| Rule | carry out of the MSB | carry into MSB xor carry out of MSB |
| Used for | unsigned comparisons ($C=0$ after subtract means $a<b$), multi-word addition | signed comparisons ($N\oplus V$) |
| Example | $\texttt{C8}+\texttt{64}$: $C=1$, $V=0$ | $\texttt{64}+\texttt{32}$: $C=0$, $V=1$ |

## 8. Real-World Applications and Case Studies

- **Embedded and microcontroller systems.** Timers, serial ports and sensors raise interrupts. ARM Cortex-M processors, for instance, have a nested vectored interrupt controller that assigns priorities, and the hardware saves a fixed set of registers (including PC and the status register) on entry, which is exactly the "hardware saves the minimum context" rule of Section 3.3.
- **Operating systems.** A periodic timer interrupt drives pre-emptive scheduling; a system call is a software interrupt (trap) that moves to privileged mode; a page fault is an exception.
- **General-purpose CPUs.** x86 processors use an interrupt descriptor table of 256 vectors; each vector holds the address of an ISR (vectored identification).
- **Datapaths in practice.** The textbook MIPS-style processor uses separate paths for instruction and data memory and a register file with two read ports and one write port, which is the multiple-bus idea of Section 3.2; pipelined processors extend it with registers between stages (Topic 5).
- **Device drivers.** An ISR is kept short: it acknowledges the device, grabs the data and defers the rest to a lower-priority "bottom half", so that $t_s$ in $U_{\text{int}}$ stays small.

**Case study: a keyboard and a timer sharing one CPU.** A keyboard interrupts rarely but needs a quick reply; a timer interrupts at a fixed rate and runs a short ISR. Using Section 4.4, a $100$ Hz timer with a $24\ \mu$s total cost uses $0.24\%$ of the CPU, and a device at $1000$ interrupts per second with $55\ \mu$s per interrupt uses $5.5\%$, so the program still gets about $94\%$ of the machine. If the keyboard is given the higher priority and nesting is enabled, a key press during the timer ISR is handled at once, while a key press during a long disk ISR may wait if the disk has the higher priority. **Benefits:** no polling waste, quick response. **Limitations:** overhead per interrupt, stack use with nesting, and subtle bugs if context is not fully saved.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Putting two sources on the single bus in one cycle, or forgetting the holding registers. On a single bus the first ALU operand must be latched in $Y$ in an earlier step and the result must wait in $Z$ before it can be written back (`ADD` needs 3 execution steps, not 1). Also note that PC is incremented during the fetch, so by execute time it already holds the address of the next instruction (relevant to relative jumps).

> **Watch Out:** Treating interrupts as instant or as free. The processor responds only after the current instruction finishes, and hardware or software must save the PC and flags (plus any registers the ISR uses) and restore them in `RTI`; skipping this corrupts the interrupted program. Mask versus priority is also often confused: a mask *disables* particular sources, while priority decides *which* of several enabled requests is served first (and whether it may pre-empt a running ISR).

> **Watch Out:** Assuming more buses always means a faster machine. Extra buses reduce the number of cycles for register-to-register work, but instructions limited by memory access (loads, stores) gain nothing, and the extra loading can lengthen the clock period. Compare execution times $\text{IC}\times\text{CPI}\times T$, not just the cycle counts.

> **Watch Out:** Confusing the temporary register $Z$ with the zero flag Z. The first is a holding register for the ALU result (control signals $Z_{\text{in}}$, $Z_{\text{out}}$); the second is a bit of the status register set when the result is $0$. They are unrelated.

> **Watch Out:** Measuring a relative jump from the jump instruction. The offset is added to the PC value *after* the fetch increment, so $\text{target}=a+s+d$; an offset of $0$ continues with the next instruction and an offset of $-s$ loops back to the jump itself.

> **Watch Out:** Mixing up carry and overflow. $100+50$ in 8 bits sets $V$ but not $C$; $200+100$ sets $C$ but not $V$. Unsigned comparisons use $C$, signed comparisons use $N\oplus V$; testing $N$ alone gives the wrong answer when overflow occurs.

> **Watch Out:** Letting an ISR disturb the interrupted program's flags. If the ISR executes arithmetic and returns without restoring the status register, a conditional branch in the interrupted program may test the ISR's flags, and the program fails only occasionally, when an interrupt happens to fall between a compare and its branch.

> **Watch Out:** Assuming execution of every instruction can be interrupted at any clock cycle. Interrupts are recognised at instruction boundaries (the check of Section 2.3), so very long instructions add to the interrupt latency; and a request that arrives while interrupts are masked stays pending rather than being lost.

## 10. Exam-Oriented Solved Problems

### Q1 (single versus multiple bus performance)

On the single-bus design every instruction takes $6$ cycles. On a three-bus design the cycles are: ALU instructions $4$, loads $6$, stores $6$, branches $4$. The instruction mix is $50\%$ ALU, $20\%$ loads, $10\%$ stores, $20\%$ branches. (a) Find the average CPI of each design. (b) What is the speedup if the clock is unchanged? (c) What if the three-bus clock period is $10\%$ longer?

**Solution.**

(a) Single bus: $\text{CPI}=6$. Three bus: $0.5(4)+0.2(6)+0.1(6)+0.2(4)=2.0+1.2+0.6+0.8=4.6$.

(b) Same clock: speedup $=6/4.6=1.30$.

(c) Time per instruction: single $6T$; three-bus $4.6\times1.1T=5.06T$. Speedup $=6/5.06=1.19$. The wider datapath is still better, but its benefit shrinks from $30\%$ to $19\%$ because of the slower clock. (The program in Section 5.3 gives the same numbers.)

### Q2 (interrupt overhead and nesting)

A keyboard-like device interrupts $1000$ times per second; each ISR takes $50\ \mu$s and the entry/exit overhead (context save and restore) is $5\ \mu$s. (a) What fraction of CPU time is spent on it? (b) Devices D1, D2, D3 have priorities $3>2>1$. D3's ISR is running when D2 interrupts, then D1 interrupts during D2's ISR, then D2's ISR would finish before D1's request is served. Describe what happens.

**Solution.**

(a) Per second: $1000\times(50+5)\,\mu\text{s}=55{,}000\ \mu\text{s}=55$ ms, i.e. $5.5\%$ of CPU time.

(b) D2 has higher priority than D3, so D3's ISR is **pre-empted** (a nested interrupt): D3's context is saved on the stack and D2's ISR starts. When D1 (highest priority) interrupts during D2's ISR, D2 is pre-empted in turn and D1's ISR runs to completion. `RTI` then resumes D2's ISR, then D3's, and finally the main program: the stack holds three saved contexts at its deepest. Had D1 been of *lower* priority than D2, its request would simply have waited until D2's ISR finished.

### Q3 (micro-operations with a memory operand)

Give the single-bus micro-operation sequence for `ADD R1,(R3)` ($R_1\leftarrow R_1+M[R_3]$) after the fetch, and count the total clock cycles. Why can two steps be combined?

**Solution.**

| Step | Micro-ops | Effect |
|---|---|---|
| 1 to 3 | fetch | $\text{IR}\leftarrow M[\text{PC}]$, $\text{PC}\leftarrow\text{PC}+4$ |
| 4 | $R3_{\text{out}},\text{MAR}_{\text{in}},\text{Read}$ | start the memory read |
| 5 | $R1_{\text{out}},Y_{\text{in}},\text{WMFC}$ | $Y\leftarrow R_1$ while waiting for memory |
| 6 | $\text{MDR}_{\text{out}},\text{Add},Z_{\text{in}}$ | $Z\leftarrow Y+M[R_3]$ |
| 7 | $Z_{\text{out}},R1_{\text{in}},\text{End}$ | $R_1\leftarrow Z$ |

Total: $7$ cycles. Step 5 moves $R_1$ to $Y$ **during** the memory wait, because the bus is idle while memory works and the destination ($Y$) does not depend on the loaded data; this overlap saves one cycle compared with doing the transfer afterwards. Each step uses the bus for exactly one source, so there is no conflict. The simulator (Section 5.1) with $R1=10$, $R3=300$, $M[300]=32$ gives $R1=42$ in 7 cycles.

### Q4 (flags and comparison)

For 8-bit operands find $Z,N,C,V$ for (a) $\texttt{F0}+\texttt{20}$, (b) $\texttt{50}+\texttt{50}$, (c) $\texttt{00}-\texttt{01}$, (d) $\texttt{90}+\texttt{70}$, and interpret each as signed and as unsigned.

**Solution.**

| Case | Result | Z N C V | Signed reading | Unsigned reading |
|---|---|---|---|---|
| (a) $\texttt{F0}+\texttt{20}$ | $\texttt{10}$ | 0 0 1 0 | $-16+32=16$ correct | $240+32=272$: carry |
| (b) $\texttt{50}+\texttt{50}$ | $\texttt{A0}$ | 0 1 0 1 | $80+80=160$: **overflow** (reads as $-96$) | $160$ correct |
| (c) $\texttt{00}-\texttt{01}$ | $\texttt{FF}$ | 0 1 0 0 | $0<1$: $N\oplus V=1$ | $0<1$: $C=0$ (borrow) |
| (d) $\texttt{90}+\texttt{70}$ | $\texttt{00}$ | 1 0 1 0 | $-112+112=0$ correct | $144+112=256$: carry, result zero |

Computed with the program of Section 5.2; for instance in (b) the carry into the sign bit is 1 and out of it is 0, so $V=1$.

### Q5 (target addresses and offsets)

A 4-byte conditional branch is at address 200 and must go to address 160. Find the offset. What offset makes it branch to itself?

**Solution.** $d=\text{target}-(a+s)=160-(200+4)=-44$. To branch to itself, $\text{target}=a=200$, so $d=200-204=-4$. Check with the forward formula: $204+(-44)=160$.

### Q6 (clock period and maximum frequency)

Register clock-to-output is $0.4$ ns, bus $0.6$ ns, ALU $1.5$ ns, setup $0.1$ ns and clock skew $0.1$ ns. Find $f_{\max}$. What is the largest ALU delay allowed if the processor must run at 400 MHz?

**Solution.** $T=0.4+0.6+1.5+0.1+0.1=2.7$ ns, so $f_{\max}=1/2.7\text{ ns}=370.4$ MHz. At 400 MHz, $T=2.5$ ns, so $t_{\text{ALU}}\le2.5-(0.4+0.6+0.1+0.1)=1.3$ ns. The ALU would have to be $0.2$ ns faster.

### Q7 (ALU-heavy workload)

On a workload that is $80\%$ ALU and $20\%$ loads, with single-bus CPI $6$ and three-bus costs of $4$ (ALU) and $6$ (load), find the speedup at equal clocks and the largest tolerable clock-period increase.

**Solution.** $\text{CPI}_3=0.8(4)+0.2(6)=4.4$. Speedup $=6/4.4=1.36$. Break-even $x^*=6/4.4-1=36.4\%$. The more ALU-heavy the mix, the more the three-bus design helps, because loads gain nothing.

### Q8 (feasibility and load of two interrupt sources)

A $100$ Hz timer has ISR plus overhead of $24\ \mu$s; a network card interrupts $5000$ times per second with total $16\ \mu$s per interrupt. (a) What fraction of the CPU do they use and how much remains? (b) What is the highest network rate if interrupts may take at most $50\%$ of the CPU?

**Solution.** (a) Timer: $100\times24\ \mu\text{s}=2.4$ ms per second $=0.24\%$. Network: $5000\times16\ \mu\text{s}=80$ ms $=8\%$. Total $8.24\%$, leaving $91.76\%$ for programs. (b) $r_{\text{net}}\cdot16\ \mu\text{s}\le0.5-0.0024=0.4976$, so $r_{\text{net}}\le31{,}100$ interrupts per second.

### Q9 (short answers)

(a) *Why are interrupts checked only at instruction boundaries?* Because at a boundary the machine state is simple and consistent (all registers and memory reflect whole instructions), so saving PC and flags is enough to resume exactly. (b) *Mask versus priority.* A mask disables selected sources; priority orders enabled requests and decides pre-emption. (c) *Why does the ISR end with `RTI` rather than a plain return?* `RTI` restores both the PC and the flags, and re-enables interrupts, whereas a plain return restores only the PC. (d) *Define a micro-operation.* An elementary register-level step, performed in one clock cycle, of which every instruction is a sequence.

### Q10 (design: micro-operations for a store)

Give the single-bus micro-operations for `STORE R1,(R2)` ($M[R_2]\leftarrow R_1$) after the fetch, with the cycle count.

**Solution.**

| Step | Micro-ops | Effect |
|---|---|---|
| 1 to 3 | fetch | |
| 4 | $R2_{\text{out}},\text{MAR}_{\text{in}}$ | address ready in MAR |
| 5 | $R1_{\text{out}},\text{MDR}_{\text{in}},\text{Write}$ | data into MDR, start write |
| 6 | WMFC, End | wait for the write to finish |

Total 6 cycles. The address and the data cannot use the bus in the same cycle, so they take two steps; the write is started in step 5 and completed during the wait of step 6. Like the load, the store gains nothing from extra buses because it is limited by the memory.

## 11. Independent Practice Questions

1. A single-bus processor executes `SUB R2,R1` meaning $R_2\leftarrow R_2-R_1$. Write the complete micro-operation sequence (including fetch) with control signals for each step, state the number of clock cycles, and trace the registers if $\text{PC}=40$, $R_1=9$, $R_2=30$ and instructions are 4 bytes. Then show how the number of cycles changes with a three-bus datapath.

2. Compare the single-bus and multiple-bus organizations of a processing unit in terms of cost, cycles per instruction, clock period and suitability for memory-bound instructions. A designer proposes going from one bus to three, reducing average CPI from $5.5$ to $4.2$ at the price of a $12\%$ longer clock period. Decide whether this is worthwhile and by what factor the execution time changes.

3. A processor with three devices A, B, C (priority A highest) handles interrupts. (a) List in order the events from the moment device B raises a request while the CPU is in the middle of an instruction, until the main program resumes. (b) Explain what must be saved and why, and what the effects of masking interrupts during the ISR are. (c) Device A interrupts $200$ times per second with ISR time $30\ \mu$s and overhead $4\ \mu$s, and B interrupts $50$ times per second with ISR time $400\ \mu$s and overhead $4\ \mu$s; compute the total fraction of CPU time spent in interrupt handling.

4. For 8-bit operands compute the result and the flags $Z,N,C,V$ of $\texttt{7F}+\texttt{01}$, $\texttt{80}-\texttt{01}$ and $\texttt{40}-\texttt{80}$. For each, state whether signed overflow and unsigned carry or borrow occurred, and decide which of the two operands is smaller when they are treated as signed and when they are treated as unsigned (for the subtractions).

5. An ISR for a keyboard uses registers R2 and R3 and performs an addition. List what the hardware saves on entry and what the ISR itself must save and restore, and explain, with a three-instruction example of a compare followed by a conditional branch in the interrupted program, how a failure to restore the status register could make the program behave wrongly. State when in the instruction cycle such a failure can occur.

## 12. Quick Revision Sheet

### Registers and datapath

| Item | Role |
|---|---|
| PC | next-instruction address; incremented in fetch |
| IR | current instruction |
| MAR / MDR | address / data interface to memory |
| GPRs | programmer-visible operands |
| Status (Z, N, C, V, IE) | ALU condition bits, interrupt enable; used by branches |
| Y, Z (temporary) | ALU operand holder and result holder (single bus); not the zero flag |
| ALU, MUX, buses | compute, select, transport |

### Instruction cycle

Fetch $\rightarrow$ decode $\rightarrow$ (operand fetch) $\rightarrow$ execute $\rightarrow$ write result $\rightarrow$ interrupt check.

### Single-bus micro-op sequences

| Instruction | Steps |
|---|---|
| Fetch (3 cycles) | 1: $\text{PC}_{\text{out}},\text{MAR}_{\text{in}},\text{Read},\text{Select4},\text{Add},Z_{\text{in}}$; 2: $Z_{\text{out}},\text{PC}_{\text{in}},Y_{\text{in}},\text{WMFC}$; 3: $\text{MDR}_{\text{out}},\text{IR}_{\text{in}}$ |
| `ADD Rd,Rs1,Rs2` | $R_{s1,\text{out}},Y_{\text{in}}$; $R_{s2,\text{out}},\text{Add},Z_{\text{in}}$; $Z_{\text{out}},R_{d,\text{in}}$ (3) |
| `LOAD Rd,(Rs)` | $R_{s,\text{out}},\text{MAR}_{\text{in}},\text{Read}$; WMFC; $\text{MDR}_{\text{out}},R_{d,\text{in}}$ (3) |
| `STORE Rs,(Rd)` | $R_{d,\text{out}},\text{MAR}_{\text{in}}$; $R_{s,\text{out}},\text{MDR}_{\text{in}},\text{Write}$; WMFC (3) |
| Relative jump | $\text{PC}_{\text{out}},Y_{\text{in}}$; offset$_{\text{out}}$, Add, $Z_{\text{in}}$; $Z_{\text{out}},\text{PC}_{\text{in}}$ (3) |
| `ADD R1,(R3)` | fetch; $R3_{\text{out}},\text{MAR}_{\text{in}},\text{Read}$; $R1_{\text{out}},Y_{\text{in}},\text{WMFC}$; $\text{MDR}_{\text{out}},\text{Add},Z_{\text{in}}$; $Z_{\text{out}},R1_{\text{in}}$ (7 total) |

Rules: one value on the bus per cycle; a register drives the bus only with $R_{\text{out}}$ and latches only with $R_{\text{in}}$; overlap bus-idle time with memory waits.

### Buses

| | Single bus | Multiple buses |
|---|---|---|
| Cost | low | high |
| Cycles per reg-reg instruction | 6 (fetch 3 + exec 3) | 4 (fetch 3 + exec 1) |
| Memory-bound instructions | memory-limited | same memory-limited cost |
| Clock | shorter paths | possibly longer period |

### Formulas

| Formula | Legend |
|---|---|
| $T_{\text{exec}}=\text{IC}\cdot\text{CPI}\cdot T$, $\text{CPI}=\sum p_kc_k$ | $p_k$ fraction of class $k$, $c_k$ its cycles |
| $x^*=\text{CPI}_1/\text{CPI}_3-1$ | largest clock-period penalty for which the faster-CPI design still wins |
| $T\ge t_{\text{reg-out}}+t_{\text{bus}}+t_{\text{ALU}}+t_{\text{setup}}(+t_{\text{skew}})$, $f_{\max}=1/T$ | slowest register-to-register path |
| $U_{\text{int}}=\sum r_i(t_{s,i}+t_{o,i})$ | $r$ rate per second, $t_s$ ISR time, $t_o$ overhead; need $U<1$ |
| target $=a+s+d$ | $a$ jump address, $s$ instruction size, $d$ offset |
| $V=c_{n-1}\oplus c_n$ | signed overflow; $C=c_n$ unsigned carry |
| signed $a<b$: $N\oplus V$; unsigned $a<b$: $C=0$; equal: $Z=1$ | after $a-b$ with the no-borrow convention |
| $\lceil\log_2n\rceil$ | select bits of an $n$-input MUX |

### Interrupts

1. Device raises request; CPU finishes current instruction, checks enable bit and priority.
2. Acknowledge; identify source (vector or poll).
3. Save PC and flags (and other registers in the ISR); disable/mask lower-level interrupts.
4. Load ISR address into PC; run ISR.
5. `RTI`: restore flags and PC; resume.

| Concept | Point |
|---|---|
| Priority | which request is served first; higher priority may nest |
| Masking | disables selected sources (non-maskable ones cannot be disabled) |
| Overhead | CPU fraction $=\sum r\,(t_s+t_o)$ |
| Latency | remainder of current instruction plus context save |

### Common examination traps

1. Y and Z are holding registers, not flags; the relative jump offset starts from the incremented PC.
2. Loads and stores do not speed up with more buses; always compare $\text{CPI}\times T$.
3. $C$ is for unsigned, $V$ and $N\oplus V$ for signed.
4. The ISR must restore the flags; interrupts are recognised only between instructions.

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Digital logic (multiplexers, flip-flops, adders), two's complement arithmetic, the instruction cycle (Topic 2).

**Connections within the course.**

- Topic 1: Section 4.2 and 4.3 are applications of $T=\text{IC}\times\text{CPI}\times T_{\text{clk}}$.
- Topic 2: SM-16's register transfers become the control steps of this topic.
- Topic 4: the control signals named here ($R_{\text{in}}$, $R_{\text{out}}$, Add, Read, WMFC) are generated by the hardwired or microprogrammed control unit.
- Topic 5: pipelining places registers between stages of this datapath and overlaps the instructions.
- Topic 7: interrupt-driven I/O compared with polling and DMA.
- Topic 8: memory latency determines the WMFC wait and therefore the cycle counts of loads and stores.

**Suggested resources.** Hamacher, Vranesic and Zaky, *Computer Organization and Embedded Systems* (single-bus and multiple-bus processing unit, interrupts); Patterson and Hennessy, *Computer Organization and Design* (the datapath, ALU flags and exceptions); Stallings, *Computer Organization and Architecture* (processor organisation, interrupts); manufacturer documentation of the ARM Cortex-M NVIC or the x86 interrupt descriptor table for real implementations. Established material: the micro-operation sequences, the flag rules and the interrupt sequence. The step counts depend on the assumed single-bus design and memory timing, and the entries marked *(supplementary)* are optional extensions.
