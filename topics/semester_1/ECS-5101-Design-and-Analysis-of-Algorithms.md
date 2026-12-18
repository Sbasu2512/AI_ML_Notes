# ECS 5101 – Design and Analysis of Algorithms

Keep the notes organized by the exact module/topic hierarchy below. Distinguish core syllabus coverage from clearly labelled supplementary context. Do not claim that supplementary material is explicitly prescribed by the university.

## Detailed topic breakdown

- [x] **1. Data structures**

  - [x] **1.1 Linked lists**
  - [x] Abstract data type, nodes, data fields, links/pointers, head and tail.
  - [x] Singly linked list: traversal, insertion, deletion, searching, update.
  - [x] Doubly linked list: previous/next links, operations, advantages and memory cost.
  - [x] Circular linked lists: singly and doubly circular forms; traversal termination.
  - [x] Edge cases: empty list, one-node list, head/tail updates.
  - [x] Compare arrays and linked lists; operation costs and practical use cases.

  - [x] **1.2 Stacks**
  - [x] LIFO principle and stack ADT.
  - [x] Array-based and linked-list implementations.
  - [x] Push, pop, peek/top, isEmpty, overflow and underflow.
  - [x] Complexity of operations.
  - [x] Applications: function calls, recursion, expression conversion/evaluation, parentheses matching, depth-first search.

  - [x] **1.3 Queues**
  - [x] FIFO principle and queue ADT.
  - [x] Enqueue, dequeue, front/rear, overflow and underflow.
  - [x] Array and linked-list implementations.
  - [x] Circular queues and avoiding wasted array capacity.
  - [x] Deque and priority queue as related structures.
  - [x] Applications: scheduling, buffering, breadth-first search.

  - [x] **1.4 Trees**
  - [x] Terminology: root, parent, child, sibling, leaf, degree, depth, height, subtree.
  - [x] Binary trees and their properties.
  - [x] Full, complete, perfect, and skewed binary trees.
  - [x] Array and pointer representations.
  - [x] Preorder, inorder, postorder, and level-order traversal.
  - [x] Binary search trees: search, insertion, deletion, minimum and maximum.
  - [x] Best, average, and worst-case behavior; degeneration into a linked list.

  - [x] **1.5 Balanced trees**
  - [x] Why balancing is required; height and search complexity.
  - [x] AVL trees: balance factor, rotations (LL, RR, LR, RL), insertion and deletion overview.
  - [x] Red-black trees: node colors, defining properties, rotations and recoloring.
  - [x] Compare AVL and red-black trees, including balancing strictness and operation trade-offs.

  - [x] **1.6 Graphs**
  - [x] Vertices, edges, directed/undirected, weighted/unweighted graphs.
  - [x] Paths, cycles, connectivity, degree, components.
  - [x] Adjacency matrix, adjacency list, and edge-list representations.
  - [x] Space costs and when each representation is suitable.
  - [x] Basic graph terminology required for traversal and graph algorithms.

- [x] **2. Complexity analysis**

  - [x] **2.1 Algorithm analysis foundations**
  - [x] Input size, primitive operations, and counting operation frequency.
  - [x] Time complexity versus space complexity; auxiliary space.
  - [x] Best-case, worst-case, and average-case analysis.
  - [x] Asymptotic analysis and why constants/lower-order terms are ignored.

  - [x] **2.2 Asymptotic notations**
  - [x] Big-O: asymptotic upper bound.
  - [x] Big-Omega: asymptotic lower bound.
  - [x] Big-Theta: tight asymptotic bound.
  - [x] Formal definitions using constants and sufficiently large input sizes.
  - [x] Prove bounds for simple functions and compare growth rates.
  - [x] Common orders: logarithmic, linear, linearithmic, quadratic, polynomial, exponential, factorial.

  - [x] **2.3 Recurrence relations**
  - [x] Recurrences arising from recursive algorithms.
  - [x] Substitution/iteration method.
  - [x] Recursion-tree method.
  - [x] Recurrence expansion and summation.
  - [x] Master Theorem: cases, conditions, and interpretation.
  - [x] Practice on divide-and-conquer recurrences; identify cases where the Master Theorem does not apply.

- [ ] **3. Sorting, searching, and order statistics**

  - [ ] **3.1 Quick sort**
  - [ ] Partitioning, pivot selection, recursive sorting.
  - [ ] Correctness intuition and partition invariant.
  - [ ] Best, average, and worst-case time complexity.
  - [ ] In-place behavior, stability, randomized pivot selection.
  - [ ] Trace partitioning on a sample array.

  - [ ] **3.2 Merge sort**
  - [ ] Divide, recursively sort, merge.
  - [ ] Merge procedure and correctness.
  - [ ] Recurrence and O(n log n) time.
  - [ ] Auxiliary space and stability.
  - [ ] Trace splitting and merging on a sample array.

  - [ ] **3.3 Heap sort**
  - [ ] Heap property; max-heap and min-heap.
  - [ ] Array representation of a binary heap.
  - [ ] Build-heap, heapify, extract maximum, repeated extraction.
  - [ ] Why build-heap is O(n), and overall O(n log n).
  - [ ] In-place property and stability comparison.

  - [ ] **3.4 Sorting in linear time**
  - [ ] Counting sort: key-range assumptions, frequency array, stable output construction.
  - [ ] Radix sort: digit-wise sorting and stable subroutine requirement.
  - [ ] Bucket sort: distribution assumptions and expected behavior.
  - [ ] Conditions under which linear-time sorting is possible.
  - [ ] Compare with comparison-based sorting and the comparison lower bound.

  - [ ] **3.5 Searching and ordered statistics**
  - [ ] Linear and binary search; preconditions and complexity.
  - [ ] Selection problem: minimum, maximum, kth smallest/largest.
  - [ ] Sorting-based selection versus selection algorithms.
  - [ ] Partition-based selection/Quickselect and expected versus worst-case complexity.
  - [ ] Median and order-statistic applications.

- [x] **4. Problem-solving strategies**

  - [x] **4.1 Recursion**
  - [x] Base case, recursive case, progress toward termination.
  - [x] Call stack and recursion trees.
  - [x] Direct and indirect recursion.
  - [x] Correctness using induction.
  - [x] Recursion-to-iteration transformations and common pitfalls.

  - [x] **4.2 Divide and conquer**
  - [x] Divide, conquer, combine framework.
  - [x] Recurrence formulation and analysis.
  - [x] Examples: merge sort, quick sort, binary search.
  - [x] Identify when subproblems are independent and how combine cost affects complexity.

  - [x] **4.3 Greedy algorithms**
  - [x] Greedy-choice property and optimal substructure.
  - [x] Local choice versus global optimum.
  - [x] Proof approaches: exchange argument and stays-ahead argument.
  - [x] Counterexamples showing when greedy fails.
  - [x] Applications connected to MST and scheduling where relevant.

  - [x] **4.4 Dynamic programming**
  - [x] Optimal substructure and overlapping subproblems.
  - [x] State definition, recurrence, base cases, transition, evaluation order.
  - [x] Memoization versus tabulation.
  - [x] Reconstructing an optimal solution.
  - [x] Practice examples such as Fibonacci, knapsack, matrix-chain multiplication, and longest common subsequence as explanatory examples.

  - [x] **4.5 Backtracking**
  - [x] State-space tree, choices, constraints, and undoing choices.
  - [x] Feasibility checks and pruning.
  - [x] Generic backtracking template.
  - [x] Illustrative problems: N-Queens, subset sum, graph coloring, permutations.
  - [x] Worst-case complexity and practical pruning.

  - [x] **4.6 Branch and bound**
  - [x] Optimization problem formulation.
  - [x] State-space tree, incumbent solution, upper/lower bounds.
  - [x] Bounding and pruning rules.
  - [x] Best-first and depth-first exploration concepts.
  - [x] Contrast branch and bound with backtracking.

- [x] **5. Graph algorithms**

  - [x] **5.1 Breadth-first search (BFS)**
  - [x] Queue-based exploration and visited-state tracking.
  - [x] BFS tree and level/distance interpretation.
  - [x] Shortest paths in unweighted graphs.
  - [x] Complexity using adjacency lists and matrices.

  - [x] **5.2 Depth-first search (DFS)**
  - [x] Recursive and explicit-stack implementations.
  - [x] Discovery/finish times, DFS forest, edge classification where appropriate.
  - [x] Applications: cycle detection, connected components, topological ordering.
  - [x] Complexity and comparison with BFS.

  - [x] **5.3 Shortest-path algorithms**
  - [x] Weighted graph assumptions and negative edge considerations.
  - [x] Dijkstra’s algorithm: greedy selection, relaxation, priority queue, limitations.
  - [x] Bellman–Ford: repeated relaxation and negative-cycle detection.
  - [x] All-pairs shortest path overview, including Floyd–Warshall as supplementary context.
  - [x] Work through a graph numerically and compare algorithm applicability.

  - [x] **5.4 Minimum spanning trees (MST)**
  - [x] Spanning tree, minimum total weight, cut and cycle properties.
  - [x] Kruskal’s algorithm and disjoint-set union.
  - [x] Prim’s algorithm and priority queue.
  - [x] Complexity, correctness intuition, and comparison.
  - [x] Distinguish MST from shortest-path trees.

  - [x] **5.5 Network flow**
  - [x] Flow networks, source, sink, capacity, flow conservation.
  - [x] Residual graph and augmenting paths.
  - [x] Ford–Fulkerson method and Edmonds–Karp variant.
  - [x] Max-flow/min-cut theorem.
  - [x] A small worked flow-network example.

- [ ] **6. NP-completeness**
  - [ ] Decision problems, optimization problems, polynomial-time verification.
  - [ ] P, NP, NP-hard, and NP-complete definitions.
  - [ ] Polynomial-time reductions and reduction direction.
  - [ ] How to establish NP-completeness: membership in NP and reduction from a known NP-complete problem.
  - [ ] Canonical examples: SAT/3-SAT, clique, vertex cover, Hamiltonian cycle, subset sum.
  - [ ] Implications for exact algorithms, heuristics, approximation, and practical problem solving.
  - [ ] Avoid claiming that NP means “not solvable”; explain the unresolved P versus NP question carefully.

- [ ] **7. Advanced topics**

  - [ ] **7.1 String matching**
  - [ ] Text, pattern, occurrence, and exact matching.
  - [ ] Naive matching.
  - [ ] Knuth–Morris–Pratt (KMP): prefix/failure function and linear-time matching.
  - [ ] Rabin–Karp: rolling hash, collisions, verification.
  - [ ] Compare preprocessing, expected/worst-case costs, and applications.

  - [ ] **7.2 FFT and DFT**
  - [ ] Polynomial representation and coefficient multiplication.
  - [ ] Discrete Fourier Transform (DFT) intuition and formula.
  - [ ] Roots of unity and inverse DFT.
  - [ ] Fast Fourier Transform (FFT) divide-and-conquer idea.
  - [ ] Complexity comparison: direct DFT versus FFT.
  - [ ] Applications to convolution, signal processing, and fast polynomial multiplication.
  - [ ] Include a small numerical example without skipping transform steps.

  - [ ] **7.3 Approximation algorithms**
  - [ ] Motivation for hard optimization problems.
  - [ ] Feasible solution, optimal solution, approximation ratio.
  - [ ] Approximation guarantees and bounds.
  - [ ] Illustrative examples such as vertex-cover approximation and metric-TSP approximation (clearly state assumptions).
  - [ ] Difference between approximation algorithms, heuristics, and exact algorithms.

  - [ ] **7.4 Randomized algorithms**
  - [ ] Las Vegas versus Monte Carlo algorithms.
  - [ ] Random variables and expected running time.
  - [ ] Randomized quick sort as a central example.
  - [ ] Error probability and confidence amplification.
  - [ ] Benefits and limitations of randomization.

- [ ] **8. Practical implementation/lab scope**

The curriculum specifies implementation of the above topics. Prepare implementation-oriented notes and exercises for:
  - [ ] Core data structures and their operations.
  - [ ] Sorting and searching algorithms.
  - [ ] Recursion, dynamic programming, greedy, backtracking, and branch-and-bound examples.
  - [ ] BFS, DFS, shortest paths, MST, and network flow.
  - [ ] String matching, FFT/DFT demonstrations, and randomized/approximation examples.

For each implementation, include input format, output format, pseudocode, test cases, edge cases, complexity, and a short correctness explanation.

## Assessment preparation

- Build a formula/complexity sheet for all major algorithms.
- Practice recurrence solving and asymptotic proofs.
- Trace algorithms by hand on small inputs.
- Prepare comparison questions: BFS vs DFS, merge sort vs quick sort, AVL vs red-black, Prim vs Kruskal, backtracking vs branch and bound, P vs NP.
- Practice writing correctness arguments and complexity derivations.

## Suggested readings listed in the curriculum

- Mark Allen Weiss, *Data Structures and Algorithms in C++*, Addison Wesley, 2003.
- Adam Drozdek, *Data Structures and Algorithms in C++*, Brooks and Cole, 2001.
- Aho, Hopcroft and Ullman, *Data Structures and Algorithms*, Addison Wesley, 1984.
- Cormen, Leiserson, Rivest, and Stein, *Introduction to Algorithms*.

## Output quality checklist for the generated notes

Ensure every official outline item appears in the notes. Include worked examples, pseudocode, proofs or correctness reasoning, complexity analysis, and lab-oriented implementation guidance. Do not omit FFT/DFT, network flow, NP-completeness, or randomized and approximation algorithms.
