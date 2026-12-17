# Data Structures

*ECS 5101 – Design and Analysis of Algorithms*

## 1. Introduction and Overview

> **Intuition:** An algorithm is only as good as the way it stores its data. A data structure is an agreed way of arranging data in memory so that the operations an algorithm needs most (find, insert, delete, next, previous, smallest) are cheap. Every structure in this note is a trade-off: arrays give instant indexing but costly insertion; linked lists give cheap insertion but slow search; trees give logarithmic search if kept balanced; graphs describe relationships that none of the others can.

**The problem.** Programs must store collections and operate on them repeatedly. Choosing the wrong structure turns an $O(\log n)$ task into an $O(n)$ one, which at $n=10^6$ is the difference between 20 steps and a million.

**Scope (core syllabus).** 1.1 Linked lists, 1.2 Stacks, 1.3 Queues, 1.4 Trees, 1.5 Balanced trees (AVL and red-black), 1.6 Graphs. The complexity notation used here is formalised in Topic 2; here it is used informally: $O(1)$ constant, $O(\log n)$ logarithmic, $O(n)$ linear, with $n$ the number of stored elements. Material marked *(supplementary)* is extra context, not stated in the breakdown.

**Prerequisites.** Variables, arrays, references/pointers, recursion. All code is Python 3; a "pointer" is a Python object reference and `None` is the null pointer.

```mermaid
flowchart TD
  DS["Data structures"] --> LIN["Linear"]
  DS --> NL["Non-linear"]
  LIN --> LL["1.1 Linked lists<br/>singly, doubly, circular"]
  LIN --> ST["1.2 Stack (LIFO)"]
  LIN --> QU["1.3 Queue (FIFO)<br/>circular, deque, priority"]
  NL --> TR["1.4 Trees<br/>binary, BST"]
  TR --> BT["1.5 Balanced trees<br/>AVL, red-black"]
  NL --> GR["1.6 Graphs<br/>matrix, list, edge list"]
```

## 2. Fundamental Concepts and Definitions

### 2.1 Abstract data type (ADT)

**Definition.** An **abstract data type** is a mathematical model of a data collection defined only by the *operations* it supports and their behaviour, not by how it is stored. A **data structure** is a concrete implementation of an ADT.

**Intuition.** A vending machine is an ADT: you know what buttons do, not what is inside. Two machines with different insides are interchangeable if the buttons behave identically.

**Purpose.** Separating "what" from "how" lets the implementation change (array to linked list) without rewriting the programs that use it. The stack ADT, for example, is `push`, `pop`, `peek`, `is_empty`; an array or a linked list can implement it.

### 2.2 Linked lists (1.1)

**Definition.** A **linked list** is a linear collection of **nodes**; each node holds a **data field** and one or more **links (pointers)** to other nodes. The list is accessed through a **head** pointer to the first node; a **tail** pointer to the last node is often kept as well.

**Intuition.** A treasure hunt: each clue (node) tells you where the next clue is. You cannot jump to clue 7; you must follow the chain, but inserting a new clue only needs two clues to change their directions.

**Purpose.** Arrays need contiguous memory and shifting elements to insert or delete in the middle ($O(n)$). A linked list inserts or deletes in $O(1)$ once the position is known and grows one node at a time.

**Types.**

| Type | Links per node | Traversal | Notes |
|---|---|---|---|
| Singly linked | `next` | forward only, until `None` | least memory; deleting a node needs its predecessor |
| Doubly linked | `prev`, `next` | both directions | $O(1)$ unlink given the node; one extra pointer per node |
| Singly circular | `next`; last node points to the head | loop until you return to the start | one pointer to the tail gives both ends in $O(1)$ |
| Doubly circular | `prev`, `next`; head and tail linked both ways | either direction, circular | used for round-robin rings and playlists |

```mermaid
flowchart LR
  H["head"] --> A["10 | next"] --> B["20 | next"] --> C["30 | next"] --> N["None"]
```

*Reading the diagram.* Each box is a node; the arrow is the `next` link. Following arrows from `head` visits 10, 20, 30 and stops at `None`. In a circular list the last arrow returns to the head instead, so the stopping rule changes from "pointer is `None`" to "pointer returns to the start node".

```mermaid
flowchart LR
  N0["None"] --- A["prev | 1 | next"]
  A --> B["prev | 2 | next"]
  B --> C["prev | 3 | next"]
  C --- N1["None"]
  B -.-> A
  C -.-> B
```

**Operations and costs (singly linked, head only).**

| Operation | Cost | Reason |
|---|---|---|
| Insert at front | $O(1)$ | two pointer changes |
| Insert at back | $O(n)$ ($O(1)$ with a tail pointer) | must walk to the last node |
| Insert after a known node | $O(1)$ | two pointer changes |
| Delete a given key | $O(n)$ | search, remembering the predecessor |
| Search / update | $O(n)$ | sequential scan |
| Access $k$-th element | $O(k)$ | no random access |

**Edge cases (always test these).** (1) *Empty list:* `head` is `None`; traversal and deletion must not dereference it. (2) *One node:* head and tail are the same node; deleting it must reset both to `None`. (3) *Head and tail updates:* inserting before the head changes `head`; deleting the last node of a doubly list changes `tail`; in a circular list, deleting the tail must re-point the new tail to the head.

**Arrays versus linked lists.**

| | Array (contiguous) | Linked list |
|---|---|---|
| Access by index | $O(1)$ | $O(n)$ |
| Insert/delete at front | $O(n)$ shift | $O(1)$ |
| Insert/delete in middle (position known) | $O(n)$ shift | $O(1)$ |
| Search (unsorted) | $O(n)$ | $O(n)$ |
| Search (sorted) | $O(\log n)$ binary search | $O(n)$ (no random access) |
| Memory | compact, may over-allocate | extra pointer per node (8 bytes or more) |
| Cache behaviour | excellent (contiguous) | poor (scattered nodes) |
| Size | fixed or amortised resize | grows node by node |

*Practical use.* Arrays for indexed, mostly-read data; linked lists where frequent insertion and removal happen at known positions (queues, undo chains, free lists, adjacency lists, the hash-table chains met later).

### 2.3 Stacks (1.2)

**Definition.** A **stack** is an ADT in which insertions and deletions occur at one end, the **top**, following the **LIFO** (last in, first out) principle.

**Intuition.** A pile of plates: you add and remove only at the top.

**Operations.** `push(x)` adds to the top; `pop()` removes and returns the top; `peek()` (or `top()`) returns it without removing; `is_empty()` tests emptiness. **Overflow** (pushing onto a full fixed-size array) and **underflow** (popping or peeking an empty stack) must be signalled as errors.

**Implementations.** *Array-based:* an array plus an index `top` (initially $-1$); push increments `top` then stores; pop reads then decrements. Fixed capacity unless resized. *Linked-list-based:* push and pop at the head; no capacity limit. All operations are $O(1)$ in both; the array version has better cache behaviour, the linked version never overflows.

```mermaid
flowchart TB
  subgraph Stack
    T["top -> 30"]
    M["20"]
    B["10 (bottom)"]
  end
  P["push(40)"] --> T
  T --> Q["pop() returns 30"]
```

**Applications.** *Function calls and recursion:* each call pushes a **stack frame** (return address, parameters, locals); returning pops it, so the most recent call finishes first. *Expression conversion and evaluation:* infix to postfix with an operator stack; postfix evaluated with an operand stack. *Parentheses matching:* push openers, pop on closers. *Depth-first search:* an explicit stack replaces the recursion. *(Supplementary)* Undo/redo, browser back button, backtracking.

### 2.4 Queues (1.3)

**Definition.** A **queue** is an ADT in which elements are inserted at the **rear** and removed from the **front**, following the **FIFO** (first in, first out) principle.

**Intuition.** A line at a ticket counter.

**Operations.** `enqueue(x)` at the rear; `dequeue()` from the front; `front()`; `is_empty()`; **overflow** when a fixed array is full; **underflow** when dequeuing an empty queue.

**Implementations and the wasted-space problem.** A *linked* queue keeps `head` (front) and `tail` (rear) pointers: both operations $O(1)$. A naive *array* queue moves `front` forward on every dequeue and `rear` forward on every enqueue, so the cells before `front` are never reused and the queue reports "full" while mostly empty. The **circular queue** fixes this by treating the array as a ring: indices wrap using modulo, $\text{rear}=(\text{front}+\text{count})\bmod \text{capacity}$, and a `count` field distinguishes full from empty (otherwise `front == rear` is ambiguous).

```mermaid
flowchart LR
  subgraph "Circular queue, capacity 4"
    S0["slot 0: 5"] --- S1["slot 1: 6"] --- S2["slot 2: 3<br/>front"] --- S3["slot 3: 4"]
    S3 -. wraps to .-> S0
  end
```

**Related structures.** A **deque** (double-ended queue) allows insertion and removal at both ends in $O(1)$. A **priority queue** removes the element with the highest priority (smallest key) rather than the oldest; the usual implementation is a binary heap, with $O(\log n)$ insert and extract-min *(heaps are met later in the syllabus)*; a plain FIFO queue is the special case where priority equals arrival time.

**Applications.** *Scheduling* (CPU ready queues, print queues), *buffering* (keyboard, network packets, producer-consumer), *breadth-first search* (visit vertices level by level).

### 2.5 Trees (1.4)

**Definition.** A **tree** is a connected, acyclic, hierarchical structure of nodes: one special node, the **root**, and zero or more disjoint **subtrees**, each rooted at a **child** of the root. A tree with $n$ nodes has exactly $n-1$ edges.

**Terminology.**

| Term | Meaning |
|---|---|
| Parent, child, sibling | node directly above, directly below, sharing the same parent |
| Leaf (external node) | node with no children; others are internal nodes |
| Degree of a node | number of children; degree of a tree = maximum node degree |
| Depth (level) of a node | number of edges from the root to it (root depth 0) |
| Height of a node | number of edges on the longest downward path to a leaf |
| Height of a tree | height of the root (empty tree: $-1$ in this note; a single node: 0) |
| Subtree | a node together with all its descendants |

**Binary tree.** A tree in which every node has at most two children, called **left** and **right**. *Properties* (with root at depth 0, height $h$, $n$ nodes):

- Maximum nodes at depth $i$: $2^i$.
- Maximum nodes in a tree of height $h$: $2^{h+1}-1$.
- Minimum nodes: $h+1$ (a chain).
- Hence $\lfloor\log_2 n\rfloor\le h\le n-1$.
- For any non-empty binary tree: $n_0=n_2+1$ ($n_0$ leaves, $n_2$ nodes with two children).

*Proof of $n_0=n_2+1$.* Count edges two ways. Every node except the root has one parent edge, so $E=n-1=n_0+n_1+n_2-1$. Each node contributes its out-degree: $E=n_1+2n_2$. Equating, $n_0+n_1+n_2-1=n_1+2n_2$, so $n_0=n_2+1$. $\square$

**Types of binary tree.**

| Type | Definition | Example shape |
|---|---|---|
| Full (strict, proper) | every node has 0 or 2 children | no node with exactly one child |
| Complete | all levels full except possibly the last, which is filled left to right | what a heap is; array-friendly |
| Perfect | all internal nodes have two children and all leaves are at the same depth; $n=2^{h+1}-1$ | triangle |
| Skewed (degenerate) | every node has one child (all left or all right) | a linked list; $h=n-1$ |

Perfect implies full and complete; full does not imply complete.

```mermaid
flowchart TD
  A["50"] --> B["30"]
  A --> C["70"]
  B --> D["20"]
  B --> E["40"]
  C --> F["60"]
  C --> G["80"]
```

*Reading the diagram.* This is a perfect binary tree of height 2 with $2^{3}-1=7$ nodes. The root 50 has depth 0; 20, 40, 60, 80 are leaves at depth 2.

**Representations.**

| | Array | Pointer (linked) |
|---|---|---|
| Layout | node $i$ at index $i$; children at $2i+1$ and $2i+2$; parent at $\lfloor(i-1)/2\rfloor$ (0-based) | each node stores `key`, `left`, `right` |
| Space | wastes cells for missing nodes (a skewed tree of height $h$ needs $2^{h+1}-1$ cells) | $O(n)$ plus two pointers per node |
| Best for | complete trees (heaps) | arbitrary shapes, dynamic updates |

**Traversals.** *Depth-first:* **preorder** (root, left, right), **inorder** (left, root, right), **postorder** (left, right, root). *Breadth-first:* **level-order** (queue, level by level). All visit each node once: $O(n)$ time; recursion uses $O(h)$ stack space, level order $O(w)$ for width $w$. Preorder copies a tree; postorder deletes a tree and evaluates expression trees; **inorder of a BST gives sorted order**. A tree is *uniquely* determined by its inorder together with either its preorder or its postorder (without inorder, shapes are ambiguous).

**Binary search tree (BST).** A binary tree in which, for every node with key $k$, all keys in the left subtree are $<k$ and all keys in the right subtree are $>k$ (duplicates disallowed or handled by a rule). This invariant makes each comparison discard one subtree.

- **Search:** compare with the root; go left or right; stop at a match or `None`. $O(h)$.
- **Minimum / maximum:** follow `left` pointers to the end / `right` pointers to the end. $O(h)$.
- **Insert:** search for the key and attach a new leaf where the search fell off. $O(h)$.
- **Delete:** three cases. (1) *Leaf:* remove it. (2) *One child:* splice the child into the parent. (3) *Two children:* replace the key by its **inorder successor** (minimum of the right subtree) or predecessor, then delete that node (which has at most one child). $O(h)$.

**Best, average and worst behaviour.** $h$ depends on insertion order. *Best:* a perfectly balanced tree, $h=\lfloor\log_2n\rfloor$, so operations take $O(\log n)$. *Average:* for $n$ random insertions the expected height is $O(\log n)$ (about $1.39\log_2n$ for the average search depth), so operations take $O(\log n)$. *Worst:* inserting keys in sorted (or reverse-sorted) order creates a skewed tree, $h=n-1$, and all operations degrade to $O(n)$: the BST **degenerates into a linked list**. This motivates balanced trees (Section 2.6).

### 2.6 Balanced trees (1.5)

**Definition.** A **self-balancing** (height-balanced) binary search tree automatically restructures itself during insertions and deletions so that its height stays $O(\log n)$ regardless of insertion order.

**Why balancing is required.** Search, insert and delete all cost $O(h)$. For a plain BST $h$ can be $n-1$; for a balanced tree $h=O(\log n)$. With $n=10^6$, a balanced tree needs about 20 comparisons per search; a degenerate one up to $10^6$.

#### AVL trees

**Definition.** An **AVL tree** (Adelson-Velsky and Landis, 1962) is a BST in which, for every node, the **balance factor** $BF=h_L-h_R$ is $-1$, $0$ or $+1$ ($h_L$, $h_R$ the heights of the left and right subtrees).

**Height guarantee.** Let $N(h)$ be the minimum number of nodes of an AVL tree with $h$ levels. The sparsest tree has one subtree of height $h-1$ and the other of height $h-2$, so $N(h)=N(h-1)+N(h-2)+1$ with $N(0)=0$, $N(1)=1$, giving $0,1,2,4,7,12,20,33,54,\dots$ (a Fibonacci-like growth, $N(h)\approx\varphi^{h+2}/\sqrt5-1$ with $\varphi=1.618$). Inverting, $h<1.44\log_2(n+2)$: an AVL tree is never more than about 44% taller than a perfectly balanced one.

**Rotations.** After an insertion, walk back up from the new node; the first node whose $|BF|$ becomes 2 is repaired by one (single or double) rotation, which restores the height the subtree had before the insertion, so no ancestors above it need changing.

| Case | Cause (new key inserted in) | Fix |
|---|---|---|
| **LL** | left subtree of the left child | single right rotation at the unbalanced node |
| **RR** | right subtree of the right child | single left rotation |
| **LR** | right subtree of the left child | left rotation at the left child, then right rotation at the node |
| **RL** | left subtree of the right child | right rotation at the right child, then left rotation at the node |

```mermaid
flowchart LR
  subgraph Before["Before: LL imbalance (BF = +2)"]
    z["30"] --> y["20"]
    y --> x["10"]
  end
  subgraph After["After right rotation at 30"]
    y2["20"] --> x2["10"]
    y2 --> z2["30"]
  end
  Before --> After
```

*Reading the diagram.* Inserting 30, 20, 10 in this order makes a left chain; the right rotation lifts the middle key 20 to the root, with 10 and 30 as its children. A rotation never breaks the BST order: the inorder sequence 10, 20, 30 is unchanged.

**Deletion (overview).** Delete as in a BST, then walk up from the removed position updating heights and rotating wherever $|BF|=2$. Unlike insertion, a deletion may need rotations at several ancestors, up to $O(\log n)$ of them, but each rotation is $O(1)$, so deletion remains $O(\log n)$.

#### Red-black trees

**Definition.** A **red-black tree** is a BST in which every node is coloured red or black and:

1. every node is red or black;
2. the root is black;
3. every leaf (the `None` sentinels) is black;
4. a red node has no red child (no two consecutive reds on any path);
5. every path from a node down to its descendant leaves contains the same number of black nodes (the **black-height**).

**Height guarantee.** By property 5, a subtree with black-height $b$ has at least $2^{b}-1$ internal nodes. By property 4, at most half the nodes on any root-to-leaf path are red, so the height is at most $2b$. Hence $n\ge2^{h/2}-1$ and $h\le2\log_2(n+1)$: the longest path is at most twice the shortest.

**Insertion.** Insert the new node as a **red** leaf (this preserves black-height), then repair a possible red-red violation with the **uncle** (the parent's sibling):

| Case | Uncle | Action |
|---|---|---|
| 1 | red | **recolour**: parent and uncle black, grandparent red; continue the check at the grandparent |
| 2 | black, new node is an "inner" child (LR or RL) | rotate at the parent to make it an outer child, then apply case 3 |
| 3 | black, new node is an "outer" child (LL or RR) | rotate at the grandparent; recolour parent black and grandparent red |

Finally the root is recoloured black. At most 2 rotations occur per insertion. **Deletion (overview)** removes as in a BST, and if a black node disappears the path lacks one black: a "double black" is pushed up by recolouring or fixed with up to 3 rotations; again $O(\log n)$.

**AVL versus red-black.**

| | AVL | Red-black |
|---|---|---|
| Balance condition | heights of siblings differ by at most 1 (strict) | longest path at most twice the shortest (loose) |
| Height bound | $\approx1.44\log_2n$ | $\le2\log_2(n+1)$ |
| Lookup | slightly faster (shallower) | slightly slower |
| Insertion | up to 1 rotation (single or double) | up to 2 rotations plus recolouring |
| Deletion | up to $O(\log n)$ rotations | up to 3 rotations |
| Stored per node | height or balance factor (2 bits to an int) | 1 colour bit |
| Best for | read-heavy workloads (databases, indexes) | frequent updates (language libraries, kernels) |

*(Supplementary)* Red-black trees underlie `std::map` in C++ and the Linux scheduler's runqueue; AVL trees are used where lookups dominate.

### 2.7 Graphs (1.6)

**Definition.** A **graph** $G=(V,E)$ is a set of **vertices** (nodes) $V$ and a set of **edges** $E$ connecting pairs of vertices.

**Intuition.** Cities (vertices) joined by roads (edges): the most general structure for relationships (trees and linked lists are special graphs).

**Terminology.**

| Term | Meaning |
|---|---|
| Undirected / directed | edges are unordered pairs $\{u,v\}$ / ordered pairs $(u,v)$ (arcs) |
| Weighted / unweighted | each edge carries a number (cost, distance) / does not |
| Adjacent, incident | vertices joined by an edge; an edge touches its end vertices |
| Degree | number of edges at a vertex; directed: in-degree and out-degree |
| Path | sequence of vertices with consecutive ones adjacent; length = number of edges |
| Simple path | no vertex repeated |
| Cycle | path that starts and ends at the same vertex (with at least one edge, no other repeats) |
| Connected | undirected graph with a path between every pair of vertices |
| Component | maximal connected subgraph |
| Strongly connected | directed graph with a path both ways between every pair |
| Tree | connected acyclic undirected graph; **forest** = disjoint trees |
| Sparse / dense | $|E|\ll|V|^2$ / $|E|\approx|V|^2$ |

*Handshaking lemma* (undirected): $\sum_{v}\deg(v)=2|E|$, since every edge adds 1 to the degree of each of its two ends. Bounds for a simple undirected graph: $0\le|E|\le|V|(|V|-1)/2$; a connected graph has $|E|\ge|V|-1$; a graph with $|E|=|V|-1$ that is connected is a tree.

**Representations.**

| | Adjacency matrix | Adjacency list | Edge list |
|---|---|---|---|
| Structure | $V\times V$ array; entry $(u,v)$ = weight or 1 if edge, else 0 | array/map of lists: for each $u$, its neighbours | list of $(u,v,w)$ |
| Space | $\Theta(V^2)$ | $\Theta(V+E)$ | $\Theta(E)$ |
| Is edge $(u,v)$ present? | $O(1)$ | $O(\deg u)$ | $O(E)$ |
| List neighbours of $u$ | $O(V)$ | $O(\deg u)$ | $O(E)$ |
| Add edge | $O(1)$ | $O(1)$ | $O(1)$ |
| Best for | dense graphs, frequent edge queries | sparse graphs, traversals | sorting edges (Kruskal's algorithm), simple input |

For an undirected graph the matrix is symmetric (each edge stored twice); the list stores each edge in both endpoints' lists.

```mermaid
flowchart LR
  A((A)) ---|4| B((B))
  A ---|1| C((C))
  B ---|2| C
  B ---|5| D((D))
  E((E))
```

*Reading the diagram.* An undirected weighted graph with 5 vertices and 4 edges; labels are weights. A, B, C form a cycle; D hangs off B; E is isolated, so there are two components. Degrees are 2, 3, 2, 1, 0 (sum $8=2\times4$).

## 3. Detailed Theory and Working Mechanisms

**Pointer manipulation order (linked lists).** To insert node $n$ after node $p$: first set `n.next = p.next`, then `p.next = n`. Reversing the two statements loses the rest of the list. To delete $c$ after $p$: `p.next = c.next` (and, in a doubly list, fix `c.next.prev`). Always handle the pointer to the *old* neighbour before overwriting it.

**Why recursion uses a stack.** Calling a function pushes a frame; the call returns when the callee's frame is popped. A recursive tree traversal therefore has an implicit stack whose depth equals the tree height $h$: $O(h)$ extra space, which is $O(n)$ for a skewed tree. Converting to an explicit stack makes the same order iteratively.

**Why circular queues work.** Modulo arithmetic maps index $n$ back to $0$, so freed cells at the front are reused. Tracking `count` (rather than comparing `front` and `rear`) removes the full/empty ambiguity at the cost of one integer.

**BST deletion with two children.** The inorder successor is the smallest key larger than the deleted key and is guaranteed to have no left child; copying its key into the node keeps the BST order, and removing the successor reduces to the easy cases.

**Rotation mechanics.** A right rotation at $y$ with left child $x$: $x$ becomes the subtree root; $y$ becomes the right child of $x$; $x$'s old right subtree becomes the left subtree of $y$. Only three pointers change, so a rotation is $O(1)$ and preserves the inorder order, hence the BST property.

## 4. Mathematical Foundations and Derivations

### 4.1 Height of a binary tree

**Claim.** A binary tree with $n$ nodes has height $h$ with $\lceil\log_2(n+1)\rceil-1\le h\le n-1$.

*Derivation.* A tree of height $h$ has at most $\sum_{i=0}^{h}2^i=2^{h+1}-1$ nodes (geometric series). So $n\le2^{h+1}-1$, i.e. $h\ge\log_2(n+1)-1$. At least one node per level gives $n\ge h+1$, i.e. $h\le n-1$. *Example:* for $n=1000$, $\lceil\log_2 1001\rceil-1=9$, so $9\le h\le999$. A balanced tree achieves 9; a skewed one 999.

### 4.2 AVL height bound

*Derivation.* With $N(h)=N(h-1)+N(h-2)+1$, define $F(h)=N(h)+1$; then $F(h)=F(h-1)+F(h-2)$ with $F(0)=1$, $F(1)=2$, the Fibonacci recurrence (shifted), so $F(h)\ge\varphi^{h}$ and $n\ge N(h)\ge\varphi^{h}-1$. Taking logs, $h\le\log_\varphi(n+1)=\dfrac{\log_2(n+1)}{\log_2\varphi}\approx1.44\log_2(n+1)$. *Numerical check:* the table $N(h)=0,1,2,4,7,12,20,33,54$ shows $N(8)=54$: an AVL tree of 8 levels needs at least 54 nodes, so 54 nodes can never produce 9 levels.

### 4.3 Red-black height bound

*Claim.* $h\le2\log_2(n+1)$. *Proof.* Let $b$ be the black-height of the root. Every root-to-leaf path has $b$ black nodes, so the top $b$ levels are complete, giving $n\ge2^b-1$, i.e. $b\le\log_2(n+1)$. No path has two consecutive reds, so at most $b$ of the nodes on any path are red, and every path has at most $2b$ nodes: $h\le2b\le2\log_2(n+1)$. $\square$

### 4.4 Cost of the array and linked representations of a graph

An adjacency matrix has $V^2$ cells regardless of $E$; for a graph with $V=10^5$ and $E=5\times10^5$ it needs $10^{10}$ cells (about 10 GB at 1 byte), while the adjacency list needs $V+2E\approx1.1\times10^{6}$ entries. The matrix pays off only when $E=\Theta(V^2)$.

## 5. Executable Models

All programs are standard-library Python and were run; the outputs shown are the actual outputs.

### 5.1 Linked lists

**Algorithm.** *Delete:* walk with `prev` and `cur` until the key is found; if `prev` is `None` the head is removed; otherwise `prev.next = cur.next`. Time $O(n)$, space $O(1)$. The tail pointer in the doubly and circular versions makes insertion at both ends $O(1)$.

```python
class Node:
    def __init__(self, data, nxt=None):
        self.data, self.next = data, nxt

class SinglyLinkedList:
    def __init__(self):
        self.head = None
        self.size = 0

    def push_front(self, x):              # O(1)
        self.head = Node(x, self.head)
        self.size += 1

    def push_back(self, x):               # O(n): walk to the tail
        node = Node(x)
        if self.head is None:
            self.head = node
        else:
            cur = self.head
            while cur.next:
                cur = cur.next
            cur.next = node
        self.size += 1

    def insert_after(self, key, x):       # O(n) search + O(1) link
        cur = self.head
        while cur and cur.data != key:
            cur = cur.next
        if cur is None:
            return False
        cur.next = Node(x, cur.next)
        self.size += 1
        return True

    def delete(self, key):                # O(n)
        prev, cur = None, self.head
        while cur and cur.data != key:
            prev, cur = cur, cur.next
        if cur is None:
            return False                   # not found
        if prev is None:
            self.head = cur.next           # deleting the head
        else:
            prev.next = cur.next
        self.size -= 1
        return True

    def search(self, key):                # O(n)
        cur, i = self.head, 0
        while cur:
            if cur.data == key:
                return i
            cur, i = cur.next, i + 1
        return -1

    def update(self, old, new):
        i = self.search(old)
        if i < 0:
            return False
        cur = self.head
        for _ in range(i):
            cur = cur.next
        cur.data = new
        return True

    def to_list(self):
        out, cur = [], self.head
        while cur:
            out.append(cur.data)
            cur = cur.next
        return out

L = SinglyLinkedList()
print("empty:", L.to_list(), "delete on empty:", L.delete(1))
for x in (10, 20, 30):
    L.push_back(x)
L.push_front(5)
L.insert_after(20, 25)
print(L.to_list(), "size", L.size)
print("search 25 ->", L.search(25), "search 99 ->", L.search(99))
L.update(30, 35)
L.delete(5); L.delete(35)             # delete head, then tail
print(L.to_list(), "size", L.size)
L.delete(10); L.delete(20); L.delete(25)
print("after deleting all:", L.to_list(), L.head, L.size)
```

Output:

```text
empty: [] delete on empty: False
[5, 10, 20, 25, 30] size 5
search 25 -> 3 search 99 -> -1
[10, 20, 25] size 3
after deleting all: [] None 0
```

```python
class DNode:
    def __init__(self, data):
        self.data = data
        self.prev = self.next = None

class DoublyLinkedList:
    def __init__(self):
        self.head = self.tail = None

    def push_back(self, x):               # O(1) thanks to tail
        n = DNode(x)
        if self.tail is None:
            self.head = self.tail = n
        else:
            n.prev, self.tail.next = self.tail, n
            self.tail = n

    def push_front(self, x):              # O(1)
        n = DNode(x)
        if self.head is None:
            self.head = self.tail = n
        else:
            n.next, self.head.prev = self.head, n
            self.head = n

    def unlink(self, n):                  # O(1) given the node
        if n.prev: n.prev.next = n.next
        else:      self.head = n.next
        if n.next: n.next.prev = n.prev
        else:      self.tail = n.prev

    def delete(self, key):                # O(n) search
        cur = self.head
        while cur and cur.data != key:
            cur = cur.next
        if cur is None:
            return False
        self.unlink(cur)
        return True

    def forward(self):
        out, c = [], self.head
        while c:
            out.append(c.data); c = c.next
        return out

    def backward(self):
        out, c = [], self.tail
        while c:
            out.append(c.data); c = c.prev
        return out

D = DoublyLinkedList()
for x in (1, 2, 3):
    D.push_back(x)
D.push_front(0)
print(D.forward(), D.backward())
D.delete(0); D.delete(3)
print(D.forward(), D.backward())
D.delete(1); D.delete(2)
print(D.forward(), D.head, D.tail)
```

Output:

```text
[0, 1, 2, 3] [3, 2, 1, 0]
[1, 2] [2, 1]
[] None None
```

```python
class CNode:
    def __init__(self, data):
        self.data, self.next = data, None

class CircularList:
    """Singly circular list that keeps only a tail pointer."""
    def __init__(self):
        self.tail = None                   # tail.next is the head

    def push_front(self, x):               # O(1)
        n = CNode(x)
        if self.tail is None:
            n.next = n                      # lone node: self-loop
            self.tail = n
        else:
            n.next = self.tail.next         # new -> old head
            self.tail.next = n              # tail -> new head

    def push_back(self, x):                # O(1)
        self.push_front(x)                  # insert after the tail,
        self.tail = self.tail.next          # it becomes tail

    def traverse(self):
        if self.tail is None:
            return []
        out, cur = [], self.tail.next       # start at the head
        while True:
            out.append(cur.data)
            if cur is self.tail:            # stop after one lap
                return out
            cur = cur.next

    def delete(self, key):                 # O(n)
        if self.tail is None:
            return False
        prev, cur = self.tail, self.tail.next
        while True:
            if cur.data == key:
                if cur is prev:             # only node
                    self.tail = None
                else:
                    prev.next = cur.next
                    if cur is self.tail:
                        self.tail = prev
                return True
            if cur is self.tail:
                return False
            prev, cur = cur, cur.next

C = CircularList()
print("empty:", C.traverse(), C.delete(1))
C.push_front(2); C.push_front(1); C.push_back(3)
print(C.traverse(), "tail =", C.tail.data)
C.delete(3)                                  # delete the tail
print(C.traverse(), "tail =", C.tail.data)
C.delete(1); C.delete(2)
print(C.traverse(), C.tail)
```

Output:

```text
empty: [] False
[1, 2, 3] tail = 3
[1, 2] tail = 2
[] None
```

The runs exercise the edge cases: operations on an empty list, deletion of the head, deletion of the tail, deletion of the last remaining node (which resets `head`, `tail` and `size`).

### 5.2 Stacks, with applications

**Algorithm (infix to postfix, shunting-yard).** Read tokens left to right: an operand goes to the output; `(` is pushed; `)` pops operators to the output until `(`; an operator pops operators of higher (or equal, for left-associative) precedence to the output, then is pushed. At the end pop everything. Postfix evaluation: push operands; on an operator pop two (second popped is the left operand), apply, push the result. Both are $O(n)$.

```python
class ArrayStack:
    def __init__(self, cap):
        self.a, self.top, self.cap = [None] * cap, -1, cap

    def push(self, x):
        if self.top == self.cap - 1:
            raise OverflowError("stack overflow")
        self.top += 1
        self.a[self.top] = x

    def pop(self):
        if self.top == -1:
            raise IndexError("stack underflow")
        x = self.a[self.top]
        self.top -= 1
        return x

    def peek(self):
        if self.top == -1:
            raise IndexError("stack empty")
        return self.a[self.top]

    def is_empty(self):
        return self.top == -1

class LinkedStack:
    def __init__(self):
        self.head = None                   # top of the stack

    def push(self, x):
        self.head = (x, self.head)         # (data, next) pair

    def pop(self):
        if self.head is None:
            raise IndexError("stack underflow")
        x, self.head = self.head
        return x

s = ArrayStack(3)
for v in (1, 2, 3):
    s.push(v)
try:
    s.push(4)
except OverflowError as e:
    print("error:", e)
print(s.pop(), s.pop(), s.peek(), s.pop(), s.is_empty())
try:
    s.pop()
except IndexError as e:
    print("error:", e)

def balanced(text):
    pairs, st = {")": "(", "]": "[", "}": "{"}, []
    for ch in text:
        if ch in "([{":
            st.append(ch)
        elif ch in pairs:
            if not st or st.pop() != pairs[ch]:
                return False
    return not st

def to_postfix(expr):
    prec = {"+": 1, "-": 1, "*": 2, "/": 2, "^": 3}
    out, st = [], []
    for t in expr.split():
        if t.isalnum():
            out.append(t)
        elif t == "(":
            st.append(t)
        elif t == ")":
            while st[-1] != "(":
                out.append(st.pop())
            st.pop()
        else:
            while (st and st[-1] != "(" and
                   (prec[st[-1]] > prec[t] or
                    (prec[st[-1]] == prec[t] and t != "^"))):
                out.append(st.pop())
            st.append(t)
    while st:
        out.append(st.pop())
    return out

def eval_postfix(tokens):
    st = []
    for t in tokens:
        if t.lstrip("-").isdigit():
            st.append(int(t))
        else:
            b, a = st.pop(), st.pop()
            st.append({"+": a + b, "-": a - b, "*": a * b,
                       "/": a // b, "^": a ** b}[t])
    return st.pop()

for w in ("{[()]}", "([)]", "((", ""):
    print(repr(w), balanced(w))
pf = to_postfix("( 2 + 3 ) * 4 - 6 / 2")
print(pf, "=", eval_postfix(pf))
print(to_postfix("a + b * c ^ d"))
```

Output:

```text
error: stack overflow
3 2 1 1 True
error: stack underflow
'{[()]}' True
'([)]' False
'((' False
'' True
['2', '3', '+', '4', '*', '6', '2', '/', '-'] = 17
['a', 'b', 'c', 'd', '^', '*', '+']
```

### 5.3 Queues, deque and priority queue

```python
class CircularQueue:
    def __init__(self, cap):
        self.a, self.cap = [None] * cap, cap
        self.front = self.count = 0

    def enqueue(self, x):
        if self.count == self.cap:
            raise OverflowError("queue overflow")
        rear = (self.front + self.count) % self.cap
        self.a[rear] = x
        self.count += 1

    def dequeue(self):
        if self.count == 0:
            raise IndexError("queue underflow")
        x = self.a[self.front]
        self.front = (self.front + 1) % self.cap
        self.count -= 1
        return x

q = CircularQueue(4)
for v in (1, 2, 3, 4):
    q.enqueue(v)
print(q.dequeue(), q.dequeue())          # frees slots 0 and 1
q.enqueue(5); q.enqueue(6)               # reuse them: rear wraps
print(q.a, "front =", q.front, "count =", q.count)
try:
    q.enqueue(7)
except OverflowError as e:
    print("error:", e)
print([q.dequeue() for _ in range(4)])

from collections import deque
import heapq
d = deque()
d.append(1); d.appendleft(0); d.append(2)    # both ends
print(list(d), d.popleft(), d.pop(), list(d))
pq = []
for pri, job in [(3, "print"), (1, "kernel"), (2, "disk")]:
    heapq.heappush(pq, (pri, job))
print([heapq.heappop(pq)[1] for _ in range(3)])
```

Output:

```text
1 2
[5, 6, 3, 4] front = 2 count = 4
error: queue overflow
[3, 4, 5, 6]
[0, 1, 2] 0 2 [1]
['kernel', 'disk', 'print']
```

The circular queue reuses slots 0 and 1 after two dequeues: `a = [5, 6, 3, 4]` with `front = 2`, the logical order being $3,4,5,6$. The 5th insertion raises overflow, as it must.

### 5.4 Binary search tree

**Algorithm.** Insert, search, and delete as in Section 2.5; traversals are recursive (level-order uses a queue). Insert, search and delete take $O(h)$; each traversal $O(n)$.

```python
class TNode:
    def __init__(self, key):
        self.key, self.left, self.right = key, None, None

def insert(root, key):                     # O(h)
    if root is None:
        return TNode(key)
    if key < root.key:
        root.left = insert(root.left, key)
    elif key > root.key:
        root.right = insert(root.right, key)
    return root                            # duplicates ignored

def search(root, key):
    while root and root.key != key:
        root = root.left if key < root.key else root.right
    return root

def minimum(root):
    while root.left:
        root = root.left
    return root

def maximum(root):
    while root.right:
        root = root.right
    return root

def delete(root, key):                     # O(h)
    if root is None:
        return None
    if key < root.key:
        root.left = delete(root.left, key)
    elif key > root.key:
        root.right = delete(root.right, key)
    else:
        if root.left is None:              # 0 or 1 child
            return root.right
        if root.right is None:
            return root.left
        s = minimum(root.right)            # 2 children: successor
        root.key = s.key
        root.right = delete(root.right, s.key)
    return root

def height(n):                             # empty tree: -1
    return -1 if n is None else 1 + max(height(n.left),
                                        height(n.right))

def preorder(n):
    return [] if n is None else \
        [n.key] + preorder(n.left) + preorder(n.right)

def inorder(n):
    return [] if n is None else \
        inorder(n.left) + [n.key] + inorder(n.right)

def postorder(n):
    return [] if n is None else \
        postorder(n.left) + postorder(n.right) + [n.key]

def levelorder(root):
    out, q = [], [root] if root else []
    while q:
        n = q.pop(0)
        out.append(n.key)
        q += [c for c in (n.left, n.right) if c]
    return out

root = None
for k in (50, 30, 70, 20, 40, 60, 80, 35):
    root = insert(root, k)
print("pre ", preorder(root))
print("in  ", inorder(root))
print("post", postorder(root))
print("lvl ", levelorder(root))
print("min", minimum(root).key, "max", maximum(root).key,
      "height", height(root))
for k in (20, 30, 50):                     # leaf, one child, two
    root = delete(root, k)
    print("delete", k, "->", inorder(root), "root", root.key)

skew = None
for k in range(1, 8):                      # sorted input
    skew = insert(skew, k)
print("skewed height", height(skew), "vs balanced 2")
```

Output:

```text
pre  [50, 30, 20, 40, 35, 70, 60, 80]
in   [20, 30, 35, 40, 50, 60, 70, 80]
post [20, 35, 40, 30, 60, 80, 70, 50]
lvl  [50, 30, 70, 20, 40, 60, 80, 35]
min 20 max 80 height 3
delete 20 -> [30, 35, 40, 50, 60, 70, 80] root 50
delete 30 -> [35, 40, 50, 60, 70, 80] root 50
delete 50 -> [35, 40, 60, 70, 80] root 60
skewed height 6 vs balanced 2
```

The sorted-insertion run shows the degeneration: height 6 for 7 keys, against 2 for the balanced arrangement.

### 5.5 AVL tree

**Algorithm.** Insert recursively; on the way back update heights and compute the balance factor; if $|BF|>1$ apply LL, RR, LR or RL by comparing the new key with the child's key. Insertion $O(\log n)$; at most one rotation (or double rotation).

```python
class A:
    def __init__(self, key):
        self.key, self.left, self.right, self.h = key, None, None, 1

def h(n):
    return n.h if n else 0

def bf(n):                                 # balance factor
    return h(n.left) - h(n.right)

def upd(n):
    n.h = 1 + max(h(n.left), h(n.right))

def rot_right(y):                          # fixes LL
    x = y.left
    y.left, x.right = x.right, y
    upd(y); upd(x)
    return x

def rot_left(x):                           # fixes RR
    y = x.right
    x.right, y.left = y.left, x
    upd(x); upd(y)
    return y

def insert(n, key, log):
    if n is None:
        return A(key)
    if key < n.key:
        n.left = insert(n.left, key, log)
    elif key > n.key:
        n.right = insert(n.right, key, log)
    else:
        return n
    upd(n)
    b = bf(n)
    if b > 1 and key < n.left.key:         # LL
        log.append(f"LL at {n.key}"); return rot_right(n)
    if b < -1 and key > n.right.key:       # RR
        log.append(f"RR at {n.key}"); return rot_left(n)
    if b > 1:                              # LR
        log.append(f"LR at {n.key}")
        n.left = rot_left(n.left); return rot_right(n)
    if b < -1:                             # RL
        log.append(f"RL at {n.key}")
        n.right = rot_right(n.right); return rot_left(n)
    return n

def inorder(n):
    return [] if n is None else inorder(n.left) + [n.key] \
        + inorder(n.right)

def preorder(n):
    return [] if n is None else [n.key] + preorder(n.left) \
        + preorder(n.right)

def check(n):                              # |bf| <= 1 everywhere
    return n is None or (abs(bf(n)) <= 1 and check(n.left)
                         and check(n.right))

for seq in ([30, 20, 10], [10, 20, 30], [30, 10, 20], [10, 30, 20]):
    root, log = None, []
    for k in seq:
        root = insert(root, k, log)
    print(seq, "->", log, "root", root.key)

root, log = None, []
for k in range(1, 16):                     # sorted input
    root = insert(root, k, log)
print("1..15 height", h(root))
print("preorder", preorder(root))
print("balanced:", check(root), "rotations:", len(log))
```

Output:

```text
[30, 20, 10] -> ['LL at 30'] root 20
[10, 20, 30] -> ['RR at 10'] root 20
[30, 10, 20] -> ['LR at 30'] root 20
[10, 30, 20] -> ['RL at 10'] root 20
1..15 height 4
preorder [8, 4, 2, 1, 3, 6, 5, 7, 12, 10, 9, 11, 14, 13, 15]
balanced: True rotations: 11
```

Each of the four three-key sequences triggers exactly one case and ends with 20 at the root; inserting $1,\dots,15$ in sorted order (the BST worst case) yields a perfect tree of height 4 levels.

### 5.6 Red-black tree (insertion)

**Algorithm.** Standard BST insertion of a red node followed by the fix-up loop of Section 2.6 (recolour when the uncle is red; rotate when it is black); the checker `black_height` asserts properties 4 and 5.

```python
RED, BLACK = "R", "B"

class N:
    def __init__(self, key, color=RED, parent=None):
        self.key, self.color, self.parent = key, color, parent
        self.left = self.right = None

class RBTree:
    def __init__(self):
        self.root = None

    def rotate_left(self, x):
        y = x.right
        x.right = y.left
        if y.left: y.left.parent = x
        y.parent = x.parent
        if x.parent is None:       self.root = y
        elif x is x.parent.left:   x.parent.left = y
        else:                      x.parent.right = y
        y.left, x.parent = x, y

    def rotate_right(self, x):
        y = x.left
        x.left = y.right
        if y.right: y.right.parent = x
        y.parent = x.parent
        if x.parent is None:       self.root = y
        elif x is x.parent.right:  x.parent.right = y
        else:                      x.parent.left = y
        y.right, x.parent = x, y

    def insert(self, key, log=None):
        z, p, cur = N(key), None, self.root
        while cur:
            p = cur
            cur = cur.left if key < cur.key else cur.right
        z.parent = p
        if p is None:   self.root = z
        elif key < p.key: p.left = z
        else:             p.right = z
        self.fix(z, log if log is not None else [])

    def fix(self, z, log):
        while z.parent and z.parent.color == RED:
            g = z.parent.parent
            left = z.parent is g.left
            u = g.right if left else g.left     # uncle
            if u and u.color == RED:            # case 1: recolor
                z.parent.color = u.color = BLACK
                g.color = RED
                log.append(f"recolor around {g.key}")
                z = g
                continue
            if left and z is z.parent.right:    # case 2: LR
                z = z.parent; self.rotate_left(z)
                log.append(f"rotate left {z.key}")
            elif not left and z is z.parent.left:   # RL
                z = z.parent; self.rotate_right(z)
                log.append(f"rotate right {z.key}")
            z.parent.color = BLACK              # case 3
            g.color = RED
            if left: self.rotate_right(g)
            else:    self.rotate_left(g)
            log.append(f"rotate {'right' if left else 'left'}"
                       f" {g.key}")
        self.root.color = BLACK

def black_height(n):                   # raises if a property breaks
    if n is None:
        return 1
    if n.color == RED:
        for c in (n.left, n.right):
            assert c is None or c.color == BLACK, "red-red"
    a, b = black_height(n.left), black_height(n.right)
    assert a == b, "black-height mismatch"
    return a + (n.color == BLACK)

def show(n):
    if n is None:
        return "."
    return f"{n.key}{n.color}({show(n.left)} {show(n.right)})"

t = RBTree()
for k in (10, 20, 30, 15, 25, 5, 1):
    log = []
    t.insert(k, log)
    print(f"insert {k:2d}: {log}")
print(show(t.root))
print("root", t.root.color, "black-height",
      black_height(t.root) - 1)
big = RBTree()
for k in range(1, 1001):
    big.insert(k)
def hgt(n):
    return 0 if n is None else 1 + max(hgt(n.left), hgt(n.right))
print("1000 sorted keys: height", hgt(big.root),
      "black-height", black_height(big.root) - 1)
```

Output:

```text
insert 10: []
insert 20: []
insert 30: ['rotate left 10']
insert 15: ['recolor around 20']
insert 25: []
insert  5: []
insert  1: ['recolor around 10']
20B(10R(5B(1R(. .) .) 15B(. .)) 30B(25R(. .) .))
root B black-height 2
1000 sorted keys: height 17 black-height 9
```

### 5.7 Graph representations

```python
from collections import deque

V = ["A", "B", "C", "D", "E"]
E = [("A", "B", 4), ("A", "C", 1), ("B", "C", 2), ("B", "D", 5)]
idx = {v: i for i, v in enumerate(V)}

# 1. adjacency matrix (undirected, weighted): O(V^2) space
n = len(V)
M = [[0] * n for _ in range(n)]
for u, v, w in E:
    M[idx[u]][idx[v]] = M[idx[v]][idx[u]] = w
print("matrix:")
for r in M:
    print(" ", r)

# 2. adjacency list: O(V + E) space
adj = {v: [] for v in V}
for u, v, w in E:
    adj[u].append((v, w))
    adj[v].append((u, w))
print("list  :")
for v in V:
    print(" ", v, "->", adj[v])

# 3. edge list: O(E) space
print("edges :", E)

def degree(v):
    return len(adj[v])
print("degrees:", {v: degree(v) for v in V},
      "sum =", sum(map(degree, V)), "= 2|E| =", 2 * len(E))

def components():
    seen, comps = set(), []
    for s in V:
        if s in seen:
            continue
        comp, q = [], deque([s])
        seen.add(s)
        while q:
            u = q.popleft()
            comp.append(u)
            for v, _ in adj[u]:
                if v not in seen:
                    seen.add(v); q.append(v)
        comps.append(comp)
    return comps
print("components:", components())

def has_cycle():                       # undirected, DFS with parent
    seen = set()
    def dfs(u, parent):
        seen.add(u)
        for v, _ in adj[u]:
            if v not in seen:
                if dfs(v, u):
                    return True
            elif v != parent:
                return True
        return False
    return any(dfs(s, None) for s in V if s not in seen)
print("has cycle:", has_cycle())

# edge test costs
print("edge A-D?", M[idx["A"]][idx["D"]] != 0,
      "(O(1) matrix); list needs O(deg) scan:",
      any(v == "D" for v, _ in adj["A"]))
```

Output:

```text
matrix:
  [0, 4, 1, 0, 0]
  [4, 0, 2, 5, 0]
  [1, 2, 0, 0, 0]
  [0, 5, 0, 0, 0]
  [0, 0, 0, 0, 0]
list  :
  A -> [('B', 4), ('C', 1)]
  B -> [('A', 4), ('C', 2), ('D', 5)]
  C -> [('A', 1), ('B', 2)]
  D -> [('B', 5)]
  E -> []
edges : [('A', 'B', 4), ('A', 'C', 1), ('B', 'C', 2), ('B', 'D', 5)]
degrees: {'A': 2, 'B': 3, 'C': 2, 'D': 1, 'E': 0} sum = 8 = 2|E| = 8
components: [['A', 'B', 'C', 'D'], ['E']]
has cycle: True
edge A-D? False (O(1) matrix); list needs O(deg) scan: False
```

## 6. Worked Examples

### Example 1: Delete from a singly linked list

**Problem.** The list is $5\to10\to20\to25\to30$. Delete 5, then 30, then 20. Show the pointer changes.

**Solution.** *Delete 5:* `prev` is `None` so `head = head.next`; list $10\to20\to25\to30$. *Delete 30:* walk with `prev=25, cur=30`; `25.next = None`; list $10\to20\to25$. *Delete 20:* `prev=10, cur=20`; `10.next = 25`; list $10\to25$. **Answer:** $10\to25$, each deletion after a search of $O(n)$.

### Example 2: Postfix evaluation of $(2+3)\times4-6/2$

**Solution.** Postfix: `2 3 + 4 * 6 2 / -`. Stack trace: push 2; push 3; `+` pops 3,2, pushes 5; push 4; `*` pops 4,5, pushes 20; push 6; push 2; `/` pops 2,6, pushes 3; `-` pops 3,20, pushes 17. **Answer: 17**, matching the program.

### Example 3: BST construction, traversals and deletion

**Problem.** Insert 50, 30, 70, 20, 40, 60, 80, 35 into an empty BST; list the four traversals; delete 20, 30, 50.

**Solution.** Tree: 50 with left 30 (children 20 and 40, where 40 has left child 35) and right 70 (children 60 and 80). Preorder $50,30,20,40,35,70,60,80$; inorder $20,30,35,40,50,60,70,80$ (sorted); postorder $20,35,40,30,60,80,70,50$; level-order $50,30,70,20,40,60,80,35$; height 3. *Delete 20* (leaf): removed. *Delete 30* (now one child, 40): splice 40 (with its subtree) into 30's place. *Delete 50* (two children): the successor is the minimum of the right subtree, 60; copy 60 into the root and delete the old 60 leaf. The final inorder $35,40,60,70,80$ with root 60, as the program shows.

### Example 4: AVL insertion with rotations

**Problem.** Insert 10, 20, 30, 40, 50, 25 into an empty AVL tree.

**Solution.** After 10, 20 no imbalance. Insert 30: node 10 has $BF=-2$ (RR) so rotate left at 10; root 20 with children 10, 30. Insert 40: no imbalance (path 20, 30, 40: $BF$ of 30 is $-1$, of 20 is $-1$). Insert 50: node 30 has $BF=-2$ (RR); rotate left at 30; the subtree becomes 40 with children 30, 50. Insert 25: it goes 20, 40, 30, then left of 30; node 20 gets $BF=-2$ with the new key inside the **left** subtree of its right child, so RL: rotate right at 40, then left at 20. Final preorder $30,20,10,25,40,50$; root 30. The program output matches. **Interpretation:** each insertion cost one search of $O(\log n)$ plus at most one rotation.

### Example 5: Red-black insertion trace

**Problem.** Insert 10, 20, 30, 15, 25, 5, 1 into an empty red-black tree.

**Solution.** 10 is the root (black). 20 red right child of 10. 30: parent 20 red, uncle (none) black, outer (RR) so rotate left at 10, recolour: 20 black with red children 10 and 30. 15: parent 10 red, uncle 30 red, so recolour (10, 30 black, 20 red); 20 is the root so it is recoloured black. 25 goes under 30 (parent black): no change. 5 goes under 10: no change. 1: parent 5 red, uncle 15 red, so recolour (5, 15 black, 10 red); 10's parent 20 is black, so stop. Final tree: $20_B(10_R(5_B(1_R)\ 15_B)\ 30_B(25_R))$, black-height 2, matching the printed result. **Check:** no red node has a red child; every root-to-leaf path has two black nodes.

### Example 6: Choosing a graph representation

**Problem.** A road network has $V=10^4$ junctions and $E=2\times10^4$ roads. Compare matrix and list.

**Solution.** Matrix: $V^2=10^8$ cells. List: $V+2E=5\times10^4$ entries. The graph is sparse ($E\ll V^2$, density $2\times10^4/(10^8/2)=0.04\%$), so the **adjacency list** is about 2000 times smaller and lists the neighbours of a junction in $O(\deg)$ rather than $O(V)$.

## 7. Comparative Analysis

| Structure | Access | Search | Insert | Delete | Space | Best when |
|---|---|---|---|---|---|---|
| Array | $O(1)$ | $O(n)$ ($O(\log n)$ sorted) | $O(n)$ | $O(n)$ | $O(n)$ | indexed access |
| Singly linked list | $O(n)$ | $O(n)$ | $O(1)$ at head | $O(n)$ | $O(n)$ | frequent head updates |
| Doubly linked list | $O(n)$ | $O(n)$ | $O(1)$ at either end | $O(1)$ given the node | $O(n)$ | two-way traversal, LRU lists |
| Stack | top only | $O(n)$ | $O(1)$ | $O(1)$ | $O(n)$ | LIFO, recursion |
| Queue | front only | $O(n)$ | $O(1)$ | $O(1)$ | $O(n)$ | FIFO, BFS |
| BST (average) | | $O(\log n)$ | $O(\log n)$ | $O(\log n)$ | $O(n)$ | random insertions |
| BST (worst) | | $O(n)$ | $O(n)$ | $O(n)$ | $O(n)$ | never rely on it |
| AVL / red-black | | $O(\log n)$ | $O(\log n)$ | $O(\log n)$ | $O(n)$ | guaranteed bounds |

| Stack | Queue |
|---|---|
| LIFO, one open end | FIFO, two ends |
| recursion, undo, DFS | scheduling, buffering, BFS |

**Commonly confused.** *Depth versus height* (distance from the root versus distance to the deepest leaf); *full versus complete* (shape of children versus level filling); *BST versus heap* (a heap orders only parent against child; a BST orders the entire left against the entire right subtree); *simple versus circular queue* (the second reuses slots).

## 8. Real-World Applications and Case Studies

- **Operating systems:** ready queues and I/O buffers are queues; the call stack is a stack; the kernel uses red-black trees and doubly linked lists extensively (process scheduling, memory regions).
- **Compilers and calculators:** parsing and evaluating expressions use stacks and expression trees.
- **Databases and file systems:** balanced search trees (B-trees, a generalisation) index disk blocks; AVL/red-black trees back in-memory ordered maps.
- **Networks and maps:** road, social and web networks are graphs, stored as adjacency lists; dense small graphs such as a flight-time matrix use matrices.
- **Case study, sorted input.** Building an index by inserting 100,000 already sorted keys into a plain BST costs about $5\times10^9$ comparisons (a chain of 100,000 nodes); the same insertions into an AVL tree cost about $100{,}000\times17=1.7\times10^6$.

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Linked-list code fails on the boundary cases: an empty list, a single node, and the head or tail. Test deletion of the only node (head and tail must both become `None`) and of the tail of a doubly or circular list.

> **Watch Out:** Do not claim a plain BST is $O(\log n)$. That holds only for balanced or random-order input; sorted insertion gives a linked list with $O(n)$ operations. The guarantee comes from AVL or red-black balancing.

> **Watch Out:** In a circular array queue, `front == rear` is ambiguous (empty or full). Keep a `count` (or leave one cell unused). Likewise, check overflow before and underflow before every push/pop.

> **Watch Out:** Tree height and depth conventions differ between books (a single node has height 0 or 1). State your convention; this note uses edges (single node height 0, empty tree $-1$), while the AVL code counts nodes (leaf height 1). Using the wrong one makes bounds such as $2^{h+1}-1$ off by one.

> **Watch Out:** A red-black tree is not "red nodes balanced like AVL": its balance is looser (up to $2\times$ in path length), and the root and the leaves must be black. Inserting a node as black (instead of red) breaks the black-height property.

## 10. Exam-Oriented Solved Problems

### Q1 Definition

*Define a stack and give three applications.* A stack is a LIFO ADT with push, pop, peek and is_empty operating at one end. Applications: function-call management/recursion, infix-to-postfix conversion and postfix evaluation, parenthesis matching (and depth-first search).

### Q2 Number of leaves

*A full binary tree has 15 internal nodes. How many leaves and total nodes?* In a full binary tree every internal node has two children, so $n_2=15$ and $n_0=n_2+1=16$; total $n=31$.

### Q3 Tree reconstruction

*Preorder: A B D E C F; inorder: D B E A F C. Construct the tree and give the postorder.* The first preorder element A is the root; inorder splits into left $\{D,B,E\}$ and right $\{F,C\}$. For the left subtree, preorder $B,D,E$: root B, inorder $D\,B\,E$ gives D left, E right. For the right subtree, preorder $C,F$: root C, inorder $F\,C$ gives F as the left child. Postorder: $D,E,B,F,C,A$.

### Q4 Maximum nodes and minimum height

*What is the minimum height of a binary tree with 100 nodes?* $h\ge\lceil\log_2101\rceil-1=7-1=6$ (a tree of height 6 holds at most $2^7-1=127\ge100$; height 5 holds at most 63).

### Q5 AVL rotation

*Insert 50, 40, 45 into an empty AVL tree.* After 50, 40 the tree is a left chain; inserting 45 goes to the right of 40: node 50 has $BF=+2$, with the key in the right subtree of its left child: **LR**. Rotate left at 40 (45 becomes the left child of 50, with 40 below it), then right at 50: 45 becomes the root with children 40 and 50.

### Q6 Red-black validity

*Is a tree valid if a red node has a red child?* No: property 4 forbids consecutive reds; the fix is recolouring or rotation depending on the uncle's colour.

### Q7 Representation choice

*A graph has 1000 vertices and 1500 edges. Compare memory for the matrix and the adjacency list.* Matrix $10^6$ cells; list $V+2E=4000$ entries. The list is about 250 times smaller; use it.

### Q8 Circular queue arithmetic

*A circular queue has capacity 5, `front = 3`, `count = 4`. Where is the next element enqueued and what are the occupied slots?* Rear slot $=(3+4)\bmod5=2$; occupied slots are $3,4,0,1$; after the enqueue the slots are $3,4,0,1,2$ and the queue is full.

## 11. Independent Practice Questions

1. Write the steps (pointer assignments) to delete the tail node of a doubly linked list that holds three nodes, and explain what must additionally be done when the list holds exactly one node.

2. Convert the infix expression $a+b\times(c-d)^{e}/f$ to postfix with a stack trace (^ right-associative), and evaluate the result for $a=2,b=3,c=7,d=4,e=2,f=3$.

3. Insert the keys 45, 25, 65, 15, 35, 55, 75, 30 into an empty BST; give the preorder, inorder, postorder and level-order traversals, then delete 25 and 45 and draw the final tree.

4. Insert 14, 17, 11, 7, 53, 4, 13 into an empty AVL tree, naming each rotation used and the final tree.

5. Prove that the height of a red-black tree with $n$ internal nodes is at most $2\log_2(n+1)$, and compare the AVL and red-black trees for a workload that is 95% lookups.

## 12. Quick Revision Sheet

**Definitions.** ADT: operations without implementation. Stack: LIFO. Queue: FIFO. Deque: both ends. BST: left $<$ node $<$ right. AVL: $|h_L-h_R|\le1$. Red-black: root black, no red-red, equal black-height.

| Item | Formula or fact |
|---|---|
| Max nodes, binary tree of height $h$ | $2^{h+1}-1$ |
| Min height with $n$ nodes | $\lceil\log_2(n+1)\rceil-1$ |
| Leaves vs degree-2 nodes | $n_0=n_2+1$ |
| Array tree indices (0-based) | children $2i+1$, $2i+2$; parent $\lfloor(i-1)/2\rfloor$ |
| Circular queue rear | $(\text{front}+\text{count})\bmod\text{cap}$ |
| AVL min nodes | $N(h)=N(h-1)+N(h-2)+1$; $h<1.44\log_2(n+2)$ |
| Red-black height | $\le2\log_2(n+1)$ |
| Handshaking lemma | $\sum\deg(v)=2|E|$ |
| Graph storage | matrix $\Theta(V^2)$; list $\Theta(V+E)$; edge list $\Theta(E)$ |

| Structure | Key operation costs |
|---|---|
| Linked list | head insert $O(1)$; search, delete by key $O(n)$ |
| Stack/queue | push/pop, enqueue/dequeue $O(1)$ |
| BST | $O(h)$: $\log n$ best/average, $n$ worst |
| AVL, red-black | $O(\log n)$ guaranteed |

**Traversals.** Pre: N L R. In: L N R (sorted for BST). Post: L R N. Level: queue.
**Rotations.** LL: right; RR: left; LR: left then right; RL: right then left.
**RB insertion.** New node red; uncle red: recolour and go up; uncle black: (rotate to straighten if inner), rotate grandparent, recolour.
**Traps.** Empty/single-node cases; BST not always $O(\log n)$; full $\ne$ complete; height conventions; circular queue full/empty ambiguity.

## 13. Further Reading and Knowledge Connections

**Connections.** Topic 2 formalises the $O$ notation used here; the BFS and DFS algorithms of the graph topics build on queues, stacks and adjacency lists; heaps (priority queues) and hashing appear in later topics; Kruskal's algorithm uses the edge list; B-trees generalise balanced trees for disks.

**Sources.**

- T. H. Cormen, C. E. Leiserson, R. L. Rivest and C. Stein, *Introduction to Algorithms* (linked lists, stacks, queues, red-black trees; the proofs above follow its approach).
- M. A. Weiss, *Data Structures and Algorithm Analysis* (AVL trees, BSTs, graph representations).
- E. Horowitz, S. Sahni and S. Rajasekaran, *Fundamentals of Computer Algorithms*.
- G. M. Adelson-Velsky and E. M. Landis, "An algorithm for the organization of information", 1962 (AVL trees); R. Bayer, "Symmetric binary B-trees", 1972 (origin of red-black trees). *Historical context, optional.*
