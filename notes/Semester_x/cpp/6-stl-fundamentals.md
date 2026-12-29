# STL Fundamentals

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** The Standard Template Library is a set of Lego bricks with agreed-upon studs. *Containers* hold things, *algorithms* do things to sequences of things, and *iterators* are the studs that let any algorithm snap onto any container. Because the studs are standardised, one `sort` works on a vector, an array or your own container, and one `vector` works with every algorithm, so a handful of components multiply into hundreds of combinations. *Templates* are how the compiler generates the right brick for each element type, and *function objects* are how you hand a small piece of behaviour (how to compare, what to keep) to a brick.

**Scope.** This is topic 6 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the eight bullets of "STL Fundamentals": STL architecture; containers, iterators and algorithms; function objects and predicates; generic programming; function and class templates; template specialization; variadic templates (introduction); and iterator categories and invalidation. It builds on topics 1 to 4 (functions, classes, lambdas, templates basics, move semantics, concepts) and topic 5 (compiling and sanitising programs). The individual containers are the subject of topic 7 and the algorithm catalogue of topic 8, so here they appear only as examples. All programs were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, libstdc++, x86-64 Linux) and run; library-specific numbers (such as the capacity growth of `std::vector`) are labelled as such. A feature newer than C++20 is marked *(supplementary)*.

---

## 1. Introduction and Overview

**What the topic is about.** The architecture of the C++ standard library's generic core (containers, iterators, algorithms, function objects and their adaptors); how function objects and lambdas parameterise algorithms; the language mechanism behind it, templates (function and class templates, specialization, variadic templates); and the iterator category hierarchy together with the rules for when an iterator stops being valid.

**Why it matters.** Nearly every C++ program uses the STL, and nearly every performance and correctness bug in such programs traces back to a misunderstanding of one of its contracts: an algorithm called on the wrong iterator type, a comparator that is not a valid ordering, an iterator used after the container changed. Interviews and exams test exactly these contracts.

**Problem addressed.** Before the STL, each data structure came with its own hand-written search, sort and copy. The STL solves the *combinatorial explosion*: $N$ algorithms and $M$ containers would need $N \cdot M$ implementations, but through the iterator abstraction they need only $N + M$.

**Relevance within the roadmap.** Topic 7 (containers) and topic 8 (algorithms and iterators) fill in the library; topic 9 (complexity) uses the guarantees introduced here; topics on concurrency and performance use the same containers and function objects; the capstone is written in this style.

**Prerequisites.** Topic 1 (functions, lambdas, `auto`), topic 2 (classes, operator overloading), topic 3 (pointers, since iterators generalise pointers), topic 4 (move semantics, structured bindings, concepts) and topic 5 (building and running programs).

**Overview of the components.**

```mermaid
flowchart TD
    A["STL Fundamentals"] --> B["Architecture"]
    A --> C["Language machinery"]
    A --> D["Contracts"]
    B --> B1["containers, iterators, algorithms<br/>function objects, adaptors"]
    C --> C1["generic programming<br/>function and class templates<br/>specialization, variadic templates"]
    D --> D1["function objects and predicates<br/>iterator categories<br/>iterator invalidation"]
```

*Figure 1. Topic hierarchy. The eight bullets fall into three groups: how the library is organised, which language features make it possible, and which contracts a user must honour.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 STL architecture

**Definition.** The **STL** (Standard Template Library) is the part of the C++ standard library built on a *generic* design: it consists of **containers** (class templates that own a collection of elements), **iterators** (objects that generalise pointers and designate positions in a sequence), **algorithms** (function templates that operate on iterator ranges) and **function objects** (callable objects that customise algorithms), plus **adaptors** (such as `std::stack`, which wraps another container, and `std::back_inserter`) and **allocators** (objects that supply memory).

**Intuition.** Think of a factory with a conveyor belt. The belt carries a *sequence of items* (a range), the machines (algorithms) work on whatever is on the belt through a fixed interface (the iterator), and the machines can be adjusted with a *tool* (function object). The machine never needs to know whether the items sit in a vector, a list or a file.

**Purpose and significance.** The separation of *what is stored* from *what is computed* lets library authors write each algorithm once, lets users add new containers or algorithms without changing the others, and gives every operation a documented cost, which makes performance predictable.

**Detailed explanation.** An algorithm takes a **half-open range** $[\mathrm{first}, \mathrm{last})$ of two iterators: it visits $\mathrm{first}$, $\mathrm{first}+1$, up to but excluding $\mathrm{last}$, so an empty range is $\mathrm{first} == \mathrm{last}$ and `end()` is a valid sentinel that is never dereferenced. Algorithms never insert or erase: they cannot, because they see only iterators, not the container. That is why `std::remove_if` only *moves* the kept elements to the front and returns the new logical end, and the container's own `erase` removes the leftover tail (the erase-remove idiom, Section 5.1). The standard attaches a **complexity guarantee** to each operation (for example `std::sort` makes $O(n \log n)$ comparisons, `std::find` $O(n)$ and `std::lower_bound` $O(\log n)$ comparisons), and a **requirement** on the element and iterator types (for example, copyable and comparable with a strict weak ordering). Containers have **value semantics**: copying a container copies its elements, and a container owns the elements it stores.

**Types and classifications.**

| Component | Role | Examples | Header |
|---|---|---|---|
| Containers | own and organise elements | `vector`, `list`, `map`, `unordered_map` | `<vector>`, `<list>`, `<map>`, ... |
| Iterators | designate positions, connect the others | `begin()`, `end()`, `back_inserter` | `<iterator>` |
| Algorithms | operate on ranges | `sort`, `find_if`, `accumulate`, `transform` | `<algorithm>`, `<numeric>` |
| Function objects | customise behaviour | `std::less<>`, lambdas, functors | `<functional>` |
| Adaptors | change an interface | `stack`, `queue`, `reverse_iterator` | `<stack>`, `<iterator>` |
| Allocators | supply memory | `std::allocator<T>` | `<memory>` |

**Formulation.** Without a common abstraction, $N$ algorithms and $M$ containers require $N \cdot M$ implementations; with iterators they require
$$N + M$$
implementations, one per algorithm and one iterator type per container. *Legend:* $N$ number of algorithms; $M$ number of container types. *Meaning:* every algorithm works with every container that offers the iterator category it needs. *Reasoning:* the algorithm is written against the iterator interface only, and the container supplies a model of that interface. *Assumptions:* the container's iterator category meets the algorithm's requirement (Section 2.8). *Use:* explaining why the library is organised this way. *Example:* with $N = 100$ and $M = 10$, $N \cdot M = 1000$ against $N + M = 110$.

**Short example.**

```text
std::vector<int> v{5, 2, 9};
std::sort(v.begin(), v.end());          // algorithm + iterators
auto it = std::find(v.begin(), v.end(), 9);   // same iterators
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Containers
      V["vector"]
      L["list"]
      M["map"]
    end
    subgraph Iterators
      I["begin(), end()"]
    end
    subgraph Algorithms
      S["sort"]
      F["find_if"]
      A["accumulate"]
    end
    V --> I
    L --> I
    M --> I
    I --> S
    I --> F
    I --> A
    FO["function objects<br/>lambdas, functors"] -.-> S
    FO -.-> F
    FO -.-> A
```

*Figure 2. The STL architecture. Containers and algorithms never talk to each other directly; both talk to iterators, and function objects customise the algorithms.*

**Practical relevance.** Reading any C++ code base, the first question is "which range and which operation?". Writing your own container with a conforming iterator makes all standard algorithms available for free (Section 5.5).

### 2.2 Containers, iterators and algorithms

**Definition.** A **container** is an object that stores a collection of elements and manages their lifetime. An **iterator** is an object with pointer-like syntax (`*it`, `++it`, `it == jt`) that refers to an element of a sequence. An **algorithm** is a function template that performs a computation (search, sort, copy, accumulate) on a range given by a pair of iterators.

**Intuition.** A container is a shelf, an iterator is your finger pointing at one item on the shelf, and an algorithm is a procedure like "scan from here to there until you find a red book". Moving the finger forward is `++it`; reading what it points to is `*it`.

**Purpose and significance.** Together they replace hand-written loops with named, tested operations. `std::find_if` states the intent ("find the first element satisfying this"); a raw loop makes the reader infer it.

**Detailed explanation.** The standard containers fall into three families (their details are topic 7). **Sequence containers** keep the order of insertion: `vector` (contiguous array, fast at the back), `deque` (double-ended), `list` (doubly linked), `forward_list` (singly linked), `array` (fixed size). **Associative containers** keep elements sorted by key (`set`, `map`, `multiset`, `multimap`, typically balanced trees, $O(\log n)$ operations). **Unordered containers** hash the key (`unordered_set`, `unordered_map`, average $O(1)$). The adaptors `stack`, `queue` and `priority_queue` restrict a sequence container to one access pattern. Every container exposes `begin()`, `end()` (and `cbegin()`, `rbegin()`, ...) which return iterators, and each defines nested types (`value_type`, `iterator`, `size_type`). Algorithms fall into groups: non-modifying (`find`, `count_if`, `for_each`), modifying (`copy`, `transform`, `replace`), removing and reordering (`remove_if`, `unique`, `reverse`, `partition`), sorting and searching (`sort`, `binary_search`, `lower_bound`), and numeric (`accumulate`, `iota`, `inner_product`). Output iterators such as `std::back_inserter(c)` make an algorithm *append* to a container instead of writing through existing positions. In Program 1, `std::sort` reorders trades, `std::find_if` returns an iterator to the first match, `std::accumulate` folds the sequence into one value, and `std::transform` combines two ranges element by element.

**Types and classifications.**

| Family | Containers | Typical cost of lookup | Iterator invalidated by insert? |
|---|---|---|---|
| Sequence, contiguous | `vector`, `array`, `string` | $O(n)$ search | yes on reallocation |
| Sequence, node-based | `list`, `forward_list` | $O(n)$ | no |
| Ordered associative | `set`, `map` | $O(\log n)$ | no |
| Unordered associative | `unordered_set`, `unordered_map` | $O(1)$ average | on rehash |
| Adaptors | `stack`, `queue`, `priority_queue` | not iterable | n/a |

**Formulation.** For a range of $n$ elements, a *linear* algorithm such as `find_if` evaluates its predicate at most $n$ times, and `accumulate` applies its operation exactly $n$ times:
$$\mathrm{accumulate}(\mathrm{first}, \mathrm{last}, \mathrm{init}, \oplus) = (\dots((\mathrm{init} \oplus a_1) \oplus a_2) \dots) \oplus a_n.$$
*Legend:* $a_1, \dots, a_n$ the elements of the range; $\oplus$ the binary operation (default `+`). *Meaning:* a left fold of the range into the initial value. *Reasoning:* the algorithm visits each element once and carries the running result. *Assumptions:* the type of `init` determines the type of the result (so `0` versus `0.0` matters). *Use:* sums, products, string concatenation. *Example:* Program 1 folds $q_i p_i$ over five trades with initial value `0.0` and obtains $131100$.

**Short example.**

```text
std::vector<int> v{3, 1, 2};
auto it = std::find(v.begin(), v.end(), 2);   // iterator to 2
long n  = std::count(v.begin(), v.end(), 1);  // 1
```

**Visual representation.**

```mermaid
flowchart TD
    A["STL containers"] --> S["Sequence"]
    A --> O["Ordered associative"]
    A --> U["Unordered associative"]
    A --> D["Adaptors"]
    S --> S1["vector, deque, list<br/>forward_list, array"]
    O --> O1["set, multiset<br/>map, multimap"]
    U --> U1["unordered_set, unordered_map<br/>and multi variants"]
    D --> D1["stack, queue, priority_queue"]
```

*Figure 3. Classification of the standard containers. The family decides the iterator category and the invalidation rules of Section 2.8.*

**Practical relevance.** Choosing the container is the first performance decision; choosing a named algorithm instead of a loop is the first readability decision.

### 2.3 Function objects and predicates

**Definition.** A **function object** (functor) is an object whose class defines `operator()`, so that it can be called like a function. A **lambda expression** creates such an object (its **closure**) without writing the class. A **predicate** is a function object that returns a value convertible to `bool`: *unary* if it takes one argument (`is_even`), *binary* if it takes two (a comparator such as `less`).

**Intuition.** Passing a function object to an algorithm is like giving a worker a rule card: "sort by price, highest first", or "keep only trades larger than 60 shares". The rule can carry its own data (captured variables, member variables), which a plain function pointer cannot.

**Purpose and significance.** Algorithms need behaviour that depends on the caller: how to order, what to match, how to combine. Function objects supply that behaviour with zero abstraction cost, because the compiler sees the exact type and can inline the call.

**Detailed explanation.** There are four callable forms. A free **function pointer** is the oldest and cannot be inlined easily. A **functor class** (`struct ByNotionalDesc { bool operator()(...) const; };`) has a distinct type, may hold state and is inlined. A **lambda** is syntactic sugar for an unnamed functor class; its capture list becomes member variables (`[&]` by reference, `[=]` by copy). **`std::function<R(Args...)>`** is a type-erased wrapper able to hold any of the above; it has a fixed type but may allocate memory and calls through an indirection, so it is slower and should be used only when a single type is needed (for example, to store callbacks of different kinds in one vector). The library also supplies ready-made functors in `<functional>`: arithmetic (`plus`, `minus`, `multiplies`, `negate`), comparison (`less`, `greater`, `equal_to`) and logical (`logical_and`, `logical_not`); the *transparent* forms `std::less<>`, `std::plus<>` deduce the operand types. Because algorithms take their function-object argument **by value**, a functor is *copied*: in Program 1 the counter of a `QtyAtLeast` functor stayed at 0 when it was passed by value (`calls=0`) and reached 5 when it was passed with `std::ref(p)`. Comparators and predicates should therefore be cheap to copy, free of side effects that matter to the result, and consistent: the same inputs must always give the same answer.

**Types and classifications.**

| Form | Has state | Inlined | Typical use |
|---|---|---|---|
| Function pointer | no | rarely | C interfaces, simple callbacks |
| Functor class | yes (members) | yes | reusable named comparators |
| Lambda | yes (captures) | yes | one-off predicates at the call site |
| `std::function` | yes | no (indirect call) | storing heterogeneous callbacks |
| `std::bind` result | yes | usually | legacy; prefer lambdas |

**Formulation.** A binary predicate $\mathrm{comp}$ used for ordering must be a **strict weak ordering**: (1) irreflexive, $\mathrm{comp}(a, a) = \mathrm{false}$; (2) asymmetric, $\mathrm{comp}(a, b) \Rightarrow \lnot \mathrm{comp}(b, a)$; (3) transitive, $\mathrm{comp}(a, b) \land \mathrm{comp}(b, c) \Rightarrow \mathrm{comp}(a, c)$; (4) incomparability is transitive: if neither $\mathrm{comp}(a,b)$ nor $\mathrm{comp}(b,a)$ holds, $a$ and $b$ are *equivalent*, and equivalence is transitive. *Legend:* $a, b, c$ elements of the range. *Meaning:* the relation behaves like "strictly less than" and partitions the elements into ordered equivalence classes. *Reasoning:* sorting and searching algorithms assume exactly these properties; if they fail the algorithm may produce garbage or invoke undefined behaviour. *Assumptions:* the comparator is pure and consistent. *Use:* every custom comparator for `sort`, `set`, `map`, `lower_bound`. *Example:* `a < b` on integers is valid; `a <= b` violates irreflexivity ($a \le a$ is true) and is invalid (Section 4.1).

**Short example.**

```text
std::sort(v.begin(), v.end(),
          [](const Trade& a, const Trade& b) {
              return a.sym < b.sym;      // strict: "<", not "<="
          });
```

**Visual representation.**

```mermaid
flowchart LR
    A["algorithm<br/>std::sort(first, last, comp)"] -->|"comp(x, y)"| F{"callable"}
    F --> P["function pointer"]
    F --> C["functor object<br/>(state in members)"]
    F --> L["lambda<br/>(state in captures)"]
    F --> S["std::function<br/>(type-erased wrapper)"]
```

*Figure 4. What an algorithm accepts as its customisation point. The template parameter is deduced from the argument, so each form gets its own instantiation, except `std::function`, which hides the type behind one indirect call.*

**Practical relevance.** Sorting records by different keys, filtering, grouping and stateful counters in a pipeline are all function objects. In numeric and trading code a transparent `std::less<>` or a lambda avoids both copies and virtual calls.

### 2.4 Generic programming

**Definition.** **Generic programming** is a programming paradigm in which algorithms are written in terms of *abstract requirements on types* (what operations a type must support) rather than concrete types, so that one implementation serves every type that meets the requirements. In C++ it is realised by templates, and, since C++20, requirements can be stated explicitly as **concepts**.

**Intuition.** The recipe "find the largest item" does not depend on whether the items are numbers, names or dates. It only needs to be able to *compare two items* and to *walk through them*. Generic programming writes the recipe once against those two abilities.

**Purpose and significance.** It removes duplication without losing speed: unlike inheritance with virtual functions, the choice of type is resolved at compile time, and the generated code is as fast as hand-written code for that type.

**Detailed explanation.** The generic design process (Stepanov) is: take a concrete, efficient algorithm; identify the *minimal* requirements it places on its inputs; then express the algorithm using only those requirements. `std::find_if` needs only that iterators can be compared for equality, incremented and dereferenced (an *input iterator*) and that the predicate is callable with the element; it therefore works on every container and on input streams. The requirements together with the semantic rules (for instance "the comparator is a strict weak ordering") form a **concept** in the informal sense used since the 1990s; C++20 `requires` clauses and the standard concepts (`std::input_iterator`, `std::sortable`, `std::regular`) make them checkable by the compiler *(topic 4)*. The compiler enforces requirements at **instantiation time**: a template body is checked when it is used with a concrete type, so a missing operation produces an error inside the library header, often with a long message. In Section 5.2 `max_of` applied to a type without `operator<` fails with `no match for 'operator<'`, and `std::sort` applied to `std::list` fails because the list iterator has no `operator-` (it is not random access). Concepts move such failures to the call site with a short message.

**Types and classifications.**

| Mechanism | Binding time | Constraint | Cost |
|---|---|---|---|
| Template (unconstrained) | compile time | implicit, checked at instantiation | none at run time; larger code |
| Template with concept | compile time | explicit, checked at call | none at run time |
| Virtual function (inheritance) | run time | explicit base class | indirect call, no inlining |
| `std::function` / type erasure | run time | callable signature | indirect call, possible allocation |

**Formulation.** The operations required of the element type for each algorithm form a *requirement set*; a type $T$ is valid for an algorithm $A$ iff
$$\mathrm{Req}(A) \subseteq \mathrm{Ops}(T).$$
*Legend:* $\mathrm{Req}(A)$ operations and semantic rules $A$ needs; $\mathrm{Ops}(T)$ operations $T$ provides. *Meaning:* instantiation succeeds when the type provides everything the algorithm uses. *Reasoning:* the template body uses only those operations, so nothing else is needed. *Assumptions:* the semantics (for example, the ordering axioms) also hold, which the compiler cannot check. *Use:* deciding whether a user-defined type can be used in a container or algorithm. *Example:* $\mathrm{Req}(\mathrm{max\_of}) = \{\mathrm{operator<}\}$ and `struct P { int x; }` provides no `operator<`, so the instantiation fails.

**Short example.**

```text
template <std::input_iterator It, typename Pred>
It my_find_if(It first, It last, Pred p);   // explicit requirement
```

**Visual representation.**

```mermaid
flowchart LR
    R["requirements:<br/>comparable, copyable,<br/>iterator is forward"] --> A["generic algorithm"]
    T1["int"] -->|models| R
    T2["std::string"] -->|models| R
    T3["Trade with operator<"] -->|models| R
    X["struct P (no operator<)"] -.->|"does not model: error"| R
```

*Figure 5. A concept as a contract. Any type that models the requirements can be plugged into the algorithm; a type that does not is rejected at compile time.*

**Practical relevance.** Writing a custom container, iterator or numeric type that "just works" with the standard algorithms depends on knowing the requirement set; so does reading template error messages.

### 2.5 Function and class templates

**Definition.** A **template** is a parameterised definition from which the compiler generates ordinary code. A **function template** (`template <typename T> T f(T x)`) defines a family of functions; a **class template** (`template <typename T> class Stack`) defines a family of classes. The generated entity for concrete arguments is an **instantiation**.

**Intuition.** A template is a cookie cutter: the shape (the code) is fixed, the dough (the type) is chosen at the call. Each different dough produces a separate cookie, which the compiler bakes only when you ask for it.

**Purpose and significance.** Templates let you write `max_of`, `Stack`, `vector` once for all element types, with the speed of hand-written specialised code and full type checking.

**Detailed explanation.** For a **function template** the compiler *deduces* the template arguments from the call: `max_of(3, 7)` deduces `T = int`, `max_of(2.5, 1.5)` deduces `T = double`; mixed arguments such as `max_of(3, 2.5)` fail, because `T` would have two values, unless you write `max_of<double>(3, 2.5)`. Explicit arguments are written in angle brackets (`max_of<std::string>("pear", "apple")`). For a **class template** the arguments are given explicitly (`Stack<int>`), or, since C++17, deduced from constructor arguments (class template argument deduction, topic 4). Member functions of a class template are themselves templates and are instantiated only if used. A template has *two-phase lookup*: names that do not depend on the parameters are checked when the template is *defined*, dependent names (such as `a < b` for a parameter type) only when it is *instantiated*. Because instantiation needs the full definition, template definitions normally live in **headers**; putting them in a `.cpp` file produces `undefined reference` link errors for any instantiation the file itself does not make (Section 9). Besides *type* parameters, templates take **non-type parameters** (`template <typename T, std::size_t N> class Array`) and **template template** parameters. Each instantiation is a separate type: `Stack<int>` and `Stack<double>` are unrelated, and each has its own static members. In Program 2, `max_of` also has a plain *overload* for `const char*`, so that `max_of(s1, s2)` compares C strings by content with `strcmp` rather than comparing pointer values; the overload is preferred over the template when both match exactly.

**Types and classifications.**

| Kind | Example | Arguments |
|---|---|---|
| Function template | `template <typename T> T max_of(T, T)` | deduced or explicit |
| Class template | `template <typename T> class Stack` | explicit (or deduced by CTAD) |
| Variable template | `template <typename T> constexpr T pi = 3.14159...;` | explicit |
| Alias template | `template <typename T> using Vec = std::vector<T>;` | explicit |
| Member template | a templated member function of any class | deduced or explicit |
| Non-type parameter | `template <int N>`, `std::array<T, N>` | compile-time constant |

**Formulation.** If a template with $k$ distinct argument combinations is used in a program, the compiler generates $k$ instantiations, so the code size grows with $k$, whereas the number of source definitions is 1:
$$\text{code size} \propto \sum_{\text{templates}} (\text{number of distinct instantiations}) \times (\text{size of one}).$$
*Legend:* an *instantiation* is one distinct argument tuple (for example `Stack<int>`). *Meaning:* templates trade compile time and code size for run-time speed. *Reasoning:* each distinct type needs its own machine code, and identical instantiations in different translation units are merged by the linker. *Assumptions:* implicit instantiation of only the members that are used. *Use:* judging "template bloat". *Example:* Program 2 uses `Stack<int>`, `Stack<bool>` and `Stack<int*>`, three class types (two of them from specializations); and `describe` with `int`, `double` and `char[2]` produces three function instantiations.

**Short example.**

```text
template <typename T>
const T& max_of(const T& a, const T& b) {
    return (a < b) ? b : a;
}
max_of(3, 7);                       // T = int, returns 7
max_of<std::string>("pear", "apple");   // explicit T
```

**Visual representation.**

```mermaid
flowchart LR
    T["template<br/>max_of&lt;T&gt;"] -->|"call max_of(3, 7)"| I1["max_of&lt;int&gt;"]
    T -->|"call max_of(2.5, 1.5)"| I2["max_of&lt;double&gt;"]
    T -->|"max_of&lt;string&gt;(...)"| I3["max_of&lt;std::string&gt;"]
```

*Figure 6. One template, many instantiations. The compiler generates and compiles each concrete function only when a call needs it.*

**Practical relevance.** All of the STL is templates. Writing your own container, a numeric wrapper or a generic utility needs deduction rules, header-only definitions and an awareness of code size.

### 2.6 Template specialization

**Definition.** A **specialization** provides a different implementation of a template for particular arguments. A **full (explicit) specialization** fixes *all* template arguments (`template <> class Stack<bool>`). A **partial specialization** fixes some arguments or restricts them to a *pattern* (`template <typename T> class Stack<T*>`), and exists only for class templates and variable templates. The unspecialized template is the **primary template**.

**Intuition.** The primary template is the default recipe. A specialization says "but when the ingredient is `bool`, use this different recipe", for example because a bit can be stored far more compactly than an `int`.

**Purpose and significance.** It allows the generic design to be overridden where a type has special properties: a more compact representation (the classic `std::vector<bool>`), a faster algorithm for a particular type, or different behaviour for pointers.

**Detailed explanation.** When a class template is instantiated, the compiler collects all specializations that *match* the arguments and chooses the **most specialized** by *partial ordering*: a full specialization beats a partial one, and a partial one beats the primary. In Program 2, `Stack<int>` uses the primary (`kind() == "generic"`), `Stack<bool>` the full specialization (`"bitmask"`, with a different data member: `unsigned` bits and a counter instead of a `std::vector`, so the whole object is 8 bytes against 24 for `Stack<int>`), and `Stack<int*>` the partial specialization `Stack<T*>` with `T = int` (`"pointer"`). A specialization is an unrelated class: it may have different members, constructors and member functions, but, by convention, it must keep the same public interface so that generic code stays valid. **Function templates differ**: they cannot be partially specialized. The tool for the same purpose is **overloading**: Program 2 adds a *non-template* overload `max_of(const char*, const char*)`; overload resolution prefers a non-template function to a template of equal rank. Full specializations of function templates exist, but they take no part in overload resolution (only the primary templates do, and the specialization is then used if it matches), which leads to surprising choices; the standard advice is to prefer overloads. A specialization must be declared *before* the first use that would instantiate the primary for the same arguments, otherwise the program is ill-formed (no diagnostic required). Type-trait-based compile-time dispatch (`if constexpr`, as in `describe`) often replaces specialization for functions.

**Types and classifications.**

| Kind | Syntax | Allowed for | Chosen by |
|---|---|---|---|
| Primary | `template <typename T> class Stack` | class, function, variable | default |
| Full specialization | `template <> class Stack<bool>` | class, function, variable | exact argument match |
| Partial specialization | `template <typename T> class Stack<T*>` | class, variable | pattern match, most specialized wins |
| Overload (function) | `const char* max_of(const char*, const char*)` | functions | overload resolution; non-template preferred |
| Compile-time branch | `if constexpr (std::is_integral_v<T>)` | inside one template | condition on traits |

**Formulation.** For matching specializations $S_1, \dots, S_m$ of a class template with arguments $\mathbf{A}$, the chosen one $S^\star$ satisfies
$$S^\star \in \{S_i : S_i \text{ matches } \mathbf{A}\} \ \text{ and } \ \forall j:\ S^\star \preceq S_j,$$
where $S \preceq S'$ means that every argument list matched by $S$ is also matched by $S'$ ($S$ is *at least as specialized*). *Legend:* $\preceq$ "at least as specialized as". *Meaning:* the narrowest matching pattern wins. *Reasoning:* the narrower pattern conveys more knowledge about the type. *Assumptions:* a unique most specialized candidate exists; otherwise the use is ambiguous and ill-formed. *Use:* predicting which implementation a type gets. *Example:* for `Stack<bool*>`, both `Stack<T*>` (with $T$ = `bool`) matches and the primary matches, and `Stack<bool>` does not (the argument is `bool*`, not `bool`), so `Stack<T*>` is chosen; Section 6 works this out in a table.

**Short example.**

```text
template <typename T>
struct Label { static const char* v() { return "other"; } };
template <>
struct Label<double> { static const char* v() { return "real"; } };
template <typename T>
struct Label<T*> { static const char* v() { return "ptr"; } };
// Label<int>::v() is "other", Label<double>::v() is "real",
// Label<char*>::v() is "ptr"
```

**Visual representation.**

```mermaid
flowchart TD
    A["Stack&lt;X&gt; requested"] --> B{"X is exactly bool?"}
    B -->|yes| C["full specialization<br/>Stack&lt;bool&gt;"]
    B -->|no| D{"X has form T*?"}
    D -->|yes| E["partial specialization<br/>Stack&lt;T*&gt;"]
    D -->|no| F["primary template<br/>Stack&lt;T&gt;"]
```

*Figure 7. Selection among specializations, from the most specific to the least. The compiler applies partial ordering; the figure shows its result for the three candidates of Program 2.*

**Practical relevance.** The standard library relies on it: `std::vector<bool>`, `std::hash<T>` for each key type, `std::numeric_limits<T>`, and type traits (`std::is_pointer<T*>` is a partial specialization). User code specializes `std::hash` to use a custom type as a key in `unordered_map`.

### 2.7 Variadic templates: introduction

**Definition.** A **variadic template** is a template that accepts any number of template arguments through a **parameter pack**: `template <typename... Ts>` declares a *template parameter pack*, `Ts... args` a *function parameter pack*. A **pack expansion** (`args...`) turns a pack into a comma-separated list; `sizeof...(Ts)` gives the number of elements; a **fold expression** (`(args + ...)`, C++17) applies an operator across a pack.

**Intuition.** `printf` takes "any number of arguments" but throws away their types. A variadic template takes any number of arguments *and keeps every type*. The pack is a bag of arguments that the compiler unpacks at compile time.

**Purpose and significance.** It makes `std::tuple`, `std::make_unique`, `emplace_back` and `std::function` possible: functions that forward an arbitrary argument list to a constructor without knowing how long it is.

**Detailed explanation.** There are two standard ways to process a pack. **Recursion**: handle the first argument and recurse on the rest, with a base case for the empty pack (`print_rec` in Program 3: `print_rec(h, t...)` prints `h` and calls itself with `t...`; `print_rec()` ends the recursion). Each recursion level is a *different instantiation*, so `print_rec(1, 2.5, "three", 'c')` generates five functions (with 4, 3, 2, 1 and 0 arguments). **Fold expressions** replace the recursion with one line: `(xs + ...)` expands to $x_1 + (x_2 + (\dots + x_n))$ (a *right fold*; `(... + xs)` is the left fold), and `((std::cout << xs << ' '), ...)` uses the comma operator to run the statement once per element. A fold over an empty pack is allowed only for `&&`, `||` and `,` (giving `true`, `false` and `void()`); for `+` an empty pack is an error, unless an initial value is supplied (`(0 + ... + xs)`). The most important use is **perfect forwarding** of a pack: `T(std::forward<Args>(args)...)` expands to `T(std::forward<A1>(a1), std::forward<A2>(a2), ...)`, passing every argument with its original value category (topic 4). That is the body of `std::make_unique`, `std::make_shared` and `emplace_back`. In Program 3, `make<Order>("X1", 100, 99.5)` forwards three arguments to the constructor. A pack can also be a pack of *types* only (`TypeList<int, double, char>`, with `size` equal to `sizeof...(Ts)`).

**Types and classifications.**

| Construct | Syntax | Meaning |
|---|---|---|
| Template parameter pack | `typename... Ts` | zero or more types |
| Function parameter pack | `Ts... args` | zero or more function arguments |
| Expansion | `args...`, `f(args)...`, `std::forward<Ts>(args)...` | pattern repeated per element |
| `sizeof...` | `sizeof...(Ts)` | number of elements (compile time) |
| Fold (unary right / left) | `(args op ...)`, `(... op args)` | reduce with `op` |
| Fold (binary) | `(init op ... op args)` | reduce with an initial value |

**Formulation.** The expansion of a pattern $E$ over a pack $(p_1, \dots, p_n)$ is
$$E(p)\,\dots \;\longmapsto\; E(p_1),\, E(p_2),\, \dots,\, E(p_n),$$
and the unary right fold is
$$(p \ \mathrm{op}\ \dots) \;\longmapsto\; p_1 \ \mathrm{op}\ (p_2 \ \mathrm{op}\ (\dots \ \mathrm{op}\ p_n)).$$
*Legend:* $E(p)$ a pattern containing the pack name; $p_i$ the $i$-th element; op a binary operator. *Meaning:* the compiler repeats the pattern once per element, separating with commas (or, in a fold, with the operator). *Reasoning:* a pack has a statically known length $n$, so expansion is mechanical. *Assumptions:* every pack in one pattern has the same length. *Use:* forwarding, printing, summing, building tuples. *Example:* `sum(1, 2, 3, 4)` expands to `1 + (2 + (3 + 4))` and returns 10 (Program 3).

**Short example.**

```text
template <typename... Ts>
auto sum(Ts... xs) { return (xs + ...); }   // sum(1, 2, 3, 4) -> 10
template <typename... Ts>
constexpr std::size_t count = sizeof...(Ts);   // 2 for <int, char>
```

**Visual representation.**

```mermaid
flowchart TD
    A["print_rec(1, 2.5, 'x')"] --> B["print 1<br/>print_rec(2.5, 'x')"]
    B --> C["print 2.5<br/>print_rec('x')"]
    C --> D["print 'x'<br/>print_rec()"]
    D --> E["base case:<br/>newline, stop"]
```

*Figure 8. Recursive unpacking. Each arrow is a separate instantiation with one argument fewer; the empty call is the base case. A fold expression replaces this whole chain with a single expression.*

**Practical relevance.** Writing a logging function, a `make_*` factory or a thin wrapper that forwards all arguments uses exactly these constructs.

### 2.8 Iterator categories and invalidation

**Definition.** The **iterator categories** are a hierarchy of capability levels, each adding operations to the previous: **input** (single-pass read), **output** (single-pass write), **forward** (multi-pass read and write), **bidirectional** (adds `--`), **random access** (adds `+ n`, `- n`, `it[n]`, `<`, difference) and, since C++20, **contiguous** (random access to elements stored contiguously). An iterator is **invalidated** when an operation on its container makes it unusable (it no longer refers to an element, or to the element it referred to); using an invalidated iterator is undefined behaviour.

**Intuition.** Categories are like levels of a map's feature set: input iterators can only read forward once (like a one-way stream), forward iterators can re-read, bidirectional ones can walk back, and random-access ones can jump straight to position $n$ like an array index. Invalidation is what happens to your finger on the shelf when somebody rearranges the books: if the shelf was rebuilt, your finger points at nothing.

**Purpose and significance.** The category tells an algorithm what it may do and how fast. `std::sort` needs random access (it jumps around); `std::find` needs only input. `std::advance(it, n)` costs $O(1)$ on a random-access iterator and $O(n)$ on others, and the library chooses automatically by **tag dispatch** on `iterator_traits<It>::iterator_category`. The invalidation rules tell you when stored iterators, pointers and references remain safe.

**Detailed explanation.** Program 4 prints the category of each container's iterator: `vector` is random access, `list` and `map` are bidirectional, `forward_list` is forward, and `istream_iterator<int>` is input. The categories form a refinement chain, so an algorithm requiring forward iterators also accepts bidirectional and random-access ones. This is why `std::sort(l.begin(), l.end())` on a `std::list` does not compile (Program in Section 5.4: `no match for 'operator-'`, because random-access subtraction is missing); use `l.sort()` (a member function) instead. **Invalidation** follows from the memory layout. A `vector` stores elements contiguously: when `push_back` exceeds the capacity (Program 4: capacity 4 became 8), a larger block is allocated, the elements are moved there and the old block is freed, so *every* iterator, pointer and reference into the vector is invalidated; without reallocation only `end()` is. `erase(it)` and `insert` at a position shift the elements after it, invalidating iterators at or after that position. The safe erase-in-loop idiom uses the iterator that `erase` *returns* (Program 4 removes the even numbers this way). A `list` has separate nodes: insertion invalidates nothing and erasing invalidates only the erased element, so in Program 4 the iterator `keep` to the third node stayed valid after the second node was erased. A `map` behaves the same (insertion keeps all iterators valid). Hash containers rehash when they grow: iterators are invalidated by a rehash, though pointers and references to the elements are not.

**Types and classifications.**

| Category | Operations added | Example iterators | Example algorithm |
|---|---|---|---|
| Input | read once, `++`, `==` | `istream_iterator` | `find`, `accumulate` |
| Output | write once, `++` | `ostream_iterator`, `back_inserter` | `copy` (destination) |
| Forward | multi-pass | `forward_list`, unordered containers | `replace`, `remove_if` |
| Bidirectional | `--` | `list`, `set`, `map` | `reverse` |
| Random access | `+ n`, `- n`, `[n]`, `<`, `it - jt` | `vector`, `deque`, `array`, `string` | `sort`, `binary_search` in $O(\log n)$ steps |
| Contiguous (C++20) | elements adjacent in memory | `vector`, `array`, `string` | pointer-based interop |

| Container | `insert` or `push_back` | `erase(it)` |
|---|---|---|
| `vector`, `string` | all invalidated on reallocation; otherwise at and after the position, plus `end()` | at and after the position, plus `end()` |
| `deque` | `push_back`/`push_front`: iterators invalidated, references stay valid; middle: all invalidated | middle: all invalidated; at an end: only erased elements and `end()` |
| `list`, `forward_list` | none | only the erased element |
| `map`, `set` | none | only the erased element |
| `unordered_*` | on rehash: iterators invalidated, references valid | only the erased element |

**Formulation.** Moving an iterator $n$ positions costs
$$T_{\mathrm{advance}}(n) = \begin{cases} O(1) & \text{random access}\\ O(n) & \text{forward or bidirectional (input: } n \text{ single steps)}\end{cases}$$
*Legend:* $n$ number of steps. *Meaning:* the same call `std::advance(it, n)` has category-dependent cost. *Reasoning:* a random-access iterator computes `ptr + n` directly, others must increment $n$ times. *Assumptions:* $n \ge 0$ (and for non-bidirectional categories no negative steps). *Use:* predicting the cost of `std::next`, `std::distance`, and of `binary_search` on a list (the number of *comparisons* is $O(\log n)$ but the iterator steps are $O(n)$). *Example:* `std::distance(l.begin(), l.end())` on a 2-element list walks 2 nodes; on a vector it is one subtraction.

**Short example.**

```text
std::vector<int> v{1, 2, 3};
auto it = v.begin() + 1;     // points at 2
v.push_back(4);              // may reallocate
// *it  is now undefined if the vector reallocated
```

**Visual representation.**

```mermaid
flowchart TD
    I["input<br/>(read, single pass)"] --> F["forward<br/>(multi-pass)"]
    O["output<br/>(write, single pass)"] --> F
    F --> B["bidirectional<br/>(adds --)"]
    B --> R["random access<br/>(adds +n, [n], <)"]
    R --> C["contiguous (C++20)<br/>(adjacent in memory)"]
```

*Figure 9. The category hierarchy. An arrow means "refines": a random-access iterator can be used wherever a bidirectional or forward iterator is required.*

**Practical relevance.** Most STL runtime failures are invalidation bugs (they appear only when the vector happens to reallocate) and most template error messages about `operator-` or `operator<` come from a category mismatch. Sanitizers (topic 5) can detect the vector case: AddressSanitizer reports a heap-use-after-free.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 How the pieces fit: one call, traced

Consider `std::sort(v.begin(), v.end(), comp)`. The compiler first deduces the template arguments from the call: the iterator type (`vector<Trade>::iterator`, random access) and the type of `comp` (a lambda's unique closure type). It then instantiates `std::sort` for exactly that pair, so the comparator call is inlined. Inside, `sort` calls `comp(*i, *j)` only through the interface of Section 2.3, jumps around the range with `i + n` (random access), and swaps elements through move operations (topic 4). Nothing in `sort` mentions `vector` or `Trade`. A different call such as `std::sort(arr, arr + n)` on a built-in array uses raw pointers as iterators, a model of the same requirements.

### 3.2 Function objects and copying

Algorithms take callables *by value* and may copy them freely (for example, a parallel implementation copies once per thread). Three consequences follow: a predicate with mutable state is unreliable (Program 1: the counter stayed 0 because the algorithm worked on a copy), a heavy functor is expensive to pass (hold large data by pointer or reference, or capture by reference), and a comparator must be a pure function of its arguments. The return value of `std::for_each` is the functor *after* the iteration, one legitimate way to read back state.

### 3.3 Instantiation, two-phase lookup and error messages

A template body is parsed when it is defined (phase one: syntax and non-dependent names) and checked again, with the real types, at each instantiation (phase two). A missing operation is reported at the use inside the template, followed by a long "required from here" chain that names the call site. The strategy for reading such messages is to look at the *first* `error:` line, then at the last "required from here" line that points into your own file. Concepts (topic 4) move this check to the call site.

### 3.4 What the standard guarantees about cost

| Operation | Guarantee | Remark |
|---|---|---|
| `vector::push_back` | amortised $O(1)$ | $O(n)$ when it reallocates |
| `vector::insert` / `erase` at a position | $O(n)$ | shifts the tail |
| `list::insert` / `erase` with an iterator | $O(1)$ | but finding the position is $O(n)$ |
| `std::find`, `count_if`, `accumulate` | $O(n)$ | exactly $n$ operations |
| `std::sort` | $O(n \log n)$ comparisons | random access required |
| `std::lower_bound` | $O(\log n)$ comparisons | $O(\log n)$ steps only for random access |
| `map::find` | $O(\log n)$ | tree |
| `unordered_map::find` | average $O(1)$, worst $O(n)$ | hash quality |

### 3.5 Assumptions and boundary conditions

- Ranges are half-open and the first iterator must be reachable from the second by incrementing; algorithms called with mismatched iterators (from two different containers) have undefined behaviour.
- `end()` may be compared and decremented (bidirectional) but never dereferenced.
- The output range of `std::copy` or `std::transform` must have room (`std::back_inserter` avoids that).
- Capacity values (1, 2, 4, 8, ...) are a property of libstdc++ and are not specified by the standard, which only requires amortised $O(1)$ `push_back`.
- Templates must be visible at the point of instantiation; specializations must be declared before use.
- Iterator and reference validity rules are those of the standard container tables; a rule such as "references stay valid" does not imply the *iterator* is valid.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Strict weak ordering and why `<=` is not one

**Statement.** A comparator $\mathrm{comp}$ is valid for sorting and ordered containers iff it is a strict weak ordering (Section 2.3).

**Assumptions.** $\mathrm{comp}$ is a pure function of its two arguments.

**Derivation.**

1. Define equivalence $a \sim b \iff \lnot\mathrm{comp}(a,b) \land \lnot\mathrm{comp}(b,a)$.
2. For $\mathrm{comp}(a,b) = (a < b)$ on integers: irreflexivity holds ($a < a$ is false), asymmetry holds, transitivity holds, and $a \sim b \iff a = b$ is transitive. So `<` is a strict weak ordering.
3. For $\mathrm{comp}(a,b) = (a \le b)$: take $a = b$: $\mathrm{comp}(a,a) = \mathrm{true}$, so irreflexivity (axiom 1) fails.
4. Consequence for algorithms: `sort`, `lower_bound` and `set` decide that two elements are *equivalent* by testing both directions; for `a == b` the test says $\mathrm{comp}(a,b) = \mathrm{comp}(b,a) = \mathrm{true}$, which is "$a$ is before $b$ *and* $b$ is before $a$". Implementations of `std::sort` use the comparison as a sentinel to stop scanning loops; when the comparison is true for equal elements the loops can run past the ends of the range (undefined behaviour, observed in practice as crashes on large inputs with many equal elements).

**Interpretation.** Use `<` (and `>`) for the comparator, never `<=` or `>=`. To order by several keys use `std::tie(a.k1, a.k2) < std::tie(b.k1, b.k2)` or a lexicographic lambda.

**Worked check.** For the two-element input $\{5, 5\}$ and $\mathrm{comp} = \le$: $\mathrm{comp}(5,5) = \mathrm{true}$ violates $\mathrm{comp}(a,a) = \mathrm{false}$; with $\mathrm{comp} = <$, $\mathrm{comp}(5,5) = \mathrm{false}$ and the two are equivalent, as required.

### 4.2 Amortised cost of `push_back` with capacity doubling

**Statement.** If a vector doubles its capacity whenever it is full, then $n$ calls of `push_back` cost $O(n)$ in total, that is $O(1)$ amortised per call.

**Assumptions.** Initial capacity $c_0 = 1$; growth by factor 2; copying or moving one element costs 1 unit.

**Derivation.**

1. A reallocation occurs when the size equals the capacity $c$ and one more element is added. It copies $c$ elements and the new capacity is $2c$.
2. Over $n$ pushes the reallocations happen at capacities $1, 2, 4, \dots, c_\ell$, where $c_\ell$ is the largest capacity reached before the last push, $c_\ell \le n - 1 < 2c_\ell$.
3. Total copies: $1 + 2 + 4 + \dots + c_\ell = 2c_\ell - 1$ (geometric series).
4. Since $c_\ell \le n - 1$, the total copies are less than $2n$.
5. Adding the $n$ writes of the pushes themselves, the total cost is less than $3n$, so the amortised cost per `push_back` is less than 3 units.

**Interpretation.** The occasional expensive reallocation is paid for by the many cheap pushes. If the capacity were increased by a *constant* amount $k$ instead, the copies would sum to $k + 2k + \dots \approx n^2/(2k)$, which is quadratic. `reserve(n)` removes all reallocations when $n$ is known.

**Worked check.** Program 6 pushes 1000 integers: the capacity sequence is $1, 2, 4, \dots, 1024$ (11 allocations, 10 of them copying). The copies are $1 + 2 + \dots + 512 = 1023$, which is $< 2 \cdot 1000$, and the total cost $1000 + 1023 = 2023 < 3000$. With `reserve(1000)` the same loop had 0 reallocations.

### 4.3 Counting operations: linear versus logarithmic search

**Statement.** A linear search on $n$ items makes up to $n$ predicate calls; a binary search on sorted random-access data makes $\lceil \log_2 (n + 1) \rceil$ or fewer comparisons.

**Derivation.**

1. Linear: the predicate is called on each element until the first match at (0-based) index $k$, so $k + 1$ calls; worst case $n$.
2. Binary: each comparison halves the remaining interval, so after $j$ comparisons at most $n / 2^j$ candidates remain. The search ends when 1 or 0 remain: $n/2^j \le 1 \Rightarrow j \ge \log_2 n$.
3. For $n = 1024 = 2^{10}$: $j \approx 10$.

**Interpretation.** On a million items, binary search needs about 20 comparisons where a scan needs on average half a million predicate calls, but binary search requires sorted data and, for good speed, random access.

**Worked check.** Program 5: `find_if` for the value 777 (index 777) made $777 + 1 = 778$ predicate calls; `lower_bound` on the 1024 sorted integers made 10 comparisons, as predicted.

### 4.4 Which specialization is chosen

**Statement.** For class template `Stack<X>` with the primary, the partial specialization `Stack<T*>` and the full specialization `Stack<bool>`, the choice follows $S^\star \preceq S_j$ for all matching $S_j$ (Section 2.6).

**Derivation.** For each argument test the three candidates:

1. `X = bool`: primary matches ($T$ = bool); `Stack<T*>` needs a pointer: no; `Stack<bool>` matches exactly. Most specialized: `Stack<bool>`.
2. `X = int*`: primary matches; `Stack<T*>` matches with $T$ = `int`; `Stack<bool>` does not. `Stack<T*>` is more specialized than the primary because every `T*` is also a possible `T`.
3. `X = bool*`: primary and `Stack<T*>` match ($T$ = `bool`); `Stack<bool>` does not (the argument is `bool*`). Result: `Stack<T*>`.
4. `X = int`: only the primary matches.

**Interpretation.** A full specialization never captures derived or pointer-to forms of its argument; it matches only that exact type.

**Worked check.** Program 2 printed `generic bitmask pointer` for `Stack<int>`, `Stack<bool>` and `Stack<int*>`, in line with items 4, 1 and 2. The sizes printed (8 for `Stack<bool>`, 24 for `Stack<int>`) confirm that the bool version stores an `unsigned` and an `int` (8 bytes) while the primary stores a `std::vector` (three pointers, 24 bytes on this platform).

### 4.5 Number of instantiations of a recursive pack

**Statement.** A recursive variadic function called with $n$ arguments generates $n + 1$ instantiations (counting the base case), with compile-time work growing linearly (and the generated call chain of depth $n + 1$, usually inlined).

**Derivation.**

1. `print_rec(a1, ..., an)` calls `print_rec(a2, ..., an)`, which is a different function template instantiation (its parameter list has $n - 1$ types).
2. This repeats until the pack is empty; the empty call selects the non-template base case.
3. Instantiations: for pack sizes $n, n-1, \dots, 1$ (that is $n$ template instantiations) plus the single non-template base function.

**Interpretation.** For a fold expression the number of instantiations is 1 per distinct argument-type list: more efficient to compile and easier to read; use folds when the operation is a binary operator or a comma sequence.

**Worked check.** `print_rec(1, 2.5, "three", 'c')` in Program 3: 4 template instantiations (for 4, 3, 2 and 1 arguments) plus the base case: 5 functions in all.

### 4.6 Deriving the invalidation rules from the memory layout

**Statement.** An iterator is invalidated exactly when the element it designates is destroyed or moved to a different address, or (for node containers) when the node is removed.

**Derivation.**

1. `vector` stores elements in one block starting at `data()`. An iterator is, in effect, a pointer into that block.
2. If a push needs more room, a new block is allocated and all elements move: every old pointer now refers to freed memory. All iterators, pointers and references are invalidated; the capacity before and after is observable (Program 4: 4 and 8; the data pointer changed).
3. If no reallocation is needed, elements before the insertion point do not move, so only positions at or after it (and `end()`) are affected.
4. `list` nodes are separately allocated and linked; inserting adds a node and relinks neighbours, and no existing node moves, so nothing is invalidated; erasing destroys one node, so only its iterator is invalidated.
5. `map` is a balanced tree of separately allocated nodes: the same argument as for the list applies (rebalancing relinks nodes but never moves them in memory).
6. A hash table with buckets rehashes to a larger bucket array when the load factor is exceeded; the bucket order changes so iterators (which encode the traversal state) are invalidated, but the elements are nodes that do not move, so pointers and references remain valid.

**Interpretation.** The question to ask is "did an element move?" for pointers and references, and "did the container's internal ordering or storage change?" for iterators.

**Worked check.** Program 4: after `v.push_back(4)` with capacity 4 the data pointer changed (`storage moved: yes`); `keep`, an iterator into a list, stayed valid after `erase` of another node (output `list kept: 30`); and a map iterator stayed valid after two insertions (output `map iterator still valid: 30`).



---

## 5. Executable Models (C++)

All programs are complete, were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, libstdc++, x86-64 Linux, no warnings) and run; the outputs are the real captured outputs. Two failing compiles (Sections 5.2 and 5.4) are shown in `text` blocks because they are *meant* to fail. Capacity values and compiler messages are specific to this library and compiler.

### 5.1 Function objects, predicates and the erase-remove idiom

**Pseudocode.**

```text
Trade has symbol, quantity, price
sort by symbol with a lambda; sort by notional with a functor
find_if: first trade with price > 400
  (index via iterator difference)
QtyAtLeast counts its calls in a mutable member
  count_if with the functor by value, then with std::ref
accumulate with a lambda: total notional
erase(remove_if(...), end): drop trades with quantity < 60
transform two vectors with std::plus<>, sort with std::greater<>
```

```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>

struct Trade {
    std::string sym;
    int qty;
    double px;
};

struct ByNotionalDesc {
    bool operator()(const Trade& a, const Trade& b) const {
        return a.qty * a.px > b.qty * b.px;
    }
};

struct QtyAtLeast {
    int threshold;
    mutable int calls = 0;
    bool operator()(const Trade& t) const {
        ++calls;
        return t.qty >= threshold;
    }
};

void show(const char* label, const std::vector<Trade>& v) {
    std::cout << label << ":";
    for (const Trade& t : v) std::cout << ' ' << t.sym;
    std::cout << '\n';
}

int main() {
    std::vector<Trade> v{{"AAPL", 100, 190.5},
                         {"MSFT", 50, 410.0},
                         {"TSLA", 200, 240.25},
                         {"IBM", 30, 170.0},
                         {"NVDA", 80, 480.0}};

    std::sort(v.begin(), v.end(),
              [](const Trade& a, const Trade& b) {
                  return a.sym < b.sym;
              });
    show("by symbol", v);

    std::sort(v.begin(), v.end(), ByNotionalDesc{});
    show("by notional", v);

    auto it =
        std::find_if(v.begin(), v.end(),
                     [](const Trade& t) { return t.px > 400.0; });
    std::cout << "first px>400: " << it->sym << " at index "
              << (it - v.begin()) << '\n';

    QtyAtLeast p{60};
    long n1 = std::count_if(v.begin(), v.end(), p);
    std::cout << "copy:  count=" << n1 << " calls=" << p.calls
              << '\n';
    long n2 = std::count_if(v.begin(), v.end(), std::ref(p));
    std::cout << "ref:   count=" << n2 << " calls=" << p.calls
              << '\n';

    double total = std::accumulate(
        v.begin(), v.end(), 0.0, [](double acc, const Trade& t) {
            return acc + t.qty * t.px;
        });
    std::cout << "total notional=" << total << '\n';

    v.erase(
        std::remove_if(v.begin(), v.end(),
                       [](const Trade& t) { return t.qty < 60; }),
        v.end());
    show("after erase-remove", v);

    std::vector<int> a{5, 2, 9, 1};
    std::vector<int> b{10, 20, 30, 40};
    std::vector<int> c(a.size());
    std::transform(a.begin(), a.end(), b.begin(), c.begin(),
                   std::plus<>{});
    std::sort(c.begin(), c.end(), std::greater<>{});
    for (int x : c) std::cout << x << ' ';
    std::cout << '\n';
}
```

*Output:*

```text
by symbol: AAPL IBM MSFT NVDA TSLA
by notional: TSLA NVDA MSFT AAPL IBM
first px>400: NVDA at index 1
copy:  count=3 calls=0
ref:   count=3 calls=5
total notional=131100
after erase-remove: TSLA NVDA AAPL
41 39 22 15 
```

**Reading the output.** The first two lines show two comparators on the same data: alphabetical by symbol, then by notional value $q \cdot p$ (TSLA $48050$, NVDA $38400$, MSFT $20500$, AAPL $19050$, IBM $5100$). `find_if` returned an iterator to NVDA, and subtracting `v.begin()` gives its index 1 in the notional order. The two `count_if` lines are the lesson of Section 2.3: with the functor passed by value the algorithm incremented the counter of its own copy, so `p.calls` is still 0; with `std::ref(p)` the algorithm worked on the original (5 calls for 5 elements, and the count 3 is the same in both runs, because quantities 200, 80 and 100 are at least 60). The total notional is $48050 + 38400 + 20500 + 19050 + 5100 = 131100$. `remove_if` shifted the three surviving trades to the front and returned the new end, and `erase` then removed the leftover tail, so the container shrank to `TSLA NVDA AAPL`. Finally `5+10, 2+20, 9+30, 1+40` gives `15 22 39 41`, which `std::greater<>` sorts in descending order.

**Complexity and edge cases.** `sort`: $O(n \log n)$ comparisons; `find_if`, `count_if`, `accumulate`, `remove_if`: $O(n)$; `erase` of the tail: $O(k)$ for $k$ removed elements. Edge cases: `remove_if` alone does not change `size()`; the three-argument `transform` needs an output range of at least the input size; calling `std::sort` with a comparator that uses `>=` is invalid (Section 4.1).

### 5.2 Function templates, class templates and specialization

**Pseudocode.**

```text
max_of<T>(a, b) returns the larger by operator<
overload max_of(const char*, const char*) compares with strcmp
Stack<T>: push, pop, empty on a vector; kind() = "generic"
full specialization Stack<bool>: bits in an unsigned;
  kind() = "bitmask"
partial specialization Stack<T*>: kind() = "pointer"
describe<T>(x): if constexpr on integral, floating point, other
print results, kinds, and the sizes of two stack types
```

```cpp
#include <cstring>
#include <iostream>
#include <string>
#include <type_traits>
#include <vector>

template <typename T>
const T& max_of(const T& a, const T& b) {
    return (a < b) ? b : a;
}

// Overload (not a specialization) for C strings.
const char* max_of(const char* a, const char* b) {
    return std::strcmp(a, b) < 0 ? b : a;
}

template <typename T>
class Stack {
public:
    void push(const T& x) { data_.push_back(x); }
    T pop() {
        T x = data_.back();
        data_.pop_back();
        return x;
    }
    bool empty() const { return data_.empty(); }
    static const char* kind() { return "generic"; }

private:
    std::vector<T> data_;
};

// Full specialization: store bools in a bitmask.
template <>
class Stack<bool> {
public:
    void push(bool x) {
        bits_ = (bits_ << 1) | (x ? 1u : 0u);
        ++n_;
    }
    bool pop() {
        bool x = bits_ & 1u;
        bits_ >>= 1;
        --n_;
        return x;
    }
    bool empty() const { return n_ == 0; }
    static const char* kind() { return "bitmask"; }

private:
    unsigned bits_ = 0;
    int n_ = 0;
};

// Partial specialization for pointer element types.
template <typename T>
class Stack<T*> {
public:
    void push(T* p) { data_.push_back(p); }
    T* pop() {
        T* p = data_.back();
        data_.pop_back();
        return p;
    }
    bool empty() const { return data_.empty(); }
    static const char* kind() { return "pointer"; }

private:
    std::vector<T*> data_;
};

template <typename T>
std::string describe(const T& x) {
    if constexpr (std::is_integral_v<T>)
        return "integer " + std::to_string(x);
    else if constexpr (std::is_floating_point_v<T>)
        return "real " + std::to_string(x);
    else
        return "other";
}

int main() {
    std::cout << max_of(3, 7) << ' ' << max_of(2.5, 1.5) << ' '
              << max_of<std::string>("pear", "apple") << '\n';
    const char* s1 = "pear";
    const char* s2 = "apple";
    std::cout << max_of(s1, s2) << '\n';

    Stack<int> si;
    si.push(1);
    si.push(2);
    Stack<bool> sb;
    sb.push(true);
    sb.push(false);
    sb.push(true);
    int v = 9;
    Stack<int*> sp;
    sp.push(&v);
    std::cout << Stack<int>::kind() << ' ' << Stack<bool>::kind()
              << ' ' << Stack<int*>::kind() << '\n';
    std::cout << si.pop() << ' ' << sb.pop() << sb.pop()
              << sb.pop() << ' ' << *sp.pop() << '\n';
    std::cout << describe(42) << ", " << describe(3.5) << ", "
              << describe("x") << '\n';
    std::cout << sizeof(Stack<bool>) << ' ' << sizeof(Stack<int>)
              << '\n';
}
```

*Output:*

```text
7 2.5 pear
pear
generic bitmask pointer
2 101 9
integer 42, real 3.500000, other
8 24
```

**Reading the output.** `max_of(3, 7)` deduces `int` and prints 7; `max_of(2.5, 1.5)` prints 2.5; `max_of<std::string>("pear", "apple")` converts both arguments to `std::string` and returns `pear`. The call with two `const char*` variables picks the *non-template overload* and therefore compares the characters with `strcmp`, again giving `pear`; the primary template would have compared pointer values. The three `kind()` lines show the three stack versions selected for `int`, `bool` and `int*`. Popping gives `2` for the int stack; the bool stack stores the bits `1, 0, 1`, and popping reads them back in reverse order of pushing, `101` here because the sequence is palindromic; the pointer stack returns the pointer to `9`. `describe` printed `integer 42`, `real 3.500000` and `other` (for a `const char[2]`): `if constexpr` discards the branches that do not apply, so no run-time test exists. The last line shows the specialization's smaller layout: 8 bytes against 24.

The two classic template failures (sources and compiler messages):

```text
#include <algorithm>
struct P { int x; };
template <typename T>
const T& max_of(const T& a, const T& b) { return a < b ? b : a; }
int main() { P a{1}, b{2}; return max_of(a, b).x; }
```

```text
$ g++ -std=c++20 -c nolt.cpp -o /dev/null
nolt.cpp:4:52: error: no match for 'operator<' (operand types
    are 'const P' and 'const P')
```

```text
#include <algorithm>
#include <list>
int main() {
    std::list<int> l{3, 1, 2};
    std::sort(l.begin(), l.end());
}
```

```text
$ g++ -std=c++20 -c sortlist.cpp -o /dev/null
.../bits/stl_algo.h:1948:50: error: no match for 'operator-'
    (operand types are 'std::_List_iterator<int>' and
    'std::_List_iterator<int>')
```

These are compile-time errors reported *inside* the template or library code: the first because `P` has no `operator<` ($\mathrm{Req}(\mathrm{max\_of}) \not\subseteq \mathrm{Ops}(P)$), the second because `std::sort` computes `last - first`, which a list iterator cannot do (Section 2.8). For a list use `l.sort()`.

**Complexity and edge cases.** All of the above is compile time; at run time each function is $O(1)$. Edge cases: `max_of` returns a *reference*, so binding the result of `max_of(a, b)` with temporaries as arguments dangles after the full expression (Section 9); `Stack<bool>::pop` on an empty stack is undefined (not checked here); specializations must precede the first use.

### 5.3 Variadic templates

**Pseudocode.**

```text
print_rec(head, tail...): print head, ", " if tail is
  non-empty, then recurse
print_rec(): print newline (base case)
sum(xs...) = (xs + ...)
all_positive(xs...) = ((xs > 0) && ...)
print_fold(xs...): comma fold prints each with a space
make<T>(args...) = T(forward<Args>(args)...)
TypeList<Ts...>::size = sizeof...(Ts)
emplace_back with three constructor arguments into a vector
```

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>

// 1. Recursive unpacking (the C++11 way).
void print_rec() {
    std::cout << '\n';
}
template <typename Head, typename... Tail>
void print_rec(const Head& h, const Tail&... t) {
    std::cout << h;
    if (sizeof...(t) > 0) std::cout << ", ";
    print_rec(t...);
}

// 2. Fold expressions (C++17).
template <typename... Ts>
auto sum(Ts... xs) {
    return (xs + ...);
}
template <typename... Ts>
bool all_positive(Ts... xs) {
    return ((xs > 0) && ...);
}
template <typename... Ts>
void print_fold(const Ts&... xs) {
    ((std::cout << xs << ' '), ...);
    std::cout << '\n';
}

// 3. Perfect forwarding of a pack, as emplace_back does.
struct Order {
    std::string id;
    int qty;
    double px;
    Order(std::string i, int q, double p)
        : id(std::move(i)), qty(q), px(p) {}
};

template <typename T, typename... Args>
T make(Args&&... args) {
    return T(std::forward<Args>(args)...);
}

// 4. A pack of types: count and index.
template <typename... Ts>
struct TypeList {
    static constexpr std::size_t size = sizeof...(Ts);
};

int main() {
    print_rec(1, 2.5, "three", 'c');
    print_rec();
    std::cout << sum(1, 2, 3, 4) << ' ' << sum(1.5, 2.5) << '\n';
    std::cout << all_positive(1, 2, 3) << all_positive(1, -2, 3)
              << '\n';
    print_fold("a", 1, 2.5);
    Order o = make<Order>("X1", 100, 99.5);
    std::cout << o.id << ' ' << o.qty << ' ' << o.px << '\n';
    std::cout << TypeList<int, double, char>::size
              << TypeList<>::size << '\n';
    std::vector<Order> book;
    book.emplace_back("Y2", 5, 10.0);
    std::cout << book.size() << ' ' << book[0].id << '\n';
}
```

*Output:*

```text
1, 2.5, three, c

10 4
10
a 1 2.5 
X1 100 99.5
30
1 Y2
```

**Reading the output.** The first line is the recursion printing four arguments of four different types; the empty call prints only a newline (the blank second line). `sum(1, 2, 3, 4)` expands to `1 + (2 + (3 + 4))` $= 10$ and `sum(1.5, 2.5)` $= 4$ (printed as `4`), both with the return type deduced by `auto`. `all_positive` gives `1` then `0` (printed together as `10`). The comma fold printed `a 1 2.5 ` (with a trailing space). `make<Order>("X1", 100, 99.5)` forwarded the three arguments to the constructor, and `TypeList<int, double, char>::size` is 3 and `TypeList<>::size` is 0 (printed together as `30`). The last line shows `emplace_back`, itself a variadic template, constructing an `Order` in place from three arguments.

**Complexity and edge cases.** All unpacking happens at compile time: run-time cost is that of the individual operations. Edge cases: `sum()` with no arguments does not compile (empty fold over `+`); a fold over `&&` of an empty pack is `true`; the recursion version requires the base case to be declared *before* the recursive template.

### 5.4 Iterator categories and invalidation

**Pseudocode.**

```text
category<It>(): look at iterator_traits<It>::iterator_category
  print it for vector, list, forward_list, map, istream_iterator
vector with capacity 4: push a fifth element,
  compare data() before and after
erase all even numbers in a loop, using the iterator
  returned by erase
list: keep an iterator to the third node, erase the second
map: keep an iterator to key 3, insert keys 2 and 4
count steps of a range with a loop and with std::distance
```

```cpp
#include <cstdint>
#include <forward_list>
#include <iostream>
#include <iterator>
#include <list>
#include <map>
#include <sstream>
#include <type_traits>
#include <vector>

template <typename It>
const char* category() {
    using C =
        typename std::iterator_traits<It>::iterator_category;
    if constexpr (std::is_same_v<C,
                                 std::random_access_iterator_tag>)
        return "random_access";
    else if constexpr (std::is_same_v<
                           C, std::bidirectional_iterator_tag>)
        return "bidirectional";
    else if constexpr (std::is_same_v<C,
                                      std::forward_iterator_tag>)
        return "forward";
    else if constexpr (std::is_same_v<C, std::input_iterator_tag>)
        return "input";
    else
        return "other";
}

// Counts the steps std::advance needs: tag dispatch in action.
template <typename It>
int steps(It first, It last) {
    int n = 0;
    for (; first != last; ++first) ++n;
    return n;
}

int main() {
    std::cout << "vector:       "
              << category<std::vector<int>::iterator>() << '\n';
    std::cout << "list:         "
              << category<std::list<int>::iterator>() << '\n';
    std::cout << "forward_list: "
              << category<std::forward_list<int>::iterator>()
              << '\n';
    std::cout << "map:          "
              << category<std::map<int, int>::iterator>() << '\n';
    std::cout << "istream:      "
              << category<std::istream_iterator<int>>() << '\n';

    // Invalidation: vector reallocation moves the elements.
    std::vector<int> v;
    v.reserve(4);
    for (int i = 0; i < 4; ++i) v.push_back(i);
    auto before = reinterpret_cast<std::uintptr_t>(v.data());
    auto cap_before = v.capacity();
    v.push_back(4);  // size 5 > capacity 4: reallocates
    auto after = reinterpret_cast<std::uintptr_t>(v.data());
    std::cout << "vector grew: " << cap_before << " -> "
              << v.capacity() << ", storage moved: "
              << (before != after ? "yes" : "no") << '\n';

    // Erase inside a loop: use the iterator returned by erase.
    std::vector<int> w{1, 2, 3, 4, 5, 6};
    for (auto it = w.begin(); it != w.end();) {
        if (*it % 2 == 0)
            it = w.erase(it);
        else
            ++it;
    }
    for (int x : w) std::cout << x << ' ';
    std::cout << '\n';

    // list: erasing one node leaves other iterators valid.
    std::list<int> l{10, 20, 30};
    auto keep = std::next(l.begin(), 2);
    l.erase(std::next(l.begin()));
    std::cout << "list kept: " << *keep << ", size " << l.size()
              << '\n';

    // map: insertion does not invalidate iterators.
    std::map<int, int> m{{1, 10}, {3, 30}};
    auto mi = m.find(3);
    m[2] = 20;
    m[4] = 40;
    std::cout << "map iterator still valid: " << mi->second
              << '\n';

    std::cout << steps(w.begin(), w.end()) << ' '
              << std::distance(l.begin(), l.end()) << '\n';
}
```

*Output:*

```text
vector:       random_access
list:         bidirectional
forward_list: forward
map:          bidirectional
istream:      input
vector grew: 4 -> 8, storage moved: yes
1 3 5 
list kept: 30, size 2
map iterator still valid: 30
3 2
```

**Reading the output.** The categories match Section 2.8: `vector` random access, `list` and `map` bidirectional, `forward_list` forward, `istream_iterator` input. The vector example shows invalidation without dereferencing a dead iterator (which would be undefined behaviour): the capacity went from 4 to 8 and the address of the storage changed, so *any* iterator, pointer or reference taken before the fifth `push_back` is dangling. The loop with `it = w.erase(it)` correctly leaves `1 3 5`; the version that does `w.erase(it)` and then `++it` is a bug, because the erased iterator is invalid. In the list, erasing the second node did not affect the iterator `keep` to the third (`30`), and in the map the iterator to key 3 survived two insertions. The last line `3 2` shows the length of `w` and of the list.

**Complexity and edge cases.** `distance` is $O(1)$ for the vector's random-access iterators and $O(n)$ for the list (2 steps here). Edge cases: `capacity()` growth (4 to 8) is library specific; erasing while iterating a *map* needs the same `it = m.erase(it)` form; for `deque` the middle insertion invalidates everything (table in Section 2.8).

### 5.5 A custom iterator that works with the standard algorithms

**Pseudocode.**

```text
IotaIter: holds an int v; * returns v; ++ increments v; == compares
  (forward iterator: declares category and the five member typedefs)
my_find_if(first, last, p): for each position, return it if p(*it)
my_copy_if(first, last, out, p): copy elements satisfying p to out
use both on the "range" [10, 20); then std::accumulate,
  std::count_if, std::distance on the same iterators
lower_bound with a counting comparator on 1024 sorted ints
find_if with a counting lambda for value 777
```

```cpp
#include <algorithm>
#include <cstddef>
#include <iostream>
#include <iterator>
#include <numeric>
#include <vector>

// A forward iterator over the integers [lo, hi): a lazy "range".
class IotaIter {
public:
    using iterator_category = std::forward_iterator_tag;
    using value_type = int;
    using difference_type = std::ptrdiff_t;
    using pointer = const int*;
    using reference = int;

    explicit IotaIter(int v = 0) : v_(v) {}
    reference operator*() const { return v_; }
    IotaIter& operator++() {
        ++v_;
        return *this;
    }
    IotaIter operator++(int) {
        IotaIter t = *this;
        ++v_;
        return t;
    }
    friend bool operator==(IotaIter a, IotaIter b) {
        return a.v_ == b.v_;
    }
    friend bool operator!=(IotaIter a, IotaIter b) {
        return a.v_ != b.v_;
    }

private:
    int v_;
};

// A generic algorithm: needs only input iterators.
template <typename It, typename Pred>
It my_find_if(It first, It last, Pred p) {
    for (; first != last; ++first)
        if (p(*first)) return first;
    return last;
}

template <typename In, typename Out, typename Pred>
Out my_copy_if(In first, In last, Out out, Pred p) {
    for (; first != last; ++first)
        if (p(*first)) *out++ = *first;
    return out;
}

struct CountingLess {
    long* count;
    bool operator()(int a, int b) const {
        ++*count;
        return a < b;
    }
};

int main() {
    IotaIter lo(10), hi(20);
    auto f = my_find_if(lo, hi, [](int x) { return x % 7 == 0; });
    std::cout << "first multiple of 7: " << *f << '\n';

    std::vector<int> evens;
    my_copy_if(lo, hi, std::back_inserter(evens),
               [](int x) { return x % 2 == 0; });
    for (int x : evens) std::cout << x << ' ';
    std::cout << '\n';

    // Standard algorithms accept the custom iterator unchanged.
    std::cout << "sum=" << std::accumulate(lo, hi, 0)
              << " count_if="
              << std::count_if(lo, hi,
                               [](int x) { return x > 14; })
              << " distance=" << std::distance(lo, hi) << '\n';

    // Counting comparisons: linear scan versus binary search.
    std::vector<int> sorted(1024);
    std::iota(sorted.begin(), sorted.end(), 0);
    long cmp = 0;
    std::lower_bound(sorted.begin(), sorted.end(), 777,
                     CountingLess{&cmp});
    std::cout << "lower_bound on 1024 items: " << cmp
              << " comparisons\n";
    long calls = 0;
    std::find_if(sorted.begin(), sorted.end(), [&](int x) {
        ++calls;
        return x == 777;
    });
    std::cout << "find_if on 1024 items:     " << calls
              << " predicate calls\n";
}
```

*Output:*

```text
first multiple of 7: 14
10 12 14 16 18 
sum=145 count_if=5 distance=10
lower_bound on 1024 items: 10 comparisons
find_if on 1024 items:     778 predicate calls
```

**Reading the output.** The range $[10, 20)$ never exists in memory: `IotaIter` computes each element on dereference. `my_find_if` stopped at 14, the first multiple of 7 in the range; `my_copy_if` appended the even numbers to a vector through `back_inserter`. The standard algorithms accepted the same iterator unchanged: `accumulate` gave $10 + 11 + \dots + 19 = 145$, `count_if(x > 14)` gave 5 (15 to 19) and `std::distance` gave 10 by incrementing ten times (a forward iterator offers nothing faster). The last two lines confirm Section 4.3: 10 comparisons for `lower_bound` on 1024 items and 778 predicate calls for `find_if` locating index 777.

**Complexity and edge cases.** `my_find_if` and `my_copy_if` are $O(n)$ in the number of iterator increments and predicate calls; they require only input-iterator operations, so they also work on streams. Edge cases: an empty range returns `last` immediately; an iterator that does not declare its five member types (`iterator_category`, `value_type`, `difference_type`, `pointer`, `reference`) will not work with the library's traits; a *forward* iterator must allow multiple passes over the same range (here it does, since it copies a single integer).

### 5.6 Measuring the growth strategy of `std::vector`

**Pseudocode.**

```text
v empty; remember capacity
repeat 1000 times: push_back(i)
  if the capacity changed, print it and count it
print the number of reallocations
w with reserve(1000): repeat the loop; count capacity changes
```

```cpp
#include <iostream>
#include <vector>

int main() {
    std::vector<int> v;
    std::size_t last = v.capacity();
    int reallocs = 0;
    std::cout << "capacity sequence:";
    for (int i = 0; i < 1000; ++i) {
        v.push_back(i);
        if (v.capacity() != last) {
            last = v.capacity();
            ++reallocs;
            std::cout << ' ' << last;
        }
    }
    std::cout << "\nreallocations for 1000 push_back: "
              << reallocs << '\n';

    std::vector<int> w;
    w.reserve(1000);
    reallocs = 0;
    last = w.capacity();
    for (int i = 0; i < 1000; ++i) {
        w.push_back(i);
        if (w.capacity() != last) {
            last = w.capacity();
            ++reallocs;
        }
    }
    std::cout << "with reserve(1000): " << reallocs
              << " reallocations\n";
}
```

*Output:*

```text
capacity sequence: 1 2 4 8 16 32 64 128 256 512 1024
reallocations for 1000 push_back: 11
with reserve(1000): 0 reallocations
```

**Reading the output.** In libstdc++ the capacity doubles: $1, 2, 4, \dots, 1024$, eleven allocations for a thousand pushes (the first allocation copies nothing, the other ten copy $1 + 2 + \dots + 512 = 1023$ elements), exactly as derived in Section 4.2. After `reserve(1000)` the same loop never reallocates, which also keeps every iterator and pointer valid while elements are appended up to that capacity.

**Complexity and edge cases.** Amortised $O(1)$ per push, $O(n)$ for the whole loop. Edge cases: the growth factor is not mandated (MSVC grows by 1.5, libstdc++ by 2); `reserve` does not change `size`; `shrink_to_fit` is a non-binding request.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: Tracing the erase-remove idiom

**Problem.** The vector `v = {3, 8, 2, 8, 5}` must lose every 8. Trace `v.erase(std::remove(v.begin(), v.end(), 8), v.end())` and state the size and contents at each step.

**Given.** `std::remove` shifts the elements that are *not* equal to the value towards the front, preserving their order, and returns an iterator to the new logical end; the elements after it are valid but unspecified.

**Required.** The content after `remove`, the returned position, and the final vector.

**Concept.** Algorithms see only iterators and cannot change a container's size (Section 2.1).

**Approach.** Keep a write position $w$ and scan with a read position $r$: copy $v[r]$ to $v[w]$ if it is not 8, then increment $w$.

**Solution.**

1. Start: $w = 0$. $r = 0$: value 3 is kept, $v[0] = 3$, $w = 1$.
2. $r = 1$: value 8 is skipped; $w$ stays 1.
3. $r = 2$: value 2 is kept, $v[1] = 2$, $w = 2$.
4. $r = 3$: value 8 is skipped.
5. $r = 4$: value 5 is kept, $v[2] = 5$, $w = 3$. The scan ends; the returned iterator is $v.\mathrm{begin}() + 3$.
6. The vector now holds `{3, 2, 5, ?, ?}` with `size() == 5`: the last two positions are unspecified (typically leftovers such as 8 and 5), but still valid objects.
7. `erase(new_end, v.end())` removes positions 3 and 4: $\mathrm{size} = 3$, content `{3, 2, 5}`.

**Answer.** `{3, 2, 5}`, size 3; the number of element moves is at most $n$, one pass.

**Interpretation.** `remove` without `erase` leaves the size unchanged, the commonest STL beginner error. In C++20, `std::erase(v, 8)` (and `std::erase_if`) does both steps in one call.

### Worked Example 2: Is the comparator a valid ordering?

**Problem.** Words `{"pear", "fig", "apple", "kiwi", "plum"}` are to be sorted by length with `comp(a, b) = a.size() < b.size()`. Check the strict weak ordering axioms, find the equivalence classes, and say what order `std::sort` and `std::stable_sort` may return.

**Given.** The five words with lengths $4, 3, 5, 4, 4$.

**Required.** Validity, equivalence classes, possible results.

**Concept.** Strict weak ordering (Sections 2.3 and 4.1).

**Approach.** Reduce the comparator to the integers $\ell(a) = a.\mathrm{size}()$ and use that `<` on integers is a strict weak ordering.

**Solution.**

1. $\mathrm{comp}(a, a) = \ell(a) < \ell(a) = \mathrm{false}$: irreflexive.
2. $\mathrm{comp}(a, b) \Rightarrow \ell(a) < \ell(b) \Rightarrow \lnot(\ell(b) < \ell(a))$: asymmetric.
3. Transitivity of `<` on integers gives transitivity of $\mathrm{comp}$.
4. $a \sim b \iff \ell(a) = \ell(b)$, which is an equivalence relation (so incomparability is transitive).
5. Classes: $\{\text{fig}\}$ (length 3), $\{\text{pear}, \text{kiwi}, \text{plum}\}$ (length 4), $\{\text{apple}\}$ (length 5).
6. `std::sort` guarantees class order but **not** the order inside a class: any of the $3! = 6$ orders of `pear`, `kiwi`, `plum` is a correct result, so the output may differ between library versions. `std::stable_sort` keeps equivalent elements in their original order: `fig, pear, kiwi, plum, apple`.

**Answer.** Valid. `fig`, then the three 4-letter words in any order (original order with `stable_sort`), then `apple`.

**Interpretation.** If a program's output must be reproducible, either use `stable_sort` or add tie-breakers to the comparator (`std::tie(a.size(), a) < std::tie(b.size(), b)`) so that no two distinct elements are equivalent.

### Worked Example 3: Which template or specialization is used?

**Problem.** With the definitions of Program 2, decide for each expression which entity is used or whether it fails to compile.

**Given.** Primary `max_of<T>`, the overload `max_of(const char*, const char*)`; `Stack<T>`, `Stack<bool>`, `Stack<T*>`.

**Required.** A verdict for each line.

**Concept.** Deduction, overload ranking, partial ordering (Sections 2.5, 2.6, 4.4).

**Approach.** For function calls deduce $T$ from every argument and require agreement; for class types test each specialization.

**Solution.**

| Expression | Analysis | Result |
|---|---|---|
| `max_of(3, 7)` | $T$ = `int` from both | template, `int` |
| `max_of(3, 2.5)` | $T$ = `int` and `double`: conflict; the overload does not accept `int` | does not compile |
| `max_of<double>(3, 2.5)` | $T$ given; arguments convert | template, `double` |
| `max_of("ab", "cd")` | arguments are `const char[3]`; template deduces $T$ = `char[3]` (references to arrays) and the overload needs a decay to `const char*`; the template is an *exact* match, the overload needs array-to-pointer conversion, which counts as an exact-match conversion; ranking ties, so the non-template wins | overload with `strcmp` |
| `Stack<bool>` | exact full specialization | bitmask version |
| `Stack<bool*>` | primary and `Stack<T*>` match; `Stack<bool>` does not | pointer version |
| `Stack<const int*>` | `Stack<T*>` with $T$ = `const int` | pointer version |
| `Stack<std::vector<bool>>` | no pattern applies except the primary | generic version |

**Answer.** As in the table: one line does not compile; the string-literal call uses the overload because non-template functions win ties.

**Interpretation.** A call with `const char*` pointers would otherwise compare *addresses*; the overload (not a specialization of the function template) is the standard fix.

### Worked Example 4: Expanding a variadic call

**Problem.** For `sum(1, 2.5, 3)` and `all_positive(4, -1)` of Program 3 give the expansion, the deduced type and the value, and count the instantiations of `print_rec` for `print_rec('a', 2, 3.5)`.

**Given.** `sum(xs...)` returns `(xs + ...)`; `all_positive` returns `((xs > 0) && ...)`; the recursive `print_rec`.

**Required.** Expansions, types, values and instantiation count.

**Concept.** Right fold expansion and recursive instantiation (Sections 2.7 and 4.5).

**Approach.** Substitute the pack into the fold pattern, then apply the usual arithmetic conversions.

**Solution.**

1. `sum(1, 2.5, 3)` with `Ts = int, double, int` expands to `1 + (2.5 + 3)`.
2. Inner: `2.5 + 3`: the `int` converts to `double`, giving the `double` value $5.5$; outer: `1 + 5.5` $= 6.5$, a `double`. The return type deduced by `auto` is `double`.
3. `all_positive(4, -1)` expands to `((4 > 0) && (-1 > 0))` $=$ `true && false` $=$ `false` (the second operand is evaluated, because the first is true).
4. `print_rec('a', 2, 3.5)`: instantiations with 3, 2 and 1 arguments, then the non-template base case with none: $3 + 1 = 4$ functions.
5. Output of the call: `a, 2, 3.5` and a newline.

**Answer.** $6.5$ (`double`); `false`; 4 functions; `a, 2, 3.5`.

**Interpretation.** Types are preserved: an integer summed with a floating-point value promotes to floating point, exactly as in the ordinary expression, which `printf`-style varargs could not do safely.

### Worked Example 5: Invalidation after an erase

**Problem.** `std::vector<int> v{10, 20, 30, 40, 50};` with `auto it = v.begin() + 3;` (pointing at 40). Then `v.erase(v.begin() + 1);`. Is `it` still usable? What does the same sequence mean for a `std::list<int>` with an iterator to 40?

**Given.** Vector erase invalidates iterators at and after the erased position; list erase invalidates only the erased element.

**Required.** Verdicts, and the number of element moves in the vector.

**Concept.** Invalidation from memory layout (Section 4.6).

**Approach.** Locate the erase point relative to `it`, then count shifted elements.

**Solution.**

1. The erased position is index 1; `it` is at index 3, which is *after* it, so the standard declares `it` invalidated.
2. What actually happens: the elements at indices 2, 3, 4 (30, 40, 50) move one place left, so the address that `it` holds now contains 50, a different element; the program is not allowed to rely on this, and a debug library or sanitizer may report it.
3. The number of moves is $n - 1 - k = 5 - 1 - 1 = 3$.
4. For the list, 20's node is unlinked and destroyed; the node holding 40 is untouched and still linked: the iterator to 40 stays valid and refers to 40.
5. Safe vector code obtains a new iterator after the erase, for example `it = v.begin() + 2` (now pointing at 40) or uses the iterator returned by `erase`.

**Answer.** Invalid for the vector (3 moves); valid for the list.

**Interpretation.** Whether code "appears to work" is not evidence of validity; only the standard's rules are.

---

## 7. Comparative Analysis

### 7.1 Ways to pass behaviour to an algorithm

| Aspect | Function pointer | Functor class | Lambda | `std::function` |
|---|---|---|---|---|
| Type visible to the compiler | signature only | yes, named | yes, unnamed | signature only |
| Inlining | rare | yes | yes | no (indirect call) |
| Carries state | no | members | captures | captures inside the wrapper |
| Reuse by name | yes | yes | only if stored | yes |
| Size / allocation | pointer | size of members | size of captures | may allocate on the heap |
| When to choose | C callbacks | reusable, documented comparators | one-off predicates | callbacks of different kinds stored together |

The deciding difference is *when the type is known*: with a lambda or functor the call is resolved at compile time and can be inlined; with `std::function` it is resolved at run time through an indirect call.

### 7.2 Compile-time versus run-time polymorphism

| Aspect | Templates (static) | Virtual functions (dynamic) |
|---|---|---|
| Binding | compile time | run time |
| Speed | inlined, no indirection | indirect call per use |
| Code size | one copy per type | one copy |
| Heterogeneous collection | no (one type per container) | yes (pointers to a base) |
| Requirements | implicit or concepts | base class and overrides |
| Error reporting | at instantiation (long) | at the call (short) |
| Source location | definitions in headers | definitions in `.cpp` possible |

### 7.3 Specialization, overloading and `if constexpr`

| Mechanism | Works for | Decided | Advantage | Limitation |
|---|---|---|---|---|
| Full specialization | class, function | compile time | exact control | function version ignored by overload resolution |
| Partial specialization | class, variable | compile time | pattern matching (`T*`) | not available for functions |
| Overloading | functions | compile time | participates in resolution; preferred when non-template | cannot add a different data layout |
| `if constexpr` | one function body | compile time | one function, branches on traits | all branches must be syntactically valid |

### 7.4 Recursion or fold for a pack

| Aspect | Recursive expansion | Fold expression |
|---|---|---|
| Needs a base case | yes | no (empty pack rules apply) |
| Instantiations for $n$ arguments | $n + 1$ | 1 |
| Operators | any code per step | binary operators and comma |
| Readability | longer | one line |
| Standard | C++11 | C++17 |

### 7.5 Commonly confused operations

| Pair | Difference |
|---|---|
| `remove` and `erase` | `remove` reorders and returns a new end; `erase` changes the size |
| `std::sort` and `list::sort` | the algorithm needs random access; the member sorts nodes and keeps iterators valid |
| `sort` and `stable_sort` | the latter keeps the original order of equivalent elements; $O(n \log n)$ or $O(n \log^2 n)$ with no extra memory |
| `size()` and `capacity()` | elements stored versus elements that fit without reallocating |
| `reserve(n)` and `resize(n)` | capacity only versus creating elements |
| `begin()` / `end()` | first element / one past the last (never dereferenced) |
| `it++` and `++it` | post-increment returns a copy, so `++it` is never slower |
| `find` and `lower_bound` | linear on any range versus logarithmic on a sorted range |
| `std::vector<int>::iterator` and `int*` | different types (both random access); pointers also serve as iterators |
| `specialization` and `overload` | a specialization is chosen *after* the primary template wins resolution; an overload competes directly |

---

## 8. Real-World Applications and Case Studies

The scenarios are illustrative workflows built from this note's techniques.

### 8.1 Case study: summarising a batch of trades with algorithms

A risk report receives a vector of `Trade` records. With three standard algorithms and three lambdas it filters out small trades (`remove_if` plus `erase`), orders the rest by notional with `sort`, and totals the exposure with `accumulate`, as in Program 1. *Why the STL:* each step is named, tested and has a known cost, so the report is $O(n \log n)$ overall and the reviewer can check intent at a glance. *Limitations:* the three passes touch the data three times, which matters for very large vectors; fused loops or ranges (topic 8) can reduce that.

### 8.2 Case study: a generic factory and logger with variadic templates

A service creates many kinds of objects (orders, quotes, events) with different constructor arguments. A `make<T>(args...)` helper forwards any argument list to the constructor with `std::forward`, as `std::make_unique` and `emplace_back` do, so no type needs its own factory and no argument is copied unnecessarily. A `log(args...)` function with a comma fold writes any number of values of any printable types. *Benefits:* type-safe and fast. *Limitations:* long compile errors when an argument cannot be converted, and each distinct argument list produces a new instantiation (code size).

### 8.3 Case study: making a custom sequence work with the standard algorithms

A numerical library stores a series in a compact custom structure. By giving it `begin()` and `end()` that return an iterator class with the five member types and the operations of a forward (or random-access) iterator, the type becomes usable with `std::accumulate`, `std::count_if`, `std::find_if` and (for random access) `std::sort`, without writing any of those algorithms again, exactly as `IotaIter` worked in Program 5. *Benefits:* reuse and uniformity. *Limitations:* the iterator must follow the category contracts and the invalidation rules must be documented for users.

### 8.4 Case study: a custom key in a hash container

To use a user-defined `Instrument` type as the key of `std::unordered_map`, the program specializes `std::hash<Instrument>` (a full specialization of a standard class template) and supplies `operator==`. This is the standard sanctioned case of specializing something in `namespace std`. The same idea applies to `std::less<>` for ordered containers, or to providing a comparator type as the third template argument of `std::map`. *Benefits:* the container works unchanged with the new type. *Limitations:* a poor hash function degrades average $O(1)$ lookups towards $O(n)$, and the equality and hash must agree (equal keys must hash equally).

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** *Calling `std::remove` or `std::remove_if` and expecting the container to shrink.* The algorithm cannot change the size; it only moves the kept elements forward and returns the new end. Without `v.erase(new_end, v.end())` the "removed" values are still counted by `size()` (Section 6, Worked Example 1). Use the erase-remove idiom or, in C++20, `std::erase_if(v, pred)`.

> **Watch Out:** *A comparator with `<=` or `>=`, or one that is not consistent.* A strict weak ordering requires `comp(a, a) == false`. With `<=` the algorithms may loop past the ends of the range or crash, usually only on inputs with many equal elements, so the bug survives small tests. Use `<` or `>`; for several keys use `std::tie`.

> **Watch Out:** *Relying on a stateful functor to be modified by an algorithm.* Algorithms copy their function-object argument, so a counter in a functor passed by value is unchanged in the caller (Program 1: `calls=0`). Pass `std::ref(f)`, capture by reference in a lambda, or use the return value of `std::for_each`. Equally, never let a predicate's *answer* depend on how often it has been called.

> **Watch Out:** *Using an iterator, pointer or reference after the container changed.* `push_back`, `insert`, `erase` and `reserve` can invalidate them (Section 2.8 tables); the bug appears only when a reallocation happens, so it may pass tests and fail in production. Re-obtain iterators after modification, use the iterator returned by `erase` and `insert`, or reserve capacity first. AddressSanitizer reports the vector case as a heap-use-after-free.

> **Watch Out:** *Putting a template's definition in a `.cpp` file.* The declaration in the header compiles and the program links only for instantiations that the `.cpp` itself creates; any other use gives `undefined reference to ...` (a link error, not a compile error). Place template definitions in the header, or explicitly instantiate the few types you support.

> **Watch Out:** *Trying to "specialize" a function template where an overload is meant (or the reverse).* Function templates cannot be partially specialized, and a full specialization does not take part in overload resolution, so the call may choose the primary template and ignore your specialization. Provide a non-template overload (as `max_of(const char*, const char*)`) or use `if constexpr` or a class template with a static member function.

> **Watch Out:** *Returning a reference to a temporary from a template such as `const T& max_of(const T&, const T&)`.* `const auto& m = max_of(std::string("a"), std::string("b"));` binds `m` to a temporary that is destroyed at the end of the full expression, so `m` dangles. Return by value when the arguments may be temporaries, or copy the result immediately. The same trap applies to `std::min` and `std::max`.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Definition and short answer).** Name the main components of the STL, state the role of each, and explain why algorithms do not take containers as arguments.

*Solution.* **Containers** own and organise elements; **iterators** designate positions and give uniform access; **algorithms** perform computations on iterator ranges; **function objects** customise algorithms; adaptors change interfaces and allocators supply memory. Algorithms take a pair of iterators $[\mathrm{first}, \mathrm{last})$ rather than a container for two reasons: one algorithm then works for every container whose iterators offer the required operations (the count of implementations is $N + M$ instead of $N \cdot M$), and the same algorithm can work on a *part* of a container, on an array through pointers, or on a stream. The price is that algorithms cannot change the container's size (hence the erase-remove idiom). *Why this is correct:* it is the design stated in Section 2.1.

**Question 2 (Numerical, derivation).** A `std::vector<int>` starts empty with capacity doubling from 1. For 100 calls of `push_back`, find the capacities at which it reallocates, the total number of element copies caused by reallocation, and verify the amortised bound.

*Solution.* Reallocations happen when the size equals the capacity and one more element arrives: capacities $1 \to 2 \to 4 \to 8 \to 16 \to 32 \to 64 \to 128$. The size reaches 65 when the capacity changes from 64 to 128, which is before the 100th push, so the final capacity is 128 (the allocations are for capacities 1, 2, 4, 8, 16, 32, 64, 128: eight in total). The copies are $1 + 2 + 4 + 8 + 16 + 32 + 64 = 127$ (the first allocation copies nothing). By Section 4.2 the bound is $< 2n = 200$, and $127 < 200$ holds. The total cost is $100 + 127 = 227 < 3n = 300$, so the amortised cost is $2.27 < 3$ units per push. With `reserve(100)` first there is one allocation and no copies.

**Question 3 (Variadic template).** Write a variadic function template `all_equal(x, ys...)` that returns `true` iff every element of `ys` equals `x`, using a fold expression, and trace it for `all_equal(2, 2, 2)` and `all_equal(2, 2, 3)`.

*Solution.*

```text
template <typename T, typename... Ts>
bool all_equal(const T& x, const Ts&... ys) {
    return ((ys == x) && ...);
}
```

The unary right fold over `&&` expands for `all_equal(2, 2, 2)` (so `ys` = 2, 2) to `(2 == 2) && (2 == 2)` $=$ `true`. For `all_equal(2, 2, 3)` it expands to `(2 == 2) && (3 == 2)` $=$ `true && false` $=$ `false`. With *no* `ys` the fold over `&&` of an empty pack is `true` (a valid case, since an empty pack is allowed for `&&`), which is the correct answer for "all of nothing are equal to `x`". *Why correct:* the pattern `(ys == x)` is repeated per element and combined by the fold operator, as in Section 2.7.

**Question 4 (Reasoning about categories).** Why does `std::advance(it, 3)` take constant time for a `std::vector` iterator but three steps for a `std::list` iterator? Sketch how the library chooses between them and say what `std::distance` does for the two.

*Solution.* A vector iterator is random access, so `it + 3` is one pointer addition; a list iterator is only bidirectional, so the implementation must apply `++` three times. The library selects the implementation at compile time by **tag dispatch**: `std::advance` calls an internal helper overloaded on the *type* `typename std::iterator_traits<It>::iterator_category()`; the overload taking `random_access_iterator_tag` performs `it += n`, the one for `bidirectional_iterator_tag` loops (also in the negative direction), and the one for `input_iterator_tag` loops forward only. Because the tags form an inheritance chain, a forward iterator selects the input overload if no better match exists. `std::distance` follows the same pattern: `last - first` in $O(1)$ for random access, otherwise a counting loop in $O(n)$ (Program 4 counted 2 steps for the list). *Why correct:* the cost difference is a consequence of the iterator category (Section 2.8).

**Question 5 (Comparator analysis).** A `std::set<int, Cmp>` uses `Cmp(a, b) = std::abs(a) < std::abs(b)`. Is `Cmp` a strict weak ordering? What do `s.insert(3); s.insert(-3); s.insert(-5);` leave in the set and in which order?

*Solution.* $\mathrm{Cmp}(a, b) = \mathrm{abs}(a) < \mathrm{abs}(b)$ compares the integers $|a|$ with `<`, so irreflexivity, asymmetry and transitivity follow from those of `<` on integers; equivalence is "same absolute value", which is transitive. So it is a strict weak ordering with equivalence classes $\{3, -3\}$, $\{5, -5\}$ and so on. The set stores one element per class: `insert(3)` adds 3; `insert(-3)` finds an equivalent element (neither $|-3| < |3|$ nor $|3| < |-3|$), so it is *rejected*; `insert(-5)` is a new class and is added after 3. The set holds `{3, -5}` in iteration order $3, -5$ (by absolute value). *Why correct:* associative containers use equivalence, not `==`, to detect duplicates (Section 4.1).

**Question 6 (Function objects and copying).** Given `struct Sum { int total = 0; void operator()(int x) { total += x; } };` and `std::vector<int> v{1, 2, 3, 4};`, explain why `Sum s; std::for_each(v.begin(), v.end(), s);` leaves `s.total == 0` and show two ways to obtain 10.

*Solution.* `for_each` takes its function object by value, so it modifies and discards a copy; the original `s` is unchanged. Two repairs: (1) use the return value: `Sum r = std::for_each(v.begin(), v.end(), Sum{}); r.total` is $1 + 2 + 3 + 4 = 10$, because `for_each` returns the functor it worked on (guaranteed by the standard); (2) pass a reference wrapper: `std::for_each(v.begin(), v.end(), std::ref(s));` makes the algorithm call the original `s`, giving `s.total == 10`. (A lambda capturing `total` by reference works as well.) For `std::count_if` the functor's return value is the count, not the functor, so option (1) is not available there, which is why Program 1 needed `std::ref`.

---

## 11. Independent Practice Questions

1. A `std::vector<std::string>` holds $10^6$ names sorted alphabetically. For each task choose the most suitable standard algorithm and give its number of comparisons in terms of $n$: (a) test whether "Patel" is present; (b) find the position of the first name not less than "M"; (c) count how many names equal "Smith". Explain why `std::find` is a poor choice for all three, and what changes if the names were stored in a `std::list`.

2. Each reallocation of a vector costs a fixed overhead of 200 ns plus 2 ns per element copied. Estimate the total reallocation cost of $10^6$ calls to `push_back` into an initially empty vector with capacity doubling from 1, state the number of reallocations, and compare it with calling `reserve(1000000)` once before the loop.

3. Write a variadic function template `min_of` that returns the smallest of one or more arguments of possibly different arithmetic types, with the return type `std::common_type_t<Ts...>`. Give two implementations (recursive and fold-based) and state the type and value of `min_of(3, 2.5, 'a')`.

4. Define a primary template `Name<T>` whose static function `v()` returns `"other"`, and specializations that return `"int"` for `int`, `"ptr"` for `T*`, `"vec"` for `std::vector<T>` and `"const"` for `const T`. Predict, with reasons, what `v()` returns for `Name<int>`, `Name<int*>`, `Name<const int>`, `Name<std::vector<int>*>`, `Name<const int*>` and `Name<char[4]>`, and say which of the six could be ambiguous.

5. For each fragment state which iterators, pointers or references are invalidated and whether the program is correct; give a repaired version where it is not. (a) `auto it = v.begin() + 2; v.insert(v.begin(), 0); std::cout << *it;` for a vector `v` with `v.size() == v.capacity()`. (b) `int& r = d[1]; d.push_back(7); std::cout << r;` for a `std::deque<int> d`. (c) `auto& x = m[1]; for (int k = 2; k < 1000; ++k) m[k] = k; std::cout << x;` for a `std::unordered_map<int, int> m`. (d) `for (auto it = v.begin(); it != v.end(); ++it) if (*it == 0) v.erase(it);` for a vector `v`.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Definition |
|---|---|
| STL | generic library of containers, iterators, algorithms and function objects |
| Range | half-open pair $[\mathrm{first}, \mathrm{last})$ of iterators |
| Iterator | pointer-like object designating a position in a sequence |
| Function object | object with `operator()`; lambdas create them |
| Predicate | callable returning `bool`; unary or binary |
| Strict weak ordering | irreflexive, asymmetric, transitive, with transitive equivalence |
| Template | parameterised definition instantiated by the compiler |
| Specialization | alternative implementation of a template for given arguments |
| Parameter pack | zero or more template or function arguments (`typename... Ts`, `Ts... xs`) |
| Invalidation | an operation that makes an iterator, pointer or reference unusable |

### 12.2 Rules and formulas

| Rule | Statement |
|---|---|
| Implementations needed | $N + M$ with iterators instead of $N \cdot M$ |
| Accumulate | $((\mathrm{init} \oplus a_1) \oplus a_2) \dots \oplus a_n$ |
| Vector doubling | copies $= 2c_\ell - 1 < 2n$; amortised cost $< 3$ per push |
| Binary search | $\lceil \log_2 (n + 1) \rceil$ comparisons or fewer; linear: up to $n$ |
| Advance cost | $O(1)$ random access, $O(n)$ otherwise |
| Right fold | $(p\ \mathrm{op}\ \dots) \mapsto p_1\ \mathrm{op}\ (p_2\ \mathrm{op}\ (\dots\ \mathrm{op}\ p_n))$ |
| Recursive pack | $n$ arguments give $n + 1$ instantiations |
| Specialization choice | most specialized matching candidate (full > partial > primary) |

Legend: $N$ algorithms, $M$ containers, $a_i$ elements, $\oplus$ the operation, $c_\ell$ the last capacity before the final push, $n$ number of elements, $p_i$ pack elements.

### 12.3 Iterator categories and invalidation

| Container | Category | After insert | After erase(it) |
|---|---|---|---|
| `vector`, `string` | random access (contiguous) | all if reallocated, else at and after | at and after |
| `deque` | random access | ends: iterators, not references; middle: all | middle: all |
| `list`, `forward_list` | bidirectional, forward | none | erased only |
| `set`, `map` | bidirectional | none | erased only |
| `unordered_*` | forward | rehash: iterators (not references) | erased only |

### 12.4 Algorithm and function object checklist

- Pass `<` comparators, never `<=`; use `std::tie` for several keys.
- `remove` and `remove_if` need `erase` (or `std::erase_if` in C++20).
- Algorithms copy callables: use `std::ref` or the return value of `for_each`.
- `sort` needs random access; `list` has its own `sort`.
- Prefer lambdas to `std::bind`; use `std::function` only to store different callables in one type.
- `std::less<>` (transparent) and `std::greater<>` avoid naming the element type.

### 12.5 Template checklist

- Definitions of templates go in headers.
- Deduction requires all arguments to agree; give the type explicitly otherwise.
- Function templates: overload instead of partial specialization; non-template overloads win ties.
- Class templates: full specialization `template <>`, partial specialization `template <typename T> class X<T*>`.
- `if constexpr` branches on traits inside one function.
- Packs: `sizeof...`, expansion `f(args)...`, fold `(args op ...)`, forwarding `std::forward<Args>(args)...`.

### 12.6 Common traps

- `remove` without `erase`; `<=` comparators; copied functors; invalid iterators after `push_back` or `erase`; templates in `.cpp`; specialization of function templates; references to temporaries returned from `max_of`.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and related topics.** Topic 1 (functions, lambdas), topic 2 (operator overloading, needed for comparison and call operators), topic 3 (pointers, the ancestor of iterators), topic 4 (move semantics, perfect forwarding, concepts, ranges), topic 5 (sanitizers that detect invalidation bugs). Next: topic 7 (each container's interface, cost and invalidation in detail), topic 8 (the algorithm catalogue and iterator adaptors), topic 9 (complexity analysis) and topic 10 (cache locality, which explains why `vector` beats `list` in practice).

**Established references.**

- Bjarne Stroustrup, *The C++ Programming Language* and *A Tour of C++*: chapters on the standard library and templates.
- Scott Meyers, *Effective STL*: item-by-item guidance on containers, iterators, algorithms and function objects (written for C++98, still valuable for the reasoning).
- David Vandevoorde, Nicolai Josuttis, Douglas Gregor, *C++ Templates: The Complete Guide*: deduction, specialization, variadic templates.
- Alexander Stepanov and Paul McJones, *Elements of Programming*: the mathematical basis of generic programming.
- The ISO C++ standard (library clauses on containers, iterators, algorithms, function objects) and the reference documentation at cppreference.com for the exact complexity and invalidation tables.

**Optional advanced material (not part of this topic's syllabus).** Concepts-based constraints for your own templates, C++20 ranges and views *(topic 8)*, execution policies for parallel algorithms (`std::execution::par`) *(supplementary)*, template metaprogramming and `constexpr` programming, and the allocator model *(supplementary)*.

**How this connects.** The iterator categories explain which algorithm may be used with which container; the invalidation rules explain the correctness of every loop that modifies a container; the template mechanisms explain how the library is written and how its error messages arise; and function objects are the means by which every later topic (algorithms, concurrency, ranges) takes behaviour as an argument.
