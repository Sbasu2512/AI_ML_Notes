# ECS 5101 – Design and Analysis of Algorithms

Keep the notes organized by the exact module/topic hierarchy below. Distinguish core syllabus coverage from clearly labelled supplementary context. Do not claim that supplementary material is explicitly prescribed by the university.

## Detailed topic breakdown

- [ ] **1. Data structures**

  - [ ] **1.1 Linked lists**
  - [ ] Abstract data type, nodes, data fields, links/pointers, head and tail.
  - [ ] Singly linked list: traversal, insertion, deletion, searching, update.
  - [ ] Doubly linked list: previous/next links, operations, advantages and memory cost.
  - [ ] Circular linked lists: singly and doubly circular forms; traversal termination.
  - [ ] Edge cases: empty list, one-node list, head/tail updates.
  - [ ] Compare arrays and linked lists; operation costs and practical use cases.

  - [ ] **1.2 Stacks**
  - [ ] LIFO principle and stack ADT.
  - [ ] Array-based and linked-list implementations.
  - [ ] Push, pop, peek/top, isEmpty, overflow and underflow.
  - [ ] Complexity of operations.
  - [ ] Applications: function calls, recursion, expression conversion/evaluation, parentheses matching, depth-first search.

  - [ ] **1.3 Queues**
  - [ ] FIFO principle and queue ADT.
  - [ ] Enqueue, dequeue, front/rear, overflow and underflow.
  - [ ] Array and linked-list implementations.
  - [ ] Circular queues and avoiding wasted array capacity.
  - [ ] Deque and priority queue as related structures.
  - [ ] Applications: scheduling, buffering, breadth-first search.

  - [ ] **1.4 Trees**
  - [ ] Terminology: root, parent, child, sibling, leaf, degree, depth, height, subtree.
  - [ ] Binary trees and their properties.
  - [ ] Full, complete, perfect, and skewed binary trees.
  - [ ] Array and pointer representations.
  - [ ] Preorder, inorder, postorder, and level-order traversal.
  - [ ] Binary search trees: search, insertion, deletion, minimum and maximum.
  - [ ] Best, average, and worst-case behavior; degeneration into a linked list.

  - [ ] **1.5 Balanced trees**
  - [ ] Why balancing is required; height and search complexity.
  - [ ] AVL trees: balance factor, rotations (LL, RR, LR, RL), insertion and deletion overview.
  - [ ] Red-black trees: node colors, defining properties, rotations and recoloring.
  - [ ] Compare AVL and red-black trees, including balancing strictness and operation trade-offs.

  - [ ] **1.6 Graphs**
  - [ ] Vertices, edges, directed/undirected, weighted/unweighted graphs.
  - [ ] Paths, cycles, connectivity, degree, components.
  - [ ] Adjacency matrix, adjacency list, and edge-list representations.
  - [ ] Space costs and when each representation is suitable.
  - [ ] Basic graph terminology required for traversal and graph algorithms.

- [ ] **2. Complexity analysis**

  - [ ] **2.1 Algorithm analysis foundations**
  - [ ] Input size, primitive operations, and counting operation frequency.
  - [ ] Time complexity versus space complexity; auxiliary space.
  - [ ] Best-case, worst-case, and average-case analysis.
  - [ ] Asymptotic analysis and why constants/lower-order terms are ignored.

  - [ ] **2.2 Asymptotic notations**
  - [ ] Big-O: asymptotic upper bound.
  - [ ] Big-Omega: asymptotic lower bound.
  - [ ] Big-Theta: tight asymptotic bound.
  - [ ] Formal definitions using constants and sufficiently large input sizes.
  - [ ] Prove bounds for simple functions and compare growth rates.
  - [ ] Common orders: logarithmic, linear, linearithmic, quadratic, polynomial, exponential, factorial.

  - [ ] **2.3 Recurrence relations**
  - [ ] Recurrences arising from recursive algorithms.
  - [ ] Substitution/iteration method.
  - [ ] Recursion-tree method.
  - [ ] Recurrence expansion and summation.
  - [ ] Master Theorem: cases, conditions, and interpretation.
  - [ ] Practice on divide-and-conquer recurrences; identify cases where the Master Theorem does not apply.

- [x] **3. Sorting, searching, and order statistics**

  - [x] **3.1 Quick sort**
  - [x] Partitioning, pivot selection, recursive sorting.
  - [x] Correctness intuition and partition invariant.
  - [x] Best, average, and worst-case time complexity.
  - [x] In-place behavior, stability, randomized pivot selection.
  - [x] Trace partitioning on a sample array.

  - [x] **3.2 Merge sort**
  - [x] Divide, recursively sort, merge.
  - [x] Merge procedure and correctness.
  - [x] Recurrence and O(n log n) time.
  - [x] Auxiliary space and stability.
  - [x] Trace splitting and merging on a sample array.

  - [x] **3.3 Heap sort**
  - [x] Heap property; max-heap and min-heap.
  - [x] Array representation of a binary heap.
  - [x] Build-heap, heapify, extract maximum, repeated extraction.
  - [x] Why build-heap is O(n), and overall O(n log n).
  - [x] In-place property and stability comparison.

  - [x] **3.4 Sorting in linear time**
  - [x] Counting sort: key-range assumptions, frequency array, stable output construction.
  - [x] Radix sort: digit-wise sorting and stable subroutine requirement.
  - [x] Bucket sort: distribution assumptions and expected behavior.
  - [x] Conditions under which linear-time sorting is possible.
  - [x] Compare with comparison-based sorting and the comparison lower bound.

  - [x] **3.5 Searching and ordered statistics**
  - [x] Linear and binary search; preconditions and complexity.
  - [x] Selection problem: minimum, maximum, kth smallest/largest.
  - [x] Sorting-based selection versus selection algorithms.
  - [x] Partition-based selection/Quickselect and expected versus worst-case complexity.
  - [x] Median and order-statistic applications.

- [ ] **4. Problem-solving strategies**

  - [ ] **4.1 Recursion**
  - [ ] Base case, recursive case, progress toward termination.
  - [ ] Call stack and recursion trees.
  - [ ] Direct and indirect recursion.
  - [ ] Correctness using induction.
  - [ ] Recursion-to-iteration transformations and common pitfalls.

  - [ ] **4.2 Divide and conquer**
  - [ ] Divide, conquer, combine framework.
  - [ ] Recurrence formulation and analysis.
  - [ ] Examples: merge sort, quick sort, binary search.
  - [ ] Identify when subproblems are independent and how combine cost affects complexity.

  - [ ] **4.3 Greedy algorithms**
  - [ ] Greedy-choice property and optimal substructure.
  - [ ] Local choice versus global optimum.
  - [ ] Proof approaches: exchange argument and stays-ahead argument.
  - [ ] Counterexamples showing when greedy fails.
  - [ ] Applications connected to MST and scheduling where relevant.

  - [ ] **4.4 Dynamic programming**
  - [ ] Optimal substructure and overlapping subproblems.
  - [ ] State definition, recurrence, base cases, transition, evaluation order.
  - [ ] Memoization versus tabulation.
  - [ ] Reconstructing an optimal solution.
  - [ ] Practice examples such as Fibonacci, knapsack, matrix-chain multiplication, and longest common subsequence as explanatory examples.

  - [ ] **4.5 Backtracking**
  - [ ] State-space tree, choices, constraints, and undoing choices.
  - [ ] Feasibility checks and pruning.
  - [ ] Generic backtracking template.
  - [ ] Illustrative problems: N-Queens, subset sum, graph coloring, permutations.
  - [ ] Worst-case complexity and practical pruning.

  - [ ] **4.6 Branch and bound**
  - [ ] Optimization problem formulation.
  - [ ] State-space tree, incumbent solution, upper/lower bounds.
  - [ ] Bounding and pruning rules.
  - [ ] Best-first and depth-first exploration concepts.
  - [ ] Contrast branch and bound with backtracking.

- [ ] **5. Graph algorithms**

  - [ ] **5.1 Breadth-first search (BFS)**
  - [ ] Queue-based exploration and visited-state tracking.
  - [ ] BFS tree and level/distance interpretation.
  - [ ] Shortest paths in unweighted graphs.
  - [ ] Complexity using adjacency lists and matrices.

  - [ ] **5.2 Depth-first search (DFS)**
  - [ ] Recursive and explicit-stack implementations.
  - [ ] Discovery/finish times, DFS forest, edge classification where appropriate.
  - [ ] Applications: cycle detection, connected components, topological ordering.
  - [ ] Complexity and comparison with BFS.

  - [ ] **5.3 Shortest-path algorithms**
  - [ ] Weighted graph assumptions and negative edge considerations.
  - [ ] Dijkstra’s algorithm: greedy selection, relaxation, priority queue, limitations.
  - [ ] Bellman–Ford: repeated relaxation and negative-cycle detection.
  - [ ] All-pairs shortest path overview, including Floyd–Warshall as supplementary context.
  - [ ] Work through a graph numerically and compare algorithm applicability.

  - [ ] **5.4 Minimum spanning trees (MST)**
  - [ ] Spanning tree, minimum total weight, cut and cycle properties.
  - [ ] Kruskal’s algorithm and disjoint-set union.
  - [ ] Prim’s algorithm and priority queue.
  - [ ] Complexity, correctness intuition, and comparison.
  - [ ] Distinguish MST from shortest-path trees.

  - [ ] **5.5 Network flow**
  - [ ] Flow networks, source, sink, capacity, flow conservation.
  - [ ] Residual graph and augmenting paths.
  - [ ] Ford–Fulkerson method and Edmonds–Karp variant.
  - [ ] Max-flow/min-cut theorem.
  - [ ] A small worked flow-network example.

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
