# C++ Learning Roadmap --- 12-Month Checklist

**Focus:** Modern C++, systems programming, backend engineering,
fintech, quantitative computing, and performance-sensitive applications.

Tick each item as you complete it.

## Phase 1 --- C++ Syntax and Memory Mechanics (Months 1--2)

### 1. C++ Fundamentals and Programming Basics

-   [ ] C++ evolution and language standards
-   [ ] Program structure: source/header files
-   [ ] Preprocessor directives and macros
-   [ ] Namespaces and scope
-   [ ] Input/output streams
-   [ ] Variables, constants, literals, and fundamental types
-   [ ] Type conversion
-   [ ] Operators and precedence
-   [ ] Conditionals and switch
-   [ ] Loops and range-based for
-   [ ] Functions, overloads, default arguments
-   [ ] Recursion
-   [ ] Function pointers
-   [ ] Lambda expressions and captures
-   [ ] constexpr and compile-time evaluation
-   [ ] noexcept basics

### 2. Object-Oriented Programming

-   [ ] Classes and objects
-   [ ] Constructors and destructors
-   [ ] Member initializer lists
-   [ ] Access specifiers
-   [ ] Static members
-   [ ] Const member functions and objects
-   [ ] Object lifetime
-   [ ] Encapsulation and abstraction
-   [ ] Inheritance
-   [ ] Polymorphism and virtual functions
-   [ ] Pure virtual functions and abstract classes
-   [ ] Virtual destructors
-   [ ] Composition versus inheritance
-   [ ] Rule of Zero, Three, and Five
-   [ ] Copy and move constructors/assignment
-   [ ] explicit, default, and delete
-   [ ] Friend functions and classes
-   [ ] Operator overloading
-   [ ] Class invariants
-   [ ] Immutable object design

### 3. Pointers and Memory Management

-   [ ] Stack, heap, static, and automatic storage
-   [ ] Raw pointers and references
-   [ ] Pointer arithmetic and arrays
-   [ ] Const pointers and pointers to const
-   [ ] Lvalue and rvalue references
-   [ ] new and delete
-   [ ] Memory leaks
-   [ ] Dangling pointers and references
-   [ ] Buffer overflows
-   [ ] Undefined behaviour
-   [ ] Alignment and padding
-   [ ] RAII
-   [ ] unique_ptr, shared_ptr, and weak_ptr
-   [ ] make_unique and make_shared
-   [ ] Ownership models and transfer
-   [ ] Circular references
-   [ ] Custom smart-pointer deleters

### 4. Modern C++17 and C++20

-   [ ] Value categories: lvalues, xvalues, prvalues
-   [ ] Move semantics
-   [ ] std::move and std::forward
-   [ ] Perfect forwarding
-   [ ] RVO and copy elision
-   [ ] string_view and span
-   [ ] optional, variant, and any
-   [ ] tuple and array
-   [ ] initializer_list
-   [ ] chrono and filesystem
-   [ ] Structured bindings
-   [ ] if constexpr and fold expressions
-   [ ] CTAD
-   [ ] constexpr, consteval, and constinit
-   [ ] Concepts
-   [ ] Ranges and views
-   [ ] Three-way comparison (\<=\>)
-   [ ] Modules: introductory concepts

### 5. Toolchain and Development Environment

-   [ ] GCC and Clang
-   [ ] Compiler flags and warnings
-   [ ] Debug and release builds
-   [ ] C++ standard selection
-   [ ] Compilation and linking
-   [ ] Static and dynamic libraries
-   [ ] CMake fundamentals, targets, and presets
-   [ ] clang-format and clang-tidy
-   [ ] GDB
-   [ ] AddressSanitizer and UBSan
-   [ ] MemorySanitizer: introduction
-   [ ] Static analysis
-   [ ] GoogleTest or Catch2

### Phase 1 practice projects

-   [ ] Command-line expense tracker
-   [ ] RAII resource-management class
-   [ ] Dynamic array implementation
-   [ ] Smart-pointer ownership exercise
-   [ ] CMake project with tests and sanitizers
-   [ ] File-processing application

## Phase 2 --- Data Structures, STL, and Predictable State (Months 3--4)

### 6. STL Fundamentals

-   [ ] STL architecture
-   [ ] Containers, iterators, and algorithms
-   [ ] Function objects and predicates
-   [ ] Generic programming
-   [ ] Function and class templates
-   [ ] Template specialization
-   [ ] Variadic templates: introduction
-   [ ] Iterator categories and invalidation

### 7. STL Containers

-   [ ] vector and array
-   [ ] deque, list, and forward_list
-   [ ] map and multimap
-   [ ] set and multiset
-   [ ] unordered_map and unordered_set
-   [ ] Hash functions and collisions
-   [ ] Load factor and rehashing
-   [ ] Flat associative containers
-   [ ] stack and queue adaptors
-   [ ] priority_queue and heaps

### 8. STL Algorithms and Iterators

-   [ ] sort, stable_sort, partial_sort, nth_element
-   [ ] lower_bound, upper_bound, binary_search
-   [ ] find and find_if
-   [ ] transform, copy, and copy_if
-   [ ] remove, remove_if, and erase-remove
-   [ ] replace, unique, and partition
-   [ ] accumulate, reduce, and count_if
-   [ ] Iterator types and adapters
-   [ ] Ranges and views

### 9. Complexity and Core Data Structures

-   [ ] Big-O, Big-Omega, and Big-Theta
-   [ ] Time and space complexity
-   [ ] Amortized complexity
-   [ ] Arrays and dynamic arrays
-   [ ] Linked lists
-   [ ] Stacks and queues
-   [ ] Hash tables
-   [ ] Trees and binary search trees
-   [ ] Balanced trees
-   [ ] Heaps
-   [ ] Tries
-   [ ] Graphs
-   [ ] Disjoint Set Union (DSU)

### 10. Cache Locality and Data-Oriented Design

-   [ ] CPU cache hierarchy and cache lines
-   [ ] Spatial and temporal locality
-   [ ] Pointer chasing and cache misses
-   [ ] Data-oriented design
-   [ ] Array of Structures versus Structure of Arrays
-   [ ] Alignment and padding
-   [ ] False sharing: introduction
-   [ ] Benchmarking data-layout choices

### 11. Deterministic State Engines

-   [ ] State transitions
-   [ ] Immutable and mutable state
-   [ ] Pure functions
-   [ ] Event-driven state
-   [ ] Commands and events
-   [ ] Validation and invariants
-   [ ] Financial state machines
-   [ ] Account and order lifecycle
-   [ ] Positions, cash, ledger, and reconciliation
-   [ ] Order-book fundamentals: bids and asks
-   [ ] Price-time priority
-   [ ] Limit and market orders
-   [ ] Matching and order-book levels
-   [ ] Best bid/ask, spread, and depth
-   [ ] Partial execution and cancellation
-   [ ] Deterministic matching engine
-   [ ] Unit, state-transition, invariant, and edge-case tests
-   [ ] Property-based testing: introduction
-   [ ] Deterministic replay and regression tests
-   [ ] Benchmarking state engines

### Phase 2 practice projects

-   [ ] Custom hash map
-   [ ] STL container benchmark suite
-   [ ] Transaction ledger
-   [ ] Deterministic order-book engine
-   [ ] Order matching engine
-   [ ] Cache-locality experiment and report

## Phase 3 --- Web Servers, Networking, and PostgreSQL (Months 5--8)

### 12. Linux and Systems Programming

-   [ ] Linux process model
-   [ ] Processes and threads
-   [ ] File descriptors
-   [ ] Filesystem and permissions
-   [ ] Signals and environment variables
-   [ ] System calls and errno
-   [ ] Essential Linux tools
-   [ ] C++ file and binary operations
-   [ ] mmap: introduction
-   [ ] POSIX file operations
-   [ ] RAII wrappers for system resources
-   [ ] Process management and IPC: introduction

### 13. Networking Fundamentals

-   [ ] OSI and TCP/IP models
-   [ ] IP addresses, ports, and sockets
-   [ ] TCP and UDP
-   [ ] DNS
-   [ ] TCP connection lifecycle
-   [ ] Blocking and non-blocking I/O
-   [ ] Network byte order
-   [ ] Network error handling

### 14. Socket Programming in C++

-   [ ] socket, bind, listen, accept, connect
-   [ ] send and recv
-   [ ] Partial reads and writes
-   [ ] Socket timeouts and options
-   [ ] Multi-client server design
-   [ ] Graceful connection shutdown

### 15. C++ Concurrency Fundamentals

-   [ ] std::thread and std::jthread
-   [ ] std::mutex
-   [ ] lock_guard and unique_lock
-   [ ] Condition variables
-   [ ] Futures and promises
-   [ ] std::async
-   [ ] Thread pools
-   [ ] Deadlocks and data races

### 16. Asynchronous I/O and Asio

-   [ ] Event loops
-   [ ] Completion handlers and callbacks
-   [ ] Futures and coroutines
-   [ ] co_await and co_return
-   [ ] Cancellation and timeouts
-   [ ] Backpressure and work queues
-   [ ] Asio io_context
-   [ ] Asio TCP and UDP
-   [ ] Acceptors and async connect/read/write
-   [ ] Timers and strands
-   [ ] Handler/object lifetime
-   [ ] Error codes and composed operations

### 17. HTTP and Web Services

-   [ ] HTTP request/response structure
-   [ ] Methods, status codes, headers
-   [ ] Query parameters and bodies
-   [ ] Content types and JSON
-   [ ] Keep-alive
-   [ ] HTTP/1.1 and HTTP/2 overview
-   [ ] TLS fundamentals
-   [ ] Routing and parsing
-   [ ] Serialization
-   [ ] Middleware and validation
-   [ ] Error handling and logging
-   [ ] Configuration and API versioning
-   [ ] Health endpoints

### 18. C++ Web Frameworks

-   [ ] Evaluate Crow
-   [ ] Evaluate Drogon
-   [ ] Evaluate uWebSockets
-   [ ] Select one framework for deeper study
-   [ ] Framework architecture and routing
-   [ ] Handlers and async processing
-   [ ] Dependency management and middleware
-   [ ] Connection management
-   [ ] Framework benchmarks

### 19. WebSockets and Real-Time Communication

-   [ ] WebSocket protocol
-   [ ] HTTP upgrade handshake
-   [ ] Persistent bidirectional communication
-   [ ] Framing
-   [ ] Ping/pong
-   [ ] Connection lifecycle and reconnection
-   [ ] Heartbeats
-   [ ] Real-time order-book updates
-   [ ] Subscriptions and broadcasting

### 20. Serialization and Service Communication

-   [ ] nlohmann/json
-   [ ] JSON schema validation
-   [ ] Missing and optional fields
-   [ ] Serialization performance
-   [ ] Protobuf fundamentals
-   [ ] Scalar, repeated, nested, enum, and optional fields
-   [ ] Protobuf wire format
-   [ ] Schema evolution and compatibility
-   [ ] gRPC fundamentals
-   [ ] Unary, server-streaming, and bidirectional RPC
-   [ ] Generated C++ code
-   [ ] Deadlines, cancellation, and status codes
-   [ ] Interceptors
-   [ ] TLS and authentication
-   [ ] REST versus gRPC

### 21. PostgreSQL and C++ Integration

-   [ ] Relational database fundamentals
-   [ ] Primary/foreign keys and constraints
-   [ ] PostgreSQL data types
-   [ ] Normalization, indexes, joins, and views
-   [ ] Transactions and ACID
-   [ ] Isolation levels
-   [ ] libpq and libpqxx
-   [ ] Connections and query execution
-   [ ] Parameterized queries and prepared statements
-   [ ] Query results and type mapping
-   [ ] Exception handling and cleanup
-   [ ] Connection pooling
-   [ ] Commit and rollback
-   [ ] Transaction anomalies and deadlocks
-   [ ] Retry strategies and idempotency
-   [ ] Connection failures and timeouts
-   [ ] Migrations and schema versioning
-   [ ] EXPLAIN and query plans
-   [ ] Index types, composite and partial indexes
-   [ ] Batch inserts
-   [ ] Round-trip and serialization latency

### 22. Backend Architecture and Performance

-   [ ] Layered architecture
-   [ ] Modular monolith and service-oriented architecture
-   [ ] Dependency inversion and interface design
-   [ ] Error propagation
-   [ ] Configuration, logging, and tracing
-   [ ] Graceful shutdown
-   [ ] Latency, throughput, and concurrency
-   [ ] Connection pooling and batching
-   [ ] Serialization costs
-   [ ] Memory profiling
-   [ ] Load testing and benchmarking
-   [ ] C++ versus Node.js/NestJS

### Phase 3 practice projects

-   [ ] Multi-client TCP server
-   [ ] Asynchronous HTTP/JSON service
-   [ ] WebSocket broadcaster
-   [ ] PostgreSQL-backed transaction API
-   [ ] gRPC service
-   [ ] C++ versus NestJS backend benchmark

## Phase 4 --- Quant and Fintech Systems Foundations (Months 9--12)

### 23. Advanced Concurrency and Synchronization

-   [ ] C++ memory model
-   [ ] Data races and concurrent undefined behaviour
-   [ ] Visibility and happens-before
-   [ ] Sequenced-before and synchronizes-with
-   [ ] Compiler/CPU reordering
-   [ ] Atomic operations: load/store
-   [ ] Read-modify-write, fetch_add, and exchange
-   [ ] Compare-and-swap: weak and strong CAS
-   [ ] Lock-free and wait-free concepts
-   [ ] Atomic flags
-   [ ] Relaxed, consume, acquire, release, acq_rel, and seq_cst
-   [ ] Release sequences and memory-ordering mistakes
-   [ ] False sharing and cache-line contention
-   [ ] alignas and hardware_destructive_interference_size
-   [ ] Thread-local storage
-   [ ] Benchmarking synchronization

### 24. Lock-Free Data Structures and Queues

-   [ ] FIFO and producer-consumer models
-   [ ] SPSC, MPSC, SPMC, and MPMC
-   [ ] Bounded and unbounded queues
-   [ ] Ring buffers
-   [ ] Lock-based versus lock-free design
-   [ ] Atomic indices and head/tail management
-   [ ] Memory ordering and slot ownership
-   [ ] Full/empty detection
-   [ ] ABA problem and CAS loops
-   [ ] Memory reclamation
-   [ ] Hazard pointers: introduction
-   [ ] Epoch-based reclamation: introduction
-   [ ] Allocation-free processing and preallocation
-   [ ] Object pools and memory reuse
-   [ ] Branch prediction and misprediction
-   [ ] Data locality
-   [ ] Reducing virtual dispatch/logging overhead
-   [ ] Batching

### 25. Numerical Computing and Financial Arithmetic

-   [ ] Integer and floating-point representation
-   [ ] IEEE 754
-   [ ] Precision and rounding
-   [ ] Error accumulation
-   [ ] Overflow and underflow
-   [ ] Numerical stability and deterministic arithmetic
-   [ ] Fixed-point and decimal arithmetic
-   [ ] Scaled integers and precision/scale
-   [ ] Rounding modes and overflow handling
-   [ ] Currency minor units
-   [ ] Multi-currency and FX arithmetic
-   [ ] Financial ledger
-   [ ] Double-entry bookkeeping: debit and credit
-   [ ] Immutable ledger entries and invariants
-   [ ] Transaction atomicity and idempotency
-   [ ] Reversals, audit trails, and reconciliation

### 26. Quantitative Finance

-   [ ] Probability and random variables
-   [ ] Probability distributions
-   [ ] Expected value, variance, and standard deviation
-   [ ] Covariance and correlation
-   [ ] Conditional probability and sampling
-   [ ] Law of Large Numbers and Central Limit Theorem
-   [ ] Numerical approximation
-   [ ] Equities, bonds, futures, options, and FX
-   [ ] Market participants and microstructure
-   [ ] Bid/ask, spread, liquidity, and depth
-   [ ] Order types
-   [ ] Time value of money
-   [ ] Discounting, compounding, and returns
-   [ ] Volatility
-   [ ] Value at Risk and Expected Shortfall
-   [ ] Exposure and risk sensitivity
-   [ ] Option pricing, Black-Scholes, and Greeks
-   [ ] Monte Carlo simulation
-   [ ] Random number generation and seeds
-   [ ] Distributions and sampling strategies
-   [ ] Estimation and confidence intervals
-   [ ] Variance reduction
-   [ ] Option pricing and portfolio-risk simulation
-   [ ] Convergence analysis

### 27. Market Data Engineering and Replay

-   [ ] Tick and OHLCV data
-   [ ] Order-book snapshots and updates
-   [ ] Trade and quote events
-   [ ] Timestamps and event versus processing time
-   [ ] Sequence numbers
-   [ ] Out-of-order, duplicate, and missing events
-   [ ] Market-data feed architecture
-   [ ] TCP and WebSocket feeds
-   [ ] Binary/JSON parsing and schema validation
-   [ ] Normalization and timestamp handling
-   [ ] Persistence and backpressure
-   [ ] Recording and historical storage
-   [ ] Deterministic replay and speed control
-   [ ] Time-based replay and event ordering
-   [ ] Checkpoints and state reconstruction
-   [ ] Order-book reconstruction
-   [ ] Replay correctness and performance

### 28. Profiling and Benchmarking

-   [ ] Microbenchmarks and macrobenchmarks
-   [ ] Benchmark design and warm-up
-   [ ] Repeated measurements and noise
-   [ ] CPU frequency and system-load effects
-   [ ] Compiler optimizations and reproducibility
-   [ ] Google Benchmark
-   [ ] Linux perf stat, record, and report
-   [ ] CPU cycles and instructions
-   [ ] Cache and branch statistics
-   [ ] Context switches and CPU utilization
-   [ ] Flamegraphs and call-stack profiling
-   [ ] Latency versus throughput
-   [ ] Average latency limitations
-   [ ] p50, p90, p95, p99, and p99.9
-   [ ] Latency histograms
-   [ ] Warm/cold cache tests
-   [ ] Queueing effects
-   [ ] Network, database, and serialization latency
-   [ ] End-to-end latency decomposition

### Phase 4 practice projects

-   [ ] SPSC ring buffer
-   [ ] Mutex versus atomic queue benchmark
-   [ ] Fixed-point financial ledger
-   [ ] Monte Carlo option pricer
-   [ ] Market-data recording and replay system
-   [ ] Order-book profiling exercise
-   [ ] Latency measurement and analysis report

## Monthly Milestones

-   [ ] **Month 1: C++ syntax, OOP, and toolchain; build a small CMake
    application with tests.**
-   [ ] **Month 2: Memory management, RAII, and modern C++; build a
    resource-safe application.**
-   [ ] **Month 3: STL containers, algorithms, and iterators; create a
    container benchmark suite.**
-   [ ] **Month 4: Complexity, cache locality, and state machines; build
    a deterministic order book or ledger.**
-   [ ] **Month 5: Linux systems programming and sockets; build a
    multi-client TCP server.**
-   [ ] **Month 6: Asynchronous networking and HTTP; build an HTTP/JSON
    service.**
-   [ ] **Month 7: WebSockets, serialization, and gRPC; build a
    streaming service.**
-   [ ] **Month 8: PostgreSQL and backend architecture; build a
    database-backed backend.**
-   [ ] **Month 9: Advanced concurrency and atomics; implement a
    concurrent queue.**
-   [ ] **Month 10: Financial arithmetic and quantitative foundations;
    build a fixed-point ledger and Monte Carlo engine.**
-   [ ] **Month 11: Market-data engineering and replay; build a
    market-data replay system.**
-   [ ] **Month 12: Profiling and performance analysis; deliver a
    benchmarked low-latency trading prototype.**

## Capstone Projects

### 1. Financial Ledger and Transaction Engine

-   [ ] Fixed-point financial arithmetic
-   [ ] Double-entry bookkeeping
-   [ ] Transaction validation and ledger invariants
-   [ ] PostgreSQL integration
-   [ ] Deterministic state transitions

### 2. C++ Limit Order Book and Matching Engine

-   [ ] Price-time priority
-   [ ] Order matching
-   [ ] Partial fills
-   [ ] Cancellation and modification
-   [ ] Correctness tests and performance benchmarks

### 3. Market Data Ingestion and Replay System

-   [ ] TCP or WebSocket ingestion
-   [ ] Market-data normalization
-   [ ] Ring buffer
-   [ ] Event recording
-   [ ] Deterministic replay
-   [ ] Latency and throughput measurement

### 4. Quantitative Pricing and Risk Engine

-   [ ] Monte Carlo simulation
-   [ ] Option pricing
-   [ ] Portfolio-risk calculations
-   [ ] Numerical stability
-   [ ] Reproducible tests and benchmarks

### 5. High-Performance C++ Backend

-   [ ] HTTP endpoints
-   [ ] WebSocket communication
-   [ ] PostgreSQL integration
-   [ ] Asynchronous processing
-   [ ] Connection pooling
-   [ ] Benchmark against Node.js/NestJS

## Mastery Checkpoints

### Phase 1 --- Language and Memory

-   [ ] Explain object lifetime and storage duration
-   [ ] Explain ownership, RAII, and move semantics
-   [ ] Identify common memory-safety errors
-   [ ] Build and test a modern C++ application

### Phase 2 --- Data and State

-   [ ] Select suitable STL containers for a problem
-   [ ] Analyse time, space, and amortized complexity
-   [ ] Explain cache-locality trade-offs
-   [ ] Implement and test deterministic state transitions

### Phase 3 --- Services and Databases

-   [ ] Build a C++ network service
-   [ ] Explain synchronous and asynchronous I/O
-   [ ] Build and test an HTTP or WebSocket service
-   [ ] Integrate PostgreSQL safely
-   [ ] Explain service architecture and performance trade-offs

### Phase 4 --- Quant and Performance

-   [ ] Explain concurrency and memory-ordering fundamentals
-   [ ] Implement and benchmark a concurrent data structure
-   [ ] Use fixed-point arithmetic for financial values
-   [ ] Implement and validate a quantitative algorithm
-   [ ] Record and replay market data deterministically
-   [ ] Measure tail latency and profile bottlenecks

## Completion Notes

-   **Start date:**
-   **Target completion date:**
-   **Current phase/module:**
-   **Next topic to study:**
-   **Notes / blockers:**
