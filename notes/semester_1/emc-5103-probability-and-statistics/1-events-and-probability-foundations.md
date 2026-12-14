# Events and Probability Foundations

*EMC 5103 – Probability and Statistics*

> **Intuition:** Probability is a number between $0$ and $1$ that measures how strongly we expect an uncertain outcome to occur, and the whole theory is built from a few rules that make those numbers consistent. Learning something new (for example, that a medical test came back positive) shrinks the set of possibilities we still consider, and conditional probability and Bayes' rule are the precise tools for updating our beliefs when this happens.

---

## 1.1 Random Experiments, Sample Spaces, Outcomes and Events

**Random experiment.** A process whose result cannot be predicted with certainty in advance, but whose set of possible results is known and which can in principle be repeated under the same conditions (tossing a coin, rolling a die, testing a component until it fails, recording a pixel's brightness).

**Sample space** $S$ (also written $\Omega$): the set of *all* possible outcomes of the experiment. An **outcome** $\omega\in S$ is a single, indivisible result.

| Experiment | Sample space $S$ | Type |
|---|---|---|
| Toss a coin | $\{H,T\}$ | finite |
| Roll one die | $\{1,2,3,4,5,6\}$ | finite |
| Roll two dice | $\{(i,j):1\le i,j\le6\}$, 36 ordered pairs | finite |
| Toss a coin until the first head | $\{1,2,3,\dots\}$ (number of tosses) | countably infinite |
| Lifetime of a component (hours) | $[0,\infty)$ | uncountable (continuous) |

An **event** $A$ is a subset of the sample space, $A\subseteq S$; we say *$A$ occurs* if the observed outcome belongs to $A$.

- A **simple (elementary) event** contains one outcome, a **compound event** contains several.
- The **sure (certain) event** is $S$ itself; the **impossible event** is the empty set $\varnothing$.
- Example: for two dice, $A=\{\text{sum}=8\}=\{(2,6),(3,5),(4,4),(5,3),(6,2)\}$ has $5$ outcomes.

*(Supplementary)* For uncountable $S$ not every subset can be assigned a probability consistently, so formally probability is defined on a collection $\mathcal{F}$ of events closed under complement and countable union (a $\sigma$-algebra). At this level we simply treat every subset we meet as an event.

```mermaid
flowchart LR
    E["Random experiment"] --> S["Sample space S<br/>all outcomes"]
    S --> A["Event A<br/>subset of S"]
    A --> P["Probability P(A)<br/>number in [0, 1]"]
```

*Figure 1. The basic vocabulary: an experiment produces an outcome from $S$; events are subsets of $S$; the probability function assigns each event a number.*

---

## 1.2 Event Operations

Because events are sets, set operations describe combinations of events.

| Operation | Notation | Meaning | Occurs when |
|---|---|---|---|
| Union | $A\cup B$ | $A$ or $B$ (or both) | at least one of them occurs |
| Intersection | $A\cap B$ (also $AB$) | $A$ and $B$ | both occur |
| Complement | $A^c$ (or $\bar A$) | not $A$ | $A$ does not occur |
| Difference | $A\setminus B=A\cap B^c$ | $A$ but not $B$ | $A$ occurs and $B$ does not |
| Subset | $A\subseteq B$ | $A$ implies $B$ | whenever $A$ occurs, $B$ occurs |

**Mutually exclusive (disjoint) events:** $A\cap B=\varnothing$; they cannot occur together. Events $B_1,\dots,B_n$ form a **partition** of $S$ if they are mutually exclusive and **exhaustive** ($B_1\cup\dots\cup B_n=S$): exactly one of them always occurs.

**Laws of set algebra.**

- Commutative: $A\cup B=B\cup A$, $A\cap B=B\cap A$.
- Associative and distributive: $A\cap(B\cup C)=(A\cap B)\cup(A\cap C)$.
- **De Morgan's laws:** $(A\cup B)^c=A^c\cap B^c$ and $(A\cap B)^c=A^c\cup B^c$ (not "at least one" is "none"; not "all" is "at least one fails").
- $A\cup A^c=S$, $A\cap A^c=\varnothing$.

---

## 1.3 Probability Axioms and Basic Consequences

### Definition (Kolmogorov's axioms)

A **probability measure** $P$ assigns to every event $A$ a real number $P(A)$ such that:

1. **Non-negativity:** $P(A)\ge0$.
2. **Normalization:** $P(S)=1$.
3. **Countable additivity:** if $A_1,A_2,\dots$ are mutually exclusive, $P\big(\bigcup_iA_i\big)=\sum_iP(A_i)$.

The axioms say nothing about *how* to obtain the numbers; they only require consistency. Common ways to assign them:

- **Classical:** if $S$ is finite and all outcomes are equally likely, $P(A)=\dfrac{\lvert A\rvert}{\lvert S\rvert}$.
- **Relative frequency:** $P(A)=\lim_{n\to\infty}n_A/n$, the long-run fraction of repetitions in which $A$ occurs.
- **Subjective:** a degree of belief (used in Bayesian reasoning).

### Consequences (with short proofs)

| Result | Statement | Proof idea |
|---|---|---|
| Impossible event | $P(\varnothing)=0$ | $S=S\cup\varnothing\cup\varnothing\cup\dots$ disjoint, so $1=1+P(\varnothing)+\dots$, forcing $P(\varnothing)=0$ |
| Complement rule | $P(A^c)=1-P(A)$ | $A$ and $A^c$ are disjoint with union $S$, so $P(A)+P(A^c)=1$ |
| Bounds | $0\le P(A)\le1$ | $P(A)\ge0$ by axiom 1, and $P(A)=1-P(A^c)\le1$ |
| Monotonicity | $A\subseteq B\Rightarrow P(A)\le P(B)$ | $B=A\cup(B\setminus A)$ disjoint, so $P(B)=P(A)+P(B\setminus A)\ge P(A)$ |
| Difference | $P(B\setminus A)=P(B)-P(A\cap B)$ | $B=(B\cap A)\cup(B\cap A^c)$ disjoint |

**Addition rule (general).** For any events $A,B$:

$$P(A\cup B)=P(A)+P(B)-P(A\cap B).$$

*Derivation:* write $A\cup B=A\cup(B\setminus A)$ as a disjoint union, so $P(A\cup B)=P(A)+P(B\setminus A)=P(A)+P(B)-P(A\cap B)$. Intuition: adding $P(A)$ and $P(B)$ counts the overlap $A\cap B$ twice, so subtract it once. If $A,B$ are mutually exclusive, $P(A\cap B)=0$ and the rule reduces to $P(A)+P(B)$.

**Three events (inclusion-exclusion):**

$$P(A\cup B\cup C)=P(A)+P(B)+P(C)-P(A\cap B)-P(A\cap C)-P(B\cap C)+P(A\cap B\cap C).$$

**Boole's (union) bound:** $P\big(\bigcup_iA_i\big)\le\sum_iP(A_i)$, an upper bound valid for *any* events, useful when overlaps are unknown.

*Example (die).* $A=\{2,4,6\}$ (even), $B=\{4,5,6\}$ ($>3$), $C=\{2,3,5\}$ (prime). The pairwise overlaps are $A\cap B=\{4,6\}$, $A\cap C=\{2\}$, $B\cap C=\{5\}$, and $A\cap B\cap C=\varnothing$, so $P(A\cup B\cup C)=\frac{3+3+3-2-1-1+0}{6}=\frac56$, which matches the direct count $\{2,3,4,5,6\}$.

---

## 1.4 Conditional Probability and Its Interpretation

**Definition.** For events $A,B$ with $P(B)>0$, the **conditional probability of $A$ given $B$** is

$$P(A\mid B)=\frac{P(A\cap B)}{P(B)} .$$

**Interpretation.** Knowing that $B$ occurred shrinks the sample space from $S$ to $B$. Among the outcomes of $B$, we ask what fraction also lie in $A$. In the classical setting, $P(A\mid B)=\lvert A\cap B\rvert/\lvert B\rvert$. The condition $P(B)>0$ is needed because we cannot divide by zero (and cannot condition on an impossible event).

**Properties.** For fixed $B$ with $P(B)>0$, $P(\cdot\mid B)$ is itself a valid probability measure: $P(A\mid B)\ge0$, $P(S\mid B)=1$, and it is additive over disjoint events. Hence all the rules above hold with the conditioning kept throughout, for example $P(A^c\mid B)=1-P(A\mid B)$. Note carefully that **$P(A\mid B)\ne P(B\mid A)$ in general**.

*Example (two dice).* Let $A$ be "sum $=8$" ($5$ outcomes) and $B$ "at least one die shows $6$" ($11$ outcomes). Then $A\cap B=\{(2,6),(6,2)\}$, so

$$P(A\mid B)=\frac{2/36}{11/36}=\frac2{11}\approx0.182,\qquad\text{compared with}\quad P(A)=\frac5{36}\approx0.139 .$$

Learning that a six appeared raised the probability of a total of $8$.

---

## 1.5 Multiplication Rule and Chain Rule

Rearranging the definition gives the **multiplication rule**:

$$P(A\cap B)=P(B)\,P(A\mid B)=P(A)\,P(B\mid A).$$

It converts a joint probability into "the probability of the first, times the probability of the second given the first", which is how we compute probabilities of sequences of dependent steps.

**Chain rule (general multiplication rule).** For events $A_1,\dots,A_n$ with $P(A_1\cap\dots\cap A_{n-1})>0$:

$$P(A_1\cap A_2\cap\dots\cap A_n)=P(A_1)\,P(A_2\mid A_1)\,P(A_3\mid A_1\cap A_2)\cdots P(A_n\mid A_1\cap\dots\cap A_{n-1}).$$

*Proof by telescoping.* Write each factor with its definition: $P(A_1)\cdot\frac{P(A_1\cap A_2)}{P(A_1)}\cdot\frac{P(A_1\cap A_2\cap A_3)}{P(A_1\cap A_2)}\cdots$. Every denominator cancels the previous numerator, leaving $P(A_1\cap\dots\cap A_n)$.

*Example (cards, without replacement).* Probability that the first two cards dealt from a standard $52$-card deck are both aces: $P(\text{ace}_1)=\frac4{52}$, then given an ace was removed $P(\text{ace}_2\mid\text{ace}_1)=\frac3{51}$, so $P=\frac4{52}\cdot\frac3{51}=\frac1{221}$. Probability that a $5$-card hand contains no ace: $\frac{48}{52}\cdot\frac{47}{51}\cdot\frac{46}{50}\cdot\frac{45}{49}\cdot\frac{44}{48}=0.659$, so $P(\text{at least one ace})=0.341$.

The chain rule is the foundation of sequence models in machine learning, where a joint probability of a sequence is factorized as $\prod_tp(x_t\mid x_{<t})$.

---

## 1.6 Law of Total Probability

Let $B_1,\dots,B_n$ be a **partition** of $S$ with $P(B_i)>0$. For any event $A$,

$$P(A)=\sum_{i=1}^{n}P(A\cap B_i)=\sum_{i=1}^{n}P(A\mid B_i)\,P(B_i).$$

*Derivation.* The sets $A\cap B_i$ are mutually exclusive and their union is $A$ (because the $B_i$ cover $S$), so by additivity $P(A)=\sum_iP(A\cap B_i)$, and the multiplication rule gives each term as $P(A\mid B_i)P(B_i)$.

*Interpretation.* "Split the world into disjoint cases, compute $A$ within each case, and take a weighted average with the probabilities of the cases as weights." It is the tool for the **evidence** (denominator) in Bayes' rule.

```mermaid
flowchart LR
    R["Start"] -- "0.5" --> M1["Machine 1"]
    R -- "0.3" --> M2["Machine 2"]
    R -- "0.2" --> M3["Machine 3"]
    M1 -- "0.02" --> D1["defective:<br/>0.5 x 0.02 = 0.010"]
    M2 -- "0.03" --> D2["defective:<br/>0.3 x 0.03 = 0.009"]
    M3 -- "0.05" --> D3["defective:<br/>0.2 x 0.05 = 0.010"]
```

*Figure 2. Probability tree for the law of total probability. Multiply along a branch (multiplication rule) and add the branches that end in the event of interest: $P(D)=0.010+0.009+0.010=0.029$.*

---

## 1.7 Bayes' Rule

**Derivation.** From the multiplication rule, $P(A\cap B)=P(A\mid B)P(B)=P(B\mid A)P(A)$. Solving for $P(A\mid B)$:

$$P(A\mid B)=\frac{P(B\mid A)\,P(A)}{P(B)} .$$

For a partition $B_1,\dots,B_n$ (hypotheses) and an observed event $A$ (data), the denominator is expanded with the law of total probability:

$$\boxed{P(B_j\mid A)=\frac{P(A\mid B_j)\,P(B_j)}{\sum_{i=1}^nP(A\mid B_i)\,P(B_i)}}$$

| Term | Name | Meaning |
|---|---|---|
| $P(B_j)$ | **prior** | belief in hypothesis $B_j$ before seeing the data |
| $P(A\mid B_j)$ | **likelihood** | how probable the observed data $A$ are if $B_j$ is true |
| $P(A)=\sum_iP(A\mid B_i)P(B_i)$ | **evidence** (marginal likelihood) | overall probability of the data; normalizes the posterior |
| $P(B_j\mid A)$ | **posterior** | belief in $B_j$ after seeing the data |

In words: **posterior $\propto$ likelihood $\times$ prior**. The evidence is the same for every hypothesis and only makes the posteriors sum to $1$.

```mermaid
flowchart LR
    PR["Prior<br/>P(hypothesis)"] --> X(("multiply"))
    LK["Likelihood<br/>P(data | hypothesis)"] --> X
    X --> N["Normalize by evidence<br/>P(data)"]
    N --> PO["Posterior<br/>P(hypothesis | data)"]
    PO -. "becomes the next prior" .-> PR
```

*Figure 3. Bayesian updating. The posterior after one observation serves as the prior for the next, which allows evidence to be accumulated sequentially.*

**Odds form.** With two hypotheses $H$ and $H^c$, $\dfrac{P(H\mid D)}{P(H^c\mid D)}=\dfrac{P(H)}{P(H^c)}\times\dfrac{P(D\mid H)}{P(D\mid H^c)}$: posterior odds $=$ prior odds $\times$ **likelihood ratio**. Independent pieces of evidence multiply their likelihood ratios.

**Base-rate caution.** A highly accurate test applied to a rare condition produces mostly false positives, because the prior $P(H)$ is tiny. Ignoring the prior is the *base-rate fallacy*.

---

## 1.8 Independence of Events

**Definition.** Events $A$ and $B$ are **independent** if

$$P(A\cap B)=P(A)\,P(B).$$

If $P(B)>0$ this is equivalent to $P(A\mid B)=P(A)$: learning $B$ does not change the probability of $A$. Independence is a statement about *probabilities* (a property of the model), not about events being physically unrelated or disjoint.

**Properties.**

- If $A,B$ are independent, so are $(A,B^c)$, $(A^c,B)$ and $(A^c,B^c)$. (For example $P(A\cap B^c)=P(A)-P(A\cap B)=P(A)(1-P(B))=P(A)P(B^c)$.)
- **Mutually exclusive $\ne$ independent.** If $A\cap B=\varnothing$ and both have positive probability, then $P(A\cap B)=0\ne P(A)P(B)$, so they are *dependent* (knowing $A$ occurred tells us $B$ did not).

### Pairwise versus mutual independence

Events $A_1,\dots,A_n$ are **pairwise independent** if $P(A_i\cap A_j)=P(A_i)P(A_j)$ for every pair. They are **mutually independent** if the product rule holds for *every sub-collection*: for three events,

$$P(A\cap B)=P(A)P(B),\ \ P(A\cap C)=P(A)P(C),\ \ P(B\cap C)=P(B)P(C),\ \ P(A\cap B\cap C)=P(A)P(B)P(C).$$

That is $2^n-n-1$ conditions in general ($4$ for $n=3$). Mutual independence implies pairwise independence, but **not conversely**.

*Counter-example.* Toss two fair coins. $A=$ "first is H", $B=$ "second is H", $C=$ "both tosses equal". Then $P(A)=P(B)=P(C)=\frac12$, and $P(A\cap B)=P(A\cap C)=P(B\cap C)=\frac14=\frac12\cdot\frac12$, so the events are pairwise independent. But $A\cap B\cap C=\{HH\}$ has probability $\frac14\ne\frac18=P(A)P(B)P(C)$: they are not mutually independent (knowing $A$ and $B$ determines $C$).

**Conditional independence** *(Supplementary)*: $A$ and $B$ are independent given $C$ if $P(A\cap B\mid C)=P(A\mid C)P(B\mid C)$. This is the assumption behind naive Bayes (features independent given the class); it neither implies nor is implied by ordinary independence.

**Reliability application.** For components that fail independently with working probabilities $p_i$: a **series** system works only if all components work, $R=\prod_ip_i$; a **parallel** system works unless all fail, $R=1-\prod_i(1-p_i)$.

---

## 1.9 Worked Problems in Context: Medical Testing, Reliability and Classification

The three standard application patterns all reduce to Bayes' rule and total probability:

| Setting | Hypothesis (partition) | Data | Typical question |
|---|---|---|---|
| Medical testing | disease / no disease | test result | $P(\text{disease}\mid\text{positive})$ (predictive value) |
| Reliability | which machine or component produced the item | item is defective | $P(\text{machine}\mid\text{defective})$; system reliability |
| Classification | class label (spam / not spam) | observed feature(s) | $P(\text{class}\mid\text{features})$ |

**Medical test terminology.** *Sensitivity* $=P(+\mid\text{disease})$ (true-positive rate), *specificity* $=P(-\mid\text{no disease})$ (true-negative rate), *prevalence* $=P(\text{disease})$ (the prior). The **positive predictive value** $P(\text{disease}\mid+)$ is a Bayes posterior.

*Natural-frequency view* ($10{,}000$ people, prevalence $1\%$, sensitivity $95\%$, specificity $90\%$): $100$ are sick, of whom $95$ test positive; $9900$ are healthy, of whom $10\%$, i.e. $990$, test positive. Of the $95+990=1085$ positives, only $95$ are truly sick: $95/1085=8.76\%$.

*Classification view (naive Bayes spam filter).* Prior $P(\text{spam})=0.4$; the word "free" occurs in $60\%$ of spam and $5\%$ of non-spam. Then $P(\text{spam}\mid\text{free})=\dfrac{0.6(0.4)}{0.6(0.4)+0.05(0.6)}=\dfrac{0.24}{0.27}=0.889$. If a second word "winner" occurs in $30\%$ of spam and $2\%$ of non-spam and is assumed conditionally independent of "free" given the class, the posterior becomes $\dfrac{0.4(0.6)(0.3)}{0.4(0.6)(0.3)+0.6(0.05)(0.02)}=\dfrac{0.072}{0.0726}=0.992$.

---

## Worked Example: Defective Items from Three Machines

**Problem.** A factory has three machines. Machine $M_1$ produces $50\%$ of the items, $M_2$ produces $30\%$ and $M_3$ produces $20\%$. The fractions of defective items are $2\%$, $3\%$ and $5\%$ respectively. An item is chosen at random from the day's output. (a) What is the probability that it is defective? (b) Given that it is defective, what is the probability that it came from each machine? (c) Two items are drawn independently from the output of $M_3$; what is the probability that both are defective and what is the probability that exactly one is? (d) Are the events "defective" and "from $M_1$" independent?

**Given.** $P(M_1)=0.5$, $P(M_2)=0.3$, $P(M_3)=0.2$ (a partition); $P(D\mid M_1)=0.02$, $P(D\mid M_2)=0.03$, $P(D\mid M_3)=0.05$.

**Approach.** The machines are mutually exclusive and exhaustive causes of the item, so use the law of total probability for (a), Bayes' rule for (b), independence and the multiplication rule for (c), and the definition of independence for (d).

**(a) Total probability.**

$$P(D)=\sum_iP(D\mid M_i)P(M_i)=0.02(0.5)+0.03(0.3)+0.05(0.2)=0.010+0.009+0.010=0.029 .$$

Overall $2.9\%$ of items are defective (Figure 2).

**(b) Bayes' rule.** Each posterior is the branch probability divided by the evidence $0.029$:

$$P(M_1\mid D)=\frac{0.010}{0.029}=0.3448,\quad P(M_2\mid D)=\frac{0.009}{0.029}=0.3103,\quad P(M_3\mid D)=\frac{0.010}{0.029}=0.3448 .$$

The posteriors sum to $1$ (check: $0.3448+0.3103+0.3448=0.9999$, rounding). Although $M_3$ makes only $20\%$ of the items (prior), it accounts for $34.5\%$ of the defects (posterior) because its defect rate is high; $M_1$ has the same share of defects because its large volume compensates for its low rate.

**(c) Independence.** Given that the items come from $M_3$ and are drawn independently, $P(\text{both defective})=0.05^2=0.0025$, and $P(\text{exactly one})=2(0.05)(0.95)=0.095$ (the two orders defective-then-fine and fine-then-defective are mutually exclusive), $P(\text{none})=0.95^2=0.9025$. The three sum to $1$.

**(d) Independence check.** $P(D\cap M_1)=0.010$ whereas $P(D)P(M_1)=0.029(0.5)=0.0145$. Since $0.010\ne0.0145$, defectiveness and machine $M_1$ are **not independent**; equivalently $P(D\mid M_1)=0.02\ne P(D)=0.029$.

**Interpretation.** The defect rate depends on the machine, so the machine identity is informative about the defect, and a defective item changes our belief about its origin. The evidence $0.029$ is the weighted average of the three machine defect rates.

```python
from fractions import Fraction as Fr
from itertools import product

# Sample space of two fair dice: 36 equally likely outcomes
S = list(product(range(1, 7), repeat=2))
P = lambda E: Fr(len(E), len(S))             # classical probability

A = {s for s in S if sum(s) == 8}            # sum equals 8
B = {s for s in S if 6 in s}                 # at least one six
print(P(A), P(B), P(A & B))                  # 5/36 11/36 1/18
print("P(A|B) =", P(A & B) / P(B))           # 2/11
print("P(A or B) =", P(A) + P(B) - P(A & B)) # 7/18 (addition rule)

# Pairwise vs mutual independence: two fair coin tosses
S2 = set(product("HT", repeat=2))
A = {s for s in S2 if s[0] == "H"}           # first toss is H
B = {s for s in S2 if s[1] == "H"}           # second toss is H
C = {s for s in S2 if s[0] == s[1]}          # both tosses equal
p = lambda E: Fr(len(E), 4)
print(p(A & B) == p(A) * p(B),
      p(A & C) == p(A) * p(C),
      p(B & C) == p(B) * p(C))               # True True True
print(p(A & B & C), p(A) * p(B) * p(C))      # 1/4 versus 1/8
```

*Output:*

```text
5/36 11/36 1/18
P(A|B) = 2/11
P(A or B) = 7/18
True True True
1/4 1/8
```

```python
import numpy as np

def posterior(priors, likelihoods):
    """Bayes' rule on a partition: (evidence, posteriors)."""
    joint = [p * l for p, l in zip(priors, likelihoods)]
    evidence = sum(joint)                     # law of total prob.
    return evidence, [j / evidence for j in joint]

# Factory: P(M_i) and P(defective | M_i)
ev, post = posterior([.5, .3, .2], [.02, .03, .05])
print(round(ev, 4), [round(x, 4) for x in post])

# Medical test: prevalence 1%, sensitivity 95%, specificity 90%
prev, sens, spec = .01, .95, .90
ev, post = posterior([prev, 1 - prev], [sens, 1 - spec])
print(round(ev, 4), round(post[0], 4))        # 0.1085 0.0876

# Two independent positive tests: multiply likelihoods
ev2, post2 = posterior([prev, 1 - prev],
                       [sens ** 2, (1 - spec) ** 2])
print(round(post2[0], 4))                     # 0.4769

# Monte Carlo check of the single-test posterior
rng = np.random.default_rng(0)
n = 1_000_000
sick = rng.random(n) < prev
pos = np.where(sick, rng.random(n) < sens,
               rng.random(n) < 1 - spec)
print(round(sick[pos].mean(), 3))             # about 0.088
```

*Output:*

```text
0.029 [0.3448, 0.3103, 0.3448]
0.1085 0.0876
0.4769
0.088
```

Complexity: the posterior over $n$ hypotheses costs $O(n)$ time and memory. Edge cases: the evidence must be positive (a data event of probability $0$ cannot be conditioned on); a prior of exactly $0$ stays $0$ whatever the data say; the likelihoods need not sum to $1$ across hypotheses, only the priors and the posteriors do.

---

## Common Mistakes

> **Watch Out:** Confusing $P(A\mid B)$ with $P(B\mid A)$ (the "prosecutor's fallacy"). A test with $95\%$ sensitivity does *not* mean a positive result implies a $95\%$ chance of disease: with prevalence $1\%$ and specificity $90\%$ the posterior is only $8.8\%$. The prior (base rate) must be included through Bayes' rule.

> **Watch Out:** Equating "mutually exclusive" with "independent", or checking only pairwise conditions. Disjoint events with positive probability are always *dependent*; and for three or more events independence requires the product rule for **every** sub-collection, including the triple intersection (the coin example is pairwise but not mutually independent).

> **Watch Out:** Adding probabilities of events that overlap, or forgetting to subtract $P(A\cap B)$. $P(A\cup B)=P(A)+P(B)$ holds only for mutually exclusive events; in general subtract the intersection. Similarly the law of total probability needs a true partition (disjoint **and** exhaustive); if the $B_i$ overlap or leave gaps, the sum is wrong.

---

## Solved Practice Questions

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
If $C$ works then the system certainly works, so $C\cap\{\text{system works}\}=C$ and by the definition of conditional probability $P(C\mid\text{system works})=\dfrac{P(C)}{R}=\dfrac{0.7}{0.916}=\mathbf{0.764}$, higher than the prior $0.7$ because the working system is evidence that $C$ is up. (The 5-card at-least-one-ace probability from Section 1.5, $0.341$, is another application of the complement rule with the chain rule.)

---

## Unsolved Practice Set

1. Prove from the three axioms that $P(A\cup B)=P(A)+P(B)-P(A\cap B)$ and that $P(A_1\cup A_2\cup A_3)\le P(A_1)+P(A_2)+P(A_3)$. Then give an example of two events with positive probabilities that are (i) mutually exclusive but not independent, and (ii) independent but not mutually exclusive, justifying each claim with the definitions.

2. A box contains $3$ coins: coin 1 is fair, coin 2 has $P(\text{heads})=0.7$ and coin 3 has $P(\text{heads})=0.2$. One coin is chosen uniformly at random and tossed twice. (a) Find the probability that both tosses give heads. (b) Given that both tosses are heads, find the posterior probability for each coin. (c) Are the two tosses independent unconditionally? Justify your answer using conditional independence given the coin.

3. A bank uses a fraud detector that flags $98\%$ of fraudulent transactions and also flags $3\%$ of legitimate ones; $0.2\%$ of transactions are fraudulent. (a) Find the probability that a flagged transaction is fraudulent. (b) A second, independent detector with sensitivity $90\%$ and false-positive rate $1\%$ also flags the transaction; update the probability. (c) Discuss, with numbers, how the answer to (a) would change if the fraud rate doubled and what this implies about interpreting detector accuracy.

---

## One-Page Revision Sheet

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
| Pairwise $\not\Rightarrow$ mutual | coin example: $A$ first H, $B$ second H, $C$ equal tosses |
| Reliability | series $\prod p_i$; parallel $1-\prod(1-p_i)$ |

**Application cheat-sheet**

- Medical test: PPV $=\dfrac{\text{sens}\cdot\text{prev}}{\text{sens}\cdot\text{prev}+(1-\text{spec})(1-\text{prev})}$; low prevalence gives low PPV (base-rate effect).
- Repeated independent tests: multiply likelihood ratios $\big(\text{sens}/(1-\text{spec})\big)$.
- Classification (naive Bayes): posterior $\propto$ prior $\times\prod$ class-conditional likelihoods (conditional independence assumed).

**Exam decision rules:** use total probability when the event can happen "via several routes" (denominator); use Bayes when asked for "given that ... what is the probability it was ..."; check partition validity; use the complement rule for "at least one"; test independence by comparing $P(A\cap B)$ with $P(A)P(B)$, never by intuition; disjoint does not mean independent.
