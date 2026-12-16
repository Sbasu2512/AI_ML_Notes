# Processes and Process Management

*ECS 5102 – Foundations of Computer Systems*

## 1. Introduction and Overview

> **Intuition:** A recipe in a cookbook is just text; it does nothing. A **program** is that recipe, a passive file on disk. When a cook actually follows the recipe in a kitchen, with ingredients on the counter, a place marked in the steps and some half-finished dishes, something is *happening*. That activity, together with all the state needed to pause and resume it, is a **process**. An operating system is the kitchen manager: with one stove (one CPU) and many cooks (processes), it lets each cook work in turn, remembering exactly where each one stopped, so that everyone appears to cook at the same time.

**The problem.** A computer must run many programs at once (a browser, an editor, a compiler) on a small number of CPUs, with each program behaving as if it had the machine to itself. The OS needs a precise unit of "a running program" that it can create, pause, resume, schedule and destroy. That unit is the **process**.

**Relevance.** Processes are the foundation of the OS part of the syllabus: scheduling (Topic 10) decides *which* process runs, synchronisation (Topic 11) coordinates processes that share data, deadlocks (Topic 12) arise between processes, and memory management (Topic 13) gives each process its address space.

**Prerequisites:** the instruction cycle, registers and the program counter (Topic 3), interrupts (Topic 3), virtual memory basics (Topic 8).

```mermaid
flowchart TD
  P["Process management"] --> A["What a process is<br/>program vs process, memory image"]
  P --> B["Process life cycle<br/>states and transitions"]
  P --> C["Bookkeeping<br/>Process Control Block"]
  P --> D["Multitasking<br/>context switching"]
  P --> E["Creation<br/>fork and exec, process trees"]
  P --> F["Lightweight execution<br/>threads"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Program versus process

**Definition.** A **program** is a passive, static collection of instructions and data stored in a file (an executable). A **process** is a program **in execution**: an active entity with a program counter, registers, an address space and other resources.

**Intuition.** Recipe versus cooking.

**Purpose of the distinction.** One program can be run many times simultaneously (two terminal windows running the same shell are two processes, one program), and each process has its own state.

| | Program | Process |
|---|---|---|
| Nature | passive (file) | active (running or ready to run) |
| Lifetime | exists until deleted | from creation to termination |
| Resources | none (disk space only) | CPU time, memory, open files, registers |
| State | none | program counter, registers, stack, data |
| Relationship | one program | many processes can run one program |

**Memory image of a process.** The address space of a process is divided into four regions:

```mermaid
flowchart TB
  subgraph IMG["Process address space (high to low addresses)"]
    direction TB
    ST["Stack<br/>function calls, locals<br/>grows downward"]
    FR["Free space"]
    HP["Heap<br/>dynamic allocation<br/>grows upward"]
    DT["Data<br/>global and static variables"]
    TX["Text (code)<br/>program instructions, read-only"]
    ST --> FR --> HP --> DT --> TX
  end
```

The **text** section holds the machine code, the **data** section the global variables, the **heap** memory allocated at run time (`malloc`), and the **stack** the activation records (return addresses, parameters, local variables) of function calls. Stack and heap grow toward each other in the free space.

### 2.2 Process states and the state-transition diagram

**Definition.** The **state** of a process describes what it is doing at a given instant. As a process runs, it moves among a small number of states.

| State | Meaning |
|---|---|
| **New** | the process is being created |
| **Ready** | in memory and able to run, waiting for the CPU |
| **Running** | instructions are currently executing on a CPU |
| **Waiting (blocked)** | waiting for an event: I/O completion, a signal, a resource |
| **Terminated** | finished execution; resources are being released |

```mermaid
stateDiagram-v2
  [*] --> New
  New --> Ready: admitted
  Ready --> Running: scheduler dispatch
  Running --> Ready: interrupt, time slice expired
  Running --> Waiting: I/O or event wait
  Waiting --> Ready: I/O or event completion
  Running --> Terminated: exit
  Terminated --> [*]
```

**Reading the diagram.** Only one process per CPU is *Running*; many may be *Ready* (queued for the CPU) or *Waiting* (queued for devices). The five transitions that matter:

| Transition | Cause |
|---|---|
| New $\to$ Ready | OS admits the process (memory and PCB are set up) |
| Ready $\to$ Running | the **dispatcher** gives it the CPU (chosen by the scheduler) |
| Running $\to$ Ready | **preemption**: timer interrupt ends the time slice, or a higher-priority process becomes ready |
| Running $\to$ Waiting | the process requests I/O or waits for an event |
| Waiting $\to$ Ready | the event completes (interrupt); the process is again eligible. It does **not** go straight to Running |

A transition **Ready $\to$ Waiting** does not exist: a process that is not running cannot make a blocking request. *(Supplementary)* Systems that swap processes to disk add the states *suspended-ready* and *suspended-waiting*.

### 2.3 Process Control Block (PCB)

**Definition.** The **Process Control Block** (also called the task control block) is the kernel data structure that holds everything the OS needs to know about one process. The PCB **is** the process as far as the kernel is concerned.

**Purpose.** Because a process is stopped and resumed many times, the OS must save its complete state somewhere when it leaves the CPU and restore it when it returns: the PCB is that place.

| PCB field group | Contents |
|---|---|
| **Identification** | process ID (PID), parent PID (PPID), user ID |
| **State** | new, ready, running, waiting, terminated |
| **CPU context** | program counter, CPU registers, stack pointer, status/flag register (saved on a context switch) |
| **Scheduling information** | priority, queue pointers, time used, scheduling parameters |
| **Memory-management information** | page-table base register, segment or limit registers, memory limits |
| **Accounting** | CPU time used, time limits, job number |
| **I/O status** | list of open files and allocated devices |

The OS keeps PCBs in queues: the **ready queue** (PCBs of ready processes), **device queues** (processes waiting for each device), and others; a state change moves the PCB between queues.

### 2.4 Context switching and its overhead

**Definition.** A **context switch** is the act of saving the state (context) of the running process into its PCB and loading the saved state of another process from its PCB, so that the CPU changes from one process to the other.

**Intuition.** Bookmarking your page in one book and opening another at its bookmark.

```mermaid
sequenceDiagram
  participant P1 as Process P1
  participant K as Kernel
  participant P2 as Process P2
  P1->>K: interrupt or system call
  K->>K: save PC, registers into PCB1
  K->>K: PCB1 state = Ready or Waiting
  K->>K: scheduler selects P2
  K->>K: load PC, registers from PCB2
  K->>P2: PCB2 state = Running, resume
```

**What happens, in order.** (1) A timer interrupt, I/O interrupt or system call transfers control to the kernel; (2) the hardware and kernel save $P_1$'s program counter and registers into its PCB; (3) $P_1$'s state is updated and its PCB is moved to the right queue; (4) the scheduler picks $P_2$; (5) the memory-management state (page-table base register) is switched, and the TLB may be flushed (Topic 8); (6) $P_2$'s registers and PC are loaded from its PCB; (7) $P_2$ resumes exactly where it stopped.

**Overhead.** A context switch is **pure overhead**: no user work is done during it. Its cost depends on the number of registers, the memory-management hardware, and the indirect cost of cold caches and TLB entries for the new process. Switches between threads of the same process are cheaper (no change of address space).

### 2.5 `fork()` and `exec()`: creating processes (UNIX model)

**Definition (`fork`).** The system call `fork()` creates a new **child** process that is an almost exact copy of the calling **parent**: same code, copies of data, stack and heap, same open files and the same program counter (the next instruction after `fork`). The child gets a new PID.

**The key trick: the return value.** `fork()` returns **twice**, once in each process:

| Where | Return value |
|---|---|
| In the **parent** | the PID of the child (positive) |
| In the **child** | $0$ |
| On failure | $-1$ (no child created) |

The program tells parent and child apart by testing this value: `if (pid == 0) { /* child */ } else { /* parent */ }`.

**Definition (`exec`).** The `exec()` family **replaces the current process image** (code, data, heap, stack) by a new program loaded from an executable file, and starts it from its beginning. The PID does not change, open files stay open, and **on success `exec` never returns** (the old code no longer exists). It returns only on error.

**Typical use: fork, then exec, then wait.** A shell runs a command by forking; the child `exec`s the command; the parent `wait()`s for it.

```mermaid
flowchart TD
  P["Parent: pid = fork()"] --> C["Child (pid == 0)"]
  P --> PA["Parent (pid > 0)"]
  C --> E["exec(new program)<br/>image replaced"]
  E --> X["Child runs new program,<br/>then exit()"]
  PA --> W["wait(): blocks until<br/>child terminates"]
  X --> W
  W --> R["Parent continues"]
```

**Related calls and states.** `exit()` terminates a process and returns a status; `wait()` lets the parent collect that status. A child that has terminated but whose parent has not yet called `wait()` is a **zombie** (its PCB entry remains so the status can be read). A child whose parent terminated first is an **orphan** and is adopted by the `init` (or `systemd`) process, which reaps it. *(Supplementary)* Modern kernels implement `fork` with **copy-on-write**: parent and child share physical pages until one writes, which makes `fork` cheap.

### 2.6 Parent and child processes, process trees

Every process except the first (`init`) is created by another process, so the processes form a **tree**: the creating process is the **parent** and the new ones its **children**. The parent may wait for children or continue concurrently, and it may share resources with them or give them separate copies. When a parent terminates, its children are either terminated (cascading termination) or re-parented to `init`, depending on the system.

```mermaid
flowchart TD
  I["init (PID 1)"] --> L["login"]
  I --> S["sshd"]
  L --> SH["shell"]
  SH --> CC["compiler"]
  SH --> ED["editor"]
  S --> SH2["shell"]
```

### 2.7 Threads

**Definition.** A **thread** is the basic unit of CPU execution within a process: it has its own thread ID, program counter, register set and stack, but **shares** the process's code, data, heap and open files with the other threads of the same process. A traditional "heavyweight" process is a process with a single thread.

**Intuition.** A process is a house; threads are people living in it, each doing different tasks, but sharing the same rooms, kitchen and furniture.

| | Process | Thread |
|---|---|---|
| Address space | own, isolated | shared with other threads of the process |
| Creation and switching cost | high | low |
| Communication | needs IPC (pipes, messages, shared memory) | directly through shared variables |
| Failure isolation | strong | one faulty thread can crash the whole process |
| Own state | full PCB | registers, stack, thread ID |

**Benefits.** Responsiveness (one thread can serve the user while another blocks), resource sharing, economy (cheaper to create and switch), and scalability on multiprocessors (threads run on different cores).

**Challenges.** Shared data requires synchronisation (Topic 11), race conditions and deadlocks, debugging difficulty, and a fault in one thread affects the whole process.

**User-level versus kernel-level threads.**

| | User-level threads | Kernel-level threads |
|---|---|---|
| Managed by | a thread library in user space (the kernel sees one process) | the operating system kernel |
| Switching | very fast (no system call) | slower (kernel involved) |
| Blocking system call | blocks the **whole process** | blocks only that thread |
| Multicore | cannot use several cores for one process | can run on several cores |
| Examples | green threads, older libraries | Linux, Windows threads |

**Multithreading models** map user threads to kernel threads: **many-to-one** (all user threads on one kernel thread: cheap, but one blocking call blocks everyone, and no parallelism), **one-to-one** (each user thread has a kernel thread: full concurrency, but limited by kernel resources; used by Linux and Windows), and **many-to-many** (a pool of kernel threads serves many user threads: flexible, more complex).

## 3. Detailed Working Mechanisms

**Life of a process in one picture.** `fork()` creates a PCB and places the process in the *Ready* queue; the scheduler dispatches it to *Running*; a `read` call moves it to *Waiting* on the disk queue; the disk interrupt returns it to *Ready*; the timer interrupt may preempt it back to *Ready*; `exit()` makes it *Terminated* and the parent's `wait()` releases its PCB.

**Interaction with interrupts.** All state changes of a running process are triggered by an interrupt or a system call (a trap). The interrupt mechanism of Topic 3 saves the PC and flags; the kernel then saves the remaining registers into the PCB. This is why a context switch costs more than a plain interrupt: it saves and restores the complete context and changes the address space.

**Process queues.** *Job queue* (all processes), *ready queue* (waiting for the CPU), *device queues* (one per device). A process migrates among these queues during its life; scheduling (Topic 10) picks from the ready queue.

## 4. Mathematical Foundations and Derivations

### 4.1 Context-switch overhead and CPU efficiency

Suppose a round-robin style system gives each process a time slice (quantum) $q$ of useful work and each switch costs $s$ of pure overhead. Each cycle has $q$ useful and $s$ wasted time units:

$$\eta=\frac{q}{q+s},\qquad \text{overhead}=1-\eta=\frac{s}{q+s}$$

where $\eta$ is the fraction of CPU time spent on useful work. **Derivation:** per slice the CPU spends $q+s$ time and does $q$ units of user work; the ratio is $q/(q+s)$. **Interpretation:** a small $q$ makes the system responsive but wastes time on switching; for $\eta\ge\alpha$ we need $q\ge\dfrac{\alpha}{1-\alpha}\,s$ (for 99%, $q\ge99\,s$).

### 4.2 CPU utilization with I/O waits (degree of multiprogramming)

Let each process spend a fraction $p$ of its time waiting for I/O, and assume $n$ processes are in memory and waits are independent. The CPU is idle only if **all** $n$ are waiting at the same time, with probability $p^n$:

$$\text{CPU utilization}=1-p^{\,n}$$

where $n$ is the degree of multiprogramming. **Interpretation:** more processes in memory raise utilization with diminishing returns; processes that wait a lot ($p$ large) need a larger $n$. To reach utilization $\ge u$: $n\ge\ln(1-u)/\ln p$.

### 4.3 Counting processes created by `fork()`

Each `fork()` executed by $k$ processes creates $k$ new processes. For $n$ **unconditional** forks in sequence, every existing process forks at each step, so the number of processes doubles each time:

$$N=2^{\,n},\qquad \text{new children}=2^{\,n}-1$$

If a fork is executed only by some processes (for example only by children, under `if (fork()==0)`), count the processes that reach it (Section 6). The recursion used in the simulator below is: for an unconditional fork followed by program $R$, $N(\text{fork};R)=2\,N(R)$; for `if (fork()==0) {B}; R`: $N=N(R)+N(B;R)$ (parent continues with $R$, child runs $B$ then $R$).

## 5. Executable Models

**(a) `fork`, `exec`, `wait` in action** (Python's `os` module is a thin wrapper over the UNIX calls; run it on Linux or macOS).

```python
import os
import sys

pid = os.fork()                      # create a child process
if pid == 0:                         # fork() returns 0 in the child
    print("child: before exec")
    sys.stdout.flush()               # flush before exec replaces us
    os.execvp("echo", ["echo", "child: now running echo"])
    print("never printed if exec succeeds")
else:                                # parent gets the child's PID
    os.waitpid(pid, 0)               # wait: reap the child
    print("parent: child finished")
```

Output:

```text
child: before exec
child: now running echo
parent: child finished
```

The parent prints only after `waitpid` returns, so the order is deterministic here; without `wait`, the order of parent and child output is up to the scheduler. The line after `execvp` never runs, because the child's image has been replaced.

**(b) Counting processes by simulating `fork` semantics.**

```python
def count(prog):
    """Processes that finish. prog: list of "fork" (every process
    forks) or ("ifchild", body) for: if (fork()==0) { body }."""
    if not prog:
        return 1
    op, rest = prog[0], prog[1:]
    if op == "fork":                  # parent and child both go on
        return 2 * count(rest)
    return count(rest) + count(op[1] + rest)   # ifchild

print(count(["fork"] * 3))                          # 3 forks
print(count([("ifchild", ["fork"]), "fork"]))       # Section 6
```

Output: `8` and `6`. Complexity: the recursion visits $O(N)$ calls in the worst case for $N$ final processes (exponential in the number of unconditional forks), which is also why fork bombs are dangerous. I verified both counts against real `os.fork` programs.

## 6. Worked Examples

### Worked Example 1: Process tree and the number of processes

**Problem.** How many processes exist at the end of the following program, and what does it print? Draw the process tree.

```c
int main() {
    if (fork() == 0) {      /* fork #1: child enters block */
        fork();             /* fork #2: child only */
    }
    fork();                 /* fork #3: executed by everyone */
    printf("X");
    return 0;
}
```

**Given.** `fork` returns 0 in the child; assume no failures. (`printf("X")` comes after all the forks, so output buffering does not duplicate anything.)

**Approach.** Track which processes execute each fork statement, in order.

**Step by step.**

1. Start: process $P_0$.
2. Fork #1 (inside the `if`): $P_0$ creates $C_1$. The parent $P_0$ skips the block; $C_1$ (return value 0) enters it. Processes: $P_0, C_1$.
3. Fork #2: executed only by $C_1$; it creates $C_2$. Processes: $P_0, C_1, C_2$.
4. Fork #3 is executed by **all three**: $P_0$ creates $C_3$, $C_1$ creates $C_4$, $C_2$ creates $C_5$. Processes: 6.
5. All six processes execute `printf("X")`.

```mermaid
flowchart TD
  P0["P0 (original)"] -->|fork 1| C1["C1"]
  P0 -->|fork 3| C3["C3"]
  C1 -->|fork 2| C2["C2"]
  C1 -->|fork 3| C4["C4"]
  C2 -->|fork 3| C5["C5"]
```

**Result.** **6 processes** (1 original, 5 children) and the output is `XXXXXX` (six X's). Check with the recursion: $N=N(\text{fork})+N(\text{fork},\text{fork})=2+4=6$ (Section 4.3).

**Interpretation.** The tree shows who created whom: $P_0$ has two children ($C_1,C_3$), $C_1$ has two ($C_2,C_4$) and $C_2$ one ($C_5$). Conditional forks make the count differ from the simple $2^n$ rule.

### Worked Example 2: A context switch, with the PCBs

**Problem.** Process $P_1$ is running with $PC=1200$, $R_1=7$, $R_2=42$ when its time slice expires. $P_2$ is at the head of the ready queue with saved context $PC=5000$, $R_1=0$, $R_2=99$. Show the PCB contents and states before and after the switch, and the cost if a switch takes $0.5$ ms with a $10$ ms slice.

**Before the switch.**

| | CPU registers | PCB of $P_1$ | PCB of $P_2$ |
|---|---|---|---|
| State | $PC=1200$, $R_1=7$, $R_2=42$ | Running | Ready |
| Saved context | | (stale) | $PC=5000$, $R_1=0$, $R_2=99$ |

**Steps.** (1) Timer interrupt: the hardware saves PC (1200) and flags and enters the kernel. (2) The kernel stores $PC=1200$, $R_1=7$, $R_2=42$ into the PCB of $P_1$ and sets its state to Ready (preempted); the PCB is appended to the ready queue. (3) The scheduler picks $P_2$ (head of the queue) and sets it to Running. (4) The kernel switches the page-table base register to $P_2$'s. (5) It loads $PC=5000$, $R_1=0$, $R_2=99$ from the PCB of $P_2$ into the CPU and returns from the interrupt.

**After the switch.**

| | CPU registers | PCB of $P_1$ | PCB of $P_2$ |
|---|---|---|---|
| State | $PC=5000$, $R_1=0$, $R_2=99$ | Ready (tail of queue) | Running |
| Saved context | | $PC=1200$, $R_1=7$, $R_2=42$ | (stale) |

**Cost.** $\eta=10/(10+0.5)=0.952$: 4.8% of the CPU is spent switching. Later, when $P_1$ is dispatched again, its registers are restored and it continues at address 1200 with $R_1=7$ and $R_2=42$, never noticing the interruption.

## 7. Comparative Analysis

| | Program | Process | Thread |
|---|---|---|---|
| What it is | file of instructions | program in execution, with own address space | execution path inside a process |
| Resources | none | own memory, files | shares the process's |
| Creation cost | n/a | high (copy address space, PCB) | low |
| Communication | n/a | IPC needed | shared memory |
| Fault isolation | n/a | strong | weak |

| | `fork()` | `exec()` |
|---|---|---|
| Effect | creates a **new** process (copy of the caller) | **replaces** the current process's image |
| New PID | yes (child) | no (same process) |
| Return | twice (child gets 0, parent gets child PID) | only on error |
| Combined use | fork, then the child execs | |

## 8. Real-World Applications and Case Studies

- **A shell** (bash): reads a command, forks, the child execs the program, the parent waits (or not, for a background `&` job); pipelines create several children connected by pipes.
- **Web servers:** the process-per-request model (Apache prefork) uses fork for isolation; thread pools or event loops are used for efficiency.
- **Browsers** run each tab or site as a separate process for security and crash isolation.
- **Docker/containers** and `systemd` services are process trees with the kernel isolating them by namespaces.
- **Fork bombs** (`:(){ :|:& };:`) show why the OS limits the number of processes per user.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** A process that finishes its I/O goes from Waiting to **Ready**, not directly to Running. The scheduler decides when it gets the CPU. Likewise there is no Ready $\to$ Waiting transition: only a running process can block itself.

> **Watch Out:** `fork()` is called **once** but returns **twice** (0 in the child, the child's PID in the parent). The child is a copy that continues **after** the `fork`, not from the beginning of the program. Counting processes: $n$ unconditional forks give $2^n$ processes, but forks inside conditionals do not (count which processes execute each fork).

> **Watch Out:** `exec` does not create a process; it replaces the image of the **calling** process, keeps the PID, and does not return on success. The common idiom is fork followed by exec. Also, the "shared" resources of threads are code, data, heap and files, **not** the stack or registers, each thread has its own.

> **Watch Out:** A context switch is not "free": time is lost in saving and restoring state and in cold caches and TLB afterwards. Making the quantum very small increases responsiveness but also the overhead fraction $s/(q+s)$.

## 10. Exam-Oriented Solved Problems

### Q1 (CPU utilization with I/O wait; numerical)

*Processes spend 80% of their time waiting for I/O. (a) What is the CPU utilization with 4 processes in memory? (b) How many processes are needed for at least 90%?*

(a) $p=0.8$, $n=4$: $1-0.8^4=1-0.4096=0.5904$, i.e. 59%.
(b) Need $1-0.8^n\ge0.9\Rightarrow0.8^n\le0.1\Rightarrow n\ge\ln0.1/\ln0.8=10.32$, so $n=11$ (check: $1-0.8^{11}=0.914$; with $n=10$ only $0.893$).

### Q2 (fork counting and output; analytical)

*(a) How many processes does `for (i = 0; i < 3; i++) fork();` create in total, including the original? (b) What does `printf("Hi "); fork(); printf("Bye ");` print, and what changes if the first string is `"Hi\n"` on a terminal?*

(a) Three unconditional forks: $2^3=8$ processes (7 new children).

(b) `"Hi "` has no newline, so it is still sitting in the stdio buffer (in a terminal, stdout is line-buffered; in a file or pipe it is fully buffered) when `fork` copies the process. Both processes then append `"Bye "` and flush at exit: the output is `Hi Bye Hi Bye ` (the text `Hi ` appears **twice**). With `"Hi\n"` on a terminal the newline flushes the buffer **before** the fork, so the output is `Hi` followed by `Bye Bye`. If stdout is redirected to a file, even `"Hi\n"` stays buffered and is duplicated. The lesson: flush (`fflush(stdout)`) before `fork`.

### Q3 (context-switch efficiency; numerical and MCQ)

*(a) A switch costs 0.5 ms and the quantum is 10 ms: find the efficiency. (b) What quantum gives at least 99% efficiency? (c) MCQ: which transition is **impossible**? (i) Running $\to$ Ready, (ii) Waiting $\to$ Ready, (iii) Ready $\to$ Waiting, (iv) Running $\to$ Waiting.*

(a) $\eta=10/10.5=95.2\%$. (b) $q\ge\dfrac{0.99}{0.01}\times0.5=99\times0.5=49.5$ ms. (c) **(iii)**: a ready process is not executing, so it cannot request I/O or wait on an event; it can only be dispatched to Running.

### Q4 (threads; conceptual)

*A program is written with many-to-one user-level threads. One thread makes a blocking `read` system call. What happens to the other threads, and which model avoids this?*

The kernel sees a single schedulable entity, so the blocking system call blocks the **whole process**, all other threads included, and they cannot run in parallel on multiple cores. The **one-to-one** model (kernel-level threads) avoids this: the kernel blocks only the calling thread and schedules the others independently (and on other cores).

## 11. Independent Practice Questions

1. Define a process and explain how it differs from a program. Draw the five-state diagram and give one event for each transition. Why can a process not go directly from Waiting to Running?

2. Determine the number of processes created, and the number of times `X` is printed, by: `fork(); if (fork() == 0) { fork(); } fork(); printf("X");` Draw the process tree.

3. A system has a quantum of 8 ms and each context switch takes 0.6 ms. Find the CPU efficiency. If processes wait for I/O 60% of the time, find the CPU utilization with 3 processes in memory, and the number of processes needed for 95% utilization.

4. List the fields of a PCB and state why each is needed for a context switch. Show the PCB state changes for a process that blocks on a disk read and later resumes.

5. Compare user-level and kernel-level threads (blocking behaviour, multicore use, switching cost), and discuss the three multithreading models. For a web server that must handle thousands of connections, argue for or against processes, kernel threads and an event loop.

## 12. Quick Revision Sheet

### Definitions

| Term | Meaning |
|---|---|
| Program / process | passive file / program in execution |
| PCB | kernel record of a process: PID, state, PC, registers, scheduling and memory info, files |
| Context switch | save the running process's state in its PCB and load another's |
| `fork()` | copy the caller; returns 0 in child, child PID in parent |
| `exec()` | replace the process image; does not return on success |
| Zombie / orphan | terminated but not yet waited for / parent terminated first |
| Thread | execution unit with own PC, registers, stack; shares code, data, files |

### Process states

New $\to$ Ready (admit) $\to$ Running (dispatch) $\to$ Ready (preempt) or Waiting (I/O wait) $\to$ Ready (event) ; Running $\to$ Terminated (exit). **No** Ready $\to$ Waiting; **no** Waiting $\to$ Running.

### Formulas

- Efficiency $\eta=q/(q+s)$; for $\eta\ge\alpha$: $q\ge\alpha s/(1-\alpha)$.
- CPU utilization $=1-p^n$; needed $n\ge\ln(1-u)/\ln p$.
- $n$ unconditional forks: $2^n$ processes, $2^n-1$ children.
- Conditional fork: $N(\text{if child}\{B\};R)=N(R)+N(B;R)$.

### Comparisons

| | Process | Thread |
|---|---|---|
| Address space | separate | shared |
| Cost | high | low |
| Communication | IPC | shared memory |
| Isolation | strong | weak |

| | User-level | Kernel-level |
|---|---|---|
| Switch cost | low | higher |
| Blocking call | blocks all | blocks one |
| Multicore | no | yes |

### Traps

- Waiting $\to$ Ready (not Running); fork returns twice; exec keeps the PID.
- Count forks per executing process; buffered `printf` is duplicated by `fork`.
- Context switch is overhead; threads do not share stacks or registers.

## 13. Further Reading and Knowledge Connections

**Connections.** *Topic 3* (registers, PC, interrupts saved in the context switch); *Topic 8* (each process has its own virtual address space; the page-table base and the TLB change on a switch); *Topic 10* (the scheduler chooses from the ready queue); *Topic 11* (threads and processes need synchronisation); *Topic 12* (deadlocks among processes); *Topic 13* (memory management for processes).

**Established textbook sources.**

- A. Silberschatz, P. Galvin and G. Gagne, *Operating System Concepts* (processes, threads, process creation).
- A. S. Tanenbaum and H. Bos, *Modern Operating Systems* (process model, CPU utilization model $1-p^n$).
- R. Arpaci-Dusseau and A. Arpaci-Dusseau, *Operating Systems: Three Easy Pieces* (free online; the process API, `fork`/`exec`/`wait`).
- W. R. Stevens and S. Rago, *Advanced Programming in the UNIX Environment* (UNIX process control).

**Optional advanced material (supplementary).** Copy-on-write implementation of `fork`; `posix_spawn`, `vfork` and `clone`; signals and inter-process communication; user-level scheduling (fibres and coroutines).
