# ECS 5102 – Foundations of Computer Systems

Keep the notes organized by the exact module/topic hierarchy below. Distinguish core syllabus coverage from clearly labelled supplementary context. Do not claim that supplementary material is explicitly prescribed by the university.

## Detailed topic breakdown

- [ ] **Part A – Computer architecture**

- [ ] **1. Performance measures and machine fundamentals**
  - [ ] Computer-system components and the instruction-execution viewpoint.
  - [ ] Performance measures: execution time, throughput, latency, clock rate, clock cycles, CPI, instruction count.
  - [ ] CPU performance equation and interpretation of each factor.
  - [ ] Memory locations, addresses, bytes, words, and memory read/write operations.
  - [ ] Addressing modes: immediate, direct, indirect, register, register-indirect, indexed, relative, and base/displacement.
  - [ ] Instruction set concepts and instruction formats.

- [x] **2. A simple machine and machine-language programming**
  - [x] Components of a simple stored-program machine: memory, registers, ALU, control unit, and buses.
  - [x] Instruction fetch, decode, execute, and write-back overview.
  - [x] Instruction mnemonics, operands, syntax, and instruction formats.
  - [x] Machine-language representation and instruction encoding.
  - [x] Assembly-language programs with worked examples.
  - [x] Translate a small high-level operation into assembly-like steps and trace register/memory changes.

- [ ] **3. Processing-unit design**
  - [ ] CPU registers and their roles: program counter, instruction register, general-purpose registers, status/flag registers, memory address/data registers.
  - [ ] Datapath components: ALU, registers, multiplexers, buses, and internal data paths.
  - [ ] CPU instruction cycle and control flow.
  - [ ] Instructions and micro-operations.
  - [ ] Register-transfer notation and sequencing of micro-operations.
  - [ ] Bus architectures: single-bus and multiple-bus organizations; trade-offs and timing implications.
  - [ ] Interrupt handling: interrupt request, recognition, context preservation, service routine, return, priority, and masking.

- [ ] **4. Control-unit design**
  - [ ] Control signals and their role in coordinating datapath operations.
  - [ ] Hardwired control: decoding, state machines, control-signal generation, advantages and limitations.
  - [ ] Microprogrammed control: control memory, microinstructions, microprogram sequencing.
  - [ ] Compare hardwired and microprogrammed control units.
  - [ ] Trace control signals for a simple instruction.

- [ ] **5. Pipelining and parallel processing**
  - [ ] Instruction-level parallelism and pipeline stages.
  - [ ] Pipeline architecture and overlapping instruction execution.
  - [ ] Pipeline performance measures: latency, throughput, speedup, efficiency, ideal versus practical pipeline.
  - [ ] Pipeline hazards/stalls caused by instruction dependency and data dependency, as named in the curriculum.
  - [ ] Structural and control hazards as useful supporting concepts.
  - [ ] Methods to reduce stalls: forwarding/bypassing, scheduling, stalls, and branch handling at a conceptual level.
  - [ ] Numerical problems on pipeline speedup and stall penalties.
  - [ ] Parallel processing overview and distinction from pipelining.

- [ ] **6. RISC and CISC paradigms**
  - [ ] Reduced Instruction Set Computer (RISC) and Complex Instruction Set Computer (CISC).
  - [ ] Instruction complexity, instruction length, addressing modes, register use, control design.
  - [ ] Historical motivations and modern convergence.
  - [ ] Compare design trade-offs; avoid simplistic claims that one is always faster.

- [ ] **7. I/O transfer techniques**
  - [ ] Programmed I/O, interrupt-driven I/O, and Direct Memory Access (DMA).
  - [ ] Device controllers, status registers, buffering, and data transfer.
  - [ ] CPU overhead and throughput comparisons.
  - [ ] Explain the lifecycle of an I/O operation.

- [ ] **8. Memory organization**
  - [ ] Memory hierarchy: registers, cache, main memory, secondary storage.
  - [ ] Locality of reference: temporal and spatial.
  - [ ] Cache concepts: cache lines/blocks, hits, misses, hit ratio, miss penalty.
  - [ ] Direct-mapped, fully associative, and set-associative cache mapping.
  - [ ] Write-through versus write-back; write allocation policies.
  - [ ] Cache performance calculations and address breakdown exercises.
  - [ ] Virtual memory: virtual and physical address spaces, pages, frames, page tables, address translation, TLB, page faults.
  - [ ] Distinguish cache misses from page faults.

- [ ] **Part B – Operating systems**

- [ ] **9. Processes and process management**
  - [ ] Program versus process.
  - [ ] Process states and state-transition diagram.
  - [ ] Process Control Block (PCB): process identifiers, state, registers, scheduling and memory information.
  - [ ] Context switching and its overhead.
  - [ ] `fork()` and `exec()` system calls: conceptual behavior, process creation, replacement of process image.
  - [ ] Parent/child processes and process trees.
  - [ ] Threads: user-level and kernel-level concepts, benefits, and challenges.

- [ ] **10. Process scheduling**
  - [ ] Scheduling goals and criteria: CPU utilization, throughput, turnaround, waiting, response time, fairness.
  - [ ] Preemptive versus non-preemptive scheduling.
  - [ ] Scheduling algorithms as supporting context: FCFS, SJF/SRTF, priority, round robin, multilevel queues.
  - [ ] Gantt-chart construction and numerical calculation of waiting/turnaround times.
  - [ ] Scheduling trade-offs and starvation.

- [ ] **11. Concurrent processes and synchronization**
  - [ ] Concurrency, interleaving, race conditions, shared resources.
  - [ ] Critical-section problem and its requirements: mutual exclusion, progress, bounded waiting.
  - [ ] Process synchronization and atomicity.
  - [ ] Semaphores: binary/counting, wait and signal operations.
  - [ ] Monitors and condition synchronization.
  - [ ] Producer–consumer problem: bounded buffer, semaphore/monitor solution.
  - [ ] Other standard synchronization problems as practice examples.
  - [ ] Deadlock versus starvation and livelock.

- [ ] **12. Deadlocks**
  - [ ] Necessary conditions: mutual exclusion, hold-and-wait, no preemption, circular wait.
  - [ ] Resource Allocation Graph (RAG): processes, resource types, request and assignment edges.
  - [ ] Deadlock characterization and cycle interpretation.
  - [ ] Deadlock prevention by breaking necessary conditions.
  - [ ] Deadlock avoidance and safe states.
  - [ ] Banker’s Algorithm: data structures, safety algorithm, resource-request algorithm.
  - [ ] Work through numerical Banker’s Algorithm problems and show each iteration.
  - [ ] Compare prevention, avoidance, detection, and recovery.

- [ ] **13. Memory management**
  - [ ] Logical/virtual versus physical addresses.
  - [ ] Contiguous allocation and allocation techniques.
  - [ ] Fragmentation: internal and external.
  - [ ] Paging: pages, frames, page tables, address translation.
  - [ ] Page faults and their handling.
  - [ ] Page replacement algorithms: FIFO, Optimal, LRU, and other commonly taught variants as supplementary comparison.
  - [ ] Page-fault counting numericals; show reference string, frame state, and fault count at every step.
  - [ ] Thrashing and working-set intuition as supplementary context.

- [ ] **14. Numerical problem practice**
  - [ ] CPU execution-time and CPI calculations.
  - [ ] Pipeline timing, speedup, and stall calculations.
  - [ ] Cache hit/miss and average memory access time calculations.
  - [ ] Address translation and page-table calculations.
  - [ ] Scheduling Gantt charts and waiting/turnaround time.
  - [ ] Semaphore traces and synchronization state analysis.
  - [ ] Banker’s safety sequence and resource-request checks.
  - [ ] Page-replacement frame tables and page-fault counts.

- [ ] **15. Practical implementation/lab scope**

The curriculum specifies implementation of the above topics. Prepare exercises and implementation notes for:
  - [ ] Simple assembly/machine-program traces and datapath/control concepts.
  - [ ] Process creation and thread demonstrations.
  - [ ] Scheduling simulations.
  - [ ] Producer–consumer synchronization using semaphores or monitors.
  - [ ] Deadlock safety checking using Banker’s Algorithm.
  - [ ] Paging and page-replacement simulations.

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
