# Linux and Systems Programming

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** A computer program does not touch the disk, the network or the screen directly. It asks the operating system, politely and through a small set of fixed requests, and the operating system does the work on its behalf. Linux systems programming is learning that conversation: what a running program (a process) is, how it names the things it is using (file descriptors), what rules decide what it may do (permissions), how the system interrupts it (signals), how it is told that a request failed (errno), and how to write C++ that never forgets to hand things back (RAII).

**Scope.** This is topic 12 of the roadmap in `topics/Semester_x/c++.md` and the first topic of Phase 3 (web servers, networking and PostgreSQL); it covers the twelve bullets of "Linux and Systems Programming": the Linux process model; processes and threads; file descriptors; the filesystem and permissions; signals and environment variables; system calls and `errno`; essential Linux tools; C++ file and binary operations; `mmap`; POSIX file operations; RAII wrappers for system resources; and process management and interprocess communication (IPC). It builds on topic 3 (ownership and RAII), topic 4 (`std::optional`, error handling) and topic 5 (the toolchain), and prepares topics 13 to 16 (sockets, concurrency and asynchronous I/O), which are all file-descriptor programming. The programs use the Linux and POSIX interfaces of an x86-64 Linux system and the C++ standard library; they are **not portable to Windows**. All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13) and run; their outputs are deterministic (process ids, times and addresses are never printed). One caution for practice: the sandbox in which they were tested runs as the superuser (`root`), who bypasses permission checks, so Program 4 decides permissions with its own function instead of trying to provoke "permission denied". Material beyond the syllabus (namespaces, cgroups, `epoll`, `io_uring`, containers) is marked *(supplementary)*.

---

## 1. Introduction and Overview

**What the topic is about.** The layer between a C++ program and the Linux kernel: how programs are started, how they are identified and isolated, how they refer to open files, devices, pipes and sockets through small integers, how files and directories are organised and protected, how the kernel tells a program about events (signals) and failures (`errno`), how to inspect and control all of this from the shell, and how to wrap the raw C interface in safe C++ classes.

**Why it matters.** Every server, database, compiler and container runtime is a program that uses these interfaces. A web server (topic 17) is a process that holds file descriptors for sockets and files, receives signals to shut down, reads configuration from the environment, and must not leak a single descriptor in a week of running. Debugging such systems requires reading `strace` output, `ps` and `/proc`; that is only possible if the model behind them is understood.

**The problem it addresses.** The kernel interface is written in C: it returns integers, signals failure with `-1` and a global `errno`, and hands out resources (descriptors, mappings, processes) that must be released by hand on every path, including error paths. The topic teaches the model and then the C++ technique (RAII, exceptions, `std::filesystem`) that makes use of the interface safe.

**Relevance within the subject.** Everything in Phase 3 rests on it: sockets are file descriptors (topic 14), threads are scheduled entities of a process (topic 15), and event loops wait on many descriptors at once (topic 16).

**Prerequisites.** Pointers, ownership and RAII (topic 3), classes and move semantics (topic 2), the toolchain and a shell (topic 5), exceptions.

**Major components.**

```mermaid
flowchart TD
    T["Linux and Systems Programming"] --> E["Execution"]
    T --> R["Resources and naming"]
    T --> K["Kernel interface"]
    T --> I["I/O"]
    T --> S["Safe C++ and cooperation"]
    E --> E1["Process model"]
    E --> E2["Processes and threads"]
    R --> R1["File descriptors"]
    R --> R2["Filesystem and permissions"]
    K --> K1["Signals and environment"]
    K --> K2["System calls and errno"]
    K --> K3["Essential Linux tools"]
    I --> I1["C++ file and binary operations"]
    I --> I2["mmap"]
    I --> I3["POSIX file operations"]
    S --> S1["RAII wrappers"]
    S --> S2["Process management and IPC"]
```

*Figure 1. Topic hierarchy. Execution and resources are the model, the kernel interface is how a program talks to the system, I/O is the everyday use, and the last group is how to do it safely and with other processes.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Linux process model

**Definition.** A **process** is a running instance of a program: a kernel object that owns a private virtual address space, a process id (**PID**), credentials (user and group ids), a table of open file descriptors, a current working directory, an environment, signal settings and at least one thread of execution. Every process except the first (PID 1, `init` or `systemd`) has a **parent** that created it, so processes form a tree. `fork()` creates a child that is a copy of the caller; `exec` replaces the program image of the calling process with another program; `exit` ends a process; `wait` lets the parent collect the child's **exit status**.

**Intuition.** A program is a recipe; a process is one cook working on one copy of the recipe in a private kitchen. `fork` photocopies the cook and the whole kitchen; `exec` keeps the kitchen and the cook's name tag but hands over a different recipe. When a cook finishes, a note with the result stays on the door until the manager (the parent) reads it.

**Purpose and significance.** Processes give **isolation** (one crash does not corrupt another program's memory), **resource accounting** and **security** (each runs with a user's rights). The `fork`/`exec` split is the Unix way to start programs: between the two calls the child can rearrange its descriptors, which is how a shell implements redirection and pipelines.

**Detailed explanation.** *Address space.* A 64-bit process sees virtual addresses, translated by hardware and the kernel to physical memory page by page; the layout has, from low to high addresses, the program text (code), initialised and uninitialised data (`.data`, `.bss`), the heap (grows upward, managed by `malloc` and `new`), the memory-mapped region (shared libraries, `mmap`), and the stack (grows downward). *`fork`.* The kernel duplicates the process; the child gets a new PID, the same memory contents (as **copy-on-write** pages: pages are shared until one side writes, so `fork` is cheap), a copy of the descriptor table (pointing to the same open files), the same environment and signal handlers. `fork` returns twice: the child's PID in the parent, `0` in the child, and `-1` on failure. Program 1 exploits this: the child adds 1 to a global counter (its own copy becomes 101) and the parent still reads 100; the child checks that `getppid()` equals the parent's PID and reports the result through its exit status. *`exit` and `wait`.* A child ends with `_exit(code)` (or by returning from `main`, which calls `exit`); the code is an 8-bit number, 0 meaning success. The kernel keeps a small record of the dead child, a **zombie**, until the parent calls `waitpid`, which returns the status word and lets the kernel free the record. A parent that never waits accumulates zombies; if the parent dies first, the child is **orphaned** and adopted by PID 1, which waits for it. *Killed by a signal.* If the child is ended by a signal (Program 1 sends `SIGKILL` to itself with `raise`), the status word says "signalled, signal 9" instead of an exit code. *`exec`.* `execl`, `execv` and relatives load another program into the same process: memory is replaced, the PID stays, open descriptors stay open (unless marked close-on-exec, Section 2.3). They return only on failure, so the child calls `_exit(127)` afterwards. In Program 1, `/bin/echo` prints its line and exits 0. *Why `_exit` in the child.* `exit` runs the C++ static destructors and flushes buffered streams; after a `fork` that would run everything twice, so a forked child that does not `exec` ends with `_exit`, and buffered output is flushed (or unbuffered, as `std::unitbuf` does in the programs) before forking. *Creating processes cheaply.* `posix_spawn` (fork and exec in one call) and `vfork` avoid copying the address space when `exec` follows at once; `clone` is the general system call behind `fork` and threads *(supplementary)*.

**Types and classifications.**

| Process state (shown by `ps`) | Code | Meaning |
|---|---|---|
| Running / runnable | R | on a CPU or waiting for one |
| Sleeping (interruptible) | S | waiting for an event (input, timer), can receive signals |
| Uninterruptible sleep | D | waiting for I/O inside the kernel, ignores signals |
| Stopped | T | suspended by `SIGSTOP` or a debugger |
| Zombie | Z | finished, waiting for the parent to collect the status |

| Way to start a program | What happens | Typical use |
|---|---|---|
| `fork` | copy of the caller, both continue | servers with a child per job, shells |
| `fork` then `exec` | new program in a new process | launching any other program |
| `vfork` | child borrows the parent's memory until it calls `exec` or `_exit` | fast launch (fragile) |
| `posix_spawn` | library call that does launch safely | portable launcher |
| `system`, `popen` | run a command through `/bin/sh` | quick scripts (shell injection risk) |

**Formulation.** The status word returned by `waitpid` packs two cases:
$$\text{status} = \begin{cases} c \cdot 256 & \text{exited with code } c \ (0 \le c \le 255) \\ s & \text{killed by signal } s \end{cases}$$
*Legend:* $c$ the exit code given to `_exit`, $s$ the signal number. *Meaning:* `WIFEXITED(status)` is true in the first case and `WEXITSTATUS(status)` $= (\text{status} \gg 8)\,\&\,0xFF$; `WIFSIGNALED(status)` is true in the second and `WTERMSIG(status)` $= \text{status}\,\&\,0x7F$. *Reasoning:* the low byte holds the signal (and a core-dump bit), the next byte the exit code, so one integer distinguishes the cases. *Assumptions:* Linux encoding; always use the macros, never decode by hand in real code. *Use:* interpreting the outcome of a child. *Example:* Program 1: exit code 7 gives a status word $7 \cdot 256 = 1792$, `WEXITSTATUS` returns 7; the self-killed child gives status 9, `WTERMSIG` returns 9. Also, if a program calls `fork()` unconditionally $n$ times in a row (without checking the return value), each call doubles the number of processes, leaving $2^n$ processes in total.

**Short example.**

```text
pid = fork()
pid == 0 : child  -> work, then _exit(code)
pid  > 0 : parent -> waitpid(pid, &status, 0)
                     WEXITSTATUS(status) == code
```

**Visual representation.**

```mermaid
sequenceDiagram
    participant P as Parent
    participant K as Kernel
    participant C as Child
    P->>K: fork()
    K-->>P: returns child pid
    K-->>C: returns 0 (copy of the parent)
    C->>K: execl("/bin/echo", ...)
    K-->>C: new program image, same pid
    C->>K: _exit(0)
    K-->>P: waitpid returns status
    Note over K: child record freed after wait
```

*Figure 2. `fork`, `exec`, `exit` and `wait`. After `fork` two processes continue from the same point; after `exec` the child runs a different program; the record of the dead child exists until the parent waits.*

**Practical relevance.** Shells, `systemd`, web servers that spawn workers, build systems (`make` launches compilers), continuous-integration runners and containers (a container is a process started with its own namespaces *(supplementary)*).

### 2.2 Processes and threads

**Definition.** A **thread** is a schedulable flow of control inside a process. The threads of one process **share** its address space (code, heap, global variables), descriptor table, working directory, credentials and signal handlers, and each has its **own** stack, registers, thread id (`gettid`), signal mask and thread-local storage. In C++ a thread is created with `std::thread`; the kernel implements it as a task created by `clone` with sharing flags.

**Intuition.** A process is a house; threads are the people living in it. They share the kitchen and the fridge (memory, open files) and must coordinate to avoid fighting over the last egg (data races); each has a bedroom of their own (stack). Two processes are two separate houses with locked doors; to pass a message between them you need the post (IPC, Section 2.12).

**Purpose and significance.** Threads use several CPU cores for one job and make it cheap to share data; processes give isolation and fault containment. A crash (for example a wild pointer) in one thread takes down the whole process; in one of several processes it takes down only that one. Servers choose between them (and a mixture) depending on whether sharing or isolation matters more.

**Detailed explanation.** Program 2 shows the contrast. Four threads each add $10i$ to an `std::atomic<int>` (result 100 = 10 + 20 + 30 + 40 regardless of scheduling) and the first also writes 42 into an ordinary global: after `join` the main thread sees `shared == 42`, because the memory is common. Then a `fork`ed child sets the same global to 99 and exits with status 0 to report that it saw its own write; the parent still reads 1, because the child's memory is a private copy. Finally two threads call `getpid()`: the result is the same in both and equal to the main thread's PID, as all threads belong to one process. *Races.* When two threads access the same variable and at least one writes, without synchronisation, the behaviour is undefined (a **data race**); the fixes are atomics, mutexes or avoiding sharing (topic 15). Processes cannot race on ordinary memory because they do not share it, but they can race on files and on shared mappings. *Cost.* Creating a thread is cheaper than a process (no address-space copy) and switching between threads of one process is cheaper (no change of address space); the default thread stack is typically 8 MiB of virtual (not physical) memory on Linux. *`fork` and threads.* Only the calling thread exists in the child after `fork`; locks held by other threads at that moment stay locked forever in the child, so forking a multi-threaded program is dangerous unless `exec` follows at once. *Linux specifics.* The PID seen by `getpid()` is in kernel terms the thread-group id; each thread has its own kernel task id, visible in `/proc/<pid>/task/`.

**Types and classifications.**

| Aspect | Process | Thread |
|---|---|---|
| Address space | private | shared with the other threads of the process |
| Descriptor table | own copy (same open files after `fork`) | shared |
| Creation cost | higher (copy-on-write setup) | lower |
| Communication | IPC: pipes, sockets, shared memory | ordinary memory plus synchronisation |
| Fault isolation | strong | none: one fault ends all |
| Identified by | PID | thread id within the process (and a kernel task id) |
| C++ interface | `fork`/`exec` (POSIX) | `std::thread`, `std::jthread` |

**Formulation.** The potential speed-up of running on $n$ parallel workers is bounded by Amdahl's law:
$$S(n) = \frac{1}{(1 - f) + f/n}$$
*Legend:* $f$ the fraction of the work that can run in parallel ($0 \le f \le 1$), $n$ the number of workers, $S$ the speed-up against one worker. *Meaning:* the serial part $(1-f)$ limits the gain however many workers are used. *Reasoning:* the time with $n$ workers is $(1-f) + f/n$ of the single-worker time. *Assumptions:* fixed total work, no overhead for starting or coordinating the workers. *Use:* deciding whether threads or processes can pay off. *Example:* $f = 0.9$, $n = 4$: $S = 1/(0.1 + 0.225) = 3.08$; even with infinitely many workers $S < 1/0.1 = 10$.

**Short example.**

```text
threads  : t1 writes g=42  -> main reads g == 42  (shared)
process  : child writes g=99 -> parent reads g == 1 (private)
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph P1["Process A (one address space)"]
        direction TB
        H1[("heap and globals: shared")]
        T1["thread 1 + stack"] --- H1
        T2["thread 2 + stack"] --- H1
    end
    subgraph P2["Process B (another address space)"]
        direction TB
        H2[("heap and globals")]
        T3["thread + stack"] --- H2
    end
    P1 -. "pipe, socket, shared memory" .- P2
```

*Figure 3. Threads of one process share its memory and have separate stacks; different processes have separate memory and can talk only through kernel-provided channels.*

**Practical relevance.** A database may use a process per connection (PostgreSQL does) for isolation; web browsers use one process per tab for safety and threads inside each; C++ servers commonly use a thread pool or an event loop on a few threads (topics 15 and 16).

### 2.3 File descriptors

**Definition.** A **file descriptor** (fd) is a small non-negative integer that a process uses to refer to an open **file description** in the kernel; the kernel looks it up in the process's descriptor table. It can stand for a regular file, a directory, a pipe, a socket, a terminal or a device: the same calls (`read`, `write`, `close`) work on all of them. By convention descriptors 0, 1 and 2 are standard input, standard output and standard error.

**Intuition.** A cloakroom ticket. You hand over your coat (open a file) and receive a numbered ticket; afterwards you say "give me the coat for ticket 3" and never handle the coat's location yourself. Two tickets can point to the same coat (`dup`), or you can make a second visit and get a second coat record (another `open`) with its own position.

**Purpose and significance.** One uniform interface for all I/O makes programs composable (a program that writes to descriptor 1 can be connected to a file, a pipe or a terminal without change) and keeps the kernel's data structures out of user programs. Redirection, pipelines and sockets all work through descriptors.

**Detailed explanation.** There are three levels: the per-process **descriptor table** (index to an entry), the system-wide **open file description** (holds the current **offset**, the status flags such as `O_APPEND`, and a reference count) and the **inode** (the file itself). *Lowest-free rule.* `open`, `dup`, `socket`, `pipe` and similar calls return the **lowest unused** descriptor number. Program 3 shows it: the first new descriptor is 3 (0 to 2 are taken), `dup(3)` returns 4; after `close(3)` the next `open` returns 3 again. This rule is what makes `close(1); open(...)` redirect output, and it is the source of a classic bug: closing a descriptor and then using the stale number after it has been reused by something else. *`dup` shares the description.* A written byte count seen through the copy (`lseek(b, 0, SEEK_CUR)` is 3 after writing 3 bytes through `a`) proves that both numbers share one offset; a fresh `open` of the same path creates a new description with offset 0. *`dup2(old, new)`* makes `new` refer to the same description as `old`, closing `new` first if it was open; Program 3 uses `dup2(f, 1)` to point standard output at a file, writes 22 bytes with `write(1, ...)` and restores the original with a saved copy; the file then contains exactly the 22 bytes. *Inheritance.* After `fork` the child has copies of all table entries pointing to the same descriptions; after `exec` the descriptors stay open unless the **close-on-exec** flag (`FD_CLOEXEC`, or `O_CLOEXEC` at `open`) is set, which Program 3 sets with `fcntl`. Forgetting it leaks descriptors into child programs, a security and resource problem. *Limits.* Each process has a limit on the number of open descriptors (`ulimit -n`, commonly 1024 soft); exceeding it makes `open` fail with `EMFILE`. *Leaks.* A descriptor that is never closed stays open until the process ends; a server that leaks one per request eventually fails.

**Types and classifications.**

| Object behind a descriptor | Created by | Seekable | Note |
|---|---|---|---|
| Regular file | `open` | yes | offset in the description |
| Directory | `open(O_DIRECTORY)`, `opendir` | for `readdir` only | read with `readdir` |
| Pipe / FIFO | `pipe`, `mkfifo` | no | one-way byte stream |
| Socket | `socket`, `socketpair` | no | network or local, two-way |
| Terminal / device | `open("/dev/...")` | mostly no | line discipline, `ioctl` |
| `eventfd`, `timerfd`, `epoll` *(supplementary)* | dedicated calls | no | events as descriptors |

**Formulation.** Descriptor allocation and offsets follow two rules:
$$\text{newfd} = \min\{\, k \ge 0 : \text{table}[k] \text{ is empty} \,\}, \qquad \text{offset}' = \text{offset} + n$$
*Legend:* $\text{table}[k]$ the $k$-th entry of the process's descriptor table, $n$ the number of bytes just read or written. *Meaning:* a new descriptor takes the smallest free number, and each successful `read` or `write` advances the shared offset by the bytes transferred (for `O_APPEND`, writes go to the current end). *Reasoning:* the table is an array searched from index 0. *Assumptions:* a regular file; `pread` and `pwrite` do not move the offset. *Use:* predicting which number a call returns and where the next byte is written. *Example:* Program 3: table 0 to 2 full, `open` gives 3, `dup` gives 4; 3 bytes written move the shared offset from 0 to 3.

**Short example.**

```text
fd 3 = open("f")     table: 0 1 2 3
fd 4 = dup(3)        table: 0 1 2 3 4   (same offset)
close(3); open("f")  -> 3 again, new offset 0
dup2(f, 1)           stdout now writes to f
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph T["descriptor table (per process)"]
        F0["0: stdin"]
        F3["3"]
        F4["4 (dup of 3)"]
        F5["5 (second open)"]
    end
    F3 --> D1["open file description: offset 3, flags"]
    F4 --> D1
    F5 --> D2["open file description: offset 0"]
    D1 --> I["inode: the file"]
    D2 --> I
```

*Figure 4. Three levels. Descriptors 3 and 4 share one description (one offset); descriptor 5, from a separate `open`, has its own offset; all reach the same inode.*

**Practical relevance.** Shell redirection (`>` is `open` plus `dup2`), pipelines, daemons (they close 0 to 2 and reopen them on `/dev/null`), network servers (thousands of sockets), and the leak and limit problems behind "too many open files" errors.

### 2.4 Filesystem and permissions

**Definition.** The Linux **filesystem** is a single tree of directories rooted at `/`. A **directory** maps names to **inodes**; an **inode** stores a file's metadata (type, owner, group, permission bits, size, times, link count) and where its data is. A **hard link** is an additional directory entry for the same inode; a **symbolic link** is a separate small file containing a path. **Permissions** are a set of mode bits: read (r), write (w) and execute (x) for three classes, the **owner** (user), the **group** and **others**.

**Intuition.** A library catalogue: the catalogue cards (directory entries) carry titles, each pointing to a shelf position (inode). Several cards may point to the same book (hard links); a card that only says "see the card called X" is a symbolic link. A badge on each book says who may read, write or borrow it.

**Purpose and significance.** A uniform namespace hides the storage devices; permissions protect users from each other and the system from programs. Every server has to create files with the right mode and run with the least privilege it needs.

**Detailed explanation.** *Names are not files.* The file's name lives in a directory, not in the file: `unlink` removes a name and decrements the inode's **link count** (`st_nlink`); the data is freed when the count reaches zero and no process still has the file open. Program 4 creates a file (link count 1), adds a hard link (count 2, **same inode number**), and a symlink (a different inode, whose type is "symbolic link"); after unlinking the original name the count is 1, the hard link still opens the data, and the symlink is **dangling** (it names a path that no longer exists, so opening it fails). *Mode bits.* Nine bits, written as three octal digits (owner, group, other), each digit the sum $4\,(r) + 2\,(w) + 1\,(x)$; `0644` is `rw-r--r--`, `0750` is `rwxr-x---`. Three more bits: **setuid** and **setgid** (run with the owner's or group's identity; on a directory, setgid makes new files inherit the group) and the **sticky bit** (in a shared directory such as `/tmp`, only the owner may delete a file). *The check.* The kernel picks **one** class: owner if the user's id equals the file's owner, else group if the user is in the file's group, else others; only that class's bits count, so an owner with `---` in the owner position is denied even if "others" may read. The superuser (`uid 0`) bypasses the check for read and write. Program 4 implements the decision in `allowed()` and shows: for mode 750 the owner may write, a group member may read but not write, and others may not read. *Directories.* `r` lists the names, `w` allows creating and removing entries, `x` allows **searching** (using the directory in a path); a directory without `x` blocks access to everything below it. *umask.* A process-wide mask removes bits from the mode passed to `open` or `mkdir`: the created mode is $\text{mode} \,\&\, \sim\text{umask}$; with `umask 022` a requested `0666` becomes `0644` (Program 4 prints `644 rw-r--r--`). *Other facts.* Hidden files start with a dot; `.` and `..` are entries in every directory; mounts attach other filesystems into the tree; `/proc` and `/sys` are virtual filesystems exposing kernel state; the current directory is per process. `std::filesystem` (C++17) wraps these operations portably.

**Types and classifications.**

| File type | Symbol in `ls -l` | Meaning |
|---|---|---|
| Regular file | `-` | bytes |
| Directory | `d` | name to inode table |
| Symbolic link | `l` | stored path |
| Character / block device | `c`, `b` | hardware access under `/dev` |
| Named pipe (FIFO) | `p` | pipe with a path |
| Socket | `s` | local socket with a path |

| Octal digit | Bits | Meaning |
|---|---|---|
| 7 | rwx | all |
| 6 | rw- | read and write |
| 5 | r-x | read and execute |
| 4 | r-- | read only |
| 0 | --- | none |

| Link kind | Own inode | Survives removal of the original name | Crosses filesystems | Can point to a directory |
|---|---|---|---|---|
| Hard link | no (same inode) | yes | no | no |
| Symbolic link | yes | no (dangles) | yes | yes |

**Formulation.** The mode of a newly created file is
$$\text{mode}_{\text{final}} = \text{mode}_{\text{requested}} \;\&\; \lnot\,\text{umask}$$
*Legend:* $\&$ bitwise and, $\lnot$ bitwise complement, masks written in octal. *Meaning:* the umask names bits to remove, never to add. *Reasoning:* each umask bit set to 1 clears the same permission bit. *Assumptions:* the bits of the request are applied first; a later `chmod` overrides the mask. *Use:* predicting the mode of new files and choosing safe defaults (`umask 077` for private files). *Example:* $0666 \;\&\; \lnot 022 = 0644$; $0777 \;\&\; \lnot 077 = 0700$.

**Short example.**

```text
mode 0750 = 111 101 000  -> rwx r-x ---
owner  : read write execute
group  : read execute
others : nothing
```

**Visual representation.**

```mermaid
flowchart TD
    A["access request: user u, want r/w/x"] --> B{"u is root?"}
    B -->|yes| OK["allowed (r/w always)"]
    B -->|no| C{"u == file owner?"}
    C -->|yes| O["use the owner bits only"]
    C -->|no| D{"u in the file's group?"}
    D -->|yes| G["use the group bits only"]
    D -->|no| X["use the other bits"]
    O --> R{"wanted bits all set?"}
    G --> R
    X --> R
    R -->|yes| OK2["allowed"]
    R -->|no| N["EACCES: denied"]
```

*Figure 5. The permission decision. Exactly one class is chosen, in the order owner, group, other; the chosen class's bits are not combined with the others.*

**Practical relevance.** Deployment (who owns the server's files), secure temporary files (`mkstemp`, `0600`), web-server document roots, shared directories with the sticky bit, log rotation, and the common error "permission denied" (`EACCES`), which is diagnosed by comparing the process's user with the file's owner and mode and by checking execute permission on every directory along the path.

### 2.5 Signals and environment variables

**Definition.** A **signal** is a small asynchronous notification sent by the kernel or by another process to a process (or thread): an integer such as `SIGINT` (2), `SIGTERM` (15) or `SIGKILL` (9). For each signal the process has a **disposition**: the default action (terminate, ignore, stop, continue, core dump), *ignore*, or a user-supplied **handler** function. **Environment variables** are the `NAME=value` strings that a process inherits from its parent and passes on to its children; they are a simple way to pass configuration down the process tree.

**Intuition.** A signal is a tap on the shoulder: the process is interrupted wherever it is, does a brief reaction and returns to what it was doing (or is ended). The environment is a set of notes pinned to the process's coat at birth: copied from the parent's coat, changeable by the process, and copied again to each child.

**Purpose and significance.** Signals let the user and the system control programs that are not reading input: Ctrl-C interrupts (`SIGINT`), `kill` asks for a clean shutdown (`SIGTERM`), a broken pipe is reported by `SIGPIPE`, a dead child by `SIGCHLD`, a timer by `SIGALRM`. Every long-running server needs a shutdown handler. Environment variables configure programs without changing their command lines (`PATH`, `HOME`, `LANG`, database URLs).

**Detailed explanation.** *Common signals.* `SIGINT` (Ctrl-C), `SIGTERM` (polite termination request), `SIGKILL` (9: cannot be caught, blocked or ignored), `SIGSTOP` (cannot be caught; suspends), `SIGSEGV` (invalid memory access), `SIGPIPE` (write to a pipe or socket with no reader), `SIGCHLD` (a child ended or stopped), `SIGUSR1` and `SIGUSR2` (free for the application). *Installing a handler.* Use `sigaction` (not the old `signal`): it fixes the semantics (the handler stays installed, the mask during the handler is explicit). Program 5 installs one handler for `SIGUSR1` and `SIGUSR2`. *What a handler may do.* A handler can run between any two instructions of the program, even in the middle of `malloc` or of `std::cout << ...`, so it may call only **async-signal-safe** functions (`write`, `_exit`, and a few dozen others, not `printf`, `new` or mutex locks) and should normally only set a flag of type `volatile sig_atomic_t` (as in Program 5, where the handler increments `hits` and records the signal number) which the main loop inspects. In C++ the alternative for flags is `std::atomic` with lock-free operations. *Sending.* `kill(pid, sig)` sends to another process (or itself), `raise(sig)` to the calling thread; `raise` in Program 5 runs the handler before it returns: after it `hits` is 1. *Blocking and pending.* A signal can be **blocked** with `sigprocmask` (or `pthread_sigmask` for a thread); a blocked signal that arrives becomes **pending** and is delivered when unblocked. Program 5 blocks `SIGUSR2`, sends it, and reads it back as pending while `hits` is still 1; after unblocking, the handler runs and `hits` is 2. *Standard signals are not queued*: the set of pending signals is a bit mask, so two `SIGUSR1` sent while blocked are delivered once (the handler ran 1 time in Program 5); a program cannot count signals. *Interaction with system calls*: a signal can interrupt a blocking call, which then fails with `EINTR` (Section 2.6). *Threads and `fork`*: a process-directed signal is delivered to any one thread that does not block it; handlers are shared, masks are per thread; the child of `fork` inherits the handlers and mask, and `exec` resets handlers to default but keeps ignored signals ignored and the mask. *Shutdown pattern*: the handler sets a flag, the main loop sees it, finishes the current work, closes descriptors and returns from `main`. *Environment.* `getenv` returns a pointer to the value or a null pointer if the variable is missing (never use the result without checking); `setenv(name, value, overwrite)` sets it (with `overwrite` 0 an existing value is kept, as Program 5 shows: the value stays `test` after trying to set `prod`); `unsetenv` removes it. The environment is copied into each child at `fork` and kept by `exec` (the `execle` and `execve` variants pass an explicit one); in Program 5 a child shell started with `execlp` prints `child sees test`. Changes made by a child never reach the parent. The environment is not a safe place for secrets on a shared machine (other processes of the same user can read `/proc/<pid>/environ`), and `getenv`/`setenv` are not thread-safe against each other.

**Types and classifications.**

| Signal | Number (x86-64 Linux) | Default action | Catchable |
|---|---|---|---|
| `SIGINT` | 2 | terminate | yes |
| `SIGKILL` | 9 | terminate | no |
| `SIGSEGV` | 11 | terminate with core dump | yes (rarely useful) |
| `SIGPIPE` | 13 | terminate | yes |
| `SIGALRM` | 14 | terminate | yes |
| `SIGTERM` | 15 | terminate | yes |
| `SIGCHLD` | 17 | ignore | yes |
| `SIGSTOP` | 19 | stop | no |
| `SIGUSR1` / `SIGUSR2` | 10 / 12 | terminate | yes |

| Category | Meaning | Example |
|---|---|---|
| Synchronous | caused by the instruction being executed | `SIGSEGV`, `SIGFPE` |
| Asynchronous | arrives at any time from outside | `SIGINT`, `SIGTERM`, `SIGCHLD` |
| Standard | not queued, may merge | all of the above |
| Real-time *(supplementary)* | numbered `SIGRTMIN`..`SIGRTMAX`, queued, carry a value | application messages |

**Formulation.** The set of pending standard signals is a bit mask, so its state after arrivals is a union, not a sum:
$$\text{pending}' = \text{pending} \cup \{ s_1, s_2, \dots \}, \qquad \text{deliveries}(s) \le 1 \text{ per unblocking}$$
*Legend:* $\text{pending}$ the set of signals waiting, $s_i$ the signals that arrived while blocked. *Meaning:* arriving twice is the same as arriving once. *Reasoning:* one bit per signal number. *Assumptions:* standard (not real-time) signals. *Use:* never count events with signals; use them to wake up and then read the real data (a counter, a queue, a pipe). *Example:* Program 5 sends `SIGUSR1` twice while blocked and the handler runs once.

**Short example.**

```text
sigaction(SIGTERM, handler that sets stop = 1)
while (!stop) do_work()
close resources, return from main
```

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> Running
    Running --> Handler: signal arrives, not blocked
    Handler --> Running: handler returns
    Running --> Pending: signal arrives while blocked
    Pending --> Handler: unblocked, delivered once
    Running --> [*]: default action terminates
```

*Figure 6. Life of a signal. An unblocked signal interrupts the program and runs the handler; a blocked signal waits as pending and is delivered once on unblocking; with the default disposition the process simply terminates.*

**Practical relevance.** Graceful shutdown in containers (`docker stop` sends `SIGTERM`, then `SIGKILL`), configuration reload on `SIGHUP`, `SIGPIPE` handling in network servers (ignored so that a closed connection gives `EPIPE` instead of killing the server), and twelve-factor style configuration through environment variables.

### 2.6 System calls and errno

**Definition.** A **system call** is a request from a program to the kernel for a privileged service (open a file, create a process, allocate memory pages, send on a socket). The CPU switches from user mode to kernel mode, the kernel validates the request, does the work and returns. In C and C++ the calls are reached through thin **wrapper functions** of the C library (`open`, `read`, `write`, `fork`, ...). When a call fails it returns a sentinel (usually `-1`) and stores a positive error code in the thread-local variable **`errno`**.

**Intuition.** A bank counter: you cannot walk into the vault (kernel mode); you fill in a slip and the clerk does it for you. If the answer is "no", the clerk hands back a refusal and writes a reason code on a board beside the counter (`errno`), which is overwritten by the next customer (the next failing call).

**Purpose and significance.** The separation protects the system: user programs cannot touch hardware or other processes' memory directly. The uniform return convention lets every program detect and report failures; ignoring it is the largest source of silent bugs in systems code.

**Detailed explanation.** *Cost.* A system call is much more expensive than a function call (hundreds of nanoseconds, plus cache effects) because of the mode switch; this is why I/O is buffered (`std::ofstream`, `fwrite`) and why batching (`writev`, large reads) matters. *Convention.* `-1` with `errno` set for most calls; `read` and `write` return the byte count (0 for end of file on `read`); pointer-returning calls use `nullptr` or `MAP_FAILED`. *errno rules.* (1) Read `errno` **only after** a call has reported failure: a successful call may leave an old value (Program 6 sets `errno` to `EPERM`, makes a successful call and finds it unchanged, which means nothing). (2) Copy it immediately: the next library call, even `std::cout`, may change it (Program 6 stores `int e = errno` before printing). (3) It is thread-local, so threads do not disturb each other. (4) Never set it to signal your own errors, except to pass a code to `perror` or `strerror`. *Turning codes into text.* `std::strerror(e)` or `perror("msg")` give "No such file or directory" for `ENOENT`. Common codes: `ENOENT` (no such file or directory), `EACCES` (permission denied), `EEXIST` (already exists), `EBADF` (bad descriptor), `EINTR` (interrupted by a signal), `EAGAIN` (try again: non-blocking operation would block), `EINVAL` (invalid argument), `ENOMEM` (out of memory), `EMFILE` (too many open descriptors), `EPIPE` (write to a closed pipe). Program 6 provokes `ENOENT` (open of a missing path), `EBADF` (read on descriptor -1) and `EINTR`. *EINTR.* A signal handler installed without `SA_RESTART` makes a blocked call such as `read` return `-1` with `EINTR`; the caller must usually **retry**. Program 6 arms a one-second `alarm`, blocks in `read` on an empty pipe and is interrupted, then writes a byte and uses the retry loop `read_retry`. *Partial transfers.* `read` and `write` may transfer fewer bytes than requested (a pipe, a signal, a full disk); loops are required (Section 2.10). *C++ error handling.* Wrap each call in a function that throws `std::system_error(errno, std::generic_category(), "what")` on failure (Program 6, `fail`), which keeps the code, a readable message (`"mkdir: No such file or directory"`) and the ability to compare against `std::errc`. Or return `std::error_code` / `std::expected` in code that cannot throw *(supplementary)*. *Tracing.* `strace ./prog` prints every system call with its arguments and return value, including errors such as `openat(...) = -1 ENOENT`; it is the first tool to try when a program fails for no visible reason.

**Types and classifications.**

| Group | Examples | Returns on failure |
|---|---|---|
| Process | `fork`, `execve`, `waitpid`, `exit_group`, `kill` | `-1`, `errno` |
| File and I/O | `openat`, `read`, `write`, `close`, `lseek`, `fstat` | `-1`, `errno` |
| Memory | `mmap`, `munmap`, `brk`, `mprotect` | `MAP_FAILED` or `-1` |
| Networking | `socket`, `bind`, `connect`, `accept`, `send`, `recv` | `-1`, `errno` |
| Time and signals | `nanosleep`, `clock_gettime`, `rt_sigaction` | `-1`, `errno` |

| Error-handling style | Mechanism | Strength | Weakness |
|---|---|---|---|
| Check and return code | `if (r < 0) ...` | explicit, no overhead | easy to forget, verbose |
| Exception | `throw std::system_error` | cannot be ignored, unwinds with RAII | cost on the error path, not for hot loops |
| `std::error_code` out-parameter | `ec` argument | no exceptions, explicit | clutter (used by `std::filesystem`) |
| Abort on failure | `perror` and `exit` | simplest | unsuitable in libraries |

**Formulation.** The retry discipline for interrupted calls is a loop with a precise exit condition:
$$\text{repeat } r \leftarrow \text{call}() \text{ until } \lnot(r = -1 \land \text{errno} = \text{EINTR})$$
*Legend:* $r$ the return value. *Meaning:* try again only for the harmless reason `EINTR`; any other failure leaves the loop and is handled. *Reasoning:* `EINTR` says nothing went wrong, the kernel just returned early to run a handler. *Assumptions:* retrying is safe (`read`, `write`, `open`; not `close`, whose state after `EINTR` is unspecified on Linux, where it is best not retried). *Use:* every blocking call in a program that installs signal handlers. *Example:* Program 6's `read_retry`.

**Short example.**

```text
n = read(fd, buf, size)
if n < 0 and errno == EINTR: try again
if n < 0: report strerror(errno)
if n == 0: end of file
```

**Visual representation.**

```mermaid
flowchart LR
    U["user code: read(fd, buf, n)"] --> W["libc wrapper"]
    W -->|"trap: syscall instruction"| K["kernel: check fd, permissions, do the work"]
    K -->|"success: result >= 0"| R["return value"]
    K -->|"failure: -errno"| E["wrapper sets errno = code, returns -1"]
    R --> U2["user code continues"]
    E --> U2
```

*Figure 7. The path of a system call. The wrapper traps into the kernel; the kernel either returns a result or an error code, which the wrapper converts into the C convention `-1` plus `errno`.*

**Practical relevance.** All diagnostics of failing programs, robust servers that survive interrupted and partial operations, and reading `strace` output when a process hangs (the last call shown is where it waits).

### 2.7 Essential Linux tools

**Definition.** The **essential Linux tools** are the standard command-line programs for inspecting and controlling files, processes and the system, and for transforming text. They follow the Unix philosophy: each program does one thing, reads standard input and writes standard output, and programs are combined with the **pipe** operator `|`.

**Intuition.** A toolbox of small, sharp tools that can be clamped together on an assembly line: one program lists, the next filters, the next counts, each unaware of the others.

**Purpose and significance.** A systems programmer spends much time in a terminal: building, running, finding out why a process is slow or stuck, looking at logs. Knowing the right tool turns a long investigation into one command.

**Detailed explanation.** *Files and text.* `ls -l` lists with modes, owners and sizes; `stat` prints all inode fields; `find` searches trees; `cat`, `head`, `tail -f` (follow a growing log), `less` read; `grep` selects lines by pattern (exit status 0 if a line matched, 1 if none, 2 on error); `sort`, `uniq -c` (counts *adjacent* duplicates, so sort first), `cut`, `tr`, `awk`, `sed`, `wc -l` transform and count; `xargs` builds command lines from input; `diff` compares; `tar` and `gzip` archive and compress; `chmod`, `chown`, `ln` change modes, owners and create links; `df` and `du` show disk space. Program 7 runs a fixed five-line input (`b 2`, `a 1`, `b 3`, `c 9`, `a 4`) through several pipelines with `popen` and prints what they produce: `sort` orders the lines; `cut -d' ' -f1 | sort | uniq -c` counts the first column (a: 2, b: 2, c: 1); `grep -c '^a'` counts matches (2); `awk '{s += $2} END {print s}'` sums the second column (2+1+3+9+4 = 19); `wc -l` gives 5; `tr a-z A-Z | head -2` converts and keeps two lines; `grep zzz` finds nothing and exits with a nonzero status, which `pclose` reports. Setting `LC_ALL=C` makes `sort` use plain byte order, which makes results the same on every machine. *Processes.* `ps aux` or `ps -ef` list processes, `top` or `htop` show load, `kill -TERM pid` sends a signal, `pgrep`, `pkill` find and signal by name, `jobs`, `bg`, `fg` manage shell jobs, `nohup` survives logout. *Files in use and the network.* `lsof` lists open files and sockets per process (`lsof -p PID` shows leaked descriptors), `ss -tlnp` lists listening TCP sockets, `curl` and `nc` (netcat) test servers. *Kernel information.* `/proc/<pid>/` exposes each process: `status`, `cmdline`, `environ`, `fd/` (its descriptors), `maps` (its memory layout), `limits`. *Programming tools.* `gdb` (debugger), `valgrind` (memory errors), `strace` (system calls), `ltrace` (library calls), `ldd` (shared libraries of an executable), `nm` and `objdump` (symbols and disassembly), `perf` (profiling), `file` (type of a file), `od` and `xxd` (hex dumps), `man` (manual pages; `man 2 open` for system calls, section 3 for library functions). *Shell features that matter.* Redirection `>` `>>` `<` `2>&1`, pipes `|`, exit status `$?` (0 is success), `&&` and `||` (run the next command depending on the status), command substitution `$(...)`, and `set -o pipefail` (a pipeline fails if any stage fails; by default only the last stage's status counts).

**Types and classifications.**

| Task | Tool | Example |
|---|---|---|
| See files and metadata | `ls -l`, `stat` | `stat -c %s file` prints the size |
| Search content / names | `grep`, `find` | `grep -rn "TODO" src/` |
| Transform text | `sort`, `uniq`, `cut`, `tr`, `awk`, `sed` | `sort | uniq -c` |
| Count | `wc`, `du`, `df` | `wc -l file` |
| Watch processes | `ps`, `top`, `pgrep` | `ps aux | grep server` |
| Open files, network | `lsof`, `ss` | `lsof -p 1234` |
| Trace and debug | `strace`, `gdb`, `valgrind` | `strace -f -e openat ./prog` |
| Binary inspection | `xxd`, `od`, `file`, `ldd`, `nm` | `xxd data.bin | head` |

**Formulation.** A pipeline is function composition on streams, and its exit status follows a fixed rule:
$$\text{a} \mid \text{b} \mid \text{c} \;\equiv\; c \circ b \circ a, \qquad \$? = \text{status of } c \text{ (without pipefail)}$$
*Legend:* $\circ$ composition, `$?` the shell's last exit status. *Meaning:* data flows left to right; the stages run concurrently, connected by pipes. *Reasoning:* each `|` creates a pipe and starts both processes at once (Section 2.12). *Assumptions:* each stage reads stdin and writes stdout; the shell is `bash` or `sh`. *Use:* building one-line solutions and knowing when a failure in a middle stage is hidden. *Example:* `printf 'b 2\na 1\n' | sort | wc -l` outputs 2.

**Short example.**

```text
$ printf 'b 2\na 1\nb 3\n' | cut -d' ' -f1 | sort | uniq -c
      1 a
      2 b
```

**Visual representation.**

```mermaid
flowchart LR
    I["input text"] --> C["cut -d' ' -f1"]
    C --> S["sort"]
    S --> U["uniq -c"]
    U --> O["a: 2, b: 2, c: 1"]
```

*Figure 8. The pipeline of Program 7 that counts occurrences of the first column. `uniq -c` is placed after `sort` because it counts only adjacent equal lines.*

**Practical relevance.** Reading logs, finding which process holds a port, diagnosing file-descriptor leaks (`ls /proc/PID/fd | wc -l`), confirming what a build produced (`ldd`, `nm`), and writing the small shell scripts that glue deployments together.

### 2.8 C++ file and binary operations

**Definition.** C++ file input and output is provided by the stream classes `std::ifstream`, `std::ofstream` and `std::fstream` (header `<fstream>`), and by `std::filesystem` (header `<filesystem>`) for paths, directories and metadata. A file is opened in **text mode** (the default; characters and formatted numbers) or **binary mode** (`std::ios::binary`; raw bytes, copied without interpretation) and is read and written with the formatted operators `<<` and `>>` or the raw `read` and `write` members.

**Intuition.** Text mode is writing numbers as words that a person can read; binary mode is pouring the bytes exactly as they are in memory, compact and quick to read back, but only meaningful to a program that knows the layout.

**Purpose and significance.** Text is right for configuration, logs and interchange; binary is right for large numeric data, index files, caches and protocols, where size, speed and exact fidelity matter. Writing a correct binary format requires attention to the **layout** of the bytes.

**Detailed explanation.** *Streams and state.* Each stream has state bits: `eofbit` (end reached), `failbit` (an operation failed, for example a short read), `badbit` (serious error). The stream converts to `false` when `failbit` or `badbit` is set, so `if (in.read(...))` tests success; after an error all operations do nothing until `clear()` is called. Program 8 reads past the end and gets `failbit` and `eofbit`, then clears and seeks back. Opening a missing file sets `failbit` (the constructor does not throw by default), so always test the stream after opening. *Writing raw bytes.* `out.write(reinterpret_cast<const char*>(&x), sizeof x)` copies the object's bytes; reading back uses `read`. *This is safe only for trivially copyable types* (no pointers, no virtual functions, no `std::string` or `std::vector` members: their bytes are addresses, not data). *Layout traps.* (1) **Padding**: compilers insert gaps so that members are aligned, making `sizeof` larger than the sum of the members and dependent on the compiler; Program 8 uses fixed-width types (`std::uint32_t`, `std::int64_t`), `#pragma pack(1)` (compiler extension) and `static_assert(sizeof(Record) == 16)` to pin the layout. (2) **Byte order**: on x86-64 integers are stored **little endian** (least significant byte first): the id 1 appears as bytes `1 0 0 0` in Program 8. A file written there and read on a big-endian machine gives different numbers unless the format defines the byte order and the code converts. (3) **Versioning**: a **header** with a magic number (`REC1`) and a count lets a reader reject foreign files and check the size. *Random access.* With fixed-size records, record $i$ starts at $H + i \cdot R$ bytes ($H$ header size, $R$ record size); `seekg` moves the read position there (Program 8 jumps to record 2 at offset $8 + 2 \cdot 16 = 40$). *Size comparison.* Program 8 stores three records in $8 + 3 \cdot 16 = 56$ bytes; the same numbers as text take 32 bytes here because the numbers are short, but text grows with the digits while binary stays fixed, and binary needs no parsing. *Filesystem operations.* `std::filesystem::path` (portable path handling with `/`), `exists`, `file_size`, `create_directories`, `remove`, `rename`, `temp_directory_path`, `directory_iterator`; the functions throw `std::filesystem::filesystem_error` or accept an `std::error_code&`. *Buffering.* A stream collects output in a buffer and writes it in large blocks (fewer system calls); `flush()` forces it out, and closing (or destroying) the stream flushes. A flushed stream has reached the operating system's cache, not necessarily the disk (`fsync`, Section 2.10). *Strategies for whole files.* For text, read line by line with `std::getline`; for binary, read in large chunks (for example 64 KiB) rather than byte by byte.

**Types and classifications.**

| Class | Direction | Typical use |
|---|---|---|
| `std::ifstream` | input | read a file |
| `std::ofstream` | output | create or overwrite a file |
| `std::fstream` | both | read and write the same file |
| `std::ios::binary` | mode flag | no newline translation, raw bytes |
| `std::ios::app`, `std::ios::trunc` | mode flags | append / truncate on open |

| Format | Human readable | Size | Portability | Random access |
|---|---|---|---|---|
| Text (CSV, JSON, logs) | yes | larger | high | hard (variable lines) |
| Binary, raw struct dump | no | smallest | low (padding, endianness) | easy (fixed records) |
| Binary with defined layout | no | small | high if byte order is defined | easy |

**Formulation.** For a file with a header of $H$ bytes and fixed-size records of $R$ bytes:
$$\text{size} = H + nR, \qquad \text{offset}(i) = H + iR \quad (0 \le i < n)$$
*Legend:* $n$ number of records, $i$ zero-based record index. *Meaning:* the file size and the start of record $i$. *Reasoning:* records follow each other without gaps. *Assumptions:* fixed-width records, no padding between them. *Use:* validating files on load (`file_size == H + nR`) and jumping to a record. *Example:* $H = 8$, $R = 16$, $n = 3$: size $= 56$, offset of record 2 $= 40$.

**Short example.**

```text
write header "REC1", n = 3
write 3 records of 16 bytes
size = 8 + 3 * 16 = 56
seek to 8 + 2 * 16 = 40, read record 2
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph F["file, 56 bytes"]
        direction LR
        H["header: magic REC1, count 3 (8 bytes)"] --> R0["record 0 (16)"]
        R0 --> R1["record 1 (16)"]
        R1 --> R2["record 2 (16)"]
    end
    R2 -.->|"offset 8 + 2*16 = 40"| Q["seekg(40)"]
```

*Figure 9. Layout of the file of Program 8. A fixed header and fixed-size records allow the reader to verify the size and to jump straight to any record.*

**Practical relevance.** Storage engines and index files, saved game and model files, market-data capture files, configuration and log processing, and any program that exchanges data with others through files.

### 2.9 mmap: introduction

**Definition.** **`mmap`** is a system call that maps a file (or an anonymous block of zeroed memory) into the virtual address space of the calling process, so that reading and writing ordinary memory addresses reads and writes the file. The mapping is created with `mmap(addr, length, prot, flags, fd, offset)` and released with `munmap`. Memory is managed in fixed-size **pages** (4096 bytes on x86-64 Linux; `sysconf(_SC_PAGESIZE)`).

**Intuition.** Instead of going to the library counter for every page you want (`read`), you ask the librarian to pin the whole book to the wall: you just look at it and point, and the librarian fetches each page only when your eyes reach it.

**Purpose and significance.** Mapping avoids copying between kernel buffers and a user buffer, lets the kernel load only the pages actually touched (**demand paging**), allows files larger than physical memory to be processed, and lets several processes share the same physical pages (shared libraries, shared memory IPC). It is also how the kernel loads programs and how allocators obtain large blocks.

**Detailed explanation.** *Arguments.* `prot` is a combination of `PROT_READ`, `PROT_WRITE`, `PROT_EXEC`; `flags` choose the kind of mapping (below); `offset` must be a multiple of the page size; `length` is rounded up to whole pages. The call returns the address or `MAP_FAILED` (not `nullptr`). The descriptor may be closed after mapping; the mapping stays valid. *Page cache.* The kernel keeps file data in memory pages (the **page cache**); a file mapping makes those very pages visible in the process, so `read` and the mapping always agree: Program 9 writes `HELLO` through the mapping and `pread` returns `HELLO, file` without any `write` call. *Lazy loading.* Mapping a file reads nothing; touching a page causes a **page fault** that the kernel serves by reading that page. *`MAP_SHARED`* stores go back to the file (and are visible to other mappers); `msync` forces them out, and the kernel also writes dirty pages in the background. *`MAP_PRIVATE`* is **copy-on-write**: a store makes a private copy of the page and the file is unchanged (Program 9: the private view shows `J`, the file still starts with `HELLO`). *`MAP_ANONYMOUS`* needs no file; the memory starts zeroed; combined with `MAP_SHARED` and `fork` it is a block of memory shared between parent and child: Program 9's child stores 123 and the parent reads it after `waitpid`. *Sizes.* The length of a mapping and the size of the file are independent (Program 9: file size 4096 after `ftruncate`, map length 4096); accessing a page wholly beyond the end of the file raises **`SIGBUS`**; a file that is truncated by another process while mapped can cause it at any time. Bytes after the end of the file inside the last page read as zero. *Errors.* `mmap` fails with `ENOMEM`, `EACCES` (descriptor not open for the requested protection), `EINVAL` (bad offset or length). *Compared with `read`.* For sequential one-pass reading of a file, `read` into a reused buffer is as fast and simpler; mapping wins for random access, sharing and very large files, but page faults and `SIGBUS` make its error handling harder. *Safety.* A mapping is raw memory: an out-of-range index corrupts the file (`MAP_SHARED`) or crashes; wrap it in an RAII class (Section 2.11). The data in a shared mapping must be trivially copyable and must not contain pointers, since the mapping may sit at different addresses in different processes.

**Types and classifications.**

| Kind | Flags | Backed by | Stores are | Typical use |
|---|---|---|---|---|
| Shared file mapping | `MAP_SHARED` | file | visible to all, written to the file | memory-mapped databases, IPC through a file |
| Private file mapping | `MAP_PRIVATE` | file, copy-on-write | private, file unchanged | loading executables and libraries, read-mostly data |
| Shared anonymous | `MAP_SHARED \| MAP_ANONYMOUS` | zero pages | shared with forked children | parent-child shared memory |
| Private anonymous | `MAP_PRIVATE \| MAP_ANONYMOUS` | zero pages | private | large allocations (`malloc` uses it) |

**Formulation.** The number of pages needed and the alignment rule are
$$\text{pages} = \left\lceil \frac{L}{P} \right\rceil, \qquad \text{offset} \equiv 0 \pmod P$$
*Legend:* $L$ requested length in bytes, $P$ the page size (4096). *Meaning:* the kernel maps whole pages, and the file offset of a mapping must start on a page boundary. *Reasoning:* address translation works per page. *Assumptions:* $P$ is a power of two (Program 9 checks $P \,\&\, (P-1) = 0$). *Use:* computing the mapped size and choosing valid offsets (round an offset down to a multiple of $P$ and add the remainder when indexing). *Example:* $L = 10\,000$ gives $\lceil 10\,000/4096 \rceil = 3$ pages $= 12\,288$ bytes; wanting file offset 5000 means mapping from offset 4096 and indexing at $5000 - 4096 = 904$.

**Short example.**

```text
fd = open(file); size = file size
p = mmap(NULL, size, RW, MAP_SHARED, fd, 0)
p[0] = 'H'          // changes the file
munmap(p, size)
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph V["process virtual memory"]
        M["mapped region, pages 0..2"]
    end
    M -->|"page fault on first touch"| PC["page cache (kernel memory)"]
    PC <-->|"read and write-back"| D[("file on disk")]
    M2["second process's mapping"] --> PC
```

*Figure 10. A file mapping. The process's addresses refer to pages of the kernel's page cache, loaded on demand and written back to the file; another process mapping the same file sees the same pages.*

**Practical relevance.** Databases and search indexes (LMDB, parts of PostgreSQL and SQLite), loading of large read-only data sets (model weights, market data), shared-memory communication between processes, and the dynamic loader.

### 2.10 POSIX file operations

**Definition.** The **POSIX file interface** is the set of low-level system calls for files and directories that is standardised across Unix systems: `open`, `close`, `read`, `write`, `lseek`, `pread`, `pwrite`, `fstat`, `ftruncate`, `fsync`, `rename`, `unlink`, `mkdir`, `rmdir`, `opendir`/`readdir`, and relatives. They work on descriptors (Section 2.3) and return `-1` with `errno` on failure.

**Intuition.** The bare tool set underneath `std::fstream`: a file is a numbered handle with a moving finger (the offset); you open, move the finger, read or write some bytes, and close.

**Purpose and significance.** Streams hide details a systems programmer needs to control: exactly which flags are used, whether a write is atomic, when data is forced to disk, how a partial write is handled, how a file is replaced safely. Network servers and databases use the raw interface.

**Detailed explanation.** *`open` flags.* Access mode `O_RDONLY`, `O_WRONLY`, `O_RDWR`; creation and behaviour `O_CREAT` (create with the mode argument, affected by umask), `O_EXCL` (with `O_CREAT`: fail with `EEXIST` if the file exists, atomically, so it is the safe way to create a lock or a temporary file; Program 10 gets `-1` and `EEXIST` on the second attempt), `O_TRUNC` (empty an existing file), `O_APPEND` (every write goes to the current end), `O_CLOEXEC`, `O_NONBLOCK`. *`read` and `write`.* They transfer **at most** the requested count and return the number moved; a `write` to a pipe, socket or full disk can be short, and either call can fail with `EINTR`, so correct code loops (`write_all` in Program 10 advances the pointer by the bytes written until all are sent). `read` returns 0 at end of file. *Position.* `lseek(fd, off, whence)` with `SEEK_SET` (from start), `SEEK_CUR`, `SEEK_END`; seeking past the end is allowed, and a later write creates a **hole**: Program 10 seeks to offset 20 and writes one byte, so the size becomes 21 and the unwritten middle reads as zero bytes (a **sparse file**: holes occupy no disk blocks). `pread` and `pwrite` take an explicit offset and **do not change** the descriptor's offset (after the `pwrite` of `AB` at offset 3 the offset is still 10 and the content reads `012AB56789`), which makes them safe for several threads sharing one descriptor. *Size.* `fstat` gives `st_size`; `ftruncate(fd, n)` sets the size (shrinking discards data, growing adds zeros): 21 becomes 6. *`O_APPEND`.* Each write seeks to the end and writes as one atomic step, so several processes appending to one log file do not overwrite each other; in Program 10 the offset is set to 0 but the two bytes `++` still go to the end (size 6 becomes 8). *Durability.* A successful `write` only means the data is in the kernel's cache; after a power failure it may be lost. `fsync(fd)` waits until the file's data and metadata are on the device (`fdatasync` skips unneeded metadata); a newly created file also needs `fsync` of its **directory** to make the name durable. *Safe replacement.* To update a file so that readers see either the old or the new version, never a half-written one: write a new file next to it, `fsync` it, then `rename` it over the old name; `rename` within one filesystem is **atomic** (Program 10 shows the old name gone and the new present). *Directories.* `opendir`, `readdir`, `closedir` enumerate names in **no guaranteed order** (Program 10 sorts them before printing, and must skip `.` and `..`); `mkdir`, `rmdir` (directory must be empty), `unlink` (remove a name). *`access`.* `access(path, mode)` asks whether the calling user could do something, but between the test and the later `open` the situation may change (a **time-of-check to time-of-use**, TOCTOU, race); the safe method is to attempt the operation and handle the error. *Vectored I/O.* `readv` and `writev` move several buffers in one call; `sendfile` and `splice` move data between descriptors without copying through user space *(supplementary)*.

**Types and classifications.**

| Call | Purpose | Moves the offset | Note |
|---|---|---|---|
| `read`, `write` | transfer at the offset | yes | may be short |
| `pread`, `pwrite` | transfer at an explicit offset | no | thread-safe positioning |
| `lseek` | set the offset | (sets it) | can go past the end |
| `ftruncate` | set the size | no | grows with zeros or cuts |
| `fsync`, `fdatasync` | force data to the device | no | needed for durability |
| `rename` | atomically replace a name | n/a | same filesystem |
| `unlink`, `rmdir` | remove a name / empty directory | n/a | data freed at link count 0 |

| Durability level | Call sequence | Survives |
|---|---|---|
| None | `write` | process crash only (data is in kernel cache) |
| Data | `write`, `fsync(fd)` | power loss for that file's data |
| Data and name | also `fsync(directory fd)` | power loss including a new directory entry |
| Atomic replace | write temp, `fsync`, `rename`, `fsync(dir)` | power loss with all-or-nothing content |

**Formulation.** A robust full write is a loop that maintains the invariant "bytes sent plus bytes left equals the total":
$$\text{sent} + \text{left} = n, \qquad \text{sent}' = \text{sent} + w, \quad \text{left}' = \text{left} - w \quad (w = \text{write}(\dots) > 0)$$
*Legend:* $n$ the total byte count, $w$ the return value of one `write`. *Meaning:* after each successful call the pointer advances by $w$ and the remaining count shrinks by $w$, until $\text{left} = 0$. *Reasoning:* a short write has $0 < w < \text{left}$. *Assumptions:* `EINTR` is retried; other errors end the loop with failure. *Use:* every write to a pipe, socket or file whose size is not tiny. *Example:* $n = 10$: a first `write` returns 4, then 6, and the loop ends after two calls. Separately, a sparse file's size is $\max_i(\text{offset}_i + \text{len}_i)$, here $20 + 1 = 21$.

**Short example.**

```text
fd = open("log", O_WRONLY|O_APPEND|O_CREAT, 0644)
loop: w = write(fd, p, left); if w < 0 and EINTR: retry
      p += w; left -= w
fsync(fd); close(fd)
```

**Visual representation.**

```mermaid
flowchart TD
    A["write new content to tmp file"] --> B["fsync tmp file"]
    B --> C["rename tmp over the real name (atomic)"]
    C --> D["fsync the directory"]
    D --> E["readers see the old or the new file, never a mix"]
```

*Figure 11. The safe-replacement pattern. Because `rename` is atomic, a crash at any point leaves either the complete old file or the complete new file.*

**Practical relevance.** Log writers (`O_APPEND`), configuration updates, databases' write-ahead logs (`fsync` discipline), lock files (`O_EXCL`), temporary files, and any code where an `std::ofstream` hides too much.

### 2.11 RAII wrappers for system resources

**Definition.** **RAII** (Resource Acquisition Is Initialisation) ties the lifetime of a resource to the lifetime of an object: the constructor acquires the resource, the destructor releases it, so the release happens automatically when the object goes out of scope, including during stack unwinding after an exception. A **wrapper** is a small class that applies this to one kind of system resource, such as a file descriptor, a memory mapping, a directory handle or a temporary directory.

**Intuition.** A hotel key card that deactivates itself when you check out, whether you leave by the door, the window or the fire exit: you cannot forget to return it, because returning it is not your job.

**Purpose and significance.** System resources are finite and not reclaimed by the C++ runtime. Every manual `close` is a chance to forget (on an early `return`, on an exception, in a rarely used branch). Wrapper classes remove that class of bug and make ownership visible in the type system.

**Detailed explanation.** *Design of a descriptor wrapper (`Fd`, Program 11).* (1) Hold the raw `int` (with `-1` meaning "empty"). (2) **Constructor** from a raw descriptor takes ownership and, in Program 11, throws if the value is negative, so a failed `open` cannot be wrapped silently. (3) **Destructor** closes if valid. (4) **Copying is deleted**: two owners would close twice (and the second close might close a descriptor number that has meanwhile been reused by someone else). (5) **Move** transfers ownership: the move constructor takes the number and sets the source to `-1` (`std::exchange` does both in one step); move assignment first releases what it holds, then takes over, with a self-assignment guard. (6) `get()` lends the raw value without transferring ownership (for passing to system calls); `release()` gives ownership up (`-1` afterwards); `reset()` closes early and is idempotent. Program 11 measures the number of open descriptors by counting `/proc/self/fd` entries: one inside the scope, none after it; after a move the source is empty and only one descriptor is open; an exception thrown while a wrapper is alive leaks nothing; a second `reset` does nothing (no double close). *The wrapper for a mapping (`Mapping`)* maps in the constructor (throwing on `MAP_FAILED`) and calls `munmap` in the destructor; it is non-copyable; the stores made through it reach the file after the scope ends (Program 11 reads back `K`). *Other resources* follow the same pattern: `DIR*` (`closedir`), `FILE*` (`fclose`), a temporary directory (remove on destruction), a child process (`waitpid` in the destructor), a lock (`std::lock_guard` is the standard example), a socket (another `Fd`). *Standard tools.* `std::unique_ptr<T, Deleter>` with a custom deleter gives an RAII wrapper in a few lines (for `FILE*` and `DIR*`); for descriptors a tiny dedicated class is clearer, since the handle is an `int`, not a pointer. *Rules.* Destructors must not throw (an exception escaping a destructor during unwinding ends the program with `std::terminate`): a failing `close` is at most logged; if the result of `close` matters (for example after writing to a network file system), provide an explicit `close()` member that reports errors before the destructor runs. *Rule of five.* A class that owns a resource declares destructor, copy operations and move operations deliberately (topic 3).

**Types and classifications.**

| Wrapper | Acquire | Release | Copy | Standard equivalent |
|---|---|---|---|---|
| `Fd` | `open`, `socket`, `pipe` | `close` | deleted, movable | none (write it) |
| `Mapping` | `mmap` | `munmap` | deleted | none |
| `FILE*` holder | `fopen` | `fclose` | deleted | `unique_ptr<FILE, decltype(&fclose)>` |
| `DIR*` holder | `opendir` | `closedir` | deleted | `unique_ptr<DIR, decltype(&closedir)>` |
| Lock guard | `lock` | `unlock` | deleted | `std::lock_guard`, `std::unique_lock` |
| Child process handle | `fork` | `waitpid` | deleted | none |

**Formulation.** The correctness condition of an RAII design is an ownership invariant:
$$\text{acquired} - \text{released} = \text{number of live owning objects} \le 1 \text{ per resource}$$
*Legend:* $\text{acquired}$ and $\text{released}$ counts of acquisitions and releases of one resource (for example one descriptor). *Meaning:* at any time each resource has exactly one owner, and it is released exactly once when that owner dies. *Reasoning:* deleted copy prevents two owners; the destructor gives the single release; move keeps the count of owners at one. *Assumptions:* no raw handle is kept alongside the owner after `release()`. *Use:* reviewing wrapper classes and finding leaks and double closes. *Example:* Program 11: scope entry $+1$ descriptor, scope exit back to $+0$; `b = std::move(a)` keeps $+1$ with `a` empty.

**Short example.**

```text
{ Fd f(open(path, O_RDONLY));   // acquired
  if (bad) throw ...;           // f closed during unwinding
  use(f.get());
}                               // f closed here otherwise
```

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> Empty: default constructed
    [*] --> Owning: constructed from a valid fd
    Owning --> Empty: moved from, release(), reset()
    Owning --> [*]: destructor closes
    Empty --> Owning: move-assigned a resource
    Empty --> [*]: destructor does nothing
```

*Figure 12. States of an `Fd` object. It either owns a descriptor or is empty; only the owning state closes anything, and moving transfers the owning state to the target.*

**Practical relevance.** Every serious C++ systems library (Asio, gRPC, database clients) wraps descriptors and handles in RAII types; the same style makes servers free of leaks on error paths.

### 2.12 Process management and IPC: introduction

**Definition.** **Process management** is the set of operations that create, observe and end processes: `fork`, `exec`, `wait`/`waitpid`, `kill`, process groups and sessions. **Interprocess communication (IPC)** is any mechanism that lets separate processes exchange data or synchronise: pipes, named pipes (FIFOs), Unix-domain sockets, network sockets, shared memory, message queues, signals, and files.

**Intuition.** Separate houses need a way to pass messages: a **pipe** is a pneumatic tube in one direction, a **socket pair** a two-way telephone line between two rooms you built together, **shared memory** a window through the shared wall onto one common table, a **signal** a doorbell that carries no message except "someone rang".

**Purpose and significance.** Programs that cooperate (a server and its workers, a shell pipeline, a supervisor and its jobs) need to start each other, exchange data and learn each other's fate. Processes are isolated by design, so the kernel must provide controlled channels.

**Detailed explanation.** *Pipes.* `pipe(fds)` creates a one-way byte stream with a read end `fds[0]` and a write end `fds[1]`, and after `fork` both processes hold both ends; each closes the end it does not use. Reading blocks until data is available; when **all** write ends are closed, `read` returns 0 (end of file); writing after all read ends are closed gives `SIGPIPE` or `EPIPE`. Program 12: the parent writes `ping pong` (9 bytes) and closes its write end; the child reads and returns the length as its exit status (9). A forgotten `close` of a write end (in any process, even an unrelated child that inherited it) means the reader never sees end of file and waits forever; this is the classic pipe hang. The pipe has a finite buffer (64 KiB by default on Linux): a writer blocks when it is full, and two processes that each wait for the other (A writes a lot while B also writes a lot before reading) **deadlock**. Writes of at most `PIPE_BUF` (4096 bytes) are atomic and not interleaved with other writers. *Shell pipelines.* `a | b` is `pipe`, two `fork`s, `dup2` of the write end onto the left command's descriptor 1 and of the read end onto the right command's descriptor 0, then `exec` of each; Program 12 builds the left half by hand (child does `dup2(r[1], 1)` and `exec`s `echo`; the parent reads `pipeline` from the pipe). *Socket pairs.* `socketpair(AF_UNIX, SOCK_STREAM, 0, fds)` gives two connected ends that are **both** readable and writable: Program 12 sends `hello child`, the child upper-cases it and sends it back (`HELLO CHILD`). The same API (`read`, `write`) is used for Unix-domain and TCP sockets (topic 14). *Named pipes and Unix sockets* have a path in the filesystem, so unrelated processes can connect. *Shared memory.* `mmap` of a shared anonymous region (after `fork`, Program 9) or of a named object (`shm_open`) gives the fastest exchange, with no copy; it needs separate synchronisation (atomics in the shared region, semaphores). *Signals* carry no data (Section 2.5). *Process control.* `waitpid(pid, &status, 0)` blocks until that child ends; with `WNOHANG` it returns at once (0 if still running); `waitpid(-1, ...)` waits for any child. A server that starts many children should handle `SIGCHLD` (or loop on `waitpid(-1, ..., WNOHANG)`) to avoid zombies. `kill(pid, SIGTERM)` asks a process to stop; `kill(-pgid, sig)` signals a whole **process group**; a **session** groups process groups under a controlling terminal; a **daemon** detaches from the terminal (new session, working directory `/`, standard streams on `/dev/null`), though modern services are usually run under a supervisor such as `systemd` in the foreground. *Choosing.* Use pipes for a parent and child streaming data; socket pairs or Unix sockets for request/reply; shared memory for large data; files for persistence; network sockets for other machines. In C++ the same topics are wrapped by libraries (Boost.Process, Boost.Interprocess *(supplementary)*), but the concepts are those of the system calls.

**Types and classifications.**

| Mechanism | Direction | Related processes only? | Data | Speed |
|---|---|---|---|---|
| Pipe | one-way | yes (inherited) | byte stream | high, copied through the kernel |
| FIFO (named pipe) | one-way | no (has a path) | byte stream | high |
| `socketpair` / Unix socket | two-way | pair: yes; Unix socket: no | stream or datagrams | high |
| TCP/UDP socket | two-way | no, also other machines | stream or datagrams | network-bound |
| Shared memory | both | yes (fork) or by name | raw memory | highest, no copy |
| Message queue *(supplementary)* | either | by name | discrete messages | medium |
| Signal | one-way | no | none (a number) | fast, not queued |

**Formulation.** A pipe behaves like a bounded queue of capacity $B$ bytes:
$$\text{write}(n) \text{ blocks if } \text{fill} + n > B, \qquad \text{read returns } 0 \iff \text{fill} = 0 \land \text{no write end is open}$$
*Legend:* $B$ the buffer capacity (65 536 by default on Linux), $\text{fill}$ the bytes currently queued, $n$ bytes to write (for $n > \text{PIPE\_BUF}$ the write may be split). *Meaning:* back-pressure slows a fast writer, and end-of-file exists only when every write end is closed. *Reasoning:* the kernel buffers bounded data and counts open ends. *Assumptions:* blocking descriptors. *Use:* predicting deadlocks and hangs. *Example:* a parent writing 100 000 bytes to a child that does not read until it finishes writing blocks after about 64 KiB and both wait forever.

**Short example.**

```text
pipe(p); pid = fork()
child : close(p[1]); read(p[0]) until 0
parent: close(p[0]); write(p[1], data); close(p[1])
        waitpid(pid)
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Parent
        PW["write end p[1]"]
    end
    subgraph Kernel
        B[("pipe buffer, 64 KiB")]
    end
    subgraph Child
        CR["read end p[0]"]
    end
    PW -->|"write: blocks if full"| B
    B -->|"read: blocks if empty, 0 = EOF"| CR
```

*Figure 13. A pipe between parent and child. The kernel buffer decouples the two; each process must close the end it does not use, otherwise end-of-file is never seen.*

**Practical relevance.** Shells, build systems running compilers in parallel and collecting their output, web servers with worker processes (pre-fork model), test harnesses that capture a program's output, and supervisors that restart crashed services.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 User mode, kernel mode and the cost of a system call

The CPU runs user programs in a restricted **user mode** in which privileged instructions and kernel memory are forbidden. A system call executes a special instruction (`syscall` on x86-64) that switches to **kernel mode** at a fixed entry point; the kernel checks the arguments (is the descriptor valid? is the pointer in the caller's memory? is the user allowed?), performs the work, and returns to user mode. The mode switch costs on the order of a hundred nanoseconds or more (it depends on the CPU and on security mitigations), so a program that reads a file one byte at a time spends most of its time entering and leaving the kernel. Two standard remedies: **buffering** in user space (the streams of Section 2.8 collect data and issue few large calls) and **batching** (`writev`, larger `read` sizes). The cost of the kernel's own work (copying, disk access) comes on top; the page cache (Section 2.9) hides most disk latency for repeatedly used data.

### 3.2 What a process holds, and what the kernel holds for it

```mermaid
flowchart TD
    subgraph U["per-process state"]
        AS["address space: text, data, heap, mappings, stack"]
        FT["descriptor table: 0, 1, 2, 3 ..."]
        SG["signal dispositions, mask, pending set"]
        EN["environment and argv"]
        CR["credentials: uid, gid, umask, cwd"]
    end
    subgraph K["shared kernel objects"]
        OFD["open file descriptions: offset and flags"]
        IN["inodes and page cache"]
        PB["pipe and socket buffers"]
    end
    FT --> OFD
    OFD --> IN
    OFD --> PB
    AS -->|"file mappings"| IN
```

*Figure 14. Architecture of the state behind a process. The left block is private to the process (and copied at `fork`); the right block consists of kernel objects that several descriptors, processes and mappings can share.*

Responsibilities: the **address space** holds code and data and is the unit of isolation; the **descriptor table** names kernel objects; **signal state** decides what interrupts do; **credentials** drive permission checks; the **open file descriptions** keep offsets (shared by duplicated descriptors); **inodes** and the **page cache** hold the actual file data; **pipe and socket buffers** decouple communicating processes.

### 3.3 What `fork` copies and what `exec` keeps

| Item | After `fork` (child) | After `exec` |
|---|---|---|
| Address space | copy-on-write copy | replaced by the new program |
| PID | new | unchanged |
| Open descriptors | copies, same open file descriptions (shared offsets) | kept, except those with close-on-exec |
| Signal handlers | inherited | reset to default (ignored stay ignored) |
| Signal mask | inherited | kept |
| Pending signals | cleared in the child | kept |
| Environment | copied | kept (or replaced by `execve`) |
| Working directory, umask, user and group ids | inherited | kept |
| Memory mappings | inherited (shared ones stay shared) | removed |
| Threads | only the calling thread | only one thread survives |
| Locks held by other threads | stay locked, with no owner to release them | irrelevant, memory replaced |

This table explains the standard launch sequence. Between `fork` and `exec` the child, which has a private copy of the descriptor table, can redirect descriptors with `dup2` and close those it must not pass on, and the parent is unaffected.

### 3.4 Patterns of robust systems code

1. **Check every call.** A system call that is not checked will fail one day without a message; wrap the calls (Section 2.6) or use `std::filesystem` overloads with `std::error_code`.
2. **Loop on partial transfers and on `EINTR`** (Sections 2.6 and 2.10).
3. **Own every resource with an object** (Section 2.11); never a bare `close` on the success path only.
4. **Mark descriptors close-on-exec** (`O_CLOEXEC`, `SOCK_CLOEXEC`) at creation, so that they cannot leak into programs started later, including by other threads.
5. **Close unused pipe ends** in every process, especially before waiting for end-of-file.
6. **Avoid check-then-act.** Use `O_EXCL`, `mkstemp` and `rename` (atomic operations) instead of testing with `access` or `exists` and then acting (TOCTOU).
7. **Do almost nothing in signal handlers**: set a `sig_atomic_t` or atomic flag, or write one byte to a pipe that the main loop reads (the self-pipe trick *(supplementary)*).
8. **Use `_exit` in a child that did not `exec`** and flush buffers before `fork`.
9. **Reap children** (`waitpid`) so that no zombies accumulate.
10. **Prefer the higher level where it is enough**: `std::fstream` for ordinary files, `std::filesystem` for paths, `posix_spawn` for launching programs; go to the raw interface when control is needed.

### 3.5 Assumptions and limits of the model

- The programs target Linux on x86-64 with glibc; they are not portable to Windows, and details such as signal numbers, the default pipe size, `/proc` and `MAP_ANONYMOUS` are Linux-specific.
- Only **blocking** I/O and single descriptors are treated here; waiting on many descriptors at once (`poll`, `epoll`) and non-blocking I/O belong to topics 14 and 16.
- Threads are contrasted with processes but synchronisation (mutexes, condition variables, memory model) is the subject of topic 15.
- The sandbox runs as `root`, for which permission checks are bypassed; Section 2.4 describes the rules for an ordinary user, and Program 4 encodes them.
- Security topics (privilege dropping, seccomp, namespaces, capabilities) are outside the scope *(supplementary)*.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Counting processes created by `fork`

**Statement.** (a) If a program executes `fork()` unconditionally $n$ times in sequence, and every process continues, the total number of processes at the end is $2^n$. (b) If only the original parent forks, in a loop of $n$ iterations where the child exits at once, the total number of processes is $n + 1$ (one parent and $n$ children).

**Assumptions.** Every `fork` succeeds; the return value is not used to separate parent and child in case (a).

**Derivation.**

1. Let $N_k$ be the number of processes after $k$ forks in case (a). Each existing process executes the next `fork` once and becomes two processes.
2. So $N_k = 2 N_{k-1}$ with $N_0 = 1$.
3. Solving the recurrence gives $N_n = 2^n$.
4. In case (b), each of the $n$ iterations adds exactly one new process (the child) and the child does not continue the loop, so the count grows by 1 per iteration: $N = 1 + n$.

**Interpretation.** Forgetting to separate parent and child (`if (pid == 0) { ... _exit(0); }`) inside a loop creates exponentially many processes: the well-known "fork bomb" arises from $n$ unbounded.

**Worked check.** $n = 3$ unconditional forks: $2^3 = 8$ processes. A server with a loop that forks 5 workers and exits them properly has $5 + 1 = 6$ processes. Program 1 forks three times in sequence, each child exiting, so at the end only the parent remains after it has waited for all three.

### 4.2 Amdahl's law

**Statement.** If a fraction $f$ of a computation can be perfectly parallelised over $n$ workers and the rest is serial, the speed-up is $S(n) = 1/((1-f) + f/n)$, and $S(n) < 1/(1-f)$ for every $n$.

**Assumptions.** Constant total work; no coordination overhead; the parallel part divides evenly.

**Derivation.**

1. Let the single-worker time be $T_1 = 1$ (normalised). The serial part takes $1 - f$, the parallel part $f$.
2. With $n$ workers the parallel part takes $f/n$, the serial part is unchanged: $T_n = (1 - f) + f/n$.
3. Speed-up is $S(n) = T_1 / T_n = 1/((1-f) + f/n)$.
4. As $n \to \infty$, $f/n \to 0$ and $S \to 1/(1-f)$; since $f/n > 0$ for every finite $n$, $S(n) < 1/(1-f)$.

**Interpretation.** The serial fraction dominates the limit: to double the speed-up ceiling, halve the serial part. Threads and processes are tools to shrink the parallel part only.

**Worked check.** $f = 0.95$, $n = 8$: $S = 1/(0.05 + 0.11875) = 1/0.16875 = 5.93$; the ceiling is $20$. With $f = 0.5$ the ceiling is 2 whatever $n$ is.

### 4.3 Descriptor allocation and leak arithmetic

**Statement.** If a process has a limit of $L$ open descriptors (counting 0, 1, 2) and leaks $r$ descriptors per request, then the first failure with `EMFILE` occurs at request number $\lceil (L - 3)/r \rceil + 1$ (the request that cannot get a descriptor).

**Assumptions.** Only standard descriptors are open initially; each request opens one descriptor, leaks $r$ of its descriptors and needs at least one free slot to start.

**Derivation.**

1. Free slots at the start: $L - 3$.
2. After $k$ requests the number of free slots is $L - 3 - kr$.
3. Request $k + 1$ needs a free slot; it fails when $L - 3 - kr \le 0$, that is $k \ge (L-3)/r$.
4. The smallest such $k$ is $\lceil (L-3)/r \rceil$, and the failing request has number $k + 1$.

**Interpretation.** Leaks are invisible in tests with few requests and fatal in production: the time to failure is proportional to $L/r$. Checking `ls /proc/PID/fd | wc -l` before and after a load test reveals them.

**Worked check.** $L = 1024$, $r = 1$: $k = 1021$, so request 1022 fails. With $r = 2$: $\lceil 1021/2 \rceil = 511$, failure at request 512. Program 11 measures the same quantity directly: the count of entries in `/proc/self/fd` returns to its starting value after each scope.

### 4.4 Mode arithmetic: octal, umask and the permission decision

**Statement.** (a) The permission bits $b_8 \dots b_0$ map to three octal digits with digit value $4r + 2w + x$. (b) The created mode is $m \,\&\, \lnot u$. (c) For a user, exactly one class is consulted: owner if $\text{uid} = \text{owner}$, else group if the user belongs to the file's group, else other.

**Derivation.**

1. (a) Each class has three bits $rwx$ read as a binary number $r \cdot 4 + w \cdot 2 + x \cdot 1$, a value from 0 to 7, which is one octal digit; three classes give three digits. So $rwxr\text{-}x\text{---} = 111\,101\,000_2 = 750_8$.
2. (b) The umask $u$ has a 1 in each bit position that must be cleared. Bitwise, clearing bit $i$ is $m_i \leftarrow m_i \land \lnot u_i$. Applied to all bits: $m \,\&\, \lnot u$.
3. (c) The kernel tests the conditions in order and stops at the first that holds; the others are never looked at. This is why a file with mode $0\,0\,7$ (owner no rights, others all) is **denied** to its owner.
4. Number of distinct permission settings for the nine bits: $2^9 = 512$ (with the three special bits, $2^{12} = 4096$).

**Interpretation.** Permissions are a lookup, not an accumulation: the most specific class wins, even when it is more restrictive than a less specific one.

**Worked check.** $0666 \,\&\, \lnot 022$: $\lnot 022 = \ldots 111\,101\,101_2$ (low nine bits `111 101 101` = $755_8$); $666_8 \,\&\, 755_8 = 110\,110\,110 \,\&\, 111\,101\,101 = 110\,100\,100 = 644_8$. Program 4 printed `644 rw-r--r--`. For mode $750$: owner write allowed (bit 2 of digit 7), group write denied (digit 5 has $w = 0$), group read allowed, other read denied: exactly the four answers of Program 4.

### 4.5 Pages and mapping arithmetic

**Statement.** A mapping of $L$ bytes occupies $\lceil L/P \rceil$ pages; the wasted space in its last page is $P\lceil L/P \rceil - L < P$; to map from file offset $o$ the mapping must start at $o' = \lfloor o/P \rfloor P$ and the data is at index $o - o'$.

**Derivation.**

1. The hardware maps whole pages, so the smallest multiple of $P$ that is at least $L$ is $P\lceil L/P \rceil$.
2. The waste is that value minus $L$; since $\lceil L/P \rceil < L/P + 1$, waste $< P$.
3. Offsets must be multiples of $P$, so round $o$ down to $o'$; the requested data begins $o - o' < P$ bytes into the mapping; the mapping length must be increased by that amount: $L' = L + (o - o')$.

**Interpretation.** Small mappings waste up to one page each; thousands of tiny mappings are inefficient compared with one large mapping or ordinary allocation.

**Worked check.** $P = 4096$, $L = 10\,000$: 3 pages, 12 288 bytes, waste 2288. Mapping 1000 bytes from offset 5000: $o' = 4096$, index 904, $L' = 1904$, 1 page. Program 9 maps one page for an 11-byte text: the waste is 4085 bytes, all zeros.

### 4.6 Correctness of the write loop and the size of a sparse file

**Statement.** The loop `while (left > 0) { w = write(fd, p, left); p += w; left -= w; }` terminates after sending exactly $n$ bytes provided each call returns $w \ge 1$ or fails; the size of a file after writes of lengths $\ell_i$ at offsets $o_i$ is $\max(\text{initial size}, \max_i (o_i + \ell_i))$.

**Derivation.**

1. Invariant: $\text{sent} + \text{left} = n$ holds initially ($0 + n$) and is preserved by each step ($w$ is added to one and subtracted from the other).
2. Each successful call has $1 \le w \le \text{left}$ (a write never reports more than requested), so $\text{left}$ strictly decreases and stays non-negative.
3. A strictly decreasing sequence of non-negative integers terminates, with $\text{left} = 0$ and therefore $\text{sent} = n$.
4. For the size: a write places its bytes in $[o_i, o_i + \ell_i)$; the file must reach at least the end of every such range, and the size changes only when a write extends it.

**Interpretation.** The loop is correct because of the invariant, not because of luck with large buffers; a `write` returning 0 for a nonzero request should not occur on a regular file, and a loop should treat it as an error to avoid an infinite loop.

**Worked check.** $n = 10$, calls return 4 and 6: sent 4, 10. Program 10: write 10 bytes at offset 0, one byte at offset 20: size $\max(10, 21) = 21$; `ftruncate(6)` sets it to exactly 6; an append of 2 bytes at the end gives $6 + 2 = 8$.

### 4.7 Pipe capacity and the deadlock condition

**Statement.** Two processes connected by two pipes deadlock if each writes more than $B$ bytes before it reads anything; a single writer blocks when $\text{fill} + n > B$ and is released by reads.

**Derivation.**

1. Suppose process $P$ writes $w_P$ bytes to pipe 1 (read by $Q$) and $Q$ writes $w_Q$ bytes to pipe 2 (read by $P$), each before starting to read.
2. If $w_P > B$, then $P$ blocks inside its write after $B$ bytes have been queued, until $Q$ reads from pipe 1. Likewise $Q$ blocks if $w_Q > B$ until $P$ reads pipe 2.
3. Neither can read while blocked in a write, so each waits for the other: a cycle of waiting, which is a deadlock.
4. If $w_P \le B$ or $w_Q \le B$, at least one writer finishes, proceeds to read, and frees the other.

**Interpretation.** Communication loops need either a bounded message size below the buffer, a reader that runs concurrently (a thread, or `poll`), or non-blocking I/O.

**Worked check.** $B = 65\,536$: both sides writing 100 000 bytes first deadlock; both writing 1000 bytes do not. A send of 5000 bytes in one `write` (above `PIPE_BUF` 4096) is not guaranteed to arrive as one uninterrupted block if two writers share the pipe.

### 4.8 Signal coalescing

**Statement.** If $k \ge 1$ instances of the same standard signal arrive while it is blocked, it is delivered exactly once on unblocking, so the number of handler runs is $\min(k, 1) = 1$; if instances arrive at arbitrary times without blocking, the number of runs $d$ satisfies $1 \le d \le k$.

**Derivation.**

1. The kernel keeps, per thread or process, a set of pending standard signals (one bit per signal number).
2. Arrival of a signal sets its bit; setting an already set bit changes nothing.
3. On unblocking, the kernel clears the bit and runs the handler once.
4. When signals arrive while the handler is running (and the signal is blocked during its own handler by default) or before the handler has run, several arrivals merge; when each arrives after the previous handler returned, each is delivered.

**Interpretation.** A handler cannot count events; the information "how many" must travel by another route (a counter, a queue, a pipe).

**Worked check.** Program 5: two `SIGUSR1` sent while blocked, handler runs once ($\min(2,1) = 1$).


---

## 5. Executable Models (C++)

Each program is self-contained (one file, standard library and POSIX headers only) and was compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` and run on Linux. Output lines contain no process ids, times or addresses, so they are identical on every run. Error checks are abbreviated in several programs to keep them short; production code must check every call (Section 3.4).

### 5.1 Process model: fork, wait, exit status and exec

**Pseudocode.**

```text
pid = fork()
if pid == 0: counter += 1; _exit(7 if getppid()==parent else 1)
waitpid(pid, status)
print WIFEXITED, WEXITSTATUS, parent's counter (still 100)
child 2: raise(SIGKILL); parent prints WIFSIGNALED, WTERMSIG
child 3: exec /bin/echo; parent prints its exit status
```

```cpp
#include <sys/wait.h>
#include <unistd.h>

#include <cstdlib>
#include <iostream>

int counter = 100;  // lives in the data segment

int main() {
    std::cout << std::unitbuf;  // flush each line: no duplicates
    pid_t parent = getpid();
    pid_t child = fork();
    if (child < 0) {
        std::perror("fork");
        return 1;
    }
    if (child == 0) {  // runs only in the child
        counter += 1;  // changes the child's private copy
        bool ok = getppid() == parent;
        _exit(ok ? 7 : 1);  // exit status 7 means "parent ok"
    }
    int status = 0;
    pid_t done = waitpid(child, &status, 0);
    std::cout << "waited for the child: " << (done == child)
              << '\n';
    std::cout << "exited normally: " << WIFEXITED(status) << '\n';
    std::cout << "exit status: " << WEXITSTATUS(status) << '\n';
    std::cout << "parent counter unchanged: " << counter << '\n';

    // a child killed by a signal has no exit status
    pid_t k = fork();
    if (k == 0) {
        raise(SIGKILL);
        _exit(0);
    }
    waitpid(k, &status, 0);
    std::cout << "signalled: " << WIFSIGNALED(status)
              << ", signal " << WTERMSIG(status) << '\n';

    // replace the program image with exec
    pid_t e = fork();
    if (e == 0) {
        execl("/bin/echo", "echo", "hello from exec", nullptr);
        _exit(127);  // reached only if exec failed
    }
    waitpid(e, &status, 0);
    std::cout << "echo exit status: " << WEXITSTATUS(status)
              << '\n';
}
```

*Output:*

```text
waited for the child: 1
exited normally: 1
exit status: 7
parent counter unchanged: 100
signalled: 1, signal 9
hello from exec
echo exit status: 0
```

**Reading the output.** The child's exit code 7 is decoded by `WEXITSTATUS`. The parent's counter is still 100 although the child incremented its copy, which shows the private address spaces. The self-killed child has no exit code: `WIFSIGNALED` is true and the signal is 9. The line `hello from exec` is printed by `/bin/echo`, which replaced the third child's program; `std::unitbuf` makes each line appear immediately so that the order is the order of events.

**Complexity and edge cases.** `fork` is $O(\text{page table size})$ thanks to copy-on-write, not $O(\text{memory})$. Edge cases: `fork` can fail (`EAGAIN` at the process limit, `ENOMEM`), so the result must be checked; `exec` returns only on failure, so `_exit(127)` must follow it; buffered output not flushed before `fork` would be printed twice.

### 5.2 Threads and processes side by side

**Pseudocode.**

```text
start 4 threads: total += 10*i (atomic); thread 1 sets shared = 42
join all; print shared (42, visible) and total (100)
shared = 1; fork: child sets shared = 99 and exits
parent waits; prints shared (1, child's write invisible)
two threads call getpid(); all equal the process id
```

```cpp
#include <sys/wait.h>
#include <unistd.h>

#include <atomic>
#include <iostream>
#include <thread>
#include <vector>

int shared = 0;             // plain int: changed by threads
std::atomic<int> total{0};  // safe to update concurrently

int main() {
    // threads share the address space of their process
    std::vector<std::thread> ts;
    for (int i = 1; i <= 4; ++i)
        ts.emplace_back([i] {
            total += i * 10;          // atomic update
            if (i == 1) shared = 42;  // only one writer
        });
    for (auto& t : ts) t.join();
    std::cout << "threads: shared = " << shared
              << ", total = " << total << '\n';

    // a forked child has its own copy of the address space
    shared = 1;
    pid_t c = fork();
    if (c == 0) {
        shared = 99;  // visible only inside the child
        _exit(shared == 99 ? 0 : 1);
    }
    int st = 0;
    waitpid(c, &st, 0);
    std::cout << "child saw its own write: " << WEXITSTATUS(st)
              << " (0 = yes)\n";
    std::cout << "process: shared = " << shared << '\n';

    // thread ids are distinct and the process id is the same
    pid_t p1 = 0, p2 = 0;
    std::thread a([&] { p1 = getpid(); });
    std::thread b([&] { p2 = getpid(); });
    a.join();
    b.join();
    std::cout << "same pid in all threads: "
              << (p1 == p2 && p1 == getpid()) << '\n';
    std::cout << "hardware threads >= 1: "
              << (std::thread::hardware_concurrency() >= 1)
              << '\n';
}
```

*Output:*

```text
threads: shared = 42, total = 100
child saw its own write: 0 (0 = yes)
process: shared = 1
same pid in all threads: 1
hardware threads >= 1: 1
```

**Reading the output.** Thread writes are visible to the main thread (shared memory) and the atomic sum is 100 whatever the interleaving. The child's write is invisible to the parent (copy-on-write). All threads report the same process id.

**Complexity and edge cases.** Creating a thread is cheaper than a process; the atomic add is $O(1)$. Edge cases: the plain `shared` is written by only one thread, so there is no data race (two writers would be undefined behaviour); `std::thread` must be joined or detached before its destructor runs, otherwise `std::terminate` is called; on older toolchains linking needs `-pthread`.

### 5.3 File descriptors: numbering, `dup`, `dup2` and redirection

**Pseudocode.**

```text
a = mkstemp(path)            -> 3 (lowest free)
b = dup(a)                   -> 4 (shares the offset)
write(a, "abc"); lseek(b, 0, SEEK_CUR) -> 3
close(a); c = open(path)     -> 3 again, offset 0
saved = dup(1); dup2(file, 1); write(1, msg); dup2(saved, 1)
read the file back; set FD_CLOEXEC on c
```

```cpp
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>

int main() {
    char path[] = "/tmp/fdtestXXXXXX";
    int a = mkstemp(path);  // lowest free descriptor
    std::cout << "stdin/out/err are 0,1,2; first new fd: " << a
              << '\n';
    int b = dup(a);  // lowest free again
    std::cout << "dup gives the next number: " << b << '\n';
    write(a, "abc", 3);
    off_t pos = lseek(b, 0, SEEK_CUR);
    std::cout << "offset seen through the copy: " << pos << '\n';
    close(a);
    int c = open(path, O_RDONLY);  // reuses the freed number
    std::cout << "closed number reused: " << (c == a) << '\n';
    off_t p2 = lseek(c, 0, SEEK_CUR);
    std::cout << "a new open has its own offset: " << p2 << '\n';

    // redirect standard output into the file with dup2
    fflush(stdout);
    std::cout.flush();
    int saved = dup(1);
    int f = open(path, O_WRONLY | O_TRUNC);
    dup2(f, 1);
    close(f);
    const char msg[] = "this went to the file\n";
    write(1, msg, sizeof msg - 1);
    dup2(saved, 1);  // restore
    close(saved);

    char buf[64] = {};
    lseek(c, 0, SEEK_SET);
    ssize_t n = read(c, buf, sizeof buf - 1);
    std::cout << "file holds " << n << " bytes: " << buf;

    // close-on-exec flag
    int fl = fcntl(c, F_GETFD);
    fcntl(c, F_SETFD, fl | FD_CLOEXEC);
    std::cout << "cloexec set: "
              << ((fcntl(c, F_GETFD) & FD_CLOEXEC) != 0) << '\n';
    close(b);
    close(c);
    unlink(path);
}
```

*Output:*

```text
stdin/out/err are 0,1,2; first new fd: 3
dup gives the next number: 4
offset seen through the copy: 3
closed number reused: 1
a new open has its own offset: 0
file holds 22 bytes: this went to the file
cloexec set: 1
```

**Reading the output.** The numbers 3 and 4 show the lowest-free rule; 3 is reused after `close`. The offset 3 seen through the duplicate proves that duplicated descriptors share one open file description, while the new `open` starts at 0. After `dup2`, a `write` to descriptor 1 lands in the file (22 bytes), and restoring the saved copy returns output to the terminal (or pipe) so that the following lines are printed.

**Complexity and edge cases.** Each call is $O(1)$ in the size of the table. Edge cases: `mkstemp` creates the file with mode 0600; the cout buffer must be flushed before redirecting (done with `std::cout.flush()`), or text written earlier might end up in the wrong place; without restoring, later output would be lost; descriptor numbers are not guaranteed to be 3 and 4 if the program is started with extra open descriptors (for example from a launcher), so the program never relies on specific values in real code.

### 5.4 Filesystem metadata and permission logic

**Pseudocode.**

```text
umask(022); create file with mode 0666 -> expect 0644
chmod 0750; print rwx string
allowed(mode, file uid/gid, user uid/gid, want) for 4 cases
link() and symlink(); compare st_ino and st_nlink
unlink original name: nlink falls to 1, symlink dangles
```

```cpp
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>

// "rwxr-xr--" from the nine permission bits of a mode
std::string rwx(mode_t m) {
    std::string s;
    const char* sym = "rwx";
    for (int i = 0; i < 9; ++i)
        s += (m & (0400 >> i)) ? sym[i % 3] : '-';
    return s;
}

// the classic owner/group/other decision, for an ordinary user
bool allowed(mode_t m, uid_t fu, gid_t fg, uid_t u, gid_t g,
             int want) {  // want: 4 read, 2 write, 1 execute
    int bits = (u == fu)   ? (m >> 6) & 7
               : (g == fg) ? (m >> 3) & 7
                           : m & 7;
    return (bits & want) == want;
}

int main() {
    char dir[] = "/tmp/permXXXXXX";
    mkdtemp(dir);
    std::string f = std::string(dir) + "/data.txt";
    umask(022);
    int fd = open(f.c_str(), O_CREAT | O_WRONLY, 0666);
    close(fd);
    struct stat st;
    stat(f.c_str(), &st);
    std::cout << "created with 0666, umask 022 -> " << std::oct
              << (st.st_mode & 0777) << ' ' << rwx(st.st_mode)
              << '\n';
    chmod(f.c_str(), 0750);
    stat(f.c_str(), &st);
    std::cout << "after chmod 750 -> " << rwx(st.st_mode) << '\n';

    std::cout << std::dec;
    mode_t m = st.st_mode;
    std::cout << "owner write: " << allowed(m, 1, 1, 1, 9, 2)
              << '\n';
    std::cout << "group write: " << allowed(m, 1, 1, 2, 1, 2)
              << '\n';
    std::cout << "group read:  " << allowed(m, 1, 1, 2, 1, 4)
              << '\n';
    std::cout << "other read:  " << allowed(m, 1, 1, 2, 2, 4)
              << '\n';

    std::string hard = std::string(dir) + "/hard";
    std::string sym = std::string(dir) + "/sym";
    link(f.c_str(), hard.c_str());
    symlink(f.c_str(), sym.c_str());
    struct stat a, b, l;
    stat(f.c_str(), &a);
    stat(hard.c_str(), &b);
    lstat(sym.c_str(), &l);
    std::cout << "link count after hard link: " << a.st_nlink
              << '\n';
    std::cout << "hard link shares the inode: "
              << (a.st_ino == b.st_ino) << '\n';
    std::cout << "symlink is its own file: " << S_ISLNK(l.st_mode)
              << ", same inode: " << (a.st_ino == l.st_ino)
              << '\n';
    unlink(f.c_str());
    stat(hard.c_str(), &b);
    std::cout << "after unlink of the name: nlink " << b.st_nlink
              << ", dangling symlink opens: "
              << (open(sym.c_str(), O_RDONLY) >= 0) << '\n';
    unlink(hard.c_str());
    unlink(sym.c_str());
    rmdir(dir);
}
```

*Output:*

```text
created with 0666, umask 022 -> 644 rw-r--r--
after chmod 750 -> rwxr-x---
owner write: 1
group write: 0
group read:  1
other read:  0
link count after hard link: 2
hard link shares the inode: 1
symlink is its own file: 1, same inode: 0
after unlink of the name: nlink 1, dangling symlink opens: 0
```

**Reading the output.** `0666` with umask `022` gives `0644`; `chmod 750` gives `rwxr-x---`. The four decisions follow Figure 5: the owner may write, a group member may read but not write, others may not read. The hard link has the same inode and raises the link count to 2; the symlink is its own file (type `l`, different inode); after the original name is unlinked the data remains reachable through the hard link (count 1) and the symlink dangles.

**Complexity and edge cases.** Each call is a system call on one inode, cost dominated by path lookup. Edge cases: running as `root` bypasses permission bits, so the decision is computed by `allowed()`, not by calling `access`; `stat` follows symlinks while `lstat` does not; `rmdir` fails on a non-empty directory; the temporary directory is removed at the end to leave no residue.

### 5.5 Signals and the environment

**Pseudocode.**

```text
sigaction(SIGUSR1, SIGUSR2 -> handler: ++hits, last = sig)
raise(SIGUSR1)                  -> hits 1
block SIGUSR2; kill(self)       -> pending, hits unchanged
unblock                         -> hits 2
block SIGUSR1; send twice; unblock -> handler runs once
setenv / getenv / overwrite flag / missing variable
fork + exec a shell that prints $APP_MODE
```

```cpp
#include <signal.h>
#include <sys/wait.h>
#include <unistd.h>

#include <csignal>
#include <cstdlib>
#include <iostream>

volatile sig_atomic_t hits = 0;
volatile sig_atomic_t last = 0;

void on_signal(int sig) {  // only async-signal-safe work here
    hits = hits + 1;
    last = sig;
}

int main() {
    std::cout << std::unitbuf;  // keep parent and child in order
    struct sigaction sa = {};
    sa.sa_handler = on_signal;
    sigemptyset(&sa.sa_mask);
    sigaction(SIGUSR1, &sa, nullptr);
    sigaction(SIGUSR2, &sa, nullptr);

    raise(SIGUSR1);  // delivered before raise returns
    std::cout << "after raise: hits " << hits << ", last "
              << (last == SIGUSR1 ? "SIGUSR1" : "?") << '\n';

    // block a signal: it stays pending until unblocked
    sigset_t block, old, pend;
    sigemptyset(&block);
    sigaddset(&block, SIGUSR2);
    sigprocmask(SIG_BLOCK, &block, &old);
    kill(getpid(), SIGUSR2);
    sigpending(&pend);
    std::cout << "blocked: pending "
              << sigismember(&pend, SIGUSR2) << ", hits " << hits
              << '\n';
    sigprocmask(SIG_SETMASK, &old, nullptr);  // delivery happens
    std::cout << "unblocked: hits " << hits << ", last "
              << (last == SIGUSR2 ? "SIGUSR2" : "?") << '\n';

    // signals are not queued: two blocked SIGUSR1 become one
    sigemptyset(&block);
    sigaddset(&block, SIGUSR1);
    sigprocmask(SIG_BLOCK, &block, &old);
    int before = hits;
    kill(getpid(), SIGUSR1);
    kill(getpid(), SIGUSR1);
    sigprocmask(SIG_SETMASK, &old, nullptr);
    std::cout << "two sent while blocked, handler ran "
              << hits - before << " time\n";

    // environment variables
    setenv("APP_MODE", "test", 1);
    const char* m = getenv("APP_MODE");
    std::cout << "APP_MODE=" << (m ? m : "(unset)") << '\n';
    setenv("APP_MODE", "prod", 0);  // 0: do not overwrite
    std::cout << "no overwrite: " << getenv("APP_MODE") << '\n';
    unsetenv("NO_SUCH_VARIABLE_XYZ");
    std::cout << "missing variable is null: "
              << (getenv("NO_SUCH_VARIABLE_XYZ") == nullptr)
              << '\n';

    // a child inherits the environment
    pid_t c = fork();
    if (c == 0) {
        execlp("sh", "sh", "-c", "echo child sees $APP_MODE",
               nullptr);
        _exit(127);
    }
    int st;
    waitpid(c, &st, 0);
}
```

*Output:*

```text
after raise: hits 1, last SIGUSR1
blocked: pending 1, hits 1
unblocked: hits 2, last SIGUSR2
two sent while blocked, handler ran 1 time
APP_MODE=test
no overwrite: test
missing variable is null: 1
child sees test
```

**Reading the output.** `raise` runs the handler before returning (hits 1). The blocked `SIGUSR2` is reported pending and counted only after unblocking. Two `SIGUSR1` merge into one delivery. `setenv(..., 0)` keeps `test`; a missing variable gives a null pointer; the child shell prints `child sees test`, proving inheritance.

**Complexity and edge cases.** Constant time per call. Edge cases: the handler uses only `volatile sig_atomic_t` variables; `hits = hits + 1` is used instead of `++` because `++` on a volatile is deprecated in C++20; if the signal arrived in another thread the handler would run there; `getenv` results must not be used without a null check, and the returned pointer can be invalidated by a later `setenv`.

### 5.6 System calls, errno and EINTR

**Pseudocode.**

```text
fd = open(missing); e = errno; print strerror(e)
read(-1): errno EBADF
errno = EPERM; successful call leaves it (meaningless)
throw system_error(errno, generic_category(), "mkdir"); catch
alarm(1); read on empty pipe -> -1 / EINTR
write a byte; read_retry loops while EINTR
```

```cpp
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <sys/stat.h>
#include <unistd.h>

#include <cstring>
#include <iostream>
#include <string>
#include <system_error>

// Turn a failed call into an exception that keeps errno.
[[noreturn]] void fail(const char* what) {
    throw std::system_error(errno, std::generic_category(), what);
}

volatile sig_atomic_t ticks = 0;
void on_alarm(int) {
    ticks = ticks + 1;
}

// read() may be interrupted by a signal: retry on EINTR
ssize_t read_retry(int fd, void* buf, size_t n) {
    for (;;) {
        ssize_t r = read(fd, buf, n);
        if (r >= 0 || errno != EINTR) return r;
    }
}

int main() {
    int fd = open("/nonexistent/file.txt", O_RDONLY);
    int e = errno;  // copy at once: later calls overwrite it
    std::cout << "open returned " << fd << ", errno "
              << (e == ENOENT ? "ENOENT" : "?") << ": "
              << std::strerror(e) << '\n';

    char c;
    ssize_t r = read(-1, &c, 1);
    std::cout << "read(-1): " << r << ", "
              << (errno == EBADF ? "EBADF" : "?") << '\n';

    errno = EPERM;  // a leftover value from "earlier"
    int ok = close(open("/dev/null", O_RDONLY));
    std::cout << "success: ret " << ok << ", errno still "
              << (errno == EPERM ? "EPERM" : "changed")
              << " (meaningless unless a call failed)\n";

    try {
        if (mkdir("/proc/forbidden", 0755) < 0) fail("mkdir");
    } catch (const std::system_error& ex) {
        std::cout << "caught: " << ex.what() << '\n';
        std::cout << "code value is ENOENT: "
                  << (ex.code().value() == ENOENT) << '\n';
    }

    // EINTR: a timer signal interrupts a blocking read on a pipe
    struct sigaction sa = {};
    sa.sa_handler = on_alarm;  // no SA_RESTART
    sigemptyset(&sa.sa_mask);
    sigaction(SIGALRM, &sa, nullptr);
    int p[2];
    pipe(p);
    alarm(1);
    ssize_t n = read(p[0], &c, 1);
    std::cout << "blocked read interrupted: " << n << ", "
              << (errno == EINTR ? "EINTR" : "?") << '\n';
    write(p[1], "x", 1);
    n = read_retry(p[0], &c, 1);
    std::cout << "retry loop read " << n << " byte\n";
}
```

*Output:*

```text
open returned -1, errno ENOENT: No such file or directory
read(-1): -1, EBADF
success: ret 0, errno still EPERM (meaningless unless a call failed)
caught: mkdir: No such file or directory
code value is ENOENT: 1
blocked read interrupted: -1, EINTR
retry loop read 1 byte
```

**Reading the output.** Missing file gives `ENOENT` with the text "No such file or directory"; a bad descriptor gives `EBADF`. The exception carries the prefix `mkdir:` and the same text, and its code compares equal to `ENOENT`. The one-second alarm interrupts the blocking `read`, which returns -1 with `EINTR` (the handler was installed without `SA_RESTART`); the retry loop then reads the byte written afterwards.

**Complexity and edge cases.** The program waits one second for the alarm. Edge cases: `errno` is copied at once; `strerror` is not thread-safe (use `strerror_r` or `std::system_error` in threaded code); the text of messages is locale- and libc-dependent, so tests should compare the code, not the text; `close` must not be retried after `EINTR`.

### 5.7 Essential tools driven from C++

**Pseudocode.**

```text
run(cmd): f = popen(cmd, "r"); collect output; status = pclose(f)
run: printf input | sort
run: ... | cut | sort | uniq -c
run: ... | grep -c, awk sum, wc -l, tr | head
run: a failing grep (nonzero status reported)
run: create a 5-byte file, stat -c %s
```

```cpp
#include <cstdio>
#include <iostream>
#include <string>

// Run a shell pipeline and return what it prints.
std::string run(const std::string& cmd) {
    std::string out;
    FILE* f = popen(cmd.c_str(), "r");
    if (!f) return "(popen failed)\n";
    char buf[256];
    while (std::fgets(buf, sizeof buf, f)) out += buf;
    int status = pclose(f);
    if (status != 0) out += "(exit status nonzero)\n";
    return out;
}

int main() {
    const std::string data =
        "printf 'b 2\\na 1\\nb 3\\nc 9\\na 4\\n'";
    const std::string C = "LC_ALL=C ";

    std::cout << "$ sort:\n" << run(data + " | " + C + "sort");
    std::cout << "$ cut -d' ' -f1 | sort | uniq -c:\n"
              << run(data + " | cut -d' ' -f1 | " + C +
                     "sort | uniq -c");
    std::cout << "$ grep -c '^a':\n"
              << run(data + " | grep -c '^a'");
    std::cout << "$ awk sum of column 2:\n"
              << run(data + " | awk '{s += $2} END {print s}'");
    std::cout << "$ wc -l:\n" << run(data + " | wc -l");
    std::cout << "$ tr a-z A-Z | head -2:\n"
              << run(data + " | tr a-z A-Z | head -2");
    std::cout << "$ exit status of a failing grep:\n"
              << run(data + " | grep zzz");
    std::cout << "$ stat size of a 5-byte file:\n"
              << run("printf hello > /tmp/five.txt; "
                     "stat -c %s /tmp/five.txt; "
                     "rm /tmp/five.txt");
}
```

*Output:*

```text
$ sort:
a 1
a 4
b 2
b 3
c 9
$ cut -d' ' -f1 | sort | uniq -c:
      2 a
      2 b
      1 c
$ grep -c '^a':
2
$ awk sum of column 2:
19
$ wc -l:
5
$ tr a-z A-Z | head -2:
B 2
A 1
$ exit status of a failing grep:
(exit status nonzero)
$ stat size of a 5-byte file:
5
```

**Reading the output.** The sorted lines, the counts (a: 2, b: 2, c: 1), the number of lines starting with `a` (2), the column sum 19, five lines, the upper-cased first two lines, and the file size 5 are exactly what Section 2.7 predicts. The failing `grep` produces no output and a nonzero status, which `pclose` reports.

**Complexity and edge cases.** `popen` starts a shell (`/bin/sh -c`), so each call costs a `fork` and `exec`. Edge cases: a command string built from user input is a **shell-injection** risk (use `posix_spawn` with an argument array instead); `LC_ALL=C` fixes the sort order; the program assumes standard tools are installed; `pclose` returns the wait status, not the bare exit code.

### 5.8 Binary records, offsets and stream state

**Pseudocode.**

```text
write header {"REC1", n} then n packed 16-byte records
print file_size == 8 + 3*16
read header, check the magic
seekg(8 + 2*16); read record 2
read at the end: failbit and eofbit; clear; seek back
print the first bytes of id 1 (byte order)
text encoding of the same numbers: compare sizes
open a missing file: stream is false
```

```cpp
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>

namespace fs = std::filesystem;

// fixed-size record: explicit widths, no padding
#pragma pack(push, 1)
struct Record {
    std::uint32_t id;
    std::int32_t qty;
    std::int64_t price;
};
#pragma pack(pop)
static_assert(sizeof(Record) == 16);

struct Header {
    char magic[4];  // "REC1"
    std::uint32_t count;
};

int main() {
    fs::path p = fs::temp_directory_path() / "records.bin";
    std::vector<Record> rs = {
        {1, 10, 9995}, {2, -5, 10005}, {3, 40, 10010}};
    {
        std::ofstream out(p, std::ios::binary);
        Header h{{'R', 'E', 'C', '1'}, (std::uint32_t)rs.size()};
        out.write(reinterpret_cast<const char*>(&h), sizeof h);
        out.write(reinterpret_cast<const char*>(rs.data()),
                  rs.size() * sizeof(Record));
    }
    std::cout << "file size: " << fs::file_size(p) << " bytes ("
              << sizeof(Header) << " + " << rs.size() << " * "
              << sizeof(Record) << ")\n";

    std::ifstream in(p, std::ios::binary);
    Header h;
    in.read(reinterpret_cast<char*>(&h), sizeof h);
    bool ok = in && std::memcmp(h.magic, "REC1", 4) == 0;
    std::cout << "magic ok: " << ok << ", count " << h.count
              << '\n';

    // random access: jump straight to record 2 (0-based)
    in.seekg(sizeof(Header) + 2 * sizeof(Record));
    Record r;
    in.read(reinterpret_cast<char*>(&r), sizeof r);
    std::cout << "record 2: id " << r.id << " qty " << r.qty
              << " price " << r.price << '\n';

    // reading past the end sets failbit
    in.seekg(0, std::ios::end);
    in.read(reinterpret_cast<char*>(&r), sizeof r);
    std::cout << "read at end failed: " << !in << ", eof "
              << in.eof() << '\n';

    // byte order: print the first bytes of the id field
    in.clear();
    in.seekg(sizeof(Header));
    unsigned char b[4];
    in.read(reinterpret_cast<char*>(b), 4);
    std::cout << "id 1 stored as bytes: " << +b[0] << ' ' << +b[1]
              << ' ' << +b[2] << ' ' << +b[3]
              << " (little endian)\n";

    // text mode: the same numbers as text take more bytes
    std::string text;
    for (auto& x : rs)
        text += std::to_string(x.id) + " " +
                std::to_string(x.qty) + " " +
                std::to_string(x.price) + "\n";
    std::cout << "as text: " << text.size() << " bytes\n";

    std::ifstream missing("/no/such/file", std::ios::binary);
    std::cout << "missing file opens: " << bool(missing) << '\n';
    fs::remove(p);
}
```

*Output:*

```text
file size: 56 bytes (8 + 3 * 16)
magic ok: 1, count 3
record 2: id 3 qty 40 price 10010
read at end failed: 1, eof 1
id 1 stored as bytes: 1 0 0 0 (little endian)
as text: 32 bytes
missing file opens: 0
```

**Reading the output.** The file is 56 bytes, as $H + nR$ predicts. The magic and count read back correctly; the seek reaches record 2 directly. A read past the end sets both `failbit` and `eofbit`. The bytes `1 0 0 0` show little-endian storage; the text form of the same numbers takes 32 bytes here. Opening a missing file gives a stream that tests false.

**Complexity and edge cases.** Writing and reading are $O(\text{bytes})$; random access is $O(1)$ per record. Edge cases: dumping a struct with `write` is valid only for trivially copyable types with a fixed layout (the fixed-width members, `#pragma pack(1)` and `static_assert` pin it); the file is not portable to a big-endian machine without conversion; the stream must be cleared before reuse after an error.

### 5.9 mmap: shared, private and anonymous mappings

**Pseudocode.**

```text
fd = mkstemp; ftruncate(fd, pagesize); write "hello, file"
m = mmap(RW, MAP_SHARED, fd)
print text read through m; memcpy "HELLO"; msync
pread shows HELLO; fstat size == mapping length
cnt = mmap(anonymous shared); fork; child sets 123; parent reads
pv = mmap(MAP_PRIVATE); pv[0] = 'J'; the file is unchanged
munmap everything
```

```cpp
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>

int main() {
    std::cout << std::unitbuf;
    long page = sysconf(_SC_PAGESIZE);
    std::cout << "page size is a power of two: "
              << ((page & (page - 1)) == 0) << '\n';

    char path[] = "/tmp/mmapXXXXXX";
    int fd = mkstemp(path);
    ftruncate(fd, page);  // one page of zero bytes
    write(fd, "hello, file", 11);

    // map the file and change it through memory
    char* m = static_cast<char*>(mmap(nullptr, page,
                                      PROT_READ | PROT_WRITE,
                                      MAP_SHARED, fd, 0));
    if (m == MAP_FAILED) return 1;
    std::cout << "read through the map: " << std::string(m, 11)
              << '\n';
    std::memcpy(m, "HELLO", 5);  // no write() call
    msync(m, page, MS_SYNC);

    char buf[12] = {};
    pread(fd, buf, 11, 0);
    std::cout << "read() sees the store: " << buf << '\n';
    std::cout << "bytes after text are zero: " << (m[11] == 0)
              << '\n';

    // file size and mapping size are different things
    struct stat st;
    fstat(fd, &st);
    std::cout << "file size " << st.st_size << ", map length "
              << page << '\n';

    // anonymous shared memory between parent and child
    int* cnt = static_cast<int*>(
        mmap(nullptr, sizeof(int), PROT_READ | PROT_WRITE,
             MAP_SHARED | MAP_ANONYMOUS, -1, 0));
    *cnt = 0;
    pid_t c = fork();
    if (c == 0) {
        *cnt = 123;  // visible to the parent
        _exit(0);
    }
    waitpid(c, nullptr, 0);
    std::cout << "child wrote through shared map: " << *cnt
              << '\n';

    // MAP_PRIVATE: a copy-on-write view, the file is untouched
    char* pv = static_cast<char*>(mmap(nullptr, page,
                                       PROT_READ | PROT_WRITE,
                                       MAP_PRIVATE, fd, 0));
    pv[0] = 'J';
    pread(fd, buf, 5, 0);
    buf[5] = 0;
    std::cout << "private view " << pv[0] << ", file still "
              << buf << '\n';
    munmap(pv, page);
    munmap(cnt, sizeof(int));
    munmap(m, page);
    close(fd);
    unlink(path);
}
```

*Output:*

```text
page size is a power of two: 1
read through the map: hello, file
read() sees the store: HELLO, file
bytes after text are zero: 1
file size 4096, map length 4096
child wrote through shared map: 123
private view J, file still HELLO
```

**Reading the output.** Reading through the mapping returns the text written with `write`; a store through the mapping is seen by `pread` with no `write` call; size and map length are both 4096. The anonymous shared counter shows memory shared between parent and child. The private mapping shows `J` while the file still starts with `HELLO`: copy-on-write.

**Complexity and edge cases.** Mapping is $O(1)$ plus one page fault per touched page. Edge cases: `mmap` returns `MAP_FAILED`, not `nullptr`; an access beyond the end of the file would raise `SIGBUS`; `munmap` the address and length given to `mmap`; a shared mapping of a file that another process truncates is dangerous.

### 5.10 POSIX file calls: flags, offsets, sparse files and rename

**Pseudocode.**

```text
fd = open(a, O_CREAT|O_EXCL|O_RDWR); second open -> EEXIST
write_all "0123456789"; pwrite "AB" at 3 (offset stays 10)
lseek(20); write "Z" -> size 21; ftruncate(6) -> size 6; fsync
O_APPEND: lseek(0), write "++" -> goes to the end, size 8
rename a -> b; list directory (sorted, skip . and ..)
unlink all, rmdir
```

```cpp
#include <dirent.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#include <algorithm>
#include <cerrno>
#include <cstring>
#include <iostream>
#include <string>
#include <vector>

// write() may write less than asked: loop until done
bool write_all(int fd, const char* p, size_t n) {
    while (n > 0) {
        ssize_t w = write(fd, p, n);
        if (w < 0) {
            if (errno == EINTR) continue;
            return false;
        }
        p += w;
        n -= w;
    }
    return true;
}

int main() {
    char dir[] = "/tmp/posixXXXXXX";
    mkdtemp(dir);
    std::string a = std::string(dir) + "/a.log";
    std::string b = std::string(dir) + "/b.log";

    int fd = open(a.c_str(), O_CREAT | O_EXCL | O_RDWR, 0644);
    std::cout << "create: " << (fd >= 0) << '\n';
    int again = open(a.c_str(), O_CREAT | O_EXCL | O_RDWR, 0644);
    std::cout << "O_EXCL on existing file: " << again << ", "
              << (errno == EEXIST ? "EEXIST" : "?") << '\n';

    write_all(fd, "0123456789", 10);
    pwrite(fd, "AB", 2, 3);  // offset-based, moves nothing
    std::cout << "offset after pwrite: " << lseek(fd, 0, SEEK_CUR)
              << '\n';
    char buf[11] = {};
    pread(fd, buf, 10, 0);
    std::cout << "content: " << buf << '\n';

    lseek(fd, 20, SEEK_SET);  // seek past the end
    write_all(fd, "Z", 1);
    struct stat st;
    fstat(fd, &st);
    std::cout << "size after sparse write: " << st.st_size
              << '\n';
    ftruncate(fd, 6);
    fstat(fd, &st);
    std::cout << "size after ftruncate(6): " << st.st_size
              << '\n';
    fsync(fd);  // force data to the device
    close(fd);

    // O_APPEND always writes at the current end
    int ap = open(a.c_str(), O_WRONLY | O_APPEND);
    lseek(ap, 0, SEEK_SET);
    write_all(ap, "++", 2);
    fstat(ap, &st);
    std::cout << "append ignores the offset, size: " << st.st_size
              << '\n';
    close(ap);

    rename(a.c_str(), b.c_str());  // atomic within a filesystem
    std::cout << "old name exists: "
              << (access(a.c_str(), F_OK) == 0)
              << ", new name exists: "
              << (access(b.c_str(), F_OK) == 0) << '\n';

    // list a directory (entries come in no guaranteed order)
    close(open((std::string(dir) + "/c.txt").c_str(),
               O_CREAT | O_WRONLY, 0644));
    std::vector<std::string> names;
    DIR* d = opendir(dir);
    while (dirent* e = readdir(d))
        if (std::strcmp(e->d_name, ".") &&
            std::strcmp(e->d_name, ".."))
            names.push_back(e->d_name);
    closedir(d);
    std::sort(names.begin(), names.end());
    std::cout << "entries:";
    for (auto& n : names) std::cout << ' ' << n;
    std::cout << '\n';
    for (auto& n : names)
        unlink((std::string(dir) + "/" + n).c_str());
    rmdir(dir);
    std::cout << "directory removed: " << (access(dir, F_OK) != 0)
              << '\n';
}
```

*Output:*

```text
create: 1
O_EXCL on existing file: -1, EEXIST
offset after pwrite: 10
content: 012AB56789
size after sparse write: 21
size after ftruncate(6): 6
append ignores the offset, size: 8
old name exists: 0, new name exists: 1
entries: b.log c.txt
directory removed: 1
```

**Reading the output.** The second exclusive create fails with `EEXIST`. `pwrite` changes bytes 3 and 4 (`012AB56789`) but leaves the offset at 10. The sparse write makes the size 21, `ftruncate` cuts it to 6, and the append adds two bytes at the end (8) although the offset was 0. After `rename` only the new name exists; the directory listing is sorted because `readdir` order is unspecified.

**Complexity and edge cases.** Each call is a system call; `fsync` can take milliseconds as it waits for the device. Edge cases: `write_all` retries on `EINTR` and stops on other errors; directory entries `.` and `..` are skipped; `rmdir` works only after the contents are unlinked; `access` is used here only to report the final state, not to guard an action (TOCTOU).

### 5.11 RAII wrappers: `Fd` and `Mapping`

**Pseudocode.**

```text
class Fd: holds int fd_ (-1 = empty)
    ctor(fd): throw if fd < 0        dtor: close if valid
    copy deleted; move: take the number, source becomes -1
    reset(): close and set -1 (idempotent)
count open descriptors via /proc/self/fd before and after
scope exit, move, exception, double reset, Mapping in a scope
```

```cpp
#include <dirent.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>

#include <cerrno>
#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>
#include <utility>

// Owns a file descriptor; closes it exactly once.
class Fd {
public:
    Fd() = default;
    explicit Fd(int fd) : fd_(fd) {
        if (fd_ < 0) throw std::runtime_error("bad descriptor");
    }
    ~Fd() { reset(); }
    Fd(const Fd&) = delete;
    Fd& operator=(const Fd&) = delete;
    Fd(Fd&& o) noexcept : fd_(std::exchange(o.fd_, -1)) {}
    Fd& operator=(Fd&& o) noexcept {
        if (this != &o) {
            reset();
            fd_ = std::exchange(o.fd_, -1);
        }
        return *this;
    }
    int get() const { return fd_; }
    int release() { return std::exchange(fd_, -1); }
    void reset() {
        if (fd_ >= 0) ::close(fd_);
        fd_ = -1;
    }
    explicit operator bool() const { return fd_ >= 0; }

private:
    int fd_ = -1;
};

// Owns a memory mapping; unmaps in the destructor.
class Mapping {
public:
    Mapping(const Fd& f, size_t len)
        : len_(len),
          p_(mmap(nullptr, len, PROT_READ | PROT_WRITE,
                  MAP_SHARED, f.get(), 0)) {
        if (p_ == MAP_FAILED) throw std::runtime_error("mmap");
    }
    ~Mapping() { munmap(p_, len_); }
    Mapping(const Mapping&) = delete;
    Mapping& operator=(const Mapping&) = delete;
    char* data() const { return static_cast<char*>(p_); }

private:
    size_t len_;
    void* p_;
};

int open_count() {  // number of descriptors of this process
    int n = 0;
    DIR* d = opendir("/proc/self/fd");
    while (readdir(d)) ++n;
    closedir(d);
    return n - 1;  // the handle used for counting is not ours
}

int main() {
    char path[] = "/tmp/raiiXXXXXX";
    int base = open_count();
    {
        Fd f(mkstemp(path));
        std::cout << "inside scope: +" << open_count() - base
                  << " descriptor\n";
    }
    std::cout << "after scope:  +" << open_count() - base << '\n';

    Fd a(open(path, O_RDWR));
    Fd b = std::move(a);  // ownership moves
    std::cout << "source empty after move: " << !a
              << ", target valid: " << bool(b) << '\n';
    std::cout << "open now: +" << open_count() - base << '\n';

    try {
        Fd c(open(path, O_RDWR));
        throw std::runtime_error("something failed");
    } catch (const std::exception& e) {
        std::cout << "caught '" << e.what()
                  << "', leaked: " << open_count() - base - 1
                  << '\n';
    }

    try {
        Fd bad(open("/no/such/file", O_RDONLY));
    } catch (const std::exception& e) {
        std::cout << "constructor refused: " << e.what() << '\n';
    }

    ftruncate(b.get(), 4096);
    {
        Mapping m(b, 4096);
        m.data()[0] = 'K';
    }  // unmapped here
    char c = 0;
    pread(b.get(), &c, 1, 0);
    std::cout << "data reached the file: " << c << '\n';
    b.reset();
    b.reset();  // closing twice is harmless: no double close
    std::cout << "after reset: +" << open_count() - base << '\n';
    unlink(path);
}
```

*Output:*

```text
inside scope: +1 descriptor
after scope:  +0
source empty after move: 1, target valid: 1
open now: +1
caught 'something failed', leaked: 0
constructor refused: bad descriptor
data reached the file: K
after reset: +0
```

**Reading the output.** One descriptor exists inside the scope and none after it. After the move the source is empty and exactly one descriptor is open. An exception thrown while a wrapper is alive leaks nothing (leak count 0). Wrapping a failed `open` throws in the constructor. The store made through `Mapping` reaches the file after the mapping is destroyed. A second `reset` is harmless.

**Complexity and edge cases.** All operations are $O(1)$; the descriptor count reads the directory `/proc/self/fd` (Linux specific). Edge cases: the counting function's own directory handle is excluded by subtracting one; self-move-assignment is guarded; the destructor ignores a failing `close` (it must not throw); no operation here is thread-safe for a shared `Fd` object.

### 5.12 Pipes, socket pairs and a hand-built pipeline

**Pseudocode.**

```text
pipe(p); fork
child: close(p[1]); n = read(p[0]); _exit(n)
parent: close(p[0]); write "ping pong"; close(p[1]); waitpid
socketpair(s); child uppercases the request and replies
pipe with the write end closed: read returns 0 (EOF)
pipe(r); child: dup2(r[1], 1); exec echo
parent: close(r[1]); read the output; waitpid
```

```cpp
#include <sys/socket.h>
#include <sys/wait.h>
#include <unistd.h>

#include <cctype>
#include <iostream>
#include <string>

std::string read_some(int fd) {
    char buf[64];
    ssize_t n = read(fd, buf, sizeof buf);
    return n > 0 ? std::string(buf, n) : std::string();
}

int main() {
    std::cout << std::unitbuf;

    // 1. a pipe is one-way: parent writes, child reads
    int p[2];
    pipe(p);
    pid_t c1 = fork();
    if (c1 == 0) {
        close(p[1]);  // child does not write
        std::string got = read_some(p[0]);
        _exit(static_cast<int>(got.size()));  // report the length
    }
    close(p[0]);
    write(p[1], "ping pong", 9);
    close(p[1]);  // the reader sees end-of-file after this
    int st;
    waitpid(c1, &st, 0);
    std::cout << "pipe: child received " << WEXITSTATUS(st)
              << " bytes\n";

    // 2. a socketpair is two-way: a tiny request/reply service
    int s[2];
    socketpair(AF_UNIX, SOCK_STREAM, 0, s);
    pid_t c2 = fork();
    if (c2 == 0) {
        close(s[0]);
        std::string req = read_some(s[1]);
        for (char& ch : req)
            ch = std::toupper(static_cast<unsigned char>(ch));
        write(s[1], req.data(), req.size());
        _exit(0);
    }
    close(s[1]);
    write(s[0], "hello child", 11);
    std::string reply = read_some(s[0]);
    waitpid(c2, &st, 0);
    std::cout << "socketpair reply: " << reply << '\n';

    // 3. end-of-file: reading a pipe whose writers are all closed
    int q[2];
    pipe(q);
    close(q[1]);
    char ch;
    std::cout << "read on a closed pipe returns "
              << read(q[0], &ch, 1) << " (EOF)\n";
    close(q[0]);

    // 4. a shell-style pipeline: echo | tr, built by hand
    int r[2];
    pipe(r);
    pid_t c3 = fork();
    if (c3 == 0) {
        dup2(r[1], 1);  // stdout now goes into the pipe
        close(r[0]);
        close(r[1]);
        execlp("echo", "echo", "pipeline", nullptr);
        _exit(127);
    }
    close(r[1]);
    std::string out = read_some(r[0]);
    waitpid(c3, &st, 0);
    std::cout << "captured from child: " << out;
    std::cout << "child status: " << WEXITSTATUS(st) << '\n';
}
```

*Output:*

```text
pipe: child received 9 bytes
socketpair reply: HELLO CHILD
read on a closed pipe returns 0 (EOF)
captured from child: pipeline
child status: 0
```

**Reading the output.** The child reports 9 bytes through its exit status. The socket pair carries the request to the child and the reply `HELLO CHILD` back, two-way. Reading a pipe whose write end is closed returns 0. The last block is the essence of a shell pipeline: the child's standard output is redirected into the pipe by `dup2` before `exec`, and the parent reads what `echo` printed.

**Complexity and edge cases.** Data is copied through the kernel: $O(\text{bytes})$. Edge cases: each process closes the unused ends (otherwise EOF is never seen); messages here are far below the pipe capacity, so no deadlock can occur (Section 4.7); `read_some` handles a closed peer by returning an empty string; a stream socket does not preserve message boundaries, so real protocols need framing (length prefix), which is the subject of topic 14.
## 6. Worked Examples and Problem Solving

### Worked Example 1: Decoding wait statuses

**Problem.** A supervisor collects the raw status words `0`, `256`, `1792`, `9` and `139` from `waitpid`. Say what happened to each child.

**Given.** Linux encoding (Section 2.1): for a normal exit the status is $c \cdot 256$; for death by signal the low 7 bits hold the signal number and bit 7 (value 128) is the core-dump flag.

**Required.** For each word: exited or signalled, and the exit code or signal.

**Concept.** `WIFEXITED`, `WEXITSTATUS` $= (\text{status} \gg 8)\,\&\,255$, `WIFSIGNALED`, `WTERMSIG` $= \text{status}\,\&\,127$.

**Approach.** Look at the low byte: if it is zero the process exited normally and the next byte is the code; otherwise a signal ended it.

**Solution.**

| Status | Low byte | Next byte | Meaning |
|---|---|---|---|
| 0 | 0 | 0 | exited normally, code 0 (success) |
| 256 | 0 | 1 | exited normally, code 1 (failure) |
| 1792 | 0 | 7 | exited normally, code 7 |
| 9 | 9 | 0 | killed by signal 9 (`SIGKILL`), no core |
| 139 | 139 = 128 + 11 | 0 | killed by signal 11 (`SIGSEGV`), core dumped |

**Answer.** Three normal exits (codes 0, 1, 7), one `SIGKILL`, one segmentation fault with a core dump.

**Interpretation.** A supervisor must distinguish the cases: a code is the program's own message, a signal is the system's. Shells report signal deaths as $128 + s$ in `$?` (so 137 for `SIGKILL`, 139 for `SIGSEGV`), a convention that mixes the two into one number; the raw `waitpid` status keeps them apart.

### Worked Example 2: Modes, umask and the permission decision

**Problem.** A file has owner uid 1000, group gid 100 and mode `0640`. Decide whether each user may read and write it, and find the modes of a file and a directory that are created with `umask 027`.

**Given.** Users: A (uid 1000, gid 100), B (uid 1001, member of group 100), C (uid 1002, gid 200). A new file is created with requested mode `0666`, a new directory with `0777`.

**Required.** Read and write rights of A, B, C; the two created modes.

**Concept.** One class is chosen (owner, group, other); digit $= 4r + 2w + x$; created mode $= m\,\&\,\lnot u$.

**Approach.** Decode `0640` into digits 6, 4, 0, then apply the class rule; then mask.

**Solution.** `0640`: owner digit $6 = 4 + 2$ (read, write), group digit $4$ (read), other digit $0$. A is the owner: read yes, write yes. B is not the owner but is in the group: read yes, write no (the group digit has no 2). C is neither: read no, write no. For the umask: $027 = 000\,010\,111$, so $\lnot 027$ has low digits $7\,5\,0$. File: $666\,\&\,750 = 110\,110\,110\,\&\,111\,101\,000 = 110\,100\,000 = 640$. Directory: $777\,\&\,750 = 750$.

**Answer.** A: read and write; B: read only; C: none. New file `0640` (`rw-r-----`), new directory `0750` (`rwxr-x---`).

**Interpretation.** The umask removes write for the group and everything for others; directories keep their execute bits for the owner and group, so they can be entered. If B had also been the owner of a file with mode `0040`, B would be denied, because only the owner digit counts for the owner.

### Worked Example 3: Tracing a descriptor table

**Problem.** Starting with descriptors 0, 1, 2 open, trace: `a = open("x")`, `b = open("y")`, `c = dup(a)`, `close(b)`, `d = open("z")`, `write(a, 10 bytes)`, then find where the next byte written through `c` goes.

**Given.** All calls succeed; "x" is empty and opened for writing at offset 0.

**Required.** The numbers returned, the final table and the offset seen by `c`.

**Concept.** Lowest-free rule; `dup` shares the open file description.

**Approach.** Keep the table as a list of occupied numbers.

**Solution.**

| Step | Call | Result | Occupied after |
|---|---|---|---|
| 1 | `a = open("x")` | 3 | 0 1 2 3 |
| 2 | `b = open("y")` | 4 | 0 1 2 3 4 |
| 3 | `c = dup(a)` | 5 | 0 1 2 3 4 5 |
| 4 | `close(b)` | | 0 1 2 3 5 |
| 5 | `d = open("z")` | 4 (the lowest free, reusing `b`'s number) | 0 1 2 3 4 5 |
| 6 | `write(a, 10 bytes)` | 10 | offset of the description of 3 and 5 is 10 |

Descriptors 3 and 5 share one open file description, so after step 6 the offset seen through `c` (5) is also 10, and the next byte written through `c` goes to offset 10 of file "x", right after the first 10 bytes.

**Answer.** `a = 3`, `b = 4`, `c = 5`, `d = 4`; the next byte through `c` is written at offset 10 of "x".

**Interpretation.** Reusing number 4 for a different file is harmless here, but any code that still used `b` after step 4 would silently write to "z": the danger of stale descriptors that RAII wrappers prevent.

### Worked Example 4: Page arithmetic and record offsets

**Problem.** A file has an 8-byte header and 1000 records of 16 bytes. (a) What is its size? (b) At which offset does record 250 start, and which page(s) of a mapping does it occupy? (c) A program wants to map 500 bytes starting at file offset 9000. Give the `mmap` offset, the length and the index.

**Given.** Page size $P = 4096$; $H = 8$, $R = 16$, $n = 1000$.

**Required.** Size, offset and page of record 250, and the mapping parameters.

**Concept.** $\text{size} = H + nR$; $\text{offset}(i) = H + iR$; page $= \lfloor \text{offset}/P \rfloor$; mapping offset rounded down to a multiple of $P$.

**Approach.** Apply the formulas; check whether the record crosses a page boundary.

**Solution.** (a) $8 + 1000 \cdot 16 = 16\,008$ bytes. (b) $\text{offset}(250) = 8 + 250 \cdot 16 = 4008$; it ends at $4008 + 16 = 4024 \le 4096$, so it lies wholly in page 0 (bytes 0 to 4095). (For comparison, record 255 starts at $8 + 4080 = 4088$ and ends at 4104 and so straddles pages 0 and 1.) (c) The offset 9000 is not a multiple of 4096; $\lfloor 9000/4096 \rfloor = 2$, so the mapping offset is $2 \cdot 4096 = 8192$; the data starts at index $9000 - 8192 = 808$; the length must cover $808 + 500 = 1308$ bytes, which needs 1 page.

**Answer.** (a) 16 008 bytes; (b) offset 4008, page 0 only; (c) `mmap` offset 8192, length 1308 (one page), access from index 808.

**Interpretation.** A record that straddles a page boundary is still accessible through a mapping (pages are contiguous in the virtual address space) but may cause two page faults; a header size chosen so that records do not straddle pages gives cleaner I/O.

### Worked Example 5: A partial-write loop with interruptions

**Problem.** `write_all(fd, p, 10000)` is called on a pipe. The successive calls to `write` return 4096, then $-1$ with `EINTR`, then 4096, then 1808. Trace the loop and find the number of calls and the final state. What would happen if the code checked `write(...) == 10000` once and gave up?

**Given.** $n = 10\,000$.

**Required.** Table of sent and left; number of calls; the outcome of the naive version.

**Concept.** Invariant $\text{sent} + \text{left} = n$ (Section 4.6); retry on `EINTR`.

**Approach.** Update the pointer and the count after each positive return; ignore a return of $-1$ with `EINTR` and try again.

**Solution.**

| Call | Result | sent | left |
|---|---|---|---|
| start | | 0 | 10000 |
| 1 | 4096 | 4096 | 5904 |
| 2 | $-1$, `EINTR` | 4096 | 5904 (retry) |
| 3 | 4096 | 8192 | 1808 |
| 4 | 1808 | 10000 | 0 |

Four calls, one of them interrupted. The sum $\text{sent} + \text{left} = 10\,000$ holds in every row. The naive version would treat the first result (4096, a short write) as a failure or, worse, as success, and 5904 bytes would be lost silently (or the write stopped at the interruption).

**Answer.** Four `write` calls, 10 000 bytes sent; the naive single check loses 5904 bytes.

**Interpretation.** Short writes and `EINTR` are normal events on pipes and sockets, not exceptions; a robust program is written for them from the start.

---

## 7. Comparative Analysis

### 7.1 Units of execution

| Aspect | Process (`fork`) | Process (`posix_spawn`) | Thread (`std::thread`) | Coroutine / event loop *(supplementary)* |
|---|---|---|---|---|
| Memory | private (copy-on-write) | fresh program | shared | shared |
| Creation cost | moderate | moderate | low | very low |
| Isolation | strong | strong | none | none |
| Uses several cores | yes | yes | yes | only with several loops |
| Communication | IPC | IPC, arguments, environment | shared memory | shared memory |
| Failure of one | others survive | others survive | whole process ends | whole process ends |
| Typical use | workers, shells | launching tools | parallel computation | many idle connections |

The decision is between **isolation** (processes) and **sharing** (threads); event loops (topic 16) avoid both costs for I/O-bound servers.

### 7.2 Ways to read and write a file

| Interface | Buffering | Control | Speed for small operations | Portability | Typical use |
|---|---|---|---|---|---|
| `read`/`write` (POSIX) | none (kernel cache only) | full (flags, offsets, `fsync`) | slow if called per small item | POSIX | servers, databases |
| `std::fstream` | user-space buffer | moderate | fast | all platforms | ordinary programs |
| `fread`/`fwrite` (C stdio) | user-space buffer | moderate | fast | all platforms | C code and mixed code |
| `mmap` | page cache mapped into memory | page level | fastest for random access | POSIX | large files, shared memory |

### 7.3 Choosing an IPC mechanism

| Need | Best choice | Why | Caution |
|---|---|---|---|
| Stream from parent to child | pipe | simplest, built in | close unused ends |
| Request and reply between two processes | `socketpair` or Unix socket | two-way, message-like | framing needed for messages |
| Unrelated processes on one machine | Unix-domain socket | path-based, permissions | stale socket files |
| Other machines | TCP socket | network | latency, security |
| Large data, low latency | shared memory | no copy | needs synchronisation |
| A wake-up only | signal or `eventfd` | cheap | no data, signals merge |
| Persistence | file | survives restarts | durability (`fsync`) |

### 7.4 Commonly confused pairs

| Pair | Difference |
|---|---|
| `exit` / `_exit` | `exit` runs atexit handlers and flushes C++ and C buffers; `_exit` ends at once; use `_exit` in a forked child that did not `exec` |
| `kill` / `raise` | `kill(pid, s)` sends to a process (or group); `raise(s)` sends to the calling thread |
| `stat` / `lstat` / `fstat` | path following symlinks / path not following / open descriptor |
| `dup` / `dup2` | lowest free number / exactly the number requested (closing it first) |
| `unlink` / `rmdir` / `remove` | remove a name / remove an empty directory / C and C++ function that does either |
| `flush` / `fsync` | push user buffer to the kernel / push the kernel's cache to the device |
| Hard link / symlink | another name for the same inode / a file containing a path |
| `read` returning 0 / returning $-1$ | end of file / error (check `errno`) |
| `SIGTERM` / `SIGKILL` | request that can be handled / immediate, cannot be caught |
| Zombie / orphan | finished child not yet waited for / running child whose parent died |

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: a network server's use of the operating system

A web server is a process that opens a listening socket (a descriptor), accepts connections (one descriptor each), reads requests, opens files (descriptors again) and writes responses. Every item of this topic appears. The **descriptor limit** (`ulimit -n`) bounds the number of concurrent connections, so it is raised at start-up and leaks are avoided with RAII wrappers; descriptors are created close-on-exec so that a CGI program it launches does not inherit client sockets. `SIGPIPE` is ignored, so that a client that disconnected early causes `EPIPE` from `write` instead of killing the server. `SIGTERM` is handled by setting a flag: the main loop stops accepting, finishes running requests, closes everything and exits with status 0, which is what the container runtime expects when it stops the service. Configuration comes from command-line options and environment variables. Logs are written with `O_APPEND` (or to standard error and collected by the supervisor). Topics 14 to 17 build exactly on this skeleton.

### 8.2 Case study: how a shell runs `a | b > out`

The shell creates a pipe, then forks twice. In the first child it redirects descriptor 1 to the pipe's write end with `dup2`, closes both pipe ends and `exec`s `a`. In the second child it redirects descriptor 0 to the pipe's read end and descriptor 1 to the file `out` (opened with `O_WRONLY | O_CREAT | O_TRUNC`, mode `0666` reduced by the umask), closes the pipe ends and `exec`s `b`. The parent closes its copies of both pipe ends (otherwise `b` would never see end-of-file) and `waitpid`s for both children; `$?` is the status of the last one. Program 12 contains the first half of this recipe in 10 lines, and Program 3 the redirection to a file. The same mechanism explains why `2>&1` is order-sensitive: it duplicates whatever descriptor 1 refers to *at that moment*.

### 8.3 Case study: durability in a database storage engine

A database appends every change to a **write-ahead log** before changing its data files. Each log record is written with `write` (on a descriptor opened `O_APPEND`), and a transaction is reported as committed only after `fsync` of the log has returned; without it, a power failure could lose a "committed" transaction. Data files are read through the page cache, and some engines map them with `mmap` for fast random access; checkpoints write dirty pages and `fsync` them. Creating a new file durably needs `fsync` of the file and of its directory. Replacing a configuration or snapshot file uses the write-temp, `fsync`, `rename` pattern (Figure 11) so that a crash never leaves a half-written file. The cost of `fsync` (milliseconds on a disk, tens of microseconds on a fast SSD) is why engines batch several transactions into one `fsync` (group commit).

### 8.4 Case study: process supervision in containers and build systems

A container runs one program as **PID 1** of its own process namespace. PID 1 has two special duties that ordinary programs never think about: signals for which it has no handler are **ignored** (so a plain program running as PID 1 does not stop on `SIGTERM` unless it installs a handler), and it must **reap orphans** (every process whose parent has died is re-parented to PID 1; if PID 1 never calls `wait`, zombies accumulate until the process table is full). Small `init` programs (for example `tini`) exist to do just this: forward signals to the child and loop on `waitpid(-1, ..., 0)`. Continuous-integration runners and build systems (`make -j`, `ninja`) also act as supervisors: they `fork` and `exec` compilers in parallel with pipes for their output, collect exit statuses with `waitpid`, kill the whole **process group** on timeout (`kill(-pgid, SIGKILL)`), and pass configuration through the environment.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Ignoring or misreading system-call results. Calling `read` or `open` without checking for `-1`, reading `errno` after a *successful* call or after another call (including `std::cout`) has overwritten it, treating a short `read` or `write` as an error or as complete, and not retrying on `EINTR`. Check every return value, copy `errno` immediately, loop on partial transfers, and turn failures into exceptions with `std::system_error`.

> **Watch Out:** Leaking and double-using descriptors. Forgetting `close` on an error path, not marking descriptors close-on-exec so that child programs inherit them, closing the same number twice (the second close may close a descriptor that has been reused by another part of the program), and using a number after closing it. Own every descriptor with a move-only RAII wrapper and test for leaks by counting entries in `/proc/PID/fd` before and after a run.

> **Watch Out:** Careless `fork`. Printing with unflushed buffered output before `fork` (both processes print it), letting the child run on into the parent's code (no `_exit` or `exec`), forking in a multi-threaded process (only the calling thread survives and held locks stay locked), not calling `wait` (zombies), and ignoring the return value `-1`. Flush before forking, end a non-exec child with `_exit`, and reap children.

> **Watch Out:** Pipe ends and deadlocks. Not closing the unused ends of a pipe in every process (the reader then never sees end-of-file), writing more than the pipe capacity (64 KiB) while the peer is also writing, forgetting that a write to a pipe with no reader raises `SIGPIPE`, and assuming that a stream socket or pipe preserves message boundaries. Close unused ends at once after `fork`, keep exchanges bounded or use `poll`/threads, ignore `SIGPIPE` in servers, and frame messages with a length prefix.

> **Watch Out:** Unsafe or naive signal handling. Calling `printf`, `new`, `malloc` or locking a mutex inside a handler, using a plain `int` flag instead of `volatile sig_atomic_t` or `std::atomic`, counting events with signals (standard signals merge), and ignoring that signals interrupt blocking calls. In the handler only set a flag or write one byte to a pipe; do the work in the main loop and retry on `EINTR`.

> **Watch Out:** Permission and path misconceptions. Testing permission code as `root` (which bypasses the checks, so every test passes), forgetting that a directory needs the execute bit to be entered and the write bit to create entries, believing that group or other bits can *add* rights to the owner's class (only one class is consulted), expecting `chmod` to override the umask at creation (it is applied afterwards), and using `access` or `exists` followed by `open` (a time-of-check to time-of-use race). Test as an ordinary user, attempt the operation and handle the error, and create files atomically with `O_EXCL`, `mkstemp` and `rename`.

> **Watch Out:** Treating binary files and mappings like ordinary objects. Writing a `struct` with padding, a `std::string` or a pointer member with `write` and expecting to read it on another machine or build; assuming a byte order; accessing a mapped file beyond its end (`SIGBUS`) or after truncation by another process; assuming a successful `write` or `msync` means the data is on the disk (it is in the kernel's cache until `fsync`); and unmapping with the wrong length. Use fixed-width types, a documented byte order and header, validate the file size before mapping, call `fsync` where durability matters, and wrap mappings in RAII.
## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Definitions).** Define a process, a thread and a file descriptor. State three things that threads of one process share and three that each has privately, and explain what `dup` and a second `open` of the same path do to the file offset.

**Solution.** A *process* is a running instance of a program with a private virtual address space, a PID, credentials, a descriptor table, an environment and signal settings. A *thread* is a schedulable flow of control inside a process. A *file descriptor* is a small non-negative integer indexing the process's table of open files; the entry refers to an open file description in the kernel, which refers to the file. Threads share the address space (heap and globals), the descriptor table and the working directory (also credentials and signal handlers); each thread has its own stack, register set and thread id (also its signal mask and thread-local storage). `dup(fd)` creates a second number for the **same** open file description, so both share one offset and the flags: a write through one moves the offset seen through the other. A second `open` of the path creates a **new** description with its own offset starting at 0 (and its own flags), even though it refers to the same inode.

**Question 2 (Tracing `fork` and buffering).** A program executes `printf("A\n"); fork(); printf("B\n");` and ends normally in both processes. What is printed (a) when standard output is a terminal, (b) when it is redirected to a file? Explain the difference and the fix.

**Solution.** (a) A terminal makes standard output **line buffered**: the text `A\n` is flushed at once, before `fork`, so it is printed once; each of the two processes then prints `B`. Result: three lines, `A`, `B`, `B` (the order of the two `B` lines is not determined). (b) A file makes the stream **fully buffered**: `A\n` is still in the user-space buffer when `fork` copies the process, so both processes hold a copy of the buffered text and each flushes it at exit; each also prints `B`. Result: four lines, `A` twice and `B` twice. The difference is the buffering mode chosen from the type of the destination. The fix is to flush before forking (`fflush(stdout)` or `std::cout << std::flush`, or `std::unitbuf`, as the programs do), and to let a child that does not `exec` end with `_exit`, which does not flush the inherited buffers.

**Question 3 (Robust reading and error codes).** What do the following results of `read` mean: (a) returns 0; (b) returns $-1$ with `EINTR`; (c) returns $-1$ with `EAGAIN`; (d) returns fewer bytes than requested? Write a function that reads exactly $n$ bytes or reports failure.

**Solution.** (a) End of file (no more data; for a pipe, all write ends are closed). (b) A signal interrupted the call before any data was transferred: retry. (c) The descriptor is non-blocking and no data is available now: wait (with `poll`) and try again later. (d) A short read: normal for pipes, sockets, terminals and at the end of a file; the caller must continue with the remaining count. A function that reads exactly $n$ bytes:

```cpp
// returns true if n bytes were read; false on EOF first or error
bool read_exact(int fd, char* p, size_t n) {
    while (n > 0) {
        ssize_t r = read(fd, p, n);
        if (r > 0) { p += r; n -= r; continue; }
        if (r < 0 && errno == EINTR) continue;  // retry
        return false;  // 0: early EOF; else a real error
    }
    return true;
}
```

It keeps the invariant "bytes read plus bytes left equals $n$", terminates because each successful call reduces $n$, and distinguishes the harmless `EINTR` from real failures (an early end of file returns false as well; a caller that needs to tell them apart checks `errno`, which is unchanged for EOF, or the function can return an enumeration).

**Question 4 (Permissions and umask).** A file has owner uid 7, group gid 8, mode `0604`. (a) Decide read and write for users (uid 7, gid 1), (uid 9, gid 8) and (uid 9, gid 9). (b) A process with `umask 077` creates a file with requested mode `0644`: which mode results? (c) Convert `rwxr-x--x` to octal and `0751` to symbols.

**Solution.** (a) `0604`: owner digit 6 (rw), group digit 0 (none), other digit 4 (r). User (7, 1) is the owner: read and write allowed. User (9, 8) is not the owner but is in the group: the group digit is 0, so read and write are **denied** even though "other" users may read: only the group class is consulted. User (9, 9) is in the class "other": read allowed, write denied. (b) $644_8 \,\&\, \lnot 077_8 = 110\,100\,100 \,\&\, 111\,000\,000 = 110\,000\,000 = 600_8$, that is `rw-------`. (c) `rwx` = 7, `r-x` = 5, `--x` = 1, so `0751`; and `0751` is `rwxr-x--x`.

**Question 5 (mmap versus read, and page arithmetic).** (a) Name two advantages and two disadvantages of reading a file through `mmap` instead of `read`. (b) How many pages does a mapping of 5000 bytes use on a 4096-byte page system and how many bytes of the last page are unused? (c) What happens on an access to a page beyond the end of the mapped file?

**Solution.** (a) Advantages: no copy between kernel and a user buffer, and pages are loaded only when touched (good for random access and for files larger than memory); mappings can be shared between processes. Disadvantages: page faults at first access make latency unpredictable; errors appear as signals (`SIGBUS`, for example when the file is truncated) instead of return codes; for a simple sequential pass `read` into a reused buffer is as fast and easier to make robust. (b) $\lceil 5000/4096 \rceil = 2$ pages (8192 bytes); unused in the last page: $8192 - 5000 = 3192$ bytes. (c) If the page lies wholly beyond the end of the file, the process receives `SIGBUS` (and terminates by default); within the last partial page the bytes past the end read as zeros, and stores to them are not written to the file.

**Question 6 (A pipe that never ends).** A parent forks a child that runs `while (read(p[0], buf, n) > 0) process(buf);`. The parent writes its data to `p[1]`, then calls `waitpid` for the child, and the program hangs. Find the defect and correct it.

**Solution.** The loop ends only when `read` returns 0, which needs **every** write end of the pipe to be closed. The parent still holds `p[1]` open while it waits, and the child itself also holds the write end it inherited through `fork` (it never closed `p[1]`). So the child waits for more data and the parent waits for the child: a hang. Corrections: in the child, `close(p[1])` at once after `fork`; in the parent, `close(p[1])` after the last write and before `waitpid` (and `close(p[0])` in the parent when it never reads). With all unused ends closed, the parent's close is the last one, the child's `read` returns 0, its loop ends, and `waitpid` returns. A related rule: every process created later (for example by another `fork` that happens before the close) also inherits the end, which is why descriptors are created close-on-exec and closed early.

**Question 7 (RAII design).** Explain why the copy constructor of a descriptor wrapper is deleted and what the move constructor and the destructor must do. What is wrong with the following class? `class Fd { int fd; public: Fd(int f):fd(f){} ~Fd(){ close(fd); } };`

**Solution.** If copying were allowed there would be two owners of one number; the first destructor closes it and the second closes either an already closed descriptor (`EBADF`) or, worse, a number that meanwhile belongs to some other open file, corrupting unrelated code. Hence copy is deleted and ownership moves: the move constructor takes the number and sets the source's number to $-1$ (`std::exchange(o.fd, -1)`); the destructor closes only when the number is valid; move assignment releases the current resource first, takes the other's, and guards against self-assignment. The given class has the implicit copy constructor and copy assignment, so `Fd b = a;` compiles and both destructors close the same number (double close); it has no move operations that would empty the source, it closes `-1` or an invalid number when constructed from a failed `open`, and it never reports failure of construction. Fix by deleting the copy operations, adding the move operations, checking the value in the constructor, and testing `fd >= 0` in the destructor.

**Question 8 (Signals).** A handler is `void h(int) { std::printf("got it\n"); count++; }` with `int count;`. (a) Give two defects. (b) Three `SIGUSR1` are sent while it is blocked and then it is unblocked: how many times does the handler run? (c) What happens if a program tries `sigaction(SIGKILL, &sa, nullptr)`?

**Solution.** (a) `printf` is not async-signal-safe: the signal may arrive while the main program is inside `printf` or `malloc` holding an internal lock, and the handler's call then deadlocks or corrupts data; and `count` is a plain `int`: the compiler may keep it in a register and never see the change, and the increment is not guaranteed to be indivisible with respect to the interruption. Use `volatile sig_atomic_t` (or `std::atomic<int>` if lock-free) and only set the flag in the handler; print from the main loop. (b) Once: standard signals are not queued, the pending set records one bit. (c) The call fails with $-1$ and `errno` set to `EINVAL`: `SIGKILL` and `SIGSTOP` cannot be caught, blocked or ignored.

---

## 11. Independent Practice Questions

1. Design an RAII class `TempFile` that creates a unique temporary file with `mkstemp`, exposes the descriptor through `get()`, and removes the file from the filesystem in its destructor. State which special member functions you declare and what each does, what the class should do if `unlink` fails in the destructor, and describe a test (in the style of Program 11) that shows that neither a descriptor nor a file remains after a scope is left normally and after an exception is thrown inside it.

2. The following loop runs in a terminal and then again with standard output redirected to a file: `for (int i = 0; i < 3; ++i) { if (fork() == 0) { std::printf("c%d ", i); } }`, and the program returns from `main` without calling `wait`. Determine the total number of processes that exist at the end, which strings are printed and how often each appears in the two cases, and explain the effect of the buffering mode. Then rewrite the loop so that exactly three children each print one complete line and the parent waits for all three and prints their exit statuses.

3. A data file has a 24-byte header followed by 1 000 000 records of 40 bytes each. Page size is 4096. (a) What is the file size? (b) At which byte offset does record 123 456 start, and in which page and at which offset inside that page? (c) To map records 123 456 to 123 555 (100 records) give a valid `mmap` offset, the length to request, the index of the first record inside the mapping and the number of pages. (d) Find the first record that straddles a page boundary.

4. A process with uid 500 and gid 20 and `umask 037` creates a file requesting mode `0777`. (a) Give the resulting mode in octal and in symbols. (b) For the users (uid 500, gid 20), (uid 501, gid 20) and (uid 502, gid 30) decide read, write and execute. (c) The owner then runs `chmod 0705` on the file. Which of the three users can read it now, and why does the user of the same group not get the rights of "other"?

5. A parent program must start four worker processes, send each a list of job strings, and collect one result line from each. Choose an interprocess communication mechanism and justify it. Describe which descriptors are created, which ends each process closes, how the workers learn that no more jobs will come, how the parent reaps the workers and detects a worker that was killed by a signal, and how the parent reacts to `SIGTERM`. Explain under which conditions sending all jobs to one worker before reading any result could block forever and give a remedy.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Meaning |
|---|---|
| Process | running program: private address space, PID, descriptor table, credentials, environment |
| Thread | flow of control inside a process; shares memory, has own stack |
| `fork` / `exec` / `wait` | copy the process / replace its program / collect the child's status |
| Zombie / orphan | finished child not yet waited for / child whose parent died (adopted by PID 1) |
| File descriptor | index into the process table of open files; lowest free number is used |
| Open file description | kernel object with offset and flags, shared by `dup`ed descriptors |
| Inode | file metadata and data location; directories map names to inodes |
| Hard link / symlink | another name for the same inode / a file containing a path |
| umask | bits removed from the mode of new files |
| Signal | asynchronous notification; default action, ignore, or handler |
| Environment | `NAME=value` strings inherited by children |
| System call / `errno` | request to the kernel / code stored after a failing call |
| `mmap` | maps a file or anonymous memory into the address space, page by page |
| RAII | acquire in the constructor, release in the destructor |
| Pipe / socketpair | one-way / two-way byte channel between related processes |

### 12.2 Formulas and rules

| Item | Formula or rule |
|---|---|
| Exit status word | exited: $c \cdot 256$; signalled: signal number (+128 if core dumped) |
| Processes after $n$ unconditional forks | $2^n$; loop forking $n$ children that exit: $n + 1$ |
| Amdahl's law | $S(n) = 1/((1-f) + f/n)$, ceiling $1/(1-f)$ |
| New descriptor | smallest free number; `dup2(a, b)` forces $b$ |
| Offset | advances by bytes transferred; `pread`/`pwrite` do not move it |
| Created mode | $\text{mode} \,\&\, \lnot\text{umask}$ |
| Octal digit | $4r + 2w + x$; one class (owner, group, other) is consulted |
| Pages | $\lceil L/P \rceil$; offset multiple of $P$; waste $< P$ |
| Record file | size $H + nR$; offset of record $i$ is $H + iR$ |
| Full write loop | $\text{sent} + \text{left} = n$; retry on `EINTR` |
| Sparse file size | $\max(o_i + \ell_i)$ |
| Pipe | blocks writers when full ($B = 65\,536$); EOF only when all write ends are closed; atomic up to 4096 bytes |
| Shell pipeline | $a \mid b \mid c = c \circ b \circ a$, status of the last stage |
| Leak limit | first failure at request $\lceil (L-3)/r \rceil + 1$ |

### 12.3 Procedures

- Start a program: `fork`; in the child redirect descriptors with `dup2`, close extras, `exec`, else `_exit(127)`; in the parent `waitpid`.
- Robust I/O: loop on partial transfers, retry on `EINTR`, check every return value, copy `errno` at once.
- Safe file replacement: write a temporary file, `fsync`, `rename` over the target, `fsync` the directory.
- Shutdown: handler sets a flag; loop finishes work; close resources via RAII; return from `main`; reap children.
- Pipe between processes: create before `fork`, each side closes the unused end, writer closes when done, reader reads until 0.
- Diagnose: `strace` for calls and errors, `lsof` or `/proc/PID/fd` for descriptors, `ps` for state, `gdb` for crashes.

### 12.4 Key Linux facts at a glance

| Item | Value or rule |
|---|---|
| Standard descriptors | 0 stdin, 1 stdout, 2 stderr |
| Page size (x86-64) | 4096 bytes |
| Signals that cannot be caught | `SIGKILL` (9), `SIGSTOP` (19) |
| `SIGINT`, `SIGTERM`, `SIGPIPE`, `SIGCHLD` | 2, 15, 13, 17 |
| Common `errno` | `ENOENT` no such file, `EACCES` denied, `EEXIST` exists, `EBADF` bad descriptor, `EINTR` interrupted, `EAGAIN` would block, `EMFILE` too many descriptors |
| `mmap` failure value | `MAP_FAILED`, not `nullptr` |
| Directory bits | r list, w create/remove, x search |
| `exit` versus `_exit` | flushes and runs destructors / ends at once |

### 12.5 Traps

- Unchecked results; `errno` read after success or after another call.
- Leaked, doubled or stale descriptors; no close-on-exec.
- Unflushed buffers duplicated by `fork`; no `_exit`; no `wait`.
- Pipe ends left open: EOF never arrives; both sides writing: deadlock.
- Unsafe work in signal handlers; counting signals.
- Testing permissions as `root`; `access` then `open` (TOCTOU); one class only is consulted.
- Raw struct dumps (padding, byte order); `SIGBUS` past the end of a mapped file; `write` is not durable without `fsync`.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic relies on ownership, RAII and move semantics (topics 2 and 3), exceptions and `std::optional` (topic 4) and the toolchain and debugger (topic 5), and the RAII wrapper of Section 2.11 is the concrete form of the resource-ownership ideas of topic 3. It leads directly to topic 13 (networking concepts), topic 14 (sockets are file descriptors, so the descriptor, `errno`, `EINTR` and partial-transfer rules of this note apply unchanged), topic 15 (threads, mutexes and atomics, building on Section 2.2), topic 16 (event loops wait on many descriptors at once) and the later topics on servers, profiling and deployment. The single-process view of topic 11 (deterministic state engines) meets this topic when an engine is given a journal file (`fsync` discipline, Section 2.10) or run as a supervised service.

**Established references.** Kerrisk, *The Linux Programming Interface* (2010), the standard comprehensive text; Stevens and Rago, *Advanced Programming in the UNIX Environment*; Bryant and O'Hallaron, *Computer Systems: A Programmer's Perspective* (chapters on processes, signals, system-level I/O and virtual memory); Love, *Linux System Programming*; the Linux man pages (sections 2 and 7: `man 2 open`, `man 7 signal`, `man 7 pipe`, `man 2 mmap`); the POSIX standard (IEEE Std 1003.1); the C++ Core Guidelines, rules on resource management (R and E sections), and cppreference for `<fstream>`, `<filesystem>` and `<thread>`. *(Established knowledge.)*

**Optional advanced material *(supplementary)*.** `epoll`, `io_uring` and non-blocking I/O; `eventfd`, `timerfd` and `signalfd`; POSIX shared memory (`shm_open`) and semaphores; file locking (`flock`, `fcntl` locks); `inotify`; Linux namespaces, cgroups, capabilities and seccomp (the basis of containers); `clone` flags; `userfaultfd`; memory protection with `mprotect`; huge pages; `sendfile` and `splice` for zero-copy transfers; Boost.Process and Boost.Interprocess.

*Disclaimer: the programs are simplified for teaching; production code needs complete error handling, security review and portability work.*
