# Toolchain and Development Environment

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** A C++ program is not "run"; it is *manufactured*. Your source text passes through a factory line: a preprocessor pastes files together, a compiler turns each file into machine code, a linker joins the pieces, and a loader finally brings the result to life. Every bug you meet belongs to one station of that line. The toolchain is the set of inspection instruments for each station: warnings inspect the source, sanitizers inspect the running machine code, a debugger lets you stop the line and look inside, a build system keeps the line repeatable, and tests prove that yesterday's product still works. A professional C++ developer is mostly someone who knows which instrument to pick for which fault.

**Scope.** This is topic 5 of Phase 1 of the roadmap in `topics/Semester_x/c++.md`; it covers the thirteen bullets of "Toolchain and Development Environment". It builds on topics 1 to 4 (the language itself) and prepares topics 6 onward (the library and performance work), which all assume that you can build, test, debug and sanitise a project. Every command in this note was run with GCC 13.3 and Clang 18.1.3 on x86-64 Linux, together with CMake 3.28, Ninja, GDB, Valgrind, clang-format and clang-tidy, and the printed outputs are the real ones (addresses and process ids are masked as `0xADDR` and `PID`). Three tools were *not* available in the environment and are therefore shown as non-executed text and marked so: the MemorySanitizer runtime, GoogleTest and Catch2 (a hand-written mini test harness is executed instead).

---

## 1. Introduction and Overview

**What the topic is about.** The compilers GCC and Clang; warning and optimisation flags; debug and release builds; choosing the language standard; the stages of compilation and linking; static and dynamic libraries; the CMake build system (targets, usage requirements, presets); source formatting and linting with clang-format and clang-tidy; interactive debugging with GDB; the runtime checkers AddressSanitizer, UndefinedBehaviorSanitizer and MemorySanitizer; static analysis; and unit-testing frameworks.

**Why it matters.** C++ gives no safety net by default: out-of-range indexing, use after free and signed overflow compile cleanly and then misbehave at run time, often only in the optimised build. The tools of this topic turn those silent failures into diagnostics that name the file, the line and the kind of error. Industry code review, continuous integration (CI) and nearly every C++ interview presuppose this vocabulary.

**Problem addressed.** Three recurring problems: (1) *reproducibility*, meaning that a colleague or a CI machine must build exactly what you built; (2) *correctness*, meaning that defects must be found before users find them; (3) *diagnosis*, meaning that once a defect exists you must localise it quickly.

**Relevance within the roadmap.** The later topics (STL, concurrency, performance, networking, the capstone) are all built with a CMake project, checked with sanitizers and warnings-as-errors, and tested with a framework. Topic 5 is the "engineering floor" on which they stand.

**Prerequisites.** Topic 1 (functions, headers and source files, `main`), topic 3 (pointers, heap, undefined behaviour) and basic Linux shell use.

**Overview of the components.**

```mermaid
flowchart TD
    A["Toolchain and Development Environment"] --> B["Build"]
    A --> C["Quality gates"]
    A --> D["Diagnosis"]
    A --> E["Verification"]
    B --> B1["GCC and Clang<br/>flags, debug and release, -std<br/>compile and link, libraries, CMake"]
    C --> C1["warnings and -Werror<br/>clang-format, clang-tidy<br/>static analysis"]
    D --> D1["GDB<br/>ASan, UBSan, MSan"]
    E --> E1["unit tests: GoogleTest, Catch2<br/>CTest"]
```

*Figure 1. Topic hierarchy. The thirteen bullets fall into four groups: how code is built, which automatic gates it must pass, how failures are diagnosed, and how correctness is verified repeatedly.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 GCC and Clang

**Definition.** A **compiler driver** is the command (`g++`, `clang++`) that you type; it runs, in order, the preprocessor, the compiler proper, the assembler and the linker. **GCC** (GNU Compiler Collection) and **Clang** (the C and C++ front end of the LLVM project) are the two dominant open-source C++ toolchains on Linux; MSVC is the Microsoft counterpart on Windows.

**Intuition.** `g++` is a foreman, not a worker: it calls several specialised programs and passes your flags to the right one. Both foremen accept almost the same flags, so most commands in this note work with either name.

**Purpose and significance.** Having two independent implementations of the standard exposes code that depends on one compiler's quirks, gives you two sets of diagnostics, and gives access to different tools (Clang for clang-tidy, clang-format and MemorySanitizer; GCC for `-fanalyzer`).

**Detailed explanation.** For a source file $s$, the build is the composition of four stages, each performed by a separate program inside the toolchain: the preprocessor, the compiler proper (`cc1plus` in GCC), the assembler `as` and the linker `ld` (Section 2.5 details each). Clang does the same but uses its own integrated front end and LLVM's optimiser, and it can reuse the GNU linker. The standard library is separate from the compiler: GCC normally pairs with `libstdc++`, Clang on Linux also defaults to `libstdc++` but can use LLVM's `libc++` (`-stdlib=libc++`). Flag spelling is shared (`-O2`, `-Wall`, `-std=c++20`, `-fsanitize=...`), but a few warnings exist in only one compiler: `-Wmaybe-uninitialized` and `-fanalyzer` are GCC-only, `--analyze` and the memory sanitizer are Clang-only.

**Types and classifications.**

| Aspect | GCC (`g++`) | Clang (`clang++`) |
|---|---|---|
| Origin | GNU project, 1987 | LLVM project, front end from 2007 |
| Default standard library on Linux | libstdc++ | libstdc++ (libc++ optional) |
| Own static analyser | `-fanalyzer` | `--analyze` (Clang Static Analyzer) |
| Memory sanitizer | not provided | `-fsanitize=memory` |
| Companion tools | gdb, gcov | clang-tidy, clang-format, lldb |
| Diagnostics style | terse, multi-line notes | caret and fix-it hints |
| Version used here | 13.3 | 18.1.3 |

**Formulation.** The driver computes
$$\mathrm{exe} = L\bigl(A(C(P(s_1))),\ \dots,\ A(C(P(s_k))),\ \text{libs}\bigr)$$
*Legend:* $s_i$ source files; $P$ preprocessor; $C$ compiler proper (source to assembly); $A$ assembler (assembly to object file); $L$ linker; libs the libraries named by `-l`. *Meaning:* every source file is processed independently up to the object file, and only $L$ sees all of them. *Reasoning:* this independence is why a one-line change recompiles only one file. *Assumptions:* each $s_i$ is a separate translation unit. *Use:* explaining which stage reports which error. *Example:* for `main.cpp` and `util.cpp`, $k = 2$; Section 5.4 runs each stage by hand.

**Short example.**

```text
g++ -std=c++20 main.cpp util.cpp -o app    # clang++ works too
```

**Visual representation.**

```mermaid
flowchart LR
    S["source .cpp"] --> P["preprocessor"]
    P --> C["compiler proper"]
    C --> A["assembler"]
    A --> O["object .o"]
    O --> L["linker"]
    L --> E["executable"]
```

*Figure 2. The driver pipeline. A single `g++` command runs all five boxes; the flags `-E`, `-S` and `-c` stop it after the preprocessor, the compiler and the assembler respectively.*

**Practical relevance.** Teams usually build with one compiler and add the other in CI. A warning that only one of them issues is often a real bug.

### 2.2 Compiler flags and warnings

**Definition.** A **compiler flag** is a command-line option that changes what the compiler accepts, how it optimises, or what it reports. A **warning** is a diagnostic about code that is legal but suspicious; the build still succeeds unless the warning is promoted to an error with `-Werror`.

**Intuition.** Warnings are the compiler's code review. By default the compiler is polite and says almost nothing; each `-W` flag asks it to speak up about one more kind of suspicious code.

**Purpose and significance.** Many bugs are visible to the compiler long before run time: an unused variable, a signed/unsigned comparison, a missing `return`. Flags are the cheapest defect filter that exists.

**Detailed explanation.** With *no* warning flags GCC reported exactly one problem in the test file of Section 5.1 (a missing `return`, `-Wreturn-type`), and the compile still exited with status 0. Adding `-Wall` brought three warnings, adding `-Wextra -Wshadow -Wconversion` brought six. Despite its name, `-Wall` is not "all": it is a curated set, and `-Wextra`, `-Wshadow`, `-Wconversion`, `-Wpedantic` add more. `-Werror` makes every warning fatal (exit status 1), which is how CI keeps a codebase warning-free. A subtlety is that some warnings depend on the optimiser: `-Wmaybe-uninitialized` appeared at `-O2` but not at `-O0` for the same file, because the analysis uses data-flow information that the optimiser computes (Section 4.5).

**Types and classifications.**

| Flag | Catches | Example in this note |
|---|---|---|
| (none) | a few certain errors | `-Wreturn-type` on `int nothing() {}` |
| `-Wall` | common mistakes | unused variable, sign compare |
| `-Wextra` | more mistakes | unused parameter |
| `-Wpedantic` | non-standard extensions | (CMake target of Section 2.7) |
| `-Wshadow` | an inner name hides an outer one | `int a` inside `shadow(int a)` |
| `-Wconversion` | narrowing conversions | `int n = d;` from `double` |
| `-Werror` | turns warnings into errors | exit status 1 |
| `-O0`, `-O1`, `-O2`, `-O3` | optimisation level | Section 2.3 |

**Formulation.** If $W$ is the set of warnings enabled and $D$ the set of diagnostics a file triggers, the build output contains $W \cap D$; with `-Werror` the exit status is
$$\text{status} = \begin{cases} 1 & W \cap D \neq \varnothing \ \text{(or a real error)}\\ 0 & \text{otherwise}\end{cases}$$
*Legend:* $W$ enabled warnings; $D$ triggered diagnostics. *Meaning:* enabling more flags can only enlarge the reported set. *Reasoning:* each flag adds elements to $W$; none removes any. *Assumptions:* `-Werror` is present. *Use:* choosing a CI gate. *Example:* Section 5.1 shows $|W \cap D|$ equal to 1, 3 and 6 for the three flag sets.

**Short example.**

```text
g++ -std=c++20 -Wall -Wextra -Wshadow -Wconversion -Werror -c f.cpp
```

**Visual representation.**

```mermaid
flowchart LR
    A["no flags<br/>1 warning"] --> B["-Wall<br/>3 warnings"]
    B --> C["+ -Wextra -Wshadow -Wconversion<br/>6 warnings"]
    C --> D["+ -Werror<br/>build fails"]
```

*Figure 3. Warning escalation on one file. The counts are the real ones measured in Section 5.1; each step reports a superset of the previous step.*

**Practical relevance.** A typical project enables a strict set for its own code and silences warnings from third-party headers (`-isystem`), so that the gate remains strict but not noisy.

### 2.3 Debug and release builds

**Definition.** A **debug build** is compiled for inspection: no optimisation (`-O0`) and with debug information (`-g`), so that a debugger can map machine code to source lines and variables. A **release build** is compiled for speed and size: optimisation `-O2` or `-O3`, usually with `-DNDEBUG`, which disables `assert`.

**Intuition.** A debug build is a car with a transparent engine cover: slow but you can watch every part. A release build is the sealed, tuned engine: fast, but the optimiser has rearranged, merged or deleted parts, so what you see no longer matches the source line by line.

**Purpose and significance.** The two goals conflict. To debug you need the machine code to mirror the source; to run fast you need the compiler to rewrite it. Having two configurations lets you pay for each only when needed.

**Detailed explanation.** `-g` adds DWARF sections (6 `.debug*` sections in the test binary, 0 in the release one) but does not change the generated code. `-O2` lets the optimiser inline, unroll, vectorise and *constant-fold*. `-DNDEBUG` defines a macro that turns `assert(e)` into nothing: the debug binary of Section 5.2 aborted with exit status 134 on a failing assertion, and the release binary of the same source printed `5050` and exited with 0. The optimiser is also free to exploit undefined behaviour, so a bug can exist only in the release build. Finally, "faster" is not "fewer instructions": the optimised `sum_to` had 22 instructions against 16 in the debug build because the loop was unrolled by two; the speed comes from fewer iterations and no memory traffic for the locals.

**Types and classifications.**

| Configuration | Typical flags | Assertions | Debug info | Use |
|---|---|---|---|---|
| Debug | `-O0 -g` | on | yes | development, GDB |
| Release | `-O2` or `-O3 -DNDEBUG` | off | no | shipping |
| RelWithDebInfo | `-O2 -g -DNDEBUG` | off | yes | profiling, field crashes |
| MinSizeRel | `-Os -DNDEBUG` | off | no | small binaries |

**Formulation.** The macro rule is $\mathrm{assert}(e) \Rightarrow \mathrm{((void)0)}$ when `NDEBUG` is defined, and $\Rightarrow$ "evaluate $e$, call `abort` if false" otherwise. For the loop in the test program the optimiser may replace the summation by its closed form
$$\sum_{i=0}^{n} i = \frac{n(n+1)}{2}.$$
*Legend:* $n$ the loop bound. *Meaning:* when $n$ is a known constant, the whole loop becomes a constant. *Reasoning:* constant propagation plus loop evaluation. *Assumptions:* no overflow and the call is visible to the optimiser. *Use:* understanding why release timings of tiny benchmarks can be zero. *Example:* $n = 100$ gives $100 \cdot 101 / 2 = 5050 = \mathtt{0x13ba}$, the constant that the `-O2` `main` of Section 5.2 loads directly.

**Short example.**

```text
g++ -std=c++20 -O0 -g            prog.cpp -o prog_dbg
g++ -std=c++20 -O2 -DNDEBUG      prog.cpp -o prog_rel
```

**Visual representation.**

```mermaid
flowchart TD
    S["source"] --> D["-O0 -g"]
    S --> R["-O2 -DNDEBUG"]
    D --> D1["code mirrors source<br/>assert active<br/>6 debug sections"]
    R --> R1["inlined, folded, unrolled<br/>assert removed<br/>no debug sections"]
```

*Figure 4. The same source yields two different programs. Debugging is only reliable on the left branch; performance and some bugs appear only on the right.*

**Practical relevance.** Always test the configuration you ship: run the test suite in release mode as well as in debug mode, and keep a sanitizer build (Section 2.10) as a third configuration.

### 2.4 C++ standard selection

**Definition.** The **language standard** is the edition of ISO C++ that the compiler enforces: C++11, C++14, C++17, C++20, C++23. The flag `-std=c++NN` selects it; `-std=gnu++NN` selects the same standard plus GNU extensions.

**Intuition.** The standard is a "language version". Code that uses a newer feature simply does not compile under an older setting, so the flag is part of your program's meaning, not a detail.

**Purpose and significance.** Selecting the standard explicitly makes a project build identically on every machine, regardless of the compiler's default, and lets you adopt new features deliberately.

**Detailed explanation.** The compiler predefines the macro `__cplusplus`, which holds the year and month of the selected standard. GCC 13 printed 201103, 201402, 201703, 202002 and 202100 for `-std=c++11`, `c++14`, `c++17`, `c++20` and `c++23`; the last is a draft-era value in this release, and later compilers report the final number *(supplementary)*. A feature that needs a newer standard fails confusingly: compiling a class with a defaulted `operator<=>` under `-std=c++17` produced "declaration of 'operator<=' as non-function", not "needs C++20"; the same file compiled under `-std=c++20`. Individual features also have **feature-test macros**, such as `__cpp_concepts` (202002) and `__cpp_impl_three_way_comparison` (201907), which are better than testing the version number when you need one feature. CMake's default is `gnu++NN` (visible as `-std=gnu++20` in Section 2.7); set `CMAKE_CXX_EXTENSIONS OFF` for strict ISO mode.

**Types and classifications.**

| Standard | `__cplusplus` | Headline additions (topic reference) |
|---|---|---|
| C++11 | 201103L | move semantics, lambdas, `auto`, smart pointers |
| C++14 | 201402L | generic lambdas, `make_unique` |
| C++17 | 201703L | `optional`, `variant`, structured bindings, `string_view` |
| C++20 | 202002L | concepts, ranges, `<=>`, modules, `consteval` |
| C++23 | 202100L in GCC 13 | newer library features *(supplementary)* |

**Formulation.** A feature $f$ is available iff $\mathrm{cplusplus} \ge v_f$ *and* the compiler implements it; the robust test is "feature-test macro defined": $\mathrm{defined}(\mathrm{cpp\_}f)$. *Legend:* $v_f$ the year-month value of the standard that introduced $f$. *Meaning:* version number is necessary, macro is sufficient. *Reasoning:* compilers implement features piecemeal, so a given release may select a standard before supporting all of it. *Assumptions:* a conforming compiler. *Use:* portable libraries. *Example:* `#ifdef __cpp_concepts` guards a concept-based overload.

**Short example.**

```cpp
#include <cstdio>
int main() {
#if __cplusplus >= 202002L
    std::puts("C++20 or newer");
#else
    std::puts("older than C++20");
#endif
}
```

```text
C++20 or newer
```

**Visual representation.**

```mermaid
timeline
    title ISO C++ editions
    2011 : C++11 : move, lambda
    2014 : C++14 : generic lambda
    2017 : C++17 : optional, variant
    2020 : C++20 : concepts, ranges, modules
    2023 : C++23 : supplementary
```

*Figure 5. The three-year release cadence. Each edition is additive, so selecting a later standard normally keeps older code compiling.*

**Practical relevance.** Put the standard in one place (the build system, Section 2.7) and never rely on the compiler's default.

### 2.5 Compilation and linking

**Definition.** **Compilation** translates one **translation unit** (a source file after the preprocessor has expanded its `#include` and macros) into an **object file** that contains machine code and a **symbol table**. **Linking** combines object files and libraries into one executable by matching every *undefined symbol* with exactly one *definition*.

**Intuition.** Each `.cpp` file is written as if the rest of the world existed: `main.cpp` calls `triple` and trusts that someone provides it. The compiler records "I need `triple`" as a note (an undefined symbol). The linker is the matchmaker that finds who provides each needed name.

**Purpose and significance.** Separate compilation lets large projects rebuild only what changed, and lets code be shared as libraries. It also explains two classic error families: *undefined reference* (a need without a provider) and *multiple definition* (two providers).

**Detailed explanation.** The four stages are visible with the options `-E`, `-S`, `-c`. `-E` stops after preprocessing: the 3-line `main.cpp` expanded to 1,056 lines because `<cstdio>` was pasted in. `-S` stops after the compiler proper and writes assembly, where the call to `triple` appears as `call _Z6triplei@PLT`: the *mangled* name `_Z6triplei` encodes the function name and parameter types (`6triple`, `i` for `int`), which is how overloading survives in a linker that knows nothing about C++. `-c` stops after assembling. `nm -C main.o` then showed `U triple(int)` (undefined) while `nm -C util.o` showed `T triple(int)` (defined in the text section). Linking `main.o` alone fails with `undefined reference to 'triple(int)'`; linking both prints `42`. A header that *defines* a non-inline function, included by two files, gives `multiple definition of 'sq(int)'`; the fix is `inline`, which allows identical definitions in several translation units (the one-definition rule, ODR, with the inline exception). Errors thus belong to stages: syntax and type errors to the compiler, `undefined reference` and `multiple definition` to the linker.

**Types and classifications.**

| Stage | Option to stop after it | Input | Output | Typical errors |
|---|---|---|---|---|
| Preprocess | `-E` | `.cpp` | `.ii` | missing header (`#include`) |
| Compile | `-S` | `.ii` | `.s` | syntax, type, overload errors |
| Assemble | `-c` | `.s` | `.o` | (rare) |
| Link | (default) | `.o`, `.a`, `.so` | executable | undefined reference, multiple definition |

| Symbol letter in `nm` | Meaning |
|---|---|
| `T` | defined in the code (text) section |
| `U` | undefined here, needed from elsewhere |
| `W` | weak definition (inline functions, templates) |
| `D`, `B` | initialised or zero-initialised data |

**Formulation.** Let object $i$ define the symbol set $D_i$ and need the set $U_i$. Linking succeeds iff
$$\bigcup_i U_i \subseteq \bigcup_i D_i \cup D_{\text{libs}} \quad\text{and}\quad D_i \cap D_j = \varnothing \ \ (i \neq j,\ \text{strong symbols}).$$
*Legend:* $D_i$ defined, $U_i$ undefined symbols of object $i$; $D_{\text{libs}}$ symbols provided by libraries. *Meaning:* every need is met, and no strong symbol is defined twice. *Reasoning:* the first condition is "no undefined reference", the second is "no multiple definition". *Assumptions:* inline and template definitions are weak and exempt from the second condition. *Use:* predicting link errors. *Example:* for `main.o` ($U = \{\mathrm{triple}, \mathrm{printf}\}$) and `util.o` ($D = \{\mathrm{triple}\}$), `printf` comes from libc, so linking succeeds; remove `util.o` and `triple` is unmet.

**Short example.**

```text
g++ -c main.cpp        # main.o   : needs triple
g++ -c util.cpp        # util.o   : provides triple
g++ main.o util.o -o app
```

**Visual representation.**

```mermaid
flowchart LR
    M["main.cpp"] -->|compile| MO["main.o<br/>U triple, U printf"]
    U["util.cpp"] -->|compile| UO["util.o<br/>T triple"]
    MO --> L["linker"]
    UO --> L
    LC["libc"] --> L
    L --> X["app"]
```

*Figure 6. Symbol matching. The arrows into the linker carry undefined (`U`) and defined (`T`) symbols; the executable exists only if every `U` finds a `T`.*

**Practical relevance.** Most "mysterious" build failures are one of the two link errors above, or a missing library on the command line (Section 2.6). Knowing the stage tells you which file to inspect.

### 2.6 Static and dynamic libraries

**Definition.** A **static library** (`.a`, an archive of object files made with `ar`) is copied into the executable at link time. A **dynamic** (shared) **library** (`.so`) is a separate file that the operating system's **loader** maps into the process when the program starts.

**Intuition.** A static library is like photocopying a chapter into your own book: self-contained, but outdated if the chapter changes. A shared library is like a reference to a chapter in a library: your book is small and always up to date, but it fails if the library cannot be found.

**Purpose and significance.** Libraries let code be written once and reused. The static/dynamic choice trades self-containment against updatability and memory sharing.

**Detailed explanation.** A static archive `libgreet.a` was built with `ar rcs` and contained `greet.o`; linking `app.cpp` against it left *no* `NEEDED` entry for greet in the executable, because the code was already inside it. A shared library needs position-independent code (`-fPIC`) and `-shared`; the resulting executable recorded `NEEDED libgreet.so`, and running it failed with "cannot open shared object file" because `ldd` reported `libgreet.so => not found`. Two fixes worked: the environment variable `LD_LIBRARY_PATH=.` for one run, or linking with `-Wl,-rpath,'$ORIGIN'`, which stores the executable's own directory as `RUNPATH` so the loader looks next to the program. When `libgreet.so` was then rebuilt (version 2) without relinking the program, the program printed `hello v2`, whereas the statically linked program still printed `hello v1`. Finally, archives are scanned in command-line order: `-lgreet` placed *before* `app.cpp` gave `undefined reference to 'greeting()'`, and placing it after worked.

**Types and classifications.**

| Property | Static (`.a`) | Dynamic (`.so`) |
|---|---|---|
| Linked at | link time (code copied) | load time (mapped by the loader) |
| `NEEDED` entry in executable | none | yes |
| Executable size | larger (16,032 bytes for the tiny test app) | smaller |
| Updating the library | must relink every user | replace the file, no relink |
| Missing at run time | not an issue | loader error |
| Memory sharing between processes | none | code pages shared |
| Special flags | none | `-fPIC -shared`, rpath |

**Formulation.** The loader resolves each `NEEDED` name by searching, in order: the executable's `RPATH` (only if there is no `RUNPATH`), the variable `LD_LIBRARY_PATH`, the executable's `RUNPATH`, the cache `/etc/ld.so.cache`, and the default directories. *Legend:* `RPATH`, `RUNPATH` are directory lists embedded in the executable. *Meaning:* the first directory containing the file wins. *Reasoning:* the order lets users override (`LD_LIBRARY_PATH`) and developers embed defaults (`RUNPATH`). *Assumptions:* Linux with GNU `ld.so`. *Use:* diagnosing "cannot open shared object file". *Example:* Section 5.5 shows the failing run, then success through each of the two mechanisms.

**Short example.**

```text
g++ -fPIC -shared greet.cpp -o libgreet.so
g++ app.cpp -L. -lgreet -Wl,-rpath,'$ORIGIN' -o app
```

**Visual representation.**

```mermaid
flowchart TD
    subgraph Static
      A1["app.o"] --> A3["linker"]
      A2["libgreet.a"] --> A3
      A3 --> A4["app: library code inside"]
    end
    subgraph Dynamic
      B1["app.o"] --> B3["linker"]
      B2["libgreet.so"] -.->|"NEEDED name only"| B3
      B3 --> B4["app: records the name"]
      B4 -->|"at start-up"| B5["loader maps libgreet.so"]
    end
```

*Figure 7. Static linking copies the library into the program; dynamic linking records only its name and defers the connection to start-up.*

**Practical relevance.** Operating-system components and plug-ins are shared libraries; small command-line tools and containers often link statically for easy deployment.

### 2.7 CMake fundamentals, targets and presets

**Definition.** **CMake** is a *build-system generator*: from a declarative description (`CMakeLists.txt`) it generates native build files (Ninja or Make) which then run the compiler. A **target** is a buildable unit (an executable or library) together with its **properties** (sources, include directories, compile options, link dependencies). A **preset** is a named configuration stored in `CMakePresets.json`.

**Intuition.** Instead of writing compiler commands, you describe *things* ("a library `geom`, an executable `app` that uses it") and their needs. CMake works out the commands, the order, and what to rebuild.

**Purpose and significance.** Hand-written compiler lines do not scale past a few files and are not portable across compilers and platforms. CMake is the de facto standard in C++, understood by IDEs and package managers.

**Detailed explanation.** The project of Section 5.6 declares `add_library(geom STATIC src/geom.cpp)`, `add_executable(app src/main.cpp)` and a test executable. Properties are attached with `target_*` commands, each taking a *visibility* keyword. **PRIVATE** means "only for building this target", **PUBLIC** means "for this target and for everything that links to it", **INTERFACE** means "not for this target, only for its users". Here `target_include_directories(geom PUBLIC include)` made `geom/geom.hpp` visible to both `app` and `geom_tests` without repeating the path, while the warning flags were `PRIVATE`, so they did not leak onto the users. `target_compile_features(geom PUBLIC cxx_std_20)` states the language level as a requirement; the generated command line then contained `-std=gnu++20`. The *build type* selects flags: Debug gave `-g`, Release gave `-O3 -DNDEBUG` (checked in the Ninja command lines). Workflow: **configure** (`cmake --preset debug` writes `build/debug`), **build** (`cmake --build --preset debug`), **test** (`ctest --preset debug`). Presets inherit from a hidden `base` (generator Ninja, a `binaryDir` per preset), so `debug`, `release` and `asan` are one-word commands; `cmake --list-presets` lists them. The cache `CMakeCache.txt` stores choices such as `CMAKE_BUILD_TYPE` and the user option `ENABLE_SANITIZERS`, and `CMAKE_EXPORT_COMPILE_COMMANDS` writes `compile_commands.json`, the database that clang-tidy and editors read.

**Types and classifications.**

| Command | Purpose |
|---|---|
| `add_executable`, `add_library` | declare a target (`STATIC`, `SHARED`, `INTERFACE`) |
| `target_include_directories` | header search path |
| `target_compile_options`, `target_compile_features` | flags and language level |
| `target_link_libraries` | dependency (and its usage requirements) |
| `target_link_options` | linker flags |
| `option`, `-D` | user-settable cache variable |
| `enable_testing`, `add_test` | register tests for CTest |

| Visibility | Applied to this target | Passed to its users |
|---|---|---|
| PRIVATE | yes | no |
| PUBLIC | yes | yes |
| INTERFACE | no | yes |

**Formulation.** For a target $T$ let $P_T$, $B_T$, $I_T$ be the properties declared PRIVATE, PUBLIC and INTERFACE, and let $\mathrm{Dep}(T)$ be the targets it links. The effective properties used to build $T$ are
$$\mathrm{Eff}(T) = P_T \cup B_T \cup \bigcup_{L \in \mathrm{Dep}(T)} \bigl(B_L \cup I_L\bigr).$$
*Legend:* $P_T$ private, $B_T$ public, $I_T$ interface properties of $T$; $L$ a linked target. *Meaning:* a target gets its own private and public settings plus the public and interface settings of each dependency. *Reasoning:* PUBLIC and INTERFACE are exactly the parts of a dependency that are "usage requirements". *Assumptions:* dependencies are linked with modern `target_link_libraries`; the rule also applies transitively through PUBLIC links. *Use:* deciding which keyword to write. *Example:* $\mathrm{Eff}(\mathrm{app})$ contains `include` and `cxx_std_20` (PUBLIC of `geom`) but not `-Wall -Wextra -Wpedantic` (PRIVATE of `geom`).

**Short example.**

```text
add_library(geom STATIC src/geom.cpp)
target_include_directories(geom PUBLIC include)
add_executable(app src/main.cpp)
target_link_libraries(app PRIVATE geom)
```

**Visual representation.**

```mermaid
flowchart LR
    G["geom (STATIC)<br/>PUBLIC: include, cxx_std_20<br/>PRIVATE: -Wall -Wextra"] --> A["app"]
    G --> T["geom_tests"]
    T --> CT["CTest: add_test"]
```

*Figure 8. Target graph of the sample project. Public properties of `geom` flow along the arrows; its private warning flags stay inside.*

**Practical relevance.** Declare everything per target, never with global `include_directories` or `CMAKE_CXX_FLAGS`; use presets so that a teammate and CI run the same one-line command.

### 2.8 clang-format and clang-tidy

**Definition.** **clang-format** automatically rewrites C++ source into a consistent layout defined by a style. **clang-tidy** is a linter: it analyses source (using the same compile flags as the build) and reports, and often fixes, stylistic, modernisation, performance and bug-prone constructs, selected by named *checks*.

**Intuition.** clang-format ends arguments about braces and spaces by making them mechanical. clang-tidy is a tireless reviewer that has memorised hundreds of known bad patterns.

**Purpose and significance.** Uniform formatting makes diffs show real changes only; lint checks catch bugs and obsolete idioms before a human reviewer must.

**Detailed explanation.** On a deliberately messy 10-line file, `clang-format --dry-run` printed 55 formatting warnings, and `clang-format` produced the 23-line formatted file shown in Section 5.7 (Google style, 4-space indent). The style is set in a `.clang-format` file at the project root. clang-tidy takes a check list: `-checks="-*,bugprone-*,modernize-*,performance-*"` first disables everything (`-*`) and then enables three families. On a 16-line sample it reported four items: `modernize-use-trailing-return-type`, `modernize-loop-convert` (use a range `for`), `modernize-use-nullptr` (replace `NULL`) and `bugprone-use-after-move` (a `std::string` used after `std::move`). A `.clang-tidy` file can persist the choice, and `WarningsAsErrors: "bugprone-use-after-move"` turned that one warning into an error with exit status 1. Not every plausible check fires: `performance-unnecessary-value-param` was enabled but did not report the by-value `std::vector` parameter in this sample, so a lint result is evidence, not proof of absence. clang-tidy needs to know how each file is compiled: pass flags after `--` or use `compile_commands.json` (Section 2.7).

**Types and classifications.**

| Check family | Looks for | Seen in this note |
|---|---|---|
| `bugprone-*` | likely bugs | use after move |
| `modernize-*` | old idioms | `NULL`, index loops |
| `performance-*` | avoidable cost | (enabled, nothing reported) |
| `readability-*` | naming, clarity | not used |
| `clang-analyzer-*` | path-sensitive bugs | Section 2.12 |

**Formulation.** The set of reported diagnostics is $R = D \cap E \setminus X$. *Legend:* $D$ diagnostics the code triggers, $E$ enabled checks, $X$ suppressed ones (`NOLINT`). *Meaning:* clang-tidy shows only what is both present and enabled. *Reasoning:* `-checks` is a pattern list processed left to right, so `-*` then `bugprone-*` leaves exactly the bugprone family. *Assumptions:* the compile flags passed match the real build. *Use:* writing a check list. *Example:* with `Checks: "-*,bugprone-*,performance-*"`, the `modernize-*` findings of Section 5.7 disappear.

**Short example.**

```text
clang-format -i src/*.cpp include/*.hpp
clang-tidy -p build/debug src/geom.cpp
```

**Visual representation.**

```mermaid
flowchart LR
    S["source"] --> F["clang-format<br/>layout"]
    F --> T["clang-tidy<br/>bugs and idioms"]
    T --> C["compiler<br/>-Wall -Werror"]
    C --> R["review"]
```

*Figure 9. A quality pipeline in increasing cost: layout, lint, compile with warnings, then human review. Earlier gates are cheaper and catch simpler problems.*

**Practical relevance.** Teams run clang-format in a pre-commit hook and clang-tidy in CI, so that reviews discuss design rather than whitespace.

### 2.9 GDB

**Definition.** **GDB** (the GNU Debugger) is a source-level debugger: it runs a program under its control so that you can stop it at chosen places, inspect and change variables, and examine the call stack.

**Intuition.** Instead of adding `printf` lines and rebuilding, you freeze the running program like a paused film and look at any variable in any frame.

**Purpose and significance.** It answers "what is the program state when it goes wrong?" for crashes (segmentation fault, division by zero) and for logic errors, without modifying the code.

**Detailed explanation.** The program must be compiled with `-g` (Section 2.3) so GDB can map addresses to lines. A **breakpoint** (`break mean`, `break file.cpp:6`) stops execution at a function or line; a *conditional* breakpoint (`break stats.cpp:6 if i == 2`) stops only when the condition holds. A **watchpoint** (`watch total`) stops whenever a variable changes, reporting the old and new values; GDB used a hardware watchpoint. Once stopped you can show the **backtrace** (`bt`), select a frame (`up`, `frame N`), print arguments and locals (`info args`, `info locals`), print expressions (`print a[1]`), view an array through a pointer (`print *a@4` prints 4 elements) or raw memory (`x/4dw a`: 4 decimal words), show a type (`ptype a`), step (`next` over calls, `step` into calls) and run to the function's return (`finish`, which printed `Value returned is $3 = 10.75`). On a crash, simply `run` and GDB stops at the signal: dividing by zero stopped with `SIGFPE` in `ratio (a=10, b=0)`, the backtrace named the caller, and `print b`, then `up` plus `info locals`, showed the cause, `zero = 0`.

**Types and classifications.**

| Task | Commands |
|---|---|
| Start and stop | `run`, `continue`, `quit` |
| Stop points | `break`, `tbreak`, `break ... if cond`, `watch`, `delete`, `info breakpoints` |
| Move | `next`, `step`, `finish`, `until` |
| Inspect | `print`, `info locals`, `info args`, `x`, `ptype`, `display` |
| Stack | `bt`, `up`, `down`, `frame N` |
| Scripting | `gdb -batch -ex "cmd" -ex "cmd" ./prog` |

**Formulation.** For an array pointer `a` with element type $T$, `print *a@n` shows the $n$ objects at addresses
$$\mathrm{addr}(a) + k \cdot \mathrm{sizeof}(T),\quad k = 0, \dots, n-1,$$
*Legend:* $k$ element index; $\mathrm{sizeof}(T)$ element size in bytes. *Meaning:* the `@` operator reinterprets "the object at `*a`" as an array of $n$ of them. *Reasoning:* pointer arithmetic is in units of the element size. *Assumptions:* the $n$ elements really are contiguous and valid. *Use:* inspecting a buffer behind a pointer. *Example:* for `const int* a` pointing at `{4, 8, 15, 16}`, `print *a@4` printed `{4, 8, 15, 16}` and `print a[1]` printed 8.

**Short example.**

```text
gdb -q -batch -ex run -ex bt ./crash
```

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> Running: run
    Running --> Stopped: breakpoint, watchpoint, signal
    Stopped --> Stopped: print, bt, up, info locals
    Stopped --> Running: continue, next, step, finish
    Running --> [*]: program exits
```

*Figure 10. The debugger's two states. All inspection happens in the Stopped state; execution commands move to Running until the next stop.*

**Practical relevance.** Use GDB on a debug build for a crash you can reproduce, and on a core file for a crash that happened elsewhere (`gdb prog core`).

### 2.10 AddressSanitizer and UBSan

**Definition.** A **sanitizer** is a compiler-inserted run-time checker: the compiler adds instrumentation code and links a run-time library that reports a defect, with a stack trace, the moment it happens. **AddressSanitizer (ASan)**, enabled by `-fsanitize=address`, detects invalid memory accesses (use after free, heap, stack and global buffer overflows) and, through its companion **LeakSanitizer (LSan)**, memory leaks. **UndefinedBehaviorSanitizer (UBSan)**, `-fsanitize=undefined`, detects operations whose behaviour the standard leaves undefined (signed overflow, oversized shifts, out-of-bounds array indexing, misaligned or null access).

**Intuition.** ASan puts invisible tripwires (poisoned "red zones") around every allocation and marks freed memory as forbidden; any touch of a tripwire is reported at once, instead of silently corrupting data and crashing later elsewhere. UBSan inserts a tiny check in front of each risky operation.

**Purpose and significance.** Memory errors and undefined behaviour are the main source of C++ security vulnerabilities and of "works on my machine" failures. Sanitizers find them deterministically in testing.

**Detailed explanation.** Compile every file and link with the flag, and add `-g -O1 -fno-omit-frame-pointer` for readable traces. The real reports of Section 5.9 were: `heap-use-after-free` (a `READ of size 4`, with the lines of the `delete` under "freed by" and of the `new` under "previously allocated by"); `heap-buffer-overflow` (`a[4]` of a 4-element array, "0 bytes after 16-byte region"); `stack-buffer-overflow` (`strcpy` writing 13 bytes into `char name[8]`, with the stack map `[32, 40) 'name'`); and LeakSanitizer's `Direct leak of 40 byte(s)` in `make()`. UBSan printed four `runtime error` lines for one program: signed overflow (`1 + 2147483647`), `shift exponent 32 is too large for 32-bit type`, `index 3 out of bounds for type 'int [3]'` and a load with insufficient space. By default UBSan *continues* after a report; `-fno-sanitize-recover=undefined` makes it stop at the first (the run printed one error and exit status 1). The sanitizer flag must reach *every* compile and the final link: when it was applied to only some CMake targets, linking failed with `undefined reference to '__asan_report_load8'` and `'__ubsan_handle_type_mismatch_v1'`. Sanitized programs are slower and larger, by a factor of about two in time and more in memory according to the tool documentation; they are for testing, not for shipping.

**Types and classifications.**

| Sanitizer | Flag | Detects | Reported kind (this note) |
|---|---|---|---|
| ASan | `-fsanitize=address` | invalid heap, stack, global access | `heap-use-after-free`, `heap-buffer-overflow`, `stack-buffer-overflow` |
| LSan | included in ASan on Linux | leaks | `Direct leak of 40 byte(s)` |
| UBSan | `-fsanitize=undefined` | undefined behaviour | overflow, shift, bounds |
| TSan | (not covered in this note) | data races | *(supplementary)* |
| MSan | `-fsanitize=memory` (Clang) | uninitialised reads | Section 2.11 |

**Formulation.** ASan keeps one *shadow byte* for every 8 application bytes at
$$\mathrm{shadow}(A) = (A \gg 3) + \mathrm{Offset},$$
*Legend:* $A$ an application address; $\gg 3$ a right shift by 3 bits (division by 8); Offset a platform constant. *Meaning:* the shadow byte $k$ describes the 8-byte group containing $A$: $k = 0$ means all 8 bytes are addressable, $1 \le k \le 7$ means only the first $k$ are, and a negative value marks the group as poisoned (red zone, freed memory). An access of $s \le 8$ bytes at $A$ is allowed iff $k = 0$ or $(A \bmod 8) + s \le k$. *Reasoning:* a single shift, one load and one compare per access are cheap, and the 1-in-8 ratio bounds the extra memory to 12.5 per cent plus the red zones. *Assumptions:* every allocation goes through the instrumented allocator. *Use:* understanding what a report means. *Example:* Section 4.3 re-derives the heap overflow of Section 5.9.

**Short example.**

```text
g++ -std=c++20 -g -O1 -fno-omit-frame-pointer \
    -fsanitize=address,undefined prog.cpp -o prog
```

**Visual representation.**

```mermaid
flowchart LR
    R1["red zone<br/>poisoned"] --- H["16-byte heap block<br/>a[0] .. a[3]<br/>addressable"] --- R2["red zone<br/>poisoned"]
    X["a[4]: access at the<br/>first byte after the block"] -->|"hits shadow of R2"| E["ASan report:<br/>heap-buffer-overflow"]
```

*Figure 11. Red zones around an allocation. The out-of-range access lands in the poisoned region, so the check on its shadow byte fails and the report names the access size and the distance from the block.*

**Practical relevance.** Run the whole test suite under `-fsanitize=address,undefined` in CI; it is the single most productive correctness check in C++.

### 2.11 MemorySanitizer: introduction

**Definition.** **MemorySanitizer (MSan)**, `-fsanitize=memory`, is a Clang run-time checker for **uses of uninitialised memory**: it reports when a value that was never written influences a branch, an address or a system call.

**Intuition.** MSan attaches a "was this ever set?" flag to every bit of memory and to every value computed from it. Copying an uninitialised value is harmless; *acting* on it (an `if` that depends on it) is the error.

**Purpose and significance.** Reading an uninitialised local or heap byte is undefined behaviour that produces results varying between runs and optimisation levels, which makes it one of the hardest bugs to reproduce. ASan does not detect it.

**Detailed explanation.** MSan keeps shadow memory in which each bit says whether the corresponding application bit is initialised, and propagates that shadow through arithmetic and copies. Option `-fsanitize-memory-track-origins` adds the place where the uninitialised value was created. Two restrictions matter: it is available only in Clang on Linux, and *all* code that handles the data, including the standard library, must be instrumented, otherwise there are false positives; and it cannot be combined with ASan. In this environment the MSan runtime library is not installed, so `clang++ -fsanitize=memory` failed at link time (`cannot find .../libclang_rt.msan-x86_64.a`), and the model below is therefore **not executed**. The same defect was diagnosed by **Valgrind's memcheck**, which instruments the binary at run time without recompilation: it printed `Conditional jump or move depends on uninitialised value(s)` at the `if (x > 0)` line and, with `--track-origins=yes`, `Uninitialised value was created by a stack allocation` in `main`. A compiler warning is the cheapest detector but unreliable: `-Wmaybe-uninitialized` fired only at `-O2` (Section 2.2).

**Types and classifications.**

| Tool | Needs recompiling | Platform | Strength | Weakness |
|---|---|---|---|---|
| MSan | yes, Clang, all code | Linux | fast, precise origins | whole-program instrumentation |
| Valgrind memcheck | no | Linux, macOS | easy, no rebuild | 10 to 50 times slower (documented) |
| `-Wmaybe-uninitialized` | n/a | GCC | free, compile time | misses cases, optimiser-dependent |
| `-ftrivial-auto-var-init=zero` | yes | GCC 12+, Clang | removes the bug class by zeroing *(supplementary)* | hides, does not fix |

**Formulation.** MSan associates a shadow value $\sigma(v) \in \{0, 1\}$ with each bit $v$ (1 = uninitialised). For an addition $c = a + b$ it propagates $\sigma(c) = \sigma(a) \lor \sigma(b)$ (conservatively), and it reports an error at a use point only if $\sigma = 1$ for a value that controls execution. *Legend:* $\sigma$ the shadow bit; $\lor$ logical or. *Meaning:* "poisoned" spreads through computation, but only a *use* is an error. *Reasoning:* reporting at copies would flag harmless moves of padding bytes. *Assumptions:* whole-program instrumentation. *Use:* explaining why MSan needs instrumented libraries. *Example:* `int x; if (x > 0)` has $\sigma(x) = 1$ at the branch, hence the report.

**Short example.**

```text
clang++ -std=c++20 -g -O1 -fsanitize=memory \
        -fsanitize-memory-track-origins prog.cpp -o prog_msan
```

**Visual representation.**

```mermaid
flowchart LR
    A["int x;<br/>shadow = 1"] --> B["y = x + 1<br/>shadow(y) = 1"]
    B --> C{"if (y > 0)"}
    C -->|"use of poisoned value"| D["MSan report<br/>with origin"]
```

*Figure 12. Taint-style propagation. Declaring and copying are silent; the first branch or call whose behaviour depends on a poisoned value is reported.*

**Practical relevance.** Use MSan (or Valgrind where Clang is not an option) when ASan and UBSan are clean but results still vary from run to run.

### 2.12 Static analysis

**Definition.** **Static analysis** examines the source code *without running it* to find defects. Compiler warnings, lint checks (Section 2.8) and **path-sensitive analysers** are all forms; the last explore possible execution paths symbolically and report a bug together with the path that leads to it.

**Intuition.** Dynamic tools (sanitizers) catch bugs on the paths a test happens to execute. A static analyser reasons about *all* paths, so it can flag a leak on a branch that no test reaches, at the price of occasional false alarms.

**Purpose and significance.** It finds defects early and in code that is hard to test (error paths, rarely used functions).

**Detailed explanation.** Two analysers were run on the same 17-line file that calls `malloc` and `free`. GCC's `-fanalyzer` reported `dereference of possibly-NULL 'p'` (CWE-690, line 5, because `malloc` can return null and the code writes through `p`), `double-'free' of 'a'` (CWE-415) and `leak of 'b'` (CWE-401). Clang's `--analyze` reported `Attempt to free released memory` and `Potential leak of memory pointed to by 'b'` (checker `unix.Malloc`), but not the null dereference, which shows that analysers have different strengths and complement each other. clang-tidy can run the Clang analyser checks (`clang-analyzer-*`). Another widely used tool, cppcheck, was not installed here and is not demonstrated *(supplementary)*. A static finding is a *candidate*: read the reported path and decide whether it is real.

**Types and classifications.**

| Kind | Example | Precision | Cost |
|---|---|---|---|
| Compiler warnings | `-Wall -Wextra` | local, per expression | negligible |
| Lint / pattern checks | clang-tidy `bugprone-*` | syntactic and type based | low |
| Path-sensitive analysis | `-fanalyzer`, `--analyze` | follows execution paths | medium to high |
| Dynamic tools (for contrast) | ASan, MSan | exact on executed paths | run time |

**Formulation.** A path-sensitive analyser tracks, for each program point, a *state* (for instance $\mathrm{ptr} \mapsto \{\mathrm{allocated}, \mathrm{freed}, \mathrm{null}\}$) and applies a transfer rule per statement: `malloc` sets allocated-or-null, `free` moves allocated to freed, and `free` on a freed pointer is an error. *Legend:* $\mapsto$ "has state". *Meaning:* a double free is the transition freed $\to$ `free`. *Reasoning:* the rules encode the allocation protocol of the C library. *Assumptions:* the analysis explores a bounded number of paths. *Use:* explaining the three GCC messages. *Example:* in `use(true)` the pointer `a` is freed at line 10, then freed again under `if (twice)`.

**Short example.**

```text
g++ -std=c++20 -O0 -fanalyzer -c file.cpp -o /dev/null
clang++ -std=c++20 --analyze file.cpp -o /dev/null
```

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> Allocated: malloc succeeds
    [*] --> Null: malloc fails
    Allocated --> Freed: free
    Freed --> Error: free again
    Allocated --> Leaked: scope ends, no free
    Freed --> [*]
```

*Figure 13. The allocation protocol seen by the analyser. Entering Error or Leaked on some path is what it reports.*

**Practical relevance.** Run an analyser in CI, treat results as review items, and silence confirmed false positives with narrowly scoped annotations rather than turning the check off.

### 2.13 GoogleTest or Catch2

**Definition.** A **unit-testing framework** provides test registration, assertions with readable failure messages, test discovery and a runner with an exit status. **GoogleTest** (macros `TEST`, `EXPECT_EQ`, `ASSERT_TRUE`) and **Catch2** (macros `TEST_CASE`, `REQUIRE`, `CHECK`) are the two most used for C++. **CTest** is CMake's test runner, which executes registered programs and reports pass or fail from their exit status.

**Intuition.** A test is a tiny program that calls your code and states what must be true. A framework removes the boilerplate (registering tests, counting failures, printing which check failed on which line) so that writing tests is cheap.

**Purpose and significance.** Automated tests make refactoring safe and let CI reject regressions. A test that fails loudly with the expected and actual values saves debugging time.

**Detailed explanation.** Neither GoogleTest nor Catch2 is installed here, so the executed examples use a **hand-written mini harness** (about 40 lines, Section 5.6) that has the same moving parts: a registry of named test functions, a `CHECK` macro that prints `FAILED file:line: expression` and counts the failure, and a `run_all()` whose return value is the process exit status. That is *exactly* the contract CTest needs: `add_test(NAME geom_tests COMMAND geom_tests)` ran the binary, `ctest` printed `Passed` for exit status 0, and, after one expectation was deliberately changed from 14 to 15, `***Failed`, the failing check and `The following tests FAILED`. The two real frameworks add fixtures, parameterised tests, matchers, death tests (GoogleTest) and sections and generators (Catch2). The non-executed text of Section 5.6 shows the same test written for both, and the CMake lines that fetch them. Distinguish **assertions that stop the test** (`ASSERT_*`, `REQUIRE`) from those that record a failure and continue (`EXPECT_*`, `CHECK`).

**Types and classifications.**

| Feature | Mini harness (executed) | GoogleTest | Catch2 |
|---|---|---|---|
| Test registration | `TEST(name)` registry | `TEST(Suite, Name)` | `TEST_CASE("name")` |
| Continue on failure | `CHECK` | `EXPECT_*` | `CHECK` |
| Stop on failure | none | `ASSERT_*` | `REQUIRE` |
| Floating-point compare | `CHECK_NEAR` | `EXPECT_NEAR`, `EXPECT_DOUBLE_EQ` | `Approx`, `WithinAbs` |
| Fixtures | no | classes `TEST_F` | sections |
| Mocking | no | GoogleMock | external |
| Build | header only | library via CMake | header or library |

**Formulation.** For a floating-point result $x$ and an expectation $e$, the harness's `CHECK_NEAR` tests
$$|x - e| < \varepsilon,\qquad \varepsilon = 10^{-9}.$$
*Legend:* $x$ computed value, $e$ expected value, $\varepsilon$ tolerance. *Meaning:* equality of doubles is replaced by closeness. *Reasoning:* binary floating point cannot represent most decimals exactly, so `==` is fragile. *Assumptions:* values are of moderate magnitude; for very large or tiny values use a relative tolerance. *Use:* every numeric test. *Example:* $|\mathrm{perimeter}(3,4) - 14| = 0 < 10^{-9}$, while the changed expectation gave $|14 - 15| = 1 \not< 10^{-9}$ and failed.

**Short example.**

```text
TEST(area_of_rectangle) {
    CHECK_NEAR(geom::area({3.0, 4.0}), 12.0);
}
```

**Visual representation.**

```mermaid
flowchart LR
    C["CMake: add_test"] --> R["ctest"]
    R --> X["geom_tests executable"]
    X --> T1["test: area"]
    X --> T2["test: perimeter"]
    T1 --> S["exit status 0 or 1"]
    T2 --> S
    S --> R
```

*Figure 14. Test execution. CTest sees only the executable's exit status; the framework inside the executable runs each test and converts failures into that status.*

**Practical relevance.** Build tests as separate targets that link the library, register them with CTest, and run them in every configuration (debug, release, sanitizer) from CI.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 The life of a build

A change to one `.cpp` file triggers only that file's compile step and the final link; a change to a header triggers every file that includes it. This is why headers should be small and why the build system must track dependencies (CMake with Ninja records them through the compiler's `-MD` output). The two-phase model of Section 2.5 (per-file compile, global link) is the reason for both the speed of incremental builds and the existence of link errors.

### 3.2 The diagnosis ladder

Defects are cheapest to remove at the earliest station that can see them. The order below is also the order in which the tools are run in a good workflow.

```mermaid
flowchart LR
    A["format<br/>clang-format"] --> B["compile with<br/>-Wall -Wextra"]
    B --> C["lint and analyse<br/>clang-tidy, -fanalyzer"]
    C --> D["unit tests<br/>CTest"]
    D --> E["sanitizers<br/>ASan, UBSan"]
    E --> F["debugger<br/>GDB"]
```

*Figure 15. The ladder. Static stages (left) are cheap and need no input; dynamic stages (right) find what static ones cannot but need a test that triggers the bug; GDB is for the bug that is already known.*

### 3.3 Which tool finds which fault

| Fault | Warning | Static analysis | ASan | UBSan | MSan or Valgrind | GDB |
|---|---|---|---|---|---|---|
| Unused or shadowed variable | yes | yes | no | no | no | no |
| Missing `return` | yes | yes | no | no | no | no |
| Use after free | no | sometimes | yes | no | Valgrind yes | to inspect |
| Buffer overflow (heap, stack) | rarely | sometimes | yes | arrays of known size | Valgrind yes | to inspect |
| Memory leak | no | yes | yes (LSan) | no | Valgrind yes | no |
| Signed overflow, bad shift | rarely | sometimes | no | yes | no | to inspect |
| Uninitialised read | sometimes (optimised) | sometimes | no | no | yes | to inspect |
| Data race | no | no | no | no | no | not covered here |
| Crash with unknown cause | no | no | maybe | maybe | maybe | yes |
| Wrong result, no crash | no | no | no | no | no | yes |

### 3.4 Build configurations as a matrix

A mature project builds several configurations from one source tree: *debug* for development, *release* for performance tests and shipping, and *sanitizer* for correctness. Because sanitizers change the binary, they must be a *separate* build directory (here `build/asan`), never mixed with the others. Presets name these configurations so that every developer and CI job uses identical flags.

### 3.5 Assumptions and boundary conditions

- Linux x86-64, GCC 13 and Clang 18: flag names and message wording differ slightly across versions and platforms.
- The sanitizers see only executed paths and only instrumented code; third-party binaries are blind spots.
- Addresses, process ids and temporary file names vary from run to run and are masked in the printed outputs.
- Release behaviour can differ from debug behaviour when the code contains undefined behaviour; warnings, sanitizers and tests must all be run on the configuration that ships.
- Optimised timings of very small programs are meaningless: the work may be folded away at compile time (Section 4.5).

---

## 4. Mathematical Foundations and Derivations

### 4.1 Link success as a set condition

**Statement.** For object files $O_1,\dots,O_k$ and libraries, linking succeeds iff every needed symbol is defined somewhere and no strong symbol is defined twice (Section 2.5).

**Assumptions.** Inline functions and templates are weak symbols; archive members are pulled in only when they resolve a currently undefined symbol.

**Derivation.**

1. Each object $O_i$ exports a set $D_i$ and imports a set $U_i$ (the `T` and `U` lines of `nm`).
2. Define the needed set $N = \bigcup_i U_i$ and the provided multiset $\mathcal{P}$ containing every definition from every $D_i$ and from the libraries.
3. Resolution requires each $s \in N$ to appear in $\mathcal{P}$ at least once: otherwise `undefined reference to s`.
4. For a strong symbol the program must contain exactly one definition, so a symbol appearing twice in $\mathcal{P}$ gives `multiple definition of s`.
5. If $s$ is weak (inline, template, `W` in `nm`), multiple identical definitions are merged into one, so step 4 does not apply.

**Interpretation.** The two famous link errors are the two ways of violating "exactly one": zero providers or two providers.

**Worked check.** `main.o` has $U = \{\mathrm{triple}, \mathrm{printf}\}$, `util.o` has $D = \{\mathrm{triple}\}$. With both, $N \subseteq \mathcal{P}$ once libc supplies `printf`: the program printed 42. With `main.o` alone, $\mathrm{triple} \notin \mathcal{P}$: undefined reference. When `a.cpp` and `b.cpp` each included a header defining `sq`, $\mathrm{sq}$ appeared twice as a strong symbol: multiple definition; making it `inline` made it weak and the link succeeded.

### 4.2 The ordering rule for static archives

**Statement.** A linker scanning left to right extracts an archive member only to satisfy symbols that are *already* undefined when the archive is reached.

**Derivation.**

1. Let the linker keep a set $U$ of currently undefined symbols, initially empty.
2. Processing `app.o` adds $\mathrm{greeting} \in U$.
3. Processing `libgreet.a` afterwards: the member `greet.o` defines $\mathrm{greeting} \in U$, so it is extracted and linked; $U$ becomes empty.
4. If `libgreet.a` is processed *before* `app.o`, then $U = \varnothing$ when the archive is scanned, no member is extracted, and `greeting` becomes undefined after `app.o` is processed.

**Interpretation.** Put libraries after the objects that use them; for libraries that depend on each other, put the dependent library first.

**Worked check.** The test command with `-lgreet` before `app.cpp` printed `undefined reference to 'greeting()'`; with `-lgreet` after it the program printed `hello v1`.

### 4.3 Why ASan reports a one-past-the-end read

**Statement.** An access that touches a poisoned shadow byte is an error (Section 2.10).

**Assumptions.** A 16-byte block from `new int[4]`; red zones on both sides; shadow granularity 8 bytes.

**Derivation.**

1. The block covers two 8-byte groups, whose shadow bytes are both $0$ (fully addressable).
2. The next group lies in the right red zone, so its shadow byte is negative (poisoned).
3. The loop `for (i = 0; i <= 4; ++i)` reads $a[4]$ at address $A_0 + 16$, 4 bytes wide, which falls in the first group of the red zone with shadow $k < 0$.
4. The rule "allowed iff $k = 0$ or $(A \bmod 8) + s \le k$" fails, hence the report `READ of size 4`.
5. The distance from the block end to the access is $16 - 16 = 0$ bytes, which ASan prints as "0 bytes after 16-byte region".

**Interpretation.** Off-by-one errors are the most common overflows, and ASan reports them exactly because the red zone starts immediately after the block.

**Worked check.** The captured report for `hbo.cpp` says `READ of size 4` and `0 bytes after 16-byte region`, as derived. For the stack case, `char name[8]` occupies `[32, 40)` in its frame, and `strcpy` writes 13 bytes: bytes 8 to 12 of the write fall beyond offset 40 into the red zone, so the report says the access "partially overflows" the variable.

### 4.4 Usage requirements through a target graph

**Statement.** The effective properties of a target follow $\mathrm{Eff}(T)$ of Section 2.7.

**Derivation.**

1. `geom` declares PUBLIC `include` and `cxx_std_20`, PRIVATE `-Wall -Wextra -Wpedantic`.
2. `app` links `geom` PRIVATE: $\mathrm{Dep}(\mathrm{app}) = \{\mathrm{geom}\}$.
3. Substituting into $\mathrm{Eff}$: $\mathrm{Eff}(\mathrm{app}) = P_{\mathrm{app}} \cup B_{\mathrm{app}} \cup B_{\mathrm{geom}} \cup I_{\mathrm{geom}}$, with $B_{\mathrm{geom}} = \{\mathrm{include}, \mathrm{cxx\_std\_20}\}$ and $I_{\mathrm{geom}} = \varnothing$.
4. The private warning flags of `geom` do not appear, since they are in $P_{\mathrm{geom}}$ only.

**Interpretation.** PUBLIC describes what *users* need to use the library; PRIVATE describes how the library is *built*. Getting this wrong either leaks flags to users (too PUBLIC) or breaks them with missing include paths (too PRIVATE).

**Worked check.** The generated command line for `src/geom.cpp.o` contained `-std=gnu++20`, and `app`'s sources compiled with `#include "geom/geom.hpp"` although `app` never mentions the include directory.

### 4.5 Optimisation: folding and unrolling

**Statement.** At `-O2` the compiler may evaluate a pure computation at compile time and may restructure a loop so that it does more work per iteration.

**Derivation (folding).**

1. `main` calls `sum_to(100)` and `sum_to` has no side effects and its body is visible.
2. The compiler inlines it and evaluates $\sum_{i=0}^{100} i = 100 \cdot 101 / 2 = 5050$.
3. The result is the integer $5050 = 1\cdot 4096 + 3 \cdot 256 + 11 \cdot 16 + 10 = \mathtt{0x13ba}$.
4. `printf` is called with that constant; the loop no longer exists.

**Derivation (unrolling).** When the call cannot be folded (the function is marked `noinline` and its argument comes from the program), the loop is kept but unrolled by two: the single instruction `lea edx, [rdx + rax*2 + 1]` adds $i + (i + 1) = 2i + 1$ per trip, so the loop runs about $n/2$ times instead of $n$.

**Interpretation.** Instruction count is not the right measure of speed: the unrolled function has more instructions (22 against 16) but executes fewer.

**Worked check.** The `-O2` disassembly of `main` contained `mov edx, 0x13ba`, and the debug build's `sum_to` had 16 instructions against 22 for the optimised one. The same data-flow facts that enable folding also let GCC prove that `v` may be unset in `pick`, which is why `-Wmaybe-uninitialized` appeared only at `-O2`.

### 4.6 The cost model of sanitizing

**Statement.** An instrumented access costs one shadow load and a compare in addition to the access itself, and the memory overhead is the shadow plus red zones.

**Derivation.**

1. Shadow size is $M/8$ for $M$ bytes of application memory, an overhead of $\tfrac{1}{8} = 12.5\%$.
2. Each allocation of $n$ bytes also carries red zones of $r$ bytes on both sides and sits in quarantine after `free`, so its footprint is about $n + 2r$ plus quarantine.
3. Hence for many small allocations the overhead is dominated by $2r/n$, which is why ASan is much heavier than 12.5 per cent in practice.

**Interpretation.** This justifies using sanitizers in testing and not in production.

**Worked check.** For the 16-byte block of Section 4.3, with red zones of 16 bytes on each side (typical minimum), the footprint is about $16 + 32 = 48$ bytes, a factor 3; this is an illustration, not a measurement.



---

## 5. Executable Models (C++)

The tools of this topic are driven from the shell, so most models below are *lab sessions*: a small source file, the exact commands, and the real captured output (GCC 13.3, Clang 18.1.3, CMake 3.28, GDB and Valgrind on x86-64 Linux; addresses, process ids and temporary names are masked). Source files that contain deliberate defects are shown in `text` blocks, not as runnable programs. Two complete C++ programs (Sections 5.3 and 5.6) were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` without warnings and run.

### 5.1 Warnings: one file, three flag sets

**Pseudocode.**

```text
file warn.cpp contains six deliberate problems
compile with no flags          -> expect only certain errors
compile with -Wall             -> expect common mistakes
compile with -Wall -Wextra -Wshadow -Wconversion -> expect more
compile with -Werror added     -> expect failure (status 1)
compile un.cpp at -O0 and -O2  -> compare maybe-uninitialized
```

Source `warn.cpp`:

```text
#include <iostream>
#include <vector>
int f(int x) {
    int unused = 0;
    int y;
    if (x > 0) y = 1;
    return y;
}
int g(const std::vector<int>& v) {
    int total = 0;
    for (int i = 0; i < v.size(); ++i) total += v[i];
    return total;
}
long h(double d) {
    int n = d;
    return n;
}
int shadow(int a) {
    {
        int a = 2;
        return a;
    }
}
int nothing() {}
int main() {
    std::cout << f(1) << g({1, 2}) << h(2.5) << shadow(1);
}
```

Session:

```text
$ g++ -std=c++20 -c warn.cpp -o /dev/null; echo "exit=$?"
warn.cpp: In function 'int nothing()':
warn.cpp:24:16: warning: no return statement in function 
returning non-void [-Wreturn-type]
   24 | int nothing() {}
      |                ^
exit=0
```

```text
$ g++ -std=c++20 -Wall -c warn.cpp -o /dev/null 2>&1 | grep -E 
"warning" | sed "s/^warn.cpp://"
4:9: warning: unused variable 'unused' [-Wunused-variable]
11:23: warning: comparison of integer expressions of different 
signedness: 'int' and 'std::vector<int>::size_type' {aka 'long 
unsigned int'} [-Wsign-compare]
24:16: warning: no return statement in function returning 
non-void [-Wreturn-type]
```

```text
$ g++ -std=c++20 -Wall -Wextra -Wshadow -Wconversion -c warn.cpp 
-o /dev/null 2>&1 | grep -E "warning" | sed "s/^warn.cpp://"
4:9: warning: unused variable 'unused' [-Wunused-variable]
11:23: warning: comparison of integer expressions of different 
signedness: 'int' and 'std::vector<int>::size_type' {aka 'long 
unsigned int'} [-Wsign-compare]
15:13: warning: conversion from 'double' to 'int' may change 
value [-Wfloat-conversion]
20:13: warning: declaration of 'int a' shadows a parameter 
[-Wshadow]
18:16: warning: unused parameter 'a' [-Wunused-parameter]
24:16: warning: no return statement in function returning 
non-void [-Wreturn-type]
```

```text
$ g++ -std=c++20 -Wall -Wextra -Werror -c warn.cpp -o /dev/null 
2>&1 | grep -c error; echo "exit status of g++: 1"
5
exit status of g++: 1
```

Source `un.cpp`, then the two optimisation levels:

```text
#include <cstdio>
int pick(int c) {
    int v;
    switch (c) {
        case 1: v = 1; break;
        case 2: v = 2; break;
    }
    return v;
}
int main(int argc, char**) { std::printf("%d\n", pick(argc)); }
```

```text
$ for o in -O0 -O2; do echo "== $o"; g++ -std=c++20 $o -Wall 
-Wextra -c un.cpp -o /dev/null 2>&1 | grep -m1 warning | sed 
"s/^un.cpp://"; done
== -O0
== -O2
8:12: warning: 'v' may be used uninitialized 
[-Wmaybe-uninitialized]
```

**Reading the output.** With no flags only the missing `return` (line 24) is reported and the exit status is 0, so a "clean" build proves little. `-Wall` adds the unused variable (line 4) and the signed/unsigned comparison of `int i` with `v.size()` (line 11). The extra flags add the narrowing `int n = d` (line 15, `-Wfloat-conversion` from `-Wconversion`), the shadowing declaration (line 20) and the unused parameter (line 18, from `-Wextra`). Notice that the uninitialised `y` in `f` (lines 5 to 7) is *not* reported at `-O0`. `-Werror` turns the warnings of `-Wall -Wextra` into errors and the compile fails with status 1 (the printed 5 is the number of output lines that contain the word error). In `un.cpp` the `switch` leaves `v` unset when `c` is neither 1 nor 2: `-O0` is silent, `-O2` reports `'v' may be used uninitialized`.

**Complexity and edge cases.** Warnings cost compile time only. A warning can be a false positive (the compiler cannot prove an initialisation that you know is guaranteed); suppress it by restructuring the code, not by dropping the flag. Third-party headers should be included with `-isystem` so that their warnings are not reported.

### 5.2 Debug versus release on one source

**Pseudocode.**

```text
loop.cpp: sum_to(n) loops from 0 to n; main asserts argc > 5
build loop_dbg with -O0 -g and loop_rel with -O2 -DNDEBUG
run both with no arguments; print exit codes
count instructions of sum_to and debug sections in each binary
disassemble sum_to at -O2
build fold.cpp (sum_to inlinable) at -O2; disassemble main
```

Source `loop.cpp`:

```text
#include <cassert>
#include <cstdio>
__attribute__((noinline)) int sum_to(int n) {
    int s = 0;
    for (int i = 0; i <= n; ++i) s += i;
    return s;
}
int main(int argc, char**) {
    assert(argc > 5 && "needs five args");
    std::printf("%d\n", sum_to(100));
}
```

Session (run, then size comparison):

```text
$ ./loop_dbg; echo "exit=$?"; ./loop_rel; echo "exit=$?"
loop_dbg: loop.cpp:9: int main(int, char**): Assertion `argc > 5 
&& "needs five args"' failed.
bash: line 1: PID Aborted                 ./loop_dbg
exit=134
5050
exit=0
```

```text
$ for b in loop_dbg loop_rel; do echo $b: $(objdump -d 
--no-show-raw-insn $b | awk "/<_Z6sum_toi>:/{f=1;next} /^\$/{f=0} 
f" | wc -l) instructions in sum_to, debug sections: $(readelf -S 
$b | grep -c "\.debug"); done
loop_dbg: 16 instructions in sum_to, debug sections: 6
loop_rel: 22 instructions in sum_to, debug sections: 0
```

The optimised `sum_to` (22 instructions, loop unrolled by two):

```text
$ objdump -d --no-show-raw-insn -M intel loop_rel | awk 
"/<_Z6sum_toi>:/{f=1;next} /^\$/{f=0} f" | cut -f2-
endbr64
test   edi,edi
js     11b0 <_Z6sum_toi+0x30>
lea    ecx,[rdi+0x1]
xor    eax,eax
xor    edx,edx
and    edi,0x1
jne    11a0 <_Z6sum_toi+0x20>
mov    eax,0x1
cmp    eax,ecx
je     11ab <_Z6sum_toi+0x2b>
nop    DWORD PTR [rax]
lea    edx,[rdx+rax*2+0x1]
add    eax,0x2
cmp    eax,ecx
jne    11a0 <_Z6sum_toi+0x20>
mov    eax,edx
ret
xchg   ax,ax
xor    edx,edx
mov    eax,edx
ret
```

Source `fold.cpp` (here `sum_to` has no `noinline`) and the optimised `main`:

```text
#include <cstdio>
int sum_to(int n) {
    int s = 0;
    for (int i = 0; i <= n; ++i) s += i;
    return s;
}
int main() { std::printf("%d\n", sum_to(100)); }
```

```text
$ objdump -d --no-show-raw-insn -M intel fold_o2 | awk 
"/<main>:/{f=1;next} /^\$/{f=0} f" | cut -f2- | head -9
endbr64
sub    rsp,0x8
mov    edx,0x13ba
mov    edi,0x2
xor    eax,eax
lea    rsi,[rip+0xf89]        # 2004 <_IO_stdin_used+0x4>
call   1050 <__printf_chk@plt>
xor    eax,eax
add    rsp,0x8
```

**Reading the output.** The debug binary evaluated `assert(argc > 5 && ...)` with `argc == 1`, printed the failed expression and was killed by `abort` (exit status 134 = 128 + 6, SIGABRT). The release binary compiled the assertion away and printed `5050`. The instruction counts show that "optimised" does not mean "shorter": 22 instructions against 16, because of the unrolled body at addresses `11a0` to `11a9` (one `lea` adds two terms per trip). The debug build carries 6 `.debug*` sections, the release build none. In `dr4` the whole loop has disappeared: `main` loads the constant `0x13ba` (5050) into the register used for the `%d` argument and calls `printf`.

**Complexity and edge cases.** Debug build: $O(n)$ loop. Release with a visible constant argument: $O(1)$ at run time. If the assertion had side effects (`assert(i++ < n)`), the release build would silently lose them, which is a classic bug; keep assertions free of side effects.

### 5.3 Selecting the standard and reading feature macros

**Pseudocode.**

```text
for each of c++11, c++14, c++17, c++20, c++23:
    compile a program that prints __cplusplus, run it
compile a class with a defaulted <=> under c++17 and c++20
ask the preprocessor for the feature-test macros of c++20
program p2: print __cplusplus, __cpp_concepts, and the build kind
```

```text
$ for s in 11 14 17 20 23; do printf "c++$s: "; g++ -std=c++$s 
ver.cpp -o ver && ./ver; done
c++11: 201103
c++14: 201402
c++17: 201703
c++20: 202002
c++23: 202100
```

Source `spaceship.cpp` and the two compiles:

```text
#include <compare>
struct P {
    int a;
    auto operator<=>(const P&) const = default;
};
int main() { return P{1} < P{2} ? 0 : 1; }
```

```text
$ g++ -std=c++17 -c spaceship.cpp -o /dev/null 2>&1 | grep -m2 -E 
"error|warning"; echo "--- with c++20:"; g++ -std=c++20 -c 
spaceship.cpp -o /dev/null && echo compiled
spaceship.cpp:2:24: error: declaration of 'operator<=' as 
non-function
spaceship.cpp:2:32: error: expected ';' at end of member 
declaration
--- with c++20:
compiled
```

```text
$ g++ -dM -E -x c++ -std=c++20 /dev/null | grep -E 
"__cpp_(concepts|modules|lib_ranges|impl_three_way)" | sort
#define __cpp_concepts 202002L
#define __cpp_impl_three_way_comparison 201907L
```

The complete program compiled by this note's checker with `-std=c++20`:

```cpp
#include <cstdio>

int main() {
    std::printf("__cplusplus = %ld\n",
                static_cast<long>(__cplusplus));
#ifdef __cpp_concepts
    std::printf("concepts: %ld\n",
                static_cast<long>(__cpp_concepts));
#endif
#ifdef NDEBUG
    std::printf("build: release (NDEBUG defined)\n");
#else
    std::printf("build: assertions enabled\n");
#endif
}
```

*Output:*

```text
__cplusplus = 202002
concepts: 202002
build: assertions enabled
```

**Reading the output.** The version macro grows with each standard and the C++17 attempt to use `<=>` fails with a message that never mentions "C++20": the parser simply does not know the token. The feature-test macros confirm which features the selected standard enables. Program p2 prints 202002 because it was compiled with `-std=c++20`, shows that concepts are available, and reports `assertions enabled` because `NDEBUG` is not defined; adding `-DNDEBUG` would flip the last line.

**Complexity and edge cases.** Compile-time only. Mixing object files compiled with different standards can break ABI for some library types; use one standard per project. `-std=gnu++20` (the CMake default) permits extensions that other compilers reject.

### 5.4 Compile, assemble and link by hand

**Pseudocode.**

```text
main.cpp calls triple(14) declared in util.h
util.cpp defines triple
preprocess main.cpp (-E); count lines
compile to assembly (-S); show the calls
assemble both files (-c); list symbols with nm
link both -> run; link main.o alone -> error
two files including a header that defines sq -> error; add inline
```

Sources (`util.h`, `util.cpp`, `main.cpp`):

```text
#pragma once
int triple(int x);
```

```text
#include "util.h"
int triple(int x) { return 3 * x; }
```

```text
#include <cstdio>
#include "util.h"
int main() { std::printf("%d\n", triple(14)); }
```

Session:

```text
$ g++ -std=c++20 -E main.cpp -o main.ii && wc -l < main.ii && 
tail -3 main.ii
1056
int triple(int x);
# 3 "main.cpp" 2
int main() { std::printf("%d\n", triple(14)); }
```

```text
$ g++ -std=c++20 -S main.cpp -o main.s && grep -E "call" main.s
    call    _Z6triplei@PLT
    call    printf@PLT
```

```text
$ g++ -std=c++20 -c main.cpp && g++ -std=c++20 -c util.cpp && nm 
-C main.o | grep -E " (U|T) " ; echo ---; nm -C util.o | grep -E 
" (U|T) "
                 U triple(int)
0000000000000000 T main
                 U printf
---
0000000000000000 T triple(int)
```

```text
$ g++ main.o util.o -o app && ./app
42
```

```text
$ g++ main.o -o app_missing 2>&1 | grep -E "undefined|ld returned"
main.cpp:(.text+0xe): undefined reference to `triple(int)'
collect2: error: ld returned 1 exit status
```

```text
$ g++ a.cpp b.cpp -o dup 2>&1 | grep -E "multiple|first 
defined|ld returned"; sed -i "s/^int sq/inline int sq/" bad.h; 
g++ a.cpp b.cpp -o dup && echo "linked after adding inline"; cat 
bad.h
b.cpp:(.text+0x0): multiple definition of `sq(int)'; 
/tmp/ccXXXX.o:a.cpp:(.text+0x0): first defined here
collect2: error: ld returned 1 exit status
linked after adding inline
inline int sq(int x) { return x * x; }
```

```text
$ g++ -std=c++20 -save-temps -c main.cpp && ls main.*
main.cpp
main.ii
main.o
main.s
```

**Reading the output.** `-E` expanded a 3-line file into 1,056 lines: the preprocessor only pastes text; the last lines are the declaration from `util.h` and `main` itself. The assembly shows two calls, the mangled `_Z6triplei` and `printf`, both through the procedure linkage table (`@PLT`). `nm` reports `triple` as undefined (`U`) in `main.o` and defined (`T`) in `util.o`. Linking both gives `42`; linking `main.o` alone gives `undefined reference to 'triple(int)'` from the linker (`ld`, reported through `collect2`), not from the compiler. The duplicated header definition gives `multiple definition of 'sq(int)'` and the message `first defined here` points to the other object; the single word `inline` repairs it. `-save-temps` keeps the intermediate files `main.ii`, `main.s` and `main.o`.

**Complexity and edge cases.** Linking is roughly linear in the total symbol count. Edge cases: `#pragma once` or include guards prevent a header from being pasted twice *within one* translation unit, but do not prevent a definition from appearing in *two* units, which is the multiple-definition error; a declaration without any definition compiles but fails to link.

### 5.5 Static and shared libraries, and the loader

**Pseudocode.**

```text
greet.cpp defines greeting() returning "hello v1"; app.cpp prints it
static: compile, ar rcs libgreet.a, link, run, check NEEDED
shared: g++ -fPIC -shared, link, readelf NEEDED, ldd, run (fails)
fix 1: LD_LIBRARY_PATH=. ; fix 2: -Wl,-rpath,$ORIGIN
rebuild libgreet.so as v2 without relinking: run both apps
link order: -lgreet before app.cpp -> error
```

Sources (`greet.cpp`, `app.cpp`):

```text
#include "greet.h"
const char* greeting() { return "hello v1"; }
```

```text
#include <cstdio>
#include "greet.h"
int main() { std::printf("%s\n", greeting()); }
```

Static library:

```text
$ g++ -c greet.cpp && ar rcs libgreet.a greet.o && ar t 
libgreet.a && nm -C libgreet.a | grep " T " && g++ app.cpp -L. 
-lgreet -o app_static && ./app_static && readelf -d app_static | 
grep -c NEEDED.*greet
greet.o
0000000000000000 T greeting()
hello v1
0
```

Shared library, the failure and the two fixes:

```text
$ g++ -fPIC -shared greet.cpp -o libgreet.so && nm -D 
--defined-only libgreet.so | grep greeting && g++ app.cpp -L. 
-lgreet -o app_shared && readelf -d app_shared | grep -E "NEEDED" 
&& ldd app_shared | grep greet; ./app_shared
00000000000010f9 T _Z8greetingv
 0xADDR (NEEDED)             Shared library: [libgreet.so]
 0xADDR (NEEDED)             Shared library: [libc.so.6]
    libgreet.so => not found
./app_shared: error while loading shared libraries: libgreet.so: 
cannot open shared object file: No such file or directory
```

```text
$ LD_LIBRARY_PATH=. ./app_shared; g++ app.cpp -L. -lgreet 
-Wl,-rpath,"\$ORIGIN" -o app_rpath && readelf -d app_rpath | grep 
-E "RUNPATH|RPATH" && ldd app_rpath | grep greet && ./app_rpath
hello v1
 0xADDR (RUNPATH)            Library runpath: [$ORIGIN]
    libgreet.so => ./libgreet.so (0xADDR)
hello v1
```

Updating the shared library, then the static program, then the order of arguments:

```text
$ ./app_rpath; echo "(shared library replaced, app not relinked)";
hello v2
(shared library replaced, app not relinked)
```

```text
$ ./app_static; echo "(static app unchanged: library code was 
copied in)"; ls -l app_static | awk "{print \$5\" bytes\"}"
hello v1
(static app unchanged: library code was copied in)
16032 bytes
```

```text
$ g++ -c greet.cpp -o greet.o && ar rcs libgreet.a greet.o; g++ 
-L. -lgreet app.cpp -o app_bad 2>&1 | grep -E "undefined|ld 
returned"; g++ app.cpp -L. -lgreet -o app_ok && ./app_ok
app.cpp:(.text+0x9): undefined reference to `greeting()'
collect2: error: ld returned 1 exit status
hello v1
```

**Reading the output.** The static application shows no `NEEDED` entry for greet (count 0): the code was copied in. The shared application lists `libgreet.so` among its `NEEDED` libraries and `ldd` says `not found`, so the loader refuses to start it. `LD_LIBRARY_PATH=.` helps for one run; the `RUNPATH` of `$ORIGIN` makes the fix permanent for this executable (the literal `$ORIGIN` is expanded by the loader to the executable's directory, and in the shell it must be quoted or escaped). After the library was rebuilt as version 2 the *unchanged* dynamic executable printed `hello v2` while the static one still printed `hello v1`. Finally `-L. -lgreet app.cpp` failed because the archive was scanned before any symbol was needed (Section 4.2).

**Complexity and edge cases.** The loader's work is proportional to the number of libraries and symbols (symbol binding is lazy by default). Edge cases: incompatible changes in a shared library (a changed signature) break an unchanged executable at run time, which is why shared libraries carry version numbers (`libX.so.2`); static linking of `libstdc++` is possible but constrained by licensing and size.

### 5.6 A CMake project with tests, presets and a sanitizer option

**Pseudocode.**

```text
library geom (STATIC): area, perimeter of a Rect
executable app uses geom; executable geom_tests uses geom
tests use a mini harness: TEST registers, CHECK counts failures
configure with a preset, build, run ctest, run app
compare Debug and Release flags; run the asan preset
make one expectation wrong; observe ctest failure
```

`include/geom/geom.hpp` and `src/geom.cpp`:

```text
#pragma once
namespace geom {
struct Rect {
    double w, h;
};
double area(const Rect& r);
double perimeter(const Rect& r);
}  // namespace geom
```

```text
#include "geom/geom.hpp"
namespace geom {
double area(const Rect& r) { return r.w * r.h; }
double perimeter(const Rect& r) { return 2 * (r.w + r.h); }
}  // namespace geom
```

`CMakeLists.txt`:

```text
cmake_minimum_required(VERSION 3.23)
project(GeomDemo VERSION 1.0 LANGUAGES CXX)

option(ENABLE_SANITIZERS "Build with ASan and UBSan" OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_library(geom STATIC src/geom.cpp)
target_include_directories(geom PUBLIC include)
target_compile_features(geom PUBLIC cxx_std_20)
target_compile_options(geom PRIVATE -Wall -Wextra -Wpedantic)

add_executable(app src/main.cpp)
target_link_libraries(app PRIVATE geom)

enable_testing()
add_executable(geom_tests tests/test_geom.cpp)
target_link_libraries(geom_tests PRIVATE geom)
add_test(NAME geom_tests COMMAND geom_tests)

if(ENABLE_SANITIZERS)
  set(SAN_FLAGS -fsanitize=address,undefined)
  foreach(t geom app geom_tests)
    target_compile_options(${t} PRIVATE ${SAN_FLAGS})
    target_link_options(${t} PRIVATE ${SAN_FLAGS})
  endforeach()
endif()
```

`CMakePresets.json`:

```text
{
  "version": 6,
  "configurePresets": [
    {
      "name": "base",
      "hidden": true,
      "generator": "Ninja",
      "binaryDir": "${sourceDir}/build/${presetName}"
    },
    {
      "name": "debug",
      "inherits": "base",
      "cacheVariables": { "CMAKE_BUILD_TYPE": "Debug" }
    },
    {
      "name": "release",
      "inherits": "base",
      "cacheVariables": { "CMAKE_BUILD_TYPE": "Release" }
    },
    {
      "name": "asan",
      "inherits": "debug",
      "cacheVariables": { "ENABLE_SANITIZERS": "ON" }
    }
  ],
  "buildPresets": [
    { "name": "debug", "configurePreset": "debug" },
    { "name": "release", "configurePreset": "release" },
    { "name": "asan", "configurePreset": "asan" }
  ],
  "testPresets": [
    {
      "name": "debug",
      "configurePreset": "debug",
      "output": { "outputOnFailure": true }
    },
    {
      "name": "asan",
      "configurePreset": "asan",
      "output": { "outputOnFailure": true }
    }
  ]
}
```

`tests/mini.hpp` (the harness) and `tests/test_geom.cpp`:

```text
#pragma once
#include <cmath>
#include <cstdio>
#include <functional>
#include <vector>
struct Case {
    const char* name;
    std::function<void()> fn;
};
inline std::vector<Case>& registry() {
    static std::vector<Case> r;
    return r;
}
inline int& failures() {
    static int f = 0;
    return f;
}
struct Reg {
    Reg(const char* n, std::function<void()> f) {
        registry().push_back({n, std::move(f)});
    }
};
#define TEST(name)                                       \
    static void name();                                  \
    static Reg reg_##name(#name, name);                  \
    static void name()
#define CHECK(cond)                                      \
    do {                                                 \
        if (!(cond)) {                                   \
            std::printf("  FAILED %s:%d: %s\n", __FILE__, \
                        __LINE__, #cond);                \
            ++failures();                                \
        }                                                \
    } while (0)
#define CHECK_NEAR(a, b) CHECK(std::fabs((a) - (b)) < 1e-9)
inline int run_all() {
    for (auto& c : registry()) {
        int before = failures();
        c.fn();
        bool ok = failures() == before;
        std::printf("[%s] %s\n", ok ? " OK " : "FAIL", c.name);
    }
    return failures() == 0 ? 0 : 1;
}
```

```text
#include "geom/geom.hpp"
#include "mini.hpp"
TEST(area_of_rectangle) {
    CHECK_NEAR(geom::area({3.0, 4.0}), 12.0);
    CHECK_NEAR(geom::area({0.0, 9.0}), 0.0);
}
TEST(perimeter_of_rectangle) {
    CHECK_NEAR(geom::perimeter({3.0, 4.0}), 14.0);
}
int main() { return run_all(); }
```

Configure, build, test, run:

```text
$ cmake --list-presets 2>&1 | head -6
Available configure presets:

  "debug"
  "release"
  "asan"
```

```text
$ cmake --preset debug 2>&1 | tail -5
-- Detecting CXX compile features
-- Detecting CXX compile features - done
-- Configuring done (0.2s)
-- Generating done (0.0s)
-- Build files have been written to: proj/build/debug
```

```text
$ cmake --build --preset debug 2>&1 | sed "s/^\[[0-9]*\/[0-9]*\] 
//"
Building CXX object CMakeFiles/geom.dir/src/geom.cpp.o
Building CXX object CMakeFiles/app.dir/src/main.cpp.o
Linking CXX static library libgeom.a
Linking CXX executable app
Building CXX object 
CMakeFiles/geom_tests.dir/tests/test_geom.cpp.o
Linking CXX executable geom_tests
```

```text
$ cmake --preset debug >/dev/null && cmake --build --preset debug 
>/dev/null && ctest --preset debug 2>&1 | grep -v "^$" | head -12
Test project build/debug
    Start 1: geom_tests
1/1 Test #1: geom_tests .......................   Passed    0.00 
sec
100% tests passed, 0 tests failed out of 1
Total Test time (real) =   0.00 sec
```

```text
$ ./build/debug/app
area=13.50 perimeter=15.00
```

Build types, the cache, and the build directory:

```text
$ for p in debug release; do echo "== $p"; ninja -C build/$p -t 
commands | grep "src/geom.cpp.o" | head -1 | grep -o -E " 
-(O[0-3]|g|DNDEBUG|std=[^ ]+)" | tr "\n" " "; echo; done
== debug
 -g  -std=gnu++20
== release
 -O3  -DNDEBUG  -std=gnu++20
```

```text
$ cmake -S . -B build/q -G Ninja -DCMAKE_BUILD_TYPE=Release 
-DENABLE_SANITIZERS=ON >/dev/null && grep -E 
"^(CMAKE_BUILD_TYPE|ENABLE_SANITIZERS)" build/q/CMakeCache.txt
CMAKE_BUILD_TYPE:STRING=Release
ENABLE_SANITIZERS:BOOL=ON
```

```text
$ ls build; ls build/debug | head -8; grep -c . 
build/debug/compile_commands.json
asan
debug
release
CMakeCache.txt
CMakeFiles
CTestTestfile.cmake
Testing
app
build.ninja
cmake_install.cmake
compile_commands.json
20
```

The sanitizer preset, and the link error seen when the flags were applied to only some targets:

```text
$ cmake --preset asan >/dev/null && cmake --build --preset asan 
2>&1 | tail -1 && ctest --preset asan 2>&1 | grep -E "tests 
passed|Test +#"
[6/6] Linking CXX executable geom_tests
1/1 Test #1: geom_tests .......................   Passed    0.01 
sec
100% tests passed, 0 tests failed out of 1
```

```text
geom.cpp:3:(.text+0x34): undefined reference to
    `__ubsan_handle_type_mismatch_v1'
geom.cpp:3:(.text+0x55): undefined reference to
    `__asan_report_load8'
collect2: error: ld returned 1 exit status
```

A failing test (one expectation changed from 14 to 15), and the test binary run directly:

```text
$ ctest --preset debug   (a test expects 15 instead of 14)
Test project build/debug
    Start 1: geom_tests
1/1 Test #1: geom_tests .......................***Failed    0.00 
sec
[ OK ] area_of_rectangle
  FAILED tests/test_geom.cpp:8: std::fabs((geom::perimeter({3.0, 
4.0})) - (15.0)) < 1e-9
[FAIL] perimeter_of_rectangle
0% tests passed, 1 tests failed out of 1
Total Test time (real) =   0.00 sec
The following tests FAILED:
      1 - geom_tests (Failed)
Errors while running CTest
```

```text
$ ./build/debug/geom_tests
[ OK ] area_of_rectangle
[ OK ] perimeter_of_rectangle
```

A complete single-file version of the same idea, compiled and run by the checker:

```cpp
#include <cmath>
#include <cstdio>
#include <functional>
#include <vector>

struct Case {
    const char* name;
    std::function<void()> fn;
};

int failures = 0;

#define CHECK(c)                                                 \
    do {                                                         \
        if (!(c)) {                                              \
            std::printf("  FAILED line %d: %s\n", __LINE__, #c); \
            ++failures;                                          \
        }                                                        \
    } while (0)

double mean(const std::vector<int>& v) {
    long total = 0;
    for (int x : v) total += x;
    return static_cast<double>(total) / v.size();
}

int main() {
    std::vector<Case> tests;
    tests.push_back({"mean_of_four", [] {
                         CHECK(std::fabs(mean({4, 8, 15, 16}) -
                                         10.75) < 1e-9);
                     }});
    tests.push_back(
        {"mean_of_one", [] { CHECK(mean({7}) == 7.0); }});
    tests.push_back({"wrong_expectation",
                     [] { CHECK(mean({1, 2}) == 2.0); }});
    int bad = 0;
    for (const Case& c : tests) {
        int before = failures;
        c.fn();
        bool ok = failures == before;
        if (!ok) ++bad;
        std::printf("[%s] %s\n", ok ? " OK " : "FAIL", c.name);
    }
    std::printf("%zu run, %d failed\n", tests.size(), bad);
    return 0;
}
```

*Output:*

```text
[ OK ] mean_of_four
[ OK ] mean_of_one
  FAILED line 36: mean({1, 2}) == 2.0
[FAIL] wrong_expectation
3 run, 1 failed
```

The same test written for the two real frameworks (**not executed**, the libraries are not installed here):

```text
// GoogleTest
#include <gtest/gtest.h>
TEST(Geom, Area) {
    EXPECT_NEAR(geom::area({3.0, 4.0}), 12.0, 1e-9);
}

// Catch2 (v3)
#include <catch2/catch_test_macros.hpp>
#include <catch2/matchers/catch_matchers_floating_point.hpp>
TEST_CASE("area of a rectangle") {
    using Catch::Matchers::WithinAbs;
    REQUIRE_THAT(geom::area({3.0, 4.0}), WithinAbs(12.0, 1e-9));
}
```

```text
# CMake: fetch GoogleTest at configure time (not executed)
include(FetchContent)
FetchContent_Declare(googletest
  GIT_REPOSITORY https://github.com/google/googletest.git
  GIT_TAG v1.14.0)
FetchContent_MakeAvailable(googletest)
target_link_libraries(geom_tests PRIVATE GTest::gtest_main)
include(GoogleTest)
gtest_discover_tests(geom_tests)
```

**Reading the output.** `--list-presets` shows the three user presets (the hidden `base` is not listed). Configuring writes `build/debug`; the build prints the targets in dependency order, library first, then `app`, then the test executable; `ctest` reports `100% tests passed`. The `app` prints `area=13.50 perimeter=15.00`. The Ninja command lines confirm the flags per build type: `-g -std=gnu++20` for Debug and `-O3 -DNDEBUG -std=gnu++20` for Release, and `CMakeCache.txt` holds the choices (`CMAKE_BUILD_TYPE:STRING=Release`, `ENABLE_SANITIZERS:BOOL=ON` for the ad-hoc build). The directory listing shows `compile_commands.json` next to `build.ninja`. The `asan` preset configures a separate directory and its tests pass under ASan and UBSan. The link error `undefined reference to '__asan_report_load8'` is the symptom of instrumenting a library without also passing the flag when linking the executables that use it; the final CMakeLists applies the flags to `geom`, `app` and `geom_tests` alike. With the changed expectation, CTest prints `***Failed` and, because the preset sets `outputOnFailure`, the harness's line `FAILED tests/test_geom.cpp:8: ...` and the expression; run directly, the test binary shows each test's verdict. The single-file program prints `OK, OK, FAIL` and `3 run, 1 failed`; its failing test (`mean({1, 2}) == 2.0`, where the true mean is 1.5) is intentional.

**Complexity and edge cases.** A no-change rebuild is $O(\text{files})$ stat calls; a changed header rebuilds its dependents. Edge cases: changing `CMAKE_BUILD_TYPE` in an existing build directory is allowed but error-prone, so prefer one directory per preset; multi-config generators (Visual Studio, Xcode) ignore `CMAKE_BUILD_TYPE` and take `--config`; floating-point equality in tests must use a tolerance.

### 5.7 clang-format and clang-tidy

**Pseudocode.**

```text
messy.cpp: valid code with no layout rules
clang-format (Google style, 4-space indent) -> formatted copy
dry run counts the formatting violations
tidy.cpp: NULL, an index loop, a moved-from string reused
clang-tidy with three families -> list findings
clang-tidy with .clang-tidy (WarningsAsErrors) -> error, status 1
```

Before and after formatting:

```text
#include <iostream>
#include <vector>
int  total(const std::vector<int>&v){int t=0;
for(int x:v){if(x>0){t+=x;}else{t-=1;}}
return t;}
struct   Point{int x,y;
  Point(int a,int b):x(a),y(b){}};
int main(){std::vector<int> v{1,-2,3};
std::cout<<total(v)<<"\n";Point p(1,2);
return p.x-1;}
```

```text
#include <iostream>
#include <vector>
int total(const std::vector<int>& v) {
    int t = 0;
    for (int x : v) {
        if (x > 0) {
            t += x;
        } else {
            t -= 1;
        }
    }
    return t;
}
struct Point {
    int x, y;
    Point(int a, int b) : x(a), y(b) {}
};
int main() {
    std::vector<int> v{1, -2, 3};
    std::cout << total(v) << "\n";
    Point p(1, 2);
    return p.x - 1;
}
```

```text
$ clang-format --dry-run messy.cpp 2>&1 | grep -c "warning:"; 
clang-format messy.cpp > tidy_out.cpp; wc -l < tidy_out.cpp
55
23
```

Source `tidy.cpp` and the findings:

```text
#include <string>
#include <utility>
#include <vector>
void take(std::string s);
int count(std::vector<int> v) {
    int n = 0;
    for (unsigned i = 0; i < v.size(); i++) n += v[i];
    int* p = NULL;
    (void)p;
    return n;
}
void f() {
    std::string s = "x";
    take(std::move(s));
    take(s);
}
```

```text
$ clang-tidy tidy.cpp 
-checks="-*,bugprone-*,modernize-*,performance-*" -- -std=c++20 
2>&1 | grep -E "warning:" | sed "s/^tidy.cpp://"
tidy.cpp:5:5: warning: use a trailing return type for this 
function [modernize-use-trailing-return-type]
tidy.cpp:7:5: warning: use range-based for loop instead 
[modernize-loop-convert]
tidy.cpp:8:14: warning: use nullptr [modernize-use-nullptr]
tidy.cpp:15:10: warning: 's' used after it was moved 
[bugprone-use-after-move]
```

The `.clang-tidy` file and the effect of `WarningsAsErrors`:

```text
Checks: "-*,bugprone-*,performance-*"
WarningsAsErrors: "bugprone-use-after-move"
```

```text
$ clang-tidy tidy.cpp -- -std=c++20 2>&1 | grep -E 
"warning:|error:"; echo "exit status: $(clang-tidy tidy.cpp -- 
-std=c++20 >/dev/null 2>&1; echo $?)"
tidy.cpp:15:10: error: 's' used after it was moved 
[bugprone-use-after-move,-warnings-as-errors]
exit status: 1
```

**Reading the output.** The same tokens appear before and after formatting; only whitespace and line breaks changed (10 lines became 23), and the file still compiles and behaves identically. The tidy run lists four findings: the trailing-return-type suggestion on `count`, the index loop that should be a range `for` (line 7), `NULL` that should be `nullptr` (line 8) and, importantly, `'s' used after it was moved` at line 15, a real bug (the second `take(s)` reads a moved-from string). `modernize-*` findings are advice; the `bugprone-*` finding is a defect, and with the configuration file it becomes an `error` and the tool exits with status 1, which is what makes a CI step fail.

**Complexity and edge cases.** clang-format is linear in file size; clang-tidy is as slow as a compile because it parses the file. The suggestion about the by-value `std::vector` parameter did not appear, so absence of a finding is not proof of quality. Edge cases: formatting must be run on the whole tree once so later diffs are small; generated code and third-party code should be excluded.

### 5.8 Debugging with GDB

**Pseudocode.**

```text
stats.cpp: mean(a, n) sums an array and divides
build with -g -O0; run under gdb in batch mode:
  break mean; run; bt; info args; next; next; info locals
  print a[1]; print *a@4; ptype a; finish
second session: conditional breakpoint (i == 2), x/4dw, watch total
third program crash.cpp: ratio(a, b) = a / b with b = 0
  run; bt; print a; print b; up; info locals
```

Source `stats.cpp`:

```text
#include <cstdio>

double mean(const int* a, int n) {
    int total = 0;
    for (int i = 0; i < n; ++i) {
        total += a[i];
    }
    return static_cast<double>(total) / n;
}

int main() {
    int data[4] = {4, 8, 15, 16};
    double m = mean(data, 4);
    std::printf("mean=%.2f\n", m);
    return 0;
}
```

Session 1 (stepping and inspection):

```text
$ gdb -q -batch -ex "break mean" -ex run -ex bt -ex "info args" 
-ex "next" -ex "next" -ex "info locals" -ex "print a[1]" -ex 
"print *a@4" -ex "ptype a" -ex "finish" ./stats 2>&1
Breakpoint 1 at 0x1178: file stats.cpp, line 4.
[Thread debugging using libthread_db enabled]
Using host libthread_db library 
"/lib/x86_64-linux-gnu/libthread_db.so.1".

Breakpoint 1, mean (a=0xADDR, n=4) at stats.cpp:4
4       int total = 0;
#0  mean (a=0xADDR, n=4) at stats.cpp:4
#1  0xADDR in main () at stats.cpp:13
a = 0xADDR
n = 4
5       for (int i = 0; i < n; ++i) {
6           total += a[i];
i = 0
total = 0
$1 = 8
$2 = {4, 8, 15, 16}
type = const int *
0xADDR in main () at stats.cpp:13
13      double m = mean(data, 4);
Value returned is $3 = 10.75
```

Session 2 (conditional breakpoint, memory, watchpoint):

```text
$ gdb -q -batch -ex "break stats.cpp:6 if i == 2" -ex run -ex 
"print total" -ex "x/4dw a" -ex "watch total" -ex continue -ex 
continue -ex "info breakpoints" -ex "delete" -ex continue ./stats 
2>&1 | grep -v -E "libthread_db|^\\[Thread"
Breakpoint 1 at 0x1188: file stats.cpp, line 6.

Breakpoint 1, mean (a=0xADDR, n=4) at stats.cpp:6
6           total += a[i];
$1 = 12
0xADDR: 4   8   15  16
Hardware watchpoint 2: total

Hardware watchpoint 2: total

Old value = 12
New value = 27
mean (a=0xADDR, n=4) at stats.cpp:5
5       for (int i = 0; i < n; ++i) {

Hardware watchpoint 2: total

Old value = 27
New value = 43
mean (a=0xADDR, n=4) at stats.cpp:5
5       for (int i = 0; i < n; ++i) {
Num     Type           Disp Enb Address            What
1       breakpoint     keep y   0xADDR in mean(int const*, int) 
at stats.cpp:6
    stop only if i == 2
    breakpoint already hit 1 time
2       hw watchpoint  keep y                      total
    breakpoint already hit 2 times
mean=10.75
[Inferior 1 (process PID) exited normally]
```

Source `crash.cpp` and session 3 (post-mortem of a crash):

```text
#include <cstdio>
int ratio(int a, int b) { return a / b; }
int main(int argc, char**) {
    int zero = argc - 1;
    std::printf("%d\n", ratio(10, zero));
}
```

```text
$ gdb -q -batch -ex run -ex bt -ex "print a" -ex "print b" -ex up 
-ex "info locals" ./crash 2>&1 | grep -v -E 
"libthread_db|^\\[Thread"

Program received signal SIGFPE, Arithmetic exception.
0xADDR in ratio (a=10, b=0) at crash.cpp:2
2   int ratio(int a, int b) { return a / b; }
#0  0xADDR in ratio (a=10, b=0) at crash.cpp:2
#1  0xADDR in main (argc=1) at crash.cpp:5
$1 = 10
$2 = 0
#1  0xADDR in main (argc=1) at crash.cpp:5
5       std::printf("%d\n", ratio(10, zero));
zero = 0
```

**Reading the output.** In session 1 the program stopped in `mean (a=..., n=4)` at line 4; `bt` shows `main` as frame 1. After two `next` commands the loop had started (`i = 0`, `total = 0`), `print *a@4` displayed the whole array and `ptype a` gave `const int *`. `finish` ran to the end of `mean` and printed `Value returned is $3 = 10.75`, the mean of 4, 8, 15, 16. Session 2: the breakpoint stopped only when `i == 2`, where `total` is already 12 (4 + 8); `x/4dw a` showed four decimal words; the watchpoint then reported the changes 12 to 27 and 27 to 43 at the end of each iteration (the stop is reported at the next statement), and `info breakpoints` shows the hit counts. In session 3 the program died with `SIGFPE` in `ratio (a=10, b=0)`; `bt` shows that `main` passed `zero`; `up` moved to frame 1 and `info locals` showed `zero = 0`, which comes from `argc - 1` with `argc == 1`.

**Complexity and edge cases.** A software watchpoint (when the hardware has no free debug register) slows execution by orders of magnitude; hardware watchpoints are almost free but limited in number. Edge cases: in an optimised build variables may show `<optimized out>` and `next` may jump around; frames can be inlined; use a `-O0 -g` or `-Og -g` build to debug.

### 5.9 AddressSanitizer, LeakSanitizer and UBSan

**Pseudocode.**

```text
build each program with -g -O1 -fno-omit-frame-pointer
  -fsanitize=address (or =undefined)
uaf.cpp : new, delete, then read          -> heap-use-after-free
hbo.cpp : loop i <= 4 over int[4] on heap -> heap-buffer-overflow
sbo.cpp : strcpy 13 bytes into char[8]    -> stack-buffer-overflow
leak.cpp: pointer overwritten before free -> LeakSanitizer
ub.cpp  : overflow, shift, index          -> UBSan messages
repeat ub.cpp with -fno-sanitize-recover  -> stops at first error
```

Sources (all contain deliberate defects, so they are shown as text):

```text
#include <cstdio>
int main() {
    int* p = new int(42);
    delete p;
    std::printf("%d\n", *p);
}
```

```text
#include <cstdio>
int main() {
    int* a = new int[4]{1, 2, 3, 4};
    int total = 0;
    for (int i = 0; i <= 4; ++i) total += a[i];
    std::printf("%d\n", total);
    delete[] a;
}
```

```text
#include <cstdio>
#include <cstring>
int main() {
    char name[8];
    std::strcpy(name, "quantitative");
    std::printf("%s\n", name);
}
```

```text
#include <cstdio>
int* make() { return new int[10]; }
int main() {
    int* p = make();
    p[0] = 1;
    p = nullptr;
    std::printf("done\n");
}
```

```text
#include <climits>
#include <cstdio>
int main(int argc, char**) {
    int big = INT_MAX - 1 + argc;      // argc is 1, so INT_MAX
    int r = big + argc;                // signed overflow
    int sh = 31 + argc;                // 32
    int s = 1 << sh;                   // shift too large
    int arr[3] = {1, 2, 3};
    int idx = 2 + argc;                // 3
    std::printf("%d %d %d\n", r, s, arr[idx]);
}
```

Reports (filtered to the informative lines):

```text
$ g++ -std=c++20 -g -O1 -fno-omit-frame-pointer 
-fsanitize=address uaf.cpp -o uaf && ./uaf 2>&1 | grep -E 
'ERROR|READ of|in main|freed by|allocated by|SUMMARY'
==PID==ERROR: AddressSanitizer: heap-use-after-free on address 
0xADDR at pc 0xADDR bp 0xADDR sp 0xADDR
READ of size 4 at 0xADDR thread T0
    #0 0xADDR in main san/uaf.cpp:5
freed by thread T0 here:
    #1 0xADDR in main san/uaf.cpp:4
previously allocated by thread T0 here:
    #1 0xADDR in main san/uaf.cpp:3
SUMMARY: AddressSanitizer: heap-use-after-free san/uaf.cpp:5 in 
main
```

```text
$ g++ -std=c++20 -g -O1 -fno-omit-frame-pointer 
-fsanitize=address hbo.cpp -o hbo && ./hbo 2>&1 | grep -E 
'ERROR|READ of|in main|located|SUMMARY'
==PID==ERROR: AddressSanitizer: heap-buffer-overflow on address 
0xADDR at pc 0xADDR bp 0xADDR sp 0xADDR
READ of size 4 at 0xADDR thread T0
    #0 0xADDR in main san/hbo.cpp:5
0xADDR is located 0 bytes after 16-byte region [0xADDR,0xADDR)
allocated by thread T0 here:
    #1 0xADDR in main san/hbo.cpp:3
SUMMARY: AddressSanitizer: heap-buffer-overflow san/hbo.cpp:5 in 
main
```

```text
$ g++ -std=c++20 -g -O1 -fno-omit-frame-pointer 
-fsanitize=address -w sbo.cpp -o sbo && ./sbo 2>&1 | grep -E 
'ERROR|WRITE of|in main|located in stack|name|SUMMARY'
==PID==ERROR: AddressSanitizer: stack-buffer-overflow on address 
0xADDR at pc 0xADDR bp 0xADDR sp 0xADDR
WRITE of size 13 at 0xADDR thread T0
    #1 0xADDR in main san/sbo.cpp:5
Address 0xADDR is located in stack of thread T0 at offset 32 in 
frame
    #0 0xADDR in main san/sbo.cpp:3
    [32, 40) 'name' (line 4) <== Memory access at offset 32 
partially overflows this variable
SUMMARY: AddressSanitizer: stack-buffer-overflow 
/usr/include/x86_64-linux-gnu/bits/string_fortified.h:79 in strcpy
```

```text
$ g++ -std=c++20 -g -O1 -fno-omit-frame-pointer 
-fsanitize=address leak.cpp -o leak && ./leak 2>&1 | grep -E 
'ERROR|^done|Direct leak|in make|SUMMARY'
==PID==ERROR: LeakSanitizer: detected memory leaks
Direct leak of 40 byte(s) in 1 object(s) allocated from:
    #1 0xADDR in make() san/leak.cpp:2
SUMMARY: AddressSanitizer: 40 byte(s) leaked in 1 allocation(s).
```

```text
$ g++ -std=c++20 -g -O1 -fsanitize=undefined ub.cpp -o ub && ./ub 
2>&1 | grep "runtime error" | sed "s/^ub.cpp://"
5:9: runtime error: signed integer overflow: 1 + 2147483647 
cannot be represented in type 'int'
7:15: runtime error: shift exponent 32 is too large for 32-bit 
type 'int'
10:44: runtime error: index 3 out of bounds for type 'int [3]'
10:16: runtime error: load of address 0xADDR with insufficient 
space for an object of type 'int'
```

```text
$ g++ -std=c++20 -g -O1 -fsanitize=address,undefined 
-fno-sanitize-recover=undefined ub.cpp -o ub2 && ./ub2 2>&1 | 
grep -c "runtime error"; echo "exit=${PIPESTATUS[0]}"
1
exit=1
```

**Reading the output.** Each ASan report has the same anatomy: the *kind* (`heap-use-after-free`), the *access* (`READ of size 4`), the *location* in the program (the `#0` frame at `uaf.cpp:5`), and the history of the memory (where it was freed and allocated). The use-after-free report points to line 5 (the read), line 4 (the `delete`) and line 3 (the `new`): that is the complete story of the bug. The heap overflow is described relative to the block (`0 bytes after 16-byte region`). For the stack overflow ASan prints the frame layout: the variable `name` occupies `[32, 40)` and the 13-byte write overflows it; the summary names `strcpy`, because the write happens inside the library function. LeakSanitizer reports at exit a `Direct leak of 40 byte(s)` allocated in `make()` (ten `int`, 40 bytes) because the only pointer was overwritten with `nullptr`. UBSan printed four lines for one run, including `signed integer overflow: 1 + 2147483647`, `shift exponent 32 is too large` and `index 3 out of bounds for type 'int [3]'`; with `-fno-sanitize-recover=undefined` the program stopped after the first (count 1, status 1).

**Complexity and edge cases.** Typical slowdown is about 2 times for ASan (documented, not measured here). Edge cases: `-O1` keeps traces readable while `-O2` may inline frames away; ASan and MSan cannot be combined in one binary; some defects are found only if the test reaches them; ASan does not detect uninitialised reads.

### 5.10 Uninitialised reads and static analysis

**Pseudocode.**

```text
uninit.cpp: x is set only if argc > 5, then read in an if
MSan attempt: clang++ -fsanitize=memory  -> link fails here (shown)
Valgrind memcheck with --track-origins=yes -> report
analyze.cpp: malloc without null check, double free, leak
gcc -fanalyzer and clang --analyze -> compare findings
```

Sources `uninit.cpp` and `analyze.cpp`:

```text
#include <cstdio>
int main(int argc, char**) {
    int x;
    if (argc > 5) x = 1;
    if (x > 0) std::printf("positive\n");
    else std::printf("not positive\n");
}
```

```text
#include <cstdlib>
#include <cstdio>
int* make(int n) {
    int* p = static_cast<int*>(std::malloc(n * sizeof(int)));
    p[0] = n;
    return p;
}
void use(bool twice) {
    int* a = make(4);
    std::free(a);
    if (twice) std::free(a);
}
int leak_it() {
    int* b = make(2);
    return b[0];
}
int main() { use(true); return leak_it(); }
```

MSan attempt and the Valgrind report:

```text
$ clang++ -std=c++20 -g -O1 -fsanitize=memory uninit.cpp
      -o uninit_msan
/usr/bin/ld: cannot find .../libclang_rt.msan-x86_64.a: No such
file or directory
(the MSan runtime library is not installed in this environment)
```

```text
$ valgrind -q --track-origins=yes ./uninit 2>&1 | sed -E 
"s/^==[0-9]+== //" | grep -v "^$"
Conditional jump or move depends on uninitialised value(s)
   at 0xADDR: main (uninit.cpp:5)
 Uninitialised value was created by a stack allocation
   at 0xADDR: main (uninit.cpp:2)
positive
```

Static analysers:

```text
$ g++ -std=c++20 -O0 -fanalyzer -c analyze.cpp -o /dev/null 2>&1 
| grep -E "warning:|note:.*(allocated|first|second|leak)"|sed 
"s#^analyze.cpp:##" | head -12
5:10: warning: dereference of possibly-NULL 'p' [CWE-690] 
[-Wanalyzer-possible-null-dereference]
11:25: warning: double-'free' of 'a' [CWE-415] 
[-Wanalyzer-double-free]
15:15: warning: leak of 'b' [CWE-401] [-Wanalyzer-malloc-leak]
```

```text
$ clang++ -std=c++20 --analyze -Xanalyzer -analyzer-output=text 
analyze.cpp -o /dev/null 2>&1 | grep -E "warning:" | sed 
"s#^analyze.cpp:##"
11:16: warning: Attempt to free released memory [unix.Malloc]
15:5: warning: Potential leak of memory pointed to by 'b' 
[unix.Malloc]
```

**Reading the output.** The MSan build could not be linked because the runtime archive is missing, so no MSan report is shown and none is claimed; what MSan would report is described in Section 2.11. Valgrind ran the *unmodified* binary and printed `Conditional jump or move depends on uninitialised value(s)` at `uninit.cpp:5` (the `if (x > 0)`), and its origin tracking added `Uninitialised value was created by a stack allocation` at `uninit.cpp:2` (the declaration of `x`). The program printed `positive`, which shows the hazard: the output looks plausible, and may change with compiler flags. GCC's analyser found three problems in the allocation code, Clang's two; the gap (the possible-null dereference) shows that analysers are complementary. Both identified the double free at line 11 and the leak of `b` through `leak_it`.

**Complexity and edge cases.** Valgrind slows a program by 10 to 50 times (documented). Static analysers bound the paths they explore, so they may miss deep paths and report impossible ones; read the path notes before trusting a finding.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: Which stage reports the error?

**Problem.** A build prints four different messages for four files. State which program of the toolchain produced each and what to change. (a) `fatal error: util.h: No such file or directory`; (b) `error: 'triplee' was not declared in this scope`; (c) ``undefined reference to `triple(int)'``; (d) `error while loading shared libraries: libgreet.so: cannot open shared object file`.

**Given.** The four message texts; the stage table of Section 2.5 and the sessions of Sections 5.4 and 5.5.

**Required.** The stage and the repair for each message.

**Concept.** Each stage has its own class of errors: preprocessor (files), compiler (names and types), linker (symbols), loader (shared objects at start-up).

**Approach.** Look at *what kind of object* the message talks about: a file to include, a name in source, a symbol, or a library file at run time.

**Solution.**

1. (a) `#include` could not locate a file: this happens while *preprocessing*. Repair: correct the file name, or add its directory with `-I` (in CMake, `target_include_directories`).
2. (b) A name is not declared: the *compiler proper* (a typo here). Repair: fix the spelling or add the declaration or header.
3. (c) The compile succeeded; the *linker* found `U triple(int)` with no provider, exactly as in `cl5`. Repair: add the object or library that defines it (`util.cpp`, or `-lutil`), after the objects that use it.
4. (d) The program linked fine (the `NEEDED` entry exists), but at *start-up* the *loader* cannot find the file. Repair: set `RUNPATH` (`-Wl,-rpath,'$ORIGIN'`), install the library in a standard directory, or use `LD_LIBRARY_PATH` for a test.

**Answer.** (a) preprocessor, (b) compiler, (c) linker, (d) loader.

**Interpretation.** The same words "cannot find" mean four different things; the tool name in the message (`cc1plus`, `ld`/`collect2`, `ld.so`) or the point at which it appears (build time or run time) identifies the stage.

### Worked Example 2: Debug versus release, quantitatively

**Problem.** For `loop.cpp` (Section 5.2) explain the two exit statuses, evaluate the constant that the release build computes and compare the code sizes.

**Given.** `sum_to(100)`, `argc == 1`, the sessions `dr1` to `dr4`.

**Required.** (i) Exit statuses; (ii) the value and hexadecimal form of the folded constant; (iii) instruction counts.

**Concept.** `assert` removal by `NDEBUG`; closed form of the arithmetic series; constant folding; loop unrolling.

**Approach.** Apply the macro rule, compute $n(n+1)/2$, convert to hex, then compare counts from the disassembly.

**Solution.**

1. Debug: `NDEBUG` undefined, so `assert(argc > 5 && ...)` is evaluated with $\mathrm{argc} = 1$: false, so `abort()` raises SIGABRT, and the shell reports $128 + 6 = 134$.
2. Release: `assert` is `((void)0)`; `sum_to(100)` runs and prints the sum, exit status 0.
3. Constant: $100 \cdot 101 / 2 = 5050$. In hex, divide by 16 repeatedly: $5050 = 315 \cdot 16 + 10$ (digit `a`), $315 = 19 \cdot 16 + 11$ (digit `b`), $19 = 1 \cdot 16 + 3$ (digit `3`), $1$ (digit `1`). Reading upward: `0x13ba`.
4. In the folded `main` (`dr4`) the compiler emits `mov edx, 0x13ba`: the loop is gone.
5. For the version where `sum_to` is `noinline`, the instruction counts are 16 (debug) and 22 (release): more instructions, because of unrolling by two, but about half the iterations.

**Answer.** 134 and 0; 5050 = `0x13ba`; 16 and 22 instructions.

**Interpretation.** A benchmark that calls `sum_to(100)` with a constant in a release build measures nothing: the work was done at compile time. Use values the compiler cannot know, or prevent folding.

### Worked Example 3: Static or shared after a library fix

**Problem.** A library `libgreet` returns `hello v1`. Two programs use it: `app_static` (linked with `libgreet.a`) and `app_rpath` (linked with `libgreet.so`, `RUNPATH` `$ORIGIN`). The library source is changed to return `hello v2`, and only `libgreet.so` is rebuilt and copied next to the programs. What does each program print? What happens if `libgreet.so` is deleted instead?

**Given.** Sessions `lib1` to `lib5`.

**Required.** The three outputs.

**Concept.** Where the library code lives after linking.

**Approach.** Ask whether the executable *contains* the code or only *names* the library.

**Solution.**

1. `app_static`: the code of `greeting()` was copied into the executable at link time (`readelf` showed no greet `NEEDED`); the new `.so` is never consulted. It prints `hello v1`.
2. `app_rpath`: the executable records the name `libgreet.so` and the loader reads the file at each start; the `RUNPATH` `$ORIGIN` finds the new file. It prints `hello v2`, as in `lib4`.
3. If `libgreet.so` is deleted, `app_static` still runs; `app_rpath` fails before `main` with `cannot open shared object file`, as in `lib2`.

**Answer.** `hello v1`, `hello v2`, and a loader error for the shared program.

**Interpretation.** Dynamic linking gives instant updates (good for security fixes) and instant breakage (a bad update or missing file); static linking gives reproducibility at the price of rebuilding every program for a fix.

### Worked Example 4: Reading the CMake graph

**Problem.** For the project of Section 5.6 determine, for each of `geom`, `app` and `geom_tests`, (i) which include directories and which warning flags apply, and (ii) the flags of a Release build of `geom.cpp`.

**Given.** `CMakeLists.txt` of Section 5.6 and the output `cm5`.

**Required.** Effective properties of the three targets and the Release flags.

**Concept.** $\mathrm{Eff}(T) = P_T \cup B_T \cup \bigcup_L (B_L \cup I_L)$.

**Approach.** Write the sets for `geom`, then substitute into the two users.

**Solution.**

1. For `geom`: $P = \{-\mathrm{Wall}, -\mathrm{Wextra}, -\mathrm{Wpedantic}\}$, $B = \{\mathrm{include}, \mathrm{cxx\_std\_20}\}$, $I = \varnothing$.
2. `app` and `geom_tests` declare nothing of their own and link `geom`: $\mathrm{Eff} = B_{\mathrm{geom}} = \{\mathrm{include}, \mathrm{cxx\_std\_20}\}$ for both.
3. So the warning flags apply only when compiling `geom.cpp`; `app` and the tests are compiled without them (unless added to their own targets).
4. Release flags of `geom.cpp`: the build type adds `-O3 -DNDEBUG`; the standard requirement adds `-std=gnu++20`; the private options add the three warnings. `cm5` shows `-O3 -DNDEBUG -std=gnu++20` (it filtered out the warning flags by design).

**Answer.** `geom`: include, C++20, three warnings; `app` and `geom_tests`: include and C++20 only; Release adds `-O3 -DNDEBUG`.

**Interpretation.** If the team wants warnings on the tests too, the right fix is a shared interface target (for instance `project_warnings`) linked PRIVATE by all three, not a global `CMAKE_CXX_FLAGS`.

### Worked Example 5: A shadow-byte check by hand

**Problem.** ASan is used on `int* p = new int[5];`, 20 bytes. For the reads `p[4]` and `p[5]` decide whether ASan reports an error and, if so, what distance it prints.

**Given.** Shadow rule: shadow byte $k$ for an 8-byte group; access of $s$ bytes at address $A$ allowed iff $k = 0$ or $(A \bmod 8) + s \le k$. Block starts at an 8-byte aligned address $A_0$.

**Required.** The shadow bytes and the verdicts.

**Concept.** Shadow memory and partial groups (Section 2.10).

**Approach.** Split 20 bytes into 8-byte groups, then test each access.

**Solution.**

1. $20 = 8 + 8 + 4$: the first two groups are fully addressable ($k = 0$), the third has $k = 4$ (first 4 bytes addressable), the fourth group is a red zone (negative).
2. `p[4]` is at $A_0 + 16$, $s = 4$: group 3, $A \bmod 8 = 0$, so $0 + 4 \le 4$ holds: allowed (it is the last element).
3. `p[5]` is at $A_0 + 20$, $s = 4$: still in group 3 but $A \bmod 8 = 4$, so $4 + 4 = 8 \le 4$ is false: error.
4. The access starts 0 bytes after the end of the 20-byte region.

**Answer.** `p[4]` is fine; `p[5]` is reported as a `heap-buffer-overflow`, `READ of size 4`, `0 bytes after 20-byte region`.

**Interpretation.** Because ASan tracks partial groups exactly, even an overflow by a single element in a block whose size is not a multiple of 8 is caught.

---

## 7. Comparative Analysis

### 7.1 Which tool for which problem

| Dimension | Compiler warnings | clang-tidy | Static analyser | Sanitizers | Valgrind | GDB |
|---|---|---|---|---|---|---|
| Runs the program | no | no | no | yes | yes | yes |
| Needs a test input | no | no | no | yes | yes | yes |
| Needs recompilation | n/a | no (reads flags) | no | yes | no | yes (`-g`) |
| Finds bugs on unexecuted paths | local ones | pattern ones | many | no | no | no |
| False positives | few | some | some | none (reports are real) | none | none |
| Cost | negligible | compile-like | high | about 2x run time | 10 to 50x | interactive |
| Typical use | every build | every commit | nightly or CI | every test run | when rebuild is hard | known failure |

The key difference to remember: static tools reason about code that *could* run and may be wrong in either direction; dynamic tools observe code that *did* run and are exact but incomplete.

### 7.2 Static or dynamic library

| Criterion | Static `.a` | Dynamic `.so` |
|---|---|---|
| Deployment | one file | program plus library files |
| Security fix in the library | rebuild and redeploy each program | replace one file |
| Start-up | no library search | loader search and relocation |
| Memory per process | each has a copy | code pages shared |
| ABI sensitivity | none after linking | library and program must agree |
| Plug-ins (loaded on demand) | impossible | `dlopen` |
| Position-independent code needed | no | yes (`-fPIC`) |
| Typical choice | tools, containers, reproducible binaries | OS components, plug-ins, big shared dependencies |

### 7.3 Ways to build a project

| Aspect | Hand-typed `g++` | Makefile | CMake + Ninja |
|---|---|---|---|
| Dependency tracking | none | manual or `-MMD` | automatic |
| Portability | none | Unix | compilers and platforms |
| Out-of-source build directories | manual | by convention | built in |
| Several configurations | retype flags | duplicate rules | presets, build types |
| IDE and tool support | none | limited | `compile_commands.json`, presets |
| Learning cost | none | medium | medium to high |

### 7.4 GoogleTest, Catch2 and a home-made harness

| Aspect | GoogleTest | Catch2 | Mini harness (Section 5.6) |
|---|---|---|---|
| Style | `TEST(Suite, Name)` | `TEST_CASE`, sections | `TEST(name)` |
| Matchers and mocks | GoogleMock | matchers | none |
| Test discovery in CTest | `gtest_discover_tests` | `catch_discover_tests` | one test = one executable |
| Dependencies | library | header or library | none |
| When to prefer | large codebases, mocking | readable small tests | teaching, no-dependency demos |

### 7.5 Commonly confused flags and options

| Pair | Difference |
|---|---|
| `-I dir` and `-L dir` | `-I` adds a header search directory (preprocessor); `-L` adds a library search directory (linker) |
| `-l name` and `-L dir` | `-lgreet` names `libgreet.a` or `libgreet.so`; `-L.` says where to look |
| `-c` and `-S` and `-E` | stop after assemble, compile, preprocess |
| `-g` and `-O0` | `-g` adds debug information; `-O0` disables optimisation; they are independent |
| `-DNDEBUG` and `-O2` | `NDEBUG` removes `assert`; `-O2` optimises; release builds usually use both |
| `-std=c++20` and `-std=gnu++20` | strict ISO versus ISO plus GNU extensions |
| `-Wall` and `-Werror` | report versus make fatal |
| `rpath` and `LD_LIBRARY_PATH` | stored in the executable versus set in the environment of one run |
| ASan and UBSan | invalid memory access versus undefined arithmetic or indexing; usually combined |
| `ctest` and the test executable | `ctest` runs registered executables and reports exit statuses; the executable runs the cases |

---

## 8. Real-World Applications and Case Studies

The scenarios below are illustrative engineering workflows built from the techniques of this note; they describe a typical practice, not a specific company.

### 8.1 Case study: a continuous-integration gate for a C++ library

A numerical library is built on every pull request. The pipeline mirrors the ladder of Figure 15: a check that `clang-format --dry-run --Werror` reports nothing; configuration with the `debug` preset and `-Wall -Wextra -Wpedantic` plus `-Werror`; `clang-tidy` with the `bugprone-*` family as errors; `ctest --preset debug`; then the `asan` preset (ASan and UBSan, with `-fno-sanitize-recover`) running the same tests; and finally the `release` preset running the tests again with `NDEBUG`. A failure in any step blocks the merge. *Benefits:* defects are reported at the cheapest stage; the identical presets are used locally. *Limitations:* the sanitizer job doubles test time, and `-Werror` can break the build when a compiler upgrade adds new warnings, so it is usually applied to project code only and the compiler version is pinned.

### 8.2 Case study: shipping a plug-in as a shared library

An application loads optional modules at run time (`dlopen`). Each module is built with `-fPIC -shared`, and the application is linked with `RUNPATH` set to `$ORIGIN/../lib`, so that the installed tree works wherever it is unpacked (the technique of Section 5.5). *Benefits:* a module can be updated without relinking the application. *Limitations:* the interface between application and module is an ABI contract: a changed class layout or a different standard-library version breaks it at run time, so modules use a C-style interface or a versioned API and are built with the same compiler and flags.

### 8.3 Case study: investigating a crash that occurs only in the field

A release build crashes for one customer. The team ships a `RelWithDebInfo` build (`-O2 -g -DNDEBUG`), so that stack traces have line numbers and optimised behaviour is preserved, and enables core dumps. The core file is opened with `gdb ./prog core`; `bt` shows the frames and `info locals` the values, as in Section 5.8, although some variables read `<optimized out>`. The root cause is then reproduced locally under the `asan` preset with the customer's input, which turns the corruption into a precise report. *Benefits:* the debug information is kept in a separate file or build, not in the shipped code. *Limitations:* optimised frames are partially inlined, so line numbers may jump.

### 8.4 Case study: a nightly sanitizer and static-analysis job

A nightly job builds the whole project with `-fsanitize=address,undefined`, runs the full test suite and long-running integration scenarios, and separately runs GCC's `-fanalyzer` and Clang's `--analyze` on all files. Findings are filed as issues with the sanitizer's stack trace attached. *Benefits:* defects on rarely executed paths (error handling) surface within a day. *Limitations:* the analysers produce some false positives, so each finding needs a human decision, and suppressions must be reviewed.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** *Applying the sanitizer flag to only some targets or only to the compile step.* Instrumented objects call run-time functions such as `__asan_report_load8`; if the final link line lacks `-fsanitize=...` the linker reports `undefined reference`, as in Section 5.6. In CMake, apply the compile *and* link options to every target (including the tests), and keep the sanitizer build in its own directory.

> **Watch Out:** *Trusting a clean `-O0` build.* Some warnings (`-Wmaybe-uninitialized`) and some bugs (undefined behaviour exploited by the optimiser, uninitialised reads) appear only with optimisation. A program that passes in debug can fail in release. Test and lint the configuration you ship, and also run a sanitizer build.

> **Watch Out:** *Making `-Werror` the only line of defence, or enabling it for third-party code.* `-Werror` makes builds fragile when the compiler changes, and warnings from external headers are not yours to fix. Use `-Werror` for your own targets in CI, include third-party headers with `-isystem`, and pin the compiler version.

> **Watch Out:** *Building a shared library without `-fPIC`, or running it without telling the loader where it is.* The first fails at link time with a relocation error; the second fails at start-up with `cannot open shared object file`. The fix is `-fPIC -shared`, and either `RUNPATH` (`-Wl,-rpath,'$ORIGIN'`), installation in a standard directory, or `LD_LIBRARY_PATH` for experiments. `ldd` shows what the loader will find.

> **Watch Out:** *Defining a non-inline function or a variable in a header.* Include guards (`#pragma once`) stop double inclusion inside one translation unit but not duplication across units: two `.cpp` files that include the header both define the symbol, and the linker reports `multiple definition`. Put the definition in one `.cpp`, or mark the function `inline` (or `constexpr`, or define a template).

> **Watch Out:** *Putting side effects inside `assert`, or measuring a release build without checking what was folded.* With `-DNDEBUG`, `assert(x++ < n)` no longer increments `x`; and a benchmark whose inputs are compile-time constants is computed by the compiler, so it reports near-zero times. Keep assertions pure and use inputs the optimiser cannot predict.

> **Watch Out:** *Treating CMake build type and presets loosely.* `CMAKE_BUILD_TYPE` is read at configure time by single-configuration generators (Ninja, Make); changing it in an existing build directory without reconfiguring, or reusing one directory for debug, release and sanitizer builds, leaves stale flags in the cache. Use one preset and one directory per configuration. Also, MSan is Clang-only and needs an instrumented standard library, and no sanitizer is a substitute for tests.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Definition and short answer).** Name the stages that `g++ main.cpp util.cpp -o app` performs, the option that stops after each, and the artefact produced.

*Solution.* For each source file: preprocessing (`-E`) gives the expanded text (`.ii`); compilation proper (`-S`) gives assembly (`.s`); assembly (`-c`) gives an object file (`.o`). Then one link step combines `main.o`, `util.o` and the C and C++ run-time libraries into `app`. The pipeline per file is independent, which is why `util.cpp` can be recompiled alone. *Why this is correct:* the options `-E`, `-S`, `-c` are defined as "stop after" the named stage (Figure 2); `-save-temps` in Section 5.4 kept all three artefacts.

**Question 2 (Conceptual).** A program built against `libgreet.so` prints `hello v1`. After the library is replaced by a rebuilt version the program prints `hello v2` without being rebuilt. Explain, and say what would have happened with `libgreet.a`. State one risk of the dynamic behaviour.

*Solution.* The executable of a dynamic link records only the library *name* (`NEEDED`) and the loader maps whatever file with that name it finds at each start, so a new version takes effect immediately. A static archive is copied into the executable at link time, so the program would still print `hello v1` until relinked. The risk is binary incompatibility: if the new library changes a function signature or a class layout, the unchanged program breaks at run time (crash or wrong results) rather than at build time; version numbers in the library name (`libX.so.2`) guard against it.

**Question 3 (Reading a CMake file).** For the following description decide which settings apply when compiling `tool` and when compiling `core`.

```text
add_library(core STATIC core.cpp)
target_include_directories(core PUBLIC inc)
target_compile_definitions(core PRIVATE CORE_INTERNAL)
add_library(opts INTERFACE)
target_compile_features(opts INTERFACE cxx_std_17)
add_executable(tool main.cpp)
target_link_libraries(tool PRIVATE core opts)
```

*Solution.* Apply $\mathrm{Eff}(T) = P_T \cup B_T \cup \bigcup_L (B_L \cup I_L)$. For `core`: private `CORE_INTERNAL` and public `inc`; it has no dependencies, and `opts` is not linked to it, so it gets no C++17 requirement from `opts`. For `tool`: it declares nothing itself; from `core` it receives the PUBLIC `inc`, but *not* the PRIVATE `CORE_INTERNAL`; from `opts` (an INTERFACE library, which has no sources of its own) it receives the INTERFACE feature `cxx_std_17`. So `tool` is compiled with `-Iinc` and a C++17 requirement, without `CORE_INTERNAL`. *Why:* PUBLIC is "mine and my users'", PRIVATE is "mine only", INTERFACE is "my users' only".

**Question 4 (Interpreting a command).** The command `g++ -I include -L lib -lfoo main.cpp -std=c++17 -O2 -g -DNDEBUG -Wall -o main` fails with `undefined reference to 'foo_init()'`, although `lib/libfoo.a` exists and defines it. Explain each option and find the fault.

*Solution.* `-I include` adds a header search directory; `-L lib` adds a library search directory; `-lfoo` links `libfoo` found there; `-std=c++17` selects the standard; `-O2` optimises; `-g` adds debug information; `-DNDEBUG` defines the macro that removes `assert`; `-Wall` enables common warnings; `-o main` names the output. The fault is the order: the linker scans `libfoo.a` *before* `main.cpp` has contributed the undefined symbol `foo_init`, so no archive member is extracted (Section 4.2). The fix is `g++ ... main.cpp -L lib -lfoo -o main`, with the library after the source that uses it.

**Question 5 (Sanitizer analysis).** An ASan run reports `stack-buffer-overflow`, `WRITE of size 13`, `[32, 40) 'name' (line 4) <== Memory access at offset 32 partially overflows this variable` and a summary in `strcpy`. Identify the defect, explain why the compiler did not stop it, and give a fix and the build flags used to find it.

*Solution.* A local array `name` of 8 bytes receives a 13-byte write (a 12-character string plus the terminating null) through `strcpy`; the variable occupies `[32, 40)` in the frame and the write runs past offset 40. The compiler accepted it because `strcpy` takes pointers and the standard does not require a size check: the program is legal C++ with undefined behaviour at run time (GCC may warn with `-Wall` when it can see both sizes; the test of Section 5.9 suppressed warnings with `-w` to demonstrate the run-time report). Fix: use a type that owns its size, `std::string name = "quantitative";`, or a bounded copy with an explicit check such as `std::snprintf(name, sizeof name, "%s", src)`, which truncates safely. Flags: `-g -O1 -fno-omit-frame-pointer -fsanitize=address`. *Why correct:* the report's three numbers (13, 8, offset) are consistent: bytes beyond the 8-byte variable were written.

**Question 6 (Debugging scenario).** A program prints nothing and the shell says `Floating point exception`. Under GDB the session shows: `Program received signal SIGFPE, Arithmetic exception.`, frame `#0 ratio (a=10, b=0) at crash.cpp:2`, `#1 main (argc=1) at crash.cpp:5`, and in frame 1 `zero = 0`. Explain the cause and give the repair and a check.

*Solution.* `SIGFPE` is raised by the processor for an integer division by zero: frame 0 shows the divisor `b = 0`. Frame 1 shows where the zero came from: `zero` is computed from `argc - 1`, which is 0 when the program is started without arguments. The defect is in the *caller's* assumption (or in the missing precondition of `ratio`), not in the division line. Repair: validate before dividing (`if (b == 0) { ...report an error... }`), or make the function's contract explicit with an `assert(b != 0)` in debug builds plus input validation at the boundary. A check: a test that calls `ratio(10, 0)` and expects the error path, run under the debug and sanitizer presets. *Why correct:* integer division by zero is undefined in C++ and traps on x86; the backtrace plus `up` pinpoints the origin of the value.

---

## 11. Independent Practice Questions

1. A project has three files: `engine.cpp` (calls `discount(double)`), `price.cpp` (defines `discount`) and `price.h` (declares it). (a) Write the exact `g++` commands that compile each source file separately and then link them into `engine_app`. (b) If `price.cpp` is forgotten at the link step, which stage reports the problem and what does the message look like? (c) What error appears if `price.h` contains the full definition of `discount` (not marked `inline`) and both `.cpp` files include it, and how do you fix it in two different ways?

2. Write a `CMakeLists.txt` for a static library `quant` (from `src/quant.cpp`, headers in `include/`), an executable `runner` that uses it, a test executable `quant_tests` registered with CTest, and an option `ENABLE_ASAN` that adds AddressSanitizer to all three targets. Use PUBLIC and PRIVATE correctly, require C++20, and add a `CMakePresets.json` with `debug`, `release` and `asan` configure presets using Ninja.

3. A test run prints `ERROR: AddressSanitizer: attempting double-free on 0x... in thread T0` with two stack traces, and another run prints `runtime error: load of misaligned address 0x... for type 'int', which requires 4 byte alignment`. For each message, state the kind of defect, the most likely root cause in the source, which two lines of the report you would read first, and a fix.

4. A program that builds and traverses a singly linked list crashes with a segmentation fault in a function `list_sum`. List the GDB commands you would type (from starting the program to identifying the faulty node), say what you expect each to show, and explain how you would tell a null `next` pointer from a dangling one.

5. Choose compiler flags or tools, with the exact option names, for each of the following situations and justify the choice in one sentence each: (a) a CI job must fail if any new warning is introduced in project code; (b) a build used for performance benchmarking; (c) a program that sometimes prints different results on different runs although the input is identical and no memory error is reported by ASan; (d) a data race suspected in a multi-threaded component; (e) a crash that occurs only in the customer's optimised build and whose core file you have.

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Definition |
|---|---|
| Compiler driver | `g++`, `clang++`: runs preprocess, compile, assemble, link |
| Translation unit | a `.cpp` file after `#include` and macro expansion |
| Object file | machine code plus symbol table (`.o`) |
| Linker | matches every undefined symbol with one definition |
| Static library | archive `.a`, copied into the executable at link time |
| Shared library | `.so`, mapped by the loader at start-up |
| RUNPATH | directory list inside the executable, searched for shared libraries |
| Target (CMake) | executable or library with properties |
| Preset | named configure, build or test configuration in `CMakePresets.json` |
| Sanitizer | compiler-inserted run-time checker |
| Static analysis | finding defects without running the code |

### 12.2 Commands and flags

| Purpose | Command or flag |
|---|---|
| Stop after preprocess, compile, assemble | `-E`, `-S`, `-c` |
| Keep intermediates | `-save-temps` |
| Standard | `-std=c++20` (strict), `-std=gnu++20` |
| Warnings | `-Wall -Wextra -Wpedantic -Wshadow -Wconversion -Werror` |
| Debug build | `-O0 -g` |
| Release build | `-O2 -DNDEBUG` (CMake Release: `-O3 -DNDEBUG`) |
| Header and library paths | `-I dir`, `-L dir`, `-lname` |
| Shared library | `-fPIC -shared`; `-Wl,-rpath,'$ORIGIN'` |
| Archive | `ar rcs libx.a x.o` |
| Symbols and dependencies | `nm -C`, `ldd`, `readelf -d` |
| Sanitizers | `-fsanitize=address,undefined -g -O1 -fno-omit-frame-pointer` |
| UBSan stops at first error | `-fno-sanitize-recover=undefined` |
| Static analysis | `g++ -fanalyzer`, `clang++ --analyze` |
| Valgrind | `valgrind --track-origins=yes ./prog` |
| CMake workflow | `cmake --preset p`, `cmake --build --preset p`, `ctest --preset p` |

### 12.3 Formulas and rules

| Rule | Statement |
|---|---|
| Link success | all needed symbols defined; no strong symbol defined twice |
| Archive order | libraries after the objects that need them |
| CMake usage requirements | $\mathrm{Eff}(T) = P_T \cup B_T \cup \bigcup_L (B_L \cup I_L)$ |
| Visibility | PRIVATE: me; PUBLIC: me and users; INTERFACE: users |
| ASan shadow | $\mathrm{shadow}(A) = (A \gg 3) + \mathrm{Offset}$; access ok iff $k = 0$ or $(A \bmod 8) + s \le k$ |
| Assert removal | `NDEBUG` makes `assert(e)` expand to `((void)0)` |
| Series sum (folded loop) | $\sum_{i=0}^{n} i = n(n+1)/2$ |
| Loader search order | `RPATH` (without `RUNPATH`), `LD_LIBRARY_PATH`, `RUNPATH`, cache, default dirs |
| Tolerance test | $|x - e| < \varepsilon$ |

Legend: $P, B, I$ private, public and interface properties of a target; $L$ linked target; $A$ address; $k$ shadow byte; $s$ access size; $x$ computed value; $e$ expected value; $\varepsilon$ tolerance.

### 12.4 Types and classifications

- Stages and error classes: preprocessor (missing file), compiler (name or type), linker (undefined or multiple definition), loader (library not found).
- Build types: Debug, Release, RelWithDebInfo, MinSizeRel.
- Sanitizers: ASan (memory access), LSan (leaks), UBSan (undefined behaviour), MSan (uninitialised reads, Clang only).
- Static tools: warnings, clang-tidy checks (`bugprone`, `modernize`, `performance`), path-sensitive analysers.
- GDB groups: start, stop points (break, watch), move (next, step, finish), inspect (print, x, info), stack (bt, up).
- Test frameworks: GoogleTest (`EXPECT_*`, `ASSERT_*`), Catch2 (`CHECK`, `REQUIRE`), CTest (runs executables, reads exit status).

### 12.5 Assumptions and traps

- A clean `-O0` build proves little: some warnings and bugs appear only with optimisation.
- Sanitizer flags must be on every compile and on the link line; use a separate build directory.
- Definitions in headers need `inline`; include guards do not prevent duplicate definitions across units.
- `-DNDEBUG` removes assertions: keep them free of side effects.
- A shared library needs `-fPIC`; the loader must be told where it is (RUNPATH, standard directory).
- Static libraries must appear after their users on the command line.
- MSan is Clang-only and needs instrumented libraries; Valgrind needs no rebuild.
- Static analysis reports are candidates; sanitizer reports are facts about an executed path.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and related topics.** Topic 1 (headers, source files, `main`), topic 3 (pointers, heap, undefined behaviour: the bugs that sanitizers catch) and topic 4 (modules, `<=>`, concepts: features that depend on the selected standard and the toolchain). Later topics use this toolkit directly: the STL and concurrency topics need sanitizer and test builds, the performance topics use release and `RelWithDebInfo` builds and profilers, and the capstone is built, linted, tested and packaged with CMake.

**Established references.**

- GCC and Clang manuals: option summaries (`-W`, `-O`, `-f`), and the Clang documentation for the sanitizers (AddressSanitizer, UndefinedBehaviorSanitizer, MemorySanitizer), clang-format and clang-tidy.
- *Professional CMake* by Craig Scott: the standard book on targets and usage requirements; the CMake reference documentation for `cmake-presets(7)`, `cmake-buildsystem(7)` and CTest.
- The GDB manual (Debugging with GDB) and the GNU `ld` and `ld.so` manual pages for linking and loading.
- The GoogleTest and Catch2 documentation for the two frameworks of Section 2.13.
- Ulrich Drepper, *How to Write Shared Libraries* (a classic article on dynamic linking) *(supplementary)*.

**Optional advanced material (not part of this topic's syllabus).** ThreadSanitizer for data races, fuzzing with libFuzzer, link-time optimisation (`-flto`), profile-guided optimisation, `ccache` for faster rebuilds, package managers (vcpkg, Conan) and cross-compilation toolchain files *(supplementary)*.

**How this connects.** The sanitizers make the undefined behaviour of topic 3 visible; the standard flag controls which features of topic 4 are available; CMake targets are the unit in which every later topic's code is built; and the test and CI workflow of Section 8.1 is the quality gate for all the roadmap's projects.
