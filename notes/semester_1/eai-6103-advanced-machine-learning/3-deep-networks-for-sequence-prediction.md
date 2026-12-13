# Deep Networks for Sequence Prediction

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** Reading a sentence, you keep a running mental summary of what you have seen so far, and that summary shapes how you understand the next word. A **recurrent network** does exactly this with a vector of numbers. To translate, one network first *reads* the whole sentence (the **encoder**) and a second network then *writes* the translation word by word (the **decoder**). Squeezing a long sentence into one summary vector loses detail, so **attention** lets the writer glance back at the exact source words it needs. An **LSTM** keeps its summary in a notebook with controlled "erase" and "write" operations, so old information is not washed out. A **memory network** goes one step further and keeps a filing cabinet of facts that it can look things up in.

**Notation.** $x_t$ is the input at step $t$ and $y_t$ the output, $h_t$ is the encoder (or RNN) hidden state, $s_t$ the decoder hidden state, $d_h$ the hidden size, $S$ the source length, $T$ the target length, $|V|$ the vocabulary size. Parts marked *(Supplementary)* are supporting context beyond the listed syllabus bullets.

```mermaid
flowchart LR
    R["RNN<br/>shared weights over time"] --> ED["Encoder-decoder<br/>variable-length input to output"]
    ED -->|"fixed-vector bottleneck"| AT["Attention<br/>look back at all source states"]
    R -->|"vanishing gradients"| LS["LSTM<br/>gated additive memory"]
    R -->|"small fixed hidden state"| MN["Memory networks<br/>explicit addressable memory"]
```

*Figure 1. Map of the module. Each later model fixes a specific weakness of the one it points from.*

---

## 3.1 Sequence Modelling Foundations

### 3.1.1 Sequential data and variable-length problems

**Sequential data** are ordered observations where position carries meaning and neighbours are statistically dependent: words in a sentence, audio frames, sensor readings, DNA bases, user clicks. "Dog bites man" and "man bites dog" contain the same words but have different meanings, so a model that discards order (such as a bag of words) cannot separate them.

- **Context:** the information from other positions that is needed to interpret position $t$ (a pronoun needs its antecedent, a verb form needs its subject).
- **Variable length:** sentences have different lengths $T$ and the input length $S$ may differ from the output length $T$. A model with one weight per position could not handle this, so we **share the same parameters at every time step**.

| Pattern | Input to output | Example |
|:--|:--|:--|
| Many-to-one | Sequence to a single label | Sentiment of a review |
| One-to-many | Single item to a sequence | Generating a caption or text from a prompt |
| Many-to-many, aligned | One output per input | POS tagging (Module 2) |
| Many-to-many, unaligned | Different lengths | Machine translation, summarization |

### 3.1.2 The recurrent neural network (RNN)

An RNN reads one element at a time and updates a hidden state that summarizes everything seen so far:

$$h_t=\tanh\big(W_{xh}x_t+W_{hh}h_{t-1}+b_h\big),\qquad o_t=W_{hy}h_t+b_y,\qquad p(y_t)=\operatorname{softmax}(o_t),$$

where $W_{xh}\in\mathbb{R}^{d_h\times d_x}$ and $W_{hh}\in\mathbb{R}^{d_h\times d_h}$ are weight matrices, $b_h$ is a bias, $h_0$ is an initial state (usually $\mathbf{0}$), and the softmax is taken over the vocabulary. The same $W_{xh},W_{hh},W_{hy}$ are used at every step, so the number of parameters does not depend on $T$.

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

*Figure 2. An RNN unrolled over three steps. The same weights are reused on every horizontal arrow.*

Figure 2 is the usual picture: the loop of the RNN is "unrolled" into a chain, which makes it clear that training is ordinary backpropagation through a very deep network whose layers share weights (Section 3.4). **Cost:** one step costs $O(d_h(d_x+d_h))$, a whole sequence $O(T\,d_h(d_x+d_h))$, and the steps must be computed **one after another**, so an RNN cannot be parallelized across time.

### 3.1.3 Autoregressive prediction and teacher forcing

By the chain rule of probability (Module 1), any sequence distribution factorizes exactly as

$$p(y_1,\dots,y_T)=\prod_{t=1}^{T}p\big(y_t\mid y_1,\dots,y_{t-1}\big).$$

A model that predicts each element from the previously produced ones is **autoregressive**. A language model is the pure case: the RNN state $h_{t-1}$ summarizes $y_{<t}$ and the output layer gives $p(y_t\mid y_{<t})$.

At training time we know the correct sequence, so there are two ways to choose the input at step $t$:

- **Teacher forcing:** feed the **ground-truth** previous token $y_{t-1}$. Each step receives a clean input, training is stable and fast, and the loss at every position can be computed from the known target.
- **Free running:** feed the model's **own** previous prediction $\hat y_{t-1}$. This is what must be done at inference, because the true outputs are not available.

### 3.1.4 Encoder and decoder roles

Many tasks map a source sequence $\mathbf{x}=(x_1,\dots,x_S)$ to a different target sequence $\mathbf{y}=(y_1,\dots,y_T)$.

- The **encoder** reads $\mathbf{x}$ and builds a representation (hidden states $h_1,\dots,h_S$). It never produces output words.
- The **decoder** is a conditional autoregressive language model: it generates $\mathbf{y}$ one token at a time, conditioned on the encoder's representation.

### 3.1.5 Sequence-to-sequence objective and token-level loss

Write $y_0=\langle\text{BOS}\rangle$ (begin) and $y_{T+1}=\langle\text{EOS}\rangle$ (end) so that the model learns when to stop. The model defines $p_\theta(\mathbf{y}\mid\mathbf{x})=\prod_{t=1}^{T+1}p_\theta(y_t\mid y_{<t},\mathbf{x})$. Training maximizes the log-likelihood of the correct output, which is the sum of **token-level cross-entropy** terms (the categorical NLL of Module 1):

$$\mathcal{L}(\theta)=-\sum_{(\mathbf{x},\mathbf{y})\in\mathcal{D}}\ \sum_{t=1}^{T+1}\log p_\theta\big(y_t\mid y_{<t},\mathbf{x}\big).$$

At each position the loss is $-\log$ of the probability that the model gave to the correct token. Padding positions (added to batch sentences of unequal length) are **masked out** so they do not contribute. Reporting the loss per token, $\frac{1}{N_{\text{tok}}}\mathcal{L}$, makes sentences of different lengths comparable, and its exponential is the **perplexity**, $\text{PPL}=\exp\big(\tfrac1{N_{\text{tok}}}\mathcal{L}\big)$: the effective number of equally likely choices per token (lower is better).

### 3.1.6 Training versus inference

| Aspect | Training | Inference |
|:--|:--|:--|
| Decoder input at step $t$ | Ground-truth $y_{t-1}$ (teacher forcing) | Own prediction $\hat y_{t-1}$ |
| Output used | Probability of the true token, for the loss | The chosen token (argmax or beam search) |
| Stopping | Known target length | Stops when $\langle\text{EOS}\rangle$ is produced or a maximum length is reached |
| Errors | Never propagate through the inputs | Can compound: one wrong word changes all later inputs |

*(Supplementary)* **Exposure bias.** Because the decoder only ever sees correct prefixes during training, it is never taught how to recover from its own mistakes, and at inference an early error pushes it into states it has not seen. Remedies include scheduled sampling (gradually replacing true inputs by the model's own predictions during training), beam search and sequence-level training objectives.

---

## 3.2 Encoder–Decoder Models

### 3.2.1 Encoder representation and decoder generation

**Encoder.** An RNN reads the source: $h_j=f(x_j,h_{j-1})$ for $j=1..S$. The final state summarizes the sentence and serves as the **context vector** $c=h_S$ (some models use a function of all states). *(Supplementary)* A **bidirectional** encoder runs a second RNN right to left and concatenates the two states, $h_j=[\overrightarrow{h}_j;\overleftarrow{h}_j]$, so that every state sees the whole sentence.

**Decoder.** Another RNN, initialized with the context ($s_0=c$), generates the target:

$$s_t=g\big(s_{t-1},\,y_{t-1},\,c\big),\qquad p\big(y_t\mid y_{<t},\mathbf{x}\big)=\operatorname{softmax}\big(W_os_t+b_o\big),$$

where $y_{t-1}$ enters as its word embedding, $g$ is the recurrent cell (an LSTM in practice, Section 3.4), and $W_o\in\mathbb{R}^{|V|\times d_h}$ maps the state to one score per vocabulary word.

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

*Figure 3. Encoder–decoder translation of "Ich esse Brot" into "I eat bread". The only link between the two halves is the context $c$. Dotted arrow: at inference the decoder's own output is fed back; during training the true word is fed instead.*

### 3.2.2 Conditional probability factorization

Because the whole target is conditioned on the source through $c$,

$$p(\mathbf{y}\mid\mathbf{x})=\prod_{t=1}^{T+1}p\big(y_t\mid y_{<t},c\big).$$

This is the chain rule applied to the target alone, with everything the model knows about the source passed through $c$. No independence assumption between target words is made, so the model can in principle represent any distribution over target sentences.

### 3.2.3 Fixed-length context bottleneck

The context $c\in\mathbb{R}^{d_h}$ has the **same size for a 3-word and a 60-word sentence**. All the information about the source (word identities, order, syntax, rare names) must fit into $d_h$ numbers, and the early words are the most likely to be overwritten by later ones. Translation quality of basic encoder–decoder models therefore falls as the source gets longer. *(Supplementary)* Reversing the source sentence or using larger states helps a little; the proper fix is attention (Section 3.3), which gives the decoder access to all $h_1,\dots,h_S$ instead of one vector.

### 3.2.4 Training and inference workflow

```text
TRAIN(batch of (x, y)):
    h <- ENCODE(x)                       # states h_1 .. h_S
    c <- h_S ;  s_0 <- c
    loss <- 0
    for t = 1 .. T+1:
        s_t <- DECODER-CELL(s_{t-1}, y_{t-1}, c)   # true y_{t-1}
        p_t <- softmax(W_o s_t + b_o)
        loss <- loss - log p_t[y_t]
    backpropagate loss through decoder and encoder; update theta

GREEDY-DECODE(x):                        # inference
    c <- ENCODE(x)[S] ;  s <- c ;  y_prev <- BOS
    repeat up to MAX_LEN times:
        s <- DECODER-CELL(s, y_prev, c)
        y_prev <- argmax( softmax(W_o s + b_o) )
        output y_prev ; stop if y_prev = EOS
```

*Cost.* Encoder $O(S\,d_h^2)$, decoder $O(T\,d_h^2)$, plus the output layer $O(T\,\lvert V\rvert\,d_h)$, which usually dominates: for $|V|=32{,}000$ and $d_h=512$ the output layer needs $32{,}000\cdot512\approx1.6\times10^7$ multiply-adds *per generated token*. Greedy decoding chooses the single best token at each step and cannot undo a bad choice; **beam search** keeps several candidate sequences and is treated in Module 4.1.

### 3.2.5 Case study: machine translation

German to English. The **source tokens** are "Ich esse Brot"; the **target tokens** are "I eat bread". Each language has its own **vocabulary** (a fixed list of $|V|$ tokens, typically words or sub-word pieces, mapped to integer ids and to embeddings $E\in\mathbb{R}^{|V|\times d}$). Training with teacher forcing sees:

| Step $t$ | Decoder input $y_{t-1}$ | Target $y_t$ | Model must output |
|:--|:--|:--|:--|
| 1 | $\langle\text{BOS}\rangle$ | I | high probability on "I" |
| 2 | I | eat | high probability on "eat" |
| 3 | eat | bread | high probability on "bread" |
| 4 | bread | $\langle\text{EOS}\rangle$ | high probability on "end" |

The loss is the sum of the four negative log-probabilities. At inference the second column is replaced by the previous *prediction*. Words outside the vocabulary are a problem for word-level models; *(Supplementary)* sub-word units (such as byte-pair encoding) reduce it.

### 3.2.6 Evaluation of translation *(Supplementary)*

- **Perplexity** (Section 3.1.5) measures how well the model predicts reference translations, not how good its generated text is.
- **BLEU** compares the generated sentence with reference translations using clipped $n$-gram precisions $p_n$ (each candidate $n$-gram is credited at most as many times as it occurs in a reference) and a **brevity penalty**: $\text{BLEU}=\text{BP}\cdot\exp\big(\sum_{n=1}^{N}w_n\log p_n\big)$ with $\text{BP}=\min\big(1,e^{1-r/c}\big)$, where $c$ is the candidate length and $r$ the reference length. For the candidate "the the the" and the reference "the cat", the clipped unigram precision is $1/3$, not $3/3$, because "the" occurs once in the reference.
- Limits: BLEU rewards surface overlap and misses valid paraphrases. Human judgement of adequacy and fluency, or learned metrics, are used as well.

---

## 3.3 Attention Models

### 3.3.1 Motivation

Instead of forcing the decoder to rely on a single vector $c$, let it compute a **different context vector $c_t$ at every output step**, as a weighted average of *all* encoder states, with weights that say "which source words matter right now". When producing "eat" the decoder should look mostly at "esse"; when producing "bread" it should look at "Brot". The decoder therefore no longer needs the encoder to compress the sentence perfectly, and gradients can reach every encoder state through a short path.

### 3.3.2 Query, key and value

Attention is a **soft lookup** in a table, like finding a book in a library.

- The **query** $q_t$ is what we are looking for (here the decoder state).
- Each source position $j$ has a **key** $k_j$, a description that the query is compared with to decide how relevant the position is.
- Each position also has a **value** $v_j$, the content that is actually retrieved.

A dictionary returns one value for an exactly matching key; attention returns a **blend** of all values, weighted by how well each key matches. In the basic encoder–decoder both key and value are simply the encoder state, $k_j=v_j=h_j$. *(Supplementary)* The Transformer (Module 4.5) learns separate projections for the three roles.

### 3.3.3 Alignment scores, normalization and the context vector

For decoder step $t$ and source position $j$:

1. **Alignment score** (unnormalized relevance): $e_{tj}=\operatorname{score}(q_t,k_j)$.
2. **Normalization** with a softmax over the source positions: $\alpha_{tj}=\dfrac{\exp(e_{tj})}{\sum_{k=1}^{S}\exp(e_{tk})}$, so that $\alpha_{tj}\ge0$ and $\sum_j\alpha_{tj}=1$.
3. **Context vector** (weighted sum): $c_t=\sum_{j=1}^{S}\alpha_{tj}\,v_j$.
4. **Use** $c_t$ together with the decoder state to predict the word, for example $\tilde s_t=\tanh\big(W_c[c_t;s_t]\big)$ and $p(y_t\mid\cdot)=\operatorname{softmax}(W_o\tilde s_t)$.

```mermaid
flowchart LR
    H["Encoder states h1..hS<br/>keys and values"] --> SC["Scores<br/>e_tj = score of q_t and h_j"]
    Q["Query q_t<br/>decoder state"] --> SC
    SC --> SM["softmax over source<br/>positions j gives alpha_tj"]
    SM --> CT["Context c_t<br/>weighted sum of h_j"]
    H --> CT
    CT --> OUT["Combine with s_t<br/>then softmax over vocabulary"]
    Q --> OUT
```

*Figure 4. One decoder step with attention. The softmax in the middle runs over source positions; the softmax at the end runs over the vocabulary. They are different softmaxes.*

### 3.3.4 Additive and dot-product attention

| Variant | Score function | Parameters | Remarks |
|:--|:--|:--|:--|
| **Additive** (Bahdanau) | $v_a^\top\tanh\big(W_qq+W_kk\big)$ | $W_q,W_k,v_a$ | Small feed-forward net; works when query and key sizes differ; slower |
| **Dot-product** (Luong) | $q^\top k$ | none | Cheapest; needs equal dimensions |
| **General** (Luong) | $q^\top Wk$ | $W$ | Learned bilinear compatibility |
| **Scaled dot-product** | $q^\top k/\sqrt{d_k}$ | none | Standard in Transformers |

*Why the scaling.* If the components of $q$ and $k$ are independent with mean $0$ and variance $1$, then $q^\top k=\sum_{i=1}^{d_k}q_ik_i$ has mean $0$ and variance $d_k$. For large $d_k$ the scores are large, the softmax becomes almost one-hot and its gradients vanish. Dividing by $\sqrt{d_k}$ restores unit variance.

*Where the query comes from.* In the Bahdanau form the query is the previous decoder state $s_{t-1}$ and $c_t$ is fed into the RNN update $s_t=g(s_{t-1},y_{t-1},c_t)$; in the Luong form the query is the current state $s_t$ and $c_t$ is used only for the output layer.

### 3.3.5 Step-by-step numerical example

Three source positions with encoder states $h_1=(1,0)$, $h_2=(0,1)$, $h_3=(1,1)$ and decoder query $s=(2,1)$ (dot-product attention, keys equal values).

1. **Scores:** $e_1=2\cdot1+1\cdot0=2$, $e_2=0+1=1$, $e_3=2+1=3$.
2. **Exponentials:** $e^2=7.389$, $e^1=2.718$, $e^3=20.086$, sum $=30.193$.
3. **Weights:** $\alpha=(0.2447,\ 0.0900,\ 0.6652)$, which sum to 1.
4. **Context:** $c=0.2447\,(1,0)+0.0900\,(0,1)+0.6652\,(1,1)=(0.910,\ 0.755)$.

The query points most strongly along $h_3$, which receives two thirds of the weight. With the scaling $1/\sqrt{d}=1/\sqrt2$ the scores become $(1.414,0.707,2.121)$ and the weights flatten to $(0.284,0.140,0.576)$.

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

def softmax(z):
    e = np.exp(z - z.max())          # shift for numerical stability
    return e / e.sum()

def attention(s, H, scale=False):
    """s: query (d,), H: states (S, d), keys = values."""
    e = H @ s                    # one score per position
    if scale:
        e = e / np.sqrt(H.shape[1])
    alpha = softmax(e)           # weights over positions
    return alpha, alpha @ H      # weights, context vector

H = np.array([[1., 0.], [0., 1.], [1., 1.]])
s = np.array([2., 1.])
print(attention(s, H))
# alpha = [0.2447 0.09 0.6652], c = [0.91 0.7553]
print(attention(s, H, scale=True))
# alpha = [0.284 0.14 0.576],  c = [0.86 0.716]
```

*Cost.* One decoder step costs $O(S\,d)$ for scores and context. Over a whole output of length $T$ this is $O(S\,T\,d)$ time and $O(ST)$ memory for the weights, versus no extra cost for a single fixed context vector. Edge cases: with all scores equal the weights are uniform ($1/S$ each) and $c$ is the average of the states; a very large score makes the weights almost one-hot.

**Gradient of the softmax step** (needed for backpropagation). From $\partial\alpha_j/\partial e_k=\alpha_j(\delta_{jk}-\alpha_k)$, a gradient $\partial L/\partial\alpha_j=\bar\alpha_j$ passes back to the scores as

$$\frac{\partial L}{\partial e_k}=\alpha_k\Big(\bar\alpha_k-\sum_j\alpha_j\bar\alpha_j\Big).$$

This is used in the worked example below.

### 3.3.6 Benefits and limitations

**Benefits.** It removes the fixed-vector bottleneck and handles long sentences; it provides a soft **alignment** between target and source words that can be inspected; every encoder state receives a direct gradient from the loss (a short path, which helps training); it needs very few extra parameters.

**Limitations.** Cost grows as $O(ST)$; the softmax always spreads weight that sums to 1 even when nothing in the source is relevant; plain attention over a recurrent encoder still processes the source sequentially.

> **Interpretation caution.** A high attention weight shows where the model *looked*, not necessarily *why* it predicted a word. Studies have found that attention weights can often be changed substantially without changing the prediction, and that different weight patterns can give the same output. Attention maps are therefore useful visual evidence, but they must not automatically be treated as a causal explanation of the model's decision.

---

## 3.4 Long Short-Term Memory (LSTM)

### 3.4.1 Why basic RNNs fail on long-range dependencies

Training an RNN uses **backpropagation through time (BPTT)**: unroll the network (Figure 2), compute the loss $L=\sum_tL_t$, and backpropagate through the unrolled graph, adding up the gradients of the shared weights over all time steps. The gradient of a late loss with respect to an early state is a product of Jacobians. With $h_t=\tanh(a_t)$ and $a_t=W_{hh}h_{t-1}+W_{xh}x_t+b_h$,

$$\frac{\partial h_t}{\partial h_{t-1}}=\operatorname{diag}\big(1-h_t^2\big)\,W_{hh}\quad\Longrightarrow\quad\frac{\partial h_T}{\partial h_k}=\prod_{t=k+1}^{T}\operatorname{diag}\big(1-h_t^2\big)\,W_{hh}.$$

Let $\gamma=\max|1-h_t^2|\le1$ and let $\sigma_{\max}$ be the largest singular value of $W_{hh}$. Then $\big\|\partial h_T/\partial h_k\big\|\le(\gamma\,\sigma_{\max})^{T-k}$. If $\gamma\sigma_{\max}<1$ the gradient **shrinks exponentially** with distance (vanishing gradient): $0.9^{50}=0.0052$, so a dependency 50 steps back contributes almost nothing and the network cannot learn it. If $\sigma_{\max}$ is large the product can **grow exponentially** instead (exploding gradient): $1.1^{50}=117$. Exploding gradients are repaired by **gradient clipping**: if $\|g\|>\tau$ replace $g$ by $g\,\tau/\|g\|$ (for $g=(30,40)$ with $\|g\|=50$ and $\tau=5$ the clipped gradient is $(3,4)$). Vanishing gradients need a change of architecture.

### 3.4.2 Cell state and hidden state

The LSTM adds a second, protected memory line.

- The **cell state** $c_t$ is the long-term memory, a "conveyor belt" along which information can travel with only small, controlled changes.
- The **hidden state** $h_t$ is the exposed short-term output that is passed to the next layer and the next step.

Three **gates**, vectors of values between 0 and 1 produced by sigmoids, control what happens to $c_t$: the **forget gate** decides what to erase, the **input gate** what to write and the **output gate** what to reveal.

### 3.4.3 Gate equations

Let $[h_{t-1};x_t]\in\mathbb{R}^{d_h+d_x}$ be the concatenation of the previous hidden state and the current input, $\sigma$ the sigmoid and $\odot$ element-wise multiplication.

$$\begin{aligned}
f_t&=\sigma\big(W_f[h_{t-1};x_t]+b_f\big)&&\text{forget gate}\\
i_t&=\sigma\big(W_i[h_{t-1};x_t]+b_i\big)&&\text{input gate}\\
g_t&=\tanh\big(W_g[h_{t-1};x_t]+b_g\big)&&\text{candidate memory}\\
o_t&=\sigma\big(W_o[h_{t-1};x_t]+b_o\big)&&\text{output gate}\\
c_t&=f_t\odot c_{t-1}+i_t\odot g_t&&\text{cell-state update}\\
h_t&=o_t\odot\tanh(c_t)&&\text{hidden-state output}
\end{aligned}$$

Each $W_\bullet\in\mathbb{R}^{d_h\times(d_h+d_x)}$ and $b_\bullet\in\mathbb{R}^{d_h}$.

| Parameter or signal | Interpretation |
|:--|:--|
| $W_f,b_f$ | Learn which stored features to **keep**. $f_t\approx1$ keeps a component of $c_{t-1}$, $f_t\approx0$ erases it. *(Supplementary)* Setting $b_f$ initially to about $1$ makes the cell remember by default |
| $W_i,b_i$ | Learn **how much** of the new candidate to admit into memory |
| $W_g,b_g$ | Compute the **new candidate content** to write (range $-1$ to $1$) |
| $W_o,b_o$ | Learn **which parts** of the memory to expose as output at this step |
| $c_t$ | Long-term memory, changed additively ($f\odot c+i\odot g$) |
| $h_t$ | Output at step $t$, a filtered view $o_t\odot\tanh(c_t)$ of the memory |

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

*Figure 5. One LSTM step. The top path $c_{t-1}\to c_t$ passes only through one multiplication by $f_t$ and one addition.*

### 3.4.4 Forward pass through one LSTM cell

The algorithm is: (1) form $[h_{t-1};x_t]$, (2) compute the four pre-activations, (3) apply the sigmoids and $\tanh$, (4) update $c_t$, (5) compute $h_t$. In code the four weight matrices are stacked into one $4d_h\times(d_h+d_x)$ matrix for a single matrix product.

```python
import numpy as np

sig = lambda z: 1.0 / (1.0 + np.exp(-z))

def lstm_step(x, h, c, W, b):
    d = h.size
    z = W @ np.concatenate([h, x]) + b      # all four gates at once
    f, i = sig(z[:d]), sig(z[d:2*d])
    g, o = np.tanh(z[2*d:3*d]), sig(z[3*d:])
    c_new = f * c + i * g                   # additive memory update
    h_new = o * np.tanh(c_new)              # filtered output
    return h_new, c_new

# d_h = 1, d_x = 1: rows are [w_h, w_x] for f, i, g, o
W = np.array([[0.6, 0.4], [0.3, 0.5], [0.2, 0.9], [0.1, 0.7]])
b = np.array([0.1, 0.0, 0.0, 0.2])
h1, c1 = lstm_step(np.array([1.0]), np.array([0.5]),
                   np.array([0.4]), W, b)
print(h1, c1)                               # [0.4692] [0.7764]
```

Time per step $O(4\,d_h(d_h+d_x))$, space for the weights the same. A numerical trace of this example is in Solved Question 1.

### 3.4.5 Backpropagation through time and gradient flow

BPTT for an LSTM unrolls the cell over $T$ steps (Section 3.4.1) and requires storing every step's activations, so memory grows as $O(T\,d_h)$. For very long sequences **truncated BPTT** backpropagates only through the last $k$ steps and carries the state forward without gradient.

*Why the LSTM helps.* Because $c_t=f_t\odot c_{t-1}+i_t\odot g_t$ is additive, its direct derivative is

$$\frac{\partial c_t}{\partial c_{t-1}}=\operatorname{diag}(f_t)\ \ (\text{plus smaller terms through the gates}),\qquad\frac{\partial c_T}{\partial c_k}\approx\prod_{t=k+1}^{T}\operatorname{diag}(f_t).$$

There is no weight matrix and no squashing derivative on this path. When the forget gates are close to 1 the product stays close to 1 and the gradient travels many steps unchanged (the "constant error carousel"); the network can also learn to set $f_t$ near $0$ to discard what is no longer needed. Vanishing is therefore **reduced, not eliminated** (a product of gates below 1 still decays), and exploding gradients can still occur, so clipping is still used.

### 3.4.6 Applications

- **Sequence classification:** run the LSTM over the input and classify from the last hidden state $h_T$ (or the average or maximum of all $h_t$), for example sentiment analysis.
- **Sequence generation:** train as a language model, $p(y_t\mid y_{<t})=\operatorname{softmax}(W_oh_t)$, then sample or decode token by token.
- **Sequence-to-sequence:** LSTMs serve as the encoder and decoder of Section 3.2.
- Also tagging, speech recognition and time-series forecasting.

### 3.4.7 Vanilla RNN, LSTM and GRU *(Supplementary)*

The **Gated Recurrent Unit (GRU)** merges cell and hidden state and uses two gates: an update gate $z_t=\sigma(W_z[h_{t-1};x_t])$ and a reset gate $r_t=\sigma(W_r[h_{t-1};x_t])$, with $\tilde h_t=\tanh\big(W[r_t\odot h_{t-1};x_t]\big)$ and $h_t=(1-z_t)\odot h_{t-1}+z_t\odot\tilde h_t$. The interpolation again gives an additive path.

| Aspect | Vanilla RNN | LSTM | GRU |
|:--|:--|:--|:--|
| Memory | Only $h_t$ | Separate $c_t$ and $h_t$ | Only $h_t$ |
| Gates | None | 3 (forget, input, output) | 2 (update, reset) |
| Weight blocks | 1 | 4 | 3 |
| Parameters, $d_x=128$, $d_h=256$ | $98{,}560$ | $394{,}240$ | $295{,}680$ |
| Long-range dependencies | Poor (vanishing gradients) | Good | Good, often similar to LSTM |
| Cost per step | Lowest | Highest | In between |

(The count is $k\,[d_h(d_x+d_h)+d_h]$ with $k=1,4,3$.)

---

## 3.5 Memory Networks

### 3.5.1 Motivation for explicit memory

An RNN or LSTM stores everything it has read in one hidden vector of fixed size. To answer a question about a long story ("Where is the apple?") it must have compressed every relevant fact into that vector and keep them separable. A **memory network** instead **stores each fact separately** in an external memory and learns to **read** the relevant ones when needed, so capacity grows with the number of stored items rather than with $d_h$.

### 3.5.2 Memory slots, addressing, reading and writing

The model of Weston et al. has four parts: **I** (input) converts the incoming text to an internal representation, **G** (generalization) **writes** it into memory, **O** (output) **reads** relevant memories for a query, and **R** (response) produces the answer. In the end-to-end version (Sukhbaatar et al.) with $N$ sentences $x_1..x_N$ and a query $q$:

- **Writing:** each sentence is stored in the next free slot as two embeddings, a **key** (memory) vector $m_i=Ax_i$ and a **value** (output) vector $c_i=Cx_i$ ($A,C$ learned embedding matrices). Writing is therefore just appending to the list.
- **Addressing (content-based):** the query is embedded as $u=Bq$ and compared with every key; the match is turned into a probability distribution over slots,

$$p_i=\operatorname{softmax}_i\big(u^\top m_i\big),\qquad i=1,\dots,N.$$

- **Reading:** the memory output is the weighted sum of the value vectors, $o=\sum_{i=1}^{N}p_i\,c_i$.
- **Response:** $\hat a=\operatorname{softmax}\big(W(o+u)\big)$ over candidate answers, trained with cross-entropy as in Module 1.

This is the same mechanism as attention (Section 3.3): query, keys, values, softmax, weighted sum; the "source positions" are the memory slots.

### 3.5.3 Multi-hop reasoning

Some questions need a chain of facts. In the story "Mary went to the kitchen. Mary picked up the apple. Mary went to the garden." the question "Where is the apple?" requires first finding who has the apple and then where that person is. A **hop** is one read; the output is added to the query to form a refined query for the next read:

$$u^{k+1}=u^k+o^k,\qquad o^k=\sum_ip_i^k\,c_i^k,\qquad p_i^k=\operatorname{softmax}_i\big((u^k)^\top m_i^k\big),$$

and the answer is predicted from the last hop, $\hat a=\operatorname{softmax}\big(W u^{K+1}\big)$. Hop 1 attends to "Mary picked up the apple", which injects "Mary" into the query; hop 2 attends to "Mary went to the garden". Typical systems use 1 to 3 hops, and the same embeddings may be shared across hops (*adjacent* or *layer-wise* weight tying).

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

### 3.5.4 Applications

- **Question answering** over stories or knowledge bases: store each sentence or fact as a slot (the bAbI tasks are the standard benchmark).
- **Conversation modelling:** store earlier dialogue turns and, in goal-oriented dialogue, facts such as a restaurant database; the response model reads the relevant turns before replying, so the system can use something said many turns ago.
- *(Supplementary)* **Time information** is added to sentence embeddings so that "most recent" can be represented, and *position encoding* keeps word order inside a sentence.

### 3.5.5 Limitations and comparison with recurrent memory

| Aspect | RNN / LSTM hidden state | Memory network |
|:--|:--|:--|
| Memory form | One fixed vector, all facts blended | $N$ separate slots, individually addressable |
| Capacity | Fixed by $d_h$ | Grows with the number of slots $N$ |
| Reading | Implicit, sequential, through the recurrence | Explicit, content-based softmax addressing |
| Write | Overwrites through the recurrence | Appends a new slot (no forgetting by default) |
| Multi-step reasoning | Must be done inside the hidden state | Several hops over the same memory |
| Cost per read | $O(d_h^2)$ | $O(N\,d)$ per hop, $O(K\,N\,d)$ for $K$ hops |
| Interpretability | Low | Slot weights show which facts were used (with the same caution as for attention) |

**Limitations.** Reading cost grows linearly with memory size, so very large memories need hashing or other approximations; the soft attention may blur several relevant slots together; sequential order is not built in and needs extra time features; the original model needed supervision of the supporting facts, while the end-to-end version needs more hops and data to learn without it; the number of hops is fixed in advance; and a fixed write rule (append) does not decide what to forget. *(Supplementary)* Neural Turing machines and related models add learned **write** operations (erase and add vectors), but these are harder to train.

---

## Worked Example

**Problem.** A German-to-English translator uses an encoder–decoder with dot-product attention. The source "Ich esse Brot" has encoder states $h_1=(1,0)$, $h_2=(0,1)$, $h_3=(1,1)$. The target vocabulary is (I, eat, bread). The decoder is about to produce the second target word and its state is $s=(-1,2)$. To keep the arithmetic short, the output layer uses only the context vector, $z=Wc$, with

$$W=\begin{bmatrix}1&-1\\-1&2\\1&0.5\end{bmatrix}\quad\text{(rows: I, eat, bread)}.$$

The correct word is "eat".

(a) Compute the attention weights. (b) Compute the context vector. (c) Compute the output distribution and the cross-entropy loss. (d) Backpropagate to obtain $\partial L/\partial s$ and verify it numerically. (e) Find the gradient reaching the encoder state $h_2$ and interpret it. (f) State the complexity.

**Approach.** Run the forward pass of Section 3.3 (scores, softmax, weighted sum, output softmax), then apply the chain rule backwards through each of those steps (Module 1.1.3), using the softmax Jacobian from Section 3.3.5.

**(a) Scores and weights.** $e=Hs$ with $H$ the matrix whose rows are $h_j$:

$$e_1=1\cdot(-1)+0\cdot2=-1,\qquad e_2=0\cdot(-1)+1\cdot2=2,\qquad e_3=-1+2=1.$$

$\exp(e)=(0.3679,\ 7.3891,\ 2.7183)$ with sum $10.4753$, so $\alpha=(0.0351,\ 0.7054,\ 0.2595)$. The decoder state is most aligned with $h_2$, the state at "esse" (eat), which is what we want.

**(b) Context.** $c=\sum_j\alpha_jh_j=0.0351(1,0)+0.7054(0,1)+0.2595(1,1)=(0.2946,\ 0.9649)$.

**(c) Output and loss.**

$$z=Wc=\begin{bmatrix}0.2946-0.9649\\-0.2946+1.9298\\0.2946+0.4825\end{bmatrix}=\begin{bmatrix}-0.6703\\1.6351\\0.7771\end{bmatrix},\qquad p=\operatorname{softmax}(z)=(0.0654,\ 0.6563,\ 0.2783).$$

The loss for the target "eat" is $L=-\ln0.6563=0.4211$.

**(d) Backward pass.**

1. Output softmax with cross-entropy (Module 1): $\partial L/\partial z=p-y=(0.0654,\ -0.3437,\ 0.2783)$ for the one-hot target $y=(0,1,0)$.
2. Output layer: $\partial L/\partial c=W^\top(p-y)$. First component $1(0.0654)-1(-0.3437)+1(0.2783)=0.6874$; second component $-1(0.0654)+2(-0.3437)+0.5(0.2783)=-0.6137$. So $\partial L/\partial c=(0.6874,\ -0.6137)$.
3. Weighted sum $c=\sum_j\alpha_jh_j$: $\partial L/\partial\alpha_j=h_j\cdot\partial L/\partial c$, giving $(0.6874,\ -0.6137,\ 0.0737)$.
4. Softmax over scores (Section 3.3.5): $\sum_j\alpha_j\bar\alpha_j=0.0351(0.6874)+0.7054(-0.6137)+0.2595(0.0737)=-0.3897$, so $\partial L/\partial e_k=\alpha_k(\bar\alpha_k+0.3897)$ gives $(0.0378,\ -0.1581,\ 0.1202)$.
5. Scores $e_j=h_j\cdot s$: $\partial L/\partial s=\sum_j(\partial L/\partial e_j)\,h_j=(0.0378+0.1202,\ -0.1581+0.1202)=(0.1581,\ -0.0378)$.

*Numerical check.* A central finite difference with step $10^{-6}$ on each component of $s$ gives $(0.1581,\ -0.0378)$, which agrees.

*Interpretation.* $\partial L/\partial e_2=-0.158<0$: raising the score of "esse" lowers the loss, so a gradient step on the parameters that produce $s$ will make the decoder attend even more to $h_2$.

**(e) Gradient to the encoder.** Each encoder state affects the loss twice, through the weighted sum and through its score: $\partial L/\partial h_j=\alpha_j\,\partial L/\partial c+(\partial L/\partial e_j)\,s$. For $h_2$:

$$0.7054(0.6874,\,-0.6137)+(-0.1581)(-1,\,2)=(0.6429,\ -0.7490),$$

with norm $0.987$, whereas $h_1$, which received little attention, gets a gradient of norm $0.056$. Most of the learning signal flows straight to the attended source word, **bypassing the recurrence over source positions**, which is the short gradient path that makes attention models easier to train than a plain encoder–decoder in which the signal must travel through the whole encoder to reach early words.

**(f) Complexity.** One decoder step: scores $O(Sd)$, softmax $O(S)$, context $O(Sd)$, output layer $O(|V|d)$. For a target of length $T$: $O(STd+T|V|d)$ time and $O(ST)$ memory for the stored weights. The backward pass costs the same order.

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

def softmax(z):
    e = np.exp(z - z.max())
    return e / e.sum()

H = np.array([[1., 0.], [0., 1.], [1., 1.]])
W = np.array([[1., -1.], [-1., 2.], [1., 0.5]])
y = np.array([0., 1., 0.])                   # target word: "eat"

def loss(s):
    c = softmax(H @ s) @ H
    return -np.log(softmax(W @ c)[1])

s = np.array([-1., 2.])
alpha = softmax(H @ s)
c = alpha @ H
p = softmax(W @ c)
dc = W.T @ (p - y)                           # through output layer
da = H @ dc                                  # through weighted sum
de = alpha * (da - alpha @ da)               # through softmax
ds = H.T @ de                                # through the scores
fd = np.array([(loss(s + d) - loss(s - d)) / 2e-6
               for d in np.eye(2) * 1e-6])
print(alpha, c, p)
# [0.0351 0.7054 0.2595] [0.2946 0.9649] [0.0654 0.6563 0.2783]
print(ds, fd)
# [ 0.1581 -0.0378] [ 0.1581 -0.0378]
```

---

## Common Mistakes

> **Watch Out:** Attention weights are **not** an explanation, and the two softmaxes must not be confused. $\alpha_{tj}$ is a distribution over *source positions* (it sums to 1 across $j$, one distribution for each output step), whereas the output probabilities are a distribution over the *vocabulary*. A large $\alpha_{tj}$ shows where the model looked; it does not prove that word $j$ caused the output, and a high weight on a word is not evidence of a correct translation.

> **Watch Out:** In an LSTM the **cell state $c_t$ and hidden state $h_t$ are different things**: $h_t=o_t\odot\tanh(c_t)$ is a filtered view of $c_t$. Also, the "forget gate" value is a *keep* factor: $f_t\approx1$ means *remember*, $f_t\approx0$ means erase. Finally, LSTMs reduce the vanishing-gradient problem but do not remove it, and they do not prevent exploding gradients, so gradient clipping is still applied.

> **Watch Out:** Training and inference use different decoder inputs. With teacher forcing the model is fed the **true** previous token, so a low training loss does not guarantee good generated text (exposure bias). Also remember that perplexity is $\exp$ of the *per-token mean* loss, not of the summed loss, that padding tokens must be masked from the loss, and that the sequence probability is a *product* that underflows for long outputs, so compute it as a sum of log-probabilities.

---

## Solved Practice Questions

**Question 1 (LSTM forward pass).** An LSTM cell has $d_h=d_x=1$. The gate weights on $(h_{t-1},x_t)$ and biases are: forget $(0.6,0.4)$, $b_f=0.1$; input $(0.3,0.5)$, $b_i=0$; candidate $(0.2,0.9)$, $b_g=0$; output $(0.1,0.7)$, $b_o=0.2$. Given $h_{t-1}=0.5$, $c_{t-1}=0.4$ and $x_t=1$, compute $f_t,i_t,g_t,o_t,c_t,h_t$. Then find how strongly $c_t$ depends directly on $c_{t-1}$, and the number of parameters of an LSTM layer with $d_x=128$, $d_h=256$.

*Solution.* Pre-activations:

- forget: $0.6(0.5)+0.4(1)+0.1=0.80$, so $f_t=\sigma(0.80)=0.690$
- input: $0.3(0.5)+0.5(1)=0.65$, so $i_t=\sigma(0.65)=0.657$
- candidate: $0.2(0.5)+0.9(1)=1.00$, so $g_t=\tanh(1.00)=0.762$
- output: $0.1(0.5)+0.7(1)+0.2=0.95$, so $o_t=\sigma(0.95)=0.721$

Cell update: $c_t=f_tc_{t-1}+i_tg_t=0.690(0.4)+0.657(0.762)=0.276+0.500=0.776$. Hidden state: $\tanh(0.776)=0.651$, so $h_t=0.721\cdot0.651=0.469$.

Direct dependence: $\partial c_t/\partial c_{t-1}\approx f_t=0.69$, so 69% of the old memory survives this step. Over 10 such steps the direct path keeps $0.69^{10}=0.025$, but a forget gate learned to be $0.95$ would keep $0.95^{10}=0.60$, which shows why the gate values control long-range learning.

Parameters: $4[d_h(d_h+d_x)+d_h]=4[256\cdot384+256]=4\cdot98{,}560=394{,}240$, four times the $98{,}560$ of a vanilla RNN layer of the same size.

**Question 2 (sequence loss, perplexity and teacher forcing).** Under teacher forcing a decoder assigns the correct tokens of a 4-token target ("the cat sat $\langle$EOS$\rangle$") the probabilities $0.6,\,0.5,\,0.4,\,0.8$. (a) Find $p(\mathbf{y}\mid\mathbf{x})$, the total and per-token cross-entropy and the perplexity. (b) What would the probability of a 40-token output be if every token had probability $0.6$, and why should it be computed in logs? (c) Which statement about teacher forcing is correct? (i) it feeds the model's own predictions during training; (ii) it feeds the ground-truth previous token as the decoder input during training, which stabilizes training but creates a train/test mismatch; (iii) it is applied at inference to reduce errors; (iv) it removes the need for an end-of-sequence token.

*Solution.* (a) $p=0.6\cdot0.5\cdot0.4\cdot0.8=0.096$. Token losses $-\ln p_t=0.511,\ 0.693,\ 0.916,\ 0.223$, so the total is $\mathcal{L}=2.343$ nats and the per-token loss is $2.343/4=0.586$. Perplexity $=e^{0.586}=1.80$, which equals $p^{-1/4}=0.096^{-0.25}$: on average the model is as uncertain as a fair choice between about 1.8 tokens.

(b) $0.6^{40}=e^{40\ln0.6}=e^{-20.4}\approx1.3\times10^{-9}$. Longer outputs quickly fall below floating-point range, so one adds $\log p_t$ instead of multiplying $p_t$ (also the reason the training loss is a sum of log terms). The tiny probability is expected: it does not mean the output is bad, which is why perplexity (a per-token average) is used for comparison.

(c) Statement (ii) is correct. (i) describes free running, (iii) is wrong because at inference the ground truth is not available, and (iv) is wrong because the end token is still needed to learn when to stop.

**Question 3 (memory network, two hops).** A memory has three slots with key vectors $m_1=(1,0)$, $m_2=(0,1)$, $m_3=(1,1)$ and value vectors $c_1=(2,0)$, $c_2=(0,2)$, $c_3=(1,1)$. The question embedding is $u^1=(1,2)$. Compute two hops with $u^{k+1}=u^k+o^k$ (keys and values shared across hops) and describe what the second hop does.

*Solution.* **Hop 1.** Scores $u^\top m_i=(1,\ 2,\ 3)$; softmax gives $p^1=(0.0900,\ 0.2447,\ 0.6652)$. The read vector is
$o^1=0.0900(2,0)+0.2447(0,2)+0.6652(1,1)=(0.8453,\ 1.1547)$, so $u^2=u^1+o^1=(1.8453,\ 3.1547)$.

**Hop 2.** Scores $u^{2\top}m_i=(1.8453,\ 3.1547,\ 5.0)$; softmax gives $p^2=(0.0355,\ 0.1316,\ 0.8329)$. The read vector is $o^2=0.0355(2,0)+0.1316(0,2)+0.8329(1,1)=(0.9039,\ 1.0961)$, so $u^3=u^2+o^2=(2.7492,\ 4.2508)$.

The weight on slot 3 rises from $0.665$ to $0.833$: the first read added information to the query, which made the match with slot 3 stronger, so the second hop is more focused. This is the "refine the query using what was found" mechanism of multi-hop reasoning. The answer would be $\operatorname{softmax}(Wu^3)$. Cost: $O(KNd)$ for $K=2$ hops over $N=3$ slots.

---

## Unsolved Practice Set

**Question 1.** Encoder states are $h_1=(1,2)$, $h_2=(0,1)$, $h_3=(2,0)$ and the decoder query is $s=(1,1)$. (a) Compute the dot-product attention weights, the context vector, and the same quantities with $1/\sqrt{d}$ scaling, and explain the difference. (b) For the additive score $v_a^\top\tanh(W_qs+W_kh_j)$ state the shapes of all parameters when the attention size is $d_a=4$ and every vector has dimension 2, and the number of parameters. (c) A source of $S=30$ words is translated into $T=35$ words: how many alignment scores are computed in total, and how does this compare with a plain encoder–decoder? (d) Derive $\partial L/\partial e_k$ for the softmax step from the Jacobian $\partial\alpha_j/\partial e_k$.

**Question 2.** A vanilla RNN uses $h_t=\tanh(wh_{t-1}+ux_t)$ with the scalar weight $w=0.8$, and the average value of $1-h_t^2$ is $0.5$. (a) Estimate the factor by which the gradient $\partial h_T/\partial h_0$ is scaled after $T=10$ and $T=30$ steps. (b) An LSTM learns forget gates of $0.95$ along the cell path: estimate $\partial c_T/\partial c_0$ for the same $T$ and compare. (c) Explain with the cell-update equation why the LSTM path avoids the repeated multiplication by $W_{hh}$ and by the derivative of $\tanh$. (d) Describe what gradient clipping does, give the clipped gradient for $g=(6,8)$ and $\tau=5$, and say which of the two problems (vanishing or exploding) it solves.

**Question 3.** A customer-support assistant must answer questions using the last 200 messages of a chat. (a) Compare an LSTM that reads the chat with an end-to-end memory network that stores each message in a slot, with respect to capacity, how the relevant message is found, the cost of answering one question, and interpretability. (b) For the chat "My order number is 4521. ... It was delivered on Monday. ... The package was damaged. What is my order number?" and for a second question that needs two facts, explain how many hops are needed and what each hop retrieves. (c) Give two limitations of the memory network for this task and one change that would address each.

---

## One-Page Revision Sheet

### Foundations and encoder–decoder (3.1, 3.2)

| Item | Key fact |
|:--|:--|
| RNN | $h_t=\tanh(W_{xh}x_t+W_{hh}h_{t-1}+b)$, same weights at every step, sequential, $O(T\,d_h(d_x+d_h))$ |
| Autoregressive | $p(\mathbf{y})=\prod_tp(y_t\mid y_{<t})$ |
| Seq2seq model | $p(\mathbf{y}\mid\mathbf{x})=\prod_tp(y_t\mid y_{<t},c)$, encoder builds $c=h_S$, decoder $s_t=g(s_{t-1},y_{t-1},c)$ |
| Loss | $-\sum_t\log p(y_t\mid y_{<t},\mathbf{x})$ (token cross-entropy, mask padding). $\text{PPL}=\exp(\text{mean per-token loss})$ |
| Teacher forcing | True $y_{t-1}$ as input in training; own prediction at inference. Mismatch = exposure bias |
| Bottleneck | Fixed $c\in\mathbb{R}^{d_h}$ for any length; quality drops for long sources |
| Decoding | Greedy = argmax per step; beam search keeps $B$ hypotheses (Module 4.1). Output layer cost $O(\lvert V\rvert\,d_h)$ per token |
| BLEU | Clipped $n$-gram precision with brevity penalty $\min(1,e^{1-r/c})$ |

### Attention (3.3)

| Item | Key fact |
|:--|:--|
| Steps | $e_{tj}=\text{score}(q_t,k_j)\to\alpha_{tj}=\text{softmax}_j(e_{tj})\to c_t=\sum_j\alpha_{tj}v_j$ |
| Scores | Dot $q^\top k$, scaled $q^\top k/\sqrt{d_k}$, general $q^\top Wk$, additive $v_a^\top\tanh(W_qq+W_kk)$ |
| Why scale | Variance of $q^\top k$ is $d_k$; scaling avoids saturated softmax |
| Softmax gradient | $\partial L/\partial e_k=\alpha_k(\bar\alpha_k-\sum_j\alpha_j\bar\alpha_j)$ |
| Cost | $O(STd)$ time, $O(ST)$ memory |
| Benefit | No bottleneck, soft alignment, short gradient path to every encoder state |
| Caution | Weights show where the model looked, not a causal explanation |

### LSTM (3.4)

| Item | Key fact |
|:--|:--|
| RNN gradient | $\partial h_T/\partial h_k=\prod\operatorname{diag}(1-h_t^2)W_{hh}$, norm $\le(\gamma\sigma_{\max})^{T-k}$: vanishes or explodes |
| Gates | $f,i,o=\sigma(W[h_{t-1};x_t]+b)$, candidate $g=\tanh(\cdot)$ |
| Updates | $c_t=f_t\odot c_{t-1}+i_t\odot g_t$, $h_t=o_t\odot\tanh(c_t)$ |
| Gradient path | $\partial c_t/\partial c_{t-1}\approx f_t$; $f\approx1$ keeps memory; reduces, does not remove, vanishing |
| Clipping | $g\leftarrow g\min(1,\tau/\lVert g\rVert)$ for exploding gradients |
| Parameters | $k[d_h(d_x+d_h)+d_h]$, $k=1$ RNN, $3$ GRU, $4$ LSTM |
| BPTT | Unroll, sum gradients over time, memory $O(T)$; truncate to the last $k$ steps for long sequences |
| Uses | Classification from $h_T$, language models and generation, encoder/decoder in seq2seq |

### Memory networks (3.5)

| Item | Key fact |
|:--|:--|
| Components | Input, generalization (write), output (read), response |
| One hop | $m_i=Ax_i$, $c_i=Cx_i$, $u=Bq$, $p_i=\text{softmax}(u^\top m_i)$, $o=\sum_ip_ic_i$, $\hat a=\text{softmax}(W(o+u))$ |
| Multi-hop | $u^{k+1}=u^k+o^k$, cost $O(KNd)$ |
| Vs RNN memory | Separate addressable slots, capacity grows with $N$, explicit reads; cost linear in $N$, fixed number of hops, needs time features |

### Comparison and decision rules

| | RNN | LSTM | Attention encoder–decoder |
|:--|:--|:--|:--|
| Long-range information | Poor | Good | Best (direct access to all source states) |
| Source representation | One state | One state, gated | All states $h_1..h_S$ |
| Cost over a sequence | $O(Td^2)$ | $O(4Td^2)$ | $+O(STd)$ |
| Parallel over time | No | No | Encoder still sequential (fully parallel in Transformers, Module 4.5) |

- Output has a different length from the input: encoder–decoder. Long inputs: add attention.
- Gradient vanishes over long ranges: gated cells (LSTM/GRU). Gradient explodes: clip.
- Need to retrieve individual facts from a long context: memory network or attention over stored items.
- Probabilities of long sequences: add log-probabilities. Compare models by per-token perplexity.
