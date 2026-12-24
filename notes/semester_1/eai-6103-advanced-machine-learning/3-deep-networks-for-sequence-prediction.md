# Deep Networks for Sequence Prediction

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** Reading a sentence, you keep a running mental summary of what you have seen so far, and that summary shapes how you understand the next word. A **recurrent network** does exactly this with a vector of numbers. To translate, one network first *reads* the whole sentence (the **encoder**) and a second network then *writes* the translation word by word (the **decoder**). Squeezing a long sentence into one summary vector loses detail, so **attention** lets the writer glance back at the exact source words it needs. An **LSTM** keeps its summary in a notebook with controlled "erase" and "write" operations, so old information is not washed out. A **memory network** goes one step further and keeps a filing cabinet of facts that it can look things up in.

**Notation.** $x_t$ input and $y_t$ output at step $t$, $h_t$ encoder (or RNN) hidden state, $s_t$ decoder state, $d_h$ hidden size, $S$ source length, $T$ target length, $|V|$ vocabulary size. Items marked *(supplementary)* go beyond the listed syllabus bullets.

## 1. Introduction and Overview

**What the topic is about.** Neural models for ordered data: sequence foundations and the encoder-decoder (3.1, 3.2), attention (3.3), the LSTM (3.4) and memory networks (3.5).

**Why it matters.** Text, speech, sensor streams and clicks are sequences of variable length in which order and long-range context matter. These architectures are the bridge from classical models (HMM, CRF; Module 2) to the Transformer-era models of later modules.

**Problem addressed.** Map a variable-length input to an output (a label, or another variable-length sequence) while remembering information over long distances and training stably.

**Prerequisites.** Module 1 (chain rule of probability, cross-entropy, gradients, softmax, log-sum-exp) and basic neural-network layers.

**Major components.**

```mermaid
flowchart LR
    R["RNN<br/>shared weights over time"] --> ED["Encoder-decoder<br/>variable-length input to output"]
    ED -->|"fixed-vector bottleneck"| AT["Attention<br/>look back at all source states"]
    R -->|"vanishing gradients"| LS["LSTM<br/>gated additive memory"]
    R -->|"small fixed hidden state"| MN["Memory networks<br/>explicit addressable memory"]
```

*Figure 1. Map of the module: each later model fixes a specific weakness of the one it points from.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Sequential data, context and the recurrent neural network

**Definition.** **Sequential data** are ordered observations whose position carries meaning and whose neighbours are statistically dependent. A **recurrent neural network (RNN)** reads one element at a time and updates a hidden state:
$$h_t=\tanh(W_{xh}x_t+W_{hh}h_{t-1}+b_h),\quad o_t=W_{hy}h_t+b_y,\quad p(y_t)=\operatorname{softmax}(o_t).$$

**Intuition.** "Dog bites man" and "man bites dog" have the same words but different meanings, so order matters; the hidden state is a running summary of everything read so far.

**Purpose and significance.** Sentences have different lengths and the input and output lengths may differ, so one weight per position cannot work: **the same parameters are used at every step**, so the parameter count does not depend on $T$.

**Detailed explanation.** *Context* is the information from other positions needed to interpret position $t$ (a pronoun needs its antecedent). Shapes: $W_{xh}\in\mathbb{R}^{d_h\times d_x}$, $W_{hh}\in\mathbb{R}^{d_h\times d_h}$; $h_0=\mathbf{0}$ usually. Cost per step $O(d_h(d_x+d_h))$, per sequence $O(Td_h(d_x+d_h))$, and the steps are **sequential**, so the RNN cannot be parallelized over time.

**Types and classifications.**

| Pattern | Input to output | Example |
|:--|:--|:--|
| Many-to-one | sequence to a label | sentiment |
| One-to-many | item to a sequence | caption generation |
| Many-to-many aligned | one output per input | POS tagging (Module 2) |
| Many-to-many unaligned | different lengths | translation, summarization |

**Formulation.** *Legend:* $b_h,b_y$ biases, $o_t$ logits over the vocabulary. *Meaning:* new state from the old state and the new input. *Reasoning:* a recurrence compresses the past into a fixed-size vector. *Assumptions:* the same transition rule at all times. *Use:* any sequence task. *Example:* a 3-step unroll in Figure 2.

**Short example.** A sentiment RNN reads "not very good" word by word and classifies from the last state.

**Visual representation.**

```mermaid
flowchart LR
    h0["h0"] --> h1["h1"]
    x1["x1"] --> h1
    h1 -->|"W_hh"| h2["h2"]
    x2["x2"] --> h2
    h2 -->|"W_hh"| h3["h3"]
    x3["x3"] --> h3
    h1 --> y1["y1"]
    h2 --> y2["y2"]
    h3 --> y3["y3"]
```

*Figure 2. An RNN unrolled over three steps; the same weights are used on every horizontal arrow. Training is ordinary backpropagation through this deep, weight-shared graph (Section 2.9).*

**Practical relevance.** Weight sharing over time lets one model process any length.

### 2.2 Autoregressive prediction and teacher forcing

**Definition.** By the chain rule of probability any sequence distribution factorizes exactly as $p(y_1,\dots,y_T)=\prod_{t=1}^Tp(y_t\mid y_{<t})$. A model predicting each element from the previously produced ones is **autoregressive**. **Teacher forcing** feeds the ground-truth previous token $y_{t-1}$ as the input at step $t$ during training; **free running** feeds the model's own previous prediction $\hat y_{t-1}$.

**Intuition.** A teacher who always corrects you back to the right answer after each word versus a student who must continue from what they just said.

**Purpose and significance.** Teacher forcing makes training stable and fast (every position gets a clean input and the loss at all positions is computed in parallel from the known target); free running is what inference needs because the truth is unavailable.

**Detailed explanation.** In a language model the state $h_{t-1}$ summarizes $y_{<t}$ and the output layer gives $p(y_t\mid y_{<t})$.

**Types and classifications.** Teacher forcing; free running; scheduled sampling (mixing the two, *supplementary*).

**Formulation.** $p(\mathbf{y})=\prod_tp(y_t\mid y_{<t})$. *Legend:* $y_{<t}$ the prefix. *Meaning:* exact, no independence assumption. *Reasoning:* chain rule. *Assumptions:* none. *Use:* generation. *Example:* the 4-token output of Section 6.2.

**Short example.** To train on "I eat bread", the decoder inputs are BOS, I, eat, bread and the targets I, eat, bread, EOS.

**Visual representation.**

```mermaid
flowchart LR
    subgraph Training
        T1["input: true y(t-1)"] --> T2["predict y(t)"]
    end
    subgraph Inference
        I1["input: own prediction y_hat(t-1)"] --> I2["predict y(t)"]
    end
```

*The only difference between training and inference is where the decoder input comes from.*

**Practical relevance.** All modern language models are trained with teacher forcing.

### 2.3 Encoder and decoder roles; the fixed-length context bottleneck

**Definition.** The **encoder** reads $\mathbf{x}=(x_1,\dots,x_S)$ into hidden states $h_j=f(x_j,h_{j-1})$ and never produces output words. The **decoder** is a conditional autoregressive language model generating $\mathbf{y}$ token by token. In the basic model the **context vector** is $c=h_S$ and
$$s_t=g(s_{t-1},y_{t-1},c),\quad p(y_t\mid y_{<t},\mathbf{x})=\operatorname{softmax}(W_os_t+b_o),$$
with $s_0=c$ and $W_o\in\mathbb{R}^{|V|\times d_h}$.

**Intuition.** One person reads and summarizes, the other writes from the summary.

**Purpose and significance.** It handles unaligned input and output lengths (translation, summarization).

**Detailed explanation.** The context $c\in\mathbb{R}^{d_h}$ has the same size for a 3-word and a 60-word sentence, so all information (words, order, rare names) must fit into $d_h$ numbers, and early words are the most likely to be overwritten. This **bottleneck** degrades long-sentence quality; attention (Section 2.7) is the fix. *(Supplementary)* A bidirectional encoder concatenates a left-to-right and a right-to-left state, $h_j=[\overrightarrow{h}_j;\overleftarrow{h}_j]$.

**Types and classifications.** Unidirectional or bidirectional encoder; context $=h_S$ or a function of all states.

**Formulation.** $p(\mathbf{y}\mid\mathbf{x})=\prod_{t=1}^{T+1}p(y_t\mid y_{<t},c)$. *Legend:* $T+1$ includes EOS. *Meaning:* everything known about the source flows through $c$. *Reasoning:* chain rule on the target. *Assumptions:* $c$ is sufficient (the bottleneck assumption). *Use:* translation. *Example:* Figure 3.

**Short example.** "Ich esse Brot" $\to$ states $h_1,h_2,h_3$, context $c=h_3$, output "I eat bread".

**Visual representation.**

```mermaid
flowchart LR
    X1["Ich"] --> E1["h1"]
    X2["esse"] --> E2["h2"]
    X3["Brot"] --> E3["h3"]
    E1 --> E2 --> E3
    E3 -->|"context c"| D1["s1"]
    B["BOS"] --> D1
    D1 --> O1["I"]
    D1 --> D2["s2"]
    O1 -.->|"input at next step"| D2
    D2 --> O2["eat"]
    D2 --> D3["s3"]
    D3 --> O3["bread"]
```

*Figure 3. Encoder-decoder translation: the only link between the halves is the context $c$. The dotted arrow is the decoder's own output fed back at inference (in training the true word is fed).*

**Practical relevance.** The pattern underlies translation, summarization, dialogue and speech recognition.

### 2.4 Sequence-to-sequence objective and token-level loss

**Definition.** With $y_0=\langle\text{BOS}\rangle$ and $y_{T+1}=\langle\text{EOS}\rangle$, training maximizes the log-likelihood of the correct output, i.e. minimizes the **token-level cross-entropy**
$$\mathcal{L}(\theta)=-\sum_{(\mathbf{x},\mathbf{y})\in\mathcal{D}}\sum_{t=1}^{T+1}\log p_\theta(y_t\mid y_{<t},\mathbf{x}).$$

**Intuition.** At each position the loss is how surprised the model is by the correct word.

**Purpose and significance.** It is the categorical negative log-likelihood of Module 1 applied to every position; EOS teaches when to stop.

**Detailed explanation.** Padding positions are **masked** so they do not contribute. The per-token loss $\mathcal{L}/N_{\text{tok}}$ makes different lengths comparable and its exponential is the **perplexity** $\text{PPL}=\exp(\mathcal{L}/N_{\text{tok}})$: the effective number of equally likely choices per token (lower is better).

**Types and classifications.** Token-level loss, sequence-level objectives (*supplementary*).

**Formulation.** *Legend:* $N_{\text{tok}}$ number of unmasked tokens. *Meaning:* mean surprise. *Reasoning:* MLE. *Assumptions:* teacher-forced prefixes. *Use:* training and evaluation. *Example:* probabilities $0.6,0.5,0.4,0.8$: total loss $2.343$, per token $0.586$, PPL $1.80$ (Section 5.1).

**Short example.** A sequence probability is a product that underflows for long outputs ($0.6^{40}=1.3\times10^{-9}$), so sum log-probabilities.

**Visual representation.**

| Step $t$ | Decoder input | Target | Loss term |
|:--|:--|:--|:--|
| 1 | BOS | I | $-\log p(\text{I})$ |
| 2 | I | eat | $-\log p(\text{eat})$ |
| 3 | eat | bread | $-\log p(\text{bread})$ |
| 4 | bread | EOS | $-\log p(\text{EOS})$ |

*The loss is the sum of one cross-entropy term per target position.*

**Practical relevance.** Perplexity is the standard intrinsic metric for language models.

### 2.5 Training versus inference and exposure bias

**Definition.** **Exposure bias** is the mismatch that arises because a decoder trained only on correct prefixes must at inference consume its own, possibly wrong, prefixes.

**Intuition.** A student never practised recovering from a mistake meets a mistake for the first time in the exam.

**Purpose and significance.** It explains why low training loss does not guarantee good generated text.

**Detailed explanation.**

| Aspect | Training | Inference |
|:--|:--|:--|
| Decoder input at $t$ | true $y_{t-1}$ | own prediction $\hat y_{t-1}$ |
| Output used | probability of the true token (loss) | chosen token (argmax or beam search) |
| Stopping | known length | EOS or maximum length |
| Errors | do not propagate through inputs | compound: one wrong word changes all later inputs |

Remedies *(supplementary)*: scheduled sampling, beam search, sequence-level training. If each step errs independently with rate $\epsilon$, the chance that the whole sequence is right is $(1-\epsilon)^T$.

**Types and classifications.** Greedy decoding (argmax per step) and beam search (keeps several hypotheses, Module 4.1).

**Formulation.** *Legend:* $\epsilon$ per-step error rate. *Meaning:* whole-sequence correctness $(1-\epsilon)^T$. *Reasoning:* independence of errors. *Assumptions:* simplistic. *Use:* intuition. *Example:* $\epsilon=0.05$: $0.774$ at $T=5$, $0.358$ at $T=20$, $0.077$ at $T=50$ (Section 5.1).

**Short example.** A translator that is right $95\%$ of the time per word produces a fully correct 50-word sentence only $8\%$ of the time.

**Visual representation.**

```mermaid
flowchart LR
    E["one early wrong word"] --> S["decoder in an unseen state"]
    S --> M["more errors"]
    M --> D["derailed output"]
```

*Errors compound at inference because later inputs depend on earlier outputs.*

**Practical relevance.** Beam search and sampling strategies are tuned to limit it.

### 2.6 Case study: machine translation and its evaluation

**Definition.** German to English translation: **source tokens** "Ich esse Brot", **target tokens** "I eat bread". Each language has a **vocabulary** (a fixed list of $|V|$ tokens mapped to ids and embeddings $E\in\mathbb{R}^{|V|\times d}$).

**Intuition.** Tokens are the model's alphabet; unseen words are a problem for word-level vocabularies (sub-word units such as byte-pair encoding reduce it, *supplementary*).

**Purpose and significance.** It exercises encoding, decoding, the loss and evaluation together.

**Detailed explanation.** Decoding cost: encoder $O(Sd_h^2)$, decoder $O(Td_h^2)$, output layer $O(T|V|d_h)$ which usually dominates (for $|V|=32{,}000$, $d_h=512$: $1.6\times10^7$ multiply-adds per generated token). *Evaluation (supplementary).* **BLEU** $=\text{BP}\cdot\exp(\sum_nw_n\log p_n)$ with clipped $n$-gram precisions and brevity penalty $\text{BP}=\min(1,e^{1-r/c})$ ($c$ candidate length, $r$ reference length). Perplexity measures prediction of references, not the quality of generated text; BLEU rewards surface overlap and misses valid paraphrases.

**Types and classifications.** Word-level versus sub-word vocabularies; automatic (BLEU, learned metrics) versus human adequacy and fluency judgements.

**Formulation.** *Legend:* $p_n$ clipped $n$-gram precision. *Meaning:* overlap with references. *Reasoning:* credit each candidate $n$-gram at most as often as it appears in a reference. *Assumptions:* references cover valid translations. *Use:* comparing systems. *Example:* candidate "the the the", reference "the cat": $p_1=1/3$; with $c=6$, $r=8$ the brevity penalty is $0.717$ (Section 5.1).

**Short example.** See the loss table in Section 2.4.

**Visual representation.**

```mermaid
flowchart LR
    S["Source sentence"] --> TK["Tokenize + embed"]
    TK --> EN["Encoder"]
    EN --> DE["Decoder (beam search)"]
    DE --> OUT["Target sentence"]
    OUT --> BL["Compare with references: BLEU"]
```

*The translation pipeline and where evaluation enters.*

**Practical relevance.** Machine translation is the canonical sequence-to-sequence application.

### 2.7 Attention: query, key, value, scores and context

**Definition.** Attention computes a different context vector at every output step as a weighted average of all encoder states. For decoder step $t$ and source position $j$: score $e_{tj}=\operatorname{score}(q_t,k_j)$; weights $\alpha_{tj}=\dfrac{\exp(e_{tj})}{\sum_{k}\exp(e_{tk})}$; context $c_t=\sum_j\alpha_{tj}v_j$.

**Intuition.** A soft lookup in a table: the **query** (what we want, the decoder state) is compared with each **key** (a description of position $j$) and the matching **values** (the content) are blended. When producing "eat" look at "esse"; for "bread" look at "Brot".

**Purpose and significance.** It removes the fixed-vector bottleneck and gives every encoder state a short gradient path.

**Detailed explanation.** In the basic model keys and values are both the encoder state, $k_j=v_j=h_j$ (the Transformer learns separate projections, *supplementary*). The context is combined with the decoder state, e.g. $\tilde s_t=\tanh(W_c[c_t;s_t])$ and $p(y_t)=\operatorname{softmax}(W_o\tilde s_t)$.

**Types and classifications.**

| Variant | Score | Parameters | Remarks |
|:--|:--|:--|:--|
| Additive (Bahdanau) | $v_a^\top\tanh(W_qq+W_kk)$ | $W_q,W_k,v_a$ | small feed-forward net; query and key sizes may differ |
| Dot-product (Luong) | $q^\top k$ | none | cheapest; equal dimensions |
| General (Luong) | $q^\top Wk$ | $W$ | learned bilinear |
| Scaled dot-product | $q^\top k/\sqrt{d_k}$ | none | Transformer standard |

*Why scale.* For independent zero-mean unit-variance components $\operatorname{Var}(q^\top k)=d_k$; large scores saturate the softmax and its gradients vanish. In the Bahdanau form the query is $s_{t-1}$ and $c_t$ enters the state update; in the Luong form the query is $s_t$ and $c_t$ is used for the output.

**Formulation.** *Legend:* $\alpha_{tj}\ge0$, $\sum_j\alpha_{tj}=1$. *Meaning:* normalized relevance of source word $j$ at step $t$. *Reasoning:* a differentiable, soft version of table lookup. *Assumptions:* relevance is measurable by the score function. *Use:* translation and more. *Example:* $h_1=(1,0)$, $h_2=(0,1)$, $h_3=(1,1)$, $s=(2,1)$: scores $(2,1,3)$, $\alpha=(0.2447,0.0900,0.6652)$, $c=(0.910,0.755)$; scaled by $1/\sqrt2$ the weights flatten to $(0.284,0.140,0.576)$ (Section 5.2).

**Short example.** Dividing the scores by a temperature $\tau$ sharpens ($\tau<1$) or flattens ($\tau>1$) the weights.

**Visual representation.**

```mermaid
flowchart LR
    H["Encoder states h1..hS<br/>keys and values"] --> SC["Scores<br/>e_tj = score of q_t and h_j"]
    Q["Query q_t<br/>decoder state"] --> SC
    SC --> SM["softmax over source<br/>positions gives alpha_tj"]
    SM --> CT["Context c_t<br/>weighted sum of h_j"]
    H --> CT
    CT --> OUT["Combine with s_t<br/>then softmax over vocabulary"]
    Q --> OUT
```

*Figure 4. One decoder step with attention. The middle softmax runs over source positions, the last over the vocabulary: two different softmaxes.*

**Practical relevance.** Attention is the core operation of the Transformer (Module 4.5).

### 2.8 Benefits and limitations of attention

**Definition.** The properties that follow from letting the decoder read all encoder states.

**Intuition.** Reading the source again instead of working from memory.

**Purpose and significance.** Knowing them guards against over-interpretation.

**Detailed explanation.** *Benefits:* no fixed bottleneck, long sentences handled, a soft **alignment** that can be inspected, a short gradient path to every encoder state, few extra parameters. *Limitations:* cost $O(ST)$ time and memory; the softmax always spreads weight summing to 1 even when nothing is relevant; with a recurrent encoder the source is still processed sequentially.

> **Interpretation caution.** A high attention weight shows where the model *looked*, not necessarily *why* it predicted a word. Weights can often be changed substantially without changing the prediction, and different patterns can yield the same output, so attention maps are useful visual evidence but not automatically a causal explanation.

**Types and classifications.** Global attention (all positions) and local attention (a window) *(supplementary)*.

**Formulation.** Cost: scores $O(Sd)$ per step, $O(STd)$ over an output of length $T$, memory $O(ST)$. *Legend:* $d$ state size. *Meaning:* extra work over a single context vector. *Reasoning:* one dot product per source-target pair. *Assumptions:* dot-product scores. *Use:* budgeting. *Example:* $S=20$, $T=25$, $d=64$: $500$ scores, $32{,}000$ multiply-adds (Section 5.2).

**Short example.** If all scores are equal the weights are uniform and $c_t$ is the plain average of the states.

**Visual representation.**

| | Plain encoder-decoder | With attention |
|:--|:--|:--|
| Source information to decoder | one vector $c$ | all states, re-weighted each step |
| Long sentences | degrade | handled |
| Extra cost | none | $O(STd)$ |
| Inspectability | none | alignment weights (use with care) |

*What attention adds and what it costs.*

**Practical relevance.** Alignment plots are common in translation analysis; treat them as clues.

### 2.9 Why basic RNNs fail: vanishing and exploding gradients

**Definition.** Training an RNN uses **backpropagation through time (BPTT)**: unroll the network, compute $L=\sum_tL_t$ and backpropagate through the unrolled graph, summing the gradients of the shared weights over time. The gradient of a late state with respect to an early one is a product of Jacobians.

**Intuition.** Multiplying many numbers below $1$ gives almost zero (the signal from the distant past disappears), above $1$ gives an explosion.

**Purpose and significance.** It explains why RNNs cannot learn dependencies spanning many steps.

**Detailed explanation.** With $h_t=\tanh(a_t)$, $a_t=W_{hh}h_{t-1}+W_{xh}x_t+b_h$: $\dfrac{\partial h_t}{\partial h_{t-1}}=\operatorname{diag}(1-h_t^2)W_{hh}$ and
$$\frac{\partial h_T}{\partial h_k}=\prod_{t=k+1}^T\operatorname{diag}(1-h_t^2)W_{hh},\qquad\Big\|\frac{\partial h_T}{\partial h_k}\Big\|\le(\gamma\sigma_{\max})^{T-k},$$
with $\gamma=\max|1-h_t^2|\le1$ and $\sigma_{\max}$ the largest singular value of $W_{hh}$. If $\gamma\sigma_{\max}<1$ the gradient vanishes ($0.9^{50}=0.0052$), if large it can explode ($1.1^{50}=117$). **Gradient clipping** repairs explosion: if $\|g\|>\tau$ use $g\tau/\|g\|$ (for $g=(30,40)$, $\tau=5$: $(3,4)$). Vanishing needs an architectural change.

**Types and classifications.** Vanishing, exploding; remedies: clipping, careful initialization, gated cells, residual connections.

**Formulation.** *Legend:* $\gamma,\sigma_{\max}$ as above. *Meaning:* upper bound on how much a distant state influences the present. *Reasoning:* submultiplicativity of norms. *Assumptions:* worst-case alignment (an upper bound). *Use:* diagnosing long-range failure. *Example:* Section 5.1 prints the measured Jacobian norms.

**Short example.** A dependency 50 steps back contributes about $0.5\%$ of its signal when the factor is $0.9$.

**Visual representation.**

```mermaid
flowchart LR
    L["Loss at step T"] --> J1["x Jacobian"]
    J1 --> J2["x Jacobian"]
    J2 --> J3["... T-k factors ..."]
    J3 --> K["Gradient at step k"]
```

*The gradient reaching an early step passes through one Jacobian per intervening step.*

**Practical relevance.** Clipping is standard in RNN training; truncated BPTT limits memory.

### 2.10 The LSTM: cell state, hidden state, gates

**Definition.** The **Long Short-Term Memory** cell keeps a long-term **cell state** $c_t$ and an exposed **hidden state** $h_t$, controlled by three sigmoid gates. With $[h_{t-1};x_t]$ the concatenation:
$$\begin{aligned}f_t&=\sigma(W_f[h_{t-1};x_t]+b_f)&&\text{forget gate}\\i_t&=\sigma(W_i[h_{t-1};x_t]+b_i)&&\text{input gate}\\g_t&=\tanh(W_g[h_{t-1};x_t]+b_g)&&\text{candidate}\\o_t&=\sigma(W_o[h_{t-1};x_t]+b_o)&&\text{output gate}\\c_t&=f_t\odot c_{t-1}+i_t\odot g_t&&\text{cell update}\\h_t&=o_t\odot\tanh(c_t)&&\text{hidden output}\end{aligned}$$

**Intuition.** A notebook with controlled erase ($f$), write ($i$ with the candidate $g$) and read ($o$) operations; the notebook itself ($c$) is updated additively.

**Purpose and significance.** The additive update gives gradients a path without repeated matrix multiplication and squashing, reducing vanishing.

**Detailed explanation.** Each $W_\bullet\in\mathbb{R}^{d_h\times(d_h+d_x)}$. Parameter roles: $W_f,b_f$ learn what to **keep** ($f\approx1$ keeps, $f\approx0$ erases; initializing $b_f\approx1$ makes the cell remember by default, *supplementary*); $W_i,b_i$ how much new content to admit; $W_g,b_g$ the new candidate content (range $-1$ to $1$); $W_o,b_o$ which parts of memory to expose. In code the four matrices are stacked into one $4d_h\times(d_h+d_x)$ matrix. Time and weights per step: $O(4d_h(d_h+d_x))$.

**Types and classifications.** LSTM, GRU and the vanilla RNN (Section 2.11).

**Formulation.** *Legend:* $\sigma$ sigmoid, $\odot$ element-wise product. *Meaning:* gated memory. *Reasoning:* $\partial c_t/\partial c_{t-1}\approx\operatorname{diag}(f_t)$ with no weight matrix or $\tanh'$ factor. *Assumptions:* gate saturation behaves as learned. *Use:* long dependencies. *Example:* $d_h=d_x=1$, $h_{t-1}=0.5$, $c_{t-1}=0.4$, $x_t=1$ gives $f=0.690,i=0.657,g=0.762,o=0.721$, $c_t=0.776$, $h_t=0.469$ (Section 5.3).

**Short example.** A forget gate of $0.9$ keeps $0.9^{20}=0.122$ of a memory after $20$ steps, one of $0.99$ keeps $0.818$ (Section 5.1).

**Visual representation.**

```mermaid
flowchart LR
    IN["inputs: h(t-1) and x_t"] --> FG["forget gate f_t"]
    IN --> IG["input gate i_t"]
    IN --> GG["candidate g_t"]
    IN --> OG["output gate o_t"]
    CP["c(t-1)"] --> M1(("mult"))
    FG --> M1
    IG --> M2(("mult"))
    GG --> M2
    M1 --> AD(("add"))
    M2 --> AD
    AD --> CN["c_t"]
    CN --> TH["tanh"]
    TH --> M3(("mult"))
    OG --> M3
    M3 --> HN["h_t"]
```

*Figure 5. One LSTM step. The path $c_{t-1}\to c_t$ passes through one multiplication by $f_t$ and one addition.*

**Practical relevance.** LSTMs power classification from $h_T$ (sentiment), language-model generation, tagging, speech recognition and time-series forecasting, and serve as encoder and decoder in seq2seq models.

### 2.11 BPTT for LSTMs, truncation and the GRU *(supplementary)*

**Definition.** BPTT unrolls the cell over $T$ steps; **truncated BPTT** backpropagates only through the last $k$ steps while carrying the state forward. The **GRU** merges cell and hidden state with two gates: $z_t=\sigma(W_z[h_{t-1};x_t])$ (update), $r_t=\sigma(W_r[h_{t-1};x_t])$ (reset), $\tilde h_t=\tanh(W[r_t\odot h_{t-1};x_t])$, $h_t=(1-z_t)\odot h_{t-1}+z_t\odot\tilde h_t$.

**Intuition.** The GRU interpolates between the old state and a new candidate, again an additive path.

**Purpose and significance.** Memory for BPTT grows as $O(Td_h)$ because every step's activations are stored; truncation caps it. The GRU is a cheaper gated alternative.

**Detailed explanation.** The LSTM path derivative is $\partial c_T/\partial c_k\approx\prod_{t=k+1}^T\operatorname{diag}(f_t)$ (the "constant error carousel"). Vanishing is **reduced, not eliminated** (a product of gates below 1 still decays) and exploding gradients can still occur, so clipping is still used.

**Types and classifications.**

| Aspect | Vanilla RNN | LSTM | GRU |
|:--|:--|:--|:--|
| Memory | $h_t$ only | $c_t$ and $h_t$ | $h_t$ only |
| Gates | none | 3 | 2 |
| Weight blocks | 1 | 4 | 3 |
| Parameters, $d_x=128$, $d_h=256$ | $98{,}560$ | $394{,}240$ | $295{,}680$ |
| Long-range dependencies | poor | good | good, often similar |
| Cost per step | lowest | highest | in between |

**Formulation.** Parameter count $k[d_h(d_x+d_h)+d_h]$ with $k=1,4,3$. *Legend:* $k$ weight blocks. *Meaning:* total weights and biases. *Reasoning:* one block per gate or candidate. *Assumptions:* one layer. *Use:* sizing. *Example:* the table above (verified in Section 5.3).

**Short example.** An LSTM layer is exactly four times the size of a vanilla RNN layer of the same dimensions.

**Visual representation.**

```mermaid
flowchart LR
    T["T steps of activations stored"] --> F["full BPTT: memory O(T d)"]
    T --> TR["truncated BPTT: last k steps only"]
```

*Truncation trades some long-range gradient signal for bounded memory.*

**Practical relevance.** Long documents are trained with truncated BPTT; GRUs are common when parameters or latency matter.

### 2.12 Memory networks

**Definition.** A **memory network** stores each fact in a separate slot of an external memory and learns to **read** the relevant slots for a query. The original model has four parts: **I** (input representation), **G** (generalization, i.e. writing), **O** (output, reading relevant memories) and **R** (response). In the end-to-end version with sentences $x_1..x_N$ and query $q$: keys $m_i=Ax_i$, values $c_i=Cx_i$, query $u=Bq$, addressing $p_i=\operatorname{softmax}_i(u^\top m_i)$, read $o=\sum_ip_ic_i$, response $\hat a=\operatorname{softmax}(W(o+u))$.

**Intuition.** A filing cabinet of facts instead of one crowded notepad; a content-based lookup finds the folder.

**Purpose and significance.** An RNN compresses everything into $d_h$ numbers; a memory network's capacity grows with the number of slots $N$.

**Detailed explanation.** *Writing* appends to the next free slot. *Addressing* is content-based (the same mechanism as attention: query, keys, values, softmax, weighted sum, with memory slots as the "source positions"). *Multi-hop reasoning:* some questions need a chain of facts ("Mary picked up the apple. Mary went to the garden." $\to$ "Where is the apple?"). A hop is one read and the output refines the query:
$$u^{k+1}=u^k+o^k,\quad o^k=\sum_ip_i^kc_i^k,\quad p_i^k=\operatorname{softmax}_i\big((u^k)^\top m_i^k\big),\quad\hat a=\operatorname{softmax}(Wu^{K+1}).$$
Typical systems use 1 to 3 hops with shared or tied embeddings.

**Types and classifications.** Strongly supervised (supporting facts given) versus end-to-end; applications: question answering (bAbI tasks) and conversation modelling (store earlier turns and database facts) with time information and position encoding *(supplementary)*.

**Formulation.** *Legend:* $A,B,C$ embedding matrices, $N$ slots, $K$ hops. *Meaning:* repeated soft lookups. *Reasoning:* each read adds retrieved content to the query. *Assumptions:* facts fit in slots; the hop count is fixed. *Use:* QA over stories. *Example:* two hops on three slots: slot-3 weight rises from $0.665$ to $0.833$ (Section 5.3).

**Short example.** Hop 1 finds "Mary picked up the apple" and adds "Mary" to the query; hop 2 finds "Mary went to the garden".

**Visual representation.**

```mermaid
flowchart LR
    S["Sentences x1..xN"] --> KM["Key memory<br/>m_i = A x_i"]
    S --> VM["Value memory<br/>c_i = C x_i"]
    Q["Question q"] --> U["Query u = B q"]
    U --> P["Slot weights p_i<br/>softmax of u dot m_i"]
    KM --> P
    P --> O["Read o<br/>sum of p_i c_i"]
    VM --> O
    O --> U2["Next query u + o"]
    U --> U2
    U2 -->|"repeat for K hops"| P
    U2 --> A["Answer: softmax of W(u + o)"]
```

*Figure 6. End-to-end memory network. The loop from "Next query" back to the slot weights is the multi-hop mechanism.*

**Practical relevance.** Retrieval of individual facts from a long context, the idea behind retrieval-augmented systems *(supplementary)*.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 From the RNN to attention: what each step fixes

An RNN shares weights over time but compresses the past into one vector and passes gradients through repeated multiplication. The encoder-decoder uses it for unaligned tasks but adds a single-vector bottleneck. Attention reads all encoder states, removing the bottleneck and shortening gradient paths. The LSTM changes the memory update itself to be additive. Memory networks make memory explicit and growing.

### 3.2 Why teacher forcing is correct yet mismatched

Teacher forcing maximizes the exact likelihood $\prod_tp(y_t\mid y_{<t},\mathbf{x})$ evaluated on true prefixes, which is the right MLE objective. The mismatch is only in the *distribution of prefixes* seen at inference.

### 3.3 What the attention weights do to gradients

Each encoder state affects the loss twice: through the weighted sum (weight $\alpha_j$) and through its own score. The result is a gradient that concentrates on the attended source word (Section 6.1), bypassing the recurrence along the source.

### 3.4 The LSTM as learned memory management

The forget gate chooses how long a component lives, the input gate and candidate what to store, and the output gate what is visible. Because the cell path is additive, the network can carry a component unchanged for $\gtrsim100$ steps if $f\approx1$ (Section 5.1: $0.99^{100}=0.366$) and still erase it by setting $f\approx0$.

### 3.5 Boundary conditions and special cases

All-equal attention scores give uniform weights; a very large score gives a one-hot lookup; $T=1$ turns seq2seq into classification; with all gates $=1$ the LSTM becomes a pure accumulator; with one slot a memory network reduces to a single-vector read.

---

## 4. Mathematical Foundations and Derivations

### 4.1 Chain-rule factorization and the seq2seq loss

*Statement.* $p(\mathbf{y}\mid\mathbf{x})=\prod_{t=1}^{T+1}p(y_t\mid y_{<t},\mathbf{x})$ (an identity, by repeated use of the product rule). The negative log gives the loss of Section 2.4, a sum over positions; masked padding contributes zero.

### 4.2 Perplexity

$\text{PPL}=\exp(-\frac1N\sum\log p_t)=(\prod p_t)^{-1/N}$, the inverse geometric mean of the token probabilities. For $p=(0.6,0.5,0.4,0.8)$: $0.096^{-1/4}=1.80$. If the model assigns uniform probability $1/V$ to every token, PPL $=V$, which gives the "effective number of choices" reading.

### 4.3 Softmax-attention gradient

From $\alpha_j=e^{e_j}/\sum_ke^{e_k}$: $\partial\alpha_j/\partial e_k=\alpha_j(\delta_{jk}-\alpha_k)$. For an upstream gradient $\bar\alpha_j=\partial L/\partial\alpha_j$:
$$\frac{\partial L}{\partial e_k}=\sum_j\bar\alpha_j\alpha_j(\delta_{jk}-\alpha_k)=\alpha_k\Big(\bar\alpha_k-\sum_j\alpha_j\bar\alpha_j\Big).$$

### 4.4 Variance of the dot product

For independent $q_i,k_i$ with mean $0$, variance $1$: $\mathbb{E}[q_ik_i]=0$, $\operatorname{Var}(q_ik_i)=\mathbb{E}[q_i^2]\mathbb{E}[k_i^2]=1$, so $\operatorname{Var}(q^\top k)=d_k$ and $\operatorname{Var}(q^\top k/\sqrt{d_k})=1$.

### 4.5 RNN gradient bound

$\|\operatorname{diag}(1-h_t^2)W_{hh}\|_2\le\gamma\sigma_{\max}$ by submultiplicativity, so the product of $T-k$ factors has norm $\le(\gamma\sigma_{\max})^{T-k}$. *Worked check:* $\gamma\sigma_{\max}=0.9$, $T-k=50$: $0.0052$; $1.1$: $117$ (the bound; the measured values in Section 5.1 are smaller because $\tanh'<1$ and the bound is worst-case).

### 4.6 The LSTM cell-path derivative

$c_t=f_t\odot c_{t-1}+i_t\odot g_t$, hence $\partial c_t/\partial c_{t-1}=\operatorname{diag}(f_t)$ plus terms through $f_t,i_t,g_t$ (which depend on $h_{t-1}$ and thus on $c_{t-1}$). Dropping the smaller indirect terms, $\partial c_T/\partial c_k\approx\prod_{t=k+1}^T\operatorname{diag}(f_t)$: no weight matrix, no squashing derivative.

### 4.7 Backprop through attention and the output layer

For $L=-\log\operatorname{softmax}(Wc)_y$ with $c=\sum_j\alpha_jh_j$ and $e_j=h_j^\top s$: $\partial L/\partial z=p-\mathbf{y}$; $\partial L/\partial c=W^\top(p-\mathbf{y})$; $\partial L/\partial\alpha_j=h_j^\top\partial L/\partial c$; $\partial L/\partial e$ from 4.3; $\partial L/\partial s=\sum_j(\partial L/\partial e_j)h_j$; and $\partial L/\partial h_j=\alpha_j\,\partial L/\partial c+(\partial L/\partial e_j)s$. Section 6.1 evaluates all of these.

---

## 5. Executable Models (Python)

### 5.1 Perplexity, exposure bias, BLEU pieces and gradient flow

**Pseudocode.**

```text
PPL <- exp(mean of -log p_t)
whole-sequence correctness <- (1 - eps)^T
clipped unigram precision, brevity penalty min(1, exp(1 - r/c))
RNN: J <- product of diag(1 - h^2) W   for T steps; report ||J||
   (W = scale * orthogonal matrix, so every singular value = scale)
LSTM forget gates: f^T;   clipping: g <- g min(1, tau / ||g||)
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

# --- perplexity and sequence probability (teacher forcing)
p = np.array([0.6, 0.5, 0.4, 0.8])
nll = -np.log(p)
print("p(y|x) %.3f  total %.3f  per-token %.3f  PPL %.3f"
      % (p.prod(), nll.sum(), nll.mean(), np.exp(nll.mean())))
print("0.6^40 = %.2e   sum of logs = %.2f"
      % (0.6 ** 40, 40 * np.log(0.6)))

# --- exposure bias: per-step error rate eps, free running
eps = 0.05
for T in (5, 20, 50):
    print("T %2d  teacher-forced step acc %.2f  whole-sequence "
          "correct %.3f" % (T, 1 - eps, (1 - eps) ** T))

# --- clipped n-gram precision and brevity penalty (BLEU pieces)
def clipped_p1(cand, ref):
    from collections import Counter
    cc, rc = Counter(cand), Counter(ref)
    return sum(min(n, rc[w]) for w, n in cc.items()) / len(cand)
print("'the the the' vs 'the cat': p1 = %.3f"
      % clipped_p1("the the the".split(), "the cat".split()))
c, r = 6, 8
print("brevity penalty c=6, r=8: %.3f" % min(1, np.exp(1 - r / c)))

# --- RNN gradient norm ||dh_T/dh_0|| vs spectral norm of W_hh
rng = np.random.default_rng(0)
d = 16
def rnn_grad(scale, T):
    Q, _ = np.linalg.qr(rng.normal(size=(d, d)))
    W = scale * Q              # every singular value = scale
    h = rng.normal(size=d) * 0.5
    J = np.eye(d)
    for _ in range(T):
        h = np.tanh(W @ h + 0.1 * rng.normal(size=d))
        J = np.diag(1 - h ** 2) @ W @ J
    return np.linalg.norm(J, 2)
for sc in (0.9, 1.1, 2.0):
    print("sigma(W)=%.1f  T=10: %.2e  T=50: %.2e"
          % (sc, rnn_grad(sc, 10), rnn_grad(sc, 50)))

# --- direct LSTM path: product of forget gates
for f in (0.9, 0.99):
    print("forget %.2f  f^20 = %.3f  f^100 = %.3f"
          % (f, f ** 20, f ** 100))

# --- gradient clipping
g = np.array([30., 40.]); tau = 5.0
print("clipped", g * min(1, tau / np.linalg.norm(g)))
```

*Output:*

```text
p(y|x) 0.096  total 2.343  per-token 0.586  PPL 1.797
0.6^40 = 1.34e-09   sum of logs = -20.43
T  5  teacher-forced step acc 0.95  whole-sequence correct 0.774
T 20  teacher-forced step acc 0.95  whole-sequence correct 0.358
T 50  teacher-forced step acc 0.95  whole-sequence correct 0.077
'the the the' vs 'the cat': p1 = 0.333
brevity penalty c=6, r=8: 0.717
sigma(W)=0.9  T=10: 2.61e-01  T=50: 1.01e-03
sigma(W)=1.1  T=10: 1.02e+00  T=50: 6.79e-01
sigma(W)=2.0  T=10: 2.04e+01  T=50: 6.55e+02
forget 0.90  f^20 = 0.122  f^100 = 0.000
forget 0.99  f^20 = 0.818  f^100 = 0.366
clipped [3. 4.]
```

**Reading the output.** The probabilities $0.6,0.5,0.4,0.8$ give $p=0.096$, total loss $2.343$, $0.586$ per token and perplexity $1.797$. The probability $0.6^{40}=1.34\times10^{-9}$ equals $e^{-20.43}$. With a $5\%$ per-step error a whole 50-token output is correct only $7.7\%$ of the time. Clipped precision for "the the the" is $0.333$ and the brevity penalty $0.717$. For the RNN with all singular values $0.9$ the Jacobian norm falls from $0.26$ to $10^{-3}$ between $T=10$ and $T=50$ (vanishing); with $\sigma=2$ it grows from $20$ to $655$ (exploding); with $\sigma=1.1$ the norm stays near $1$ because $\tanh'<1$ offsets the gain, a reminder that the bound is only an upper bound. A forget gate of $0.9$ retains $0.122$ after $20$ steps while $0.99$ retains $0.818$. Clipping $(30,40)$ gives $(3,4)$.

**Complexity.** $O(T\,d^3)$ for the Jacobian products in the experiment. **Edge cases:** the Jacobian results depend on the random seed and weights; the whole-sequence formula assumes independent errors.

### 5.2 Attention: forward, scaling, backward and cost

**Pseudocode.**

```text
e_j <- h_j . s;  alpha <- softmax(e);  c <- sum_j alpha_j h_j
repeat with e / sqrt(d);  and with scores / tau
estimate Var(q.k) and the mean largest weight, raw vs scaled
forward then backward (output layer, weighted sum, softmax,
    scores) for s = (-1, 2); compare dL/ds with finite differences
dL/dh_j <- alpha_j dL/dc + dL/de_j * s
additive-attention parameter count and cost S*T*d
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

def softmax(z):
    e = np.exp(z - z.max()); return e / e.sum()

H = np.array([[1., 0.], [0., 1.], [1., 1.]])
s = np.array([2., 1.])
for scale in (False, True):
    e = H @ s / (np.sqrt(2) if scale else 1)
    a = softmax(e)
    print("scaled" if scale else "plain ", "alpha", a,
          "context", a @ H)

# --- temperature: sharper or flatter attention
for tau in (0.5, 1.0, 2.0, 5.0):
    print("scores/tau, tau=%.1f" % tau, softmax(H @ s / tau))

# --- why divide by sqrt(d_k): score variance and saturation
rng = np.random.default_rng(4)
for dk in (4, 64, 1024):
    q = rng.normal(size=(2000, dk)); k = rng.normal(size=(2000, dk))
    sc = (q * k).sum(1)
    mx = [softmax(rng.normal(size=(8, dk)) @ rng.normal(size=dk)
                  ).max() for _ in range(300)]
    mxs = [softmax(rng.normal(size=(8, dk)) @ rng.normal(size=dk)
                   / np.sqrt(dk)).max() for _ in range(300)]
    print("dk %4d var(q.k) %7.1f  mean max-weight raw %.2f "
          "scaled %.2f" % (dk, sc.var(), np.mean(mx), np.mean(mxs)))

# --- worked example: attention forward and backward
Hh = np.array([[1., 0.], [0., 1.], [1., 1.]])
W = np.array([[1., -1.], [-1., 2.], [1., 0.5]])
y = np.array([0., 1., 0.])
def loss(s):
    c = softmax(Hh @ s) @ Hh
    return -np.log(softmax(W @ c)[1])
s = np.array([-1., 2.])
al = softmax(Hh @ s); c = al @ Hh; p = softmax(W @ c)
print("alpha", al, " c", c)
print("p", p, " L %.4f" % loss(s))
dc = W.T @ (p - y); da = Hh @ dc
de = al * (da - al @ da); ds = Hh.T @ de
fd = np.array([(loss(s + d) - loss(s - d)) / 2e-6
               for d in np.eye(2) * 1e-6])
print("dL/dc", dc, " dL/dalpha", da)
print("dL/de", de)
print("dL/ds", ds, " finite diff", fd)
dh = np.array([al[j] * dc + de[j] * s for j in range(3)])
print("norms of dL/dh_j:", np.linalg.norm(dh, axis=1))

# --- additive attention parameters and cost
dq = dk = 8; da_ = 16
print("additive params:", da_ * dq + da_ * dk + da_)
S, T, d = 20, 25, 64
print("scores", S * T, " score cost", S * T * d, "mult-adds")
```

*Output:*

```text
plain  alpha [0.2447 0.09   0.6652] context [0.91   0.7553]
scaled alpha [0.284 0.14  0.576] context [0.86  0.716]
scores/tau, tau=0.5 [0.1173 0.0159 0.8668]
scores/tau, tau=1.0 [0.2447 0.09   0.6652]
scores/tau, tau=2.0 [0.3072 0.1863 0.5065]
scores/tau, tau=5.0 [0.3289 0.2693 0.4018]
dk    4 var(q.k)     4.2  mean max-weight raw 0.51 scaled 0.33
dk   64 var(q.k)    63.9  mean max-weight raw 0.89 scaled 0.36
dk 1024 var(q.k)   994.5  mean max-weight raw 0.97 scaled 0.36
alpha [0.0351 0.7054 0.2595]  c [0.2946 0.9649]
p [0.0654 0.6563 0.2783]  L 0.4211
dL/dc [ 0.6874 -0.6137]  dL/dalpha [ 0.6874 -0.6137  0.0737]
dL/de [ 0.0378 -0.1581  0.1202]
dL/ds [ 0.1581 -0.0378]  finite diff [ 0.1581 -0.0378]
norms of dL/dh_j: [0.0558 0.9871 0.0999]
additive params: 272
scores 500  score cost 32000 mult-adds
```

**Reading the output.** For $s=(2,1)$ the weights are $(0.2447,0.0900,0.6652)$ and the context $(0.910,0.755)$; scaling by $1/\sqrt2$ flattens them to $(0.284,0.140,0.576)$. Temperature $0.5$ concentrates $0.867$ on the last position, temperature $5$ gives near-uniform weights. The variance of $q^\top k$ equals $d_k$ ($4.2$, $63.9$, $994.5$ for $d_k=4,64,1024$); unscaled, the largest weight approaches one ($0.97$ at $d_k=1024$) while scaled it stays near $0.36$. For the worked example the loss is $0.4211$ and the analytic gradient $(0.1581,-0.0378)$ equals the finite difference. The gradient flowing to $h_2$ (the attended state) has norm $0.987$, against $0.056$ for $h_1$. The additive-attention layer has $272$ parameters and $S=20$, $T=25$ costs $500$ scores.

**Complexity.** $O(Sd)$ per decoder step. **Edge cases:** with all scores equal, $\alpha$ is uniform; subtracting the maximum keeps the softmax stable.

### 5.3 The LSTM cell, parameter counts, long-range Jacobians and memory hops

**Pseudocode.**

```text
z <- W [h; x] + b;  f,i,o <- sigmoid;  g <- tanh
c <- f * c_prev + i * g;  h <- o * tanh(c)
parameter count k (d_h (d_x + d_h) + d_h), k = 1, 3, 4
||dh_T/dh_0|| by finite differences for a tanh RNN and an LSTM
    (forget bias 0 and 2), T = 40, d_h = 8
memory network: p <- softmax(M u); o <- p C; u <- u + o; 2 hops
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)
sig = lambda z: 1 / (1 + np.exp(-z))

# --- one LSTM step (d_h = d_x = 1)
def step(x, h, c, W, b):
    d = h.size
    z = W @ np.concatenate([h, x]) + b
    f, i = sig(z[:d]), sig(z[d:2*d])
    g, o = np.tanh(z[2*d:3*d]), sig(z[3*d:])
    c2 = f * c + i * g
    return o * np.tanh(c2), c2, (f, i, g, o)
W = np.array([[.6, .4], [.3, .5], [.2, .9], [.1, .7]])
b = np.array([.1, 0., 0., .2])
h1, c1, gt = step(np.array([1.]), np.array([.5]), np.array([.4]),
                  W, b)
print("f,i,g,o =", np.round(np.concatenate(gt), 3))
print("c %.3f  h %.3f" % (c1[0], h1[0]))

# --- parameter counts
dx, dh = 128, 256
for name, k in (("RNN", 1), ("GRU", 3), ("LSTM", 4)):
    print(name, k * (dh * (dx + dh) + dh))

# --- Jacobian norm ||dh_T/dh_0||: tanh RNN vs LSTM (finite diff)
rng = np.random.default_rng(1)
d = 8; T = 40
Wr = rng.normal(size=(d, d)) / np.sqrt(d) * 1.0
Ur = rng.normal(size=(d, d)) * 0.3
X = rng.normal(size=(T, d))
def rnn(h0):
    h = h0
    for t in range(T):
        h = np.tanh(Wr @ h + Ur @ X[t])
    return h
WL = rng.normal(size=(4 * d, 2 * d)) / np.sqrt(2 * d)
def lstm(h0, fb):
    h, c = h0, np.zeros(d)
    bb = np.zeros(4 * d); bb[:d] = fb
    for t in range(T):
        z = WL @ np.concatenate([h, X[t]]) + bb
        f, i = sig(z[:d]), sig(z[d:2*d])
        g, o = np.tanh(z[2*d:3*d]), sig(z[3*d:])
        c = f * c + i * g
        h = o * np.tanh(c)
    return h
def jac_norm(fn, h0):
    J = np.zeros((d, d)); e = 1e-6
    for k in range(d):
        dd = np.zeros(d); dd[k] = e
        J[:, k] = (fn(h0 + dd) - fn(h0 - dd)) / (2 * e)
    return np.linalg.norm(J, 2)
h0 = np.zeros(d)
print("tanh RNN        ||dh_T/dh_0|| = %.2e" % jac_norm(rnn, h0))
for fb in (0.0, 2.0):
    print("LSTM forget bias %.0f  ||dh_T/dh_0|| = %.2e"
          % (fb, jac_norm(lambda h: lstm(h, fb), h0)))

# --- memory network: two hops
m = np.array([[1., 0.], [0., 1.], [1., 1.]])
cv = np.array([[2., 0.], [0., 2.], [1., 1.]])
def softmax(z):
    e = np.exp(z - z.max()); return e / e.sum()
u = np.array([1., 2.])
for hop in (1, 2):
    p = softmax(m @ u); o = p @ cv; u = u + o
    print("hop", hop, "p", p)
    print("    o", o, "next query", u)
```

*Output:*

```text
f,i,g,o = [0.69  0.657 0.762 0.721]
c 0.776  h 0.469
RNN 98560
GRU 295680
LSTM 394240
tanh RNN        ||dh_T/dh_0|| = 1.28e-10
LSTM forget bias 0  ||dh_T/dh_0|| = 4.83e-09
LSTM forget bias 2  ||dh_T/dh_0|| = 1.25e-01
hop 1 p [0.09   0.2447 0.6652]
    o [0.8453 1.1547] next query [1.8453 3.1547]
hop 2 p [0.0355 0.1316 0.8329]
    o [0.9039 1.0961] next query [2.7492 4.2508]
```

**Reading the output.** The gates are $f=0.690$, $i=0.657$, $g=0.762$, $o=0.721$, giving $c_t=0.776$ and $h_t=0.469$. The parameter counts are $98{,}560$ (RNN), $295{,}680$ (GRU) and $394{,}240$ (LSTM). Over $T=40$ steps the Jacobian norm of the tanh RNN is $1.3\times10^{-10}$, that of the LSTM with forget bias $0$ is $4.8\times10^{-9}$ (still vanishing) and with forget bias $2$ it is $0.125$: a gate that keeps memory by default preserves the gradient by about nine orders of magnitude (these random-weight numbers are illustrative, not a general law). In the memory network the weight on slot 3 rises from $0.665$ in hop 1 to $0.833$ in hop 2, and the query grows from $(1,2)$ to $(2.749,4.251)$.

**Complexity.** LSTM step $O(4d_h(d_h+d_x))$, memory hop $O(Nd)$. **Edge cases:** an LSTM with forget bias $0$ is not protected against vanishing at initialization; results depend on the seed.

---

## 6. Worked Examples and Problem Solving

### 6.1 Attention in a translator: forward and backward pass

**Problem.** A German-to-English translator uses dot-product attention. The source "Ich esse Brot" has encoder states $h_1=(1,0)$, $h_2=(0,1)$, $h_3=(1,1)$; the target vocabulary is (I, eat, bread). The decoder is about to produce the second target word with state $s=(-1,2)$. The output layer uses only the context, $z=Wc$, with $W=\begin{bmatrix}1&-1\\-1&2\\1&0.5\end{bmatrix}$ (rows I, eat, bread). The correct word is "eat". (a) Attention weights. (b) Context. (c) Output distribution and loss. (d) $\partial L/\partial s$ with a numerical check. (e) The gradient reaching $h_2$. (f) Complexity.

**Approach.** Forward pass of Section 2.7, then the chain rule backwards through each step (Section 4.7).

**(a)** Scores $e=(-1,2,1)$; $\exp=(0.3679,7.3891,2.7183)$ with sum $10.4753$; $\alpha=(0.0351,0.7054,0.2595)$. The state is most aligned with $h_2$ ("esse"), as desired.

**(b)** $c=0.0351(1,0)+0.7054(0,1)+0.2595(1,1)=(0.2946,0.9649)$.

**(c)** $z=Wc=(-0.6703,\ 1.6351,\ 0.7771)$; $p=(0.0654,0.6563,0.2783)$; $L=-\ln0.6563=0.4211$.

**(d)** $\partial L/\partial z=p-\mathbf{y}=(0.0654,-0.3437,0.2783)$. $\partial L/\partial c=W^\top(p-\mathbf{y})=(0.6874,-0.6137)$. $\partial L/\partial\alpha_j=h_j\cdot\partial L/\partial c=(0.6874,-0.6137,0.0737)$. With $\sum_j\alpha_j\bar\alpha_j=-0.3897$: $\partial L/\partial e_k=\alpha_k(\bar\alpha_k+0.3897)=(0.0378,-0.1581,0.1202)$. Then $\partial L/\partial s=\sum_j(\partial L/\partial e_j)h_j=(0.1581,-0.0378)$. A central finite difference gives the same (Section 5.2).

**(e)** $\partial L/\partial h_j=\alpha_j\,\partial L/\partial c+(\partial L/\partial e_j)s$. For $h_2$: $0.7054(0.6874,-0.6137)-0.1581(-1,2)=(0.6429,-0.7490)$, norm $0.987$, against $0.056$ for $h_1$. Most of the learning signal flows directly to the attended word, bypassing the recurrence over source positions.

**(f)** One step: scores $O(Sd)$, softmax $O(S)$, context $O(Sd)$, output layer $O(|V|d)$; a target of length $T$ costs $O(STd+T|V|d)$ time and $O(ST)$ memory; backward costs the same order.

**Interpretation.** $\partial L/\partial e_2<0$: raising the score of "esse" lowers the loss, so training will make the decoder attend to it even more.

### 6.2 Loss, perplexity and a 40-token output

**Problem.** A teacher-forced decoder gives the four target tokens (the, cat, sat, EOS) probabilities $0.6,0.5,0.4,0.8$. Find the sequence probability, mean loss and perplexity, and say why a 40-token output needs logs.

**Solution.** $p=0.6\cdot0.5\cdot0.4\cdot0.8=0.096$; losses $0.511,0.693,0.916,0.223$ sum to $2.343$, mean $0.586$, PPL $e^{0.586}=1.80$ $(=0.096^{-1/4})$. For $40$ tokens at $0.6$ each, $0.6^{40}=1.3\times10^{-9}$: products underflow quickly, so add log-probabilities. *Interpretation:* the model is as uncertain as a fair choice among $1.8$ tokens per position.

### 6.3 One memory-network read with two hops

**Problem.** Keys $m=\{(1,0),(0,1),(1,1)\}$, values $c=\{(2,0),(0,2),(1,1)\}$, query $u^1=(1,2)$. Compute two hops.

**Solution.** Hop 1: scores $(1,2,3)$, $p=(0.0900,0.2447,0.6652)$, $o=(0.8453,1.1547)$, $u^2=(1.8453,3.1547)$. Hop 2: scores $(1.845,3.155,5.0)$, $p=(0.0355,0.1316,0.8329)$, $o=(0.9039,1.0961)$, $u^3=(2.7492,4.2508)$. The second hop is more focused on slot 3 ($0.665\to0.833$) because the first read enriched the query. Cost $O(KNd)$.

---

## 7. Comparative Analysis

### 7.1 RNN, LSTM, GRU

See the table in Section 2.11. The fundamental difference is how memory is updated: multiplicatively through $W_{hh}$ and $\tanh$ (RNN) versus additively through gates (LSTM, GRU), which is what preserves gradients.

### 7.2 Plain encoder-decoder versus attention

| | Plain | Attention |
|:--|:--|:--|
| Source representation | one vector $c$ | all states $h_1..h_S$ |
| Long sentences | degrade | good |
| Gradient path to early source words | through the whole encoder | direct |
| Extra cost | none | $O(STd)$ |
| Interpretability | none | alignment (with caution) |

### 7.3 RNN memory versus memory network

| Aspect | RNN or LSTM state | Memory network |
|:--|:--|:--|
| Memory form | one fixed vector, facts blended | $N$ separate slots |
| Capacity | fixed by $d_h$ | grows with $N$ |
| Reading | implicit through the recurrence | explicit, content-based |
| Write | overwrites | appends a slot |
| Multi-step reasoning | inside the state | several hops |
| Cost per read | $O(d_h^2)$ | $O(Nd)$ per hop |
| Interpretability | low | slot weights (with the attention caution) |

### 7.4 Additive versus dot-product attention

Additive scoring uses a small network (more parameters, handles unequal sizes); dot-product is parameter-free and fast but needs equal dimensions and scaling for large $d_k$.

---

## 8. Real-World Applications and Case Studies

**Machine translation.** Encoder-decoder with attention was the standard before Transformers; beam search and BLEU for decoding and evaluation.

**Language modelling and text generation.** LSTMs trained with teacher forcing and perplexity monitoring.

**Speech recognition and time series.** LSTM encoders over audio frames or sensor streams.

**Question answering and dialogue.** Memory networks store earlier turns or knowledge-base facts and read them with multiple hops.

**Complete scenario.** A support chatbot: tokenize the conversation, encode it (LSTM or attention encoder), store the last 200 messages as memory slots, retrieve relevant slots with a query built from the current question, decode the reply with beam search, train with teacher forcing and masked token cross-entropy, clip gradients, and monitor validation perplexity.

**Limitations.** Sequential computation limits RNN speed; memory-network reads grow linearly with memory; attention maps are not explanations; exposure bias persists.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Attention weights are not an explanation, and the two softmaxes must not be confused. $\alpha_{tj}$ is a distribution over *source positions* (one distribution per output step), while the output probabilities are over the *vocabulary*. A large weight shows where the model looked, not that the word caused the output.

> **Watch Out:** In an LSTM the cell state $c_t$ and hidden state $h_t=o_t\odot\tanh(c_t)$ are different things, and the "forget gate" is a *keep* factor ($f\approx1$ means remember). LSTMs reduce but do not remove vanishing gradients and do not prevent exploding ones, so clipping is still used (Section 5.3: forget bias $0$ still vanishes).

> **Watch Out:** Training and inference use different decoder inputs. Teacher forcing feeds the true previous token, so a low training loss does not guarantee good generated text (exposure bias).

> **Watch Out:** Perplexity is $\exp$ of the *per-token mean* loss, not of the summed loss; padding must be masked; and sequence probabilities are products that underflow, so sum log-probabilities.

> **Watch Out:** Forgetting the scaling in dot-product attention. Without $1/\sqrt{d_k}$ the score variance grows with $d_k$ and the softmax saturates (largest weight $0.97$ at $d_k=1024$ versus $0.36$ scaled) with tiny gradients.

> **Watch Out:** Treating the vanishing-gradient bound as an equality. $(\gamma\sigma_{\max})^{T-k}$ is an upper bound; with $\sigma=1.1$ the measured Jacobian stayed near $1$ because $\tanh'<1$. Conversely, a small bound ($<1$) does imply vanishing.

> **Watch Out:** Confusing a memory network with an RNN state, or assuming it can forget. Its default write appends slots; capacity grows with $N$ but so does read cost, and the number of hops is fixed in advance.

---

## 10. Exam-Oriented Questions and Solved Problems

(The worked examples of Section 6 are also model answers.)

### Q1 (LSTM forward pass)

An LSTM cell has $d_h=d_x=1$. Gate weights on $(h_{t-1},x_t)$ and biases: forget $(0.6,0.4)$, $b_f=0.1$; input $(0.3,0.5)$, $b_i=0$; candidate $(0.2,0.9)$, $b_g=0$; output $(0.1,0.7)$, $b_o=0.2$. With $h_{t-1}=0.5$, $c_{t-1}=0.4$, $x_t=1$ compute $f_t,i_t,g_t,o_t,c_t,h_t$, the direct dependence of $c_t$ on $c_{t-1}$, and the parameter count of an LSTM layer with $d_x=128$, $d_h=256$.

**Solution.** Pre-activations: forget $0.6(0.5)+0.4(1)+0.1=0.80$, $f=\sigma(0.80)=0.690$; input $0.3(0.5)+0.5=0.65$, $i=0.657$; candidate $0.2(0.5)+0.9=1.00$, $g=\tanh1=0.762$; output $0.1(0.5)+0.7+0.2=0.95$, $o=0.721$. $c_t=0.690(0.4)+0.657(0.762)=0.276+0.500=0.776$; $h_t=0.721\tanh(0.776)=0.721(0.651)=0.469$. $\partial c_t/\partial c_{t-1}\approx f_t=0.69$: $69\%$ of the old memory survives; over $10$ steps $0.69^{10}=0.025$, whereas a learned gate of $0.9$ would keep $0.9^{10}=0.35$. Parameters: $4[d_h(d_h+d_x)+d_h]=4[256\cdot384+256]=394{,}240$, four times the $98{,}560$ of a vanilla RNN layer.

### Q2 (loss, perplexity, teacher forcing)

A decoder gives the correct tokens of "the cat sat EOS" probabilities $0.6,0.5,0.4,0.8$. (a) $p(\mathbf{y}\mid\mathbf{x})$, total and per-token cross-entropy, perplexity. (b) Probability of a 40-token output with $0.6$ per token, and why logs. (c) Which statement about teacher forcing is correct: (i) it feeds the model's own predictions during training; (ii) it feeds the ground-truth previous token as decoder input during training, which stabilizes training but creates a train/test mismatch; (iii) it is applied at inference to reduce errors; (iv) it removes the need for an end-of-sequence token?

**Solution.** (a) $0.096$; losses $0.511,0.693,0.916,0.223$, total $2.343$, per token $0.586$, PPL $1.80$ (equal to $0.096^{-1/4}$). (b) $0.6^{40}\approx1.3\times10^{-9}$; sum log-probabilities instead of multiplying to avoid underflow; a tiny value is expected and does not mean a bad output, which is why per-token perplexity is used for comparison. (c) (ii). (i) describes free running; (iii) is wrong because truth is unavailable at inference; (iv) is wrong because EOS is still needed to learn to stop.

### Q3 (memory network, two hops)

Keys $m_1=(1,0)$, $m_2=(0,1)$, $m_3=(1,1)$, values $c_1=(2,0)$, $c_2=(0,2)$, $c_3=(1,1)$, query $u^1=(1,2)$. Compute two hops with $u^{k+1}=u^k+o^k$ and describe the second hop.

**Solution.** Section 6.3: hop 1 $p=(0.0900,0.2447,0.6652)$, $o^1=(0.8453,1.1547)$, $u^2=(1.8453,3.1547)$; hop 2 $p=(0.0355,0.1316,0.8329)$, $o^2=(0.9039,1.0961)$, $u^3=(2.7492,4.2508)$. The weight on slot 3 rises from $0.665$ to $0.833$: the first read enriched the query so the second is more focused, the "refine the query using what was found" mechanism. The answer is $\operatorname{softmax}(Wu^3)$; cost $O(KNd)$ with $K=2$, $N=3$.

### Q4 (attention numbers)

Three source states $h_1=(1,0)$, $h_2=(0,1)$, $h_3=(1,1)$ and query $s=(2,1)$. Compute the dot-product weights and context, then the scaled version, and explain the effect of scaling.

**Solution.** Scores $(2,1,3)$; $\exp=(7.389,2.718,20.086)$, sum $30.193$; $\alpha=(0.2447,0.0900,0.6652)$; $c=0.2447(1,0)+0.0900(0,1)+0.6652(1,1)=(0.910,0.755)$. Scaled by $1/\sqrt2$: scores $(1.414,0.707,2.121)$, $\alpha=(0.284,0.140,0.576)$, $c=(0.860,0.716)$. Scaling lowers the score spread and so flattens the distribution; its purpose is to keep the softmax from saturating when $d_k$ is large (Section 4.4).

---

## 11. Independent Practice Questions

1. Encoder states are $h_1=(1,2)$, $h_2=(0,1)$, $h_3=(2,0)$ and the decoder query is $s=(1,1)$. (a) Compute the dot-product attention weights and context vector, and the same quantities with $1/\sqrt{d}$ scaling, and explain the difference. (b) For the additive score $v_a^\top\tanh(W_qs+W_kh_j)$ state the shapes of all parameters when the attention size is $d_a=4$ and every vector has dimension 2, and the number of parameters. (c) A source of $S=30$ words is translated into $T=35$ words: how many alignment scores are computed in total, and how does this compare with a plain encoder-decoder? (d) Derive $\partial L/\partial e_k$ for the softmax step from the Jacobian $\partial\alpha_j/\partial e_k$.

2. A vanilla RNN uses $h_t=\tanh(wh_{t-1}+ux_t)$ with the scalar weight $w=0.8$, and the average value of $1-h_t^2$ is $0.5$. (a) Estimate the factor by which the gradient $\partial h_T/\partial h_0$ is scaled after $T=10$ and $T=30$ steps. (b) An LSTM learns forget gates of $0.95$ along the cell path: estimate $\partial c_T/\partial c_0$ for the same $T$ and compare. (c) Explain with the cell-update equation why the LSTM path avoids the repeated multiplication by $W_{hh}$ and by the derivative of $\tanh$. (d) Describe what gradient clipping does, give the clipped gradient for $g=(6,8)$ and $\tau=5$, and say which of the two problems (vanishing or exploding) it solves.

3. A customer-support assistant must answer questions using the last 200 messages of a chat. (a) Compare an LSTM that reads the chat with an end-to-end memory network that stores each message in a slot, with respect to capacity, how the relevant message is found, the cost of answering one question, and interpretability. (b) For the chat "My order number is 4521. ... It was delivered on Monday. ... The package was damaged. What is my order number?" and for a second question that needs two facts, explain how many hops are needed and what each hop retrieves. (c) Give two limitations of the memory network for this task and one change that would address each.

4. A decoder assigns the probabilities $0.5,0.25,0.5,0.125,0.25$ to the five tokens of a reference translation under teacher forcing. (a) Compute the sequence probability, the per-token cross-entropy in nats and the perplexity. (b) A candidate translation is "the cat sat on mat" and the reference is "the cat is on the mat". Compute the clipped unigram precision $p_1$, the clipped bigram precision $p_2$, the brevity penalty and the BLEU score with $N=2$ and equal weights. (c) Explain why high BLEU does not guarantee a correct translation and why low perplexity does not guarantee fluent generated text.

5. A GRU cell has $d_h=d_x=1$ with $z_t=\sigma(0.5h_{t-1}+0.5x_t)$, $r_t=\sigma(1.0h_{t-1}-0.5x_t)$ and $\tilde h_t=\tanh(0.8\,r_th_{t-1}+0.6x_t)$, $h_t=(1-z_t)h_{t-1}+z_t\tilde h_t$. For $h_{t-1}=0.4$ and $x_t=1$ compute $z_t$, $r_t$, $\tilde h_t$ and $h_t$. Then explain which gate plays the role of the LSTM forget gate and how the additive form helps gradient flow.

---

## 12. Quick Revision Sheet

### Foundations and encoder-decoder

| Item | Key fact |
|:--|:--|
| RNN | $h_t=\tanh(W_{xh}x_t+W_{hh}h_{t-1}+b)$, shared weights, sequential, $O(Td_h(d_x+d_h))$ |
| Autoregressive | $p(\mathbf{y})=\prod_tp(y_t\mid y_{<t})$ |
| Seq2seq | $p(\mathbf{y}\mid\mathbf{x})=\prod_tp(y_t\mid y_{<t},c)$; $c=h_S$; $s_t=g(s_{t-1},y_{t-1},c)$ |
| Loss | $-\sum_t\log p(y_t\mid y_{<t},\mathbf{x})$, mask padding; $\text{PPL}=\exp(\text{mean per-token loss})$ |
| Teacher forcing | true $y_{t-1}$ in training; own prediction at inference; mismatch = exposure bias |
| Bottleneck | fixed $c\in\mathbb{R}^{d_h}$ for any length |
| Decoding | greedy argmax; beam search (Module 4.1); output layer $O(|V|d_h)$ per token |
| BLEU | clipped $n$-gram precision, brevity penalty $\min(1,e^{1-r/c})$ |

### Attention

| Item | Key fact |
|:--|:--|
| Steps | $e_{tj}=\text{score}(q_t,k_j)\to\alpha_{tj}=\text{softmax}_j\to c_t=\sum_j\alpha_{tj}v_j$ |
| Scores | dot $q^\top k$; scaled $q^\top k/\sqrt{d_k}$; general $q^\top Wk$; additive $v_a^\top\tanh(W_qq+W_kk)$ |
| Scaling | $\operatorname{Var}(q^\top k)=d_k$; scale to avoid saturation |
| Softmax gradient | $\partial L/\partial e_k=\alpha_k(\bar\alpha_k-\sum_j\alpha_j\bar\alpha_j)$ |
| Cost | $O(STd)$ time, $O(ST)$ memory |
| Caution | weights show where the model looked, not causation |

### LSTM

| Item | Key fact |
|:--|:--|
| RNN gradient | $\prod\operatorname{diag}(1-h^2)W_{hh}$, norm $\le(\gamma\sigma_{\max})^{T-k}$; vanishes or explodes |
| Gates | $f,i,o=\sigma(W[h_{t-1};x_t]+b)$; $g=\tanh(\cdot)$ |
| Updates | $c_t=f_t\odot c_{t-1}+i_t\odot g_t$; $h_t=o_t\odot\tanh(c_t)$ |
| Gradient path | $\partial c_t/\partial c_{t-1}\approx f_t$; reduces, not removes, vanishing |
| Clipping | $g\leftarrow g\min(1,\tau/\|g\|)$ for explosion |
| Parameters | $k[d_h(d_x+d_h)+d_h]$, $k=1$ RNN, $3$ GRU, $4$ LSTM |
| BPTT | unroll, sum gradients, memory $O(T)$; truncate to last $k$ steps |
| GRU | $h_t=(1-z_t)h_{t-1}+z_t\tilde h_t$; update and reset gates |

### Memory networks

| Item | Key fact |
|:--|:--|
| Parts | input, generalization (write), output (read), response |
| One hop | $m_i=Ax_i$, $c_i=Cx_i$, $u=Bq$, $p_i=\text{softmax}(u^\top m_i)$, $o=\sum_ip_ic_i$, $\hat a=\text{softmax}(W(o+u))$ |
| Multi-hop | $u^{k+1}=u^k+o^k$; cost $O(KNd)$ |
| Vs RNN | separate slots, capacity grows with $N$; read cost linear in $N$, fixed hops, needs time features |

### Decision rules and traps

- Output length differs from input length: encoder-decoder; long inputs: add attention.
- Gradient vanishes over long ranges: gated cells; explodes: clip.
- Retrieve individual facts from long context: memory network or attention over stored items.
- Long-sequence probabilities: add log-probabilities. Compare models by per-token perplexity.
- Two softmaxes in attention models: over source positions, then over the vocabulary.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Module 1 (chain rule, cross-entropy, gradients, log-sum-exp); Module 2 (sequence labelling with HMM/CRF as the non-neural comparison).

**Where this leads.**

| Later topic | Connection |
|:--|:--|
| Module 4.1 | sequence-to-sequence generation: beam search, conversation models |
| Module 4.5 | Transformers: attention without recurrence, separate Q/K/V projections |
| Module 5 | learned representations and embeddings of tokens |

**Suggested reading.**

- S. Hochreiter and J. Schmidhuber, "Long Short-Term Memory", *Neural Computation*, 1997.
- I. Sutskever, O. Vinyals, Q. Le, "Sequence to Sequence Learning with Neural Networks", NeurIPS 2014.
- D. Bahdanau, K. Cho, Y. Bengio, "Neural Machine Translation by Jointly Learning to Align and Translate", ICLR 2015; M.-T. Luong et al., "Effective Approaches to Attention-based Neural Machine Translation", EMNLP 2015.
- J. Weston, S. Chopra, A. Bordes, "Memory Networks", ICLR 2015; S. Sukhbaatar et al., "End-To-End Memory Networks", NeurIPS 2015.
- S. Jain and B. Wallace, "Attention is not Explanation", NAACL 2019 (supplementary).
- I. Goodfellow, Y. Bengio, A. Courville, *Deep Learning*, Chapter 10.
