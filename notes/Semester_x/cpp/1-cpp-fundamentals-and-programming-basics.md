# C++ Fundamentals and Programming Basics

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** C++ is a language in which you describe a computation to the compiler in enough detail that the machine can run it directly, with no interpreter and no garbage collector between your code and the hardware. Everything in this topic (headers, types, operators, functions, lambdas, `constexpr`) is a way of telling the compiler exactly what to compute, when to compute it (compile time or run time), and how much it may assume. Because the compiler trusts you, small misunderstandings (a conversion, an evaluation order, a lifetime) become silent bugs, so each concept below is paired with the rule that governs it.

**Scope.** This is topic 1 of Phase 1 (Months 1 to 2) of the roadmap in `topics/Semester_x/c++.md`. It covers the sixteen bullets of "C++ Fundamentals and Programming Basics". Object-oriented programming, pointers and ownership, move semantics and the toolchain are separate topics (2 to 5) and appear here only as forward references. All programs target C++20 and were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13) on x86-64 Linux; sizes and limits quoted from the programs are those of that platform and are marked where the standard leaves them open.

## 1. Introduction and Overview

**What the topic is about.** The core of the language that every later topic builds on: how a program is organised into source and header files and turned into an executable; the preprocessor; names and scope; console and string I/O; the type system, literals and conversions; operators and control flow; functions, recursion, function pointers and lambdas; and compile-time evaluation with `constexpr`, plus the `noexcept` guarantee.

**Why it matters.** C++ gives direct control over memory layout and cost, and in exchange makes many mistakes undefined behaviour (UB) instead of an error. Fluency in the fundamentals (what an expression's type is, when a conversion happens, what order things are evaluated in, what a variable's scope and lifetime are) is what separates code that works from code that merely compiles. For the fintech and quantitative focus of this roadmap, integer conversions, floating-point behaviour, compile-time tables and exception guarantees are the first things that bite.

**Problem it addresses.** A language that is both close to the hardware and expressive enough for large systems needs: separate compilation (so large programs build in parts), a static type system (so errors are found before running), zero-cost abstractions (functions, lambdas and templates that compile away) and compile-time computation (so work is done once, by the compiler).

**Relevance within the roadmap.** Topic 2 (classes) builds on functions, scope and conversions; topic 3 (pointers) builds on types and storage; topic 4 (C++17/20) extends lambdas, `constexpr` and the type system; topic 5 (toolchain) explains the compilation steps summarised in Section 3.1.

**Prerequisites.** Basic programming ideas (variables, loops, functions) in any language, and binary numbers.

**Overview of the components.**

```mermaid
flowchart TD
    A["C++ fundamentals"] --> B["Program organisation"]
    A --> C["Data and types"]
    A --> D["Control and expressions"]
    A --> E["Functions and callables"]
    A --> F["Compile-time and guarantees"]
    B --> B1["Standards, headers, sources<br/>preprocessor, namespaces, I/O"]
    C --> C1["Fundamental types, literals<br/>conversions"]
    D --> D1["Operators, precedence<br/>if, switch, loops"]
    E --> E1["Overloads, defaults, recursion<br/>function pointers, lambdas"]
    F --> F1["constexpr, consteval<br/>noexcept"]
```

*Figure 1. Topic hierarchy. The sixteen syllabus bullets group into five themes.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 C++ evolution and language standards

**Definition.** C++ is a statically typed, compiled, multi-paradigm language standardised by ISO/IEC JTC1/SC22/WG21. A **language standard** is a document that defines the syntax, the semantics and the standard library; each revision is named by its year (C++11, C++14, C++17, C++20, C++23).

**Intuition.** The standard is the contract between you and every compiler. Code that follows it should mean the same thing under GCC, Clang and MSVC; code that breaks it may mean anything.

**Purpose and significance.** Knowing the standard in force tells you which features you may use (for example `std::optional` needs C++17, concepts need C++20) and which behaviours are guaranteed.

**Detailed explanation.** C++ began as "C with Classes" by Bjarne Stroustrup in 1979, was first standardised in 1998 and, after the major C++11 revision, has been revised every three years on a train model. The standard distinguishes three kinds of behaviour that a programmer must be able to tell apart: **defined**, **implementation-defined or unspecified** (the compiler must choose and, for implementation-defined, document a choice, for example `sizeof(int)`), and **undefined behaviour** (the standard places no requirements at all, for example signed overflow). The compile-time macro `__cplusplus` identifies the standard in use, and `-std=c++20` selects it.

**Types and classifications.**

| Standard | `__cplusplus` | Headline additions |
|---|---|---|
| C++98 / C++03 | 199711L | STL, templates, exceptions, `namespace` |
| C++11 | 201103L | `auto`, range-for, lambdas, move semantics, `constexpr`, smart pointers, `nullptr`, `std::thread` |
| C++14 | 201402L | generic lambdas, relaxed `constexpr`, digit separators, `std::make_unique` |
| C++17 | 201703L | structured bindings, `if` with initialiser, `std::optional`, `std::variant`, `std::string_view`, `<filesystem>`, guaranteed copy elision |
| C++20 | 202002L | concepts, ranges, coroutines, modules, `<=>`, `consteval`, `std::format`, `std::jthread` |
| C++23 | 202302L | `std::expected`, `std::print`, deducing `this`, `std::mdspan` |
| C++26 | in development | further additions (check your compiler's support before relying on them) |

**Formulation.** Not a formula, but a rule: the value of `__cplusplus` is a six-digit year-and-month number, so feature tests can be written `#if __cplusplus >= 202002L`. *Legend:* `L` marks a `long` literal. *Meaning:* it compares standard revisions numerically. *Reasoning:* each standard defines a larger number. *Assumptions:* the compiler reports it correctly (MSVC needs `/Zc:__cplusplus`). *Use:* conditional compilation. *Example:* the program of Section 5.1 prints `__cplusplus = 202002` under `-std=c++20`.

**Short example.** `std::optional<int> x;` compiles with `-std=c++17` and fails with `-std=c++14`.

**Visual representation.**

```mermaid
flowchart LR
    S["1979 C with Classes"] --> A["1998 C++98"]
    A --> B["2011 C++11<br/>modern C++ begins"]
    B --> C["2014 C++14"]
    C --> D["2017 C++17"]
    D --> E["2020 C++20"]
    E --> F["2023 C++23"]
    F --> G["C++26 next"]
```

*Figure 2. Standards timeline. Roughly one revision every three years since C++11.*

**Practical relevance.** A project fixes its standard in the build (`CMAKE_CXX_STANDARD`); libraries state the minimum standard they need. Trading and backend code bases commonly use C++17 or C++20.

### 2.2 Program structure: source and header files

**Definition.** A **translation unit** is one source file after the preprocessor has expanded its `#include` directives; the compiler compiles each translation unit separately into an object file and the linker joins them. A **declaration** introduces a name and its type; a **definition** also creates the entity (allocates the variable or provides the function body).

**Intuition.** A header is a public notice board ("a function `area` exists and takes an `int`"); a source file is where the work is actually done. The compiler reads only the notice, the linker finds the work.

**Purpose and significance.** Separate compilation means that changing one `.cpp` file recompiles only that file, and headers let many files share one set of declarations.

**Detailed explanation.** Every program has exactly one function `main` that the system calls: `int main()` or `int main(int argc, char* argv[])`. Reaching the end of `main` without a `return` is the same as `return 0`. The **One Definition Rule (ODR)** says that each non-inline function and variable must be defined exactly once in the whole program, and that an entity defined in several translation units (classes, inline functions, templates) must have identical definitions. Putting a function *definition* in a header that is included by two `.cpp` files therefore causes a "multiple definition" linker error unless it is `inline`. To stop a header being included twice into one translation unit, use an **include guard** (`#ifndef NAME_H` / `#define NAME_H` / `#endif`) or `#pragma once`.

**Types and classifications.**

| File | Contains | Compiled? | Typical extension |
|---|---|---|---|
| Header | declarations, inline functions, templates, class definitions, constants | not on its own; it is textually included | `.h`, `.hpp` |
| Source | definitions of functions and variables, `main` | yes, one object file each | `.cpp`, `.cc` |
| Object file | machine code plus symbol table | produced by the compiler | `.o` |
| Executable or library | linked result | produced by the linker | none, `.a`, `.so` |

**Formulation.** Not mathematical. The structure of a minimal two-file program:

```text
// mathutil.h
#pragma once
int square(int x);          // declaration

// mathutil.cpp
#include "mathutil.h"
int square(int x) { return x * x; }   // definition

// main.cpp
#include <iostream>
#include "mathutil.h"
int main() { std::cout << square(7) << '\n'; }
```

*Meaning:* `main.cpp` sees only the declaration; the linker resolves the call to the definition in `mathutil.o`. *Use:* compile with `g++ -c mathutil.cpp main.cpp` then link with `g++ mathutil.o main.o`.

**Short example.** Removing `mathutil.cpp` from the link line gives "undefined reference to `square(int)`" (a linker error), whereas removing the `#include "mathutil.h"` gives "`square` was not declared" (a compiler error).

**Visual representation.** See Figure 3 in Section 3.1: each `.cpp` file becomes its own translation unit and object file.

**Practical relevance.** Large systems rely on this model for build speed; it also explains most beginner errors: missing includes, multiple definitions and undefined references.

### 2.3 Preprocessor directives and macros

**Definition.** The **preprocessor** is a text-processing stage that runs before compilation. Lines beginning with `#` are directives: `#include` pastes a file, `#define` defines a macro (a name replaced textually), `#if`/`#ifdef`/`#ifndef`/`#else`/`#endif` include or drop code, `#pragma` gives compiler-specific instructions, `#error` stops compilation.

**Intuition.** The preprocessor is a find-and-replace tool that knows nothing about C++: it sees tokens, not types or scope.

**Purpose and significance.** It provides what the language itself did not: file inclusion, include guards, and conditional compilation for platforms, build modes and optional features.

**Detailed explanation.** An **object-like macro** `#define N 10` replaces `N` with `10`. A **function-like macro** `#define SQUARE(x) x * x` replaces its argument *text*, with no parentheses and no type checking, and evaluates the argument expression every time it appears in the body. That produces the classic failures: `SQUARE(a + 1)` expands to `a + 1 * a + 1` (precedence), and a macro whose parameter appears twice evaluates an argument with side effects twice. Macros ignore namespaces and scope. The stringizing operator `#x` turns an argument into a string literal, and `##` pastes tokens. Predefined macros include `__FILE__`, `__LINE__`, `__DATE__` and `__cplusplus`; `__has_include(<header>)` tests whether a header exists.

**Types and classifications.**

| Use | Example | Modern alternative |
|---|---|---|
| Include guard | `#ifndef FOO_H` | `#pragma once` (widely supported, not standard) |
| Constant | `#define MAX 100` | `constexpr int kMax = 100;` |
| Function-like | `#define SQUARE(x) ((x)*(x))` | `inline` or `constexpr` function, template |
| Conditional compilation | `#ifdef _WIN32` | `if constexpr`, platform headers (but `#if` is still needed) |
| Debug-only code | `#ifndef NDEBUG` | `assert` (itself a macro) |
| Stringizing and logging | `#define LOG(x) std::cout << #x` | `std::source_location` (C++20) |

**Formulation.** The expansion rule for a parameter-less textual replacement: given `#define SQUARE_BAD(x) x * x`, the call `SQUARE_BAD(a + 1)` becomes the token sequence `a + 1 * a + 1`. *Legend:* `a` an `int` variable. *Meaning:* multiplication binds tighter than addition, so the result is $a+(1\cdot a)+1=2a+1$. *Reasoning:* macros substitute tokens before parsing. *Assumptions:* none. *Use:* always parenthesise the parameters and the whole body, or avoid the macro. *Example:* with $a=3$, `SQUARE_BAD(a+1)` is $7$ whereas `SQUARE_OK(a+1)` is $16$ (Section 5.1).

**Short example.**

```cpp
#define SQUARE_OK(x) ((x) * (x))   // parenthesised, but still
                                   // evaluates x twice
```

`SQUARE_OK(i++)` would modify `i` twice (undefined behaviour), whereas a `constexpr int square(int x)` evaluates the argument once.

**Visual representation.**

```mermaid
flowchart LR
    A["Source file with<br/>#include and #define"] --> B["Preprocessor<br/>text substitution"]
    B --> C["Translation unit<br/>pure C++ tokens"]
    C --> D["Compiler"]
```

*Figure 4 (conceptual). The preprocessor runs first and its output is what the compiler actually sees.*

**Practical relevance.** Include guards, platform and build-mode switches, `assert`, and logging macros that capture `__FILE__` and `__LINE__` are legitimate uses; for everything else prefer `constexpr`, `inline` and templates.

### 2.4 Namespaces and scope

**Definition.** A **namespace** groups names to avoid collisions (`std::vector` versus your own `vector`). **Scope** is the region of the program text where a name is visible. The main scopes are block (inside `{}`), function, class, namespace and the global namespace.

**Intuition.** A namespace is a surname: `geometry::area` and `finance::area` can coexist.

**Purpose and significance.** Large programs combine code from many authors; namespaces prevent name clashes and scope limits how far a name can be misused.

**Detailed explanation.** A name declared in an inner scope **shadows** one of the same name in an outer scope; `::name` reaches the global one. `using std::cout;` (a **using-declaration**) brings one name in; `using namespace std;` (a **using-directive**) brings in everything and should never appear in a header, because it silently changes the meaning of every file that includes it. An **unnamed namespace** gives names internal linkage (visible only in that file), and a **namespace alias** (`namespace gd = geometry::detail;`) shortens long names. Scope is about *visibility*; **lifetime** is about *when the object exists*. A local `static` variable has block scope but program lifetime, so the two ideas must not be confused (storage duration is treated fully in topic 3). Unqualified function calls also use **argument-dependent lookup (ADL)**: the function name is searched in the namespaces of the argument types too, which is why `cout << x` finds `operator<<` in `std`.

**Types and classifications.**

| Scope | Where | Lifetime of a typical variable |
|---|---|---|
| Block | inside `{ }` | until the block ends (automatic) |
| Function parameter | function body | until the function returns |
| Class | inside a class | with the object, or program (static member) |
| Namespace | inside `namespace N { }` | whole program (static storage) |
| Global | outside everything | whole program |

**Formulation.** Name lookup: for an unqualified name, search the current block, then each enclosing block, then the enclosing namespaces up to global, stopping at the first scope where the name is found (and, for function calls, also the ADL namespaces). *Meaning:* the innermost declaration wins. *Reasoning:* the compiler walks outward and stops at the first match. *Example:* in Section 5.1, the inner `counter` prints `2`, the function-level `counter` prints `1` and `::counter` prints `100`.

**Short example.**

```cpp
namespace finance { double rate() { return 0.05; } }
namespace physics { double rate() { return 9.8; } }
// finance::rate() and physics::rate() do not clash
```

**Visual representation.**

```mermaid
flowchart TD
    G["Global namespace<br/>counter = 100"] --> F["Function main<br/>counter = 1 shadows global"]
    F --> B["Inner block<br/>counter = 2 shadows main's"]
    G --> N["namespace geometry<br/>area, kPi"]
    N --> D["geometry::detail<br/>secret"]
```

*Figure 5. Nested scopes. A lookup walks outward from the innermost block and stops at the first declaration found.*

**Practical relevance.** Every library lives in a namespace; large codebases have a namespace per module. Never put `using namespace` in a header.

### 2.5 Input/output streams

**Definition.** A **stream** is an abstraction for a sequence of characters flowing to or from a source. `std::cout`, `std::cin`, `std::cerr` and `std::clog` are the standard output, input, unbuffered error and buffered log streams. File and string streams use the same interface.

**Intuition.** `cout << x` sends `x` down a pipe to the terminal; `cin >> x` pulls the next whitespace-delimited item from the keyboard pipe.

**Purpose and significance.** One interface (`<<` and `>>`) works for the console, files and in-memory strings and is type-safe: the operator chosen depends on the type of the operand.

**Detailed explanation.** `operator<<` returns the stream, which allows chaining. `>>` skips leading whitespace and stops at the next whitespace; `std::getline(in, s)` reads a whole line. Each stream has **state flags** (`good`, `eof`, `fail`, `bad`): a failed extraction (reading "abc" into an `int`) sets `failbit` and later reads do nothing until `clear()` is called, so always test the result of an extraction (`if (in >> x)`). **Manipulators** (`std::setw`, `std::setprecision`, `std::fixed`, `std::hex`, `std::left`) change formatting; `std::endl` writes `'\n'` **and flushes**, which is slow in a loop, so prefer `'\n'`. `std::istringstream` and `std::ostringstream` read from and build strings, which is the standard way to parse text in a test. `std::format` (C++20) and `std::print` (C++23) are newer formatting facilities *(supplementary)*.

**Types and classifications.**

| Stream | Header | Purpose |
|---|---|---|
| `cin`, `cout`, `cerr`, `clog` | `<iostream>` | console |
| `ifstream`, `ofstream`, `fstream` | `<fstream>` | files |
| `istringstream`, `ostringstream`, `stringstream` | `<sstream>` | in-memory text |

**Formulation.** Formatting a floating-point value: with `std::fixed` and `std::setprecision(p)`, a double is printed with exactly $p$ digits after the decimal point; with the default format, $p$ is the number of significant digits (default $6$). *Legend:* $p$ precision. *Meaning:* controls rounding in the printed text only, not the stored value. *Reasoning:* the stream formats a copy of the value. *Example:* `fixed << setprecision(3) << 2.0/3` prints `0.667` (Section 5.1).

**Short example.**

```cpp
std::istringstream in("12 3.5 hello");
int i; double v; std::string w;
in >> i >> v >> w;       // i = 12, v = 3.5, w = "hello"
```

**Visual representation.**

```mermaid
classDiagram
    ios_base <|-- basic_ios
    basic_ios <|-- istream
    basic_ios <|-- ostream
    istream <|-- iostream
    ostream <|-- iostream
    istream <|-- ifstream
    istream <|-- istringstream
    ostream <|-- ofstream
    ostream <|-- ostringstream
    iostream <|-- fstream
    iostream <|-- stringstream
```

*Figure 6. The stream class hierarchy (inheritance). `cin` is an `istream`, `cout` an `ostream`; files and strings reuse the same operators. Class names are shown without their `basic_` and character-type template parameters.*

**Practical relevance.** Reading input files, parsing configuration, producing logs and test output.

### 2.6 Variables, constants, literals and fundamental types

**Definition.** A **variable** is a named object of a type; a **type** determines the object's size, the set of values and the operations allowed. **Fundamental types** are those built into the language: `bool`, the character types, the integer types, the floating-point types, `void` and `std::nullptr_t`. A **literal** is a value written directly in the source. A **constant** is an object that cannot change after initialisation (`const`) or is usable at compile time (`constexpr`).

**Intuition.** A type is a recipe for interpreting a block of bits; the same 32 bits mean different things as an `int` or as a `float`.

**Purpose and significance.** Static typing lets the compiler reject meaningless operations and choose the right machine instructions.

**Detailed explanation.** The standard guarantees only *minimum* sizes and orderings (`sizeof(char)==1`, `short` $\le$ `int` $\le$ `long` $\le$ `long long`); the actual sizes are implementation-defined, which is why `<cstdint>` provides exact-width types (`std::int32_t`, `std::uint8_t`, ...). **Initialisation** has several forms: `int a = 5;`, `int a(5);` and **brace initialisation** `int a{5};`, which forbids **narrowing** (`int a{3.5};` is an error). `auto` deduces the type from the initialiser; `decltype(e)` gives the type of an expression. **Literals** carry a type, set by their suffix: `5` is `int`, `5u` `unsigned`, `5L` `long`, `5LL` `long long`, `2.5` `double`, `2.5f` `float`, `'a'` `char`, `"hi"` an array of `const char`. Prefixes select the base (`0x` hexadecimal, `0b` binary, a leading `0` octal), the digit separator `'` improves readability (`1'000'000`), and a **raw string literal** `R"(...)"` disables escape processing. An uninitialised local variable of fundamental type holds an **indeterminate** value, and reading it is undefined behaviour.

**Types and classifications.**

| Type | Typical size on LP64 Linux (bytes) | Notes |
|---|---|---|
| `bool` | 1 | `true`, `false` |
| `char`, `signed char`, `unsigned char` | 1 | whether plain `char` is signed is implementation-defined |
| `short`, `int`, `long`, `long long` | 2, 4, 8, 8 | `long` is 4 on 64-bit Windows |
| `float`, `double`, `long double` | 4, 8, 16 | IEEE 754 on mainstream hardware |
| `std::size_t` | 8 | unsigned result of `sizeof` and container sizes |
| `std::nullptr_t`, `void` | n/a | null pointer type; "no value" |

**Formulation.** For an $n$-bit two's-complement signed integer the representable range is $[-2^{n-1},\,2^{n-1}-1]$ and for an unsigned integer $[0,\,2^n-1]$ (derived in Section 4.1). *Legend:* $n$ the number of value bits of the type. *Meaning:* a 32-bit `int` holds $-2147483648$ to $2147483647$. *Reasoning:* one pattern per value; the top bit carries weight $-2^{n-1}$. *Assumptions:* two's-complement representation (guaranteed from C++20). *Use:* choose a type wide enough for the data. *Example:* `INT_MAX` prints $2147483647$ and `INT_MIN` $-2147483648$ (Section 5.1).

**Short example.**

```cpp
const double kRate = 0.05;      // constant (run or compile time)
constexpr int kBuf = 64;        // must be a compile-time constant
auto n = 3'000'000'000LL;       // long long
int bad{3.5};                   // error: narrowing conversion
```

**Visual representation.**

```mermaid
flowchart TD
    T["Fundamental types"] --> V["void"]
    T --> N["std::nullptr_t"]
    T --> A["Arithmetic"]
    A --> I["Integral"]
    A --> FL["Floating point:<br/>float, double, long double"]
    I --> B["bool"]
    I --> CH["Character:<br/>char, wchar_t, char8_t,<br/>char16_t, char32_t"]
    I --> IN["Integer:<br/>short, int, long, long long<br/>(signed and unsigned)"]
```

*Figure 7. Classification of the fundamental types.*

**Practical relevance.** Choosing `std::int64_t` versus `int` for sizes and money, `std::size_t` for indices, and `double` for measurements are the first design decisions in any numerical or financial code.

### 2.7 Type conversion

**Definition.** A **conversion** changes a value from one type to another. **Implicit** conversions are inserted by the compiler; **explicit** conversions are requested with a cast.

**Intuition.** When an operator receives mixed types, the compiler first brings them to a common type, quietly, according to fixed rules.

**Purpose and significance.** Without implicit conversions, `1 + 2.5` would be a type error; with them, careless code silently loses information or changes sign.

**Detailed explanation.** **Integral promotion** converts types narrower than `int` (`char`, `short`, `bool`) to `int` before arithmetic. **Usual arithmetic conversions** then bring the two operands to a common type: if either is floating-point the other is converted to it (`long double` > `double` > `float`); otherwise, if both are integers of the same signedness the narrower is widened; if the unsigned operand has rank at least that of the signed one, the *signed operand becomes unsigned* (so `-1 < 1u` is false). Converting a floating-point value to an integer **truncates toward zero** (and is undefined if the value does not fit); converting to an unsigned type reduces the value modulo $2^n$ (well defined); converting an out-of-range value to a signed type is implementation-defined before C++20 and modulo $2^n$ since C++20. Pointers convert to `bool` and `0`/`nullptr` to a null pointer. Explicit casts: `static_cast<T>(e)` for ordinary well-defined conversions, `const_cast` to add or remove `const`, `reinterpret_cast` to reinterpret bits (dangerous), `dynamic_cast` for checked polymorphic casts (topic 2), and the C-style cast `(T)e`, which tries all of them and so hides mistakes.

**Types and classifications.**

| Kind | Example | Safe? |
|---|---|---|
| Promotion | `short` to `int` | value-preserving |
| Widening conversion | `int` to `long long`, `int` to `double` | usually value-preserving (`long long` to `double` can lose precision) |
| Narrowing conversion | `double` to `int`, `int` to `char`, signed to unsigned | may lose value or sign; brace-init rejects them |
| Boolean conversion | non-zero to `true` | fine, but `if (p)` on numbers can hide bugs |
| `static_cast` | `static_cast<int>(3.99)` is `3` | explicit, intended, searchable |
| `reinterpret_cast`, C-style cast | `(char)x` | only when you know exactly why |

**Formulation.** Conversion of a value $v$ to an unsigned type of $n$ bits: $v\mapsto v \bmod 2^n$. *Legend:* $n$ the bit width of the target. *Meaning:* wrap-around. *Reasoning:* the result is the unique value in $[0,2^n)$ congruent to $v$. *Assumptions:* integer source. *Use:* explains unsigned wrap. *Example:* `static_cast<unsigned char>(300)` is $300 \bmod 256 = 44$, and `-1` as a 32-bit `unsigned` is $2^{32}-1=4294967295$ (Section 5.1; derivation in Section 4.2).

**Short example.** `int t = static_cast<int>(3.99);` gives `3`, not `4`: truncation, not rounding; use `std::lround` to round.

**Visual representation.**

```mermaid
flowchart TD
    E["Binary arithmetic a op b"] --> P["Promote operands narrower<br/>than int to int"]
    P --> Q{"Either operand<br/>floating point?"}
    Q -- yes --> F["Convert to the wider<br/>floating type"]
    Q -- no --> R{"Same signedness?"}
    R -- yes --> W["Widen to the larger rank"]
    R -- no --> U{"Unsigned rank >=<br/>signed rank?"}
    U -- yes --> US["Signed operand becomes unsigned<br/>-1 becomes 2^n - 1"]
    U -- no --> SG["Unsigned operand becomes signed<br/>if the signed type can hold it"]
```

*Figure 8. The usual arithmetic conversions as a decision procedure. The dangerous branch is "signed becomes unsigned".*

**Practical relevance.** Index arithmetic with `size_t`, mixing `int` quantities with `double` prices, reading binary data: all depend on these rules.

### 2.8 Operators and precedence

**Definition.** An **operator** combines operands into an expression. **Precedence** decides which operator binds tighter; **associativity** decides the grouping of operators of equal precedence ($a-b-c$ is $(a-b)-c$, left to right; assignment is right to left).

**Intuition.** Precedence is the order-of-operations rule from arithmetic, extended to about forty operators.

**Purpose and significance.** Reading code correctly requires the grouping; writing code that does not depend on rarely used rules requires parentheses.

**Detailed explanation.** Arithmetic operators follow school mathematics. **Integer division truncates toward zero** and the remainder takes the sign of the dividend, so that $(a/b)\cdot b + a\%b = a$ always holds (Section 4.5). Relational and equality operators yield `bool`. The **logical** operators `&&` and `||` **short-circuit**: the right operand is evaluated only if needed, and the left operand is fully evaluated first. The **bitwise** operators `& | ^ ~ << >>` work on the bits of integers; note that `==` binds tighter than `&`, so `flags & mask == mask` means `flags & (mask == mask)`. The **ternary** `c ? a : b` selects one branch. Prefix `++i` increments and yields the new value; postfix `i++` yields the old value. Whether an operator's operands are evaluated in a defined order is separate from precedence (Section 3.3): precedence says how to group, not what to evaluate first.

**Types and classifications.** From highest to lowest precedence (abridged):

| Level | Operators | Associativity |
|---|---|---|
| 1 | `::` | left to right |
| 2 | `a++ a-- () [] . ->` | left to right |
| 3 | `++a --a +a -a ! ~ (T) * & sizeof new delete` | right to left |
| 4 | `.* ->*` | left to right |
| 5 | `* / %` | left to right |
| 6 | `+ -` | left to right |
| 7 | `<< >>` | left to right |
| 8 | `<=>` | left to right |
| 9 | `< <= > >=` | left to right |
| 10 | `== !=` | left to right |
| 11 | `&` | left to right |
| 12 | `^` | left to right |
| 13 | `\|` | left to right |
| 14 | `&&` | left to right |
| 15 | `\|\|` | left to right |
| 16 | `?: = += -= *= /= %= <<= >>= &= ^= \|= throw` | right to left |
| 17 | `,` | left to right |

**Formulation.** The grouping of $a+b\cdot c\%d$ is $a+((b\cdot c)\%d)$ because `*` and `%` share level 5 (left to right) and bind tighter than `+`. *Legend:* $a,b,c,d$ integers. *Meaning:* parse tree structure. *Reasoning:* higher level first, ties by associativity. *Example:* `1 + 2 * 3 % 4` is $1+((2\cdot3)\%4)=1+2=3$ (Section 5.2).

**Short example.** `10 - 4 - 3` is $(10-4)-3=3$, not $10-(4-3)=9$.

**Visual representation.**

```mermaid
flowchart TD
    P["+"] --> A["1"]
    P --> Q["%"]
    Q --> M["*"]
    Q --> D["4"]
    M --> B["2"]
    M --> C["3"]
```

*Figure 9. Parse tree of `1 + 2 * 3 % 4`: the deepest operators (`*`, then `%`) are evaluated first and `+` last.*

**Practical relevance.** Bit-flag tests, hash computations and index arithmetic are where precedence mistakes occur.

### 2.9 Conditionals and `switch`

**Definition.** A **conditional** executes code depending on a Boolean condition: `if`, `if`/`else`, the ternary operator and `switch`. `switch` dispatches on an integral or enumeration value to a matching `case`.

**Intuition.** `if` chooses between two paths; `switch` is a jump table keyed by a number.

**Purpose and significance.** Control flow is how programs make decisions; the right form makes the decision table obvious.

**Detailed explanation.** The condition of `if` is contextually converted to `bool`. Since C++17, `if (init; condition)` declares a variable scoped to the `if` and its `else` branches, which keeps temporaries (such as a map iterator) from leaking into the surrounding scope; `switch` has the same form. In a `switch`, execution continues from the matching `case` label **through** following labels until a `break`; this **fallthrough** is occasionally intended (grouping cases) and often a bug, and since C++17 the attribute `[[fallthrough]];` marks an intentional one so that compilers do not warn. The controlling expression must be integral or enumeration type (not a string), case labels must be distinct constant expressions, and a `default` label handles everything else. Declarations inside a case need their own braces.

**Types and classifications.**

| Form | When to use |
|---|---|
| `if` / `else if` chain | ranges, compound conditions, non-integral tests |
| `switch` | one integral or enum value with many constant outcomes |
| `?:` | selecting a value in an expression |
| `if (init; cond)` | a temporary needed only for the test |
| `if constexpr` | compile-time branch in templates (topic 4) |

**Formulation.** For a grade bucket by tens, `grade / 10` maps $[90,99]\to9$, $[80,89]\to8$ and so on, so a `switch (grade / 10)` replaces a ladder of range tests. *Legend:* `grade` an integer in $[0,100]$. *Meaning:* integer division collapses a range to one value. *Reasoning:* truncating division by $10$ discards the units digit. *Assumptions:* non-negative input. *Example:* in Section 5.2 the grades $95,85,72,40$ print `A B C (review) (review)`: $72$ falls through from `C` into `default`.

**Short example.**

```cpp
if (auto it = stock.find("pen"); it != stock.end() && it->second)
    use(it->second);
// 'it' is not visible after the if statement
```

**Visual representation.**

```mermaid
flowchart TD
    S["switch (grade / 10)"] --> C10{"case 10 or 9?"}
    C10 -- yes --> A["print A, break"]
    C10 -- no --> C8{"case 8?"}
    C8 -- yes --> B["print B, break"]
    C8 -- no --> C7{"case 7?"}
    C7 -- yes --> Cc["print C<br/>falls through"]
    C7 -- no --> D["default: print (review)"]
    Cc --> D
```

*Figure 10. The grade switch: case `7` has no `break`, so control falls through into `default`.*

**Practical relevance.** Command dispatch, state machines and protocol parsers are written with `switch` over an enum.

### 2.10 Loops and range-based `for`

**Definition.** A **loop** repeats a statement while a condition holds. C++ has `while`, `do`/`while`, the three-part `for`, and the **range-based `for`**, `for (declaration : range)`, which visits every element of a range.

**Intuition.** `while` tests first, `do`/`while` runs at least once, the classic `for` packs initialisation, test and update, range-`for` says "for each element".

**Purpose and significance.** Repetition is the core of algorithms; range-`for` removes the index bookkeeping that causes off-by-one errors.

**Detailed explanation.** `break` leaves the innermost loop (or `switch`); `continue` skips to the next iteration. The range-`for` `for (auto x : r) body` is shorthand for obtaining `begin(r)` and `end(r)` and iterating with a hidden iterator. The declaration decides copying: `auto x` copies each element, `auto& x` binds a reference that can modify the element, `const auto& x` reads without copying. With structured bindings (C++17), `for (auto [key, val] : map)` unpacks pairs. Common errors: changing the size of a container while range-iterating over it (invalidates iterators), an off-by-one bound, and a loop with an unsigned counter that counts down: `for (std::size_t i = n - 1; i >= 0; --i)` never ends because an unsigned value is always $\ge 0$. A **loop invariant** (a statement true before and after every iteration) is the tool for proving a loop correct.

**Types and classifications.**

| Loop | Tests condition | Minimum iterations | Typical use |
|---|---|---|---|
| `while` | before | 0 | unknown count, e.g. until convergence |
| `do`/`while` | after | 1 | menus, retry until success |
| `for (init; cond; step)` | before | 0 | counted loops, index needed |
| `for (decl : range)` | implicit | 0 | all elements of a container |

**Formulation.** Number of iterations of `for (int i = a; i < b; i += s)` with $s>0$: $\max\bigl(0,\lceil (b-a)/s\rceil\bigr)$. *Legend:* $a$ start, $b$ bound, $s$ step. *Meaning:* how many times the body runs. *Reasoning:* the loop visits $a, a+s, a+2s, \dots$ while the value is below $b$. *Example:* $a=0,b=10,s=3$ visits $0,3,6,9$, so $\lceil 10/3\rceil=4$ iterations.

**Short example.** The Collatz loop `while (n != 1) n = n % 2 ? 3*n+1 : n/2;` takes $111$ steps starting from $27$ (Section 5.2).

**Visual representation.**

```mermaid
flowchart TD
    I["init"] --> T{"condition?"}
    T -- true --> B["body"]
    B --> U["update"]
    U --> T
    T -- false --> X["exit loop"]
    B -. "break" .-> X
    B -. "continue" .-> U
```

*Figure 11. Control flow of a `for` loop; `break` and `continue` are the dashed jumps.*

**Practical relevance.** Every algorithm in the later topics (STL algorithms, data structures, order-book processing) is built from loops.

### 2.11 Functions, overloads and default arguments

**Definition.** A **function** is a named, reusable block of code with a parameter list and a return type. **Overloading** lets several functions share a name if their parameter lists differ. A **default argument** supplies a value for a trailing parameter when the caller omits it.

**Intuition.** A function is a contract: given these inputs, produce this output (and possibly some side effects).

**Purpose and significance.** Functions give structure, reuse and testability; overloading lets one concept (`area`) have several natural forms.

**Detailed explanation.** **Parameter passing:** by value copies the argument (the callee cannot change the caller's variable); by reference (`int&`) aliases it (the callee can change it); by `const` reference (`const T&`) aliases it read-only without copying, the default for large read-only arguments; pointers pass an address (topic 3). **Return** by value is cheap for small types and, thanks to copy elision, for larger ones. **Overloads** are distinguished by the number and types of parameters, *not* by the return type, and the compiler picks the best match by **overload resolution** (Section 3.4): exact match beats promotion, promotion beats conversion, and an equal-rank tie is an ambiguity error. **Default arguments** are written once, in the declaration, may only be omitted from the right, and are substituted by the *compiler at the call site* (so they are not part of the function's type and are bound to the static type in virtual calls). An overload set with defaults can become ambiguous (`f(int)` and `f(int, int = 0)` are ambiguous for `f(1)`). `inline` is a linkage and ODR tool today, not an instruction to inline; `[[nodiscard]]` warns when a result is ignored. A function may be declared with a deduced return type `auto` (C++14).

**Types and classifications.**

| Passing style | Syntax | Copy? | Callee can modify caller's object? | Use for |
|---|---|---|---|---|
| By value | `void f(T x)` | yes | no | small types, or when a copy is needed anyway |
| By reference | `void f(T& x)` | no | yes | output parameters |
| By const reference | `void f(const T& x)` | no | no | large read-only inputs |

**Formulation.** Overload-resolution ranking: *exact match* (identity, lvalue-to-rvalue, adding `const`) $>$ *promotion* (`char`/`short`/`bool` to `int`, `float` to `double`) $>$ *conversion* (everything else, e.g. `int` to `double`, `int` to `char`, `unsigned` to `long`). *Meaning:* the lowest-cost viable candidate for every argument wins; if no unique winner exists the call is ambiguous. *Reasoning:* it prefers value-preserving conversions. *Assumptions:* candidates are viable (the argument count and convertibility match). *Use:* predicting which overload a call chooses. *Example:* with overloads `f(int)`, `f(double)`: `f('a')` calls `f(int)` (promotion beats conversion) (Section 10, Q6).

**Short example.**

```cpp
int area(int s);            // overload 1: square
int area(int w, int h);     // overload 2: rectangle
double area(double r);      // overload 3 (parameter type differs)
std::string greet(const std::string& name, int times = 2,
                  char punct = '!');   // defaults, rightmost first
```

`area(3)` calls overload 1, `area(3, 4)` overload 2, `area(2.0)` overload 3 (Section 5.3).

**Visual representation.** The overload-resolution flowchart is Figure 17 in Section 3.4.

**Practical relevance.** Interfaces of every library are functions; the choice between value, reference and `const` reference is one of the most important C++ design decisions.

### 2.12 Recursion

**Definition.** A function is **recursive** if it calls itself, directly or through other functions. A recursive definition has at least one **base case** that stops the recursion and one **recursive case** that moves toward the base case.

**Intuition.** Solve a problem by reducing it to a smaller instance of the same problem: the factorial of $n$ is $n$ times the factorial of $n-1$.

**Purpose and significance.** Many problems (trees, divide and conquer, backtracking, parsing) are naturally recursive and the code mirrors the definition.

**Detailed explanation.** Each call creates a **stack frame** holding the parameters, the local variables and the return address; frames are released as calls return, so the recursion depth is limited by the stack size (commonly 8 MiB on Linux, an implementation detail). A missing or unreachable base case gives infinite recursion and a stack overflow (a crash). Naive recursion can repeat work: the plain Fibonacci recursion recomputes the same values exponentially often, and **memoization** (caching results) or an iterative loop makes it linear. A call is a **tail call** if it is the last action of the function; compilers may turn tail recursion into a loop, but C++ does **not guarantee** this, so a deep recursion should be written as a loop. Recursion and iteration are equally powerful; the question is clarity versus stack use.

**Types and classifications.**

| Kind | Example | Note |
|---|---|---|
| Linear recursion | `fact(n) = n * fact(n-1)` | $n$ frames deep |
| Binary (tree) recursion | `fib(n) = fib(n-1) + fib(n-2)` | exponential calls if not memoised |
| Tail recursion | `gcd(a, b) = gcd(b, a % b)` | can be turned into a loop |
| Mutual recursion | `is_even` calls `is_odd` | needs a forward declaration |
| Divide and conquer | Tower of Hanoi, merge sort | depth $\log n$ or $n$ |

**Formulation.** Tower of Hanoi with $n$ disks: $T(n)=2T(n-1)+1$, $T(0)=0$, so $T(n)=2^n-1$ moves. Naive Fibonacci: $C(n)=C(n-1)+C(n-2)+1$, $C(0)=C(1)=1$, so $C(n)=2F_{n+1}-1$ calls where $F_k$ is the $k$-th Fibonacci number. *Legend:* $T(n)$ moves, $C(n)$ calls, $F_k$ Fibonacci with $F_1=F_2=1$. *Meaning:* closed forms for the cost of two classic recursions. *Reasoning:* both are proved by induction in Section 4.4. *Assumptions:* the recursions as written. *Use:* predicting cost. *Example:* `hanoi(5,...)` returns $31$ and `fib_counted(20)` makes $21891$ calls (Section 5.3).

**Short example.**

```cpp
long long fact(int n) { return n <= 1 ? 1 : n * fact(n - 1); }
// fact(4) -> 4 * fact(3) -> 4 * 3 * fact(2) -> 4 * 3 * 2 * fact(1)
```

**Visual representation.**

```mermaid
flowchart TB
    F4["fact(4) waits for fact(3)"] --> F3["fact(3) waits for fact(2)"]
    F3 --> F2["fact(2) waits for fact(1)"]
    F2 --> F1["fact(1) returns 1 (base case)"]
    F1 -. "2 * 1 = 2" .-> F2
    F2 -. "3 * 2 = 6" .-> F3
    F3 -. "4 * 6 = 24" .-> F4
```

*Figure 12. The call stack of `fact(4)`: frames are pushed going down and results flow back up the dashed arrows as the frames are popped.*

**Practical relevance.** Tree and graph traversal, parsers, recursive-descent evaluators and divide-and-conquer algorithms; the cost analysis above is the template for all of them.

### 2.13 Function pointers

**Definition.** A **function pointer** is an object that stores the address of a function; calling through it invokes that function. The type is written `ReturnType (*name)(ParameterTypes)`.

**Intuition.** A function pointer lets you pass "what to do" as data: sort *by this rule*, call *this* function when the event happens.

**Purpose and significance.** It is the oldest callback mechanism and the interface to C libraries (`qsort`, signal handlers, plug-in tables).

**Detailed explanation.** A function name decays to a pointer to the function, so `op = add;` and `op = &add;` are equivalent, and `op(3, 4)` and `(*op)(3, 4)` both call it. The pointer's type includes the whole signature, so `int(*)(int,int)` cannot hold `double f(double)`. A type alias reads better: `using BinOp = int (*)(int, int);`. Function pointers can be stored in arrays and maps to build dispatch tables. They carry **no state**: for a callable with state use a lambda or function object, and `std::function<R(Args...)>` is the general type-erased wrapper that can hold any of them at the cost of a possible heap allocation and an indirect call. A non-capturing lambda converts implicitly to a function pointer.

**Types and classifications.**

| Callable | State? | Type | Overhead |
|---|---|---|---|
| Function pointer | no | `R(*)(Args...)` | indirect call, not inlined unless the target is known |
| Lambda | optional captures | unique closure type | usually inlined |
| Function object (functor) | member data | user class with `operator()` | usually inlined |
| `std::function` | any | `std::function<R(Args...)>` | type erasure, possible allocation |

**Formulation.** Declaration reading rule: start at the name and read outward; `int (*op)(int, int)` is "`op` is a pointer to a function taking two `int` and returning `int`", whereas `int *op(int, int)` declares a function returning `int*`. *Legend:* parentheses bind `*` to the name. *Meaning:* the placement of parentheses decides pointer-to-function versus function-returning-pointer. *Example:* Section 5.3 stores `add` and `mul` in `std::vector<int (*)(int, int)>` and prints `11 30` for `f(5, 6)`.

**Short example.**

```cpp
int apply(int (*op)(int, int), int a, int b) { return op(a, b); }
// apply(add, 3, 4) -> 7, apply(mul, 3, 4) -> 12
```

**Visual representation.**

```mermaid
flowchart LR
    V["op (pointer variable)"] -->|"holds address of"| A["add(int, int)"]
    V2["op reassigned"] -->|"now holds"| M["mul(int, int)"]
    C["apply(op, 3, 4)"] --> V
    C --> R["calls the target<br/>through the pointer"]
```

*Figure 13. A function pointer is a variable whose value is the address of code; reassigning it changes which function a call site runs.*

**Practical relevance.** C library callbacks, command tables in interpreters and servers, strategy selection at run time.

### 2.14 Lambda expressions and captures

**Definition.** A **lambda expression** `[captures](parameters) specifiers -> return_type { body }` creates an unnamed function object, the **closure**, on the spot. The **capture list** names the local variables the body may use and how (copy or reference).

**Intuition.** A lambda is a small function written exactly where it is used, that can remember variables from its surroundings.

**Purpose and significance.** Lambdas make STL algorithms (`sort`, `find_if`, `transform`) concise and local, and they replace many hand-written function objects.

**Detailed explanation.** The compiler generates a class with one data member per captured variable and a call operator (Section 4.7). `[x]` copies `x` into the closure *at the moment the lambda is created*; `[&x]` stores a reference so that later changes are seen (and the variable must still exist when the lambda runs); `[=]` and `[&]` capture everything used by copy or by reference; `[n = 0]` is an **init-capture** (C++14) that creates a new member. By default the call operator is `const`, so a copy-captured variable cannot be modified; the keyword `mutable` allows modification of the closure's own copy (not the original). A **generic lambda** (`auto` parameters, C++14) is a template. The return type is deduced if omitted. A lambda that returns a reference-capturing closure out of its function leaves a **dangling reference**, a classic bug. Copying a closure copies its captured state, so two copies evolve independently.

**Types and classifications.**

| Capture | Meaning | Visible later changes to original? | Can modify? |
|---|---|---|---|
| `[]` | nothing | n/a | n/a |
| `[x]` | copy of `x` made at creation | no | only with `mutable`, and only the copy |
| `[&x]` | reference to `x` | yes | yes, the original |
| `[=]` | copy all used locals | no | as `[x]` |
| `[&]` | reference all used locals | yes | yes |
| `[n = init]` | new member initialised from `init` | n/a | with `mutable` |
| `[this]` | the enclosing object's pointer | yes | members, through the pointer |

**Formulation.** A lambda with captures $c_1,\dots,c_k$ is equivalent to a class with members $c_1..c_k$ and a call operator; therefore the size of the closure object is at least the sum of the sizes of the by-copy members (and $1$ for an empty closure, subject to padding). *Legend:* $c_i$ captured by copy. *Meaning:* captures cost memory per closure object. *Reasoning:* each by-copy capture is a data member. *Example:* a lambda capturing one `int` has size $4$, the same as the hand-written function object `AddK` (Section 5.5).

**Short example.**

```cpp
int base = 10;
auto by_val = [base](int x) { return x + base; };   // sees 10
auto by_ref = [&base](int x) { return x + base; };  // current
base = 100;
// by_val(1) == 11, by_ref(1) == 101
```

**Visual representation.**

```mermaid
classDiagram
    class Closure {
        -int base_copy
        +operator()(int x) int
    }
    class Original {
        int base
    }
    Original ..> Closure : copy at creation for [base]
```

*Figure 14 (conceptual). A by-copy capture becomes a data member of the compiler-generated closure class, initialised when the lambda is created; later changes to `base` do not reach it.*

**Practical relevance.** Comparators for `std::sort`, predicates for `std::find_if`, callbacks and tasks passed to thread pools and asynchronous frameworks.

### 2.15 `constexpr` and compile-time evaluation

**Definition.** A **constant expression** is an expression the compiler can evaluate during compilation. `constexpr` on a variable demands a constant initialiser; on a function it says the function **can** be evaluated at compile time when its arguments are constant. `consteval` (C++20) says a function **must** be.

**Intuition.** `constexpr` moves work from the user's machine at run time to the compiler at build time: the answer is baked into the executable.

**Purpose and significance.** Compile-time tables and checks remove run-time cost and catch errors early (`static_assert`); array bounds and template arguments require constants.

**Detailed explanation.** `const` means "I will not modify this object after initialisation" (the initial value may be computed at run time); `constexpr` means "this is usable in constant expressions". A `constexpr` function may be called with run-time arguments, in which case it simply runs at run time: `constexpr` is a *permission*, not a guarantee, unless the call is in a context that requires a constant (initialising a `constexpr` variable, an array size, a template argument or a `static_assert`). Since C++14 a `constexpr` function may contain loops and local variables; it must not do things that are impossible at compile time on the evaluated path (I/O, undefined behaviour). `consteval` functions ("immediate functions") produce a compile error if called with a non-constant argument. `constinit` (C++20) forces static initialisation without making the variable const (topic 4). `static_assert(condition, "message")` checks a constant at compile time. Undefined behaviour in a constant expression, for example overflow, is a *compile error*, which makes `constexpr` a useful bug-finder.

**Types and classifications.**

| Keyword | Applies to | Evaluated | Requirement |
|---|---|---|---|
| `const` | objects | run time or compile time | read-only after initialisation |
| `constexpr` variable | objects | compile time | constant initialiser |
| `constexpr` function | functions | compile time if forced, otherwise run time | body usable in constant evaluation |
| `consteval` function | functions | always compile time | all calls must be constant expressions |
| `constinit` variable | static/thread-local objects | initialised at compile time | not const |

**Formulation.** A compile-time lookup table: `constexpr std::array<int, 6> kTable = make_table();` fills factorials $0!$ to $5!$ during compilation, so `kTable[5] == 120` can be checked with `static_assert`. *Legend:* `make_table` a `constexpr` function. *Meaning:* the table lives in read-only data with no start-up cost. *Reasoning:* a constant initialiser forces compile-time evaluation. *Assumptions:* the function only uses constant-evaluable operations. *Use:* CRC tables, price-tick scaling tables, lookup data. *Example:* Section 5.4 prints `kTable[4]` as $24$.

**Short example.**

```cpp
constexpr int twice(int x) { return 2 * x; }
constexpr int a = twice(21);   // computed at compile time
int n = 5;
int b = twice(n);              // allowed: computed at run time
```

**Visual representation.**

```mermaid
flowchart TD
    Q["Function marked ..."] --> A{"keyword?"}
    A -- "consteval" --> B["Every call is evaluated<br/>by the compiler<br/>non-constant argument is an error"]
    A -- "constexpr" --> C{"Context requires<br/>a constant?"}
    C -- yes --> D["Compile-time evaluation"]
    C -- no --> E["Compiler may evaluate early<br/>but is free to call at run time"]
    A -- "neither" --> F["Run time only"]
```

*Figure 15. Where a call is evaluated. Only `consteval` and constant-requiring contexts guarantee compile-time evaluation.*

**Practical relevance.** Embedded and trading code uses compile-time tables and configuration to avoid run-time initialisation; `static_assert` documents and enforces assumptions about types and sizes.

### 2.16 `noexcept` basics

**Definition.** `noexcept` is a **specifier** declaring that a function does not throw an exception; `noexcept(expression)` is also an **operator** returning `true` if the expression is declared not to throw. Throwing out of a `noexcept` function calls `std::terminate`.

**Intuition.** `noexcept` is a promise to callers and to the compiler: "this will not fail by throwing", which allows faster choices elsewhere.

**Purpose and significance.** Exception-safe containers need to know whether moving an element can throw; when it cannot, they can move instead of copy during growth.

**Detailed explanation.** An **exception** is thrown with `throw`, unwinds the stack and is caught by a matching `catch`; destructors of local objects run during unwinding (this is what makes RAII work, topic 3). A function without `noexcept` may throw. If a `noexcept` function does throw, there is no unwinding guarantee and `std::terminate` ends the program, so `noexcept` is a promise you must keep. Destructors are implicitly `noexcept`. `noexcept(cond)` makes it conditional (used heavily in templates). The practical effect: `std::vector` growth uses `std::move_if_noexcept`: if the element's move constructor is `noexcept` it is used, otherwise the elements are **copied** so that an exception in the middle leaves the original vector intact (the strong exception guarantee). Marking move operations `noexcept` is therefore one of the most valuable uses (topic 4).

**Types and classifications.**

| Form | Meaning |
|---|---|
| `void f();` | may throw anything |
| `void f() noexcept;` | will not throw; throwing terminates |
| `void f() noexcept(expr);` | `noexcept` if `expr` is `true` |
| `noexcept(f(x))` | compile-time `bool`: is this call declared non-throwing? |

**Formulation.** Cost of growing a `std::vector` by `push_back` with doubling capacity from $1$: the number of element relocations over $n$ insertions is $1+2+4+\dots$ up to the last growth, i.e. less than $2n$, and each relocation is a move if the move constructor is `noexcept`, a copy otherwise. *Legend:* $n$ insertions. *Meaning:* total relocations are linear in $n$ (amortised $O(1)$ per insertion). *Reasoning:* geometric series. *Example:* five insertions relocate $1+2+4=7$ elements, which are $7$ moves with a `noexcept` move and $7$ copies with a throwing move (Section 5.4).

**Short example.**

```cpp
int never_throws(int x) noexcept { return x; }
static_assert(noexcept(never_throws(1)));   // true
```

**Visual representation.**

```mermaid
flowchart TD
    T["Element move during<br/>vector reallocation"] --> Q{"Move constructor<br/>noexcept?"}
    Q -- yes --> M["Move elements<br/>cheap"]
    Q -- no --> C["Copy elements<br/>strong exception guarantee"]
    M --> D["Old buffer destroyed"]
    C --> D
```

*Figure 16. `std::vector` chooses move or copy on reallocation depending on `noexcept` of the move constructor.*

**Practical relevance.** Performance-sensitive types (buffers, handles, strings) always declare their move operations `noexcept`; services use exceptions at boundaries but avoid them in hot paths.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 From source to executable

A build has four stages. (1) The **preprocessor** expands `#include`, `#define` and conditional directives and produces a translation unit. (2) The **compiler** parses it, checks types, applies overload resolution and generates assembly. (3) The **assembler** produces an object file with machine code plus a symbol table of defined and referenced names. (4) The **linker** joins the object files and libraries, resolving each referenced symbol to its definition, and produces the executable.

```mermaid
flowchart LR
    A["main.cpp"] --> P1["Preprocess"] --> C1["Compile"] --> O1["main.o"]
    B["mathutil.cpp"] --> P2["Preprocess"] --> C2["Compile"] --> O2["mathutil.o"]
    O1 --> L["Linker"]
    O2 --> L
    LIB["Libraries"] --> L
    L --> X["Executable"]
```

*Figure 3. Separate compilation: each source file is its own translation unit; only the linker sees the whole program.*

Errors identify the stage: a missing semicolon or undeclared name is a compile error; "undefined reference to `f`" or "multiple definition of `f`" is a link error; a crash or wrong answer is a run-time problem. The flags `-Wall -Wextra -pedantic` ask the compiler to diagnose suspicious constructs and are used for every program in these notes.

### 3.2 Storage duration and lifetime (preview)

Every object has a **storage duration**: *automatic* (local variables; created when execution reaches the declaration and destroyed at the end of the block, on the stack), *static* (globals, namespace-scope variables, `static` locals; live for the whole program), *thread* (`thread_local`) and *dynamic* (created with `new`, topic 3). Parameters and return values follow the same rules. Using an object outside its lifetime (returning a reference to a local, using a pointer after the block) is undefined behaviour. The distinction between *scope* (where a name is visible) and *lifetime* (when the object exists) explains why a `static` local keeps its value between calls while an ordinary local does not.

### 3.3 Evaluation order, sequencing and undefined behaviour

Precedence tells how an expression is grouped; it does **not** tell the order in which operands are evaluated. The standard defines a "sequenced before" relation. Operands of `&&`, `||`, `?:` and the comma operator are sequenced (left first); for `a << b` and `a >> b` the left operand is sequenced before the right (since C++17); in an assignment the right operand is evaluated before the left (C++17). **The evaluation order of function arguments, and of the operands of `+`, `*` and similar, is unspecified**, so `f(g(), h())` may call `h` first. Modifying a scalar twice, or modifying and reading it, without a sequencing relation between the accesses (as in `i + i++`) is **undefined behaviour**. The safe rule: modify a variable at most once per full expression and do not read it elsewhere in the same expression.

| Category | Meaning | Example |
|---|---|---|
| Well-defined | exactly one result | `7 / 2` is `3` |
| Implementation-defined | compiler chooses and documents | `sizeof(int)`, signedness of `char` |
| Unspecified | one of several valid results, no documentation needed | order of function-argument evaluation |
| Undefined | no requirements on the whole program | signed overflow, reading an uninitialised `int`, `i + i++` |

### 3.4 Overload resolution procedure

For a call `f(args)`: (1) gather all functions named `f` visible by ordinary and argument-dependent lookup; (2) keep the **viable** ones (right number of arguments after defaults, and each argument convertible); (3) rank each argument's conversion (exact, promotion, conversion); (4) choose the candidate that is at least as good for every argument and strictly better for at least one; (5) if none, or if several are tied, the call is ill-formed (error: no match or ambiguous).

```mermaid
flowchart TD
    A["Call f(args)"] --> B["Collect candidates<br/>by name lookup and ADL"]
    B --> C["Discard non-viable:<br/>wrong arity or no conversion"]
    C --> D{"Any viable?"}
    D -- no --> E["Error: no matching function"]
    D -- yes --> F["Rank each argument conversion:<br/>exact > promotion > conversion"]
    F --> G{"One candidate best<br/>for all arguments?"}
    G -- yes --> H["Call it"]
    G -- no --> I["Error: ambiguous call"]
```

*Figure 17. Overload resolution. Default arguments and templates take part as additional candidates; templates lose ties against non-templates.*

### 3.5 What a function call does

A call (1) evaluates the arguments and initialises the parameters (copy for by-value, binding for references), (2) pushes a stack frame with the return address and the callee's locals, (3) runs the body, (4) places the result in the return slot or a register and (5) pops the frame. The conventions (which registers carry arguments) are the platform's **calling convention** (the System V AMD64 ABI on Linux: the first six integer arguments in registers). A recursive call is the same mechanism, and a function pointer call differs only in that the target address is read from a variable. This is why deep recursion consumes stack and why the cost of a call is a handful of instructions, which inlining can remove.

### 3.6 Lambdas, closures and function objects

A lambda expression is syntactic sugar for defining a class with a call operator and constructing one object of it (Section 4.7). Each lambda expression has its own distinct closure type, even if two lambdas look identical, so lambdas are usually passed through templates (`std::sort`) or wrapped in `std::function`. A capture-less lambda can be converted to a function pointer because it has no state.

### 3.7 The compile-time and run-time spectrum

C++ lets the same function exist in both worlds. Work can happen at four moments: *preprocessing* (text), *compile time* (types, `constexpr`, templates), *link time* (symbol resolution, optional whole-program optimisation) and *run time*. Moving a computation earlier makes it free at run time but demands that all inputs be known earlier. `constexpr` arithmetic uses exactly the same semantics as run-time arithmetic, except that undefined behaviour is rejected.

### 3.8 Exceptions and the `noexcept` contract

When `throw` executes, the runtime searches the call stack outward for a matching `catch`, destroying the automatic objects of every frame it leaves (**stack unwinding**). A `noexcept` function boundary stops that search: an exception reaching it terminates the program. Hence `noexcept` can speed up code (the compiler need not generate unwinding tables for the call and containers may move), but it converts a recoverable error into a crash if the promise is broken, so it is placed on operations that genuinely cannot fail (swap, move, destructors, simple accessors).

### 3.9 Assumptions and boundary conditions

| Rule | Assumption | If it fails |
|---|---|---|
| Two's-complement integer ranges | 32-bit `int` | on other platforms sizes differ, use `<cstdint>` |
| `-1 < 1u` is false | usual arithmetic conversions | compilers warn with `-Wsign-compare` |
| Range-`for` visits every element | the container is not modified in the loop | iterator invalidation, undefined behaviour |
| Recursion terminates | base case reachable, finite stack | stack overflow |
| `constexpr` call evaluated at compile time | constant arguments in a constant context | silently evaluated at run time |
| `noexcept` function does not throw | promise kept | `std::terminate` |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Two's-complement integers: range, negation and wrap-around

**Statement.** An $n$-bit two's-complement integer with bits $b_{n-1}\dots b_0$ has value $v=-b_{n-1}2^{n-1}+\sum_{i=0}^{n-2}b_i2^i$; its range is $[-2^{n-1},\,2^{n-1}-1]$, negation is $-x=\,\sim x+1$, and arithmetic wraps modulo $2^n$.

**Symbols.** $n$ number of bits, $b_i\in\{0,1\}$ the bits, $\sim x$ the bitwise complement.

**Derivation.** *Range:* the minimum is when only the sign bit is set, $-2^{n-1}$; the maximum when all the lower bits are set and the sign bit is clear, $\sum_{i=0}^{n-2}2^i=2^{n-1}-1$ (geometric series). *Negation:* adding $x$ and its complement sets every bit, so as unsigned numbers $x+\sim x=2^n-1$; hence $\sim x+1\equiv-x\pmod{2^n}$, and since the representation of $-x$ is the residue of $-x$ modulo $2^n$, this bit pattern *is* $-x$. *Wrap-around:* hardware addition on $n$ bits discards the carry out of the top bit, which computes the sum modulo $2^n$; reading the same pattern as unsigned gives a value in $[0,2^n)$.

**Interpretation.** For $n=32$: $[-2147483648,\,2147483647]$ and $-1$ has all $32$ bits set, i.e. $2^{32}-1=4294967295$ as `unsigned`. Unsigned arithmetic wraps by definition (a defined feature), while signed overflow is undefined in C++ (the compiler may assume it does not happen), so $\mathrm{INT\_MAX}+1$ is not guaranteed to give $\mathrm{INT\_MIN}$.

### 4.2 The usual arithmetic conversions and why `-1 < 1u` is false

**Statement.** In `-1 < u` with `unsigned u = 1`, the `int` operand is converted to `unsigned`, so the comparison is $2^{32}-1<1$, which is false.

**Derivation.** Both operands have rank at least that of `int`, so no promotion changes them. They differ in signedness and the unsigned operand's rank equals the signed one's, so by the rules in Section 2.7 the signed operand is converted to the unsigned type. Conversion to an unsigned type of $n=32$ bits maps $v\mapsto v\bmod2^{32}$ (Section 2.7), thus $-1\mapsto 2^{32}-1=4294967295$. The comparison $4294967295<1$ is false.

**Interpretation.** The value changes because the conversion is arithmetic modulo $2^n$, not a bit-for-bit reinterpretation of meaning. The program in Section 5.1 prints `10` for `(-1 < 1)` and `(-1 < u)`. The same rule explains why `std::size_t` loop counters that go below zero wrap to huge values.

### 4.3 Floating-point representation, machine epsilon and rounding error

**Statement.** An IEEE 754 binary64 `double` has $53$ significand bits, so numbers are spaced by a relative gap of about $2^{-52}\approx2.22\times10^{-16}$ (machine epsilon), most decimal fractions such as $0.1$ are not exactly representable, and floating-point addition is not associative.

**Derivation.** A normalised value is $\pm(1.f)_2\times2^e$ with a $52$-bit fraction $f$ (the leading $1$ is implicit). Adjacent values near $1$ differ by the last bit, $2^{-52}$, which defines $\varepsilon$; rounding to the nearest value gives a relative error of at most $\varepsilon/2=2^{-53}$ per operation. Now $0.1=\frac1{10}$; in binary $\frac1{10}=0.0\overline{0011}_2$ repeats forever, so no finite fraction equals it and the stored value is the nearest representable number, slightly different from $0.1$; the sum of the stored $0.1$ and $0.2$ rounds to a value one unit in the last place above the stored $0.3$, which is why `0.1 + 0.2 == 0.3` is false. For associativity: with $x=10^{16}$, $y=-10^{16}$, $z=1$, near $10^{16}$ the spacing is $2$, so $y+z=-9999999999999999$ is not representable and rounds to $-10^{16}$; then $x+(y+z)=0$ while $(x+y)+z=1$. Similarly integers above $2^{53}$ are no longer all representable, so $2^{53}+1$ rounds back to $2^{53}$; for `float` the limit is $2^{24}=16777216$.

**Interpretation.** Compare floating-point numbers with a relative tolerance, never with `==`, and do not expect results to be independent of the order of summation. Section 5.5 prints these effects.

### 4.4 Cost of recursion: Hanoi, Fibonacci and Euclid

**Hanoi.** *Claim:* $T(n)=2^n-1$ for $T(n)=2T(n-1)+1$, $T(0)=0$. *Proof by induction:* $T(0)=0=2^0-1$. If $T(n-1)=2^{n-1}-1$, then $T(n)=2(2^{n-1}-1)+1=2^n-1$. The recursion moves $n-1$ disks aside, moves the largest one, and moves $n-1$ disks back, which is where the recurrence comes from.

**Fibonacci calls.** *Claim:* $C(n)=2F_{n+1}-1$ for $C(n)=C(n-1)+C(n-2)+1$, $C(0)=C(1)=1$, with $F_1=F_2=1$. *Proof:* $C(0)=1=2F_1-1$; $C(1)=1=2F_2-1$. If true for $n-1$ and $n-2$, then $C(n)=(2F_n-1)+(2F_{n-1}-1)+1=2(F_n+F_{n-1})-1=2F_{n+1}-1$. Since $F_k\approx\varphi^k/\sqrt5$ with $\varphi=(1+\sqrt5)/2\approx1.618$, the number of calls grows exponentially, as $\Theta(\varphi^n)$. For $n=20$: $F_{21}=10946$, so $C(20)=21891$ calls, exactly what Section 5.3 counts. A memoised or iterative version makes $n+1$ calls or $n$ loop steps.

**Euclid's algorithm.** $\gcd(a,b)=\gcd(b,\,a\bmod b)$ because any common divisor of $a$ and $b$ divides $a-qb=a\bmod b$ (with $q=\lfloor a/b\rfloor$), and conversely any common divisor of $b$ and $a\bmod b$ divides $a=qb+(a\bmod b)$; the two pairs have the same set of common divisors. The recursion terminates because the second argument strictly decreases ($a\bmod b<b$) and is non-negative. The number of steps is $O(\log b)$ (Lame's theorem, worst case consecutive Fibonacci numbers).

**Stack depth.** `fact(n)` has depth $n$; if a frame needs $s$ bytes and the stack has $S$ bytes, the maximum depth is about $S/s$ (for example $8\,\text{MiB}/48\,\text{B}\approx1.7\times10^5$), an estimate that varies by compiler and optimisation.

**Interpretation.** Cost analysis of a recursion is a recurrence; closed forms by induction tell which recursions are practical.

### 4.5 Integer division and remainder

**Statement.** In C++ (since C++11) `a / b` truncates toward zero and `a % b` is defined by $a\%b=a-(a/b)\cdot b$, so $(a/b)\cdot b+a\%b=a$ for $b\ne0$, and the remainder has the sign of the dividend.

**Derivation.** Truncation toward zero means $a/b=\operatorname{sign}\cdot\lfloor|a|/|b|\rfloor$. The identity is the *definition* of `%`. Consequently, the sign of $a\%b$ equals the sign of $a$: with $|a/b|\cdot|b|\le|a|$, the leftover $a-(a/b)b$ has the same sign as $a$ and magnitude below $|b|$. Examples from Section 5.2: $7/2=3$, $7\%2=1$; $-7/2=-3$, $-7\%2=-1$; $7/{-2}=-3$, $7\%{-2}=1$; $-7/{-2}=3$, $-7\%{-2}=-1$. Division by zero and $\mathrm{INT\_MIN}/-1$ are undefined.

**Interpretation.** `%` is not the mathematical modulo for negative numbers; to get a non-negative residue use `((a % m) + m) % m`.

### 4.6 Short-circuit evaluation and operator grouping

**Statement.** For `A && B`, $B$ is evaluated only if $A$ is true; for `A || B`, only if $A$ is false; and these operators introduce a sequencing point after $A$.

**Derivation.** By definition `A && B` is $A\wedge B$ evaluated lazily: if $A$ is false the value is false whatever $B$ is, so $B$ is skipped; the dual argument holds for `||`. In Section 5.2, `probe(false) && probe(true)` calls `probe` once and `probe(true) || probe(false)` once, so `calls = 2` and the values are `0` and `1`. This makes guards such as `p != nullptr && p->ok()` and `i < n && v[i] == x` safe. Grouping, by contrast, is fixed by the grammar: `a == b & c` parses as `(a == b) & c` because `==` is at a higher level than `&`.

**Interpretation.** Order the conditions cheapest-and-safest first, and never rely on side effects in the skipped operand.

### 4.7 A lambda is a class with `operator()`

**Statement.** `[k](int y) { return k + y; }` is equivalent to the class

```text
class Closure {
public:
    explicit Closure(int k) : k_(k) {}
    int operator()(int y) const { return k_ + y; }
private:
    int k_;
};
```

and the expression constructs `Closure(k)`.

**Derivation.** The language specification defines a closure type as a unique unnamed non-union class type with a public inline call operator; each by-copy capture becomes a non-static data member initialised when the lambda expression is evaluated; the call operator is `const` unless `mutable` is written; a lambda without captures also has a conversion to a function pointer. This is why `sizeof` of the closure and of the hand-written `AddK` are both $4$ in Section 5.5, why the captured value is fixed at creation, and why a `mutable` lambda can change *its own copy* of `n` (the counter returns $3$ on its third call) but not the original.

**Interpretation.** Anything you can say about function objects (copying, passing, storing in `std::function`) applies to lambdas.

### 4.8 `constexpr` evaluation as a pure-function model

**Statement.** A constant expression is evaluated by the compiler as an abstract machine without I/O or undefined behaviour; therefore the value of a `constexpr` call depends only on its arguments.

**Derivation.** The compiler interprets the function body with the same semantics as at run time but must be able to complete the evaluation to a value: no reading of non-constant objects, no `throw` that executes on the evaluated path, no operation with undefined behaviour (integer overflow, out-of-bounds access, null dereference). If evaluation meets any of these, the expression is not a constant expression, and in a context that needs a constant, the program is ill-formed (compile error). Because the result depends only on the inputs, the compiler can compute it once and substitute it. For example `fact(21)` as a `constexpr long long` would overflow ($21!>2^{63}-1$), so the compiler rejects it, whereas the same call at run time silently overflows.

**Interpretation.** `constexpr` evaluation is deterministic and checked, so it is a strong test for arithmetic code (a form of compile-time unit test).

---


## 5. Executable Models (C++)

All programs are complete, were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13, x86-64 Linux, no warnings except where a pragma is shown) and run; the outputs below are the real captured outputs. Sizes in Section 5.1 are platform dependent.

### 5.1 Preprocessor, namespaces, types, literals, conversions and formatting

**Pseudocode.**

```text
print __cplusplus; compare SQUARE_BAD(a+1) with SQUARE_OK(a+1)
call functions through a namespace and a namespace alias
shadow a global by a local; reach the global with ::
print sizeof of each fundamental type; INT_MAX, INT_MIN
write literals in binary, hex, octal, digit-separated, raw string
compare -1 < 1 and -1 < 1u; 7/2, 7/2.0, -7/2, -7%3
truncate 3.99; wrap 300 into unsigned char; deduce auto from 5/2.0f
format with setprecision, setw, left; parse "12 3.5 hello"
```

```cpp
// Program 1: preprocessor, namespaces, types, literals,
// conversions
#include <climits>
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>

#define SQUARE_BAD(x) x* x
#define SQUARE_OK(x) ((x) * (x))

namespace geometry {
constexpr double kPi = 3.14159;
inline double area(double r) {
    return kPi * r * r;
}
namespace detail {
inline int secret() {
    return 42;
}
}  // namespace detail
}  // namespace geometry

int counter = 100;  // global (namespace) scope

int main() {
    std::cout << "__cplusplus = " << __cplusplus << '\n';
    // macros versus functions
    int a = 3;
    std::cout << SQUARE_BAD(a + 1) << ' ' << SQUARE_OK(a + 1)
              << '\n';
    // namespaces and scope
    namespace gd = geometry::detail;
    std::cout << geometry::area(2.0) << ' ' << gd::secret()
              << '\n';
    int counter = 1;  // shadows the global
    std::cout << counter << ' ' << ::counter << '\n';
    {
        int counter = 2;
        std::cout << counter << '\n';
    }
    // fundamental types and limits
    std::cout << sizeof(char) << sizeof(short) << sizeof(int)
              << sizeof(long) << sizeof(long long) << ' '
              << sizeof(float) << sizeof(double) << '\n';
    std::cout << INT_MAX << ' ' << INT_MIN << ' '
              << std::numeric_limits<std::uint8_t>::max() + 0
              << '\n';
    // literals
    int b = 0b1010'1010, h = 0xFF, o = 017;
    long long big = 1'000'000'000'000LL;
    std::string raw = R"(C:\temp\new)";
    std::cout << b << ' ' << h << ' ' << o << ' ' << big << ' '
              << raw << '\n';
    // conversions
    unsigned u = 1;
#pragma GCC diagnostic ignored "-Wsign-compare"  // the lesson
    std::cout << (-1 < 1) << (-1 < u) << ' ';
    std::cout << 7 / 2 << ' ' << 7 / 2.0 << ' ' << -7 / 2 << ' '
              << -7 % 3 << '\n';
    double d = 3.99;
    int t = static_cast<int>(d);
    unsigned char c = static_cast<unsigned char>(300);
    std::cout << t << ' ' << +c << ' ' << (char)('A' + 2) << '\n';
    // brace initialisation rejects narrowing; auto deduces
    auto x = 5 / 2.0f;
    std::cout << x << ' ' << sizeof(x) << '\n';
    // formatted output and parsing from a stream
    std::cout << std::fixed << std::setprecision(3) << 2.0 / 3
              << std::setw(8) << 42 << '|' << std::left
              << std::setw(6) << "ab" << "|\n";
    std::istringstream in("12 3.5 hello");
    int i;
    double v;
    std::string w;
    in >> i >> v >> w;
    std::cout << i + 1 << ' ' << v * 2 << ' ' << w << '\n';
    return 0;
}
```

*Output:*

```text
__cplusplus = 202002
7 16
12.5664 42
1 100
2
12488 48
2147483647 -2147483648 255
170 255 15 1000000000000 C:\temp\new
10 3 3.5 -3 -1
3 44 C
2.5 4
0.667      42|ab    |
13 7.000 hello
```

**Reading the output.** `__cplusplus` is `202002`. The macro `SQUARE_BAD(a + 1)` with $a=3$ gives $7$ (`3 + 1 * 3 + 1`) and `SQUARE_OK` gives $16$. `area(2.0)` is $3.14159\times4=12.5664$. The three `counter` lines show the function-level variable `1`, the global `100` reached with `::`, and the inner block variable `2`. The sizes `1 2 4 8 8` and `4 8` are those of this LP64 platform. `-1 < 1` prints `1` and `-1 < u` prints `0`: the signed operand became $2^{32}-1$. `7/2=3`, `7/2.0=3.5`, `-7/2=-3`, `-7%3=-1`. `static_cast<int>(3.99)` is `3`; `300` as `unsigned char` is `44`; `5/2.0f` is a `float` ($4$ bytes) equal to `2.5`. The stream shows `0.667`, then `42` right-aligned in a field of $8$, and `ab` left-aligned in a field of $6$. Parsing `"12 3.5 hello"` gives $13$, $7$ and `hello`.

**Complexity.** All operations are $O(1)$ except printing and parsing, which are linear in the text length. **Edge cases:** extracting a non-number into an `int` sets `failbit`; `numeric_limits<uint8_t>::max()` is a `char` type for printing, so `+ 0` promotes it to `int`; the `#pragma` suppresses a warning that is the very lesson of that line.

### 5.2 Operators, conditionals and loops

**Pseudocode.**

```text
for each (a, b) in {7,-7} x {2,-2}: print a/b and a%b
bitwise and, or, xor, not (masked), shift left, shift right
test a flag with & inside parentheses; evaluate 1 + 2*3 % 4
post-increment versus pre-increment; short-circuit call counter
if with initialiser on a map; switch with grouped cases, fallthrough
while (Collatz steps from 27), do-while, break/continue, range-for
range-for by reference to modify; structured bindings on a map
```

```cpp
// Program 2: operators, conditionals, loops
#include <iostream>
#include <map>
#include <string>
#include <vector>

int calls = 0;
bool probe(bool v) {
    ++calls;
    return v;
}

int main() {
    // integer division and modulo: (a/b)*b + a%b == a
    for (int a : {7, -7}) {
        for (int b : {2, -2}) {
            std::cout << a << '/' << b << '=' << a / b << " r "
                      << a % b << "  ";
        }
    }
    std::cout << '\n';
    // bitwise operators and shifts
    unsigned x = 0b1100, y = 0b1010;
    std::cout << (x & y) << ' ' << (x | y) << ' ' << (x ^ y)
              << ' ' << (~x & 0xF) << ' ' << (x << 2) << ' '
              << (x >> 2) << '\n';
    // precedence: == binds tighter than &
    unsigned flags = 0b0100;
    std::cout << (flags & 0b0100 ? "set" : "clear") << ' '
              << ((flags & 0b0100) == 0b0100) << ' '
              << (1 + 2 * 3 % 4) << ' ' << (10 - 4 - 3) << '\n';
    // pre/post increment
    int i = 5;
    int j = i++ + 10;
    int k = ++i + 10;
    std::cout << i << ' ' << j << ' ' << k << '\n';
    // short-circuit evaluation
    bool r1 = probe(false) && probe(true);
    bool r2 = probe(true) || probe(false);
    std::cout << r1 << r2 << " calls=" << calls << '\n';
    // if with initialiser, switch with fallthrough
    std::map<std::string, int> stock{{"pen", 3}, {"ink", 0}};
    if (auto it = stock.find("pen");
        it != stock.end() && it->second)
        std::cout << "pen in stock: " << it->second << '\n';
    for (int grade : {95, 85, 72, 40}) {
        switch (grade / 10) {
            case 10:
            case 9:
                std::cout << "A ";
                break;
            case 8:
                std::cout << "B ";
                break;
            case 7:
                std::cout << "C ";
                [[fallthrough]];
            default:
                std::cout << "(review) ";
        }
    }
    std::cout << '\n';
    // loops: while, do-while, for, range-for, break/continue
    int n = 27, steps = 0;
    while (n != 1) {
        n = (n % 2 == 0) ? n / 2 : 3 * n + 1;
        ++steps;
    }
    int m = 0;
    do {
        ++m;
    } while (m * m < 50);
    std::cout << steps << ' ' << m << '\n';
    std::vector<int> v{3, 8, 1, 9, 4};
    int sum = 0;
    for (int e : v) {
        if (e % 2 == 0)
            continue;
        if (e > 8)
            break;
        sum += e;
    }
    std::cout << sum << '\n';
    for (auto& e : v)
        e *= 2;  // modifies the elements
    for (auto [key, val] : stock)
        std::cout << key << '=' << val << ' ';
    for (const auto& e : v)
        std::cout << e << ' ';
    std::cout << '\n';
    return 0;
}
```

*Output:*

```text
7/2=3 r 1  7/-2=-3 r 1  -7/2=-3 r -1  -7/-2=3 r -1  
8 14 6 3 48 3
set 1 3 3
7 15 17
01 calls=2
pen in stock: 3
A B C (review) (review) 
111 8
4
ink=0 pen=3 6 16 2 18 8 
```

**Reading the output.** The four division pairs show truncation toward zero and a remainder that follows the dividend's sign: `7/2=3 r 1`, `7/-2=-3 r 1`, `-7/2=-3 r -1`, `-7/-2=3 r -1`. With $x=1100_2=12$ and $y=1010_2=10$: `&` gives $8$, `|` $14$, `^` $6$, `~x & 0xF` $3$, `x << 2` $48$ and `x >> 2` $3$. The flag test prints `set 1`, `1 + 2 * 3 % 4` is $3$ and `10 - 4 - 3` is $3$. With `i = 5`: `j = i++ + 10` leaves `j = 15` and `i = 6`; then `k = ++i + 10` gives `i = 7`, `k = 17`; the line `7 15 17` confirms it. `probe(false) && probe(true)` and `probe(true) || probe(false)` call `probe` once each (`calls=2`) and yield `0` and `1`. The grades $95,85,72,40$ print `A B C (review) (review)`. The Collatz sequence from $27$ takes $111$ steps; the `do`/`while` stops at $m=8$ because $8^2=64\ge50$. The `continue`/`break` loop sums $3+1=4$ (it skips $8$ and breaks at $9$). After doubling, the vector prints `6 16 2 18 8` preceded by the map in key order (`ink=0 pen=3`).

**Complexity.** Collatz and the loops are $O(\text{iterations})$; the map lookup is $O(\log n)$. **Edge cases:** `[[fallthrough]]` silences the intended-fallthrough warning; dividing by zero and `INT_MIN / -1` are undefined and are not tested; the order of the two operands of `+` in `i++ + 10` is irrelevant only because `i` is not otherwise used in that expression.

### 5.3 Functions, recursion, function pointers and lambdas

**Pseudocode.**

```text
overloads area(int), area(int,int), area(double); defaults in greet
by_value and by_ref modify a copy and the original; total(const&)
fact(n) = n * fact(n-1); fib(n) = fib(n-1) + fib(n-2)
hanoi(n, a, b, c) = hanoi(n-1, a, c, b) + 1 + hanoi(n-1, b, a, c)
gcd(a, b) = gcd(b, a % b) until b = 0; count calls of fib(20)
function pointer to add/mul; vector of function pointers
lambdas: capture by value, by reference, init-capture counter
generic lambda; sort with a comparator lambda; std::function
```

```cpp
// Program 3: functions, recursion, function pointers, lambdas
#include <algorithm>
#include <functional>
#include <iostream>
#include <string>
#include <vector>

// overloading and default arguments
int area(int s) {
    return s * s;
}
int area(int w, int h) {
    return w * h;
}
double area(double r) {
    return 3.0 * r * r;
}
std::string greet(const std::string& name, int times = 2,
                  char punct = '!') {
    std::string out;
    for (int i = 0; i < times; ++i)
        out += "hi " + name + punct + ' ';
    return out;
}

// parameter passing
void by_value(int x) {
    x = 99;
    std::cout << "in:" << x << ' ';
}
void by_ref(int& x) {
    x = 99;
}
int total(const std::vector<int>& v) {
    int s = 0;
    for (int e : v)
        s += e;
    return s;
}

// recursion
long long fact(int n) {
    return n <= 1 ? 1 : n * fact(n - 1);
}
int fib(int n) {
    return n < 2 ? n : fib(n - 1) + fib(n - 2);
}
int hanoi(int n, char a, char b, char c) {  // moves from a to c
    if (n == 0)
        return 0;
    return hanoi(n - 1, a, c, b) + 1 + hanoi(n - 1, b, a, c);
}
int gcd(int a, int b) {
    return b == 0 ? a : gcd(b, a % b);
}
int fib_calls = 0;
int fib_counted(int n) {
    ++fib_calls;
    return n < 2 ? n : fib_counted(n - 1) + fib_counted(n - 2);
}

// function pointers
int add(int a, int b) {
    return a + b;
}
int mul(int a, int b) {
    return a * b;
}
int apply(int (*op)(int, int), int a, int b) {
    return op(a, b);
}

int main() {
    std::cout << area(3) << ' ' << area(3, 4) << ' ' << area(2.0)
              << '\n';
    std::cout << greet("Ann") << '|' << greet("Bo", 1, '?')
              << '\n';
    int p = 1, q = 1;
    by_value(p);
    by_ref(q);
    std::cout << p << ' ' << q << ' ' << total({1, 2, 3, 4})
              << '\n';
    std::cout << fact(10) << ' ' << fib(15) << ' '
              << hanoi(5, 'A', 'B', 'C') << ' ' << gcd(84, 36)
              << '\n';
    fib_counted(20);
    std::cout << "fib(20) calls: " << fib_calls << '\n';
    // function pointers
    int (*op)(int, int) = add;
    std::cout << op(3, 4) << ' ' << apply(mul, 3, 4) << ' ';
    std::vector<int (*)(int, int)> table{add, mul};
    for (auto f : table)
        std::cout << f(5, 6) << ' ';
    std::cout << '\n';
    // lambdas and captures
    int base = 10;
    auto by_val = [base](int x) { return x + base; };
    auto by_ref = [&base](int x) { return x + base; };
    base = 100;
    std::cout << by_val(1) << ' ' << by_ref(1) << ' ';
    auto counter = [n = 0]() mutable { return ++n; };
    counter();
    counter();
    std::cout << counter() << ' ';
    auto sq = [](auto x) { return x * x; };  // generic lambda
    std::cout << sq(7) << ' ' << sq(1.5) << '\n';
    std::vector<std::string> w{"pear", "fig", "banana", "kiwi"};
    std::sort(
        w.begin(), w.end(), [](const auto& a, const auto& b) {
            return a.size() != b.size() ? a.size() < b.size()
                                        : a < b;
        });
    for (const auto& s : w)
        std::cout << s << ' ';
    std::function<int(int)> twice = [&](int x) { return 2 * x; };
    std::cout << twice(21) << '\n';
    return 0;
}
```

*Output:*

```text
9 12 12
hi Ann! hi Ann! |hi Bo? 
in:99 1 99 10
3628800 610 31 12
fib(20) calls: 21891
7 12 11 30 
11 101 3 49 2.25
fig kiwi pear banana 42
```

**Reading the output.** `area(3)`, `area(3,4)` and `area(2.0)` choose the overloads by argument types: $9$, $12$ and $12$. `greet("Ann")` uses both defaults (twice, `!`) and `greet("Bo",1,'?')` overrides them. The by-value function changes only its copy (`in:99` is printed inside, but `p` stays `1`), while the by-reference version changes `q` to `99`. $10!=3628800$, $\text{fib}(15)=610$, $\text{hanoi}(5)=31=2^5-1$ and $\gcd(84,36)=12$. The naive `fib(20)` makes $21891=2F_{21}-1$ calls (Section 4.4). Function pointers give `7` for `add(3,4)`, `12` for `apply(mul,3,4)` and `11 30` through the table. The lambda that copied `base` returns $11$ and the one that referenced it returns $101$; the mutable init-capture counter returns $3$ on its third call; the generic lambda gives `49` for an `int` and `2.25` for a `double`. The comparator sorts by length then alphabetically (`fig kiwi pear banana`); the `std::function` returns `42`.

**Complexity.** `fact` and `gcd` use $O(n)$ and $O(\log b)$ time and stack; `fib` makes exponentially many calls, $\Theta(\varphi^n)$; `hanoi` makes $2^n-1$ moves; the sort is $O(n\log n)$. **Edge cases:** `fact(21)` overflows `long long` (undefined for signed overflow); a negative or large `n` would recurse without a base case reached for `fact`'s `n <= 1` test only for small values; default arguments appear only in the declaration.

### 5.4 `constexpr`, `consteval` and `noexcept`

**Pseudocode.**

```text
constexpr fact(n): loop product; consteval square(x)
make_table() fills an array with 0! .. 5! at compile time
static_assert checks the table and fact(10)
twice(21) at compile time; twice(runtime) at run time
noexcept operator on a throwing and a non-throwing function
vector growth to 5 elements for two element types:
  noexcept move constructor versus move constructor that may throw
count copies and moves
```

```cpp
// Program 4: constexpr, consteval, noexcept
#include <array>
#include <iostream>
#include <type_traits>
#include <utility>
#include <vector>

constexpr long long fact(int n) {
    long long r = 1;
    for (int i = 2; i <= n; ++i)
        r *= i;
    return r;
}
consteval int square(int x) {
    return x * x;
}
constexpr int twice(int x) {
    return 2 * x;
}

constexpr std::array<int, 6> make_table() {
    std::array<int, 6> t{};
    for (int i = 0; i < 6; ++i)
        t[i] = static_cast<int>(fact(i));
    return t;
}
constexpr auto kTable = make_table();
static_assert(kTable[5] == 120, "table built at compile time");
static_assert(fact(10) == 3628800);

int might_throw(int x) {
    return x;
}
int never_throws(int x) noexcept {
    return x;
}

struct Loud {  // counts copies and moves during vector growth
    static inline int copies = 0, moves = 0;
    Loud() = default;
    Loud(const Loud&) { ++copies; }
    Loud(Loud&&) noexcept { ++moves; }
};
struct Careful {  // same, but the move constructor may throw
    static inline int copies = 0, moves = 0;
    Careful() = default;
    Careful(const Careful&) { ++copies; }
    Careful(Careful&&) { ++moves; }  // not noexcept
};

template <class T>
void grow(int n) {
    std::vector<T> v;
    for (int i = 0; i < n; ++i)
        v.emplace_back();
}

int main() {
    constexpr int a = twice(21);  // compile time
    int runtime = 5;
    int b = twice(runtime);       // run time is allowed
    constexpr int c = square(7);  // consteval: compile time
    std::cout << a << ' ' << b << ' ' << c << ' ' << kTable[4]
              << '\n';
    std::cout << std::is_same_v<decltype(kTable),
                                const std::array<int, 6>> << ' '
              << noexcept(might_throw(1))
              << noexcept(never_throws(1)) << ' '
              << noexcept(1 + 2) << '\n';
    grow<Loud>(5);
    grow<Careful>(5);
    std::cout << "noexcept move: copies=" << Loud::copies
              << " moves=" << Loud::moves << '\n';
    std::cout << "throwing move: copies=" << Careful::copies
              << " moves=" << Careful::moves << '\n';
    return 0;
}
```

*Output:*

```text
42 10 49 24
1 01 1
noexcept move: copies=0 moves=7
throwing move: copies=7 moves=0
```

**Reading the output.** `twice(21)` is `42` (compile time), `twice(runtime)` is `10` (run time), `square(7)` is `49` and `kTable[4]` is $4!=24$. The type of `kTable` is `const std::array<int, 6>` (`1`). The `noexcept` operator reports `0` for `might_throw(1)`, `1` for `never_throws(1)` and `1` for `1 + 2`. Growing a vector to five elements relocates $1+2+4=7$ elements: $7$ moves and $0$ copies when the move constructor is `noexcept`, but $7$ copies and $0$ moves when it is not, which is `std::move_if_noexcept` at work.

**Complexity.** The table costs nothing at run time; vector growth is amortised $O(1)$ per `emplace_back`. **Edge cases:** the exact growth factor and relocation counts are implementation-specific (libstdc++ doubles; the numbers above are for GCC 13); `static_assert(kTable[5] == 120)` would turn a wrong table into a compile error.

### 5.5 Floating-point behaviour and the closure class

**Pseudocode.**

```text
print 0.1 + 0.2 with 17 digits; compare with == and with a tolerance
print machine epsilon of double and float
test 1 + 1e-16 == 1 and 1 + 2.3e-16 == 1
test float 2^24 + 1 == 2^24 and double 2^53 + 1 == 2^53
sum (1e16 + -1e16) + 1 versus 1e16 + (-1e16 + 1)
print 1/0.0 and NaN comparisons
compare a lambda [k](int y) with a hand-written class AddK
```

```cpp
// Program 5: floating point and what a lambda really is
#include <cmath>
#include <iomanip>
#include <iostream>
#include <limits>

// the closure type of [k](int y) { return k + y; } written by
// hand
class AddK {
  public:
    explicit AddK(int k) : k_(k) {}
    int operator()(int y) const { return k_ + y; }

  private:
    int k_;
};

bool nearly_equal(double a, double b, double rel = 1e-9) {
    return std::fabs(a - b) <=
           rel * std::fmax(std::fabs(a), std::fabs(b));
}

int main() {
    std::cout << std::setprecision(17);
    double s = 0.1 + 0.2;
    std::cout << s << ' ' << (s == 0.3) << ' '
              << nearly_equal(s, 0.3) << '\n';
    std::cout << std::numeric_limits<double>::epsilon() << ' '
              << std::numeric_limits<float>::epsilon() << '\n';
    std::cout << (1.0 + 1e-16 == 1.0) << (1.0 + 2.3e-16 == 1.0)
              << '\n';
    float f = 16777216.0f;  // 2^24: float integers end here
    std::cout << (f + 1.0f == f) << ' ';
    double big = 9007199254740992.0;  // 2^53
    std::cout << (big + 1.0 == big) << '\n';
    // addition is not associative
    double x = 1e16, y = -1e16, z = 1.0;
    std::cout << (x + y) + z << ' ' << x + (y + z) << '\n';
    // special values
    double inf = 1.0 / 0.0, nan = std::nan("");
    std::cout << inf << ' ' << (nan == nan) << ' '
              << std::isnan(nan) << '\n';
    // lambda versus hand-written function object
    int k = 5;
    auto lam = [k](int y) { return k + y; };
    AddK obj(k);
    std::cout << lam(3) << ' ' << obj(3) << ' ' << sizeof(lam)
              << ' ' << sizeof(obj) << '\n';
    return 0;
}
```

*Output:*

```text
0.30000000000000004 0 1
2.2204460492503131e-16 1.1920928955078125e-07
10
1 1
1 0
inf 0 1
8 8 4 4
```

**Reading the output.** `0.1 + 0.2` is `0.30000000000000004` and differs from `0.3` under `==` but passes a relative-tolerance test. Machine epsilon is `2.2204460492503131e-16` for `double` and `1.1920928955078125e-07` for `float`. `1 + 1e-16 == 1` is true (the increment is below $\varepsilon/2$) while `1 + 2.3e-16 == 1` is false (`10`). At $2^{24}$ for `float` and $2^{53}$ for `double`, adding `1` changes nothing (`1 1`). The sum is not associative: $(10^{16}-10^{16})+1=1$ but $10^{16}+(-10^{16}+1)=0$. `1.0/0.0` is `inf` and a NaN is unequal to itself (`0`) but `isnan` detects it (`1`). The lambda and the function object both return `8` and both have size `4`.

**Complexity.** All $O(1)$. **Edge cases:** `1.0 / 0.0` is well defined only under IEEE 754 (it is formally undefined by the C++ standard, GCC gives `inf`); use `std::numeric_limits<double>::infinity()` when you need it intentionally.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: What does the compiler do with a mixed expression?

**Problem.** Predict and explain the value and type of each: (a) `double avg1 = (7 + 8) / 2;` (b) `double avg2 = (7 + 8) / 2.0;` (c) `int pct = 0.29 * 100;` and the rounded alternative, (d) `auto u8 = static_cast<unsigned char>(200 + 100);` (e) `char c = 'a' + 25;` (f) `long long big = 1'000'000LL * 1'000'000;`.

**Given.** Standard conversion rules of Section 2.7.

**Required.** The final values.

**Approach.** Find the type of every sub-expression first, then evaluate with that type's arithmetic, and only then apply the conversion on assignment.

**Solution.**

1. (a) `7 + 8` is an `int` ($15$); `15 / 2` is an *integer* division: $7$. Only then is $7$ converted to `double`: `7.0`. The `double` on the left does not make the division floating-point.
2. (b) `2.0` is a `double`, so `15` is converted to `15.0` and the division is $7.5$.
3. (c) `0.29 * 100` is a `double`. The nearest `double` to $0.29$ is slightly below it, so the product is $28.999999999999996$, and converting to `int` truncates toward zero to $28$, not $29$. `std::lround(scaled)` rounds to the nearest integer and gives $29$.
4. (d) $200+100=300$ is an `int`; converting to `unsigned char` takes $300\bmod256=44$.
5. (e) `'a'` is promoted to `int` ($97$), $97+25=122$, which is `'z'` when stored as `char`.
6. (f) Because one operand is `long long`, the product is computed in `long long`: $10^{12}$. Without the `LL` suffixes, `1'000'000 * 1'000'000` would be an `int` multiplication that overflows (undefined behaviour).

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>

int main() {
    double avg1 = (7 + 8) / 2;
    double avg2 = (7 + 8) / 2.0;
    double scaled = 0.29 * 100;
    int pct = static_cast<int>(scaled);
    long pct_ok = std::lround(scaled);
    auto u8 = static_cast<unsigned char>(200 + 100);
    char c = 'a' + 25;
    long long big = 1'000'000LL * 1'000'000;
    std::cout << avg1 << ' ' << avg2 << '\n';
    std::cout << std::setprecision(17) << scaled << ' ' << pct
              << ' ' << pct_ok << '\n';
    std::cout << +u8 << ' ' << c << ' ' << big << '\n';
    return 0;
}
```

*Output:*

```text
7 7.5
28.999999999999996 28 29
44 z 1000000000000
```

**Interpretation.** Types flow bottom-up through an expression; the type on the left of `=` never influences how the right side is computed. Prefer `std::lround` over truncation when rounding is intended, and keep monetary values in integer minor units (topic 25).

### Worked Example 2: Expanding a macro and walking a precedence parse

**Problem.** With `int a = 3;` evaluate `SQUARE_BAD(a + 1)` and `SQUARE_OK(a + 1)` where `#define SQUARE_BAD(x) x * x` and `#define SQUARE_OK(x) ((x) * (x))`; then evaluate `int r = 2 + 3 * 4 % 5 - 1;`.

**Solution.** The preprocessor substitutes text. `SQUARE_BAD(a + 1)` becomes `a + 1 * a + 1`; with `*` before `+` this is $3+(1\cdot3)+1=7$. `SQUARE_OK(a + 1)` becomes `((a + 1) * (a + 1))` $=4\cdot4=16$. For the second expression, `*` and `%` have equal precedence and group left to right: $3\cdot4=12$, then $12\%5=2$; then the additions and subtractions left to right: $2+2-1=3$. The program of Section 5.1 prints `7 16`.

**Interpretation.** Macro arguments are not evaluated first; they are pasted. A `constexpr int square(int x)` gives $16$ without any parentheses.

### Worked Example 3: Tracing recursion and the call stack

**Problem.** Trace `gcd(84, 36)` and `fact(4)`, and say how many stack frames are live at the deepest point.

**Solution.** `gcd(84, 36)`: $84\%36=12$, so call `gcd(36, 12)`; $36\%12=0$, so call `gcd(12, 0)`; the base case `b == 0` returns $12$ (three calls, three frames at the deepest point; since each call is a tail call a compiler can optimise it into a loop). `fact(4)`: the calls `fact(4)`, `fact(3)`, `fact(2)`, `fact(1)` are pushed ($4$ frames deep); `fact(1)` returns $1$, then the multiplications $2\cdot1=2$, $3\cdot2=6$, $4\cdot6=24$ happen *as the frames are popped* (Figure 12). The multiplication is not a tail call, because work remains after the recursive call returns.

**Interpretation.** Depth equals the number of pending calls. Since `fact` needs $n$ frames and `gcd` needs at most $\log$ of the arguments, `gcd` is safe for any input while `fact` of a huge $n$ could exhaust the stack (it would first overflow `long long` at $21$).

### Worked Example 4: Lambda captures over time

**Problem.** For the code of Section 2.14 with `int base = 10;`, `by_val = [base]`, `by_ref = [&base]`, then `base = 100;` find `by_val(1)` and `by_ref(1)`. For `auto counter = [n = 0]() mutable { return ++n; };` called three times, find the third result and say whether any external variable changed.

**Solution.**

| Moment | `base` | closure member of `by_val` | `by_ref` sees |
|---|---|---|---|
| after creating the lambdas | 10 | 10 (copy) | 10 (alias) |
| after `base = 100` | 100 | still 10 | 100 |
| `by_val(1)` / `by_ref(1)` | | $10+1=11$ | $100+1=101$ |

The counter's `n` lives in the closure object; each call increments that member, so the three calls return $1,2,3$. No outer variable changed because `n` was created by the init-capture; `mutable` lets the call operator modify the closure's own member. The program prints `11 101 3`.

**Interpretation.** A by-copy capture is a snapshot taken when the lambda is created; a by-reference capture is a live view that can dangle if the variable dies.

### Worked Example 5: Why `noexcept` changes vector growth

**Problem.** How many element relocations does `push_back` of five elements into an empty `std::vector` cause, and why does the type of move constructor decide whether they are copies?

**Solution.** With capacity doubling: insert 1 allocates capacity $1$ (no relocation); insert 2 finds the vector full, allocates $2$ and relocates $1$ element; insert 3 allocates $4$ and relocates $2$; insert 4 fits; insert 5 allocates $8$ and relocates $4$. Total relocations $1+2+4=7$ (Section 2.16). During relocation the vector must either move or copy each old element into the new buffer. If a move could throw halfway, the old buffer would be partly emptied and the strong guarantee (the vector is unchanged if an exception escapes) could not be kept, so `std::move_if_noexcept` chooses *copy* unless the move constructor is `noexcept`. Hence `Loud` (noexcept move) reports $0$ copies and $7$ moves, and `Careful` reports $7$ copies and $0$ moves (Section 5.4).

**Interpretation.** One keyword on a move constructor changes the cost of every reallocation of every container of that type.

---

## 7. Comparative Analysis

### 7.1 Macro, `const`, `constexpr`, `inline` function and `consteval`

| | Macro | `const` object | `constexpr` object | `inline`/`constexpr` function | `consteval` function |
|---|---|---|---|---|---|
| Processed by | preprocessor (text) | compiler | compiler | compiler | compiler |
| Type checked | no | yes | yes | yes | yes |
| Respects scope and namespaces | no | yes | yes | yes | yes |
| Evaluated | never (substituted) | run time or compile time | compile time | compile time if forced, else run time | always compile time |
| Debuggable | no | yes | yes | yes | yes |
| Typical use | include guards, platform switches | read-only data | compile-time constants and tables | small helpers | must-be-constant checks |

The decisive difference is that a macro has no type, no scope and re-evaluates its arguments, so `constexpr` and functions replace it everywhere except preprocessing tasks.

### 7.2 Parameter-passing styles

| | By value | By reference | By `const` reference | By pointer |
|---|---|---|---|---|
| Copy made | yes | no | no | pointer copied |
| Can the callee change the caller's object | no | yes | no | yes |
| Can be absent (null) | no | no | no | yes |
| Call syntax | `f(x)` | `f(x)` | `f(x)` | `f(&x)` |
| Binds to temporaries | yes | no | yes | no |
| Use for | small types and when a copy is needed | output parameters | large read-only inputs | optional or array arguments |

### 7.3 Callable kinds

| | Function pointer | Lambda | Function object | `std::function` |
|---|---|---|---|---|
| State | none | captured | members | any |
| Type | signature only | unique anonymous | named class | `function<R(A...)>` |
| Inlinable | rarely | usually | usually | no (indirect call) |
| Size | pointer | sum of captures | sum of members | typically 32 bytes or more |
| Can be stored in one container | yes (same signature) | only via `std::function` | only via `std::function` | yes |
| Use for | C callbacks, tables | local predicates, STL algorithms | reusable stateful callables | type-erased callbacks, heterogeneous lists |

### 7.4 Loop forms and casts

| Loop | Best when | Beware |
|---|---|---|
| `for (init; cond; step)` | index needed or custom step | unsigned countdown, off-by-one |
| range-`for` | visiting every element | copying elements, mutating the container |
| `while` | unknown iteration count | forgetting to update the condition |
| `do`/`while` | body must run once | easily confused with `while` |

| Cast | Checked | Use |
|---|---|---|
| `static_cast<T>` | at compile time | ordinary conversions (double to int, enum to int) |
| `const_cast<T>` | compile time | remove `const` (rare, risky) |
| `reinterpret_cast<T>` | none | low-level bit reinterpretation |
| `dynamic_cast<T>` | run time | polymorphic downcasts (topic 2) |
| `(T)x` | none | avoid: may silently be any of the above |

### 7.5 C++ standards at a glance

Features appear roughly in this order of importance for the roadmap: C++11 (move semantics, lambdas, `auto`, smart pointers), C++14 (generic lambdas, relaxed `constexpr`), C++17 (`optional`, `variant`, structured bindings, `string_view`), C++20 (concepts, ranges, `consteval`, `<=>`, coroutines, modules). Choosing a standard is a trade-off between features and the minimum compiler versions your build and customers support.

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: a header-only utility library and the ODR

A team ships a small utility library. Declarations and short `inline` functions live in headers, heavier code in `.cpp` files. They protect every header with `#pragma once` and place everything in the namespace `acme`, so a client's own `acme::format` cannot collide with `std::format`. A junior developer adds a non-inline function definition to a header; two `.cpp` files include it, and the build fails with "multiple definition". The fix is `inline` (or moving the definition to a source file). Lessons: the ODR applies per program, headers carry declarations, and `using namespace` is forbidden in headers.

### 8.2 Case study: price ticks and compile-time lookup tables (fintech)

An exchange quotes prices in integer ticks of $0.01$. Converting `double` prices at the boundary with `static_cast<long long>(price * 100)` would silently truncate $0.29$ to $28$ ticks (Worked Example 1), so the code uses `std::llround`, stores prices as integers and prints them with a formatter. Conversion constants and a table of powers of ten are `constexpr`, with `static_assert` checks on the range, so there is no start-up cost and a wrong constant fails the build. Summation of many floating-point values is replaced by integer sums to make results independent of order (Section 4.3).

### 8.3 Case study: callbacks and strategies in an event system

A small event dispatcher lets the application register handlers. Early versions used raw function pointers (`void (*)(const Event&)`) taken from C libraries; later versions use `std::function<void(const Event&)>` so that handlers can be lambdas that capture a logger or a counter. The team has two rules after a production crash: a lambda registered for later never captures locals by reference, and handlers that may run during shutdown are `noexcept`, so that a throwing handler cannot unwind through the dispatcher.

### 8.4 Case study: parsing a configuration with streams

A tool reads lines such as `name 12 3.5` with `std::getline` and `std::istringstream`. Each extraction is tested (`if (in >> name >> count >> weight)`), so malformed lines are reported with their line number instead of silently producing zeros; the parsing code is unit-tested by feeding it string streams instead of files (the technique of Program 1).

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Using function-like macros and putting definitions in headers. `#define SQUARE(x) x * x` turns `SQUARE(a + 1)` into `a + 1 * a + 1` and a macro that uses its argument twice re-evaluates side effects (`SQUARE(i++)`). Macros also ignore scope. Use `constexpr`/`inline` functions. Likewise, a non-inline function or a variable *defined* in a header that two source files include breaks the One Definition Rule (a linker error), and a header without an include guard breaks when included twice. Never write `using namespace std;` in a header.

> **Watch Out:** Mixing signed and unsigned integers. In `-1 < 1u` the `int` becomes $2^{32}-1$ and the comparison is false; `for (std::size_t i = n - 1; i >= 0; --i)` never terminates because `i >= 0` is always true; `v.size() - 1` wraps to a huge number for an empty vector. Use signed types for quantities that can be negative or are subtracted, compile with `-Wall -Wextra` (which warns about sign comparisons), and convert explicitly with `static_cast` where needed.

> **Watch Out:** Treating arithmetic as if it were mathematics. Integer division truncates (`7 / 2 == 3`, also when assigned to a `double`), `%` can be negative (`-7 % 3 == -1`), signed overflow is undefined (not wrap-around), and floating-point cannot represent $0.1$ exactly: `0.1 + 0.2 == 0.3` is false, summation order changes results and `0.29 * 100` truncates to `28`. Compare floating-point values with a tolerance, round with `std::lround`, use wider or exact types for money, and never test `x == x + 1`-type identities.

> **Watch Out:** Relying on precedence and on evaluation order. `flags & mask == mask` means `flags & (mask == mask)`; `a + b * c` is fine, but `i + i++` or `f(i++, i++)` modifies and reads a scalar without sequencing and is undefined behaviour. The order in which function arguments are evaluated is unspecified. In a `switch`, forgetting `break` falls through silently; mark intentional fallthrough with `[[fallthrough]]`. Parenthesise anything non-obvious.

> **Watch Out:** Function-design surprises. A default argument is substituted by the caller from the declaration (and must be given only once, from the right), so `f(int)` and `f(int, int = 0)` make `f(1)` ambiguous; an overload set is chosen by argument types only, never by return type, and a call with an `unsigned` argument against `int`/`long` overloads can be ambiguous. Passing a large object by value copies it (use `const T&`). In recursion, a missing or unreachable base case overflows the stack, and the naive Fibonacci recursion does exponentially repeated work ($21891$ calls for $n=20$).

> **Watch Out:** Lambda capture lifetimes. `[&]` or `[&x]` inside a lambda that outlives the variable (returned from the function, stored in a callback, run on another thread) leaves a dangling reference, which is undefined behaviour; `[=]` copies once, so later changes to the original are not seen and, without `mutable`, the copy cannot be modified. Each copy of a closure carries its own copy of the captured state. For anything that outlives the scope, capture by value or by init-capture:
>
> ```cpp
> // dangerous: returns a closure holding a reference to a local
> auto make() { int n = 5; return [&n] { return n; }; }
> // safe: the value is copied into the closure
> auto make_ok() { int n = 5; return [n] { return n; }; }
> ```

> **Watch Out:** Over-trusting `constexpr` and `noexcept`. A `constexpr` function called with run-time arguments runs at run time; only a constant-requiring context (a `constexpr` variable, `static_assert`, array bound) or `consteval` guarantees compile-time evaluation. Undefined behaviour in a constant expression is a *compile error*, not a wrap. `noexcept` is a promise: if the function throws anyway the program calls `std::terminate`, and a missing `noexcept` on a move constructor makes `std::vector` copy instead of move on every reallocation ($7$ copies instead of $7$ moves in Section 5.4).

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (definitions).** Distinguish *declaration* from *definition*, state the One Definition Rule, and explain why a header needs an include guard.

*Solution.* A **declaration** introduces a name and its type (`int square(int);`, `extern int counter;`); a **definition** also provides the entity (the function body, or storage for the variable). A name may be declared many times but defined once. The **ODR** requires exactly one definition of each non-inline function and variable in the whole program (and identical definitions across translation units for inline functions, classes and templates). A header is textually pasted into every file that includes it; if one file includes it twice (directly and through another header) a class or an `inline` function would be defined twice in the same translation unit, which is an error. The guard `#ifndef X_H / #define X_H / #endif` (or `#pragma once`) makes the second inclusion expand to nothing.

**Question 2 (conversions).** State the value of each: `double d = 5 / 2;`, `int i = 2.9 + 2.9;`, `char c = 'a' + 1;`, `unsigned u = 0; --u;`, `int k = -7 / 2;`.

*Solution.* `5 / 2` is integer division: $2$, converted to `2.0`, so `d = 2`. `2.9 + 2.9 = 5.8`, truncated toward zero: `i = 5`. `'a' + 1` is $98$, stored as `'b'`. Unsigned arithmetic wraps: $0-1\equiv2^{32}-1$, so `u = 4294967295`. `-7 / 2` truncates toward zero: `k = -3`.

**Question 3 (precedence).** Evaluate `int r = 2 + 3 * 4 % 5 - 1 << 1;` and explain every step. What does `x & 1 == 0` mean?

*Solution.* Shift has *lower* precedence than `+` and `-`, so the whole arithmetic part is evaluated first: `3 * 4 = 12`, `12 % 5 = 2`, `2 + 2 = 4`, `4 - 1 = 3`; then `3 << 1 = 6`. So `r = 6`. For the second expression, `==` binds tighter than `&`, so it means `x & (1 == 0)`, that is `x & 0`, which is always $0$; the intended test is `(x & 1) == 0`.

**Question 4 (recursion and its conversion to a loop).** Write a recursive function for the sum of the decimal digits of a non-negative integer, convert it to a loop, and state the recursion depth for a number with $d$ digits. Test with $9047$ and $123456789012$.

*Solution.* Base case: a number below $10$ is its own digit sum. Recursive case: the last digit `n % 10` plus the digit sum of `n / 10`, which has one digit fewer, so the recursion terminates. The depth is $d$ and the time is $O(d)$. The loop version keeps the same logic with an accumulator and uses $O(1)$ stack.

```cpp
#include <iostream>

int depth = 0, max_depth = 0;

int digit_sum(long long n) {
    ++depth;
    if (depth > max_depth) max_depth = depth;
    int r = n < 10 ? static_cast<int>(n)
                   : static_cast<int>(n % 10) + digit_sum(n / 10);
    --depth;
    return r;
}

int digit_sum_loop(long long n) {
    int s = 0;
    while (n > 0) {
        s += static_cast<int>(n % 10);
        n /= 10;
    }
    return s;
}

int main() {
    std::cout << digit_sum(9047) << ' ' << digit_sum_loop(9047)
              << ' ' << max_depth << '\n';
    max_depth = 0;
    std::cout << digit_sum(123456789012LL) << ' ' << max_depth
              << '\n';
    return 0;
}
```

*Output:*

```text
20 20 4
48 12
```

Check: $9+0+4+7=20$ with depth $4$; $1+2+\dots+9+0+1+2=48$ with depth $12$. The recursion is a *linear* recursion; the loop is preferable for very long inputs because it uses constant stack.

**Question 5 (function pointers and lambdas).** Predict the output of this program and explain why the line marked "capture-less" compiles.

```cpp
#include <iostream>

int twice(int x) { return 2 * x; }

int main() {
    int (*fp)(int) = twice;
    auto add = [](int a, int b) { return a + b; };
    int (*fp2)(int, int) = add;  // capture-less: converts
    int total = 0;
    auto acc = [&total](int v) { total += v; };
    for (int v : {1, 2, 3}) acc(v);
    auto snap = [total]() { return total; };
    acc(10);
    std::cout << fp(4) << ' ' << fp2(2, 3) << ' ' << total << ' '
              << snap() << '\n';
    return 0;
}
```

*Output:*

```text
8 5 16 6
```

*Solution.* `fp(4)` calls `twice`: $8$. A lambda with an empty capture list has no state and converts to a plain function pointer, so `fp2(2, 3)` is $5$. `acc` captures `total` by reference, so after `acc(1)`, `acc(2)`, `acc(3)` we have `total = 6`; `snap` copies the value $6$ when it is created; then `acc(10)` raises `total` to $16$, but `snap()` still returns the copy, $6$.

**Question 6 (overload resolution).** Given `void f(int); void f(long); void f(double); void f(char);` which overload does each call select? `f('a')`, `f(3L)`, `f(3.0f)`, `f(5u)`.

*Solution.* `f('a')`: exact match with `f(char)`. `f(3L)`: exact match with `f(long)`. `f(3.0f)`: `float` to `double` is a *promotion*, which beats any conversion, so `f(double)`. `f(5u)`: `unsigned int` matches no overload exactly and has no promotion to any of them; it needs a *conversion* to `int`, to `long`, to `double` and to `char`, all of equal rank, so the call is **ambiguous** (a compile error). Writing `f(static_cast<long>(5u))` resolves it.

---

## 11. Independent Practice Questions

1. Given `short s = -2; unsigned short us = 3; unsigned char c = 250;`, state the type and value of `s + us`, the value of `s < us`, and the value of `c` after `c += 10;`. Then evaluate `-9 / 4`, `-9 % 4` and `9 % -4`, and verify the identity $(a/b)\cdot b+a\%b=a$ for each.

2. A header `util.h` contains `int counter = 0; int next() { return ++counter; }` and is included by `a.cpp` and `b.cpp`, both compiled and linked into one program. State at which build stage it fails and with which kind of error. Give two different corrected versions of the header (one using a C++17 feature), and explain what an include guard would and would not change here.

3. Write a recursive function `power(base, exp)` that computes $\text{base}^{\text{exp}}$ for $\text{exp}\ge0$ using the identity $x^{2k}=(x^k)^2$ and $x^{2k+1}=x\cdot x^{2k}$. Write the recurrence for the number of multiplications, state the recursion depth, count the multiplications for $\text{exp}=13$, and decide for which `exp` the result $3^{\text{exp}}$ first overflows a signed 64-bit integer.

4. For `int x = 1; auto f = [=]() mutable { return ++x; }; auto g = f; int a = f(); int b = f(); int c = g(); int d = x;`, give the values of `a`, `b`, `c` and `d` and explain them in terms of the closure class. How would the values change if the capture were `[&]` (and why is `auto g = f` then not independent of `f`)?

5. Given `constexpr int sq(int x) { return x * x; }`, `consteval int cube(int x) { return x * x * x; }`, `int n = 4;`, `const int m = 4;`, decide for each line whether it compiles and whether it is evaluated at compile time: (a) `constexpr int a = sq(n);` (b) `constexpr int b = sq(m);` (c) `int c = cube(n);` (d) `int d = cube(m);` (e) `std::array<int, sq(3)> arr;` (f) `static_assert(cube(3) == 27);`. Then explain what happens, step by step, when a function declared `noexcept` throws an exception that the caller tries to catch.

---

## 12. Quick Revision Sheet

### 12.1 Language, build and preprocessor

| Item | Key point |
|---|---|
| Standards | C++11 (modern), 14, 17, 20, 23; `__cplusplus` = 201103L, 201402L, 201703L, 202002L, 202302L; select with `-std=c++NN` |
| Behaviours | defined, implementation-defined, unspecified, **undefined** (no requirements) |
| Build stages | preprocess, compile, assemble, link; compile error vs "undefined reference" (link) |
| Declaration vs definition | declaration introduces; definition creates; define once (ODR) |
| Header | declarations, `inline` functions, templates; use include guard or `#pragma once` |
| Macros | text substitution, no type or scope; parenthesise; prefer `constexpr`/`inline` |
| Namespaces | `ns::name`; shadowing; `::x` global; no `using namespace` in headers; ADL |

### 12.2 Types, conversions, operators

| Item | Key point |
|---|---|
| Sizes (LP64) | `char` 1, `short` 2, `int` 4, `long` 8, `long long` 8, `float` 4, `double` 8; use `<cstdint>` for exact width |
| Ranges | signed $[-2^{n-1},2^{n-1}-1]$, unsigned $[0,2^n-1]$; unsigned wraps (defined), signed overflow undefined |
| Conversions | promote small types to `int`; floating wins; signed becomes unsigned when ranks tie; `static_cast`; double to int truncates |
| Division | truncates toward zero; $(a/b)b+a\%b=a$; `%` has the sign of the dividend |
| Floating point | epsilon $2.22\times10^{-16}$ (double); $0.1$ inexact; not associative; compare with tolerance |
| Precedence (high to low) | `::`, postfix, unary, `* / %`, `+ -`, shifts, `<=>`, relational, `== !=`, `&`, `^`, `\|`, `&&`, `\|\|`, `?: =`, `,` |
| Short-circuit | `&&` and `\|\|` skip the right operand; `?:` evaluates one branch |
| Sequencing | argument and operand evaluation order unspecified; modify-and-read without sequencing is UB |

### 12.3 Control flow, streams and functions

| Item | Key point |
|---|---|
| `if (init; cond)` | scoped variable (C++17) |
| `switch` | integral or enum; `break` or `[[fallthrough]]`; `default` |
| Loops | `while` (test first), `do`/`while` (once), `for`, range-`for` (`auto&` modifies, `const auto&` reads); unsigned countdown trap |
| Streams | `cin >> x` skips whitespace, `getline` reads a line; test extraction; `'\n'` instead of `std::endl`; `istringstream` for parsing |
| Parameter passing | value (copy), `T&` (modify), `const T&` (large read-only) |
| Overloading | by parameters only; exact $>$ promotion $>$ conversion; tie means ambiguity |
| Default arguments | trailing, given once in the declaration, filled in by the caller |
| Recursion | base case plus smaller instance; stack frame per call; Hanoi $2^n-1$; naive fib calls $2F_{n+1}-1$; Euclid $O(\log b)$ |
| Function pointer | `R (*p)(Args)`; `using Op = R(*)(Args)`; no state; empty-capture lambda converts |
| Lambda | `[capture](params) mutable -> R { body }`; by value is a snapshot, by reference can dangle; init-capture `[n = 0]`; closure is a class with `operator()` |

### 12.4 Compile time and exceptions

| Item | Key point |
|---|---|
| `const` vs `constexpr` | read-only after init vs usable in constant expressions |
| `constexpr` function | may run at compile or run time; forced by a constant context |
| `consteval` | always compile time; `static_assert` checks at compile time |
| UB in constants | a compile error |
| `noexcept` | promise of no throw; throwing calls `std::terminate`; `noexcept(expr)` operator; move constructors should be `noexcept` so `vector` moves on growth |
| Vector growth | relocations $1+2+4+\dots<2n$; amortised $O(1)$ per insertion |

### 12.5 Exam traps

Macro without parentheses; signed/unsigned comparison; `size_t` loop counting down; integer division assigned to `double`; `0.1 + 0.2 == 0.3`; `x & 1 == 0`; `i + i++`; missing `break`; ambiguous overloads and defaults; reference capture that outlives its variable; assuming `constexpr` means compile time; breaking a `noexcept` promise.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic is the base for the rest of the roadmap: topic 2 (classes, constructors, operator overloading) uses overloading, default arguments, scope and conversions; topic 3 (pointers, references, RAII) uses storage duration, lifetime and the call stack described in Section 3.2; topic 4 (C++17/20) extends lambdas, `constexpr`, `if constexpr`, structured bindings and `std::move` and `noexcept` move semantics (Section 2.16); topic 5 (toolchain) formalises the build pipeline of Section 3.1; the STL topics (6 to 8) rely on iterators, function objects and lambdas; Phase 3 and 4 use function pointers, lambdas and `noexcept` in callbacks, asynchronous handlers and lock-free code; topic 25 (financial arithmetic) continues the floating-point and integer-representation discussion of Section 4.3.

**Established references.**

- Bjarne Stroustrup, *A Tour of C++* (concise overview of the language) and *The C++ Programming Language*.
- Stanley Lippman, Josee Lajoie, Barbara Moo, *C++ Primer* (systematic introduction).
- Scott Meyers, *Effective Modern C++* (lambdas, `constexpr`, `noexcept`, conversions).
- The C++ Core Guidelines (isocpp.github.io/CppCoreGuidelines) and cppreference.com for exact rules on conversions, precedence, overload resolution and `constexpr`.
- The ISO C++ working draft (open-std.org) for normative wording, and the GCC and Clang manuals for the flags used here.

**Optional advanced material *(supplementary)*.** Modules and `import std;`, `std::format` and `std::print`, coroutines, reflection and contracts planned for later standards, compile-time computation with templates, and link-time optimisation.
