# I/O Transfer Techniques

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** The processor is a very fast worker; keyboards, disks and networks are very slow suppliers. If the worker stands at the supplier's door and keeps asking "is it ready yet?", it wastes its time (**programmed I/O**). If it goes on with other work and the supplier rings a bell when something is ready, it wastes much less (**interrupt-driven I/O**). If the supplier can deliver the whole delivery straight to the warehouse by itself and ring the bell only at the end, the worker is almost never disturbed (**DMA**).

**The problem.** A device cannot be accessed like memory: it is orders of magnitude slower, works in its own time, may be busy, ready or in error, and delivers data in bursts. The CPU must (1) tell the device what to do, (2) learn when the device is ready, and (3) move the data, and it should do this while losing as few cycles as possible.

**Where it fits.** Topic 3 introduced buses and interrupt handling for the processor; Topic 8 (memory organisation) and Topics 9 to 13 (operating systems) build on the transfers described here: a page fault is served by a disk transfer, and the process states *waiting* and *ready* are driven by I/O completion.

**Prerequisites.** Bus architecture and interrupt handling (Topic 3), the CPU time equation (Topic 1), the instruction cycle.

**Scope (core).** Programmed I/O, interrupt-driven I/O and DMA; device controllers, status registers, buffering and data transfer; CPU overhead and throughput comparison; the lifecycle of an I/O operation. Items marked *(supplementary)* go beyond the breakdown.

```mermaid
flowchart TD
  IO["I/O transfer techniques"] --> HW["Hardware interface"]
  IO --> M["Transfer methods"]
  IO --> BF["Buffering"]
  IO --> LC["Lifecycle"]
  HW --> HW1["device controller"]
  HW --> HW2["status, control, data registers"]
  HW --> HW3["memory-mapped or port-mapped"]
  M --> M1["programmed I/O (polling)"]
  M --> M2["interrupt-driven I/O"]
  M --> M3["DMA"]
  BF --> BF1["single, double, circular"]
  LC --> LC1["request to completion"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Device controller and its registers

**Definition.** A **device controller** (or I/O interface, adapter) is the electronic circuit between the system bus and a peripheral device. It hides the device's electrical and timing details behind a small set of **registers** that the CPU can read and write. The **device driver** is the operating-system software that talks to those registers.

**Intuition.** The controller is the receptionist of the device: the CPU leaves commands at the desk, asks the receptionist how things are going, and collects or hands over the data there.

**Purpose.** (1) Convert between the device's signals and the bus protocol; (2) buffer data to bridge speed differences; (3) report status and errors; (4) let one simple CPU interface serve many different devices.

**The registers of a typical controller.**

| Register | Direction | Content |
|---|---|---|
| **Status register** | CPU reads | flag bits: **READY / DONE** (data available or operation finished), **BUSY**, **ERROR**, sometimes interrupt-pending |
| **Control (command) register** | CPU writes | start command, direction (read or write), interrupt-enable bit, mode |
| **Data register / buffer** | read or write | the word (or block) being transferred |

**Addressing the registers.**

- **Memory-mapped I/O:** controller registers occupy ordinary addresses in the memory address space; the CPU uses normal load and store instructions (and so any addressing mode). Simple, no special instructions; costs part of the address space.
- **Port-mapped (isolated) I/O:** a separate I/O address space reached with special instructions (for example `IN` and `OUT` on x86). The address space of memory is not used up, but extra instructions and a control line (memory versus I/O) are needed.

```mermaid
flowchart LR
  CPU["CPU"] <--> BUS["System bus<br/>address, data, control"]
  MEM["Main memory"] <--> BUS
  BUS <--> C["Device controller"]
  C --- SR["status register"]
  C --- CR["control register"]
  C --- DR["data register / buffer"]
  C <--> D["Device<br/>keyboard, disk, network"]
```

*Reading the diagram.* The CPU never talks to the device directly: it reads and writes the three registers over the system bus, and the controller drives the device. With memory-mapped I/O these registers simply have addresses.

**Types of devices (by transfer unit).** *Character devices* move a stream of bytes (keyboard, mouse, serial port); *block devices* move fixed-size blocks and allow random access (disk, SSD); *network devices* move packets. The unit size matters for the choice of transfer method.

**Practical relevance.** Every driver is, at the lowest level, a sequence of reads and writes to these registers.

### 2.2 Status, handshake and the readiness problem

**Definition.** A **handshake** is the agreement by which the CPU and a device coordinate a transfer. In **status-based synchronisation** the controller sets a READY flag when it can accept or supply data, and the CPU must test that flag before transferring.

**Intuition.** Do not read the mailbox until the flag is up; do not put in a new letter while the old one is still there.

**Working (input from a keyboard).** (1) The user presses a key: the controller puts the code in the data register and sets READY. (2) The CPU observes READY, reads the data register. (3) The read clears READY, so the same key is not read twice. (4) If a second key arrives before the first was read, the controller sets an **overrun** error (data lost).

```mermaid
stateDiagram-v2
  [*] --> IDLE
  IDLE --> BUSY: CPU writes command
  BUSY --> READY: data available or done
  BUSY --> ERROR: device fault
  READY --> IDLE: CPU reads data, flag cleared
  READY --> ERROR: new data before read (overrun)
  ERROR --> IDLE: CPU clears error
```

*Reading the diagram.* The states of a simple controller as seen through its status register. The three transfer methods differ only in *how the CPU finds out* that the controller has entered READY and *who moves the data*.

### 2.3 Programmed I/O (polling)

**Definition.** In **programmed I/O (PIO)** the CPU itself performs the whole transfer under program control: it repeatedly **polls** the status register until the device is ready, and then moves each data word between the data register and a CPU register (and memory).

**Intuition.** Standing at the door, asking "ready? ready? ready?" until the answer is yes.

**Purpose and use.** Simplest to design: no extra hardware, deterministic timing. Used for very simple or very fast, short transfers and in small embedded systems.

**Working.**

```text
issue command to the control register
repeat: read the status register       <- the polling loop
until READY (or ERROR)
transfer one word: read or write the data register
if more words remain: go back to polling
```

**Properties.** The CPU is **busy-waiting**: it executes useful instructions only between polls, so almost all of the waiting time is wasted. Every word passes through the CPU. The CPU is tied up for the whole transfer, so no other program can run.

```mermaid
flowchart TD
  A["Issue command to device"] --> B["Read status register"]
  B --> C{"READY?"}
  C -->|no| B
  C -->|yes| D["Transfer one word through the CPU"]
  D --> E{"More words?"}
  E -->|yes| B
  E -->|no| F["Done"]
```

*Reading the diagram.* The loop B-C-B is the wasted time; on a slow device it executes millions of times per useful transfer.

### 2.4 Interrupt-driven I/O

**Definition.** In **interrupt-driven I/O** the CPU starts the operation and then continues with other work. When the device becomes ready, its controller raises an **interrupt request (IRQ)**; the CPU finishes the current instruction, saves its state and runs the device's **interrupt service routine (ISR)**, which moves the data (one word or one unit) and returns to the interrupted program.

**Intuition.** Give the supplier your phone number and get on with your job; take the call when it comes.

**Purpose.** Removes the polling waste: CPU time is spent only when the device actually needs service, so other programs run while the device works.

**Working.**

1. The driver writes the command and sets the **interrupt-enable** bit in the control register, then the scheduler runs another process.
2. The device completes a unit and sets READY; the controller raises IRQ.
3. After the current instruction, the CPU (if interrupts are enabled and the priority is high enough) **acknowledges**, saves the program counter and status, and jumps to the ISR through the **interrupt vector** (an address table indexed by the interrupt number; Topic 3).
4. The ISR identifies the device (if several share a line it polls their status registers, or the vector identifies it), transfers the data, clears the request, and executes **return from interrupt**, restoring the saved state.

**Key properties.**

- **Overhead per interrupt:** saving and restoring registers, vectoring, the handler body, and cache and pipeline disturbance: hundreds of cycles.
- **Priorities and masking:** a higher-priority interrupt may preempt a lower-priority ISR; interrupts can be *masked* (disabled) during critical sections.
- **Interrupt latency:** the time from IRQ to the first ISR instruction (waiting for the current instruction, finishing a masked section, saving state).
- Every unit still passes through the CPU, so interrupt-driven I/O at high data rates can consume most of the processor.

```mermaid
sequenceDiagram
  participant P as Running program
  participant C as CPU
  participant D as Device controller
  P->>D: driver starts operation, enables interrupt
  Note over P: CPU runs other work
  D-->>C: IRQ (device READY)
  C->>C: finish instruction, save PC and status
  C->>D: acknowledge, vector to ISR
  C->>D: ISR reads data register
  C->>P: return from interrupt, restore state
```

*Reading the diagram.* The CPU is interrupted only at the moment of data availability. The cost is the save/restore sequence, paid once per interrupt.

### 2.5 Direct Memory Access (DMA)

**Definition.** **Direct memory access (DMA)** is a transfer technique in which a special **DMA controller (DMAC)** moves a whole block of data between a device and main memory **without involving the CPU in each word**. The CPU only sets up the transfer and is interrupted once, at the end.

**Intuition.** The supplier's truck unloads directly into the warehouse by itself; the worker signs the delivery note at the end.

**Purpose.** To remove the per-word CPU cost that limits polling and interrupts for fast block devices (disks, network cards, graphics).

**The DMA controller's registers.** (1) **Memory address register**: where in memory the block starts, incremented after each word; (2) **word (byte) count register**: how much remains, decremented after each word; (3) **control/status register**: direction (device to memory or memory to device), start, interrupt enable, done and error flags.

**Working (read from a device).**

1. **CPU setup:** the driver writes the memory address, the count and the direction into the DMAC and starts the device (about one thousand cycles in the model of Section 5).
2. The CPU continues with other work.
3. When the device has data, it raises **DMA request (DREQ)** to the DMAC.
4. The DMAC asks the CPU for the bus (**bus request / HOLD**); the CPU finishes its bus cycle and **grants** the bus (**bus grant / HLDA**), becoming idle on the bus.
5. The DMAC acts as **bus master**: it puts the memory address on the bus and moves the word between the device and memory, then increments the address and decrements the count.
6. Steps 3 to 5 repeat until the count reaches zero; the DMAC then raises **one completion interrupt**.
7. The ISR checks the status, handles errors and wakes the process waiting for the data.

**Transfer modes.**

| Mode | Behaviour | Effect |
|---|---|---|
| **Burst (block) mode** | DMAC keeps the bus for the whole block | fastest transfer, but the CPU is locked out of the bus for the duration |
| **Cycle stealing** | DMAC takes the bus for one word, then gives it back | CPU slowed slightly (it loses single bus cycles); common choice |
| **Transparent (hidden)** | DMAC uses the bus only when the CPU is not using it (for example during internal operations) | no CPU slowdown, needs hardware support and is slower |

**Properties.** CPU involvement is **per block, not per word**; memory bandwidth is shared between CPU and DMA (**bus contention**); the memory addresses used must be **physical** and pinned (an OS issue); caches must be kept consistent with the data DMA wrote *(supplementary: cache coherence, bounce buffers, scatter-gather lists, I/O channels and I/O processors)*.

```mermaid
sequenceDiagram
  participant CPU as CPU
  participant DMA as DMA controller
  participant DEV as Device
  participant MEM as Memory
  CPU->>DMA: set address, count, direction, then start
  Note over CPU: CPU runs other programs
  DEV->>DMA: DREQ (data ready)
  DMA->>CPU: bus request
  CPU-->>DMA: bus grant
  DMA->>MEM: write word at address, address+1, ...
  Note over DMA: repeat until count = 0
  DMA->>CPU: completion interrupt
  CPU->>CPU: ISR: check status, wake process
```

*Reading the diagram.* Two interactions with the CPU only: the setup at the beginning and the interrupt at the end; in between the DMAC borrows the bus word by word (cycle stealing) or in one burst.

### 2.6 Buffering

**Definition.** A **buffer** is an area of memory (or controller storage) that holds data while it moves between a producer and a consumer working at different speeds or in different unit sizes. **Buffering** is the use of buffers in I/O.

**Intuition.** A water tank between a slow tap and a fast bucket: the tap fills it continuously, the bucket takes from it whenever it wants.

**Purpose.** (1) **Speed mismatch** between device and CPU; (2) **granularity mismatch** (the device delivers 512-byte blocks, the program reads a character); (3) **smoothing of bursts**; (4) **overlapping** I/O with computation; (5) **copy semantics** (the program may change its data after the write call returns).

**Types.**

- **No buffering:** read a block, compute, read the next: the device and CPU alternate, never overlap.
- **Single buffering:** one system buffer. While the program works on block $i$ (copied to its own area), the device fills the buffer with block $i+1$.
- **Double buffering:** two buffers; the device fills one while the program works directly on the other, then they swap.
- **Circular (ring) buffering:** $n$ buffers in a ring for producer-consumer streams (keyboard input, network packets); the producer advances a head pointer, the consumer a tail pointer.
- *(Supplementary)* **Spooling:** a disk file used as a buffer for a slow dedicated device such as a printer.

**Timing model (derived in Section 4.3).** With $T$ the time for the device to supply one block, $C$ the CPU processing time per block, and $M$ the time to copy the buffer to the user area:

| Scheme | Time per block (many blocks) |
|---|---|
| No buffering | $T+C$ |
| Single buffer | $\max(T,C)+M$ |
| Double buffer | $\max(T,C)$ |

```mermaid
flowchart LR
  DEV["Device"] --> B1["Buffer 1"]
  DEV --> B2["Buffer 2"]
  B1 --> CPU["Program"]
  B2 --> CPU
  CPU -. "swap roles when full and empty" .-> DEV
```

*Reading the diagram.* Double buffering: while the device fills one buffer the program consumes the other; the buffers swap after each block, so reading and processing overlap.

### 2.7 The lifecycle of an I/O operation

**Definition.** The **lifecycle** of an I/O operation is the sequence of steps from the user program's request to the moment it can use the result.

**The steps (read from a disk, DMA-based).**

1. **User request:** the program calls a library function (`read`), which makes a **system call**; the CPU enters kernel mode.
2. **I/O subsystem:** the kernel checks the arguments and permissions, and looks in its **buffer cache** for the data. If it is there (a hit) the data is copied and the call returns at once.
3. **Block and schedule:** otherwise the kernel puts the calling process in the **waiting (blocked)** state and the scheduler runs another process (Topic 9).
4. **Device driver:** the driver translates the request into controller commands: writes the **command** to the control register (and, for DMA, programs the DMAC with address, count and direction).
5. **Device operation:** the controller operates the hardware (the disk seeks and rotates); the status register shows BUSY.
6. **Data transfer:** data flows into the controller buffer and then to memory by PIO, interrupts or DMA.
7. **Completion interrupt:** the controller (or DMAC) raises an interrupt; the **ISR** checks the status and error flags, acknowledges the device.
8. **Wake-up:** the driver marks the request complete; the kernel moves the process from *waiting* to *ready* (Topic 9).
9. **Return:** when the process is scheduled it continues; the kernel may copy the data from the system buffer to the user area, and the system call returns with the result or an error code.

```mermaid
sequenceDiagram
  participant U as User program
  participant K as Kernel I/O subsystem
  participant DR as Device driver
  participant C as Controller and device
  U->>K: read() system call
  K->>K: check buffer cache, block the process
  K->>DR: queue request
  DR->>C: write command (and DMA setup)
  Note over U,K: other processes run
  C->>C: seek, read, transfer data
  C-->>DR: completion interrupt
  DR->>K: request done, status OK
  K->>U: copy data, process ready again, return
```

*Reading the diagram.* The user program sees one blocking call; underneath, the request travels down through kernel and driver to the controller, and the completion interrupt travels back up. The process is *waiting* from the system call until the interrupt handler marks it ready.

### 2.8 CPU overhead and throughput

**Definitions.** **CPU overhead** is the fraction of CPU cycles consumed by I/O activity; **throughput** (transfer rate) is the data moved per second; **device utilisation** is the fraction of time the device is busy transferring. The methods are compared by how much CPU overhead they need to sustain a given throughput, and by the maximum throughput they can sustain.

| Property | Programmed I/O | Interrupt-driven | DMA |
|---|---|---|---|
| Who finds out the device is ready | CPU polls | device interrupts CPU | DMAC handles it; one interrupt at the end |
| Who moves each word | CPU | CPU (in the ISR) | DMAC |
| CPU during device wait | busy-waiting | free for other work | free for other work |
| CPU cost per unit | one poll (and repeated polls) | one interrupt (hundreds of cycles) | none per unit; setup and completion per block |
| Best for | simple, fast, short or dedicated transfers | slow or sporadic devices | high-rate block devices |
| Extra hardware | none | interrupt controller | DMA controller |

The formulas are derived in Section 4 and evaluated with the model of Section 5.

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why polling wastes time, and when it does not

For a device producing data at rate $R$ bytes per second in units of $u$ bytes, the CPU must poll at least $R/u$ times per second or data is lost (overrun). Each poll costs $c_{poll}$ cycles *whether or not data is there*, so the polling overhead is **independent of whether the device is active**: a disk that is idle 95 percent of the time still has to be polled at its full rate. Polling is therefore efficient only when the device is almost always busy and the poll is cheap (a short loop), or when the CPU has nothing else to do.

### 3.2 Why interrupts win for sporadic devices and lose for saturated ones

An interrupt costs $c_{int}$ cycles, more than a poll ($c_{int}>c_{poll}$) because of state saving and vectoring, but it is paid **only when the device is ready**. So with active fraction $a$ (the fraction of time the device really delivers data):

$$\text{interrupts are cheaper than polling} \iff a\,c_{int}<c_{poll}\iff a<\frac{c_{poll}}{c_{int}}$$

A mouse or keyboard, active a tiny fraction of the time, is far cheaper with interrupts. A device that is busy nearly 100 percent of the time and delivers a unit every few microseconds is cheaper (per unit) to poll; both are then too expensive and DMA is the answer.

### 3.3 Why DMA is cheaper

DMA replaces $N/u$ per-unit events by **two** events per block of $B$ bytes: one setup (about $c_{setup}$ cycles) and one completion interrupt ($c_{done}$ cycles). The CPU cost per byte falls from $c_{int}/u$ to $(c_{setup}+c_{done})/B$. For $u=16$ bytes and $B=8192$ bytes with the model costs this is $600/16=37.5$ cycles per byte against $1500/8192\approx0.18$ cycles per byte: a factor of about 200.

DMA is **not free**: the DMAC competes with the CPU for the memory bus. If the memory can deliver $W$ bytes per second and the device streams at $R$, DMA occupies the fraction $R/W$ of the bandwidth (cycle stealing). It is also not worth it for tiny transfers: for a one-byte block the setup cost exceeds the cost of a single interrupt (Section 5.1: mouse and keyboard rows).

### 3.4 Interrupt-driven I/O in detail

- **Single interrupt line and several devices:** the CPU needs to find which device interrupted: by **polling** the devices' status registers in priority order, by a **daisy chain** where the acknowledge signal passes from device to device and the first requester puts its vector on the bus, or by a **priority interrupt controller**.
- **Nested interrupts:** while a low-priority ISR runs, a higher-priority interrupt may suspend it; each level saves its own state on the stack.
- **ISR design:** keep it short (do the minimum: move the data, acknowledge the device) and defer the rest to a lower-priority "bottom half".
- **Lost interrupts:** if a device raises a new request before the previous one was acknowledged, the second may be lost, so the ISR must read all pending work.

### 3.5 Choosing a transfer method (summary)

```mermaid
flowchart TD
  Q["Which transfer method?"] --> A{"Data rate high<br/>and block-oriented?"}
  A -->|yes| DMA["DMA"]
  A -->|no| B{"Device active<br/>only sometimes?"}
  B -->|yes| INT["Interrupt-driven"]
  B -->|no| C{"CPU has nothing else to do<br/>or timing must be exact?"}
  C -->|yes| PIO["Programmed I/O"]
  C -->|no| INT
```

*Reading the diagram.* A simplified decision rule. Real systems mix methods: a disk uses DMA for the block and an interrupt for completion; a keyboard uses interrupts per key; a boot loader or tiny microcontroller may poll.

## 4. Mathematical Foundations and Derivations

### 4.1 Polling overhead and the required polling rate

Let $R$ be the device data rate (bytes/s), $u$ the bytes obtained per successful poll, $f$ the CPU clock (cycles/s) and $c_{poll}$ the cycles per poll. To avoid overrun the CPU must poll at least $R/u$ times per second, so

$$\text{overhead}_{poll}=\frac{(R/u)\,c_{poll}}{f}\qquad\text{(fraction of CPU cycles)}$$

*Symbols:* $R/u$ = polls per second; $c_{poll}$ = cycles per poll including the loop branch; $f$ = clock rate. *Assumption:* polling at exactly the data-unit rate; polling at a lower rate loses data and a higher rate wastes cycles. *Example:* a floppy at $R=50{,}000$ B/s with $u=2$ bytes, $c_{poll}=400$, $f=500$ MHz: $\dfrac{25{,}000\times400}{500\times10^6}=0.02=2\%$.

### 4.2 Interrupt and DMA overhead

With active fraction $a$ and per-interrupt cost $c_{int}$:

$$\text{overhead}_{int}=\frac{a\,(R/u)\,c_{int}}{f},\qquad\text{overhead}_{DMA}=\frac{a\,(R/B)\,(c_{setup}+c_{done})}{f}$$

where $B$ is the DMA block size in bytes, $c_{setup}$ the cycles to program the DMAC and $c_{done}$ the cycles of the completion interrupt. *Derivation:* the number of events per second is the number of units (or blocks) delivered per second while active, $a R/u$ (or $aR/B$), and each costs a fixed number of cycles; dividing by $f$ gives a fraction. *Break-even of interrupts versus polling:* equate the two overheads: $a\,c_{int}=c_{poll}$ gives $a^*=c_{poll}/c_{int}$ (Section 3.2). With $c_{poll}=400$ and $c_{int}=600$, $a^*=\frac23$: interrupts win when the device is active less than two-thirds of the time.

*Maximum rate with a fully dedicated CPU* (every cycle goes to the transfer): $R_{max}=\dfrac{f}{c}\,u$ where $c$ is the cycles per unit. For $u=16$, $f=500$ MHz: polling ($c=400$) gives $20$ MB/s; interrupts ($c=600$) give $13.3$ MB/s. DMA is not limited by CPU cycles but by the device and the memory bus.

### 4.3 Buffering: derivation of the per-block times

Notation: $T$ = time for the device to deliver a block, $C$ = CPU compute time per block, $M$ = time to copy from the system buffer to the user area; $k$ blocks.

- **No buffering:** read and compute strictly alternate: $T+C$ per block, so $k(T+C)$ in total.
- **Single buffering:** the copy of block $i$ into the user area can only start when block $i$ is fully read and the user area is free (the compute on block $i-1$ finished). After the copy, the device may refill the buffer (duration $T$) *while* the CPU computes (duration $C$) on the copy. The next copy therefore starts after $\max(T,C)$, and the period is $M+\max(T,C)$.
- **Double buffering:** the program works directly in one buffer while the device fills the other, so no copy is needed and the two activities overlap completely: period $\max(T,C)$.

*Check (program 5.3), $T=10$, $C=6$, $M=1$:* per-block times approach $16$, $11$ and $10$ as $k$ grows (the simulation gives $16.00$, $11.01$ and $10.01$ at $k=1000$; for one block alone single buffering is slower, $17$, because it adds the copy and has nothing to overlap). *Compute-bound case:* $T=4$, $C=9$: single $\max(4,9)+1=10$, double $\max(4,9)=9$; simulation gives $10.00$ and $9.00$. *Interpretation:* buffering helps most when $T$ and $C$ are of similar size; the speed-up of double over none is $\dfrac{T+C}{\max(T,C)}\le2$.

### 4.4 DMA bus occupation

If the DMAC moves one $w$-byte word per stolen bus cycle and the device streams at $R$ bytes/s, the DMAC steals $R/w$ bus cycles per second. For the disk of Section 5 ($R=4$ MB/s, $w=4$ bytes): $10^6$ stolen cycles per second, i.e. $0.2\%$ of a 500 MHz bus-cycle budget. The CPU slow-down is the fraction of stolen cycles that would otherwise have been used by the CPU, never more than $\dfrac{R/w}{f_{bus}}$.

### 4.5 Elapsed time and CPU time of one block transfer

Elapsed time of a disk read of $n$ bytes: $t_{lat}+n/R$ (positioning latency plus streaming time) for all three methods, if the CPU keeps up. What differs is the **CPU time**: PIO $=t_{lat}+n/R$ (all of it), interrupt-driven $=c_{cmd}+(n/u)\,c_{int}$ cycles, DMA $=c_{cmd}+c_{setup}+c_{done}$ cycles plus stolen cycles $n/w$. For $n=4096$ (program 5.2): PIO $3{,}012{,}000$ cycles, interrupts $200+256\times600=153{,}800$, DMA $200+1000+500=1{,}700$ plus $1{,}024$ stolen cycles $=2{,}724$.

## 5. Executable Models

All programs use only the standard library. The numbers are a model with stated costs, not measurements of a real machine; the point is the *relationships* between the methods.

### 5.1 CPU overhead of polling, interrupts and DMA

Model: 500 MHz CPU; one poll 400 cycles; one interrupt 600 cycles; DMA setup 1000 cycles plus a 500-cycle completion interrupt.

```python
CLOCK = 500e6            # CPU clock, cycles per second
POLL = 400               # cycles for one status poll plus branch
ISR = 600                # cycles per interrupt service
DMA_SETUP = 1000         # cycles to program the DMA controller
DMA_DONE = 500           # cycles for the completion interrupt

# name: (rate B/s, bytes per transfer unit, DMA block bytes,
#        fraction of time the device is active)
devices = {
    "mouse":    (240,     1,      1,      1.00),
    "keyboard": (10,      1,      1,      1.00),
    "floppy":   (50_000,  2,      512,    1.00),
    "disk":     (4e6,     16,     8192,   1.00),
    "disk 5%":  (4e6,     16,     8192,   0.05),
}

def pct(cycles_per_s):
    return 100 * cycles_per_s / CLOCK

def polling(rate, unit, active):
    """Must poll fast enough to catch every unit, even when idle."""
    return pct((rate / unit) * POLL)

def interrupts(rate, unit, active):
    """One interrupt per unit, only while the device is active."""
    return pct(active * (rate / unit) * ISR)

def dma(rate, block, active):
    return pct(active * (rate / block) * (DMA_SETUP + DMA_DONE))

print(f"{'device':<10}{'poll %':>10}{'intr %':>10}{'DMA %':>10}")
for name, (rate, unit, block, act) in devices.items():
    p = polling(rate, unit, act)
    i = interrupts(rate, unit, act)
    d = dma(rate, block, act)
    print(f"{name:<10}{p:>10.4f}{i:>10.4f}{d:>10.4f}")

# Max sustainable rate if the CPU did nothing else (16-byte units)
print()
print("max rate, 16 B per transfer, CPU fully dedicated:")
print(f"  polling   : {CLOCK / POLL * 16 / 1e6:.1f} MB/s")
print(f"  interrupts: {CLOCK / ISR * 16 / 1e6:.1f} MB/s")
```

Output:

```text
device        poll %    intr %     DMA %
mouse         0.0192    0.0288    0.0720
keyboard      0.0008    0.0012    0.0030
floppy        2.0000    3.0000    0.0293
disk         20.0000   30.0000    0.1465
disk 5%      20.0000    1.5000    0.0073

max rate, 16 B per transfer, CPU fully dedicated:
  polling   : 20.0 MB/s
  interrupts: 13.3 MB/s
```

*Reading the table.* Polling costs the same whether or not the disk is active (20 percent in both disk rows); interrupts scale with the active fraction (30 percent when always active, 1.5 percent at 5 percent activity); DMA stays below 0.15 percent for the disk. For the mouse and keyboard, with one-byte "blocks", DMA is *worse* than polling because the setup cost is not amortised over a block.

### 5.2 One 4 KB disk read, three ways

```python
CLOCK = 500e6                  # 500 MHz: 2 ns per cycle
NS = 1e9 / CLOCK
CMD = 200                      # cycles to issue a device command
ISR = 600                      # cycles per interrupt service
SETUP, DONE = 1000, 500        # DMA setup, DMA completion interrupt
LATENCY_US = 5000              # seek + rotation before data flows
NBYTES, RATE, UNIT = 4096, 4e6, 16
XFER_US = NBYTES / RATE * 1e6  # time the data takes to stream
UNITS = NBYTES // UNIT
WORDS = NBYTES // 4            # 32-bit words moved by DMA

def us(cycles):
    return cycles * NS / 1000

# --- programmed I/O: CPU is busy for the whole operation ---
elapsed_pio = LATENCY_US + XFER_US
busy_pio = elapsed_pio * 1000 / NS           # cycles, all of them

# --- interrupt-driven: CPU free until a unit arrives ---
busy_int = CMD + UNITS * ISR
elapsed_int = LATENCY_US + XFER_US           # device is the limit

# --- DMA: CPU programs the controller, then is free ---
steal = WORDS * 1                  # 1 stolen cycle per word
busy_dma = CMD + SETUP + DONE
elapsed_dma = LATENCY_US + XFER_US

print(f"disk read of {NBYTES} B: latency {LATENCY_US} us, "
      f"stream {XFER_US:.0f} us")
print(f"{'method':<12}{'elapsed us':>11}{'CPU cycles':>12}"
      f"{'CPU busy %':>12}")
rows = [("polling", elapsed_pio, busy_pio),
        ("interrupt", elapsed_int, busy_int),
        ("DMA", elapsed_dma, busy_dma + steal)]
for name, el, busy in rows:
    print(f"{name:<12}{el:>11.0f}{busy:>12,.0f}"
          f"{100 * us(busy) / el:>12.2f}")
print(f"(DMA = {busy_dma:,} cycles of CPU work + {steal:,} "
      "stolen bus cycles)")
assert abs(busy_pio - 3_012_000) < 1
assert busy_int == 200 + 256 * 600 == 153_800
assert busy_dma + steal == 1_700 + 1_024

# Lifecycle of one DMA read as a time-ordered event list
t = 0.0
events = []
def ev(actor, text, dt_us=0.0):
    global t
    t += dt_us
    events.append((t, actor, text))
ev("CPU", "driver writes command to disk controller", us(CMD))
ev("CPU", "driver programs DMA: address, count, direction",
   us(SETUP))
ev("CPU", "returns to other work (process blocked)")
ev("DISK", "seek and rotate to the sector", LATENCY_US)
ev("DMA", f"streams {NBYTES} B to memory (cycle stealing)",
   XFER_US)
ev("DMA", "raises completion interrupt")
ev("CPU", "ISR: check status, wake the blocked process", us(DONE))
for tm, who, txt in events:
    print(f"{tm:>9.1f} us  {who:<5}{txt}")
```

Output:

```text
disk read of 4096 B: latency 5000 us, stream 1024 us
method       elapsed us  CPU cycles  CPU busy %
polling            6024   3,012,000      100.00
interrupt          6024     153,800        5.11
DMA                6024       2,724        0.09
(DMA = 1,700 cycles of CPU work + 1,024 stolen bus cycles)
      0.4 us  CPU  driver writes command to disk controller
      2.4 us  CPU  driver programs DMA: address, count, direction
      2.4 us  CPU  returns to other work (process blocked)
   5002.4 us  DISK seek and rotate to the sector
   6026.4 us  DMA  streams 4096 B to memory (cycle stealing)
   6026.4 us  DMA  raises completion interrupt
   6027.4 us  CPU  ISR: check status, wake the blocked process
```

*Reading the output.* The disk needs 6024 microseconds in all three cases (positioning 5000 plus streaming 1024), but the CPU is used for 100 percent of that time with polling, 5.1 percent with interrupts and 0.09 percent with DMA. The event list is the lifecycle of the DMA case in time order: command, DMA setup, the CPU leaves for other work, the device does its job, the DMAC streams the data, and the completion interrupt wakes the process.

### 5.3 Single versus double buffering

```python
def no_buffer(k, T, C):
    """Read a block, compute on it, strictly one after the other."""
    return k * (T + C)

def single_buffer(k, T, C, M):
    """One system buffer: read i, move it to the user area (M), then
    compute i while read i+1 refills the free buffer."""
    read_end, comp_end = T, 0.0      # first read occupies [0, T]
    for _ in range(k):
        move_start = max(read_end, comp_end)   # user area is free
        move_end = move_start + M
        read_end = move_end + T            # next read starts now
        comp_end = move_end + C
    return comp_end

def double_buffer(k, T, C):
    """Two buffers: the device fills one while the CPU computes on
    the other (no copy needed)."""
    comp_ends, dev_free, comp_end = [], 0.0, 0.0
    for i in range(k):
        buf_free = comp_ends[i - 2] if i >= 2 else 0.0
        start = max(dev_free, buf_free)    # device, buffer free
        dev_free = start + T                   # read i ends here
        comp_end = max(dev_free, comp_end) + C
        comp_ends.append(comp_end)
    return comp_end

T, C, M = 10.0, 6.0, 1.0
print(f"T(read)={T}, C(compute)={C}, M(move)={M}")
print(f"{'blocks':>7}{'none':>8}{'single':>8}{'double':>8}"
      "   (time per block)")
for k in (1, 10, 100, 1000):
    print(f"{k:>7}{no_buffer(k, T, C) / k:>8.2f}"
          f"{single_buffer(k, T, C, M) / k:>8.2f}"
          f"{double_buffer(k, T, C) / k:>8.2f}")
print("limits: none", T + C, "| single", max(T, C) + M,
      "| double", max(T, C))
T2, C2, k = 4.0, 9.0, 1000
print("compute-bound (T=4, C=9), 1000 blocks:")
print(f"  single {single_buffer(k, T2, C2, M) / k:.2f} "
      f"(limit {max(T2, C2) + M}),"
      f" double {double_buffer(k, T2, C2) / k:.2f} "
      f"(limit {max(T2, C2)})")
```

Output:

```text
T(read)=10.0, C(compute)=6.0, M(move)=1.0
 blocks    none  single  double   (time per block)
      1   16.00   17.00   16.00
     10   16.00   11.60   10.60
    100   16.00   11.06   10.06
   1000   16.00   11.01   10.01
limits: none 16.0 | single 11.0 | double 10.0
compute-bound (T=4, C=9), 1000 blocks:
  single 10.00 (limit 10.0), double 9.00 (limit 9.0)
```

*Reading the output.* Per-block times converge to $T+C=16$, $\max(T,C)+M=11$ and $\max(T,C)=10$ as the number of blocks grows; in the compute-bound case they converge to $10$ and $9$. The first block is slower with single buffering because there is nothing yet to overlap.

## 6. Worked Examples

### Example 1: Polling overhead of a floppy and a hard disk

**Problem.** A 500 MHz CPU polls with 400 cycles per poll. A floppy transfers 50 KB/s in 2-byte units; a hard disk transfers 4 MB/s in 16-byte units. Find the fraction of CPU time spent polling if each device must be polled continuously. **Given:** $f=500\times10^6$, $c_{poll}=400$. **Concept:** overhead $=(R/u)\,c_{poll}/f$ (Section 4.1).

**Solution.** *Floppy:* $R/u=50{,}000/2=25{,}000$ polls/s; cycles $=25{,}000\times400=10^7$ per second; overhead $=10^7/(5\times10^8)=2\%$. *Disk:* $R/u=4\times10^6/16=250{,}000$ polls/s; cycles $=10^8$; overhead $=20\%$. **Interpretation:** the floppy is tolerable; a fast disk would take a fifth of the CPU just for polling, and a faster device would saturate the CPU: polling does not scale.

### Example 2: Interrupt versus polling for a mostly idle disk

**Problem.** The disk of Example 1 is actually transferring only 5 percent of the time. Interrupt service costs 600 cycles. Compare polling and interrupts. **Solution.** Polling must still run at the full rate: $20\%$. Interrupts occur only when data is delivered: $0.05\times250{,}000\times600=7.5\times10^6$ cycles/s $\Rightarrow1.5\%$. Break-even: $a^*=c_{poll}/c_{int}=400/600=0.667$, and $a=0.05<0.667$, so interrupts win by a factor of $20/1.5\approx13$. If the disk were 100 percent active, interrupts would cost $30\%$, more than polling's $20\%$. **Interpretation:** the choice depends on the activity pattern, and neither is acceptable for a saturated fast device, which motivates DMA.

### Example 3: DMA for the same disk

**Problem.** The disk is accessed in blocks of 8 KB; DMA setup is 1000 cycles and completion 500 cycles. Find the CPU overhead at 4 MB/s (always active). **Solution.** Blocks per second $=4\times10^6/8192=488.3$; cycles $=488.3\times1500=7.32\times10^5$ per second; overhead $=7.32\times10^5/5\times10^8=0.1465\%$. Compared with interrupts (30 percent) that is about 200 times less. **Interpretation:** the per-block cost is amortised over 8192 bytes.

### Example 4: Timing of a complete 4 KB disk read

**Problem.** For a 4096-byte read with 5 ms positioning latency and 4 MB/s streaming, find the CPU time with each method (500 MHz, costs of Section 5.1; command write 200 cycles; 16-byte units; 4-byte DMA words, one stolen cycle per word). **Solution.** Streaming time $=4096/4\times10^6=1.024$ ms; elapsed $=6.024$ ms for all methods. *Polling:* the CPU spins for the whole 6.024 ms $=3{,}012{,}000$ cycles ($100\%$). *Interrupts:* $200+256\text{ units}\times600=153{,}800$ cycles ($5.1\%$). *DMA:* $200+1000+500=1700$ cycles plus $4096/4=1024$ stolen cycles $=2724$ cycles ($0.09\%$). Ratio polling : interrupts : DMA $\approx1100:56:1$.

### Example 5: Maximum transfer rate and the saturation point

**Problem.** What is the highest rate a 500 MHz CPU can sustain by polling or interrupts in 16-byte units? **Solution.** Polling: $500\times10^6/400\times16=20$ MB/s. Interrupts: $500\times10^6/600\times16=13.3$ MB/s. Even with the CPU doing nothing else these methods cap the transfer rate; a 40 MB/s network card cannot be served by either, which is why DMA is used. **Interpretation:** the cap is set by CPU cycles per unit, not by the device.

### Example 6: Buffering numbers

**Problem.** Each block takes $T=10$ ms to read, $C=6$ ms to process and $M=1$ ms to copy. Find the time per block with no, single and double buffering. **Solution.** No buffering: $T+C=16$ ms. Single: $\max(10,6)+1=11$ ms (the device refills the buffer during processing; the copy cannot overlap). Double: $\max(10,6)=10$ ms. For 1000 blocks the totals are about 16 s, 11 s and 10 s. **Interpretation:** with these numbers the device is the bottleneck, so double buffering reaches the device's limit of one block per 10 ms: the CPU is idle for 4 ms per block, and a faster CPU would not help.

### Example 7: Following the keyboard handshake

**Problem.** Describe how an interrupt-driven keyboard read works and what happens if the user types two keys before the CPU responds. **Solution.** Key 1: the controller stores the code in the data register, sets READY and raises IRQ. The ISR reads the data register (this clears READY), passes the character to the OS buffer, and returns. If key 2 arrives *before* the ISR read key 1, the data register would be overwritten: the controller sets the overrun error and key 1 or key 2 is lost. Remedies: a short ISR with low latency, a hardware FIFO in the controller, and priority for the keyboard interrupt.

### Example 8: Ordering the lifecycle

**Problem.** Arrange: (a) completion interrupt; (b) system call; (c) driver writes the command; (d) process marked ready; (e) process blocked; (f) data transferred; (g) kernel checks the buffer cache. **Solution.** b, g, e, c, f, a, d. The cache check precedes blocking (a hit avoids the I/O altogether); the interrupt comes after the transfer; the process becomes ready only in the interrupt-handling path.

## 7. Comparative Analysis

| Aspect | Programmed I/O | Interrupt-driven I/O | DMA |
|---|---|---|---|
| Initiation of each unit | CPU, after polling | device (IRQ) | DMAC |
| CPU while waiting | busy-waits | runs other work | runs other work |
| CPU cost | $(R/u)\,c_{poll}$ regardless of activity | $a\,(R/u)\,c_{int}$ | $a\,(R/B)\,(c_{setup}+c_{done})$ |
| Overhead in the model, 4 MB/s disk | 20% | 30% (1.5% at 5% activity) | 0.15% |
| Max rate in the model (16-byte units) | 20 MB/s | 13.3 MB/s | limited by device and memory bus |
| Latency to react | up to one polling interval | interrupt latency | per block |
| Hardware | none extra | interrupt controller | DMA controller, bus arbitration |
| Complexity | lowest | medium | highest (setup, addresses, coherence) |
| Typical devices | simple embedded I/O, boot code | keyboard, mouse, serial | disk, network, graphics, audio |

**Easily confused ideas.**

| Pair | Difference |
|---|---|
| Polling vs interrupts | CPU *asks* repeatedly vs device *tells* once |
| Interrupt-driven I/O vs DMA | interrupt per unit with the CPU moving the data vs one interrupt per block with the DMAC moving the data |
| Cycle stealing vs burst mode | the DMAC borrows single bus cycles vs holds the bus for the entire block |
| Memory-mapped vs port-mapped I/O | registers at ordinary addresses with ordinary instructions vs separate I/O space with `IN`/`OUT` |
| Single vs double buffering | one buffer plus a copy ($\max(T,C)+M$) vs two buffers worked in place ($\max(T,C)$) |
| Throughput vs CPU overhead | data per second vs share of CPU consumed to achieve it |
| Interrupt latency vs interrupt overhead | delay before the ISR starts vs total cycles consumed per interrupt |

## 8. Real-World Applications and Case Studies

| System | Method used | Why |
|---|---|---|
| Keyboard, mouse, touchpad | interrupts (or periodic polling by the USB host controller) | low data rate, sporadic events |
| Hard disk, SSD (SATA, NVMe) | DMA, with one completion interrupt per request or batch | high-rate block transfers |
| Network cards | DMA with ring buffers; interrupt coalescing or polling under heavy load | tens of Gbit/s would drown the CPU in interrupts |
| Graphics, audio | DMA from frame/sample buffers, double buffering | continuous streams, no tearing or dropouts |
| Microcontrollers (sensors, UART) | polling or interrupts | tiny systems, simple hardware, deterministic timing |
| Printers | spooling plus interrupt or DMA | slow, shared device |
| High-performance packet processing | polling (user-space drivers) | at very high packet rates the interrupt cost exceeds the polling cost: Section 3.2 applied in reverse |

**Case study: why network drivers poll under load.** At 10 Gbit/s with 64-byte packets there can be about 14 million packets per second. At 600 cycles per interrupt on a 3 GHz CPU that is already $14\times10^6\times600/(3\times10^9)\approx2.8$ CPU-seconds per second, i.e. almost three entire cores spent on interrupts. Modern drivers therefore use **interrupt coalescing** (one interrupt per batch) or switch to polling when the load is high and back to interrupts when it is low: the same break-even argument as in Example 2.

**Case study: the file read of a program.** When a program reads a file, the kernel first looks in its buffer cache; only a miss starts the lifecycle of Section 2.7. Because disk access is about $10^5$ times slower than memory, the buffer cache and read-ahead (reading the next blocks before they are asked for) are among the most effective performance mechanisms of an operating system.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Thinking polling is "free" when the device is idle. Polling cost depends on the *required polling rate*, not on whether the device has data: a disk idle 95 percent of the time still costs 20 percent of the CPU if it must be polled at its full rate (Example 2). The interrupt version costs only when work arrives.

> **Watch Out:** Saying "interrupts are always better than polling". Each interrupt costs more than a poll. For a device that is active more than $c_{poll}/c_{int}$ of the time (two-thirds in the model) per-unit interrupts cost more than polling, and at high rates both consume too much CPU; that is the reason for DMA and for interrupt coalescing.

> **Watch Out:** Believing that DMA removes the CPU entirely. The CPU still sets up each transfer, takes the completion interrupt, and loses bus cycles to cycle stealing; and for very small transfers the setup cost exceeds the cost of programmed I/O (mouse and keyboard rows in Section 5.1).

> **Watch Out:** Confusing interrupt-driven I/O with DMA. In interrupt-driven I/O the CPU still moves every unit (in the ISR) and takes one interrupt per unit; in DMA the DMAC moves the data and the CPU is interrupted once per block.

> **Watch Out:** Treating the status register as optional. Without checking READY (polling) or being told by an interrupt, the CPU reads stale data or overwrites unread data: the overrun of Example 7.

> **Watch Out:** Forgetting that a faster device does not make the transfer faster when the CPU is the bottleneck. With programmed I/O the maximum rate is $f\,u/c$ (Example 5); a faster disk gives no improvement beyond that.

> **Watch Out:** Mixing up the buffering formulas. Single buffering is $\max(T,C)+M$ (it still has the copy), double buffering $\max(T,C)$; neither is $T+C$, and neither can beat the slower of the device and the CPU.

## 10. Exam-Oriented Solved Problems

**Q1 (definitions).** Define programmed I/O, interrupt-driven I/O and DMA. *Answer.* Programmed I/O: the CPU polls the device's status register and transfers every word itself. Interrupt-driven I/O: the CPU starts the operation and does other work; the device interrupts when ready and the ISR transfers the data. DMA: a DMA controller transfers a whole block between device and memory without CPU involvement per word, and interrupts the CPU once at the end.

**Q2 (registers).** What registers does a device controller provide and what are their roles? *Answer.* Status register (READY, BUSY, ERROR flags; read by the CPU), control register (commands, direction, interrupt-enable; written by the CPU), data register or buffer (the data being transferred). They are reached by memory-mapped or port-mapped addressing.

**Q3 (polling numerical).** A device delivers 1-byte units at 100 KB/s. A poll takes 200 cycles on a 100 MHz CPU. Find the fraction of CPU time spent polling. *Solution.* Polls per second $=100{,}000/1=10^5$; cycles $=10^5\times200=2\times10^7$ per second; fraction $=2\times10^7/10^8=20\%$.

**Q4 (interrupt numerical).** The same device is interrupt-driven with 500 cycles per interrupt and is active for 10 percent of the time. Overhead? *Solution.* Interrupts per second while active $=10^5$; averaged: $0.1\times10^5=10^4$; cycles $=10^4\times500=5\times10^6$; fraction $=5\times10^6/10^8=5\%$. Break-even $a^*=200/500=0.4$; $a=0.1<0.4$, so interrupts are cheaper (5 percent versus 20 percent).

**Q5 (DMA numerical).** A DMA transfer moves 64 KB blocks; setup 2000 cycles, completion interrupt 1000 cycles; the device streams at 8 MB/s; the CPU runs at 200 MHz. Find the CPU overhead. *Solution.* Blocks per second $=8\times10^6/65{,}536=122.07$; cycles $=122.07\times3000=3.66\times10^5$; fraction $=3.66\times10^5/2\times10^8=0.183\%$.

**Q6 (cycle stealing).** A DMA device transfers 4 MB/s in 4-byte words and steals one bus cycle per word. How many cycles per second are stolen, and what fraction of a 100 MHz bus is that? *Solution.* $4\times10^6/4=10^6$ words/s, so $10^6$ stolen cycles per second, which is $10^6/10^8=1\%$ of the bus cycles.

**Q7 (DMA sequence).** Describe the steps of a DMA read. *Answer.* CPU writes address, count and direction to the DMAC and starts the device; the device raises DREQ when data is ready; the DMAC requests the bus (HOLD) and the CPU grants it (HLDA); the DMAC transfers a word to memory, increments the address, decrements the count; this repeats until the count is zero; the DMAC raises a completion interrupt; the ISR checks the status and wakes the waiting process.

**Q8 (modes).** Compare burst mode and cycle stealing. *Answer.* Burst mode holds the bus for the whole block: highest transfer rate but the CPU is blocked from memory for the duration (possible delay of interrupts and loss of real-time response). Cycle stealing interleaves single DMA bus cycles with CPU cycles: the CPU slows down slightly but is never locked out; the transfer is somewhat slower.

**Q9 (buffering).** $T=8$ ms, $C=5$ ms, $M=0.5$ ms per block. Find the time per block and for 200 blocks (large-$k$ approximation) with each scheme. *Solution.* None: $13$ ms, 2.6 s. Single: $\max(8,5)+0.5=8.5$ ms, 1.7 s. Double: $8$ ms, 1.6 s. Double buffering gives a speed-up of $13/8=1.625$ over none.

**Q10 (lifecycle).** Explain what happens from a `read()` call to its return when the data is not in the buffer cache. *Answer.* Section 2.7: system call, cache miss, process blocked, driver writes the command (and sets up DMA), device seeks and transfers, completion interrupt, ISR checks status and wakes the process (waiting to ready), the scheduler runs it again, data is copied to the user area and `read()` returns.

**Q11 (reasoning).** Why is DMA used for disks but not for keyboards? *Answer.* A disk moves large blocks at high rates, so the per-unit CPU cost of polling or interrupts would be prohibitive; DMA amortises its setup over thousands of bytes. A keyboard produces a byte occasionally; the setup cost would exceed the cost of one interrupt, so interrupt-driven I/O is cheaper (Section 5.1, keyboard row).

## 11. Independent Practice Questions

1. Distinguish programmed I/O, interrupt-driven I/O and DMA with respect to who detects readiness, who moves the data, what the CPU does while waiting and the typical devices. Explain why interrupts do not scale to a high-speed network card.
2. A 1 GHz CPU polls a status register with 250 cycles per poll. A device delivers 4-byte words at 2 MB/s. (a) Find the CPU overhead of polling. (b) If the same device uses interrupts costing 800 cycles and is active 30 percent of the time, find the overhead and decide which method is cheaper, giving the break-even active fraction. (c) Find the maximum transfer rate each method could sustain if the CPU did nothing else.
3. A DMA controller transfers 16 KB blocks from a device at 10 MB/s to memory on a 300 MHz CPU. Setup costs 1500 cycles and the completion interrupt 1000 cycles. Find the CPU overhead, and the fraction of the memory bandwidth used if the memory sustains 200 MB/s. Explain what changes if the controller uses burst mode instead of cycle stealing.
4. Draw and explain the sequence diagram of an interrupt-driven read of one character from a keyboard, from the key press until the character is in the application's buffer, naming the registers and flags involved and what happens if a second key is pressed before the first is read.
5. Block-by-block input has $T=12$ ms, $C=9$ ms and $M=2$ ms. Derive and evaluate the per-block time with no buffering, single buffering and double buffering, state which resource is the bottleneck in each case, and explain what happens to your answers if $C$ increases to 20 ms.

## 12. Quick Revision Sheet

**Definitions.**

- **Controller registers:** status (READY, BUSY, ERROR), control (command, interrupt enable), data (buffer). Memory-mapped (ordinary addresses) or port-mapped (`IN`/`OUT`).
- **PIO:** CPU polls and moves each unit. **Interrupt-driven:** device raises IRQ; ISR moves the unit. **DMA:** DMAC moves the block; one setup and one completion interrupt.
- **DMA modes:** burst (holds the bus), cycle stealing (one word at a time), transparent (when the CPU does not need the bus).
- **Buffering:** none, single, double, circular; hides speed and size mismatch.

**Formulas** ($R$ rate, $u$ unit bytes, $B$ block bytes, $f$ clock, $a$ active fraction).

| Quantity | Formula |
|---|---|
| Polling overhead | $\dfrac{(R/u)\,c_{poll}}{f}$ (independent of $a$) |
| Interrupt overhead | $\dfrac{a\,(R/u)\,c_{int}}{f}$ |
| DMA overhead | $\dfrac{a\,(R/B)\,(c_{setup}+c_{done})}{f}$ |
| Break-even, interrupts vs polling | $a^*=c_{poll}/c_{int}$ |
| Max rate (CPU-limited) | $R_{max}=\dfrac{f}{c}\,u$ |
| Stolen bus cycles | $R/w$ per second ($w$ bytes per word) |
| Buffering, time per block | none $T+C$; single $\max(T,C)+M$; double $\max(T,C)$ |

**Model results (Section 5).** 4 MB/s disk, 500 MHz: polling 20%, interrupts 30% (1.5% at 5% activity), DMA 0.15%. 4 KB read: CPU cycles 3,012,000 (PIO), 153,800 (interrupts), 2,724 (DMA).

**Lifecycle:** system call, buffer-cache check, block process, driver command, device operation, transfer, completion interrupt, ISR, process ready, return.

**Traps:** polling cost does not depend on activity; interrupts are not always cheaper; DMA still needs setup, interrupt and bus cycles; interrupt-driven is not DMA; buffering formulas include $M$ only for single buffering.

## 13. Further Reading and Knowledge Connections

**Connections.** Topic 3 (bus architectures, interrupt handling) is the hardware base; Topic 1 supplies the CPU time and overhead arithmetic; Topic 8 relies on disk transfers for page faults and on the buffer cache idea; Topic 9 shows how an I/O request moves a process between *running*, *waiting* and *ready*; Topic 10 (scheduling) benefits from I/O-bound processes yielding the CPU; Topic 13 (memory management) uses DMA for paging. The numbers here are a teaching model: real costs depend on the processor, the bus and the operating system.

**Established references.**

- Hamacher, Vranesic, Zaky, *Computer Organization* (input/output organisation: interrupts, DMA, buses).
- Patterson and Hennessy, *Computer Organization and Design* (I/O devices, polling, interrupts and DMA, I/O performance).
- Stallings, *Computer Organization and Architecture* (programmed I/O, interrupt-driven I/O, DMA) and *Operating Systems* (I/O buffering).
- Silberschatz, Galvin, Gagne, *Operating System Concepts* (I/O systems: the kernel I/O subsystem and the lifecycle of an I/O request).
- *(Supplementary, optional):* PCI Express and NVMe queues, I/O channels and processors, interrupt coalescing, MSI/MSI-X interrupts, IOMMUs, scatter-gather DMA, cache coherence for DMA, polling-mode drivers (DPDK).
