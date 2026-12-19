# ECS 5102 – Foundations of Computer Systems

Keep the notes organized by the exact module/topic hierarchy below. Distinguish core syllabus coverage from clearly labelled supplementary context. Do not claim that supplementary material is explicitly prescribed by the university.

## Detailed topic breakdown

- [ ] **Part A – Computer architecture**

- [x] **1. Performance measures and machine fundamentals**
  - [x] Computer-system components and the instruction-execution viewpoint.
  - [x] Performance measures: execution time, throughput, latency, clock rate, clock cycles, CPI, instruction count.
  - [x] CPU performance equation and interpretation of each factor.
  - [x] Memory locations, addresses, bytes, words, and memory read/write operations.
  - [x] Addressing modes: immediate, direct, indirect, register, register-indirect, indexed, relative, and base/displacement.
  - [x] Instruction set concepts and instruction formats.

- [x] **2. A simple machine and machine-language programming**
  - [x] Components of a simple stored-program machine: memory, registers, ALU, control unit, and buses.
  - [x] Instruction fetch, decode, execute, and write-back overview.
  - [x] Instruction mnemonics, operands, syntax, and instruction formats.
  - [x] Machine-language representation and instruction encoding.
  - [x] Assembly-language programs with worked examples.
  - [x] Translate a small high-level operation into assembly-like steps and trace register/memory changes.

- [x] **3. Processing-unit design**
  - [x] CPU registers and their roles: program counter, instruction register, general-purpose registers, status/flag registers, memory address/data registers.
  - [x] Datapath components: ALU, registers, multiplexers, buses, and internal data paths.
  - [x] CPU instruction cycle and control flow.
  - [x] Instructions and micro-operations.
  - [x] Register-transfer notation and sequencing of micro-operations.
  - [x] Bus architectures: single-bus and multiple-bus organizations; trade-offs and timing implications.
  - [x] Interrupt handling: interrupt request, recognition, context preservation, service routine, return, priority, and masking.

- [x] **4. Control-unit design**
  - [x] Control signals and their role in coordinating datapath operations.
  - [x] Hardwired control: decoding, state machines, control-signal generation, advantages and limitations.
  - [x] Microprogrammed control: control memory, microinstructions, microprogram sequencing.
  - [x] Compare hardwired and microprogrammed control units.
  - [x] Trace control signals for a simple instruction.

- [x] **5. Pipelining and parallel processing**
  - [x] Instruction-level parallelism and pipeline stages.
  - [x] Pipeline architecture and overlapping instruction execution.
  - [x] Pipeline performance measures: latency, throughput, speedup, efficiency, ideal versus practical pipeline.
  - [x] Pipeline hazards/stalls caused by instruction dependency and data dependency, as named in the curriculum.
  - [x] Structural and control hazards as useful supporting concepts.
  - [x] Methods to reduce stalls: forwarding/bypassing, scheduling, stalls, and branch handling at a conceptual level.
  - [x] Numerical problems on pipeline speedup and stall penalties.
  - [x] Parallel processing overview and distinction from pipelining.

- [x] **6. RISC and CISC paradigms**
  - [x] Reduced Instruction Set Computer (RISC) and Complex Instruction Set Computer (CISC).
  - [x] Instruction complexity, instruction length, addressing modes, register use, control design.
  - [x] Historical motivations and modern convergence.
  - [x] Compare design trade-offs; avoid simplistic claims that one is always faster.

- [x] **7. I/O transfer techniques**
  - [x] Programmed I/O, interrupt-driven I/O, and Direct Memory Access (DMA).
  - [x] Device controllers, status registers, buffering, and data transfer.
  - [x] CPU overhead and throughput comparisons.
  - [x] Explain the lifecycle of an I/O operation.

- [x] **8. Memory organization**
  - [x] Memory hierarchy: registers, cache, main memory, secondary storage.
  - [x] Locality of reference: temporal and spatial.
  - [x] Cache concepts: cache lines/blocks, hits, misses, hit ratio, miss penalty.
  - [x] Direct-mapped, fully associative, and set-associative cache mapping.
  - [x] Write-through versus write-back; write allocation policies.
  - [x] Cache performance calculations and address breakdown exercises.
  - [x] Virtual memory: virtual and physical address spaces, pages, frames, page tables, address translation, TLB, page faults.
  - [x] Distinguish cache misses from page faults.

- [ ] **Part B – Operating systems**

- [x] **9. Processes and process management**
  - [x] Program versus process.
  - [x] Process states and state-transition diagram.
  - [x] Process Control Block (PCB): process identifiers, state, registers, scheduling and memory information.
  - [x] Context switching and its overhead.
  - [x] `fork()` and `exec()` system calls: conceptual behavior, process creation, replacement of process image.
  - [x] Parent/child processes and process trees.
  - [x] Threads: user-level and kernel-level concepts, benefits, and challenges.

- [x] **10. Process scheduling**
  - [x] Scheduling goals and criteria: CPU utilization, throughput, turnaround, waiting, response time, fairness.
  - [x] Preemptive versus non-preemptive scheduling.
  - [x] Scheduling algorithms as supporting context: FCFS, SJF/SRTF, priority, round robin, multilevel queues.
  - [x] Gantt-chart construction and numerical calculation of waiting/turnaround times.
  - [x] Scheduling trade-offs and starvation.

- [x] **11. Concurrent processes and synchronization**
  - [x] Concurrency, interleaving, race conditions, shared resources.
  - [x] Critical-section problem and its requirements: mutual exclusion, progress, bounded waiting.
  - [x] Process synchronization and atomicity.
  - [x] Semaphores: binary/counting, wait and signal operations.
  - [x] Monitors and condition synchronization.
  - [x] Producer–consumer problem: bounded buffer, semaphore/monitor solution.
  - [x] Other standard synchronization problems as practice examples.
  - [x] Deadlock versus starvation and livelock.

- [x] **12. Deadlocks**
  - [x] Necessary conditions: mutual exclusion, hold-and-wait, no preemption, circular wait.
  - [x] Resource Allocation Graph (RAG): processes, resource types, request and assignment edges.
  - [x] Deadlock characterization and cycle interpretation.
  - [x] Deadlock prevention by breaking necessary conditions.
  - [x] Deadlock avoidance and safe states.
  - [x] Banker’s Algorithm: data structures, safety algorithm, resource-request algorithm.
  - [x] Work through numerical Banker’s Algorithm problems and show each iteration.
  - [x] Compare prevention, avoidance, detection, and recovery.

- [x] **13. Memory management**
  - [x] Logical/virtual versus physical addresses.
  - [x] Contiguous allocation and allocation techniques.
  - [x] Fragmentation: internal and external.
  - [x] Paging: pages, frames, page tables, address translation.
  - [x] Page faults and their handling.
  - [x] Page replacement algorithms: FIFO, Optimal, LRU, and other commonly taught variants as supplementary comparison.
  - [x] Page-fault counting numericals; show reference string, frame state, and fault count at every step.
  - [x] Thrashing and working-set intuition as supplementary context.

- [x] **14. Numerical problem practice**
  - [x] CPU execution-time and CPI calculations.
  - [x] Pipeline timing, speedup, and stall calculations.
  - [x] Cache hit/miss and average memory access time calculations.
  - [x] Address translation and page-table calculations.
  - [x] Scheduling Gantt charts and waiting/turnaround time.
  - [x] Semaphore traces and synchronization state analysis.
  - [x] Banker’s safety sequence and resource-request checks.
  - [x] Page-replacement frame tables and page-fault counts.

- [x] **15. Practical implementation/lab scope**

The curriculum specifies implementation of the above topics. Prepare exercises and implementation notes for:
  - [x] Simple assembly/machine-program traces and datapath/control concepts.
  - [x] Process creation and thread demonstrations.
  - [x] Scheduling simulations.
  - [x] Producer–consumer synchronization using semaphores or monitors.
  - [x] Deadlock safety checking using Banker’s Algorithm.
  - [x] Paging and page-replacement simulations.

For each lab, include objective, assumptions, algorithm, code or pseudocode, sample input/output, test cases, and explanation of results.

## Assessment preparation

- Draw process-state, CPU datapath, pipeline, memory hierarchy, and resource-allocation diagrams.
- Practice all numerical categories listed above.
- Compare hardwired versus microprogrammed control, RISC versus CISC, programmed I/O versus interrupt I/O versus DMA, and paging versus contiguous allocation.
- Explain synchronization and deadlock solutions with clear state traces.

## Suggested readings listed in the curriculum

- A. Silberschatz, P. B. Galvin, and G. Gagne, *Operating System Concepts*, 7th ed., John Wiley and Sons, 2004.
- M. Singhal and N. Shivratri, *Advanced Concepts in Operating Systems*, McGraw Hill, 1994.
- David A. Patterson and John L. Hennessy, *Computer Organization and Design: The Hardware/Software Interface*, Morgan Kaufmann, 1994.

## Output quality checklist

Cover both computer architecture and operating systems. Include numerical examples for performance, pipelining, scheduling, Banker’s Algorithm, and page replacement. Explain the relationship between hardware mechanisms and operating-system abstractions.
