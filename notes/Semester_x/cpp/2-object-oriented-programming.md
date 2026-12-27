# Object-Oriented Programming

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** A class bundles data with the operations that are allowed to touch it, and promises that the data is always in a meaningful state. Object-oriented programming in C++ is the discipline of making that promise cheap and safe: the compiler runs your constructor before anyone can use the object, runs your destructor when it dies, forbids access you did not grant, and picks the right function at run time when you ask a base-class reference to do something. C++ adds a twist that most languages hide: objects live exactly where you put them (stack, member, heap) and copying or moving them is something you must think about, which is why the *rule of five* sits at the centre of this topic.

**Scope.** This is topic 2 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the twenty bullets of "Object-Oriented Programming". It builds on topic 1 (functions, overloading, scope, conversions, lambdas, `constexpr`, `noexcept`). Pointers and ownership (topic 3), move semantics in depth (topic 4), templates and the STL (topics 6 and 7) appear only as forward references. All programs target C++20 and were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, x86-64 Linux); sizes and layouts are those of that platform.

## 1. Introduction and Overview

**What the topic is about.** Defining your own types: classes and objects, how they are created, initialised, used and destroyed; who may access what; shared (`static`) and read-only (`const`) members; inheritance and run-time polymorphism; abstract interfaces and virtual destructors; choosing composition over inheritance; the rules for copying and moving (rule of zero, three and five, `explicit`, `= default`, `= delete`); `friend`s; operator overloading; and designing classes whose invariants always hold, including immutable ones.

**Why it matters.** Every non-trivial C++ program is built from user-defined types: an `Order`, a `Ledger`, a `Connection`. A well-designed class makes invalid states unrepresentable; a poorly designed one leaks resources, copies expensive data silently or crashes when deleted through a base pointer. In the fintech and systems setting of this roadmap, deterministic destruction (RAII), value semantics for money and prices, and polymorphic interfaces for strategies and venues are used on every page of code.

**Problem addressed.** Without classes, data and the functions that maintain its consistency are separate, so any code can break the consistency. Classes attach a *contract* (the invariant) to the data, enforce it through access control, and automate set-up and clean-up.

**Relevance within the roadmap.** Topic 3 (RAII, smart pointers, ownership) is the rule of five applied to resources; topic 4 (move semantics, `std::forward`) explains the move operations introduced here; topics 6 to 8 (templates, containers) rely on copy, move and comparison operators of user types; the order-book and ledger projects of Phase 2 use value types, invariants and virtual interfaces.

**Prerequisites.** Topic 1: types, functions, overloading, scope, references, lambdas, `constexpr` and `noexcept`.

**Overview of the components.**

```mermaid
flowchart TD
    A["Object-oriented C++"] --> B["Defining a type"]
    A --> C["Lifetime and resources"]
    A --> D["Relationships"]
    A --> E["Operations and contracts"]
    B --> B1["Classes, access, members<br/>static, const, init lists"]
    C --> C1["Constructors, destructors<br/>copy, move, rule of 0/3/5"]
    D --> D1["Inheritance, virtual functions<br/>abstract classes, composition"]
    E --> E1["Operator overloading, friend<br/>invariants, immutability"]
```

*Figure 1. Topic hierarchy. The twenty bullets group into four themes: defining a type, managing its lifetime, relating types, and giving it operations and a contract.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Classes and objects

**Definition.** A **class** is a user-defined type that bundles **data members** (state) and **member functions** (behaviour). An **object** is an instance of a class: a region of storage whose type is that class. `struct` and `class` are the same construct; they differ only in default access (`struct`: public, `class`: private).

**Intuition.** The class is the blueprint; each object is a house built from it, with its own rooms (data) but the same layout and the same set of doors (member functions).

**Purpose and significance.** A class creates a new type with its own operations, so code can talk about an `Account` instead of a loose bundle of `std::string`, `long long` and `int`.

**Detailed explanation.** Member functions receive a hidden pointer `this` to the object they are called on. Data members are laid out in declaration order; member functions are not stored in each object. A class defines a **scope**: its members are named `Class::member`. Member functions defined inside the class body are implicitly `inline`. Use `struct` for simple aggregates of public data and `class` when there is an invariant to protect (Section 2.19).

**Types and classifications.**

| Kind of class | Characteristic | Example |
|---|---|---|
| Aggregate / plain data | public members, no user constructors | `struct Point { double x, y; };` |
| Value type | copyable, compared by contents | `Money`, `Fraction` |
| Resource-owning type | manages memory, a file or a socket | `Buffer`, `std::vector` |
| Polymorphic (base) type | has virtual functions, used by reference or pointer | `Shape` |
| Interface | only pure virtual functions | `class Pricer { virtual double price() const = 0; };` |

**Formulation.** Object size: $\text{sizeof}(T)\ge\sum_i\text{sizeof}(m_i)$ over the data members $m_i$, plus padding for alignment, plus a hidden pointer if the class has virtual functions (derived in Section 4.1). *Legend:* $m_i$ non-static data members. *Meaning:* member functions and static members add nothing to the size. *Reasoning:* only per-object data occupies the object. *Assumptions:* typical ABI. *Use:* estimating memory for millions of objects. *Example:* `struct Plain { int x; }` has size $4$ while `struct V1 { int x; virtual void f(); }` has size $16$ (Section 5.5).

**Short example.**

```cpp
class Account {
public:
    long long balance() const { return balance_; }  // member fn
private:
    long long balance_ = 0;                          // data member
};
Account a;                  // an object of type Account
```

**Visual representation.**

```mermaid
classDiagram
    class Account {
        -string owner_
        -long long balance_
        -int id_
        +withdraw(long long) bool
        +balance() long long
        +owner() string
        +accounts_opened()$ int
    }
```

*Figure 2. UML class diagram of `Account`: `-` private, `+` public, `$` static. A class diagram shows a type; objects are instances of it.*

**Practical relevance.** Domain entities, value objects and services in every application are classes.

### 2.2 Constructors and destructors

**Definition.** A **constructor** is a special member function with the class's name and no return type that initialises a new object; a class may have several (overloaded). The **destructor** `~Class()` runs when the object's lifetime ends and releases whatever the object holds.

**Intuition.** The constructor guarantees the object is born in a valid state; the destructor guarantees it dies cleanly.

**Purpose and significance.** Together they implement **RAII** (resource acquisition is initialisation): a resource acquired in a constructor is released in the destructor, automatically, even when an exception unwinds the stack (topic 3).

**Detailed explanation.** If you declare no constructor, the compiler generates a **default constructor** (taking no arguments); if you declare any constructor, it does not. A constructor with one parameter acts, unless marked `explicit`, as an implicit conversion (Section 2.16). **Delegating constructors** call another constructor of the same class (`Buffer(const Buffer& o) : Buffer(o.n_)`). The destructor has no parameters, cannot be overloaded, is implicitly `noexcept`, and should not throw. Destructors run in reverse order of construction: members are destroyed in reverse declaration order, after the destructor body, and then base classes. If a constructor throws, the members and bases already constructed are destroyed, but the destructor of the object itself does not run, because the object never finished its construction.

**Types and classifications.**

| Constructor kind | Signature | When used |
|---|---|---|
| Default | `T()` | `T t;` `T t{};` containers |
| Parameterised | `T(int, string)` | ordinary construction |
| Copy | `T(const T&)` | `T b = a;` pass by value of an lvalue |
| Move | `T(T&&) noexcept` | `T c = std::move(a);` returning temporaries |
| Delegating | `T(int n) : T(n, 0)` | reuse another constructor |
| Converting | `T(int)` not `explicit` | implicit conversion `T t = 5;` |

**Formulation.** Order of events when an object of class `D` (derived from `B`, with members $m_1,\dots,m_k$ declared in this order) is created and destroyed:

$$\text{construct: } B\to m_1\to m_2\to\dots\to m_k\to\text{body of }D,\qquad\text{destroy: reverse.}$$

*Legend:* arrows mean "is completed before". *Meaning:* destruction is the exact mirror of construction. *Reasoning:* lifetimes nest like brackets (Section 4.3). *Assumptions:* no virtual bases. *Use:* predicting output and resource release order. *Example:* the solved question of Section 10 prints `+pb Base +pd Derived | ~Derived -pd ~Base -pb`.

**Short example.**

```cpp
Tracer a("a");          // ctor a
{ Tracer b("b"); }      // ctor b, dtor b at the closing brace
Tracer c("c");          // ctor c ... dtor c, dtor a at the end
```

The program of Section 5.1 prints `ctor a`, `ctor b`, `dtor b`, `ctor c`, `dtor c`, `dtor a`.

**Visual representation.**

```mermaid
flowchart LR
    S["Storage obtained"] --> B["Base subobject<br/>constructed"]
    B --> M["Members constructed<br/>in declaration order"]
    M --> C["Constructor body runs<br/>object is now alive"]
    C --> U["Object used"]
    U --> D["Destructor body runs"]
    D --> RM["Members destroyed<br/>reverse order"]
    RM --> RB["Base destroyed"]
    RB --> F["Storage released"]
```

*Figure 3. The life of an object. The object exists between the end of the constructor and the start of the destructor; destruction mirrors construction.*

**Practical relevance.** File handles, locks, sockets and memory blocks are all wrapped in classes with constructors that acquire and destructors that release.

### 2.3 Member initializer lists

**Definition.** A **member initializer list** is the part of a constructor after the colon that initialises data members and base classes: `Account(std::string o, long long c) : owner_(std::move(o)), balance_(c), id_(++last_id_) {}`.

**Intuition.** The list *initialises* members directly with the right value; assignment in the body would first default-construct the member and then overwrite it.

**Purpose and significance.** It is the only way to initialise `const` members, reference members, base classes and members without a default constructor, and it avoids a wasted default construction for the others.

**Detailed explanation.** All members and bases are initialised *before* the constructor body runs, whether or not you list them. Members are initialised in the order they are **declared in the class**, not the order written in the list; mismatched order is legal but a trap (the compiler warns with `-Wreorder`), because an initialiser that uses another member can read an uninitialised one. Since C++11, **default member initialisers** (`int count = 0;`, `Part pb{"pb"};`) give each member a default that every constructor uses unless its list overrides it.

**Types and classifications.**

| Member | Must use the init list? | Why |
|---|---|---|
| `const int id_` | yes | cannot be assigned later |
| `T& ref_` | yes | references must bind at initialisation |
| member of a type with no default constructor | yes | there is nothing to default-construct |
| base class with constructor arguments | yes | `Derived(int n) : Base(n)` |
| `std::string name_` | recommended | avoids default construct then assign |
| `int count_` | recommended | otherwise indeterminate for fundamental types |

**Formulation.** Initialisation order is a function of the *declaration* only: member $m_i$ is initialised before $m_j$ iff $i<j$ in the class body. *Legend:* $i,j$ positions of declarations. *Meaning:* the written order in the list is ignored. *Reasoning:* destruction needs a unique reverse order independent of which constructor built the object (Section 4.3). *Example:* in Program 1, `Holder() : second("second"), first("first")` prints `member first` then `member second`.

**Short example.**

```cpp
Account(std::string owner, long long cents)
    : owner_(std::move(owner)), balance_(cents), id_(++last_id_) {}
```

**Visual representation.** Figure 3 shows where initialisation sits: members are initialised in declaration order before the body.

**Practical relevance.** Reference and `const` members, large members (avoid double work) and base classes are initialised this way in all production code.

### 2.4 Access specifiers

**Definition.** `public`, `protected` and `private` control which code may name a class member. **public** members are the interface; **private** members are accessible only to the class (and its friends); **protected** members are also accessible to derived classes.

**Intuition.** `public` is the front door, `private` the staff-only room, `protected` the family-only room.

**Purpose and significance.** Access control is how encapsulation is enforced by the compiler and not by convention: code that cannot touch a member cannot break the invariant it depends on.

**Detailed explanation.** Access is checked on the *name*, not on the object: any member function of `Account` may access the private members of any other `Account`. Access does not affect visibility or overload resolution (a private overload still participates and a call that selects it fails to compile). The access level of members inherited through public, protected and private inheritance is capped as shown below.

**Types and classifications.**

| Member access in base | `public` inheritance | `protected` inheritance | `private` inheritance |
|---|---|---|---|
| public | public | protected | private |
| protected | protected | protected | private |
| private | inaccessible | inaccessible | inaccessible |

Public inheritance models **is-a**; private inheritance models "implemented in terms of" and is usually replaced by composition.

**Formulation.** A member $m$ of class $C$ is accessible from a function $f$ iff $f$ is a member or friend of $C$ (for `private`), or additionally a member or friend of a class derived from $C$ (for `protected`), or anywhere (for `public`). *Meaning:* a set-membership test performed at compile time. *Use:* reasoning about what outside code can do.

**Short example.**

```cpp
class Counter {
public:
    void tick() { ++n_; }
    int value() const { return n_; }
private:
    int n_ = 0;               // outsiders cannot set it to -5
};
```

**Visual representation.**

```mermaid
flowchart LR
    O["Outside code"] -->|public only| P["Public interface"]
    D["Derived class"] -->|public and protected| P
    D --> PR["Protected members"]
    S["Class members and friends"] -->|everything| P
    S --> PR
    S --> PV["Private members"]
```

*Figure 4. Who can reach which members: each audience sees its own level and everything below it.*

**Practical relevance.** Data members are private by default; a public data member is a deliberate statement that the type is a plain aggregate.

### 2.5 Static members

**Definition.** A **static data member** belongs to the class, not to any object: there is one copy shared by all instances. A **static member function** has no `this` pointer and can be called without an object (`Account::accounts_opened()`).

**Intuition.** A static member is a notice board in the factory, not a tag on each product.

**Purpose and significance.** Shared state (an id counter, a live-object count), factory functions and constants that logically belong to the class.

**Detailed explanation.** Since C++17 a static data member can be defined inside the class with `static inline int live_ = 0;`; before that it needed a separate definition in one source file. Static members are initialised at program start (static storage duration); the order of initialisation between *different* translation units is unspecified (the "static initialisation order fiasco"), so avoid depending on one global from another. A static member function can access only static members and objects it is given. A `static constexpr` member is a compile-time class constant.

**Types and classifications.**

| Member | Storage | Has `this`? | Called as |
|---|---|---|---|
| non-static data | in every object | n/a | `obj.m` |
| static data | once for the class | n/a | `Class::m` or `obj.m` |
| non-static function | code shared, acts on one object | yes | `obj.f()` |
| static function | code shared | no | `Class::f()` |

**Formulation.** If $N$ objects exist, non-static data costs $N\cdot s$ bytes while a static member costs $s$ bytes once. *Legend:* $s$ size of the member. *Meaning:* sharing. *Example:* each `Account` gets the next id from `static inline int last_id_` (Program 1: `bob.id()` is $2$ and `accounts_opened()` is $2$).

**Short example.**

```cpp
class Tracer {
public:
    static int live() { return live_; }
private:
    static inline int live_ = 0;   // one counter for all objects
};
```

**Visual representation.**

```mermaid
flowchart TD
    C["Class Account<br/>static last_id_ = 2"] --> A["ann<br/>id_ = 1"]
    C --> B["bob<br/>id_ = 2"]
```

*Figure 5. Objects have their own `id_`; they all share the class's single `last_id_`.*

**Practical relevance.** Counters, registries, singletons and configuration constants; use sparingly because shared mutable state is hard to test.

### 2.6 Const member functions and const objects

**Definition.** A member function declared `const` after its parameter list promises not to modify the object (`int balance() const`). A `const` object can call only `const` member functions.

**Intuition.** `const` on a method says "looking, not touching".

**Purpose and significance.** It lets read-only references (`const Account&`) be used safely, documents which operations mutate, and lets the compiler reject accidental modification.

**Detailed explanation.** Inside a `const` member function `this` has type `const T*`, so data members are read-only. The `const` qualifier is part of the function's signature, so one can **overload** on constness: `int& operator[](int)` and `int operator[](int) const`. **Physical constness** (no bit changes) differs from **logical constness** (the observable value does not change): a member declared `mutable` (a cache, a mutex) may be modified even in a `const` function. A `const` object of class type is fully constructed and then read-only; a function that takes `const T&` can call only its `const` members. Declare every member function that does not change the object `const`.

**Types and classifications.**

| Declaration | Meaning |
|---|---|
| `void f();` | may modify the object |
| `void f() const;` | cannot modify non-`mutable` members |
| `mutable int cache_;` | modifiable even from `const` functions |
| `const T obj;` | object is read-only after construction |
| `const T& r;` | read-only view through a reference |

**Formulation.** Overload selection by constness: for an object $o$ of type $T$, calling $o.f()$ selects the non-`const` overload if it exists and $o$ is non-`const`; otherwise the `const` overload. For `const T` objects only the `const` overload is viable. *Meaning:* the `const`-ness of the object is part of overload resolution through the implicit object parameter. *Example:* Program 4 provides `double& operator[](int)` and `double operator[](int) const`.

**Short example.**

```cpp
const Account& view = ann;
view.balance();        // fine: const member function
view.withdraw(100);    // error: withdraw is not const
```

**Visual representation.**

```mermaid
flowchart TD
    A["Call obj.f()"] --> Q{"Is obj const?"}
    Q -- no --> N{"Non-const overload exists?"}
    N -- yes --> NC["Use non-const f"]
    N -- no --> CC["Use const f"]
    Q -- yes --> C{"const overload exists?"}
    C -- yes --> CC
    C -- no --> E["Compile error"]
```

*Figure 6. Overload selection on constness.*

**Practical relevance.** Getters, comparison and printing functions are `const`; const-correctness is checked by reviewers in every C++ code base.

### 2.7 Object lifetime

**Definition.** The **lifetime** of an object begins when its storage is obtained and its initialisation (constructor) is complete and ends when its destructor starts (or its storage is released for a trivially destructible type). The **storage duration** says where and for how long the storage lives: automatic, static, thread, or dynamic.

**Intuition.** An object is alive between "ready to use" and "starting to die", and using it outside that window is a bug.

**Purpose and significance.** Most C++ memory errors (dangling references, use after free) are lifetime errors, and RAII only works if lifetimes are predictable.

**Detailed explanation.** *Automatic* objects (locals) are created when the declaration is reached and destroyed at the end of the enclosing block, in reverse order. *Static* objects (globals, `static` locals) live for the whole program. *Dynamic* objects (`new`) live until you `delete` them (topic 3). A **temporary** is destroyed at the end of the full expression that created it (at the semicolon), unless it is bound to a `const` reference, which extends its life to that of the reference. **Member objects** live as long as the enclosing object; **base subobjects** likewise. Since C++17 initialising from a prvalue (`Tracer t1 = Tracer("t1");`) constructs the object directly (**guaranteed copy elision**), so no copy or move occurs. A reference or pointer to an object whose lifetime has ended is **dangling**; using it is undefined behaviour.

**Types and classifications.**

| Storage duration | Created | Destroyed | Example |
|---|---|---|---|
| Automatic | at the declaration | end of the block | local `Tracer a("a");` |
| Static | before `main` or at first use | program exit | global, `static` local |
| Thread | per thread | thread exit | `thread_local` |
| Dynamic | `new` | `delete` | `new Tracer("heap")` |
| Temporary | evaluation of an expression | end of the full expression | `Tracer("temp");` |
| Member | with the enclosing object | with the enclosing object | `Engine engine_;` |

**Formulation.** For automatic objects declared $o_1,o_2,\dots,o_n$ in a block, construction order is $o_1\to\dots\to o_n$ and destruction is $o_n\to\dots\to o_1$. *Meaning:* a stack discipline. *Use:* releasing a lock or file after later resources. *Example:* in Program 1 the block with `a`, inner `b`, then `c` prints `dtor b` at the inner brace and `dtor c`, `dtor a` at the outer brace.

**Short example.** `Tracer("temp");` prints `ctor temp` and `dtor temp` on consecutive lines because the temporary dies at the semicolon.

**Visual representation.**

```mermaid
sequenceDiagram
    participant Main
    participant A as Tracer a
    participant B as Tracer b
    participant C as Tracer c
    Main->>A: construct
    Main->>B: construct
    Main->>B: destroy at inner brace
    Main->>C: construct
    Main->>C: destroy at outer brace
    Main->>A: destroy at outer brace
```

*Figure 7. Lifetimes of automatic objects in nested blocks: later objects die first.*

**Practical relevance.** Lifetime reasoning is the basis for ownership design (topic 3), for passing references into callbacks (topic 1, lambda captures) and for thread safety.

### 2.8 Encapsulation and abstraction

**Definition.** **Encapsulation** is hiding the representation of a type behind an interface so that all changes to the state go through functions that maintain its invariant. **Abstraction** is exposing only what a client needs to know (the *what*) and hiding how it is done (the *how*).

**Intuition.** You use a vending machine through its buttons; you cannot reach in and take the cash.

**Purpose and significance.** Hidden representation can be changed (store cents as `long long` instead of `double`) without touching any client code, and invariants cannot be broken from outside.

**Detailed explanation.** Encapsulation is implemented with access specifiers; abstraction is implemented by choosing the public interface (the operations) and, for polymorphism, by abstract base classes (Section 2.11). A *getter-setter pair for every field* is not encapsulation; expose behaviour (`withdraw`, `deposit`) not fields. The **pimpl idiom** hides even the data member list behind a pointer to an implementation class, cutting compile-time dependencies *(supplementary)*.

**Types and classifications.**

| Concept | Mechanism in C++ | Question it answers |
|---|---|---|
| Encapsulation | `private` data, public member functions | "Who may change the state?" |
| Abstraction | public interface, abstract classes | "What can I do with it?" |
| Information hiding | headers show the interface only; pimpl | "What may clients depend on?" |

**Formulation.** If a class has invariant $I$ over its private state, then every public operation $op$ must satisfy: $I\wedge\text{pre}(op)\Rightarrow I'\wedge\text{post}(op)$ (Section 4.6). *Meaning:* encapsulation makes it sufficient to check the invariant inside the class. *Use:* proving a class correct by inspecting only its member functions. *Example:* `Account::withdraw` rejects amounts above the balance so `balance_` never goes negative.

**Short example.** `Account` exposes `withdraw(cents)` and `balance()` but no `set_balance`, so clients cannot create a negative balance.

**Visual representation.**

```mermaid
flowchart LR
    C["Client code"] -->|"public interface<br/>withdraw, balance"| I["Account<br/>invariant: balance >= 0"]
    I --- R["private representation<br/>balance_, owner_, id_"]
    C -. "cannot reach" .-> R
```

*Figure 8. The interface is the only path to the representation, so only the class has to maintain the invariant.*

**Practical relevance.** Stable APIs for libraries and services; safe types for money, identifiers and units.

### 2.9 Inheritance

**Definition.** **Inheritance** derives a new class (the *derived* or *sub* class) from an existing one (the *base* or *super* class): the derived class contains a base-class subobject and can add members and replace virtual behaviour. In C++, `class D : public B { ... };` models "D is a B".

**Intuition.** A `Dog` is an `Animal`: it has everything an animal has, plus more, and can be used wherever an animal is expected.

**Purpose and significance.** It expresses a hierarchy of concepts and enables run-time polymorphism: code written for the base class works for all current and future derived classes.

**Detailed explanation.** A derived object contains the base subobject first; the base constructor runs before the derived constructor and the base destructor after the derived one. A derived-class pointer or reference converts implicitly to a base one (**upcasting**). Copying a derived object into a *base object* (not reference) copies only the base part, called **slicing**: `Animal a = dog;` loses the `Dog` part and its overrides. Name hiding: a derived member function hides all base functions of the same name unless `using Base::name;` is added. Constructors are not inherited by default (`using Base::Base;` inherits them). `final` forbids further derivation; **multiple inheritance** allows several bases and gives rise to the diamond problem, solved with `virtual` bases *(supplementary)*.

**Types and classifications.**

| Form | Syntax | Meaning |
|---|---|---|
| Public inheritance | `class D : public B` | is-a: substitutable |
| Protected inheritance | `class D : protected B` | rarely used |
| Private inheritance | `class D : private B` | implemented-in-terms-of |
| Multiple inheritance | `class D : public A, public B` | combines interfaces or implementations |
| Virtual inheritance | `class D : virtual public B` | one shared base in a diamond |

**Formulation.** The size of a derived object is at least the size of its base subobject plus its own members: $\text{sizeof}(D)\ge\text{sizeof}(B)+\sum\text{sizeof}(\text{own members})$, with padding. *Example:* `V2 : V1` adds an `int y` to `V1` (size $16$ with a pointer, an `int` and padding) and `sizeof(V2)` is $16$ because the new `int` fits in the padding (Program 5).

**Short example.**

```cpp
struct Animal {
    virtual std::string speak() const { return "..."; }
};
struct Dog : Animal {
    std::string speak() const override { return "Woof"; }
};
```

**Visual representation.**

```mermaid
classDiagram
    class Shape {
        <<abstract>>
        +area()* double
        +name() string
        +describe() void
    }
    class Circle {
        -double r_
        +area() double
        +name() string
    }
    class Square {
        -double s_
        +area() double
    }
    Shape <|-- Circle
    Shape <|-- Square
```

*Figure 9. Inheritance hierarchy of Program 2; the arrow points from the derived class to its base ("is-a"), `*` marks a pure virtual function.*

**Practical relevance.** Plug-in styles, exchange adaptors, strategy objects: any family of interchangeable implementations behind one interface.

### 2.10 Polymorphism and virtual functions

**Definition.** **Polymorphism** is the ability to use objects of different types through a common interface. **Run-time (dynamic) polymorphism** in C++ is provided by **virtual functions**: a call through a base-class pointer or reference runs the version belonging to the object's *actual* (dynamic) type.

**Intuition.** You tell every shape in a list "tell me your area"; each shape answers in its own way, and the caller never checks which kind it is.

**Purpose and significance.** It lets high-level code (an order router, a renderer) work with abstractions and be extended without modification (the open-closed principle).

**Detailed explanation.** A function becomes virtual with the keyword `virtual` in the base class; overriding functions in derived classes are best marked `override`, which makes the compiler reject a signature that does not actually override (a different parameter type or a missing `const`). `final` prevents further overriding. The compiler implements dynamic dispatch with a **virtual table (vtable)**: each polymorphic class has a table of function pointers and each object has a hidden **vptr** pointing to its class's table, so a virtual call is two loads and an indirect jump (Section 4.2). Virtual dispatch works only through references and pointers; a *by-value* base object has no derived part (slicing). A non-virtual function is bound at compile time to the static type; a **virtual function called from a constructor or destructor** resolves to the version of the class currently being constructed (or destroyed), because the derived part does not exist yet (or no longer exists). Dispatch has a small cost (the indirect call, no inlining across the call, a vptr per object).

**Types and classifications.**

| Polymorphism | Resolved | Mechanism | Cost |
|---|---|---|---|
| Static (compile-time) | at compile time | overloading, templates | none at run time |
| Dynamic (run-time) | at run time | virtual functions | one indirect call, vptr per object |

**Formulation.** A virtual call `p->f()` compiles to $\texttt{(*(p->vptr[k]))(p)}$ where $k$ is the slot index of `f` in the vtable; the slot index is fixed by the static type and the table is selected by the dynamic type. *Legend:* `vptr` the hidden pointer, $k$ the slot. *Meaning:* the static type chooses *which* slot, the dynamic type chooses *what is in* it. *Assumptions:* single inheritance, typical ABI. *Use:* estimating the cost of virtual calls. *Example:* `describe()` is non-virtual but calls the virtual `name()` and `area()`, so `circle 12` and `shape 9` are printed (the `Square` never overrides `name()`), Program 2.

**Short example.**

```cpp
std::vector<std::unique_ptr<Shape>> shapes;
shapes.push_back(std::make_unique<Circle>(2.0));
shapes.push_back(std::make_unique<Square>(3.0));
for (const auto& s : shapes) s->describe();   // dynamic dispatch
```

**Visual representation.**

```mermaid
flowchart LR
    P["Shape* p"] --> O["Circle object<br/>vptr, r_"]
    O --> V["Circle vtable"]
    V --> F1["slot 0: Circle::~Circle"]
    V --> F2["slot 1: Circle::area"]
    V --> F3["slot 2: Circle::name"]
```

*Figure 10. A `Shape*` pointing at a `Circle`: the object's vptr selects `Circle`'s table, so `p->area()` calls `Circle::area`.*

**Practical relevance.** Strategy and visitor patterns, plug-in architectures, mock objects in tests.

### 2.11 Pure virtual functions and abstract classes

**Definition.** A **pure virtual function** is declared `virtual R f(...) = 0;` and has (usually) no implementation in the class. A class with at least one pure virtual function is **abstract**: it cannot be instantiated, only used as a base. A class with *only* pure virtual functions (and no data) is an **interface**.

**Intuition.** An abstract class is a contract: "anything that wants to be a `Shape` must say how to compute its area".

**Purpose and significance.** It defines what clients can rely on without choosing an implementation; the compiler forces every concrete class to supply the missing parts.

**Detailed explanation.** `Shape s;` does not compile; `Shape* p = new Circle;` does. A derived class that does not override *all* pure virtual functions is itself abstract. A pure virtual function *may* have a body (callable explicitly as `Shape::area()`); a **pure virtual destructor** must have a body, because derived destructors call it. Abstract classes can have data members, constructors and ordinary functions (the *template method* pattern: `describe()` fixes the algorithm, subclasses fill in `area()`).

**Types and classifications.**

| Class | Instantiable? | Contains |
|---|---|---|
| Concrete class | yes | all functions implemented |
| Abstract class | no | at least one pure virtual function; may have data and implementations |
| Interface | no | only pure virtual functions |

**Formulation.** A class is concrete iff every virtual function in its hierarchy has a final overrider that is not pure. *Meaning:* a completeness test enforced at compile time. *Use:* checking whether a derived class can be instantiated. *Example:* `Circle` and `Square` override `area()`, so they are concrete.

**Short example.**

```cpp
class Pricer {
public:
    virtual ~Pricer() = default;
    virtual double price(double spot) const = 0;
};
```

**Visual representation.** Figure 9: `Shape` is the abstract root (italic stereotype `<<abstract>>`); `Circle` and `Square` are the concrete leaves.

**Practical relevance.** Interfaces for market-data feeds, order gateways and risk models, so that a test double can replace a real connection.

### 2.12 Virtual destructors

**Definition.** A **virtual destructor** is a destructor declared `virtual` in a base class so that deleting a derived object through a base pointer runs the derived destructor.

**Intuition.** If you only know a box as "a Shape", you still need the box to clean itself up as a Circle.

**Purpose and significance.** Without it, `delete base_ptr;` on a derived object is **undefined behaviour**: typically only the base destructor runs and the derived part's resources leak or are corrupted.

**Detailed explanation.** The rule: *a class with any virtual function, intended as a base class and deleted through a base pointer, must have a virtual destructor* (public and virtual, or protected and non-virtual if it is never deleted through the base). Making the destructor virtual makes derived destructors override it automatically; the whole chain runs from the most derived down to the base, as in Program 2: `~Circle`, then `~Shape`. With smart pointers, `std::unique_ptr<Shape>` created from `make_unique<Circle>` still needs the virtual destructor, whereas `std::shared_ptr<Shape>` happens to remember the right deleter but should not be relied on. If a class has no virtual functions and no intention of derivation, the destructor should be non-virtual (so that there is no vptr).

**Types and classifications.**

| Base-class destructor | `delete` through base pointer | When to use |
|---|---|---|
| non-virtual, public | **undefined behaviour** for derived objects | class not meant as a base |
| `virtual`, public | correct | polymorphic base |
| non-virtual, protected | cannot be deleted through the base at all | non-polymorphic mixin or base |

**Formulation.** Destruction of an object of dynamic type $D_k$ in a chain $D_k\to D_{k-1}\to\dots\to B$ runs $\sim D_k,\sim D_{k-1},\dots,\sim B$ in that order if and only if $\sim B$ is virtual (and the deletion is through a $B$ pointer). *Meaning:* virtual destructors make destruction follow the dynamic type. *Example:* `~Circle` then `~Shape` in Program 2.

**Short example.**

```cpp
class Shape {
public:
    virtual ~Shape() = default;  // virtual: safe via Shape*
};
```

**Visual representation.**

```mermaid
flowchart TD
    D["delete p;  (p is Shape*, object is a Circle)"] --> Q{"Is ~Shape virtual?"}
    Q -- yes --> OK["Circle::~Circle runs, then Shape::~Shape<br/>whole object destroyed"]
    Q -- no --> UB["Undefined behaviour<br/>typically only ~Shape runs"]
```

*Figure 11. Deleting through a base pointer: the virtual destructor selects the full destruction chain.*

**Practical relevance.** Every polymorphic hierarchy that owns resources; compilers warn with `-Wnon-virtual-dtor` and `-Wdelete-non-virtual-dtor`.

### 2.13 Composition versus inheritance

**Definition.** **Composition** (aggregation) builds a class from member objects: `Car` *has an* `Engine`. **Inheritance** expresses *is-a*. The design guideline: *prefer composition; use public inheritance only for true substitutability (the Liskov substitution principle)*.

**Intuition.** A car is not an engine, it has one. Making a class inherit just to reuse code ties it to the base's whole interface forever.

**Purpose and significance.** Composition gives loose coupling (the member can be replaced or hidden), keeps the interface small and avoids the fragile-base-class problem.

**Detailed explanation.** Inheritance exposes the base's entire public interface and lets clients treat a `D` as a `B`: every inherited function must still make sense for a `D` (Section 4.7). A classic violation: a `Square` derived from `Rectangle` breaks the expectation that setting the width leaves the height unchanged. Standard containers are not designed as bases (non-virtual destructors). Use composition by default; use *private* inheritance or composition plus forwarding functions to reuse an implementation; use public inheritance for interfaces and polymorphic hierarchies. Composition also nests lifetimes: the `Engine` is built before the `Car` body and destroyed after it (Program 2).

**Types and classifications.**

| Relationship | UML | C++ | Lifetime |
|---|---|---|---|
| Composition (strong has-a) | filled diamond | member object | part dies with the whole |
| Aggregation (weak has-a) | hollow diamond | pointer or reference member | part may outlive the whole |
| Inheritance (is-a) | triangle arrow | `: public Base` | one object |
| Dependency (uses) | dashed arrow | parameter or local | call duration |

**Formulation.** Liskov substitution: if $S$ is a subtype of $T$, any property provable for objects of $T$ holds for objects of $S$, i.e. a subclass must not strengthen preconditions, weaken postconditions or break the invariant of the base. *Meaning:* "behaves like" not just "has the same function names". *Use:* a test for whether public inheritance is justified.

**Short example.**

```cpp
class Car {
    Engine engine_;   // composition: built first, dies last
};
```

**Visual representation.**

```mermaid
classDiagram
    class Car
    class Engine
    class Vehicle {
        <<abstract>>
    }
    class Truck
    Car *-- Engine : has-a
    Vehicle <|-- Truck : is-a
    Vehicle <|-- Car : is-a
```

*Figure 12. Composition (filled diamond) versus inheritance (triangle): a `Car` is a `Vehicle` and has an `Engine`.*

**Practical relevance.** Almost all dependency-injection and testable design in C++ uses composition and abstract interfaces.

### 2.14 Rule of Zero, Three and Five

**Definition.** The **special member functions** are the default constructor, destructor, copy constructor, copy assignment, move constructor and move assignment. The **rule of three**: if a class needs a user-defined destructor, copy constructor *or* copy assignment, it almost certainly needs all three. The **rule of five** adds the move constructor and move assignment. The **rule of zero**: design classes so that none of the five has to be written, by holding resources only in members that manage themselves (`std::string`, `std::vector`, smart pointers).

**Intuition.** If your class owns something (memory, a file), copying it means deciding who owns the copy; the compiler's default (copy every member) is wrong for a raw pointer, because two objects would then free the same memory.

**Purpose and significance.** Correct copy and move behaviour prevents double deletion, leaks and needless copies of large data.

**Detailed explanation.** The compiler-generated copy is **member-wise**: for a raw pointer member it copies the *address* (a shallow copy), so both objects point at the same block and both destructors free it (a **double free**, undefined behaviour). A resource-owning class therefore defines a deep copy (allocate and copy the contents), a destructor (release), and, for efficiency, moves that *steal* the resource and leave the source in a valid, empty state. The implicit generation rules are in Section 4.5. **Copy-and-swap** implements assignment as: take the argument by value (so a copy or move is made), swap with it, and let the temporary destroy the old state; it is exception-safe and handles self-assignment. Moves should be `noexcept` so that containers use them (topic 1, `std::vector` growth).

**Types and classifications.**

| Rule | When | Typical class |
|---|---|---|
| **Zero** | all members are self-managing | `struct Person { std::string name; std::vector<int> scores; }` |
| **Three** | pre-C++11 resource owner | raw owner with destructor, copy constructor, copy assignment |
| **Five** | C++11 and later resource owner | adds move constructor and move assignment |

**Formulation.** The five functions for a class `T`:

$$\sim T(),\quad T(\text{const }T\&),\quad T\&\ \text{operator=}(\text{const }T\&),\quad T(T\&\&),\quad T\&\ \text{operator=}(T\&\&).$$

*Meaning:* destroy, copy-construct, copy-assign, move-construct, move-assign. *Reasoning:* a type that owns a resource must say what each of the five means for ownership. *Assumptions:* one owning member; for several, prefer the rule of zero. *Use:* choosing which to write. *Example:* Program 3's `Buffer` writes all five (assignment by value) and `Person` writes none and is still correct and `noexcept`-movable.

**Short example.**

```cpp
Buffer b = a;               // copy constructor: allocates, copies
Buffer c = std::move(a);  // move ctor: steals, a becomes empty
```

After the move `a.size()` is $0$ (Program 3).

**Visual representation.**

```mermaid
flowchart TD
    Q{"Does the class own a resource<br/>through a raw handle?"} -- "no, members manage themselves" --> Z["Rule of zero:<br/>write none of the five"]
    Q -- yes --> F["Rule of five:<br/>write destructor, copy ctor, copy assign,<br/>move ctor, move assign"]
    F --> N["Moves noexcept<br/>copy-and-swap assignment"]
```

*Figure 13. Which rule applies. Prefer the rule of zero by wrapping the resource in a standard class.*

**Practical relevance.** `std::vector`, `std::string` and smart pointers implement the rule of five once so that your classes can follow the rule of zero.

### 2.15 Copy and move constructors and assignment

**Definition.** The **copy constructor** `T(const T&)` creates a new object as an independent duplicate. The **move constructor** `T(T&&)` creates a new object by taking over the resources of an expiring object (an rvalue) and leaves it in a valid but unspecified state. **Copy assignment** and **move assignment** do the same into an existing object.

**Intuition.** Copy: photocopy a document. Move: hand over the original and keep an empty folder.

**Purpose and significance.** Copy gives value semantics (independent objects); move makes returning and storing large objects cheap.

**Detailed explanation.** The compiler calls the **copy** constructor when initialising from an lvalue (`Buffer b = a;`), when passing by value an lvalue argument and when a container copies elements. It calls the **move** constructor when initialising from an rvalue: a temporary, `std::move(x)`, or a returned local (though return-value optimisation often eliminates even the move). `std::move` does not move anything; it casts an lvalue to an rvalue reference so that move overloads are chosen (topic 4). A moved-from object must still be destructible and assignable; typically it is empty (`std::exchange(o.n_, 0)`). **Self-assignment** (`a = a`) must be safe: copy-and-swap is safe automatically. A by-value assignment operator `T& operator=(T o) noexcept` serves as both copy and move assignment, because `o` is copy-constructed from an lvalue and move-constructed (or elided) from an rvalue.

**Types and classifications.**

| Operation | Source | Typical cost | Source afterwards |
|---|---|---|---|
| Copy constructor | lvalue | allocate and copy $O(n)$ | unchanged |
| Move constructor | rvalue | pointer steal $O(1)$ | valid, empty |
| Copy assignment | lvalue | allocate and copy $O(n)$ | unchanged |
| Move assignment | rvalue | pointer swap $O(1)$ | valid, unspecified |

**Formulation.** For Program 3 the number of operations is determined by the statements: $\text{copies}=\#\{\text{copy-initialisations from lvalues}\}$ and $\text{moves}=\#\{\text{move-initialisations that are not elided}\}$. *Meaning:* counts follow value categories. *Example:* the sequence in Section 6, Worked Example 3 gives `copies=2 moves=1 allocs=4`.

**Short example.**

```cpp
Buffer& operator=(Buffer o) noexcept {   // copy-and-swap
    std::swap(n_, o.n_);
    std::swap(data_, o.data_);
    return *this;
}
```

**Visual representation.**

```mermaid
flowchart LR
    S["Source object"] -->|"lvalue"| CC["Copy: allocate + copy<br/>both objects valid, independent"]
    S -->|"rvalue"| MC["Move: steal pointer<br/>source left empty"]
    CC --> R1["Two buffers"]
    MC --> R2["One buffer, one empty shell"]
```

*Figure 14. Copy duplicates; move transfers.*

**Practical relevance.** Returning large objects from functions, storing them in containers and passing ownership to threads rely on cheap moves.

### 2.16 `explicit`, `= default` and `= delete`

**Definition.** `explicit` on a constructor (or conversion operator) forbids *implicit* conversions through it. `= default` asks the compiler to generate a special member function with its usual meaning. `= delete` declares a function but makes any use of it a compile error.

**Intuition.** `explicit`: "you must ask for this conversion by name". `= default`: "the standard behaviour is what I want". `= delete`: "this operation must not exist".

**Purpose and significance.** They state intent: prevent accidental conversions (`Meters m = 5.0;` that hides a unit), keep or restore generated members, and make non-copyable or non-constructible types.

**Detailed explanation.** A non-`explicit` one-argument constructor is a **converting constructor**: `Money m = 500;` or a function `void pay(Money)` called with `pay(500)` would compile silently. Marking it `explicit` allows only `Money m(500)` or `Money m{500}`. `explicit operator bool()` allows `if (obj)` but not `int x = obj;`. `= default` can be used on any special member and in the class (inline, may be `constexpr`/`noexcept` as deduced) or at the definition. `= delete` is used to make a type move-only (delete copy), to remove an unwanted overload (`void f(double) = delete;` makes `f(3.5)` an error), and to forbid a dangerous conversion. Deleted functions still take part in overload resolution, which is what makes the error clear. `static_assert` with `<type_traits>` checks these properties at compile time (`std::is_copy_constructible_v<T>`).

**Types and classifications.**

| Keyword | Placed on | Effect |
|---|---|---|
| `explicit` | constructor, conversion operator | only direct initialisation or explicit cast |
| `= default` | special member function | compiler-generated version, even if another was declared |
| `= delete` | any function | calling it is an error |

**Formulation.** A type $T$ is implicitly convertible from $U$ iff there is a non-`explicit` converting constructor $T(U)$ (or a conversion function). `std::is_convertible_v<U, T>` tests it, `std::is_constructible_v<T, U>` tests direct construction. *Example:* for `struct Meters { explicit Meters(double); }`, `is_convertible_v<double, Meters>` is false but `is_constructible_v<Meters, double>` is true (Program 3, checked by `static_assert`).

**Short example.**

```cpp
struct NoCopy {
    NoCopy() = default;
    NoCopy(const NoCopy&) = delete;           // copying is an error
    NoCopy(NoCopy&&) = default;               // moving is allowed
};
```

**Visual representation.**

```mermaid
flowchart TD
    A["Money m = 500;"] --> Q{"Constructor<br/>explicit?"}
    Q -- no --> OK["Compiles: silent int to Money"]
    Q -- yes --> ERR["Error: no implicit conversion"]
    B["Money m{500};"] --> OK2["Always fine: direct initialisation"]
```

*Figure 15. What `explicit` prevents.*

**Practical relevance.** Unit-carrying types, handles, RAII guards (non-copyable) and any single-argument constructor.

### 2.17 Friend functions and classes

**Definition.** A **friend** declaration grants a function or another class access to the private and protected members of the class that declares it.

**Intuition.** The class hands a spare key to a trusted outsider.

**Purpose and significance.** Some operations are logically part of the interface but must be non-members (`operator<<` whose left operand is a stream, symmetric operators), and some closely-coupled classes (a container and its iterator) need joint access.

**Detailed explanation.** Friendship is granted *by* the class, is **not** transitive, **not** inherited and **not** mutual. A friend function defined inside the class (a "hidden friend") is found only by argument-dependent lookup, which keeps the global namespace clean, and is the preferred way to write `operator<<` and symmetric operators (`friend Money operator+(Money, Money)`). Overusing friends weakens encapsulation, because each friend becomes part of the class's interface.

**Types and classifications.**

| Form | Syntax | Typical use |
|---|---|---|
| Friend function | `friend R f(T&);` | `operator<<`, symmetric operators |
| Friend class | `friend class Auditor;` | tightly coupled helper |
| Friend member function | `friend void A::g();` | single function of another class |

**Formulation.** Friendship relation: if $C$ declares $F$ a friend, then $F\in\text{Access}(C)$; it does not follow that $\text{friends}(F)\subseteq\text{Access}(C)$ (not transitive) or that $C\in\text{Access}(F)$ (not mutual). *Meaning:* one-way, one-level access. *Example:* in Program 4, `Auditor` may read `Ledger::total_` ($12345$) but `Ledger` has no access to `Auditor`'s private members.

**Short example.**

```cpp
friend std::ostream& operator<<(std::ostream& os, Money m) {
    return os << m.c_ / 100;       // can read the private cents
}
```

**Visual representation.**

```mermaid
flowchart LR
    L["Ledger<br/>private total_"] -- "friend class Auditor" --> A["Auditor"]
    A -- "may read" --> L
    O["Other code"] -. "access denied" .-> L
```

*Figure 16. Friendship is a one-way grant: `Auditor` can read `Ledger`'s private data, other code cannot.*

**Practical relevance.** Stream output operators, serialisation helpers, test classes (`friend class LedgerTest;`), iterator and container pairs.

### 2.18 Operator overloading

**Definition.** **Operator overloading** gives the built-in operators a meaning for user-defined types by defining functions named `operator+`, `operator==`, `operator[]`, `operator<<`, and so on.

**Intuition.** It lets `a + b` work for money, fractions or vectors with the notation of mathematics, as long as the meaning is the obvious one.

**Purpose and significance.** Value types become as convenient as built-in types, and generic code (STL algorithms, templates) can use `<`, `==`, `+` on them.

**Detailed explanation.** Rules: you cannot create new operators or change precedence, associativity or arity, and `::`, `.`, `.*`, `?:` and `sizeof` cannot be overloaded; at least one operand must be a user-defined type. A binary operator can be a **member** (`a.operator+(b)`, the left operand is `*this`, so implicit conversions apply only to the right operand) or a **non-member**, usually a hidden friend (so both operands convert symmetrically, e.g. `2.0 * v`). Define compound assignment (`+=`) as the primitive (a member that modifies) and build `+` from it, passing the left operand by value. Prefix `++x` returns a reference to the modified object; postfix `x++` takes a dummy `int`, copies the old value and returns it by value (so prefer prefix for non-trivial types). `operator[]` usually has const and non-const overloads. `operator<<` for streams must be a non-member because the stream is on the left. Since C++20 the **three-way comparison** `auto operator<=>(const T&) const = default;` generates all of `<`, `<=`, `>`, `>=` (and a defaulted `==`) member-wise in declaration order. Overload only when the meaning is unambiguous; do not give `+` the meaning of "append to a log".

**Types and classifications.**

| Category | Examples | Usual form |
|---|---|---|
| Arithmetic | `+ - * /` | non-member (hidden friend) built from `+=` etc. |
| Compound assignment | `+= -=` | member, returns `*this` |
| Comparison | `== != < <=>` | defaulted `<=>`, or non-member |
| Stream | `<< >>` | non-member, returns the stream |
| Subscript, call | `[] ()` | member |
| Increment | `++x x++` | member, prefix returns `T&`, postfix `T` |
| Conversion | `explicit operator bool()` | member |

**Formulation.** Building `+` from `+=`: $a+b\equiv\text{copy}(a)\mathrel{+}=b$, costing one copy plus one in-place addition; and the identity $a\ne b\equiv\neg(a==b)$ is derived automatically since C++20. *Legend:* `copy(a)` the by-value parameter. *Meaning:* a single definition of the arithmetic in `+=`. *Example:* `Money operator+(Money a, Money b) { return a += b; }` and `$19.99 + $5.01` gives `$25.00` (Program 4).

**Short example.**

```cpp
Money a(1999), b(501);
std::cout << a + b << ' ' << -a << ' ' << (a < b) << '\n';
// $25.00 -$19.99 0
```

**Visual representation.**

```mermaid
flowchart TD
    E["Expression a + b"] --> L{"Member a.operator+(b)<br/>exists?"}
    L -- yes --> M["Call the member"]
    L -- no --> N["Search non-members<br/>operator+(a, b)<br/>including hidden friends via ADL"]
    N --> F{"Found a viable one?"}
    F -- yes --> C["Call it"]
    F -- no --> ERR["Compile error"]
```

*Figure 17. How the compiler resolves `a + b` for class types.*

**Practical relevance.** Money, quantities, vectors, matrices, fixed-point and big-number types; comparison operators for ordered containers.

### 2.19 Class invariants

**Definition.** A **class invariant** is a condition on the object's state that is true after construction and after every public operation, and is relied on by all member functions. Examples: `balance_ >= 0`; a `Fraction` has a positive denominator and is in lowest terms; a `Temperature` in kelvin is never negative.

**Intuition.** It is the promise the class makes about itself; if the promise cannot be kept, the object must not exist.

**Purpose and significance.** Invariants let clients and the class's own code skip defensive checks, simplify equality (a canonical representation) and catch bugs at the boundary.

**Detailed explanation.** The **constructor establishes** the invariant (and throws an exception if the arguments cannot satisfy it, since a constructor cannot return an error code: `Fraction(1, 0)` throws `std::invalid_argument`). Every **public member function preserves** it (it may be temporarily broken inside, but must be restored before returning, including when an exception escapes, which is the strong guarantee). Private data is what makes this checkable, because only the class's functions can write it. Document invariants in comments and check them with `assert` in debug builds. A **canonical form** (lowest terms, positive denominator) means two objects are equal iff their members are equal, so the defaulted member-wise `==` is correct (Section 4.6). Where exceptions are unacceptable, use a factory returning `std::optional`/`std::expected` and a private constructor.

**Types and classifications.**

| Kind | Example | Enforced by |
|---|---|---|
| Value-range | `balance_ >= 0` | checks in mutators |
| Relational | `lo <= hi` | constructor and mutators |
| Canonical form | `gcd(num, den) == 1`, `den > 0` | normalisation in the constructor |
| Ownership | `data_ == nullptr` iff `n_ == 0` | all five special members |

**Formulation.** For an invariant $I$, constructor $K$ and public operations $op_j$: $\{\text{pre}\}\,K\,\{I\}$ and $\{I\wedge\text{pre}_j\}\,op_j\,\{I\wedge\text{post}_j\}$. *Legend:* Hoare triples $\{P\}\,S\,\{Q\}$ meaning "if $P$ holds before $S$ then $Q$ holds after". *Meaning:* by induction over the sequence of operations, $I$ holds in every reachable state. *Reasoning:* Section 4.6. *Assumptions:* all state is private; no friend or reference leak breaks it. *Use:* correctness argument. *Example:* `Fraction(6, -8)` is stored as $-3/4$ (Program 4).

**Short example.**

```cpp
Fraction(long long n, long long d) {
    if (d == 0) throw std::invalid_argument("zero denominator");
    if (d < 0) { n = -n; d = -d; }          // keep den > 0
    long long g = std::gcd(n < 0 ? -n : n, d);
    num_ = n / g;  den_ = d / g;            // lowest terms
}
```

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> Valid : constructor establishes I
    Valid --> Valid : public operation preserves I
    Valid --> [*] : destructor
    [*] --> [*] : constructor throws, no object exists
```

*Figure 18. States of an object: it is either not yet constructed (or failed to construct), or valid; there is no publicly visible invalid state.*

**Practical relevance.** Money, order and position types in trading code encode their invariants so that downstream code can trust them.

### 2.20 Immutable object design

**Definition.** An **immutable** object cannot be changed after construction: every "modification" returns a new object. `const` data members, no setters and `const` member functions are the tools.

**Intuition.** A coin does not change; if you want a different coin you get another one.

**Purpose and significance.** Immutable values can be shared freely (including between threads) without locking, cannot be corrupted by a caller, are simple to reason about and make good hash-map keys. The invariant is checked once, in the constructor.

**Detailed explanation.** Make data members `const` (or private with only `const` member functions), provide **"wither"** functions (`with_x(nx)`) that return a modified copy, and keep the class cheap to copy (small or sharing). Pitfall: `const` data members delete the implicitly generated copy *assignment* and move assignment (you cannot assign to a `const` member), so such objects can be copy-constructed but not assigned; a private non-`const` member with only `const` public functions gives the same interface guarantee while still allowing assignment of the whole object. Immutability also composes with `constexpr`: an immutable literal type can be created and used at compile time. It is the preferred design for events, prices, orders in a log and configuration objects, which must not change after being recorded.

**Types and classifications.**

| Technique | Effect | Trade-off |
|---|---|---|
| `const` data members | cannot change after construction | no copy assignment |
| private data + only `const` functions | cannot change through the interface | still assignable as a whole |
| "wither" functions | functional update, returns new object | allocation or copy per change |
| immutable shared data (`shared_ptr<const T>`) | cheap sharing | indirection |

**Formulation.** A functional update $s' = \text{with}_f(s, v)$ satisfies $s'.f=v$ and $s'.g=s.g$ for all $g\ne f$, and leaves $s$ unchanged. *Meaning:* copy-with-change. *Example:* `p.with_x(9)` gives a point with `x = 9`, `y = 2` while `p` stays `(1, 2)` (Program 4).

**Short example.**

```cpp
class Point {
public:
    constexpr Point(double x, double y) : x_(x), y_(y) {}
    constexpr Point with_x(double nx) const {
        return Point(nx, y_);
    }
private:
    const double x_, y_;
};
```

**Visual representation.**

```mermaid
flowchart LR
    P["p = Point(1, 2)"] -- "p.with_x(9)" --> Q["q = Point(9, 2)<br/>new object"]
    P --- U["p unchanged: (1, 2)"]
```

*Figure 19. A functional update creates a new object and leaves the original intact.*

**Practical relevance.** Market-data events, trade records, ledger entries and configuration are immutable so that history cannot be rewritten (topic 25: immutable ledger entries).

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 What the compiler adds to a class

For every class the compiler may implicitly declare and define up to six special member functions (default constructor, destructor, copy and move constructor, copy and move assignment) when they are not user-declared and the members allow it. It adds a hidden `this` parameter to every non-static member function, a vptr to polymorphic objects, and a vtable per polymorphic class. Knowing what is generated explains most surprises: a class with a raw pointer gets a shallow copy; a class with a user-declared destructor gets *no* move operations; a class with a `const` member gets no copy assignment.

### 3.2 Construction and destruction in a hierarchy

Construction proceeds from the base to the most derived class: base subobjects (in declaration order, virtual bases first), then members in declaration order, then the constructor body. While a base constructor runs, the object's dynamic type *is* the base, so virtual calls resolve to the base version (Program 2: `Derived obj;` prints `Base::init` from the base constructor and then `Derived::init` when called explicitly). Destruction reverses everything: the derived body, derived members in reverse, then the base. Therefore a base class constructor must not rely on derived overrides, and destructors must not call virtual functions that expect derived state.

### 3.3 Dynamic dispatch step by step

For `p->area()` with `Shape* p`: (1) the compiler knows `area` is virtual with slot index $k$; (2) at run time it loads `p->vptr`; (3) it loads the $k$-th function pointer from the vtable; (4) it calls it with `p` as `this`. Cost: two dependent loads and an indirect call that the CPU's branch predictor usually handles well; a possible cache miss on the vtable; no inlining unless the compiler can prove the dynamic type (**devirtualisation**, e.g. for `final` classes). Hence virtual functions suit coarse-grained operations; in tight inner loops a template (static polymorphism) or a `switch` over a tag may be faster (topics 6 and 10).

### 3.4 Copy, move and ownership transfer

An owning class chooses between *sole ownership* (copy is a deep duplicate or deleted, move transfers) and *shared ownership* (a shared handle; topic 3). Copy cost is $O(n)$ in the size of the owned data and move cost is $O(1)$. A function that returns a local by value benefits from NRVO (named return value optimisation) or, failing that, from the move constructor. A function parameter that will be stored should be taken *by value* and moved from (`void set(std::string s) { name_ = std::move(s); }`), which is optimal for both lvalue and rvalue arguments.

### 3.5 Object model summary

| Aspect | Mechanism | Cost |
|---|---|---|
| Data | members laid out in order with padding | `sizeof` |
| Non-virtual call | static binding, may be inlined | none |
| Virtual call | vptr, vtable, indirect call | 2 loads + indirect jump |
| Copy | member-wise, deep for owners | $O(n)$ |
| Move | steal resources | $O(1)$ |
| Construction | base, members, body | sum of parts |

### 3.6 Assumptions and boundary conditions

| Rule | Assumption | If it fails |
|---|---|---|
| Virtual dispatch by pointer or reference | access through a base reference | slicing: static type used |
| `delete` via base pointer | virtual destructor | undefined behaviour |
| Member-wise copy is correct | no raw owning pointers | double free, aliasing |
| Moved-from object is reusable | move leaves a valid state | use-after-move bugs |
| Invariant holds | all state private; no leaked references | broken guarantees |
| Hidden friend finds by ADL | at least one argument of the class type | operator not found |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Object size, alignment and padding

**Statement.** Each type has an alignment $a$ (a power of two); a member of alignment $a$ must start at an offset that is a multiple of $a$; the size of a class is rounded up to a multiple of the largest member alignment. A class with virtual functions has one extra pointer-sized member (the vptr).

**Symbols.** $s_i$ size and $a_i$ alignment of member $i$, $o_i$ its offset, $A=\max a_i$.

**Derivation.** Process members in declaration order. Start at $o=0$. For member $i$ set $o_i=\lceil o/a_i\rceil\cdot a_i$ (round up to the next multiple of $a_i$), then $o\leftarrow o_i+s_i$. At the end, $\text{sizeof}=\lceil o/A\rceil\cdot A$. The final rounding ensures that in an array every element, not only the first, is correctly aligned. *Example 1:* `struct Padded { char c; int i; char d; }`: $c$ at $0$; $i$ ($a=4$) at $\lceil1/4\rceil\cdot4=4$; $d$ at $8$; $o=9$; rounded to a multiple of $A=4$: $12$. *Example 2:* reordering to `{ int i; char c; char d; }` gives offsets $0,4,5$, end $6$, rounded to $8$. *Example 3:* `{ char c; double d; int i; }` places $d$ at $8$ and $i$ at $16$, ends at $20$ and is rounded to a multiple of $8$: $24$. *Virtual class:* a vptr of size $8$ and alignment $8$ is placed first, then `int x` at offset $8$; $o=12$, rounded to $16$. A derived `V2` adds `int y` at offset $12$ (it fits the padding): $o=16$, size $16$.

**Interpretation.** Declaring members from largest to smallest alignment minimises padding: the three-member struct drops from $12$ to $8$ bytes (Section 5.5). An empty class has size $1$ so that distinct objects have distinct addresses, but an empty *member* marked `[[no_unique_address]]` can share space with a neighbour (`sizeof(WithEmptyFree)` is $4$ instead of $8$).

### 4.2 Cost model of a virtual call

**Statement.** A virtual call costs one more dependent memory access than a direct call and prevents inlining of the callee unless the dynamic type is known.

**Derivation.** A direct call jumps to a known address. A virtual call must (1) read `p->vptr` (one load from the object), (2) read `vptr[k]` (one load from the vtable), (3) jump to the loaded address. The two loads are *dependent* (the second address comes from the first), so they cannot overlap. If the object and vtable are in cache each load costs a few cycles; a miss costs hundreds. The indirect jump is predicted by the branch predictor; if the call site always sees one dynamic type it is nearly free, but a call site cycling through many types suffers mispredictions. Since the callee is unknown at compile time the optimiser cannot inline it, losing follow-on optimisations.

**Construction detail.** The vptr is set progressively: during construction of the base `B` it points to `B`'s vtable; after `B`'s constructor finishes and `D`'s begins, it is changed to `D`'s vtable. Therefore a virtual call inside `B`'s constructor dispatches to `B::f`, which is exactly the behaviour of Program 2. Symmetrically, in a destructor the vptr is reset to the class being destroyed, so a virtual call in `~B` reaches `B::f`.

**Interpretation.** Virtual calls are cheap enough for interfaces called millions of times per second but are measurable in nanosecond-scale loops; devirtualisation (`final`, `-fdevirtualize`) and static polymorphism are the remedies.

### 4.3 Why destruction mirrors construction

**Statement.** Within one object the destruction order is exactly the reverse of the construction order, and member initialisation follows declaration order regardless of the initializer list.

**Derivation.** Each subobject may depend on subobjects constructed before it (for example a `Connection` member that uses a `Logger` member declared above). To release correctly, every subobject must be destroyed while everything it depends on is still alive, which is achieved by destroying in reverse order: lifetimes then *nest* like parentheses, $\text{begin}(m_1)<\text{begin}(m_2)<\text{end}(m_2)<\text{end}(m_1)$. A constructor may have several initializer lists across overloads in different orders; to make destruction independent of which constructor built the object, the order must be a property of the *class*, hence declaration order. The same nesting argument explains that automatic objects in a block are destroyed in reverse order of declaration and that bases are constructed before and destroyed after members.

**Interpretation.** Place a member that others depend on *before* them in the class body, and never write an initializer that reads a member declared later.

### 4.4 Exception safety of copy-and-swap

**Statement.** `T& operator=(T o) noexcept { swap(*this, o); return *this; }` gives the strong guarantee for assignment and is correct under self-assignment.

**Derivation.** The by-value parameter `o` is constructed *before* the body runs. If its construction throws (allocation failure while copying), the assignment never starts and `*this` is unchanged: the strong guarantee. Inside the body only `swap` is called, which exchanges pointers and integers and cannot throw, so the body cannot fail. After the swap, `o` holds the old state and its destructor releases it. For self-assignment `a = a`, `o` is an independent copy of `a`, the swap exchanges equal contents, and the old resource is released once: no double free and no special `if (this == &o)` test. For an rvalue argument `o` is move-constructed (or the temporary is elided into the parameter), so the same function acts as move assignment, with $0$ extra moves when the argument is a prvalue (Program 3: `c = Buffer(5)` adds no move).

**Interpretation.** One function covers copy and move assignment with strong safety, at the price of one extra move compared with a hand-written move assignment for lvalue-moves.

### 4.5 Implicit generation of special member functions

**Statement.** Whether the compiler generates a special member depends on what the user has declared.

**Derivation (by rule).** The standard reasons from "if you wrote custom copy or destruction, the default member-wise behaviour is probably wrong, so be conservative about generating moves".

| User declares | Default ctor | Destructor | Copy ctor | Copy assign | Move ctor | Move assign |
|---|---|---|---|---|---|---|
| nothing | generated | generated | generated | generated | generated | generated |
| any constructor | **not generated** | generated | generated | generated | generated | generated |
| destructor | generated | user | generated (deprecated) | generated (deprecated) | **not generated** | **not generated** |
| copy ctor or copy assign | generated | generated | user (or generated) | user (or generated) | **not generated** | **not generated** |
| move ctor or move assign | generated | generated | **deleted** | **deleted** | user (other not generated) | user (other not generated) |

"Not generated" for the move operations means that rvalues silently fall back on the *copy* operations, which is correct but slow. `= default` and `= delete` override the table in either direction.

**Interpretation.** If you declare *one* of the five, declare all five (rule of five) or none (rule of zero). In Program 3, `Buffer` declares all and `Person` none.

### 4.6 Invariants by induction, and canonical forms

**Statement.** If the constructor establishes invariant $I$ and every public operation preserves it, then $I$ holds for every object at every point where its public interface is called.

**Derivation.** Let $s_0$ be the state after construction and $s_{k+1}=op(s_k)$. Base: $I(s_0)$ by the constructor. Step: if $I(s_k)$ then $I(s_{k+1})$ by preservation. By induction $I(s_k)$ for all $k$. No other code can produce a state because the data are private (and no reference to them escapes).

**Canonical form for `Fraction`.** Invariant: $b>0$ and $\gcd(|a|,b)=1$ for the stored $a/b$. *Claim:* two such fractions $a/b$ and $c/d$ are equal as rational numbers iff $a=c$ and $b=d$, hence defaulted member-wise `==` is correct. *Proof:* if $a/b=c/d$ then $ad=bc$. Since $b\mid bc=ad$ and $\gcd(a,b)=1$, $b\mid d$; symmetrically $d\mid b$. With $b,d>0$ this gives $b=d$, so $a=c$. The converse is immediate. *Preservation by multiplication:* $(a/b)(c/d)=ac/bd$ has $bd>0$, and the constructor divides by the gcd, restoring lowest terms. Check: $f=6/{-8}$ becomes $n=-6,d=8$ then $\gcd(6,8)=2$, giving $-3/4$; $f\cdot(2/3)=-6/12\to-1/2$ (Program 4).

**Interpretation.** Choose a representation with a canonical form so that equality, hashing and ordering are cheap and correct.

### 4.7 Liskov substitution and the Square/Rectangle problem

**Statement.** Public inheritance is correct only if a derived object can stand in for a base object without breaking any client that relies on the base's contract.

**Derivation.** Let `Rectangle` have the contract: `set_width(w)` makes `width() == w` and leaves `height()` unchanged. A client function `void stretch(Rectangle& r) { r.set_width(10); r.set_height(5); assert(r.area() == 50); }` is correct for every rectangle. Let `Square : public Rectangle` keep its invariant $\text{width}=\text{height}$ by making `set_width` also set the height. Then after `set_width(10)` the height changed, violating the base postcondition; after `set_height(5)` both are $5$ and `area() == 25`, so the client's assertion fails. The derived class strengthened the invariant, which a subtype may not do. The rules: preconditions may not be strengthened, postconditions may not be weakened, base invariants must be preserved.

**Interpretation.** "Is-a" in the mathematical sense is not enough; behavioural substitutability decides. The usual repair is to remove the relationship, make `Square` and `Rectangle` immutable values (so no setter contract exists), or derive both from an abstract `Shape`.

### 4.8 Operator overloading identities

**Statement.** Defining `+` through `+=` and `<`, `>`, `<=`, `>=` through `<=>` preserves algebraic consistency with fewer definitions.

**Derivation.** If `a += b` is defined to modify `a` as $a\leftarrow a+b$, then $\text{copy}(a)\mathrel{+}=b$ evaluates to $a+b$ without modifying $a$: `operator+(T a, T b) { return a += b; }`. Because the left parameter is a by-value copy, no reference to the caller's object is modified. For ordering, a three-way comparison returns one of `less`, `equal`, `greater`; then $a<b\iff(a\,\text{<=>}\,b)<0$, $a\le b\iff(a\,\text{<=>}\,b)\le0$, and so on, so one function defines all four relational operators consistently (and a defaulted one compares members lexicographically in declaration order). For postfix increment: `T operator++(int) { T old = *this; ++*this; return old; }` costs one copy compared to the prefix form, which is why `++x` is preferred for non-trivial types in loops.

**Interpretation.** Fewer primitives to define means fewer chances for inconsistent behaviour (for example `==` and `<` disagreeing).

---


## 5. Executable Models (C++)

All programs are complete, were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, x86-64 Linux, no warnings except where a pragma is shown) and run; the outputs below are the real captured outputs. Sizes in Section 5.5 are platform dependent.

### 5.1 Classes, constructors, lifetime, initialiser order, `static` and `const`

**Pseudocode.**

```text
class Tracer: ctor/copy/dtor print a line; static counter live_
class Account: owner, balance, const id from a static counter
class Holder: members declared first, second; init list says second,
    first
main:
  block { a; block { b; print live }; c; print end }   (nesting)
  Holder h                  (which member is built first?)
  t1 = Tracer("t1"); t2 = copy of t1; Tracer("temp");
  print live
  ann.withdraw(2500), ann.withdraw(99999); read through const ref
```

```cpp
// Program 1: classes, constructors, lifetime, static, const
#include <iostream>
#include <string>
#include <utility>

class Tracer {
public:
    explicit Tracer(std::string name) : name_(std::move(name)) {
        std::cout << "ctor " << name_ << '\n';
        ++live_;
    }
    Tracer(const Tracer& o) : name_(o.name_ + "-copy") {
        std::cout << "copy " << name_ << '\n';
        ++live_;
    }
    ~Tracer() {
        std::cout << "dtor " << name_ << '\n';
        --live_;
    }
    static int live() { return live_; }

private:
    std::string name_;
    static inline int live_ = 0;
};

class Account {
public:
    Account(std::string owner, long long cents)
        : owner_(std::move(owner)),
          balance_(cents),
          id_(++last_id_) {}
    bool withdraw(long long cents) {
        if (cents <= 0 || cents > balance_) return false;
        balance_ -= cents;
        return true;
    }
    long long balance() const { return balance_; }
    int id() const { return id_; }
    const std::string& owner() const { return owner_; }
    static int accounts_opened() { return last_id_; }

private:
    std::string owner_;
    long long balance_;  // invariant: never negative
    const int id_;       // const member: must use the init list
    static inline int last_id_ = 0;
};

struct Member {
    explicit Member(const char* n) {
        std::cout << "member " << n << '\n';
    }
};
#pragma GCC diagnostic ignored "-Wreorder"
struct Holder {
    Member first;
    Member second;
    Holder() : second("second"), first("first") {}
};

int main() {
    {
        Tracer a("a");
        {
            Tracer b("b");
            std::cout << "live " << Tracer::live() << '\n';
        }
        Tracer c("c");
        std::cout << "end of block\n";
    }
    Holder h;
    Tracer t1 = Tracer("t1");  // one construction (C++17)
    Tracer t2(t1);             // copy constructor
    Tracer("temp");            // destroyed at the semicolon
    std::cout << "live " << Tracer::live() << '\n';
    Account ann("Ann", 10000);
    Account bob("Bob", 500);
    const Account& view = ann;  // only const members are callable
    std::cout << ann.withdraw(2500) << ann.withdraw(99999) << ' '
              << view.balance() << ' ' << bob.id() << ' '
              << Account::accounts_opened() << '\n';
    return 0;
}
```

*Output:*

```text
ctor a
ctor b
live 2
dtor b
ctor c
end of block
dtor c
dtor a
member first
member second
ctor t1
copy t1-copy
ctor temp
dtor temp
live 2
10 7500 2 2
dtor t1-copy
dtor t1
```

**Reading the output.** The inner block prints `ctor b`, then `live 2` (only `a` and `b` are alive), then `dtor b` at the closing brace. `c` is created, and at the end of the outer block the objects die in reverse order: `dtor c`, `dtor a`. `Holder` lists `second` first in its initialiser list, but the members are built in *declaration* order, so `member first` precedes `member second` (the `#pragma` silences the warning that is the lesson of that line). `Tracer t1 = Tracer("t1")` prints one `ctor t1` and no copy (guaranteed elision); `Tracer t2(t1)` prints `copy t1-copy`; the unnamed `Tracer("temp")` is created and destroyed at its own semicolon, so `ctor temp` is followed at once by `dtor temp`, and `live` is $2$ (`t1` and `t2`). `ann.withdraw(2500)` succeeds (`1`), `withdraw(99999)` is rejected by the invariant check (`0`), the const view reads the balance $7500$, `bob.id()` is $2$ and two accounts were opened. At the end of `main`, `t2` (declared later) dies before `t1`.

**Complexity.** Construction and destruction are $O(1)$ per object here (plus the cost of copying the `std::string`, linear in its length). **Edge cases:** a `const` member (`id_`) can only be set in the initialiser list; the `static inline` counter is shared by all objects and is not part of `sizeof`; a function called through the `const Account&` must itself be `const`.

### 5.2 Inheritance, virtual functions, abstract classes, slicing and composition

**Pseudocode.**

```text
Shape: virtual ~Shape; pure virtual area(); virtual name();
    non-virtual describe() calls name() and area()
Circle overrides area, name; Square (final) overrides area only
store both in a vector of unique_ptr<Shape>; call describe()
leave the block: elements are destroyed in order
Dog d; Animal sliced = d; Animal& ref = d; call speak() on each
Derived obj: Base constructor calls the virtual init()
print sizeof a plain and a polymorphic class
Car contains an Engine member: print construction/destruction
```

```cpp
// Program 2: inheritance, virtual functions, abstract classes
#include <iostream>
#include <memory>
#include <string>
#include <vector>

class Shape {
public:
    virtual ~Shape() { std::cout << "~Shape\n"; }
    virtual double area() const = 0;  // pure virtual
    virtual std::string name() const { return "shape"; }
    void describe() const {  // non-virtual
        std::cout << name() << ' ' << area() << '\n';
    }
};
class Circle : public Shape {
public:
    explicit Circle(double r) : r_(r) {}
    ~Circle() override { std::cout << "~Circle\n"; }
    double area() const override { return 3.0 * r_ * r_; }
    std::string name() const override { return "circle"; }

private:
    double r_;
};
class Square final : public Shape {
public:
    explicit Square(double s) : s_(s) {}
    ~Square() override { std::cout << "~Square\n"; }
    double area() const override { return s_ * s_; }

private:
    double s_;
};

struct Animal {
    virtual std::string speak() const { return "..."; }
    virtual ~Animal() = default;
};
struct Dog : Animal {
    std::string speak() const override { return "Woof"; }
};

class Base {
public:
    Base() { init(); }
    virtual void init() { std::cout << "Base::init\n"; }
    virtual ~Base() = default;
};
class Derived : public Base {
public:
    void init() override { std::cout << "Derived::init\n"; }
};

struct Plain {
    int x;
};
struct WithVirtual {
    int x;
    virtual void f() {}
};

class Engine {
public:
    Engine() { std::cout << "Engine\n"; }
    ~Engine() { std::cout << "~Engine\n"; }
};
class Car {
public:
    Car() { std::cout << "Car\n"; }
    ~Car() { std::cout << "~Car\n"; }

private:
    Engine engine_;  // composition: a Car has an Engine
};

int main() {
    {
        std::vector<std::unique_ptr<Shape>> shapes;
        shapes.push_back(std::make_unique<Circle>(2.0));
        shapes.push_back(std::make_unique<Square>(3.0));
        for (const auto& s : shapes) s->describe();
        std::cout << "-- destroying shapes\n";
    }
    Dog d;
    Animal sliced = d;  // copies only the Animal part
    Animal& ref = d;
    std::cout << sliced.speak() << ' ' << ref.speak() << '\n';
    Derived obj;  // the constructor of Base runs first
    obj.init();
    std::cout << sizeof(Plain) << ' ' << sizeof(WithVirtual)
              << '\n';
    { Car car; }
    return 0;
}
```

*Output:*

```text
circle 12
shape 9
-- destroying shapes
~Circle
~Shape
~Square
~Shape
... Woof
Base::init
Derived::init
4 16
Engine
Car
~Car
~Engine
```

**Reading the output.** `describe()` is a non-virtual function of `Shape`, yet `name()` and `area()` inside it are virtual, so they dispatch on the dynamic type: `circle 12` ($3\cdot2^2$) and, because `Square` does not override `name`, `shape 9`. Destroying the vector destroys the `unique_ptr`s in order; each `delete` goes through the virtual destructor, so the most derived destructor runs first and then `~Shape`: `~Circle ~Shape ~Square ~Shape`. `Animal sliced = d` copied only the `Animal` part, so its `speak()` prints `...`, whereas the reference still denotes the `Dog` and prints `Woof`. For `Derived obj`, the `Base` constructor runs while the object is still a `Base`, so it prints `Base::init`; the later explicit call prints `Derived::init`. `sizeof` is $4$ for the plain class and $16$ for the polymorphic one: a hidden pointer ($8$ bytes) plus the `int` ($4$) padded to a multiple of $8$. Finally `Engine`, `Car` appear in that order (members before the owner's body) and `~Car`, `~Engine` in the reverse order.

**Complexity.** A virtual call costs one extra indirection through the vtable (constant time, but it usually prevents inlining). **Edge cases:** deleting a `Shape*` that points to a `Circle` is only defined because `~Shape` is virtual; `Square` is `final`, so nothing can derive from it and its virtual calls can be resolved statically; `Shape s;` would not compile because `Shape` is abstract.

### 5.3 The rule of five, `explicit`, `= default` and `= delete`

**Pseudocode.**

```text
Buffer owns an int array: ctor(n), dtor delete[]
copy ctor: allocate and copy elements, copies++
move ctor (noexcept): steal pointer, leave source empty, moves++
operator=(Buffer by value): swap with the parameter (copy-and-swap)
Person has string + vector members and declares nothing (rule of 0)
Meters has an explicit ctor; NoCopy deletes copying
static_assert the traits that these declarations promise
main: a(3); b = a; c = move(a); b = c; c = Buffer(5)
      vector<Buffer>: push_back(Buffer(2)), push_back(Buffer(4))
print the counters
```

```cpp
// Program 3: rules of zero/three/five, explicit, default, delete
#include <algorithm>
#include <cstddef>
#include <iostream>
#include <string>
#include <type_traits>
#include <utility>
#include <vector>

class Buffer {
public:
    static inline int copies = 0, moves = 0, allocs = 0;
    explicit Buffer(std::size_t n = 0)
        : n_(n), data_(n ? new int[n]() : nullptr) {
        if (n) ++allocs;
    }
    ~Buffer() { delete[] data_; }
    Buffer(const Buffer& o) : Buffer(o.n_) {  // copy
        std::copy(o.data_, o.data_ + n_, data_);
        ++copies;
    }
    Buffer(Buffer&& o) noexcept  // move
        : n_(std::exchange(o.n_, 0)),
          data_(std::exchange(o.data_, nullptr)) {
        ++moves;
    }
    Buffer& operator=(Buffer o) noexcept {  // copy-and-swap
        std::swap(n_, o.n_);
        std::swap(data_, o.data_);
        return *this;
    }
    std::size_t size() const { return n_; }
    int& operator[](std::size_t i) { return data_[i]; }

private:
    std::size_t n_;
    int* data_;
};

struct Person {  // rule of zero: members manage themselves
    std::string name;
    std::vector<int> scores;
};
struct Meters {
    explicit Meters(double v) : value(v) {}
    double value;
};
struct NoCopy {
    NoCopy() = default;
    NoCopy(const NoCopy&) = delete;
    NoCopy& operator=(const NoCopy&) = delete;
    NoCopy(NoCopy&&) = default;
};

static_assert(std::is_nothrow_move_constructible_v<Buffer>);
static_assert(std::is_nothrow_move_constructible_v<Person>);
static_assert(!std::is_convertible_v<double, Meters>);
static_assert(std::is_constructible_v<Meters, double>);
static_assert(!std::is_copy_constructible_v<NoCopy>);
static_assert(std::is_move_constructible_v<NoCopy>);

int main() {
    Buffer a(3);
    a[0] = 7;
    Buffer b = a;             // copy constructor
    Buffer c = std::move(a);  // move constructor
    std::cout << "a=" << a.size() << " b=" << b.size()
              << " c=" << c.size() << " b[0]=" << b[0] << '\n';
    b = c;          // copy assignment (copy, then swap)
    c = Buffer(5);  // move assignment (via the parameter)
    std::cout << "copies=" << Buffer::copies
              << " moves=" << Buffer::moves
              << " allocs=" << Buffer::allocs << '\n';
    std::cout << b.size() << ' ' << c.size() << '\n';
    std::vector<Buffer> v;
    v.push_back(Buffer(2));
    v.push_back(Buffer(4));
    std::cout << "moves after growth=" << Buffer::moves
              << " copies=" << Buffer::copies << '\n';
    return 0;
}
```

*Output:*

```text
a=0 b=3 c=3 b[0]=7
copies=2 moves=1 allocs=4
3 5
moves after growth=4 copies=2
```

**Reading the output.** `a` allocates once (`allocs=1`). `Buffer b = a` runs the copy constructor (which delegates to the size constructor: `allocs=2`, `copies=1`). `Buffer c = std::move(a)` runs the move constructor, so `a` is left with size $0$ and `moves=1`; the first line shows `a=0 b=3 c=3` and `b[0]=7` proves that `b` has its own copy of the data. `b = c` is copy assignment: the by-value parameter is *copy*-constructed from the lvalue `c` (`copies=2`, `allocs=3`), the contents are swapped and the old array of `b` is released when the parameter dies. `c = Buffer(5)` binds a prvalue to the by-value parameter, which is constructed in place (C++17 elision), so it costs one allocation (`allocs=4`) and *no* move; the totals are `copies=2 moves=1 allocs=4` and the sizes `3 5`. For the vector, the first `push_back` moves the temporary into the new element (one move). The second one makes the vector grow: the new element is moved in, and then the old element is moved to the new storage because the move constructor is `noexcept`: this gives $1+1+2=4$ moves in total at the end (`moves after growth=4`), `copies` is unchanged. If the move constructor were not `noexcept`, the vector would *copy* during growth. The `static_assert`s verify at compile time that `Buffer` and `Person` are nothrow movable, that `Meters` is not implicitly convertible from `double` but is constructible from it, and that `NoCopy` is movable but not copyable.

**Complexity.** Copy: $O(n)$ time and $O(n)$ extra space; move and swap: $O(1)$. **Edge cases:** self-assignment `b = b` is safe because the copy is made first; the moved-from `Buffer` is valid but empty (destructible and assignable); `new int[0]` is avoided by testing `n ? ... : nullptr`.

### 5.4 Operator overloading, friends, invariants and immutability

**Pseudocode.**

```text
Money(cents): +=, + (hidden friend via +=), unary -, <=> defaulted,
    operator<< prints dollars.cents
Fraction(n, d): reject d == 0; make d > 0; divide by gcd;
    == defaulted
Vec2: operator[] (const and non-const), prefix and postfix ++,
    non-member 2.0 * v
Point: const members, with_x() returns a new Point
Ledger: private total; friend class Auditor reads it
main: print the results of each, catch the invalid fraction
```

```cpp
// Program 4: operator overloading, friends, invariants,
// immutability
#include <compare>
#include <iostream>
#include <numeric>
#include <stdexcept>

class Money {
public:
    constexpr explicit Money(long long cents = 0) : c_(cents) {}
    constexpr Money& operator+=(Money o) {
        c_ += o.c_;
        return *this;
    }
    friend constexpr Money operator+(Money a, Money b) {
        return a += b;
    }
    constexpr Money operator-() const { return Money(-c_); }
    auto operator<=>(const Money&) const = default;
    friend std::ostream& operator<<(std::ostream& os, Money m) {
        long long a = m.c_ < 0 ? -m.c_ : m.c_;
        return os << (m.c_ < 0 ? "-$" : "$") << a / 100 << '.'
                  << (a % 100 < 10 ? "0" : "") << a % 100;
    }

private:
    long long c_;  // minor units: no floating-point rounding
};

class Fraction {  // invariant: den > 0 and gcd(|num|, den) == 1
public:
    Fraction(long long n, long long d) {
        if (d == 0)
            throw std::invalid_argument("zero denominator");
        if (d < 0) {
            n = -n;
            d = -d;
        }
        long long g = std::gcd(n < 0 ? -n : n, d);
        num_ = n / g;
        den_ = d / g;
    }
    Fraction operator*(const Fraction& o) const {
        return Fraction(num_ * o.num_, den_ * o.den_);
    }
    bool operator==(const Fraction&) const = default;
    friend std::ostream& operator<<(std::ostream& os,
                                    const Fraction& f) {
        return os << f.num_ << '/' << f.den_;
    }

private:
    long long num_ = 0, den_ = 1;
};

class Vec2 {
public:
    Vec2(double x, double y) : x_(x), y_(y) {}
    double& operator[](int i) { return i == 0 ? x_ : y_; }
    double operator[](int i) const { return i == 0 ? x_ : y_; }
    Vec2& operator++() {
        ++x_;
        ++y_;
        return *this;
    }  // prefix
    Vec2 operator++(int) {
        Vec2 old = *this;
        ++*this;
        return old;
    }
    friend Vec2 operator*(double k, const Vec2& v) {
        return Vec2(k * v.x_, k * v.y_);
    }

private:
    double x_, y_;
};

class Point {  // immutable: every "change" returns a new object
public:
    constexpr Point(double x, double y) : x_(x), y_(y) {}
    constexpr double x() const { return x_; }
    constexpr double y() const { return y_; }
    constexpr Point with_x(double nx) const {
        return Point(nx, y_);
    }

private:
    const double x_, y_;
};

class Ledger {
    friend class Auditor;  // friend class sees the privates
    long long total_ = 12345;
};
class Auditor {
public:
    static long long peek(const Ledger& l) { return l.total_; }
};

int main() {
    constexpr Money a(1999), b(501);
    std::cout << a + b << ' ' << -a << ' ' << (a < b) << ' '
              << (a + b == Money(2500)) << '\n';
    Fraction f(6, -8), g(2, 3);
    std::cout << f << ' ' << f * g << ' '
              << (f == Fraction(-3, 4)) << '\n';
    try {
        Fraction bad(1, 0);
    } catch (const std::invalid_argument& e) {
        std::cout << "caught: " << e.what() << '\n';
    }
    Vec2 v(1, 2);
    Vec2 old = v++;
    std::cout << old[0] << old[1] << ' ' << v[0] << v[1] << ' '
              << (2.0 * v)[1] << '\n';
    constexpr Point p(1, 2);
    constexpr Point q = p.with_x(9);
    std::cout << p.x() << ' ' << q.x() << ' ' << q.y() << '\n';
    std::cout << Auditor::peek(Ledger{}) << '\n';
    return 0;
}
```

*Output:*

```text
$25.00 -$19.99 0 1
-3/4 -1/2 1
caught: zero denominator
12 23 6
1 9 2
12345
```

**Reading the output.** `1999 + 501 = 2500` cents is printed `$25.00`; `-a` is `-$19.99`; `a < b` is false (`0`) and the sum equals `Money(2500)` (`1`), all computed in integers so there is no rounding error. `Fraction(6, -8)` is normalised to $-3/4$; multiplying by $2/3$ gives $-6/12$ and the constructor reduces it to $-1/2$; the defaulted `==` finds `f == Fraction(-3, 4)` true because both are in canonical form. `Fraction(1, 0)` throws before an object exists, so no invalid fraction can be observed. `v++` returns the old value $(1,2)$ and leaves $v=(2,3)$, so the line prints `12 23` and `(2.0 * v)[1]` is $6$. The immutable `Point` is never modified: `q` is a new object with `x=9` and the same `y`, and `p.x()` is still $1$. `Auditor` sees the private total `12345` only because `Ledger` named it a friend.

**Complexity.** All operators are $O(1)$; `Fraction` construction is $O(\log\max(|n|,d))$ because of `std::gcd`. **Edge cases:** `Money` stores integer minor units, so $0.1+0.2$-style errors cannot occur; `a % 100 < 10` pads the cents; negative fractions keep the sign in the numerator; `std::gcd(0, d)` is $d$, so $0/5$ becomes $0/1$; overflow of `num_ * o.num_` is not checked here (an exam-worthy limitation).

### 5.5 Object layout, padding and the virtual pointer

**Pseudocode.**

```text
Padded {char; int; char}, Packed {int; char; char}, Mixed {char;
    double; int}: print sizeof and offsets, alignof
Empty, WithEmpty {int; Empty}, WithEmptyFree {int; Empty marked
    no_unique_address}
Plain {int}, V1 {int; virtual f}, V2 : V1 {int}
print all sizes
```

```cpp
// Program 5: object layout, padding and the virtual pointer
#include <cstddef>
#include <iostream>

struct Padded {
    char c;
    int i;
    char d;
};
struct Packed {
    int i;
    char c;
    char d;
};
struct Mixed {
    char c;
    double d;
    int i;
};
struct Empty {};
struct WithEmpty {
    int i;
    Empty e;
};
struct WithEmptyFree {
    int i;
    [[no_unique_address]] Empty e;
};
struct V1 {
    int x;
    virtual void f() {}
};
struct V2 : V1 {
    int y;
};
struct Plain {
    int x;
};

int main() {
    std::cout << sizeof(Padded) << ' ' << sizeof(Packed) << ' '
              << sizeof(Mixed) << '\n';
    std::cout << offsetof(Padded, i) << ' ' << offsetof(Padded, d)
              << ' ' << alignof(Padded) << ' ' << alignof(Mixed)
              << '\n';
    std::cout << sizeof(Empty) << ' ' << sizeof(WithEmpty) << ' '
              << sizeof(WithEmptyFree) << '\n';
    std::cout << sizeof(Plain) << ' ' << sizeof(V1) << ' '
              << sizeof(V2) << '\n';
    return 0;
}
```

*Output:*

```text
12 8 24
4 8 4 8
1 8 4
4 16 16
```

**Reading the output.** `Padded` is $12$ bytes: `c` at offset $0$, three bytes of padding, `i` at $4$, `d` at $8$, and three bytes of tail padding so that arrays keep every `int` aligned; reordering the same members as `Packed` gives $8$. `Mixed` is $24$ because `double` forces alignment $8$ (`alignof(Mixed)` is $8$): $1+7+8+4+4$ (tail). An `Empty` object has size $1$ so that distinct objects have distinct addresses, an empty member makes `WithEmpty` $8$ (a $4$-byte `int`, one byte, tail padding), but `[[no_unique_address]]` lets the empty member overlap the `int` and gives $4$. A class with a virtual function needs the hidden vptr: `V1` is $16$ ($8$ for the pointer, $4$ for `x`, $4$ padding) and `V2`, which adds an `int` into that padding, is still $16$.

**Complexity.** Layout is a compile-time property; it costs memory (padding, vptr) and cache efficiency, not time. **Edge cases:** the exact sizes are implementation-defined; never write or read a class by copying its bytes unless it is trivially copyable; `offsetof` is only meaningful for standard-layout classes.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: A complete lifetime trace of Program 1

**Problem.** Derive the output of Program 1 without running it.

**Given.** The code of Section 5.1; constructors and destructors print one line each; temporaries die at the end of the full expression.

**Required.** The exact sequence of lines, and the value of `Tracer::live()` at each print.

**Approach.** Walk the statements in order and keep a stack of live objects; apply "reverse order of construction" at every closing brace and at the end of `main`.

**Solution.**

| Step | Statement | Prints | Live stack (bottom to top) | `live()` |
|---|---|---|---|---|
| 1 | `Tracer a("a")` | `ctor a` | a | 1 |
| 2 | `Tracer b("b")` | `ctor b` | a, b | 2 |
| 3 | print live | `live 2` | a, b | 2 |
| 4 | inner `}` | `dtor b` | a | 1 |
| 5 | `Tracer c("c")` | `ctor c` | a, c | 2 |
| 6 | print | `end of block` | a, c | 2 |
| 7 | outer `}` | `dtor c`, `dtor a` | (empty) | 0 |
| 8 | `Holder h` | `member first`, `member second` | h | 0 |
| 9 | `Tracer t1 = Tracer("t1")` | `ctor t1` | h, t1 | 1 |
| 10 | `Tracer t2(t1)` | `copy t1-copy` | h, t1, t2 | 2 |
| 11 | `Tracer("temp");` | `ctor temp`, `dtor temp` | h, t1, t2 | 2 |
| 12 | print live | `live 2` | h, t1, t2 | 2 |
| 13 | end of `main` | `dtor t1-copy`, `dtor t1` | | 0 |

For the account line: `ann` has $10000$ cents; `withdraw(2500)` returns `true` and leaves $7500$; `withdraw(99999)` fails because $99999>7500$. The `<<` operands are evaluated left to right (C++17), so the output is `1`, `0`, a space, the const view's balance $7500$, a space, `bob.id()` $=2$, a space, `accounts_opened()` $=2$, i.e. `10 7500 2 2`.

**Interpretation.** Every line of the output follows from three rules: base-first/member-first construction, reverse-order destruction and "temporaries die at the semicolon". The `live` counter is a cheap way to test those rules.

### Worked Example 2: Dispatch and destruction in Program 2

**Problem.** Explain why `shapes[0]->describe()` prints `circle 12` although `describe` belongs to `Shape`, why the second line says `shape 9`, and draw the dispatch.

**Given.** `Circle(2.0)` has `area() = 3 r^2`; `Square(3.0)` overrides `area` but not `name`.

**Required.** The two lines of output, and the order of the destructor calls.

**Approach.** Build each object's vtable, then look up each virtual call by slot.

**Solution.**

1. Vtable of `Circle`: slot 0 `~Circle`, slot 1 `Circle::area`, slot 2 `Circle::name`. Vtable of `Square`: slot 0 `~Square`, slot 1 `Square::area`, slot 2 `Shape::name` (inherited, not overridden).
2. `describe()` is non-virtual, so `shapes[0]->describe()` calls `Shape::describe` directly with `this` pointing to the `Circle` subobject.
3. Inside it, `name()` is `(*this->vptr[2])(this)`. The vptr of the first object is `Circle`'s table, so `Circle::name` runs: `circle`. `area()` is slot 1: $3\cdot2^2=12$.
4. The second object has `Square`'s table: slot 2 is `Shape::name`, so `shape`; slot 1 gives $3^2=9$.
5. When the vector dies, each `unique_ptr<Shape>` runs `delete p` on a `Shape*`. Because `~Shape` is virtual, slot 0 of the dynamic type is called: `~Circle`, which then runs `~Shape` implicitly: `~Circle ~Shape`, then `~Square ~Shape`.

```mermaid
flowchart LR
    S0["shapes[0]"] --> O0["Circle object: vptr, r_"]
    O0 --> V0["Circle vtable: ~Circle, area, name"]
    S1["shapes[1]"] --> O1["Square object: vptr, s_"]
    O1 --> V1["Square vtable: ~Square, area, Shape::name"]
```

*Figure 20. Two `Shape` pointers with different dynamic types: the vptr stored in each object selects a different table, and `Square`'s `name` slot points to the inherited function.*

**Interpretation.** Non-virtual functions are chosen by the pointer's static type, virtual ones by the object's dynamic type; the pointer type only decides which *slot numbers* are legal.

### Worked Example 3: Counting copies, moves and allocations in Program 3

**Problem.** Reproduce `copies=2 moves=1 allocs=4` and `moves after growth=4`.

**Given.** The `Buffer` class: the size constructor allocates (if $n>0$), the copy constructor delegates to it and then copies, the move constructor steals, assignment is by value.

**Required.** The counters after each statement.

**Approach.** For each statement decide how the object or by-value parameter is *initialised*: lvalue source gives a copy, xvalue gives a move, prvalue gives neither (elision).

**Solution.**

| Statement | How it is initialised | copies | moves | allocs |
|---|---|---|---|---|
| `Buffer a(3);` | size constructor | 0 | 0 | 1 |
| `Buffer b = a;` | copy ctor (lvalue), delegates | 1 | 0 | 2 |
| `Buffer c = std::move(a);` | move ctor (xvalue) | 1 | 1 | 2 |
| `b = c;` | parameter copy-constructed from lvalue `c` | 2 | 1 | 3 |
| `c = Buffer(5);` | prvalue initialises the parameter directly | 2 | 1 | 4 |

After these lines the first report prints `copies=2 moves=1 allocs=4`. For the vector: `push_back(Buffer(2))` builds a temporary (a 5th allocation) and moves it into the element (move 2); `push_back(Buffer(4))` builds a temporary (a 6th allocation), the vector reallocates from capacity 1 to 2, moves the new element in (move 3) and then relocates the old element with a move because the move constructor is `noexcept` (move 4). `copies` stays $2$. Hence `moves after growth=4`.

**Interpretation.** Copies are expensive ($O(n)$ plus allocation) and moves cheap ($O(1)$); `noexcept` on the move constructor is what lets standard containers use the cheap one during growth.

### Worked Example 4: Money in minor units and `Fraction` normalisation

**Problem.** (a) Show why `Money` stores integer cents. (b) Normalise `Fraction(6, -8)` and multiply by $2/3$. (c) Evaluate the `Vec2` line.

**Given.** Program 4.

**Required.** The printed values and the justification.

**Approach.** (a) Compare with binary floating point; (b) apply the constructor's three steps; (c) apply the prefix/postfix definitions.

**Solution.**

1. (a) $1999+501=2500$ cents, exactly $\$25.00$. Prices such as $0.1$ and $0.2$ are not representable in binary floating point and $0.1+0.2$ is $0.30000000000000004$, so equality tests on summed prices fail; integers add exactly (until overflow). Printing converts back: $a/100$ and $a\%100$ with a leading zero when the cents are below $10$.
2. (b) The constructor receives $n=6$, $d=-8$. Step 1: $d\ne0$. Step 2: $d<0$, so $n=-6$, $d=8$. Step 3: $g=\gcd(6,8)=2$, so the stored value is $-3/4$. Multiplication forms $(-3\cdot2)/(4\cdot3)=-6/12$ and the constructor reduces it with $g=6$ to $-1/2$.
3. (c) `Vec2 old = v++;` calls the postfix operator, which copies $(1,2)$, increments $v$ to $(2,3)$ and returns the copy: `old = (1,2)`. The print shows `12` then `23`. `2.0 * v` is the non-member `operator*(double, const Vec2&)`, giving $(4,6)$ and `[1]` is $6$.

**Interpretation.** Choosing a representation with an invariant (cents; lowest terms with a positive denominator) removes whole classes of bugs, and the operators then only need to preserve that invariant.

### Worked Example 5: Computing a layout by hand

**Problem.** Find `sizeof` and `alignof` of `struct S { char a; double b; short c; int d; };`, then of the same members reordered by decreasing alignment, and of `struct T : V1 { char tag; };` where `V1` is the class of Program 5.

**Given.** LP64: `char` 1/1, `short` 2/2, `int` 4/4, `double` 8/8 (size/alignment), pointer 8/8.

**Required.** Sizes and the offset of each member.

**Approach.** Place each member at the next offset that is a multiple of its alignment; the total is rounded up to the largest alignment.

**Solution.**

1. `S`: `a` at $0$ (ends at $1$); `b` needs a multiple of $8$, so it goes to $8$ (ends at $16$); `c` at $16$ (ends at $18$); `d` needs a multiple of $4$, so $20$ (ends at $24$). Largest alignment is $8$ and $24$ is already a multiple: `sizeof(S) = 24`, with $7+2=9$ bytes of padding.
2. Reordered `{double b; int d; short c; char a;}`: offsets $0,8,12,14$; end at $15$; rounded up to $16$. So `sizeof = 16`: padding drops from $9$ bytes to $1$.
3. `T : V1 { char tag; }`: `V1` has the vptr at $0$ and `x` at $8$ (ends at $12$). A derived class may place its own member into the tail padding of the base *only if* the base is not a POD for layout purposes; with the Itanium ABI used by GCC the base is not POD (it has virtual functions), so `tag` goes at offset $12$ (ends at $13$) and the total is rounded to $16$. Hence `sizeof(T) = 16`, consistent with `V2` in Program 5.

**Interpretation.** Order members from the largest alignment to the smallest to minimise padding, but do so only when size matters (large arrays of objects); readability usually wins elsewhere.

---

## 7. Comparative Analysis

### 7.1 Non-virtual, virtual and pure virtual functions; static and dynamic polymorphism

| | Non-virtual member | Virtual member | Pure virtual member | Template (static polymorphism) |
|---|---|---|---|---|
| Resolved | compile time, by static type | run time, by dynamic type | run time | compile time (instantiation) |
| Cost per call | direct call, inlinable | one indirection through the vtable | same | direct call, inlinable |
| Object size | no change | adds one vptr per object | same | no change |
| Class becomes abstract | no | no | yes | not applicable |
| Can be overridden | hides, does not override | overrides | must be overridden to instantiate | by specialisation or different type |
| Typical use | fixed behaviour | extensible interface | pure interface | generic, performance-critical code |

The fundamental difference: a virtual function lets *old code call new code* without recompilation (open extension at run time), while a template fixes the set of types at compile time but allows full inlining. Use virtual functions when the set of types is open or chosen at run time, templates when it is closed and speed matters.

### 7.2 Composition versus inheritance, `struct` versus `class`

| | Composition (has-a) | Public inheritance (is-a) | Private inheritance |
|---|---|---|---|
| Relationship | contains a member object | derived is a kind of base | implemented in terms of base |
| Coupling | low: only the public interface of the part is used | high: derived sees protected parts and fixes the layout | medium |
| Polymorphic substitution | no | yes (through pointers or references) | no |
| Replace the part at run time | yes, if held by pointer to an interface | no, fixed by the type | no |
| Reuse of code | forwarding functions | automatic | automatic, but not exposed |
| Main risk | forwarding boilerplate | Liskov violations, slicing, fragile base class | surprising name lookup |

```mermaid
flowchart TD
    A["Need to reuse behaviour of class B?"] --> B{"Is every D truly usable wherever a B is expected?"}
    B -- yes --> C{"Do clients use D through a B pointer or reference?"}
    C -- yes --> D["Public inheritance from an abstract interface"]
    C -- no --> E["Prefer composition"]
    B -- no --> E
```

*Figure 21. A decision procedure: inherit publicly only for true behavioural substitutability that clients use polymorphically; otherwise hold the other class as a member.*

`struct` versus `class` differ only in the *default* access and default inheritance (`public` for `struct`, `private` for `class`); the convention is `struct` for plain data aggregates with no invariant and `class` for types that enforce one.

### 7.3 Copy versus move; member versus non-member operators; mutable versus immutable types

| | Copy | Move |
|---|---|---|
| Source after the operation | unchanged | valid but unspecified (usually empty) |
| Cost for an owner of $n$ elements | $O(n)$, allocation | $O(1)$, pointer steal |
| Selected when | source is an lvalue | source is an rvalue (temporary or `std::move`) |
| Exception behaviour | may throw (allocation) | should be `noexcept` |
| Needed for | independent duplicates | cheap transfer, return by value, container growth |

| | Member operator | Non-member (often hidden friend) |
|---|---|---|
| Left operand | must be of the class type | any type: `2.0 * v` works |
| Implicit conversion of the left operand | no | yes (for non-templates) |
| Must be a member | `=`, `[]`, `()`, `->` | stream `<<` and `>>` (left operand is a stream) |
| Typical use | modify `*this`: `+=`, `++`, `[]` | symmetric: `+`, `==`, `<<` |

| | Mutable class | Immutable class |
|---|---|---|
| State change | in place through setters | new object returned (`with_x`) |
| Invariant checking | at every setter | once, in the constructor |
| Sharing between threads | needs locks | safe without locks |
| Cost | cheap updates | may allocate per change |
| Assignment | normal | `const` members delete it unless the object is replaced by another |

Commonly confused: *moving does not destroy anything*; it transfers resources and leaves a destructible shell. `std::move` is only a cast to an rvalue and moves nothing by itself.

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: an exchange gateway behind an abstract interface

A trading system must talk to several venues. The strategy code is written against an abstract class `OrderGateway` with pure virtual functions `send(const Order&)`, `cancel(OrderId)` and a virtual destructor; `FixGateway`, `BinaryGateway` and a `SimulatedGateway` derive from it. The strategy holds a `std::unique_ptr<OrderGateway>`, so a backtest swaps in the simulator without touching strategy code, and the unit tests use a recording fake. The cost of one virtual call per order is negligible compared with network latency; in the inner loop of the matching simulator the team uses a template parameter instead to let the compiler inline. Lessons: interfaces are abstract classes with virtual destructors; ownership is expressed with `unique_ptr`; polymorphism is used where the set of types is open, templates where speed dominates.

### 8.2 Case study: an order and ledger value type

A ledger keeps amounts in a `Money` class holding a signed 64-bit count of minor units, with `+=`, `+`, unary `-`, a defaulted `<=>` and a stream operator (Program 4). Adding two amounts in different currencies is a compile error because `Money` is templated on, or tagged with, a `Currency` type. The class has no default constructor, so a `Money` always has a meaning; all arithmetic is checked for overflow in the `+=` implementation. Its invariant is documented in one place, and every function can rely on it. The types are small, copyable and immutable in spirit, so they are passed by value and compared with `==` in tests. This replaces an earlier design with `double` fields that produced one-cent discrepancies in reconciliation.

### 8.3 Case study: an RAII wrapper for a file or socket handle

A C library returns an integer file descriptor that must be released with `close`. A class `Fd` stores the descriptor, closes it in its destructor, deletes copying (a descriptor has one owner), and provides a `noexcept` move constructor and move assignment that set the source to $-1$. A function can now return an `Fd` by value; an exception between opening and closing can no longer leak the descriptor because the destructor runs during stack unwinding. The class is a smaller version of `Buffer` in Program 3 and is the standard pattern behind `std::unique_ptr`, `std::fstream` and `std::lock_guard`.

### 8.4 Case study: immutable market-data events

A market-data feed handler publishes `Quote` and `Trade` events to many consumer threads. Each event class has `const` data members set in the constructor and no setters, so consumers can hold references without locking and a late consumer can never observe a half-updated event. A correction is expressed by creating a new event with the changed field (`with_price`, like `with_x` in Program 4). Because the classes are small, they are stored contiguously in a pre-allocated ring buffer; the team measured the padding of the event layout (Section 4.1) and reordered fields to bring the size down to one cache line. The disadvantage, a heap-free but copying design, is accepted because copies of a 48-byte object are cheap.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Deleting a derived object through a base pointer when the base destructor is not virtual. With `Base* p = new Derived; delete p;` and a non-virtual `~Base`, only `~Base` runs (formally undefined behaviour): the members of `Derived` leak and its destructor never executes. The rule is that a class meant to be a polymorphic base gets a public virtual destructor (or a protected non-virtual one). A related mistake is slicing: passing or storing a `Derived` by value in a `Base` variable copies only the base part and loses the overrides. Pass polymorphic objects by pointer or reference, and store them as `std::unique_ptr<Base>`.

> **Watch Out:** Trusting the order written in the initialiser list, or calling virtual functions in constructors. Members are initialised in *declaration* order, whatever order the list uses, so `Holder() : second(1), first(second + 1)` reads an uninitialised member if `first` is declared before `second` (`-Wreorder` warns). Likewise, inside a constructor or destructor the object's dynamic type is the class being constructed, so a virtual call reaches the base version (Program 2), never the override of a class that is not yet built. Keep initialisers independent of each other and do not call virtual functions from constructors and destructors; use a factory or a two-step `init()` call from outside.

> **Watch Out:** Owning a raw resource with the compiler's default copy operations, and writing moves that can throw. A class that holds `int* data_` and defines only a destructor gets a member-wise copy: two objects point to one array and both `delete[]` it (double free). Apply the rule of five (or, better, the rule of zero with `std::vector` and `std::unique_ptr`). If the move constructor is not `noexcept`, `std::vector` copies during growth, silently losing the performance benefit; and after a move the source must still be destructible. Self-assignment must not free the data before copying it, which copy-and-swap avoids.

> **Watch Out:** Const-correctness errors. Forgetting `const` on a getter means it cannot be called through a `const T&` (the usual compile error "passing const as this discards qualifiers"). Using `const_cast` to silence it, or `mutable` on state that is observable, breaks the promise of `const`. `mutable` is for caches, counters and mutexes that do not change the logical value. Also remember that `const` data members make the class non-assignable, that `const T*` and `T* const` differ, and that a `const` member function can return a non-const pointer to a pointee it holds (constness is shallow).

> **Watch Out:** Implicit conversions and single-argument constructors. A constructor `Meters(double)` that is not `explicit` lets `f(3.5)` silently create a `Meters`, and allows `Meters m = 3.5;`, so an overload set can become ambiguous or pick an unintended function. Mark single-argument constructors (and conversion operators) `explicit` unless the conversion is genuinely natural. Also, `Money m(); ` declares a *function* (the most vexing parse): use `Money m;` or `Money m{};`. Brace initialisation also forbids narrowing, so `Money m{1.5}` for an `int`-based type fails to compile, which is usually what you want.

> **Watch Out:** Operator overloading that surprises or that is inconsistent. Overload an operator only when its meaning is obvious (`+` for a numeric type, not for "add to a database"). Define `+` through `+=` and the comparison operators from `<=>`, so that `a + b` and `a += b` cannot disagree; make symmetric operators non-members; return `*this` by reference from assignments and prefix `++`, and a copy of the old value from postfix `++` (so `x++` costs a copy: prefer `++x` for class types). Never overload `&&`, `||` or the comma operator: the overloaded versions lose short-circuit evaluation and the guaranteed left-to-right order.

> **Watch Out:** Using public inheritance for code reuse instead of substitutability. `Square : public Rectangle` seems natural, but a `Square` cannot honour `set_width` followed by `set_height` independently (Section 4.7), and any client written for rectangles breaks. A derived class that has to disable or ignore inherited behaviour is a sign the relationship is wrong. Another trap is *hiding*: declaring `void f(int)` in `Derived` hides every `f` of `Base` (including `virtual void f(double)`) instead of overloading it; `override` makes the compiler check that you really override, and `using Base::f;` brings the other overloads in. Prefer composition, and inherit publicly only from abstract interfaces.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (definitions).** Distinguish a `class` from a `struct` in C++, list the three access levels, and explain why a constructor should use a member initialiser list instead of assignments in its body. When is the list *required*?

*Solution.* The only language difference is the default: members and base classes of a `struct` are `public`, those of a `class` are `private`. Access levels: `public` (anyone), `protected` (the class, its friends and derived classes), `private` (the class and its friends). In a constructor body, members have *already been initialised* (default-constructed) and the body would then assign to them: two steps, and for a type without a default constructor or an expensive default (such as a `std::string`) this is slower or impossible. The initialiser list initialises each member once, directly. It is **required** for `const` members, for reference members, for members and base classes without a default constructor, and when a delegating or base constructor must be chosen. Members are initialised in declaration order regardless of the order in the list.

**Question 2 (order of construction and destruction).** For the classes below, write down the exact output of the program.

```cpp
#include <iostream>

struct Part {
    const char* n;
    explicit Part(const char* name) : n(name) {
        std::cout << '+' << n << ' ';
    }
    ~Part() { std::cout << '-' << n << ' '; }
};
struct Base {
    Part pb{"pb"};
    Base() { std::cout << "Base "; }
    ~Base() { std::cout << "~Base "; }
};
struct Derived : Base {
    Part pd{"pd"};
    Derived() { std::cout << "Derived "; }
    ~Derived() { std::cout << "~Derived "; }
};

int main() {
    {
        Derived d;
        std::cout << "| ";
    }
    std::cout << '\n';
    return 0;
}
```

*Solution.* The output, as captured by running it, is:

```text
+pb Base +pd Derived | ~Derived -pd ~Base -pb 
```

Constructing `Derived d` first constructs the base subobject. Inside `Base`, its member `pb` is built before the body of the `Base` constructor runs, giving `+pb` then `Base`. Next the members of `Derived`: `+pd`, then the body of its constructor: `Derived`. The statement `| ` is printed while `d` is alive. At the closing brace destruction mirrors construction: the destructor body of `Derived` (`~Derived`), then its members (`-pd`), then the base destructor body (`~Base`) and the base members (`-pb`). The general order is: *bases, then members in declaration order, then the constructor body*; destruction is the exact reverse.

**Question 3 (virtual functions).** Define *virtual function*, *pure virtual function* and *abstract class*. Why does `Shape s;` fail to compile for the `Shape` of Program 2, but `Shape* p = new Circle(1);` compile? Can a pure virtual function have a body?

*Solution.* A **virtual function** is a member function whose call is resolved at run time from the dynamic type of the object. A **pure virtual function** is declared with `= 0`; it makes the class **abstract**, so objects of that class cannot be created, but pointers and references to it can exist. `Shape s;` would create an object of an abstract type, which is ill-formed because `area()` has no implementation to call; `new Circle(1)` creates a *concrete* class (it overrides all pure virtual functions) and the pointer to the base type is legal. Yes, a pure virtual function may have a definition outside the class (`void Shape::area() const {}` style) which derived classes can call explicitly; this is required for a pure virtual *destructor*, because destructors of all bases always run. A class deriving from an abstract class remains abstract until every pure virtual function is overridden.

**Question 4 (compiler-generated members).** For each class, state which special members the compiler generates or deletes: (a) `struct A { A(const A&); };` (b) `struct B { ~B(); };` (c) `struct C { C(C&&) = default; };` (d) `struct D { std::string s; const int k = 1; };`

*Solution.* Use the table of Section 4.5. (a) A user-declared copy constructor suppresses the *default* constructor (it is a constructor), so `A a;` fails; the destructor and copy assignment are generated (the latter is deprecated); the move operations are not declared, so rvalues use the copy operations. (b) A user-declared destructor leaves the default constructor, copy constructor and copy assignment generated (deprecated); the moves are not declared and fall back to copying. (c) A user-declared move constructor makes the copy constructor and copy assignment **deleted**; the move assignment is not declared, so `c1 = c2` fails; the default constructor is not generated because a constructor was declared. (d) The default constructor, destructor, copy constructor and move constructor are generated, because `const int k = 1` has an initialiser and can be copied or moved; both assignments are **deleted** because a `const` member cannot be assigned, so `d1 = d2` does not compile.

**Question 5 (comparison operators).** Write the equality and ordering operators for `struct Version { int major, minor; };` (a) in C++20 style and (b) in the pre-C++20 style, and state when a member form is not enough.

*Solution.*

```cpp
// (a) C++20: one defaulted operator gives ==, !=, <, <=, >, >=
struct Version {
    int major, minor;
    auto operator<=>(const Version&) const = default;
};
// (b) before C++20: two primitives, the rest derived from them
inline bool operator==(const Version& a, const Version& b) {
    return a.major == b.major && a.minor == b.minor;
}
inline bool operator<(const Version& a, const Version& b) {
    return a.major != b.major ? a.major < b.major
                              : a.minor < b.minor;
}
// then: != is !(a==b); > is b<a; <= is !(b<a); >= is !(a<b)
```

The defaulted `<=>` compares members in declaration order (lexicographic), so $1.9<2.0$ and $2.0<2.1$; it also provides `==` implicitly. Since `==` and `<` are defined from the same members, they cannot disagree. A **member** form is not enough when the left operand is not of the class type (`3 < v` with an implicit conversion on the left), and it cannot be used at all for `std::ostream& operator<<(std::ostream&, const T&)`, whose left operand is the stream: write it as a (hidden) friend or a free function.

**Question 6 (design).** Should `Car` inherit from `Engine`? Should `Square` inherit from `Rectangle`? Justify with the substitution principle.

*Solution.* A `Car` *has* an engine; it is not a kind of engine, so a function that takes an `Engine&` (for example to start it) must not accept a `Car`. Inheriting would also expose the `Engine` interface to every client of `Car` and fix the engine at compile time. With composition (`Engine engine_;` as in Program 2) the car uses the engine through its own interface, the part can be replaced (even by a pointer to an interface), and construction/destruction order is still well defined (`Engine` before `Car`, `~Car` before `~Engine`). `Square` and `Rectangle` are the classical counterexample: a client of `Rectangle` may set the width and the height independently and expect `area() = w*h`; a `Square` that keeps its sides equal strengthens the invariant and violates the contract (Section 4.7). So public inheritance is wrong unless the shapes are immutable values or both derive from an abstract `Shape`. The test is behavioural substitutability, not the English phrase "is a".

---

## 11. Independent Practice Questions

1. Predict the exact output of a program in which `struct Part` prints its name in the constructor and the destructor, `Base` has two `Part` members declared in the order `p1`, `p2` but its constructor initialiser list names `p2` first, `Derived : Base` has two `Part` members `q1`, `q2` declared in that order and a constructor body that prints a message, a global `Part g("global")` is defined before `main`, and `main` creates one `Derived` in an inner block and then a temporary `Part("tmp");`, and finally prints `done`. State where the global's lines appear and why.

2. Given `struct B { virtual void f() { puts("B"); } void g() { puts("gB"); f(); } virtual ~B() = default; };` and `struct D : B { void f() override { puts("D"); } void g() { puts("gD"); } };`, predict the output of `D d; B* p = &d; B& r = d; B v = d; p->g(); r.f(); v.f(); d.g(); p->f();` and then of a function `void show(B b) { b.f(); }` called with `d`. Explain every line in terms of static and dynamic types and slicing.

3. Implement a minimal class `Text` that owns a dynamically allocated, null-terminated character array. Provide the constructor from `const char*`, the destructor, copy constructor, copy assignment (copy-and-swap), move constructor, move assignment, and a `size()` function. For the statements `Text a("abc"); Text b = a; Text c = std::move(a); b = c; c = Text("xy");` give the number of allocations, copies and moves, and state the effect of omitting `noexcept` on the move operations.

4. Design an immutable class `Interval` for closed integer intervals $[lo,hi]$ with the invariant $lo\le hi$. Provide a constructor that enforces the invariant, `intersect` (returning `std::optional<Interval>`, empty when the intervals are disjoint), `hull` (the smallest interval containing both), `contains(int)`, equality and `operator<<`. Evaluate and print `[1,5]` intersect `[3,9]`, the hull of that result with `[7,8]`, and `[1,5]` intersect `[6,7]`, and explain how your design makes an invalid interval unrepresentable.

5. A programmer writes `class Stack : public std::vector<int> { public: void push(int v) { push_back(v); } int pop() { int x = back(); pop_back(); return x; } };`. List at least three distinct design or safety problems with this class, redesign it with composition so that its invariants are protected, and explain precisely why `delete` of a `Stack` through a `std::vector<int>*` has undefined behaviour.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Definition |
|---|---|
| Class | user-defined type bundling data members and member functions; `class` defaults to private, `struct` to public |
| Constructor | function that establishes the invariant; runs once at object creation; no return type |
| Destructor | function run at the end of the lifetime; releases resources; never throws |
| Initialiser list | direct initialisation of members and bases in *declaration* order |
| `static` member | one instance per class; `static inline` allows in-class definition |
| `const` member function | promises not to modify the observable state; callable on `const` objects |
| Encapsulation | hiding representation behind an interface that preserves the invariant |
| Inheritance | derived class contains a base subobject and extends its interface |
| Virtual function | resolved at run time by the dynamic type (through the vptr and vtable) |
| Abstract class | has at least one pure virtual function (`= 0`); cannot be instantiated |
| RAII | a resource is acquired in a constructor and released in the destructor |
| Class invariant | condition true after construction and after every public operation |
| Slicing | copying a derived object into a base object by value, losing the derived part |

### 12.2 Order of events and rules

| Rule | Statement |
|---|---|
| Construction | bases (declaration order), then members (declaration order), then the constructor body |
| Destruction | destructor body, then members (reverse), then bases (reverse) |
| Temporaries | destroyed at the end of the full expression (unless bound to a `const` reference) |
| Locals | destroyed in reverse order of declaration at the end of the block |
| Virtual call in a constructor | resolves to the class being constructed |
| Virtual destructor | required if a base pointer is ever used to `delete` a derived object |
| `override` / `final` | check an override / forbid further overriding |
| Name hiding | a name in a derived class hides all base functions of that name |
| Friendship | granted by the class; not transitive, not inherited, not mutual |

### 12.3 Special member functions (rules of 0, 3 and 5)

| Rule | Meaning |
|---|---|
| Zero | own nothing directly; let members (`std::string`, `std::vector`, `std::unique_ptr`) manage themselves; declare none of the five |
| Three | if you need a destructor, copy constructor or copy assignment, you need all three |
| Five | add move constructor and move assignment (`noexcept`) to the three |
| Copy-and-swap | `T& operator=(T o) noexcept { swap(*this, o); return *this; }` gives the strong guarantee and handles self-assignment |
| Declared move | suppresses copy (they become deleted); declared copy or destructor suppresses the implicit moves |
| `= default` / `= delete` | request or forbid a compiler-generated function |
| `explicit` | forbids implicit conversions through a constructor or conversion operator |

### 12.4 Formulas and layout

| Item | Formula or fact | Legend |
|---|---|---|
| Object size | $\mathrm{sizeof}(T)\ge\sum \mathrm{sizeof}(m_i)+\text{padding}\,(+8$ for a vptr$)$ | $m_i$ data members |
| Member offset | $o_i=\lceil e_{i-1}/a_i\rceil\,a_i$ | $e_{i-1}$ end of previous member, $a_i$ alignment of member $i$ |
| Total size | round the end offset up to the largest alignment | arrays then stay aligned |
| Empty class | `sizeof` is $1$ (`[[no_unique_address]]` can remove it as a member) | distinct addresses |
| Virtual call | `p->vptr[k](p)` | $k$ slot index, `vptr` hidden pointer |
| Postfix `++` | `T old = *this; ++*this; return old;` | one extra copy |
| `+` from `+=` | `T operator+(T a, const T& b) { return a += b; }` | by-value left operand |
| Liskov | preconditions not strengthened, postconditions not weakened, invariants preserved | substitutability |

### 12.5 Comparisons and traps

| Topic | Remember |
|---|---|
| `class` vs `struct` | only the default access differs |
| Composition vs inheritance | has-a vs substitutable is-a; prefer composition |
| Copy vs move | copy $O(n)$ from lvalues; move $O(1)$ from rvalues; moves are `noexcept` |
| Member vs non-member operator | left operand conversions; `<<` must be non-member |
| Prefix vs postfix | prefix returns reference to the new value; postfix returns a copy of the old |
| Mutable vs immutable | immutable: `const` data, `with_` functions, no setters |
| Traps | non-virtual destructor, slicing, init order, virtual call in constructor, shallow copy, `const` members block assignment, most vexing parse, single-argument constructors without `explicit` |

**Algorithm checklist for any class:** (1) state the invariant; (2) make data private; (3) write constructors that establish the invariant; (4) mark observers `const`; (5) decide the five (prefer zero); (6) give a polymorphic base a virtual destructor; (7) use `override`; (8) overload operators consistently; (9) test construction and destruction order with a tracer.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic builds on topic 1 (overloading, default arguments, scope, conversions, `constexpr`, `noexcept`, lambdas as closure classes). It leads directly to topic 3 (pointers, references, dynamic memory and RAII, which supply the ownership model used by `Buffer` and `unique_ptr`), topic 4 (move semantics in depth, perfect forwarding, structured bindings), topics 6 and 7 (the standard library: containers rely on copy, move, `noexcept` and destructors; iterators overload operators), and the template topics (static polymorphism, CRTP, concepts as compile-time interfaces). Later phases use virtual interfaces for plug-in architectures, the rule of five for lock-free and memory-pool types, immutable event classes for concurrent systems and integer-based value types for financial arithmetic (topic 25).

**Established references.**

- Bjarne Stroustrup, *A Tour of C++* and *The C++ Programming Language* (classes, hierarchies, the object model).
- Stanley Lippman, Josee Lajoie, Barbara Moo, *C++ Primer* (systematic treatment of classes, copy control and OOP).
- Scott Meyers, *Effective C++* (constructors, destructors, inheritance and design items) and *Effective Modern C++* (move semantics, `override`, `noexcept`, `= delete`).
- The C++ Core Guidelines, sections on classes (C), constructors (C.40 to C.52), copy and move (C.60 to C.67), hierarchies (C.120 to C.139) and operators (C.160 to C.170).
- cppreference.com (special member functions, `virtual`, `explicit`, `friend`, three-way comparison) and the ISO C++ working draft for normative wording.

**Optional advanced material *(supplementary)*.** Multiple and virtual inheritance and the diamond problem, the empty base optimisation and `[[no_unique_address]]`, CRTP and deducing `this` (C++23), the pimpl idiom for binary compatibility, the object-slicing-free `std::variant`/`std::visit` alternative to class hierarchies, and coroutines as an alternative to callback-based interfaces.
