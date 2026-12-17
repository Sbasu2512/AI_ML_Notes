# Concurrent Processes and Synchronization

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** Two people share one joint bank account and both withdraw money at the same moment: each checks the balance (100), each subtracts 30, and each writes back 70. The bank has paid out 60 but the account shows only 30 gone. Nothing was "broken"; the two operations were simply **interleaved** in an unlucky way. When several processes work on shared data, the result can depend on the exact timing of their steps. **Synchronization** is the set of rules and tools (locks, semaphores, monitors) that force the unlucky timings to be impossible, so that shared data is touched by one process at a time and processes can wait for each other in an orderly way.

**The problem.** Processes and threads (Topic 9) run concurrently, and the scheduler (Topic 10) can switch between them at almost any instruction. If they share memory, files or devices, uncontrolled interleaving gives wrong results that appear only occasionally and are very hard to reproduce.

**Relevance.** Synchronization is the basis of every operating-system data structure, of multithreaded programs, and of the deadlock problem that follows in Topic 12.

**Prerequisites:** processes and threads (Topic 9), preemptive scheduling (Topic 10), atomic machine instructions (Topic 3).

```mermaid
flowchart TD
  C["Concurrency"] --> R["Race conditions<br/>shared data, interleaving"]
  R --> CS["Critical-section problem<br/>mutual exclusion, progress, bounded waiting"]
  CS --> SW["Software solutions<br/>Peterson"]
  CS --> HW["Hardware support<br/>test-and-set, atomic instructions"]
  CS --> SEM["Semaphores<br/>wait and signal"]
  CS --> MON["Monitors<br/>condition variables"]
  SEM --> CL["Classic problems<br/>producer-consumer, readers-writers, philosophers"]
  MON --> CL
  CL --> LIV["Deadlock, starvation, livelock"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Concurrency, interleaving and race conditions

**Definition.** **Concurrency** means that several processes are in progress at the same time (their lifetimes overlap), whether or not they execute at the same instant. **Parallelism** is the narrower case of executing simultaneously on several CPUs. On a single CPU, concurrency is obtained by **interleaving**: the scheduler switches between processes, so their instructions are executed in some merged order.

**Definition.** A **race condition** is a situation in which the outcome of a computation depends on the relative timing (interleaving) of operations of several processes that access shared data, and at least one of them modifies it.

**Intuition.** Two cashiers updating the same ledger line without telling each other.

**Why `counter++` is not one step.** A high-level statement such as `counter = counter + 1` compiles to three machine instructions:

| Step | Instruction | Meaning |
|---|---|---|
| 1 | `load R, counter` | read the shared variable into a register |
| 2 | `add R, 1` | increment the register |
| 3 | `store counter, R` | write the register back |

A context switch can occur between any two of them. With `counter = 5`, two processes each executing `counter++` should give 7:

```mermaid
sequenceDiagram
  participant A as Process A
  participant M as counter (memory)
  participant B as Process B
  A->>M: load (reads 5)
  B->>M: load (reads 5)
  A->>A: add (register = 6)
  B->>B: add (register = 6)
  A->>M: store 6
  B->>M: store 6
  Note over M: final value 6, one update lost
```

Both read the old value 5, so one increment is **lost** and the final value is 6. The interleaving above is only one of many; in Section 5 all 20 possible interleavings of the two 3-step sequences are enumerated: only the 2 **serial** orders give the correct result and the other 18 lose an update. A **shared resource** (variable, buffer, file, device) accessed by several processes needs protection.

### 2.2 The critical-section problem

**Definition.** A **critical section** is a segment of code in which a process accesses shared resources and which must not be executed by more than one process at a time. The **critical-section problem** is to design a protocol that lets processes cooperate without races.

Each process has the structure:

```text
do {
    entry section        <- request permission
        critical section <- access shared data
    exit section         <- release permission
    remainder section    <- other work
} while (true);
```

**A correct solution must satisfy three requirements.**

| Requirement | Meaning |
|---|---|
| **Mutual exclusion** | if one process is in its critical section, no other may be in theirs |
| **Progress** | if no process is in its critical section and some want to enter, only processes that are *not* in their remainder sections take part in the decision, and the decision cannot be postponed indefinitely |
| **Bounded waiting** | there is a bound on the number of times other processes may enter their critical sections after a process has requested entry and before that request is granted (no starvation) |

No assumption is made about the relative speeds of processes, only that each executes at non-zero speed.

```mermaid
flowchart LR
  R["Remainder section"] --> E["Entry section<br/>acquire"]
  E --> C["Critical section<br/>shared data"]
  C --> X["Exit section<br/>release"]
  X --> R
```

### 2.3 Atomicity and process synchronization

**Definition.** An operation is **atomic** (indivisible) if it executes as a single unit that cannot be interrupted or observed half-done: other processes see either none or all of its effect. All synchronization mechanisms rest on a few atomic primitives provided by the hardware (atomic read or write of a word, `test-and-set`, `compare-and-swap`, or, on a single CPU, disabling interrupts).

**Process synchronization** is the coordination of processes so that (a) they access shared data **mutually exclusively** and (b) they execute operations in a required **order** (for example, a consumer must wait until a producer has produced).

### 2.4 Software solution: Peterson's algorithm (two processes)

**Idea.** Two shared variables: `flag[i]` (process $i$ wants to enter) and `turn` (whose turn it is to *wait*). For $i\in\{0,1\}$ and $j=1-i$:

```text
flag[i] = true;          // I want to enter
turn = j;                // but let the other go first
while (flag[j] && turn == j)
    ;                    // busy wait
    critical section
flag[i] = false;         // exit
```

**Why it works.**

- *Mutual exclusion:* if both were in the critical section, both flags are true and each passed its test, which needs `turn == i` for process $i$ and `turn == j` for process $j$ at the time of its test. But `turn` holds one value, and the **last** process to write it is the one that must wait, so at most one can pass. Contradiction.
- *Progress:* if $j$ is not interested, `flag[j]` is false and $i$ enters at once.
- *Bounded waiting:* when $j$ leaves, it clears its flag; if it tries again it first sets `turn = i`, giving $i$ the chance. So $i$ waits for at most **one** entry by $j$.

A natural but *wrong* variant that sets only the flags (wait until the other's flag is false) satisfies mutual exclusion but fails progress: if both set their flags at once, **both wait forever** (a deadlock). Section 5 verifies this by exhaustive state exploration. Peterson's algorithm is also assumed to run on hardware with sequentially consistent memory; modern compilers and CPUs reorder memory operations, so real systems use atomic instructions and memory barriers instead.

### 2.5 Hardware support

| Mechanism | Idea | Remarks |
|---|---|---|
| **Disable interrupts** | no timer interrupt, no preemption inside the critical section | works only on a single CPU; dangerous in user code |
| **Test-and-set** | atomically read a lock variable and set it to true, returning the old value | basis of **spinlocks** |
| **Compare-and-swap (CAS)** | atomically replace a word with a new value only if it equals an expected value | basis of lock-free structures |

```text
boolean test_and_set(boolean *lock) {   // executed ATOMICALLY
    boolean old = *lock;
    *lock = true;
    return old;
}
// entry:  while (test_and_set(&lock)) ;   // spin
// exit:   lock = false;
```

A spinlock built this way gives mutual exclusion and progress, but a waiting process may be overtaken repeatedly (**no bounded waiting**) unless extra logic is added; it also wastes CPU while spinning, so it suits only very short critical sections.

### 2.6 Semaphores

**Definition.** A **semaphore** $S$ is an integer variable that, apart from initialisation, is accessed only through two **atomic** operations: `wait(S)` (also `P`, "proberen", to test) and `signal(S)` (also `V`, "verhogen", to increment).

**Intuition.** A parking lot with a counter of free spaces: `wait` takes a space (or makes you queue if none is free), `signal` frees a space (and admits one of the waiting cars).

**Busy-waiting definition:**

```text
wait(S):   while (S <= 0) ;     // spin
           S = S - 1;
signal(S): S = S + 1;
```

**Blocking (no busy waiting) definition**, used in real systems: each semaphore has an integer `value` and a queue of waiting processes.

```text
wait(S):   S.value--;
           if (S.value < 0) {
               add this process to S.list; block();
           }
signal(S): S.value++;
           if (S.value <= 0) {
               remove a process P from S.list; wakeup(P);
           }
```

A negative value means that $|value|$ processes are waiting.

| Type | Values | Typical use |
|---|---|---|
| **Binary semaphore** (mutex lock) | 0 or 1 | mutual exclusion |
| **Counting semaphore** | any non-negative integer | counting a resource with several identical instances (buffer slots, printers) |

**Three standard uses.**

1. **Mutual exclusion:** `mutex = 1`; `wait(mutex); critical section; signal(mutex);`.
2. **Ordering (precedence):** to force statement $S_1$ of $P_1$ to execute before $S_2$ of $P_2$, use `sync = 0`: $P_1$: `S1; signal(sync);`  $P_2$: `wait(sync); S2;`.
3. **Resource counting:** initialise to the number of identical resources.

**Dangers.** Wrong use causes **deadlock** (two processes each waiting for a `signal` that only the other can give, for example acquiring two semaphores in opposite orders), **starvation** (e.g. a LIFO waiting queue) and **priority inversion** *(supplementary)*: a high-priority process waits for a lock held by a low-priority process that is preempted by a medium-priority one.

### 2.7 Monitors and condition synchronization

**Definition.** A **monitor** is a high-level language construct that bundles shared data, the procedures that operate on it, and the synchronization needed, so that **only one process at a time can be active inside the monitor**. Mutual exclusion is automatic (the compiler or language supplies the lock), which removes the risk of forgetting a `wait` or `signal`.

**Intuition.** A room with one key: whoever is inside can work on the shared data; the others queue at the door.

**Condition variables.** Mutual exclusion is not enough: a process inside the monitor may need to wait for a condition (for example "buffer not empty"). A **condition variable** `x` supports:

- `x.wait()`: the calling process **releases the monitor** and sleeps until another process signals `x`;
- `x.signal()`: wakes **one** process waiting on `x` (no effect if none is waiting; unlike a semaphore, the signal is **not remembered**).

```mermaid
flowchart TD
  ENT["Entry queue<br/>processes waiting to enter"] --> MON["MONITOR<br/>shared data + procedures<br/>one active process"]
  MON -->|"x.wait()"| CQ["Condition queue x<br/>sleeping processes"]
  CQ -->|"x.signal() by active process"| MON
  MON --> OUT["Leave monitor"]
```

**Signal semantics.** *Hoare* style: the signaller hands the monitor to the awakened process at once, so the condition is guaranteed true when it resumes. *Mesa* style (Java, Python, POSIX threads): the signaller keeps running and the awakened process becomes merely ready, so the condition may have changed again: always re-check it in a `while` loop, never an `if`.

| | Semaphore | Monitor |
|---|---|---|
| Level | low (OS primitive) | high (language construct) |
| Mutual exclusion | programmer must add `wait/signal` correctly | automatic |
| `signal` when nobody waits | increments the counter (remembered) | lost |
| Risk | easy to misplace operations | safer, needs language support |

### 2.8 Classic synchronization problems

**(a) Producer–consumer (bounded buffer).** A producer puts items into a buffer of $N$ slots, a consumer removes them. Requirements: the producer must wait when the buffer is **full**, the consumer when it is **empty**, and the buffer must not be accessed by both simultaneously. **Semaphore solution** with three semaphores: `mutex = 1` (buffer access), `empty = N` (free slots), `full = 0` (filled slots):

```text
Producer:                    Consumer:
  produce item                 wait(full)
  wait(empty)                  wait(mutex)
  wait(mutex)                  remove item from buffer
  insert item into buffer      signal(mutex)
  signal(mutex)                signal(empty)
  signal(full)                 consume item
```

**The order of `wait(empty)` and `wait(mutex)` matters:** if the producer did `wait(mutex)` first and then found the buffer full, it would sleep **while holding the mutex**, and the consumer could never enter to make room: deadlock.

**(b) Readers–writers.** Many readers may read a shared database simultaneously, but a writer needs exclusive access. *First readers–writers solution* (readers' preference): shared `readcount = 0`, semaphores `mutex = 1` (protects `readcount`) and `wrt = 1`. Reader: `wait(mutex); readcount++; if (readcount==1) wait(wrt); signal(mutex);` read; `wait(mutex); readcount--; if (readcount==0) signal(wrt); signal(mutex);`. Writer: `wait(wrt);` write; `signal(wrt);`. The first reader locks writers out and the last one lets them in. **Drawback:** writers may starve while readers keep arriving.

**(c) Dining philosophers.** Five philosophers sit at a round table with one chopstick between each pair; each needs both neighbouring chopsticks to eat. Naive solution: `wait(chopstick[i]); wait(chopstick[(i+1)%5]); eat; signal(...)`. If all five pick up their **left** chopstick at once, each waits for the right one forever: **deadlock**. Remedies: allow at most four philosophers at the table (`room = 4`); pick up both chopsticks only if both are available (inside a critical section / monitor); or break the symmetry (odd philosophers take left first, even philosophers right first), which is also the **resource-ordering** idea of Topic 12.

### 2.9 Deadlock, starvation and livelock

| | Meaning | Example | Cure |
|---|---|---|---|
| **Deadlock** | a set of processes each waits for an event only another member can cause; nobody can proceed | two processes holding one semaphore each and requesting the other's | prevention, avoidance, detection (Topic 12) |
| **Starvation** (indefinite blocking) | a process waits indefinitely while others proceed | writers starved by a stream of readers; LIFO semaphore queue | fairness, aging, FIFO queues |
| **Livelock** | processes keep **changing state** in response to each other but make no progress (they are not blocked, they are busy) | two people in a corridor repeatedly stepping aside in the same direction; two threads that keep releasing and retrying a lock | randomised backoff, ordering |

In a deadlock the processes are **blocked**; in a livelock they are **active but useless**; in starvation **others** make progress while one does not.

## 3. Detailed Working Mechanisms

**How a blocking semaphore works inside the kernel.** `wait` and `signal` themselves modify shared variables, so they must be atomic: on one CPU the kernel disables interrupts for those few instructions; on multiprocessors it uses a spinlock. A `wait` that finds the value negative puts the process's PCB into the semaphore's queue and changes its state from Running to **Waiting** (Topic 9); a `signal` moves one PCB from that queue to the ready queue (Waiting to Ready). Busy waiting survives only inside these very short kernel sections.

**Producer–consumer step by step.** When the buffer has a free slot, `wait(empty)` succeeds immediately and decrements the free-slot count; `wait(mutex)` gives the producer exclusive access to the buffer; after inserting, `signal(mutex)` releases it and `signal(full)` announces one more item (waking a consumer that may be asleep on `full`). The consumer is symmetric. The two counting semaphores track the buffer state (`empty + full = N` whenever nobody is in the middle of an operation), and `mutex` protects the buffer data structure.

## 4. Mathematical Foundations and Derivations

### 4.1 Counting interleavings

If thread 1 executes $m$ atomic steps and thread 2 executes $n$ steps, the number of distinct interleavings (merges that preserve each thread's order) is the number of ways to choose which $m$ of the $m+n$ positions belong to thread 1:

$$\binom{m+n}{m}$$

For two threads with 3 steps each: $\binom{6}{3}=20$. This explodes quickly (for $m=n=10$ it is 184,756), which is why testing cannot prove the absence of races.

### 4.2 Semaphore invariants

For a counting semaphore $S$ initialised to $S_0$, with $n_w$ completed `wait` operations and $n_s$ completed `signal` operations, the value is always

$$S=S_0-n_w+n_s,\qquad S\ge0\ \text{(busy-wait definition)}$$

so a process is blocked exactly when its `wait` would make the value negative. For the bounded buffer with $N$ slots, the number of items in the buffer is $\text{full}=n_p-n_c$ (items inserted minus removed) and $\text{empty}=N-\text{full}$, which is why the producer blocks at $\text{full}=N$ and the consumer at $\text{full}=0$. For a mutex, $S\in\{0,1\}$ always, which is mutual exclusion: at most one process between `wait` and `signal`.

## 5. Executable Models

**(a) All interleavings of a lost-update race** (a deterministic way to *see* the race; real thread timing is not reproducible).

```python
from itertools import combinations

def interleavings(n1=3, n2=3):
    """All merges of two 3-step threads (load, add, store)."""
    for pos in combinations(range(n1 + n2), n1):
        order, a, b = [], 0, 0
        for i in range(n1 + n2):
            if i in pos:
                order.append((1, a)); a += 1
            else:
                order.append((2, b)); b += 1
        yield order

def run(order):
    counter, reg = 0, {1: 0, 2: 0}
    for t, step in order:
        if step == 0:
            reg[t] = counter          # load
        elif step == 1:
            reg[t] += 1               # add
        else:
            counter = reg[t]          # store
    return counter

res = [run(o) for o in interleavings()]
print(len(res), "interleavings; final=2:", res.count(2),
      "final=1:", res.count(1))
```

Output: `20 interleavings; final=2: 2 final=1: 18`. Only the two serial orders (thread 1 entirely before thread 2, and the reverse) are correct.

**(b) Exhaustive check of mutual exclusion and progress** (a tiny model checker: explore every reachable state of two processes; each state is the program counters, flags and `turn`).

```python
from collections import deque

def step(proto, s, i):
    """Successor of state s when process i takes one step."""
    pc, f, turn = list(s[:2]), list(s[2:4]), s[4]
    o = 1 - i
    if pc[i] == 0:                    # set my flag
        f[i] = 1; pc[i] = 1
    elif pc[i] == 1:                  # give way (Peterson only)
        if proto == "peterson":
            turn = o
        pc[i] = 2
    elif pc[i] == 2:                  # wait condition
        if proto == "peterson":
            ok = not (f[o] and turn == o)
        else:
            ok = not f[o]             # flags-only variant
        if not ok:
            return []                 # blocked: no step
        pc[i] = 3
    elif pc[i] == 3:                  # in the critical section
        pc[i] = 4
    else:                             # exit: clear flag
        f[i] = 0; pc[i] = 0
    return [tuple(pc + f + [turn])]

def explore(proto):
    start = (0, 0, 0, 0, 0)           # pc0, pc1, flag0, flag1, turn
    seen, q = {start}, deque([start])
    both_in = stuck = False
    while q:
        s = q.popleft()
        both_in |= s[0] == 3 and s[1] == 3
        nxt = step(proto, s, 0) + step(proto, s, 1)
        stuck |= not nxt              # no process can move
        for n in nxt:
            if n not in seen:
                seen.add(n); q.append(n)
    return len(seen), both_in, stuck

for p in ("flags_only", "peterson"):
    print(p, explore(p))
```

Output: `flags_only (21, False, True)` and `peterson (26, False, False)`: neither protocol ever puts both processes in the critical section (mutual exclusion holds), but the flags-only protocol reaches a state where **no process can move** (deadlock, a progress failure), while Peterson's algorithm never does.

**(c) Producer–consumer with semaphores** (Python's `threading.Semaphore`, buffer of 3 slots, 8 items).

```python
import threading

N, items = 3, 8
buf, got = [], []
empty = threading.Semaphore(N)          # free slots
full = threading.Semaphore(0)           # filled slots
mutex = threading.Semaphore(1)          # protects buf

def producer():
    for i in range(1, items + 1):
        empty.acquire()                 # wait(empty)
        mutex.acquire()                 # wait(mutex)
        buf.append(i)                   # critical section
        mutex.release()                 # signal(mutex)
        full.release()                  # signal(full)

def consumer():
    for _ in range(items):
        full.acquire()                  # wait(full)
        mutex.acquire()
        got.append(buf.pop(0))          # critical section
        mutex.release()
        empty.release()                 # signal(empty)

t = [threading.Thread(target=producer),
     threading.Thread(target=consumer)]
for x in t: x.start()
for x in t: x.join()
print("consumed", got, "buffer left", buf)
```

Output: `consumed [1, 2, 3, 4, 5, 6, 7, 8] buffer left []`. The buffer never exceeds 3 items and the items arrive in order.

**(d) The same problem as a monitor** (`Condition` variables with the re-check loop required by Mesa semantics).

```python
import threading

class BoundedBuffer:
    """Monitor: one lock plus two condition variables."""
    def __init__(self, n):
        self.n, self.items = n, []
        self.lock = threading.Lock()
        self.not_full = threading.Condition(self.lock)
        self.not_empty = threading.Condition(self.lock)

    def put(self, x):
        with self.lock:                      # enter monitor
            while len(self.items) == self.n:
                self.not_full.wait()         # re-check (Mesa)
            self.items.append(x)
            self.not_empty.notify()

    def get(self):
        with self.lock:
            while not self.items:
                self.not_empty.wait()
            x = self.items.pop(0)
            self.not_full.notify()
            return x

bb, out = BoundedBuffer(2), []
P = threading.Thread(target=lambda: [bb.put(i) for i in range(6)])
C = threading.Thread(
    target=lambda: [out.append(bb.get()) for _ in range(6)])
P.start(); C.start(); P.join(); C.join()
print(out)
```

Output: `[0, 1, 2, 3, 4, 5]`. Complexity: each operation is $O(1)$ amortised (a `pop(0)` on a Python list is $O(n)$ for a buffer of $n$ items; use `collections.deque` for $O(1)$). Edge cases: the code assumes one producer and one consumer for the order guarantee; with several, the semaphore logic is unchanged but the order of items between threads is not fixed.

## 6. Worked Examples

### Worked Example 1: Semaphore trace of the bounded buffer

**Problem.** A buffer has $N=2$ slots. The producer produces items $a,b,c$ and the consumer consumes three items, interleaved as shown below. Using the blocking semaphore definition (a negative value counts the waiting processes), trace `empty`, `full` and the buffer, assuming `mutex` is always free when needed.

**Given.** Initially `empty = 2`, `full = 0`, buffer empty.

| Step | Action | `empty` | `full` | Buffer | Comment |
|---|---|---|---|---|---|
| 0 | initial | 2 | 0 | [ ] | |
| 1 | Producer: `wait(empty)`, insert $a$, `signal(full)` | 1 | 1 | [a] | |
| 2 | Producer: `wait(empty)`, insert $b$, `signal(full)` | 0 | 2 | [a, b] | buffer full |
| 3 | Producer: `wait(empty)` for $c$ | $-1$ | 2 | [a, b] | value negative: producer **blocks** |
| 4 | Consumer: `wait(full)`, remove $a$, `signal(empty)` | 0 | 1 | [b] | `signal` finds value $\le0$: wakes the producer |
| 5 | Producer resumes: insert $c$, `signal(full)` | 0 | 2 | [b, c] | |
| 6 | Consumer: `wait(full)`, remove $b$, `signal(empty)` | 1 | 1 | [c] | |
| 7 | Consumer: `wait(full)`, remove $c$, `signal(empty)` | 2 | 0 | [ ] | back to the initial values |
| 8 | Consumer: `wait(full)` again | 2 | $-1$ | [ ] | buffer empty: consumer **blocks** |

**Interpretation.** `empty` counts free slots and goes negative only when the producer must wait; `full` counts items and goes negative when the consumer must wait. At steps 0, 7 the invariant $\text{empty}+\text{full}=N$ holds; in between, the totals differ by the number of blocked processes or by a process in the middle of an operation. The mutex never matters in this trace because only one process is in the buffer code at a time; it is what makes the buffer update safe when both actually overlap. Complexity: $O(1)$ per operation.

### Worked Example 2: Using a semaphore to force ordering, and to detect a deadlock

**Problem.** (a) Process $P_1$ executes statement $A$ and $P_2$ executes statement $B$. How do you guarantee that $B$ executes only after $A$? (b) Two processes use semaphores $S$ and $Q$ (both initially 1): $P_1$: `wait(S); wait(Q); ...; signal(S); signal(Q)`; $P_2$: `wait(Q); wait(S); ...; signal(Q); signal(S)`. Show how they can deadlock and fix it.

**(a)** Use `sync = 0`. $P_1$: `A; signal(sync);`. $P_2$: `wait(sync); B;`. If $P_2$ arrives first, `wait(sync)` makes the value $-1$ and blocks it; $P_1$'s `signal` makes it 0 and wakes $P_2$. If $P_1$ runs first, the `signal` makes `sync = 1` and the later `wait` passes immediately. Either way $B$ follows $A$. Because a semaphore *remembers* the signal, no wake-up is lost.

**(b)** Interleaving: $P_1$: `wait(S)` ($S=0$); context switch; $P_2$: `wait(Q)` ($Q=0$); $P_1$: `wait(Q)` blocks ($Q=-1$); $P_2$: `wait(S)` blocks ($S=-1$). Each holds a semaphore needed by the other: **deadlock**. **Fix:** make both processes acquire the semaphores in the **same global order** ($S$ then $Q$). Then if $P_1$ holds $S$, $P_2$ cannot take $Q$ first, and a circular wait is impossible (the resource-ordering idea of Topic 12).

## 7. Comparative Analysis

| | Disable interrupts | Spinlock (test-and-set) | Semaphore | Monitor |
|---|---|---|---|---|
| Level | CPU | hardware instruction | OS primitive | language |
| Waiting | none (no preemption) | busy waiting | blocking (sleep) | blocking (sleep) |
| Multiprocessor | no | yes | yes | yes |
| Best for | few kernel instructions | very short sections | general synchronization, resource counting | structured shared objects |
| Main risk | system unresponsive | wasted CPU, no bounded waiting | misplaced wait/signal, deadlock | nested monitor calls |

| Problem | Shared state | Synchronization |
|---|---|---|
| Bounded buffer | buffer of $N$ slots | `mutex`, `empty = N`, `full = 0` |
| Readers–writers | database, `readcount` | `mutex`, `wrt` (readers first: writers may starve) |
| Dining philosophers | 5 chopsticks | semaphore per chopstick; avoid deadlock with at most 4 seated or ordering |

**Commonly confused.** A *mutex* is owned by the thread that locks it and only that thread should unlock it; a *semaphore* has no owner, and any process can signal it (so it can also be used for ordering and counting). A *condition variable* signal is lost if nobody waits; a *semaphore* signal is remembered.

## 8. Real-World Applications and Case Studies

- **Operating-system kernels** protect their queues and tables with spinlocks and mutexes; device drivers use semaphores for buffer handshakes.
- **Multithreaded servers** use thread-safe queues (bounded buffers) between acceptor and worker threads: the producer–consumer pattern is everywhere (logging, message queues, pipes).
- **Databases** use reader–writer locks and transactions to protect data.
- **Java and Python** provide monitors (`synchronized`, `wait/notify`, `Condition`), semaphores and concurrent queues.
- **Case study: priority inversion** *(supplementary)*: a famous 1997 spacecraft computer reset occurred when a low-priority task held a lock needed by a high-priority task while medium-priority tasks ran; the fix was priority inheritance.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** A race condition is not "two processes running at the same time"; it is shared data plus an unsynchronized read-modify-write. Even on one CPU, preemption between `load` and `store` causes it. Also, the absence of a bug in many test runs proves nothing (only 2 of 20 interleavings are correct and the failing ones may be rare in practice).

> **Watch Out:** In the bounded-buffer solution, `wait(empty)` / `wait(full)` must come **before** `wait(mutex)`. Reversing them lets a process sleep while holding the mutex, which deadlocks the whole system. The `signal` order is not critical, the `wait` order is.

> **Watch Out:** Do not confuse the three requirements: mutual exclusion is about *safety*, progress about *not blocking when the section is free*, bounded waiting about *no starvation*. A solution can satisfy mutual exclusion and still fail progress (the flags-only protocol) or bounded waiting (a plain spinlock).

> **Watch Out:** In a monitor with Mesa semantics, a condition must be re-tested with `while`, not `if`: after being woken, another process may have changed the state again. And a `signal` on a condition variable with no waiter is **lost**, unlike a semaphore.

## 10. Exam-Oriented Solved Problems

### Q1 (race condition; numerical)

*Two threads each execute `x = x + 2` once on a shared variable `x` initialised to 10 (three machine steps each). List all possible final values and give one interleaving for each wrong value.*

Correct (serial) result: $10+2+2=14$. The possible finals are 14 and 12. **Lost update:** T1 load (10), T2 load (10), T1 add and store 12, T2 add (12) and store 12, so the final value is 12. 12 arises whenever both loads happen before the first store. No interleaving gives less than 12 or any other value, because each thread writes (its loaded value + 2).

### Q2 (semaphore value trace; numerical)

*A counting semaphore `S` is initialised to 3. The operations (in order) are: `wait` by A, B, C, D, E, then `signal` by someone, then `signal`. Give the value after each operation, the blocked processes and the one woken, using the blocking definition.*

| Op | Value | Blocked processes |
|---|---|---|
| initial | 3 | none |
| wait (A) | 2 | none |
| wait (B) | 1 | none |
| wait (C) | 0 | none |
| wait (D) | $-1$ | D |
| wait (E) | $-2$ | D, E |
| signal | $-1$ | E (D is woken) |
| signal | 0 | none (E is woken) |

Interpretation: three processes are inside (holding the resource); a negative value $-k$ means $k$ are blocked; each `signal` wakes one blocked process (FIFO here, to avoid starvation).

### Q3 (dining philosophers; analytical)

*Why can the naive five-philosopher solution deadlock, and how does allowing at most four philosophers fix it?*

Deadlock needs a circular wait: if all five pick up their left chopstick simultaneously, each holds one and waits for the next, which is held by its neighbour. With a semaphore `room = 4`, at most four philosophers compete for five chopsticks; by the pigeonhole principle at least one of them can always obtain both chopsticks, eat, and release them, so progress is guaranteed. (Starvation of an individual philosopher can still occur unless the queue discipline is fair.)

### Q4 (properties; MCQ)

*A solution to the critical-section problem lets process $P_0$ be overtaken by $P_1$ an unbounded number of times while $P_0$ waits. Which requirement is violated? (i) mutual exclusion, (ii) progress, (iii) bounded waiting, (iv) atomicity.*

**(iii) bounded waiting.** Mutual exclusion is about two processes inside at once; progress about the entry decision when the section is free; unbounded overtaking is exactly starvation.

## 11. Independent Practice Questions

1. Define a race condition and a critical section. Show, with the three-instruction expansion, how `balance = balance - 50` run by two threads on `balance = 200` can produce 150 instead of 100, and state the three requirements any solution must meet.

2. Explain Peterson's algorithm and prove mutual exclusion, progress and bounded waiting for it. Show why removing the `turn` variable (using only the flags) breaks one of the requirements, and which.

3. A counting semaphore `S` starts at 2. Trace the value and the queue after: `wait` by P1, P2, P3, P4, then `signal`, `signal`, `signal`. Then write the semaphore solution of the bounded buffer with $N=4$ slots and trace it for a producer that produces 6 items before the consumer starts, stating at which item the producer blocks.

4. Write a monitor for the readers–writers problem (readers' preference) with condition variables, and explain why `while` is used instead of `if` in the waiting loop. Describe how writers can starve and one way to prevent it.

5. Compare deadlock, starvation and livelock with an example of each from the dining philosophers or the readers–writers problem, and discuss which of the three requirements for a critical-section solution prevents each.

## 12. Quick Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Race condition | result depends on the interleaving of unsynchronized accesses to shared data |
| Critical section | code that accesses shared data; one process at a time |
| Atomic operation | indivisible; no one sees it half-done |
| Semaphore | integer accessed only by atomic `wait` (P) and `signal` (V) |
| Monitor | module with shared data and procedures; one active process; condition variables |
| Deadlock / starvation / livelock | blocked forever mutually / one process denied indefinitely / busy changing state without progress |

### Critical-section requirements

Mutual exclusion; progress; bounded waiting.

### Tools

- Peterson: `flag[i]=true; turn=j; while(flag[j] && turn==j);` ... `flag[i]=false`.
- Test-and-set spinlock: mutual exclusion and progress, no bounded waiting.
- Semaphore: `wait`: value$--$, block if $<0$; `signal`: value$++$, wake one if $\le0$. Binary for mutex, counting for resources, value 0 for ordering.
- Monitor: automatic mutual exclusion; `x.wait()` releases the monitor, `x.signal()` wakes one (lost if none); Mesa: use `while`.

### Classic problems

- Bounded buffer: `mutex=1, empty=N, full=0`; `wait(empty|full)` **before** `wait(mutex)`.
- Readers–writers (readers first): `mutex`, `wrt`, `readcount`; writers may starve.
- Dining philosophers: deadlock if all take left first; fix with at most $N-1$ seated, ordering, or asymmetry.

### Formulas

- Interleavings: $\binom{m+n}{m}$; two 3-step threads: 20 (2 correct for `counter++`).
- Semaphore value $=S_0-n_w+n_s$; buffer items $=n_p-n_c$; $\text{empty}+\text{full}=N$.

### Traps

- Wrong order of `wait` calls deadlocks; test with `while`, not `if`, in monitors.
- A semaphore remembers a signal, a condition variable does not.
- Mutual exclusion alone is not a full solution.

## 13. Further Reading and Knowledge Connections

**Connections.** *Topic 9* (threads share data, so they need synchronization; blocked processes are in the Waiting state); *Topic 10* (preemption causes the interleavings; priority inversion); *Topic 12* (deadlock conditions and avoidance; resource ordering); *Topic 15* (lab: producer–consumer with semaphores or monitors).

**Established textbook sources.**

- A. Silberschatz, P. Galvin and G. Gagne, *Operating System Concepts* (process synchronization, classic problems, monitors).
- A. S. Tanenbaum and H. Bos, *Modern Operating Systems* (interprocess communication, Peterson, semaphores, monitors).
- R. Arpaci-Dusseau and A. Arpaci-Dusseau, *Operating Systems: Three Easy Pieces* (concurrency chapters: locks, condition variables, semaphores), free online.
- M. Singhal and N. Shivratri, *Advanced Concepts in Operating Systems* (distributed mutual exclusion), as in the curriculum.

**Optional advanced material (supplementary).** Memory models and barriers, lock-free data structures, transactional memory, distributed mutual exclusion, formal verification by model checking (as in Section 5b).
