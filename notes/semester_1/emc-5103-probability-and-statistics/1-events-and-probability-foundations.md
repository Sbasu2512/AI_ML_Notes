# Events and Probability Foundations

*EMC 5103 – Probability and Statistics*

> **Intuition:** Probability is a number between $0$ and $1$ that measures how strongly we expect an uncertain outcome to occur, and the whole theory is built from a few rules that make those numbers consistent. Learning something new (for example, that a medical test came back positive) shrinks the set of possibilities we still consider, and conditional probability and Bayes' rule are the precise tools for updating our beliefs when this happens.

## 1. Introduction and Overview

**What the topic is about.** The language and the first rules of probability: random experiments, sample spaces and events; the three axioms and what follows from them; conditional probability, the multiplication (chain) rule, the law of total probability, Bayes' rule; and independence of events. The topic closes with the standard applications: medical testing, reliability and classification.

**Why it matters.** Every later topic in this course (random variables, expectation, estimation, hypothesis testing) is built on these rules. In AI and data science the same rules appear as the chain-rule factorization of sequence models, the posterior of a Bayesian classifier, the conditional-independence assumption of naive Bayes and graphical models, and the interpretation of any detector, classifier or screening test.

**The problem it addresses.** We need a consistent calculus for uncertainty that answers three questions: (i) how likely is a combined event (a union, an intersection, a complement)? (ii) how should a probability change when we learn something? (iii) when does learning one thing tell us nothing about another?

**Relevance within the subject.** This is the foundation of the course. Topic 2 turns events into random variables, Topic 5 extends independence to several variables, Topics 7 to 9 use Bayes-style reasoning for estimation, and Topic 11 builds on conditional probabilities of error.

**Prerequisites.** Basic set theory (union, intersection, complement), counting (permutations and combinations), and sums and integrals. Python basics are enough for Section 5.

```mermaid
flowchart TD
    T["Events and probability foundations"]
    T --> V["Vocabulary<br/>experiment, S, events, set algebra"]
    T --> AX["Axioms and rules<br/>complement, addition, bounds"]
    T --> C["Conditioning<br/>P(A | B), chain rule"]
    T --> BR["Inference<br/>total probability, Bayes"]
    T --> I["Independence<br/>pairwise, mutual, conditional"]
    V --> AX
    AX --> C
    C --> BR
    C --> I
    BR --> AP["Applications<br/>testing, reliability, classification"]
    I --> AP
```

*Figure 1. Topic hierarchy. Each box depends on the one above it: the axioms need the vocabulary, conditioning needs the axioms, and both Bayes' rule and independence are special uses of conditioning. The applications use everything.*

## 2. Fundamental Concepts and Definitions

### 2.1 Random Experiments, Sample Spaces, Outcomes and Events

**Definition.** A **random experiment** is a process whose result cannot be predicted with certainty in advance, but whose set of possible results is known and which can in principle be repeated under the same conditions. The **sample space** $S$ (also written $\Omega$) is the set of all possible outcomes; an **outcome** $\omega\in S$ is a single, indivisible result. An **event** is a subset $A\subseteq S$, and $A$ **occurs** if the observed outcome belongs to $A$.

**Intuition.** The sample space is the complete list of "ways things can turn out", and an event is a yes/no question about the outcome ("is the sum 8?"), identified with the set of outcomes for which the answer is yes.

**Purpose and significance.** Probability needs a precise object to assign numbers to. Treating events as sets lets us combine questions with set operations ("A or B", "not A") and reuse all of set theory.

**Detailed explanation.** Choosing $S$ is a modelling decision: it must list outcomes that are mutually exclusive (exactly one occurs) and exhaustive (at least one occurs). The same physical experiment can have different sample spaces; for two dice, $S=\{(i,j)\}$ with 36 ordered pairs makes all outcomes equally likely, whereas the 21 unordered pairs do not (Section 9).

**Types and classifications.**

| Experiment | Sample space $S$ | Type |
|---|---|---|
| Toss a coin | $\{H,T\}$ | finite |
| Roll one die | $\{1,2,3,4,5,6\}$ | finite |
| Roll two dice | $\{(i,j):1\le i,j\le6\}$, 36 ordered pairs | finite |
| Toss a coin until the first head | $\{1,2,3,\dots\}$ (number of tosses) | countably infinite |
| Lifetime of a component (hours) | $[0,\infty)$ | uncountable (continuous) |

- A **simple (elementary) event** contains one outcome; a **compound event** contains several.
- The **sure (certain) event** is $S$; the **impossible event** is the empty set $\varnothing$.

**Mathematical or technical formulation.** For a finite sample space with $|S|=n$ outcomes there are $2^n$ events (every subset). Legend: $n$ is the number of outcomes. Meaning: the number of distinct yes/no questions that can be asked about the outcome. Reasoning: each outcome is either in or out of a subset, two choices per outcome. Assumption: $S$ finite. Use: counting how many events a model contains.

**Short example.** For a coin, $S=\{H,T\}$ has $2^2=4$ events: $\varnothing,\{H\},\{T\},S$. For two dice, $A=\{\text{sum}=8\}=\{(2,6),(3,5),(4,4),(5,3),(6,2)\}$ has 5 of the 36 outcomes.

**Visual representation.**

```mermaid
flowchart LR
    E["Random experiment"] --> S["Sample space S<br/>all outcomes"]
    S --> A["Event A<br/>subset of S"]
    A --> P["Probability P(A)<br/>number in [0, 1]"]
```

*Figure 2. The basic vocabulary: an experiment produces an outcome from $S$; events are subsets of $S$; the probability function assigns each event a number.*

**Practical relevance.** Every data model starts here: the sample space of a classifier is the set of labels, of a sensor the range of readings, of a user session the sequences of clicks.

### 2.2 Event Operations and Set Algebra

**Definition.** Because events are sets, set operations describe combinations of events. Two events are **mutually exclusive (disjoint)** if $A\cap B=\varnothing$. Events $B_1,\dots,B_n$ form a **partition** of $S$ if they are mutually exclusive and **exhaustive** ($B_1\cup\dots\cup B_n=S$), so that exactly one of them always occurs.

**Intuition.** "Or" is union, "and" is intersection, "not" is complement. A partition is a way of cutting the sample space into non-overlapping pieces that together cover everything, like slicing a cake.

**Purpose and significance.** Combined events are what real questions are about ("at least one machine fails"). A partition is the structure needed for the law of total probability and Bayes' rule (Sections 2.6 and 2.7).

**Detailed explanation.**

| Operation | Notation | Meaning | Occurs when | Indicator form |
|---|---|---|---|---|
| Union | $A\cup B$ | $A$ or $B$ (or both) | at least one occurs | $1_A+1_B-1_A1_B$ |
| Intersection | $A\cap B$ (also $AB$) | $A$ and $B$ | both occur | $1_A1_B$ |
| Complement | $A^c$ (or $\bar A$) | not $A$ | $A$ does not occur | $1-1_A$ |
| Difference | $A\setminus B=A\cap B^c$ | $A$ but not $B$ | $A$ occurs, $B$ does not | $1_A(1-1_B)$ |
| Subset | $A\subseteq B$ | $A$ implies $B$ | whenever $A$ occurs, $B$ occurs | $1_A\le1_B$ |

The **indicator** $1_A(\omega)$ equals 1 if $\omega\in A$ and 0 otherwise; the last column shows that set algebra is ordinary arithmetic on indicators, which explains the inclusion-exclusion formula of Section 4.3.

**Types and classifications.** Relations between two events: *disjoint* ($A\cap B=\varnothing$), *nested* ($A\subseteq B$), *overlapping* (otherwise). Collections of events: *pairwise disjoint*, *exhaustive*, or a *partition* (both).

**Mathematical or technical formulation (laws of set algebra).**

- Commutative: $A\cup B=B\cup A$, $A\cap B=B\cap A$.
- Associative and distributive: $A\cap(B\cup C)=(A\cap B)\cup(A\cap C)$.
- $A\cup A^c=S$, $A\cap A^c=\varnothing$.
- **De Morgan's laws:** $(A\cup B)^c=A^c\cap B^c$ and $(A\cap B)^c=A^c\cup B^c$.

*Proof of the first law (element chasing).* $\omega\in(A\cup B)^c\iff\omega\notin A\cup B\iff(\omega\notin A\text{ and }\omega\notin B)\iff\omega\in A^c\cap B^c$. Legend: $\omega$ is an outcome. Meaning: "not (A or B)" is "neither A nor B". The second law follows by applying the first to $A^c$ and $B^c$ and taking complements. Assumption: all sets are subsets of one fixed $S$.

**Short example.** One die: $A=\{2,4,6\}$ (even), $B=\{4,5,6\}$ ($>3$). Then $A\cup B=\{2,4,5,6\}$, $A\cap B=\{4,6\}$, $A^c=\{1,3,5\}$, $B\setminus A=\{5\}$, and $(A\cup B)^c=\{1,3\}=A^c\cap B^c$.

**Visual representation.** The table above is the visual: its last column links each operation to indicator arithmetic. The partition is drawn as a tree in Figure 5.

**Practical relevance.** "At least one of several faults occurs" is a union; "no fault" is the complement of that union, which De Morgan turns into the intersection of "no fault in each part", the route to reliability formulas (Section 8).

### 2.3 Probability Axioms and Ways of Assigning Probabilities

**Definition (Kolmogorov's axioms).** A **probability measure** $P$ assigns to every event $A$ a real number $P(A)$ such that:

1. **Non-negativity:** $P(A)\ge0$.
2. **Normalization:** $P(S)=1$.
3. **Countable additivity:** if $A_1,A_2,\dots$ are mutually exclusive, $P\big(\bigcup_iA_i\big)=\sum_iP(A_i)$.

**Intuition.** Probability behaves like mass or area: it is never negative, the whole space has total mass 1, and the mass of disjoint pieces adds up.

**Purpose and significance.** The axioms say nothing about *how* to obtain the numbers; they only require consistency. Every rule in this topic, and the whole course, is a theorem derived from these three statements.

**Detailed explanation.** The three common ways of obtaining $P(A)$ all satisfy the axioms:

- **Classical:** if $S$ is finite and all outcomes are equally likely, $P(A)=\dfrac{\lvert A\rvert}{\lvert S\rvert}$.
- **Relative frequency:** $P(A)=\lim_{n\to\infty}n_A/n$, the long-run fraction of repetitions in which $A$ occurs (justified by the law of large numbers, Topic 6).
- **Subjective (Bayesian):** a degree of belief, used when the experiment cannot be repeated (the chance that a product launch succeeds).

**Types and classifications.** The three interpretations differ in meaning, not in rules: the classical one needs symmetry, the frequency one needs repeatability, and the subjective one needs only coherence (Section 7).

**Mathematical or technical formulation.**

$$P(A^c)=1-P(A),\qquad A\subseteq B\Rightarrow P(A)\le P(B),\qquad P(A\cup B)=P(A)+P(B)-P(A\cap B).$$

Legend: $A,B$ events, $A^c$ the complement. Meaning: the complement rule counts "everything else", monotonicity says a bigger event cannot be less likely, and the addition rule subtracts the overlap that $P(A)+P(B)$ counts twice. Derivations are in Section 4.1. Assumptions: only the three axioms. Use: the complement rule for "at least one" questions, the addition rule for "or" questions.

**Short example.** A die: $P(\text{even})=3/6$; $P(\text{not even})=1-\frac12=\frac12$; with $B=\{>3\}$, $P(A\cup B)=\frac12+\frac12-\frac13=\frac23$, matching $\{2,4,5,6\}$.

**Visual representation.**

```mermaid
flowchart TD
    AX["Axioms<br/>P(A) >= 0, P(S) = 1, additivity"]
    AX --> E["P(empty) = 0"]
    AX --> CO["Complement<br/>P(A^c) = 1 - P(A)"]
    AX --> MO["Monotonicity<br/>A in B gives P(A) <= P(B)"]
    CO --> BD["Bounds<br/>0 <= P(A) <= 1"]
    AX --> AD["Addition rule<br/>P(A or B)"]
    AD --> IE["Inclusion-exclusion"]
    AD --> BO["Boole bound<br/>P(union) <= sum"]
```

*Figure 3. Everything follows from three axioms. Read an arrow as "is proved using"; the proofs are in Section 4.1.*

**Practical relevance.** Any probability model, however complicated, can be checked against the axioms: probabilities of exhaustive disjoint outcomes must sum to 1, and no event may exceed 1.

### 2.4 Conditional Probability

**Definition.** For events $A,B$ with $P(B)>0$, the **conditional probability of $A$ given $B$** is

$$P(A\mid B)=\frac{P(A\cap B)}{P(B)} .$$

**Intuition.** Knowing that $B$ occurred shrinks the sample space from $S$ to $B$. Among the outcomes in $B$, we ask what fraction also lie in $A$.

**Purpose and significance.** Probabilities depend on information. Conditioning is the formal way to update a probability when new information arrives, and it is the basis of the multiplication rule, total probability, Bayes' rule and independence.

**Detailed explanation.** In the classical setting $P(A\mid B)=\lvert A\cap B\rvert/\lvert B\rvert$. The condition $P(B)>0$ is needed because we cannot divide by zero (cannot condition on an impossible event). For fixed $B$, $P(\cdot\mid B)$ is itself a probability measure (proved in Section 4.2), so every rule of Section 2.3 holds with the conditioning kept throughout, for example $P(A^c\mid B)=1-P(A\mid B)$. In general **$P(A\mid B)\ne P(B\mid A)$**.

**Types and classifications.** Joint probability $P(A\cap B)$, marginal probability $P(A)$ and conditional probability $P(A\mid B)$ are linked by the definition; a conditional can be larger than, equal to or smaller than the marginal (Section 7).

**Mathematical or technical formulation.** Legend: $P(A\cap B)$ the probability that both occur, $P(B)$ the probability of the condition. Meaning: the share of $B$'s probability that falls inside $A$. Reasoning: renormalize so that $B$ has probability 1 while keeping the relative sizes of its parts. Assumption: $P(B)>0$. Use: whenever extra information is given ("given that", "if it is known that").

**Short example (two dice).** Let $A$ be "sum $=8$" (5 outcomes) and $B$ "at least one die shows 6" (11 outcomes). Then $A\cap B=\{(2,6),(6,2)\}$, so

$$P(A\mid B)=\frac{2/36}{11/36}=\frac2{11}\approx0.182,\qquad\text{compared with}\quad P(A)=\frac5{36}\approx0.139 .$$

Learning that a six appeared raised the probability of a total of 8. The reverse conditional is different: $P(B\mid A)=2/5=0.4$ (program of Section 5.1).

**Visual representation.**

```mermaid
flowchart LR
    S["Sample space S<br/>P(S) = 1"] -- "learn B occurred" --> B["Reduced space B<br/>P(B) renormalized to 1"]
    B --> AB["Part of B inside A<br/>P(A | B) = P(A and B) / P(B)"]
```

*Figure 4. Conditioning as shrinking the sample space. The new probability of $A$ is the fraction of the shrunken space that lies in $A$.*

**Practical relevance.** Medical test results, a classifier's prediction given the features, the next word given the previous words: all are conditional probabilities.

### 2.5 Multiplication Rule and Chain Rule

**Definition.** Rearranging the definition of conditional probability gives the **multiplication rule** $P(A\cap B)=P(B)\,P(A\mid B)=P(A)\,P(B\mid A)$. Its extension to $n$ events is the **chain rule**:

$$P(A_1\cap A_2\cap\dots\cap A_n)=P(A_1)\,P(A_2\mid A_1)\,P(A_3\mid A_1\cap A_2)\cdots P(A_n\mid A_1\cap\dots\cap A_{n-1}).$$

**Intuition.** The probability that a sequence of things all happen is "the probability of the first, times the probability of the second given the first, times the probability of the third given the first two, and so on".

**Purpose and significance.** It converts a joint probability, which is hard to specify directly, into a product of conditionals, which are easy to reason about step by step. The chain rule is the foundation of sequence models in machine learning, where the probability of a sequence is factorized as $\prod_tp(x_t\mid x_{<t})$.

**Detailed explanation.** The proof is by telescoping (Section 4.4). The only requirement is that the conditioning events have positive probability, $P(A_1\cap\dots\cap A_{n-1})>0$. If events are independent, each conditional equals its marginal and the chain collapses to a plain product (Section 2.8).

**Types and classifications.** Sampling *without replacement* gives conditionals that change at every step (dependent trials); sampling *with replacement* gives conditionals equal to the marginals (independent trials).

**Mathematical or technical formulation.** Legend: $A_k$ is the $k$-th event, the conditional factors are probabilities given all earlier events. Meaning: the joint probability of a sequence. Assumption: positive probability of the conditioning events. Use: dependent multi-step experiments (cards, urns, sequences).

**Short example (cards, without replacement).**

| Event | Factor | Value |
|---|---|---|
| first card is an ace | $P(\text{ace}_1)$ | $4/52$ |
| second is an ace given the first was | $P(\text{ace}_2\mid\text{ace}_1)$ | $3/51$ |
| **both aces** | product | $\frac4{52}\cdot\frac3{51}=\frac1{221}=0.00452$ |
| five cards, none an ace | $\frac{48}{52}\cdot\frac{47}{51}\cdot\frac{46}{50}\cdot\frac{45}{49}\cdot\frac{44}{48}$ | $0.659$ |
| **at least one ace** (complement rule) | $1-0.659$ | $0.341$ |

**Visual representation.** The table is the visual: each row multiplies one more conditional factor. The same idea drawn as branches appears in Figure 5.

**Practical relevance.** Language models, Markov chains, and any pipeline in which each stage's outcome depends on the previous ones use this factorization.

### 2.6 Law of Total Probability

**Definition.** Let $B_1,\dots,B_n$ be a partition of $S$ with $P(B_i)>0$. For any event $A$,

$$P(A)=\sum_{i=1}^{n}P(A\cap B_i)=\sum_{i=1}^{n}P(A\mid B_i)\,P(B_i).$$

**Intuition.** "Split the world into disjoint cases, compute $A$ within each case, and take a weighted average with the probabilities of the cases as weights."

**Purpose and significance.** It lets us compute the probability of an event that can happen "via several routes" from simpler conditional pieces. It is the tool for the **evidence** (denominator) in Bayes' rule.

**Detailed explanation.** The sets $A\cap B_i$ are mutually exclusive and their union is $A$ (the $B_i$ cover $S$), so additivity gives the first sum; the multiplication rule turns each term into $P(A\mid B_i)P(B_i)$ (Section 4.5). The partition must be a true partition: if the $B_i$ overlap, probability is double counted, and if they leave gaps, probability is missed.

**Types and classifications.** The simplest partition is $\{B,B^c\}$, giving $P(A)=P(A\mid B)P(B)+P(A\mid B^c)P(B^c)$.

**Mathematical or technical formulation.** Legend: $B_i$ the cases (causes, hypotheses), $P(B_i)$ their prior probabilities, $P(A\mid B_i)$ the conditional probability of $A$ in case $i$. Meaning: a weighted average of conditionals. Assumption: partition with positive probabilities. Use: computing a marginal from conditionals.

**Short example (factory).** Machines $M_1,M_2,M_3$ make $50\%,30\%,20\%$ of the items with defect rates $2\%,3\%,5\%$: $P(D)=0.02(0.5)+0.03(0.3)+0.05(0.2)=0.010+0.009+0.010=0.029$.

**Visual representation.**

```mermaid
flowchart LR
    R["Start"] -- "0.5" --> M1["Machine 1"]
    R -- "0.3" --> M2["Machine 2"]
    R -- "0.2" --> M3["Machine 3"]
    M1 -- "0.02" --> D1["defective:<br/>0.5 x 0.02 = 0.010"]
    M2 -- "0.03" --> D2["defective:<br/>0.3 x 0.03 = 0.009"]
    M3 -- "0.05" --> D3["defective:<br/>0.2 x 0.05 = 0.010"]
```

*Figure 5. Probability tree for the law of total probability. Multiply along a branch (multiplication rule) and add the branches that end in the event of interest: $P(D)=0.010+0.009+0.010=0.029$. The first level of the tree is the partition.*

**Practical relevance.** Overall failure rates from several suppliers, overall error of a classifier from per-class errors, total demand from customer segments.

### 2.7 Bayes' Rule

**Definition.** For a partition $B_1,\dots,B_n$ (hypotheses) and an observed event $A$ (data) with $P(A)>0$,

$$\boxed{P(B_j\mid A)=\frac{P(A\mid B_j)\,P(B_j)}{\sum_{i=1}^nP(A\mid B_i)\,P(B_i)}}$$

**Intuition.** Bayes' rule reverses a conditional: from "how likely is the data if the hypothesis is true" to "how likely is the hypothesis now that we have seen the data".

**Purpose and significance.** It is the rule for learning from evidence. Most real information comes in the forward direction (a disease produces a positive test with some probability) while the question is in the reverse direction (given a positive test, how likely is the disease?).

**Detailed explanation.**

| Term | Name | Meaning |
|---|---|---|
| $P(B_j)$ | **prior** | belief in hypothesis $B_j$ before seeing the data |
| $P(A\mid B_j)$ | **likelihood** | how probable the observed data are if $B_j$ is true |
| $P(A)=\sum_iP(A\mid B_i)P(B_i)$ | **evidence** (marginal likelihood) | overall probability of the data; normalizes the posterior |
| $P(B_j\mid A)$ | **posterior** | belief in $B_j$ after seeing the data |

In words: **posterior $\propto$ likelihood $\times$ prior**. The evidence is the same for every hypothesis and only makes the posteriors sum to 1. With two hypotheses the **odds form** is: posterior odds $=$ prior odds $\times$ **likelihood ratio** (Section 4.6).

**Types and classifications.** *Single update* (one piece of data), *sequential update* (the posterior becomes the next prior, valid when the data are conditionally independent given the hypothesis), and the *odds form* for binary hypotheses.

**Mathematical or technical formulation.** Legend as in the table. Assumptions: a true partition, positive evidence, and (for sequential use) conditional independence of the observations given the hypothesis. Use: diagnosis, classification, fault localization. **Base-rate caution:** a highly accurate test applied to a rare condition produces mostly false positives, because the prior $P(H)$ is tiny; ignoring the prior is the *base-rate fallacy*.

**Short example (natural frequencies).** Take $10{,}000$ people, prevalence $1\%$, sensitivity $95\%$, specificity $90\%$. $100$ are sick, of whom $95$ test positive; $9900$ are healthy, of whom $10\%$, that is $990$, test positive. Of the $95+990=1085$ positives only $95$ are truly sick: $95/1085=8.76\%$.

**Visual representation.**

```mermaid
flowchart LR
    PR["Prior<br/>P(hypothesis)"] --> X(("multiply"))
    LK["Likelihood<br/>P(data | hypothesis)"] --> X
    X --> N["Normalize by evidence<br/>P(data)"]
    N --> PO["Posterior<br/>P(hypothesis | data)"]
    PO -. "becomes the next prior" .-> PR
```

*Figure 6. Bayesian updating. The posterior after one observation serves as the prior for the next, which allows evidence to be accumulated sequentially.*

**Practical relevance.** Medical screening, spam filtering, fault diagnosis, forensic evidence, and the Bayesian estimation of Topics 7 and 9.

### 2.8 Independence of Events

**Definition.** Events $A$ and $B$ are **independent** if $P(A\cap B)=P(A)\,P(B)$. Events $A_1,\dots,A_n$ are **mutually independent** if the product rule holds for every sub-collection of two or more of them, and **pairwise independent** if it holds for every pair.

**Intuition.** Independence means that learning one event tells you nothing about the other: if $P(B)>0$, $P(A\cap B)=P(A)P(B)$ is equivalent to $P(A\mid B)=P(A)$.

**Purpose and significance.** It is the assumption that makes products of probabilities legitimate, behind repeated trials, series and parallel systems and naive Bayes. It is a statement about *probabilities* (a property of the model), not about events being physically unrelated or disjoint.

**Detailed explanation.** Properties:

- If $A,B$ are independent, so are $(A,B^c)$, $(A^c,B)$ and $(A^c,B^c)$ (proof in Section 4.7).
- **Mutually exclusive $\ne$ independent.** If $A\cap B=\varnothing$ and both have positive probability, then $P(A\cap B)=0\ne P(A)P(B)$: the events are dependent, since knowing $A$ occurred tells us $B$ did not.
- Mutual independence implies pairwise independence, but **not conversely**.

**Types and classifications.**

- **Pairwise independence:** $P(A_i\cap A_j)=P(A_i)P(A_j)$ for every pair.
- **Mutual independence:** the product rule for every sub-collection; $2^n-n-1$ conditions for $n$ events, 4 for $n=3$:
$$P(A\cap B)=P(A)P(B),\ \ P(A\cap C)=P(A)P(C),\ \ P(B\cap C)=P(B)P(C),\ \ P(A\cap B\cap C)=P(A)P(B)P(C).$$
- **Conditional independence** *(supplementary)*: $A$ and $B$ are independent given $C$ if $P(A\cap B\mid C)=P(A\mid C)P(B\mid C)$. This is the assumption behind naive Bayes (features independent given the class); it neither implies nor is implied by ordinary independence.

**Mathematical or technical formulation.** Legend: $p_i$ the probability that component $i$ works. For components that fail independently, a **series** system works only if all work, $R=\prod_ip_i$; a **parallel** system works unless all fail, $R=1-\prod_i(1-p_i)$. Assumption: independence of the components. Use: reliability and repeated-trial problems.

**Short example (pairwise but not mutual).** Toss two fair coins. $A=$ "first is H", $B=$ "second is H", $C=$ "both tosses equal". Then $P(A)=P(B)=P(C)=\frac12$, and $P(A\cap B)=P(A\cap C)=P(B\cap C)=\frac14=\frac12\cdot\frac12$, so the events are pairwise independent. But $A\cap B\cap C=\{HH\}$ has probability $\frac14\ne\frac18=P(A)P(B)P(C)$: they are not mutually independent (knowing $A$ and $B$ determines $C$).

**Visual representation.**

```mermaid
flowchart TD
    MU["Mutual independence<br/>all 2^n - n - 1 product rules"]
    MU --> PW["Pairwise independence<br/>all pairs factorize"]
    PW -. "does NOT imply" .-> MU
    EX["Mutually exclusive<br/>A and B disjoint"] -. "positive probabilities<br/>give dependence" .-> DEP["Dependent events"]
    CI["Conditional independence<br/>given C"] -. "unrelated to" .-> MU
```

*Figure 7. Relations among the notions. Solid arrow: implication. Dotted arrows: common false beliefs or non-implications, the sources of the traps in Section 9.*

**Practical relevance.** Repeated tests, components of a system, features in a naive Bayes classifier, and the iid assumption behind almost every statistical method.

## 3. Detailed Theory and Working Mechanisms

### 3.1 A procedure for solving probability problems

Most problems of this topic are solved by the same sequence of questions; Figure 8 shows which rule to reach for.

```mermaid
flowchart TD
    Q["Read the problem"] --> S1["Define S and the events<br/>check ordered outcomes"]
    S1 --> T{"What is asked?"}
    T -- "or / at least one" --> U["Addition rule or complement"]
    T -- "and, in sequence" --> M{"Independent?"}
    M -- "yes" --> PR["Multiply marginals"]
    M -- "no" --> CH["Chain rule with conditionals"]
    T -- "via several causes" --> TP["Total probability<br/>check partition"]
    T -- "given that ... which cause" --> BY["Bayes rule<br/>prior x likelihood / evidence"]
```

*Figure 8. Decision flowchart. The first branch ("or") uses the addition rule or the complement; products need a dependence check; a probability over several causes needs a partition; a reversed conditional needs Bayes' rule.*

### 3.2 Working mechanisms and assumptions

1. **Axioms to rules.** Every rule is a theorem; checking a model means checking the axioms (all probabilities in $[0,1]$, exhaustive disjoint outcomes sum to 1).
2. **Conditioning is renormalization.** $P(A\mid B)$ keeps the relative sizes inside $B$ and rescales so that $P(B)$ becomes 1. Consequently a conditional probability can be larger than, equal to or smaller than the unconditional one.
3. **Total probability then Bayes.** The denominator of Bayes' rule is always a total-probability sum, so the same tree computes both: multiply along branches, add the branches that end in the observed data, divide each branch by that sum.
4. **Sequential updating.** If observations $D_1,D_2$ are conditionally independent given each hypothesis, updating on $D_1$ then on $D_2$ is the same as updating once with likelihood $P(D_1\mid H)P(D_2\mid H)$ (Section 4.6). Order does not matter.
5. **Independence is a model assumption.** It is checked by comparing $P(A\cap B)$ with $P(A)P(B)$, never by intuition; it can be false in a model even when the events look physically unrelated, and true even when they look related.

### 3.3 Special cases and boundary conditions

- **Impossible conditioning.** $P(A\mid B)$ is undefined when $P(B)=0$. For continuous variables, conditioning on an exact value needs densities (Topic 5).
- **Zero priors stay zero.** If $P(B_j)=0$ then $P(B_j\mid A)=0$ whatever the data: a hypothesis given zero prior can never be revived, so priors should rarely be exactly 0.
- **Certain evidence.** If $P(A\mid B_j)$ is the same for all $j$, the posterior equals the prior: uninformative data.
- **Nested events.** If $A\subseteq B$, then $P(A\mid B)=P(A)/P(B)\ge P(A)$ and $P(B\mid A)=1$.
- **Unlimited unions.** Countable additivity is required for infinite sample spaces (waiting-time problems); finite additivity suffices for finite $S$.

### 3.4 Advantages and limitations

The axiomatic framework is consistent and general. Its limitations: it does not say how to choose probabilities; the classical definition requires equally likely outcomes (a modelling assumption that fails for loaded dice or unordered pairs); the frequency definition needs repeatability; the Bayesian definition requires a prior that may be disputed. Independence, when assumed without checking, is the most common hidden error.

## 4. Mathematical Foundations and Derivations

### 4.1 Consequences of the axioms

**Assumptions.** Only the three axioms.

*Proposition 1 (impossible event): $P(\varnothing)=0$.* **Proof.** The events $S,\varnothing,\varnothing,\dots$ are mutually exclusive with union $S$. By axiom 3, $1=P(S)=P(S)+P(\varnothing)+P(\varnothing)+\cdots=1+\sum_{k\ge1}P(\varnothing)$. Hence $\sum_{k\ge1}P(\varnothing)=0$, and since each term is non-negative, $P(\varnothing)=0$. $\blacksquare$

*Proposition 2 (finite additivity).* Apply axiom 3 to $A_1,\dots,A_n,\varnothing,\varnothing,\dots$ and use Proposition 1: for disjoint $A_1,\dots,A_n$, $P(\bigcup_{i=1}^nA_i)=\sum_{i=1}^nP(A_i)$.

*Proposition 3 (complement rule): $P(A^c)=1-P(A)$.* **Proof.** $A$ and $A^c$ are disjoint with union $S$, so $P(A)+P(A^c)=P(S)=1$. $\blacksquare$

*Proposition 4 (bounds): $0\le P(A)\le1$.* **Proof.** $P(A)\ge0$ is axiom 1; $P(A)=1-P(A^c)\le1$ since $P(A^c)\ge0$. $\blacksquare$

*Proposition 5 (monotonicity): $A\subseteq B\Rightarrow P(A)\le P(B)$.* **Proof.** $B=A\cup(B\setminus A)$ is a disjoint union, so $P(B)=P(A)+P(B\setminus A)\ge P(A)$. $\blacksquare$

*Proposition 6 (difference): $P(B\setminus A)=P(B)-P(A\cap B)$.* **Proof.** $B=(B\cap A)\cup(B\cap A^c)$ is a disjoint union, so $P(B)=P(A\cap B)+P(B\setminus A)$. $\blacksquare$

*Proposition 7 (addition rule): $P(A\cup B)=P(A)+P(B)-P(A\cap B)$.* **Proof.** Write $A\cup B=A\cup(B\setminus A)$ as a disjoint union; then $P(A\cup B)=P(A)+P(B\setminus A)=P(A)+P(B)-P(A\cap B)$ by Proposition 6. $\blacksquare$ Interpretation: $P(A)+P(B)$ counts the overlap twice, so subtract it once. For mutually exclusive events $P(A\cap B)=0$ and the rule reduces to $P(A)+P(B)$. *Worked check:* for the two dice of Section 2.4, $P(A\cup B)=\frac5{36}+\frac{11}{36}-\frac2{36}=\frac{14}{36}=\frac7{18}$.

### 4.2 Conditional probability is a probability measure

**Claim.** If $P(B)>0$, then $Q(A)=P(A\mid B)$ satisfies the three axioms.

**Proof.** (1) $Q(A)=P(A\cap B)/P(B)\ge0$. (2) $Q(S)=P(S\cap B)/P(B)=P(B)/P(B)=1$. (3) If $A_1,A_2,\dots$ are disjoint, so are $A_i\cap B$, hence $Q(\bigcup A_i)=P(\bigcup(A_i\cap B))/P(B)=\sum_iP(A_i\cap B)/P(B)=\sum_iQ(A_i)$. $\blacksquare$ Consequence: every theorem of Section 4.1 holds with "$\mid B$" added, for example $P(A^c\mid B)=1-P(A\mid B)$. Note that $P(A\mid B^c)$ is *not* $1-P(A\mid B)$: the condition must stay the same.

### 4.3 Inclusion-exclusion and the union bound

**Statement.** For three events,

$$P(A\cup B\cup C)=P(A)+P(B)+P(C)-P(A\cap B)-P(A\cap C)-P(B\cap C)+P(A\cap B\cap C).$$

**Derivation.** Apply the addition rule to $A\cup B$ and $C$: $P\big((A\cup B)\cup C\big)=P(A\cup B)+P(C)-P\big((A\cup B)\cap C\big)$. Expand $P(A\cup B)=P(A)+P(B)-P(A\cap B)$. By the distributive law $(A\cup B)\cap C=(A\cap C)\cup(B\cap C)$, so the addition rule gives $P\big((A\cup B)\cap C\big)=P(A\cap C)+P(B\cap C)-P(A\cap B\cap C)$, because $(A\cap C)\cap(B\cap C)=A\cap B\cap C$. Substituting gives the formula. $\blacksquare$ (Indicator view: multiplying out $1-(1-1_A)(1-1_B)(1-1_C)$ and taking expectations gives the same signs.)

**Union bound (Boole's inequality).** For any events $A_1,A_2,\dots$, $P\big(\bigcup_iA_i\big)\le\sum_iP(A_i)$.

**Proof.** Define $D_1=A_1$ and $D_i=A_i\setminus(A_1\cup\dots\cup A_{i-1})$. The $D_i$ are disjoint, have the same union as the $A_i$, and $D_i\subseteq A_i$. So $P(\bigcup A_i)=\sum P(D_i)\le\sum P(A_i)$ by axiom 3 and monotonicity. $\blacksquare$ The bound is valid for *any* events, which makes it useful when overlaps are unknown (Section 6, birthday problem).

**Worked example.** Die: $A=\{2,4,6\}$, $B=\{4,5,6\}$, $C=\{2,3,5\}$. $P(A\cup B\cup C)=\frac{3+3+3-2-1-1+0}{6}=\frac56$, matching the direct count $\{2,3,4,5,6\}$.

### 4.4 The chain rule

**Statement.** $P(A_1\cap\dots\cap A_n)=P(A_1)P(A_2\mid A_1)\cdots P(A_n\mid A_1\cap\dots\cap A_{n-1})$.

**Proof (telescoping).** Write each factor with its definition: $P(A_1)\cdot\dfrac{P(A_1\cap A_2)}{P(A_1)}\cdot\dfrac{P(A_1\cap A_2\cap A_3)}{P(A_1\cap A_2)}\cdots\dfrac{P(A_1\cap\dots\cap A_n)}{P(A_1\cap\dots\cap A_{n-1})}$. Every denominator cancels the previous numerator, leaving $P(A_1\cap\dots\cap A_n)$. All denominators are positive because $P(A_1\cap\dots\cap A_{n-1})>0$ and the intersections shrink. $\blacksquare$

### 4.5 Law of total probability

**Derivation.** Let $B_1,\dots,B_n$ partition $S$. Then $A=A\cap S=A\cap(B_1\cup\dots\cup B_n)=(A\cap B_1)\cup\dots\cup(A\cap B_n)$ (distributive law), and the sets $A\cap B_i$ are mutually exclusive because the $B_i$ are. By finite additivity, $P(A)=\sum_iP(A\cap B_i)$, and the multiplication rule gives $P(A\cap B_i)=P(A\mid B_i)P(B_i)$. $\blacksquare$

### 4.6 Bayes' rule, odds form and sequential updating

**Derivation.** The multiplication rule in two orders gives $P(A\cap B_j)=P(A\mid B_j)P(B_j)=P(B_j\mid A)P(A)$. Solving for $P(B_j\mid A)$ and expanding $P(A)$ by total probability (Section 4.5) gives the boxed formula of Section 2.7.

**Odds form.** For $H$ and $H^c$, divide the posterior of $H$ by that of $H^c$; the common evidence $P(D)$ cancels:

$$\frac{P(H\mid D)}{P(H^c\mid D)}=\frac{P(D\mid H)P(H)}{P(D\mid H^c)P(H^c)}=\underbrace{\frac{P(H)}{P(H^c)}}_{\text{prior odds}}\times\underbrace{\frac{P(D\mid H)}{P(D\mid H^c)}}_{\text{likelihood ratio}}.$$

Odds $o$ convert back to probability by $p=o/(1+o)$.

**Sequential updating.** Suppose $D_1,D_2$ are conditionally independent given $H$ and given $H^c$. Then $P(D_1\cap D_2\mid H)=P(D_1\mid H)P(D_2\mid H)$, so the likelihood ratio of the pair is the product of the individual ratios, and posterior odds $=$ prior odds $\times\,LR_1\times LR_2$. Equivalently, take the posterior after $D_1$ as the prior for $D_2$. Without conditional independence the second ratio must be $P(D_2\mid D_1,H)/P(D_2\mid D_1,H^c)$.

**Worked example.** Prevalence $1\%$, sensitivity $0.95$, specificity $0.90$: the likelihood ratio of a positive result is $0.95/0.10=9.5$. One positive: odds $\frac{0.01}{0.99}\times9.5=0.0960$, $p=0.0876$. Two positives: $0.0960\times9.5=0.9116$, $p=0.477$.

### 4.7 Independence: properties and counting

**Complements.** *Claim:* if $A,B$ are independent, so are $A$ and $B^c$. **Proof.** $P(A\cap B^c)=P(A)-P(A\cap B)=P(A)-P(A)P(B)=P(A)\big(1-P(B)\big)=P(A)P(B^c)$. Applying the claim twice gives $(A^c,B)$ and $(A^c,B^c)$. $\blacksquare$

**Disjoint events are dependent.** If $A\cap B=\varnothing$ with $P(A),P(B)>0$, then $P(A\cap B)=0<P(A)P(B)$. $\blacksquare$

**Number of conditions.** Mutual independence of $n$ events requires the product rule for every sub-collection of size $2,\dots,n$. The number of sub-collections is the number of subsets with at least two elements: $2^n-\binom n0-\binom n1=2^n-n-1$, which is $4,11,26$ for $n=3,4,5$ (checked by the program of Section 5.1).

**Reliability formulas.** For independent components with working probabilities $p_i$: series works iff all work, $P=\prod_ip_i$. Parallel fails iff all fail; by the complement rule and De Morgan, $P(\text{works})=1-P(\text{all fail})=1-\prod_i(1-p_i)$.

## 5. Executable Models (Python)

Four programs check the rules of this topic by exact enumeration (`Fraction` arithmetic gives exact answers) and by simulation. Each is preceded by its pseudocode and followed by its captured output.

### 5.1 Finite sample spaces, events and independence

**Pseudocode.**

```text
S <- all equally likely outcomes
P(E) <- |E| / |S|
P(A | B) <- P(A and B) / P(B)          (require P(B) > 0)
independent(E1..Ek) <- for every sub-collection of size 2..k:
                          P(intersection) == product of P(Ei)
pairwise <- the size-2 checks only; mutual <- all sizes
```

```python
from fractions import Fraction as Fr
from itertools import product, combinations

class Space:
    """Finite sample space with equally likely outcomes."""
    def __init__(self, outcomes):
        self.S = frozenset(outcomes)

    def P(self, E):
        return Fr(len(E), len(self.S))

    def cond(self, A, B):
        """P(A | B) = P(A and B) / P(B), needs P(B) > 0."""
        assert self.P(B) > 0, "cannot condition on a null event"
        return self.P(A & B) / self.P(B)

    def independence(self, *E):
        """Return (pairwise independent?, mutually independent?)."""
        pair, mutual = True, True
        for r in range(2, len(E) + 1):
            for sub in combinations(E, r):
                inter, prod = self.S, Fr(1)
                for e in sub:
                    inter, prod = inter & e, prod * self.P(e)
                ok = self.P(inter) == prod
                mutual &= ok
                if r == 2:
                    pair &= ok
        return pair, mutual

# --- two fair dice ---
D2 = Space(product(range(1, 7), repeat=2))
A = frozenset(s for s in D2.S if sum(s) == 8)
B = frozenset(s for s in D2.S if 6 in s)
print("P(A), P(B), P(AB):", D2.P(A), D2.P(B), D2.P(A & B))
print("P(A|B) =", D2.cond(A, B), " P(B|A) =", D2.cond(B, A))
print("P(A or B) =", D2.P(A | B), "=",
      D2.P(A) + D2.P(B) - D2.P(A & B))

# De Morgan's laws hold set by set
C = D2.S
print("De Morgan 1:", C - (A | B) == (C - A) & (C - B))
print("De Morgan 2:", C - (A & B) == (C - A) | (C - B))

# --- one die: inclusion-exclusion ---
D1 = Space(range(1, 7))
ev, big, prime = {2, 4, 6}, {4, 5, 6}, {2, 3, 5}
ie = (D1.P(ev) + D1.P(big) + D1.P(prime)
      - D1.P(ev & big) - D1.P(ev & prime) - D1.P(big & prime)
      + D1.P(ev & big & prime))
print("incl-excl:", ie, " direct:", D1.P(ev | big | prime))
print("even, >3 independent?", D1.independence(ev, big)[1])

# --- pairwise versus mutual independence ---
F = Space(product("HT", repeat=2))
a = frozenset(s for s in F.S if s[0] == "H")
b = frozenset(s for s in F.S if s[1] == "H")
c = frozenset(s for s in F.S if s[0] == s[1])
print("coins  (pairwise, mutual):", F.independence(a, b, c))
print("P(abc) =", F.P(a & b & c), " P(a)P(b)P(c) =",
      F.P(a) * F.P(b) * F.P(c))

x = frozenset(s for s in D2.S if s[0] % 2 == 1)    # first odd
y = frozenset(s for s in D2.S if s[1] % 2 == 1)    # second odd
z = frozenset(s for s in D2.S if sum(s) % 2 == 1)  # sum odd
print("dice   (pairwise, mutual):", D2.independence(x, y, z))
print("conditions needed, n = 3, 4, 5:",
      [2 ** n - n - 1 for n in (3, 4, 5)])

# --- counting pitfall: ordered versus unordered outcomes ---
ordered = Fr(sum(1 for s in D2.S if sum(s) == 7), 36)
pairs = {tuple(sorted(s)) for s in D2.S}
wrong = Fr(sum(1 for p in pairs if sum(p) == 7), len(pairs))
print("P(sum 7): ordered", ordered, " unordered (wrong)", wrong)
```

*Output:*

```text
P(A), P(B), P(AB): 5/36 11/36 1/18
P(A|B) = 2/11  P(B|A) = 2/5
P(A or B) = 7/18 = 7/18
De Morgan 1: True
De Morgan 2: True
incl-excl: 5/6  direct: 5/6
even, >3 independent? False
coins  (pairwise, mutual): (True, False)
P(abc) = 1/4  P(a)P(b)P(c) = 1/8
dice   (pairwise, mutual): (True, False)
conditions needed, n = 3, 4, 5: [4, 11, 26]
P(sum 7): ordered 1/6  unordered (wrong) 1/7
```

**Reading the output.** The conditional probabilities $2/11$ and $2/5$ differ, so $P(A\mid B)\ne P(B\mid A)$. Both De Morgan laws hold set by set. Inclusion-exclusion agrees with the direct count ($5/6$). Both triples (coins, dice) are pairwise independent but not mutually independent: the triple product $1/8$ differs from $P(A\cap B\cap C)=1/4$ in the coin case. The last line shows the counting pitfall of Section 9: treating the 21 unordered pairs as equally likely gives $1/7$ instead of $1/6$.

**Complexity.** Checking mutual independence of $k$ events is $O(2^k\cdot|S|)$ because there are $2^k-k-1$ sub-collections. **Edge cases:** conditioning on an event of probability $0$ is rejected by the assertion; the code requires equally likely outcomes, so it is wrong for loaded dice.

### 5.2 Bayes' rule, sequential updating and the base-rate effect

**Pseudocode.**

```text
joint_i <- prior_i * likelihood_i
evidence <- sum of joint_i            (law of total probability)
posterior_i <- joint_i / evidence
sequential: posterior becomes the next prior
odds form: posterior odds <- prior odds * LR^k   (k i.i.d. tests)
```

```python
import numpy as np

def posterior(priors, likelihoods):
    """Bayes' rule on a partition: (evidence, posteriors)."""
    joint = [p * l for p, l in zip(priors, likelihoods)]
    evidence = sum(joint)            # law of total probability
    return evidence, [j / evidence for j in joint]

def ppv(prev, sens, spec):
    """P(disease | positive test)."""
    return sens * prev / (sens * prev + (1 - spec) * (1 - prev))

# 1. Factory: P(M_i) and P(defective | M_i)
ev, post = posterior([.5, .3, .2], [.02, .03, .05])
print("factory:", round(ev, 4), [round(x, 4) for x in post])

# 2. Medical test: prevalence 1%, sensitivity 95%, specificity 90%
prev, sens, spec = .01, .95, .90
ev, post = posterior([prev, 1 - prev], [sens, 1 - spec])
print("test:", round(ev, 4), round(post[0], 4))

# 3. Sequential updating: the posterior becomes the next prior
p = prev
for k in (1, 2, 3):
    _, (p, _) = posterior([p, 1 - p], [sens, 1 - spec])
    print(f"  after {k} positive test(s): {p:.4f}")

# 4. Odds form: prior odds x likelihood ratio^2
odds = prev / (1 - prev) * (sens / (1 - spec)) ** 2
print("odds form, two tests:", round(odds / (1 + odds), 4))

# 5. Negative result
ev_n, post_n = posterior([prev, 1 - prev], [1 - sens, spec])
print("P(healthy | negative):", round(post_n[1], 5))

# 6. Base-rate effect: PPV against prevalence
for pr in (0.001, 0.01, 0.1, 0.5):
    print(f"  prevalence {pr:5.3f}: PPV {ppv(pr, sens, spec):.4f}")

# 7. Naive Bayes spam filter, two conditionally independent words
prior = [0.4, 0.6]                     # spam, not spam
w1 = [0.60, 0.05]                      # P("free" | class)
w2 = [0.30, 0.02]                      # P("winner" | class)
_, s1 = posterior(prior, w1)
_, s2 = posterior(prior, [a * b for a, b in zip(w1, w2)])
print("spam | free:", round(s1[0], 3),
      " spam | free, winner:", round(s2[0], 3))

# 8. Alert triage: prior 0.5%, monitors detect 99%, false alarm 2%
q = .005
_, (q1, _) = posterior([q, 1 - q], [.99, .02])
_, (q2, _) = posterior([q1, 1 - q1], [.99, .02])
print("alert:", round(q1, 4), "second monitor:", round(q2, 4))

# 9. Monte Carlo check of the single-test posterior
rng = np.random.default_rng(0)
n = 1_000_000
sick = rng.random(n) < prev
pos = np.where(sick, rng.random(n) < sens,
               rng.random(n) < 1 - spec)
print("simulated P(sick | +):", round(sick[pos].mean(), 3))
```

*Output:*

```text
factory: 0.029 [0.3448, 0.3103, 0.3448]
test: 0.1085 0.0876
  after 1 positive test(s): 0.0876
  after 2 positive test(s): 0.4769
  after 3 positive test(s): 0.8965
odds form, two tests: 0.4769
P(healthy | negative): 0.99944
  prevalence 0.001: PPV 0.0094
  prevalence 0.010: PPV 0.0876
  prevalence 0.100: PPV 0.5135
  prevalence 0.500: PPV 0.9048
spam | free: 0.889  spam | free, winner: 0.992
alert: 0.1992 second monitor: 0.9249
simulated P(sick | +): 0.088
```

**Reading the output.** A single positive test lifts the probability from $1\%$ to $8.76\%$; two lift it to $47.7\%$ and three to $89.7\%$. The odds form gives the same $0.4769$ as two sequential updates. At prevalence $0.1\%$ a positive result is right only $0.94\%$ of the time, at $50\%$ it is right $90.5\%$ of the time: the same test, very different meaning. The simulation ($0.088$) agrees with the exact posterior.

**Complexity.** The posterior over $n$ hypotheses costs $O(n)$. **Edge cases:** the evidence must be positive; a prior of $0$ stays $0$ whatever the data say; sequential updating is valid only if the repeated results are conditionally independent given the hypothesis.

### 5.3 Chain rule, birthday problem and urn problems

**Pseudocode.**

```text
P(A1 and ... and An) <- product of P(Ak | A1..A(k-1))
p_match(n) <- 1 - prod over i in 0..n-1 of (365 - i) / 365
Boole bound <- C(n,2) / 365            (union bound over pairs)
urn problem: Bayes on the urn, then total probability on draw 2
```

```python
import numpy as np
from math import comb, prod

# 1. Chain rule: cards dealt without replacement
two_aces = 4 / 52 * 3 / 51
no_ace = prod((48 - i) / (52 - i) for i in range(5))
print("two aces:", round(two_aces, 5), "= 1/221 =", round(1/221, 5))
print("5 cards, no ace:", round(no_ace, 3),
      " at least one:", round(1 - no_ace, 3))

# 2. Birthday problem: exact, Boole bound, simulation
def p_match(n, days=365):
    """P(at least two of n people share a birthday)."""
    return 1 - prod((days - i) / days for i in range(n))

rng = np.random.default_rng(1)
for n in (10, 23, 41):
    boole = comb(n, 2) / 365
    sim = np.mean([len(set(rng.integers(0, 365, n))) < n
                   for _ in range(20000)])
    print(f"n={n:2d} exact {p_match(n):.4f} "
          f"Boole {min(boole, 1):.4f} simulated {sim:.3f}")
n = 1
while p_match(n) < 0.9:
    n += 1
print("smallest n with P >= 0.9:", n)

# 3. Two urns, two draws without replacement
urns = {"I": (3, 2), "II": (1, 4)}      # (red, blue)
prior = {"I": 0.5, "II": 0.5}
def p_red(r, b):
    return r / (r + b)
first = {u: p_red(*urns[u]) for u in urns}
ev = sum(prior[u] * first[u] for u in urns)
post = {u: prior[u] * first[u] / ev for u in urns}
second = sum(post[u] * (urns[u][0] - 1) / (sum(urns[u]) - 1)
             for u in urns)
print("P(first red) =", round(ev, 3),
      " P(I | first red) =", round(post["I"], 3))
print("P(second red | first red) =", round(second, 3))

# 4. Quiz question: knows (0.6) or guesses among 4 options
knows, guess = 0.6, 0.25
p_ok = knows + (1 - knows) * guess
print("P(correct) =", round(p_ok, 3),
      " P(knew | correct) =", round(knows / p_ok, 4))
```

*Output:*

```text
two aces: 0.00452 = 1/221 = 0.00452
5 cards, no ace: 0.659  at least one: 0.341
n=10 exact 0.1169 Boole 0.1233 simulated 0.120
n=23 exact 0.5073 Boole 0.6932 simulated 0.505
n=41 exact 0.9032 Boole 1.0000 simulated 0.902
smallest n with P >= 0.9: 41
P(first red) = 0.4  P(I | first red) = 0.75
P(second red | first red) = 0.375
P(correct) = 0.7  P(knew | correct) = 0.8571
```

**Reading the output.** Two aces in a row: $1/221$. In the birthday problem the exact value crosses $50\%$ at $n=23$ ($0.5073$) and $90\%$ at $n=41$. The union bound ($0.693$ at $n=23$) is a valid but loose upper bound because it counts triple coincidences repeatedly; it is useless once it exceeds $1$ (as at $n=41$). The simulation matches the exact values to about three decimals.

**Complexity.** The exact birthday probability is $O(n)$; the simulation is $O(\text{trials}\cdot n)$. **Edge cases:** for $n>365$ the product contains a zero factor and the probability is exactly $1$ (pigeonhole principle).

### 5.4 Reliability of series-parallel systems

**Pseudocode.**

```text
for every state in {0,1}^n:             (component up = 1)
    Pr(state) <- product of p_i or (1 - p_i)
    if structure(state) is true: add Pr(state) to R
P(component i up | system up) <- (sum of Pr over up-states with
                                  i up) / R
```

```python
from itertools import product
import numpy as np

def reliability(structure, p):
    """Exact reliability by enumerating all 2^n component states."""
    total, good_given = 0.0, {}
    for state in product([0, 1], repeat=len(p)):
        pr = 1.0
        for s, pi in zip(state, p):
            pr *= pi if s else 1 - pi
        if structure(state):
            total += pr
            for i, s in enumerate(state):
                good_given[i] = good_given.get(i, 0) + pr * s
    return total, good_given

# (A in series with B) in parallel with C
sys1 = lambda s: (s[0] and s[1]) or s[2]
R, g = reliability(sys1, [0.9, 0.8, 0.7])
print("R =", round(R, 3), " P(C up | system up) =",
      round(g[2] / R, 3))
print("closed form:", round(1 - (1 - .9 * .8) * (1 - .7), 3))

# 2-out-of-3 system with p = 0.9
sys2 = lambda s: sum(s) >= 2
R2, _ = reliability(sys2, [0.9] * 3)
print("2-of-3:", round(R2, 3), " 3p^2(1-p)+p^3 =",
      round(3 * .81 * .1 + .729, 3))

# series and parallel of n identical components, p = 0.95
for n in (1, 3, 5):
    print(f"n={n}: series {0.95 ** n:.4f}"
          f" parallel {1 - 0.05 ** n:.6f}")

# Monte Carlo check of the first system
rng = np.random.default_rng(2)
u = rng.random((400000, 3)) < [0.9, 0.8, 0.7]
up = (u[:, 0] & u[:, 1]) | u[:, 2]
print("simulated R:", round(up.mean(), 3))
```

*Output:*

```text
R = 0.916  P(C up | system up) = 0.764
closed form: 0.916
2-of-3: 0.972  3p^2(1-p)+p^3 = 0.972
n=1: series 0.9500 parallel 0.950000
n=3: series 0.8574 parallel 0.999875
n=5: series 0.7738 parallel 1.000000
simulated R: 0.916
```

**Reading the output.** Exact enumeration, the closed form and the simulation all give $R=0.916$. A working system is evidence that $C$ is up: $0.7\to0.764$. The 2-out-of-3 value $0.972$ exceeds the single-component $0.9$. Five series components at $0.95$ give only $0.774$, while five in parallel give $0.9999997$ (printed as $1.000000$): series chains degrade, redundancy helps.

**Complexity.** Enumeration is $O(2^n)$ states, so it is exact but limited to about 20 components; larger networks use factoring or Monte Carlo. **Edge cases:** the formulas assume independent failures; common-cause failures (shared power supply) make real redundancy much weaker.

---

## 6. Worked Examples and Problem Solving

### 6.1 Defective items from three machines

**Problem.** A factory has three machines. Machine $M_1$ produces $50\%$ of the items, $M_2$ produces $30\%$ and $M_3$ produces $20\%$. The fractions of defective items are $2\%$, $3\%$ and $5\%$ respectively. An item is chosen at random from the day's output. (a) What is the probability that it is defective? (b) Given that it is defective, what is the probability that it came from each machine? (c) Two items are drawn independently from the output of $M_3$; what is the probability that both are defective and what is the probability that exactly one is? (d) Are the events "defective" and "from $M_1$" independent?

**Given.** $P(M_1)=0.5$, $P(M_2)=0.3$, $P(M_3)=0.2$ (a partition); $P(D\mid M_1)=0.02$, $P(D\mid M_2)=0.03$, $P(D\mid M_3)=0.05$.

**Approach.** The machines are mutually exclusive and exhaustive causes of the item, so use the law of total probability for (a), Bayes' rule for (b), independence and the multiplication rule for (c), and the definition of independence for (d).

```mermaid
flowchart LR
    R(("item")) -->|"0.5"| M1["M1"]
    R -->|"0.3"| M2["M2"]
    R -->|"0.2"| M3["M3"]
    M1 -->|"0.02"| D1["defective: 0.010"]
    M2 -->|"0.03"| D2["defective: 0.009"]
    M3 -->|"0.05"| D3["defective: 0.010"]
```

*Figure 9. Probability tree. Multiply along a branch to get a joint probability; the three defective leaves add to the evidence $0.029$.*

**(a) Total probability.**

$$P(D)=\sum_iP(D\mid M_i)P(M_i)=0.02(0.5)+0.03(0.3)+0.05(0.2)=0.010+0.009+0.010=0.029 .$$

Overall $2.9\%$ of items are defective.

**(b) Bayes' rule.** Each posterior is the branch probability divided by the evidence $0.029$:

$$P(M_1\mid D)=\frac{0.010}{0.029}=0.3448,\quad P(M_2\mid D)=\frac{0.009}{0.029}=0.3103,\quad P(M_3\mid D)=\frac{0.010}{0.029}=0.3448 .$$

The posteriors sum to $1$ (rounding aside). Although $M_3$ makes only $20\%$ of the items (prior), it accounts for $34.5\%$ of the defects (posterior) because its defect rate is high; $M_1$ has the same share of defects because its large volume compensates for its low rate.

**(c) Independence.** Given that the items come from $M_3$ and are drawn independently, $P(\text{both defective})=0.05^2=0.0025$, $P(\text{exactly one})=2(0.05)(0.95)=0.095$ (the two orders defective-then-fine and fine-then-defective are mutually exclusive) and $P(\text{none})=0.95^2=0.9025$. The three sum to $1$.

**(d) Independence check.** $P(D\cap M_1)=0.010$ whereas $P(D)P(M_1)=0.029(0.5)=0.0145$. Since $0.010\ne0.0145$, defectiveness and machine $M_1$ are **not independent**; equivalently $P(D\mid M_1)=0.02\ne P(D)=0.029$.

**Interpretation.** The defect rate depends on the machine, so the machine identity is informative about the defect, and a defective item changes our belief about its origin. The evidence $0.029$ is the weighted average of the three machine defect rates. The program of Section 5.2 reproduces $0.029$ and the three posteriors.

### 6.2 Two urns and a second draw

**Problem.** Urn I holds 3 red and 2 blue balls; urn II holds 1 red and 4 blue. An urn is chosen with equal probability and two balls are drawn without replacement. (a) Find $P(\text{first red})$. (b) Given that the first ball is red, find the probability that urn I was chosen. (c) Given that the first ball is red, find the probability that the second is also red.

**Given.** $P(I)=P(II)=0.5$; $P(R_1\mid I)=3/5$, $P(R_1\mid II)=1/5$; after a red draw, $P(R_2\mid I,R_1)=2/4$ and $P(R_2\mid II,R_1)=0/4$.

**Approach.** Total probability for (a), Bayes for (b), and then total probability again for (c) using the updated urn probabilities. The second draw is not independent of the first, because the urn composition changes, and the urn identity is a hidden common cause.

**Solution.**

(a) $P(R_1)=0.5(0.6)+0.5(0.2)=0.4$.

(b) $P(I\mid R_1)=\dfrac{0.5(0.6)}{0.4}=0.75$.

(c) Weight each urn by its posterior: $P(R_2\mid R_1)=0.75\cdot\dfrac24+0.25\cdot0=0.375$.

**Interpretation.** Before seeing anything the chance of red is $0.4$. A red first ball makes urn I much more likely ($0.5\to0.75$) and urn II cannot supply a second red, so the second ball is red with probability $0.375$, which is less than $2/4$ because of the possibility ($25\%$) that the urn is II. The program of Section 5.3 prints $0.4$, $0.75$ and $0.375$.

### 6.3 Pairwise independence without mutual independence

**Problem.** Two fair dice are rolled. Let $X$ = "first die is odd", $Y$ = "second die is odd", $Z$ = "the sum is odd". Show that the three events are pairwise independent but not mutually independent.

**Given.** $36$ equally likely outcomes.

**Approach.** Compute $P(X),P(Y),P(Z)$ and all pairwise and triple intersections, and compare with products.

**Solution.** $P(X)=P(Y)=\frac12$. The sum is odd exactly when one die is odd and the other even, so $P(Z)=\frac{18}{36}=\frac12$.

- $P(X\cap Y)=\frac14=P(X)P(Y)$.
- $P(X\cap Z)$: first odd and sum odd means first odd and second even: $\frac14=P(X)P(Z)$. The same for $Y,Z$.
- $P(X\cap Y\cap Z)$: both odd forces an even sum, so the triple intersection is empty: $0\ne\frac18=P(X)P(Y)P(Z)$.

**Result.** The events are pairwise independent but not mutually independent (the program prints `(True, False)`). **Interpretation.** Any two of the events tell us nothing about the third, but two of them together determine the third completely: knowing $X$ and $Y$ makes $Z$ impossible.

### 6.4 Alert triage with two monitors

**Problem.** One in $200$ events ($0.5\%$) is a real incident. A monitor raises an alert on $99\%$ of real incidents and on $2\%$ of normal events. A second, independent monitor has the same rates. Find the probability of a real incident after one alert, and after both alert.

**Given.** Prior $0.005$, sensitivity $0.99$, false-alarm rate $0.02$.

**Approach.** Bayes' rule, then use the posterior as the prior for the second monitor (valid because the monitors are conditionally independent given the truth).

**Solution.** First alert: $P=\dfrac{0.99(0.005)}{0.99(0.005)+0.02(0.995)}=\dfrac{0.00495}{0.02485}=0.1992$. Second alert: $\dfrac{0.99(0.1992)}{0.99(0.1992)+0.02(0.8008)}=0.9249$.

**Interpretation.** A single alert from a very accurate monitor is a real incident only about one time in five, because real incidents are rare. Requiring agreement of two independent monitors lifts the confidence above $92\%$; this is the logic of two-factor confirmation in alerting systems.

---

## 7. Comparative Analysis

### 7.1 Commonly confused ideas

| Pair | First idea | Second idea | How to tell them apart |
|---|---|---|---|
| Mutually exclusive vs independent | $A\cap B=\varnothing$ | $P(A\cap B)=P(A)P(B)$ | exclusive events with positive probability are always dependent: learning $A$ makes $B$ impossible |
| $P(A\mid B)$ vs $P(B\mid A)$ | probability of $A$ in the world where $B$ occurred | probability of $B$ in the world where $A$ occurred | different denominators ($P(B)$ vs $P(A)$); related by Bayes' rule |
| Pairwise vs mutual independence | all two-event product rules | product rule for every sub-collection | the triple (and higher) conditions are extra |
| Conditional vs unconditional independence | $P(A\cap B\mid C)=P(A\mid C)P(B\mid C)$ | $P(A\cap B)=P(A)P(B)$ | neither implies the other: urn draws are independent given the urn but dependent overall |
| Total probability vs Bayes | $P(A)=\sum P(A\mid B_i)P(B_i)$ | $P(B_j\mid A)$ | total probability goes cause to effect (forward), Bayes goes effect to cause (inverse) |

### 7.2 Ways of assigning probabilities

| Approach | Requirement | Strength | Limitation |
|---|---|---|---|
| Classical ($\lvert A\rvert/\lvert S\rvert$) | finite $S$, equally likely outcomes | exact by counting | fails for loaded or infinite spaces |
| Relative frequency | many repetitions | empirical, objective | needs repeatable experiments, converges slowly |
| Subjective (Bayesian) | a coherent set of beliefs | handles one-off events | depends on the prior |
| Axiomatic | the three axioms | covers all three above | does not say which numbers to use |

### 7.3 Direct computation vs total probability vs Bayes

| Question wording | Tool | Why |
|---|---|---|
| "probability of an event that can occur through several routes" | law of total probability | adds the route probabilities |
| "given the outcome, how likely is each cause" | Bayes' rule | reverses the conditioning |
| "at least one" | complement rule | $1-P(\text{none})$ is far easier |
| "a sequence of dependent events" | chain rule | multiplies conditional probabilities |

---

## 8. Real-World Applications and Case Studies

- **Medical screening.** The base-rate effect of Section 5.2: the positive predictive value of a test depends on prevalence, which is why screening in low-risk populations produces mostly false alarms and why confirmatory testing is used. Repeating independent tests multiplies likelihood ratios.
- **Spam and text classification.** Naive Bayes multiplies class-conditional word likelihoods under the assumption of conditional independence given the class (Section 5.2): with a prior of $0.4$, the word "free" gives $0.889$ and "free" plus "winner" gives $0.992$. The assumption is rarely true but the ranking of classes is often still correct.
- **Reliability engineering.** Series-parallel formulas give the reliability of power grids, data-centre links and aircraft systems. Redundancy ($0.95^5$ in series against $1-0.05^5$ in parallel) is the quantitative case for duplicated components. The independence assumption is the weak point: shared power, software or maintenance breaks it.
- **Forensics and law.** The prosecutor's fallacy confuses $P(\text{evidence}\mid\text{innocent})$ with $P(\text{innocent}\mid\text{evidence})$; a correct analysis needs the prior (how many people could have left the evidence).
- **Sequence models.** A language model factorises $P(w_1,\dots,w_n)=\prod_kP(w_k\mid w_1,\dots,w_{k-1})$, which is the chain rule of Section 2.5; every generated sentence is a path through such a probability tree.
- **Security and alerting.** The alert example of Section 6.4: independent monitors reduce false alarms; the cost is a lower detection rate if both must agree.

*Case study: a rare-event screening pipeline (supplementary).* Suppose a fraud filter flags $1$ in $1000$ transactions as fraudulent, with sensitivity $90\%$ and false-positive rate $1\%$. The first-stage PPV is about $8\%$, so it is used only to route cases to a second, expensive check whose combined likelihood ratio lifts the posterior above $90\%$. The design question is how to choose the thresholds so that the review workload is manageable, and every such decision starts from the Bayes calculation of Section 2.7.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Confusing $P(A\mid B)$ with $P(B\mid A)$ (the "prosecutor's fallacy"). A test with $95\%$ sensitivity does *not* mean a positive result implies a $95\%$ chance of disease: with prevalence $1\%$ and specificity $90\%$ the posterior is only $8.8\%$. The prior (base rate) must be included through Bayes' rule.

> **Watch Out:** Equating "mutually exclusive" with "independent", or checking only pairwise conditions. Disjoint events with positive probability are always *dependent*; and for three or more events independence requires the product rule for **every** sub-collection, including the triple intersection (the coin and dice examples are pairwise but not mutually independent).

> **Watch Out:** Adding probabilities of events that overlap, or forgetting to subtract $P(A\cap B)$. $P(A\cup B)=P(A)+P(B)$ holds only for mutually exclusive events; in general subtract the intersection. Similarly the law of total probability needs a true partition (disjoint **and** exhaustive); if the $B_i$ overlap or leave gaps, the sum is wrong.

> **Watch Out:** Counting unordered outcomes as equally likely. For two dice the outcome $(1,6)$ can occur in two ways but $(3,3)$ in one, so the 21 unordered pairs are not equally likely. The sum $7$ has probability $6/36=1/6$, not $1/21$ or $1/7$ (the program of Section 5.1 prints the wrong value $1/7$ to show the pitfall).

> **Watch Out:** Multiplying probabilities that are not independent, for example drawing without replacement. $P(\text{two aces})=\frac4{52}\cdot\frac3{51}$, not $\left(\frac4{52}\right)^2$. Use the chain rule and update the conditional probability after each draw.

> **Watch Out:** Applying the Boole (union) bound as if it were an equality, or beyond its useful range. In the birthday problem the bound $\binom n2/365$ is $0.69$ at $n=23$ while the true value is $0.51$, and it exceeds $1$ for larger $n$ where it says nothing.

> **Watch Out:** Updating twice on the same evidence, or repeating a test whose errors are not independent. Sequential Bayes assumes the results are conditionally independent given the truth; if the same flaw (say a faulty reagent) affects each repeat, the second positive adds far less than a factor of $9.5$.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (sequential Bayesian updating).** A disease has prevalence $1\%$. A screening test has sensitivity $95\%$ and specificity $90\%$. (a) Find the probability that a person who tests positive is sick. (b) The person is tested a second time with an independent repeat of the same test (results independent given the person's true status) and is positive again. Find the new probability of disease. (c) Find $P(\text{healthy}\mid\text{negative})$.

*Solution.* (a) $P(+)=0.95(0.01)+0.10(0.99)=0.0095+0.099=0.1085$ (total probability). $P(\text{D}\mid+)=\dfrac{0.0095}{0.1085}=0.0876$.

(b) Use the odds form. Prior odds $=\frac{0.01}{0.99}=0.010101$. The likelihood ratio of one positive result is $\dfrac{P(+\mid D)}{P(+\mid D^c)}=\dfrac{0.95}{0.10}=9.5$. Two independent positives multiply it twice: posterior odds $=0.010101\times9.5^2=0.010101\times90.25=0.9116$, so $P=\dfrac{0.9116}{1.9116}=\mathbf{0.477}$. (Equivalently, use the first posterior $0.0876$ as the new prior: odds $0.0960\times9.5=0.9116$, the same.) A single positive is weak evidence, two raise the probability from $1\%$ to $48\%$.

(c) $P(-)=0.05(0.01)+0.90(0.99)=0.0005+0.891=0.8915$; $P(\text{healthy}\mid-)=\dfrac{0.891}{0.8915}=0.99944$. A negative result is highly reliable at this prevalence, an asymmetry that comes entirely from the low prior.

**Question 2 (counting, inclusion-exclusion and independence).** A fair die is rolled once. Let $A=\{\text{even}\}=\{2,4,6\}$, $B=\{\text{greater than }3\}=\{4,5,6\}$, $C=\{\text{prime}\}=\{2,3,5\}$. (a) Find $P(A\cup B\cup C)$ by inclusion-exclusion. (b) Are $A$ and $B$ independent? (c) Are $A$ and $C$ independent? (d) Multiple choice: if $P(A)=0.4$, $P(B)=0.5$ and $A,B$ are mutually exclusive, then $P(A\cup B)$ and independence are: (i) $0.9$, independent; (ii) $0.9$, not independent; (iii) $0.7$, independent; (iv) $0.2$, not independent.

*Solution.* (a) $P(A)=P(B)=P(C)=\frac12$; $P(A\cap B)=P(\{4,6\})=\frac13$; $P(A\cap C)=P(\{2\})=\frac16$; $P(B\cap C)=P(\{5\})=\frac16$; $P(A\cap B\cap C)=0$. So $P(A\cup B\cup C)=\frac32-\frac13-\frac16-\frac16+0=\frac56$ (which equals the direct count of $\{2,3,4,5,6\}$).

(b) $P(A)P(B)=\frac14$ but $P(A\cap B)=\frac13$: **dependent**. Intuition: given $B$ (4, 5 or 6), two of three outcomes are even, so $P(A\mid B)=\frac23\ne\frac12$.

(c) $P(A)P(C)=\frac14$ and $P(A\cap C)=\frac16$: **dependent**. (Only the even prime is $2$.)

(d) The correct choice is **(ii)**. Mutually exclusive gives $P(A\cup B)=0.4+0.5=0.9$, and since $P(A\cap B)=0\ne0.4(0.5)=0.2$ the events are dependent. Options (i) and (iii) wrongly treat disjoint events as independent.

**Question 3 (chain rule, total probability and reliability).** (a) Two cards are dealt without replacement from a standard deck. Find $P(\text{second card is an ace})$ using the law of total probability and comment. (b) A system consists of component $A$ (reliability $0.9$) in series with component $B$ (reliability $0.8$); this series pair is connected in parallel with component $C$ (reliability $0.7$). Components fail independently. Find the system reliability, and the probability that $C$ is working given that the system works.

*Solution.* (a) Condition on the first card. $P(\text{ace}_2)=P(\text{ace}_2\mid\text{ace}_1)P(\text{ace}_1)+P(\text{ace}_2\mid\text{not ace}_1)P(\text{not ace}_1)=\frac3{51}\cdot\frac4{52}+\frac4{51}\cdot\frac{48}{52}=\frac{12+192}{2652}=\frac{204}{2652}=\frac1{13}=\frac4{52}$. The answer equals the unconditional probability that the *first* card is an ace: with no information about the first card, every position in the deck is equally likely to hold any given card (symmetry).

(b) The series branch works with probability $0.9\times0.8=0.72$. The parallel combination fails only if both the branch and $C$ fail:
$$R=1-(1-0.72)(1-0.7)=1-0.28(0.3)=1-0.084=\mathbf{0.916}.$$
If $C$ works then the system certainly works, so $C\cap\{\text{system works}\}=C$ and by the definition of conditional probability $P(C\mid\text{system works})=\dfrac{P(C)}{R}=\dfrac{0.7}{0.916}=\mathbf{0.764}$, higher than the prior $0.7$ because the working system is evidence that $C$ is up. (The 5-card at-least-one-ace probability from Section 5.3, $0.341$, is another application of the complement rule with the chain rule.)

**Question 4 (proof: Bayes' rule from the definition).** State and prove Bayes' rule for a partition $B_1,\dots,B_n$ with $P(B_i)>0$ and an event $A$ with $P(A)>0$.

*Solution.* By the definition of conditional probability, $P(B_j\mid A)=\dfrac{P(A\cap B_j)}{P(A)}$. The multiplication rule gives the numerator, $P(A\cap B_j)=P(A\mid B_j)P(B_j)$. The events $A\cap B_1,\dots,A\cap B_n$ are disjoint (the $B_i$ are disjoint) and their union is $A$ (the $B_i$ are exhaustive), so by additivity $P(A)=\sum_iP(A\cap B_i)=\sum_iP(A\mid B_i)P(B_i)$ (total probability). Substituting,
$$P(B_j\mid A)=\frac{P(A\mid B_j)P(B_j)}{\sum_{i=1}^nP(A\mid B_i)P(B_i)}.\ \blacksquare$$
Both hypotheses are used: if the $B_i$ overlapped, the sum would double-count; if they left a gap, the denominator would be too small.

**Question 5 (quiz question with guessing).** A student knows the answer to a four-option question with probability $0.6$ and otherwise guesses uniformly. Find the probability that the answer is correct and the probability that the student really knew the answer given that it is correct.

*Solution.* $P(\text{correct})=0.6(1)+0.4(0.25)=0.7$ (total probability over "knows / guesses"). By Bayes, $P(\text{knew}\mid\text{correct})=\dfrac{0.6}{0.7}=0.857$. A correct answer is not proof of knowledge: about $14\%$ of correct answers are lucky guesses (the program of Section 5.3 prints both numbers).

**Question 6 (the birthday problem).** (a) What is the probability that at least two of $23$ people share a birthday (365 equally likely days)? (b) How many people are needed for the probability to reach $0.9$? (c) Why is the union bound a poor approximation at $n=23$?

*Solution.* (a) Use the complement and the chain rule: $P(\text{all different})=\dfrac{365}{365}\cdot\dfrac{364}{365}\cdots\dfrac{343}{365}=0.4927$, so the probability of a match is $1-0.4927=\mathbf{0.5073}$. (b) The first $n$ with $P\ge0.9$ is $\mathbf{41}$ ($P(41)=0.9032$). (c) The union bound adds $\binom{23}2/365=253/365=0.693$: it counts a triple of people sharing a day three times (once per pair), so it exceeds the true value of $0.507$.

**Question 7 (system reliability with redundancy).** Three identical components, each working with probability $0.9$ independently, form a "2-out-of-3" system (it works if at least two components work). Find its reliability and compare it with a single component.

*Solution.* The system works if exactly two work, $3(0.9)^2(0.1)=0.243$, or all three work, $0.9^3=0.729$. The total is $0.243+0.729=\mathbf{0.972}>0.9$. Majority voting improves reliability because a single failure is tolerated; it would be worse than a single component if $p<0.5$.

**Question 8 (conditioning changes the answer; the two-children style problem).** A family has two children and at least one is a girl. Assume boys and girls are equally likely, independently. Find the probability that both are girls, and compare it with the case "the older child is a girl".

*Solution.* The four equally likely outcomes are $BB,BG,GB,GG$. "At least one girl" removes $BB$: three outcomes remain, one of which is $GG$, so $P(GG\mid\text{at least one girl})=\frac13$. "The older child is a girl" leaves $\{GB,GG\}$, so $P(GG)=\frac12$. The two conditions are different pieces of information, so the answers differ; the wording of the evidence determines the conditioning event.

---

## 11. Independent Practice Questions

1. Prove from the three axioms that $P(A\cup B)=P(A)+P(B)-P(A\cap B)$ and that $P(A_1\cup A_2\cup A_3)\le P(A_1)+P(A_2)+P(A_3)$. Then give an example of two events with positive probabilities that are (i) mutually exclusive but not independent, and (ii) independent but not mutually exclusive, justifying each claim with the definitions.

2. A box contains $3$ coins: coin 1 is fair, coin 2 has $P(\text{heads})=0.7$ and coin 3 has $P(\text{heads})=0.2$. One coin is chosen uniformly at random and tossed twice. (a) Find the probability that both tosses give heads. (b) Given that both tosses are heads, find the posterior probability for each coin. (c) Are the two tosses independent unconditionally? Justify your answer using conditional independence given the coin.

3. A bank uses a fraud detector that flags $98\%$ of fraudulent transactions and also flags $3\%$ of legitimate ones; $0.2\%$ of transactions are fraudulent. (a) Find the probability that a flagged transaction is fraudulent. (b) A second, independent detector with sensitivity $90\%$ and false-positive rate $1\%$ also flags the transaction; update the probability. (c) Discuss, with numbers, how the answer to (a) would change if the fraud rate doubled and what this implies about interpreting detector accuracy.

4. In a game show the prize is behind one of four doors. You pick door 1. The host, who knows where the prize is, opens one of the other doors that has no prize (choosing uniformly if there is a choice) and offers you the chance to switch to one of the remaining closed doors chosen at random. Find the probability of winning if you stay, and if you switch. State the assumptions on the host's behaviour that your answer needs.

5. Four letters are placed at random into four addressed envelopes, one letter per envelope. Let $A_i$ be the event that letter $i$ is in the correct envelope. Use inclusion-exclusion to find the probability that at least one letter is correctly placed, and the probability that none is. Explain how the pattern of the answers behaves as the number of letters grows.

---

## 12. Quick Revision Sheet

**Basic definitions**

| Term | Definition |
|---|---|
| Sample space $S$ | set of all outcomes of a random experiment |
| Event | any subset $A\subseteq S$; sure event $S$, impossible event $\varnothing$ |
| Mutually exclusive | $A\cap B=\varnothing$ |
| Partition | mutually exclusive and exhaustive events $B_1,\dots,B_n$ with $\bigcup B_i=S$ |
| De Morgan | $(A\cup B)^c=A^c\cap B^c$, $(A\cap B)^c=A^c\cup B^c$ |

**Axioms and rules**

| Rule | Formula |
|---|---|
| Axioms | $P(A)\ge0$; $P(S)=1$; countable additivity for disjoint events |
| Classical | $P(A)=\lvert A\rvert/\lvert S\rvert$ (equally likely outcomes) |
| Complement | $P(A^c)=1-P(A)$ |
| Monotonicity | $A\subseteq B\Rightarrow P(A)\le P(B)$ |
| Addition | $P(A\cup B)=P(A)+P(B)-P(A\cap B)$ |
| Inclusion-exclusion (3) | $\sum P(A_i)-\sum P(A_i\cap A_j)+P(A\cap B\cap C)$ |
| Boole's bound | $P(\bigcup A_i)\le\sum P(A_i)$ |

**Conditional probability and Bayes**

| Item | Formula |
|---|---|
| Conditional | $P(A\mid B)=P(A\cap B)/P(B)$, $P(B)>0$; $P(\cdot\mid B)$ is a probability measure |
| Multiplication | $P(A\cap B)=P(A\mid B)P(B)$ |
| Chain rule | $P(\bigcap A_i)=P(A_1)P(A_2\mid A_1)\cdots P(A_n\mid A_1..A_{n-1})$ |
| Total probability | $P(A)=\sum_iP(A\mid B_i)P(B_i)$ (partition $B_i$) |
| Bayes | $P(B_j\mid A)=\dfrac{P(A\mid B_j)P(B_j)}{\sum_iP(A\mid B_i)P(B_i)}$ |
| Terms | prior $P(B_j)$, likelihood $P(A\mid B_j)$, evidence $P(A)$, posterior $P(B_j\mid A)$ |
| Odds form | posterior odds $=$ prior odds $\times$ likelihood ratio |

**Independence**

| Item | Rule |
|---|---|
| Two events | $P(A\cap B)=P(A)P(B)\Leftrightarrow P(A\mid B)=P(A)$ |
| Complements | independence of $(A,B)$ implies independence of $(A,B^c)$, $(A^c,B)$, $(A^c,B^c)$ |
| Exclusive vs independent | disjoint events of positive probability are dependent |
| Mutual ($n=3$) | all 3 pairwise conditions and $P(A\cap B\cap C)=P(A)P(B)P(C)$ |
| Number of conditions | $2^n-n-1$ for $n$ events (4, 11, 26 for $n=3,4,5$) |
| Pairwise $\not\Rightarrow$ mutual | coin example: $A$ first H, $B$ second H, $C$ equal tosses |
| Reliability | series $\prod p_i$; parallel $1-\prod(1-p_i)$ |

**Application cheat-sheet**

- Medical test: PPV $=\dfrac{\text{sens}\cdot\text{prev}}{\text{sens}\cdot\text{prev}+(1-\text{spec})(1-\text{prev})}$; low prevalence gives low PPV (base-rate effect).
- Repeated independent tests: multiply likelihood ratios $\big(\text{sens}/(1-\text{spec})\big)$.
- Classification (naive Bayes): posterior $\propto$ prior $\times\prod$ class-conditional likelihoods (conditional independence assumed).

**Exam decision rules:** use total probability when the event can happen "via several routes" (denominator); use Bayes when asked for "given that ... what is the probability it was ..."; check partition validity; use the complement rule for "at least one"; test independence by comparing $P(A\cap B)$ with $P(A)P(B)$, never by intuition; disjoint does not mean independent.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Set theory and Venn diagrams; permutations and combinations; geometric and binomial sums.

**Where this topic leads.**

| Next topic | Connection |
|---|---|
| Topic 2, random variables | an event $\{X\le x\}$ defines the CDF; conditional probability becomes conditional distributions |
| Topic 5, multiple random variables | independence of events becomes independence of variables; the chain rule becomes joint = conditional $\times$ marginal |
| Topic 6, inequalities and convergence | the union bound and Markov's inequality extend the bounds of Section 4 |
| Topics 7 to 9, estimation | the likelihood of Bayes' rule becomes the likelihood function |
| Topic 11, hypothesis testing | type I and type II errors are conditional probabilities of the kind studied here |
| EAI 6103, graphical models | conditional independence is the structure that graphical models encode |

**Suggested reading (established textbooks).**

- S. Ross, *A First Course in Probability* (conditional probability and Bayes' rule, Chapters 2 to 3).
- D. P. Bertsekas and J. N. Tsitsiklis, *Introduction to Probability* (Chapters 1 to 2).
- W. Feller, *An Introduction to Probability Theory and Its Applications*, Vol. 1 (classical counting problems such as the matching and birthday problems).
- G. Gigerenzer and U. Hoffrage on natural frequencies (the presentation used for the medical test, supplementary).
