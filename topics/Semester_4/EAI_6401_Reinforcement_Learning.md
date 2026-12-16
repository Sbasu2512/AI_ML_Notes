# EAI 6401 — Reinforcement Learning

## Syllabus scope

The curriculum covers RL foundations and terminology, probability concepts, Markov Decision Processes (MDPs), the Markov property, Bellman equations, state/action value functions, dynamic programming, Monte Carlo methods, temporal-difference learning, deep Q-networks, policy-based methods, REINFORCE, actor-critic methods, meta-learning, multi-agent RL, ethics and real-world applications.

## Detailed study checklist

### 1. Foundations of Reinforcement Learning
- [ ] Machine learning paradigms and where RL fits
- [ ] Definition and objectives of reinforcement learning
- [ ] Agent, environment, state, action and reward
- [ ] Policy, return, episode and trajectory
- [ ] Reward signal and cumulative reward
- [ ] Discount factor and its interpretation
- [ ] Episodic versus continuing tasks
- [ ] Exploration versus exploitation
- [ ] On-policy versus off-policy learning
- [ ] Model-based versus model-free RL
- [ ] RL terminology and problem formulation

### 2. Probability Concepts for RL
- [ ] Probability axioms and basic probability rules
- [ ] Conditional probability and independence
- [ ] Random variables and probability distributions
- [ ] Expectation, variance and covariance
- [ ] Joint and conditional distributions
- [ ] Correlation and its interpretation
- [ ] Conditional expectation
- [ ] Sampling and empirical estimates
- [ ] Probability concepts used in stochastic policies and transitions

### 3. Markov Decision Processes
- [ ] Sequential decision-making under uncertainty
- [ ] Markov property and memoryless state representation
- [ ] MDP components: states, actions, transitions, rewards and discount factor
- [ ] Transition probability model
- [ ] Reward function
- [ ] State-transition diagrams and examples
- [ ] Finite and infinite horizon settings
- [ ] Policy definitions: deterministic and stochastic
- [ ] MDP formulation of practical problems
- [ ] Bellman expectation equation
- [ ] Bellman optimality equation
- [ ] Deriving Bellman equations for value functions
- [ ] Understanding terminal states and episodic returns

### 4. State-Value and Action-Value Functions
- [ ] State-value function Vπ(s)
- [ ] Action-value function Qπ(s,a)
- [ ] Relationship between state and action values
- [ ] Value functions under a fixed policy
- [ ] Optimal value functions
- [ ] Bellman expectation relations for V and Q
- [ ] Bellman optimality relations for V and Q
- [ ] Greedy policy improvement from value estimates
- [ ] Worked numerical examples of value calculation

### 5. Dynamic Programming
- [ ] Dynamic programming assumptions and known model requirement
- [ ] Policy evaluation
- [ ] Iterative policy evaluation
- [ ] Policy improvement
- [ ] Policy iteration
- [ ] Value iteration
- [ ] Generalized policy iteration
- [ ] Convergence intuition and stopping criteria
- [ ] Computational considerations and limitations
- [ ] Solve a small MDP by hand using policy/value iteration

### 6. Monte Carlo Methods
- [ ] Monte Carlo prediction
- [ ] Returns and sampled episodes
- [ ] First-visit and every-visit methods
- [ ] Monte Carlo policy evaluation
- [ ] Monte Carlo control
- [ ] Exploring starts
- [ ] Epsilon-soft policies
- [ ] On-policy Monte Carlo control
- [ ] Off-policy learning and importance sampling
- [ ] Variance and limitations of Monte Carlo methods
- [ ] Compare Monte Carlo with dynamic programming

### 7. Temporal-Difference Learning
- [ ] TD learning intuition and bootstrapping
- [ ] TD(0) prediction
- [ ] TD error and update equation
- [ ] SARSA: on-policy TD control
- [ ] Q-learning: off-policy TD control
- [ ] Expected SARSA (supporting comparison)
- [ ] Eligibility traces and TD(λ) (supporting detail)
- [ ] Learning-rate and exploration effects
- [ ] Convergence intuition and practical limitations
- [ ] Compare DP, Monte Carlo and TD learning

### 8. Q-Learning and Deep Q-Networks
- [ ] Tabular Q-learning recap
- [ ] Limits of tabular methods in large state spaces
- [ ] Function approximation for value estimation
- [ ] Neural network as a Q-function approximator
- [ ] Deep Q-Network (DQN) architecture
- [ ] Experience replay buffer
- [ ] Target network and why it is used
- [ ] DQN training procedure and loss
- [ ] Exploration strategies such as epsilon-greedy
- [ ] Stability challenges in deep RL
- [ ] Evaluation of learned policies
- [ ] Practical applications and limitations of DQN

### 9. Policy Optimization
- [ ] Value-based versus policy-based methods
- [ ] Parameterized stochastic policies
- [ ] Policy objective and expected return
- [ ] Policy gradient theorem: intuition and formulation
- [ ] REINFORCE algorithm
- [ ] Return-based policy updates
- [ ] Variance in policy-gradient estimates
- [ ] Baselines and variance reduction
- [ ] Actor–critic architecture: actor and critic roles
- [ ] Advantage function and advantage estimation
- [ ] Actor–critic update intuition
- [ ] Comparison of REINFORCE and actor–critic methods

### 10. Deep Reinforcement Learning Workflow
- [ ] Environment design and state/action/reward specification
- [ ] Selecting an algorithm for a task
- [ ] Training loop: interaction, storage, update and evaluation
- [ ] Reward scaling and reward shaping considerations
- [ ] Hyperparameters: learning rate, discount and exploration
- [ ] Reproducibility, random seeds and multiple runs
- [ ] Monitoring reward curves and learning stability
- [ ] Common failure modes and debugging strategies
- [ ] Safety and constraints in real-world RL

### 11. Recent Advances and Applications
- [ ] Meta-learning in reinforcement learning
- [ ] Motivation for learning to learn across tasks
- [ ] Multi-agent reinforcement learning: setting and terminology
- [ ] Cooperative and competitive multi-agent settings
- [ ] Non-stationarity and coordination challenges
- [ ] Ethics in RL: reward specification and unintended behaviour
- [ ] Safety, robustness and human oversight
- [ ] Robotics applications
- [ ] Game-development applications
- [ ] Autonomous systems applications
- [ ] Real-world deployment challenges and sim-to-real considerations (supplementary detail)

### 12. Practical Implementation and Revision
- [ ] Implement a small tabular MDP
- [ ] Solve an MDP using value iteration and policy iteration
- [ ] Implement Monte Carlo prediction or control
- [ ] Implement TD control using SARSA or Q-learning
- [ ] Implement a DQN on a suitable environment
- [ ] Implement REINFORCE or an actor–critic method
- [ ] Compare learning curves and final policy performance
- [ ] Explain algorithm assumptions, update rules and limitations
- [ ] Prepare numerical problems on returns, Bellman equations and value updates


## AI note-generation instructions

Use this checklist as the syllabus boundary. Create comprehensive, postgraduate-level study notes for every checked topic, in the same order.

For each topic:
1. Explain the concept from first principles and define all terminology.
2. Derive important equations step by step; define every symbol and state assumptions.
3. Explain the intuition, architecture or algorithm, with pseudocode where relevant.
4. Include a worked numerical example or a small illustrative example wherever appropriate.
5. Discuss computational complexity, strengths, limitations and common failure modes where applicable.
6. Include practical applications and one realistic case study.
7. Compare closely related methods in a concise table.
8. Add likely examination questions (conceptual, derivation-based and problem-solving) with model answers.
9. End with a short revision summary and key formulas.

Do not skip subtopics. Distinguish established core material from optional enrichment. If a detail is not specified by the syllabus, label it as supplementary rather than claiming it is explicitly prescribed. Use clear diagrams in Mermaid or ASCII when they improve understanding. Cite reliable textbooks or papers for technical claims.

## Curriculum reference

Source: *IIT Patna & IIIT Ranchi Joint Degree M.Tech in AI & DSE Course Curriculum — Autumn 2025*, EAI 6401, printed pages 34–35 (course outline and learning outcomes).
