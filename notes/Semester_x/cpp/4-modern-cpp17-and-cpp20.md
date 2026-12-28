# Modern C++17 and C++20

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** Modern C++ is the same language with better tools for saying what you mean. Instead of copying data defensively, you *move* it when its owner no longer needs it; instead of passing a pointer and a length, you pass a *view*; instead of returning `-1` or a null pointer for "no result", you return an `optional`; instead of macros and template tricks, you write `if constexpr`, concepts and ranges. Most of these features exist to make code both faster (no needless copies, work done at compile time) and safer (the type says what is allowed), and each one removes a classical source of bugs.

**Scope.** This is topic 4 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the eighteen bullets of "Modern C++17 and C++20". It builds on topic 1 (functions, templates basics, lambdas, `constexpr`), topic 2 (special member functions, operators) and topic 3 (references, ownership, `unique_ptr`). Library depth (containers, algorithms) is deferred to topics 6 to 8, and the build side of modules to topic 5. All programs target C++20 and were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, x86-64 Linux); the module snippets of Section 2.18 are illustrative and are *not* executed, because module support in GCC 13 needs build-system cooperation. A feature newer than C++20 is marked *(supplementary)*.

---

## 1. Introduction and Overview

**What the topic is about.** The value-category model (lvalue, xvalue, prvalue), move semantics, `std::move`, `std::forward` and perfect forwarding, copy elision and return-value optimisation; the vocabulary types `string_view`, `span`, `optional`, `variant`, `any`, `tuple`, `array` and `initializer_list`; the `chrono` and `filesystem` libraries; the language features structured bindings, `if constexpr`, fold expressions, class template argument deduction (CTAD), `constexpr`, `consteval` and `constinit`; concepts, ranges and views; the three-way comparison operator; and an introduction to modules.

**Why it matters.** The features remove the two classical costs of C++: unnecessary copying and unchecked, loosely typed interfaces. A trading system that copies order messages between stages wastes microseconds; one that passes `char*` and `int` pairs invites buffer errors. Modern constructs also make code shorter and make compile-time computation (lookup tables, unit checks) a normal tool.

**Problem addressed.** Before C++11 the language could not tell a temporary from a named object, so resource-owning types had to be copied; there was no standard way to express "maybe a value", "one of these types", a non-owning view, a typed time duration or a constrained template. The features in this topic close each of those gaps.

**Relevance within the roadmap.** Topic 3's `unique_ptr` transfer is implemented by the move semantics here; the STL topics (6 to 8) use `span`, ranges, concepts and `<=>` pervasively; the networking and serialisation topics use `string_view`, `optional`, `variant` and `chrono`; the pricing engine uses `constexpr` tables and fold expressions; the toolchain topic (5) explains how to select the standard and build modules.

**Prerequisites.** Topic 1 (references, templates basics, lambdas, `constexpr`, `noexcept`), topic 2 (copy and move constructors, rule of five, operators) and topic 3 (ownership, RAII, smart pointers).

**Overview of the components.**

```mermaid
flowchart TD
    A["Modern C++17 and C++20"] --> B["Values and moves"]
    A --> C["Vocabulary types"]
    A --> D["Compile-time tools"]
    A --> E["Generic code and comparison"]
    B --> B1["value categories, move, forward<br/>perfect forwarding, copy elision"]
    C --> C1["string_view, span, optional, variant<br/>any, tuple, array, initializer_list<br/>chrono, filesystem, structured bindings"]
    D --> D1["if constexpr, fold expressions, CTAD<br/>constexpr, consteval, constinit"]
    E --> E1["concepts, ranges and views<br/>three-way comparison, modules"]
```

*Figure 1. Topic hierarchy. The eighteen bullets group into four themes: how values are created and transferred, the standard vocabulary types, work done at compile time, and constrained generic code with ordering.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Value categories: lvalues, xvalues and prvalues

**Definition.** Every C++ expression has a **type** and a **value category**. A **glvalue** (generalised lvalue) designates an object or function; a **prvalue** (pure rvalue) computes a value or initialises an object. An **lvalue** is a glvalue that is not an xvalue: it has identity and cannot be moved from implicitly. An **xvalue** (expiring value) is a glvalue designating an object whose resources may be reused, for example `std::move(x)`. An **rvalue** is a prvalue or an xvalue.

**Intuition.** Ask two questions of an expression: *does it have an identity* (can I take its address, come back to it later?) and *may I steal from it?* An lvalue has identity and must not be stolen from. A prvalue has no identity (a temporary result) and can be stolen from. An xvalue has identity but is "about to expire".

**Purpose and significance.** The category decides which overload is chosen (`T&`, `const T&`, `T&&`), whether a copy or move is made, and whether copy elision applies. It is the foundation of move semantics.

**Detailed explanation.** Examples: a variable name `x`, `++x`, `arr[0]`, `*p`, a string literal and a function returning `T&` are **lvalues**; the literal `42`, `x + 1`, `x++` and a call to a function returning `T` by value are **prvalues**; `std::move(x)`, `static_cast<T&&>(x)`, a call to a function returning `T&&`, and a member of a prvalue (`Probe("t").tag`) are **xvalues**. The `decltype((expr))` trick, with *double* parentheses, reports the category: `T&` for an lvalue, `T&&` for an xvalue and `T` for a prvalue (Program 1 uses it). Since C++17, a prvalue is not a temporary object until it is *materialised* (needed as an object, for example bound to a reference); this is what makes guaranteed copy elision possible (Section 2.5). A *named* rvalue reference is an lvalue (topic 3, Section 2.5).

**Types and classifications.**

| Category | Has identity | May be moved from | Examples |
|---|---|---|---|
| lvalue | yes | no (needs a cast) | `x`, `++x`, `arr[0]`, `"abc"` |
| xvalue | yes | yes | `std::move(x)`, `f()` returning `T&&` |
| prvalue | no | yes | `42`, `x + 1`, `x++`, `make()` returning `T` |
| glvalue | yes | (lvalue or xvalue) | |
| rvalue | (xvalue or prvalue) | yes | |

**Formulation.** For an expression $e$ of type $T$, $\mathrm{decltype}((e))$ equals $T\&$ if $e$ is an lvalue, $T\&\&$ if $e$ is an xvalue and $T$ if $e$ is a prvalue. *Legend:* $e$ an expression; $T$ its type. *Meaning:* the category is encoded in the reference kind. *Reasoning:* the language defines `decltype` of a parenthesised expression this way. *Assumptions:* $e$ is not an unparenthesised id-expression (that case yields the declared type). *Use:* printing or testing the category in a template. *Example:* Program 1 prints `lvalue prvalue prvalue xvalue lvalue prvalue lvalue prvalue lvalue` for `x`, `42`, `x + 1`, `std::move(x)`, `++x`, `x++`, `arr[0]`, `make_int()` and the literal `"abc"`.

**Short example.**

```cpp
int x = 1;
int&  a = x;               // x is an lvalue
int&& b = x + 1;           // x + 1 is a prvalue
int&& c = std::move(x);    // std::move(x) is an xvalue
```

**Visual representation.**

```mermaid
flowchart TD
    E["expression"] --> G["glvalue: has identity"]
    E --> R["rvalue: can be moved from"]
    G --> L["lvalue"]
    G --> X["xvalue"]
    R --> X
    R --> P["prvalue"]
```

*Figure 2. The taxonomy: the xvalue is the overlap of "has identity" (glvalue) and "can be moved from" (rvalue); lvalues and prvalues are the pure cases.*

**Practical relevance.** Reading compiler errors about "cannot bind rvalue reference to lvalue", designing overload sets and writing generic wrappers all depend on knowing the category of each expression.

### 2.2 Move semantics

**Definition.** **Move semantics** lets an object's resources (heap memory, file handles) be *transferred* to another object instead of duplicated. A **move constructor** `T(T&&)` and **move assignment** `T& operator=(T&&)` take an rvalue reference, steal the resources, and leave the source in a valid but unspecified state.

**Intuition.** Copying a book is photocopying every page; moving it is handing the book over. After the hand-over the giver is left with an empty shelf slot, not with a book.

**Purpose and significance.** It turns an $O(n)$ copy of a container into an $O(1)$ pointer swap when the source is a temporary or is explicitly given up, which makes returning large objects by value, growing vectors and transferring ownership cheap.

**Detailed explanation.** The compiler selects the move operations when the source is an rvalue. After a move, the source must remain destructible and assignable; its contents are unspecified (for `std::string` in libstdc++ it is empty, Program 1 prints `empty`, but code must not rely on that). Declare move operations `noexcept`: `std::vector` uses `std::move_if_noexcept` when it reallocates, and copies instead if the move might throw (to keep its strong exception guarantee). Program 1 grows a vector of three items: with a `noexcept` move constructor it performs `moves=6 copies=0`, without it `moves=3 copies=3`. For a class that owns nothing directly (rule of zero) the implicit moves are enough. Moving a `const` object cannot steal (the source is read-only) and silently copies. Trivial members (`int`, pointers) are copied by a "move".

**Types and classifications.**

| Operation | Signature | Source afterwards | Typical cost |
|---|---|---|---|
| Copy constructor | `T(const T&)` | unchanged | $O(n)$ |
| Move constructor | `T(T&&) noexcept` | valid, unspecified | $O(1)$ |
| Copy assignment | `T& operator=(const T&)` | unchanged | $O(n)$ |
| Move assignment | `T& operator=(T&&) noexcept` | valid, unspecified | $O(1)$ |
| Move of trivial type | implicit | unchanged | copy of the bytes |

**Formulation.** If a vector of size $n$ must reallocate, the number of element transfers is $n$; with a `noexcept` move each costs $O(1)$ for a resource-owning type, so reallocation costs $O(n)$ total; without it each transfer is a copy costing $O(m)$ for elements of size $m$, giving $O(nm)$. *Legend:* $n$ element count, $m$ cost to copy one element. *Meaning:* `noexcept` moves change the complexity class of reallocation. *Reasoning:* `move_if_noexcept` picks the copy if the move may throw. *Assumptions:* elements own heap data. *Use:* marking every move operation `noexcept`. *Example:* Program 1, `Item<true>` and `Item<false>`.

**Short example.**

```cpp
struct Buf {
    std::vector<int> d;
    Buf(Buf&& o) noexcept : d(std::move(o.d)) {}   // steal
};
Buf a = make();        // prvalue: no move needed (elision)
Buf b = std::move(a);  // a is left valid but empty
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Copy["Copy: two buffers"]
        A1["a: ptr"] --> D1["data"]
        B1["b: ptr"] --> D2["data copy"]
    end
    subgraph Move["Move: pointer handed over"]
        A2["a: null"]
        B2["b: ptr"] --> D3["data"]
    end
```

*Figure 3. A copy allocates and duplicates the data; a move hands the pointer to the new owner and leaves the source empty.*

**Practical relevance.** Passing messages through queues, returning containers from functions and storing objects in vectors all rely on cheap moves.

### 2.3 `std::move` and `std::forward`

**Definition.** `std::move(x)` is a function that *casts* its argument to an rvalue reference (`static_cast<T&&>(x)`); it moves nothing by itself. `std::forward<T>(x)` is a conditional cast: it yields an rvalue reference if `T` is a non-reference type and an lvalue reference if `T` is an lvalue reference. It restores the value category that an argument had when it entered a template.

**Intuition.** `std::move` is a stamp "you may take this". `std::forward` is a courier who delivers a parcel in the condition it arrived: a borrowed item goes on as borrowed, a disposable one as disposable.

**Purpose and significance.** `move` makes a named object eligible for moving. `forward` makes wrappers *transparent*: a function that passes its arguments to another does not change whether they are copied or moved.

**Detailed explanation.** A named parameter, even of type `T&&`, is an lvalue, so passing it on without a cast always selects the lvalue overload (Program 1, `nofwd` prints `lvalue` for a temporary). Use `std::move` when you *know* the object is no longer needed (last use); use `std::forward` only on forwarding references (`T&&` with `T` deduced). Do not `std::move` a `const` object (it picks the copy), nor a returned local (it blocks elision, Section 2.5), nor use an object after moving from it other than to assign or destroy.

**Types and classifications.**

| | `std::move(x)` | `std::forward<T>(x)` |
|---|---|---|
| Result | always `T&&` | `T&&` or `T&` depending on `T` |
| Used on | any object you give up | forwarding-reference parameters |
| Header | `<utility>` | `<utility>` |
| Typical misuse | on a `const` object, on return values | on non-forwarding parameters |

**Formulation.** $\text{move}(x)=\mathrm{static\_cast}\langle X\&\&\rangle(x)$ and $\text{forward}\langle T\rangle(x)=\mathrm{static\_cast}\langle T\&\&\rangle(x)$ where $T$ may itself be $X\&$, so reference collapsing gives $X\&$. *Legend:* $T$ the deduced template parameter, $X$ the underlying type. *Meaning:* both are casts; only the target type differs. *Reasoning:* $X\&\ \&\&\to X\&$ by collapsing (topic 3, Section 2.5). *Assumptions:* the argument is the name of an object. *Use:* writing wrappers. *Example:* Program 1: `fwd(s)` prints `lvalue`, `fwd(cs)` prints `const`, `fwd(std::string("tmp"))` prints `rvalue`, while `nofwd(std::string("tmp"))` prints `lvalue`.

**Short example.**

```cpp
template <class T>
void relay(T&& t) { target(std::forward<T>(t)); }   // transparent
std::string s = "x";
relay(s);                  // target sees an lvalue
relay(std::string("y"));   // target sees an rvalue
```

**Visual representation.**

```mermaid
flowchart LR
    I["argument"] --> D{"template deduction"}
    D -- "lvalue: T = X&" --> F1["forward gives X&"]
    D -- "rvalue: T = X" --> F2["forward gives X&&"]
    F1 --> O["callee sees original category"]
    F2 --> O
```

*Figure 4. `std::forward` uses the deduced `T` to reproduce the original value category in the callee.*

**Practical relevance.** `std::move` appears in constructors that take sinks by value, in `push_back(std::move(x))`, and in ownership transfers; `std::forward` appears in every wrapper, `emplace` function and factory.

### 2.4 Perfect forwarding

**Definition.** **Perfect forwarding** is passing the arguments of a function template to another function so that each argument keeps its type, value category and constness. It combines a **forwarding reference** (`T&&` where `T` is deduced, or `auto&&`) with `std::forward`, usually with a parameter pack (`Args&&... args`).

**Intuition.** A forwarding function is a transparent window: the callee sees exactly what the caller handed over, with no extra copies and no lost "temporary" labels.

**Purpose and significance.** Without it, a factory such as `make_unique` or `emplace_back` would need an overload for every combination of `const`/non-`const` and lvalue/rvalue arguments (about $2^n$ overloads for $n$ arguments) or would always copy.

**Detailed explanation.** For a parameter `T&& t` where `T` is deduced, an lvalue argument of type `X` deduces `T = X&` and, by reference collapsing, the parameter becomes `X&`; an rvalue argument deduces `T = X` and the parameter is `X&&`. Inside the function `t` is an lvalue; `std::forward<T>(t)` casts back. A variadic version: `template <class... A> auto make(A&&... a) { return T(std::forward<A>(a)...); }`. `emplace_back(args...)` uses this to construct the element *in place* with no temporary (Program 1: `emplace_back("e")` costs no move; `push_back(Probe("p"))` costs one). Limitations: braced-init-lists, overloaded function names and bit-fields cannot be deduced as arguments, and a forwarding-reference parameter is too greedy for ordinary overloads (constrain it with a concept or `enable_if`). A `T&&` in a class template member is *not* a forwarding reference (no deduction).

**Types and classifications.**

| Parameter | Deduction | Binds to | Kind |
|---|---|---|---|
| `template <class T> void f(T&&)` | yes | lvalues and rvalues | forwarding reference |
| `void f(auto&&)` | yes | lvalues and rvalues | forwarding reference |
| `template <class T> void f(const T&)` | yes | anything, read-only | const reference |
| `void f(Widget&&)` | no | rvalues only | rvalue reference |
| `class C { void f(T&&); }` | no (`T` fixed) | rvalues only | rvalue reference |

**Formulation.** For an argument of type $X$ and category $c$: $T=X\&$ if $c$ is an lvalue and $T=X$ otherwise; the forwarded expression has type $T\&\&$ after collapsing, so lvalues forward as $X\&$ and rvalues as $X\&\&$. *Legend:* $X$ argument type, $c$ category. *Meaning:* the pair $(T,\text{forward})$ preserves the category. *Reasoning:* the deduction rule for `T&&` is special-cased in the language. *Assumptions:* $T$ is a deduced template parameter of the same function. *Use:* factory functions, `emplace`, thread and task wrappers. *Example:* Program 1 prints `lvalue const rvalue` for the three calls of `fwd`.

**Short example.**

```cpp
template <class T, class... A>
std::unique_ptr<T> make(A&&... a) {
    return std::unique_ptr<T>(new T(std::forward<A>(a)...));
}
auto p = make<std::string>(5, 'x');    // calls string(5, 'x')
```

**Visual representation.**

```mermaid
flowchart LR
    C["caller: make(s, 5, std::string(tmp))"] --> W["wrapper: A&&... a"]
    W -->|"forward each"| T["T(const string& or string&&, int, ...)"]
    T --> O["object constructed in place"]
```

*Figure 5. A forwarding wrapper passes each argument on with its original category; the target constructor is chosen as if called directly by the caller.*

**Practical relevance.** `std::make_unique`, `std::make_shared`, `std::vector::emplace_back`, `std::thread` and `std::function` are built from this pattern; custom factories and logging wrappers use it.

### 2.5 Return-value optimisation and copy elision

**Definition.** **Copy elision** is the omission of a copy or move constructor call by constructing the object directly in its final location. **Guaranteed elision** (C++17): initialising an object from a prvalue of the same type never makes a copy or move. **RVO** (return value optimisation) is the case where a function returns a prvalue. **NRVO** (named return value optimisation) is the *permitted but not guaranteed* elision when a function returns a named local.

**Intuition.** Instead of cooking a meal in your kitchen and carrying it to the customer's table (a copy), the chef cooks it directly on the customer's table.

**Purpose and significance.** It makes returning large or non-movable objects by value free, which is why the idiom "return by value, do not return pointers" is correct.

**Detailed explanation.** In `Probe r1 = make_prvalue();` where the function does `return Probe("r");`, the prvalue initialises `r1` directly: zero copies and zero moves, *even if* the class has no copy or move constructor (Program 1 prints `copies=0 moves=0`). NRVO applies to `Probe p("n"); ... return p;` when all return statements return the *same* local: GCC and Clang do it, so `copies=0 moves=0`, but it is optional. If elision is not possible, a returned local is treated as an rvalue first, so a **move** is used before a copy. Elision is **not** possible for: a function parameter (`Probe pass_through(Probe p) { return p; }` costs one move); a conditional expression of two lvalues (`return b ? x : y;`, which yields an lvalue, costs a *copy*, Program 1 prints `copies=1`); different locals on different paths; a member or global. `return std::move(local);` is a *pessimisation*: the expression is no longer a plain name, so NRVO is disabled and a move is forced (`moves=1`); the compiler warns (`-Wpessimizing-move`). Rule: return locals by plain name, return prvalues directly.

**Types and classifications.**

| Return statement | Elision | Cost (movable type) |
|---|---|---|
| `return T(args);` | guaranteed (C++17) | 0 |
| `T t; ... return t;` (one local) | NRVO, permitted | 0 (typical) or 1 move |
| `return b ? t1 : t2;` | none (lvalue conditional) | 1 copy |
| `return param;` | none | 1 move |
| `return std::move(t);` | disabled | 1 move |
| `T t = T(T(args));` | guaranteed | 0 |

**Formulation.** If $c_e$ is the cost of the elided path and $c_m$ the cost of one move, a function returning by value costs $c_e=0$ extra when the return is elided and $c_m$ otherwise; for a copy-only type the fallback is $c_c$. *Legend:* $c_c$ cost of a copy, $c_m$ cost of a move. *Meaning:* returning by value is never worse than one move for movable types. *Reasoning:* the returned local is treated as an rvalue if elision does not apply. *Assumptions:* the return expression is a plain local variable name. *Use:* choosing return forms. *Example:* the table of Program 1: prvalue 0, named local 0, conditional 1 copy, parameter 1 move, `std::move(local)` 1 move.

**Short example.**

```cpp
Widget make_a() { return Widget(); }        // guaranteed: 0 ops
Widget make_b() { Widget w; return w; }     // NRVO: 0 ops
Widget make_c(Widget w) { return w; }       // 1 move
Widget make_d() { Widget w; return std::move(w); } // 1 move: bad
```

**Visual representation.**

```mermaid
flowchart TD
    R["return expression"] --> P{"prvalue of the same type?"}
    P -- yes --> G["guaranteed elision: no copy, no move"]
    P -- no --> N{"plain name of a local, same on every path?"}
    N -- yes --> V["NRVO: usually no copy, no move"]
    N -- no --> M{"local or parameter by name?"}
    M -- yes --> MV["treated as rvalue: move, else copy"]
    M -- no --> CP["copy (e.g. conditional of lvalues)"]
```

*Figure 6. Decision path for a return statement: prvalues are elided for certain; a single named local is usually elided; other named locals are moved; everything else is copied.*

**Practical relevance.** Factories, builders and functions returning vectors or strings never need an out-parameter; reviewers flag `return std::move(local)`.

### 2.6 `string_view` and `span`

**Definition.** `std::string_view` is a **non-owning view** of a contiguous sequence of `char` (a pointer and a length). `std::span<T>` is the same idea for a contiguous sequence of any `T` (a pointer and a length, or a fixed extent `span<T, N>`). Neither owns or copies the data.

**Intuition.** A view is a window onto text or an array kept by someone else: you can look at, slice and compare through it without photocopying, but you must not outlive the building.

**Purpose and significance.** They replace the `(const char*, size_t)` and `(const T*, size_t)` pairs of C and the `const std::string&` / `const std::vector<T>&` parameters that force a conversion (a `std::string` temporary from a literal; a vector from an array). One function then accepts literals, strings, arrays, vectors and subranges.

**Detailed explanation.** Both are trivially copyable and cost two words (Program 2: `sizeof` is $16$ each). `string_view` offers `size`, `substr`, `find`, `remove_prefix`, `remove_suffix`, comparison and literals (`"x"sv`); `substr` is $O(1)$ and returns a view. A `string_view` is **not** null-terminated, so do not pass `.data()` to a C function expecting a C string. `span` offers `first(n)`, `last(n)`, `subspan(offset, count)`, `operator[]` (no bounds check) and `size`; `span<const T>` is a read-only view. Lifetime hazards: a view of a temporary (`string_view v = std::string("x");`) dangles after the semicolon; storing views in a long-lived structure while the owner is modified or destroyed is a bug (topic 3, Section 2.8). Return by value (`std::string`) when ownership is needed, and take views as *parameters*.

**Types and classifications.**

| Type | Element | Owns data | Extent | Mutable elements |
|---|---|---|---|---|
| `std::string` | `char` | yes | dynamic | yes |
| `std::string_view` | `const char` | no | dynamic | no |
| `std::vector<T>` | `T` | yes | dynamic | yes |
| `std::span<T>` | `T` | no | dynamic (or fixed $N$) | yes if `T` is non-const |
| `std::span<const T>` | `const T` | no | dynamic or fixed | no |

**Formulation.** For a view $v=(p,n)$, `v.substr(a, k)` is the view $(p+a,\min(k,n-a))$ and `subspan(a, k)` is $(p+a,k)$ with $a+k\le n$ required. *Legend:* $p$ the data pointer, $n$ the length. *Meaning:* slicing is pointer arithmetic, no copying. *Reasoning:* both types hold only the pair. *Assumptions:* the owner outlives the view and is not modified in a way that invalidates the range. *Use:* parsing and slicing without allocation. *Example:* Program 2: `count_words("  the quick  brown fox ")` is $4$; after `remove_prefix(sv.find('q'))` the view is `quick  brown fox ` of size $17$; `total(all.subspan(1, 3))` sums $8+15+16=39$.

**Short example.**

```cpp
std::size_t words(std::string_view s);         // accepts all of:
words("literal");                              // no allocation
words(std::string("owned"));
int sum(std::span<const int> s);
sum(arr); sum(vec); sum({vec.data() + 1, 2});
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph Owner["std::string s = hello world"]
        D["h e l l o _ w o r l d"]
    end
    V1["string_view v1<br/>ptr, len 11"] --> D
    V2["string_view v2 = v1.substr(6)<br/>ptr+6, len 5"] --> D
```

*Figure 7. Two views of one string: `v2` is a slice created by adjusting the pointer and the length; no characters are copied.*

**Practical relevance.** Parsing market-data and FIX messages, command-line and configuration parsing, and passing buffers to functions without allocations on the hot path.

### 2.7 `optional`, `variant` and `any`

**Definition.** `std::optional<T>` holds either a `T` or nothing (`std::nullopt`). `std::variant<T1, ..., Tn>` is a type-safe **tagged union**: it holds exactly one value of one of the listed types (and knows which). `std::any` holds a value of *any* copyable type, with the type erased and checked at run time.

**Intuition.** `optional` is a box that may be empty; `variant` is a box with one slot of several shapes, labelled with which shape is inside; `any` is an unlabelled-at-compile-time box that you must open knowing what to expect.

**Purpose and significance.** They make "no result", "one of several alternatives" and "unknown type" explicit in the type system, replacing sentinel values (`-1`, `nullptr`), error-prone `union`s and `void*`.

**Detailed explanation.** `optional`: `has_value()`, `operator*` (undefined if empty), `value()` (throws `bad_optional_access`), `value_or(d)`; it stores the value inline (no allocation). `variant`: `index()`, `holds_alternative<T>`, `get<T>` (throws `bad_variant_access` on mismatch), `get_if<T>` (returns a pointer or null), and `std::visit(visitor, v)`, which calls the visitor's overload matching the active alternative; the **overloaded** idiom builds a visitor from lambdas (`overloaded{[](int){...}, [](double){...}}`), and the compiler checks exhaustiveness. A variant is as large as its largest alternative plus a tag; it is valueless only if an assignment throws. `any`: `any_cast<T>` (throws `bad_any_cast` on mismatch), `has_value()`, `type()`; it may allocate, so prefer `variant` when the set of types is closed.

**Types and classifications.**

| Type | Holds | Empty state | Extraction | Cost |
|---|---|---|---|---|
| `optional<T>` | zero or one `T` | `nullopt` | `*o`, `value()`, `value_or()` | `sizeof(T)` plus flag |
| `variant<A, B, C>` | exactly one of the types | none (valueless only after a throwing assignment) | `get`, `get_if`, `visit` | largest alternative plus index |
| `any` | any copyable type | empty | `any_cast<T>` | possible heap allocation |
| `expected<T,E>` *(supplementary, C++23)* | value or error | | `value()`, `error()` | `variant`-like |

**Formulation.** For a variant with alternatives $T_1,\dots,T_n$, $\mathrm{sizeof}(\mathrm{variant})\ge\max_i\mathrm{sizeof}(T_i)$ plus the discriminator (rounded up by alignment), and `visit` performs a dispatch on the index $k\in\{0,\dots,n-1\}$, selecting the $k$-th overload. *Legend:* $T_i$ alternatives. *Meaning:* storage is shared, selection is by index. *Reasoning:* only one alternative is alive at a time. *Assumptions:* the visitor handles every alternative. *Use:* modelling messages and parse results. *Example:* Program 2: `Value a = 3, b = 2.5, c = std::string("hi")` have indices `0 1 2`; `show` prints `int 3`, `double 2.500000`, `string hi`; `std::get<int>(c)` throws `bad_variant_access`; `any_cast<int>` on a string throws `bad_any_cast`.

**Short example.**

```cpp
std::optional<int> parse_digit(char c);          // may fail
std::variant<int, double, std::string> v = 2.5;
std::visit([](auto&& x) { std::cout << x; }, v);
std::any a = 42;
int n = std::any_cast<int>(a);
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph V["variant of int, double, string"]
        I["index 1"] --- S["storage: holds a double 2.5"]
    end
    V -->|"visit"| A["overload for int"]
    V -->|"visit"| B["overload for double"]
    V -->|"visit"| C["overload for string"]
```

*Figure 8. A variant stores an index and one value; `visit` uses the index to call the matching overload (here the one for `double`).*

**Practical relevance.** Parsers returning `optional`, message types as `variant`, order events as a closed set of alternatives, and plug-in configuration values as `any` at the edge of the system.

### 2.8 `tuple` and `array`

**Definition.** `std::tuple<T1, ..., Tn>` is a fixed-size heterogeneous collection (a generalised `pair`). `std::array<T, N>` is a fixed-size homogeneous sequence stored inline, a zero-overhead wrapper around a C array with a standard container interface.

**Intuition.** A `tuple` is a row of a table whose columns have different types and no names; an `array` is a row of identical boxes whose number is part of its type.

**Purpose and significance.** `tuple` returns several values without defining a struct and underlies structured bindings and `std::apply`; `array` is a bounds-aware, copyable, constexpr-friendly alternative to a raw array with no heap allocation.

**Detailed explanation.** `std::make_tuple`, `std::get<I>(t)` or `std::get<T>(t)` (type must be unique), `std::tie(a, b)` (a tuple of references, used to unpack with assignment), `std::ignore` (skip a field), `std::tuple_cat`, `std::tuple_size_v`. Tuples compare lexicographically with `<=>`. `std::array` has `size()` (a constant), `data()`, `at()`, `fill()`, iterators, and a layout identical to `T[N]` (Program 2: `sizeof(array<int,4>)` is $16$). Unlike a raw array it does not decay to a pointer and can be copied, returned and compared. A tuple of $n$ elements stores them in some order with padding; prefer a named struct for long-lived, meaningful data.

**Types and classifications.**

| Type | Elements | Size known at | Allocation | Typical use |
|---|---|---|---|---|
| `T[N]` | homogeneous | compile time | none | legacy |
| `std::array<T, N>` | homogeneous | compile time | none | fixed buffers, lookup tables |
| `std::vector<T>` | homogeneous | run time | heap | dynamic data |
| `std::pair<A, B>` | two | compile time | none | map entries |
| `std::tuple<...>` | heterogeneous | compile time | none | multiple return values |

**Formulation.** $\mathrm{sizeof}(\mathrm{array}\langle T,N\rangle)=N\cdot\mathrm{sizeof}(T)$ (no overhead on mainstream implementations) and the number of elements of a tuple is `tuple_size_v` at compile time. *Legend:* $N$ element count. *Meaning:* both are stack-sized aggregates. *Reasoning:* they are plain aggregates over their elements. *Assumptions:* `T` is a complete type. *Use:* reasoning about layout and passing by value. *Example:* Program 2: `std::tie(i, dd, std::ignore) = t` unpacks `(1, 2.5, "x")` into `i = 1`, `dd = 2.5`; `array<int,4>` after `fill(9)` has `size()` $4$, `arr[3]` $9$ and `sizeof` $16$; the printed line is `4916`.

**Short example.**

```cpp
auto t = std::make_tuple(1, 2.5, std::string("x"));
auto s = std::get<2>(t);                       // "x"
std::array<int, 4> a{1, 2, 3, 4};
std::tuple<int, double> f();                   // two results
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph T["tuple of int, double, string"]
        t0["0: int 1"] --- t1["1: double 2.5"] --- t2["2: string x"]
    end
    subgraph A["array of int, 4"]
        a0["9"] --- a1["9"] --- a2["9"] --- a3["9"]
    end
```

*Figure 9. A tuple has element types that may differ and are addressed by position; an array has $N$ identical elements stored contiguously.*

**Practical relevance.** Returning several values from helper functions, keys of composite maps (`std::tuple` ordering), lookup tables and small fixed buffers in latency-critical code.

### 2.9 `initializer_list`

**Definition.** `std::initializer_list<T>` is a lightweight, read-only view of a braced list of values `{a, b, c}` of type `T`. A constructor or function taking it is called with a brace-enclosed list.

**Intuition.** It is the "bag of values" you pass when you write `{1, 2, 3}`: a temporary array that lives for the duration of the call, seen through a window of two pointers.

**Purpose and significance.** It lets user-defined types be initialised with lists as naturally as built-in arrays (`std::vector<int> v{1, 2, 3};`) and lets functions accept a short list of values without a container.

**Detailed explanation.** The elements are `const`, are copied (not moved) out of the list, and the backing array lives until the end of the full expression that created the list, so storing the list itself beyond that point dangles. Overload resolution *prefers* an `initializer_list` constructor for brace initialisation if one is viable: `std::vector<int>{3, 4}` builds a vector of two elements $3,4$, whereas `std::vector<int>(3, 4)` builds three elements equal to $4$ (Program 2 prints `23`). Braces also forbid **narrowing** conversions (`int x{3.5};` is an error). `auto x = {1, 2}` deduces `initializer_list<int>`, while `auto x{1}` deduces `int`. The standard algorithms `std::min`, `std::max` accept a list (`std::max({a, b, c})`).

**Types and classifications.**

| Syntax | Meaning | Example result |
|---|---|---|
| `T x{a, b}` | list-initialisation, prefers `initializer_list` | `vector<int>{3, 4}` has 2 elements |
| `T x(a, b)` | direct initialisation, ordinary constructor | `vector<int>(3, 4)` has 3 elements |
| `T x = {a, b}` | copy-list-initialisation (explicit constructors rejected) | |
| `auto x = {a, b}` | deduces `initializer_list` | |
| `auto x{a}` | deduces the element type (C++17) | `int` |

**Formulation.** For a constructor taking `std::initializer_list<E>` and a call with braces around $e_1,\dots,e_n$, all $e_i$ convertible to $E$ without narrowing, the list constructor is selected *before* any other constructor with $n$ parameters. *Legend:* $e_i$ list elements, $E$ element type. *Meaning:* braces are greedy for list constructors. *Reasoning:* a rule of overload resolution for list-initialisation. *Assumptions:* the list constructor is viable. *Use:* avoiding surprises between `{}` and `()`. *Example:* Program 2: `Sum{1, 2, 3, 4}.total` is $10$ because the list constructor iterates the elements.

**Short example.**

```cpp
struct Sum {
    int total = 0;
    Sum(std::initializer_list<int> xs) {
        for (int v : xs) total += v;
    }
};
Sum s{1, 2, 3};                        // total = 6
std::vector<int> a{3, 4}, b(3, 4);     // sizes 2 and 3
```

**Visual representation.**

```mermaid
flowchart LR
    L["{1, 2, 3, 4}"] --> B["temporary const int array"]
    B --> IL["initializer_list: begin, end"]
    IL --> C["constructor loops over elements"]
```

*Figure 10. A braced list creates a hidden temporary array; the `initializer_list` is only a pair of pointers into it, valid until the end of the full expression.*

**Practical relevance.** Initialising containers and configuration objects; the `{}` versus `()` difference is a classic source of bugs in constructors.

### 2.10 `chrono` and `filesystem`

**Definition.** `<chrono>` provides type-safe **durations** (`std::chrono::duration<Rep, Period>`), **time points** (`time_point<Clock, Duration>`) and **clocks** (`system_clock`, `steady_clock`, `high_resolution_clock`); C++20 adds calendar types (`year_month_day`, `weekday`, `sys_days`). `<filesystem>` provides `std::filesystem::path` and operations on files and directories (`exists`, `file_size`, `directory_iterator`, `create_directories`, `remove_all`).

**Intuition.** `chrono` attaches the *unit* to the number: `90min` is not the same type as `90` and cannot be added to seconds by accident. `filesystem::path` is a structured file name that knows about separators, stems and extensions instead of a plain string.

**Purpose and significance.** They eliminate unit bugs (milliseconds versus microseconds) and platform-specific path handling (separators, encodings), and they give portable measurement and file code.

**Detailed explanation.** A duration stores a count in a period given as a compile-time ratio (`std::ratio<1, 1000>` for milliseconds); literals such as `1h`, `30min`, `15s`, `250ms` (from `std::chrono_literals`) build them. Arithmetic between durations uses the *common* period; conversion to a coarser unit needs `duration_cast` (truncates), conversion to a finer unit or to a floating-point representation is implicit and exact. `system_clock` is the wall clock (can jump); `steady_clock` is monotonic and is the right choice for measuring intervals (`steady_clock::is_steady` is true); calendar dates (C++20) are built with `year{2026}/12/27`. For filesystem: `path` supports `/` to append, `filename()`, `stem()`, `extension()`, `parent_path()`, `replace_extension()`; functions have a throwing form and an `error_code` form (`std::error_code ec; fs::remove_all(p, ec);`); directory iteration order is unspecified, so sort when determinism matters (Program 3 sorts).

**Types and classifications.**

| Item | Meaning | Example |
|---|---|---|
| `duration<R, P>` | span of time | `std::chrono::seconds`, `milliseconds` |
| `time_point<C, D>` | instant relative to a clock epoch | `steady_clock::now()` |
| `system_clock` | wall-clock time | timestamps in logs |
| `steady_clock` | monotonic | latency measurement |
| `sys_days`, `year_month_day`, `weekday` | calendar (C++20) | `year{2026}/12/27` |
| `path` | portable file name | `root / "sub" / "c.log"` |
| `directory_iterator`, `recursive_directory_iterator` | listing | unordered |

**Formulation.** For durations $d_1=n_1\cdot p_1$ and $d_2=n_2\cdot p_2$ (periods as ratios of a second), $d_1+d_2$ has period $\gcd(p_1,p_2)$ (the largest common divisor of the periods, as a ratio) and count $n_1\cdot p_1/g+n_2\cdot p_2/g$ with $g=\gcd(p_1,p_2)$. *Legend:* $n_i$ counts, $p_i$ periods in seconds. *Meaning:* the sum is exact in the finest unit involved. *Reasoning:* integer counts of the common unit are added. *Assumptions:* integer representations do not overflow. *Use:* mixing units safely. *Example:* $1\,\text{h}+30\,\text{min}+15\,\text{s}$ has common period $1\,\text{s}$ and count $3600+1800+15=5415$; Program 3 prints `5415 1 5415 1` for the seconds, the truncated hours, the floating-point seconds and `90min == 5400s`.

**Short example.**

```cpp
using namespace std::chrono_literals;
auto t = 1h + 30min;                       // 5400 seconds
auto s = std::chrono::duration_cast<std::chrono::seconds>(t);
namespace fs = std::filesystem;
fs::path p = fs::temp_directory_path() / "data" / "a.txt";
```

**Visual representation.**

```mermaid
flowchart LR
    H["1h = 3600 s"] --> S["common unit: seconds"]
    M["30min = 1800 s"] --> S
    X["15s"] --> S
    S --> R["5415 s"]
    R --> C1["duration_cast to hours: 1 (truncates)"]
    R --> C2["duration of double: 5415.0 (exact)"]
```

*Figure 11. Adding durations of different units converts to the common unit; coarser casts truncate, floating-point targets are exact.*

**Practical relevance.** Latency measurements (`steady_clock`), timestamps and trading calendars, timeouts and retry intervals, and portable log, configuration and data-file handling.

### 2.11 Structured bindings

**Definition.** A **structured binding** `auto [a, b, c] = expr;` declares several names that refer to the elements or members of a decomposable object: an array, a `std::tuple`-like type (including `pair` and `tuple`), or a class with all non-static data members public.

**Intuition.** It is unpacking a parcel into named items instead of reaching in with `.first`, `.second` or `std::get<1>`.

**Purpose and significance.** It makes code that returns or iterates over groups of values readable and removes `std::tie` boilerplate; it is the natural way to iterate a map.

**Detailed explanation.** The compiler creates a hidden object initialised from the expression (a copy for `auto`, a reference for `auto&` or `const auto&`) and the names refer to its parts. Hence `auto [s, b, a] = q;` binds *copies* (changing `b` does not change `q`) while `auto& [s2, b2, a2] = q;` binds *aliases* (Program 3 writes `bid2 = 98.0` and `q.bid` becomes `98`). The number of names must equal the number of elements. Typical uses: `for (const auto& [key, value] : map)`, `auto [it, inserted] = m.emplace(k, v);` (Program 3: inserting an existing key gives `inserted == false`), returning a small struct or tuple. Structured bindings cannot be captured by a lambda in C++17 (allowed in C++20), and cannot be declared `constexpr`; to skip an element you still have to give it a name.

**Types and classifications.**

| Source | Binding form | Names refer to |
|---|---|---|
| `std::pair`, `std::tuple` | `auto [a, b]` | tuple elements (via `get`) |
| array `int[N]` | `auto [x, y]` | elements |
| aggregate struct (public members) | `auto [a, b, c]` | members in declaration order |
| `auto& [..]` | reference binding | the original object's members |
| `const auto& [..]` | read-only reference | members without copying |

**Formulation.** A declaration `auto [n1, ..., nk] = e;` is equivalent to `auto h = e;` followed by names $n_i$ bound to the $i$-th element of `h`, where $k$ equals the number of elements. *Legend:* $e$ initialiser, $h$ hidden object. *Meaning:* the names are aliases into the hidden object. *Reasoning:* a rule of the language; the type of `h` follows `auto` deduction. *Assumptions:* the type is decomposable with exactly $k$ parts. *Use:* unpacking. *Example:* Program 3 prints `ABC 99.5 100 98`: the copy binding kept `99.5` even after the alias binding changed `q.bid` to `98`.

**Short example.**

```cpp
std::map<std::string, int> m{{"a", 1}};
auto [it, inserted] = m.emplace("b", 2);   // pair<iterator, bool>
for (auto& [key, value] : m) value *= 10;  // writes into the map
```

**Visual representation.**

```mermaid
flowchart LR
    Q["Quote q: sym, bid, ask"] --> H["hidden copy h"]
    H --> N1["sym"]
    H --> N2["bid"]
    H --> N3["ask"]
    Q -. "auto& binding" .-> R["names alias q itself"]
```

*Figure 12. By-value binding names the parts of a hidden copy; a reference binding names the parts of the original object (dotted).*

**Practical relevance.** Map iteration, returning `(status, value)` pairs, parsing records and unpacking `emplace` results.

### 2.12 `if constexpr` and fold expressions

**Definition.** `if constexpr (condition)` is a compile-time `if`: the condition is a constant expression and the *discarded* branch is not instantiated. A **fold expression** reduces a parameter pack with a binary operator: `(pack op ...)`, `(... op pack)`, `(pack op ... op init)`, `(init op ... op pack)`.

**Intuition.** `if constexpr` is a compiler decision "include this code only for this type", like a preprocessor `#if` that understands types. A fold is "sum up everything in the pack" without recursion.

**Purpose and significance.** They replace overload sets selected by `enable_if`, tag dispatch and recursive variadic templates with short, readable code.

**Detailed explanation.** In a template, a statement in the discarded branch of `if constexpr` is not compiled for that instantiation, so `describe` can call `std::string(v)` for string-like types without breaking integer instantiations (Program 4). Outside templates the discarded branch is still checked. Folds: with a pack $x_1,\dots,x_n$, the *unary right fold* `(xs op ...)` expands to $x_1\ \text{op}\ (x_2\ \text{op}\ (\dots\ \text{op}\ x_n))$; the *unary left fold* `(... op xs)` to $(((x_1\ \text{op}\ x_2)\ \text{op}\ \dots)\ \text{op}\ x_n)$; binary folds add an initial value, which also gives a result for an *empty* pack (`(xs + ... + 0)` gives $0$ when empty; the unary fold of an empty pack is allowed only for `&&` (true), `||` (false) and `,` (void)). The comma operator fold `((std::cout << xs << ' '), ...)` runs a statement for every element.

**Types and classifications.**

| Fold form | Syntax | Expansion for $x_1,x_2,x_3$ |
|---|---|---|
| Unary right | `(xs op ...)` | $x_1\,\text{op}\,(x_2\,\text{op}\,x_3)$ |
| Unary left | `(... op xs)` | $(x_1\,\text{op}\,x_2)\,\text{op}\,x_3$ |
| Binary right | `(xs op ... op init)` | $x_1\,\text{op}\,(x_2\,\text{op}\,(x_3\,\text{op}\,init))$ |
| Binary left | `(init op ... op xs)` | $((init\,\text{op}\,x_1)\,\text{op}\,x_2)\,\text{op}\,x_3$ |

**Formulation.** For an associative operator, left and right folds give the same value; for a non-associative one (`-`, `/`) they differ: $(1-2)-3=-4$ but $1-(2-3)=2$. *Legend:* op the operator, $x_i$ pack elements. *Meaning:* the parenthesisation decides the value. *Reasoning:* the expansion is textual. *Assumptions:* the operator is defined for the element types. *Use:* choosing the fold direction. *Example:* Program 4: `sum()` is $0$, `sum(1, 2, 3)` is $6$, `sum(1, 2.5)` is $3.5$, `all_positive(1, 2, 3)` is true and `all_positive(1, -2)` false: the printed `0 6 3.5 10`; `print_all(1, "two", 3.5, 'c')` prints `1 two 3.5 c`.

**Short example.**

```cpp
template <class T>
auto half(T v) {
    if constexpr (std::is_integral_v<T>) return v / 2;
    else                                 return v * 0.5;
}
template <class... Ts>
auto total(Ts... xs) { return (xs + ... + 0); }
```

**Visual representation.**

```mermaid
flowchart TD
    T["template instantiation for T"] --> C{"if constexpr: is_integral T"}
    C -- "true" --> A["branch A compiled"]
    C -- "false" --> B["branch B compiled"]
    A -. "discarded branch not instantiated" .-> B
```

*Figure 13. For each type only one branch is instantiated; the other is discarded before it is checked against the type.*

**Practical relevance.** Generic numeric code with integer and floating-point branches, variadic loggers and validators, and compile-time dispatch in serialisation libraries.

### 2.13 Class template argument deduction (CTAD)

**Definition.** **CTAD** (C++17) lets the compiler deduce the template arguments of a class from its constructor arguments: `std::pair p{1, 2.5};` is a `std::pair<int, double>`. A **deduction guide** `Box(const char*) -> Box<std::string>;` customises the deduction.

**Intuition.** Instead of writing the type twice (`std::vector<int> v{1, 2, 3}`), the compiler reads it off the values.

**Purpose and significance.** It shortens declarations and removes the need for `make_pair`/`make_tuple` helper functions.

**Detailed explanation.** The compiler synthesises a "guide" function for each constructor and picks the best by overload resolution. It works for standard types (`std::vector v{1, 2, 3}` is `vector<int>`, `std::array a{4, 5, 6, 7}` is `array<int, 4>`) and for user templates with constructors that mention the template parameter. When the deduced type is not what you want (an array of `char` deduced as `const char*` instead of `std::string`), add a guide (Program 4: `Box b2{"text"}` is a `Box<std::string>`). Aggregates can be deduced in C++20 (`Pair{1, 2}` without a constructor). Caveats: `std::vector v{vec1}` copies instead of nesting (copy deduction candidate), and `std::vector v{a, b}` of an `explicit` constructor needs direct initialisation. CTAD does not apply to function templates (there deduction always worked).

**Types and classifications.**

| Situation | Deduced type | Example |
|---|---|---|
| From constructor arguments | element type | `std::pair p{1, 2.5}` is `pair<int, double>` |
| From an initializer list | `E` | `std::vector v{1, 2, 3}` is `vector<int>` |
| From an array of values | `T`, count | `std::array a{4, 5, 6, 7}` is `array<int, 4>` |
| With a user guide | the guide's target | `Box b{"x"}` is `Box<std::string>` |
| Aggregate (C++20) | member types | `Pair p{1, 2}` |

**Formulation.** For each constructor of a class template $C$ with parameter types $P_1,\dots,P_k$, the compiler considers a guide that maps those parameter types to $C\langle T\ldots\rangle$, and picks the best by ordinary overload resolution (user guides are preferred in a tie). *Legend:* $P_i$ constructor parameter types. *Meaning:* constructor parameters act as deduction contexts. *Reasoning:* the rule that makes `C{args}` equivalent to a function call to a hidden factory. *Assumptions:* the template parameters appear in the parameter types. *Use:* predicting the type. *Example:* Program 4 checks with `std::is_same_v` that `p`, `v`, `b1` and `b2` have the expected types (prints `1`) and that `a.size()` is $4$: the line `14`.

**Short example.**

```cpp
template <class T> struct Box { T value; explicit Box(T v); };
Box(const char*) -> Box<std::string>;       // user deduction guide
Box a{3};            // Box<int>
Box b{"text"};       // Box<std::string>
```

**Visual representation.**

```mermaid
flowchart LR
    E["Box b{text}"] --> G1["implicit guide: Box(T) -> Box T"]
    E --> G2["user guide: Box(const char*) -> Box string"]
    G1 --> B["overload resolution"]
    G2 --> B
    B --> R["Box of std::string"]
```

*Figure 14. All guides take part in overload resolution; the user guide is the better match for a string literal and wins.*

**Practical relevance.** Cleaner container, pair, lock and smart-pointer declarations (`std::lock_guard lock(m);`), and wrapper types with natural constructors.

### 2.14 `constexpr`, `consteval` and `constinit`

**Definition.** `constexpr` marks a variable as a compile-time constant or a function that *can* be evaluated at compile time (and also at run time). `consteval` marks an **immediate function**: every call must produce a compile-time constant. `constinit` (C++20) requires a variable with static or thread storage duration to be initialised by a constant expression, but the variable stays mutable.

**Intuition.** `constexpr` is "if you can do it now, do it now"; `consteval` is "you must do it now"; `constinit` is "this starts life at compile time, but may change later".

**Purpose and significance.** Moving computation to compile time removes run-time cost, makes lookup tables free, enables `static_assert` checks on the algorithm itself, and `constinit` avoids the static-initialisation-order fiasco for globals.

**Detailed explanation.** A `constexpr` function may use loops and local variables and, since C++20, `std::vector` and `std::string` whose memory is released within the same evaluation; if called with constant arguments in a constant-expression context (`static_assert`, array bound, `constexpr` variable) it is evaluated at compile time, otherwise at run time. A `consteval` function called with a non-constant argument is a compile error: in Program 4 an attempt to call `consteval square(i)` inside a loop whose `i` is a run-time variable was rejected, so the table builder uses a `constexpr` helper `sq` and `square` is called with literals only. `constexpr` implies `const` for variables and `inline` for functions. `constinit int g = fib(5);` initialises at compile time (no dynamic initialisation order problem) yet `++g_counter` in `main` is legal. Undefined behaviour is not allowed in constant evaluation (the compiler rejects it), making `constexpr` a UB detector.

**Types and classifications.**

| Specifier | Applies to | Evaluated | Mutable afterwards |
|---|---|---|---|
| `const` | variable | run time or compile time | no |
| `constexpr` variable | variable | compile time | no |
| `constexpr` function | function | compile time if forced, else run time | n/a |
| `consteval` function | function | always compile time | n/a |
| `constinit` variable | static/thread variable | initialised at compile time | yes |

**Formulation.** A function $f$ declared `constexpr` is evaluated at compile time for a call $f(a_1,\dots,a_n)$ iff all $a_i$ are constant expressions *and* the call occurs where a constant is required; a `consteval` $f$ requires the first condition at every call. *Legend:* $a_i$ arguments. *Meaning:* compile-time evaluation is a property of the call, not only of the function. *Reasoning:* the standard's definition of a constant-evaluated context. *Assumptions:* the body has no operation forbidden in constant evaluation. *Use:* forcing and checking compile-time evaluation. *Example:* Program 4: `static_assert(fib(10) == 55)` and `make_table()[5] == 26` pass (the table is $i^2+1$); at run time `fib(6)` is $8$, `square(9)` is $81$, `kTable[3]` is $10$, `g_counter` is $6$ after `fib(5)=5` plus the increment, and `kName.size()` is $5$: the line `8 81 10 6 5`.

**Short example.**

```cpp
constexpr long long fib(int n);              // runs at compile time
static_assert(fib(10) == 55);
consteval int square(int x) { return x * x; }
constinit int counter = fib(5);              // static init, mutable
```

**Visual representation.**

```mermaid
flowchart TD
    Q["Call f(args)"] --> K{"f is consteval?"}
    K -- yes --> C1["args must be constant, evaluated by the compiler"]
    K -- no --> X{"f is constexpr and args constant in a constant context?"}
    X -- yes --> C2["evaluated at compile time"]
    X -- no --> R["evaluated at run time"]
```

*Figure 15. Whether a call runs at compile time depends on the function kind and on the call context.*

**Practical relevance.** Precomputed price and tick tables, unit-checked constants, protocol layout checks and `constinit` global configuration with no start-up order dependence.

### 2.15 Concepts

**Definition.** A **concept** is a named, compile-time predicate on template arguments, declared with `concept`. A **requires-expression** `requires (T a) { a + a; }` tests whether expressions are valid and what types they produce. A **constraint** on a template (`template <Addable T>` or `requires Addable<T>`) restricts which arguments are accepted.

**Intuition.** A concept is a job description for a type: "must be addable to itself and give the same type". The compiler checks the candidate's CV before it is hired.

**Purpose and significance.** Constraints turn the 200-line error messages of failed template instantiation into one line ("constraint not satisfied"), document the requirements in the signature and allow overloading on capabilities.

**Detailed explanation.** The standard library provides concepts in `<concepts>` and `<iterator>`/`<ranges>`: `std::integral`, `std::floating_point`, `std::convertible_to`, `std::same_as`, `std::regular`, `std::input_range`, `std::sortable`. A **requires-expression** has four kinds of requirements: simple (`a + b;`), type (`typename T::name_type;`), compound (`{ a + b } -> std::convertible_to<T>;`) and nested (`requires sizeof(T) > 2;`). Shorthand: `void f(std::integral auto x)` is a constrained abbreviated template (Program 5: `twice(21)` is `42`). Concepts are combined with `&&`, `||`, `!`; for overloading, a more constrained template is preferred over a less constrained one (*subsumption*). Concepts check syntax and types, *not* semantics: `Addable` accepts a type whose `+` subtracts. Program 5 verifies with `static_assert`: `Addable<int>` and `Addable<std::string>` hold, `Addable<std::vector<int>>` does not, a type with `area()` returning a floating-point value and a nested `name_type` satisfies `Shape`, and one without the nested type does not.

**Types and classifications.**

| Form | Example | Notes |
|---|---|---|
| Constrained parameter | `template <Addable T> T add(T, T)` | most common |
| `requires` clause | `requires std::integral<T>` | trailing or leading |
| Abbreviated | `void f(std::integral auto x)` | implicit template |
| Concept definition | `template <class T> concept C = ...;` | named predicate |
| Requires-expression | `requires(T a) { a + a; }` | evaluates to `bool` |
| Standard concepts | `integral`, `floating_point`, `same_as`, `input_range` | `<concepts>`, `<ranges>` |

**Formulation.** A concept is a boolean-valued template: $C\langle T\rangle\in\{\text{true},\text{false}\}$, and a constrained function template is viable iff $C\langle T\rangle$ is true for the deduced $T$; if $C_1\Rightarrow C_2$ (the constraints of $C_1$ include those of $C_2$), $C_1$ is *more constrained* and wins overload resolution. *Legend:* $C$ concept, $T$ template argument. *Meaning:* concepts partially order templates. *Reasoning:* subsumption on the normal form of the constraint. *Assumptions:* atomic constraints are written with the same expressions to be recognised as equal. *Use:* ordering overloads. *Example:* Program 5 prints `5ab 6 42` (`add(2, 3)`, `add(std::string("a"), std::string("b"))`, `total` of a vector, `twice(21)`).

**Short example.**

```cpp
template <class T>
concept Addable = requires(T a, T b) {
    { a + b } -> std::convertible_to<T>;
};
template <Addable T> T add(T a, T b) { return a + b; }
auto twice(std::integral auto x) { return 2 * x; }
```

**Visual representation.**

```mermaid
flowchart TD
    C["call add(a, b) with type T"] --> Q{"T satisfies Addable?"}
    Q -- yes --> OK["template is viable, instantiated"]
    Q -- no --> ERR["error: constraint not satisfied: no a + b"]
```

*Figure 16. A constraint is checked before instantiation; a failing argument is rejected with a short, specific diagnostic.*

**Practical relevance.** Constrained numeric kernels (`std::floating_point`), interfaces such as `Shape`, `Pricer` or `OrderSink` expressed as concepts instead of base classes, and clearer library errors.

### 2.16 Ranges and views

**Definition.** A **range** is anything with `begin()` and `end()` (a container, an array, a view). A **view** is a lightweight, non-owning range that is cheap to copy and **lazily** evaluated. The **range algorithms** (`std::ranges::sort`, `find`, `count_if`, ...) take a range instead of an iterator pair, and views are composed with the pipe operator `|`.

**Intuition.** A view is a recipe, not a dish: `v | filter(odd) | transform(x10) | take(3)` describes how to produce the elements but does no work until someone iterates.

**Purpose and significance.** Pipelines read left to right, avoid temporary containers, and avoid the `begin/end` boilerplate and mismatched iterator bugs.

**Detailed explanation.** Common views (`std::views` or `std::ranges::views`): `filter(pred)`, `transform(f)`, `take(n)`, `drop(n)`, `take_while`, `reverse`, `iota(a, b)` (a generated sequence), `keys`/`values`, `join`, `split`. Views reference the underlying range, so the source must outlive them and must not be modified in a way that invalidates iterators. Evaluation is lazy and *per element*: nothing runs when the pipeline is built (Program 5: `calls=0` after construction) and elements flow through the whole pipeline one at a time during iteration. Program 5 counts predicate calls: iterating the first three odd numbers of $1,\dots,8$ costs `calls=7`, because after yielding the third element (5) the `take` iterator is incremented once more and the filter searches the next odd number (examining 6 and then 7) before the end test (Section 4.7). `std::ranges::to` (materialise a view into a container) is C++23 *(supplementary)*; in C++20 push into a container in a loop. Ranges algorithms use *projections* (`ranges::sort(v, {}, &Person::age)`) and return richer results.

**Types and classifications.**

| Item | Meaning | Examples |
|---|---|---|
| Range | `begin()` and `end()` | `vector`, array, view |
| View | cheap, non-owning, lazy | `filter_view`, `iota_view` |
| Range adaptor | function that builds a view | `views::filter`, `views::take` |
| Range algorithm | algorithm taking a range | `ranges::sort`, `find`, `count_if` |
| Concept refinements | `input`, `forward`, `bidirectional`, `random_access`, `contiguous` range | decide which adaptors work |

**Formulation.** A pipeline $r\,|\,a_1\,|\,\dots\,|\,a_k$ is a view whose element at position $j$ is obtained by pulling $j$ elements through $k$ stages; its construction costs $O(1)$ and the cost of iterating $m$ output elements is the sum of the work each stage does on the input elements it examines, at most $O(n)$ for $n$ source elements. *Legend:* $a_i$ adaptors, $n$ source length. *Meaning:* total work is bounded by the number of source elements consumed, not the length of any intermediate container. *Reasoning:* laziness, no intermediate storage. *Assumptions:* adaptors without caching or reordering. *Use:* estimating cost of a pipeline. *Example:* Program 5: `10 30 50` are the first three odd numbers times ten; `iota(1, 6) | reverse` prints `54321`; after `ranges::sort` the vector $\{5,2,9,1\}$ gives front `1` and back `9`, `ranges::find` of $9$ is at index $3$, and `count_if(v, > 5)` over $1,\dots,8$ is $3$.

**Short example.**

```cpp
auto view = v | std::views::filter(is_odd)
              | std::views::transform(times_ten)
              | std::views::take(3);
for (int x : view) use(x);            // work happens here
std::ranges::sort(w);
```

**Visual representation.**

```mermaid
flowchart LR
    S["source 1 2 3 4 5 6 7 8"] --> F["filter odd"]
    F --> T["transform x10"]
    T --> K["take 3"]
    K --> O["consumer: 10 30 50"]
```

*Figure 17. Elements are pulled one at a time through the stages; the pipeline stops after three outputs without processing the whole source.*

**Practical relevance.** Filtering and transforming market-data streams, preparing data sets, and replacing hand-written loops by readable pipelines.

### 2.17 Three-way comparison (`<=>`)

**Definition.** The **three-way comparison operator** (spaceship) `a <=> b` returns an object of a *comparison category* type comparing to $0$: negative if $a<b$, zero if equal, positive if $a>b$. Defining `operator<=>` (and `operator==`) lets the compiler *rewrite* all of `<`, `<=`, `>`, `>=` (and `!=`) from it.

**Intuition.** Instead of writing six comparison operators that must agree, you write the one question "how do these two compare?", and the compiler derives the rest.

**Purpose and significance.** It removes boilerplate and inconsistency (topic 2, Section 4.8), and the comparison category states how strong the ordering is.

**Detailed explanation.** Three categories: `std::strong_ordering` (equal values are indistinguishable, e.g. integers), `std::weak_ordering` (equivalent but distinguishable, e.g. case-insensitive strings), `std::partial_ordering` (some values are *unordered*, e.g. floating-point with NaN). `auto operator<=>(const T&) const = default;` compares base classes and members **in declaration order**, lexicographically, and also declares a defaulted `==`. A user-written `operator<=>` for custom order requires a separate `operator==` (Program 5: `Name` orders first by length, then alphabetically, and defaults `==`). The compiler also tries *reversed* candidates (`b <=> a` negated) so `3 < v` works with a member operator. Comparing `double`s gives `partial_ordering`: `1.0 <=> NaN` is `unordered`, and `NaN < 1.0` and `NaN == NaN` are both false (Program 5). `std::compare_three_way` and `std::ranges::less` use it in algorithms.

**Types and classifications.**

| Category | Values | Typical types |
|---|---|---|
| `strong_ordering` | less, equal, greater (equal means identical) | `int`, `std::string`, defaulted members |
| `weak_ordering` | less, equivalent, greater | case-insensitive string |
| `partial_ordering` | less, equivalent, greater, unordered | `double`, `float` |

**Formulation.** For $a$, $b$: $a<b\iff(a\,\text{<=>}\,b)<0$, $a\le b\iff(a\,\text{<=>}\,b)\le0$, $a>b\iff(a\,\text{<=>}\,b)>0$, and for a defaulted comparison on members $m_1,\dots,m_k$: $a\,\text{<=>}\,b=(a.m_i\,\text{<=>}\,b.m_i)$ for the first $i$ where it is not equivalent (lexicographic). *Legend:* $m_i$ members in declaration order. *Meaning:* one function defines all relations consistently. *Reasoning:* rewrite rules of the standard. *Assumptions:* a total ordering for `strong_ordering`. *Use:* ordered keys, sorting, `std::map` keys. *Example:* Program 5: `Card{10,'H'} < Card{10,'S'}` is true (ranks equal, then suits), `Card{3,'S'} < Card{10,'H'}` is true; the line `111`; and for `Name`, `bob` $<$ `alice` since $3<5$ letters, giving `111 1`.

**Short example.**

```cpp
struct Card {
    int rank; char suit;
    auto operator<=>(const Card&) const = default;   // also ==
};
Card{10, 'H'} < Card{10, 'S'};     // true: compares rank, then suit
```

**Visual representation.**

```mermaid
flowchart TD
    A["a <=> b"] --> R{"result vs 0"}
    R -- "less than 0" --> L["a < b, a <= b, a != b"]
    R -- "equal to 0" --> E["a == b, a <= b, a >= b"]
    R -- "greater than 0" --> G["a > b, a >= b, a != b"]
    R -- "unordered (partial)" --> U["all of < <= > >= == false, != true"]
```

*Figure 18. One three-way result defines every relational operator; the partial-ordering case adds the "unordered" outcome for NaN.*

**Practical relevance.** Keys of ordered containers, sorting of orders by (price, time), version and symbol types, and consistent comparison of tuples and structs.

### 2.18 Modules: introductory concepts

**Definition.** A **module** (C++20) is a unit of code that is compiled once into a binary interface and imported by name, instead of being textually included. `export module name;` declares a module interface unit; `export` marks the names it makes visible; `import name;` makes them available in another file.

**Intuition.** Headers are photocopies of the same pages pasted into every file that includes them; a module is a compiled book on a shelf that files simply *refer to*.

**Purpose and significance.** Faster builds (an interface is parsed once, not once per includer), no macro leakage between files, no need for include guards, and a clear separation of exported interface from private implementation.

**Detailed explanation.** A module consists of an **interface unit** (`export module math;`) that declares the exported entities, optional **implementation units** (`module math;`) holding definitions that are not exported, and **partitions** for large modules. `import <vector>;` (header units) and, in C++23 *(supplementary)*, `import std;` replace includes of standard headers. Macros defined in a module are not exported. Compilation order matters: the interface must be compiled (into a BMI, binary module interface) before its importers, so the build system must scan dependencies (CMake 3.28 and Ninja support this; GCC and Clang need module flags such as `-fmodules-ts`). The snippets below are illustrative and not executed here because GCC 13 needs a module-aware build; in this roadmap modules are introductory, and headers remain the portable default.

**Types and classifications.**

| Item | Syntax | Role |
|---|---|---|
| Module interface unit | `export module m;` | declares the exported interface |
| Exported entity | `export int f();` or `export { ... }` | visible to importers |
| Module implementation unit | `module m;` | definitions, not exported |
| Import | `import m;` | use the module |
| Partition | `export module m:part;` | split a large module |
| Header unit | `import <vector>;` | import a header as a module-like unit |
| Global module fragment | `module; #include <x>` | include legacy headers inside a module |

**Formulation.** If a header of cost $c$ is included by $n$ translation units, the parsing cost is $n\cdot c$; a module costs $c$ once to build the interface plus a small import cost $\epsilon$ per importer, so $c+n\epsilon$. *Legend:* $c$ parse cost, $\epsilon$ import cost, $n$ importers. *Meaning:* module builds scale better with the number of includers. *Reasoning:* the interface is processed once and stored in binary form. *Assumptions:* $\epsilon\ll c$ and an incremental build system. *Use:* motivating the switch for large projects. *Example:* a header parsed in $200$ translation units at $50\,\text{ms}$ costs $10\,\text{s}$; a module costs $50\,\text{ms}+200\cdot2\,\text{ms}=0.45\,\text{s}$ (illustrative numbers).

**Short example.**

```text
// math.cppm  (module interface unit)
export module math;
export int square(int x) { return x * x; }
int helper();            // not exported: module-private

// main.cpp
import math;
int main() { return square(3); }
```

**Visual representation.**

```mermaid
flowchart LR
    H["header.h text"] -->|"#include: copied into each file"| A["a.cpp"]
    H -->|"parsed again"| B["b.cpp"]
    M["module math: compiled interface"] -->|"import: referred to"| C["a.cpp"]
    M -->|"import"| D["b.cpp"]
```

*Figure 19. A header is re-parsed in every includer; a module's interface is compiled once and merely referenced by importers.*

**Practical relevance.** Large code bases adopt modules to cut build times and isolate macros; library authors publish module interfaces next to headers; for this roadmap it is enough to recognise the syntax and the build requirements.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 From copies to moves: the object-model view

A move constructor does the same job as a copy constructor but is allowed to *steal*. For an owning type, a move is typically two pointer copies and two assignments of `nullptr`; for a type that owns nothing it is the same as a copy. The language adds three supports: a way to *name* "this may be stolen" (rvalue references), a way to *select* the right operation (overload resolution on value category), and a way to *avoid the operation altogether* (copy elision). The standard library then uses `noexcept` as a signal: containers that must keep their strong guarantee while reallocating (vector, deque) move only if the move cannot throw.

### 3.2 How a forwarding call is assembled

Template argument deduction produces `T = X&` for an lvalue and `T = X` for an rvalue; the parameter `T&&` collapses to `X&` or stays `X&&`; inside the function the parameter name is an lvalue; `std::forward<T>` casts it to `T&&`, which collapses back to the original reference kind. Two things can go wrong: forgetting `forward` (everything is passed as an lvalue and therefore copied) and using `forward` twice on the same parameter (the second use may see a moved-from object).

### 3.3 Compile-time versus run-time work

`constexpr` and `consteval` functions are ordinary C++ evaluated by a compile-time interpreter that rejects undefined behaviour. `if constexpr` and concepts prune and select template instantiations. Fold expressions and parameter packs are expanded textually. The consequence is that more errors become compile errors and more constants are baked into the binary. The costs are compile time and a restricted subset of the language during constant evaluation.

### 3.4 Views, ownership and lifetime

A view stores a position, not data, so every view-like type (`string_view`, `span`, `ranges` views, `initializer_list`, structured-binding references) shares one rule: **the viewed object must outlive the view**, and it must not be reallocated or destroyed while the view is used. The usual defensive style is to take views as function parameters (they are consumed immediately) and to return owning values or store owners in data structures.

### 3.5 Choosing a vocabulary type

| Need | Choose | Instead of |
|---|---|---|
| a value that may be absent | `std::optional<T>` | a sentinel or a null pointer |
| one of a closed set of types | `std::variant<...>` | a `union` or inheritance |
| a value of an unknown type | `std::any` (rarely) | `void*` |
| several results | struct or `std::tuple` | out-parameters |
| a read-only string argument | `std::string_view` | `const std::string&` and `const char*` |
| an array argument | `std::span<T>` | pointer and length |
| a fixed-size buffer | `std::array<T, N>` | a raw array |
| a time interval | `std::chrono::duration` | an `int` of milliseconds |
| a file name | `std::filesystem::path` | `std::string` |

### 3.6 Assumptions and boundary conditions

| Rule | Assumption | If it fails |
|---|---|---|
| Move is cheap | the type owns heap resources and the move is `noexcept` | vectors copy on growth |
| `std::move(x)` then reuse | only assign or destroy `x` | reading an unspecified value |
| `string_view` valid | owner alive and unmodified | dangling view |
| `optional::operator*` | the optional is not empty | undefined behaviour |
| `variant` access | the active alternative is the one requested | `bad_variant_access` |
| `consteval` call | arguments are constants | compile error |
| `if constexpr` pruning | the condition depends on a template parameter | the discarded branch is still compiled |
| Range views | source outlives the view and is not invalidated | dangling iterators |
| `<=>` defaulted | members are comparable; declaration order is the intended order | wrong ordering |

---

## 4. Mathematical Foundations and Derivations

### 4.1 `decltype` and the value-category rule

**Statement.** For an expression $e$ that is not an unparenthesised id-expression and has type $T$: $\mathrm{decltype}(e)=T\&$ if $e$ is an lvalue, $T\&\&$ if $e$ is an xvalue and $T$ if $e$ is a prvalue.

**Assumptions.** $e$ is not an unparenthesised name (for those `decltype(x)` is the declared type of `x`, which is why the double parentheses are used).

**Derivation.**

1. By definition, `decltype((x))` for a variable `x` of type `T` treats `(x)` as an lvalue expression, so the result is `T&`.
2. For a prvalue such as `x + 1` (type `int`) the result is `int`, because a prvalue designates no object that a reference could name.
3. For an xvalue such as `std::move(x)`, which is a call to a function returning `T&&`, the result is `T&&`, the declared return type.
4. Therefore the three outcomes are distinct and map one to one onto the three categories.

**Interpretation.** The reference kind in the result *is* the category, which is how `cat_of<decltype((e))>()` in Program 1 can print it.

**Worked check.** `int x = 1;` then `decltype((x))` is `int&` (lvalue), `decltype(x + 1)` is `int` (prvalue), `decltype(std::move(x))` is `int&&` (xvalue).

### 4.2 Why `noexcept` moves change the cost of growing a vector

**Statement.** Growing a vector by repeated `push_back` from capacity $1$ with doubling performs $N$ insertions and $2^{\lceil\log_2N\rceil}-1$ element relocations; with a `noexcept` move the relocations are moves, otherwise copies.

**Assumptions.** Capacity doubles at each reallocation; elements are relocated with `move_if_noexcept`.

**Derivation.**

1. Reallocation occurs when the size equals the capacity before an insertion. Starting from capacity $1$ the capacities are $1,2,4,\dots,2^m$.
2. When growing from capacity $2^j$ to $2^{j+1}$, all $2^j$ existing elements are relocated.
3. To store $N$ elements the final capacity is $2^m$ with $m=\lceil\log_2N\rceil$, so the number of relocations is $\sum_{j=0}^{m-1}2^j=2^m-1$.
4. Since $2^m<2N$, the relocations are fewer than $2N$: amortised $O(1)$ per insertion.
5. For $N=3$: $m=2$, relocations $=3$ (one at the second push, two at the third), plus $3$ insertions that move the temporaries into place.

**Interpretation.** With `noexcept` moves the total is $3+3=6$ moves; with a throwing move the insertions are still moves but the three relocations are copies: $3$ moves and $3$ copies. Both match Program 1 (`moves=6 copies=0` and `moves=3 copies=3`).

**Worked check.** For $N=5$: $m=3$, relocations $2^3-1=7$, so a `noexcept` type does $5+7=12$ moves.

### 4.3 Forwarding and reference collapsing

**Statement.** `std::forward<T>(x)` returns `T&&` after collapsing; for lvalue arguments ($T=X\&$) it is an lvalue reference, and for rvalue arguments ($T=X$) an rvalue reference.

**Derivation.**

1. Deduction for `template <class T> void f(T&& t)`: if the argument is an lvalue of type $X$, the special rule deduces $T=X\&$; otherwise $T=X$.
2. The parameter type is $T\&\&$: for $T=X\&$ it is $X\&\ \&\&$, and by the collapsing rule (any lvalue reference involved gives an lvalue reference) this is $X\&$.
3. `forward` is declared `T&& forward(remove_reference_t<T>& t)`; its return type for $T=X\&$ is $X\&$, for $T=X$ it is $X\&\&$.
4. Therefore the callee receives an lvalue when the caller passed one, and an rvalue otherwise.

**Interpretation.** Because collapsing is the only mechanism, a single template replaces all const/non-const and lvalue/rvalue overloads.

**Worked check.** Program 1: `fwd(s)` selects `take(std::string&)`; `fwd(std::string("tmp"))` selects `take(std::string&&)`.

### 4.4 Which returns can be elided

**Statement.** A return statement `return e;` can be elided by NRVO only if every return statement of the function returns the *same* named local of the function's return type (and the object is not a parameter or a member).

**Derivation.**

1. Elision means the returned object is constructed directly in the caller's storage; the compiler chooses that location *at the declaration* of the local.
2. If two different locals could be returned on different paths, the compiler would have to place both at the same location, but both exist at once, so it cannot place either in the caller's slot for certain.
3. A parameter is constructed by the *caller* in the parameter location, before the function starts, so it cannot be constructed in the return slot.
4. A conditional `b ? x : y` of two lvalues is itself an lvalue designating one of the two; the result must be *copied* from it.
5. For a prvalue (`return T(args);`) the language guarantees that the initialiser *is* the result object, so elision is a consequence of the language definition, not an optimisation (C++17).

**Interpretation.** The costs 0, 0, 1 copy and 1 move in Program 1 correspond to the four cases: prvalue, single named local, conditional of lvalues and parameter.

**Worked check.** `Probe make_cond(bool b) { Probe x, y; return b ? x : y; }` creates two objects and copies one: `copies=1`.

### 4.5 Fold expansion and associativity

**Statement.** The right fold $(x_1\ \text{op}\ \dots\ \text{op}\ x_n\ \text{op}\ I)$ equals $x_1\ \text{op}\ (x_2\ \text{op}\ (\dots(x_n\ \text{op}\ I)))$, and the left fold $(I\ \text{op}\ \dots\ \text{op}\ x_n)$ equals $(((I\ \text{op}\ x_1)\ \text{op}\ x_2)\dots)\ \text{op}\ x_n$.

**Derivation.**

1. The compiler replaces the pack expansion by the operands separated by the operator and adds parentheses according to the fold form.
2. For `+` on integers, associativity gives the same value for either form, so `(xs + ... + 0)` and `(0 + ... + xs)` agree: $1+(2+(3+0))=((0+1)+2)+3=6$.
3. For a non-associative operator, for example `-` with $x=(10,3,2)$ and $I=0$: the right fold is $10-(3-(2-0))=9$ while the left fold is $((0-10)-3)-2=-15$.
4. An empty pack gives just $I$ (binary folds) or, for a unary fold, `true` for `&&`, `false` for `||` and `void()` for `,`; any other operator is an error.

**Interpretation.** Choose the form whose parenthesisation matches the intended meaning, and supply an initial value to make empty packs legal.

**Worked check.** `sum()` in Program 4 is `(0)`, the value $0$; `sum(1, 2.5)` is $1+(2.5+0)=3.5$ with the common type `double`.

### 4.6 Rewriting of comparisons from `<=>`

**Statement.** For a type with a single `operator<=>` and `operator==`, every relational expression is rewritten in terms of them, and a defaulted `<=>` orders lexicographically.

**Derivation.**

1. The compiler rewrites $a<b$ as $(a\,\text{<=>}\,b)<0$, $a\le b$ as $(a\,\text{<=>}\,b)\le0$ and similarly for `>` and `>=`; the comparison category type is comparable with the literal $0$ by definition.
2. It also considers the reversed candidate $0<(b\,\text{<=>}\,a)$, so mixed-type calls work from either side.
3. `!=` is rewritten as $!(a==b)$, using `operator==`, which is why a user-written `<=>` also needs its own `==` (it would be needlessly slow to derive equality from ordering for types such as strings).
4. For a defaulted `<=>` over members $m_1,\dots,m_k$: compare $m_1$; if not equivalent return it; otherwise compare $m_2$; ...; return `equal` if all are equivalent. This is the definition of lexicographic order, and its category is the weakest of the members' categories.
5. For `double`, $x\,\text{<=>}\,y$ is `unordered` if either is NaN, so all four relational operators and `==` are false and `!=` is true.

**Interpretation.** One definition determines all comparisons, and the category records whether the order is total.

**Worked check.** `Card{10,'H'} <=> Card{10,'S'}`: ranks are equal, so the result is that of `'H' <=> 'S'`, which is less; hence `<` is true (Program 5).

### 4.7 Cost of a lazy pipeline: counting predicate calls

**Statement.** For `v | filter(p) | take(k)` over a forward range, the predicate is evaluated on every source element up to and including the element that follows the $k$-th match (when it exists), because advancing the `take` iterator past the $k$-th element advances the underlying filter iterator to the next match before the end test.

**Derivation.**

1. Iteration starts by evaluating `begin()`: the filter examines elements until the first match: elements $1$ ($p$ true).
2. Each increment advances the filter to the next match: it evaluates $p$ on each skipped element and on the match itself.
3. After the third match (element $5$ of $1,\dots,8$) the consumer increments the iterator; `take` first increments its underlying iterator, which makes the filter examine $6$ (false) and $7$ (true), and only then compares its remaining count with zero and stops.
4. The predicate has therefore been called on $1,2,3,4,5,6,7$: $7$ times.
5. Program 5 confirms `built: calls=0` and `calls=7`.

**Interpretation.** Views are lazy but not free: stages may look one element *beyond* the last one that is consumed, which matters if the predicate has side effects.

**Worked check.** For the odd numbers of $1,\dots,8$ and $k=3$, the calls are on $1..7$; if $k=4$ they would be on $1..8$ (the fourth match is $7$, and advancing past it examines $8$).

### 4.8 Exact duration arithmetic

**Statement.** The common type of two durations has period $\gcd$ of the two periods, and addition is exact for integer representations.

**Derivation.**

1. Write a duration as $n\cdot P$ with $P=\frac{a}{b}$ seconds ($1\text{ h}=\frac{3600}{1}$, $1\text{ ms}=\frac{1}{1000}$).
2. For periods $P_1=\frac{a_1}{b_1}$ and $P_2=\frac{a_2}{b_2}$ the largest period that divides both is $\frac{\gcd(a_1,a_2)}{\operatorname{lcm}(b_1,b_2)}$.
3. Convert each count by multiplying with $P_i/P_g$ (an integer), then add.
4. For $1\text{ h}$, $30\text{ min}$, $15\text{ s}$ the periods are $3600,60,1$ with $\gcd=1$ so the sum has period $1\text{ s}$ and count $3600+30\cdot60+15=5415$.
5. Converting to a *coarser* unit divides by an integer and truncates (`duration_cast<hours>` gives $\lfloor5415/3600\rfloor=1$); converting to a floating-point representation does not lose information.

**Interpretation.** Unit conversions are compile-time ratios, so a mismatch of units cannot occur silently, and there is no run-time cost beyond the multiplication.

**Worked check.** `duration_cast<seconds>(1h + 30min + 15s).count() == 5415` and `90min == 5400s` is true (Program 3).

---


## 5. Executable Models (C++)

All programs are complete, were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, x86-64 Linux, no warnings except where a pragma is shown) and run; the outputs below are the real captured outputs. Library details such as the order of directory iteration and the state of a moved-from `std::string` are implementation specific.

### 5.1 Value categories, moves, forwarding and copy elision

**Pseudocode.**

```text
cat_of<T>: lvalue if T is X&, xvalue if X&&, else prvalue
print the category of nine expressions, then three more
Item<NoEx>: counts copies and moves; move is noexcept(NoEx)
a copy and a move of a Probe; print the counters and a.tag
fwd(t) calls take(forward(t)); nofwd(t) calls take(t)
call each with lvalue, const lvalue, temporary
five functions return a Probe in different ways; print counters
vector reserve(2): emplace_back and push_back of a temporary
grow<true> and grow<false>: push three Items, print counters
```

```cpp
// Program 1: value categories, move, forwarding, copy elision
#include <iostream>
#include <string>
#include <type_traits>
#include <utility>
#include <vector>

#pragma GCC diagnostic ignored "-Wpessimizing-move"
#pragma GCC diagnostic ignored "-Wredundant-move"

template <class T>
constexpr const char* cat_of() {  // T comes from decltype((expr))
    if (std::is_lvalue_reference_v<T>) return "lvalue";
    if (std::is_rvalue_reference_v<T>) return "xvalue";
    return "prvalue";
}
#define CAT(e) cat_of<decltype((e))>()

int make_int() {
    return 7;
}
int&& make_ref(int&& r) {
    return std::move(r);
}

template <bool NoEx>
struct Item {
    static inline int copies = 0, moves = 0;
    std::string tag;
    explicit Item(std::string t = "t") : tag(std::move(t)) {}
    Item(const Item& o) : tag(o.tag) { ++copies; }
    Item(Item&& o) noexcept(NoEx) : tag(std::move(o.tag)) {
        ++moves;
    }
    Item& operator=(const Item&) = default;
    Item& operator=(Item&&) noexcept(NoEx) = default;
    static void reset() { copies = moves = 0; }
};
using Probe = Item<true>;

Probe make_prvalue() {
    return Probe("r");
}
Probe make_named() {
    Probe p("n");
    return p;
}
Probe make_cond(bool b) {
    Probe x("x"), y("y");
    return b ? x : y;
}
Probe pass_through(Probe p) {
    return p;
}
Probe bad_move() {
    Probe p("m");
    return std::move(p);
}
void report(const char* what) {
    std::cout << what << ": copies=" << Probe::copies
              << " moves=" << Probe::moves << '\n';
    Probe::reset();
}

void take(std::string&) {
    std::cout << "lvalue ";
}
void take(const std::string&) {
    std::cout << "const ";
}
void take(std::string&&) {
    std::cout << "rvalue ";
}
template <class T>
void fwd(T&& t) {
    take(std::forward<T>(t));
}
template <class T>
void nofwd(T&& t) {
    take(t);
}

template <bool NoEx>
void grow() {
    std::vector<Item<NoEx>> v;
    for (int i = 0; i < 3; ++i) v.push_back(Item<NoEx>("e"));
    std::cout << "noexcept=" << NoEx
              << " moves=" << Item<NoEx>::moves
              << " copies=" << Item<NoEx>::copies << '\n';
}

int main() {
    int x = 1;
    int arr[2] = {0, 0};
    (void)arr;
    std::cout << CAT(x) << ' ' << CAT(42) << ' ' << CAT(x + 1)
              << ' ' << CAT(std::move(x)) << ' ' << CAT(++x)
              << ' ' << CAT(x++) << ' ' << CAT(arr[0]) << ' '
              << CAT(make_int()) << ' ' << CAT("abc") << '\n';
    std::cout << CAT(make_ref(5)) << ' ' << CAT(Probe("t").tag)
              << ' ' << CAT(Probe("t")) << '\n';

    Probe a("a");
    Probe b = a;             // copy: a is an lvalue
    Probe c = std::move(a);  // move: steals the string
    report("copy and move");
    std::cout << b.tag << c.tag
              << (a.tag.empty() ? " empty" : " kept") << '\n';

    std::string s = "text";
    const std::string cs = "const";
    fwd(s);
    fwd(cs);
    fwd(std::string("tmp"));
    nofwd(std::string("tmp"));
    std::cout << '\n';

    Probe::reset();
    Probe r1 = make_prvalue();
    report("prvalue");
    Probe r2 = make_named();
    report("named local");
    Probe r3 = make_cond(true);
    report("conditional");
    Probe r4 = pass_through(Probe("q"));
    report("parameter");
    Probe r5 = bad_move();
    report("return move");

    std::vector<Probe> v;
    v.reserve(2);
    v.emplace_back("e");
    v.push_back(Probe("p"));
    report("emplace and push_back");
    grow<true>();
    grow<false>();
    return 0;
}
```

*Output:*

```text
lvalue prvalue prvalue xvalue lvalue prvalue lvalue prvalue lvalue
xvalue xvalue prvalue
copy and move: copies=1 moves=1
aa empty
lvalue const rvalue lvalue 
prvalue: copies=0 moves=0
named local: copies=0 moves=0
conditional: copies=1 moves=0
parameter: copies=0 moves=1
return move: copies=0 moves=1
emplace and push_back: copies=0 moves=1
noexcept=1 moves=6 copies=0
noexcept=0 moves=3 copies=3
```

**Reading the output.** The first two lines give the categories of `x`, `42`, `x + 1`, `std::move(x)`, `++x`, `x++`, `arr[0]`, `make_int()`, `"abc"`, then `make_ref(5)` (a function returning `int&&`: xvalue), `Probe("t").tag` (a member of a temporary: xvalue) and `Probe("t")` (prvalue). `Probe b = a` is one copy, `Probe c = std::move(a)` one move, and the moved-from `a.tag` is empty on this library. The forwarding line `lvalue const rvalue lvalue` shows that `fwd` preserves the category of its argument and `nofwd` does not (the temporary becomes an lvalue). The five functions cost: returning a prvalue `0/0` (guaranteed elision), a named local `0/0` (NRVO), the conditional expression one *copy*, the by-value parameter one move, and `return std::move(p)` one move. `emplace_back("e")` constructs in place and `push_back(Probe("p"))` costs one move: `moves=1`. Finally `grow<true>` reports `moves=6 copies=0` and `grow<false>` `moves=3 copies=3`: the reallocations copy when the move constructor may throw.

**Complexity.** Each operation is $O(1)$ plus the cost of moving or copying the string; vector growth is amortised $O(1)$ per insertion. **Edge cases:** the moved-from state is only "valid but unspecified"; `std::move(const T&)` would select the copy; `#pragma GCC diagnostic` silences the warnings that are the lesson of `bad_move`.

### 5.2 `string_view`, `span`, `optional`, `variant`, `any`, `tuple`, `array` and `initializer_list`

**Pseudocode.**

```text
count_words(string_view): count transitions from space to non-space
sv = "  the quick  brown fox "; print count, sizeof, a slice
span over a vector: total, subspan, first, last, sizeof
parse_digit('7') and ('x') as optional<int>
Value = variant<int, double, string>; show() uses visit
    with an overloaded visitor
index(), holds_alternative, get_if; get<int> on a string throws
any: any_cast<int> works, then fails after assigning a string
tuple: make_tuple, tie with ignore, tuple_size; array fill
Sum{1,2,3,4}; vector{3,4} versus vector(3,4)
```

```cpp
// Program 2: string_view, span, optional, variant, any, tuple,
// array, initializer_list
#include <any>
#include <array>
#include <initializer_list>
#include <iostream>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <tuple>
#include <variant>
#include <vector>

std::size_t count_words(std::string_view s) {
    std::size_t n = 0;
    bool in_word = false;
    for (char ch : s) {
        if (ch != ' ' && !in_word) ++n;
        in_word = (ch != ' ');
    }
    return n;
}
std::optional<int> parse_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    return std::nullopt;
}
struct Sum {
    int total = 0;
    Sum(std::initializer_list<int> xs) {
        for (int v : xs) total += v;
    }
};
template <class... Ts>
struct overloaded : Ts... {
    using Ts::operator()...;
};
using Value = std::variant<int, double, std::string>;
std::string show(const Value& v) {
    return std::visit(
        overloaded{
            [](int i) { return "int " + std::to_string(i); },
            [](double d) {
                return "double " + std::to_string(d);
            },
            [](const std::string& s) { return "string " + s; }},
        v);
}
int total(std::span<const int> s) {
    int t = 0;
    for (int v : s) t += v;
    return t;
}

int main() {
    std::string_view sv = "  the quick  brown fox ";
    std::cout << count_words(sv) << ' ' << sizeof(sv) << ' ';
    sv.remove_prefix(sv.find('q'));
    std::cout << sv.substr(0, 5) << '|' << sv.size() << '\n';

    std::vector<int> v{4, 8, 15, 16, 23, 42};
    std::span<int> all(v);
    std::cout << total(all) << ' ' << total(all.subspan(1, 3))
              << ' ' << all.first(2).size() << ' '
              << all.last(1)[0] << ' ' << sizeof(all) << '\n';

    auto d1 = parse_digit('7'), d2 = parse_digit('x');
    std::cout << d1.has_value() << d2.has_value() << ' ' << *d1
              << ' ' << d2.value_or(-1) << '\n';

    Value a = 3, b = 2.5, c = std::string("hi");
    std::cout << show(a) << " | " << show(b) << " | " << show(c)
              << '\n';
    std::cout << a.index() << b.index() << c.index() << ' '
              << std::holds_alternative<double>(b) << ' '
              << (std::get_if<int>(&c) == nullptr) << '\n';
    try {
        std::get<int>(c);
    } catch (const std::bad_variant_access&) {
        std::cout << "bad_variant_access\n";
    }

    std::any box = 42;
    std::cout << std::any_cast<int>(box) << ' ';
    box = std::string("now a string");
    try {
        std::any_cast<int>(box);
    } catch (const std::bad_any_cast&) {
        std::cout << "bad_any_cast " << box.has_value() << '\n';
    }

    auto t = std::make_tuple(1, 2.5, std::string("x"));
    int i;
    double dd;
    std::tie(i, dd, std::ignore) = t;
    std::cout << std::get<2>(t) << i << dd << ' '
              << std::tuple_size_v<decltype(t)> << '\n';
    std::array<int, 4> arr{1, 2, 3, 4};
    arr.fill(9);
    std::cout << arr.size() << arr[3] << sizeof(arr) << ' ';
    std::cout << Sum{1, 2, 3, 4}.total << ' '
              << std::vector<int>{3, 4}.size()
              << std::vector<int>(3, 4).size() << '\n';
    return 0;
}
```

*Output:*

```text
4 16 quick|17
108 39 2 42 16
10 7 -1
int 3 | double 2.500000 | string hi
012 1 1
bad_variant_access
42 bad_any_cast 1
x12.5 3
4916 10 23
```

**Reading the output.** There are `4` words, a `string_view` is `16` bytes, and after `remove_prefix` up to the `q` the first five characters are `quick` and the remaining size is `17`. The span sums to `108` ($4+8+15+16+23+42$); the three-element subspan from index $1$ sums to $39$; `first(2)` has size `2`, `last(1)[0]` is `42`, and a span is `16` bytes. The optionals print `10` (first has a value, second does not), `7` and the default `-1`. The variants print `int 3`, `double 2.500000`, `string hi`; their indices are `0 1 2`, `holds_alternative<double>(b)` is true and `get_if<int>(&c)` is null (`1 1`); `std::get<int>(c)` throws `bad_variant_access`. `any_cast<int>` returns `42`, and after the assignment of a string the cast throws `bad_any_cast` while `has_value()` is still `1`. The tuple unpacks to `x`, `1`, `2.5` and has size `3`; the array prints `4`, `9` and `16`; `Sum{1,2,3,4}` totals `10`, and `vector<int>{3,4}` has size `2` whereas `vector<int>(3,4)` has size `3`: `23`.

**Complexity.** All accessors are $O(1)$; `count_words` is $O(n)$; `visit` is a table dispatch ($O(1)$). **Edge cases:** `*d2` on an empty optional would be undefined, so the program uses `value_or`; the `string_view` is valid because the literal has static storage; `any` may allocate.

### 5.3 `chrono`, `filesystem` and structured bindings

**Pseudocode.**

```text
d = 1h + 30min + 15s; cast to seconds, hours, double;
   check 90min == 5400s
sys_days for 2026-12-27: weekday, +10 days, days since 1 Jan
two steady_clock::now() calls: is_steady and t1 >= t0
create a temp directory with a.txt, b.txt, sub/c.log
list regular files with sizes, sorted by text
path parts: filename, stem, extension, parent, replace_extension
remove_all returns the number removed; exists after
Quote q: copy binding and reference binding; modify through alias
map emplace: structured binding of iterator and bool
iterate a map by reference binding; array and tuple bindings
```

```cpp
// Program 3: chrono, filesystem, structured bindings
#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <string>
#include <system_error>
#include <tuple>
#include <vector>

namespace fs = std::filesystem;
using namespace std::chrono_literals;

struct Quote {
    std::string sym;
    double bid, ask;
};

int main() {
    auto d = 1h + 30min + 15s;
    auto secs =
        std::chrono::duration_cast<std::chrono::seconds>(d);
    auto hrs = std::chrono::duration_cast<std::chrono::hours>(d);
    std::chrono::duration<double> frac = d;  // implicit: no loss
    std::cout << secs.count() << ' ' << hrs.count() << ' '
              << frac.count() << ' ' << (90min == 5400s) << '\n';
    using namespace std::chrono;
    sys_days day = year{2026} / December / 27;
    weekday wd{day};
    year_month_day later{day + days{10}};
    std::cout
        << wd.c_encoding() << ' ' << int(later.year()) << '-'
        << unsigned(later.month()) << '-' << unsigned(later.day())
        << ' '
        << (day - sys_days{year{2026} / January / 1}).count()
        << '\n';
    auto t0 = steady_clock::now();
    auto t1 = steady_clock::now();
    std::cout << steady_clock::is_steady << (t1 >= t0) << '\n';

    fs::path root = fs::temp_directory_path() / "cpp_topic4_fs";
    std::error_code ec;
    fs::remove_all(root, ec);
    fs::create_directories(root / "sub", ec);
    std::ofstream(root / "b.txt") << "123";
    std::ofstream(root / "a.txt") << "12345";
    std::ofstream(root / "sub" / "c.log") << "x";
    std::vector<std::string> names;
    for (const auto& e : fs::recursive_directory_iterator(root)) {
        if (e.is_regular_file())
            names.push_back(e.path().filename().string() + ":" +
                            std::to_string(e.file_size()));
    }
    std::sort(names.begin(), names.end());
    for (const auto& n : names) std::cout << n << ' ';
    std::cout << '\n';
    fs::path p = root / "sub" / "c.log";
    std::cout << p.filename().string() << ' ' << p.stem().string()
              << ' ' << p.extension().string() << ' '
              << p.parent_path().filename().string() << ' '
              << fs::path(p)
                     .replace_extension(".txt")
                     .filename()
                     .string()
              << ' ' << fs::exists(p) << fs::exists(root / "nope")
              << '\n';
    auto removed = fs::remove_all(root, ec);
    std::cout << removed << ' ' << fs::exists(root) << '\n';

    Quote q{"ABC", 99.5, 100.0};
    auto [sym, bid, ask] = q;  // copies the three members
    auto& [sym2, bid2, ask2] = q;
    bid2 = 98.0;  // writes through the reference binding
    std::cout << sym << ' ' << bid << ' ' << ask << ' ' << q.bid
              << '\n';
    std::map<std::string, int> m{{"a", 1}};
    auto [it, inserted] = m.emplace("a", 2);
    auto [it2, inserted2] = m.emplace("b", 3);
    std::cout << inserted << inserted2 << ' ' << it->second << ' '
              << it2->second << '\n';
    for (auto& [k, v] : m) v *= 10;
    for (const auto& [k, v] : m) std::cout << k << v << ' ';
    int arr[2] = {5, 6};
    auto [first, second] = arr;
    auto [x, y, z] = std::make_tuple(1, 'c', 2.5);
    std::cout << first + second << x << y << z << '\n';
    (void)sym2;
    (void)ask2;
    return 0;
}
```

*Output:*

```text
5415 1 5415 1
0 2027-1-6 360
11
a.txt:5 b.txt:3 c.log:1 
c.log c .log sub c.txt 10
5 0
ABC 99.5 100 98
01 1 3
a10 b30 111c2.5
```

**Reading the output.** `5415 1 5415 1`: the duration is $5415\,\text{s}$, truncating to hours gives $1$, the `double` duration holds `5415`, and `90min == 5400s` is true. The date 2026-12-27 is weekday `0` (Sunday in `c_encoding`), ten days later is `2027-1-6` and it is $360$ days after 1 January. `11` shows that the steady clock is steady and the second reading is not earlier than the first. The file listing is sorted by the printed string: `a.txt:5 b.txt:3 c.log:1`. The path parts are `c.log`, `c`, `.log`, `sub`, and `c.txt` after `replace_extension`; the file exists (`1`) and the nonexistent one does not (`0`). `remove_all` removed $5$ entries (directory, subdirectory, three files) and the root no longer exists. The bindings: the copy kept `99.5` while the reference binding changed `q.bid` to `98`: `ABC 99.5 100 98`. Emplacing an existing key gives `inserted = 0` and leaves `1`; a new key gives `1` and `3`: `01 1 3`. The loop multiplies the values by ten (`a10 b30`), and the last bindings print $5+6=11$, `1`, `c`, `2.5`.

**Complexity.** Duration and date arithmetic is $O(1)$; directory iteration is linear in the number of entries and unordered, hence the sort. **Edge cases:** the `error_code` overloads avoid exceptions; the temporary directory is removed at the end; `duration_cast` truncates toward zero.

### 5.4 `if constexpr`, fold expressions, CTAD and compile-time evaluation

**Pseudocode.**

```text
describe(v): if integral -> "integer v+1"; float -> "float 2v";
             else -> "other" + string(v)  (only for strings)
sum(xs...) = (xs + ... + 0)
all_positive(xs...) = ((xs > 0) && ...)
print_all(xs...) = comma fold printing each element
CTAD: pair{1, 2.5}, vector{1,2,3}, array{4,5,6,7}, Box{3},
      Box{"text"}
user guide: Box(const char*) -> Box<string>
constexpr fib(n) by loop; consteval square; constexpr table
static_assert on fib(10) and a table entry; constinit counter
```

```cpp
// Program 4: if constexpr, folds, CTAD,
// constexpr/consteval/constinit
#include <array>
#include <iostream>
#include <string>
#include <string_view>
#include <type_traits>
#include <utility>
#include <vector>

template <class T>
std::string describe(const T& v) {
    if constexpr (std::is_integral_v<T>)
        return "integer " + std::to_string(v + 1);
    else if constexpr (std::is_floating_point_v<T>)
        return "float " + std::to_string(v * 2);
    else
        return "other " + std::string(v);  // only compiled for T
}  // = string-like types

template <class... Ts>
auto sum(Ts... xs) {
    return (xs + ... + 0);  // binary right fold, init 0
}
template <class... Ts>
bool all_positive(Ts... xs) {
    return ((xs > 0) && ...);  // unary right fold over &&
}
template <class... Ts>
void print_all(const Ts&... xs) {
    ((std::cout << xs << ' '), ...);  // fold over the comma
    std::cout << '\n';
}
template <class T>
struct Box {
    T value;
    explicit Box(T v) : value(std::move(v)) {}
};
Box(const char*) -> Box<std::string>;  // user deduction guide

constexpr long long fib(int n) {
    long long a = 0, b = 1;
    for (int i = 0; i < n; ++i) {
        long long t = a + b;
        a = b;
        b = t;
    }
    return a;
}
constexpr int sq(int x) {
    return x * x;
}
consteval int square(int x) {
    return x * x;
}
constexpr auto make_table() {
    std::array<int, 6> t{};
    for (int i = 0; i < 6; ++i) t[i] = sq(i) + 1;
    return t;
}
static_assert(fib(10) == 55);
static_assert(make_table()[5] == 26);
constexpr auto kTable = make_table();
constinit int g_counter =
    fib(5);  // constant-initialised, mutable
constexpr std::string_view kName = "quant";

int main() {
    std::cout << describe(41) << " | " << describe(1.5) << " | "
              << describe(std::string("s")) << '\n';
    std::cout << sum() << ' ' << sum(1, 2, 3) << ' '
              << sum(1, 2.5) << ' ' << all_positive(1, 2, 3)
              << all_positive(1, -2) << '\n';
    print_all(1, "two", 3.5, 'c');
    std::pair p{1, 2.5};
    std::vector v{1, 2, 3};
    std::array a{4, 5, 6, 7};
    Box b1{3};
    Box b2{"text"};
    constexpr bool ctad_ok =
        std::is_same_v<decltype(p), std::pair<int, double>> &&
        std::is_same_v<decltype(v), std::vector<int>> &&
        std::is_same_v<decltype(b1), Box<int>> &&
        std::is_same_v<decltype(b2), Box<std::string>>;
    std::cout << ctad_ok << a.size() << '\n';
    int n = 6;
    ++g_counter;  // constinit does not mean const
    std::cout << fib(n) << ' ' << square(9) << ' ' << kTable[3]
              << ' ' << g_counter << ' ' << kName.size() << '\n';
    return 0;
}
```

*Output:*

```text
integer 42 | float 3.000000 | other s
0 6 3.5 10
1 two 3.5 c 
14
8 81 10 6 5
```

**Reading the output.** `describe` prints `integer 42` for $41$, `float 3.000000` for $1.5$ and `other s` for a string; the string branch is never compiled for `int`. `sum()` is `0`, `sum(1, 2, 3)` is `6`, `sum(1, 2.5)` is `3.5` and the two `all_positive` calls give `1` and `0`: `0 6 3.5 10`. The comma fold prints `1 two 3.5 c`. The CTAD checks all hold (`1`) and `a.size()` is `4`: `14`. The last line shows `fib(6) = 8`, `square(9) = 81`, `kTable[3] = 3*3+1 = 10`, `g_counter = fib(5) + 1 = 6` (the `constinit` variable is mutable) and the length of `"quant"`, `5`. The `static_assert`s passed during compilation, which proves the compile-time evaluation.

**Complexity.** Compile-time functions cost nothing at run time; the fold is a single expression of $n-1$ operations. **Edge cases:** calling the `consteval` function with a loop variable is an error, which is why the table uses a `constexpr` helper; an empty `sum()` needs the initial value; the guide is needed because `"text"` would otherwise deduce `Box<const char*>`.

### 5.5 Concepts, ranges and views, three-way comparison

**Pseudocode.**

```text
concept Addable: a + b exists and converts to T
concept Shape: s.area() is floating point and T::name_type exists
add<Addable T>, total over an integral range, twice(integral auto)
static_assert which types satisfy which concepts
v | filter(odd) | transform(x10) | take(3); count predicate calls
iota(1,6) | reverse; ranges::sort, find, count_if
Name: <=> by length then alphabetical; Card: defaulted <=>
double <=> NaN is unordered
```

```cpp
// Program 5: concepts, ranges and views, three-way comparison
#include <algorithm>
#include <compare>
#include <concepts>
#include <iostream>
#include <limits>
#include <ranges>
#include <string>
#include <vector>

template <class T>
concept Addable = requires(T a, T b) {
    { a + b } -> std::convertible_to<T>;
};
template <class T>
concept Shape = requires(const T& s) {
    { s.area() } -> std::floating_point;
    typename T::name_type;
};
template <Addable T>
T add(T a, T b) {
    return a + b;
}
template <class R>
    requires std::ranges::input_range<R> &&
             std::integral<std::ranges::range_value_t<R>>
long long total(R&& r) {
    long long t = 0;
    for (auto x : r) t += x;
    return t;
}
auto twice(std::integral auto x) {
    return 2 * x;
}

struct Sq {
    using name_type = int;
    double side;
    double area() const { return side * side; }
};
struct Bad {
    double area() const { return 1; }
};
static_assert(Addable<int> && Addable<std::string>);
static_assert(!Addable<std::vector<int>>);
static_assert(Shape<Sq> && !Shape<Bad>);

struct Name {
    std::string s;
    std::strong_ordering operator<=>(const Name& o) const {
        if (auto c = s.size() <=> o.s.size(); c != 0) return c;
        return s <=> o.s;  // same length: alphabetical
    }
    bool operator==(const Name&) const = default;
};
struct Card {
    int rank;
    char suit;
    auto operator<=>(const Card&) const = default;
};

int main() {
    std::cout << add(2, 3)
              << add(std::string("a"), std::string("b")) << ' '
              << total(std::vector<int>{1, 2, 3}) << ' '
              << twice(21) << '\n';
    std::vector<int> v{1, 2, 3, 4, 5, 6, 7, 8};
    int calls = 0;
    auto odd = [&](int x) {
        ++calls;
        return x % 2 == 1;
    };
    auto view =
        v | std::views::filter(odd) |
        std::views::transform([](int x) { return x * 10; }) |
        std::views::take(3);
    std::cout << "built: calls=" << calls << '\n';
    for (int x : view) std::cout << x << ' ';
    std::cout << "calls=" << calls << '\n';
    for (int x : std::views::iota(1, 6) | std::views::reverse)
        std::cout << x;
    std::cout << ' ';
    std::vector<int> w{5, 2, 9, 1};
    std::ranges::sort(w);
    auto it = std::ranges::find(w, 9);
    std::cout << w[0] << w[3] << ' ' << (it - w.begin()) << ' '
              << std::ranges::count_if(
                     v, [](int x) { return x > 5; })
              << '\n';

    Name a{"bob"}, b{"alice"}, c{"carl"};
    std::cout << (a < b) << (c < b) << (a == Name{"bob"}) << ' '
              << ((a <=> b) < 0) << '\n';
    Card c1{10, 'H'}, c2{10, 'S'}, c3{3, 'S'};
    std::cout << (c1 < c2) << (c3 < c1) << (c1 != c2) << ' ';
    double nan = std::numeric_limits<double>::quiet_NaN();
    auto po = 1.0 <=> nan;
    std::cout << (po == std::partial_ordering::unordered)
              << (nan < 1.0) << (nan == nan) << '\n';
    return 0;
}
```

*Output:*

```text
5ab 6 42
built: calls=0
10 30 50 calls=7
54321 19 3 3
111 1
111 100
```

**Reading the output.** `add(2, 3)` is `5`, the string version `ab`, `total` of $\{1,2,3\}$ is `6` and `twice(21)` is `42`. The `static_assert`s compiled, so `Addable<std::vector<int>>` is false and `Shape<Bad>` is false. After building the pipeline `calls=0`: nothing has run; the loop prints `10 30 50` and then `calls=7` (Section 4.7). `iota(1, 6) | reverse` prints `54321`. After sorting $\{5,2,9,1\}$ the first element is `1` and the last `9` (`19`), `9` is at index `3`, and three elements of $1..8$ exceed $5$. For `Name`: `bob < alice` (3 letters before 5), `carl < alice` (4 before 5), `bob == bob`, and `(a <=> b) < 0` are all true (`111 1`). For `Card`: `10H < 10S`, `3S < 10H` and `10H != 10S` are true (`111`). `1.0 <=> NaN` is `unordered` (`1`) while `NaN < 1.0` and `NaN == NaN` are false (`00`): `100`.

**Complexity.** Concept checks are compile-time only; a view pipeline does $O(n)$ work for $n$ source elements consumed; `ranges::sort` is $O(n\log n)$. **Edge cases:** the filtered view must not outlive `v`; a custom `<=>` needs its own `==`; NaN breaks total ordering, so `double` compares as `partial_ordering`.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: The cost table of returns

**Problem.** Derive the counters printed by Program 1 for the five functions that return a `Probe`, and say which depend on the compiler.

**Given.** `Probe` has copy and move constructors that count; `make_prvalue`, `make_named`, `make_cond`, `pass_through` and `bad_move` as in Section 5.1.

**Required.** Copies and moves for each call.

**Approach.** Apply the decision path of Figure 6 to each return statement.

**Solution.**

| Function | Return statement | Rule applied | Copies | Moves |
|---|---|---|---|---|
| `make_prvalue` | `return Probe("r");` | prvalue of the same type: guaranteed elision | 0 | 0 |
| `make_named` | `Probe p; return p;` | single named local: NRVO (permitted; done by GCC) | 0 | 0 |
| `make_cond` | `return b ? x : y;` | not a plain name: the conditional is an lvalue, copied | 1 | 0 |
| `pass_through` | `return p;` (parameter) | parameter cannot be elided; treated as rvalue | 0 | 1 |
| `bad_move` | `return std::move(p);` | not a plain name: NRVO disabled, move forced | 0 | 1 |

**Interpretation.** Only the first row is guaranteed by the standard; the second is optional (a compiler flag such as `-fno-elide-constructors` makes it a move). Never write `return std::move(local);`: the plain form is never worse.

### Worked Example 2: Counting the cost of vector growth

**Problem.** For $N=5$ `push_back(Item())` calls, predict the counters for `Item<true>` and `Item<false>`, and verify with the program below.

**Given.** Capacity starts at $0$, becomes $1$ on the first insertion and doubles afterwards; relocation uses `move_if_noexcept`.

**Required.** Moves and copies.

**Approach.** Use Section 4.2: relocations $=2^{\lceil\log_2N\rceil}-1$; each insertion of a temporary is one move.

**Solution.**

1. $\lceil\log_25\rceil=3$, so the final capacity is $8$ and relocations $=2^3-1=7$ (capacity steps $1\to2$: 1 element, $2\to4$: 2 elements, $4\to8$: 4 elements).
2. Insertions: the five temporaries are moved into the vector: 5 moves.
3. `Item<true>`: relocation is by move: moves $=5+7=12$, copies $=0$.
4. `Item<false>`: relocation is by copy: moves $=5$, copies $=7$.

```cpp
#include <iostream>
#include <ranges>
#include <string>
#include <vector>

template <bool NoEx>
struct Item {
    static inline int copies = 0, moves = 0;
    std::string tag{"e"};
    Item() = default;
    Item(const Item& o) : tag(o.tag) { ++copies; }
    Item(Item&& o) noexcept(NoEx) : tag(std::move(o.tag)) {
        ++moves;
    }
};
template <bool NoEx>
void grow(int n) {
    std::vector<Item<NoEx>> v;
    for (int i = 0; i < n; ++i) v.push_back(Item<NoEx>());
    std::cout << "N=" << n << " noexcept=" << NoEx
              << " moves=" << Item<NoEx>::moves
              << " copies=" << Item<NoEx>::copies << '\n';
}
template <class... Ts>
auto right_minus(Ts... xs) {
    return (xs - ... - 0);
}
template <class... Ts>
auto left_minus(Ts... xs) {
    return (0 - ... - xs);
}

int main() {
    grow<true>(5);
    grow<false>(5);
    std::vector<int> d{2, 3, 4, 5, 6, 7, 8, 9};
    int calls = 0;
    auto odd = [&](int x) {
        ++calls;
        return x % 2 == 1;
    };
    int last = 0;
    for (int x :
         d | std::views::filter(odd) | std::views::take(2))
        last = x;
    std::cout << "take 2: last=" << last << " calls=" << calls
              << '\n';
    std::cout << right_minus(10, 3, 2) << ' '
              << left_minus(10, 3, 2) << '\n';
    return 0;
}
```

*Output:*

```text
N=5 noexcept=1 moves=12 copies=0
N=5 noexcept=0 moves=5 copies=7
take 2: last=5 calls=6
9 -15
```

The first two lines confirm the predictions. The remaining lines belong to Worked Example 3.

**Interpretation.** A move constructor without `noexcept` turns an amortised-cheap growth into seven deep copies. Marking move operations `noexcept` (and relying on the rule of zero) is the single most effective performance fix for container-heavy code.

### Worked Example 3: Lazy evaluation and fold direction

**Problem.** (a) For `d = {2,3,4,5,6,7,8,9}` and `d | filter(odd) | take(2)`, how many times is the predicate called? (b) Evaluate the right and left minus folds of $(10,3,2)$ with initial value $0$.

**Given.** Program `w1` above; the rule of Section 4.7 and the fold definitions of Section 4.5.

**Required.** The predicate call count; the two fold values.

**Approach.** (a) Follow the iterator step by step; (b) expand the folds.

**Solution.**

1. (a) `begin()` examines $2$ (false) and $3$ (true): 2 calls, first output $3$. Incrementing examines $4$ (false), $5$ (true): 4 calls, second output $5$. The `take` iterator now increments the underlying one before testing its count: the filter examines $6$ (false) and $7$ (true): 6 calls, then the range ends. The output is $3,5$; the predicate was called on $2,3,4,5,6,7$: `calls=6`.
2. (b) The right fold $(10-(3-(2-0)))=10-(3-2)=10-1=9$. The left fold $(((0-10)-3)-2)=-15$.

**Interpretation.** The program printed `take 2: last=5 calls=6` and `9 -15`. For pure predicates the extra look-ahead is harmless; with side effects (logging, counters) it is a visible surprise. For `-` and `/` the direction of a fold changes the answer.

### Worked Example 4: Slicing text with views and counting words

**Problem.** Trace `count_words("  the quick  brown fox ")` of Program 2 and the slice produced by `remove_prefix(sv.find('q'))` followed by `substr(0, 5)`.

**Given.** The text has 23 characters: two leading spaces, `the`, a space, `quick`, two spaces, `brown`, a space, `fox`, a trailing space.

**Required.** The word count, the slice and its remaining size.

**Approach.** Count each transition from a space (or the start) to a non-space; slicing adjusts a pointer and a length.

**Solution.**

1. State `in_word = false`, $n=0$. Characters in order: two spaces (no change); `t`: non-space and not in a word, so $n=1$, `in_word = true`; `h`, `e` keep it; the space sets `in_word = false`; `q`: $n=2$; ...; the two spaces; `b`: $n=3$; ...; space; `f`: $n=4$; `o`, `x`; the final space ends the word. Result: $4$.
2. `sv.find('q')` returns index $6$ (two spaces, `the`, one space). `remove_prefix(6)` advances the pointer by $6$ and reduces the length from $23$ to $17$. The view is `quick  brown fox ` (17 characters: `quick` 5 + 2 + `brown` 5 + 1 + `fox` 3 + 1).
3. `substr(0, 5)` is the first five characters of this view: `quick`.

**Interpretation.** The program printed `4 16 quick|17`; no character was copied or allocated: every step changed only the pair (pointer, length). The view is valid because the literal has static storage.

### Worked Example 5: A deduction-and-category audit of a wrapper

**Problem.** For `template <class T> void relay(T&& t) { take(std::forward<T>(t)); }` and the calls `relay(s)`, `relay(cs)`, `relay(std::string("x"))`, `relay(std::move(s))` with `std::string s; const std::string cs;` give the deduced `T`, the parameter type and the overload chosen from `take(std::string&)`, `take(const std::string&)`, `take(std::string&&)`.

**Given.** The deduction rule of Section 4.3.

**Required.** A table of deduction results.

**Approach.** Deduce $T$ from the argument's category and type; collapse; apply `forward`.

**Solution.**

| Call | Argument | $T$ | Parameter `T&&` | `forward<T>(t)` | Overload |
|---|---|---|---|---|---|
| `relay(s)` | lvalue `string` | `string&` | `string&` | `string&` | `take(string&)` |
| `relay(cs)` | lvalue `const string` | `const string&` | `const string&` | `const string&` | `take(const string&)` |
| `relay(string("x"))` | prvalue | `string` | `string&&` | `string&&` | `take(string&&)` |
| `relay(std::move(s))` | xvalue | `string` | `string&&` | `string&&` | `take(string&&)` |

If `std::forward<T>(t)` were replaced by `t`, all four rows would call an lvalue overload, because the name `t` is an lvalue: the last two would copy instead of move.

**Interpretation.** Program 1's `fwd` and `nofwd` demonstrate the first three rows (`lvalue`, `const`, `rvalue`, and, without `forward`, `lvalue`).

---

## 7. Comparative Analysis

### 7.1 Copy, move, elision and the return forms

| | Copy | Move | Elision |
|---|---|---|---|
| Selected when | source is an lvalue | source is an rvalue | prvalue initialiser, or NRVO |
| Source afterwards | unchanged | valid, unspecified | no source exists |
| Cost for an owner of $n$ elements | $O(n)$ | $O(1)$ | none |
| Guaranteed | yes (it happens) | yes (it happens) | for prvalues since C++17; NRVO optional |
| Needs a callable constructor | copy constructor | move constructor | no constructor needed for prvalues |

| Return form | Result | Advice |
|---|---|---|
| `return T(args);` | elided (guaranteed) | preferred for factories |
| `return local;` | elided or moved | preferred for named results |
| `return std::move(local);` | moved, elision blocked | avoid |
| `return b ? x : y;` | copied | use `if` with a plain `return` |
| `return param;` | moved | acceptable; consider taking by `const&` or returning a new object |

### 7.2 `std::move`, `std::forward` and the reference kinds

| | `std::move` | `std::forward` | `T&&` in a template | `T&&` in a class member |
|---|---|---|---|---|
| Kind | unconditional cast | conditional cast | forwarding reference | rvalue reference |
| Needs deduction | no | yes (`T` explicit) | yes | no |
| Binds | produces an rvalue | reproduces the original category | lvalues and rvalues | rvalues only |
| Typical use | give up an object | wrapper and factory | generic sink | move constructor parameter |

Commonly confused: a named `T&&` is an lvalue; `std::move` does not move; `std::forward` is meaningful only on the deduced `T&&` of the same function.

### 7.3 Vocabulary types

| | `string_view` | `span<T>` | `optional<T>` | `variant<...>` | `any` | `tuple` | `array<T,N>` |
|---|---|---|---|---|---|---|---|
| Owns data | no | no | yes | yes | yes | yes | yes |
| Size | 2 words | 2 words | `sizeof(T)` + flag | largest + index | small buffer or heap | sum of elements | $N\cdot\mathrm{sizeof}(T)$ |
| Heap use | none | none | none | none | possible | none | none |
| Typed at | compile time | compile time | compile time | compile time (closed set) | run time | compile time | compile time |
| Failure | dangling | dangling | `*` on empty is UB | `bad_variant_access` | `bad_any_cast` | none | `at()` throws |
| Replaces | `const char*`, `const string&` | pointer and length | sentinel, null pointer | `union`, class hierarchy | `void*` | out-parameters | C array |

### 7.4 Compile-time tools and their uses

| | `const` | `constexpr` | `consteval` | `constinit` | `if constexpr` | concepts |
|---|---|---|---|---|---|---|
| Acts on | variable | variable, function | function | static variable | statement in a template | template parameter |
| Time | either | compile time if possible | always compile time | initialisation only | instantiation | overload resolution |
| Mutable | no | no | n/a | yes | n/a | n/a |
| Main benefit | read-only | free tables, checks | forced evaluation | no init-order fiasco | prune branches by type | readable constraints, better errors |

### 7.5 Older versus newer idioms

| Task | Older idiom | Modern idiom | Benefit |
|---|---|---|---|
| Absent value | `-1`, `nullptr`, out-parameter | `std::optional<T>` | explicit in the type |
| One of several types | `union` plus tag | `std::variant` and `std::visit` | type safe, exhaustive |
| Read-only string argument | `const std::string&` or `const char*` | `std::string_view` | no allocation for literals |
| Array parameter | `(T*, size_t)` | `std::span<T>` | carries the size |
| Comparison operators | six hand-written functions | one `operator<=>` | consistent |
| Constrain a template | `enable_if` | concepts | readable, better errors |
| Loop and transform | handwritten loops, temporary containers | range pipelines | declarative, lazy |
| Return several values | out-parameters | struct or tuple with structured bindings | clear call sites |
| Unit-bearing numbers | `int ms` | `std::chrono::milliseconds` | unit safety |

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: zero-copy parsing of a market-data feed

A feed handler receives each message in a large pre-allocated buffer. The parser exposes fields as `std::string_view` slices into the buffer (symbol, exchange) and as integers parsed in place; no per-message string is allocated. Parse failures return `std::optional<Message>` or a `std::variant<Trade, Quote, Heartbeat>` for the message kind, and a `std::visit` with an `overloaded` visitor dispatches to handlers; the compiler enforces that every message type is handled. The views are valid only until the buffer is recycled, so a rule says that any field to be kept is copied into an owning `std::string` or a fixed-size integer *before* the buffer is released.

### 8.2 Case study: move-only order objects and a lock-free hand-off

Orders are large objects (several strings and a vector of fills). They are produced by a parser thread and consumed by a risk thread through a queue. The `Order` class follows the rule of zero (all members are movable) so it is cheaply movable; the queue's `push(Order&&)` takes ownership. The `emplace` function uses perfect forwarding to construct the order in the queue slot, with no temporary. Code review rejects `return std::move(order);` and any copy of an `Order` found by `static_assert(!std::is_copy_constructible_v<Order>)`, which turns an accidental copy into a compile error.

### 8.3 Case study: compile-time tables and timestamp types in a pricing library

A pricing library needs a table of discount factors for a fixed set of tenors and a set of time constants. The table is generated by a `constexpr` function and validated with `static_assert`, so it is in read-only memory and any change to the formula that breaks monotonicity fails the build. Times are `std::chrono::duration<double>` for year fractions and `std::chrono::milliseconds` for timeouts, so a function that expects seconds cannot be called with milliseconds without a visible cast. Dates use `std::chrono::year_month_day` for business-day arithmetic, and file-based inputs are located with `std::filesystem::path` operations that work on both Linux and Windows build machines.

### 8.4 Case study: a generic statistics module with concepts and ranges

A risk module computes statistics over any numeric range. Its functions are declared `template <std::ranges::input_range R> requires std::floating_point<std::ranges::range_value_t<R>>`, so calling `mean` on a vector of strings produces a one-line constraint error instead of pages of template diagnostics. Inputs are prepared with range pipelines: `trades | views::filter(is_valid) | views::transform(&Trade::pnl)`, evaluated lazily in a single pass. Results that need an order (for example worst-to-best positions) use a `std::strong_ordering`-returning `operator<=>` on a `Position` type, and the type is used directly as a key in an ordered container.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Believing `std::move` moves, or moving a `const` object. `std::move(x)` only casts to an rvalue; the move happens only if a move constructor or assignment is then selected. Moving a `const` object silently selects the copy (a move needs to modify the source), and reading a moved-from object (other than assigning to it or destroying it) gives an unspecified value. After `auto b = std::move(a);` treat `a` as empty. Never `std::move` an object you still need, and never write `return std::move(local);`, which disables elision.

> **Watch Out:** Pessimising returns. `return std::move(p);` blocks NRVO and costs a move; `return b ? x : y;` of two lvalues costs a *copy* (the conditional is an lvalue); returning a function parameter costs a move; a function with two different named locals on different paths cannot use NRVO. Prefer one named local, or return prvalues directly, and do not add moves "to be safe": the compiler already treats a plain returned local as an rvalue.

> **Watch Out:** Forgetting `noexcept` on move operations and mis-using forwarding. A move constructor that is not `noexcept` makes `std::vector` copy its elements on growth (three copies instead of three moves in Program 1). In a wrapper, omitting `std::forward` makes every argument an lvalue (copies); using `std::forward` on a parameter that is not a forwarding reference, or forwarding the same argument twice, uses a moved-from object. A `T&&` data member or parameter of a class template (non-deduced) is an rvalue reference, not a forwarding reference.

> **Watch Out:** Dangling views and misuse of vocabulary types. A `string_view` or `span` over a temporary or a destroyed string, a `string_view` passed to a C function that expects a terminating null byte, `*opt` on an empty `optional` (undefined, unlike `value()`), `std::get<T>` on the wrong alternative of a `variant`, `any_cast` with the wrong type, and an `initializer_list` stored beyond its full expression are all traps. Take views as parameters, return owning values, test before dereferencing and prefer `std::visit` or `get_if`.

> **Watch Out:** Brace-initialisation and structured-binding surprises. `std::vector<int>{3, 4}` has two elements, `std::vector<int>(3, 4)` three; `auto x{1}` is an `int` but `auto x = {1}` is an `initializer_list`; braces reject narrowing conversions. A structured binding with `auto` *copies* the object (changes do not reach the original) while `auto&` aliases it; the number of names must match the number of elements; the bindings refer to parts of a hidden object whose lifetime ends with the binding declaration's scope.

> **Watch Out:** Expecting compile-time evaluation from `constexpr` and mixing it with `consteval`. A `constexpr` function runs at run time unless it is used where a constant is required; a `consteval` function called with a run-time argument (a loop variable) is a compile error; `constinit` does not make a variable constant; `if constexpr` outside a template (or with a condition not depending on a template parameter) still compiles the discarded branch; and a `static_assert` on a `constexpr` call is the reliable way to *prove* evaluation at compile time.

> **Watch Out:** Lazy ranges and comparison-operator details. A view does nothing until it is iterated and holds a reference to its source (a filter over a temporary vector dangles); predicates with side effects run more or fewer times than expected (Program 5: seven calls for three results); modifying the source while iterating invalidates the view; `ranges::to` is C++23. For ordering, a user-written `operator<=>` needs a separate `operator==`; the order of a defaulted `<=>` is the order of the *declarations*, so reordering members changes the ordering; and floating-point members make the comparison a `partial_ordering`, where `NaN` is neither less than, equal to nor greater than anything.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (value categories).** Classify each expression as lvalue, xvalue or prvalue: `x`, `x + 1`, `std::move(x)`, `f()` where `int f();`, `g()` where `int& g();`, `h()` where `int&& h();`, `"text"`, `arr[2]`, `S().m` where `S` has a member `m`, and `&x`. Explain what is decided by the category.

*Solution.* `x`: lvalue (a name). `x + 1`: prvalue (a computed result). `std::move(x)`: xvalue (a call returning `T&&`). `f()`: prvalue (returns by value). `g()`: lvalue (a call returning an lvalue reference). `h()`: xvalue. `"text"`: lvalue (a string literal is an array object with static storage). `arr[2]`: lvalue. `S().m`: xvalue (member of a temporary; its resources may be taken). `&x`: prvalue (the address is a computed value). The category decides which reference kinds can bind (non-const `T&` only to lvalues, `T&&` only to rvalues, `const T&` to all), which overload is selected, whether a copy or a move is used for initialisation, and whether a prvalue is elided.

**Question 2 (moves and `noexcept`).** A class `Packet` has a `std::vector<char>` member, a user-declared destructor `~Packet() { log(); }`, and no other special members. (a) Which special members does the compiler provide? (b) How does a `std::vector<Packet>` behave on reallocation? (c) How do you fix it?

*Solution.* (a) A user-declared destructor suppresses the implicit move constructor and move assignment (they are not declared), so a `Packet` is *copy*-only (the copy operations are still generated, deprecated). (b) On growth the vector relocates elements with `move_if_noexcept`; there is no move, so it copies every `Packet`, which deep-copies each `std::vector<char>`: $O(n)$ work per element. (c) Declare the moves explicitly: `Packet(Packet&&) noexcept = default; Packet& operator=(Packet&&) noexcept = default;` and the copy operations (`= default`) as needed (rule of five), or remove the destructor and let a RAII member do the logging (rule of zero).

**Question 3 (forwarding).** Explain what is printed by this program and why `forward` is required.

```cpp
void take(int&)       { std::puts("lvalue"); }
void take(int&&)      { std::puts("rvalue"); }
template <class T> void a(T&& t) { take(std::forward<T>(t)); }
template <class T> void b(T&& t) { take(t); }
// main: int i = 0;  a(i); a(1); b(i); b(1);
```

*Solution.* Output: `lvalue`, `rvalue`, `lvalue`, `lvalue`. For `a(i)` deduction gives `T = int&`, `forward<int&>` returns `int&` and `take(int&)` is chosen. For `a(1)`, `T = int`, `forward<int>` returns `int&&` and `take(int&&)` is chosen. In `b` the name `t` is an lvalue whatever its declared type, so both calls select `take(int&)`; the rvalue-ness of the argument has been lost. `forward` is the only way to restore it, which is what perfect forwarding means.

**Question 4 (variant and views).** Write a function that takes a `std::variant<int, double, std::string>` and returns its length as text: integers by number of decimal digits, doubles by `to_string` length, strings by size, using `std::visit`. State what happens if a new alternative is added to the variant.

*Solution.* With the `overloaded` helper:

```cpp
std::size_t len(const Value& v) {
    return std::visit(overloaded{
        [](int i) { return std::to_string(i).size(); },
        [](double d) { return std::to_string(d).size(); },
        [](const std::string& s) { return s.size(); }}, v);
}
```

All three lambdas return `std::size_t` (required: `visit` needs one common return type). The visitor must be callable with every alternative: if a fourth alternative is added and no overload accepts it, the code *fails to compile*, so the omission is found at build time instead of at run time. A generic lambda `[](const auto&)` would silently accept the new alternative, hiding the omission.

**Question 5 (compile-time evaluation).** Which lines compile and which are evaluated at compile time? `constexpr int sq(int x) { return x*x; } consteval int cube(int x) { return x*x*x; } int n = 3; const int m = 3;` (a) `constexpr int a = sq(n);` (b) `int b = sq(n);` (c) `constexpr int c = sq(m);` (d) `int d = cube(n);` (e) `int e = cube(m);` (f) `static_assert(cube(2) == 8);`

*Solution.* (a) Error: `n` is a non-constant `int`, so `sq(n)` is not a constant expression. (b) Compiles; evaluated at run time (a `constexpr` function called with a run-time value). (c) Compiles and is evaluated at compile time: `m` is a `const int` initialised by a constant, usable in constant expressions. (d) Error: a `consteval` function requires a constant argument. (e) Compiles; evaluated at compile time. (f) Compiles; the call is a constant expression.

**Question 6 (ranges and three-way comparison).** Write the output of `for (int x : std::views::iota(1, 10) | std::views::filter([](int i){ return i % 3 == 0; }) | std::views::transform([](int i){ return i * i; })) std::cout << x << ' ';` and define a type `Version` with fields `major`, `minor`, `patch` ordered lexicographically; evaluate `Version{1,4,9} < Version{1,10,0}`.

*Solution.* `iota(1, 10)` yields $1,\dots,9$; the filter keeps $3,6,9$; squares are $9,36,81$: the output is `9 36 81`. For the ordering write `struct Version { int major, minor, patch; auto operator<=>(const Version&) const = default; };` The defaulted operator compares `major` first (equal: 1 and 1), then `minor`: $4<10$, so the result is *less* without looking at `patch`: `Version{1,4,9} < Version{1,10,0}` is `true`. The comparison is numeric on each field, so it avoids the string-comparison mistake ("1.4" versus "1.10").

---

## 11. Independent Practice Questions

1. Given `struct Widget` with counting copy and move constructors (the move is `noexcept`), and `Widget f1() { Widget a; Widget b; if (flag) return a; return b; }`, `Widget f2(Widget w) { return w; }`, `Widget f3() { return Widget(); }`, `std::vector<Widget> v; v.reserve(1); v.push_back(f1()); v.push_back(f2(f3()));`, give the number of copy and move constructions caused by each statement, assuming a fresh counter for each and a vector that doubles its capacity. State which counts the standard guarantees and which depend on the compiler.

2. Write a variadic factory `make_logged<T>(Args&&... args)` that constructs a `T` with perfect forwarding and prints which `T` constructor was used. Given `T` with constructors `T(const std::string&)`, `T(std::string&&)` and `T(int)`, state which one is selected for `make_logged<T>(s)`, `make_logged<T>(cs)`, `make_logged<T>(std::string("x"))`, `make_logged<T>(std::move(s))` and `make_logged<T>(7)` (with `std::string s;` and `const std::string cs;`), and what changes if `std::forward` is removed.

3. A function receives lines such as `"42"`, `"3.5"` and `"abc"` as `std::string_view` and must return a `std::variant<int, double, std::string>` holding the most specific type (use `std::from_chars` or equivalent and `std::optional` for the numeric attempts). Write it, then write a visitor that prints the type name and value, and explain why storing the `string_view` itself in the variant would be wrong when the input buffer is reused.

4. Define a concept `Numeric` (an arithmetic type or a type supporting `+`, `/` by `int` and conversion to `double`) and a function template `mean(Ts... xs)` constrained by it and implemented with a fold expression. Compute `mean(1, 2, 6)` and `mean(1.5, 2.5)`, say what type each returns and why, and show the diagnostic you expect for `mean(std::string("a"))`.

5. Let `std::vector<int> v{9, 4, 7, 2, 8, 5, 6, 1, 3};`. Predict the output and the number of predicate calls of `v | std::views::filter([&](int x) { ++n; return x > 4; }) | std::views::transform([](int x) { return x * 2; }) | std::views::take(3)`. Then define `struct Order { int price; long time; std::string id; }` so that orders compare by price descending, then time ascending, using `operator<=>`, and say which comparison category you return and why.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Definition |
|---|---|
| lvalue / xvalue / prvalue | has identity and cannot be stolen / expiring, may be stolen / pure value, no identity |
| Move | transfer resources, leave source valid but unspecified; `noexcept` |
| `std::move` | cast to `T&&`; moves nothing by itself |
| `std::forward<T>` | cast to `T&&` that preserves the original lvalue or rvalue category |
| Forwarding reference | deduced `T&&` or `auto&&`; binds both categories |
| Copy elision | construct in the final location; guaranteed for prvalues (C++17) |
| `string_view`, `span` | non-owning view: pointer and length |
| `optional`, `variant`, `any` | maybe a value; one of a closed set; any copyable type |
| Structured binding | `auto [a, b] = e;` names the parts of a decomposable object |
| Fold expression | reduces a parameter pack with an operator |
| CTAD | deduce class template arguments from constructor arguments |
| `constexpr`, `consteval`, `constinit` | may be compile time; must be compile time; compile-time initialised, mutable |
| Concept | named compile-time predicate on template arguments |
| View | lazy, non-owning range; composed with `|` |
| `<=>` | three-way comparison returning a comparison category |
| Module | compiled interface imported by name |

### 12.2 Rules and formulas

| Item | Rule or formula |
|---|---|
| Category by `decltype` | `decltype((e))` is `T&` (lvalue), `T&&` (xvalue), `T` (prvalue) |
| Reference collapsing | `X& &&` becomes `X&`; `X&& &&` becomes `X&&` |
| Deduction | lvalue argument gives `T = X&`; rvalue gives `T = X` |
| Vector growth | relocations $=2^{\lceil\log_2N\rceil}-1$ (doubling from 1); amortised $O(1)$ |
| Returns | prvalue: elided; single named local: NRVO; parameter: move; conditional of lvalues: copy; `std::move(local)`: move |
| Folds | right: $x_1\,op\,(x_2\,op\,\dots)$; left: $((x_1\,op\,x_2)\,op\,\dots)$; empty pack needs an init (or `&&`, `||`, `,`) |
| Durations | common period $=\gcd$ of periods; `duration_cast` to a coarser unit truncates |
| Defaulted `<=>` | lexicographic over members in declaration order; category is the weakest of the members |
| Compile time | `constexpr` runs at compile time only if forced by context; `consteval` always |
| Views | lazy, work when iterated; may look one element beyond the last output |

### 12.3 Types and their cost

| Type | Size | Owns | Main risk |
|---|---|---|---|
| `string_view`, `span` | 16 bytes | no | dangling |
| `optional<T>` | `sizeof(T)` + flag | yes | `*` on empty |
| `variant<...>` | largest + index | yes | wrong `get` |
| `any` | box or heap | yes | `bad_any_cast`, allocation |
| `tuple`, `pair`, `array` | sum of parts | yes | none significant |
| `duration`, `time_point` | one integer or double | n/a | wrong clock (`system_clock` jumps) |
| `path` | string | yes | platform separators |

### 12.4 Traps and decisions

| Topic | Remember |
|---|---|
| Moves | mark `noexcept`; never move a `const`; reuse only by assigning |
| Returns | plain `return local;`, never `return std::move(local);` |
| Forwarding | `forward` only on forwarding references, once per argument |
| Braces | `vector{3,4}` is two elements; narrowing is an error |
| Bindings | `auto` copies, `auto&` aliases |
| Compile time | `consteval` needs constant arguments; prove with `static_assert` |
| Concepts | check syntax, not meaning; combine with `&&` |
| Ranges | lazy, non-owning; source must outlive; C++20 has no `ranges::to` |
| Ordering | custom `<=>` needs its own `==`; floating point is a partial order |
| Modules | compile the interface first; headers remain the portable default |

**Checklist for modern code:** (1) pass read-only text and arrays as views; (2) return by value; (3) mark moves `noexcept`; (4) use `optional` or `variant` instead of sentinels; (5) put units in the type; (6) constrain templates with concepts; (7) default the comparison operators; (8) compute constants at compile time and prove them with `static_assert`.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic uses topic 1 (templates basics, lambdas, `constexpr`, `noexcept`), topic 2 (special member functions, operators, the rule of five) and topic 3 (ownership, `unique_ptr`, dangling lifetimes). It leads to topic 5 (compiler flags for `-std=c++20`, modules in CMake, sanitizers that catch dangling views), topics 6 to 8 (the STL: containers and allocators that depend on move semantics and `noexcept`, algorithms and ranges, iterators and concepts), Phase 2 (a pricing engine using compile-time tables and `chrono`), Phase 3 (networking code using `string_view`, `span`, `optional` and `variant`; `std::format`) and Phase 4 (financial arithmetic using strong types and `<=>`).

**Established references.**

- Scott Meyers, *Effective Modern C++* (items 23 to 30 on `std::move`, `std::forward`, universal references and perfect forwarding; items on `constexpr`, `noexcept`, `optional`-style design).
- Bjarne Stroustrup, *A Tour of C++* (3rd ed., C++20 coverage of concepts, ranges, modules) and *The C++ Programming Language*.
- Nicolai Josuttis, *C++17 - The Complete Guide* and *C++20 - The Complete Guide* (structured bindings, `optional`, `variant`, `if constexpr`, folds, concepts, ranges, `<=>`, modules).
- Anthony Williams and Jonathan Boccara, *Fluent C++* and conference talks on ranges; the C++ Core Guidelines (F, R, T and ES sections); cppreference.com for `std::variant`, `std::span`, `std::chrono`, `std::filesystem`, the `<ranges>` library and value categories; the ISO C++ working draft for normative rules.

**Optional advanced material *(supplementary)*.** C++23 additions (`std::expected`, `std::print`, `ranges::to`, deducing `this`, `import std;`, `std::mdspan`), `std::pmr` allocators with views, custom range adaptors and views, coroutines with ranges (`std::generator`), compile-time reflection planned for later standards, and the move-only function wrapper `std::move_only_function`.
