# Pointers and Memory Management

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** Every object lives somewhere in memory, and a pointer is simply the address of that somewhere. C++ lets you hold, add to, store and lose addresses, which is what makes it fast and what makes it dangerous. Memory management is the discipline of answering three questions for every object: *where does it live*, *who is responsible for ending its life*, and *who may still refer to it afterwards*. Modern C++ answers them with scope-bound lifetimes (RAII) and smart pointers, so that raw `new` and `delete` almost disappear from application code, but you must understand the raw machinery to understand why the safe tools are designed as they are.

**Scope.** This is topic 3 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the seventeen bullets of "Pointers and Memory Management". It builds on topic 1 (types, references, functions, conversions) and topic 2 (constructors, destructors, the rule of five, `explicit`). Move semantics in depth (topic 4), templates and containers (topics 6 and 7) and concurrency-related ownership (Phase 3) appear only as forward references. All programs target C++20 and were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, x86-64 Linux); sizes and layouts are those of that platform.

---

## 1. Introduction and Overview

**What the topic is about.** Where objects live (stack, heap, static storage); raw pointers, references and pointer arithmetic; `const` applied to pointers; lvalue and rvalue references; manual allocation with `new` and `delete`; the classical failures (leaks, dangling pointers and references, buffer overflows, undefined behaviour); alignment and padding; and the modern remedies: RAII, `unique_ptr`, `shared_ptr`, `weak_ptr`, `make_unique`, `make_shared`, explicit ownership models, the cycle problem and custom deleters.

**Why it matters.** Memory errors are the largest single source of crashes and security vulnerabilities in C and C++ programs. A trading gateway that leaks a few bytes per message eventually stops; one that reads past the end of a buffer can corrupt orders or be exploited. At the same time, latency-critical code needs precise control over allocation, so the language cannot simply hide memory. Knowing the model lets you choose where objects live and prove who frees them.

**Problem addressed.** Raw pointers do not say whether they own what they point to, whether the pointee is still alive, or how many elements follow it. Manual `new`/`delete` pairs break under early returns and exceptions. The topic replaces implicit conventions with types that state ownership and with scope-bound release.

**Relevance within the roadmap.** Topic 4 (move semantics, perfect forwarding) is the mechanism behind `unique_ptr` transfer; topics 6 and 7 (templates, STL containers and allocators) are built on the same allocation and alignment rules; Phase 2 (order book, memory pools, ring buffers) and Phase 3 (lock-free structures, `shared_ptr` across threads) depend on ownership discipline; the sanitizers and debugging topics find the errors catalogued here.

**Prerequisites.** Topic 1 (types, references, conversions, functions) and topic 2 (constructors, destructors, copy and move operations, `explicit`, rule of zero, three and five).

**Overview of the components.**

```mermaid
flowchart TD
    A["Pointers and memory management"] --> B["Where objects live"]
    A --> C["Referring to objects"]
    A --> D["Things that go wrong"]
    A --> E["Safe ownership"]
    B --> B1["Storage durations<br/>alignment and padding"]
    C --> C1["Pointers, references<br/>arithmetic, const forms<br/>lvalue and rvalue refs"]
    D --> D1["Leaks, dangling<br/>overflow, undefined behaviour"]
    E --> E1["new and delete, RAII<br/>smart pointers, deleters<br/>ownership, cycles"]
```

*Figure 1. Topic hierarchy. The seventeen bullets group into four themes: where objects live, how they are referred to, what can go wrong, and how to make ownership safe.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Stack, heap, static and automatic storage

**Definition.** The **storage duration** of an object states when its memory is obtained and released. C++ has four: **automatic** (a local variable, released at the end of its block), **static** (a global, namespace-scope or `static` variable, lives for the whole program), **dynamic** (obtained by `new`, lives until `delete`) and **thread** (`thread_local`, one per thread). Informally, automatic objects live on the **stack** and dynamic objects on the **heap** (free store); static objects live in the program's data segments.

**Intuition.** The stack is a pile of plates: you add and remove only at the top, so it is very fast but strictly nested. The heap is a warehouse: you can ask for a box of any size at any time and keep it as long as you like, but a clerk (the allocator) must find space for it and you must hand it back yourself. Static storage is the building itself: it exists before you arrive and after you leave.

**Purpose and significance.** The choice decides lifetime, speed and size limits. Stack allocation is a pointer bump and is released automatically; heap allocation costs a search and a bookkeeping header and can fail; static data survives all calls but is shared and must be initialised once.

**Detailed explanation.** Each function call pushes a **stack frame** holding its parameters, locals and return address; leaving the function pops it, so a local object is destroyed exactly when the frame disappears. Stack space is small (typically 1 to 8 MiB), so large arrays and unbounded recursion belong elsewhere. The heap is managed by the runtime allocator behind `new` and `malloc`; blocks may be released in any order, which can fragment memory. Static objects are initialised before `main` (constant initialisation) or at first use for function-local statics, and destroyed in reverse order at exit. A function-local `static` has *static* duration but *local* scope (Program 1, function `tick`). Objects that are members of other objects take the storage duration of their owner.

**Types and classifications.**

| Duration | Created | Destroyed | Where (typical) | Example |
|---|---|---|---|---|
| Automatic | declaration reached | end of block | stack | `int x = 1;` |
| Static | before `main` or at first use | program exit | data segment | `int g;`, `static int n;` |
| Dynamic | `new` | `delete` (by the programmer) | heap | `new int(5)` |
| Thread | thread start | thread end | thread-local area | `thread_local int t;` |
| Temporary | evaluation of the expression | end of the full expression | stack | `f(Widget(3))` |

**Formulation.** Lifetimes of automatic objects nest: if $A$ is declared before $B$ in one block, then $\text{birth}(A)<\text{birth}(B)<\text{death}(B)<\text{death}(A)$. *Legend:* birth is the time the declaration is executed and death is the end of the block. *Meaning:* stack discipline (last in, first out). *Reasoning:* the frame is a contiguous region freed from the top. *Assumptions:* no dynamic objects. *Use:* predicting destruction order and spotting references that outlive their frame. *Example:* in Program 1, `tick()` prints `11 21 31`: the static `calls` counts $1,2,3$ while the automatic `fresh` is $1$ every call.

**Short example.**

```cpp
int g = 1;                     // static
void f() {
    int a = 2;                 // automatic (stack)
    static int s = 3;          // static, local scope
    int* h = new int(4);       // *h is dynamic (heap)
    delete h;                  // h itself is automatic
}
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Static["Static storage"]
        G["g, s"]
    end
    subgraph Stack["Stack: grows per call"]
        F["frame of f: a, h"]
    end
    subgraph Heap["Heap: any order"]
        H["int 4"]
    end
    F -->|"h holds the address"| H
```

*Figure 2. The three regions used by the short example: `g` and `s` in static storage, `a` and the pointer `h` on the stack, and the `int` that `h` points to on the heap. Note that the pointer variable and the object it points to can have different storage durations.*

**Practical relevance.** Large buffers (order books, ring buffers) are allocated once on the heap or in static storage at start-up so that the trading path never allocates; small short-lived objects stay automatic; function-local statics give thread-safe lazy initialisation of singletons.

### 2.2 Raw pointers and references

**Definition.** A **pointer** is an object whose value is the address of another object (or of a function), written `T*`. The address-of operator `&x` produces a pointer to `x`; the dereference operator `*p` yields the object. A **reference** is an alias for an existing object, written `T&`; it must be bound when created and cannot be reseated. The **null pointer** `nullptr` points to nothing.

**Intuition.** A pointer is a street address written on a slip of paper: you can copy the slip, change what it says, or leave it blank (null). A reference is a second name for the same person: once given, it always means that person.

**Purpose and significance.** Pointers allow indirection (linked structures, optional objects, arrays, run-time polymorphism, memory you obtain at run time). References give the syntax of ordinary variables with the efficiency of an address, so they are the normal way to pass large objects without copying.

**Detailed explanation.** A pointer is itself an object with its own size (8 bytes on this platform) and can be copied, reassigned, null, or uninitialised (an uninitialised local pointer holds garbage and is dangerous). Dereferencing `nullptr` is undefined behaviour. A reference is not an object that you can take the address of: `&r` yields the address of the referent. In practice a reference is implemented as an address, but the language guarantees it is never null and never rebinds. Pointers to pointers (`int**`) add one more level. Use `nullptr`, never `0` or `NULL`, for the null pointer so that overload resolution picks the pointer overload.

**Types and classifications.**

| | Pointer `T*` | Reference `T&` |
|---|---|---|
| Can be null | yes (`nullptr`) | no |
| Can be reseated | yes | no |
| Must be initialised | not required (but should be) | yes |
| Arithmetic | yes | no |
| Own address | `&p` is a `T**` | `&r` is the address of the referent |
| Typical use | optional, reseatable, array position, owning handle (legacy) | parameters, return values, aliases |

**Formulation.** For a pointer $p$ to an object $x$ of type $T$: $p=\&x\Rightarrow *p\equiv x$, and for a reference $r$ bound to $x$: $\&r=\&x$. *Legend:* $\&$ address-of, $*$ dereference. *Meaning:* dereference inverts address-of. *Reasoning:* the pointer value is the address, so reading through it reaches the same object. *Assumptions:* $p$ points to a live object. *Use:* reading and writing through an indirection. *Example:* Program 1: `r = 11; *p += 1;` change `x` from $10$ to $12$; after `p = &y` the line `r += 1` still changes `x` (to $13$) while `*p` is `50`.

**Short example.**

```cpp
int x = 10, y = 50;
int& r = x;      // r is another name for x
int* p = &x;     // p holds the address of x
*p = 11;         // x is 11
p = &y;          // p now points to y; r still means x
```

**Visual representation.**

```mermaid
flowchart LR
    p["pointer p<br/>holds address of y"] --> y["y = 50"]
    r["reference r<br/>alias, same object"] -.-> x["x = 12"]
```

*Figure 3. After `p = &y`, the pointer follows `y` while the reference stays bound to `x` for ever. A solid arrow is a stored address that can change; the dotted line is a fixed alias.*

**Practical relevance.** Pass by `const T&` for read-only access to large objects; use a pointer for an optional parameter or when rebinding is needed; return references to long-lived objects only.

### 2.3 Pointer arithmetic and arrays

**Definition.** An **array** `T a[N]` is a contiguous sequence of $N$ objects of type $T$. **Pointer arithmetic** allows `p + k`, `p - k`, `++p` and `p - q` on pointers into the same array: adding $k$ moves the pointer by $k$ *elements* (not bytes). In most expressions an array **decays** to a pointer to its first element.

**Intuition.** Imagine a row of identical lockers. A pointer is "the locker I am standing at"; `p + 3` is "three lockers to the right". The step is the locker width, so the compiler multiplies by the element size for you.

**Purpose and significance.** Arithmetic gives direct traversal of contiguous data, the basis of iterators, `std::vector`, C strings and low-level buffers.

**Detailed explanation.** The rule $a[i]\equiv *(a+i)$ is a definition, which is why `a[2]` and `2[a]` are the same. Subtracting two pointers into the same array gives a signed count of elements (`std::ptrdiff_t`). A pointer may point one past the last element (the *end pointer*), but must not be dereferenced there; forming any other pointer outside the array, or comparing pointers from different arrays, is undefined. When an array is passed to a function it decays to `T*` and the size is lost: `sizeof` of the parameter is the size of a pointer (Program 1: `sizeof(a)` is $20$ in `main` but $8$ inside `ptr_size`). Therefore pass `(pointer, count)`, a pair of pointers, or `std::span`. Multi-dimensional arrays are arrays of arrays, stored row by row.

**Types and classifications.**

| Operation | Meaning | Result type | Valid when |
|---|---|---|---|
| `p + k`, `p - k` | move by $k$ elements | `T*` | stays within $[a, a+N]$ |
| `p - q` | elements between | `ptrdiff_t` | same array |
| `p < q`, `p == q` | position comparison | `bool` | same array (or `==` with null) |
| `*p`, `p[k]` | element access | `T&` | strictly inside $[a, a+N)$ |
| `++p`, `p++` | advance by one | `T*` | result at most one past the end |

**Formulation.** $\text{addr}(p+k)=\text{addr}(p)+k\cdot\mathrm{sizeof}(T)$ and $p-q=(\text{addr}(p)-\text{addr}(q))/\mathrm{sizeof}(T)$. *Legend:* $\text{addr}$ the numeric address, $k$ an integer. *Meaning:* arithmetic is scaled by the element size. *Reasoning:* the type of the pointer tells the compiler the element width. *Assumptions:* both pointers in one array. *Use:* loops over buffers, ranges `[first, last)`. *Example:* with `int a[5]` and `q = a + 2`, `q + 1` is $4$ bytes after `q` and `q - a` is $2$ (Program 1: `*q` is `30`, `*(q+1)` is `40`, `q[-1]` is `20`, `q - a` is `2`, `&a[4] - &a[1]` is `3`).

**Short example.**

```cpp
int a[5] = {10, 20, 30, 40, 50};
int* q = a + 2;               // points to 30
int next = *(q + 1);          // 40
long between = &a[4] - &a[1]; // 3 elements
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Arr["int a[5]"]
        a0["a[0]=10"] --- a1["a[1]=20"] --- a2["a[2]=30"] --- a3["a[3]=40"] --- a4["a[4]=50"] --- e["one past end"]
    end
    q["q = a + 2"] --> a2
```

*Figure 4. Elements are adjacent. The pointer `q` addresses `a[2]`; `q + 1` is the next box, and the box labelled "one past end" may be compared against but never dereferenced.*

**Practical relevance.** Byte-level parsing of network messages, ring buffers, and the `[begin, end)` convention of every standard algorithm all rest on pointer arithmetic.

### 2.4 Const pointers and pointers to const

**Definition.** `const` can qualify the pointee, the pointer, or both. **Pointer to const** (`const T*` or `T const*`): the object cannot be modified through this pointer. **Const pointer** (`T* const`): the pointer cannot be reseated, but the object can be modified. **Const pointer to const** (`const T* const`): neither.

**Intuition.** Read declarations from the name outward: in `const int* p` "p is a pointer to an int that is const"; in `int* const p` "p is a const pointer to an int". The `const` binds to what is on its left (or to the type on its right when it comes first).

**Purpose and significance.** It documents and enforces intent: a function that only reads takes `const T*`; a handle that must always refer to the same object is `T* const`. Violations become compile-time errors instead of run-time bugs.

**Detailed explanation.** A conversion that *adds* `const` at the first level is implicit (`int*` to `const int*`); removing it needs `const_cast` and is undefined behaviour if the object was originally defined `const` and you write through it. At deeper levels, `int**` does not convert to `const int**`, because that would allow storing a `const int*` where an `int*` is expected and then modifying a const object. Constness is **shallow**: a `const` pointer member does not make the pointee const. A `const` object (top-level `const int x`) may be placed in read-only memory.

**Types and classifications.**

| Declaration | Reseat pointer | Modify pointee | Reading it |
|---|---|---|---|
| `int* p` | yes | yes | pointer to int |
| `const int* p` | yes | no | pointer to const int |
| `int* const p` | no | yes | const pointer to int |
| `const int* const p` | no | no | const pointer to const int |
| `const int& r` | n/a | no | reference to const int |

**Formulation.** Qualification conversion: $T^*\to(\text{const }T)^*$ is allowed; $(\text{const }T)^*\to T^*$ is not. *Legend:* $T$ any type. *Meaning:* you may promise more, never less. *Reasoning:* a read-only view of a writable object is harmless; a writable view of a read-only object is not. *Assumptions:* single level. *Use:* designing function parameters. *Example:* Program 2 checks with `static_assert` that `p1` can be reseated but `*p1` cannot be assigned, `p2` cannot be reseated but `*p2 = 5` works, and `p3` allows neither; at the end `a` is $5$, `*p1` is $1$ and `*p3` is $5$.

**Short example.**

```cpp
int a = 1, b = 2;
const int* p = &a;    // *p = 3;  is an error
p = &b;               // fine: p may point elsewhere
int* const q = &a;    // q = &b;  is an error
*q = 3;               // fine: a is now 3
```

**Visual representation.**

```mermaid
flowchart TD
    A["Where is const?"] --> B{"Left of the star"}
    A --> C{"Right of the star"}
    B --> B1["pointee is read-only<br/>pointer may move"]
    C --> C1["pointer is fixed<br/>pointee may change"]
```

*Figure 5. Reading rule: `const` to the left of `*` freezes the pointee, `const` to the right of `*` freezes the pointer; both gives a fully frozen handle.*

**Practical relevance.** `const T&` and `const T*` parameters, `const` member functions, and string-literal pointers (`const char*`) in every API.

### 2.5 Lvalue and rvalue references

**Definition.** An **lvalue** is an expression that designates an object with an identity (it has a name or an address you can take). An **rvalue** is a temporary or an expression whose resources may be taken. An **lvalue reference** `T&` binds to lvalues; a `const T&` also binds to rvalues; an **rvalue reference** `T&&` binds only to rvalues (including the result of `std::move`). A `T&&` where `T` is a deduced template parameter is a **forwarding reference** and binds to both.

**Intuition.** An lvalue is a house with an address: you may come back to it. An rvalue is a parcel that is about to be thrown away: you may open it and take the contents. `std::move(x)` is a label "I will not need this house again" that lets others take its contents.

**Purpose and significance.** Rvalue references let a function detect that its argument is a temporary and *steal* from it instead of copying, which is the basis of move semantics (topic 4) and of the cheap return of containers.

**Detailed explanation.** Overload resolution prefers `f(int&&)` for rvalues and `f(int&)` for modifiable lvalues. A **named** rvalue reference is itself an lvalue (it has a name), so inside a function that takes `Widget&& w`, the expression `w` is an lvalue and needs `std::move(w)` to be passed on as an rvalue (Program 2: `f(rr)` prints `lvalue`). A `const T&` can bind to a temporary and extends its lifetime to that of the reference (Program 2: `const std::string& s = make();`). `std::move` does not move anything: it is a cast to `T&&`. Moving from an object leaves it valid but unspecified.

**Types and classifications.**

| Reference | Binds to | Can modify | Typical use |
|---|---|---|---|
| `T&` | non-const lvalues | yes | out-parameters, aliases |
| `const T&` | lvalues, const objects, rvalues | no | read-only parameters |
| `T&&` | rvalues only | yes | move constructors, sinks |
| `const T&&` | const rvalues | no | rare |
| `auto&&`, `T&&` (deduced) | anything | per deduction | forwarding |

**Formulation.** Reference collapsing: $T\&\ \&\to T\&$, $T\&\ \&\&\to T\&$, $T\&\&\ \&\to T\&$, $T\&\&\ \&\&\to T\&\&$. *Legend:* $T$ a type possibly itself a reference. *Meaning:* any lvalue reference involved gives an lvalue reference. *Reasoning:* a forwarding reference `T&&` deduced as `X&` collapses to `X&`, so lvalues stay lvalues. *Assumptions:* template deduction or `using`. *Use:* generic wrappers. *Example:* in Program 2 `kind(i)` deduces `T = int&` (prints `L`), `kind(3)` deduces `T = int` (`R`), and `kind(rr)` deduces `T = int&` because the name `rr` is an lvalue (`L`): the line `LLRL`.

**Short example.**

```cpp
void f(int&)       { /* modifiable lvalue */ }
void f(const int&) { /* const lvalue or anything else */ }
void f(int&&)      { /* temporary */ }
int i = 1;
f(i);              // int&
f(i + 1);          // int&&
f(std::move(i));   // int&&
```

**Visual representation.**

```mermaid
flowchart TD
    E["argument expression"] --> Q{"Has a name or address?"}
    Q -- "yes: lvalue" --> L{"const?"}
    L -- no --> A["f(int&)"]
    L -- yes --> B["f(const int&)"]
    Q -- "no: rvalue" --> R{"f(int&&) exists?"}
    R -- yes --> C["f(int&&)"]
    R -- no --> B
```

*Figure 6. Overload choice by value category. Lvalues choose `T&` (or `const T&`); rvalues prefer `T&&` and fall back to `const T&`.*

**Practical relevance.** Return values, `push_back(T&&)`, `std::unique_ptr` transfer and every generic wrapper that forwards arguments.

### 2.6 `new` and `delete`

**Definition.** `new T(args)` allocates raw memory for one `T` with the allocation function `operator new`, then runs the constructor, and returns a `T*`. `delete p` runs the destructor and then releases the memory with `operator delete`. `new T[n]` and `delete[] p` do the same for arrays of $n$ elements. **Placement new** `new (addr) T(args)` constructs an object in memory that you already own, without allocating.

**Intuition.** `new` is "buy a plot of land and build the house on it"; `delete` is "demolish the house and return the plot". Placement new is "build on land I already own".

**Purpose and significance.** It gives objects a lifetime independent of any scope and sizes unknown at compile time. It is also the primitive on which `std::vector`, `std::make_unique` and allocators are built.

**Detailed explanation.** If the allocation fails, `new` throws `std::bad_alloc` (or `std::bad_array_new_length` for an absurd count, as in Program 3); `new (std::nothrow) T` returns `nullptr` instead. If the constructor throws, the memory is released automatically. The forms must be paired: `new` with `delete`, `new[]` with `delete[]`, `malloc` with `free`; mixing them is undefined behaviour. `delete nullptr` is harmless. After `delete p` the pointer still holds the old address (it *dangles*), so set it to `nullptr` if it will be reused. Placement-new objects need an explicit destructor call (`p->~T()`) and suitably aligned storage (Section 2.11). A class may overload `operator new` to supply its own allocator; Programs 3 and 4 replace the global one with a counting version to expose allocation counts.

**Types and classifications.**

| Expression | Allocates | Constructs | Release with |
|---|---|---|---|
| `new T(args)` | one object | yes | `delete p` |
| `new T[n]` | $n$ objects | each, in order | `delete[] p` |
| `new (std::nothrow) T` | one object, null on failure | yes | `delete p` |
| `new (buf) T(args)` | nothing | yes | `p->~T()` |
| `malloc(n)` | raw bytes | no | `free(p)` |

**Formulation.** Operation counts: for a program that never leaks, $\text{allocs}=\text{frees}$ at exit, and at any moment $\text{live}=\text{allocs}-\text{frees}$. *Legend:* counts of calls to `operator new` and `operator delete`. *Meaning:* an accounting identity. *Reasoning:* every successful `new` must be matched by exactly one `delete`. *Assumptions:* all allocations go through the counted operators. *Use:* leak tests. *Example:* in Program 3 the live count is $1$ after `new int(5)`, $0$ after `delete`; `new Widget[2]` constructs `W2 W3` and `delete[]` destroys in reverse `~W3 ~W2`.

**Short example.**

```cpp
int* p = new int(5);          // allocate and construct
int* a = new int[4]{1, 2, 3}; // array form
delete p;                     // single object
delete[] a;                   // array form: must match
```

**Visual representation.**

```mermaid
flowchart LR
    N["new T(args)"] --> A["operator new<br/>raw memory"]
    A --> C["constructor runs"]
    C --> P["T* returned"]
    P --> D["delete p"]
    D --> X["destructor runs"]
    X --> F["operator delete<br/>memory returned"]
```

*Figure 7. The two phases of `new` and `delete`. Each expression is an allocation or release step combined with a constructor or destructor step.*

**Practical relevance.** Application code should not call `new` directly (use `make_unique`); libraries, pools and allocators use it, and placement new constructs objects inside pre-allocated arenas.

### 2.7 Memory leaks

**Definition.** A **memory leak** is memory that was allocated and is no longer reachable by the program but has not been released. More generally a *resource leak* applies to files, sockets and locks.

**Intuition.** You rented a locker and lost the key: the locker is still yours (and still charged to you) but nobody can open it or return it.

**Purpose and significance.** Understanding leaks matters because they cause slow growth of memory use, eventual exhaustion and, in long-running servers, gradual performance loss. They are rarely visible in short tests.

**Detailed explanation.** Typical causes: forgetting `delete`; overwriting the only pointer (`p = new X;` twice); an early `return`, `break` or **exception** between `new` and `delete` (Program 3: `risky_raw(true)` leaks one allocation); a constructor that allocates two resources and throws on the second; shared ownership cycles (Section 2.16); storing a pointer in a container that is never cleaned. Leaks are *safe* in the sense that they do not corrupt data, but unbounded ones are failures. Detection: sanitizers (`-fsanitize=address` includes LeakSanitizer), Valgrind, and counting allocators. Prevention: RAII.

**Types and classifications.**

| Kind | Reachable? | Example |
|---|---|---|
| Definitely lost | no pointer remains | `new int;` result discarded |
| Indirectly lost | only reachable from lost blocks | a node whose parent leaked |
| Possibly lost | pointer into the middle of a block | pointer arithmetic on the owner |
| Still reachable | global pointer at exit | singleton never freed |
| Logical leak | reachable but never used again | cache without eviction |

**Formulation.** Leak at exit: $L=\text{allocs}-\text{frees}>0$. *Legend:* counts of successful allocations and deallocations. *Meaning:* blocks never returned. *Reasoning:* each block is allocated once and freed at most once. *Assumptions:* single counting allocator, no `malloc` bypass. *Use:* automated leak checks in unit tests. *Example:* Program 3 reports `after leak: 1`, `after raw throw: 2` (one more block lost when the exception skipped the `delete`) and still `2` after the RAII version threw, proving that the RAII owner released its block.

**Short example.**

```cpp
void bad(bool fail) {
    int* p = new int(2);
    if (fail) throw 1;     // delete below is skipped
    delete p;
}
```

**Visual representation.**

```mermaid
flowchart TD
    S["allocate block"] --> R{"Any path to release?"}
    R -- "delete reached" --> OK["freed"]
    R -- "early return or throw" --> L["leaked"]
    R -- "pointer overwritten" --> L
```

*Figure 8. Every path out of the owning scope must reach the release; any path that skips it leaks, which is why release should be tied to scope exit.*

**Practical relevance.** Services that run for days (gateways, matching engines) must have zero steady-state allocation growth; leak checks run in continuous integration.

### 2.8 Dangling pointers and references

**Definition.** A **dangling** pointer or reference refers to an object whose lifetime has ended (or to memory that has been released). Using it is undefined behaviour.

**Intuition.** A pointer is a note with an address; if the house was demolished, the note still gives the address, but going there finds rubble, or a new family that now lives there.

**Purpose and significance.** Dangling access is the root of use-after-free vulnerabilities and "heisenbugs" that appear only under some allocator states.

**Detailed explanation.** Common sources: (1) `delete p;` then using `p` or a copy of it; (2) returning a pointer or reference to a local variable (the frame is gone after the return); (3) keeping a pointer into a container that reallocates (`std::vector::push_back` invalidates iterators, pointers and references to elements when it grows); (4) a reference to a temporary that is destroyed at the semicolon (a `const&` extends this only for direct binding, not through a function that returns a reference); (5) a lambda that captures a local by reference and outlives it; (6) a `string_view` or `span` over a destroyed string or array. The compiler may warn (`-Wreturn-local-addr`, `-Wdangling-pointer`), and AddressSanitizer catches use-after-free and use-after-scope at run time.

**Types and classifications.**

| Source | Example | Prevention |
|---|---|---|
| Use after `delete` | `delete p; *p` | smart pointers, reset to `nullptr` |
| Local escapes | `int& f() { int x; return x; }` | return by value |
| Container invalidation | pointer into `vector` then `push_back` | indices, or reserve first |
| Dead temporary | `auto& r = make().member;` | bind to a named object |
| Captured reference | `[&]` lambda stored for later | capture by value |
| View over dead owner | `string_view` of a destroyed string | keep the owner alive |

**Formulation.** A pointer $p$ obtained at time $t_0$ from an object $o$ is *valid* at time $t$ iff $t_0\le t<\text{death}(o)$ and $o$ has not been moved in memory. *Legend:* $\text{death}(o)$ the end of $o$'s lifetime. *Meaning:* validity is bounded by the pointee's lifetime, not by the pointer's. *Reasoning:* the pointer carries only an address. *Assumptions:* the object is not relocated. *Use:* checking that a reference does not outlive its referent. *Example:* a reference returned from a function whose local died at the closing brace has $t>\text{death}(o)$ at its first use, so it is invalid immediately.

**Short example.**

```cpp
int* make() {
    int local = 7;
    return &local;      // dangling as soon as make() returns
}
```

**Visual representation.**

```mermaid
sequenceDiagram
    participant Main
    participant Frame as Frame of make
    Main->>Frame: call make
    Frame-->>Main: returns address of local
    Note over Frame: frame popped, local is dead
    Main->>Frame: read through the address
    Note over Main,Frame: undefined behaviour
```

*Figure 9. The returned address outlives the frame it points into. The final read is undefined behaviour even if it appears to work.*

**Practical relevance.** Code reviews and static analysers focus on returned references, stored lambdas and views; use-after-free is a leading security vulnerability class.

### 2.9 Buffer overflows

**Definition.** A **buffer overflow** is a read or write outside the bounds of an array or allocated block. It is undefined behaviour; writes can corrupt neighbouring data, return addresses and function pointers.

**Intuition.** Pouring one litre into a half-litre cup: the extra spills onto whatever is next to the cup.

**Purpose and significance.** It is the classic security vulnerability (stack smashing, heap corruption) and a common cause of unexplained crashes far from the faulty line.

**Detailed explanation.** C++ does not check bounds for `a[i]`, `*(p + k)` or `std::vector::operator[]`. Typical causes: off-by-one loops (`i <= n`), unchecked `strcpy`/`memcpy`/`sprintf`, trusting a length field in a message, an unsigned subtraction that wraps (`size() - 1` for an empty container), and a size computation that overflows (`n * sizeof(T)` wraps, so the allocation is smaller than the loop that fills it). Defences: use containers with `.at()` where an exception is acceptable, `std::span` and `std::array` to carry sizes, `snprintf` and `std::string` instead of unbounded C functions, validate lengths before use, compile with `-D_GLIBCXX_ASSERTIONS` and sanitizers, and use stack protectors as a last line of defence.

**Types and classifications.**

| Kind | Where | Example |
|---|---|---|
| Stack buffer overflow | local array | `char b[8]; strcpy(b, input);` |
| Heap overflow | `new[]`/`malloc` block | writing `a[n]` of `new int[n]` |
| Over-read | read past the end | printing a non-terminated string |
| Underflow | before the start | `a[-1]` |
| Integer overflow leading to overflow | size arithmetic | `new T[n * m]` with wrap-around |

**Formulation.** An access `a[i]` into an array of length $N$ is in bounds iff $0\le i<N$; for a block of $B$ bytes a copy of $m$ bytes to offset $o$ is safe iff $o+m\le B$ and the sum does not overflow. *Legend:* $N$ element count, $B$ byte capacity, $o$ offset, $m$ length. *Meaning:* the half-open range $[0,N)$. *Reasoning:* valid indices are exactly those of the allocated elements. *Assumptions:* $N$ is known to the checker. *Use:* guard conditions, tests of `snprintf`. *Example:* Program 6 formats `"truncate-me"` into an 8-byte buffer: `snprintf` stores `truncat` plus the terminator and returns $11$, the length it *would have* written; a return value $\ge$ the capacity signals truncation. `v.at(5)` on a 3-element vector throws `std::out_of_range`.

**Short example.**

```cpp
int a[4] = {1, 2, 3, 4};
for (int i = 0; i <= 4; ++i)   // off by one: reads a[4]
    total += a[i];
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Stack["stack frame"]
        B["buf[8]"] --> N["neighbouring variable"] --> R["saved return address"]
    end
    W["write of 20 bytes"] -->|"overruns buf"| B
    W -.->|"corrupts"| N
    W -.->|"may reach"| R
```

*Figure 10. An overlong write into `buf` first damages the variable after it and may reach the saved return address, which is the basis of stack-smashing attacks.*

**Practical relevance.** Protocol parsers (FIX, binary market data) must validate every length field; `std::span` and bounds-checked containers are used at system boundaries.

### 2.10 Undefined behaviour

**Definition.** **Undefined behaviour** (UB) is the result of executing a construct for which the standard imposes *no requirements at all*: the program may crash, give a plausible wrong answer, work today and fail tomorrow, or be compiled into something unrelated to the source. Related categories are **unspecified** behaviour (one of several valid outcomes, not documented, for example the order of evaluation of function arguments), **implementation-defined** behaviour (the compiler must document it, for example `sizeof(int)`), and **well-defined but surprising** behaviour (unsigned wrap-around).

**Intuition.** UB is a contract the programmer signs with the compiler: "I promise this never happens." If the promise is broken, the compiler is not obliged to do anything sensible, and because it *assumed* the promise when optimising, the damage can appear far from the cause.

**Purpose and significance.** UB lets the compiler generate fast code without run-time checks (no bounds checks, no null checks, no overflow checks). The cost is that a single violation invalidates the whole program's meaning.

**Detailed explanation.** Well-known examples: dereferencing null or a dangling pointer; out-of-bounds access; signed integer overflow; reading an uninitialised variable (for most types); modifying a `const` object; data races; violating the One Definition Rule; a shift by a negative or too large count; deleting a derived object through a base pointer without a virtual destructor; mismatched `new[]`/`delete`; unsequenced modifications of one scalar (`i = i++ + 1` before C++17 rules, still questionable). Because the optimiser may assume UB never occurs, `if (x + 1 > x)` for a signed `x` can be folded to `true`, and a null check *after* a dereference can be deleted as redundant. Tools: `-Wall -Wextra`, `-fsanitize=undefined,address`, static analysers, and safe constructs that cannot express the bad operation (`at()`, `span`, checked arithmetic such as `__builtin_add_overflow`, used in Program 6).

**Types and classifications.**

| Category | Meaning | Example |
|---|---|---|
| Undefined | no requirement on the program | `*nullptr`, `a[n]`, signed overflow |
| Unspecified | one of several outcomes, not documented | order in which function arguments are evaluated |
| Implementation-defined | documented per compiler | `sizeof(long)`, right shift of a negative value |
| Ill-formed, no diagnostic required | invalid program, compiler need not tell you | ODR violations |
| Well-defined | exactly specified | unsigned wrap-around, `std::vector::at` throwing |

**Formulation.** If a program has a UB-free execution on input $x$ then the compiler preserves its observable behaviour; if *any* execution path on $x$ reaches UB, the behaviour of the *whole* execution is unconstrained, including output produced before the UB. *Legend:* $x$ program input. *Meaning:* UB is not local to the faulty line. *Reasoning:* optimisation passes are proved correct only under the assumption that UB does not occur. *Assumptions:* standard-conforming compiler. *Use:* explaining "time-travel" bugs. *Example:* Program 6 uses `checked_add(INT_MAX, 1, r)`, which returns `false` instead of computing the overflowing sum, whereas `unsigned` `++u` from `UINT_MAX` is *defined* and gives $0$.

**Short example.**

```cpp
int f(int x) {
    return x + 1 > x;   // may be compiled as: return 1;
}
// f(INT_MAX) is a signed overflow, hence undefined
```

**Visual representation.**

```mermaid
flowchart TD
    P["Program execution"] --> Q{"Reaches an undefined operation?"}
    Q -- no --> D["Behaviour defined by the standard"]
    Q -- yes --> U["No requirements on anything"]
    U --> U1["crash"]
    U --> U2["silent wrong result"]
    U --> U3["appears to work"]
    U --> U4["optimiser removes checks"]
```

*Figure 11. Once an execution reaches UB, every outcome is permitted; "it worked on my machine" is one of the outcomes.*

**Practical relevance.** Sanitizer runs in CI, `-Werror` for warnings, fuzzing of parsers and a review rule that every raw pointer operation justifies its bounds and lifetime.

### 2.11 Alignment and padding

**Definition.** The **alignment** of a type $T$, `alignof(T)`, is the power-of-two number of bytes such that every object of type $T$ must be stored at an address divisible by it. **Padding** is the unused bytes the compiler inserts between members, and at the end of a struct, to satisfy alignment (the member-offset rule of topic 2, Section 4.1).

**Intuition.** A parking space for a bus must start at a bay marker spaced for buses; a car can park at any marker but the bus cannot. Hardware likes data to start at multiples of its own size.

**Purpose and significance.** Many CPUs load aligned data in one access; misaligned access can be slower, can straddle cache lines, and on some architectures faults. Atomic operations and SIMD loads require alignment. Cache lines (64 bytes) also decide false sharing between threads.

**Detailed explanation.** The compiler aligns each member to its own alignment and rounds the struct size up to the largest member alignment. `alignas(N)` increases the alignment of a type or variable (Program 6: `struct alignas(64) Line` has `sizeof` $64$ although it holds 10 bytes). `operator new` returns memory aligned for any ordinary type (`alignof(std::max_align_t)`, $16$ here); *over-aligned* types use the aligned overloads taking `std::align_val_t`. `std::align` finds the next aligned address inside a buffer. Accessing an object through a misaligned pointer is undefined behaviour; copy through `memcpy` instead when parsing byte streams.

**Types and classifications.**

| Type | `sizeof` | `alignof` (x86-64 Linux) |
|---|---|---|
| `char` | 1 | 1 |
| `short` | 2 | 2 |
| `int`, `float` | 4 | 4 |
| `double`, pointer, `long` | 8 | 8 |
| `long double` | 16 | 16 |
| `std::max_align_t` | 32 (typical) | 16 |
| struct | multiple of its alignment | max of members |

**Formulation.** Aligning an address up: $\text{align\_up}(x,a)=\lceil x/a\rceil\cdot a=(x+a-1)\mathbin{\&}\lnot(a-1)$ for a power of two $a$. *Legend:* $x$ an address or offset, $a$ the alignment. *Meaning:* the smallest multiple of $a$ that is at least $x$. *Reasoning:* adding $a-1$ and clearing the low bits rounds up. *Assumptions:* $a=2^k$. *Use:* arena allocators and `std::align`. *Example:* $\text{align\_up}(13,8)=(13+7)\mathbin{\&}\lnot7=20\mathbin{\&}\lnot7=16$. In Program 6 a 32-byte-aligned block is entered at offset $1$ and `std::align(16, 8, ...)` moves $15$ bytes forward to the next multiple of $16$.

**Short example.**

```cpp
struct alignas(64) Line { char data[10]; };   // size 64
static_assert(sizeof(Line) == 64 && alignof(Line) == 64);
alignas(32) char block[64];                    // 32-byte aligned
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph S["struct Padded: 12 bytes"]
        c["c: 1 byte"] --- p1["3 padding"] --- i["i: 4 bytes"] --- d["d: 1 byte"] --- p2["3 padding"]
    end
```

*Figure 12. The layout from topic 2 viewed as a memory strip: padding bytes (unused) keep `i` on a multiple of 4 and the total size a multiple of 4 so that an array of these structs stays aligned.*

**Practical relevance.** Order-book nodes and ring-buffer slots are aligned or padded to cache-line size to avoid false sharing; network headers are read with `memcpy` to avoid misaligned access.

### 2.12 RAII

**Definition.** **RAII** (Resource Acquisition Is Initialisation) is the idiom of tying the lifetime of a resource (memory, file, socket, lock) to the lifetime of an object: the constructor acquires it, the destructor releases it, and the object is a local or a member so its destructor runs automatically.

**Intuition.** A hotel room key card that stops working at check-out time: you do not need to remember to return the room; leaving the scope returns it.

**Purpose and significance.** Manual release is skipped on early returns and exceptions. Destructors run on *every* exit from the scope, including stack unwinding during an exception, so resources are released exactly once, on every path.

**Detailed explanation.** An RAII class (1) acquires the resource in its constructor (and throws if it cannot, so no half-valid object exists), (2) releases it in the destructor (which must not throw), (3) forbids or defines copying (the rule of five: a unique owner deletes copying and provides a `noexcept` move), and (4) offers access to the resource without giving up ownership. Standard examples: `std::unique_ptr`, `std::shared_ptr`, `std::vector` and `std::string` (memory), `std::fstream` (files), `std::lock_guard` and `std::unique_lock` (mutexes). In Program 3 `IntBox` owns one heap `int`; when `risky_raii(true)` throws, stack unwinding destroys `b` and the live count does not grow. If a constructor throws after acquiring one of two resources, the members already constructed are destroyed, so the *members* should be RAII objects too.

**Types and classifications.**

| RAII type | Resource | Release action |
|---|---|---|
| `std::unique_ptr<T>` | heap object | `delete` (or custom deleter) |
| `std::vector<T>` | element array | destroy elements, free block |
| `std::lock_guard<M>` | mutex lock | `unlock()` |
| `std::ifstream` | file handle | `close()` |
| scope guard | arbitrary action | run callable at scope exit |
| Handle wrapper (`Fd`) | OS descriptor | `close(fd)` |

**Formulation.** For a scope $S$ that constructs RAII objects $o_1,\dots,o_n$ in this order, on every exit (normal or exceptional) the destructors run in the order $o_n,\dots,o_1$ for exactly those objects whose constructors completed. *Legend:* $o_i$ fully constructed objects. *Meaning:* release is unconditional and mirrors acquisition. *Reasoning:* language rule for automatic objects and stack unwinding. *Assumptions:* destructors do not throw; the program does not call `std::exit` or `abort` in the scope. *Use:* proving the absence of leaks on all paths. *Example:* Program 3 shows `after RAII throw: 2`, unchanged from before the call.

**Short example.**

```cpp
void work() {
    std::lock_guard<std::mutex> g(m);   // acquire
    do_something_that_may_throw();      // any exit releases m
}                                       // g's destructor unlocks
```

**Visual representation.**

```mermaid
flowchart TD
    A["Enter scope"] --> B["Construct owner: acquire resource"]
    B --> C["Use resource"]
    C --> D{"Exit path"}
    D -- "normal end" --> E["Destructor releases"]
    D -- "return" --> E
    D -- "exception unwinds" --> E
```

*Figure 13. Every exit path funnels through the destructor, so release cannot be skipped.*

**Practical relevance.** It is the single most important C++ idiom: it is why modern C++ rarely needs `finally`, `delete` or manual `close`.

### 2.13 `unique_ptr`, `shared_ptr` and `weak_ptr`

**Definition.** `std::unique_ptr<T>` is a smart pointer with **sole, exclusive ownership** of an object: it is movable, not copyable, and deletes the object when it dies. `std::shared_ptr<T>` provides **shared ownership** through a reference count: the object is deleted when the last owner is destroyed. `std::weak_ptr<T>` is a **non-owning observer** of an object managed by `shared_ptr`; it does not keep the object alive and can be asked, through `lock()`, whether it is still there.

**Intuition.** A `unique_ptr` is a house with one key that you can only hand over. A `shared_ptr` is a house with several keyholders; it is demolished when the last keyholder gives up their key. A `weak_ptr` is a postcard address of the house: you can visit if it is still standing, but you do not hold it up.

**Purpose and significance.** They encode ownership in the type and make release automatic. `unique_ptr` has no overhead compared with a raw pointer; `shared_ptr` costs an atomic counter update per copy; `weak_ptr` breaks cycles and models caches and observers.

**Detailed explanation.** `unique_ptr<T>` is the size of one pointer (Program 4: $8$ bytes) and its move constructor nulls the source. `unique_ptr<T[]>` uses `delete[]` and offers `operator[]`. `get()` returns the raw pointer without giving up ownership; `release()` gives up ownership and returns the pointer (you must delete it); `reset(p)` deletes the current object and takes `p`. A `shared_ptr` holds two pointers (the object and a **control block** with the strong count, the weak count, the deleter and, for `make_shared`, the object itself): $16$ bytes. `use_count()` reports the strong count. A `weak_ptr` increments only the weak count; `lock()` returns a `shared_ptr` (empty if expired) in a thread-safe way, so the check-then-use race is avoided. The control block is destroyed when both counts reach zero; the object when the strong count does. The reference counts are atomic, so copying `shared_ptr` across threads is safe, but the *pointee* is not synchronised.

**Types and classifications.**

| | `unique_ptr` | `shared_ptr` | `weak_ptr` |
|---|---|---|---|
| Ownership | sole | shared | none |
| Copyable | no | yes | yes |
| Movable | yes | yes | yes |
| Size | one pointer | two pointers | two pointers |
| Cost of copy | not allowed | atomic increment | atomic weak increment |
| Access | `*`, `->` | `*`, `->` | only via `lock()` |
| Typical role | default owner | genuinely shared object | observer, cache, back-pointer |

**Formulation.** Object lifetime: for a `shared_ptr` object with strong count $s(t)$, the object is destroyed at the first time $s(t)=0$, and the control block at the first time $s(t)+w(t)=0$, where $w$ is the weak count. *Legend:* $s$ number of owning `shared_ptr`s, $w$ number of `weak_ptr`s. *Meaning:* weak references never keep the object alive but keep the small control block alive. *Reasoning:* `weak_ptr::lock` must be able to read the counter after the object has died. *Assumptions:* no manual deletion of the raw pointer. *Use:* predicting when destructors run. *Example:* Program 4: `use_count()` goes $1\to2\to1$ around a copy; a `weak_ptr` sees `use_count` $1$, `expired` false; `lock()` makes it $2$; after `s1.reset()` the object prints `-s`, `expired()` becomes true and `lock()` returns null.

**Short example.**

```cpp
auto u = std::make_unique<Res>("a");     // sole owner
auto s = std::make_shared<Res>("s");     // count 1
std::weak_ptr<Res> w = s;                // count still 1
if (auto sp = w.lock()) sp->use();       // safe access
```

**Visual representation.**

```mermaid
flowchart LR
    s1["shared_ptr s1"] --> CB["control block<br/>strong 2, weak 1"]
    s2["shared_ptr s2"] --> CB
    w["weak_ptr w"] -.-> CB
    CB --> O["object"]
    u["unique_ptr u"] --> O2["another object"]
```

*Figure 14. Two `shared_ptr`s share one control block that tracks the counts; the `weak_ptr` (dotted) references the block only. The `unique_ptr` owns its object directly with no control block.*

**Practical relevance.** `unique_ptr` is the default for heap objects and polymorphic members; `shared_ptr` for objects that really have several independent owners (market-data snapshots handed to many consumers); `weak_ptr` for caches and parent back-references.

### 2.14 `make_unique` and `make_shared`

**Definition.** `std::make_unique<T>(args...)` and `std::make_shared<T>(args...)` construct a `T` with the given arguments and return it already wrapped in a `unique_ptr` or `shared_ptr`. `make_unique<T[]>(n)` creates a value-initialised array.

**Intuition.** Instead of buying the land with `new` and then separately hiring a caretaker, you buy the plot *through the caretaker* in a single step, so there is no moment when the land has no caretaker.

**Purpose and significance.** They remove the naked `new` from code, avoid a leak window in expressions with several arguments, and (for `make_shared`) place the object and the control block in a single allocation.

**Detailed explanation.** Exception safety: in `f(std::shared_ptr<A>(new A), g())` an order such as `new A`, `g()` (throws), then the `shared_ptr` constructor could leak the `A` in pre-C++17 code; `make_shared` has no such window. `make_shared` does one allocation instead of two (Program 4: `make_shared<int>` caused $1$ allocation and `shared_ptr<int>(new int)` caused $2$), improving locality, but the memory of the object cannot be returned to the system until all weak pointers are gone, because the object and control block share a block. Limitations: both functions cannot use a custom deleter (build the smart pointer directly), cannot call non-public constructors, and `make_shared` for arrays is supported only in C++20. A brace-initialiser list for aggregates needs a constructor or a helper lambda.

**Types and classifications.**

| Function | Result | Allocations | Custom deleter |
|---|---|---|---|
| `make_unique<T>(args)` | `unique_ptr<T>` | 1 | no |
| `make_unique<T[]>(n)` | `unique_ptr<T[]>` | 1 | no |
| `make_shared<T>(args)` | `shared_ptr<T>` | 1 (object and control block) | no |
| `shared_ptr<T>(new T)` | `shared_ptr<T>` | 2 | via constructor |
| `allocate_shared<T>(alloc, ...)` | `shared_ptr<T>` | 1, from an allocator | allocator-based |

**Formulation.** Allocation cost: $A_{\text{make}}=1$ and $A_{\text{new}}=2$ for `shared_ptr`; memory $M_{\text{make}}=\mathrm{sizeof}(\text{control block}+T)$ in one block, versus $\mathrm{sizeof}(T)+\mathrm{sizeof}(\text{control block})$ in two blocks plus two allocator headers. *Legend:* $A$ allocation calls, $M$ bytes. *Meaning:* fewer calls and better locality. *Reasoning:* the construction places both in one request. *Assumptions:* default allocator. *Use:* choosing between the two forms. *Example:* the counts printed in Program 4 are `12` (one block, then two).

**Short example.**

```cpp
auto a = std::make_unique<Account>("Ann", 10000);
auto cfg = std::make_shared<const Config>(load());
auto buf = std::make_unique<int[]>(1024);   // zero-initialised
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph M["make_shared: one block"]
        cb1["control block"] --- ob1["object"]
    end
    subgraph N["shared_ptr(new T): two blocks"]
        cb2["control block"]
        ob2["object"]
    end
```

*Figure 15. `make_shared` places the control block and the object next to each other (one allocation, one cache region); the constructor form allocates them separately.*

**Practical relevance.** `make_unique` is the default in application code; `make_shared` for shared objects created on the hot path, where one allocation is cheaper than two.

### 2.15 Ownership models and transfer

**Definition.** An **ownership model** states, for every dynamically allocated object, which entity is responsible for destroying it, and how that responsibility moves. The principal models are **sole** (one owner), **shared** (several co-owners, last one destroys) and **non-owning observation** (raw pointer, reference or `weak_ptr` with no responsibility).

**Intuition.** Ownership is the answer to "who cleans up?". A function that borrows a tool must not throw it away; a function that is given the tool must.

**Purpose and significance.** Lifetime bugs happen when two parts of the program disagree about ownership. Putting the model in the parameter and return types makes disagreement a compile-time error.

**Detailed explanation.** The conventions (C++ Core Guidelines R.20 to R.37): a raw pointer or reference parameter is a **borrow** and never deleted by the callee; a `unique_ptr<T>` parameter by value is a **sink** (the caller moves into it; the object is destroyed at the end of the callee unless it is passed on, Program 4: `sink`); a function returning `unique_ptr<T>` is a **source** that hands over ownership (a factory; Program 4: `adopt` returns a `Cat` as `unique_ptr<Animal>`); a `unique_ptr<T>&` parameter means the callee may *replace* the owned object; a `shared_ptr<T>` by value means "I will share ownership", while `const shared_ptr<T>&` or a plain `T&` means "I only use it". Transfer is explicit: `std::move(u)` moves a `unique_ptr`; the moved-from pointer is null (Program 4 prints `1` for `a == nullptr` after the move and for `b == nullptr` after `sink`). Prefer a tree of unique ownership, introduce shared ownership only when lifetimes truly interleave, and break back-references with `weak_ptr` or raw non-owning pointers.

**Types and classifications.**

| Signature | Meaning | Ownership change |
|---|---|---|
| `void f(const T&)` / `void f(T*)` | borrow | none |
| `void f(std::unique_ptr<T>)` | sink | caller gives up ownership |
| `std::unique_ptr<T> f()` | source | caller receives ownership |
| `void f(std::unique_ptr<T>&)` | may reseat the owner | possibly replaced |
| `void f(std::shared_ptr<T>)` | will share | count incremented |
| `void f(const std::shared_ptr<T>&)` | borrow of a shared owner | none (no count change) |
| `void f(std::weak_ptr<T>)` | observer | none |

**Formulation.** The invariants: for sole ownership, $\#\text{owners}(o)=1$ at all times from creation to destruction, so $o$ is destroyed exactly once; for shared ownership, $\#\text{owners}(o)=s(t)$ and $o$ is destroyed when $s=0$. *Legend:* $o$ an object, $s(t)$ the strong count. *Meaning:* no double free (the count never becomes negative or is split) and no leak (the last owner frees). *Reasoning:* the move constructor transfers the single pointer and nulls the source. *Assumptions:* no raw pointer is also deleted. *Use:* reasoning about correctness without running the program. *Example:* after `auto b = std::move(a);`, $\#\text{owners}=1$ ($b$), `a` is null.

**Short example.**

```cpp
void borrow(const Res& r);                       // uses
void sink(std::unique_ptr<Res> p);               // takes over
std::unique_ptr<Res> source();                   // gives away
auto r = source();
borrow(*r);
sink(std::move(r));                              // r is now null
```

**Visual representation.**

```mermaid
flowchart LR
    F["factory source()"] -->|"returns ownership"| O1["owner A"]
    O1 -->|"std::move"| O2["owner B: sink()"]
    O1 -.->|"borrow: reference"| U["user function"]
    O2 -->|"scope ends"| D["object destroyed"]
```

*Figure 16. Ownership (solid arrows) is handed over exactly once at each step, while a borrow (dotted) never changes the owner; the object is destroyed when the final owner's scope ends.*

**Practical relevance.** In an order-routing pipeline, the gateway constructs an `Order` and hands it by `unique_ptr` into a queue; each stage owns it exclusively and passes it on, so exactly one stage is responsible at any time, and there is no locking on the object itself.

### 2.16 Circular references

**Definition.** A **circular reference** (reference cycle) exists when objects hold `shared_ptr`s to each other, directly or through a chain, so that each object's strong count stays above zero because of the others. The cycle is never freed: a leak.

**Intuition.** Two people each refuse to leave a room until the other leaves first. Nobody ever walks out.

**Purpose and significance.** Reference counting is local and cannot detect cycles. Knowing the problem explains why `weak_ptr` exists and why parent-child and observer structures need an asymmetric (owning versus non-owning) design.

**Detailed explanation.** In Program 5, `a->next = b; b->next = a;` makes both strong counts $2$ (one from the local variable and one from the other node). At the end of the block the two locals die and the counts drop to $1$, not $0$: neither destructor runs and `Node::live` stays $2$. The remedy is to make one direction non-owning: if `b->prev` is a `weak_ptr<Node2>`, then `a` has count $1$, `b` has count $2$; when the locals are destroyed `b`'s count drops to $1$, `a`'s to $0$, `~a` runs and releases `a->next`, so `b` reaches $0$ and `~b` runs (`~a ~b`). Typical cycles: parent and child, doubly linked lists, observers that hold their subject, closures stored in the object they capture (`shared_ptr` captured by a lambda stored in that same object). Design rule: *owners point down the tree, non-owners point up*.

**Types and classifications.**

| Situation | Pointer owned by parent | Pointer in child |
|---|---|---|
| Tree | `shared_ptr` / `unique_ptr` to children | `weak_ptr` or raw pointer to parent |
| Doubly linked list | `shared_ptr` forward | `weak_ptr` backward |
| Observer pattern | subject holds `weak_ptr` to observers | observer holds `shared_ptr` or reference to the subject |
| Cache | map from key to `weak_ptr` | users hold `shared_ptr` |
| Graph | owner container of nodes | edges are indices or raw pointers |

**Formulation.** For a cycle of $n$ objects $o_1\to o_2\to\dots\to o_n\to o_1$ in which each link is a `shared_ptr`, every object has $s(o_i)\ge1$ from its predecessor even after all external owners are gone, so $s(o_i)\ne0$ for all $i$ and none is destroyed (proved in Section 4.3). *Legend:* $s(o_i)$ strong count of $o_i$. *Meaning:* the cycle sustains itself. *Reasoning:* each count is justified by another object that is itself justified. *Assumptions:* nothing breaks a link. *Use:* locating leaks in graphs of shared objects. *Example:* Program 5 prints `22` and then, for the leaking pair, `leaked nodes: 2`.

**Short example.**

```cpp
struct Parent { std::vector<std::shared_ptr<Child>> kids; };
struct Child  { std::weak_ptr<Parent> parent; };  // not shared_ptr
```

**Visual representation.**

```mermaid
flowchart LR
    A["Node a"] -->|"shared_ptr next"| B["Node b"]
    B -->|"shared_ptr next: cycle"| A
    C["Node2 a"] -->|"shared_ptr next"| D["Node2 b"]
    D -.->|"weak_ptr prev"| C
```

*Figure 17. Top: two strong links form a cycle and neither node is ever destroyed. Bottom: the dotted back link is weak, so the counts can reach zero.*

**Practical relevance.** Event-handler registries, UI-style hierarchies and graph data structures; leak sanitizers report such cycles as "indirectly lost" blocks.

### 2.17 Custom smart-pointer deleters

**Definition.** A **deleter** is the callable that a smart pointer invokes to release its resource. By default `unique_ptr<T>` calls `delete`, `unique_ptr<T[]>` calls `delete[]` and `shared_ptr<T>` calls `delete`. A custom deleter lets the same smart pointer manage resources that need another release action (`free`, `fclose`, `close`, returning an object to a pool).

**Intuition.** The caretaker knows *who* to call when you leave: for a house the demolition crew, for a rented car the rental desk. You can tell the caretaker whom to call.

**Purpose and significance.** It extends RAII to every resource, including C library handles and memory from a pool, without writing a new class.

**Detailed explanation.** For `unique_ptr<T, D>` the deleter type $D$ is part of the type; a stateless deleter (an empty class or a captureless lambda) adds no storage (Program 5: $8$ bytes), but a function pointer or a capturing lambda adds a stored pointer (`16` bytes). For `shared_ptr<T>` the deleter is **type-erased** into the control block, so the type stays `shared_ptr<T>`, at the cost of the control block holding it. The deleter is invoked with the stored pointer when the owner dies or is reset, but not when it holds `nullptr` (for `unique_ptr`). Use `decltype(&std::free)` or a named functor for clarity. Deleters must not throw. A deleter must also match the allocation: memory from `malloc` is freed by `free`, never by `delete` (Program 5: a `malloc`ed `int` array managed by `unique_ptr<int, decltype(&std::free)>`).

**Types and classifications.**

| Form | Syntax | Size of `unique_ptr` | Notes |
|---|---|---|---|
| Default | `unique_ptr<T>` | 8 | calls `delete` |
| Array | `unique_ptr<T[]>` | 8 | calls `delete[]` |
| Function pointer | `unique_ptr<T, void(*)(T*)>` | 16 | stores the pointer |
| Captureless lambda / functor | `unique_ptr<T, decltype(lam)>` | 8 | empty-base optimisation |
| Capturing lambda | `unique_ptr<T, decltype(lam)>` | 8 + capture size | state stored |
| `shared_ptr` with deleter | `shared_ptr<T>(p, d)` | 16 (deleter in the control block) | type unchanged |

**Formulation.** $\mathrm{sizeof}(\mathrm{unique\_ptr}\langle T,D\rangle)=\mathrm{sizeof}(T^*)+\mathrm{sizeof}(D)$ with $\mathrm{sizeof}(D)\to0$ for an empty $D$ (empty base optimisation). *Legend:* $D$ deleter type. *Meaning:* stateless deleters are free. *Reasoning:* the deleter is stored as a base or a `[[no_unique_address]]` member. *Assumptions:* standard-library implementation as on GCC. *Use:* choosing between a lambda and a function pointer. *Example:* Program 5 prints `42 8 16 16`: the stored `42`, the captureless lambda version is $8$, the function-pointer version $16$, the `shared_ptr` $16$.

**Short example.**

```cpp
auto closer = [](FILE* f) { if (f) std::fclose(f); };
std::unique_ptr<FILE, decltype(closer)> fp(
    std::fopen("data.txt", "r"), closer);
```

**Visual representation.**

```mermaid
flowchart TD
    A["unique_ptr goes out of scope"] --> B{"stored pointer null?"}
    B -- yes --> C["do nothing"]
    B -- no --> D["call deleter(ptr)"]
    D --> E["default: delete ptr"]
    D --> F["custom: free, fclose, pool return"]
```

*Figure 18. At destruction the smart pointer checks for null and then calls the deleter; the deleter is the only part that differs between resource kinds.*

**Practical relevance.** Wrapping C APIs (files, sockets, OpenSSL contexts), returning objects to a memory pool instead of freeing them, and logging or profiling releases.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 The life of a function call and of an allocation

A call pushes a frame (return address, saved registers, parameters, locals) in a few instructions by moving the stack pointer; automatic objects are constructed when their declaration is reached and destroyed in reverse order when the block closes, whether by falling through, `return` or an exception. A heap allocation asks the allocator for a block: small requests are served from size-class free lists (fast, tens of nanoseconds), large ones may call the operating system (`mmap`). Each block has a small header and is rounded up to the allocator's granularity, so `new int` consumes more than 4 bytes. `delete` returns the block to the allocator, which may keep it for reuse; memory is rarely returned to the operating system immediately. Because the allocator is shared, concurrent allocation may contend on locks, and a latency-critical path allocates in advance.

### 3.2 How the compiler sees a pointer

A pointer value is an address plus a *type* that says how many bytes an access reads and how far arithmetic moves. The type system tracks only the static type; it does not know whether the pointee is alive, in bounds, or owned. Therefore the compiler cannot prevent dangling use or overflow; it can only check `const` and type compatibility. Everything beyond is the programmer's contract, which is why the safe abstractions package these invariants in a type.

### 3.3 Storage, lifetime and ownership are three different things

A common confusion treats them as one. *Storage duration* describes how long the memory is reserved; *lifetime* is the interval during which an object may be used (it begins when its constructor completes and ends when its destructor starts); *ownership* is a design relation: who calls `delete`. A smart pointer's storage is automatic, its pointee's is dynamic, and ownership is the relationship connecting them. A dangling pointer is a lifetime error; a leak is an ownership error; a stack overflow is a storage-size error.

### 3.4 Copying a pointer versus copying what it points to

Copying a pointer copies an address; both copies now alias the same object. For an owning raw pointer in a class the default copy duplicates the address (a *shallow* copy) and two objects will delete the same block (topic 2, rule of five). A deep copy allocates a new block and copies the content; a move transfers the address and clears the source; a `shared_ptr` copy shares the object and increments a count. Choosing among these four is the first design decision for every owning class.

### 3.5 Reference counting versus other schemes

Reference counting frees deterministically and immediately and needs no pause, but costs an atomic operation per copy, cannot collect cycles, and has cache-unfriendly counters. A tracing garbage collector handles cycles but frees at unpredictable times, which is why C++ uses scope-bound destruction. Unique ownership needs no counting at all, so it is the default; shared ownership is the exception, justified when lifetimes genuinely end in an unpredictable order.

### 3.6 Summary of mechanisms

| Concern | Mechanism | Cost | Failure if misused |
|---|---|---|---|
| Automatic lifetime | stack frame | pointer bump | dangling reference to a local |
| Dynamic lifetime | `new`/`delete` | allocator call | leak, double free |
| Scope-bound release | RAII | destructor call | none if designed well |
| Sole ownership | `unique_ptr` | zero | copy attempt is a compile error |
| Shared ownership | `shared_ptr` | atomic count | cycles leak |
| Observation | `weak_ptr`, raw pointer | counter read | dangling raw pointer |
| Custom release | deleter | per type | wrong deleter for the allocation |

### 3.7 Assumptions and boundary conditions

| Rule | Assumption | If it fails |
|---|---|---|
| `p[i]` is valid | $0\le i<N$ for the underlying array | undefined behaviour (overflow) |
| `delete p` | `p` came from a matching `new` and is not yet deleted | double free or corruption |
| `*p` | `p` is non-null and points to a live object | undefined behaviour |
| Pointer arithmetic | result inside $[a,a+N]$ | undefined behaviour |
| `shared_ptr` freed | no cycles, no raw owner | leak or double free |
| Smart-pointer copy across threads | counts are atomic, pointee is not | data race on the pointee |
| `const_cast` write | object not originally `const` | undefined behaviour |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Pointer arithmetic and the subscript identity

**Statement.** For a pointer $p$ of type $T^*$ and an integer $k$: $\text{addr}(p+k)=\text{addr}(p)+k\cdot\mathrm{sizeof}(T)$, and $a[i]\equiv*(a+i)\equiv*(i+a)\equiv i[a]$.

**Assumptions.** $p$ points into an array of $T$ (or one past its end) and the result stays within the array bounds, one past the end allowed.

**Derivation.**

1. Elements of an array are contiguous and each occupies $\mathrm{sizeof}(T)$ bytes, so element $j$ starts at $\text{addr}(a)+j\cdot\mathrm{sizeof}(T)$.
2. The language defines `p + k` as the pointer to the element $k$ positions after the element `p` points to. Hence the address increases by $k$ element sizes.
3. The language defines `E1[E2]` as `*((E1)+(E2))`. So `a[i]` is `*(a + i)`.
4. Addition of a pointer and an integer is commutative, so `*(a + i)` equals `*(i + a)`, which is `i[a]`.
5. For subtraction, $p-q=\dfrac{\text{addr}(p)-\text{addr}(q)}{\mathrm{sizeof}(T)}$, which is the number of elements between them.

**Interpretation.** The scaling by element size is done by the compiler, so you never multiply by `sizeof` yourself.

**Worked check.** For `int a[5]` with `a` at address $1000$ and $\mathrm{sizeof}(\mathrm{int})=4$: `a + 3` is at $1000+3\cdot4=1012$ and `&a[4] - &a[1]` is $(1016-1004)/4=3$ (Program 1 prints `3`).

### 4.2 Aligning an address upward

**Statement.** For a power of two $a$, $\text{align\_up}(x,a)=(x+a-1)\mathbin{\&}\lnot(a-1)$, and the padding added is $(a-(x\bmod a))\bmod a$.

**Assumptions.** $a=2^k$, $x$ a non-negative integer.

**Derivation.**

1. In binary a multiple of $a=2^k$ has its low $k$ bits equal to zero. The mask $\lnot(a-1)$ clears exactly those bits.
2. Clearing the low bits of $x$ rounds *down* to a multiple of $a$: $\lfloor x/a\rfloor a$.
3. To round *up*, add $a-1$ first: if $x$ is already a multiple, $x+a-1$ clears back to $x$; otherwise the addition carries past the next multiple, and clearing gives it.
4. Padding is the difference $\text{align\_up}(x,a)-x$.

**Interpretation.** One addition and one mask replace a division; this is what allocators and `std::align` use.

**Worked check.** $x=13$, $a=8$: $13+7=20=10100_2$; clearing the low three bits gives $10000_2=16$; padding $16-13=3$. For $x=16$: $16+7=23=10111_2\to10000_2=16$, padding $0$.

### 4.3 Why a reference cycle is never freed

**Statement.** If objects $o_1,\dots,o_n$ ($n\ge1$) hold strong references $o_i\to o_{i+1}$ (indices mod $n$) and no other strong reference exists, then no $o_i$ is ever destroyed by reference counting.

**Assumptions.** Each link contributes exactly one to the strong count of its target; destruction happens only when the count is zero.

**Derivation.**

1. Suppose some $o_j$ is destroyed. At that moment $s(o_j)=0$.
2. But $o_{j-1}$ holds a strong reference to $o_j$ and is itself alive (it has not been destroyed yet, otherwise take $j-1$ as the first destroyed object), so $s(o_j)\ge1$.
3. Take $o_j$ to be the *first* object destroyed. Its predecessor is still alive, so $s(o_j)\ge1$: a contradiction.
4. Therefore no object is ever the first to be destroyed, so none is destroyed.

**Interpretation.** Each object's count is "justified" by a neighbour that is itself justified by its own neighbour. A weak link removes one justification and breaks the argument: the first object has $s=0$ once the external owners have left.

**Worked check.** Program 5: two nodes with external variables. While the block is open, counts are $2,2$; after the variables die they are $1,1$ (justified only by each other) and `Node::live = 2`.

### 4.4 The cost model of `make_shared`

**Statement.** `make_shared<T>` performs one allocation of size about $\mathrm{sizeof}(C)+\mathrm{sizeof}(T)$, where $C$ is the control block type; `shared_ptr<T>(new T)` performs two allocations of sizes $\mathrm{sizeof}(T)$ and $\mathrm{sizeof}(C)$.

**Derivation.**

1. `new T` is one call to `operator new`. The `shared_ptr` constructor then allocates a control block with a second call: $A=2$.
2. `make_shared` computes the combined size, requests it once, constructs $C$ at the start and $T$ in the rest with placement new: $A=1$.
3. If each allocation costs $c$ (call overhead plus a header of $h$ bytes), the time is $2c$ versus $c$ and the overhead bytes are $2h$ versus $h$.
4. Locality: the object and counters share a cache line in the combined layout, so the first access after `use_count()` is cheaper.
5. The trade-off: the combined block is freed only when both strong and weak counts reach zero.

**Interpretation.** Prefer `make_shared` unless a custom deleter, a huge object with long-lived weak pointers, or a private constructor forces the other form.

**Worked check.** Program 4 counts with a replaced `operator new`: `12` (1 allocation vs 2).

### 4.5 Bounds, safe copying and overflow in size computations

**Statement.** An array access $a[i]$ with $N$ elements is safe iff $0\le i<N$; a block allocation for $n$ elements is safe from wrap-around iff $n\le\lfloor\text{SIZE\_MAX}/\mathrm{sizeof}(T)\rfloor$; a formatted write of length $m$ into capacity $B$ is complete iff the returned value $r$ satisfies $r<B$.

**Derivation.**

1. Valid indices are $0,\dots,N-1$. An index $i=N$ designates the one-past-the-end position, so the loop `for (i = 0; i <= N; ++i)` is off by one.
2. An allocation of $n$ elements requests $n\cdot\mathrm{sizeof}(T)$ bytes in `size_t` arithmetic. If the true product exceeds $\text{SIZE\_MAX}=2^{64}-1$, the stored value is the product modulo $2^{64}$, much smaller than needed, and a loop writing $n$ elements overflows. The condition $n\le\lfloor\text{SIZE\_MAX}/\mathrm{sizeof}(T)\rfloor$ is exactly "the product fits". `new T[n]` performs this check and throws `bad_array_new_length` (Program 3).
3. `snprintf(buf, B, ...)` writes at most $B-1$ characters plus a terminator and returns the length $r$ that would have been written. If $r\ge B$, the output was truncated; if $r<B$ it was complete (Program 6: $r=11\ge8$, so truncated to `truncat`).
4. For an unsigned length $m$ and capacity $B$, the check $m\le B-o$ must be written so that the subtraction cannot wrap: test $o\le B$ first.

**Interpretation.** Always check lengths *before* the operation, in a form that cannot itself overflow.

**Worked check.** $\mathrm{sizeof}(\mathrm{int})=4$: the largest safe $n$ is $\lfloor(2^{64}-1)/4\rfloor=2^{62}-1$; for $n=2^{62}$ the product $2^{64}$ wraps to $0$.

### 4.6 Exception safety of RAII and the counting identity

**Statement.** If every owned resource is held by an object whose destructor releases it, then for any sequence of operations, normal or exceptional, $\text{live}=\text{allocs}-\text{frees}$ returns to its starting value when the scope exits.

**Derivation.**

1. Model each acquisition as event $a_k$ (allocs increases by one) executed in a constructor of an object $o_k$.
2. Stack unwinding destroys every fully constructed automatic object, in reverse order, on every exit. The destructor of $o_k$ executes the matching free event.
3. Hence every $a_k$ has exactly one matching free event on every path, so $\text{allocs}-\text{frees}$ is unchanged by the scope.
4. A *partially constructed* object whose constructor throws is not destroyed, but its fully constructed members and bases are; so a resource acquired by a member object is released, while one acquired by a raw pointer in the constructor body *before* the throw is leaked (the reason to use RAII members).

**Interpretation.** The identity makes leak testing mechanical: assert the counter is unchanged around a unit of work (Program 3).

**Worked check.** `risky_raw(true)` changes live by $+1$ (the `delete` is skipped); `risky_raii(true)` changes it by $0$.

### 4.7 Optimisation under the no-UB assumption

**Statement.** A compiler may replace an expression by any value consistent with the *defined* executions only.

**Derivation.**

1. For signed `x`, the value `x + 1` is defined only if $x<\text{INT\_MAX}$.
2. Under that assumption, mathematically $x+1>x$ for every defined execution.
3. Therefore `x + 1 > x` may be replaced by the constant `true`; the case $x=\text{INT\_MAX}$ is outside the defined executions, so the compiler need not handle it.
4. Likewise, after `*p` (a dereference), $p\ne\text{null}$ must hold in every defined execution, so a later `if (p == nullptr)` may be removed.

**Interpretation.** A check performed *after* the undefined operation does not protect against it. Test before use, or use constructs with defined behaviour, such as `__builtin_add_overflow` (Program 6).

**Worked check.** Program 6: `checked_add(INT_MAX, 1, r)` returns `false` because the overflow is detected without executing a signed overflow.

---


## 5. Executable Models (C++)

All programs are complete, were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, x86-64 Linux, no warnings) and run; the outputs below are the real captured outputs. Programs 3 and 4 replace the global `operator new`/`operator delete` with counting versions so that allocations can be observed. Sizes and alignments are platform dependent.

### 5.1 Storage durations, references, pointer arithmetic and decay

**Pseudocode.**

```text
tick(): static counter and automatic counter, print both
call tick three times; print a global
x = 10; r is a reference to x; p points to x
r = 11; *p += 1; then re-point p to y; r += 1
new int(7), compare its address with &x, delete it
a = {10, 20, 30, 40, 50}; q = a + 2
print *q, *(q+1), q[-1], q - a, &a[4] - &a[1], a[2] == 2[a]
sum(first, last) over [a, a+5) and [a+1, a+3)
print sizeof(a), element count, sizeof of a decayed parameter
pp = &q; print **pp and sizeof(pp)
```

```cpp
// Program 1: storage durations, references, pointer arithmetic
#include <cstddef>
#include <iostream>
#include <iterator>

int g_total = 100;  // static storage duration

void tick() {
    static int calls = 0;  // static: lives for the whole program
    int fresh = 0;         // automatic: new on every call
    ++calls;
    ++fresh;
    std::cout << calls << fresh << ' ';
}
int sum(const int* first, const int* last) {
    int s = 0;
    for (const int* p = first; p != last; ++p) s += *p;
    return s;
}
std::size_t ptr_size(const int* a) {
    return sizeof(a);
}

int main() {
    tick();
    tick();
    tick();
    std::cout << g_total << '\n';

    int x = 10;
    int& r = x;   // alias: must be bound, cannot be reseated
    int* p = &x;  // pointer: holds an address, can be reseated
    r = 11;
    *p += 1;
    int y = 50;
    p = &y;  // p now points elsewhere; r still names x
    r += 1;
    std::cout << x << ' ' << *p << ' ' << (&r == &x) << '\n';

    int* heap = new int(7);
    std::cout << *heap << ' ' << (heap != &x) << '\n';
    delete heap;
    int* none = nullptr;
    std::cout << (none == nullptr) << ' ' << !none << '\n';

    int a[5] = {10, 20, 30, 40, 50};
    int* q = a;  // array-to-pointer decay
    q += 2;
    std::cout << *q << ' ' << *(q + 1) << ' ' << q[-1] << ' '
              << (q - a) << ' ' << (&a[4] - &a[1]) << ' '
              << (a[2] == 2 [a]) << '\n';
    std::cout << sum(a, a + 5) << ' ' << sum(a + 1, a + 3)
              << '\n';
    std::cout << sizeof(a) << ' ' << sizeof(a) / sizeof(a[0])
              << ' ' << ptr_size(a) << ' ' << std::size(a) << ' '
              << (std::end(a) - std::begin(a)) << '\n';
    int** pp = &q;
    std::cout << **pp << ' ' << sizeof(pp) << '\n';
    return 0;
}
```

*Output:*

```text
11 21 31 100
13 50 1
7 1
1 1
30 40 20 2 3 1
150 50
20 5 8 5 5
30 8
```

**Reading the output.** `tick()` prints `11 21 31`: the static `calls` is $1,2,3$ while the automatic `fresh` is $1$ each time; then the global `100`. For `x`, the writes through `r` and `*p` give $12$, `p = &y` re-points only the pointer, and `r += 1` makes `x` equal to $13$ while `*p` is still `50`; `&r == &x` is true (`1`). The heap `int` holds `7` and its address differs from `&x`. The next line shows that `nullptr` compares equal to `nullptr` and is false in a boolean test. For the array: `*q` is `30`, `*(q+1)` is `40`, `q[-1]` is `20`, `q - a` is `2`, `&a[4] - &a[1]` is `3`, and `a[2] == 2[a]` is `1`. The sums are $10+20+30+40+50=150$ and $20+30=50$. `sizeof(a)` is $20$ and the element count is $5$, but the decayed parameter has the size of a pointer, $8$; `std::size` and `std::end - std::begin` still give `5`. Finally `**pp` is `30` and a pointer is $8$ bytes.

**Complexity.** Pointer arithmetic, dereference and comparison are $O(1)$; `sum` is $O(n)$. **Edge cases:** the end pointer `a + 5` is formed and compared but never dereferenced; a pointer parameter loses the array size, so the function takes a pair of pointers; `delete heap` is followed by no further use of `heap`.

### 5.2 Const forms, lvalue and rvalue references

**Pseudocode.**

```text
p1: pointer to const int; p2: const pointer to int; p3: both
static_assert which assignments are allowed for each
f(int&), f(const int&), f(int&&)
call f with: lvalue, const lvalue, literal, move(i), i+1, named rref
kind(T&&): print L if T is an lvalue reference, else R
bind a const reference to a returned temporary; print it
slot(arr, i) returns int&; assign through the call
write through p2, re-point p1, print a, *p1, *p3
```

```cpp
// Program 2: const with pointers, lvalue and rvalue references
#include <iostream>
#include <string>
#include <type_traits>
#include <utility>

int a = 1;
const int* p1 = &a;        // pointer to const int
int* const p2 = &a;        // const pointer to int
const int* const p3 = &a;  // both

static_assert(std::is_assignable_v<decltype(p1)&, const int*>);
static_assert(!std::is_assignable_v<decltype(*p1), int>);
static_assert(!std::is_assignable_v<decltype(p2)&, int*>);
static_assert(std::is_assignable_v<decltype(*p2), int>);
static_assert(!std::is_assignable_v<decltype(p3)&, int*>);
static_assert(!std::is_assignable_v<decltype(*p3), int>);

void f(int&) {
    std::cout << "lvalue\n";
}
void f(const int&) {
    std::cout << "const lvalue\n";
}
void f(int&&) {
    std::cout << "rvalue\n";
}

template <class T>
const char* kind(T&&) {  // forwarding reference
    return std::is_lvalue_reference_v<T> ? "L" : "R";
}
std::string make() {
    return "temporary";
}
int& slot(int* arr, int i) {
    return arr[i];
}

int main() {
    int i = 1;
    const int ci = 2;
    f(i);
    f(ci);
    f(3);
    f(std::move(i));
    f(i + 1);
    int&& rr = 5;
    f(rr);  // a named rvalue reference is an lvalue
    std::cout << kind(i) << kind(ci) << kind(3) << kind(rr)
              << '\n';
    const std::string& s = make();  // lifetime extended
    std::cout << s << ' ' << s.size() << '\n';
    int arr[3] = {1, 2, 3};
    slot(arr, 2) = 99;  // a function returning a reference is
    std::cout << arr[2] << '\n';  // an lvalue
    *p2 = 5;
    p1 = &i;
    std::cout << a << ' ' << *p1 << ' ' << *p3 << '\n';
    return 0;
}
```

*Output:*

```text
lvalue
const lvalue
rvalue
rvalue
rvalue
lvalue
LLRL
temporary 9
99
5 1 5
```

**Reading the output.** The `static_assert`s compile, so the const rules hold: `p1` can be re-pointed but `*p1` cannot be assigned; `p2` cannot be re-pointed but `*p2` can; `p3` allows neither. The six calls print `lvalue`, `const lvalue`, `rvalue`, `rvalue`, `rvalue` and, for the *named* rvalue reference `rr`, `lvalue`. In `kind`, `i` and `ci` give `T = int&` and `T = const int&` (so `L L`), the literal `3` gives `T = int` (`R`), and `rr` is an lvalue expression, so `L`: the line `LLRL`. The reference `s` extends the temporary's life: `temporary 9`. `slot(arr, 2) = 99` is legal because the call is an lvalue, so `arr[2]` becomes `99`. The last line shows `a` is `5` after `*p2 = 5`, `*p1` is `1` after `p1 = &i`, and `*p3` is `5`.

**Complexity.** All operations are $O(1)$ apart from the string copy elided by the const reference. **Edge cases:** `kind(rr)` shows that the *name* of an rvalue reference is an lvalue; `const std::string&` extends the lifetime only for a temporary bound directly, not for one reached through another call.

### 5.3 `new` and `delete`, leaks, RAII, placement new

**Pseudocode.**

```text
replace operator new/delete with counting versions; live = a - f
IntBox: owns one heap int; destructor deletes; copying deleted
new int(5); delete; new int[4]; delete[]   (print live each time)
Widget prints on construct and destroy: new, new[] and delete[]
leak(): allocate and forget
risky_raw(fail): new, throw before delete
risky_raii(fail): IntBox, throw
new int[huge] caught as bad_alloc
placement new into an aligned buffer; explicit destructor call
print the final live count
```

```cpp
// Program 3: new/delete, leaks, RAII (counting allocator)
#include <cstdlib>
#include <iostream>
#include <new>
#include <stdexcept>

static int g_allocs = 0, g_frees = 0;
void* operator new(std::size_t n) {
    ++g_allocs;
    if (void* p = std::malloc(n)) return p;
    throw std::bad_alloc();
}
void operator delete(void* p) noexcept {
    if (p) {
        ++g_frees;
        std::free(p);
    }
}
void operator delete(void* p, std::size_t) noexcept {
    operator delete(p);
}
int live() {
    return g_allocs - g_frees;
}

struct Widget {
    int id;
    explicit Widget(int i) : id(i) {
        std::cout << "W" << id << ' ';
    }
    ~Widget() { std::cout << "~W" << id << ' '; }
};
class IntBox {  // RAII owner of one heap int
public:
    explicit IntBox(int v) : p_(new int(v)) {}
    ~IntBox() { delete p_; }
    IntBox(const IntBox&) = delete;
    IntBox& operator=(const IntBox&) = delete;
    int get() const { return *p_; }

private:
    int* p_;
};

void leak() {
    int* p = new int(1);
    (void)p;  // pointer goes out of scope, memory does not
}
void risky_raw(bool fail) {
    int* p = new int(2);
    if (fail) throw std::runtime_error("boom");
    delete p;
}
void risky_raii(bool fail) {
    IntBox b(2);
    if (fail) throw std::runtime_error("boom");
}

int main() {
    int base = live();
    int* p = new int(5);
    std::cout << live() - base << ' ';
    delete p;
    int* arr = new int[4]{1, 2, 3, 4};
    std::cout << live() - base << ' ' << arr[3] << ' ';
    delete[] arr;
    std::cout << live() - base << '\n';
    Widget* w = new Widget(1);
    delete w;
    Widget* ws = new Widget[2]{Widget(2), Widget(3)};
    delete[] ws;
    std::cout << '\n';
    leak();
    std::cout << "after leak: " << live() - base << '\n';
    try {
        risky_raw(true);
    } catch (const std::exception&) {
    }
    std::cout << "after raw throw: " << live() - base << '\n';
    try {
        risky_raii(true);
    } catch (const std::exception&) {
    }
    std::cout << "after RAII throw: " << live() - base << '\n';
    volatile std::size_t huge = ~std::size_t(0) / 2;
    try {
        int* big = new int[huge];
        delete[] big;
    } catch (const std::bad_alloc&) {
        std::cout << "bad_alloc caught\n";
    }
    alignas(Widget) unsigned char buf[sizeof(Widget)];
    Widget* pw =
        new (buf) Widget(9);  // placement new: no allocation
    pw->~Widget();            // explicit destructor call
    std::cout << '\n' << live() - base << '\n';
    return 0;
}
```

*Output:*

```text
1 1 4 0
W1 ~W1 W2 W3 ~W3 ~W2 
after leak: 1
after raw throw: 2
after RAII throw: 2
bad_alloc caught
W9 ~W9 
2
```

**Reading the output.** The first line shows live counts $1$ (after `new int(5)`), $1$ (after `delete`, then `new int[4]`), the element `4`, and $0$ after `delete[]`. The second line shows construction and destruction order: `W1 ~W1`, then for the array `W2 W3` and, with `delete[]`, `~W3 ~W2` (reverse order). `leak()` leaves one block (`after leak: 1`); `risky_raw(true)` throws before `delete`, adding another (`2`); `risky_raii(true)` throws too, but the destructor of `IntBox` runs during unwinding and the count stays `2`. The absurd request `new int[huge]` throws `bad_array_new_length`, caught as `std::bad_alloc`. The placement-new object prints `W9` and, after the explicit destructor call, `~W9`, with no allocation, so the final live count is the two leaked blocks: `2`.

**Complexity.** Each allocation is $O(1)$ amortised (allocator dependent); `delete[]` runs $n$ destructors, $O(n)$. **Edge cases:** `new[]` and `delete[]` must pair; the constructor of an element that throws would destroy those already built; destructors never throw.

### 5.4 `unique_ptr`, `shared_ptr`, `weak_ptr`, `make_*` and ownership transfer

**Pseudocode.**

```text
Res prints +name / -name; Animal and Cat have virtual destructors
adopt() returns unique_ptr<Animal> holding a Cat      (source)
sink(unique_ptr<Res>) takes ownership                 (sink)
borrow(const Res&) uses without owning                (borrow)
a = make_unique; borrow(*a); b = move(a); sink(move(b))
make_unique<int[]>(3); wrap a raw pointer; get; release; delete
s1 = make_shared; copy to s2 in a block; print use_count
w = weak_ptr(s1); lock; reset; check expired and lock again
count allocations of make_shared<int> and shared_ptr<int>(new int)
print sizeof of unique_ptr and shared_ptr
```

```cpp
// Program 4: unique_ptr, shared_ptr, weak_ptr, make_*, transfer
#include <cstdlib>
#include <iostream>
#include <memory>
#include <string>
#include <utility>

static int g_allocs = 0;
void* operator new(std::size_t n) {
    ++g_allocs;
    if (void* p = std::malloc(n)) return p;
    throw std::bad_alloc();
}
void operator delete(void* p) noexcept {
    std::free(p);
}
void operator delete(void* p, std::size_t) noexcept {
    std::free(p);
}

struct Res {
    const char* name;
    explicit Res(const char* n) : name(n) {
        std::cout << '+' << name << ' ';
    }
    ~Res() { std::cout << '-' << name << ' '; }
};
struct Animal {
    virtual const char* sound() const { return "?"; }
    virtual ~Animal() { std::cout << "~Animal "; }
};
struct Cat : Animal {
    const char* sound() const override { return "meow"; }
    ~Cat() override { std::cout << "~Cat "; }
};

std::unique_ptr<Animal> adopt() {  // source: returns ownership
    return std::make_unique<Cat>();
}
void sink(std::unique_ptr<Res> p) {  // sink: takes ownership
    std::cout << "sink(" << p->name << ") ";
}
void borrow(const Res& r) {
    std::cout << "borrow(" << r.name << ") ";
}

int main() {
    auto a = std::make_unique<Res>("a");
    borrow(*a);
    auto b = std::move(a);  // ownership moves; a becomes empty
    std::cout << (a == nullptr) << ' ' << b->name << ' ';
    sink(std::move(b));
    std::cout << (b == nullptr) << '\n';

    {
        auto pet = adopt();
        std::cout << pet->sound() << ' ';
    }
    std::cout << '\n';

    auto arr =
        std::make_unique<int[]>(3);  // delete[] is automatic
    arr[1] = 7;
    Res* raw = new Res("raw");
    std::unique_ptr<Res> owner(
        raw);  // raw is observed, not owned
    std::cout << arr[0] << arr[1] << ' ' << (owner.get() == raw)
              << ' ';
    Res* freed = owner.release();  // give up ownership
    delete freed;
    std::cout << '\n';

    auto s1 = std::make_shared<Res>("s");
    std::cout << s1.use_count() << ' ';
    {
        auto s2 = s1;  // shares ownership
        std::cout << s1.use_count() << ' ';
    }
    std::cout << s1.use_count() << '\n';
    std::weak_ptr<Res> w = s1;  // observes without owning
    std::cout << w.use_count() << w.expired() << ' ';
    if (auto locked = w.lock())
        std::cout << locked.use_count() << ' ';
    s1.reset();  // last owner gone: object destroyed
    std::cout << w.expired() << (w.lock() == nullptr) << '\n';

    int before = g_allocs;
    auto m = std::make_shared<int>(1);
    int one_block = g_allocs - before;
    before = g_allocs;
    std::shared_ptr<int> n(new int(1));
    int two_blocks = g_allocs - before;
    std::cout << one_block << two_blocks << ' '
              << sizeof(std::unique_ptr<Res>) << ' '
              << sizeof(std::shared_ptr<Res>) << '\n';
    return 0;
}
```

*Output:*

```text
+a borrow(a) 1 a sink(a) -a 1
meow ~Cat ~Animal 
+raw 07 1 -raw 
+s 1 2 1
10 2 -s 11
12 8 16
```

**Reading the output.** `make_unique` prints `+a`; `borrow` prints `borrow(a)`; after `std::move`, `a == nullptr` is `1` and `b->name` is `a`; `sink` prints `sink(a)` and its by-value parameter dies at the closing brace, printing `-a`, after which `b == nullptr` is `1`. The factory returns a `Cat` as `unique_ptr<Animal>`; the line shows `meow` and, because `~Animal` is virtual, `~Cat ~Animal`. The array elements print `07` (value-initialised `0`, then `7`); `owner.get() == raw` is `1`; after `release()` the pointer is deleted manually (`-raw`). For the shared object: `+s`, then counts `1 2 1` (copy in an inner block). The weak pointer sees `use_count()` $1$ and `expired()` false (`10`); inside `if (auto locked = w.lock())` the count is `2`; `s1.reset()` destroys the object (`-s`); then `expired()` is `1` and `lock()` returns null (`1`). The last line prints `12` (one allocation for `make_shared`, two for the constructor form), a `unique_ptr` of $8$ bytes and a `shared_ptr` of $16$.

**Complexity.** `unique_ptr` operations are $O(1)$ with no overhead over a raw pointer; copying a `shared_ptr` is $O(1)$ with an atomic increment. **Edge cases:** `release()` transfers responsibility to the caller; moved-from `unique_ptr`s are null and may be assigned again; `weak_ptr::lock` must be tested before use; `sink` receives the pointer by value, so the caller *must* write `std::move`.

### 5.5 Circular references and custom deleters

**Pseudocode.**

```text
Node: name, shared_ptr next; static live counter
block { a = Node("a"); b = Node("b"); a.next = b; b.next = a;
        print use counts }          -> destructors never run
print live nodes
Node2: shared_ptr next, weak_ptr prev
block { a, b; a.next = b; b.prev = a; print use counts }
open_handle/close_handle count open handles
unique_ptr with function-pointer deleter; with lambda deleter
shared_ptr with a deleter; unique_ptr<int, decltype(&free)>
print the sizes
```

```cpp
// Program 5: circular references and custom deleters
#include <cstdlib>
#include <iostream>
#include <memory>
#include <string>

struct Node {  // strong pointers both ways
    std::string name;
    std::shared_ptr<Node> next;
    explicit Node(std::string n) : name(std::move(n)) { ++live; }
    ~Node() {
        std::cout << '~' << name << ' ';
        --live;
    }
    static inline int live = 0;
};
struct Node2 {  // back pointer is weak
    std::string name;
    std::shared_ptr<Node2> next;
    std::weak_ptr<Node2> prev;
    explicit Node2(std::string n) : name(std::move(n)) {}
    ~Node2() { std::cout << '~' << name << ' '; }
};

struct Handle {
    int fd;
};
int g_open = 0;
Handle* open_handle(int fd) {
    ++g_open;
    return new Handle{fd};
}
void close_handle(Handle* h) {
    std::cout << "close(" << h->fd << ") ";
    --g_open;
    delete h;
}

int main() {
    {
        auto a = std::make_shared<Node>("a");
        auto b = std::make_shared<Node>("b");
        a->next = b;
        b->next = a;
        std::cout << a.use_count() << b.use_count() << ' ';
    }
    std::cout << "leaked nodes: " << Node::live << '\n';
    {
        auto a = std::make_shared<Node2>("a");
        auto b = std::make_shared<Node2>("b");
        a->next = b;
        b->prev = a;  // weak: does not add to the count
        std::cout << a.use_count() << b.use_count() << ' ';
    }
    std::cout << "\n";

    {
        std::unique_ptr<Handle, void (*)(Handle*)> h(
            open_handle(3), &close_handle);
        std::cout << "open=" << g_open << ' ';
    }
    std::cout << "open=" << g_open << '\n';
    auto lambda_del = [](Handle* h) { close_handle(h); };
    std::unique_ptr<Handle, decltype(lambda_del)> h2(
        open_handle(4), lambda_del);
    std::shared_ptr<Handle> h3(open_handle(5), close_handle);
    std::unique_ptr<int, decltype(&std::free)> mem(
        static_cast<int*>(std::malloc(4 * sizeof(int))),
        &std::free);
    mem.get()[3] = 42;
    std::cout << mem.get()[3] << ' ' << sizeof(h2) << ' '
              << sizeof(
                     std::unique_ptr<Handle, void (*)(Handle*)>)
              << ' ' << sizeof(h3) << '\n';
    return 0;
}
```

*Output:*

```text
22 leaked nodes: 2
12 ~a ~b 
open=1 close(3) open=0
42 8 16 16
close(5) close(4) 
```

**Reading the output.** In the strong cycle both counts are `2` (`22`); when the two locals die, each count drops to `1`, no destructor runs, and `Node::live` stays `2`: `leaked nodes: 2`. With a weak back pointer the counts are `1` and `2` (`12`): at the end of the block `b`'s local dies (count $2\to1$), then `a`'s local dies ($1\to0$), `~a` runs and releases `a->next`, so `b` reaches $0$ and `~b` runs: `~a ~b`. The handle with a function-pointer deleter shows `open=1`, then `close(3)` when the block ends and `open=0`. The `malloc`ed array is released by `free` and holds `42`; the sizes are $8$ for the captureless lambda deleter, $16$ for the function-pointer deleter and $16$ for the `shared_ptr`. At the end of `main`, the objects die in reverse order of declaration: `mem` (silently via `free`), `h3` (`close(5)`), then `h2` (`close(4)`).

**Complexity.** Destruction of a chain of $n$ nodes is $O(n)$ and recursive (very long chains can overflow the stack: release iteratively). **Edge cases:** a deleter is not called for a null `unique_ptr`; the `shared_ptr` deleter is stored in the control block and is not part of the type.

### 5.6 Bounds, undefined-behaviour-free checks and alignment

**Pseudocode.**

```text
v.at(5) on a 3-element vector: catch out_of_range
sum_span(span): sum over a std::array and over a 2-element subspan
snprintf "truncate-me" into char[8]: print return value, contents
checked_add(a, b, out) with __builtin_add_overflow
unsigned wrap: ++UINT_MAX; checked_div throws on zero
print alignof of basic types, max_align_t, an alignas(64) struct
alignas(32) buffer: address mod 32
std::align(16, 8) inside the buffer starting at offset 1
operator new with align_val_t 64: address mod 64
```

```cpp
// Program 6: bounds, safe-by-construction checks, alignment
#include <array>
#include <climits>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <iostream>
#include <memory>
#include <new>
#include <span>
#include <stdexcept>
#include <vector>

bool checked_add(int a, int b, int& out) {
    return !__builtin_add_overflow(a, b, &out);
}
int checked_div(int a, int b) {
    if (b == 0) throw std::domain_error("divide by zero");
    if (a == INT_MIN && b == -1)
        throw std::overflow_error("overflow");
    return a / b;
}
int sum_span(std::span<const int> s) {
    int t = 0;
    for (int v : s) t += v;  // length travels with the pointer
    return t;
}
struct alignas(64) Line {
    char data[10];
};

int main() {
    std::vector<int> v{1, 2, 3};
    try {
        std::cout << v.at(5) << '\n';
    } catch (const std::out_of_range&) {
        std::cout << "out_of_range ";
    }
    std::array<int, 4> arr{4, 5, 6, 7};
    std::cout << sum_span(arr) << ' '
              << sum_span({arr.data() + 1, 2}) << '\n';
    char buf[8];
    const char* volatile text = "truncate-me";
    int n = std::snprintf(buf, sizeof buf, "%s", text);
    std::cout << n << ' ' << buf << ' ' << sizeof buf << '\n';

    int r = 0;
    std::cout << checked_add(INT_MAX, 1, r)
              << checked_add(2, 3, r) << r << ' ';
    unsigned u = UINT_MAX;
    ++u;  // unsigned arithmetic wraps by definition
    std::cout << u << ' ';
    try {
        checked_div(1, 0);
    } catch (const std::domain_error& e) {
        std::cout << e.what() << '\n';
    }

    std::cout << alignof(char) << alignof(short) << alignof(int)
              << alignof(double) << ' '
              << alignof(std::max_align_t) << ' ' << alignof(Line)
              << ' ' << sizeof(Line) << '\n';
    alignas(32) char block[64];
    std::cout << (reinterpret_cast<std::uintptr_t>(block) % 32)
              << ' ';
    void* ptr = block + 1;
    std::size_t space = sizeof block - 1;
    void* al = std::align(16, 8, ptr, space);
    std::cout << (al != nullptr)
              << (reinterpret_cast<std::uintptr_t>(al) % 16)
              << ' ' << (sizeof block - 1 - space) << ' ';
    void* big = ::operator new(100, std::align_val_t{64});
    std::cout << (reinterpret_cast<std::uintptr_t>(big) % 64)
              << '\n';
    ::operator delete(big, std::align_val_t{64});
    return 0;
}
```

*Output:*

```text
out_of_range 22 11
11 truncat 8
015 0 divide by zero
1248 16 64 64
0 10 15 0
```

**Reading the output.** `v.at(5)` throws, so `out_of_range` is printed instead of a value; the span sums are $4+5+6+7=22$ and, for the subspan of two elements starting at index $1$, $5+6=11$. `snprintf` wrote `truncat` (seven characters and a terminator) into the 8-byte buffer and returned $11$, the full length: $11\ge8$ means truncation. `checked_add(INT_MAX, 1, r)` is `0` (overflow detected, no undefined operation), `checked_add(2, 3, r)` is `1` with `r = 5`; unsigned `UINT_MAX + 1` wraps to `0`; the zero divisor is reported as `divide by zero`. The alignments of `char`, `short`, `int`, `double` are `1 2 4 8`, that of `max_align_t` is $16$, and `Line` is aligned to $64$ with size $64$. The `alignas(32)` block's address is a multiple of $32$ (`0`); starting at offset $1$, `std::align(16, 8)` succeeds (`1`), returns a multiple of $16$ (`0`) and skipped $15$ bytes; the aligned `operator new` returns a multiple of $64$ (`0`).

**Complexity.** All checks are $O(1)$; `sum_span` is linear in the span length. **Edge cases:** `snprintf` always terminates when the capacity is positive; `std::align` returns null and leaves the pointer unchanged if the buffer is too small; the aligned `operator new` must be paired with the aligned `operator delete`.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: The live-allocation counter of Program 3

**Problem.** Derive the printed values `1 1 4 0` and the later counters.

**Given.** Counting `operator new`/`operator delete`; `base` is the live count at the start of `main`.

**Required.** The value of $\text{live}-\text{base}$ after each statement.

**Approach.** Each successful `new` adds one; each `delete` or `delete[]` of that block subtracts one; a throw that skips a `delete` leaves the block live.

**Solution.**

| Statement | Allocs | Frees | live $-$ base |
|---|---|---|---|
| `int* p = new int(5);` | +1 | 0 | 1 (printed `1`) |
| `delete p;` | 0 | +1 | 0 |
| `int* arr = new int[4]{...};` | +1 | 0 | 1 (printed `1`, then `arr[3]` is `4`) |
| `delete[] arr;` | 0 | +1 | 0 (printed `0`) |
| `new Widget(1)` / `delete w` | +1 | +1 | 0 |
| `new Widget[2]` / `delete[] ws` | +1 | +1 | 0 |
| `leak();` | +1 | 0 | 1 |
| `risky_raw(true);` (throw before `delete`) | +1 | 0 | 2 |
| `risky_raii(true);` (destructor runs on unwinding) | +1 | +1 | 2 |
| `new (buf) Widget(9)` | 0 | 0 | 2 |

The first output line is `1 1 4 0` because the line prints the live count after `new int(5)`, then the count and `arr[3]` after the array allocation, then the count after `delete[]`.

**Interpretation.** The final value `2` is exactly the number of blocks whose release was skipped: the identity $L=\text{allocs}-\text{frees}$ is a mechanical leak detector.

### Worked Example 2: Addresses, element counts and padded arrays

**Problem.** An `int` array of 5 elements starts at address $2000$; a `double` array of 6 elements starts at $4000$; an array `Rec r[3]` of `struct Rec { char c; int i; char d; };` (size $12$) starts at $6000$. Find (a) the address of `ip + 3` for `int* ip = ia;`, (b) `dp - dq` and the address of `dp` for `double* dp = da + 5, *dq = da + 1;`, (c) `&r[2]` and the byte distance `(char*)&r[2] - (char*)&r[0]`, (d) the largest valid index and the end pointer of each array.

**Given.** $\mathrm{sizeof}(\text{int})=4$, $\mathrm{sizeof}(\text{double})=8$, $\mathrm{sizeof}(\text{Rec})=12$.

**Required.** Addresses and counts.

**Approach.** Apply $\text{addr}(p+k)=\text{addr}(p)+k\cdot\mathrm{sizeof}(T)$ and $p-q=(\text{addr}(p)-\text{addr}(q))/\mathrm{sizeof}(T)$.

**Solution.**

1. (a) $2000+3\cdot4=2012$.
2. (b) `dp` is at $4000+5\cdot8=4040$ and `dq` at $4008$; $\text{dp}-\text{dq}=(4040-4008)/8=4$.
3. (c) `&r[2]` is $6000+2\cdot12=6024$; the byte distance is $24$, but the element difference `&r[2] - &r[0]` is $2$.
4. (d) The largest valid index is $N-1$: $4$, $5$ and $2$. The end pointers are $2020$, $4048$ and $6036$; they may be compared but not dereferenced.

**Interpretation.** Pointer differences count elements, byte distances count bytes; padding is included in `sizeof(Rec)`, so the stride is $12$ and not $1+4+1=6$.

### Worked Example 3: Reference counts through the life of a shared object

**Problem.** Give `use_count()` and the expiry status of the `shared_ptr` and `weak_ptr` in Program 4 after each statement.

**Given.** `s1 = make_shared<Res>("s")`; `s2` is a copy in an inner block; `w = weak_ptr(s1)`; `locked = w.lock()`; `s1.reset()`.

**Required.** The counts $s$ (strong) and $w$ (weak).

**Approach.** Copying a `shared_ptr` adds one to $s$; a `weak_ptr` adds one to $w$ only; destruction or `reset` subtracts one; the object dies when $s=0$.

**Solution.**

| Statement | $s$ | $w$ | Object alive | Printed |
|---|---|---|---|---|
| `s1 = make_shared<Res>("s")` | 1 | 0 | yes | `+s`, `1` |
| `auto s2 = s1;` | 2 | 0 | yes | `2` |
| end of inner block | 1 | 0 | yes | `1` |
| `weak_ptr w = s1;` | 1 | 1 | yes | |
| `w.use_count()`, `w.expired()` | 1 | 1 | yes | `1`, `0` |
| `auto locked = w.lock();` | 2 | 1 | yes | `2` |
| end of the `if` (locked dies) | 1 | 1 | yes | |
| `s1.reset();` | 0 | 1 | destroyed | `-s` |
| `w.expired()`, `w.lock()` | 0 | 1 | no | `1`, null |

```mermaid
stateDiagram-v2
    [*] --> Alive: make_shared, s=1
    Alive --> Alive: copy or lock, s+1
    Alive --> Alive: destroy owner, s-1
    Alive --> Destroyed: s reaches 0
    Destroyed --> [*]: control block freed when w is 0
```

*Figure 19. States of a shared object. Copies and `lock()` stay in `Alive`; the object is destroyed when the strong count reaches zero; the control block outlives it while weak pointers exist.*

**Interpretation.** `weak_ptr` observes without influencing lifetime, and `lock()` is the safe way to turn an observation into a use.

### Worked Example 4: Tracing the cycle and its repair

**Problem.** For the two blocks of Program 5, give the strong counts at each step and explain why only the second block prints destructor lines.

**Given.** Block 1 uses `shared_ptr` both ways; block 2 uses `weak_ptr prev`.

**Required.** Counts and destructor events.

**Approach.** Track one count per object; an object is destroyed when its count reaches $0$.

**Solution.**

| Step (block 1) | $s(a)$ | $s(b)$ |
|---|---|---|
| `a`, `b` created (local variables) | 1 | 1 |
| `a->next = b` | 1 | 2 |
| `b->next = a` | 2 | 2 |
| end of block: `b`'s variable dies | 2 | 1 |
| end of block: `a`'s variable dies | 1 | 1 |

Neither count reaches $0$: `a` is held by `b->next` and `b` by `a->next`, so no destructor runs and two `Node` objects stay live.

| Step (block 2) | $s(a)$ | $s(b)$ |
|---|---|---|
| created | 1 | 1 |
| `a->next = b` | 1 | 2 |
| `b->prev = a` (weak) | 1 | 2 |
| `b`'s variable dies | 1 | 1 |
| `a`'s variable dies | 0 | 1 |
| `~a` runs, its `next` is released | | 0 |
| `~b` runs | | |

Result `~a ~b`.

```mermaid
flowchart LR
    subgraph Strong["Block 1"]
        A1["a: s=1"] -->|"next"| B1["b: s=1"]
        B1 -->|"next"| A1
    end
    subgraph Weak["Block 2"]
        A2["a: s=0"] -->|"next"| B2["b: s=0"]
        B2 -.->|"prev weak"| A2
    end
```

*Figure 20. End-of-block state of the two cases. In block 1 each node is kept alive by the other; in block 2 the weak link does not count, so `a` reaches zero first and releases `b`.*

**Interpretation.** The repair is structural: the direction that does not express ownership must not be a `shared_ptr`.

### Worked Example 5: A bump allocator and alignment

**Problem.** A 64-byte arena starts at an address that is a multiple of $64$. Requests (size, alignment) arrive in the order $(1,1)$, $(8,8)$, $(4,4)$, $(16,16)$. Compute the offset of each block, the final cursor and the wasted bytes.

**Given.** $\text{align\_up}(x,a)=(x+a-1)\mathbin{\&}\lnot(a-1)$; the cursor starts at $0$.

**Required.** Offsets, final cursor, padding.

**Approach.** For each request set `offset = align_up(cursor, a)` and `cursor = offset + size`.

**Solution.**

| Request | Cursor before | Offset | Cursor after | Padding added |
|---|---|---|---|---|
| (1, 1) | 0 | 0 | 1 | 0 |
| (8, 8) | 1 | 8 | 16 | 7 |
| (4, 4) | 16 | 16 | 20 | 0 |
| (16, 16) | 20 | 32 | 48 | 12 |

The cursor ends at $48\le64$, so every request fits. Useful bytes are $1+8+4+16=29$ and the padding is $7+12=19$; check: $29+19=48$. For the last request $\text{align\_up}(20,16)=(20+15)\mathbin{\&}\lnot15=35\mathbin{\&}\lnot15=32$.

```mermaid
flowchart LR
    subgraph Arena["64-byte arena"]
        b0["0: 1 B"] --- p0["1-7: pad"] --- b1["8-15: 8 B"] --- b2["16-19: 4 B"] --- p1["20-31: pad"] --- b3["32-47: 16 B"] --- f["48-63: free"]
    end
```

*Figure 21. The arena after the four requests. Padding (unused bytes) appears because each block must start at a multiple of its alignment; sorting requests by decreasing alignment would reduce the waste.*

**Interpretation.** A bump allocator is $O(1)$ per request, with no per-block header and release of the whole arena at once; its cost is the padding and the lack of individual `free`.

---

## 7. Comparative Analysis

### 7.1 Raw pointer, reference and the three smart pointers

| | Raw `T*` | `T&` | `unique_ptr<T>` | `shared_ptr<T>` | `weak_ptr<T>` |
|---|---|---|---|---|---|
| Owns the object | no (by convention) | no | yes, solely | yes, jointly | no |
| Can be null | yes | no | yes | yes | yes (expired) |
| Copyable | yes | yes (alias) | no | yes | yes |
| Cleans up automatically | no | no | yes | yes (last owner) | no |
| Overhead | none | none | none | counter, control block | counter read |
| Safe against dangling | no | no | owner is safe | owner is safe | detects expiry |
| Use for | borrowing, arrays, legacy APIs | parameters, aliases | default owner | shared lifetime | observers, back-pointers |

The decisive difference is *responsibility*: a raw pointer or reference says "use this"; a `unique_ptr` says "you must clean this up, and nobody else will"; a `shared_ptr` says "clean up if you are last".

```mermaid
flowchart TD
    A["Heap object needed?"] -- no --> B["Use a local or a member"]
    A -- yes --> C{"More than one owner needed?"}
    C -- no --> D["unique_ptr via make_unique"]
    C -- yes --> E{"Does a back reference exist?"}
    E -- no --> F["shared_ptr via make_shared"]
    E -- yes --> G["shared_ptr owners and weak_ptr back links"]
```

*Figure 22. Choosing an owner: prefer no heap, then `unique_ptr`, and only genuine multiple ownership justifies `shared_ptr`; back links use `weak_ptr`.*

### 7.2 Stack, heap and static storage

| | Automatic (stack) | Dynamic (heap) | Static |
|---|---|---|---|
| Allocation cost | pointer bump | allocator search, possible lock | none at run time |
| Lifetime | until the block ends | until `delete` | whole program |
| Size limit | small (about 1 to 8 MiB) | memory of the machine | fixed at link time |
| Release | automatic, reverse order | explicit or via owner | at exit, reverse order |
| Failure mode | stack overflow, dangling reference to a local | leak, double free, fragmentation, `bad_alloc` | initialisation-order problems |
| Typical content | small objects, handles | large or long-lived objects | tables, singletons, counters |

### 7.3 `malloc`/`free`, `new`/`delete`, containers and `make_*`; const forms

| | `malloc`/`free` | `new`/`delete` | `vector`, `string` | `make_unique`/`make_shared` |
|---|---|---|---|---|
| Runs constructors | no | yes | yes | yes |
| Failure | returns null | throws `bad_alloc` | throws | throws |
| Typed | no (`void*`) | yes | yes | yes |
| Release | manual `free` | manual `delete` | automatic | automatic |
| Arrays | manual size | `new[]`/`delete[]` | grows automatically | `make_unique<T[]>(n)` |
| Recommended | C interop only | library internals | default | default for single objects |

| Form | Reseat | Modify target | Typical use |
|---|---|---|---|
| `T*` | yes | yes | optional or array position |
| `const T*` | yes | no | read-only view |
| `T* const` | no | yes | fixed handle |
| `const T* const` | no | no | fixed read-only handle |
| `const T&` | n/a | no | read-only parameter |
| `T&&` | n/a | yes (temporary) | sink for moves |

Commonly confused: `std::move` moves nothing (it casts); `release()` does not delete (it surrenders); `reset()` deletes; `get()` leaves ownership with the smart pointer; `weak_ptr` does not extend lifetime.

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: a pre-allocated message pool for market data

A feed handler receives hundreds of thousands of messages per second. Allocating each message with `new` caused latency spikes when the allocator's lock was contended and when fragmented memory had to be searched. The team replaces it with a pool: one large block, allocated at start-up, divided into fixed-size slots each aligned to 64 bytes (the cache-line size, Section 4.2) to avoid false sharing between the receiver and consumer threads. A free list of slot indices replaces `malloc`; messages are constructed with placement new, destroyed with an explicit destructor call and returned to the list. Allocation is $O(1)$ and never calls the operating system on the hot path. The cost is a fixed capacity: an exhausted pool is a back-pressure event that must be handled, not an exception.

### 8.2 Case study: ownership handoff through an order pipeline

An order-routing pipeline has stages: parse, validate, risk-check, send. The `Order` is created by the parser and passed through lock-free queues as a `std::unique_ptr<Order>`. Each stage's function takes the pointer by value (a *sink*) and either passes it on or destroys it on rejection; stages never keep raw pointers to orders they have passed on. Because there is exactly one owner at any moment, there is no reference counting, no locks on the order and no possibility of a double free; a stage that needs to log an order borrows it by `const Order&`. In code review the rule is simple: a raw `Order*` may be used as a borrow within one call, never stored.

### 8.3 Case study: a subscriber registry with `weak_ptr`

A pricing service publishes quotes to subscribers that come and go (client sessions). The registry stores `std::weak_ptr<Session>`; each session is owned by the connection layer as a `shared_ptr`. When a quote is published, the service calls `lock()` on each weak pointer: a live session is sent the quote, an expired one is removed from the list. Storing `shared_ptr`s would keep disconnected sessions alive for ever (a logical leak), and storing raw pointers would risk calling a destroyed session. The `lock()` call is atomic with respect to the count, so the session cannot be destroyed between the check and the use.

### 8.4 Case study: wrapping a C library handle with a custom deleter

A market-data vendor ships a C library: `handle_t* vendor_open(const char*)` and `void vendor_close(handle_t*)`. Raw handles leaked whenever an exception occurred during configuration. The wrapper is `using Handle = std::unique_ptr<handle_t, decltype(&vendor_close)>;` created by a factory that throws if `vendor_open` returns null. Handles are moved into the worker object and closed automatically on every exit path; unit tests count the matching open and close calls (Program 5 uses the same pattern with `open_handle` and `close_handle`). For handles that must be shared by several components, the factory returns a `shared_ptr<handle_t>` constructed with the same deleter, so the type seen by clients does not change.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Mismatched or repeated release. `delete` on memory from `new[]` (or `delete[]` on a single object) is undefined behaviour, as is `delete` after `malloc` or `free` after `new`; deleting the same block twice (two raw pointers, or a pointer and a smart pointer that both believe they own it) corrupts the heap. Setting `p = nullptr` after `delete p` protects only *that* variable, not the copies. Use `make_unique`, which chooses the right form (`T` versus `T[]`), and never create two owners from one raw pointer.

> **Watch Out:** Returning or storing references and pointers that outlive their target. A function that returns the address of a local variable, a pointer into a `std::vector` that later reallocates, a reference to a temporary, a `[&]` lambda stored for later, and a `std::string_view` over a destroyed string are all dangling, and the program often *appears* to work because the dead memory has not yet been reused. Return by value, capture by value, keep the owner alive as long as any view or pointer, and run tests under AddressSanitizer.

> **Watch Out:** Misreading arrays and pointer arithmetic. `sizeof(p)` for a pointer parameter is the size of a pointer, not of the array (arrays decay); `a[N]` is one past the end; `for (i = 0; i <= n; ++i)` is an off-by-one; `v.size() - 1` wraps to a huge number for an empty vector; pointer subtraction and comparison are defined only within one array; `int a[5]; int* p = a + 7;` is already undefined even if you never dereference it. Pass `(pointer, size)` or `std::span`, and prefer range-based loops and `at()` where an exception is acceptable.

> **Watch Out:** Confusing the two places `const` can go. `const int*` is a pointer to a constant `int` (the target is frozen), `int* const` is a constant pointer (the pointer is frozen); `int**` does not convert to `const int**` (it would let you smuggle a const object into a modifiable pointer); `const_cast` followed by a write to an object that was defined `const` is undefined behaviour; a string literal has type `const char[N]`, so `char* s = "abc";` is ill-formed in modern C++. Read declarations from the name outward and use `const` by default.

> **Watch Out:** Smart-pointer misuse. Creating a second owner from `get()` (`std::unique_ptr<T> b(a.get());`) or from the same raw pointer twice (`shared_ptr<T> x(p), y(p);`) gives a double delete; `shared_ptr<T>(this)` inside a member function creates an independent control block (use `std::enable_shared_from_this`); `unique_ptr<T>(new T[n])` calls `delete` instead of `delete[]` (use `unique_ptr<T[]>` or `make_unique<T[]>`); using a pointer after `std::move` accesses null; passing `shared_ptr` by value on a hot path costs an atomic increment for nothing when a `const T&` would do; and `weak_ptr::lock()` must be tested for null before use.

> **Watch Out:** Using `shared_ptr` everywhere. Shared ownership hides the lifetime question instead of answering it: objects live "until the last reference goes away", destruction happens at unpredictable points and on unpredictable threads, and cycles (parent and child, observer and subject, a lambda holding the `shared_ptr` of the object that stores the lambda) are never freed. Make the owner a `unique_ptr` and pass raw pointers or references as borrows; where a child must refer to its parent, use a `weak_ptr` or a raw non-owning pointer; check `use_count()` only for debugging, never for logic in multi-threaded code.

> **Watch Out:** Treating undefined behaviour as "a wrong value" and rvalue references as "moved objects". A signed overflow, an uninitialised read or an out-of-bounds write does not merely give a wrong answer; the optimiser may delete later checks, so a program can fail far from the cause and pass in a debug build. A named `T&&` parameter is an lvalue (it needs `std::move` to be passed on as an rvalue), `std::move(x)` on a `const` object silently selects the copy overload, and a moved-from object must be assumed to be valid but unspecified: assign to it or destroy it, but do not read its value.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (storage classification).** State the storage duration, the region and the lifetime of each name in the following code.

```cpp
int counter = 0;
const char* msg = "hello";
void f(int n) {
    static int calls = 0;
    int local = n;
    int* h = new int[3];
    thread_local int t = 0;
    delete[] h;
}
```

*Solution.* `counter` and `msg` have **static** storage duration (the pointer variable `msg` in the data segment; the literal it points to is a read-only static array of type `const char[6]`), lifetime the whole program, initialised before `main`. `calls` is **static** duration with *function* scope: created once, kept between calls, initialised the first time control passes its declaration. `n` and `local` are **automatic** (stack), created at each call and destroyed on return. The pointer `h` is automatic, but the array it points to (`new int[3]`) has **dynamic** duration (heap) and lives until `delete[] h` runs (here, inside the same call). `t` has **thread** duration: one instance per thread, alive for that thread. Hence only `h`'s *pointee* is the programmer's responsibility; all other lifetimes are automatic.

**Question 2 (pointers and two-dimensional arrays).** Predict the output of the program and explain each value.

```cpp
#include <iostream>

int main() {
    int m[2][3] = {{1, 2, 3}, {4, 5, 6}};
    int(*row)[3] = m;  // pointer to an array of 3 ints
    std::cout << sizeof(m) << ' ' << sizeof(m[0]) << ' '
              << sizeof(*m) << ' ' << sizeof(m[0][0]) << '\n';
    std::cout << *(*(m + 1) + 2) << ' ' << m[1][2] << ' '
              << (*(row + 1))[0] << ' ' << *(m[0] + 4) << '\n';
    int* flat = &m[0][0];
    std::cout << flat[5] << ' ' << (row + 1 - row) << ' '
              << (&m[1][0] - &m[0][0]) << '\n';
    return 0;
}
```

*Solution.* The output, as captured by running it, is:

```text
24 12 12 4
6 6 4 5
6 1 3
```

`m` is an array of 2 arrays of 3 `int`s, so `sizeof(m) = 2*3*4 = 24`, `sizeof(m[0])` (one row) is $12$, `sizeof(*m)` is also a row ($12$, because `*m` is `m[0]`), and an element is $4$. In `*(*(m + 1) + 2)`, `m + 1` points to row 1 (the stride is a whole row), `*(m+1)` is that row, `+ 2` moves two `int`s and the dereference gives `6`, the same as `m[1][2]`. `row` has type `int(*)[3]` (pointer to a row), so `(*(row + 1))[0]` is the first element of row 1: `4`. `m[0] + 4` is the fifth `int` counting from the start (rows are contiguous), `5`. Through the flat pointer, `flat[5]` is `6`; `row + 1 - row` is `1` *row*, while `&m[1][0] - &m[0][0]` is `3` *ints*: the pointer type decides the unit.

**Question 3 (const declarations).** For each declaration state what is constant and whether the assignments are legal: `int* const a`, `const int* b`, `int const* c`, `const int* const* d`, `int* const* e`.

*Solution.* Read from the name outward. `a`: const pointer to `int` (cannot re-point, can write `*a`). `b`: pointer to `const int` (can re-point, cannot write `*b`). `c`: identical to `b` (`const` before or after the type name means the same). `d`: pointer to a *const pointer to const `int`*: neither `*d` (the inner pointer) nor `**d` can be assigned, but `d` itself can be re-pointed. `e`: pointer to a const pointer to `int`: `**e = 1` is legal, `*e = ...` is not. The compiler confirms this in a program that checks the facts with `static_assert`:

```cpp
#include <iostream>
#include <type_traits>

int main() {
    int x = 0;
    int* const a = &x;             // const pointer to int
    const int* b = &x;             // pointer to const int
    int const* c = &x;             // same as b
    const int* const* d = &b;      // ptr to const ptr
    int* const* e = &a;            // ptr to const ptr
    static_assert(std::is_same_v<decltype(b), decltype(c)>);
    static_assert(std::is_same_v<decltype(*a), int&>);
    static_assert(std::is_same_v<decltype(*b), const int&>);
    static_assert(std::is_same_v<decltype(**d), const int&>);
    static_assert(!std::is_assignable_v<decltype(*d), const int*>);
    static_assert(std::is_assignable_v<decltype(**e), int>);
    static_assert(!std::is_assignable_v<decltype(*e), int*>);
    static_assert(!std::is_convertible_v<const int*, int*>);
    static_assert(std::is_convertible_v<int*, const int*>);
    (void)a, (void)c, (void)d, (void)e;
    std::cout << "all declarations checked\n";
    return 0;
}
```

*Output:*

```text
all declarations checked
```

It compiles and prints the message, which proves that every `static_assert` holds, including that `int*` converts to `const int*` but not the reverse.

**Question 4 (value categories and overloads).** With the overloads `f(int&)`, `f(const int&)` and `f(int&&)`, which one is chosen for: `f(i)`, `f(c)` (`const int c`), `f(std::move(c))`, `f(i++)`, `f(++i)`, `f(*p)`, `f(arr[1])`, `f(make())` (returns `int`), `f(1.5)`, `f(static_cast<int&&>(i))`, `f(c + 1)`?

*Solution.* The captured output of a program calling these in order is:

```cpp
#include <iostream>
#include <utility>

void f(int&) { std::cout << "L "; }
void f(const int&) { std::cout << "CL "; }
void f(int&&) { std::cout << "R "; }
int make() { return 4; }

int main() {
    int i = 1;
    const int c = 2;
    int* p = &i;
    int arr[2] = {5, 6};
    f(i);
    f(c);
    f(std::move(c));
    f(i++);
    f(++i);
    f(*p);
    f(arr[1]);
    f(make());
    f(1.5);
    f(static_cast<int&&>(i));
    f(c + 1);
    std::cout << '\n';
    return 0;
}
```

*Output:*

```text
L CL CL R L L L R R R R 
```

The sequence `L CL CL R L L L R R R R` follows from the rules. A named non-const object is a modifiable lvalue: `L`; a `const` lvalue cannot bind to `int&`, so `CL`. `std::move(c)` yields a `const int&&` (an xvalue of const type); `int&&` cannot bind to a const rvalue, so the `const int&` overload is used: `CL`. Post-increment `i++` returns a prvalue copy: `R`; pre-increment `++i` returns an lvalue reference to `i`: `L`. `*p` and `arr[1]` designate objects: `L`. A function returning `int` by value gives a prvalue: `R`. `1.5` is converted to a temporary `int` (a prvalue) and then binds to `int&&` (the better match than `const int&`): `R`. The cast to `int&&` produces an xvalue: `R`. The sum `c + 1` is a prvalue: `R`.

**Question 5 (choosing an ownership type).** Choose the best type and justify it for: (a) a factory that returns a polymorphic strategy object; (b) a cache that must not keep objects alive; (c) a configuration snapshot read by many threads and replaced occasionally; (d) a handle returned by a C library that needs `lib_close`; (e) a node with a link back to its owner.

*Solution.* (a) `std::unique_ptr<Strategy>` returned by value: the caller is the sole owner, the base class needs a virtual destructor, and moving it costs nothing. (b) `std::weak_ptr<T>` values in the map: the cache can test `expired()` or `lock()` without extending lifetimes; users hold `shared_ptr`s. (c) `std::shared_ptr<const Config>`: readers copy the pointer (an atomic count, the pointee is immutable so no data race) and a writer publishes a new snapshot; old snapshots die when the last reader finishes. (d) `std::unique_ptr<Handle, decltype(&lib_close)>`: the custom deleter ties release to scope (Section 2.17). (e) the owner holds the children with `unique_ptr` (or `shared_ptr`), and the child keeps a raw non-owning pointer or a `weak_ptr` to the owner, so that no ownership cycle exists (Section 2.16). The common principle is the type states who cleans up.

**Question 6 (undefined behaviour and alignment).** (a) Which of these are undefined behaviour: `int x = INT_MAX; ++x;`, `unsigned u = 0; --u;`, `int a[3]; a[3] = 0;`, `int* p = nullptr; if (p) *p = 1;`, `delete` of a `new[]` block, `1 << 40` with a 32-bit `int`? (b) Find `sizeof` and `alignof` of `struct S { char a; long b; short c; };` and compute $\text{align\_up}(100,16)$.

*Solution.* (a) Undefined: the signed overflow `++x`; the write `a[3] = 0` (outside the array); `delete` on a `new[]` block; and `1 << 40` for a 32-bit `int` (the shift count is not smaller than the width). Defined: `--u` (unsigned arithmetic wraps to $2^{32}-1$), and `if (p) *p = 1;` (the dereference is guarded and never executes). (b) Offsets: `a` at $0$, `b` needs a multiple of $8$ so it goes to $8$ (ends at $16$), `c` at $16$ (ends at $18$). The largest alignment is $8$, so the size is rounded from $18$ up to $24$: `sizeof(S) = 24`, `alignof(S) = 8`. $\text{align\_up}(100,16)=(100+15)\mathbin{\&}\lnot15=115\mathbin{\&}\lnot15=112$, because $115=1110011_2$ and clearing the low four bits leaves $1110000_2=112$.

---

## 11. Independent Practice Questions

1. Given `int v[] = {3, 6, 9, 12, 15, 18}; int* p = v + 1; int* q = v + 5;` evaluate, in order and with the side effects of each statement visible to the next: `int a = *p++;`, `int b = *++p;`, `int c = *(q - 2);`, `long d = q - p;`, `int e = p[2];`, `(*p)++;`, and then state the final value of `p - v` and the contents of the array. Which of these expressions would become undefined if `q` were `v + 7`?

2. Consider `struct Dept; struct Emp { std::string name; std::weak_ptr<Dept> dept; ~Emp() { std::cout << "~" << name << ' '; } }; struct Dept { std::vector<std::shared_ptr<Emp>> staff; ~Dept() { std::cout << "~Dept "; } };`. In `main`, `auto d = std::make_shared<Dept>(); auto e1 = std::make_shared<Emp>(Emp{"Ann", d}); auto e2 = std::make_shared<Emp>(Emp{"Bob", d}); d->staff = {e1, e2};` and then `d` is reset before `e1` and `e2` go out of scope. Give `use_count()` of `d`, `e1` and `e2` after each statement, the exact output, and the result of `e1->dept.lock()` after the reset. Then explain what would change if `Emp::dept` were a `std::shared_ptr<Dept>`.

3. Write a class template `ScopeExit` that stores a callable and invokes it exactly once when the object is destroyed, unless `dismiss()` has been called. It must be non-copyable, movable (a moved-from guard must not run the action), and its destructor must be `noexcept`. Use it in a function that opens two resources in sequence and may throw between them, and state the order in which the actions run on the normal path and on the exceptional path.

4. Implement a minimal move-only owning pointer `Owner<T>` with: a constructor from `T*`, destructor, move constructor and move assignment, `get`, `release`, `reset`, `operator*`, `operator->` and `explicit operator bool`. Explain why the copy operations must be deleted by showing the double deletion that a defaulted copy would cause, and add a static counter that proves each object is deleted exactly once in a test that moves an `Owner` through two functions.

5. Find at least six distinct defects (leaks, dangling references, mismatched release, out-of-bounds access, double free and others) in the code below, state the consequence of each, and rewrite it using standard containers and smart pointers so that none remain.

```text
const char* label(int id) {
    char buf[8];
    std::sprintf(buf, "rec-%d", id);
    return buf;
}
int* grow(int* a, int n) {
    int* b = new int[2 * n];
    for (int i = 0; i <= n; ++i) b[i] = a[i];
    delete a;
    return b;
}
int main() {
    int* data = new int[4]{1, 2, 3, 4};
    int* p = &data[2];
    data = grow(data, 4);
    std::cout << *p << label(7) << '\n';
    int* q = data;
    delete[] data;
    delete[] q;
}
```

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Definition |
|---|---|
| Storage duration | automatic (block), static (program), dynamic (`new` to `delete`), thread |
| Pointer / reference | stored address, can be null and reseated / non-null alias bound once |
| Pointer arithmetic | `p + k` moves $k$ elements; valid inside the array or one past the end |
| Array decay | array expression becomes pointer to its first element; size is lost |
| `const T*` / `T* const` | pointee is read-only / pointer is fixed |
| Lvalue / rvalue | has identity / temporary whose resources may be taken |
| `new` / `delete` | allocate and construct / destroy and release; `new[]` pairs with `delete[]` |
| Leak | allocated, unreachable, never released |
| Dangling | refers to an object whose lifetime has ended |
| Buffer overflow | access outside $[0,N)$ of the block |
| Undefined behaviour | no requirements on the program once reached |
| Alignment | address must be a multiple of `alignof(T)` |
| RAII | acquire in the constructor, release in the destructor |
| Ownership | the entity responsible for destroying the object |

### 12.2 Smart pointers and ownership

| Item | Fact |
|---|---|
| `unique_ptr` | sole owner; move-only; size 8; `release()` surrenders, `reset()` deletes, `get()` observes |
| `shared_ptr` | counted shared owner; size 16; control block with strong and weak counts |
| `weak_ptr` | observer; `lock()` gives a `shared_ptr` or null; `expired()` tests |
| `make_unique`, `make_shared` | no naked `new`; `make_shared` uses one allocation |
| Deleter | `unique_ptr<T, D>` stores `D` (empty lambda free); `shared_ptr` type-erases it |
| Borrow / sink / source | `const T&` or `T*` / `unique_ptr<T>` by value / returns `unique_ptr<T>` |
| Cycle rule | owners point down; back links are `weak_ptr` or raw |
| Default choice | no heap, then `unique_ptr`, then `shared_ptr` |

### 12.3 Formulas

| Item | Formula | Legend |
|---|---|---|
| Pointer addition | $\text{addr}(p+k)=\text{addr}(p)+k\cdot\mathrm{sizeof}(T)$ | $k$ elements |
| Pointer difference | $p-q=(\text{addr}(p)-\text{addr}(q))/\mathrm{sizeof}(T)$ | same array |
| Subscript | $a[i]\equiv *(a+i)\equiv i[a]$ | definition |
| Align up | $(x+a-1)\mathbin{\&}\lnot(a-1)$ | $a$ power of two |
| Live blocks | $\text{live}=\text{allocs}-\text{frees}$ | counts of `new` and `delete` |
| Reference collapsing | $T\&\ \&\&\to T\&$; $T\&\&\ \&\&\to T\&\&$ | forwarding references |
| Safe size | $n\le\lfloor\text{SIZE\_MAX}/\mathrm{sizeof}(T)\rfloor$ | no wrap in $n\cdot\mathrm{sizeof}(T)$ |
| `shared_ptr` death | object at $s=0$; control block at $s+w=0$ | strong, weak counts |

### 12.4 Rules and traps

| Topic | Remember |
|---|---|
| Pairing | `new`/`delete`, `new[]`/`delete[]`, `malloc`/`free` |
| Bounds | valid indices $0,\dots,N-1$; end pointer not dereferenced |
| Lifetimes | automatic objects die in reverse order; temporaries at the semicolon |
| `const` | left of `*` freezes the pointee, right of `*` freezes the pointer; read from the name outward |
| Named `T&&` | is an lvalue; `std::move` is a cast |
| UB | signed overflow, null or dangling dereference, out of bounds, data race, wrong delete form |
| Defined | unsigned wrap-around, `at()` throwing, `snprintf` truncation with a return value |
| Traps | two owners of one raw pointer, `shared_ptr(this)`, `unique_ptr<T>(new T[n])`, cycles, returned references to locals, `v.size() - 1` |

**Checklist for any pointer:** (1) who owns the object; (2) is it alive for every use; (3) is the access inside $[0,N)$; (4) is the release matched to the allocation; (5) can a throw skip the release; (6) is the alignment adequate; (7) can a smart pointer or container replace it.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic uses topic 1 (types, references, conversions, `noexcept`) and topic 2 (constructors, destructors, the rule of five, `explicit`, virtual destructors), and prepares topic 4 (move semantics and perfect forwarding in depth, `std::forward`, structured bindings), topics 6 and 7 (templates, containers and allocators, which depend on alignment, `operator new` and `noexcept` moves), topic 5 (sanitizers, debuggers and static analysis that detect the errors catalogued here), Phase 2 (memory pools, arena allocators, ring buffers and cache-line alignment for the order book and market-data projects) and Phase 3 (`shared_ptr` across threads, atomics and lock-free structures where lifetime bugs are hardest).

**Established references.**

- Bjarne Stroustrup, *A Tour of C++* and *The C++ Programming Language* (resource management, RAII, smart pointers).
- Scott Meyers, *Effective Modern C++* (items on smart pointers, `std::move` and `std::forward`, `make_unique`/`make_shared`) and *Effective C++* (resource management items).
- Stanley Lippman, Josee Lajoie, Barbara Moo, *C++ Primer* (pointers, arrays, dynamic memory, smart pointers).
- The C++ Core Guidelines, sections on resource management (R), expressions and statements (ES) and profiles for lifetime and bounds safety.
- cppreference.com for `std::unique_ptr`, `std::shared_ptr`, `std::weak_ptr`, `std::align`, storage duration and the list of undefined behaviours, and the ISO C++ working draft for normative wording.
- The AddressSanitizer, UndefinedBehaviorSanitizer and LeakSanitizer documentation of GCC and Clang.

**Optional advanced material *(supplementary)*.** Polymorphic memory resources (`std::pmr`), arena and slab allocators, `std::atomic<std::shared_ptr<T>>`, `std::hazard_pointer` and RCU for lock-free reclamation, pointer provenance rules, `std::launder` and object-lifetime subtleties, hardware memory tagging and the C++ profiles proposals for memory safety.
