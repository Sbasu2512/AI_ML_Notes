# Practical Implementation and Lab Scope

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** A concept is understood when you can make a machine do it. Each lab below turns one topic of the course into a short program whose output can be compared with the hand calculations of the earlier notes: a tiny CPU executes a loop, the operating system creates a process, a scheduler orders jobs, semaphores guard a buffer, the Banker's algorithm vets a request, and a pager counts faults.

**Purpose.** The curriculum asks for implementation of the topics above. For every lab this note gives the objective, assumptions, algorithm, code, sample input and output, test cases and an explanation of the results. All programs are plain Python 3 (standard library only), were run, and the printed outputs are the real outputs. Code lines are at most 68 characters.

**Prerequisites:** Topics 2 and 3 (machine language, datapath and control), 9 (processes and threads), 10 (scheduling), 11 (synchronization), 12 (deadlocks), 13 (memory management), 14 (numerical practice).

```mermaid
flowchart TD
  L["Lab scope"] --> A["Lab 1 Machine-program trace<br/>fetch, decode, execute"]
  L --> B["Lab 2 Processes and threads<br/>fork, wait, lock"]
  L --> C["Lab 3 Scheduling simulator<br/>FCFS, SRTF, RR"]
  L --> D["Lab 4 Producer-consumer<br/>semaphores"]
  L --> E["Lab 5 Banker's algorithm<br/>safety, requests"]
  L --> F["Lab 6 Paging and replacement<br/>translation, FIFO, LRU, OPT"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Simulation as a learning method

**Definition.** A **simulation** is a program that reproduces the rules of a system (instruction cycle, scheduling policy, resource-allocation rule) on abstract inputs and records its state step by step, so that results can be checked against theory.

**Intuition.** It is the hand trace of an exam answer, executed by a computer: the same table, produced without arithmetic slips.

**Purpose.** (1) Verify hand calculations. (2) Expose corner cases (a request exceeding the maximum, an empty ready queue). (3) Show that policy and mechanism are separate: the same simulator core can run FCFS, SRTF or round robin.

### 2.2 Lab map

| Lab | Topic | Core idea | Verified against |
|---|---|---|---|
| 1 | 2, 3 | instruction cycle, PC, registers | hand trace in Section 6 |
| 2 | 9 | `fork`/`wait`, shared counter and lock | exit status, counter value |
| 3 | 10 | Gantt chart, waiting and turnaround | Topic 14, Example 5 |
| 4 | 11 | `empty`, `full`, `mutex` | items consumed in order |
| 5 | 12 | Need, safety test, request test | Topic 12 and Topic 14, Example 7 |
| 6 | 8, 13 | page and offset, replacement | Topic 13, 15/12/9 faults |

### 2.3 Common structure of each lab

1. **Objective:** what it demonstrates. 2. **Assumptions:** simplifications. 3. **Algorithm:** the steps. 4. **Code.** 5. **Sample input and output.** 6. **Test cases.** 7. **Explanation of results.**

## 3. Detailed Working Mechanisms

The mechanism shared by all labs is the **event loop of a simulator**: keep a state, repeatedly choose the next event by the policy under study, update the state, and log it. The instruction-set simulator chooses the next instruction by the program counter; the scheduler chooses the next process by the policy; the Banker's algorithm chooses the next process that can finish; the pager chooses the victim page. Only Labs 2 and 4 use real operating-system objects (processes, threads, semaphores) instead of a model.

```mermaid
flowchart LR
  S["State"] --> P["Policy chooses<br/>next event"]
  P --> U["Update state"]
  U --> G["Log trace"]
  G --> DFinished?
  D -->|no| S
  D -->|yes| R["Report results"]
```

## 4. Mathematical Foundations and Derivations

Each lab has a closed-form check that the output must satisfy.

- **Lab 1.** The loop body has 3 instructions and runs $n=5$ times; with 2 initialisation instructions and the final `HALT`, the number executed is $2+3n+1=18$ and the result is $\sum_{i=1}^{n}i=\dfrac{n(n+1)}{2}=15$.
- **Lab 3.** For every process $TAT=CT-AT$ and $WT=TAT-BT$, and the busy time of the CPU equals $\sum BT=26$ (the last completion time when there is no idle gap).
- **Lab 4.** At every instant $0\le\text{items in buffer}\le N$; the semaphore values satisfy $\text{empty}+\text{full}=N$ when no process is inside a critical section; and the items consumed equal the items produced, in order (FIFO).
- **Lab 5.** $Need=Max-Allocation$; a state is safe if a sequence exists; at the end of the safety test $Work=Available+\sum Allocation=(10,5,7)$, the total resources.
- **Lab 6.** $PA=f\cdot P+d$; a minimum of (distinct pages) faults is always incurred, so with 6 distinct pages OPT $\ge6$ (observed 9); LRU and OPT never increase their faults when frames increase.

## 5. Executable Models: The Six Labs

### Lab 1: Machine-program trace (instruction cycle)

**Objective.** Execute a short machine program on a register machine and print the fetch-decode-execute trace (PC, instruction, registers), illustrating the datapath and control sequencing of Topics 2 and 3.

**Assumptions.** Four registers; each instruction takes one step (one line of the trace); no memory operands; jumps are absolute; `JNZ r,t` jumps to $t$ if register $r\ne0$.

**Algorithm.** (1) Set $PC=0$. (2) Fetch `prog[PC]` into $IR$ and decode the opcode. (3) Execute (ALU operation, load immediate, or update $PC$ for a taken jump). (4) $PC\leftarrow PC+1$ unless a jump was taken. (5) Repeat until `HALT`.

```mermaid
flowchart LR
  F["Fetch<br/>IR = prog[PC]"] --> D["Decode<br/>opcode, operands"]
  D --> E["Execute<br/>ALU / register / PC"]
  E --> N["Next PC"]
  N --> F
```

```python
# Lab 1: tiny register machine with a fetch-decode-execute trace
# Program: R1 = 5, R2 = 0; loop: R2 += R1; R1 -= 1; until R1 == 0
PROG = [
    ("LOADI", 1, 5),     # 0: R1 <- 5
    ("LOADI", 2, 0),     # 1: R2 <- 0
    ("ADD",   2, 1),     # 2: R2 <- R2 + R1
    ("SUBI",  1, 1),     # 3: R1 <- R1 - 1
    ("JNZ",   1, 2),     # 4: if R1 != 0 goto 2
    ("HALT",  0, 0),     # 5: stop
]

def run(prog, trace=True):
    reg, pc, cycles = [0] * 4, 0, 0
    while True:
        op, a, b = prog[pc]              # fetch + decode
        npc = pc + 1
        if op == "LOADI": reg[a] = b
        elif op == "ADD": reg[a] += reg[b]
        elif op == "SUBI": reg[a] -= b
        elif op == "JNZ" and reg[a] != 0: npc = b
        cycles += 1
        if trace:
            print(f"{cycles:2d} PC={pc} {op:5s} R1={reg[1]}"
                  f" R2={reg[2]}")
        if op == "HALT":
            return reg, cycles
        pc = npc

reg, n = run(PROG)
print("R2 =", reg[2], "instructions executed =", n)
```

Output:

```text
 1 PC=0 LOADI R1=5 R2=0
 2 PC=1 LOADI R1=5 R2=0
 3 PC=2 ADD   R1=5 R2=5
 4 PC=3 SUBI  R1=4 R2=5
 5 PC=4 JNZ   R1=4 R2=5
 6 PC=2 ADD   R1=4 R2=9
 7 PC=3 SUBI  R1=3 R2=9
 8 PC=4 JNZ   R1=3 R2=9
 9 PC=2 ADD   R1=3 R2=12
10 PC=3 SUBI  R1=2 R2=12
11 PC=4 JNZ   R1=2 R2=12
12 PC=2 ADD   R1=2 R2=14
13 PC=3 SUBI  R1=1 R2=14
14 PC=4 JNZ   R1=1 R2=14
15 PC=2 ADD   R1=1 R2=15
16 PC=3 SUBI  R1=0 R2=15
17 PC=4 JNZ   R1=0 R2=15
18 PC=5 HALT  R1=0 R2=15
R2 = 15 instructions executed = 18
```

**Test cases.** (a) $n=5$: result 15 in 18 steps. (b) Change `LOADI 1,5` to `LOADI 1,1`: result 1 in $2+3+1=6$ steps. (c) Replace the 5 by 0: the loop body runs once and `SUBI` makes $R_1=-1\ne0$, so the program never stops (a deliberate infinite-loop test; a step limit should guard it in real use).

**Explanation.** The trace shows the control unit's cycle: `JNZ` leaves the PC at 2 four times and falls through to 5 on the fifth. The accumulating $R_2$ takes the values 5, 9, 12, 14, 15, the triangular numbers of the loop.

### Lab 2: Process creation and threads

**Objective.** Create a child process with `fork`, collect its exit status with `wait`, and show a correct shared counter between threads using a lock (Topic 9 and 11).

**Assumptions.** A POSIX system (Linux or macOS; `os.fork` is unavailable on Windows). Thread timing is nondeterministic, so only the final counter value (with the lock, always 400000) is asserted.

**Algorithm.** (1) `fork()` returns 0 in the child and the child's PID in the parent. (2) The child prints and exits with status 3. (3) The parent waits and decodes the status. (4) Four threads each add 1 to a shared counter 100000 times inside a critical section protected by a lock.

```python
# Lab 2: process creation (fork) and threads (with and without lock)
import os, threading

pid = os.fork()
if pid == 0:                      # child
    print("child  : running, exits with status 3", flush=True)
    os._exit(3)
_, status = os.waitpid(pid, 0)    # parent waits for the child
print("parent : child exit status =", os.WEXITSTATUS(status))

counter, lock = 0, threading.Lock()

def work(n, use_lock):
    global counter
    for _ in range(n):
        if use_lock:
            with lock:
                counter += 1
        else:
            counter += 1

for use_lock in (True,):
    counter = 0
    ts = [threading.Thread(target=work, args=(100000, use_lock))
          for _ in range(4)]
    for t in ts: t.start()
    for t in ts: t.join()
    print("with lock, counter =", counter, "(expected 400000)")
```

Output:

```text
child  : running, exits with status 3
parent : child exit status = 3
with lock, counter = 400000 (expected 400000)
```

**Test cases.** (a) Remove `waitpid`: the child becomes a zombie until the parent exits and the output order is not guaranteed. (b) Remove the lock (use `use_lock=False`): increments can be lost on interpreters that switch threads mid-update, and the total may fall short of 400000 (the result is not reproducible; Topic 11 explains why). (c) Use 1 thread: 100000.

**Explanation.** Parent and child have separate address spaces, so the child's data is a copy; the exit status travels through the kernel, not memory. The threads share the counter, so correctness needs mutual exclusion.

### Lab 3: Scheduling simulator

**Objective.** Compute the Gantt chart, waiting time and turnaround time for FCFS, SRTF and round robin on the same workload.

**Assumptions.** Arrival and burst times are integers; context-switch time is zero; round-robin quantum 3, with a new arrival queued before a preempted process; SRTF re-evaluates every time unit.

**Algorithm.** Maintain remaining times and a ready queue. At each decision pick the process by policy (queue head for FCFS and RR; smallest remaining time for SRTF), run it for its burst (FCFS), one tick (SRTF) or $\min(q,\text{remaining})$ (RR), merge adjacent intervals in the log, and on completion record $CT$; then $TAT=CT-AT$ and $WT=TAT-BT$.

```python
# Lab 3: scheduling simulation (FCFS, SRTF, round robin)
def simulate(procs, policy, q=3):
    rem = {n: b for n, (a, b) in procs.items()}
    t, gantt, done, queue, seen = 0, [], {}, [], set()
    def admit(now):
        for n, (a, _) in sorted(procs.items(), key=lambda x: x[1]):
            if a <= now and n not in seen:
                seen.add(n); queue.append(n)
    def log(n, s, e):
        if gantt and gantt[-1][0] == n and gantt[-1][2] == s:
            gantt[-1] = (n, gantt[-1][1], e)
        else:
            gantt.append((n, s, e))
    admit(0)
    while len(done) < len(procs):
        ready = [n for n in rem if rem[n] and procs[n][0] <= t]
        if not ready:
            t += 1; admit(t); continue
        if policy == "FCFS":
            n = queue.pop(0); run = rem[n]
        elif policy == "SRTF":
            n = min(ready, key=lambda x: (rem[x], procs[x][0]))
            run = 1
        else:                                  # RR
            n = queue.pop(0); run = min(q, rem[n])
        log(n, t, t + run)
        for k in range(1, run + 1):
            admit(t + k)
        t += run; rem[n] -= run
        if rem[n] == 0:
            done[n] = t
        elif policy == "RR":
            queue.append(n)
    tat = {n: done[n] - procs[n][0] for n in procs}
    wt = {n: tat[n] - procs[n][1] for n in procs}
    return gantt, wt, tat

P = {"P1": (0, 8), "P2": (1, 4), "P3": (2, 9), "P4": (3, 5)}
for pol in ("FCFS", "SRTF", "RR"):
    g, wt, tat = simulate(P, pol)
    print(pol, " ".join(f"{n}[{s}-{e}]" for n, s, e in g))
    print("  avg WT =", sum(wt.values()) / 4,
          " avg TAT =", sum(tat.values()) / 4)
```

Output:

```text
FCFS P1[0-8] P2[8-12] P3[12-21] P4[21-26]
  avg WT = 8.75  avg TAT = 15.25
SRTF P1[0-1] P2[1-5] P4[5-10] P1[10-17] P3[17-26]
  avg WT = 6.5  avg TAT = 13.0
RR P1[0-3] P2[3-6] P3[6-9] P4[9-12] P1[12-15]
    P2[15-16] P3[16-19]
    P4[19-21] P1[21-23] P3[23-26]
  avg WT = 13.5  avg TAT = 20.0
```

**Test cases.** (a) A single process: $WT=0$. (b) Identical bursts all arriving at 0: FCFS and SJF coincide. (c) A large quantum ($q\ge8$): RR reduces to FCFS. (d) Idle gap (first arrival at 5): the simulator advances time without logging.

**Explanation.** The averages equal the hand results of Topic 14: SRTF has the smallest average waiting time (6.5), FCFS 8.75, and RR the largest (13.5) because it trades waiting time for responsiveness.

### Lab 4: Producer-consumer with semaphores

**Objective.** Implement the bounded buffer with `empty`, `full` and a mutex, and check that the items are delivered in order without overflow (Topic 11).

**Assumptions.** One producer, one consumer, buffer capacity $N=3$, 8 items.

**Algorithm.** Producer: `wait(empty)`, lock, append, unlock, `signal(full)`. Consumer: `wait(full)`, lock, remove, unlock, `signal(empty)`. The order `wait(empty)` before the lock avoids deadlock.

```python
# Lab 4: bounded-buffer producer-consumer with semaphores
import threading
from collections import deque

N, ITEMS = 3, 8
buf = deque()
empty = threading.Semaphore(N)
full = threading.Semaphore(0)
mutex = threading.Lock()
consumed = []

def producer():
    for i in range(1, ITEMS + 1):
        empty.acquire()                  # wait(empty)
        with mutex:                      # wait(mutex) ... signal
            buf.append(i)
            assert len(buf) <= N         # invariant: never overflow
        full.release()                   # signal(full)

def consumer():
    for _ in range(ITEMS):
        full.acquire()                   # wait(full)
        with mutex:
            consumed.append(buf.popleft())
        empty.release()                  # signal(empty)

ts = [threading.Thread(target=producer),
      threading.Thread(target=consumer)]
for t in ts: t.start()
for t in ts: t.join()
print("consumed:", consumed, "buffer left:", list(buf))
```

Output:

```text
consumed: [1, 2, 3, 4, 5, 6, 7, 8] buffer left: []
```

**Test cases.** (a) Capacity 1: strict alternation, same output. (b) Several producers and consumers: the consumed multiset equals the produced one (order across producers varies). (c) Swapping `empty.acquire()` and the lock in the producer can deadlock when the buffer fills (Topic 14, Q5).

**Explanation.** The `assert` checks the overflow invariant at every insertion; the list `consumed` equals $1..8$, so no item was lost, duplicated or reordered.

### Lab 5: Banker's algorithm

**Objective.** Test whether a state is safe and decide resource requests by the pretend-allocation method (Topic 12).

**Assumptions.** Maximum claims are declared in advance; every process eventually releases everything; each request is judged independently against the original state.

**Algorithm.** *Safety:* $Work=Available$; repeatedly find an unfinished process with $Need_i\le Work$, add its allocation to $Work$ and mark it finished; safe if all finish. *Request:* check $Req\le Need_i$ (else error), $Req\le Available$ (else wait), then pretend to grant and run the safety test.

```python
# Lab 5: Banker's algorithm (safety test and request handling)
def need_of(mx, al):
    return [[m - a for m, a in zip(r, s)] for r, s in zip(mx, al)]

def is_safe(avail, al, nd):
    work, done, seq = avail[:], [False] * len(al), []
    progress = True
    while progress:
        progress = False
        for i in range(len(al)):
            if not done[i] and all(x <= y
                                   for x, y in zip(nd[i], work)):
                work = [w + a for w, a in zip(work, al[i])]
                done[i] = True; seq.append(i); progress = True
    return all(done), seq

def request(i, req, avail, al, nd):
    if any(r > n for r, n in zip(req, nd[i])):
        return "error: exceeds declared maximum"
    if any(r > a for r, a in zip(req, avail)):
        return "wait: resources not available"
    av2 = [a - r for a, r in zip(avail, req)]
    al2 = [r[:] for r in al]
    nd2 = [r[:] for r in nd]
    al2[i] = [a + r for a, r in zip(al2[i], req)]
    nd2[i] = [n - r for n, r in zip(nd2[i], req)]
    ok, seq = is_safe(av2, al2, nd2)
    return ("granted, safe sequence " + str(seq)) if ok \
        else "denied: would be unsafe"

al = [[0,1,0],[2,0,0],[3,0,2],[2,1,1],[0,0,2]]
mx = [[7,5,3],[3,2,2],[9,0,2],[2,2,2],[4,3,3]]
av = [3, 3, 2]
nd = need_of(mx, al)
print("need:", nd)
print("safe:", is_safe(av, al, nd))
print("P1 (1,0,2):", request(1, [1, 0, 2], av, al, nd))
print("P4 (3,3,0):", request(4, [3, 3, 0], av, al, nd))
print("P0 (0,2,0):", request(0, [0, 2, 0], av, al, nd))
```

Output:

```text
need: [[7, 4, 3], [1, 2, 2], [6, 0, 0], [0, 1, 1], [4, 3, 1]]
safe: (True, [1, 3, 4, 0, 2])
P1 (1,0,2): granted, safe sequence [1, 3, 4, 0, 2]
P4 (3,3,0): denied: would be unsafe
P0 (0,2,0): granted, safe sequence [3, 1, 2, 0, 4]
```

**Test cases.** (a) A request larger than Need returns an error. (b) A request larger than Available waits. (c) All processes with zero Need: trivially safe. (d) The state after granting $P_1$ is checked in Topic 14, Example 7(c), where $P_0$'s request $(0,2,0)$ is then **denied**: here it is granted because it is judged against the original state, a reminder that safety depends on the current state.

**Explanation.** The safe sequences printed differ from the sequence $\langle P_1,P_3,P_0,P_2,P_4\rangle$ found by hand in Topic 14 only because the code picks the first eligible process in index order; any order that passes the test is valid, and several can exist. $P_4$'s request $(3,3,0)$ fits the available resources but is denied because it leaves an unsafe state: availability alone is not enough.

### Lab 6: Paging and page-replacement simulation

**Objective.** Translate logical addresses through a page table, then count page faults for FIFO, LRU and OPT and reproduce Belady's anomaly (Topic 13).

**Assumptions.** 1 KB pages; pages 0, 1, 2 mapped to frames 5, 2, 7, the rest invalid; replacement uses 3 frames, initially empty, with a victim chosen only when no frame is free.

**Algorithm.** *Translation:* $(p,d)=\text{divmod}(a,P)$, look up $f$, return $fP+d$ or a page fault. *Replacement:* for each reference, if the page is absent count a fault; fill a free frame or choose the victim (oldest loaded, least recently used, or farthest next use).

```python
# Lab 6: paging translation and page-replacement simulation
def translate(addr, table, page=1024):
    p, d = divmod(addr, page)
    f = table.get(p)
    if f is None:
        return f"addr {addr}: page {p} -> PAGE FAULT"
    return f"addr {addr}: page {p}, offset {d} -> {f*page + d}"

table = {0: 5, 1: 2, 2: 7}
for a in (2652, 3000, 3500):
    print(translate(a, table))

def replace(ref, nframes, policy):
    frames, order, last, faults, rows = [], [], {}, 0, []
    for t, p in enumerate(ref):
        fault = p not in frames
        if fault:
            faults += 1
            if len(frames) < nframes:
                frames.append(p); order.append(p)
            else:
                if policy == "FIFO":
                    victim = order.pop(0)
                elif policy == "LRU":
                    victim = min(frames, key=lambda x: last[x])
                else:
                    rest = ref[t + 1:]
                    victim = max(frames, key=lambda x:
                                 rest.index(x) if x in rest
                                 else len(ref) + 1)
                if policy != "FIFO":
                    order.remove(victim)
                frames[frames.index(victim)] = p
                order.append(p)
        last[p] = t
        rows.append((p, frames[:], fault))
    return faults, rows

ref = [7,0,1,2,0,3,0,4,2,3,0,3,2,1,2,0,1,7,0,1]
for pol in ("FIFO", "LRU", "OPT"):
    print(pol, "faults:", replace(ref, 3, pol)[0])
b = [1,2,3,4,1,2,5,1,2,3,4,5]
print("Belady FIFO:", [replace(b, k, "FIFO")[0] for k in (3, 4)])
```

Output:

```text
addr 2652: page 2, offset 604 -> 7772
addr 3000: page 2, offset 952 -> 8120
addr 3500: page 3 -> PAGE FAULT
FIFO faults: 15
LRU faults: 12
OPT faults: 9
Belady FIFO: [9, 10]
```

**Test cases.** (a) Address 0 maps to $5\times1024=5120$. (b) A reference string of one repeated page: 1 fault for every policy. (c) With frames $\ge$ distinct pages, every policy gives (distinct pages) faults. (d) The Belady string gives FIFO 9 then 10.

**Explanation.** The fault counts 15, 12 and 9 reproduce the tables of Topic 13, and the translated addresses 7772 and 8120 match its worked example. The third address hits an invalid entry and raises a page fault.

## 6. Worked Examples

### Example 1: Hand-checking the Lab 1 trace

**Problem.** Verify steps 1 to 8 of the Lab 1 trace without running the program.

**Solution.** Step 1: `LOADI 1,5` sets $R_1=5$. Step 2: `LOADI 2,0` sets $R_2=0$. Step 3 ($PC=2$): `ADD 2,1` gives $R_2=0+5=5$. Step 4: `SUBI 1,1` gives $R_1=4$. Step 5: `JNZ 1,2`: $R_1=4\ne0$, so $PC\leftarrow2$. Step 6: `ADD`: $R_2=5+4=9$. Step 7: $R_1=3$. Step 8: `JNZ` jumps again. Matches the printed trace.

**Interpretation.** The instruction count follows $2+3n+1$: for $n=5$, 18 steps.

### Example 2: Choosing the test for a scheduling simulator

**Problem.** Show that the simulator's SRTF result is optimal for average waiting time among the three policies on the Lab 3 workload.

**Solution.** The averages are FCFS 8.75, SRTF 6.5 and RR 13.5. SRTF is a known optimum for average waiting time (any preemptive policy that always runs the process with the least remaining time minimises it), so no other order can beat 6.5. Check: total busy time 26 equals $\sum BT=8+4+9+5$, and $\sum WT=9+0+15+2=26$ for SRTF.

**Interpretation.** A second, independent check uses $\sum WT=\sum CT-\sum AT-\sum BT$: for SRTF the completion times are $17,5,26,10$ (sum 58), the arrival times sum to $0+1+2+3=6$ and the bursts to 26, so $\sum WT=58-6-26=26$, matching $9+0+15+2$.

## 7. Comparative Analysis

| | Model (simulation) | Real operating-system objects |
|---|---|---|
| Labs | 1, 3, 5, 6 | 2, 4 |
| Determinism | fully reproducible | thread timing varies |
| Purpose | verify algorithms and numbers | observe real synchronization |
| Failure modes | logic errors in the rules | races, deadlock, zombies |

| Lab | Time complexity | Space |
|---|---|---|
| 1 | $O(\text{steps})$ | $O(\text{registers})$ |
| 3 | $O(T\cdot n)$ for $T$ time units | $O(n)$ |
| 4 | $O(\text{items})$ | $O(N)$ |
| 5 | $O(m\,n^2)$ safety test for $n$ processes, $m$ resource types | $O(nm)$ |
| 6 | $O(r\,f)$ for $r$ references, $f$ frames (OPT: $O(r^2f)$) | $O(f)$ |

## 8. Real-World Applications

- **Instruction-set simulators** (QEMU, gem5, Spike) are the industrial form of Lab 1, used to test software before hardware exists.
- **`fork`, `wait` and threads** are the basis of shells, web servers and parallel programs.
- **Scheduler simulators** help evaluate policies before they are put into a kernel.
- **Bounded buffers** appear in pipes, network queues and logging systems.
- **Banker-style checks** survive in admission control for databases and cluster schedulers.
- **Page-replacement simulation** drives cache and buffer-pool design.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Do not trust the output of a concurrent program because it ran correctly once. A missing lock may pass many runs and fail on another machine; reason about the interleavings (Topic 11), and assert invariants such as buffer bounds.

> **Watch Out:** `os.fork` exists only on POSIX systems, and after `fork` both processes continue from the same point: always branch on the return value, and make the child leave with `os._exit` so that it does not run the parent's remaining code.

> **Watch Out:** In a simulator, state conventions decide the numbers: the round-robin tie rule (new arrival before preempted process), the first-eligible choice in the Banker's loop, and FIFO load order versus slot position. State the convention with the result; different conventions can produce different but valid sequences.

> **Watch Out:** Matching the expected output is not a proof. Test the boundaries: empty queue, zero burst, request equal to Need, frames equal to distinct pages.

## 10. Exam-Oriented Solved Problems

### Q1

*Write pseudocode for the instruction cycle of a one-address machine.*

```text
PC = start
loop:
    IR = MEM[PC]; PC = PC + 1       # fetch
    decode IR -> opcode, address
    if opcode needs data: MDR = MEM[address]   # operand fetch
    execute (ALU on AC and MDR / branch: PC = address)
    if opcode == HALT: stop
```

Fetch gets the instruction and increments the PC, decode selects the control signals, execute performs the operation; a branch overwrites the PC.

### Q2

*What does the parent print if the child calls `exit(5)` and the parent calls `waitpid`?* The status is encoded in the low bits; `WEXITSTATUS` returns 5. If the parent never waits, the child stays a zombie until reaped.

### Q3

*Give the order of the semaphore operations that avoids deadlock in the consumer and justify it.* `wait(full)` before `wait(mutex)`: if the consumer locked the buffer first and then waited on an empty buffer, the producer could never enter to add an item.

### Q4

*Modify Lab 5 to also print the final `Work`.* Return `work` from `is_safe`; at the end it equals the total $(10,5,7)$ for the example, which also proves the sums are consistent.

### Q5

*Why is the number of page faults for OPT in Lab 6 at least 6?* The string has 6 distinct pages ($7,0,1,2,3,4$) and each must be loaded once; OPT achieves 9 because three frames cannot hold them all at once.

## 11. Independent Practice Questions

1. Extend the Lab 1 machine with a `MUL` instruction and a memory array, and write a program that computes $5!$; give the trace of the first 10 steps and the total number of instructions executed.

2. Write a program that forks three children, each exiting with a different status, and have the parent print the statuses in the order the children finish; explain what happens to a child that is not waited for.

3. Add a priority-scheduling policy (non-preemptive, lower number is higher priority) and aging to the Lab 3 simulator, and test it on a workload where a low-priority process would otherwise starve.

4. Generalise Lab 4 to two producers and two consumers with $N=2$ and describe three test cases that would reveal a missing mutex or a wrong semaphore order.

5. Extend Lab 5 to detect (not avoid) deadlock using the allocation and request matrices, and to name the deadlocked processes; give a test case with exactly two deadlocked processes.

## 12. Quick Revision Sheet

| Lab | Key mechanism | Check value |
|---|---|---|
| 1 | fetch, decode, execute; $PC$ update | 18 steps, $R_2=15$ |
| 2 | `fork` returns 0 in child; `waitpid`; lock | status 3; counter 400000 |
| 3 | policy picks next process | WT 8.75 / 6.5 / 13.5 |
| 4 | `wait(empty)`, mutex, `signal(full)` | items 1..8 in order |
| 5 | $Need=Max-Alloc$; safety loop; pretend grant | final $Work=(10,5,7)$ |
| 6 | $(p,d)=\text{divmod}(a,P)$; victim by policy | faults 15 / 12 / 9; Belady 9 then 10 |

**Formulas:** $TAT=CT-AT$; $WT=TAT-BT$; $PA=fP+d$; $Need=Max-Alloc$. **Traps:** conventions in ties; fork only on POSIX; always `waitpid`; one passing run does not prove a concurrent program correct.

## 13. Further Reading and Knowledge Connections

**Connections.** Each lab implements a note: Lab 1 (Topics 2, 3), Lab 2 (Topic 9), Lab 3 (Topic 10), Lab 4 (Topic 11), Lab 5 (Topic 12), Lab 6 (Topic 13); Topic 14 provides the hand-solved counterparts.

**Sources.**

- A. Silberschatz, P. B. Galvin and G. Gagne, *Operating System Concepts* (programming projects and exercises), listed in the curriculum.
- D. A. Patterson and J. L. Hennessy, *Computer Organization and Design* (instruction cycle and datapath), listed in the curriculum.
- M. Singhal and N. Shivratri, *Advanced Concepts in Operating Systems*, listed in the curriculum.
- Python documentation: `os.fork`, `threading`, `collections.deque` (optional).
