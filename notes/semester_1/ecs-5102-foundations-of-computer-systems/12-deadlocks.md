# Deadlocks

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** Four cars arrive at a crossroads at the same moment, each one waiting for the car on its right to move. Nobody can move first, and nobody will, no matter how long they wait. That is a **deadlock**: a group of processes each holding something the others need while waiting for something the others hold, so that none can ever proceed. The operating system cannot make processes "polite"; it must either arrange resources so that this standoff can never form, steer around it by being careful about what it grants, or notice it after the fact and break it.

**The problem.** Processes compete for a limited number of resources (printers, locks, memory blocks, files). Following the synchronization tools of Topic 11, a process can hold one resource and request another. If the requests form a cycle, the system freezes for those processes, and the resources they hold are unavailable to everybody else.

**Relevance.** Deadlock handling is a standard OS topic with a very standard set of numerical problems (Banker's algorithm) and diagrams (resource-allocation graphs).

**Prerequisites:** processes and the Waiting state (Topic 9), semaphores and mutual exclusion (Topic 11).

```mermaid
flowchart TD
  D["Deadlock handling"] --> P["Prevention<br/>break one necessary condition"]
  D --> A["Avoidance<br/>grant only if state stays safe<br/>Banker's algorithm"]
  D --> DT["Detection and recovery<br/>allow it, find it, fix it"]
  D --> I["Ignore<br/>the ostrich approach"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Deadlock and the resource model

**Definition.** A set of processes is in a **deadlock** if every process in the set is waiting for an event (typically the release of a resource) that can be caused only by another process in the set.

**Intuition.** A circular queue where everybody waits for the next person to leave.

**The resource model.** A system has resource **types** $R_1,\dots,R_m$ (CPU cycles, memory, files, I/O devices, locks), and type $R_j$ has $W_j$ identical **instances**. A process uses a resource in three steps: **request** (wait if unavailable), **use**, **release**.

**Necessary conditions (Coffman conditions).** A deadlock can arise **only if all four hold simultaneously**:

| Condition | Meaning |
|---|---|
| **Mutual exclusion** | at least one resource is non-sharable: only one process can use it at a time |
| **Hold and wait** | a process holds at least one resource while waiting to acquire more held by others |
| **No preemption** | a resource can be released only voluntarily by the process holding it |
| **Circular wait** | there is a set of waiting processes $\{P_0,\dots,P_k\}$ in which $P_i$ waits for a resource held by $P_{i+1}$ and $P_k$ waits for one held by $P_0$ |

These conditions are **necessary, not sufficient** in general: they must all hold for a deadlock, but all four holding (for multi-instance resources) does not by itself prove one exists. They are also **independent in the sense that breaking any one** prevents deadlock, which is the basis of prevention (Section 2.4).

**Deadlock versus starvation.** In a deadlock the whole group is stuck forever; in starvation one process waits indefinitely while others progress (Topic 11).

### 2.2 Resource-Allocation Graph (RAG)

**Definition.** A **resource-allocation graph** is a directed graph $G=(V,E)$ that shows who holds and who wants what. Vertices $V$ are the processes $P=\{P_1,\dots,P_n\}$ (drawn as circles) and the resource types $R=\{R_1,\dots,R_m\}$ (drawn as rectangles, with one dot per instance). Edges:

| Edge | Notation | Meaning |
|---|---|---|
| **Request edge** | $P_i\to R_j$ | $P_i$ has requested an instance of $R_j$ and is waiting |
| **Assignment edge** | $R_j\to P_i$ | an instance of $R_j$ is allocated to $P_i$ |

*(Supplementary: a **claim edge** $P_i\dashrightarrow R_j$ shows that $P_i$ may request $R_j$ in future; it is used in the RAG-based avoidance algorithm for single-instance resources.)*

**Reading cycles (deadlock characterization).**

- If the graph has **no cycle**, there is **no deadlock**.
- If the graph has a cycle and every resource type has **exactly one instance**, there **is a deadlock** (the cycle is necessary and sufficient).
- If the graph has a cycle and some types have **several instances**, there **may** be a deadlock: the cycle is necessary but not sufficient.

**Example 1: cycle and deadlock** ($R_1$ and $R_2$ have one instance each). $P_1$ holds $R_1$ and requests $R_2$; $P_2$ holds $R_2$ and requests $R_1$.

```mermaid
flowchart LR
  R1["R1 (1 instance)"] -->|assigned| P1(("P1"))
  P1 -->|requests| R2["R2 (1 instance)"]
  R2 -->|assigned| P2(("P2"))
  P2 -->|requests| R1
```

The cycle $P_1\to R_2\to P_2\to R_1\to P_1$ with single-instance resources is a deadlock: neither process can get what it needs, and neither will release what it holds.

**Example 2: cycle but no deadlock** ($R_1$ has two instances, $R_2$ one). $P_2$ and $P_3$ each hold one instance of $R_1$, $P_1$ holds $R_2$; $P_1$ requests $R_1$ and $P_2$ requests $R_2$.

```mermaid
flowchart LR
  R1["R1 (2 instances)"] -->|assigned| P2(("P2"))
  R1 -->|assigned| P3(("P3"))
  P1(("P1")) -->|requests| R1
  P2 -->|requests| R2["R2 (1 instance)"]
  R2 -->|assigned| P1
```

The graph has the cycle $P_1\to R_1\to P_2\to R_2\to P_1$, but $P_3$ is **not waiting** for anything: it will finish and release its instance of $R_1$, which can be given to $P_1$; $P_1$ then finishes and releases $R_2$ for $P_2$. The cycle disappears, so there is **no deadlock**.

### 2.3 Safe states and deadlock avoidance

**Definition.** A state is **safe** if there exists an order of execution of all processes, a **safe sequence** $\langle P_1,P_2,\dots,P_n\rangle$, such that each $P_i$ can obtain all the resources it may still request using the currently available resources plus those held by all $P_j$ with $j<i$ (which will have finished and released them). A state with no such sequence is **unsafe**.

**Intuition.** A banker who lends only if, after every loan, she can still guarantee that *every* customer will eventually be able to borrow their declared maximum and repay.

**Relationships.**

- **Safe $\Rightarrow$ no deadlock** (and none can arise if the system only moves between safe states).
- **Unsafe** does **not** mean deadlocked: it means the system *may* deadlock depending on how processes behave. A deadlocked state is always unsafe.

```mermaid
flowchart TD
  ALL["All states"] --> SAFE["Safe states<br/>no deadlock possible"]
  ALL --> UNS["Unsafe states"]
  UNS --> DL["Deadlocked states<br/>(subset of unsafe)"]
```

**Avoidance** asks each process to declare its **maximum** claim in advance. The OS grants a request only if the resulting state is safe; otherwise the process waits, even though the resources are free. Avoidance therefore keeps resource utilization lower than allowing deadlock and recovering, but never needs recovery.

### 2.4 Deadlock prevention

**Idea.** Design the system so that **at least one** of the four conditions can never hold.

| Condition to break | Method | Drawbacks |
|---|---|---|
| **Mutual exclusion** | make resources sharable (read-only files); use spooling for printers | impossible for inherently non-sharable resources (a writable file, a mutex) |
| **Hold and wait** | a process must request **all** resources at once before starting, or must release everything before requesting more | low utilization (resources held long before use); starvation of processes needing popular resources |
| **No preemption** | if a request cannot be granted, the process releases what it holds and restarts later; or the OS takes resources from waiting processes | only works for resources whose state can be saved and restored (CPU registers, memory), not printers or locks |
| **Circular wait** | impose a **total order** on resource types and require each process to request resources in increasing order | programmers must follow the order; the order may be inconvenient |

**Why resource ordering works.** Assign each resource type a unique number $F(R_j)$. If every process requests resources only in increasing order of $F$, then in any cycle $P_0\to P_1\to\dots\to P_0$ in which each $P_i$ holds $R_i$ and waits for $R_{i+1}$ we would need $F(R_0)<F(R_1)<\dots<F(R_0)$, a contradiction; so circular wait is impossible. (This is also the fix for the two-semaphore deadlock in Topic 11.)

### 2.5 Banker's algorithm (deadlock avoidance, multiple instances)

**Setting.** $n$ processes and $m$ resource types. The algorithm keeps the following data structures:

| Structure | Size | Meaning |
|---|---|---|
| $\text{Available}[j]$ | $m$ | number of free instances of $R_j$ |
| $\text{Max}[i][j]$ | $n\times m$ | maximum demand of $P_i$ for $R_j$ (declared in advance) |
| $\text{Allocation}[i][j]$ | $n\times m$ | instances of $R_j$ currently held by $P_i$ |
| $\text{Need}[i][j]$ | $n\times m$ | remaining need: $\text{Need}[i][j]=\text{Max}[i][j]-\text{Allocation}[i][j]$ |

Vectors are compared component-wise: $X\le Y$ means $X[j]\le Y[j]$ for every $j$.

**Safety algorithm** (is the current state safe?).

1. Let $\text{Work}=\text{Available}$ and $\text{Finish}[i]=\text{false}$ for all $i$.
2. Find an $i$ with $\text{Finish}[i]=\text{false}$ and $\text{Need}_i\le\text{Work}$. If none exists, go to step 4.
3. $\text{Work}\leftarrow\text{Work}+\text{Allocation}_i$; $\text{Finish}[i]\leftarrow\text{true}$; append $P_i$ to the sequence; go to step 2.
4. If $\text{Finish}[i]=\text{true}$ for **all** $i$, the state is **safe** (the order of appending is a safe sequence); otherwise it is **unsafe**.

*Why it is correct:* a process whose need fits within $\text{Work}$ can run to completion and return everything it holds, which only increases $\text{Work}$; if all processes can be finished this way the state is safe, and if the algorithm gets stuck, no process can ever be certain of finishing, so the state is unsafe (the order in which satisfiable processes are chosen does not affect the final answer, since finishing a process never reduces $\text{Work}$).

**Resource-request algorithm** (process $P_i$ requests the vector $\text{Request}_i$).

1. If $\text{Request}_i>\text{Need}_i$ (in some component), raise an error: the process exceeded its declared maximum.
2. If $\text{Request}_i>\text{Available}$, $P_i$ must **wait** (resources not available).
3. Otherwise **pretend** to allocate: $\text{Available}\leftarrow\text{Available}-\text{Request}_i$; $\text{Allocation}_i\leftarrow\text{Allocation}_i+\text{Request}_i$; $\text{Need}_i\leftarrow\text{Need}_i-\text{Request}_i$.
4. Run the **safety algorithm** on the new state. If safe, the allocation is made permanent; if unsafe, restore the old state and make $P_i$ wait.

### 2.6 Deadlock detection and recovery

**Detection.** If the system uses neither prevention nor avoidance, it must be able to **detect** a deadlock and **recover**.

- *Single instance of each resource type:* maintain a **wait-for graph** (the RAG with the resource nodes removed: $P_i\to P_j$ if $P_i$ waits for a resource held by $P_j$) and run a cycle-detection algorithm periodically; a cycle means a deadlock. Cost $O(n^2)$.
- *Several instances:* the **detection algorithm** is like the safety algorithm but uses the current $\text{Request}$ matrix instead of $\text{Need}$ (optimistic: assume a process that can proceed will finish):
  1. $\text{Work}=\text{Available}$; $\text{Finish}[i]=\text{false}$ if $\text{Allocation}_i\ne0$, else true.
  2. Find $i$ with $\text{Finish}[i]=\text{false}$ and $\text{Request}_i\le\text{Work}$; if none, go to 4.
  3. $\text{Work}\leftarrow\text{Work}+\text{Allocation}_i$; $\text{Finish}[i]\leftarrow\text{true}$; go to 2.
  4. Every $i$ with $\text{Finish}[i]=\text{false}$ is **deadlocked**.

**When to run it.** At every request (immediate detection but costly), at fixed intervals, or when CPU utilization drops.

**Recovery.**

| Approach | How | Considerations |
|---|---|---|
| **Process termination** | abort **all** deadlocked processes (certain, costly), or abort **one at a time** until the cycle is gone | choose the victim by priority, work done so far, resources held, number of resources still needed |
| **Resource preemption** | take resources from some processes and give them to others | choose a victim, **roll back** the victim to a safe state, avoid **starvation** (the same victim every time) |

### 2.7 Comparison of the four strategies

| | Prevention | Avoidance | Detection and recovery | Ignore |
|---|---|---|---|---|
| Idea | make a condition impossible | keep the state safe | allow, detect, then break | assume it is rare |
| Information needed | none (a design rule) | maximum claims in advance | current requests and allocations | none |
| Run-time cost | low | high (safety check per request) | periodic detection | none |
| Resource utilization | lowest (restrictive) | medium (may delay safe requests) | highest (no restriction) | highest |
| Deadlock possible? | never | never (if processes declare truthfully) | yes, temporarily | yes |
| Used by | resource ordering in kernels and applications | rare in practice (claims unknown) | databases (abort a transaction), some OS | most general-purpose OSes, UNIX and Windows |

## 3. Detailed Working Mechanisms

**Why deadlock appears in practice.** Locks acquired in different orders by different threads (a thread transfers money from account A to B while another transfers from B to A, each locking "its" account first), nested resource requests, and bounded resources (a pool of buffers or a limit on open files) give hold-and-wait with circular dependencies.

**The Banker's algorithm as a loop.** For each request: (i) check against the declared maximum, (ii) check against what is free, (iii) simulate the grant, (iv) test the simulated state with the safety algorithm, (v) commit or roll back. The safety algorithm repeatedly "runs" a process that can finish, collecting its resources, so that the state is safe exactly when every process can be run to completion in some order using the pool as it grows.

**Interaction with other topics.** Blocked processes sit in the Waiting state and never reach Ready (Topic 9), so the scheduler cannot help; the semaphores and monitors of Topic 11 are the usual resources.

## 4. Mathematical Foundations and Derivations

### 4.1 Minimum number of resources that makes deadlock impossible

**Claim.** A system has $R$ identical instances of one resource type and $n$ processes, process $i$ needing at most $c_i$ instances (and each holding some while waiting for the rest). The system is **deadlock-free** if

$$R\ \ge\ \sum_{i=1}^{n}(c_i-1)+1$$

where $c_i$ is the maximum number of instances process $i$ ever needs. **Proof.** The worst case for deadlock is that every process holds $c_i-1$ instances (one less than needed) and waits for one more. That uses $\sum(c_i-1)$ instances. If $R\ge\sum(c_i-1)+1$, at least one instance remains free, so some process can obtain its last instance, finish, and release all it holds, which lets the others proceed one after another. If $R\le\sum(c_i-1)$, all processes can reach the all-waiting state, a deadlock. $\blacksquare$ For $n$ processes each needing $k$: $R_{\min}=n(k-1)+1$; for example $n=3$, $k=4$ gives $R\ge10$.

### 4.2 Complexity of the Banker's safety algorithm

The safety algorithm performs at most $n$ passes (each pass finishes at least one process, or stops). In each pass it examines up to $n$ processes and compares an $m$-component vector:

$$T=O(n\cdot n\cdot m)=O(m\,n^2)$$

where $n$ is the number of processes and $m$ the number of resource types. The detection algorithm has the same $O(mn^2)$ cost. Space is $O(nm)$ for the matrices.

## 5. Executable Model: Banker's Safety, Request and Detection

```python
def need_matrix(maximum, alloc):
    return [[m - a for m, a in zip(mr, ar)]
            for mr, ar in zip(maximum, alloc)]

def leq(x, y):                           # component-wise x <= y
    return all(a <= b for a, b in zip(x, y))

def is_safe(avail, alloc, need):
    """Safety algorithm -> (safe?, sequence, work history)."""
    work, n = list(avail), len(alloc)
    done, seq, hist = [False] * n, [], []
    while len(seq) < n:
        for i in range(n):
            if not done[i] and leq(need[i], work):
                work = [w + a for w, a in zip(work, alloc[i])]
                done[i] = True
                seq.append(i); hist.append(work)
                break
        else:                            # nobody can finish
            return False, seq, hist
    return True, seq, hist

def request(pid, req, avail, alloc, need):
    """Resource-request algorithm -> (granted?, message)."""
    if not leq(req, need[pid]):
        return False, "error: exceeds maximum claim"
    if not leq(req, avail):
        return False, "wait: resources not available"
    av = [a - r for a, r in zip(avail, req)]     # pretend to grant
    al = [row[:] for row in alloc]
    nd = [row[:] for row in need]
    al[pid] = [a + r for a, r in zip(al[pid], req)]
    nd[pid] = [x - r for x, r in zip(nd[pid], req)]
    ok, seq, _ = is_safe(av, al, nd)
    if ok:
        return True, "granted, safe sequence " + str(seq)
    return False, "denied: unsafe state"

def detect(avail, alloc, req):
    """Deadlock detection -> list of deadlocked processes."""
    work, n = list(avail), len(alloc)
    done = [all(a == 0 for a in alloc[i]) for i in range(n)]
    changed = True
    while changed:
        changed = False
        for i in range(n):
            if not done[i] and leq(req[i], work):
                work = [w + a for w, a in zip(work, alloc[i])]
                done[i] = changed = True
    return [i for i in range(n) if not done[i]]

alloc = [[0,1,0], [2,0,0], [3,0,2], [2,1,1], [0,0,2]]
maxm = [[7,5,3], [3,2,2], [9,0,2], [2,2,2], [4,3,3]]
avail = [3, 3, 2]
need = need_matrix(maxm, alloc)
print("need", need)
ok, seq, hist = is_safe(avail, alloc, need)
print("safe", ok, "sequence", seq)
for p, w in zip(seq, hist):
    print(f"  after P{p}: work = {w}")
print(request(1, [1, 0, 2], avail, alloc, need))
print(request(4, [3, 3, 0], avail, alloc, need))
```

Output:

```text
need [[7, 4, 3], [1, 2, 2], [6, 0, 0], [0, 1, 1], [4, 3, 1]]
safe True sequence [1, 3, 0, 2, 4]
  after P1: work = [5, 3, 2]
  after P3: work = [7, 4, 3]
  after P0: work = [7, 5, 3]
  after P2: work = [10, 5, 5]
  after P4: work = [10, 5, 7]
(True, 'granted, safe sequence [1, 3, 0, 2, 4]')
(False, 'denied: unsafe state')
```

Explanation: `is_safe` is the safety algorithm; `request` simulates the grant on **copies** of the matrices and runs the safety test, so a refused request leaves the real state untouched; `detect` differs from `is_safe` only in using the current requests instead of the maximum future needs and in marking processes that hold nothing as already finished. A safe state usually has several safe sequences (here $\langle P_1,P_3,P_4,P_0,P_2\rangle$ is also valid, because after $P_3$ finishes, $P_4$'s need $(4,3,1)$ fits in $(7,4,3)$): the algorithm reports the first it finds by scanning from $P_0$, and any valid sequence is an acceptable answer. Complexity $O(mn^2)$.

## 6. Worked Examples

### Worked Example 1: Banker's algorithm, safety and requests

**Problem.** A system has 5 processes $P_0,\dots,P_4$ and 3 resource types $A$ (10 instances), $B$ (5), $C$ (7). At time $T_0$:

| Process | Allocation (A B C) | Max (A B C) |
|---|---|---|
| $P_0$ | 0 1 0 | 7 5 3 |
| $P_1$ | 2 0 0 | 3 2 2 |
| $P_2$ | 3 0 2 | 9 0 2 |
| $P_3$ | 2 1 1 | 2 2 2 |
| $P_4$ | 0 0 2 | 4 3 3 |

(a) Compute Need and Available. (b) Is the state safe? Give a safe sequence. (c) $P_1$ requests $(1,0,2)$: can it be granted? (d) Then $P_4$ requests $(3,3,0)$ and $P_0$ requests $(0,2,0)$: what happens?

**(a)** Total allocation $=(0+2+3+2+0,\ 1+0+0+1+0,\ 0+0+2+1+2)=(7,2,5)$; $\text{Available}=(10,5,7)-(7,2,5)=(3,3,2)$. $\text{Need}=\text{Max}-\text{Allocation}$:

| Process | Need (A B C) |
|---|---|
| $P_0$ | 7 4 3 |
| $P_1$ | 1 2 2 |
| $P_2$ | 6 0 0 |
| $P_3$ | 0 1 1 |
| $P_4$ | 4 3 1 |

**(b) Safety algorithm**, starting with $\text{Work}=(3,3,2)$:

| Iteration | Chosen process | Check $\text{Need}\le\text{Work}$ | New Work $=\text{Work}+\text{Alloc}$ | Finish so far |
|---|---|---|---|---|
| 1 | $P_0$? | $(7,4,3)\le(3,3,2)$ no | | |
| 1 | $P_1$ | $(1,2,2)\le(3,3,2)$ yes | $(3,3,2)+(2,0,0)=(5,3,2)$ | $P_1$ |
| 2 | $P_3$ | $(0,1,1)\le(5,3,2)$ yes ($P_0$, $P_2$ fail) | $(5,3,2)+(2,1,1)=(7,4,3)$ | $P_1,P_3$ |
| 3 | $P_0$ | $(7,4,3)\le(7,4,3)$ yes | $(7,4,3)+(0,1,0)=(7,5,3)$ | $P_1,P_3,P_0$ |
| 4 | $P_2$ | $(6,0,0)\le(7,5,3)$ yes | $(7,5,3)+(3,0,2)=(10,5,5)$ | $+P_2$ |
| 5 | $P_4$ | $(4,3,1)\le(10,5,5)$ yes | $(10,5,5)+(0,0,2)=(10,5,7)$ | all |

Everyone can finish: the state is **safe**, with safe sequence $\langle P_1,P_3,P_0,P_2,P_4\rangle$ (others, such as $\langle P_1,P_3,P_4,P_0,P_2\rangle$, also work). The final $\text{Work}=(10,5,7)$ equals the total resources, as it must.

**(c) $P_1$ requests $(1,0,2)$.** Check: $(1,0,2)\le\text{Need}_1=(1,2,2)$ yes; $(1,0,2)\le\text{Available}=(3,3,2)$ yes. Pretend to grant: $\text{Available}=(2,3,0)$, $\text{Alloc}_1=(3,0,2)$, $\text{Need}_1=(0,2,0)$. Safety test: $P_1$ needs $(0,2,0)\le(2,3,0)$, finishes, $\text{Work}=(5,3,2)$; then $P_3$, $P_0$, $P_2$, $P_4$ as before. Safe, so the request is **granted**.

**(d) Next requests (state after (c): Available $(2,3,0)$).**

- $P_4$ requests $(3,3,0)$: $(3,3,0)\le\text{Need}_4=(4,3,1)$ yes, but $(3,3,0)\le(2,3,0)$ **no**: $P_4$ must **wait** (not enough resources).
- $P_0$ requests $(0,2,0)$: $\le\text{Need}_0=(7,4,3)$ and $\le(2,3,0)$. Pretend: $\text{Available}=(2,1,0)$, $\text{Alloc}_0=(0,3,0)$, $\text{Need}_0=(7,2,3)$. Safety test: $\text{Work}=(2,1,0)$; no process has $\text{Need}\le(2,1,0)$ ($P_1$ needs $(0,2,0)$: needs 2 of B but only 1 free; $P_3$ needs $(0,1,1)$: no C; others larger). Nobody can finish: **unsafe**, so the request is **denied** even though the resources are free; $P_0$ waits.

**Interpretation.** Avoidance sometimes makes a process wait although resources are available: the price of keeping the system always safe. The results of (c) and (d) agree with the program of Section 5. Complexity per check $O(mn^2)$.

### Worked Example 2: Deadlock detection

**Problem.** Five processes, three types $A$ (7), $B$ (2), $C$ (6). At time $T_0$:

| Process | Allocation (A B C) | Request (A B C) |
|---|---|---|
| $P_0$ | 0 1 0 | 0 0 0 |
| $P_1$ | 2 0 0 | 2 0 2 |
| $P_2$ | 3 0 3 | 0 0 0 |
| $P_3$ | 2 1 1 | 1 0 0 |
| $P_4$ | 0 0 2 | 0 0 2 |

$\text{Available}=(0,0,0)$ (check: total allocated $=(7,2,6)$). (a) Is the system deadlocked? (b) What if $P_2$ now makes an additional request $(0,0,1)$?

**(a)** $\text{Work}=(0,0,0)$. $P_0$ requests nothing: $\text{Work}=(0,1,0)$. $P_2$ requests nothing: $\text{Work}=(3,1,3)$. $P_3$ requests $(1,0,0)\le(3,1,3)$: $\text{Work}=(5,2,4)$. $P_1$ requests $(2,0,2)\le(5,2,4)$: $\text{Work}=(7,2,4)$. $P_4$ requests $(0,0,2)\le(7,2,4)$: $\text{Work}=(7,2,6)$. All finish: **no deadlock** (sequence $\langle P_0,P_2,P_3,P_1,P_4\rangle$).

**(b)** With $\text{Request}_2=(0,0,1)$: $P_0$ finishes, $\text{Work}=(0,1,0)$. $P_2$ needs $(0,0,1)\not\le(0,1,0)$; $P_1$ needs $(2,0,2)$ no; $P_3$ needs $(1,0,0)$ no; $P_4$ needs $(0,0,2)$ no. Stuck: **$P_1,P_2,P_3,P_4$ are deadlocked** (the same result as the program: `[1, 2, 3, 4]`). Recovery: abort $P_2$ (releasing $(3,0,3)$) and the rest can finish.

**Interpretation.** The detection algorithm is optimistic: it assumes a process whose current request can be met will finish and release its holdings. A deadlock is reported only if some processes can never be satisfied.

## 7. Comparative Analysis

| | Safe state | Unsafe state | Deadlocked state |
|---|---|---|---|
| Deadlock possible? | no | possibly | already |
| Safe sequence exists? | yes | no | no |
| Reachable under avoidance? | yes (always) | never (requests that lead to it are delayed) | never |

| | Banker's (avoidance) | Detection algorithm |
|---|---|---|
| Matrix used | Need (future maximum) | Request (current) |
| Assumption | processes may need their full maximum | processes finish if their current request can be met |
| Decision | grant or delay a request | find which processes are deadlocked |
| Runs | before granting | periodically or on suspicion |

**Commonly confused:** *unsafe* is not *deadlock*; a cycle in a RAG is a deadlock only for single-instance resources; the four conditions are necessary conditions, so removing one prevents deadlock, but having all four is not by itself a deadlock for multi-instance resources.

## 8. Real-World Applications and Case Studies

- **Databases** detect deadlocks between transactions (a wait-for graph, with a periodic cycle check) and abort a victim transaction; this is the recovery-by-termination approach.
- **Operating systems and threaded programs** mostly ignore deadlocks and rely on programmers to follow a **lock ordering** (the Linux kernel documents lock orders; tools such as `lockdep` check them).
- **Resource ordering** is the standard prevention technique in applications: always lock accounts or files in a global order (for example by ID).
- **Banker's algorithm** is mostly of theoretical and teaching value, because processes rarely know their maximum claims, but the idea (admission control based on safety) is used in resource managers.
- **Case: two-account transfer** with locks acquired in "from, to" order can deadlock when two transfers go in opposite directions; acquiring the locks in order of account ID removes the cycle.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** An unsafe state is not a deadlock, and a deadlock is always an unsafe state. The Banker's algorithm denies a request that leads to an **unsafe** state even though no deadlock exists yet, which is why a request can be refused when the resources are free.

> **Watch Out:** A cycle in a resource-allocation graph means deadlock **only if every resource type has a single instance**. With multiple instances, a cycle is necessary but not sufficient: check whether a process outside the cycle can release an instance (Example 2). In numerical problems, run the detection or safety algorithm instead of trusting the picture.

> **Watch Out:** In the safety algorithm compare $\text{Need}\le\text{Work}$, not $\text{Max}\le\text{Work}$, and add the process's **Allocation** (not its Need or Max) to $\text{Work}$ when it finishes. Also compute $\text{Available}$ as total minus the column sums of Allocation. Mixing up these steps is the most frequent source of wrong answers.

> **Watch Out:** Preventing deadlock by ordering resources removes **circular wait** only; it does not remove the other three conditions. And a safe sequence is not unique, so a different valid sequence from the textbook's is not an error.

## 10. Exam-Oriented Solved Problems

### Q1 (minimum resources; numerical)

*A system has 3 processes, each needing at most 4 tape drives. What is the minimum number of drives that guarantees deadlock freedom?*

From Section 4.1: $R\ge n(k-1)+1=3(4-1)+1=10$. Check: with 9 drives each process can hold 3 and wait for the fourth (deadlock); with 10 one drive is free, so one process completes and releases 4, and the others follow.

### Q2 (RAG interpretation; analytical)

*Resources $R_1$ and $R_2$ have one instance each. $P_1$ holds $R_1$ and requests $R_2$; $P_2$ holds $R_2$ and requests $R_3$; $P_3$ holds $R_3$ (one instance) and requests $R_1$. Is there a deadlock? What changes if $R_3$ had two instances and the second were held by $P_4$, which is not waiting?*

The graph has the cycle $P_1\to R_2\to P_2\to R_3\to P_3\to R_1\to P_1$. With one instance per resource the cycle means **deadlock** of $P_1,P_2,P_3$. If $R_3$ has two instances and the second is held by $P_4$ (running, not waiting), the cycle still exists but $P_4$ will finish and release its instance of $R_3$, which $P_2$ obtains; $P_2$ finishes and releases $R_2$ for $P_1$; $P_1$ releases $R_1$ for $P_3$: **no deadlock**.

### Q3 (safety check on a small system; numerical)

*Two processes and two resource types with total $(2,2)$. $P_1$: Allocation $(1,0)$, Max $(2,1)$; $P_2$: Allocation $(0,1)$, Max $(1,2)$. Is the state safe? What is the Available vector?*

Total allocation $=(1,0)+(0,1)=(1,1)$, so $\text{Available}=(2,2)-(1,1)=(1,1)$. Needs: $P_1=(2,1)-(1,0)=(1,1)$ and $P_2=(1,2)-(0,1)=(1,1)$. $P_1$: $(1,1)\le(1,1)$, so it can finish and $\text{Work}=(1,1)+(1,0)=(2,1)$; $P_2$: $(1,1)\le(2,1)$, so it finishes too. The state is **safe**, with safe sequence $\langle P_1,P_2\rangle$ ($\langle P_2,P_1\rangle$ also works). If the totals were only $(1,1)$ the Available vector would be $(0,0)$ and neither process could finish: an unsafe (here deadlocked) state.

### Q4 (prevention and MCQ)

*(a) Show how resource ordering prevents the two-lock deadlock of two threads that lock $A$ then $B$ and $B$ then $A$. (b) MCQ: which Coffman condition does "request all resources before starting" break? (i) mutual exclusion, (ii) hold and wait, (iii) no preemption, (iv) circular wait.*

(a) Give $A$ number 1 and $B$ number 2 and require ascending acquisition. The second thread must now lock $A$ before $B$ as well. If one thread holds $A$ the other cannot hold $B$ without $A$, so a cycle ($T_1$ holds $A$ wants $B$, $T_2$ holds $B$ wants $A$) cannot form. (b) **(ii) hold and wait**: a process never holds some resources while waiting for others, because it obtains everything in one atomic step.

## 11. Independent Practice Questions

1. State the four necessary conditions for deadlock and explain, for each, one method of preventing it and a drawback of that method. Explain why preventing circular wait by resource ordering works.

2. A system has 4 processes and resource types $A$ (6), $B$ (4), $C$ (4). Allocation: $P_0=(1,1,0)$, $P_1=(1,0,1)$, $P_2=(1,1,1)$, $P_3=(0,0,1)$; Max: $P_0=(3,2,1)$, $P_1=(2,1,2)$, $P_2=(2,2,2)$, $P_3=(1,1,2)$. Compute Available and Need, determine whether the state is safe and give all the iterations of the safety algorithm.

3. For the state of Question 2, check whether a request of $(1,0,1)$ by $P_3$ can be granted, showing the resource-request algorithm step by step.

4. Draw the resource-allocation graph for: $R_1$ (one instance) allocated to $P_1$; $R_2$ (two instances), one allocated to $P_2$ and one to $P_3$; $P_1$ requests $R_2$; $P_2$ requests $R_1$. Decide whether a deadlock exists, justifying your answer with the cycle rule and by an execution order.

5. Compare deadlock prevention, avoidance, detection with recovery, and ignoring the problem, with respect to run-time cost, information required, utilization and use in real systems. Which would you choose for (a) a database system and (b) a general-purpose desktop OS, and why?

## 12. Quick Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Deadlock | processes each waiting for an event only another in the set can cause |
| Coffman conditions | mutual exclusion, hold and wait, no preemption, circular wait (all four needed) |
| RAG | processes and resources as vertices; request edge $P\to R$, assignment edge $R\to P$ |
| Safe state | a safe sequence exists; safe $\Rightarrow$ no deadlock; unsafe $\not\Rightarrow$ deadlock |
| Banker's data | Available (m), Max, Allocation, Need $=$ Max $-$ Allocation (n x m) |

### Cycle rule

No cycle: no deadlock. Cycle with single instances: deadlock. Cycle with multiple instances: possible deadlock (check).

### Algorithms

- **Safety:** Work $=$ Available; find $i$ not finished with Need$_i\le$ Work; Work $+=$ Alloc$_i$; repeat; all finished $\Rightarrow$ safe.
- **Request:** check $\le$ Need, check $\le$ Available, pretend grant, run safety, commit or roll back.
- **Detection:** like safety but with Request instead of Need; unfinished = deadlocked.
- Complexity $O(mn^2)$.
- Minimum resources for deadlock freedom: $\sum(c_i-1)+1$; $n(k-1)+1$ for equal needs.

### Prevention

| Break | Method |
|---|---|
| Hold and wait | request everything at once, or release before requesting |
| No preemption | preempt resources whose state can be saved |
| Circular wait | total ordering of resource types |
| Mutual exclusion | sharable resources, spooling (limited) |

### Recovery

Terminate all / one at a time; or preempt resources with rollback (avoid starvation).

### Traps

- Unsafe $\ne$ deadlock; RAG cycle is a deadlock only for single instances.
- Use Need (not Max) in the check; add Allocation back to Work.
- Safe sequences are not unique.

## 13. Further Reading and Knowledge Connections

**Connections.** *Topic 9* (blocked processes in the Waiting state); *Topic 10* (starvation versus deadlock); *Topic 11* (semaphores, mutexes and the dining philosophers are the usual deadlock examples; resource ordering); *Topic 13* (memory is also a resource that can cause deadlock: processes waiting for frames); *Topic 15* (lab: Banker's safety checking).

**Established textbook sources.**

- A. Silberschatz, P. Galvin and G. Gagne, *Operating System Concepts* (deadlocks chapter, with the Banker's algorithm example used here).
- A. S. Tanenbaum and H. Bos, *Modern Operating Systems* (the ostrich algorithm, resource trajectories).
- E. G. Coffman, M. J. Elphick and A. Shoshani, "System Deadlocks", *ACM Computing Surveys*, 1971 (the four necessary conditions).
- M. Singhal and N. Shivratri, *Advanced Concepts in Operating Systems* (distributed deadlock detection), as listed in the curriculum.

**Optional advanced material (supplementary).** Distributed deadlock detection, lock-order checkers and static analysis, livelock, transactional memory.
