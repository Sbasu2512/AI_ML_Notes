# ECS 5201 – Artificial Intelligence

## 1. Introduction to Artificial Intelligence
- [ ] Meaning, scope, goals and foundations of Artificial Intelligence
- [ ] Brief history and major approaches to AI
- [ ] AI problem characteristics and problem formulation
- [ ] Rationality, performance measures and rational agents
- [ ] Intelligent agents: sensors, actuators, agent function and agent program
- [ ] PEAS: performance measure, environment, actuators and sensors
- [ ] Properties of task environments
- [ ] Fully/partially observable and deterministic/stochastic environments
- [ ] Episodic/sequential, static/dynamic and discrete/continuous environments
- [ ] Single-agent and multi-agent environments
- [ ] Simple reflex, model-based, goal-based, utility-based and learning agents

## 2. Problem-solving by search
- [ ] Problem-solving agents and goal formulation
- [ ] State-space representation and search problem formulation
- [ ] Initial state, actions, transition model, goal test and path cost
- [ ] Search trees versus search graphs
- [ ] Frontier, explored set, repeated states and cycle checking
- [ ] Completeness, optimality, time complexity and space complexity
- [ ] Example problems: route finding, vacuum world, 8-puzzle and missionaries/cannibals

## 3. Uninformed search
- [ ] Breadth-first search (BFS): algorithm, queue and properties
- [ ] BFS completeness, optimality, time and space complexity
- [ ] Depth-first search (DFS): algorithm, stack/recursion and properties
- [ ] DFS limitations, completeness and optimality
- [ ] Uniform-cost search (UCS): path-cost priority and algorithm
- [ ] UCS completeness and optimality conditions
- [ ] Compare BFS, DFS and UCS
- [ ] Implement and trace BFS, DFS and UCS on sample graphs

## 4. Informed search
- [ ] Heuristic functions: definition, purpose and examples
- [ ] Designing and evaluating heuristic functions
- [ ] Admissible and consistent heuristics
- [ ] Greedy best-first search
- [ ] A* search and evaluation function f(n) = g(n) + h(n)
- [ ] A* algorithm and open/closed lists
- [ ] A* completeness and optimality conditions
- [ ] Heuristic dominance and combining heuristics
- [ ] Trace A* on route-finding and 8-puzzle examples

## 5. Local search and optimization
- [ ] Local-search formulation and state-space landscape
- [ ] Hill-climbing search and its variants
- [ ] Local maxima, plateaus and ridges
- [ ] Random-restart hill climbing
- [ ] Simulated annealing and temperature schedule
- [ ] Beam search and beam-width trade-offs
- [ ] Compare local-search methods by memory, solution quality and runtime
- [ ] Apply local search to scheduling and optimization examples

## 6. Adversarial search
- [ ] Game formulation: initial state, legal moves, terminal test and utility
- [ ] Two-player, zero-sum and deterministic game assumptions
- [ ] Minimax algorithm and game-tree evaluation
- [ ] Minimax implementation and hand-traced examples
- [ ] Alpha-beta pruning: alpha and beta bounds
- [ ] Move ordering and its effect on pruning
- [ ] Depth-limited search and evaluation functions
- [ ] Chance and uncertainty in games: introductory concepts
- [ ] Partially observable games: uncertainty about state and belief-state intuition
- [ ] Compare minimax and alpha-beta search

## 7. Problem reduction
- [ ] Problem decomposition and AND-OR graphs
- [ ] OR nodes versus AND nodes
- [ ] Solution subgraphs in AND-OR search
- [ ] AO* algorithm: intuition, steps and evaluation
- [ ] Trace AO* on a small problem-reduction graph
- [ ] Compare ordinary state-space search with problem-reduction search

## 8. Constraint Satisfaction Problems (CSPs)
- [ ] CSP definition: variables, domains and constraints
- [ ] Unary, binary and global constraints
- [ ] Constraint graphs and constraint networks
- [ ] Examples: map colouring, N-Queens and Sudoku
- [ ] Backtracking search for CSPs
- [ ] Variable ordering and value ordering
- [ ] Forward checking
- [ ] Arc consistency and constraint propagation
- [ ] AC-3 algorithm and worked trace
- [ ] Detecting failure early and comparing CSP strategies

## 9. Knowledge representation, reasoning and planning
- [ ] Knowledge-based agents and knowledge bases
- [ ] Propositional logic: syntax, semantics and entailment
- [ ] Logical connectives, truth tables and equivalence
- [ ] Inference rules and propositional reasoning
- [ ] First-order logic: predicates, constants, variables and quantifiers
- [ ] Translate natural-language statements into first-order logic
- [ ] Unification and substitution
- [ ] Forward chaining and backward chaining
- [ ] Resolution and proof by contradiction
- [ ] Knowledge-representation trade-offs and limitations
- [ ] Planning concepts: states, actions, preconditions and effects
- [ ] Classical planning formulation and simple planning examples

## 10. Learning techniques
- [ ] Learning in AI: tasks, feedback and performance
- [ ] Meta-heuristics and genetic algorithms
- [ ] Genetic algorithm workflow: encoding, fitness, selection, crossover and mutation
- [ ] Bayesian learning and Bayes' rule
- [ ] Naive Bayes classifier and conditional-independence assumption
- [ ] Decision trees: nodes, branches and leaves
- [ ] Entropy and information gain
- [ ] Gini impurity and split selection
- [ ] Decision-tree construction, overfitting and pruning
- [ ] Compare genetic, Bayesian and decision-tree approaches

## 11. Advanced AI techniques and applications
- [ ] Survey of advanced AI techniques beyond the core outline
- [ ] Select an AI method based on problem structure and constraints
- [ ] Applications of search, planning, CSPs and learning
- [ ] Limitations, robustness, explainability and responsible use of AI

## 12. Laboratory and implementation work
- [ ] Implement BFS and DFS and compare explored nodes
- [ ] Implement UCS and test varying path costs
- [ ] Implement A* with an admissible heuristic
- [ ] Implement hill climbing and simulated annealing
- [ ] Implement minimax and alpha-beta pruning for a small game
- [ ] Implement a CSP solver using backtracking and forward checking
- [ ] Implement arc consistency / AC-3
- [ ] Represent facts and perform basic logical inference
- [ ] Implement a genetic algorithm for a toy optimization problem
- [ ] Build a Naive Bayes classifier
- [ ] Train and interpret a decision tree
- [ ] Document assumptions, complexity, test cases and results

## 13. Revision and examination preparation
- [ ] Prepare a comparison table for all search algorithms
- [ ] Practise tracing BFS, DFS, UCS and A*
- [ ] Practise minimax trees and alpha-beta pruning
- [ ] Solve CSPs using backtracking, forward checking and arc consistency
- [ ] Translate statements into propositional and first-order logic
- [ ] Solve entropy, information-gain and Naive Bayes problems
- [ ] Revise genetic-algorithm steps and terminology
- [ ] Prepare concise definitions, diagrams and algorithm pseudocode
- [ ] Practise assignments, quizzes and end-semester style questions
