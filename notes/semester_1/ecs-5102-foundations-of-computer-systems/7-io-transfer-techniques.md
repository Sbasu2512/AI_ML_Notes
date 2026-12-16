# I/O Transfer Techniques

*ECS 5102 – Foundations of Computer Systems*

> **Intuition:** Waiting for a parcel can be done in three ways. You can stand at the door and keep looking down the street (**programmed I/O**, polling): you never miss it, but you do nothing else. You can go about your day and answer the doorbell when it rings (**interrupt-driven I/O**): you are free until then, but each ring interrupts you. Or you can let the courier put the parcel straight into your storeroom and ring the bell only once when everything has arrived (**DMA**). The processor is the busy person, the devices are the couriers, and the three methods differ in how much of the processor's time each parcel consumes.

## 1. Device Controllers, Registers and Buffering

Processors never talk to a disk, keyboard or network card directly. Each device is attached through a **device controller** (or adapter) that hides the electrical and timing details and presents a few simple **registers** to the CPU.

| Register | Role |
|---|---|
| **Data register** (buffer) | holds the word being transferred between CPU/memory and the device |
| **Status register** | bits that report the device state: READY (data available or device idle), BUSY, ERROR, DONE |
| **Control (command) register** | bits written by the CPU: start, direction (read/write), interrupt-enable, mode |

```mermaid
flowchart LR
  CPU["CPU"] --- BUS(("System bus"))
  MEM["Main memory"] --- BUS
  DMAC["DMA controller<br/>address, count, control"] --- BUS
  BUS --- CTRL["Device controller<br/>data, status, control<br/>registers and buffer"]
  CTRL --- DEV["Device<br/>disk, keyboard, NIC"]
  CTRL -.->|interrupt request| CPU
  DMAC -.->|bus request and grant| CPU
```

The solid lines are data and address paths on the shared bus; the dotted lines are the interrupt request from the controller and the bus request/grant handshake used by DMA.

### 1.1 Addressing the registers

| Scheme | Idea | Consequence |
|---|---|---|
| **Memory-mapped I/O** | device registers occupy part of the memory address space | ordinary `LOAD`/`STORE` instructions access devices; no special I/O instructions; uses up some addresses |
| **Isolated (port-mapped) I/O** | separate I/O address space, special `IN`/`OUT` instructions | memory addresses not consumed; needs special instructions and an I/O control line |

### 1.2 Buffering

Devices produce or consume data at their own pace, which is rarely the processor's pace. A **buffer** (a register, a FIFO, or a region of memory) absorbs the difference.

- It lets a device keep working while the CPU is briefly busy (the data is held, not lost).
- It lets transfers happen in blocks, which is much more efficient for DMA.
- **Double buffering**: while the device fills one buffer, the CPU or DMA drains the other.

**Buffer sizing rule.** If the device delivers $R$ bytes/s and the longest time the CPU or DMA may take to respond is $L$ (service latency), the buffer must hold at least

$$B\ \ge\ R\times L$$

bytes, or data is lost (overrun). For a disk at 4 MB/s and a 50 microsecond latency, $B\ge4\times10^6\times50\times10^{-6}=200$ bytes.

## 2. Programmed I/O (Polling)

In **programmed I/O** the CPU itself controls every step: it repeatedly **reads the status register** until the device is READY (**busy-waiting** or **polling**), then moves one word through the data register.

```text
loop:   read status register
        if READY bit == 0: goto loop      # busy wait
        read data register into CPU reg
        store reg to memory buffer
        count = count - 1
        if count != 0: goto loop
```

**Properties.** Simple hardware and software; completely predictable timing. But the CPU does nothing else while it waits, so the time spent waiting is wasted: for a slow device nearly all the processor time is idle polling.

**Cost model.** Polling a device $r_p$ times per second, each poll costing $c_p$ cycles on a processor of frequency $f$, uses a CPU fraction

$$\text{overhead}=\frac{r_p\,c_p}{f}$$

where the poll rate must be high enough to catch every datum (at least the device's data rate). Polling a rarely-used device at a modest rate is cheap (a mouse); polling a fast device at its data rate is expensive.

## 3. Interrupt-Driven I/O

Here the device tells the CPU when it is ready. The CPU starts the operation, then **runs other work**. When the device is READY it raises an **interrupt request (IRQ)**; the CPU finishes the current instruction, saves its state, jumps to the **interrupt service routine (ISR)**, performs the transfer of one word, and returns (the full sequence of events, vectoring and nesting is described in Topic 3).

| Step | Action |
|---|---|
| 1 | CPU sets the device's interrupt-enable bit and starts the operation, then continues other work |
| 2 | Device becomes ready and asserts IRQ |
| 3 | CPU completes the current instruction, saves PC and flags |
| 4 | **Vectoring:** the CPU obtains the ISR address (from a vector table, using a device number placed on the bus, or by polling the devices in software) |
| 5 | ISR reads or writes the data register, acknowledges the device, updates counts |
| 6 | Return from interrupt restores the state; the program resumes |

**Properties.** No cycles are wasted waiting: the CPU is free between interrupts. But **each word** costs a full interrupt overhead (save, vector, restore) plus the handler. Per-interrupt cost $c_i$ (overhead plus ISR) and word rate $r_w$ give

$$\text{overhead}=\frac{r_w\,c_i}{f},\qquad r_{w,\max}=\frac{f}{c_i}$$

where $r_{w,\max}$ is the highest word rate the CPU could sustain even if it did nothing else. Multiple devices need **priorities**: a higher-priority interrupt may pre-empt a lower one (nesting).

## 4. Direct Memory Access (DMA)

For fast devices, even interrupt-per-word is too costly. A **DMA controller** takes over the bus and moves a **whole block** between the device and memory **without the CPU executing instructions for each word**.

### 4.1 DMA controller registers

| Register | Content |
|---|---|
| Address register | memory address of the start of the block (incremented after each word) |
| Count (word-count) register | number of words still to transfer (decremented); transfer ends at zero |
| Control/status register | direction (read from device or write to it), start, interrupt-enable, DONE |

### 4.2 Operation

1. The CPU **programs** the DMA controller: memory address, count, direction, start (a few instructions).
2. The CPU continues with other work (or the requesting process is blocked and another is scheduled).
3. For each word the controller requests the bus (**bus request**), the CPU grants it (**bus grant**), the word moves directly between controller buffer and memory, address and count are updated.
4. When the count reaches zero, the controller raises **one interrupt**.
5. The ISR checks the status and completes the request.

### 4.3 Bus sharing modes

| Mode | Behaviour | Effect |
|---|---|---|
| **Cycle stealing** | DMA takes the bus for one memory cycle per word, then returns it | CPU slowed slightly but never blocked long; good for slow devices |
| **Burst (block) mode** | DMA keeps the bus for the whole block | very fast transfer; CPU cannot use the bus meanwhile (can be stalled for a long time) |
| *Transparent (Supplementary)* | DMA uses the bus only in cycles the CPU does not need it | no slowdown, but complex hardware |

DMA still needs the CPU to set up the transfer and to handle the final interrupt, so its overhead is **per block**, not per word.

## 5. CPU Overhead and Throughput Comparison

Let the block have $n$ words and the device deliver one word every $t_w$ cycles (so the block takes $n\,t_w$ cycles). Per-block CPU cycles:

| Method | CPU cycles spent per block | Remarks |
|---|---|---|
| Programmed I/O (busy wait) | $n\,t_w$ (the CPU is busy throughout) | 100% of the transfer time, nothing else done |
| Interrupt-driven | $n\,(c_i)$, $c_i$ = interrupt plus ISR cycles | fraction $c_i/t_w$ of the time |
| DMA | $c_{setup}+c_{done}+n\,c_{steal}$ | independent of $t_w$ except for stolen bus cycles |

where $c_{setup}$ is the cycles to program the DMA controller, $c_{done}$ the completion interrupt cost, and $c_{steal}$ the CPU cycles lost per stolen memory cycle.

| Aspect | Programmed I/O | Interrupt-driven | DMA |
|---|---|---|---|
| CPU involvement | every word, continuously | every word, only when ready | setup and completion only |
| Wasted CPU time | highest (busy wait) | moderate (overhead per word) | lowest |
| Hardware cost | lowest | moderate (IRQ logic) | highest (DMA controller) |
| Best for | very simple, fast-response, or dedicated systems | slow, sporadic devices (keyboard, mouse) | high-speed block devices (disk, network, display) |
| Maximum device rate | $f/(\text{poll+transfer cycles})$ | $f/c_i$ | limited by bus bandwidth |

## 6. Lifecycle of an I/O Operation

An application reads a 4 KB block from disk using DMA (the full path through the operating system):

```mermaid
sequenceDiagram
  participant App as Application
  participant OS as OS driver
  participant CPU as CPU
  participant DMA as DMA controller
  participant Dev as Disk controller
  App->>OS: read request (system call)
  OS->>DMA: program address, count, direction
  OS->>Dev: command: read block
  OS->>CPU: block the process, run another
  Dev->>Dev: seek and fill buffer
  Dev->>DMA: data ready
  DMA->>CPU: bus request
  CPU->>DMA: bus grant
  DMA->>DMA: copy words to memory, count falls to zero
  DMA->>CPU: interrupt (DONE)
  CPU->>OS: run interrupt service routine
  OS->>App: unblock process, data in its buffer
```

The device registers change as the operation proceeds: the control register is written with START and the direction; the status register shows BUSY while the disk works, then READY or DONE; an ERROR bit is checked by the ISR; the interrupt acknowledgement clears the request. The same life cycle with programmed or interrupt-driven I/O replaces the DMA steps by a polling loop or by one interrupt per word.

## 7. Executable Model: Overhead of the Three Methods

```python
def overheads(words, t_word, poll=0, per_int=250,
              setup=1000, done=500, steal=5):
    """CPU cycles spent per block, device word interval t_word
    in cycles; returns {method: (cycles, fraction of block)}."""
    block = words * t_word
    cost = {
        "polling": block,                     # busy-waits all along
        "interrupt": words * per_int,         # per-word interrupt
        "dma": setup + done + words * steal,  # per-block + stealing
    }
    return {m: (c, c / block) for m, c in cost.items()}

# 4 KB block of 4-byte words; device gives a word every 1000 cycles
for m, (c, frac) in overheads(1024, 1000).items():
    print(f"{m:10s} {c:9d} cycles  {frac:7.2%}")
print("max interrupt rate:", 1e9 / 250, "words/s at 1 GHz")
```

Sample output:

```text
polling      1024000 cycles  100.00%
interrupt     256000 cycles   25.00%
dma             6620 cycles    0.65%
max interrupt rate: 4000000.0 words/s at 1 GHz
```

Edge cases: if $t_w<c_i$ (the device is faster than the interrupt handler can run) the interrupt overhead exceeds 100% and data is lost; DMA remains viable because its per-word cost is only the stolen bus cycles. Complexity: $O(1)$.

## Worked Example

**Problem.** A 1 GHz processor reads a 4 KB block (1024 words of 4 bytes) from a device that delivers 4 MB/s. Programmed I/O handling per word needs 50 cycles (poll, read, store). An interrupt (entry, exit) costs 200 cycles plus a 50-cycle ISR. DMA setup costs 1000 cycles, the completion interrupt 500 cycles, and each stolen bus cycle delays the CPU by 5 cycles per word. (a) Find the time per word and per block. (b) Compute the CPU cycles and the fraction of the transfer time consumed under each method. (c) What is the highest data rate each method could sustain? (d) Compare the methods.

**Given.** $f=1$ GHz ($1$ ns per cycle), $n=1024$, device rate 4 MB/s.

**Approach.** Derive the device word interval, then count CPU cycles per block for each method using the table in Section 5.

**(a) Timing.** 4 MB/s $=10^6$ words/s, so one word every $1\ \mu s=1000$ cycles; the block takes $1024\times1000=1.024\times10^6$ cycles $=1.024$ ms.

**(b) CPU cycles per block.**

- *Programmed I/O:* the CPU polls continuously during the whole transfer: $1.024\times10^6$ cycles, **100%**; none is available for other work.
- *Interrupt-driven:* $1024\times(200+50)=256{,}000$ cycles $=25\%$; the other 75% of the processor is free.
- *DMA:* $1000+500+1024\times5=6620$ cycles $=0.65\%$ of the transfer time; $99.35\%$ is free.

**(c) Maximum sustainable rate** (if the CPU did nothing else).

- Polling: $10^9/50=2\times10^7$ words/s $=80$ MB/s.
- Interrupt-driven: $10^9/250=4\times10^6$ words/s $=16$ MB/s.
- DMA: limited by the bus and memory bandwidth, not by the CPU (the CPU cost per word is only 5 cycles, about $200$ M words/s of CPU capacity).

**(d) Comparison.** At 4 MB/s all three keep up, but they differ in what is left for the program: 0%, 75% and 99.35% of the CPU. Interrupt-driven I/O would fail for any device faster than 16 MB/s, whereas DMA continues to work. The price of DMA is extra hardware and a per-block setup that does not pay off for a one-word transfer.

**Interpretation.** Overhead is **per word** for programmed and interrupt-driven I/O, and **per block** for DMA; that single difference explains why DMA is used for disks and networks. Complexity: $O(1)$ arithmetic per method.

## Common Mistakes

> **Watch Out:** Polling is not always the worst choice. Its cost is $r_pc_p/f$; for a device that is polled rarely (mouse at 100 Hz) it is negligible, while for a fast device that is also busy nearly all the time, the interrupt overhead per word can be **greater** than polling. Compare costs rather than quoting "interrupts are always better".

> **Watch Out:** DMA does not eliminate the CPU's role. The CPU must program the controller (address, count, direction) and service the completion interrupt, and DMA still competes with the CPU for the memory bus: in cycle stealing the CPU slows slightly, in burst mode it may be blocked for the whole block. Also, DMA is interrupt-driven **per block**, not "interrupt-free".

> **Watch Out:** Do not confuse the buffer in the controller with main memory, and do not forget the buffer-sizing rule $B\ge R\times L$: with an interrupt latency that is too long for the device rate and a buffer that is too small, data is lost no matter which I/O method is used.

## Solved Practice Questions

### Q1 (polling cost)

*A 500 MHz processor polls a mouse 100 times per second, each poll taking 400 cycles. It also polls a disk interface that delivers 4-byte words at 4 MB/s, at the rate required to catch every word, each poll taking 60 cycles on a 1 GHz processor. Find the CPU fraction used in each case.*

Mouse: $r_pc_p/f=100\times400/(5\times10^8)=8\times10^{-5}=0.008\%$ (negligible).

Disk: word rate $=4\times10^6/4=10^6$ words/s, so $r_p=10^6$ polls/s: $10^6\times60/10^9=0.06=6\%$ (about 6% of a 1 GHz processor, far more than the mouse). A poll rate lower than $10^6$ per second would lose words unless the controller buffers them. With a 64-byte FIFO the poll interval may be up to $64/(4\times10^6)=16\ \mu s$ (62,500 polls/s); if each poll still costs about 60 cycles, the overhead falls to $62{,}500\times60/10^9\approx0.4\%$ (in practice a poll that drains 16 words costs more than 60 cycles, so the real saving is smaller).

### Q2 (buffer sizing)

*A device delivers 4 MB/s. (a) The worst-case interrupt service latency is 50 microseconds: what buffer is needed? (b) The device has a 64-byte FIFO: what is the longest tolerable latency?*

(a) $B\ge R\times L=4\times10^6\times50\times10^{-6}=200$ bytes (round up to the next power of two, 256 bytes).

(b) $L\le B/R=64/(4\times10^6)=16\ \mu s$. If the CPU can occasionally disable interrupts for longer than 16 microseconds, this FIFO is too small: use a larger buffer or DMA.

### Q3 (counting interrupts, MCQ)

*(a) An 8 KB block is transferred as 4-byte words. How many interrupts occur under programmed, interrupt-driven and DMA I/O? (b) MCQ: Which device is best served by DMA? (i) keyboard, (ii) mouse, (iii) disk, (iv) a temperature sensor read once a second.*

(a) Words $=8192/4=2048$. Programmed I/O: **0** interrupts (the CPU polls). Interrupt-driven: **2048** (one per word). DMA: **1** (when the count reaches zero).

(b) **(iii) disk.** It transfers large blocks at high rate, so per-block overhead is far lower than per-word handling; the other devices produce a few bytes at low rates where polling or interrupts are sufficient.

## Unsolved Practice Set

1. A 2 GHz processor transfers 16 KB in 4-byte words from a device at 8 MB/s. An interrupt costs 300 cycles including the ISR; DMA setup is 2000 cycles, the completion interrupt 800, and each stolen cycle costs 6 CPU cycles. Find the CPU fraction used by interrupt-driven I/O and by DMA, and the highest device rate the interrupt-driven method can sustain.

2. A network card delivers 100 MB/s, and the bus allows the DMA controller to access memory for at most 40% of the time. Discuss whether cycle stealing or burst mode is more suitable, how large the card's buffer must be if the processor may delay the DMA by up to 30 microseconds, and what happens when the buffer overflows.

3. Describe, step by step, the life cycle of a keyboard keystroke under interrupt-driven I/O and of a 1 MB file read from an SSD under DMA, naming the registers and signals involved in each, and explain why the two devices use different methods.

## One-Page Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Device controller | hardware between bus and device; presents data, status and control registers |
| Programmed I/O | CPU polls the status register and moves each word itself |
| Interrupt-driven I/O | device interrupts the CPU when ready; one ISR run per word |
| DMA | controller moves a whole block between device and memory; one interrupt per block |
| Memory-mapped I/O | device registers in the memory address space; ordinary load/store |
| Isolated I/O | separate I/O address space with `IN`/`OUT` |
| Cycle stealing / burst | DMA takes the bus one cycle per word / for the whole block |

### Formulas

- Polling overhead $=r_pc_p/f$; interrupt overhead $=r_wc_i/f$; maximum interrupt rate $=f/c_i$.
- DMA cost per block $=c_{setup}+c_{done}+n\,c_{steal}$.
- Buffer size $B\ge R\times L$; tolerable latency $L\le B/R$.
- Block time $=n\,t_w$ cycles for a word every $t_w$ cycles.

### Comparison

| | Programmed | Interrupt-driven | DMA |
|---|---|---|---|
| Cost per | word, always busy | word, only on ready | block |
| CPU free during transfer | no | yes (reduced) | yes (almost entirely) |
| Hardware | simple | IRQ logic | DMA controller |
| Use | simple or fast-response | slow sporadic devices | disks, networks |

### Lifecycle (DMA read)

Request $\to$ driver programs DMA (address, count, direction) and device command $\to$ process blocked $\to$ device fills buffer (BUSY) $\to$ DMA moves words via bus request/grant $\to$ count $=0$, interrupt (DONE) $\to$ ISR acknowledges and completes $\to$ process unblocked.

### Exam decision rules

- Compare overhead as a fraction: cycles per block over block time.
- Fast block device: DMA; slow, sporadic device: interrupts; very simple system: polling.
- Always size the buffer with $R\times L$ before claiming no data is lost.
