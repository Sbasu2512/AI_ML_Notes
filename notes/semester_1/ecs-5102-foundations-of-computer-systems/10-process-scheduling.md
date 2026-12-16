# Process Scheduling

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** One doctor, many patients in the waiting room. Whom should she see next? The patient who arrived first (fair, but a long consultation makes everyone wait)? The one with the shortest problem (the average wait shrinks, but a patient with a long problem may wait forever)? The most seriously ill? Each patient for ten minutes in turn (everyone gets attention, but a lot of time goes into walking between rooms)? **CPU scheduling** is this decision, made thousands of times a second: when several processes are ready to run, which one gets the CPU, and for how long? There is no universally best answer, only trade-offs between average waiting time, fairness and responsiveness.

**The problem.** Processes alternate between using the CPU and waiting for I/O (Topic 9). If the CPU idled during every wait, it would be wasted; multiprogramming keeps it busy by running another ready process. The **scheduler** is the part of the OS that picks that process from the ready queue.

**Relevance.** Scheduling determines the perceived speed and responsiveness of the whole system and is among the most examined numerical topics: Gantt charts, waiting time and turnaround time.

**Prerequisites:** process states, the ready queue, context switching (Topic 9).

```mermaid
flowchart LR
  JP["Job pool"] -->|"long-term scheduler<br/>admits"| RQ["Ready queue"]
  RQ -->|"short-term scheduler<br/>dispatcher"| CPU["CPU"]
  CPU -->|"time slice expires<br/>preempted"| RQ
  CPU -->|"I/O request"| IOQ["Device queue"]
  IOQ -->|"I/O complete"| RQ
  CPU -->|"exit"| END["Terminated"]
```

**Three levels of scheduling.** The **long-term scheduler** (job scheduler) decides which jobs are admitted to memory and so controls the degree of multiprogramming; the **medium-term scheduler** swaps processes out and in; the **short-term scheduler** (CPU scheduler) picks the next ready process and runs very often (every few milliseconds). This topic is about the short-term scheduler. The **dispatcher** is the module that gives the CPU to the chosen process (context switch, switch to user mode, jump to the right instruction); the time it takes is the **dispatch latency**.

## 2. Fundamental Concepts and Definitions

### 2.1 Scheduling goals and criteria

**Definition.** A **scheduling criterion** is a measurable quantity by which a scheduling algorithm is judged.

**Intuition.** What does "a good schedule" mean? Busy CPU, many jobs finished, short waits, quick replies, and equal treatment.

| Criterion | Meaning | Aim |
|---|---|---|
| **CPU utilization** | fraction of time the CPU is busy | maximize |
| **Throughput** | processes completed per unit time | maximize |
| **Turnaround time** (TAT) | from arrival to completion | minimize |
| **Waiting time** (WT) | total time spent in the ready queue | minimize |
| **Response time** (RT) | from arrival to the **first** response (first time on the CPU) | minimize (interactive systems) |
| **Fairness** | each process gets a fair share; no starvation | maintain |

**Definitions for a process** with arrival time $AT$, burst (CPU) time $BT$, completion time $CT$ and the time it first gets the CPU $FT$:

$$TAT=CT-AT,\qquad WT=TAT-BT,\qquad RT=FT-AT$$

where $WT$ is the part of the turnaround time **not** spent executing (the process never does I/O in the textbook model, so all non-running time is ready-queue waiting). The averages over all processes are what is compared. The criteria conflict: for example, minimizing average waiting time does not minimize the maximum, and a small quantum improves response time but lowers throughput through context-switch overhead.

### 2.2 Preemptive versus non-preemptive scheduling

CPU-scheduling decisions can occur when a process:

1. switches from running to waiting (I/O request);
2. switches from running to ready (interrupt, e.g. the timer);
3. switches from waiting to ready (I/O completion);
4. terminates.

If scheduling happens **only** in circumstances 1 and 4, the scheme is **non-preemptive** (cooperative): once the CPU is given to a process, it keeps it until it terminates or blocks. If scheduling can also happen at 2 and 3, the scheme is **preemptive**: the OS can take the CPU away.

| | Non-preemptive | Preemptive |
|---|---|---|
| CPU taken away? | never, until the process blocks or ends | yes, by timer or a higher-priority arrival |
| Overhead | lower (fewer context switches) | higher |
| Response | can be poor (a long job blocks others) | better for interactive use |
| Complications | simple | shared data may change at any moment (needs synchronization, Topic 11) |
| Examples | FCFS, SJF, non-preemptive priority | SRTF, preemptive priority, Round Robin |

### 2.3 First-Come, First-Served (FCFS)

**Definition.** The CPU is given to the process that arrived first; the ready queue is a FIFO queue. Non-preemptive.

**Working.** Dispatch from the front of the queue; a new process joins the tail.

**Properties.** Simple, fair in the sense of arrival order, no starvation. But the **convoy effect**: short processes stuck behind one long process wait a long time, so the average waiting time can be large and varies strongly with arrival order.

*Example.* A 100 ms CPU-bound job arrives just before three 2 ms jobs: the short jobs wait 100, 102 and 104 ms (average over all four jobs: 76.5 ms); in the opposite order the waits are 0, 2, 4 and 6 ms (average 3 ms).

### 2.4 Shortest Job First (SJF) and Shortest Remaining Time First (SRTF)

**Definition.** **SJF** gives the CPU to the ready process with the **smallest next CPU burst**. The non-preemptive version lets it run to completion of that burst. **SRTF** is the preemptive version: whenever a new process arrives whose burst is **less than the remaining time** of the running process, the running process is preempted. Ties favour the running process.

**Intuition.** Serve the quick customers first; it leaves fewer people waiting during each service.

**Why SJF is optimal.** SJF gives the **minimum average waiting time** for a given set of processes (Section 4.1 proves this with an exchange argument; for processes arriving at different times SRTF is the optimal one).

**The difficulty.** The next burst length is **not known** in advance. It is **predicted** from the history of previous bursts using **exponential averaging**:

$$\tau_{n+1}=\alpha\,t_n+(1-\alpha)\,\tau_n$$

where $t_n$ is the measured length of the $n$-th burst, $\tau_n$ the previous prediction, $\tau_{n+1}$ the next prediction and $0\le\alpha\le1$ the weight of recent history (commonly $\alpha=\tfrac12$). Large $\alpha$ trusts the latest burst; $\alpha=0$ ignores new measurements.

**Limitation.** **Starvation**: a long process may never run if shorter ones keep arriving.

### 2.5 Priority scheduling

**Definition.** Each process has a **priority** (an integer; in our examples a **smaller number means higher priority**), and the CPU goes to the ready process of highest priority; ties are broken by FCFS. It can be preemptive (a higher-priority arrival preempts) or non-preemptive. SJF is a special case where the priority is the predicted burst length.

**Priorities** are set internally (time limits, memory needs, I/O-to-CPU ratio) or externally (importance, payment).

**Starvation and aging.** A low-priority process can wait indefinitely if higher-priority processes keep arriving (famously, an old process found waiting after years). **Aging** gradually **increases** the priority of processes that have waited long, so that eventually every process runs. For example, raising a process by one priority level (out of 128) every 15 minutes means that even the lowest-priority process reaches the highest in $127\times15=1905$ minutes, about 32 hours.

### 2.6 Round Robin (RR)

**Definition.** Each process gets the CPU for at most one **time quantum** $q$ (time slice); if it has not finished it is preempted and put at the **tail** of the ready queue. FCFS with preemption by a timer.

**Convention used in this note.** If a new process arrives at the same instant that a quantum expires, the **arriving process enters the queue first**, then the preempted one.

**Properties.** With $n$ ready processes and quantum $q$, no process waits more than $(n-1)\,q$ time units for its next turn, and each gets $1/n$ of the CPU. Good response time, no starvation.

**Choice of quantum.**

| Quantum $q$ | Effect |
|---|---|
| $q\to\infty$ | RR becomes FCFS |
| $q$ very small | processor sharing, but context-switch overhead $s/(q+s)$ dominates (Topic 9) |
| rule of thumb | $q$ larger than most CPU bursts (about 80% of bursts shorter than $q$), typically 10 to 100 ms, and much larger than the context-switch time |

RR usually gives higher average turnaround time than SJF but better response time.

### 2.7 Multilevel queue and multilevel feedback queue

**Multilevel queue scheduling.** The ready queue is split into **separate queues**, for example *system processes*, *interactive processes*, *batch processes*; each queue has its own algorithm (RR for interactive, FCFS for batch) and a process is **permanently assigned** to one queue. Scheduling **between** queues is either fixed priority (serve system queue first; batch runs only when others are empty: risk of starvation) or time-slicing between queues (for example 80% of CPU time to the interactive queue, 20% to batch).

**Multilevel feedback queue (MLFQ)** *(supplementary)*. Processes **move** between queues according to behaviour: a process that uses its whole quantum is demoted to a lower-priority queue (it looks CPU-bound); one that blocks for I/O early stays high (interactive); a process that waits too long in a low queue is promoted (aging).

```mermaid
flowchart TD
  Q0["Queue 0: RR, q = 8"] -->|"uses full quantum<br/>demote"| Q1["Queue 1: RR, q = 16"]
  Q1 -->|"uses full quantum<br/>demote"| Q2["Queue 2: FCFS"]
  Q2 -.->|"waits too long<br/>promote (aging)"| Q0
  Q0 -->|"always served first"| CPU["CPU"]
  Q1 -->|"if Q0 empty"| CPU
  Q2 -->|"if Q0 and Q1 empty"| CPU
```

A new process enters Queue 0. Short, interactive jobs finish within 8 ms and never leave it; long jobs sink to Queue 2 and run only when the higher queues are empty, but aging prevents starvation.

### 2.8 Trade-offs and starvation

| Algorithm | Preemptive? | Strength | Weakness | Starvation? |
|---|---|---|---|---|
| FCFS | no | simple, fair order | convoy effect, high average wait | no |
| SJF | no | minimum average wait (all arrive together) | needs burst prediction, favours short | yes (long jobs) |
| SRTF | yes | minimum average wait overall | prediction, many switches | yes (long jobs) |
| Priority | either | reflects importance | low-priority starvation | yes (fix: aging) |
| Round Robin | yes | good response, fair | higher average TAT, quantum sensitive | no |
| Multilevel queue | either | different treatment per class | inflexible, starvation under fixed priority | possible |
| MLFQ | yes | adapts to behaviour | complex tuning | avoided with aging |

**Starvation** (indefinite postponement of a ready process) is different from **deadlock**, in which processes wait for each other forever (Topics 11 and 12).

## 3. Detailed Working Mechanisms

**Building a Gantt chart** (the standard procedure for every numerical problem).

1. List processes with arrival and burst (and priority) times.
2. Start at time 0 (or at the first arrival; show idle time if the CPU is idle).
3. At every **decision point** (CPU free, or an arrival or quantum expiry in preemptive schemes) select the process according to the rule.
4. Draw its execution segment; update remaining times; add new arrivals to the ready queue.
5. Continue until all processes are complete; read off the completion times.
6. Compute $TAT=CT-AT$, $WT=TAT-BT$, $RT=FT-AT$ and the averages.

**Decision rules:** FCFS: earliest arrival; SJF: smallest burst among arrived; SRTF: smallest *remaining* time, re-evaluated at each arrival; priority: best priority number; RR: front of the queue, at most $q$, then to the tail (arrivals first on a tie).

## 4. Mathematical Foundations and Derivations

### 4.1 Optimality of SJF (exchange argument)

**Claim.** For processes all available at time 0 and run without preemption, ordering by increasing burst time minimizes the average waiting time.

**Proof.** Let the processes run in the order with bursts $b_1,b_2,\dots,b_n$. The waiting time of the $k$-th process is the sum of the bursts before it, so

$$\text{total waiting}=\sum_{k=1}^{n}\sum_{j<k}b_j=\sum_{j=1}^{n}(n-j)\,b_j$$

since $b_j$ is waited for by each of the $n-j$ processes after it. The weights $(n-1),(n-2),\dots,0$ decrease with position, so the total is smallest when the **largest** weights multiply the **smallest** bursts: by the rearrangement inequality, sort the bursts in increasing order. Equivalent exchange argument: if two adjacent processes with bursts $a>b$ are run in order $(a,b)$, swapping them to $(b,a)$ changes the waiting of the pair from $a$ (the second waits for the first) to $b$, and no other process is affected: the total falls by $a-b>0$. Repeating until no such pair remains gives increasing order. $\blacksquare$

### 4.2 Exponential averaging unrolled

Expanding $\tau_{n+1}=\alpha t_n+(1-\alpha)\tau_n$ repeatedly:

$$\tau_{n+1}=\alpha t_n+(1-\alpha)\alpha t_{n-1}+\dots+(1-\alpha)^j\alpha t_{n-j}+\dots+(1-\alpha)^{n+1}\tau_0$$

where $\tau_0$ is the initial guess. Because $0<1-\alpha<1$, each older burst has a geometrically smaller weight, and the weights sum to 1. Example: $\alpha=\tfrac12$, $\tau_0=10$, measured bursts $6,4,6,4$ give $\tau_1=8$, $\tau_2=6$, $\tau_3=6$, $\tau_4=5$.

### 4.3 Round Robin: waiting bound and overhead

With $n$ ready processes, quantum $q$ and context-switch cost $s$, a process waits at most

$$W_{\max}=(n-1)\,(q+s)$$

between its time slices ($n-1$ other processes each use a quantum plus one switch). The CPU efficiency is $\eta=q/(q+s)$ (Topic 9). A process with total burst $B$ needs $\lceil B/q\rceil$ slices.

## 5. Executable Model: A Scheduler Simulator

The simulator advances one time unit at a time (integer data), keeps a ready list, and implements FCFS, SJF, SRTF, priority (both modes) and Round Robin, then prints the Gantt segments and the metrics.

```python
def simulate(procs, policy, q=4):
    """procs: {name: (arrival, burst, priority)}, integer times.
    policy: fcfs, sjf, srtf, prio, prio_p, rr. One unit per step."""
    rem = {n: v[1] for n, v in procs.items()}
    key = {"sjf": lambda n: procs[n][1],      # burst length
           "srtf": lambda n: rem[n],          # remaining time
           "prio": lambda n: procs[n][2],     # priority number
           "prio_p": lambda n: procs[n][2]}
    ready, run, used, t = [], None, 0, 0
    first, done, gantt = {}, {}, []
    while len(done) < len(procs):
        ready += [n for n in procs if procs[n][0] == t]  # arrivals
        if run is not None:                    # preemption checks
            if policy == "rr" and used == q:
                ready.append(run); run = None
            elif policy in ("srtf", "prio_p") and ready and \
                    min(map(key[policy], ready)) < key[policy](run):
                ready.append(run); run = None
        if run is None and ready:              # dispatch
            pick = ready[0] if policy in ("fcfs", "rr") else \
                min(ready, key=key[policy])
            ready.remove(pick)
            run, used = pick, 0
        if run is None:                        # CPU idle
            gantt.append("-"); t += 1
            continue
        first.setdefault(run, t)               # first time on CPU
        rem[run] -= 1; used += 1; gantt.append(run); t += 1
        if rem[run] == 0:
            done[run] = t; run = None
    return gantt, done, first

def chart(gantt):
    """Merge unit slots into (name, start, end) segments."""
    seg, s = [], 0
    for i in range(1, len(gantt) + 1):
        if i == len(gantt) or gantt[i] != gantt[s]:
            seg.append((gantt[s], s, i)); s = i
    return seg

def report(procs, policy, q=4):
    g, done, first = simulate(procs, policy, q)
    print(policy.upper(), " ".join(f"{n}[{a}-{b}]"
                                   for n, a, b in chart(g)))
    k = len(procs)
    wt = {n: done[n] - procs[n][0] - procs[n][1] for n in procs}
    tat = {n: done[n] - procs[n][0] for n in procs}
    print("  avg WT", sum(wt.values()) / k,
          " avg TAT", sum(tat.values()) / k)

A = {"P1": (0, 8, 0), "P2": (1, 4, 0), "P3": (2, 9, 0),
     "P4": (3, 5, 0)}
for pol in ("fcfs", "sjf", "srtf", "rr"):
    report(A, pol, 4)
```

Output:

```text
FCFS P1[0-8] P2[8-12] P3[12-21] P4[21-26]
  avg WT 8.75  avg TAT 15.25
SJF P1[0-8] P2[8-12] P4[12-17] P3[17-26]
  avg WT 7.75  avg TAT 14.25
SRTF P1[0-1] P2[1-5] P4[5-10] P1[10-17] P3[17-26]
  avg WT 6.5  avg TAT 13.0
RR P1[0-4] P2[4-8] P3[8-12] P4[12-16] P1[16-20] P3[20-24]
   P4[24-25] P3[25-26]
  avg WT 11.75  avg TAT 18.25
```

Explanation: arrivals are admitted to `ready` before the preemption check, which implements the "arrivals first" convention for RR; SRTF preempts only on a **strictly smaller** remaining time, so ties favour the running process. Edge cases: an idle gap (no process has arrived) appends `-` slots; equal keys are resolved by ready-queue order (FCFS). Complexity: $O(T\cdot n)$ for total time $T$ and $n$ processes (a scan of the ready list each unit; a priority queue gives $O(T\log n)$). Space $O(n)$.

## 6. Worked Examples

### Worked Example 1: Four algorithms on one workload

**Problem.** Four processes arrive as follows (burst times in ms):

| Process | Arrival (AT) | Burst (BT) |
|---|---|---|
| P1 | 0 | 8 |
| P2 | 1 | 4 |
| P3 | 2 | 9 |
| P4 | 3 | 5 |

Draw the Gantt charts and compute the average waiting and turnaround time for (a) FCFS, (b) non-preemptive SJF, (c) SRTF, (d) Round Robin with $q=4$.

**Given.** The table; formulas $TAT=CT-AT$, $WT=TAT-BT$. Total work $=8+4+9+5=26$ ms, so the last process finishes at 26 in all cases (no idle time).

**(a) FCFS** (arrival order P1, P2, P3, P4).

```text
| P1        | P2    | P3          | P4      |
0           8      12            21        26
```

| | P1 | P2 | P3 | P4 | Average |
|---|---|---|---|---|---|
| CT | 8 | 12 | 21 | 26 | |
| TAT $=CT-AT$ | 8 | 11 | 19 | 23 | 15.25 |
| WT $=TAT-BT$ | 0 | 7 | 10 | 18 | **8.75** |

**(b) Non-preemptive SJF.** At time 0 only P1 is available: it runs to 8. At 8, P2 (4), P3 (9), P4 (5) are ready: choose P2 (shortest), then P4 (5), then P3 (9).

```text
| P1        | P2    | P4      | P3          |
0           8      12        17            26
```

| | P1 | P2 | P3 | P4 | Average |
|---|---|---|---|---|---|
| CT | 8 | 12 | 26 | 17 | |
| TAT | 8 | 11 | 24 | 14 | 14.25 |
| WT | 0 | 7 | 15 | 9 | **7.75** |

**(c) SRTF.** t=0: P1 runs (remaining 8). t=1: P2 arrives with 4 < 7 (P1's remaining): preempt, P2 runs. t=2: P3 (9) arrives, P2 remaining 3 is smaller: continue. t=3: P4 (5) arrives, P2 remaining 2: continue. P2 ends at 5. At 5: remaining P1 7, P3 9, P4 5: run P4 until 10. At 10: P1 7 < P3 9: P1 runs to 17; then P3 to 26.

```text
| P1 | P2    | P4      | P1          | P3          |
0    1       5        10            17            26
```

| | P1 | P2 | P3 | P4 | Average |
|---|---|---|---|---|---|
| CT | 17 | 5 | 26 | 10 | |
| TAT | 17 | 4 | 24 | 7 | 13.0 |
| WT | 9 | 0 | 15 | 2 | **6.5** |

**(d) Round Robin, $q=4$** (arrivals enter the queue before a preempted process).

| Time | Running | Ready queue after the event | Remaining |
|---|---|---|---|
| 0 to 4 | P1 | P2, P3, P4 arrive; at 4 P1 goes to the tail: [P2, P3, P4, P1] | P1 4 |
| 4 to 8 | P2 | P2 finishes: [P3, P4, P1] | P2 0 |
| 8 to 12 | P3 | preempted: [P4, P1, P3] | P3 5 |
| 12 to 16 | P4 | preempted: [P1, P3, P4] | P4 1 |
| 16 to 20 | P1 | finishes: [P3, P4] | P1 0 |
| 20 to 24 | P3 | preempted: [P4, P3] | P3 1 |
| 24 to 25 | P4 | finishes: [P3] | P4 0 |
| 25 to 26 | P3 | finishes | P3 0 |

```text
| P1 | P2 | P3 | P4 | P1 | P3 | P4 | P3 |
0    4    8   12   16   20   24  25   26
```

| | P1 | P2 | P3 | P4 | Average |
|---|---|---|---|---|---|
| CT | 20 | 8 | 26 | 25 | |
| TAT | 20 | 7 | 24 | 22 | 18.25 |
| WT | 12 | 3 | 15 | 17 | **11.75** |
| RT $=FT-AT$ | 0 | 3 | 6 | 9 | 4.5 |

**Comparison and interpretation.**

| Algorithm | Avg WT | Avg TAT | Avg RT | Context switches |
|---|---|---|---|---|
| FCFS | 8.75 | 15.25 | 8.75 | 3 |
| SJF | 7.75 | 14.25 | 7.75 | 3 |
| SRTF | 6.50 | 13.00 | 4.25 | 4 |
| RR ($q=4$) | 11.75 | 18.25 | 4.50 | 7 |

SRTF gives the best waiting and turnaround times (it is optimal), SJF is close, FCFS is worse because of the convoy of the 8 ms first job, and RR has the **worst** averages but a response time close to SRTF's, at the cost of the most context switches. These values agree with the simulator of Section 5. Complexity per chart: $O(T\cdot n)$ for the simulation.

## 7. Comparative Analysis

| | FCFS | SJF / SRTF | Priority | Round Robin |
|---|---|---|---|---|
| Selection rule | arrival time | shortest (remaining) burst | highest priority | next in circular queue |
| Preemptive | no | SRTF yes, SJF no | optional | yes |
| Avg waiting time | often high | **minimum** | depends on priorities | moderate to high |
| Response time | poor with long jobs | good for short jobs | good for high priority | **good, bounded** |
| Starvation | no | long jobs | low priority (aging cures it) | no |
| Needs prior info | no | burst length (predicted) | priorities | quantum $q$ |
| Typical use | batch | batch, theory benchmark | real-time, general | time-sharing |

**Commonly confused:** *waiting time* excludes time on the CPU, *turnaround time* includes it, and *response time* stops at the **first** run, so for a non-preemptive algorithm waiting time and response time coincide, but under RR or SRTF they differ.

## 8. Real-World Applications and Case Studies

- **General-purpose operating systems** use feedback-style schedulers: Linux's Completely Fair Scheduler (CFS) divides CPU time in proportion to weights (priorities) using the virtual runtime of each task, and Windows uses a priority-based preemptive scheduler with dynamic priority boosts for interactive threads.
- **Real-time systems** use priority or deadline-based scheduling, where meeting deadlines matters more than average waiting time.
- **Batch servers and clusters** use FCFS or backfilling with job-length estimates, an SJF-style idea.
- **Interactive desktops** favour short quanta and priority boosts for processes that wait for user input, giving low response time.
- **Starvation example:** a low-priority maintenance job that never runs on a busy server, fixed by aging.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Waiting time, turnaround time and response time are different. $TAT=CT-AT$ includes execution, $WT=TAT-BT$ does not, and $RT=FT-AT$ stops at the **first** dispatch. Always subtract the **arrival time**: using completion time as turnaround time when processes do not arrive at 0 is the most common numerical error.

> **Watch Out:** In SJF and SRTF, choose among processes that have **already arrived**. At time 0 the shortest process overall may not be available yet. In SRTF compare the new burst against the **remaining** time of the running process, not its original burst, and do not preempt on a tie.

> **Watch Out:** In Round Robin, a process shorter than the quantum gives up the CPU early (no wasted slice), and when an arrival and a quantum expiry coincide the convention (arrival first) must be stated. Also, RR does **not** minimize average waiting time: it is typically worse than SJF; its virtue is bounded response time.

> **Watch Out:** Priority numbers: in many textbooks a **smaller number means higher priority**; in some systems the opposite. Read the problem statement. Aging fixes **starvation**, not deadlock.

## 10. Exam-Oriented Solved Problems

### Q1 (priority scheduling; numerical)

*Five processes arrive at time 0: P1 (burst 10, priority 3), P2 (1, 1), P3 (2, 4), P4 (1, 5), P5 (5, 2); a smaller number means higher priority. Find the Gantt chart (non-preemptive) and the average waiting time.*

Order by priority: P2 (1), P5 (2), P1 (3), P3 (4), P4 (5).

```text
| P2 | P5      | P1                | P3  | P4 |
0    1         6                  16    18   19
```

Waiting times: P2 0, P5 1, P1 6, P3 16, P4 18. Average $=(0+1+6+16+18)/5=41/5=8.2$ ms. Turnaround times: 1, 6, 16, 18, 19, average 12 ms.

### Q2 (effect of the algorithm; analytical)

*Processes P1 (burst 24), P2 (3), P3 (3) all arrive at time 0 in this order. Compare FCFS, SJF and RR with $q=4$ by average waiting time, and give the response times under RR.*

FCFS: P1 0-24, P2 24-27, P3 27-30: waits 0, 24, 27, average $51/3=17$. SJF: P2 0-3, P3 3-6, P1 6-30: waits 6, 0, 3, average 3. RR ($q=4$): P1 0-4, P2 4-7, P3 7-10, P1 10-30 (the others are finished, so P1 runs on without further preemption): waits P1 $=30-24=6$, P2 $=4$, P3 $=7$, average $17/3=5.67$; response times 0, 4, 7 (average 3.67).

The convoy effect makes FCFS five times worse than SJF; RR is close to SJF here while keeping every response time small (at most 7).

### Q3 (burst prediction; numerical)

*A process has measured bursts 6, 4, 6, 4 ms. With $\alpha=0.5$ and initial guess $\tau_0=10$, find the successive predictions.*

$\tau_1=0.5(6)+0.5(10)=8$; $\tau_2=0.5(4)+0.5(8)=6$; $\tau_3=0.5(6)+0.5(6)=6$; $\tau_4=0.5(4)+0.5(6)=5$. The prediction tracks the alternating bursts and moves toward their mean (5): the initial guess of 10 is forgotten at a rate $(1-\alpha)^n$.

### Q4 (preemptive priority and MCQ)

*(a) Processes A (arrival 0, burst 7, priority 2), B (2, 4, priority 1) and C (4, 1, priority 3); preemptive priority, smaller number is higher. Find the Gantt chart and average waiting time. (b) MCQ: which technique prevents starvation in priority scheduling? (i) a larger quantum, (ii) aging, (iii) SJF, (iv) FCFS tie-breaking.*

(a) A runs from 0; at 2 B arrives with higher priority and preempts; B runs 2-6; at 4 C arrives (lower priority than B) and waits; at 6 A (priority 2) beats C (3), runs 6-11; C runs 11-12.

```text
| A  | B       | A            | C |
0    2         6             11   12
```

Waiting times: A $=11-0-7=4$, B $=6-2-4=0$, C $=12-4-1=7$; average $11/3=3.67$.

(b) **(ii) aging.** It raises the priority of waiting processes so that they eventually run; a larger quantum and tie-breaking do not address the cause, and SJF can itself starve long jobs.

## 11. Independent Practice Questions

1. Define turnaround time, waiting time and response time. For a process with arrival 3, burst 6, first dispatched at 7 and completed at 20, compute all three. State two scheduling criteria that conflict.

2. Processes P1 (AT 0, BT 7), P2 (2, 4), P3 (4, 1), P4 (5, 4) are scheduled by (a) FCFS, (b) non-preemptive SJF, (c) SRTF, (d) Round Robin with $q=3$. Draw the Gantt charts and compute the average waiting and turnaround times for each.

3. Prove that for jobs available at time 0, running them in increasing order of burst time minimizes the average waiting time. Then show by a small example why SJF cannot be implemented exactly in practice, and compute the predicted next burst using $\alpha=0.6$, $\tau_0=8$ and measured bursts 5, 9, 7.

4. Explain starvation in priority and SJF scheduling and how aging solves it. A system has 64 priority levels and raises a waiting process by one level every 20 minutes; how long before the lowest-priority process can reach the highest priority?

5. Design a scheduling policy for a server that handles short interactive requests, long batch jobs and a few critical system tasks. Choose the queues and algorithms (a multilevel feedback queue is allowed), justify each choice with the criteria of Section 2.1, and discuss how the choice of quantum affects response time and context-switch overhead.

## 12. Quick Revision Sheet

### Definitions and formulas

| Term | Meaning / formula |
|---|---|
| Turnaround time | $TAT=CT-AT$ |
| Waiting time | $WT=TAT-BT$ |
| Response time | $RT=FT-AT$ (first dispatch) |
| Throughput | processes completed per unit time |
| CPU utilization | busy time / total time |
| Burst prediction | $\tau_{n+1}=\alpha t_n+(1-\alpha)\tau_n$ |
| RR waiting bound | $(n-1)(q+s)$ between slices |
| RR efficiency | $q/(q+s)$ |
| SJF optimality | order by increasing burst minimizes average WT (exchange argument) |

### Algorithms

| Algorithm | Rule | Preemptive | Starvation |
|---|---|---|---|
| FCFS | earliest arrival | no | no (convoy effect) |
| SJF | shortest burst among arrived | no | yes |
| SRTF | shortest remaining time; compare at each arrival; no preempt on tie | yes | yes |
| Priority | best priority number; aging fixes starvation | both | yes |
| RR | queue, at most $q$, then tail; arrivals before preempted | yes | no |
| Multilevel queue | fixed class queues | per queue | possible |
| MLFQ | demote CPU-bound, promote waiting | yes | avoided with aging |

### Procedure and decision rules

- Gantt chart: at each decision point pick by the rule among **arrived** processes; then $CT\to TAT\to WT$; average.
- Average WT ranking (typical): SRTF $\le$ SJF $\le$ FCFS $\le$ RR; response time ranking: RR and SRTF best.
- Non-preemptive: waiting time equals response time.
- Total work finishes at the same time in all algorithms when there is no idle time (sum of bursts).

### Traps

- Subtract **arrival time**; use remaining time in SRTF; no preemption on ties.
- Smaller number = higher priority unless stated; state the RR tie convention.
- Starvation (indefinite delay, cured by aging) is not deadlock.

## 13. Further Reading and Knowledge Connections

**Connections.** *Topic 9* (process states, ready queue, context switching and its overhead $s/(q+s)$); *Topic 11* (preemption makes synchronization necessary; priority inversion); *Topic 12* (starvation versus deadlock); *Topic 14* (numerical practice of Gantt charts).

**Established textbook sources.**

- A. Silberschatz, P. Galvin and G. Gagne, *Operating System Concepts* (CPU scheduling chapter: criteria, algorithms, multilevel feedback queues).
- A. S. Tanenbaum and H. Bos, *Modern Operating Systems* (scheduling in batch, interactive and real-time systems).
- R. Arpaci-Dusseau and A. Arpaci-Dusseau, *Operating Systems: Three Easy Pieces* (scheduling: introduction, MLFQ, proportional share), freely available online.

**Optional advanced material (supplementary).** Highest-response-ratio-next (HRRN), lottery and stride scheduling, Linux CFS and virtual runtime, real-time scheduling (rate-monotonic and earliest-deadline-first), multiprocessor scheduling and load balancing, priority inversion and priority inheritance.
