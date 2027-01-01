# Deterministic State Engines

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** A state engine is a machine whose entire condition at any moment is written down in one place (its state), and which changes that condition only by following fixed rules when something happens (an event). "Deterministic" means that the rules leave no room for luck: give the same starting state and the same sequence of events and you always get the same result, today, tomorrow and on another computer. Banks, exchanges and games rely on this property, because a system whose history can be *replayed exactly* can be audited, debugged, tested and trusted.

**Scope.** This is topic 11 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the twenty bullets of "Deterministic State Engines": state transitions; immutable and mutable state; pure functions; event-driven state; commands and events; validation and invariants; financial state machines; account and order lifecycle; positions, cash, ledger and reconciliation; order-book fundamentals (bids and asks); price-time priority; limit and market orders; matching and order-book levels; best bid/ask, spread and depth; partial execution and cancellation; the deterministic matching engine; unit, state-transition, invariant and edge-case tests; an introduction to property-based testing; deterministic replay and regression tests; and benchmarking state engines. It builds on topic 9 (maps, queues and deques, which implement order books) and topic 10 (why flat, predictable data helps), and it uses the `std::variant`, `std::optional` and `enum class` features of topics 4 and 6. Everything is a simplified *educational model*: amounts are integers (cents, or price ticks), there is one instrument, one thread and no fees, and the programs illustrate the ideas; they are not a production exchange, a trading strategy or financial advice. All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, x86-64 Linux) and run; their outputs are exactly reproducible, as the topic demands. Material beyond the syllabus (market data feeds, order types such as stop orders, concurrency) is marked *(supplementary)*.

---

## 1. Introduction and Overview

**What the topic is about.** How to build software whose behaviour is a precise, repeatable function of its inputs. The first half is general: state machines, immutable versus mutable data, pure functions, events and commands, and the validation of invariants. The second half applies the method to finance: accounts and orders as state machines, a double-entry ledger with positions, cash and reconciliation, and the core of a trading venue, the limit order book with price-time priority, limit and market orders, matching, best bid and ask, spread, depth, partial execution and cancellation.

**Why it matters.** Systems that handle money must be correct, auditable and reproducible. If every change is the result of a recorded event applied by a deterministic rule, then the current state can be rebuilt from the record, a disputed outcome can be replayed and explained, and a bug can be reproduced on demand. The same structure underlies databases (write-ahead logs), version control, game networking and distributed consensus.

**The problem it addresses.** Ordinary programs accumulate hidden state (global variables, the clock, random numbers, iteration order of hash tables, thread timing), which makes bugs hard to reproduce and results hard to trust. A deterministic state engine replaces these with explicit state, explicit inputs and pure transition rules.

**Relevance within the subject.** It connects data structures (topic 9) to a complete application domain, exercises classes and invariants (topic 2), sum types with `std::variant` (topic 4) and exact integer arithmetic, and it is the conceptual preparation for later topics on concurrency and systems design.

**Prerequisites.** Classes and invariants, `enum class`, `std::variant` and `std::optional`, `std::map`, `std::deque` and `std::vector` (topics 2, 4, 7 and 9), integer arithmetic.

**Major components.**

```mermaid
flowchart TD
    T["Deterministic State Engines"] --> F["Foundations"]
    T --> C["Correctness"]
    T --> M["Money"]
    T --> O["Order book"]
    T --> V["Verification"]
    F --> F1["State transitions"]
    F --> F2["Immutable and mutable state"]
    F --> F3["Pure functions"]
    F --> F4["Event-driven state"]
    C --> C1["Commands and events"]
    C --> C2["Validation and invariants"]
    M --> M1["Financial state machines"]
    M --> M2["Account and order lifecycle"]
    M --> M3["Positions, cash, ledger, reconciliation"]
    O --> O1["Bids and asks"]
    O --> O2["Price-time priority"]
    O --> O3["Limit and market orders"]
    O --> O4["Matching and levels"]
    O --> O5["Best bid/ask, spread, depth"]
    O --> O6["Partial execution, cancellation"]
    O --> O7["Deterministic matching engine"]
    V --> V1["Unit, transition, invariant, edge-case tests"]
    V --> V2["Property-based testing"]
    V --> V3["Replay and regression tests"]
    V --> V4["Benchmarking"]
```

*Figure 1. Topic hierarchy. Foundations and correctness are general techniques; money and the order book are the application; verification is how the engine is shown to be correct and fast.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 State transitions

**Definition.** A **finite-state machine** (FSM) consists of a finite set of **states** $S$, a set of **inputs** (events) $I$, an initial state $s_0$, and a **transition function** $\delta : S \times I \to S$ giving the next state. It is **deterministic** if $\delta$ is a function: each (state, input) pair has exactly one outcome. A **transition** is one application of $\delta$, written $s \xrightarrow{i} s'$.

**Intuition.** A board game with a single token: the token sits on one square (the state), a die roll or a card (the input) tells you where it moves, and the rules book (the transition table) never says "it depends on your mood".

**Purpose and significance.** It makes the possible behaviours of a system explicit and finite: one can list every state and every allowed move, prove that forbidden ones cannot occur, and test the whole table. Protocols, parsers, user interfaces, order lifecycles and game characters are state machines.

**Detailed explanation.** The state captures everything that matters about the past: to decide the future it is enough to know the current state and the next input (the *Markov* property of the machine). Two standard implementations appear in Program 1. The **table-driven** machine stores $\delta$ as an array indexed by state and input: the turnstile has two states (`Locked`, `Unlocked`) and two inputs (`Coin`, `Push`), so the table has $2 \times 2 = 4$ cells; the run `Push, Coin, Coin, Push, Push` produces `Locked, Unlocked, Unlocked, Locked, Locked`. The **variant-based** machine makes each state a type that can carry its own data: `Idle`, `Running{ticks}`, `Done{total}`. An event that is not meaningful in a state leaves it unchanged (`tick` in `Idle` does nothing; in `Done` the machine stays `Done(2)`). The designer must decide what an *illegal* input does: ignore it, reject it with an error, or treat it as a defect; for financial systems the rule is to reject explicitly and record the rejection (Section 2.5). Variations: a **Moore** machine produces output depending on the state only, a **Mealy** machine on the state and the input. Large systems suffer **state explosion** (the number of states multiplies when independent machines are combined); hierarchical and parallel state charts *(supplementary)* tame it.

**Types and classifications.**

| Kind | Transition | Example |
|---|---|---|
| Deterministic FSM (DFA) | one next state per (state, input) | turnstile, order lifecycle |
| Nondeterministic FSM *(supplementary)* | several possible next states | regular-expression engines |
| Moore | output depends on state | traffic light |
| Mealy | output depends on state and input | parser emitting tokens |
| Extended FSM | state plus variables | order with `filled` quantity |

| Representation | Idea | Strength | Weakness |
|---|---|---|---|
| Transition table | array $\delta[s][i]$ | complete, testable, fast | sparse for large machines |
| `switch` on state | code per state | readable, flexible guards | easy to forget a case |
| `std::variant` of states | type per state with data | illegal data unrepresentable | more boilerplate |
| State pattern (objects) | virtual class per state | open for new states | indirection |

**Formulation.** The run of a machine on an input sequence $i_1, \dots, i_n$ is the left fold
$$s_k = \delta(s_{k-1}, i_k), \qquad s_n = \delta^*(s_0, i_1 \cdots i_n).$$
*Legend:* $s_0$ the initial state, $i_k$ the $k$-th input, $s_k$ the state after it. *Meaning:* the final state is obtained by applying the transition function step by step. *Reasoning:* each step depends only on the previous state and the current input. *Assumptions:* $\delta$ is a total function (every pair has a defined outcome, possibly "unchanged" or "rejected"). *Use:* specifying, testing and replaying machines. *Example:* turnstile, $s_0 = \text{Locked}$, inputs `Coin, Push`: $s_1 = \text{Unlocked}$, $s_2 = \text{Locked}$.

**Short example.**

```text
state Locked:   Coin -> Unlocked    Push -> Locked
state Unlocked: Coin -> Unlocked    Push -> Locked
```

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> Locked
    Locked --> Unlocked: Coin
    Locked --> Locked: Push
    Unlocked --> Unlocked: Coin
    Unlocked --> Locked: Push
```

*Figure 2. State diagram of the turnstile of Program 1. Circles are states, arrows are transitions labelled with the input; the arrow from `[*]` marks the initial state.*

**Practical relevance.** Network protocols (TCP connection states), UI flows, parsers, game AI, and, in this topic, the lifecycles of orders and accounts.

### 2.2 Immutable and mutable state

**Definition.** **Mutable** state can be changed in place after creation (`a.balance += 100`). **Immutable** state cannot: a change produces a *new* value and leaves the old one untouched (`b = with_deposit(a, 100)`), so every earlier version remains valid.

**Intuition.** A whiteboard that is erased and rewritten (mutable) versus a stack of dated sheets where each new sheet is a fresh copy with the change applied (immutable). The whiteboard is cheap, but what it said yesterday is gone; the stack is a free history.

**Purpose and significance.** Immutability removes a class of bugs (unexpected changes by a distant piece of code, data races between threads, partially applied updates), allows safe sharing, and makes replay, undo and auditing natural. Mutation is faster and uses less memory, and is the normal choice inside a tight, single-owner loop.

**Detailed explanation.** In Program 2, `apply(const Account&, const Event&)` returns a new `Account`; the old one is unchanged (`a0` stayed at balance 0, version 0 while `a1` had 10 000, version 1). `apply_in_place(Account&, const Event&)` performs the same computation by modification and gives the same final state (the program confirmed both results hash equally). The practical compromise in C++: keep the *interface* value-like (functions take `const&` and return values), and let the implementation mutate a private copy (copy, modify, return; the compiler elides or moves most copies). `const` references express the promise; `const` members and deep immutability need care, since a `const std::vector<T*>` still allows the pointed-to objects to change. **Persistent data structures** *(supplementary)* share unchanged parts between versions to make "copy" cheap. Mutable state is confined to **owned** locations: one writer, clear lifetime, and changes only through a small set of functions that keep the invariants (Section 2.6).

**Types and classifications.**

| Style | Update | History | Thread safety | Cost |
|---|---|---|---|---|
| Fully mutable | in place | lost | needs locks | lowest |
| Copy-on-write *(supplementary)* | copy when shared | partly kept | good | low to moderate |
| Immutable values | new value each time | all versions kept | inherent | copy or sharing cost |
| Event log + derived state | append events, recompute | complete | good | replay cost |

| C++ tool | What it guarantees |
|---|---|
| `const T&` parameter | callee cannot modify the argument |
| `const` member function | does not modify `*this` (except `mutable` members) |
| Pass and return by value | caller's object untouched |
| `std::move` | transfers ownership cheaply when the source is no longer needed |

**Formulation.** A state update as a function versus as a command on a variable:
$$s' = f(s, e)\ \ (\text{immutable}) \qquad \text{versus} \qquad s \leftarrow f(s, e)\ \ (\text{mutable}).$$
*Legend:* $s$ the old state, $e$ the event, $f$ the update rule, $s'$ the new state. *Meaning:* both compute the same next state; the first keeps $s$ alive, the second overwrites it. *Reasoning:* the mathematical content is identical; the difference is what else can still see $s$. *Assumptions:* $f$ is pure (Section 2.3). *Use:* choosing the interface; the history property follows for free in the first form. *Example:* Program 2: `apply(a0, e0)` returns $a_1$ with balance 10 000 while $a_0$ still reads 0.

**Short example.**

```text
Account a1 = apply(a0, deposit);   // a0 is still valid
apply_in_place(a, deposit);        // the old balance is gone
```

**Visual representation.**

```mermaid
flowchart LR
    s0["state v0: balance 0"] -->|"dep 10000"| s1["state v1: 10000"]
    s1 -->|"wd 2500"| s2["state v2: 7500"]
    s2 -->|"dep 700"| s3["state v3: 8200"]
    s3 -->|"wd 1200"| s4["state v4: 7000"]
```

*Figure 3. Immutable updates form a chain of versions; every state remains available, so the state "after two events" (7500, version 2) is simply `s2`.*

**Practical relevance.** Audit trails, undo and redo, concurrent readers that never see half-updated data, and the functional core of an engine.

### 2.3 Pure functions

**Definition.** A **pure function** (i) returns the same result for the same arguments and (ii) has no **side effects**: it does not modify anything outside itself, and does not read hidden state (globals, clock, random generator, files, network). A function with this property is **referentially transparent**: a call can be replaced by its value without changing the program.

**Intuition.** A vending machine that always gives the same item for the same coins, versus one that also reads the time of day, remembers how many people used it, and sometimes eats the coin. The first is predictable and can be tested by a table of cases.

**Purpose and significance.** Purity is what makes replay deterministic: a state engine whose transition function is pure gives the same results every time. Pure functions are also easy to test (no set-up), to cache, to reorder and to run in parallel.

**Detailed explanation.** In Program 2, `apply` reads only its two arguments and returns a value: pure. `fee_pure(amount)` returns 50 for 5000 every time, whereas `fee_impure` reads and increments a global call counter and returned 50, then 51, for identical calls: the result depends on how many times it was called before. Sources of impurity to remove from a transition function: global or static variables, the current time (`std::chrono::system_clock::now()`), random numbers, I/O, data-dependent iteration order of `unordered_map`, reading uninitialised memory, and thread interleavings. The remedy is **dependency injection**: pass the time, the random seed or the next identifier in as an argument (or as part of the state), so that the function is pure relative to its inputs and a recording of the inputs reproduces the run. In C++ purity is a discipline, not a keyword: `const` parameters and the absence of non-local access are what to check (`constexpr` functions are pure by construction at compile time). Purity does not mean "no allocation" or "no local mutation": a pure function may use local variables and loops inside.

**Types and classifications.**

| Kind of function | Same input gives same output | Side effects | Example |
|---|---|---|---|
| Pure | yes | none | `apply(state, event)` |
| Reads hidden state | no | none | `fee_impure` (reads a global counter) |
| Has side effects | yes or no | yes | `apply_in_place`, printing, logging |
| Non-deterministic | no | maybe | `rand()`, `now()` |

| Impurity | Why it breaks replay | Injection |
|---|---|---|
| Clock | different time on each run | pass a timestamp from the event |
| Random numbers | different values | pass the seed or the value |
| Generated identifiers | different ids | take ids from a deterministic counter in the state |
| Unordered iteration | different order | use an ordered container or sort |
| Floating-point environment | rounding differences | use integers |

**Formulation.** Purity as an equation, and the replay property it enables:
$$f(x) = f(x)\ \text{always},\qquad \text{state}_n = f(\dots f(f(s_0, e_1), e_2) \dots, e_n) .$$
*Legend:* $f$ the transition function, $e_k$ recorded events, $s_0$ the initial state. *Meaning:* the left part says a call has a single value; the right part says the state is a deterministic function of the event sequence. *Reasoning:* by induction on $n$, if $f$ depends only on its arguments each $s_k$ is determined by $s_{k-1}$ and $e_k$. *Assumptions:* $f$ pure and total. *Use:* replay, testing by example tables, caching. *Example:* two replays of the same four events both gave balance 7000, version 4 (Program 2).

**Short example.**

```text
pure:   fee(amount) = amount / 100
impure: fee(amount) = amount / 100 + counter++   // hidden state
```

**Visual representation.**

```mermaid
flowchart LR
    S["state"] --> F["pure f"]
    E["event"] --> F
    F --> N["new state"]
    X["clock, random, globals"] -.->|"not allowed"| F
```

*Figure 4. A pure transition function sees only its two inputs (state and event) and produces only its output; everything else is injected through them.*

**Practical relevance.** Unit tests without mocks, reproducible simulations and backtests, caches and memoisation, safe parallelism, and audit and dispute replay.

### 2.4 Event-driven state

**Definition.** In an **event-driven** design the state of the system changes only in response to **events**, immutable records of things that happened, processed by handlers. In **event sourcing** the sequence of events (the **event log**) is the primary record, and the current state is a **projection** derived by folding the events.

**Intuition.** A bank statement: it lists deposits and withdrawals in order; the balance at any date is found by adding up the lines up to that date. The statement (the log) is the truth; the balance (the state) is a convenient summary that can always be recomputed.

**Purpose and significance.** The log gives a complete audit trail, exact replay (for bugs, disputes and recovery), time travel (the state at any earlier moment) and the ability to build several different views from the same history. It pairs naturally with pure transition functions.

**Detailed explanation.** The processing loop is: take the next event, apply `evolve(state, event)` to obtain the next state, repeat. Program 3 keeps only the log as stored data: after accepting four commands the log holds four events; rebuilding the state from the log alone gave the same balance, open flag and version as the live state. Because replaying a long log is slow, the engine can store **snapshots** (the state after event $k$) and recompute only the **tail**: snapshot after two events plus the last two events equalled the full replay. The event log is **append-only**: events are never edited; a mistake is corrected by a new compensating event. Each event gets a monotonically increasing **sequence number**, the basis of ordering, idempotent processing and recovery. Costs: queries on the current state need a maintained projection, the log grows without bound (archive, snapshot), and the event format must be versioned carefully because old events stay forever. Event handlers must not depend on the wall clock or on other hidden inputs (Section 2.3): the timestamp is *data in the event*.

**Types and classifications.**

| Approach | Stored as truth | State | Replay |
|---|---|---|---|
| State-only (CRUD) | current state | primary | impossible |
| Event sourcing | event log | derived projection | exact |
| Log + snapshots | log and periodic snapshots | snapshot + tail | fast |
| Command log *(supplementary)* | commands (inputs) | derived by re-deciding | exact if deciding is pure |

| Element | Role | Property |
|---|---|---|
| Event | fact that happened | immutable, past tense |
| Sequence number | position in the log | strictly increasing |
| Handler / `evolve` | applies one event | pure, total |
| Projection | state or view built from events | rebuildable |
| Snapshot | saved state at sequence $k$ | speeds up recovery |

**Formulation.** The state as a fold of the log, and recovery from a snapshot:
$$s_n = \operatorname{fold}(\text{evolve}, s_0, [e_1, \dots, e_n]), \qquad s_n = \operatorname{fold}(\text{evolve}, s_k, [e_{k+1}, \dots, e_n]).$$
*Legend:* $s_0$ empty initial state, $s_k$ snapshot after $k$ events, $e_j$ the $j$-th event. *Meaning:* the state is the result of applying all events in order; starting from a snapshot only the later ones are needed. *Reasoning:* the fold is associative in the sense that $\text{fold}$ over the first $k$ events followed by the rest equals the fold over all (it is the same sequential application). *Assumptions:* `evolve` pure; same event order. *Use:* replay, recovery, auditing. *Example:* Program 3: snapshot after 2 events plus the 2 remaining events gave balance 0, version 4, equal to the full replay.

**Short example.**

```text
log: [Deposited 5000, Withdrawn 1200, Withdrawn 3800, Closed]
state = fold(evolve, empty, log) -> balance 0, closed, version 4
```

**Visual representation.**

```mermaid
flowchart LR
    C["command"] --> D["decide(state, command)"]
    D -->|"events"| L[("event log (append only)")]
    L --> E["evolve(state, event)"]
    E --> S["current state"]
    S --> D
```

*Figure 5. The event-sourcing loop: a command is decided against the current state, the resulting events are appended to the log, and evolving the state by those events produces the next state. The log alone can rebuild the state.*

**Practical relevance.** Banking and trading back-ends, audit logs, databases (write-ahead log), version control, multiplayer-game lockstep, and debugging by replay.

### 2.5 Commands and events

**Definition.** A **command** is a *request* to do something, phrased in the imperative (`Withdraw 1200`); it may be **rejected**. An **event** is a *fact* that has happened, phrased in the past tense (`Withdrawn 1200`); it is recorded and can never be rejected or undone, only compensated by a later event.

**Intuition.** Asking the waiter for a steak is a command; the waiter may say the kitchen is out of steak. "The steak was served" is an event: it happened, it goes on the receipt.

**Purpose and significance.** Separating the two puts all decisions and validation in one place (the decision of whether a command is allowed) and keeps the history clean: the log contains only things that really happened, so replaying it needs no validation and cannot fail.

**Detailed explanation.** The engine of Program 3 has two pure functions. `decide(state, command)` checks the command against the current state and returns either a list of events or a reason for refusal; `evolve(state, event)` applies an accepted event and cannot fail. Eight commands produced four events: `deposit 5000` gave `Deposited(5000)`, `withdraw 1200` gave `Withdrawn(1200)`, `withdraw 9000` was rejected (insufficient funds), `deposit -5` was rejected (non-positive amount), the first `close` was rejected (balance not zero), `withdraw 3800` gave `Withdrawn(3800)`, the second `close` gave `Closed`, and `deposit 100` was rejected (account closed). Rejections are *not* events in the account's log (they changed nothing); a real system records them in a separate audit or reject log for diagnosis. One command may yield several events or none. Commands carry the *intent and inputs*; events carry the *outcome and every value needed to replay it* (for example the price actually executed, not just the price requested). Good events are small, immutable and versioned. **Idempotency**: if a command is delivered twice (network retry), the engine must not apply it twice; a unique command identifier stored with the state, or in the event, allows the second delivery to be recognised and ignored.

**Types and classifications.**

| Aspect | Command | Event |
|---|---|---|
| Tense | imperative (`PlaceOrder`) | past (`OrderPlaced`) |
| Can be refused | yes | no |
| Stored in the log | optional (separately) | yes, always |
| Produced by | users, other systems | the engine's decision |
| Count per action | one | zero, one or many |
| Validation | performed by `decide` | none (already decided) |

| Outcome of `decide` | Log | State |
|---|---|---|
| Accepted, one event | one event appended | changed once |
| Accepted, several events | all appended atomically | changed several times |
| Rejected | nothing (reject log aside) | unchanged |
| Duplicate command id | nothing | unchanged (idempotent) |

**Formulation.** The two functions and their composition:
$$\text{decide}: S \times C \to E^{*} \cup \text{Error}, \qquad \text{evolve}: S \times E \to S, \qquad s' = \operatorname{fold}(\text{evolve}, s, \text{decide}(s, c)).$$
*Legend:* $S$ states, $C$ commands, $E^{*}$ sequences of events. *Meaning:* a command is turned into events (or an error) by looking at the state; the events are folded into the state. *Reasoning:* all business rules live in `decide`, and `evolve` only records consequences, so that replay never re-checks rules that may have changed since. *Assumptions:* `decide` reads only its arguments. *Use:* structuring any transactional engine. *Example:* `decide(balance 3800, Withdraw 3800)` returns `[Withdrawn 3800]` and `evolve` sets the balance to 0.

**Short example.**

```text
Withdraw{9000}, balance 3800 -> Error: insufficient funds
Withdraw{3800}, balance 3800 -> [Withdrawn{3800}]
```

**Visual representation.**

```mermaid
sequenceDiagram
    participant U as User
    participant E as Engine
    participant L as Event log
    U->>E: Command Withdraw 9000
    E-->>U: Rejected insufficient funds
    U->>E: Command Withdraw 3800
    E->>L: append Withdrawn 3800
    E-->>U: Accepted
```

*Figure 6. Commands enter the engine; only accepted ones leave a trace in the log as events. A rejection goes back to the caller and changes nothing.*

**Practical relevance.** Order entry systems (new order, cancel request versus accepted, cancelled and filled events), CQRS-style applications, message-driven services, and audit regulations that require a record of what actually happened.

### 2.6 Validation and invariants

**Definition.** **Validation** is checking that inputs are acceptable before they are used (range, format, permissions, consistency with the state). An **invariant** is a condition about the state that must hold at every observable moment (for an account, "the balance is never negative"). A class or module **maintains** its invariants: each public operation assumes them on entry and re-establishes them on exit.

**Intuition.** Validation is the bouncer at the door; invariants are the house rules inside that are never allowed to be broken, however the guests got in. If a rule is ever broken the evening is declared a failure, loudly, instead of carrying on.

**Purpose and significance.** In financial software an invalid state (negative cash, a fill larger than the order, a ledger that does not balance) means money is created or lost. Enforcing invariants at the boundary, and checking them in tests and (cheaply) in production, prevents errors from spreading and localises the fault.

**Detailed explanation.** *Validation at the boundary*: text from the outside world is converted into trusted typed values once, and anything that does not fit is refused. Program 4's `parse_money` accepts `12.34`, `0.05` and `7` (700 cents), and rejects `12.345` (too many decimals), `-3.00`, `1e3`, the empty string, `.50`, `12.3` (exactly two decimals required) and a 20-digit number that would overflow. *Money as integers*: amounts are stored in the smallest unit (cents) as 64-bit integers, because binary floating point cannot represent 0.1 exactly: `0.1 + 0.2 == 0.3` is false in `double` but `10 + 20 == 30` is true in cents (Program 4). *Invariants in the class*: `Account` keeps its data private and exposes operations; `deposit` refuses non-positive amounts and amounts that would exceed the maximum (checked as `c > kMax - balance_`, which cannot itself overflow), `withdraw` refuses overdrafts; after six operations of which three were refused, `invariants_hold()` still returned true. The three invariants of Program 4 are $0 \le \text{balance} \le k_{\max}$ and a non-negative, growing version. *Preconditions and postconditions*: what a function requires and guarantees; in C++, `assert` for internal logic errors, error returns (`std::optional`, status codes, `std::expected` in C++23 *(supplementary)*) or exceptions for expected failures. *Checked arithmetic*: test for overflow before the operation, since signed overflow is undefined behaviour.

**Types and classifications.**

| Check | Where | Example | Failure response |
|---|---|---|---|
| Input validation | system boundary | parse money, order quantity > 0 | reject with reason |
| Precondition | function entry | `qty <= remaining` | reject or `assert` |
| Invariant | after every operation | `0 <= filled <= qty` | `assert`, alarm, stop |
| Postcondition | function exit | ledger sums to zero | `assert` in tests |
| Business rule | in `decide` | cannot close with money left | reject command |

| Invariant of | Statement |
|---|---|
| Account | balance $\ge 0$ (no overdraft product), version only grows |
| Order | $0 \le$ filled $\le$ quantity; terminal states are final |
| Ledger | sum of all account balances is zero |
| Order book | best bid $<$ best ask (uncrossed); no empty price levels |
| Position | quantity $\ge 0$ (no short selling in the model) |

**Formulation.** Checked addition that cannot overflow, and the invariant-preservation obligation:
$$a + b \text{ is safe } \iff b \le M - a \ (a, b \ge 0), \qquad I(s) \wedge \text{pre}(op, s) \Rightarrow I(\text{op}(s)).$$
*Legend:* $M$ the maximum representable (or permitted) value, $I$ the invariant, $\text{pre}$ the precondition. *Meaning:* subtract instead of add to test for overflow; every operation must map a state that satisfies the invariant to one that does too. *Reasoning:* if the invariant holds initially and every operation preserves it, induction shows it holds always. *Assumptions:* state is modified only through the operations. *Use:* proving or testing a class. *Example:* `deposit(c)` with $c > k_{\max} - \text{balance}$ is refused, so the balance never exceeds $k_{\max}$ (Program 4: a deposit of 999 999 999 into a balance of 37 950 was refused as `Overflow`).

**Short example.**

```text
if (c > kMax - balance) return Overflow;   // test before adding
balance += c;                               // now safe
```

**Visual representation.**

```mermaid
flowchart TD
    IN["raw input"] --> V{"valid?"}
    V -->|"no"| R["reject, state unchanged"]
    V -->|"yes"| P{"precondition on state?"}
    P -->|"no"| R
    P -->|"yes"| A["apply operation"]
    A --> I{"invariants hold?"}
    I -->|"yes"| OK["commit"]
    I -->|"no"| F["fault: alarm and stop"]
```

*Figure 7. Layers of defence. Bad input and impossible commands are rejected without touching the state; a violated invariant after an applied operation indicates a bug, not a user error.*

**Practical relevance.** Every order-entry gateway (fat-finger limits, tick-size checks), ledgers, and any code that handles money; tests that run the invariant check after every operation (property-based testing *(supplementary)*).

### 2.7 Financial state machines

**Definition.** A **financial state machine** is a state machine whose states and transitions model the life of a financial object (an order, a payment, an account, a trade, a loan) and whose transitions are constrained by monetary invariants: money is neither created nor destroyed, only moved between accounts by recorded transactions.

**Intuition.** A parcel-tracking page with money rules: a payment can go from *created* to *authorised* to *captured* to *refunded*, never from *refunded* back to *created*, and the amount refunded can never exceed the amount captured. The allowed moves and the amounts are both part of the machine.

**Purpose and significance.** Finance is the domain where an illegal transition (filling a cancelled order, closing an account with money on it) has a direct cost and legal consequences. Modelling the lifecycle as an explicit machine makes the rules auditable, testable by enumeration and impossible to bypass.

**Detailed explanation.** Design steps: (1) list the **states** and mark the **terminal** ones (no outgoing transitions: `Filled`, `Cancelled`, `Rejected`); (2) list the **events** that can occur; (3) write the **transition table** and decide for each empty cell whether the event is rejected or impossible; (4) attach **guards** (conditions on data, such as `fill_qty <= remaining`) and **actions** (updates such as `filled += q`); (5) state the **invariants** of each state (`Filled` implies filled equals quantity); (6) make terminal states absorbing, so that a late message (a fill that arrives after a cancel) is detected and handled, not applied. Program 5 implements the order machine with states `New`, `Open`, `PartiallyFilled`, `Filled`, `Cancelled`, `Rejected` and events `Accept`, `Reject`, `Fill`, `Cancel`: of the $6 \times 4 = 24$ (state, event) pairs only 6 are legal (Section 4.2). The `Fill` transition has a guard and depends on data: the state after a fill is `Filled` or `PartiallyFilled` according to the remaining quantity, so the machine is an *extended* FSM. Because money is involved, every state change that moves value is paired with a ledger transaction (Section 2.9), and the two are committed together.

**Types and classifications.**

| Object | Typical states | Terminal states | Money invariant |
|---|---|---|---|
| Order | New, Open, PartiallyFilled, Filled, Cancelled, Rejected | Filled, Cancelled, Rejected | filled $\le$ quantity |
| Payment | Created, Authorised, Captured, Refunded, Failed | Failed, Refunded | refunded $\le$ captured |
| Account | Pending, Active, Frozen, Closed | Closed | balance $\ge 0$ when closing |
| Trade | Matched, Confirmed, Settled, Failed | Settled, Failed | cash and securities exchange in full |

| Element | Meaning | Example |
|---|---|---|
| Guard | condition that must hold | `fill_qty <= qty - filled` |
| Action | update on transition | `filled += fill_qty` |
| Terminal state | no outgoing transitions | `Filled` |
| Absorbing rejection | illegal event leaves the state unchanged | fill after cancel |

**Formulation.** The extended transition with guard and action:
$$(s, v) \xrightarrow{e\,[g(v, e)]\,/\,a} (s', v') \qquad \text{allowed only if } g(v, e) \text{ holds, and then } v' = a(v, e).$$
*Legend:* $s$ control state, $v$ data (such as `filled`), $e$ event, $g$ guard, $a$ action. *Meaning:* a transition depends on the state, and on the data through the guard, and updates both. *Reasoning:* the control state abstracts the situation; the data carries the numbers. *Assumptions:* guard and action pure. *Use:* specifying order and payment logic. *Example:* order with quantity 100, `filled` 30, event `Fill(70)`: guard $70 \le 100 - 30$ holds; $v' = 100$; $s' = \text{Filled}$ (Program 5).

**Short example.**

```text
Open + Fill(q), q <= remaining:  filled += q;
    Filled if filled == qty, else PartiallyFilled
```

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> New
    New --> Open: Accept
    New --> Rejected: Reject
    Open --> PartiallyFilled: Fill (part)
    Open --> Filled: Fill (all)
    Open --> Cancelled: Cancel
    PartiallyFilled --> PartiallyFilled: Fill (part)
    PartiallyFilled --> Filled: Fill (rest)
    PartiallyFilled --> Cancelled: Cancel
    Filled --> [*]
    Cancelled --> [*]
    Rejected --> [*]
```

*Figure 8. The order lifecycle of Program 5. Terminal states (`Filled`, `Cancelled`, `Rejected`) have no outgoing arrows; a cancel after a partial fill keeps the filled quantity.*

**Practical relevance.** Order management systems, payment processors, settlement systems, loan and insurance workflows, and any regulated process with an audit requirement.

### 2.8 Account and order lifecycle

**Definition.** The **order lifecycle** is the sequence of states an order passes through from submission to a final outcome: received, accepted (resting or working), possibly partially filled, and finally filled, cancelled or rejected. The **account lifecycle** is the corresponding sequence for a customer account: pending (opened, not yet verified), active, frozen (temporarily blocked), closed.

**Intuition.** An order is like a parcel and an account like a library card. The parcel is booked, in transit, partly delivered, delivered or returned; the card is requested, valid, suspended, or cancelled for good.

**Purpose and significance.** Every participant and system needs a shared, precise answer to "what state is this in, and what can happen next?". Regulatory reporting and customer support depend on it, and many defects come from misunderstanding, for instance, whether a cancelled order can still receive a fill in flight.

**Detailed explanation.** *Order lifecycle.* A new order is validated by the gateway (valid symbol, positive quantity, price on the tick grid, account active and permitted, enough cash or stock): failure gives `Rejected`. An accepted order is `Open` (resting in the book or working). Each execution adds to `filled` and moves the order to `PartiallyFilled` until `filled` equals the quantity (`Filled`). A cancel request on a live order leads to `Cancelled` and keeps the quantity already filled (Program 5: order 2, quantity 50, 20 filled, cancelled; a later `Fill(5)` was refused, and the filled quantity stayed 20). The trace of Program 5 for quantity 100: a `Fill` in state `New` is illegal; `Accept` gives `Open`; `Fill(30)` gives `PartiallyFilled` (30/100); `Fill(80)` is illegal (guard: only 70 remain); `Fill(70)` gives `Filled` (100/100); `Cancel` on a filled order is illegal. *Race conditions*: in real markets a cancel and a fill can cross in flight; the engine resolves them by the order of arrival at the matching engine, and the loser is told the order is already in a terminal state. *Account lifecycle.* Program 5 encodes the allowed transitions as a $4 \times 4$ boolean table: `Pending` $\to$ `Active` or `Closed`; `Active` $\to$ `Frozen` or `Closed`; `Frozen` $\to$ `Active` or `Closed`; `Closed` $\to$ nothing. `Pending` $\to$ `Frozen` and `Closed` $\to$ `Active` were refused. Operations are permitted by state: an account can trade when `Active`, can only be reviewed when `Frozen`, and can be closed only with zero balance (Program 3).

**Types and classifications.**

| Order state | Live? | Can receive fills | Can be cancelled | Final? |
|---|---|---|---|---|
| New | no | no | no (not yet accepted) | no |
| Open | yes | yes | yes | no |
| PartiallyFilled | yes | yes | yes (remainder) | no |
| Filled | no | no | no | yes |
| Cancelled | no | no | no | yes |
| Rejected | no | no | no | yes |

| Account state | Can deposit | Can trade | Can close |
|---|---|---|---|
| Pending | no | no | yes (abandon) |
| Active | yes | yes | yes (if balance 0) |
| Frozen | no | no | yes (after review) |
| Closed | no | no | no (final) |

**Formulation.** The legal-transition count of the order machine and the fill invariant:
$$|\text{legal}| = \sum_{s \text{ non-terminal}} |\{e : \delta(s, e) \ne \bot\}| = 2 + 2 + 2 = 6, \qquad 0 \le \text{filled} \le \text{qty}, \quad \text{remaining} = \text{qty} - \text{filled}.$$
*Legend:* $\delta(s, e) = \bot$ means the event is illegal in that state; `New`, `Open`, `PartiallyFilled` each allow two event kinds (`New`: Accept and Reject; the others: Fill and Cancel). *Meaning:* the machine is sparse; invariants tie the state to the data. *Reasoning:* terminal states have no legal events. *Assumptions:* as in Program 5. *Use:* test-case enumeration: every illegal pair needs a test. *Example:* $24 - 6 = 18$ illegal (state, event) pairs must be rejected.

**Short example.**

```text
order qty 100: Accept, Fill 30, Fill 70 -> Filled (100/100)
order qty 50:  Accept, Fill 20, Cancel -> Cancelled (20 kept)
```

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> Pending
    Pending --> Active: verify
    Pending --> Closed: abandon
    Active --> Frozen: freeze
    Frozen --> Active: release
    Active --> Closed: close
    Frozen --> Closed: close
    Closed --> [*]
```

*Figure 9. The account lifecycle of Program 5. `Closed` is final; an account can move between `Active` and `Frozen` any number of times.*

**Practical relevance.** Customer onboarding and compliance, order management and execution reporting, support tools that display "where is my order?", and test suites generated from the transition table.

### 2.9 Positions, cash, ledger and reconciliation

**Definition.** A **position** is the quantity of an instrument held (and its cost basis). **Cash** is the money balance. A **ledger** is a chronological record of all transactions; in **double-entry bookkeeping** every transaction posts equal debits and credits to two or more accounts, so the sum of all accounts is always zero. **Reconciliation** is the comparison of the firm's internal records with an external source (a broker or custodian statement, a clearing house report) to find and explain differences, called **breaks**.

**Intuition.** Your own check register versus the bank statement: each month you tick off every line, and anything that does not match (a cheque not yet cashed, a bank fee you forgot) is a break to be explained.

**Purpose and significance.** Positions and cash are the state that trading changes; the ledger is the evidence. Double entry gives a built-in self-check (money cannot appear from nowhere), and reconciliation detects errors that local checks cannot: a missed message, a duplicate, a wrong price.

**Detailed explanation.** Program 6 uses integer cents and keeps, per symbol, a position with quantity and total cost. The account names are `cash`, `equity` (the owner's capital), `sec:SYMBOL` (securities at cost) and `realized_pnl`. *Deposit 1 000 000*: debit `cash`, credit `equity`. *Buy* $q$ at price $p$: debit `sec:SYMBOL` by $q p$, credit `cash` by $q p$; the position quantity and cost rise. *Sell* $q$: the cost removed is the **average cost** $\text{cost} \cdot q / \text{qty}$; debit `cash` by the proceeds, credit `sec:SYMBOL` by the cost removed, credit `realized_pnl` by the difference (gain), or debit it (loss). Running the program's trades: buy 10 AAPL at 15 000, buy 5 at 16 000 (cost 230 000 for 15 shares), sell 6 at 17 000 (proceeds 102 000; cost removed $230\,000 \cdot 6/15 = 92\,000$; realized profit 10 000), buy 20 MSFT at 30 000. Result: cash 272 000, AAPL 9 shares at cost 138 000, MSFT 20 at 600 000, realized P&L 10 000, and after 5 ledger entries the sum of all accounts is exactly 0. A buy without enough cash and a sale of stock not held were both refused (the state check is part of validation). *Reconciliation*: compare internal cash and quantities with the external statement, in both directions (items in only one of them are breaks too). Statement 1 matched (0 breaks); statement 2 had a cash difference (272 000 internal against 272 500), a quantity difference (MSFT 20 against 19) and a position only the external side had (TSLA): 3 breaks. Each break is then investigated: timing (trade not yet settled), missing or duplicate event, wrong price, or a genuine error.

**Types and classifications.**

| Term | Meaning | Example |
|---|---|---|
| Debit / credit | the two sides of an entry (signed amounts here) | debit `cash`, credit `equity` |
| Realized P&L | profit on positions closed | sale proceeds minus cost removed |
| Unrealized P&L *(supplementary)* | profit on open positions at market price | (price $-$ average cost) $\times$ qty |
| Average cost | total cost / quantity | 230 000 / 15 |
| FIFO cost *(supplementary)* | oldest lots sold first | tax lots |
| Break | difference found in reconciliation | quantity mismatch |

| Break type | Likely cause |
|---|---|
| Quantity differs | missed or duplicated trade, unsettled trade |
| Cash differs | fee, interest, wrong price, timing |
| Only internal | trade not sent or not yet acknowledged |
| Only external | trade missing from our records |

**Formulation.** The ledger invariant, the average-cost rule and the realized gain:
$$\sum_{a} \text{balance}(a) = 0, \qquad \text{cost}_{\text{out}} = \frac{\text{cost} \cdot q}{\text{qty}}, \qquad \text{realized} = q\,p_{\text{sell}} - \text{cost}_{\text{out}} .$$
*Legend:* $a$ ranges over all ledger accounts, $\text{cost}$ and $\text{qty}$ are the position's total cost and quantity, $q$ the quantity sold, $p_{\text{sell}}$ the sale price. *Meaning:* each transaction balances, so the total stays zero; a partial sale removes a proportional part of the cost. *Reasoning:* every transaction's lines sum to zero, so adding transactions keeps the total at zero (induction). *Assumptions:* integers; division exact or rounding policy fixed. *Use:* posting trades and verifying the ledger. *Example:* $230\,000 \cdot 6/15 = 92\,000$; $6 \cdot 17\,000 - 92\,000 = 10\,000$.

**Short example.**

```text
sell 6 @ 17000 (cost 230000 for 15): cash +102000,
sec:AAPL -92000, realized_pnl -10000 (credit); lines sum to 0
```

**Visual representation.**

```mermaid
flowchart LR
    T["trade"] --> P["positions: qty, cost"]
    T --> C["cash"]
    T --> L[("ledger entries: balanced")]
    L --> R{"reconcile"}
    X["external statement"] --> R
    R -->|"equal"| OK["no breaks"]
    R -->|"differ"| B["breaks to investigate"]
```

*Figure 10. A trade updates positions and cash and posts a balanced ledger entry. Reconciliation compares the internal result with the external statement and reports differences as breaks.*

**Practical relevance.** Back-office operations, prime brokerage and custody, accounting systems, regulatory reporting, and any service that holds customer balances.

### 2.10 Order-book fundamentals: bids and asks

**Definition.** An **order book** is the list of all *resting* (unexecuted) buy and sell orders for one instrument at a trading venue. A **bid** is an order to buy at a given price or lower; an **ask** (or **offer**) is an order to sell at a given price or higher. The book has two sides, the **bid side** (buyers) and the **ask side** (sellers), each organised by price into **levels**.

**Intuition.** A market stall with two queues of notes on a board. On the left, buyers have written "I will pay up to 99.95"; on the right, sellers have written "I will sell from 100.05". Nobody trades while the highest buyer is still below the lowest seller; a deal happens when someone is willing to meet the other side.

**Purpose and significance.** The book is the state of a market. Every participant sees (or infers) from it how much can be bought or sold, and at what price; the matching engine of the venue updates it deterministically for every incoming order.

**Detailed explanation.** A resting order carries an identifier, a side, a limit price, a remaining quantity and an arrival sequence number. Prices live on a **tick grid**: in Program 7 prices are integers in cents (ticks) and the minimum price increment is 5 cents. Using integer prices avoids the rounding problems of floating point (Section 2.6). The bid side is sorted from the highest price down (the most attractive buy first); the ask side from the lowest price up (the most attractive sell first); therefore the *best* level of each side is its first element. Program 7 builds a book with bids at 9995 (two orders: 50 and 70 units), 9990 (100) and 9980 (200) and asks at 10 005 (two orders: 80 and 40), 10 010 (120) and 10 020 (300). An **uncrossed** book has best bid $<$ best ask. Here the gap is $10\,005 - 9995 = 10$. Data structure (topic 9): an ordered map from price to a FIFO queue of orders per side (`std::map<Price, std::deque<Order>>`, with `std::greater<Price>` for bids): access to the best level is `begin()` in $O(1)$, insertion of a new level $O(\log L)$ for $L$ levels, and appending to an existing level $O(1)$. Alternatives: a sorted `vector` of levels (fast for a few levels, cache-friendly, topic 10), or arrays indexed by price tick *(supplementary)*.

**Types and classifications.**

| Side | Participants | Sorted | Best level |
|---|---|---|---|
| Bid | buyers | price descending | highest price |
| Ask (offer) | sellers | price ascending | lowest price |

| Book state | Condition | Meaning |
|---|---|---|
| Uncrossed | best bid $<$ best ask | normal: no trade possible |
| Locked *(supplementary)* | best bid $=$ best ask | transient across venues |
| Crossed | best bid $>$ best ask | error in a single-venue book: matching would have traded |
| One-sided | one side empty | no spread defined |
| Empty | both empty | no price |

| Term | Meaning |
|---|---|
| Tick size | minimum price increment |
| Lot size | minimum quantity increment |
| Level (price point) | all resting orders at one price |
| Resting / passive order | waiting in the book (provides liquidity) |
| Aggressive order | arrives and trades immediately (takes liquidity) |

**Formulation.** Ordering of the sides and the uncrossed-book invariant:
$$\text{bids sorted by } p_1 > p_2 > \dots, \quad \text{asks sorted by } a_1 < a_2 < \dots, \quad p_1 < a_1 .$$
*Legend:* $p_i$ the $i$-th best bid price, $a_i$ the $i$-th best ask price. *Meaning:* the best bid is strictly below the best ask whenever both exist. *Reasoning:* if $p_1 \ge a_1$ a buyer and a seller would both be happy and the matching engine would have traded them immediately, so after every completed operation no such pair remains. *Assumptions:* single venue, continuous matching. *Use:* a test oracle (check after every operation) and the definition of the spread. *Example:* Program 7: $p_1 = 9995 < a_1 = 10\,005$.

**Short example.**

```text
ASK 10020 [300]   10010 [120]   10005 [120]
BID  9995 [120]    9990 [100]    9980 [200]
```

**Visual representation.**

```mermaid
flowchart TD
    subgraph Asks["ASK side (lowest price is best)"]
      direction TB
      a3["10020: 300"]
      a2["10010: 120"]
      a1["10005: 80 + 40 = 120  (best ask)"]
    end
    subgraph Bids["BID side (highest price is best)"]
      direction TB
      b1["9995: 50 + 70 = 120  (best bid)"]
      b2["9990: 100"]
      b3["9980: 200"]
    end
    a3 --- a2 --- a1
    a1 ---|"spread 10"| b1
    b1 --- b2 --- b3
```

*Figure 11. The book of Program 7 drawn as a price ladder: asks above, bids below, the spread between the two best prices. Each box is a price level holding the total quantity of the orders queued there.*

**Practical relevance.** The data structure at the heart of every exchange, broker and market-data system, and a standard interview problem (design an order book).

### 2.11 Price-time priority

**Definition.** **Price-time priority** (also *price-time FIFO*) is the rule that decides which resting orders trade first: orders at a **better price** have priority (for buyers, a higher price; for sellers, a lower price); among orders at the **same price**, the one that arrived **earlier** has priority.

**Intuition.** A queue at a counter where people who offer more (or ask less) are served first, and among those who offer the same, the one who has waited longest goes first. It rewards both a better offer and early commitment.

**Purpose and significance.** It is the most common matching rule of equity and futures exchanges. It is deterministic, simple to audit and considered fair: the outcome follows from the price and the arrival order alone, so it can be replayed and verified.

**Detailed explanation.** The rule is implemented by the data structure: the map orders the levels by price, and each level is a FIFO queue in arrival order, so the *first* order of the *first* level is always next to trade (`lvl->second.front()` in Program 8). The arrival order is defined by the engine's **sequence number**, not by the wall clock, which keeps matching deterministic. Consequences: in the initial book of Program 8 the two bids at 9995 are order 2 (50 units, earlier) and order 3 (70 units); when a seller of 200 units at 9995 arrives, order 2 is filled first (50 @ 9995) and then order 3 (70 @ 9995), and the remaining 80 units of the seller rest. Likewise on the ask side at 10 005, order 5 (80 units) is filled before order 7 (40 units). **Trade price**: a trade executes at the price of the *resting* order, not at the aggressor's limit (so an aggressor may receive **price improvement**): a buy limit order at 10 010 that matched asks resting at 10 005 traded at 10 005 (Program 8, order 9). Reducing the quantity of an order keeps its place in the queue on most venues, but *increasing* it, or changing its price, is treated as a cancel and a new order (it loses priority), a detail that matters for replicating a venue. Alternatives: **pro-rata** matching *(supplementary)* (fills at a level divided in proportion to size) and price-size or broker priority rules.

**Types and classifications.**

| Rule | Priority by | Used for | Effect |
|---|---|---|---|
| Price-time (FIFO) | price, then arrival | most equities and futures | rewards speed and better price |
| Pro-rata *(supplementary)* | price, then share of size | some interest-rate futures | rewards large size |
| Price-size *(supplementary)* | price, then size | some markets | rewards size |

| Action | Effect on queue position |
|---|---|
| New order | joins the back of its level |
| Partial fill | keeps its place (with smaller quantity) |
| Cancel | leaves the queue |
| Decrease quantity | usually keeps its place |
| Increase quantity or change price | loses priority (new order) |

**Formulation.** The priority order as a comparison of two orders on the same side:
$$o_1 \prec o_2 \iff \begin{cases} p_1 > p_2 & \text{(bids)} \\ p_1 < p_2 & \text{(asks)} \\ \text{seq}_1 < \text{seq}_2 & \text{if } p_1 = p_2. \end{cases}$$
*Legend:* $o_1 \prec o_2$ means $o_1$ trades before $o_2$; $p$ the limit price; $\text{seq}$ the arrival sequence number. *Meaning:* a lexicographic order on (price, time). *Reasoning:* price first because a better price is a better deal for the counterparty; time second to break ties fairly. *Assumptions:* distinct sequence numbers (guaranteed by the engine's counter). *Use:* the matching loop always takes the minimum under $\prec$. *Example:* two bids at 9995 with sequence numbers 2 and 3: order 2 $\prec$ order 3; the bid at 9995 $\prec$ the bid at 9990.

**Short example.**

```text
bids: #2 50@9995 (seq 2), #3 70@9995 (seq 3), #1 100@9990 (seq 1)
priority: #2, then #3, then #1
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph L1["level 9995 (best)"]
      direction LR
      q2["#2: 50 (first)"] --> q3["#3: 70"]
    end
    subgraph L2["level 9990"]
      direction LR
      q1["#1: 100"]
    end
    L1 -->|"then"| L2
    S["incoming sell"] --> q2
```

*Figure 12. The queue at each price level is first-in first-out, and levels are served best price first. An incoming sell order meets order 2 first.*

**Practical relevance.** Exchange rulebooks, queue-position analysis in execution, market-making (why being early at a price matters), and exact replication of a venue in simulators.

### 2.12 Limit and market orders

**Definition.** A **limit order** states a quantity and a **limit price**: the worst price the submitter accepts (a buy at most at the limit, a sell at least at the limit). Any part that cannot be executed immediately **rests** in the book. A **market order** states only a quantity and executes immediately against the best available prices, whatever they are; it never rests.

**Intuition.** A limit order is "I will buy, but not above 100": it waits if necessary. A market order is "buy now at whatever it costs": certain to execute (if there is liquidity), uncertain in price.

**Purpose and significance.** The two order types are the two basic ways to trade: limit orders add **liquidity** (they form the book), market orders remove it. The trade-off is between price certainty (limit) and execution certainty (market).

**Detailed explanation.** *Limit order*: if its price **crosses** the opposite best price (a buy limit $\ge$ the best ask, or a sell limit $\le$ the best bid), it trades immediately against resting orders in priority order until the quantity is exhausted or the next price no longer crosses; the **remainder** rests at its limit price. If it does not cross, it rests entirely. Program 8: a buy limit of 100 units at 10 010 arrived when the best ask was 10 005; it traded 80 (order 5) and 20 (order 7) at 10 005 and was completely filled, so nothing rested. A sell limit of 200 at 9995 traded 50 + 70 = 120 against the bids at 9995 and the **remaining 80 rested** as the new best ask at 9995 (the next bid, 9990, is below the limit, so no further trade). *Market order*: it walks the opposite side from the best price outward. A market buy of 150 took 20 at 10 005, 120 at 10 010 and 10 at 10 020: three price levels, a worse average price than the best ask (**slippage**). If the book runs out of liquidity, the unfilled part is **cancelled**, not rested: a market sell of 500 found only 300 units of bids (100 at 9990 and 200 at 9980) and returned 200 unfilled. The engine's return value in Program 8 is the unfilled quantity. Other order types (stop and iceberg orders, for example) *(supplementary)* are built from the same mechanism with extra rules on when an order becomes active and how much of it is displayed.

**Types and classifications.**

| Property | Limit order | Market order |
|---|---|---|
| Price specified | yes (limit) | no |
| Executes immediately | only if it crosses | yes, if liquidity exists |
| Rests in the book | yes (the remainder) | never |
| Price certainty | yes (worst case = limit) | no (slippage) |
| Execution certainty | no (may not fill) | yes, up to available depth |
| Liquidity role | adds (if resting) | removes |

| Arrival | Crosses? | Result |
|---|---|---|
| Buy limit $<$ best ask | no | rests entirely |
| Buy limit $\ge$ best ask | yes | trades up to the limit, remainder rests |
| Sell limit $>$ best bid | no | rests entirely |
| Sell limit $\le$ best bid | yes | trades down to the limit, remainder rests |
| Market order | always | walks the book; unfilled part cancelled |

**Formulation.** The crossing condition and the average price of a multi-level fill:
$$\text{crosses}(o) = \begin{cases} p_o \ge a_1 & \text{buy limit} \\ p_o \le b_1 & \text{sell limit} \\ \text{true} & \text{market,} \end{cases} \qquad \bar p = \frac{\sum_k q_k\, p_k}{\sum_k q_k} .$$
*Legend:* $a_1$ best ask, $b_1$ best bid, $p_o$ limit price, $q_k$ quantity filled at price $p_k$, $\bar p$ the volume-weighted average price of the fill. *Meaning:* an order trades while the best opposite price is acceptable; the average fill price weights each level by its quantity. *Reasoning:* a limit price is a bound on the *worst* acceptable price, so trading continues only while the best available price satisfies it. *Assumptions:* continuous matching. *Use:* deciding whether an arrival trades; measuring the cost of a market order. *Example:* market buy 150: $(20 \cdot 10\,005 + 120 \cdot 10\,010 + 10 \cdot 10\,020)/150 = 1\,501\,500/150 = 10\,010.0$ against the best ask 10 005.

**Short example.**

```text
book asks: 10005 x40, 10010 x120, 10020 x300
market buy 150: 40@10005 ... (walks the levels) until 150 filled
limit buy 100 @ 10005: trades only at prices <= 10005
```

**Visual representation.**

```mermaid
flowchart TD
    A["incoming order"] --> B{"type?"}
    B -->|"market"| M["match at best prices until filled or book empty"]
    B -->|"limit"| C{"crosses best opposite price?"}
    C -->|"yes"| X["match while price acceptable"]
    C -->|"no"| R["rest in book"]
    X --> D{"quantity left?"}
    D -->|"yes"| R
    D -->|"no"| F["done: filled"]
    M --> E{"quantity left?"}
    E -->|"yes"| U["cancel the unfilled rest"]
    E -->|"no"| F
```

*Figure 13. Decision flow for an incoming order. The only difference between the two types is what happens to the part that cannot trade: a limit order rests, a market order is cancelled.*

**Practical relevance.** Every order ticket, execution algorithms (which slice a large order to limit slippage), market making (quoting limit orders on both sides), and risk checks on maximum order size and price collars.

### 2.13 Matching and order-book levels

**Definition.** **Matching** is the process by which an incoming order is compared with the resting orders on the opposite side and converted into **trades** according to the venue's priority rules. The **matching engine** is the deterministic program that performs it. An **order-book level** is the set of resting orders at one price on one side, with its **aggregate quantity**.

**Intuition.** An auctioneer with a strict procedure: take the incoming bid, look at the lowest ask; if it is acceptable, trade as much as both allow, cross out what is used up, and repeat with the next ask until the bid is satisfied or no acceptable ask remains.

**Purpose and significance.** Matching is the core function of an exchange: it decides who trades with whom, at what price and in what order. Because the rules are deterministic, the entire market state follows from the sequence of incoming orders (Section 2.4).

**Detailed explanation.** The matching loop of Program 8 (`match`): while the incoming order has quantity left and the opposite side is not empty: take the best level; if the order is a limit order and the level's price does not cross, stop; take the oldest order at that level; trade $\min(\text{incoming}, \text{resting})$ units **at the resting price**; reduce both quantities; remove a resting order that reaches zero; remove a level that becomes empty. After the loop, a limit order with quantity left rests at its own price in its own side (it cannot cross, or the loop would have continued). The trade record holds buy and sell order identifiers, price and quantity; trades are appended to a log in the order they occur. The result in Program 8 for the whole session: 9 trades, volume 670 units, notional 6 696 400 (sum of quantity times price), that is a volume-weighted average price of $6\,696\,400/670 \approx 9994.63$. *Levels*: aggregating orders by price gives the depth display, and the engine removes a level when its last order disappears (no empty levels), which keeps `begin()` always the true best price. Performance (topic 10): one order matched against $k$ resting orders costs $O(k + \log L)$; flat arrays per level and pre-allocated pools replace `std::map` and `std::deque` in high-performance engines *(supplementary)*.

**Types and classifications.**

| Step | Action | Complexity (map of deques) |
|---|---|---|
| Find best opposite level | `begin()` | $O(1)$ |
| Check crossing | compare prices | $O(1)$ |
| Fill against the front order | pop or reduce | $O(1)$ |
| Remove an empty level | `erase(iterator)` | $O(1)$ amortised |
| Rest the remainder | find or create level, append | $O(\log L)$ |
| Cancel by id (scan) | search all levels | $O(n)$; $O(1)$ with an id index |

| Invariant after each operation | Statement |
|---|---|
| Uncrossed | best bid $<$ best ask |
| No empty levels | every stored level has at least one order |
| Positive quantity | every resting order has quantity $> 0$ |
| Conservation | total bought equals total sold across trades |

**Formulation.** For an incoming order of quantity $Q$ that trades against resting orders $r_1, r_2, \dots$ in priority order:
$$q_k = \min\left(Q - \sum_{j<k} q_j,\ \text{rem}(r_k)\right), \qquad \text{unfilled} = Q - \sum_k q_k .$$
*Legend:* $q_k$ the quantity traded with the $k$-th resting order, $\text{rem}(r_k)$ its remaining quantity. *Meaning:* each trade uses all that either side can offer at that point. *Reasoning:* the incoming order and the resting order each limit the trade. *Assumptions:* $r_k$ are acceptable in price. *Use:* tracing a match by hand. *Example:* buy 100 against resting orders of 80 and 40: $q_1 = \min(100, 80) = 80$, $q_2 = \min(20, 40) = 20$, unfilled $= 0$, and the second resting order keeps 20.

**Short example.**

```text
incoming buy 100 @ 10010; asks: #5 80@10005, #7 40@10005
trades: 80 (with #5), 20 (with #7), both at 10005; #7 keeps 20
```

**Visual representation.**

```mermaid
flowchart LR
    I["incoming order"] --> M["matching loop"]
    M -->|"best level, oldest order"| B[("order book")]
    M --> T["trade records"]
    M -->|"remainder (limit)"| B
    M -->|"remainder (market)"| X["cancelled"]
    T --> Lg["trade log and ledger"]
```

*Figure 14. The matching engine takes an incoming order, consumes resting orders in priority order from the book, emits trades, and either rests or discards the remainder. The trade log feeds the ledger.*

**Practical relevance.** Exchange cores, crypto venues, dark pools and internal crossing engines, trading simulators and backtesters (which must match orders exactly as the venue would), and test benches for order-management systems.

### 2.14 Best bid/ask, spread and depth

**Definition.** The **best bid** is the highest bid price, the **best ask** the lowest ask price (together the **top of book**, or **BBO**, best bid and offer). The **spread** is the best ask minus the best bid. The **mid-price** is their average. **Depth** is the quantity available at each price level (or cumulatively up to some price) on each side, showing how much can be traded at what price.

**Intuition.** The best bid and ask are the quoted prices in the shop window; the spread is the gap between buying and selling price (the shop's margin, or the cost of trading immediately); depth is how much stock stands behind each price.

**Purpose and significance.** The spread is the basic cost of an immediate round trip (buy at the ask, sell at the bid) and a measure of market quality: narrow and deep means liquid. Depth tells a trader how much a large order will move the price.

**Detailed explanation.** Program 7 reports for its book: best bid 9995, best ask 10 005, spread 10 ticks, mid-price $(9995 + 10\,005)/2 = 10\,000$; the quantity at bid 9995 is 120 (orders of 50 and 70), at ask 10 005 it is 120 (80 and 40). The book is **dynamic**: after cancelling order 5 the quantity at ask 10 005 fell to 40; after also cancelling order 7 that level disappeared, so the best ask moved to 10 010 and the spread widened from 10 to 15. Queries are cheap with the ordered-map structure: best prices $O(1)$, depth of the top $n$ levels $O(n)$, the quantity at a price $O(\log L)$ plus the level length (or $O(1)$ if each level stores its total). *One-sided books*: if either side is empty the spread and mid-price are undefined (Program 7 prints `none` for an empty book). *Depth and slippage*: to estimate the cost of a market order of size $Q$, walk the levels and accumulate quantity until $Q$ is reached; the average price is the quantity-weighted average of the prices walked (Section 2.12). A larger order pays a worse average price because it consumes deeper levels. The spread in **ticks** is an integer; in percent it is spread over mid-price (for 10 over 10 000: 0.1 percent).

**Types and classifications.**

| Measure | Definition | Program 7 value |
|---|---|---|
| Best bid | highest bid price | 9995 |
| Best ask | lowest ask price | 10 005 |
| Spread | ask $-$ bid | 10 |
| Mid-price | (bid + ask)/2 | 10 000 |
| Relative spread | spread / mid | 0.1 percent |
| Quantity at top | total at best price | 120 each side |
| Depth (levels) | quantity per level | 120, 100, 200 on bids |

| Liquidity description | Spread | Depth | Effect of a large order |
|---|---|---|---|
| Liquid | narrow | deep | small price impact |
| Thin | wide | shallow | large price impact |
| One-sided | undefined | one side only | cannot execute the missing side |

**Formulation.** The top-of-book measures and the cumulative depth:
$$\text{spread} = a_1 - b_1, \qquad \text{mid} = \frac{a_1 + b_1}{2}, \qquad D_{\text{ask}}(p) = \sum_{a_i \le p} \text{qty}(a_i) .$$
*Legend:* $b_1$ best bid, $a_1$ best ask, $\text{qty}(a_i)$ total quantity at ask level $a_i$, $D_{\text{ask}}(p)$ the quantity available to a buyer willing to pay up to $p$. *Meaning:* the spread is the immediate round-trip cost per unit; cumulative depth says how far a given size goes. *Reasoning:* a buyer takes asks from the lowest price upwards, so the quantity available at price limit $p$ is the sum of all levels up to $p$. *Assumptions:* uncrossed, non-empty book. *Use:* quoting, slippage estimates. *Example:* Program 7 asks: $D_{\text{ask}}(10\,010) = 120 + 120 = 240$.

**Short example.**

```text
best bid 9995, best ask 10005: spread 10, mid 10000
after cancelling both orders at 10005: best ask 10010, spread 15
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Ladder["price ladder"]
      direction TB
      p4["10020  ask 300"]
      p3["10010  ask 120"]
      p2["10005  ask 120  <- best ask"]
      sp["spread = 10, mid = 10000"]
      p1["9995  bid 120  <- best bid"]
      p0["9990  bid 100"]
      p00["9980  bid 200"]
      p4 --- p3 --- p2 --- sp --- p1 --- p0 --- p00
    end
```

*Figure 15. The top of book and depth on a price ladder. The quantities at each level are the depth; the gap between the two best prices is the spread.*

**Practical relevance.** Market-data displays (level 1 is the top of book, level 2 the depth), market making (quoting around the mid-price), execution cost analysis, and risk and surveillance (spread widening is a stress indicator).

### 2.15 Partial execution and cancellation

**Definition.** A **partial execution** (partial fill) occurs when only part of an order's quantity trades; the order stays live with a reduced **remaining** quantity (`PartiallyFilled`). A **cancellation** removes the remaining quantity of a live order from the book at the submitter's request (or by the venue); already executed quantity stays executed.

**Intuition.** Ordering 100 bolts when the shop has 60: you get 60 now and may wait for the other 40, or cancel the rest. The 60 already bought cannot be given back by cancelling.

**Purpose and significance.** Real markets rarely have exactly the requested quantity at the requested price, so partial fills are the normal case for large orders. Cancellation lets participants withdraw quotes when conditions change; both must be handled precisely, since the booked position is the sum of the fills.

**Detailed explanation.** *Partial execution*: each trade reduces the remaining quantity of both orders by the traded amount; a resting order that is partly filled keeps its queue position with a smaller size (price-time priority, Section 2.11); an order becomes `Filled` when its remaining quantity reaches zero. Program 8: resting order 7 (40 units) was first partly filled by 20 (leaving 20), then by a market buy (the remaining 20), and order 8 (300 units) was filled for 10 (leaving 290). The aggressor side can also be partial: the limit sell of 200 at 9995 was executed for 120 and the other 80 rested. *Cancellation*: removing an order from its level; if the level becomes empty, the level is removed (otherwise `begin()` would report a price with no quantity). Program 8 cancelled order 11 (the 80 units resting at 9995): the result `true`; cancelling an unknown or already finished order (#99) returned `false` (an explicit reject, not an error). Cancel on an order that is already fully filled is likewise refused (Program 5). *Cost of cancel*: the implementation scans the levels, $O(n)$; production engines keep a hash map from order id to the order's location for $O(1)$ lookup *(supplementary)*. *Fills and cancels racing* in a real system are resolved by arrival order at the engine; the engine must then report the truth (filled quantity) to both parties. *Market orders* never rest, so the unfilled part of a market order is cancelled automatically: the market sell of 500 in Program 8 executed 300 and returned 200 unfilled. *Accounting*: the position and cash change by the filled quantity only; the cancelled remainder has no effect (Section 2.9).

**Types and classifications.**

| Situation | Remaining | Order state afterwards |
|---|---|---|
| Fill less than remaining | $> 0$ | PartiallyFilled |
| Fill equal to remaining | $0$ | Filled |
| Cancel a live order | discarded | Cancelled (filled part kept) |
| Cancel a filled order | none | refused |
| Market order, book exhausted | unfilled part | Cancelled by the engine |
| Limit order, no crossing | full quantity | Open (rests) |

| Party | Partial fill of resting order | Partial fill of aggressor |
|---|---|---|
| Queue position | kept | not applicable |
| Remainder | stays in the book | rests (limit) or cancelled (market) |
| Reports | fill with quantity and price | fills plus final state |

**Formulation.** The remaining quantity and the cancel rule:
$$\text{rem} = Q - \sum_k q_k, \qquad \text{cancel}: \ \text{rem} \leftarrow 0 \ \text{(state Cancelled)}, \quad \text{filled unchanged.}$$
*Legend:* $Q$ the original quantity, $q_k$ the quantities of its fills. *Meaning:* the remaining quantity is the original minus the fills; cancelling changes the remaining quantity only. *Reasoning:* executed trades are facts and cannot be reversed by cancelling (Section 2.5). *Assumptions:* fills never exceed the remaining quantity (the guard of Program 5). *Use:* position accounting and order reports. *Example:* order 11: $Q = 200$, fills $50 + 70 = 120$, $\text{rem} = 80$; cancel leaves filled 120 and rem 0.

**Short example.**

```text
sell #11, 200 @ 9995: fills 50 + 70 = 120, rests 80
cancel #11: the 80 are withdrawn; the 120 remain executed
```

**Visual representation.**

```mermaid
sequenceDiagram
    participant A as Sell #11 (200 @ 9995)
    participant B as Book
    A->>B: submit
    B-->>A: fill 50 with buy #2 @ 9995
    B-->>A: fill 70 with buy #3 @ 9995
    B-->>A: 80 remain, rests as best ask 9995
    A->>B: cancel #11
    B-->>A: cancelled, 120 filled, 80 withdrawn
```

*Figure 16. A partly executed order: the sell order trades with the two bids at its price, the remainder rests, and a later cancel removes only the remainder.*

**Practical relevance.** Execution reports (fills and final states), position keeping, algorithmic execution (slicing, repeated cancel and replace), and regulation of order-to-trade ratios.


### 2.16 Deterministic matching engine

**Definition.** A **deterministic matching engine** is a matching engine (Section 2.13) whose complete output, the sequence of acknowledgements, trades and book changes, is a function of its input sequence alone: the same initial book and the same ordered inputs always give identical outputs and an identical final book. Formally it is a state machine $(\Sigma, I, \sigma_0, \delta, \omega)$ with state $\Sigma$ (the book and counters), inputs $I$ (orders and cancels), and an output function $\omega$, with no other source of information.

**Intuition.** A vending machine that always gives the same can for the same coins in the same order, whoever stands in front of it and whatever the time of day. If two identical machines are fed the same coins they must end in the same condition; that is what lets a spare machine take over without anyone noticing.

**Purpose and significance.** Fairness (the same rules for everyone, no dependence on timing luck inside the engine), auditability (any day can be replayed and explained), high availability (a standby fed the same inputs stays identical) and testability (a failure can be reproduced from the recorded input) all follow from determinism. It is the property that makes Sections 2.4 and 2.5 (events, commands) pay off.

**Detailed explanation.** Program 8 is already deterministic by construction; this section names the design rules and Program 10 demonstrates the result. The rules are: (1) **one total order of inputs**: a sequencer gives each input a sequence number, and the engine processes inputs strictly in that order; arrival time at the engine never matters (Section 3.2). (2) **Single-threaded core per book**: no two operations interleave, so no race can change the outcome. (3) **No hidden inputs**: no clock (timestamps are data in the input), no random numbers, no addresses used as keys, no iteration over hash tables (`unordered_map` order can differ between libraries and runs), no reading of files or the network inside the core. (4) **Integer arithmetic**: prices in ticks, quantities as integers, so no rounding differences between machines or compiler flags. (5) **Ordered containers with explicit tie-breaks**: levels in a `std::map` sorted by price, orders within a level in a `std::deque` in arrival order, so that the priority of two orders is never decided by memory layout. (6) **Deterministic identifiers**: trade and order ids come from a counter in the state, not from random or time-based generators. (7) **Defined behaviour**: no undefined behaviour (overflow of signed integers, use of uninitialised memory), because undefined behaviour may differ between builds. The engine also returns a **result for every input**, including rejections, so the output stream itself can be compared. Determinism is a property of the *function*, not of speed: the same engine compiled with `-O0` or `-O2` must produce identical output, and Program 11 confirms it: its output checksum is `edabb4ac7d5ba190` both without optimisation and with `-O2`.

**Types and classifications.**

| Source of non-determinism | Example | Remedy |
|---|---|---|
| Time | `steady_clock::now()` in a decision | timestamp is part of the input |
| Randomness | random order ids, random tie-breaks | ids from a counter; explicit seeded tie-break rule |
| Container order | `unordered_map` iteration | ordered containers or sort by key |
| Addresses | pointers as map keys | use ids |
| Concurrency | two threads updating one book | single writer, inputs through a queue |
| Floating point | different rounding or fused multiply-add | integer ticks |
| Undefined behaviour | signed overflow, uninitialised data | checked arithmetic, sanitizers |

**Formulation.** For inputs $x_1, \dots, x_n$:
$$\sigma_k = \delta(\sigma_{k-1}, x_k), \qquad y_k = \omega(\sigma_{k-1}, x_k), \qquad \text{Out}(x_1 \cdots x_n) = y_1 y_2 \cdots y_n.$$
*Legend:* $\sigma_k$ the engine state after the $k$-th input, $y_k$ the output produced by it. *Meaning:* state and output depend only on the previous state and the current input. *Reasoning:* by induction on $k$ (Section 4.9), two runs that agree on $\sigma_0$ and on the inputs agree on all states and outputs. *Assumptions:* $\delta$ and $\omega$ read nothing else. *Use:* the specification that replay tests check. *Example:* Program 10 runs 2000 generated orders twice (live, and from the text journal) and obtains the same 1783 trades and the same hash.

**Short example.**

```text
inputs : the same 2000 journal lines, in the same order
run A  : live engine           hash 08df415447a472b1, 1783 trades
run B  : replay from text      hash 08df415447a472b1, 1783 trades
=> deterministic: outputs are identical
```

**Visual representation.**

```mermaid
flowchart LR
    G1["gateway 1"] --> Q["sequencer: total order and journal"]
    G2["gateway 2"] --> Q
    Q -->|"x1, x2, x3 ..."| E["matching core: single thread, integers, ordered maps"]
    E --> O["output stream y1, y2, y3 ..."]
    Q -->|"same journal"| S["standby engine"]
    S --> O2["identical output stream"]
```

*Figure 17. All non-determinism (which gateway was first) is resolved once, in the sequencer. From there on the core is a pure function of the journal, so the standby produces an identical output stream.*

**Practical relevance.** Exchange and broker cores, hot-standby failover, market simulators and backtesters, and any service that must be able to prove what it did.

### 2.17 Unit, state-transition, invariant and edge-case tests

**Definition.** A **unit test** runs one small piece of code with chosen inputs and compares the result with an expected value. A **state-transition test** exercises the cells of a transition table: for a chosen (state, event) pair it checks the next state, or that the event is rejected and the state unchanged. An **invariant test** checks after each operation that a property which must always hold (Section 2.6) does hold. An **edge-case test** uses inputs at the boundaries of the allowed range or in unusual situations: empty, zero, minimum, maximum, exact fit.

**Intuition.** Testing a lift: press each button in each situation (transition tests), after every trip confirm that the doors are closed and the floor indicator is right (invariants), and try the awkward cases: all buttons at once, the top floor, an empty lift (edge cases).

**Purpose and significance.** A state engine has a small, well-defined specification, so it can be tested almost exhaustively at the level of the transition table, while invariant checks and edge cases catch the errors that typical examples miss. Because the engine is deterministic, every test is repeatable and a failure is reproduced exactly.

**Detailed explanation.** *Unit tests* follow the pattern arrange (build the state), act (apply one input), assert (check the result). Program 9 has nine: a resting buy below the best ask causes no trade; a market buy of 4 fills against the resting sell at 101 (the resting price); a market sell of 50 with only 5 units of bids leaves 45 unfilled. *State-transition tests* enumerate the table. The order machine has 6 states and 4 events, so 24 cells; Program 9 visits all of them and counts the legal ones, which must be exactly 6 (`New` with `Accept` or `Reject`, and `Open` and `PartiallyFilled` with `Cancel` or a legal `Fill`). Each illegal cell must be rejected *and leave the state unchanged*. *Invariant tests* are checks called after every operation: book uncrossed, no empty level, positive remaining quantities, filled at most the size, ledger total zero, bought equals sold (Section 4.7); they turn every test, and later every random test, into a test of all invariants at once. *Edge cases* for this engine: an empty book (spread undefined; a market order trades nothing), a market order larger than the whole book (remainder cancelled, not rested), a limit order that exactly exhausts a level (the level must disappear), a zero or negative quantity (rejected by validation), a cancel of an unknown or already completed order (false, no effect), two orders at the same price (time priority), and overflow at the largest prices and quantities. A good test names the behaviour it checks, tests one thing, is independent of other tests, and is deterministic (no clock, no random numbers without a fixed seed).

**Types and classifications.**

| Test kind | Question answered | Typical size | Catches |
|---|---|---|---|
| Unit | does this function give this result? | one call | logic errors |
| State-transition | is every table cell right? | $|S| \cdot |I|$ cells | missing or wrong transitions, illegal moves accepted |
| Invariant | does the property hold after every step? | a check per step | corruption, partial updates |
| Edge case | does it survive the boundary? | hand-chosen | off-by-one, empty and overflow |
| Integration | do the parts work together? | whole engine | interface mismatches |

**Formulation.** The number of table tests is
$$N_{\text{cells}} = |S| \cdot |I|, \qquad N_{\text{illegal}} = N_{\text{cells}} - N_{\text{legal}}.$$
*Legend:* $|S|$ states, $|I|$ event kinds, $N_{\text{legal}}$ cells that change the state. *Meaning:* the size of the complete table test. *Reasoning:* a table has one cell per pair. *Assumptions:* events are classified into kinds; guards (such as the fill size) add boundary tests per cell. *Use:* planning and reporting coverage. *Example:* $6 \times 4 = 24$ cells, 6 legal, 18 illegal.

**Short example.**

```text
arrange: book with ask 101 x 10
act    : market buy 4
assert : one trade of 4 at 101; 6 remain on the ask
```

**Visual representation.**

```mermaid
flowchart LR
    A["arrange: build state"] --> B["act: apply one input"]
    B --> C["assert: output and next state"]
    B --> D["check invariants"]
    C --> R{"all pass?"}
    D --> R
    R -->|yes| P["pass"]
    R -->|no| F["fail: report input and state"]
```

*Figure 18. The shape of every test in this section: arrange, act, assert the outcome, and additionally assert the invariants. Failures report the input so they can be reproduced.*

**Practical relevance.** Every production engine carries thousands of such tests; they run on each commit with frameworks such as GoogleTest or Catch2 (topic 5), and the transition-table test is the cheapest way to be sure that terminal states really are absorbing.

### 2.18 Property-based testing: introduction

**Definition.** **Property-based testing** checks a **property**, a statement that must hold for *all* inputs of some kind, on many automatically generated inputs. A test consists of a **generator** (produces random inputs, here random order sequences, from a seed), a **property** (a predicate over the input and the system's behaviour), and usually a **shrinker** (reduces a failing input to a smaller one that still fails).

**Intuition.** Instead of checking three hand-picked orders, let the computer invent five hundred different order streams and check, after each one, that the rules of the market were respected. When something fails, ask the computer to throw away everything not needed to see the failure, so that a two-line example remains.

**Purpose and significance.** Examples written by hand reflect what the author thought of. Random generation visits combinations nobody imagined (a cancel arriving just after a partial fill at a level with three orders), and properties are short statements of the specification. The approach is especially effective for state machines and engines, where bugs hide in sequences.

**Detailed explanation.** *Generating*: Program 9 builds a sequence of 60 orders from a seed with a small linear congruential generator, so the sequence is identical on every machine (the standard distribution classes are not guaranteed to produce the same numbers across library implementations, which is why a hand-written generator is used for reproducibility). Prices are drawn from a narrow band (95 to 105) so that orders cross often; quantities from 1 to 20; about one order in five is a market order. *Properties* checked after every order: the book is uncrossed; every trade happens at the price of the older (resting) order; no order is filled beyond its size; at the end, the quantity bought equals the quantity sold. *Running*: 500 seeds, so 30 000 orders; the correct engine passes all 500 sequences. *Detecting a defect*: a planted bug (trading at the aggressor's limit price instead of the resting price, a mistake listed in Section 9) is found on the very first seed, with the message "trade not at resting price". *Shrinking*: the failing 60-order sequence is reduced by repeatedly trying to delete one order and keeping the deletion if the failure persists; the result has 2 orders, a sell of 9 at 95 and a buy of 9 at 102, which is the smallest situation that shows the bug: a resting order and an aggressor with a better limit. *Reproducibility*: the failure report is the seed, so the whole run can be repeated exactly; a test that uses a random seed must always print it. *Limits*: random testing is only as good as its generator (a generator that never produces market orders never tests them), properties must be correct (a wrong property reports false failures), and passing shows no failure was found, not that none exists.

**Types and classifications.**

| Property kind | Example | Where it comes from |
|---|---|---|
| Invariant | book uncrossed after every order | Section 2.6 |
| Conservation | total bought equals total sold | Section 4.7 |
| Metamorphic | same input with all prices shifted by 10 gives the same trades, shifted | symmetry of the rules |
| Round trip | replay of the journal gives the same state | determinism |
| Model-based (oracle) | fast engine agrees with a simple slow reference engine | independent implementation |
| Idempotence | a duplicated input with the same sequence number changes nothing | Section 2.5 |

**Formulation.** If a defect is triggered by a random sequence with probability $p$, independently for each of $n$ sequences, then
$$P(\text{found}) = 1 - (1 - p)^n, \qquad n \ge \frac{\ln(1 - c)}{\ln(1 - p)} \text{ for confidence } c.$$
*Legend:* $p$ the per-sequence detection probability, $n$ the number of sequences, $c$ the wanted probability of detection. *Meaning:* the chance that at least one sequence reveals the defect. *Reasoning:* the chance that all $n$ sequences miss it is $(1-p)^n$. *Assumptions:* independent sequences, a fixed $p$ (in reality $p$ varies with the defect). *Use:* choosing the number of runs. *Example:* $p = 0.02$ and $c = 0.99$ need $n \ge 228$ (Section 4.10).

**Short example.**

```text
for seed in 1..500:
    inputs = generate(seed)
    assert properties(run(inputs))
on failure: print seed, shrink inputs, print the small case
```

**Visual representation.**

```mermaid
flowchart TD
    S["seed"] --> G["generate inputs"]
    G --> R["run engine"]
    R --> P{"properties hold?"}
    P -->|yes| N["next seed"]
    P -->|no| H["shrink: delete inputs while it still fails"]
    H --> M["minimal failing input plus seed"]
```

*Figure 19. The property-testing loop. The seed makes every run repeatable, and the shrinker turns a failing sequence of 60 orders into the 2-order case shown by Program 9.*

**Practical relevance.** Libraries such as QuickCheck (Haskell), Hypothesis (Python) and RapidCheck (C++) *(supplementary)* automate generation and shrinking; the same idea is used for file formats, parsers, databases and distributed protocols. This section builds the mechanism by hand so that its parts are visible.

### 2.19 Deterministic replay and regression tests

**Definition.** **Deterministic replay** re-applies a recorded input journal to an engine and reproduces its behaviour exactly. A **regression test** checks that a change to the code has not altered behaviour that should stay the same; a **golden test** (or approval test) stores the expected output, or a hash of it, and compares each run with it. A **snapshot** is a saved copy of the state from which replay can continue.

**Intuition.** A flight recorder for the engine: keep everything that went in; to investigate, play the tape again and watch it happen identically. A regression test is the same tape played against the new version, with the note "this is what it did before and it was right".

**Purpose and significance.** Replay turns every production incident and every interesting simulated day into a permanent test. Golden tests detect unintended behaviour changes in seconds, including those no individual assertion anticipated. Snapshot-plus-tail replay is also the recovery procedure (Section 3.3), so testing it tests the recovery path.

**Detailed explanation.** Program 10 shows four checks. (1) *Journal round trip*: 2000 generated orders are written as text (29 143 bytes, one input per line), parsed back, and applied to a fresh engine; live run and replay give the same hash (`08df415447a472b1`) and the same 1783 trades. The journal records *inputs only*; outputs are recomputed. (2) *Golden test*: the hash of the trade log is compared with a constant stored in the test; it matches. A hash is used because the full expected output would be long; when it fails, the tooling should also keep the full output so that a difference can be shown. (3) *Detecting a change*: switching the time priority rule (newest first) changes the hash to `fc4d4ed6ff1fb386`, so the test detects the behavioural change immediately. If the change is intended, the golden value is updated deliberately after reviewing the difference, never automatically. (4) *Snapshot plus tail*: for 21 cut points $k = 0, 100, \dots, 2000$, the engine state after $k$ inputs is copied (the snapshot), the remaining inputs are applied to the copy, and the result must equal the full replay; there were 0 mismatches. A different seed (8) gives a different hash, showing that the hash is sensitive to the data. *Hashing*: FNV-1a over the fields of every trade in order (buyer, seller, price, quantity); a hash of the **output stream** is the natural fingerprint because it captures every decision the engine made; a hash of the final **book** can be added. *What must be recorded*: every input that can influence behaviour, including configuration and any "time" the engine uses, each with its sequence number. *Pitfalls*: a hash of memory bytes that include padding, or of text that includes a timestamp, differs between runs; a golden file that is regenerated on every failure tests nothing.

**Types and classifications.**

| Technique | What is stored | Compared | Strength | Weakness |
|---|---|---|---|---|
| Replay equality | journal | live state vs replayed state | tests determinism and recovery | needs a live reference |
| Golden hash | hash of expected output | hash of actual output | tiny, fast | says *that*, not *what*, differs |
| Golden file | full expected output | text diff | shows the difference | large, needs review on change |
| Snapshot plus tail | state copy and journal tail | result vs full replay | tests recovery | state must be fully serialisable |
| Differential | outputs of two versions | version A vs version B | finds changes between releases | needs both versions |

**Formulation.** A 64-bit hash $h$ of the output stream is compared with the golden value $g$:
$$\text{pass} \iff h(\text{Out}(x_1 \cdots x_n)) = g.$$
*Legend:* $x_i$ the journal inputs, $\text{Out}$ the output stream of Section 2.16. *Meaning:* equal outputs always give equal hashes, so a mismatch proves a difference; unequal outputs could collide, which for a good 64-bit hash has probability about $2^{-64}$ per comparison. *Reasoning:* a hash is a deterministic function, so equal inputs give equal values; collisions are possible because many outputs share one of $2^{64}$ values. *Assumptions:* the hash is well mixed (FNV-1a is adequate for testing, not for security), and the output is serialised in a fixed order and format. *Use:* regression tests. *Example:* Program 10, live and replay hashes both `08df415447a472b1`.

**Short example.**

```text
record : journal = all inputs with sequence numbers
replay : engine' = apply(journal); h' = hash(output)
golden : assert h' == stored value
change : new rule -> h' differs -> review, then update golden
```

**Visual representation.**

```mermaid
flowchart LR
    L["live run"] --> J[("journal of inputs")]
    J --> R["replay on new build"]
    R --> H["hash of output"]
    H --> C{"equals golden?"}
    C -->|yes| OK["pass"]
    C -->|no| D["diff outputs, review, fix or update golden"]
    J --> SN["snapshot at k plus tail"]
    SN --> C2{"equals full replay?"}
```

*Figure 20. Replay-based testing. The same journal drives the new build; the output hash is compared with the stored golden value, and a snapshot-plus-tail run is compared with a full replay.*

**Practical relevance.** Exchanges replay whole trading days against each release; backtesters compare simulated results between versions; game studios replay recorded inputs to check determinism; compilers and databases use golden files for their outputs.

### 2.20 Benchmarking state engines

**Definition.** **Benchmarking** measures the performance of a program under a defined workload with a repeatable method. For a state engine the main measures are **throughput** (orders processed per second), **latency** (time to process one order, with its distribution: median, 99th percentile, maximum) and **resource use** (memory, cache misses).

**Intuition.** Timing a car on a fixed track with a stopwatch: run it more than once, ignore the first cold-start lap, note the weather, use the same track for every car, and report the typical lap, not the luckiest.

**Purpose and significance.** Speed claims are useless unless they are measured, and performance regressions are as real as functional ones. Engines on the critical path of trading, games or databases have explicit budgets (for example microseconds per order); measurement shows whether a design change such as the layout changes of topic 10 actually helps.

**Detailed explanation.** Program 11 processes a generated workload of 100 000 orders (seed 42, the same generator as Program 9) and measures the whole batch: one **warm-up** run (first run, ignored, because caches, the branch predictor and the allocator need to settle) and five measured runs, each starting from an empty engine. The **median** of the five is reported because it resists outliers (a run disturbed by the operating system). *Correctness first*: the output checksum (`edabb4ac7d5ba190`), the count of trades (91 494) and identical results in all six runs are printed to standard output, so the benchmark is also a determinism test; the timings go to standard error because they differ on each run. *Measurements* (single thread, the sandbox machine used for this note, GCC 13): without optimisation the five runs took 27.7 to 28.3 ms with a median of 28.0 ms, that is 3.6 million orders per second or 280 ns per order; compiled with `-O2` the median was 5.6 ms, 17.9 million orders per second, 56 ns per order. These numbers depend on the machine and must not be copied as facts about C++; the *method* is the content. *Workload matters*: this workload crosses the book very often (91 494 trades from 100 000 orders, with prices in a band of 11 ticks), so the book stays shallow; a realistic workload has many more resting orders, cancels and deeper books, and the result can differ a lot. *Good practice*: always benchmark an optimised build (`-O2`); run on an otherwise idle machine; repeat and report median and spread (here about 2 to 4 percent); prevent the compiler from removing the work (the result is used); measure a batch rather than a single operation when the operation is shorter than the clock resolution; for latency record each operation time in a histogram and report percentiles *(supplementary)*; compare two versions on the same workload in the same session. *Microbenchmark versus macrobenchmark*: timing one function in isolation versus timing the full pipeline with realistic input; both are needed (profiling is treated in topic 28).

**Types and classifications.**

| Measure | Definition | Computed as | Note |
|---|---|---|---|
| Throughput | orders per second | $N / T$ | from batch time $T$ |
| Mean latency | time per order | $T / N$ | hides the tail |
| Percentile latency | time below which $q$ percent of orders finish | sort per-order times | p99 shows the tail |
| Warm-up | first run(s) discarded | | caches, branch predictor |
| Repetition | several runs, take median | | robust to noise |
| Checksum | fingerprint of results | | proves the same work was done |

**Formulation.**
$$\text{throughput} = \frac{N}{T}, \qquad \text{latency}_{\text{mean}} = \frac{T}{N}, \qquad \text{speed-up} = \frac{T_{\text{old}}}{T_{\text{new}}}.$$
*Legend:* $N$ orders processed, $T$ time for the batch in seconds. *Meaning:* rates and ratios derived from a measured time. *Reasoning:* throughput and mean latency are reciprocal (multiplied by $10^9$ the mean latency is in nanoseconds). *Assumptions:* identical work in each run (checked by checksum), stable machine, timer resolution much finer than $T$. *Use:* comparing builds and designs. *Example:* $N = 100\,000$, $T = 28.0$ ms gives $3.57 \times 10^6$ orders per second and 280 ns per order; $T = 5.59$ ms gives 17.9 million per second and a speed-up of $28.0 / 5.59 \approx 5.0$ from optimisation.

**Short example.**

```text
warm-up run (ignored)
5 timed runs of the same 100000 orders -> sort -> median
print checksum (stdout), print times (stderr)
throughput = N / median
```

**Visual representation.**

```mermaid
flowchart LR
    W["generate workload, fixed seed"] --> U["warm-up run, ignored"]
    U --> R["5 timed runs, fresh engine each"]
    R --> M["median and spread"]
    R --> K["checksum identical in all runs?"]
    M --> O["orders/s and ns per order"]
    K --> O
```

*Figure 21. A benchmarking procedure. Results are reported only if the checksum proves that every run did the same work; the median is taken over the timed runs.*

**Practical relevance.** Latency budgets of trading systems, frame-time budgets in games, regression tracking in continuous integration, and capacity planning for services; it is also how data-layout and container choices (topics 9 and 10) are decided with evidence.
---

## 3. Detailed Theory and Working Mechanisms

### 3.1 What "deterministic" requires

An engine is deterministic if its outputs and final state are a function of its input sequence alone. In practice the following must hold, and each item below is a typical way in which real systems fail.

| Requirement | What can go wrong | Practice |
|---|---|---|
| All inputs are explicit | hidden reads of the clock, files, environment | timestamps come from the input events |
| Transition function is pure | globals, static variables, counters | state lives in one object passed explicitly |
| Order of inputs is fixed | concurrent producers, network reordering | a single **sequencer** assigns sequence numbers |
| Iteration order is fixed | `unordered_map` order depends on hashing and history | ordered containers or explicit sorting |
| Arithmetic is exact and identical | floating-point differences between machines or compilers | integers for money and prices |
| Identifiers are reproducible | random or time-based ids | ids from a counter inside the state |
| No uninitialised data | values depend on leftover memory | initialise every member |
| One thread of control in the core | races change the order of effects | single-threaded matching core; parallelism around it |

### 3.2 Architecture of an event-sourced engine

```mermaid
flowchart LR
    G["gateway: validate and parse"] --> Q["sequencer: assigns sequence numbers"]
    Q --> J[("input journal")]
    Q --> M["engine core: decide + evolve"]
    M --> O["output events: fills, acks, rejects"]
    M --> S[("snapshots")]
    O --> D["downstream: ledger, market data, reports"]
```

*Figure 22. The sequencer orders all inputs and writes them to the journal; the single-threaded core applies them one at a time; its outputs feed ledger, market data and reporting. Recovery loads the last snapshot and replays the journal tail.*

Responsibilities: the **gateway** rejects malformed or unauthorised requests before they reach the core (Section 2.6); the **sequencer** fixes the order of inputs and makes it durable; the **core** holds the state (books, accounts), applies `decide` and `evolve`, and emits events; **downstream consumers** (ledger, market data, reporting) read the event stream and maintain their own projections.

### 3.3 Recovery, replay and testing by replay

*Crash recovery*: load the latest snapshot (state after event $k$) and replay journal entries $k+1, \dots$; because the core is deterministic the recovered state equals the lost one. *Disaster recovery and high availability*: a second engine consuming the same journal stays in exact agreement (state machine replication). *Debugging*: a production incident is reproduced by replaying the recorded input on a developer machine. *Regression testing*: a recorded session is replayed against a new version; the output stream or a hash of the final state must match the expected one, or the differences explain the change in behaviour. *Idempotent processing*: each input carries a sequence number or unique id; an input whose id is at or below the last applied one is ignored, so a re-delivered message is harmless.

### 3.4 Validation layers in a trading engine

| Layer | Example checks | Reaction |
|---|---|---|
| Gateway (syntax, permission) | well-formed message, known account, active session | reject before sequencing |
| Pre-trade risk (state-dependent) | order size limit, price collar, enough cash or stock, position limit | reject with a reason code |
| Engine rules | tick size, lot size, account state `Active`, order state allows the event | reject command |
| Post-operation invariants | uncrossed book, no empty levels, ledger sums to zero | assertion: a defect, stop and investigate |

### 3.5 Money and precision

Prices and amounts are integers in the smallest unit (cents, or instrument-specific ticks). Multiplication of quantity by price can overflow a 64-bit integer for large values; the bound of the model must be stated (in Program 6, quantities up to millions and prices up to millions of cents are safe: $10^6 \cdot 10^6 = 10^{12} \ll 9.2 \cdot 10^{18}$). Division (average cost, fee percentages) needs an explicit rounding rule (round half up, round to even, truncate) and the remainder must be accounted for, or the ledger will not balance. Currency conversion and fractional prices use fixed-point scaling with a documented scale *(supplementary)*.

### 3.6 Assumptions and limits of the model

- One instrument, one venue, one thread, continuous matching; no auctions, fees, taxes or stop orders.
- Orders are matched immediately on arrival; network latency and the physical sequencing problem are out of scope.
- No short selling in the position model; average-cost accounting only.
- The programs illustrate the structure of such systems; a production exchange adds persistence, risk systems, market-data distribution, regulatory reporting and extreme attention to latency.


### 3.7 A testing strategy for a state engine

Tests form layers, cheapest first (Section 2.17 to 2.19). (1) *Transition-table tests* are exhaustive and take microseconds: every cell of every machine. (2) *Unit and edge-case tests* pin down individual behaviours (one matching rule, one boundary). (3) *Invariant checks* are wired into the engine in test builds (an `assert` after every operation) so that every other test also tests them. (4) *Property-based tests* generate thousands of random sequences with a fixed seed and check the invariants and conservation laws; a failing case is shrunk and reported with its seed. (5) *Replay and golden tests* run recorded journals (production days, found bugs, generated sessions) and compare output hashes. (6) *Differential tests* compare the engine with a deliberately simple reference implementation, or the new version with the previous one. A failing test at a higher layer should lead to a new, smaller test at a lower layer: the shrunk property failure becomes a permanent unit test. Tests use the same deterministic core as production, so no test needs mocks of time or randomness, because neither reaches the core.

| Layer | Runs | Feedback | Typical count |
|---|---|---|---|
| Table and unit | every save | seconds | hundreds to thousands |
| Property-based | every commit | seconds to a minute | $10^2$ to $10^5$ sequences |
| Replay and golden | every commit or night | minutes | a few large journals |
| Benchmark | release or night | minutes | a few workloads |

### 3.8 Measuring performance honestly

A measurement is an experiment and needs a control. The *independent variable* is the design or build being compared; everything else (workload, seed, machine, compiler flags, load on the machine) is held fixed. The *dependent variable* is time per batch, turned into throughput. *Noise* comes from the scheduler, frequency scaling, cache and memory state, and other processes; it is reduced by repeating and by using the median, and it is reported as a spread. *Validity* requires that the measured code does the work it is supposed to do: the output checksum proves it, and it also catches an optimisation that silently changed behaviour. Timings never enter the engine's output or the golden hash, since they differ on every run; a benchmark program therefore writes timings to a separate stream. A result is meaningful only together with its conditions (machine, compiler, flags, workload).

---

## 4. Mathematical Foundations and Derivations

### 4.1 Replay determinism and snapshot correctness

**Statement.** If `evolve` is a function of its two arguments only, then the state after $n$ events depends only on $s_0$ and $(e_1, \dots, e_n)$, and for any $0 \le k \le n$ replaying the tail from the snapshot $s_k$ gives the same $s_n$.

**Assumptions.** `evolve` pure and total; events replayed in log order.

**Derivation.**

1. Define $s_j = \text{evolve}(s_{j-1}, e_j)$ for $j = 1, \dots, n$.
2. Induction on $j$: $s_0$ is given. If $s_{j-1}$ is determined by $s_0, e_1, \dots, e_{j-1}$, then $s_j$ is a function of $s_{j-1}$ and $e_j$ only, hence of $s_0, e_1, \dots, e_j$.
3. So two runs with the same $s_0$ and the same events produce the same states at every step.
4. The snapshot $s_k$ is by definition the value of step $k$. Starting the same recurrence from $s_k$ with events $e_{k+1}, \dots, e_n$ computes exactly steps $k+1, \dots, n$ of the original recurrence, so the result is $s_n$.

**Interpretation.** Purity is the only property needed; everything else (replication, recovery, audit) follows from it.

**Worked check.** Program 2: two replays of the four events gave balance 7000 and version 4 with equal hashes. Program 3: the snapshot after two events plus the two later events equalled the full replay (balance 0, version 4).

### 4.2 Counting legal transitions and required tests

**Statement.** A machine with $|S|$ states and $|E|$ event kinds has $|S| \cdot |E|$ (state, event) pairs; a complete test suite needs one case per pair.

**Derivation.**

1. Each pair is a cell of the transition table.
2. Order machine (Program 5): $6 \times 4 = 24$ cells. Legal: `New` with Accept and Reject (2), `Open` with Fill and Cancel (2), `PartiallyFilled` with Fill and Cancel (2); the three terminal states have none. Total legal: 6.
3. Illegal cells: $24 - 6 = 18$, and each must be *rejected without changing the state*.
4. Account machine: $4 \times 4 = 16$ cells (from-state, to-state); legal: Pending to Active and Closed, Active to Frozen and Closed, Frozen to Active and Closed: 6; illegal: 10.
5. The `Fill` cell is data-dependent: its guard splits it into three outcomes (fill too large: illegal; fill less than remaining: `PartiallyFilled`; fill equal to remaining: `Filled`), so the cases to test for `Fill` are at least three per live state.

**Interpretation.** Most cells of a well-designed lifecycle are illegal, and the tests for the illegal ones are as important as those for the legal ones.

**Worked check.** Program 5 exercised `Fill` in `New` (illegal), `Accept`, two legal fills, one oversized fill (illegal), and `Cancel` in `Filled` (illegal): 4 illegal cells out of the 18, all correctly refused and with the invariant intact.

### 4.3 Exact money: why not floating point

**Statement.** Decimal fractions such as 0.1 have no finite binary representation, so `double` arithmetic on money accumulates representation error; integers in the smallest unit are exact as long as no overflow occurs.

**Derivation.**

1. A binary floating-point number is $m \cdot 2^{e}$ with integer $m$. The decimal $0.1 = 1/10 = 1/(2 \cdot 5)$ has the factor 5 in its denominator, so it is not of the form $m / 2^{j}$ and cannot be represented exactly.
2. The nearest `double` to 0.1 is about $0.1000000000000000055511$, to 0.2 about $0.2000000000000000111022$; their sum is about $0.3000000000000000444089$ after rounding, and the nearest `double` to 0.3 is about $0.299999999999999988898$. These are different numbers, so `0.1 + 0.2 == 0.3` is false.
3. In cents: $10 + 20 = 30$ exactly, since integer addition is exact.
4. Overflow test for non-negative $a, b$ and limit $M$: $a + b \le M \iff b \le M - a$. The right-hand side cannot overflow because $0 \le a \le M$.
5. Range: a signed 64-bit integer holds up to $9.22 \cdot 10^{18}$ cents, about $9.2 \cdot 10^{16}$ currency units.

**Interpretation.** Use integers for quantities, prices and balances; convert to decimal text only at the boundary.

**Worked check.** Program 4 printed `0.1 + 0.2 == 0.3 in double: 0; 10 + 20 == 30 in cents: 1`, and refused a deposit that would have exceeded the maximum without performing the addition.

### 4.4 The ledger invariant and average-cost accounting

**Statement.** If every posted transaction has lines summing to zero, the sum of all account balances is zero at all times. With average-cost accounting, selling $q$ of $Q$ units removes cost $C q/Q$ and realizes $q p - C q / Q$.

**Derivation (ledger).**

1. Initially all balances are zero: the total is 0.
2. Posting a transaction with lines $\ell_1, \dots, \ell_m$ adds $\ell_i$ to one account each; the total changes by $\sum_i \ell_i = 0$.
3. By induction the total is 0 after any number of transactions. A transaction that does not balance is refused before posting (Program 6 throws).

**Derivation (average cost).**

1. A position has $Q$ units with total cost $C$: average cost $C/Q$ per unit.
2. Selling $q$ units removes their share of the cost, $C q/Q$, leaving $Q - q$ units with cost $C - Cq/Q$, whose average is still $C/Q$.
3. Proceeds are $q p$; the realized profit is proceeds minus the cost removed.
4. Ledger lines: debit `cash` $q p$; credit `sec` $Cq/Q$; credit `realized_pnl` $q p - C q/Q$. They sum to $qp - Cq/Q - (qp - Cq/Q) = 0$. (A loss is a negative credit, that is a debit.)

**Interpretation.** Double entry gives a free global checksum: any bug that creates or destroys value shows up as a non-zero total.

**Worked check.** Program 6: after buying 10 at 15 000 and 5 at 16 000, $C = 150\,000 + 80\,000 = 230\,000$, $Q = 15$. Selling 6 at 17 000: cost removed $230\,000 \cdot 6/15 = 92\,000$; proceeds 102 000; realized 10 000; remaining $Q = 9$, $C = 138\,000$ (average 15 333.33, unchanged). Cash $1\,000\,000 - 150\,000 - 80\,000 + 102\,000 - 600\,000 = 272\,000$; five entries, total 0.

### 4.5 Reconciliation as a keyed comparison

**Statement.** Reconciling two keyed sets (symbol to quantity, plus cash) finds exactly the keys where the values differ or where a key is present on one side only, in $O(n \log n)$ time with ordered maps (or $O(n)$ with hashing).

**Derivation.**

1. Let $A$ be the internal map and $B$ the external map. The breaks are $\{k \in A \cup B : A(k) \ne B(k)\}$, with a missing key treated as 0 (or reported as "only one side").
2. Walk both ordered maps in parallel, or look up each key of one in the other; every key is examined once in each direction.
3. With balanced trees each lookup is $O(\log n)$: total $O(n \log n)$; the parallel merge is $O(n)$ after both are sorted.
4. Cash is one additional key.

**Interpretation.** The check must run in both directions; iterating only over internal positions misses items the external side has and we do not.

**Worked check.** Program 6, statement 2: cash 272 000 vs 272 500 (break 1); MSFT 20 vs 19 (break 2); TSLA present only externally (break 3); AAPL 9 vs 9 matches. Total 3 breaks; statement 1 had 0.

### 4.6 The uncrossed-book invariant, spread and depth

**Statement.** If an incoming limit order is matched until it no longer crosses, and only then rests, the book stays uncrossed: best bid $<$ best ask.

**Derivation.**

1. Suppose the book is uncrossed before the arrival of a buy limit order at price $L$.
2. The matching loop stops when the order is filled, or the ask side is empty, or the best ask $a_1 > L$.
3. In the first two cases nothing rests (or the ask side is empty: no crossing is possible). In the third, the order rests at $L < a_1$, so the new best bid is $\max(b_1, L) < a_1$.
4. Other operations keep it: cancelling removes an order (the best bid can only fall, the best ask only rise); a resting order that trades is removed only from the side that was hit. The sell case is symmetric.

**Interpretation.** A crossed book never exists between operations; it can only occur if a resting order is inserted without matching (Program 7 does this on purpose, with a non-crossing data set).

**Spread, mid and depth.** spread $= a_1 - b_1 > 0$; mid $= (a_1 + b_1)/2$; cumulative ask depth $D(p) = \sum_{a_i \le p} \text{qty}_i$.

**Worked check.** Program 7: spread $10\,005 - 9995 = 10$, mid 10 000, $D_{\text{ask}}(10\,010) = 240$. After both orders at 10 005 are cancelled the best ask is 10 010, the spread 15. Relative spread $10/10\,000 = 0.1$ percent.

### 4.7 Conservation, price improvement and VWAP in matching

**Statement.** In every matching run: (a) total bought equals total sold; (b) the filled quantity of an order is the sum of its trade quantities and never exceeds its size; (c) a buyer never pays more than its limit and a seller never receives less; (d) the volume-weighted average price of a set of trades is $\sum q_k p_k / \sum q_k$.

**Derivation.**

1. (a) Each trade adds the same quantity $q$ to one buy order and one sell order, so $\sum_{\text{buys}} \text{filled} = \sum_{\text{trades}} q = \sum_{\text{sells}} \text{filled}$.
2. (b) The trade quantity is $\min(\text{incoming remaining}, \text{resting remaining})$, so neither order's remaining quantity becomes negative.
3. (c) A trade occurs at the resting price $p$ only if the crossing test holds: for a buy with limit $L$, $p \le L$; for a sell with limit $L$, $p \ge L$. The difference $|L - p|$ is the **price improvement** per unit.
4. (d) Weight each trade price by its quantity.

**Interpretation.** These are checkable invariants: a simulator can assert them after every order.

**Worked check.** Program 8: 9 trades, volume 670, notional $6\,696\,400$, VWAP $= 6\,696\,400/670 \approx 9994.63$. The buy limit at 10 010 traded 100 units at 10 005: improvement $5 \cdot 100 = 500$ in total. Volume by side: buys $100 + 150 + 120 + 300 = 670$ (orders 9, 10, and the resting bids 2, 3, 1, 4) equals sells $670$ (orders 5, 7, 6, 8, 11, 12).

### 4.8 Cost of matching

**Statement.** Submitting an order that produces $k$ fills costs $O(k + \log L)$ with an ordered map of levels; processing $m$ orders costs $O(m \log L)$ in total.

**Derivation.**

1. Finding the best level is `begin()`: $O(1)$; each fill consumes the front order of a level: $O(1)$; erasing an exhausted level is amortised $O(1)$.
2. Resting a remainder needs a map lookup or insertion: $O(\log L)$.
3. Each fill either exhausts a resting order or exhausts the incoming order. A resting order is exhausted at most once in its life and an incoming order once, so over $m$ orders the number of fills is at most $2m$.
4. Summing: fills $O(m)$, plus at most one rest per order $O(m \log L)$: total $O(m \log L)$.
5. Cancel by scanning costs $O(n)$ for $n$ resting orders; with an id-to-position index it is $O(\log L)$ or $O(1)$.

**Interpretation.** Matching is cheap; the practical cost is memory access (topic 10), not arithmetic.

**Worked check.** Program 8 processed $m = 12$ orders with 9 fills, below the bound $2m = 24$.

### 4.9 Determinism of the engine by induction

**Statement.** If the initial state $\sigma_0$ and the input sequence $x_1, \dots, x_n$ are the same in two runs, and $\delta$ and $\omega$ depend only on their arguments, then the states $\sigma_k$ and outputs $y_k$ are equal for all $k \le n$.

**Assumptions.** The transition function reads no hidden input (Section 2.16), and the state includes every value the function uses (book, counters).

**Derivation.**

1. Base case: $\sigma_0 = \sigma_0'$ by assumption.
2. Step: suppose $\sigma_{k-1} = \sigma_{k-1}'$. Input $x_k = x_k'$ by assumption.
3. Then $\sigma_k = \delta(\sigma_{k-1}, x_k) = \delta(\sigma_{k-1}', x_k') = \sigma_k'$, because a function of equal arguments gives equal results.
4. In the same way $y_k = \omega(\sigma_{k-1}, x_k) = y_k'$.
5. By induction the claim holds for all $k$, so the output streams are identical.

**Interpretation.** The proof is trivial *if* the function has only these arguments; all the engineering effort of Section 2.16 is to make that hypothesis true. If any hidden input $h_k$ (a clock reading, a hash-table order) is used, the proof fails at step 3 because the arguments are $(\sigma_{k-1}, x_k, h_k)$ and the $h_k$ may differ.

**Worked check.** Program 10: the live run and the journal replay agree on 1783 trades and on the hash `08df415447a472b1`; the run with a changed priority rule is a different function $\delta'$ and its hash differs.

### 4.10 How many random sequences are enough?

**Statement.** If each random sequence reveals a given defect with probability $p$, independently, the probability that at least one of $n$ sequences reveals it is $1 - (1-p)^n$, and $n \ge \ln(1-c) / \ln(1-p)$ sequences give probability at least $c$.

**Assumptions.** Independent sequences (different seeds), constant $p$.

**Derivation.**

1. One sequence misses the defect with probability $1 - p$.
2. $n$ independent sequences all miss with probability $(1-p)^n$.
3. So $P(\text{found}) = 1 - (1-p)^n$.
4. Require $1 - (1-p)^n \ge c$, that is $(1-p)^n \le 1 - c$.
5. Take logarithms; since $\ln(1-p) < 0$ the inequality reverses: $n \ge \ln(1-c)/\ln(1-p)$.

**Interpretation.** Rare defects need many runs: for small $p$, $\ln(1-p) \approx -p$, so $n \approx -\ln(1-c)/p$; for $c = 0.99$ this is about $4.6/p$. Halving $p$ doubles the runs needed; a better generator that raises $p$ is worth more than more seeds.

**Worked check.** $p = 0.02$, $c = 0.99$: $n \ge \ln 0.01 / \ln 0.98 = (-4.605)/(-0.020203) = 227.9$, so $n = 228$. With $p = 0.01$ the bound is 459. Program 9 ran 500 sequences; a defect that one sequence in 100 would reveal is found with probability $1 - 0.99^{500} \approx 0.993$.

### 4.11 Cost of shrinking

**Statement.** Shrinking by single deletions on a failing input of $n$ orders needs at most $O(n^2)$ engine runs, each $O(n \log L)$, so $O(n^3 \log L)$ in the worst case, and the result is *one-minimal*: deleting any single remaining order makes the failure disappear.

**Derivation.**

1. Each pass tries deleting each of at most $n$ orders and restarts after the first successful deletion.
2. A successful deletion shortens the input by one, so there are at most $n$ successful deletions.
3. Between two successful deletions at most $n$ candidates are tried, so at most $n \cdot n$ runs fail or succeed in total, plus a final pass of at most $n$ runs with no success.
4. Each run replays at most $n$ orders at $O(\log L)$ each (Section 4.8).
5. The loop ends only when a full pass finds no deletion that keeps the failure, which is the definition of one-minimal.

**Interpretation.** One-minimal is not globally minimal, but it is small in practice. Smarter shrinkers delete halves and quarters first (delta debugging) *(supplementary)*.

**Worked check.** $n = 60$ gives at most about $3600$ runs of at most 60 orders; the actual shrink of Program 9 ended with 2 orders, and neither order can be removed, since one order alone cannot trade.

### 4.12 Hash comparison and benchmark arithmetic

**Statement.** (a) If two outputs are equal their hashes are equal; if they differ, a well-mixed $b$-bit hash collides with probability about $2^{-b}$. (b) For a batch of $N$ orders in time $T$: throughput $= N/T$, mean latency $= T/N$, and for $k$ runs the median is the middle value of the sorted times.

**Derivation.**

1. (a) A hash is a function, so equal inputs give equal outputs. For unequal inputs, a well-mixed hash behaves like a random value among $2^b$ values, so two differing outputs share a value with probability $1/2^b$.
2. For $b = 64$: $2^{-64} \approx 5.4 \times 10^{-20}$ per comparison, negligible for test suites of any realistic size.
3. (b) Rate is work over time, $N/T$; its reciprocal is time per unit of work, $T/N$.
4. The median of an odd number of runs is the element at index $\lfloor k/2 \rfloor$ of the sorted list, and it does not change if the largest value is replaced by any larger number (robustness).

**Interpretation.** A hash mismatch is certain evidence of a difference; a hash match is overwhelming but not absolute evidence of equality. The median ignores one disturbed run, the mean would not.

**Worked check.** Program 11: five times 28.16, 27.95, 28.31, 27.72, 28.03 ms sort to 27.72, 27.95, 28.03, 28.16, 28.31; the median is 28.03 ms, the spread $(28.31 - 27.72)/28.03 \approx 2.1$ percent; $100\,000 / 0.02803 = 3.57 \times 10^6$ orders per second and $28.03 / 100\,000 = 280$ ns per order.


---

## 5. Executable Models (C++)

All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` without warnings; the outputs shown were captured from real runs. Every program is deterministic: running it again prints exactly the same text.

### 5.1 State transitions: table-driven and variant-based machines

**Pseudocode.**

```text
turnstile: next[state][input] is a 2 x 2 table
    run: for each input, print  state --input--> next; state = next
variant machine: Idle | Running{ticks} | Done{total}
    step(m, event): valid event -> new state, else unchanged
```

```cpp
#include <array>
#include <iostream>
#include <string>
#include <variant>

// 1. Table-driven finite-state machine: a turnstile.
enum class State { Locked, Unlocked };
enum class Input { Coin, Push };

const char* name(State s) {
    return s == State::Locked ? "Locked" : "Unlocked";
}
const char* name(Input i) {
    return i == Input::Coin ? "Coin" : "Push";
}

// next[state][input]
constexpr std::array<std::array<State, 2>, 2> kNext{{
    {State::Unlocked, State::Locked},  // from Locked
    {State::Unlocked, State::Locked},  // from Unlocked
}};

// 2. Variant-based machine: each state carries its own data.
struct Idle {};
struct Running {
    int ticks;
};
struct Done {
    int total;
};
using Machine = std::variant<Idle, Running, Done>;

Machine step(const Machine& m, const std::string& ev) {
    if (std::holds_alternative<Idle>(m) && ev == "start")
        return Running{0};
    if (auto* r = std::get_if<Running>(&m)) {
        if (ev == "tick") return Running{r->ticks + 1};
        if (ev == "stop") return Done{r->ticks};
    }
    return m;  // event not valid in this state: no change
}

std::string show(const Machine& m) {
    struct V {
        std::string operator()(Idle) const { return "Idle"; }
        std::string operator()(Running r) const {
            return "Running(" + std::to_string(r.ticks) + ")";
        }
        std::string operator()(Done d) const {
            return "Done(" + std::to_string(d.total) + ")";
        }
    };
    return std::visit(V{}, m);
}

int main() {
    State s = State::Locked;
    for (Input in : {Input::Push, Input::Coin, Input::Coin,
                     Input::Push, Input::Push}) {
        State to = kNext[int(s)][int(in)];
        std::cout << name(s) << " --" << name(in) << "--> "
                  << name(to) << '\n';
        s = to;
    }

    Machine m = Idle{};
    std::cout << "start in " << show(m) << '\n';
    for (std::string ev :
         {"tick", "start", "tick", "tick", "stop", "tick"}) {
        Machine before = m;
        m = step(m, ev);
        std::cout << show(before) << " -" << ev << "-> "
                  << show(m) << '\n';
    }
}
```

*Output:*

```text
Locked --Push--> Locked
Locked --Coin--> Unlocked
Unlocked --Coin--> Unlocked
Unlocked --Push--> Locked
Locked --Push--> Locked
start in Idle
Idle -tick-> Idle
Idle -start-> Running(0)
Running(0) -tick-> Running(1)
Running(1) -tick-> Running(2)
Running(2) -stop-> Done(2)
Done(2) -tick-> Done(2)
```

**Reading the output.** The turnstile stays `Locked` on a push and opens on a coin; a second coin in `Unlocked` changes nothing. In the variant machine `tick` is ignored in `Idle`, `start` creates `Running(0)`, ticks count up, `stop` carries the count into `Done(2)`, and a later `tick` in `Done` is ignored.

**Complexity and edge cases.** Each step is $O(1)$. Edge cases: an input that is not valid in the current state (handled by "unchanged" here; a financial engine would reject it explicitly), and a table whose cells are not all filled (the compiler's array initialisation would leave zeros, which is why the table is complete).

### 5.2 Immutable state, pure functions and replay

**Pseudocode.**

```text
apply(state, event): copy state; change the copy; return it   (pure)
apply_in_place(state&, event): change the argument   (impure)
replay(log): s = initial; for each e: s = apply(s, e); return s
hash(state): FNV-1a over the fields (compare two states)
```

```cpp
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>

struct Account {
    std::int64_t balance = 0;  // cents
    int version = 0;
};
struct Event {
    std::string kind;  // "dep" or "wd"
    std::int64_t amount;
};

// Pure: the result depends only on the arguments; nothing is
// modified and nothing outside is read or written.
Account apply(const Account& a, const Event& e) {
    Account n = a;
    n.balance += (e.kind == "dep" ? e.amount : -e.amount);
    n.version = a.version + 1;
    return n;
}

// Impure: modifies its argument in place (mutable state).
void apply_in_place(Account& a, const Event& e) {
    a.balance += (e.kind == "dep" ? e.amount : -e.amount);
    ++a.version;
}

// Impure: reads hidden state (a global counter).
int g_calls = 0;
std::int64_t fee_impure(std::int64_t amount) {
    return amount / 100 + g_calls++;  // result changes per call
}
std::int64_t fee_pure(std::int64_t amount) {
    return amount / 100;
}

// A fold over the log: state = fold(apply, initial, events)
Account replay(const std::vector<Event>& log) {
    Account a;
    for (const auto& e : log) a = apply(a, e);
    return a;
}

std::uint64_t hash(const Account& a) {  // FNV-1a over the fields
    std::uint64_t h = 1469598103934665603ull;
    for (std::int64_t v : {a.balance, std::int64_t(a.version)})
        for (int i = 0; i < 8; ++i) {
            h ^= std::uint64_t(v >> (8 * i)) & 0xff;
            h *= 1099511628211ull;
        }
    return h;
}

int main() {
    std::vector<Event> log{
        {"dep", 10000}, {"wd", 2500}, {"dep", 700}, {"wd", 1200}};
    Account a0;
    Account a1 = apply(a0, log[0]);
    std::cout << "a0: " << a0.balance << " v" << a0.version
              << "   a1: " << a1.balance << " v" << a1.version
              << '\n';

    Account r1 = replay(log), r2 = replay(log);
    std::cout << "replay 1: " << r1.balance << " v" << r1.version
              << ", replay 2: " << r2.balance << " v"
              << r2.version
              << ", same hash: " << (hash(r1) == hash(r2))
              << '\n';

    Account m;
    for (auto& e : log) apply_in_place(m, e);
    std::cout << "in-place result equals fold: "
              << (hash(m) == hash(r1)) << '\n';

    std::cout << "pure fee(5000) twice: " << fee_pure(5000)
              << ", " << fee_pure(5000) << '\n';
    std::cout << "impure fee(5000) twice: " << fee_impure(5000)
              << ", " << fee_impure(5000) << '\n';

    // A prefix of the log gives the state at an earlier time.
    Account at2;
    for (int i = 0; i < 2; ++i) at2 = apply(at2, log[i]);
    std::cout << "state after 2 events: " << at2.balance << " v"
              << at2.version << '\n';
}
```

*Output:*

```text
a0: 0 v0   a1: 10000 v1
replay 1: 7000 v4, replay 2: 7000 v4, same hash: 1
in-place result equals fold: 1
pure fee(5000) twice: 50, 50
impure fee(5000) twice: 50, 51
state after 2 events: 7500 v2
```

**Reading the output.** `a0` is untouched by `apply` (balance 0, version 0) while `a1` has the new values. Two replays of the same log agree (same balance, same version, same hash), and the in-place version reaches the same final state. The pure fee function returns 50 twice; the impure one, which reads a hidden counter, returns 50 and then 51. The prefix of two events gives the state at that time.

**Complexity and edge cases.** `apply` copies a small struct, $O(1)$; replay is $O(n)$ for $n$ events. Edge cases: copying a large state on every event would be expensive (persistent data structures or in-place updates inside a single owner solve this), and the impure fee breaks replay.

### 5.3 Commands, events and event sourcing

**Pseudocode.**

```text
decide(state, command) -> events or error:
    closed? reject;  amount <= 0? reject
    withdraw > balance? reject;  close with balance != 0? reject
evolve(state, event) -> state: apply the fact, version + 1
loop: decide; if events: append to log, evolve; else print reject
rebuild: fold evolve over the log alone; snapshot + tail test
```

```cpp
#include <cstdint>
#include <iostream>
#include <optional>
#include <string>
#include <variant>
#include <vector>

using Money = std::int64_t;  // cents

// Commands: requests that may be refused.
struct Deposit {
    Money amount;
};
struct Withdraw {
    Money amount;
};
struct CloseAccount {};
using Command = std::variant<Deposit, Withdraw, CloseAccount>;

// Events: facts that already happened; never refused.
struct Deposited {
    Money amount;
};
struct Withdrawn {
    Money amount;
};
struct Closed {};
using Event = std::variant<Deposited, Withdrawn, Closed>;

struct State {
    Money balance = 0;
    bool open = true;
    int version = 0;
};

// evolve: (state, event) -> state. Pure, cannot fail.
State evolve(State s, const Event& e) {
    struct V {
        State& s;
        void operator()(const Deposited& d) {
            s.balance += d.amount;
        }
        void operator()(const Withdrawn& w) {
            s.balance -= w.amount;
        }
        void operator()(const Closed&) { s.open = false; }
    };
    std::visit(V{s}, e);
    ++s.version;
    return s;
}

// decide: (state, command) -> events, or a reason for refusal.
struct Decision {
    std::vector<Event> events;
    std::optional<std::string> error;
};
Decision decide(const State& s, const Command& c) {
    if (!s.open) return {{}, "account closed"};
    if (auto* d = std::get_if<Deposit>(&c)) {
        if (d->amount <= 0)
            return {{}, "amount must be positive"};
        return {{Deposited{d->amount}}, std::nullopt};
    }
    if (auto* w = std::get_if<Withdraw>(&c)) {
        if (w->amount <= 0)
            return {{}, "amount must be positive"};
        if (w->amount > s.balance)
            return {{}, "insufficient funds"};
        return {{Withdrawn{w->amount}}, std::nullopt};
    }
    if (s.balance != 0)
        return {{}, "balance must be zero to close"};
    return {{Closed{}}, std::nullopt};
}

std::string show(const Event& e) {
    if (auto* d = std::get_if<Deposited>(&e))
        return "Deposited(" + std::to_string(d->amount) + ")";
    if (auto* w = std::get_if<Withdrawn>(&e))
        return "Withdrawn(" + std::to_string(w->amount) + ")";
    return "Closed";
}

int main() {
    std::vector<Event> log;  // the only thing that is stored
    State cur;
    std::vector<std::pair<std::string, Command>> cmds{
        {"deposit 5000", Deposit{5000}},
        {"withdraw 1200", Withdraw{1200}},
        {"withdraw 9000", Withdraw{9000}},
        {"deposit -5", Deposit{-5}},
        {"close", CloseAccount{}},
        {"withdraw 3800", Withdraw{3800}},
        {"close", CloseAccount{}},
        {"deposit 100", Deposit{100}},
    };
    for (auto& [label, c] : cmds) {
        Decision d = decide(cur, c);
        if (d.error) {
            std::cout << label << " -> REJECTED: " << *d.error
                      << '\n';
            continue;
        }
        for (auto& e : d.events) {
            log.push_back(e);
            cur = evolve(cur, e);
            std::cout << label << " -> " << show(e) << '\n';
        }
    }
    std::cout << "log length " << log.size() << ", balance "
              << cur.balance << ", open " << cur.open
              << ", version " << cur.version << '\n';

    State r;  // rebuild the state from the log alone
    for (auto& e : log) r = evolve(r, e);
    std::cout << "replayed: balance " << r.balance << ", open "
              << r.open << ", version " << r.version << '\n';

    State snap;  // snapshot after the first 2 events
    for (int i = 0; i < 2; ++i) snap = evolve(snap, log[i]);
    for (std::size_t i = 2; i < log.size(); ++i)
        snap = evolve(snap, log[i]);
    std::cout << "snapshot + tail equals full replay: "
              << (snap.balance == r.balance &&
                  snap.version == r.version)
              << '\n';
}
```

*Output:*

```text
deposit 5000 -> Deposited(5000)
withdraw 1200 -> Withdrawn(1200)
withdraw 9000 -> REJECTED: insufficient funds
deposit -5 -> REJECTED: amount must be positive
close -> REJECTED: balance must be zero to close
withdraw 3800 -> Withdrawn(3800)
close -> Closed
deposit 100 -> REJECTED: account closed
log length 4, balance 0, open 0, version 4
replayed: balance 0, open 0, version 4
snapshot + tail equals full replay: 1
```

**Reading the output.** Eight commands gave four events and four rejections, each with its reason. The log has four entries. Rebuilding from the log gives the same balance, open flag and version as the live state, and the snapshot plus tail agrees as well.

**Complexity and edge cases.** `decide` and `evolve` are $O(1)$; replay is $O(n)$, snapshot-plus-tail is $O(n - k)$. Edge cases: a command that produces several events (they must be appended atomically), a duplicate command (an id check is not modelled here), and evolving with an event that `decide` could never have produced (a corrupt log).

### 5.4 Validation and invariants

**Pseudocode.**

```text
parse_money(text): digits, optional '.' plus exactly 2 digits,
    no sign, no exponent, refuse if it would overflow
deposit(c): c <= 0 -> BadAmount; c > MAX - balance -> Overflow
withdraw(c): c <= 0 -> BadAmount; c > balance -> Insufficient
invariants_hold(): 0 <= balance <= MAX and version >= 0
```

```cpp
#include <cstdint>
#include <iostream>
#include <limits>
#include <optional>
#include <string>

using Cents = std::int64_t;

// Validation at the boundary: text -> cents, or nothing.
std::optional<Cents> parse_money(const std::string& s) {
    if (s.empty()) return std::nullopt;
    Cents whole = 0, frac = 0;
    std::size_t i = 0;
    int digits = 0;
    for (; i < s.size() && s[i] != '.'; ++i, ++digits) {
        if (s[i] < '0' || s[i] > '9') return std::nullopt;
        if (whole >
            (std::numeric_limits<Cents>::max() / 100 - 9) / 10)
            return std::nullopt;  // would overflow
        whole = whole * 10 + (s[i] - '0');
    }
    if (digits == 0) return std::nullopt;
    if (i < s.size()) {  // fractional part: exactly two digits
        ++i;
        if (s.size() - i != 2) return std::nullopt;
        for (; i < s.size(); ++i) {
            if (s[i] < '0' || s[i] > '9') return std::nullopt;
            frac = frac * 10 + (s[i] - '0');
        }
    }
    return whole * 100 + frac;
}

// A class that protects its invariants:
//   I1: balance >= 0      I2: balance <= kMax
//   I3: the version only grows
class Account {
public:
    static constexpr Cents kMax =
        1'000'000'000;  // 10 million units
    enum class Status { Ok, BadAmount, Insufficient, Overflow };

    Status deposit(Cents c) {
        if (c <= 0) return Status::BadAmount;
        if (c > kMax - balance_) return Status::Overflow;
        balance_ += c;
        ++version_;
        return Status::Ok;
    }
    Status withdraw(Cents c) {
        if (c <= 0) return Status::BadAmount;
        if (c > balance_) return Status::Insufficient;
        balance_ -= c;
        ++version_;
        return Status::Ok;
    }
    Cents balance() const { return balance_; }
    int version() const { return version_; }
    bool invariants_hold() const {
        return balance_ >= 0 && balance_ <= kMax && version_ >= 0;
    }

private:
    Cents balance_ = 0;
    int version_ = 0;
};

const char* to_str(Account::Status s) {
    switch (s) {
        case Account::Status::Ok:
            return "Ok";
        case Account::Status::BadAmount:
            return "BadAmount";
        case Account::Status::Insufficient:
            return "Insufficient";
        case Account::Status::Overflow:
            return "Overflow";
    }
    return "?";
}

int main() {
    for (std::string t :
         {"12.34", "0.05", "7", "12.345", "-3.00", "1e3", "",
          ".50", "12.3", "99999999999999999999"}) {
        auto v = parse_money(t);
        std::cout << "parse \"" << t << "\" -> ";
        if (v)
            std::cout << *v << " cents\n";
        else
            std::cout << "invalid\n";
    }

    Account a;
    struct Op {
        const char* what;
        bool dep;
        Cents amt;
    };
    for (Op op : {Op{"deposit 500.00", true, 50000},
                  Op{"withdraw 120.50", false, 12050},
                  Op{"withdraw 400.00", false, 40000},
                  Op{"deposit 0", true, 0},
                  Op{"deposit 9999999.99", true, 999999999},
                  Op{"withdraw 379.50", false, 37950}}) {
        auto st = op.dep ? a.deposit(op.amt) : a.withdraw(op.amt);
        std::cout << op.what << ": " << to_str(st) << ", balance "
                  << a.balance() << ", v" << a.version()
                  << ", invariants " << a.invariants_hold()
                  << '\n';
    }
    // Floating point cannot represent cents exactly:
    double d = 0.1 + 0.2;
    std::cout << "0.1 + 0.2 == 0.3 in double: " << (d == 0.3)
              << "; 10 + 20 == 30 in cents: " << (10 + 20 == 30)
              << '\n';
}
```

*Output:*

```text
parse "12.34" -> 1234 cents
parse "0.05" -> 5 cents
parse "7" -> 700 cents
parse "12.345" -> invalid
parse "-3.00" -> invalid
parse "1e3" -> invalid
parse "" -> invalid
parse ".50" -> invalid
parse "12.3" -> invalid
parse "99999999999999999999" -> invalid
deposit 500.00: Ok, balance 50000, v1, invariants 1
withdraw 120.50: Ok, balance 37950, v2, invariants 1
withdraw 400.00: Insufficient, balance 37950, v2, invariants 1
deposit 0: BadAmount, balance 37950, v2, invariants 1
deposit 9999999.99: Overflow, balance 37950, v2, invariants 1
withdraw 379.50: Ok, balance 0, v3, invariants 1
0.1 + 0.2 == 0.3 in double: 0; 10 + 20 == 30 in cents: 1
```

**Reading the output.** Only well-formed amounts become cents; malformed or overflowing text is refused. The account refuses a non-positive amount, an overdraft and an over-limit deposit without changing its state, and the invariants hold after every operation. The last line shows why money is not stored in `double`.

**Complexity and edge cases.** Parsing is $O(\text{length})$; operations $O(1)$. Edge cases: the maximum balance is exactly reachable, and a deposit that equals the remaining headroom is accepted (the test is `c > kMax - balance_`), inputs with leading zeros, and (not handled here) thousands separators and currency symbols.

### 5.5 Order and account lifecycles

**Pseudocode.**

```text
order.on(event, qty):
    New:        Accept -> Open; Reject -> Rejected; else illegal
    Open/Part:  Cancel -> Cancelled
                Fill(q): legal if 0 < q <= remaining;
                    filled += q; Filled if filled == qty else Part
    terminal states: every event is illegal
account: allowed[from][to] table of booleans
```

```cpp
#include <iostream>
#include <string>
#include <vector>

// ---- Order lifecycle
// -------------------------------------------
enum class OState {
    New,
    Open,
    PartiallyFilled,
    Filled,
    Cancelled,
    Rejected
};
enum class OEvent { Accept, Reject, Fill, Cancel };

const char* name(OState s) {
    static const char* n[] = {"New",    "Open",      "PartFilled",
                              "Filled", "Cancelled", "Rejected"};
    return n[int(s)];
}
const char* name(OEvent e) {
    static const char* n[] = {"Accept", "Reject", "Fill",
                              "Cancel"};
    return n[int(e)];
}
bool terminal(OState s) {
    return s == OState::Filled || s == OState::Cancelled ||
           s == OState::Rejected;
}

struct Order {
    int id;
    int qty;
    int filled = 0;
    OState state = OState::New;

    // Returns false (and changes nothing) if the event is
    // illegal.
    bool on(OEvent e, int fill_qty = 0) {
        switch (state) {
            case OState::New:
                if (e == OEvent::Accept) return go(OState::Open);
                if (e == OEvent::Reject)
                    return go(OState::Rejected);
                return false;
            case OState::Open:
            case OState::PartiallyFilled:
                if (e == OEvent::Cancel)
                    return go(OState::Cancelled);
                if (e == OEvent::Fill) {
                    if (fill_qty <= 0 || fill_qty > qty - filled)
                        return false;
                    filled += fill_qty;
                    return go(filled == qty
                                  ? OState::Filled
                                  : OState::PartiallyFilled);
                }
                return false;
            default:
                return false;  // terminal states accept nothing
        }
    }
    bool invariant() const {
        bool ok = 0 <= filled && filled <= qty;
        if (state == OState::Filled) ok = ok && filled == qty;
        if (state == OState::PartiallyFilled)
            ok = ok && filled > 0 && filled < qty;
        if (state == OState::New || state == OState::Open)
            ok = ok && filled == 0;
        return ok;
    }

private:
    bool go(OState s) {
        state = s;
        return true;
    }
};

// ---- Account lifecycle
// -----------------------------------------
enum class AState { Pending, Active, Frozen, Closed };
const char* name(AState s) {
    static const char* n[] = {"Pending", "Active", "Frozen",
                              "Closed"};
    return n[int(s)];
}
// allowed[from][to]
const bool kAllowed[4][4] = {
    //          Pend   Act    Froz   Clos
    /*Pend*/ {false, true, false, true},
    /*Act */ {false, false, true, true},
    /*Froz*/ {false, true, false, true},
    /*Clos*/ {false, false, false, false},
};

int main() {
    Order o{1, 100};
    struct Step {
        OEvent e;
        int q;
    };
    for (Step st :
         {Step{OEvent::Fill, 10}, Step{OEvent::Accept, 0},
          Step{OEvent::Fill, 30}, Step{OEvent::Fill, 80},
          Step{OEvent::Fill, 70}, Step{OEvent::Cancel, 0}}) {
        OState before = o.state;
        bool ok = o.on(st.e, st.q);
        std::cout << name(before) << " + " << name(st.e);
        if (st.e == OEvent::Fill) std::cout << "(" << st.q << ")";
        std::cout << " -> " << (ok ? name(o.state) : "ILLEGAL")
                  << ", filled " << o.filled << "/" << o.qty
                  << ", invariant " << o.invariant() << '\n';
    }
    Order c{2, 50};
    c.on(OEvent::Accept);
    c.on(OEvent::Fill, 20);
    c.on(OEvent::Cancel);
    std::cout << "order 2: " << name(c.state) << ", filled "
              << c.filled << "/" << c.qty << ", term "
              << terminal(c.state)
              << ", fill after cancel: " << c.on(OEvent::Fill, 5)
              << '\n';

    AState a = AState::Pending;
    for (AState to :
         {AState::Frozen, AState::Active, AState::Frozen,
          AState::Active, AState::Closed, AState::Active}) {
        bool ok = kAllowed[int(a)][int(to)];
        std::cout << "account " << name(a) << " -> " << name(to)
                  << ": " << (ok ? "ok" : "not allowed") << '\n';
        if (ok) a = to;
    }
}
```

*Output:*

```text
New + Fill(10) -> ILLEGAL, filled 0/100, invariant 1
New + Accept -> Open, filled 0/100, invariant 1
Open + Fill(30) -> PartFilled, filled 30/100, invariant 1
PartFilled + Fill(80) -> ILLEGAL, filled 30/100, invariant 1
PartFilled + Fill(70) -> Filled, filled 100/100, invariant 1
Filled + Cancel -> ILLEGAL, filled 100/100, invariant 1
order 2: Cancelled, filled 20/50, term 1, fill after cancel: 0
account Pending -> Frozen: not allowed
account Pending -> Active: ok
account Active -> Frozen: ok
account Frozen -> Active: ok
account Active -> Closed: ok
account Closed -> Active: not allowed
```

**Reading the output.** The first event (`Fill` in `New`) and the oversized fill are refused and leave the order unchanged; the rest follow the lifecycle to `Filled`, after which even `Cancel` is illegal. Order 2 keeps its 20 filled units when cancelled and accepts nothing afterwards. The account machine refuses `Pending` to `Frozen` and anything out of `Closed`.

**Complexity and edge cases.** Each event is $O(1)$. Edge cases: fills of zero or negative quantity (refused by the guard), a fill equal to the remaining quantity (goes straight to `Filled`), and a cancel of a partly filled order (keeps the fills).

### 5.6 Ledger, positions, cash and reconciliation

**Pseudocode.**

```text
post(txn): line amounts must sum to 0, else throw;
    then add each line to its account balance
buy(sym, q, px): check cash; pos.qty += q; pos.cost += q * px
    post: debit sec:sym, credit cash
sell(sym, q, px): cost_out = cost * q / qty (average cost)
    post: debit cash, credit sec:sym, credit realized_pnl
reconcile(book, statement): compare cash and every symbol, both ways
```

```cpp
#include <cstdint>
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
#include <vector>

using Cents = std::int64_t;

struct Line {
    std::string account;
    Cents amount;  // debit positive, credit negative
};
struct Txn {
    std::string memo;
    std::vector<Line> lines;
};

struct Position {
    std::int64_t qty = 0;
    Cents cost = 0;  // total cost basis of the open quantity
};

class Book {
public:
    void deposit(Cents c) {
        post({"deposit", {{"cash", c}, {"equity", -c}}});
    }
    bool buy(const std::string& sym, std::int64_t q, Cents px) {
        Cents total = q * px;
        if (q <= 0 || total > balance("cash")) return false;
        pos_[sym].qty += q;
        pos_[sym].cost += total;
        post({"buy " + sym,
              {{"sec:" + sym, total}, {"cash", -total}}});
        return true;
    }
    bool sell(const std::string& sym, std::int64_t q, Cents px) {
        auto it = pos_.find(sym);
        if (q <= 0 || it == pos_.end() || it->second.qty < q)
            return false;
        Position& p = it->second;
        Cents cost_out = p.cost * q / p.qty;  // average cost
        Cents proceeds = q * px;
        p.qty -= q;
        p.cost -= cost_out;
        post({"sell " + sym,
              {{"cash", proceeds},
               {"sec:" + sym, -cost_out},
               {"realized_pnl", -(proceeds - cost_out)}}});
        return true;
    }
    Cents balance(const std::string& acct) const {
        auto it = bal_.find(acct);
        return it == bal_.end() ? 0 : it->second;
    }
    Cents total() const {  // must always be zero
        Cents t = 0;
        for (auto& [k, v] : bal_) t += v;
        return t;
    }
    const std::map<std::string, Position>& positions() const {
        return pos_;
    }
    std::size_t entries() const { return txns_.size(); }

private:
    void post(const Txn& t) {
        Cents s = 0;
        for (auto& l : t.lines) s += l.amount;
        if (s != 0)
            throw std::runtime_error("unbalanced " + t.memo);
        for (auto& l : t.lines) bal_[l.account] += l.amount;
        txns_.push_back(t);
    }
    std::map<std::string, Cents> bal_;
    std::map<std::string, Position> pos_;
    std::vector<Txn> txns_;
};

struct Statement {
    Cents cash;
    std::map<std::string, std::int64_t> qty;
};

int reconcile(const Book& b, const Statement& ext) {
    int breaks = 0;
    if (b.balance("cash") != ext.cash) {
        std::cout << "  break: cash internal "
                  << b.balance("cash") << " vs external "
                  << ext.cash << '\n';
        ++breaks;
    }
    for (auto& [sym, p] : b.positions()) {
        auto it = ext.qty.find(sym);
        std::int64_t e = it == ext.qty.end() ? 0 : it->second;
        if (p.qty != e) {
            std::cout << "  break: " << sym << " internal "
                      << p.qty << " vs external " << e << '\n';
            ++breaks;
        }
    }
    for (auto& [sym, q] : ext.qty)
        if (!b.positions().count(sym)) {
            std::cout << "  break: " << sym << " only external\n";
            ++breaks;
        }
    return breaks;
}

int main() {
    Book b;
    b.deposit(1000000);
    b.buy("AAPL", 10, 15000);
    b.buy("AAPL", 5, 16000);
    b.sell("AAPL", 6, 17000);
    b.buy("MSFT", 20, 30000);
    std::cout << "rejected buy (no cash): "
              << !b.buy("MSFT", 100, 30000)
              << ", rejected sell (no stock): "
              << !b.sell("GOOG", 1, 100) << '\n';

    std::cout << "cash " << b.balance("cash") << ", realized P&L "
              << -b.balance("realized_pnl") << '\n';
    for (auto& [sym, p] : b.positions())
        std::cout << sym << ": qty " << p.qty << ", cost "
                  << p.cost << '\n';
    std::cout << "entries " << b.entries()
              << ", sum of all accounts " << b.total() << '\n';

    Statement ok{272000, {{"AAPL", 9}, {"MSFT", 20}}};
    std::cout << "reconcile statement 1:\n";
    int n1 = reconcile(b, ok);
    std::cout << "  breaks: " << n1 << '\n';
    Statement bad{272500,
                  {{"AAPL", 9}, {"MSFT", 19}, {"TSLA", 3}}};
    std::cout << "reconcile statement 2:\n";
    int n2 = reconcile(b, bad);
    std::cout << "  breaks: " << n2 << '\n';
}
```

*Output:*

```text
rejected buy (no cash): 1, rejected sell (no stock): 1
cash 272000, realized P&L 10000
AAPL: qty 9, cost 138000
MSFT: qty 20, cost 600000
entries 5, sum of all accounts 0
reconcile statement 1:
  breaks: 0
reconcile statement 2:
  break: cash internal 272000 vs external 272500
  break: MSFT internal 20 vs external 19
  break: TSLA only external
  breaks: 3
```

**Reading the output.** Both impossible trades were refused. The cash, positions, cost and realized P&L agree with the hand calculation of Section 4.4, and the sum over all accounts is zero after five balanced entries. The first external statement reconciles; the second has three breaks of different kinds.

**Complexity and edge cases.** Each trade is $O(\log n)$ for the map lookups; reconciliation is $O(n \log n)$. Edge cases: a sale that removes the whole position (the cost must go to zero exactly), a division that is not exact (this data is exact; a real system needs a rounding rule and must book the remainder), and an unbalanced transaction (throws and changes nothing, because the balance check runs before any posting).

### 5.7 An order book: levels, best prices, spread and depth

**Pseudocode.**

```text
bids: map price -> FIFO queue, highest price first
asks: map price -> FIFO queue, lowest price first
add(order): append to the queue of its price level
best_bid = first bid level; best_ask = first ask level
spread = best_ask - best_bid (only if both sides exist)
depth(n): show the n best levels of each side with total quantity
cancel(id): find the order, remove it, drop the level if empty
```

```cpp
#include <cstdint>
#include <deque>
#include <functional>
#include <iostream>
#include <map>
#include <optional>
#include <string>

using Price = std::int64_t;  // in ticks (cents)
using Qty = std::int64_t;

enum class Side { Buy, Sell };

struct Order {
    int id;
    Side side;
    Price price;
    Qty qty;
    std::uint64_t seq;  // arrival sequence number
};

class Book {
public:
    // Rest a limit order in its price level (no matching here).
    void add(int id, Side s, Price p, Qty q) {
        Order o{id, s, p, q, ++seq_};
        if (s == Side::Buy)
            bids_[p].push_back(o);
        else
            asks_[p].push_back(o);
    }
    std::optional<Price> best_bid() const {
        if (bids_.empty()) return std::nullopt;
        return bids_.begin()->first;
    }
    std::optional<Price> best_ask() const {
        if (asks_.empty()) return std::nullopt;
        return asks_.begin()->first;
    }
    std::optional<Price> spread() const {
        if (!best_bid() || !best_ask()) return std::nullopt;
        return *best_ask() - *best_bid();
    }
    Qty level_qty(Side s, Price p) const {
        Qty t = 0;
        if (s == Side::Buy) {
            auto it = bids_.find(p);
            if (it != bids_.end())
                for (auto& o : it->second) t += o.qty;
        } else {
            auto it = asks_.find(p);
            if (it != asks_.end())
                for (auto& o : it->second) t += o.qty;
        }
        return t;
    }
    template <class M>
    void print_side(const char* label, const M& m, int n) const {
        int shown = 0;
        for (auto& [p, q] : m) {
            if (shown++ == n) break;
            Qty t = 0;
            for (auto& o : q) t += o.qty;
            std::cout << "  " << label << " " << p << "  qty "
                      << t << "  orders " << q.size() << '\n';
        }
    }
    void depth(int n) const {
        // asks printed highest first, so the best ask is nearest
        // the gap
        std::map<Price, std::deque<Order>> top;
        int k = 0;
        for (auto& [p, q] : asks_) {
            if (k++ == n) break;
            top[p] = q;
        }
        for (auto it = top.rbegin(); it != top.rend(); ++it) {
            Qty t = 0;
            for (auto& o : it->second) t += o.qty;
            std::cout << "  ASK " << it->first << "  qty " << t
                      << "  orders " << it->second.size() << '\n';
        }
        std::cout << "  ---- spread "
                  << (spread() ? std::to_string(*spread())
                               : "n/a")
                  << " ----\n";
        print_side("BID", bids_, n);
    }
    bool cancel(int id) {
        return cancel_in(bids_, id) || cancel_in(asks_, id);
    }

private:
    template <class M>
    static bool cancel_in(M& m, int id) {
        for (auto it = m.begin(); it != m.end(); ++it)
            for (auto o = it->second.begin();
                 o != it->second.end(); ++o)
                if (o->id == id) {
                    it->second.erase(o);
                    if (it->second.empty()) m.erase(it);
                    return true;
                }
        return false;
    }
    std::map<Price, std::deque<Order>, std::greater<Price>> bids_;
    std::map<Price, std::deque<Order>> asks_;
    std::uint64_t seq_ = 0;
};

int main() {
    Book b;
    std::cout << "empty book: best bid "
              << (b.best_bid() ? "yes" : "none") << ", best ask "
              << (b.best_ask() ? "yes" : "none") << '\n';
    b.add(1, Side::Buy, 9990, 100);
    b.add(2, Side::Buy, 9995, 50);
    b.add(3, Side::Buy, 9995, 70);
    b.add(4, Side::Buy, 9980, 200);
    b.add(5, Side::Sell, 10005, 80);
    b.add(6, Side::Sell, 10010, 120);
    b.add(7, Side::Sell, 10005, 40);
    b.add(8, Side::Sell, 10020, 300);
    b.depth(3);
    std::cout << "best bid " << *b.best_bid() << ", best ask "
              << *b.best_ask() << ", spread " << *b.spread()
              << ", mid " << (*b.best_bid() + *b.best_ask()) / 2.0
              << '\n';
    std::cout << "qty at bid 9995: "
              << b.level_qty(Side::Buy, 9995)
              << ", at ask 10005: "
              << b.level_qty(Side::Sell, 10005) << '\n';
    std::cout << "cancel 5: " << b.cancel(5)
              << ", cancel 99: " << b.cancel(99) << '\n';
    std::cout << "qty at ask 10005 now: "
              << b.level_qty(Side::Sell, 10005) << '\n';
    b.cancel(7);
    std::cout << "after cancelling 7, best ask " << *b.best_ask()
              << ", spread " << *b.spread() << '\n';
}
```

*Output:*

```text
empty book: best bid none, best ask none
  ASK 10020  qty 300  orders 1
  ASK 10010  qty 120  orders 1
  ASK 10005  qty 120  orders 2
  ---- spread 10 ----
  BID 9995  qty 120  orders 2
  BID 9990  qty 100  orders 1
  BID 9980  qty 200  orders 1
best bid 9995, best ask 10005, spread 10, mid 10000
qty at bid 9995: 120, at ask 10005: 120
cancel 5: 1, cancel 99: 0
qty at ask 10005 now: 40
after cancelling 7, best ask 10010, spread 15
```

**Reading the output.** The printed ladder shows asks above and bids below with the spread between. The best prices, spread 10 and mid-price 10 000 follow. Cancelling order 5 left 40 at 10 005; cancelling order 7 as well removed the level, so the best ask moved to 10 010 and the spread widened to 15.

**Complexity and edge cases.** Best prices $O(1)$; `add` $O(\log L)$; depth of $n$ levels $O(n)$; `cancel` $O(n)$ by scanning (an id index would make it faster). Edge cases: an empty side (spread undefined, shown as `none`), cancelling an unknown id (returns false), and the insertion of a crossing order (this program does not match; Program 8 does).

### 5.8 A matching engine with price-time priority

**Pseudocode.**

```text
submit(order, type):
    while remaining > 0 and the opposite side is not empty:
        level = best opposite level
        if limit and price does not cross: stop
        r = oldest order at that level
        q = min(remaining, r.remaining); trade q at r.price
        reduce both; pop r if zero; erase the level if empty
    if limit and remaining > 0: rest it at its own price
    (market order: the remainder is cancelled)
    return the unfilled quantity
```

```cpp
#include <algorithm>
#include <cstdint>
#include <deque>
#include <functional>
#include <iostream>
#include <map>
#include <string>
#include <vector>

using Price = std::int64_t;
using Qty = std::int64_t;
enum class Side { Buy, Sell };
enum class Type { Limit, Market };

struct Order {
    int id;
    Side side;
    Price price;
    Qty qty;  // remaining quantity
};
struct Trade {
    int buy_id, sell_id;
    Price price;
    Qty qty;
};

class Engine {
public:
    // Returns the quantity left unfilled (resting or cancelled).
    Qty submit(int id, Side s, Type t, Price px, Qty q) {
        Order o{id, s, px, q};
        if (s == Side::Buy)
            match(o, t, asks_, bids_);
        else
            match(o, t, bids_, asks_);
        return o.qty;
    }
    bool cancel(int id) {
        return cancel_in(bids_, id) || cancel_in(asks_, id);
    }
    const std::vector<Trade>& trades() const { return trades_; }
    void print() const {
        for (auto it = asks_.rbegin(); it != asks_.rend(); ++it)
            line("ASK", it->first, it->second);
        std::cout << "  ----\n";
        for (auto& [p, q] : bids_) line("BID", p, q);
    }

private:
    using Level = std::deque<Order>;
    using Bids = std::map<Price, Level, std::greater<Price>>;
    using Asks = std::map<Price, Level>;

    static void line(const char* tag, Price p, const Level& l) {
        Qty t = 0;
        std::string ids;
        for (auto& o : l) {
            t += o.qty;
            ids += " #" + std::to_string(o.id) + "x" +
                   std::to_string(o.qty);
        }
        std::cout << "  " << tag << " " << p << " [" << t << "]"
                  << ids << '\n';
    }
    template <class Opp, class Own>
    void match(Order& o, Type t, Opp& opp, Own& own) {
        while (o.qty > 0 && !opp.empty()) {
            auto lvl = opp.begin();  // best opposite price
            Price px = lvl->first;
            bool crosses = t == Type::Market ||
                           (o.side == Side::Buy ? px <= o.price
                                                : px >= o.price);
            if (!crosses) break;
            Order& r =
                lvl->second.front();  // oldest at this price
            Qty q = std::min(o.qty, r.qty);
            trades_.push_back(o.side == Side::Buy
                                  ? Trade{o.id, r.id, px, q}
                                  : Trade{r.id, o.id, px, q});
            o.qty -= q;
            r.qty -= q;
            if (r.qty == 0) lvl->second.pop_front();
            if (lvl->second.empty()) opp.erase(lvl);
        }
        if (o.qty > 0 && t == Type::Limit)
            own[o.price].push_back(o);
    }
    template <class M>
    static bool cancel_in(M& m, int id) {
        for (auto it = m.begin(); it != m.end(); ++it)
            for (auto o = it->second.begin();
                 o != it->second.end(); ++o)
                if (o->id == id) {
                    it->second.erase(o);
                    if (it->second.empty()) m.erase(it);
                    return true;
                }
        return false;
    }
    Bids bids_;
    Asks asks_;
    std::vector<Trade> trades_;
};

int main() {
    Engine e;
    e.submit(1, Side::Buy, Type::Limit, 9990, 100);
    e.submit(2, Side::Buy, Type::Limit, 9995, 50);
    e.submit(3, Side::Buy, Type::Limit, 9995, 70);
    e.submit(4, Side::Buy, Type::Limit, 9980, 200);
    e.submit(5, Side::Sell, Type::Limit, 10005, 80);
    e.submit(6, Side::Sell, Type::Limit, 10010, 120);
    e.submit(7, Side::Sell, Type::Limit, 10005, 40);
    e.submit(8, Side::Sell, Type::Limit, 10020, 300);
    std::cout << "initial book:\n";
    e.print();

    std::size_t seen = 0;
    auto show = [&](const char* what, Qty left) {
        std::cout << what << " -> unfilled " << left << '\n';
        for (; seen < e.trades().size(); ++seen) {
            auto& t = e.trades()[seen];
            std::cout << "  trade: buy #" << t.buy_id << " sell #"
                      << t.sell_id << " " << t.qty << " @ "
                      << t.price << '\n';
        }
    };
    show("limit buy #9 100 @ 10010",
         e.submit(9, Side::Buy, Type::Limit, 10010, 100));
    show("market buy #10 150",
         e.submit(10, Side::Buy, Type::Market, 0, 150));
    show("limit sell #11 200 @ 9995",
         e.submit(11, Side::Sell, Type::Limit, 9995, 200));
    e.print();
    show("market sell #12 500",
         e.submit(12, Side::Sell, Type::Market, 0, 500));
    std::cout << "cancel #11: " << e.cancel(11)
              << ", cancel #99: " << e.cancel(99) << '\n';
    std::cout << "final book:\n";
    e.print();

    Qty traded = 0;
    Price notional = 0;
    for (auto& t : e.trades()) {
        traded += t.qty;
        notional += t.qty * t.price;
    }
    std::cout << e.trades().size() << " trades, volume " << traded
              << ", notional " << notional << '\n';
}
```

*Output:*

```text
initial book:
  ASK 10020 [300] #8x300
  ASK 10010 [120] #6x120
  ASK 10005 [120] #5x80 #7x40
  ----
  BID 9995 [120] #2x50 #3x70
  BID 9990 [100] #1x100
  BID 9980 [200] #4x200
limit buy #9 100 @ 10010 -> unfilled 0
  trade: buy #9 sell #5 80 @ 10005
  trade: buy #9 sell #7 20 @ 10005
market buy #10 150 -> unfilled 0
  trade: buy #10 sell #7 20 @ 10005
  trade: buy #10 sell #6 120 @ 10010
  trade: buy #10 sell #8 10 @ 10020
limit sell #11 200 @ 9995 -> unfilled 80
  trade: buy #2 sell #11 50 @ 9995
  trade: buy #3 sell #11 70 @ 9995
  ASK 10020 [290] #8x290
  ASK 9995 [80] #11x80
  ----
  BID 9990 [100] #1x100
  BID 9980 [200] #4x200
market sell #12 500 -> unfilled 200
  trade: buy #1 sell #12 100 @ 9990
  trade: buy #4 sell #12 200 @ 9980
cancel #11: 1, cancel #99: 0
final book:
  ASK 10020 [290] #8x290
  ----
9 trades, volume 670, notional 6696400
```

**Reading the output.** Order 9 (buy limit 10 010) trades at the resting price 10 005, first with order 5 (earlier) and then with order 7: price-time priority and price improvement. Market buy 10 walks three levels. Sell 11 fills against bids 2 and 3 in arrival order and rests 80 as the best ask; market sell 12 exhausts the bids and 200 units go unfilled. Cancel 11 succeeds, cancel 99 fails. The totals match Section 4.7: 9 trades, volume 670, notional 6 696 400.

**Complexity and edge cases.** $O(k + \log L)$ per order for $k$ fills; cancel $O(n)$. Edge cases: a market order on an empty book (nothing trades, everything unfilled), a limit order that exactly exhausts a level (the level is erased), a zero-quantity order (the loop does not run and nothing rests, but a real gateway rejects it), and the fact that `Engine::match` modifies the incoming `Order` copy, never the caller's data.


### 5.9 Tests for a state engine: transition table, units, properties and shrinking

This program contains its own `Engine` (the matching engine of Program 8 with two switches for the tests) and a minimal test harness (`check` counts checks and prints failures).

**Pseudocode.**

```text
transition test: for every state s and event e:
    count the cells where next(s, e) is legal      (expect 6 of 24)
unit tests: arrange a book, act, assert trades
property test: for seed in 1..500:
    inputs = generate(seed, 60)
    run engine, after each order check:
        book uncrossed; trade at resting price;
        no order overfilled
    at the end: total bought == total sold
planted bug: trade at the aggressor's limit; find a failing seed
shrink: while some single deletion still fails, delete it
```

```cpp
#include <algorithm>
#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <optional>
#include <vector>

using Price = std::int64_t;
using Qty = std::int64_t;
enum class Side { Buy, Sell };
enum class Type { Limit, Market };

struct Order {
    int id;
    Side side;
    Price price;
    Qty qty;  // remaining quantity
};
struct Trade {
    int buy_id, sell_id;
    Price price;
    Qty qty;
};

class Engine {
public:
    bool fifo = true;  // false: newest order first (a bug)
    bool aggressor_px =
        false;  // true: trade at aggressor limit (bug)

    Qty submit(int id, Side s, Type t, Price px, Qty q) {
        Order o{id, s, px, q};
        if (s == Side::Buy)
            match(o, t, asks_, bids_);
        else
            match(o, t, bids_, asks_);
        return o.qty;
    }
    std::optional<Price> best_bid() const {
        if (bids_.empty()) return std::nullopt;
        return bids_.begin()->first;
    }
    std::optional<Price> best_ask() const {
        if (asks_.empty()) return std::nullopt;
        return asks_.begin()->first;
    }
    const std::vector<Trade>& trades() const { return trades_; }

private:
    using Level = std::deque<Order>;
    using Bids = std::map<Price, Level, std::greater<Price>>;
    using Asks = std::map<Price, Level>;

    template <class Opp, class Own>
    void match(Order& o, Type t, Opp& opp, Own& own) {
        while (o.qty > 0 && !opp.empty()) {
            auto lvl = opp.begin();
            Price px = lvl->first;
            bool crosses = t == Type::Market ||
                           (o.side == Side::Buy ? px <= o.price
                                                : px >= o.price);
            if (!crosses) break;
            Order& r =
                fifo ? lvl->second.front() : lvl->second.back();
            Qty q = std::min(o.qty, r.qty);
            Price tp =
                (aggressor_px && t == Type::Limit) ? o.price : px;
            trades_.push_back(o.side == Side::Buy
                                  ? Trade{o.id, r.id, tp, q}
                                  : Trade{r.id, o.id, tp, q});
            o.qty -= q;
            r.qty -= q;
            if (r.qty == 0) {
                if (fifo)
                    lvl->second.pop_front();
                else
                    lvl->second.pop_back();
            }
            if (lvl->second.empty()) opp.erase(lvl);
        }
        if (o.qty > 0 && t == Type::Limit)
            own[o.price].push_back(o);
    }
    Bids bids_;
    Asks asks_;
    std::vector<Trade> trades_;
};

#include <cstdint>
#include <iostream>
#include <map>
#include <string>
#include <vector>

// ---- a minimal test harness
// -------------------------------------
int g_checks = 0, g_failed = 0;
void check(bool ok, const std::string& what) {
    ++g_checks;
    if (!ok) {
        ++g_failed;
        std::cout << "  FAILED: " << what << '\n';
    }
}

// ---- 1. state-transition test of the order machine
// --------------
enum class S { New, Open, Part, Filled, Cancelled, Rejected };
enum class E { Accept, Reject, Fill, Cancel };
// Returns the next state, or -1 when the event is illegal.
int next(S s, E e, int rem, int q) {
    switch (s) {
        case S::New:
            if (e == E::Accept) return int(S::Open);
            if (e == E::Reject) return int(S::Rejected);
            return -1;
        case S::Open:
        case S::Part:
            if (e == E::Cancel) return int(S::Cancelled);
            if (e == E::Fill && q > 0 && q <= rem)
                return int(q == rem ? S::Filled : S::Part);
            return -1;
        default:
            return -1;
    }
}

// ---- 2. property test of the engine with a seeded generator
// -----
struct Input {
    int id;
    Side side;
    Type type;
    Price px;
    Qty qty;
};
std::vector<Input> generate(std::uint32_t seed, int n) {
    // a simple LCG: the same sequence on every platform
    std::uint64_t x = seed;
    auto rnd = [&](int m) {
        x = x * 6364136223846793005ull + 1442695040888963407ull;
        return int((x >> 33) % m);
    };
    std::vector<Input> v;
    for (int i = 1; i <= n; ++i) {
        Side s = rnd(2) ? Side::Buy : Side::Sell;
        Type t = rnd(5) == 0 ? Type::Market : Type::Limit;
        v.push_back({i, s, t, 95 + rnd(11), 1 + rnd(20)});
    }
    return v;
}

// Returns an empty string if every property holds, else the name
// of the first violated property.
std::string run_and_check(const std::vector<Input>& in,
                          bool buggy) {
    Engine e;
    e.aggressor_px = buggy;
    std::map<int, Input> by_id;
    std::map<int, Qty> filled;
    std::size_t seen = 0;
    for (const auto& o : in) {
        by_id[o.id] = o;
        e.submit(o.id, o.side, o.type, o.px, o.qty);
        if (e.best_bid() && e.best_ask() &&
            *e.best_bid() >= *e.best_ask())
            return "book crossed";
        for (; seen < e.trades().size(); ++seen) {
            const Trade& t = e.trades()[seen];
            filled[t.buy_id] += t.qty;
            filled[t.sell_id] += t.qty;
            int rest =
                std::min(t.buy_id, t.sell_id);  // older order
            if (t.price != by_id[rest].px)
                return "trade not at resting price";
        }
        for (auto& [id, f] : filled)
            if (f > by_id[id].qty) return "overfilled order";
    }
    Qty b = 0, s = 0;
    for (auto& [id, f] : filled)
        (by_id[id].side == Side::Buy ? b : s) += f;
    if (b != s) return "bought != sold";
    return "";
}

// Remove inputs one at a time while the failure persists.
std::vector<Input> shrink(std::vector<Input> in, bool buggy) {
    bool changed = true;
    while (changed) {
        changed = false;
        for (std::size_t i = 0; i < in.size(); ++i) {
            auto t = in;
            t.erase(t.begin() + i);
            if (!run_and_check(t, buggy).empty()) {
                in = t;
                changed = true;
                break;
            }
        }
    }
    return in;
}

int main() {
    // 1. Exhaustive state-transition table: 6 states x 4 events.
    int legal = 0;
    for (int s = 0; s < 6; ++s)
        for (int e = 0; e < 4; ++e)
            if (next(S(s), E(e), 10, 4) >= 0) ++legal;
    std::cout << "transition cells: 24, legal: " << legal << '\n';
    check(legal == 6, "six legal (state, event) pairs");
    // edge cases of Fill
    check(next(S::Open, E::Fill, 10, 10) == int(S::Filled),
          "exact fill");
    check(next(S::Open, E::Fill, 10, 11) < 0, "overfill refused");
    check(next(S::Open, E::Fill, 10, 0) < 0, "zero fill refused");
    check(next(S::Filled, E::Cancel, 0, 0) < 0,
          "cancel after fill");

    // 2. Unit tests of the engine
    Engine u;
    u.submit(1, Side::Sell, Type::Limit, 101, 10);
    Qty left = u.submit(2, Side::Buy, Type::Limit, 100, 5);
    check(left == 5 && u.trades().empty(), "no cross, no trade");
    left = u.submit(3, Side::Buy, Type::Market, 0, 4);
    check(left == 0 && u.trades().size() == 1,
          "market buy fills");
    check(u.trades()[0].price == 101, "at resting price");
    left = u.submit(4, Side::Sell, Type::Market, 0, 50);
    check(left == 45, "market sell: only 5 bought");
    std::cout << "unit checks so far: " << g_checks << ", failed "
              << g_failed << '\n';

    // 3. Property tests: 500 random sequences of 60 orders each
    int failures = 0;
    for (std::uint32_t seed = 1; seed <= 500; ++seed)
        if (!run_and_check(generate(seed, 60), false).empty())
            ++failures;
    std::cout << "correct engine: 500 sequences, failures: "
              << failures << '\n';

    // 4. The same properties catch a planted bug, and shrink it.
    int first = 0;
    std::string why;
    for (std::uint32_t seed = 1; seed <= 500 && !first; ++seed) {
        why = run_and_check(generate(seed, 60), true);
        if (!why.empty()) first = int(seed);
    }
    std::cout << "buggy engine: first failing seed " << first
              << " (" << why << ")\n";
    auto small = shrink(generate(first, 60), true);
    std::cout << "shrunk from 60 orders to " << small.size()
              << ":\n";
    for (auto& o : small)
        std::cout << "  #" << o.id
                  << (o.side == Side::Buy ? " buy " : " sell ")
                  << (o.type == Type::Market ? "market" : "limit")
                  << " px " << o.px << " qty " << o.qty << '\n';
    std::cout << "total checks " << g_checks << ", failed "
              << g_failed << '\n';
}
```

*Output:*

```text
transition cells: 24, legal: 6
unit checks so far: 9, failed 0
correct engine: 500 sequences, failures: 0
buggy engine: first failing seed 1 (trade not at resting price)
shrunk from 60 orders to 2:
  #56 sell limit px 95 qty 9
  #59 buy limit px 102 qty 9
total checks 9, failed 0
```

**Reading the output.** The table test visits all 24 cells and finds exactly 6 legal. The nine checks of the unit and edge-case tests all pass. The correct engine passes 500 random sequences (30 000 orders) with no failure. The engine with the planted bug (`aggressor_px`) fails on seed 1 with the message "trade not at resting price", and the shrinker reduces the 60 orders to two: a sell of 9 at 95 and a buy of 9 at 102, the minimal situation in which a trade price can differ from the resting price.

**Complexity and edge cases.** A property run is $O(n \log L)$ per sequence plus the checks, which cost $O(\text{trades})$ per order in this simple version; shrinking is $O(n^3 \log L)$ (Section 4.11). Edge cases: the generator uses a fixed LCG so that seeds mean the same on every machine; the correctness of the property matters (the resting order is the one with the smaller id, true because ids are assigned in arrival order); a market order never rests, so it never serves as the reference price.

### 5.10 Deterministic replay, golden hash and snapshot plus tail

**Pseudocode.**

```text
journal = one text line per input: id side type price qty
live    : apply inputs to engine A
replay  : parse the journal text, apply to engine B
assert hash(A.trades) == hash(B.trades)
golden  : assert hash(A.trades) == stored constant
change  : flip the priority rule, expect a different hash
for each cut k: snap = copy of engine after k inputs
    apply inputs k.. to snap; assert hash == full run
```

```cpp
#include <algorithm>
#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <optional>
#include <vector>

using Price = std::int64_t;
using Qty = std::int64_t;
enum class Side { Buy, Sell };
enum class Type { Limit, Market };

struct Order {
    int id;
    Side side;
    Price price;
    Qty qty;  // remaining quantity
};
struct Trade {
    int buy_id, sell_id;
    Price price;
    Qty qty;
};

class Engine {
public:
    bool fifo = true;  // false: newest order first (a bug)
    bool aggressor_px =
        false;  // true: trade at aggressor limit (bug)

    Qty submit(int id, Side s, Type t, Price px, Qty q) {
        Order o{id, s, px, q};
        if (s == Side::Buy)
            match(o, t, asks_, bids_);
        else
            match(o, t, bids_, asks_);
        return o.qty;
    }
    std::optional<Price> best_bid() const {
        if (bids_.empty()) return std::nullopt;
        return bids_.begin()->first;
    }
    std::optional<Price> best_ask() const {
        if (asks_.empty()) return std::nullopt;
        return asks_.begin()->first;
    }
    const std::vector<Trade>& trades() const { return trades_; }

private:
    using Level = std::deque<Order>;
    using Bids = std::map<Price, Level, std::greater<Price>>;
    using Asks = std::map<Price, Level>;

    template <class Opp, class Own>
    void match(Order& o, Type t, Opp& opp, Own& own) {
        while (o.qty > 0 && !opp.empty()) {
            auto lvl = opp.begin();
            Price px = lvl->first;
            bool crosses = t == Type::Market ||
                           (o.side == Side::Buy ? px <= o.price
                                                : px >= o.price);
            if (!crosses) break;
            Order& r =
                fifo ? lvl->second.front() : lvl->second.back();
            Qty q = std::min(o.qty, r.qty);
            Price tp =
                (aggressor_px && t == Type::Limit) ? o.price : px;
            trades_.push_back(o.side == Side::Buy
                                  ? Trade{o.id, r.id, tp, q}
                                  : Trade{r.id, o.id, tp, q});
            o.qty -= q;
            r.qty -= q;
            if (r.qty == 0) {
                if (fifo)
                    lvl->second.pop_front();
                else
                    lvl->second.pop_back();
            }
            if (lvl->second.empty()) opp.erase(lvl);
        }
        if (o.qty > 0 && t == Type::Limit)
            own[o.price].push_back(o);
    }
    Bids bids_;
    Asks asks_;
    std::vector<Trade> trades_;
};

#include <cstdio>
#include <iostream>
#include <sstream>
#include <string>

struct Input {
    int id;
    Side side;
    Type type;
    Price px;
    Qty qty;
};
std::vector<Input> generate(std::uint32_t seed, int n) {
    std::uint64_t x = seed;
    auto rnd = [&](int m) {
        x = x * 6364136223846793005ull + 1442695040888963407ull;
        return int((x >> 33) % m);
    };
    std::vector<Input> v;
    for (int i = 1; i <= n; ++i) {
        Side s = rnd(2) ? Side::Buy : Side::Sell;
        Type t = rnd(5) == 0 ? Type::Market : Type::Limit;
        v.push_back({i, s, t, 95 + rnd(11), 1 + rnd(20)});
    }
    return v;
}
std::uint64_t fnv(const Engine& e) {
    std::uint64_t h = 1469598103934665603ull;
    auto mix = [&](std::uint64_t v) {
        for (int i = 0; i < 8; ++i) {
            h ^= (v >> (8 * i)) & 0xff;
            h *= 1099511628211ull;
        }
    };
    for (const Trade& t : e.trades()) {
        mix(t.buy_id);
        mix(t.sell_id);
        mix(t.price);
        mix(t.qty);
    }
    return h;
}
// ---- journal: the only input that is ever recorded
// ---------------
std::string to_journal(const std::vector<Input>& in) {
    std::ostringstream o;
    for (const auto& i : in)
        o << i.id << ' ' << int(i.side) << ' ' << int(i.type)
          << ' ' << i.px << ' ' << i.qty << '\n';
    return o.str();
}
std::vector<Input> from_journal(const std::string& s) {
    std::istringstream is(s);
    std::vector<Input> v;
    int id, sd, ty;
    Price px;
    Qty q;
    while (is >> id >> sd >> ty >> px >> q)
        v.push_back({id, Side(sd), Type(ty), px, q});
    return v;
}
void apply(Engine& e, const Input& o) {
    e.submit(o.id, o.side, o.type, o.px, o.qty);
}
std::string hex(std::uint64_t h) {
    char b[24];
    std::snprintf(b, sizeof b, "%016llx", (unsigned long long)h);
    return b;
}

int main() {
    auto in = generate(7, 2000);
    std::string journal = to_journal(in);
    std::cout << "journal: " << in.size() << " lines, "
              << journal.size() << " bytes\n";

    // 1. live run vs replay from the journal text
    Engine live;
    for (const auto& o : in) apply(live, o);
    Engine replay;
    for (const auto& o : from_journal(journal)) apply(replay, o);
    std::cout << "live   " << hex(fnv(live)) << " trades "
              << live.trades().size() << '\n';
    std::cout << "replay " << hex(fnv(replay)) << " trades "
              << replay.trades().size() << '\n';

    // 2. golden-value regression test
    const std::uint64_t golden = 0x08df415447a472b1ull;
    std::cout << "golden match: "
              << (fnv(live) == golden ? "yes" : "NO") << '\n';

    // 3. a behavioural change is detected by the same test
    Engine changed;
    changed.fifo = false;  // newest-first: a time-priority bug
    for (const auto& o : in) apply(changed, o);
    std::cout << "changed " << hex(fnv(changed))
              << (fnv(changed) == golden ? " (missed!)"
                                         : " (detected)")
              << '\n';

    // 4. snapshot + tail equals full replay, for every cut point
    int bad = 0, cuts = 0;
    for (std::size_t k = 0; k <= in.size(); k += 100) {
        Engine snap;
        for (std::size_t i = 0; i < k; ++i) apply(snap, in[i]);
        Engine copy = snap;  // the snapshot
        for (std::size_t i = k; i < in.size(); ++i)
            apply(copy, in[i]);
        ++cuts;
        if (fnv(copy) != fnv(live)) ++bad;
    }
    std::cout << "snapshot+tail: " << cuts << " cut points, "
              << bad << " mismatches\n";

    // 5. a different seed gives a different history
    Engine other;
    for (const auto& o : generate(8, 2000)) apply(other, o);
    std::cout << "seed 8 " << hex(fnv(other)) << '\n';
}
```

*Output:*

```text
journal: 2000 lines, 29143 bytes
live   08df415447a472b1 trades 1783
replay 08df415447a472b1 trades 1783
golden match: yes
changed fc4d4ed6ff1fb386 (detected)
snapshot+tail: 21 cut points, 0 mismatches
seed 8 dea7731031fd65b0
```

**Reading the output.** The journal has 2000 lines (29 143 bytes). The live run and the replay print the same hash and trade count. The golden test reports a match. With the time-priority rule reversed (newest first) the hash is different and the change is "detected". All 21 snapshot-plus-tail runs agree with the full run. Seed 8 produces a different history and hash.

**Complexity and edge cases.** Replay is $O(n \log L)$; each snapshot copy is $O(\text{book size})$. Edge cases: the journal must contain *all* inputs that matter (here the whole order record); parsing must be exact (the fields are integers, so no rounding); the hash covers the trade stream in order, so two engines that produce the same trades in a different order are different; the golden constant is valid only for this generator, seed and rule set.

### 5.11 Benchmarking an engine

**Pseudocode.**

```text
orders = generate(42, 100000)
repeat 6 times (run 0 is the warm-up):
    engine = new Engine
    t0 = now; apply all orders; t1 = now
    record t1 - t0 (stderr), keep the checksum
    all checksums must be equal
median of runs 1..5 -> orders per second, ns per order
stdout: orders, trades, checksum      (deterministic)
stderr: timings                       (varies per run)
```

```cpp
#include <algorithm>
#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <optional>
#include <vector>

using Price = std::int64_t;
using Qty = std::int64_t;
enum class Side { Buy, Sell };
enum class Type { Limit, Market };

struct Order {
    int id;
    Side side;
    Price price;
    Qty qty;  // remaining quantity
};
struct Trade {
    int buy_id, sell_id;
    Price price;
    Qty qty;
};

class Engine {
public:
    bool fifo = true;  // false: newest order first (a bug)
    bool aggressor_px =
        false;  // true: trade at aggressor limit (bug)

    Qty submit(int id, Side s, Type t, Price px, Qty q) {
        Order o{id, s, px, q};
        if (s == Side::Buy)
            match(o, t, asks_, bids_);
        else
            match(o, t, bids_, asks_);
        return o.qty;
    }
    std::optional<Price> best_bid() const {
        if (bids_.empty()) return std::nullopt;
        return bids_.begin()->first;
    }
    std::optional<Price> best_ask() const {
        if (asks_.empty()) return std::nullopt;
        return asks_.begin()->first;
    }
    const std::vector<Trade>& trades() const { return trades_; }

private:
    using Level = std::deque<Order>;
    using Bids = std::map<Price, Level, std::greater<Price>>;
    using Asks = std::map<Price, Level>;

    template <class Opp, class Own>
    void match(Order& o, Type t, Opp& opp, Own& own) {
        while (o.qty > 0 && !opp.empty()) {
            auto lvl = opp.begin();
            Price px = lvl->first;
            bool crosses = t == Type::Market ||
                           (o.side == Side::Buy ? px <= o.price
                                                : px >= o.price);
            if (!crosses) break;
            Order& r =
                fifo ? lvl->second.front() : lvl->second.back();
            Qty q = std::min(o.qty, r.qty);
            Price tp =
                (aggressor_px && t == Type::Limit) ? o.price : px;
            trades_.push_back(o.side == Side::Buy
                                  ? Trade{o.id, r.id, tp, q}
                                  : Trade{r.id, o.id, tp, q});
            o.qty -= q;
            r.qty -= q;
            if (r.qty == 0) {
                if (fifo)
                    lvl->second.pop_front();
                else
                    lvl->second.pop_back();
            }
            if (lvl->second.empty()) opp.erase(lvl);
        }
        if (o.qty > 0 && t == Type::Limit)
            own[o.price].push_back(o);
    }
    Bids bids_;
    Asks asks_;
    std::vector<Trade> trades_;
};

#include <algorithm>
#include <chrono>
#include <iostream>

struct Input {
    int id;
    Side side;
    Type type;
    Price px;
    Qty qty;
};
std::vector<Input> generate(std::uint32_t seed, int n) {
    std::uint64_t x = seed;
    auto rnd = [&](int m) {
        x = x * 6364136223846793005ull + 1442695040888963407ull;
        return int((x >> 33) % m);
    };
    std::vector<Input> v;
    for (int i = 1; i <= n; ++i) {
        Side s = rnd(2) ? Side::Buy : Side::Sell;
        Type t = rnd(5) == 0 ? Type::Market : Type::Limit;
        v.push_back({i, s, t, 95 + rnd(11), 1 + rnd(20)});
    }
    return v;
}
std::uint64_t fnv(const Engine& e) {
    std::uint64_t h = 1469598103934665603ull;
    auto mix = [&](std::uint64_t v) {
        for (int i = 0; i < 8; ++i) {
            h ^= (v >> (8 * i)) & 0xff;
            h *= 1099511628211ull;
        }
    };
    for (const Trade& t : e.trades()) {
        mix(t.buy_id);
        mix(t.sell_id);
        mix(t.price);
        mix(t.qty);
    }
    return h;
}
int main() {
    const int N = 100000, REPS = 5;
    auto in = generate(42, N);
    std::vector<double> secs;
    std::uint64_t check = 0;
    std::size_t trades = 0;
    for (int r = 0; r < REPS + 1; ++r) {  // run 0 is the warm-up
        Engine e;
        auto t0 = std::chrono::steady_clock::now();
        for (const auto& o : in)
            e.submit(o.id, o.side, o.type, o.px, o.qty);
        auto t1 = std::chrono::steady_clock::now();
        double s = std::chrono::duration<double>(t1 - t0).count();
        if (r > 0) secs.push_back(s);
        std::cerr << "run " << r << ": " << s * 1e3 << " ms\n";
        std::uint64_t c = fnv(e);
        if (r > 0 && c != check)
            std::cout << "NONDETERMINISTIC\n";
        check = c;
        trades = e.trades().size();
    }
    std::sort(secs.begin(), secs.end());
    double med = secs[secs.size() / 2];
    std::cerr << "median " << med * 1e3 << " ms, "
              << N / med / 1e6 << " M orders/s, " << 1e9 * med / N
              << " ns/order\n";
    std::cout << "orders " << N << ", trades " << trades << '\n';
    std::cout << "checksum " << std::hex << check << '\n';
    std::cout << "identical across " << REPS + 1 << " runs\n";
}
```

*Output:*

```text
orders 100000, trades 91494
checksum edabb4ac7d5ba190
identical across 6 runs
```

**Reading the output.** The standard output is the same on every run and on every optimisation level: 100 000 orders, 91 494 trades, and the checksum `edabb4ac7d5ba190`, identical in all six runs. The timings are on the standard-error stream and are measurements, not part of the program's result. On the sandbox machine the five timed runs were between 27.7 and 28.3 ms without optimisation (median 28.0 ms, about 3.6 million orders per second, 280 ns per order) and the median with `-O2` was 5.6 ms (about 17.9 million orders per second, 56 ns per order).

**Complexity and edge cases.** $O(N \log L)$ for $N$ orders. Edge cases: a very short benchmark is dominated by timer resolution and noise (measure a batch); the compiler could delete work whose result is never used (here the trade log and its hash are used); the workload is unrealistically busy (most orders trade), so the absolute numbers say little about a real venue; a 100 000-order run fits in the caches, so memory effects of large books (topic 10) are not visible.
## 6. Worked Examples and Problem Solving

### Worked Example 1: Tracing an order through its lifecycle

**Problem.** Apply a sequence of events to an order and determine its state after each one.

**Given.** Order with quantity 60, initial state `New`, `filled = 0`. Events: `Accept`, `Fill(25)`, `Fill(40)`, `Fill(35)`, `Cancel`.

**Required.** State and filled quantity after each event, and which events are illegal.

**Concept.** Transition table and guards of Section 2.7: `Fill(q)` is legal in a live state only if $0 < q \le \text{qty} - \text{filled}$.

**Approach.** Process the events in order and check the guard each time.

**Solution.**

| Event | State before | Guard | Result |
|---|---|---|---|
| `Accept` | New | legal | Open, filled 0 |
| `Fill(25)` | Open | $25 \le 60$ | PartiallyFilled, filled 25 |
| `Fill(40)` | PartiallyFilled | $40 \le 60 - 25 = 35$? no | illegal, unchanged (25) |
| `Fill(35)` | PartiallyFilled | $35 \le 35$ | Filled, filled 60 |
| `Cancel` | Filled | terminal state | illegal, unchanged |

**Answer.** Final state `Filled`, filled 60/60; two illegal events (the oversized fill and the cancel after completion).

**Interpretation.** The illegal events changed nothing, so the invariant $0 \le \text{filled} \le \text{qty}$ held throughout; the order is now final and accepts no further event.

### Worked Example 2: Commands, events, replay and snapshot

**Problem.** Run commands through `decide` and `evolve`, then rebuild the state from the log.

**Given.** Empty account (balance 0, open, version 0). Commands: `Deposit 800`, `Withdraw 300`, `Withdraw 600`, `Deposit 50`.

**Required.** The events logged, the final state, and the state computed from a snapshot after two events.

**Concept.** `decide(state, command)` returns events or a rejection; `evolve(state, event)` applies facts (Section 2.5).

**Approach.** Decide each command against the *current* state.

**Solution.** `Deposit 800`: valid, event `Deposited 800`, balance 800, version 1. `Withdraw 300`: $300 \le 800$, event `Withdrawn 300`, balance 500, version 2. `Withdraw 600`: $600 > 500$, rejected (insufficient funds), no event, state unchanged. `Deposit 50`: event `Deposited 50`, balance 550, version 3. Log: `[Deposited 800, Withdrawn 300, Deposited 50]`. Replay from empty: $0 + 800 - 300 + 50 = 550$, version 3. Snapshot after two events: balance 500, version 2; tail `[Deposited 50]` gives balance 550, version 3.

**Answer.** Three events; final balance 550, version 3; the snapshot route gives the same result.

**Interpretation.** The rejected command left no trace in the log; the log alone reproduces the state, and the snapshot saves replaying the first two events.

### Worked Example 3: Posting a buy and a sell to the ledger

**Problem.** Post two trades in a double-entry ledger and compute realized profit.

**Given.** Deposit of 100 000 cents; buy 8 units of XYZ at 2500; sell 3 units at 2900; average-cost accounting.

**Required.** Ledger lines, cash, position and realized P&L, and the ledger total.

**Concept.** Section 4.4: $\text{cost}_{\text{out}} = C q/Q$; each transaction's lines sum to zero.

**Approach.** Post the deposit and the buy, then compute the cost removed by the sell.

**Solution.** Deposit: `cash` $+100\,000$, `equity` $-100\,000$. Buy: total $8 \cdot 2500 = 20\,000$: `sec:XYZ` $+20\,000$, `cash` $-20\,000$; cash 80 000, position 8 units with cost 20 000. Sell 3 at 2900: proceeds $3 \cdot 2900 = 8700$; cost removed $20\,000 \cdot 3/8 = 7500$; realized $8700 - 7500 = 1200$. Lines: `cash` $+8700$, `sec:XYZ` $-7500$, `realized_pnl` $-1200$; sum $0$. Balances: cash $88\,700$, `sec:XYZ` $12\,500$, `equity` $-100\,000$, `realized_pnl` $-1200$. Total: $88\,700 + 12\,500 - 100\,000 - 1200 = 0$.

**Answer.** Cash 88 700; position 5 units at cost 12 500; realized profit 1200; ledger total 0.

**Interpretation.** The remaining 5 units keep the original average cost of 2500 each; the profit is credited to its own account, so nothing is created or lost.

### Worked Example 4: Matching an order by hand (price-time priority)

**Problem.** Match two incoming orders against a small book and find the average price.

**Given.** Asks: #1 sell 30 at 101 (arrived first), #2 sell 20 at 101, #3 sell 40 at 102. Bids: #4 buy 50 at 99. Incoming: limit buy #5, 70 units at 102; then market sell #6, 80 units.

**Required.** The trades, the VWAP of #5's fills, the price improvement, and the final book.

**Concept.** Section 2.13: trade quantity $\min(\text{incoming}, \text{resting})$ at the resting price; oldest order first within a level.

**Approach.** Walk the ask side for #5, then the bid side for #6.

**Solution.** Order #5 (limit 102, crosses since best ask $101 \le 102$): level 101, oldest is #1: trade 30 at 101 (remaining 40); next #2: trade 20 at 101 (remaining 20); level 101 is empty and removed. Next level 102, order #3: $\min(20, 40) = 20$ at 102; #5 is filled; #3 keeps 20. VWAP $= (30 \cdot 101 + 20 \cdot 101 + 20 \cdot 102)/70 = (3030 + 2020 + 2040)/70 = 7090/70 \approx 101.29$. Price improvement against the limit 102: $50 \cdot (102 - 101) + 20 \cdot 0 = 50$. Order #6 (market sell 80): best bid is #4 (50 at 99): trade 50 at 99; the bid side is empty, 30 units remain unfilled and are cancelled (a market order does not rest).

**Answer.** Trades: 30@101, 20@101, 20@102, 50@99. VWAP of #5: about 101.29; improvement 50. Final book: asks: #3 with 20 at 102; bids: empty; 30 units of #6 cancelled.

**Interpretation.** The aggressor paid 101.29 on average although it was willing to pay 102; the market order found too little liquidity to complete, and the remaining book is one-sided, so the spread is undefined.

### Worked Example 5: Spread, depth and the cost of a market order

**Problem.** Compute the top-of-book measures and the average price paid by market orders.

**Given.** Bids: 100 (qty 40), 99 (qty 60), 98 (qty 100). Asks: 102 (qty 30), 103 (qty 50), 105 (qty 200).

**Required.** Best bid and ask, spread, mid-price, relative spread, and the average price of a market buy of 100 and a market sell of 150.

**Concept.** Section 2.14: spread $= a_1 - b_1$; walk the levels for slippage.

**Approach.** Read the top of book, then accumulate levels.

**Solution.** Best bid 100, best ask 102, spread 2, mid 101, relative spread $2/101 \approx 1.98$ percent. Market buy 100: 30 at 102 ($3060$), 50 at 103 ($5150$), 20 at 105 ($2100$): total $10\,310$, average $103.10$; slippage against the best ask: $103.10 - 102 = 1.10$ per unit, 110 in total. Market sell 150: 40 at 100 ($4000$), 60 at 99 ($5940$), 50 at 98 ($4900$): total $14\,840$, average $98.93$; against the best bid 100 the shortfall is $1.07$ per unit.

**Answer.** Spread 2, mid 101; buy 100 costs an average of 103.10; selling 150 yields an average of 98.93.

**Interpretation.** Larger orders consume deeper levels and pay a worse average price; the immediate round trip of 1 unit at the top of book costs the spread of 2.


### Worked Example 6: Designing the transition-table test of a small machine

**Problem.** A batch job has states `Idle`, `Running`, `Done` and events `Start`, `Tick`, `Stop`. `Start` moves `Idle` to `Running`; `Tick` keeps `Running` in `Running`; `Stop` moves `Running` to `Done`; every other pair is illegal and must leave the state unchanged. List the complete table test.

**Given.** $|S| = 3$, $|I| = 3$.

**Required.** The number of cells, the legal and illegal cells, and the test for each.

**Concept.** Section 2.17: one test per cell, $N_{\text{cells}} = |S| \cdot |I|$.

**Approach.** Write the $3 \times 3$ table, mark legal cells, and for each illegal cell assert "rejected, state unchanged".

**Solution.**

| State $\backslash$ event | `Start` | `Tick` | `Stop` |
|---|---|---|---|
| `Idle` | Running | illegal | illegal |
| `Running` | illegal | Running | Done |
| `Done` | illegal | illegal | illegal |

There are $3 \times 3 = 9$ cells. Legal: (`Idle`, `Start`), (`Running`, `Tick`), (`Running`, `Stop`), so 3. Illegal: $9 - 3 = 6$. The `Done` row is entirely illegal, which confirms that `Done` is absorbing (terminal). Add two invariant checks run after every test: the state is one of the three values, and the tick counter (if the machine keeps one) never decreases.

**Answer.** 9 cell tests (3 legal, 6 illegal); the whole row of `Done` must be rejected.

**Interpretation.** A reviewer can see at once whether any cell is missing, and the illegal cells, which hand-written examples usually skip, are two thirds of the table.

### Worked Example 7: Random testing, confidence and shrinking

**Problem.** A defect in a matching engine is triggered by about one random sequence in fifty. How many independent random sequences give at least 99 percent probability of finding it, and how would a shrinker reduce a failing case?

**Given.** $p = 1/50 = 0.02$, $c = 0.99$. A failing sequence of 6 orders: buy 5 @ 100 (#1), sell 3 @ 100 (#2), buy 2 @ 101 (#3), sell 9 @ 99 (#4), cancel #1, buy 1 @ 100 (#5) on an engine whose defect is "a sell that crosses two levels trades at its own limit".

**Required.** The number of sequences, and the minimal failing input.

**Concept.** Sections 4.10 and 4.11.

**Approach.** Apply $n \ge \ln(1-c)/\ln(1-p)$; then delete orders one at a time while the failure persists.

**Solution.** $n \ge \ln 0.01 / \ln 0.98 = 4.605 / 0.02020 = 227.9$, so 228 sequences. For the shrinking, a sell that crosses two levels needs two resting bid levels and a sell whose limit is below both: orders #1 (bid 100) and #3 (bid 101) and #4 (sell 9 @ 99). Deleting #2 keeps the failure (it only reduced #1), deleting #5 keeps it (it comes after), deleting the cancel keeps it (the defect is in #4's trades). Deleting #1, #3 or #4 removes the failure: without two levels there is no two-level cross. The one-minimal input is therefore {#1 buy 5 @ 100, #3 buy 2 @ 101, #4 sell 9 @ 99}, three orders instead of six.

**Answer.** 228 sequences; minimal failing input of three orders.

**Interpretation.** The shrunk case names the cause (a two-level cross) without reading the original six-order trace, and it becomes a permanent unit test. If the detection probability is only 0.01, 459 sequences are required, so a generator that produces crossing orders more often is worth more than a larger seed count.

### Worked Example 8: Replay hash and benchmark arithmetic

**Problem.** A regression test stores the golden hash of a journal. After a refactoring the hash differs. Separately, a benchmark gives five times for a batch of 40 000 orders: 9.8, 9.4, 12.1, 9.6, 9.5 ms. Decide what the hash result means and report the performance.

**Given.** Golden hash $g \ne h$ (new run). $N = 40\,000$. Times as listed (warm-up already excluded).

**Required.** The conclusion from the hash, and the median, throughput and latency.

**Concept.** Sections 4.12 and 2.19 to 2.20.

**Approach.** A mismatch proves a difference in output; sort the times and take the middle.

**Solution.** Equal outputs always give equal hashes, so $h \ne g$ proves that the new build produced a different output stream: the refactoring changed behaviour (or the test's serialisation changed). The next step is to diff the full outputs, find the first differing trade, and decide whether it is a bug (fix it) or an intended change (review it and update the golden value deliberately). Sorted times: 9.4, 9.5, 9.6, 9.8, 12.1 ms; the median is 9.6 ms. The mean would be $(9.8 + 9.4 + 12.1 + 9.6 + 9.5)/5 = 10.08$ ms, pulled up by the 12.1 ms outlier. Throughput $= 40\,000 / 0.0096 = 4.17 \times 10^6$ orders per second; mean latency $= 9.6\,\text{ms} / 40\,000 = 240$ ns per order.

**Answer.** The behaviour changed (a real difference in output); the performance is 9.6 ms per batch, 4.17 million orders per second, 240 ns per order.

**Interpretation.** Correctness is decided first, by the hash; a speed-up is worthless if the output changed. The median (9.6 ms) represents the typical run better than the mean (10.08 ms), which is distorted by one disturbed run.

---

## 7. Comparative Analysis

### 7.1 Mutable state, immutable state and event sourcing

| Aspect | Mutable in place | Immutable values | Event sourcing |
|---|---|---|---|
| Stored as truth | current state | current (and old) values | event log |
| History | lost | kept if versions are kept | complete |
| Replay and audit | impossible | partial | exact |
| Concurrency | needs locks | safe to share | log is append-only |
| Cost | lowest | copying | replay or snapshots |
| Typical use | inner loops, single owner | public interfaces, models | ledgers, order engines |

### 7.2 Command, event and message-like concepts

| Concept | Meaning | Tense | Can fail | Example |
|---|---|---|---|---|
| Command | request to act | imperative | yes | `CancelOrder 11` |
| Event | fact that happened | past | no | `OrderCancelled 11` |
| Query | request for information | question | no state change | `GetBestBid` |
| Rejection | reply to an invalid command | past (of the request) | n/a | `CancelRejected: unknown id` |

### 7.3 Order types

| Aspect | Limit order | Market order |
|---|---|---|
| Price | bounded by the limit | unbounded |
| Guarantee | price (worst case) | execution (if liquidity) |
| Unfilled remainder | rests | cancelled |
| Adds liquidity | yes (if resting) | no |
| Risk | may not execute | slippage, or partial execution |
| Effect on the book | can create a level | can remove levels |

### 7.4 Matching priority rules

| Rule | Decides by | Strength | Weakness |
|---|---|---|---|
| Price-time (FIFO) | better price, then earlier arrival | simple, auditable, rewards early quotes | competition on speed |
| Pro-rata *(supplementary)* | better price, then share of size | encourages large displayed size | inflates order size |
| Price-size *(supplementary)* | better price, then larger size | rewards liquidity providers | complexity |

### 7.5 Double-entry ledger versus a single balance

| Aspect | Single balance per account | Double-entry ledger |
|---|---|---|
| Error detection | none by construction | total must be zero |
| Audit trail | only current values | every movement recorded |
| Reconciliation | difficult | entries can be matched one by one |
| Effort | minimal | each transaction posts several lines |


### 7.6 Testing techniques for a state engine

| Technique | Input chosen by | Checks | Finds | Misses | Cost |
|---|---|---|---|---|---|
| Unit and edge-case test | the author | one expected result | logic errors in known cases | cases nobody thought of | low |
| State-transition (table) test | the table | each cell: next state or rejection | wrong or missing transitions, illegal moves accepted | data-dependent errors | low, fixed by $|S| \cdot |I|$ |
| Invariant check | any test | a property after each step | corruption, partial updates | nothing by itself: needs inputs | very low |
| Property-based test | a seeded generator | properties on many sequences | unexpected combinations | bugs the generator cannot reach; wrong properties | medium |
| Replay and golden test | a recorded journal | output hash equals stored hash | unintended behaviour changes | defects already in the golden output | low per run, review cost on change |
| Differential test | any inputs | two implementations agree | differences between versions or against a model | errors shared by both | needs a second implementation |
| Benchmark | a fixed workload | time per batch (and checksum) | performance regressions | functional errors (except via checksum) | machine time, noise |

**Key distinctions.** Example tests say "for these inputs the result is this"; property tests say "for all inputs of this kind this relation holds". A golden test does not say that the output is *right*, only that it is *unchanged*; its value comes from the review that accepted the golden output. An invariant is not a test by itself, it is an oracle that every test can use. Unit tests prove the presence of correct behaviour in examples; only exhaustive tests (the transition table) and proofs show the absence of whole classes of error.

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: an exchange matching engine

A venue's core is a single-threaded matching engine per instrument. Orders from many gateways reach a **sequencer** that stamps a unique sequence number and writes the message to a journal before the engine sees it. The engine applies each message to the books with price-time priority and emits acknowledgements, fills and market-data updates. Because the engine is a deterministic function of the journal, a hot standby consuming the same journal stays in exact agreement and can take over after a failure; regulators can ask for a replay of any day. The design choices of this topic (integer prices, ordered containers, sequence numbers instead of clock times, no hidden inputs) are exactly what makes that replay possible. Speed comes from keeping the book compact and cache-friendly (topic 10), not from concurrency inside one book.

### 8.2 Case study: a broker's order management and end-of-day reconciliation

A broker's order management system tracks each client order through the lifecycle machine (received, validated, sent to the venue, partially filled, filled, cancelled, rejected) and updates the client's position and cash with every execution report. A pre-trade risk check rejects orders that would break limits (size, price collar, insufficient cash or stock). At the end of the day the broker's internal positions and cash are reconciled with the statements of the exchange, clearing house and custodian; every break is classified (timing, missing trade, duplicate, wrong price) and assigned for investigation. Event sourcing makes the investigation straightforward: the events of the disputed order are replayed and the fill that differs is found.

### 8.3 Case study: a deterministic backtesting simulator

A trading firm tests a strategy on recorded market data before risking money. The simulator replays the recorded events in order into a model of the order book; the strategy's orders are injected at the simulated time and matched with the same price-time rules as the real venue. Results are trustworthy only if the simulation is deterministic and faithful: the same data and strategy must give the same profit each run (no wall-clock time, no random identifiers, no unordered iteration), and the matching rules must be those of the venue (queue position, partial fills, price improvement). A small difference, such as filling a resting order that in reality would not have been reached, can turn a losing strategy into an apparently profitable one.

### 8.4 Case study: the ledger of a digital wallet

A wallet service holds customer balances and moves money between users and the company's accounts. Every movement is a balanced transaction in a double-entry ledger (debit one account, credit another), stored append-only; balances are projections and can be recomputed. Commands carry a unique idempotency key, so a retried request (after a network timeout) is recognised and does not move the money twice. Daily, the sum of customer balances is compared with the bank's statement for the pooled account; any difference is a break to explain. Invariants (no customer balance below zero, ledger total zero) are checked after each batch, and a violated invariant stops processing rather than letting the error spread.


### 8.5 Case study: release testing of a matching engine

Before each release an exchange runs its new engine against recorded production days. The journal of a past day is replayed through the old and the new build and the output streams are compared (a differential and golden test); any difference must be explained by an approved change. Randomised sessions, generated from seeds and checked against invariants (uncrossed book, conservation, ledger total zero), run continuously in the build pipeline; a failing seed is reported, shrunk, and added to the permanent suite. A benchmark on a fixed workload runs nightly; its checksum proves that the same work was done and its median is compared with the previous release, so that a slowdown is found within a day. All of this works only because the core is deterministic: the same journal must always give the same output, otherwise every difference would be a possible flake.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Using `double` for money, prices or quantities. Most decimal fractions cannot be represented in binary, so `0.1 + 0.2 == 0.3` is false, errors accumulate, and balances drift away from the ledger. Store integers in the smallest unit (cents, ticks), convert only at the boundary, test for overflow before adding (`c > max - balance`), and define a rounding rule for every division.

> **Watch Out:** Letting hidden inputs into the transition function: the wall clock, random numbers, generated identifiers, global counters, or the iteration order of an `unordered_map`. Each makes a replay differ from the original run. Take time, ids and seeds from the input event or the state, use ordered containers where order matters, and test determinism by replaying a log twice and comparing a hash of the state (Program 10). The same rule covers tests: a golden hash must not include timestamps or padding bytes, must never be regenerated automatically when it fails, and a benchmark must print its timings to a separate stream from the checksum that is compared.

> **Watch Out:** Confusing commands with events. A command may be rejected; an event is a fact and is never rejected or edited. Do not append rejected commands to the event log as if they had happened, do not "fix" history by modifying old events (append a compensating event), and do not forget idempotency: a duplicated command must not be applied twice.

> **Watch Out:** Treating an illegal transition as harmless. Silently ignoring a fill for a cancelled order, or allowing a terminal state to change, corrupts positions. Make terminal states absorbing, reject illegal events explicitly with a reason, and test *every* cell of the transition table, including the many illegal ones (18 of 24 in the order machine).

> **Watch Out:** Breaking an invariant by updating in the wrong order or only partly. Changing the position without the cash, or posting one side of a ledger entry, leaves the system inconsistent if an error occurs in between. Validate first, then apply all parts of the update together (atomically), and assert the invariants (ledger total zero, $0 \le \text{filled} \le \text{qty}$, uncrossed book) after each operation in tests, in every random test as well as every hand-written one (a random test with no printed seed cannot be reproduced, and one with no properties tests nothing).

> **Watch Out:** Getting the order-book rules subtly wrong: trading at the aggressor's limit instead of the *resting* order's price; sorting bids ascending; letting a market order rest after the liquidity runs out; forgetting to remove an empty price level (so `begin()` shows a price with no quantity); giving a partly filled resting order a new queue position; or letting a cancel change the quantity already filled. Each produces a wrong price, a crossed book or a wrong position.

> **Watch Out:** Reconciling in only one direction, or treating a break as an error in the record without investigating. Items present only in the external statement (TSLA in Program 6) are breaks as well; a cash difference may be a fee or a timing effect, a quantity difference a missed or duplicated event. Compare both ways, classify each break, and never "plug" a difference to make the numbers agree.

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Definition and concept).** Define a deterministic finite-state machine. What is the difference between a Moore and a Mealy machine, and what is "state explosion"?

**Solution.** A deterministic FSM is a tuple $(S, I, s_0, \delta)$: a finite set of states $S$, an input alphabet $I$, an initial state $s_0$, and a transition function $\delta : S \times I \to S$ that gives exactly one next state for every (state, input) pair. In a **Moore** machine the output depends on the current state only (a traffic light shows the colour of its state); in a **Mealy** machine the output depends on the state *and* the current input (a parser emits a token when an input character completes it), which often needs fewer states. **State explosion** is the growth of the number of states when independent components are combined: two machines with $m$ and $n$ states composed in parallel have $m \cdot n$ combined states, and every added flag doubles the count. It is contained by keeping machines small and separate, by hierarchical state charts, and by storing data (such as the filled quantity) in variables instead of encoding each value as a state.

**Question 2 (Purity).** Classify as pure or impure and justify: (a) `int sq(int x) { return x * x; }`; (b) `int roll() { return rand() % 6; }`; (c) `std::vector<int> sorted(std::vector<int> v)` that sorts its by-value parameter and returns it; (d) a function that adds a fee and prints a line to `std::cout`; (e) a function that reads a `const` global table initialised once at start-up. Then explain what must change in a function `fee(amount)` that multiplies by a rate read from a configuration file every call, to make replay deterministic.

**Solution.** (a) Pure: result depends only on the argument, no side effect. (b) Impure: reads and changes the hidden state of the random generator; two calls with the same (empty) argument differ. (c) Pure: the sorting modifies only the local copy; the caller's vector is unchanged and the result depends only on the argument. (d) Impure: printing is an externally visible side effect, even if the returned value is deterministic. (e) Effectively pure: the table never changes, so the result is a function of the arguments; it is impure if anything can modify the table. The configuration-reading `fee` is impure because a changed file changes the result for the same amount. Fix: read the rate *once*, record it as part of the state or as an event (`RateChanged 150`), and pass it as an argument: `fee(amount, rate)`. A replay then sees the same rate at the same point in the log.

**Question 3 (Commands, events, idempotency).** (a) Classify as command or event: `PlaceOrder`, `OrderAccepted`, `CancelOrder`, `OrderRejected`, `FillReported`. (b) A consumer has applied messages up to sequence number 7 and receives 6, 7, 8, 8, 9. Which are applied?

**Solution.** (a) Commands (imperative, may be refused): `PlaceOrder`, `CancelOrder`. Events (past tense, facts): `OrderAccepted`, `OrderRejected` (a recorded fact about the order, produced by the engine's decision), `FillReported`. (b) The rule is: apply a message only if its number is exactly the last applied number plus one. 6 and 7 are duplicates of already applied messages and are ignored; 8 is applied (last applied becomes 8); the second 8 is ignored; 9 is applied. Applied: 8 and 9. (If a number greater than last plus one arrived, a gap would be detected and the consumer would request the missing messages.) This makes redelivery harmless: the processing is idempotent.

**Question 4 (Invariants in an order book).** State four invariants of a single-instrument limit order book and say which operation could violate each if implemented carelessly.

**Solution.** (1) *Uncrossed*: best bid $<$ best ask; violated by inserting a crossing limit order without matching it first. (2) *No empty level*: every price level has at least one order; violated by a cancel or fill that removes the last order but leaves the level in the map, so that `begin()` reports a price with no quantity. (3) *Positive remaining quantity*: every resting order has remaining quantity $> 0$; violated by a fill that is not capped at the remaining quantity, or by leaving a fully filled order in the queue. (4) *Conservation*: the sum of the quantities bought equals the sum sold over all trades, and each order's filled quantity equals the sum of its trades; violated if only one side of a trade is updated. Tests check all four after every operation.

**Question 5 (Matching with price-time priority).** Asks: 101: #a 30 (arrived first), #b 50; 102: #c 40. Incoming limit buy of 100 at 102. Find the trades and the average price. How do they change if #b had arrived before #a?

**Solution.** The best ask is 101, which is at most the limit 102, so the order crosses. Level 101, oldest first: #a: $\min(100, 30) = 30$ at 101 (incoming 70 left); #b: $\min(70, 50) = 50$ at 101 (incoming 20 left); level 101 is empty. Level 102 is still within the limit: #c: $\min(20, 40) = 20$ at 102; the incoming order is filled, #c keeps 20. Trades: 30@101 (#a), 50@101 (#b), 20@102 (#c). Average price $(3030 + 5050 + 2040)/100 = 10\,120/100 = 101.20$. If #b had arrived first, the first trade would be 50 with #b and the second 30 with #a, both at 101: the set of trades at the *level* is the same (80 units at 101), only the counterparties' order changes, so the average price is the same 101.20 for this order, but a *smaller* incoming order (say 40) would be executed against #b instead of #a, and the queue position determines which resting trader gets the fill.

**Question 6 (Reconciliation).** Internal records: cash 5000, A 10, B 5. External statement: cash 5000, A 10, B 6, C 2. Find the breaks and give possible causes.

**Solution.** Compare every key in both directions. Cash: 5000 vs 5000, match. A: 10 vs 10, match. B: internal 5 vs external 6, a quantity break of 1. C: present externally (2) and absent internally, a break ("only external"). Two breaks. Possible causes: for B, a fill reported by the counterparty but lost or not yet processed in our system, or a duplicate on their side; for C, a trade we never recorded (missed message), an unsettled trade in transit, or a position booked to the wrong account. Each is investigated by replaying the events for those instruments, and resolved by a correcting entry (never by editing history).


**Question 7 (Property-based testing).** (a) State four properties that every run of a matching engine must satisfy, in a form that can be checked automatically. (b) Why does a property test print its seed, and what does shrinking do? (c) A property test passes on 1000 sequences. Does this prove that the engine is correct?

**Solution.** (a) After every order the best bid is below the best ask (uncrossed book); every trade is at the price of the resting (older) order and within the limit of the incoming order; no order's filled quantity exceeds its size and no resting order has non-positive remaining quantity; at the end the total quantity bought equals the total quantity sold (each trade has one buyer and one seller). (b) The seed determines the whole generated sequence, so printing it lets anyone re-run the failing case exactly; without it a failure that appeared once cannot be reproduced. Shrinking searches for a smaller input that still fails (for example by deleting orders one at a time), giving a minimal example that points at the cause and can be kept as a permanent unit test. (c) No. It shows only that no failure was found on those sequences. A defect that is triggered with probability $p$ per sequence is missed with probability $(1-p)^{1000}$; for $p = 0.001$ this is about 0.37. The result also depends on the generator (if it never creates market orders, market orders are untested) and on the properties being right and complete.

**Question 8 (Replay, regression and benchmarking).** (a) Explain why a deterministic engine can be tested by hashing its output, and what a hash mismatch does and does not tell you. (b) A benchmark prints `12.3 ms` on standard output and the test compares stdout with a stored file. What is wrong, and how is it fixed? (c) Why is the first benchmark run discarded and the median reported?

**Solution.** (a) For a deterministic engine the output stream is a function of the journal, so a stored hash of the expected output must match on every correct run. A mismatch proves that the output changed (equal outputs always give equal hashes); it does not say where or whether the change is a bug, so the outputs must be compared to find the first difference and the change judged (fix, or review and update the golden value). A match is, for a 64-bit hash, overwhelming but not absolute evidence of equality (collision probability about $2^{-64}$). (b) Timings differ on every run, so the comparison fails randomly and the test is useless. Print the deterministic results (counts, checksum) on stdout and the timings on stderr or in a separate file, and compare only the former. (c) The first run pays one-time costs (cold caches, page faults, allocator and branch-predictor warm-up) that are not typical of steady operation. The median of several runs is not moved by one run disturbed by other processes, whereas the mean is.

---

## 11. Independent Practice Questions

1. Design a state machine for the lifecycle of a card payment with the states Created, Authorized, Captured, Refunded, Voided and Failed. Give the transition table (which events are legal in which state), identify the terminal states, state the monetary invariants (for example that the captured amount may not exceed the authorized amount, and the refunded amount may not exceed the captured amount), and count the legal and illegal (state, event) pairs for your event set.

2. An online cart accepts the commands AddItem, RemoveItem and Checkout. Define the events, write the signatures of `decide` and `evolve`, list the rejection rules (for example, removing an item that is not in the cart, checking out an empty cart), and show the event log and the final state for a sequence of five commands of your choice including one rejection. If a cart history has $10^6$ events and a snapshot is taken every 100 events, how many events are replayed in the worst case to recover, and how does that compare with replaying the whole log?

3. A trading account starts with cash 500 000 (in cents). It buys 40 units of ABC at 1250, buys 20 units at 1400, then sells 35 units at 1500, using average-cost accounting. Compute the position (quantity and total cost), the cash, and the realized profit, and write the double-entry lines of each transaction. The broker's statement shows cash 447 000 (a quantity of 25 ABC) and a position of 3 units of DEF that you do not hold. List the reconciliation breaks.

4. The book has bids 50: #1 20 (first), #2 30; 49: #3 40; and asks 52: #4 25, #5 15; 53: #6 60. Process, in order: (a) limit sell #7 of 70 at 49; (b) market buy #8 of 100; (c) cancel of #3. Give every trade, the unfilled quantities, the book after each step, and the spread before and after step (a). Then say how the trades of the first level would be allocated if the venue used pro-rata allocation instead of price-time priority.

5. Specify two further time-in-force instructions for the matching engine: immediate-or-cancel (IOC: execute what is possible at once and cancel the rest) and fill-or-kill (FOK: execute the whole quantity at once or not at all). Describe the behaviour, the order states produced, and why FOK needs to examine the book before trading while IOC does not. Trace both on this book: asks 100: 30, 101: 40, for an incoming buy of 50 with limit 101.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Meaning |
|---|---|
| FSM | states, inputs, initial state, transition function $\delta : S \times I \to S$ |
| Pure function | same arguments give same result, no side effects, no hidden inputs |
| Immutable state | changes create new values; old versions remain |
| Command / Event | request that may be refused / fact that happened |
| Event sourcing | log of events is the truth; state is a fold of the log |
| Invariant | condition that holds at every observable moment |
| Ledger | record of balanced (zero-sum) transactions |
| Reconciliation | comparison of internal and external records; differences are breaks |
| Bid / Ask | order to buy / order to sell |
| Level | all resting orders at one price |
| Spread / mid | best ask $-$ best bid / their average |
| Depth | quantity per level or cumulative up to a price |
| Deterministic engine | output and state are a function of the initial state and the input sequence only |
| State-transition test | one test per (state, event) cell of the table |
| Property-based test | a property checked on many generated inputs from a seed; failures are shrunk |
| Golden test | stored expected output (or its hash) compared with each run |
| Replay | re-applying the recorded input journal to reproduce behaviour |
| Throughput / latency | orders per second / time per order |

### 12.2 Formulas and rules

| Item | Formula or rule |
|---|---|
| Run of an FSM | $s_k = \delta(s_{k-1}, i_k)$ |
| State from a log | $s_n = \text{fold}(\text{evolve}, s_0, [e_1..e_n])$ |
| Snapshot recovery | fold over the tail from $s_k$ |
| Overflow-safe add | $a + b$ safe iff $b \le M - a$ |
| Ledger invariant | $\sum_a \text{balance}(a) = 0$ |
| Average cost sold | $\text{cost}_{\text{out}} = C q / Q$; realized $= q p - \text{cost}_{\text{out}}$ |
| Crossing | buy crosses if $p \ge a_1$; sell crosses if $p \le b_1$ |
| Trade | quantity $\min(\text{incoming}, \text{resting})$ at the resting price |
| Priority | better price first; same price, earlier sequence number |
| Spread, mid | $a_1 - b_1$; $(a_1 + b_1)/2$ |
| VWAP | $\sum q_k p_k / \sum q_k$ |
| Matching cost | $O(k + \log L)$ per order with $k$ fills |
| Test cells | $N_{\text{cells}} = |S| \cdot |I|$; order machine $6 \times 4 = 24$, 6 legal |
| Random testing | $P(\text{found}) = 1 - (1-p)^n$; $n \ge \ln(1-c)/\ln(1-p)$ |
| Shrinking | $O(n^2)$ runs, result is one-minimal |
| Hash collision | about $2^{-b}$ for a well-mixed $b$-bit hash |
| Throughput, latency | $N/T$, $T/N$; report the median of repeated runs |

### 12.3 Procedures

- Design a machine: list states, mark terminal ones, list events, fill the table, add guards and actions, state invariants, test every cell.
- Process a command: validate, decide against the state, append events, evolve, emit results; a rejection changes nothing.
- Match an order: while quantity remains and the best opposite level is acceptable, trade with the oldest order at that level at its price; rest a limit remainder, cancel a market remainder.
- Reconcile: compare keys in both directions, classify each break, correct by new entries.
- Test an engine: table test of every cell, unit and edge cases, invariants after every step, seeded random sequences with properties, shrink failures, replay journals against golden hashes, benchmark last (warm-up, repeat, median, checksum).
- Make an engine deterministic: one sequenced input stream, single thread, integers, ordered containers, ids from counters, no clock or randomness inside.

### 12.4 Order lifecycle at a glance

| From | Event | To |
|---|---|---|
| New | Accept / Reject | Open / Rejected |
| Open | Fill (part) / Fill (all) / Cancel | PartiallyFilled / Filled / Cancelled |
| PartiallyFilled | Fill (part) / Fill (rest) / Cancel | PartiallyFilled / Filled / Cancelled |
| Filled, Cancelled, Rejected | any | illegal |

### 12.5 Traps

- Floating point for money; unchecked overflow; unspecified rounding.
- Hidden inputs (clock, random, unordered iteration) ruin replay.
- Rejected commands are not events; never edit the log.
- Terminal states must be absorbing; test the illegal cells.
- Trade at the resting price; market orders never rest; remove empty levels.
- Reconcile both ways; do not plug differences.
- Print the seed of every random test; never regenerate a golden value automatically.
- Keep timings out of compared output; benchmark optimised builds, repeat, use the median.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic ties together classes and invariants (topic 2), `std::variant` and `std::optional` (topics 4 and 6), the containers (topic 7) and the data structures of topic 9 (ordered maps and queues as the order book), and it uses the layout arguments of topic 10 for the performance of a real engine. It leads toward concurrency (single-writer cores, lock-free queues), distributed systems (replicated logs and consensus), databases (write-ahead logging, transactions) and software testing (property-based and replay testing). Topic 5 introduced the test frameworks (GoogleTest, Catch2) in which the tests of this note would live; topic 10 gave the benchmarking discipline applied in Section 2.20, and topic 28 on profiling and benchmarking extends it with profilers and latency histograms. In finance it is the foundation for execution systems, risk, clearing and settlement, and market simulation.

**Established references.** Harel, "Statecharts: A Visual Formalism for Complex Systems" (1987); Fowler, "Event Sourcing" and "Patterns of Enterprise Application Architecture"; Vernon, *Implementing Domain-Driven Design*; Harris, *Trading and Exchanges: Market Microstructure for Practitioners*; Gould et al., "Limit order books" (2013 survey); Kleppmann, *Designing Data-Intensive Applications* (logs, replication, idempotence); Claessen and Hughes, "QuickCheck: A Lightweight Tool for Random Testing of Haskell Programs" (2000); Zeller and Hildebrandt, "Simplifying and Isolating Failure-Inducing Input" (2002, delta debugging); Fleming and Wallace, "How not to lie with statistics: the correct way to summarize benchmark results" (1986); Meyer, *Object-Oriented Software Construction* (invariants and contracts); the documentation of `std::variant` and `std::optional` in the C++ standard. *(Established knowledge.)*

**Optional advanced material *(supplementary)*.** Persistent data structures; CQRS; exactly-once delivery and outbox patterns; call auctions, stop and iceberg orders, time-in-force rules; market-data protocols (FIX, ITCH); lock-free order-book implementations; clearing, settlement and netting; property-based testing; formal verification of state machines (TLA+).

*Disclaimer: the models in this note are simplified for teaching; nothing here is trading or financial advice.*
