# Deep Networks for Generation

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** A generative model learns what "realistic" looks like well enough to produce new examples of it. A **sequence-to-sequence** model writes a sentence one word at a time, always asking "what is the most sensible next word given what I have written and what I was asked to respond to?". A **VAE** learns a compact "recipe space" (the latent space) and a decoder that cooks an example from any recipe. A **GAN** trains a forger against a detective until the detective can no longer tell fakes from real data. A **pointer-generator** is a writer who may also copy rare names directly from the source text, and a **Transformer** is a writer who reads the entire page at once instead of word by word.

**Notation.** $\mathbf{x}$ data, $\mathbf{z}$ a latent vector, $\theta,\phi$ network parameters, $p_{\text{data}}$ the true data distribution, $p_g$ the generator's distribution, $n$ sequence length, $d$ a model dimension. Items marked *(supplementary)* go beyond the listed syllabus bullets. Module 3 (sequence prediction) is assumed.

## 1. Introduction and Overview

**What the topic is about.** Five families of generative networks: sequence-to-sequence models with decoding strategies (4.1), variational autoencoders (4.2), generative adversarial networks (4.3), pointer-generator networks (4.4) and Transformers (4.5).

**Why it matters.** Generating text, images and data requires models that assign or implicitly define a distribution over outputs. The families differ in how they train (exact likelihood, a likelihood bound, or an adversarial game) and these differences drive their strengths and failure modes.

**Problem addressed.** Produce new realistic samples (a translation, a reply, an image) with a trainable model, and evaluate and control them.

**Prerequisites.** Module 1 (likelihood, KL, reparameterized gradients), Module 3 (encoder-decoder, attention, teacher forcing).

**Major components.**

```mermaid
flowchart TD
    G["Generative modelling<br/>produce new realistic samples"] --> S["4.1 Sequence-to-sequence<br/>autoregressive, exact likelihood"]
    G --> V["4.2 VAE<br/>latent variable, ELBO"]
    G --> A["4.3 GAN<br/>adversarial game, no likelihood"]
    S --> P["4.4 Pointer-generator<br/>generate or copy"]
    S --> T["4.5 Transformer<br/>attention replaces recurrence"]
```

*Figure 1. Map of the module. Autoregressive models (4.1, 4.4 and decoder-based Transformers) assign normalized probabilities to output tokens and so define a sequence likelihood. Encoder-only Transformers provide representations, not a left-to-right joint likelihood. VAEs optimize a bound on the likelihood, GANs avoid likelihoods altogether.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Sequence-to-sequence generation, objective and teacher forcing

**Definition.** A sequence-to-sequence (seq2seq) model maps a source $\mathbf{x}=(x_1..x_S)$ to a target $\mathbf{y}=(y_1..y_T)$ with an encoder and a decoder that is a **conditional language model**:
$$p_\theta(\mathbf{y}\mid\mathbf{x})=\prod_{t=1}^{T+1}p_\theta(y_t\mid y_{<t},\mathbf{x}),\qquad p_\theta(y_t\mid y_{<t},\mathbf{x})=\operatorname{softmax}(W_os_t+b_o).$$

**Intuition.** Write one word at a time, each word chosen given the source and everything written so far.

**Purpose and significance.** The factorization is exact, so the model gives a true probability to every complete output.

**Detailed explanation.** $s_t$ is the decoder state, depending on the source (through the context vector or attention) and on previous tokens (through recurrence or self-attention); the softmax runs over the vocabulary $V$. Training minimizes the **token-level cross-entropy** $\mathcal{L}=-\sum_{(\mathbf{x},\mathbf{y})}\sum_t\log p_\theta(y_t\mid y_{<t},\mathbf{x})$. With **teacher forcing** the decoder input at step $t$ is the true $y_{t-1}$, so each term is an independent classification problem over $V$; at inference the model must consume its own outputs (Module 3).

**Types and classifications.** RNN, attention and Transformer decoders; teacher-forced versus free-running training.

**Formulation.** *Legend:* $T+1$ includes EOS. *Meaning:* sum of per-position surprises. *Reasoning:* chain rule plus maximum likelihood. *Assumptions:* correct prefixes. *Use:* translation, dialogue. *Example:* Module 3.

**Short example.** "Ich esse Brot" $\to$ "I eat bread EOS" gives four cross-entropy terms.

**Visual representation.**

```mermaid
flowchart LR
    X["Source x"] --> ENC["Encoder"]
    ENC --> DEC["Decoder: p(y_t given y_before_t, x)"]
    DEC --> TOK["Next token"]
    TOK -.->|"fed back at inference"| DEC
```

*A seq2seq generator: the output token is fed back as the next decoder input at inference.*

**Practical relevance.** The basis of neural translation, summarization and dialogue systems.

### 2.2 Decoding: greedy, beam search, length normalization and sampling

**Definition.** Finding $\hat{\mathbf{y}}=\arg\max_{\mathbf{y}}p(\mathbf{y}\mid\mathbf{x})$ exactly needs $|V|^T$ evaluations (about $3.5\times10^{89}$ for $|V|=30{,}000$, $T=20$). **Greedy decoding** picks $\hat y_t=\arg\max_vp(v\mid\hat y_{<t},\mathbf{x})$ each step. **Beam search** keeps the $B$ best partial sequences.

**Intuition.** Greedy walks one path and cannot turn back; beam search keeps several promising paths alive.

**Purpose and significance.** Both approximate the best sequence at affordable cost; the gap between them is why decoding matters.

**Detailed explanation.** Beam search scores candidates by the cumulative log-probability $\sum_{t'\le t}\log p(y_{t'}\mid\cdot)$, extends every hypothesis by every vocabulary word, keeps the best $B$ of the $B|V|$ candidates, and moves hypotheses ending in EOS to a finished list; it stops when $B$ are finished or at maximum length. $B=1$ is greedy. **Length normalization:** every extra token multiplies the probability by a number below 1, so raw scores favour short outputs; rank finished hypotheses by $\frac1{|\mathbf{y}|^\alpha}\sum_t\log p(y_t\mid\cdot)$, $\alpha\in[0,1]$. *(Supplementary)* For open-ended generation sample $v\sim\operatorname{softmax}(z/\tau)$ with temperature $\tau$, top-$k$ or nucleus (top-$p$) restriction.

**Types and classifications.**

| Aspect | Greedy | Beam search (width $B$) |
|:--|:--|:--|
| Hypotheses kept | 1 | $B$ |
| Cost | $T$ decoder steps | about $BT$ steps, $O(TB|V|)$ scoring |
| Finds the highest-probability sequence? | no | not guaranteed, usually closer |
| Typical quality | fluent, locally greedy | better for translation ($B=4$-$10$) |
| Weaknesses | cannot undo an early mistake | near-duplicate hypotheses; short-output bias without normalization |

**Formulation.** *Legend:* $\alpha$ length exponent, $\tau$ temperature. *Meaning:* beam score and sharpened or flattened distribution. *Reasoning:* the per-token mean log-probability removes the length bias. *Assumptions:* the model's probabilities are informative. *Use:* decoding. *Example:* vocabulary $\{a,b,e\}$ ($e$ = EOS), two steps:

| Context | $P(a)$ | $P(b)$ | $P(e)$ |
|:--|:--|:--|:--|
| start | 0.5 | 0.4 | 0.1 |
| after $a$ | 0.3 | 0.3 | 0.4 |
| after $b$ | 0.05 | 0.05 | 0.9 |

Greedy picks $a$ then $e$: $0.5\cdot0.4=0.20$. Beam $B=2$ keeps $a\,(0.5)$ and $b\,(0.4)$; step 2 gives $ae=0.20$, $aa=ab=0.15$, $be=0.36$, $ba=bb=0.02$; the best is $be$ with probability **0.36** (Section 5.1).

**Short example.** For a 3-token hypothesis with probability $0.05$ and a 5-token one with $0.02$: raw log-probabilities $-2.996$ and $-3.912$ (short wins), per token $-0.999$ and $-0.782$ (long wins).

**Visual representation.**

```mermaid
flowchart LR
    S(("start")) -->|"a 0.5"| A["a"]
    S -->|"b 0.4"| Bn["b"]
    S -.->|"e 0.1"| E["e (dropped)"]
    A -->|"e 0.4"| AE["ae = 0.20"]
    A -.->|"a, b 0.3 each"| AX["aa, ab = 0.15"]
    Bn -->|"e 0.9"| BE["be = 0.36 (best)"]
    Bn -.->|"a, b 0.05 each"| BX["ba, bb = 0.02"]
```

*Figure 2. Search tree: greedy follows $a$; beam search with $B=2$ keeps both $a$ and $b$ alive and finds $be$.*

**Practical relevance.** Translation uses beam search with length normalization; chat and story generation use sampling with temperature.

### 2.3 Translation and conversation examples; evaluation and failure modes

**Definition.** *Machine translation:* source "Ich esse Brot", target "I eat bread". *Conversation generation:* source is the user's utterance (and earlier turns encoded as a sequence), target the reply.

**Intuition.** Translation is nearly deterministic (few valid outputs); conversation is broad (many valid replies).

**Purpose and significance.** The difference explains why beam search suits translation, and why likelihood-based decoding of dialogue yields safe, generic answers.

**Detailed explanation.** Metrics: perplexity (exponential of mean per-token loss), **BLEU** (clipped $n$-gram precision with brevity penalty, Module 3), **ROUGE** (recall-oriented $n$-gram overlap, summarization) and human ratings of fluency, adequacy and relevance. For dialogue, overlap metrics correlate weakly with quality.

**Types and classifications.**

| Failure mode | Cause | Typical remedy |
|:--|:--|:--|
| Exposure bias | trained on true prefixes, tested on own | scheduled sampling, beam search, sequence-level training |
| Generic replies | high-frequency answers have highest likelihood | diversity objectives, sampling, richer context |
| Repetition | states repeat, attention returns to the same words | coverage (Section 2.12), repetition penalties |
| Hallucination | fluent output unsupported by the source | copying, constraints, factuality checks |
| Short-output bias | long outputs have smaller probability | length normalization |
| Rare or OOV words | closed vocabulary | sub-word units, pointer-generator |
| Lost information in long inputs | fixed-vector bottleneck | attention, Transformers |

**Formulation.** *Legend:* as in Module 3. *Meaning:* evaluation scores. *Reasoning:* overlap approximates adequacy. *Assumptions:* references cover valid outputs. *Use:* comparing systems. *Example:* "How was your trip?" $\to$ "It was great, thank you."

**Short example.** A chatbot answering everything with "I don't know" attains high likelihood per token yet is useless.

**Visual representation.**

```mermaid
flowchart LR
    M["Model output"] --> A["Automatic: perplexity, BLEU, ROUGE"]
    M --> H["Human: fluency, adequacy, relevance"]
    A --> D{"Agree?"}
    H --> D
    D -- "dialogue: weakly" --> R["Rely more on human ratings"]
```

*Automatic metrics are proxies; for open-ended tasks they correlate weakly with human judgement.*

**Practical relevance.** Choose metrics matching the task and always inspect outputs.

### 2.4 Latent-variable model and VAE components

**Definition.** A **latent-variable model** explains each data point by a hidden code $\mathbf{z}\in\mathbb{R}^k$, $k\ll\dim\mathbf{x}$: $\mathbf{z}\sim p(\mathbf{z})=\mathcal{N}(\mathbf{0},\mathbf{I})$, $\mathbf{x}\sim p_\theta(\mathbf{x}\mid\mathbf{z})$, $p_\theta(\mathbf{x})=\int p_\theta(\mathbf{x}\mid\mathbf{z})p(\mathbf{z})d\mathbf{z}$. The **variational autoencoder (VAE)** adds an **encoder** (inference network) $q_\phi(\mathbf{z}\mid\mathbf{x})=\mathcal{N}(\boldsymbol\mu_\phi(\mathbf{x}),\operatorname{diag}\boldsymbol\sigma_\phi^2(\mathbf{x}))$ approximating the posterior, and a **decoder** $p_\theta(\mathbf{x}\mid\mathbf{z})$ as the likelihood model.

**Intuition.** Sampling is easy (draw $\mathbf{z}$, decode); training is hard because the integral and the true posterior $p_\theta(\mathbf{z}\mid\mathbf{x})=p_\theta(\mathbf{x}\mid\mathbf{z})p(\mathbf{z})/p_\theta(\mathbf{x})$ are intractable for neural decoders. The encoder is a learned stand-in for that posterior.

**Purpose and significance.** It makes latent-variable training scalable and yields both a generator and a representation.

**Detailed explanation.** The decoder is Gaussian with mean $f_\theta(\mathbf{z})$ for real data or Bernoulli with probabilities $f_\theta(\mathbf{z})$ for binary data. The prior is fixed.

**Types and classifications.** Gaussian-decoder and Bernoulli-decoder VAEs; $\beta$-VAE *(supplementary)*.

**Formulation.** *Legend:* $k$ latent size. *Meaning:* data generated from a smooth code space. *Reasoning:* factor the joint as $p(\mathbf{z})p(\mathbf{x}\mid\mathbf{z})$. *Assumptions:* factorized Gaussian posterior. *Use:* generation, representation. *Example:* Section 6.1.

**Short example.** An image of a digit is encoded to a 2-dimensional $(\mu,\sigma)$; decoding a sample returns a similar digit.

**Visual representation.**

```mermaid
flowchart LR
    X["x"] --> ENC["Encoder q(z given x)"]
    ENC --> Z["z"]
    Z --> DEC["Decoder p(x given z)"]
    DEC --> XH["x_hat"]
    PR["Prior N(0, I)"] -.-> Z
```

*The VAE: encoder and decoder around a latent code regularized towards the prior.*

**Practical relevance.** Used for image generation, anomaly detection and learned representations.

### 2.5 The evidence lower bound (ELBO)

**Definition.** For any $q_\phi(\mathbf{z}\mid\mathbf{x})$,
$$\text{ELBO}=\underbrace{\mathbb{E}_{q_\phi}[\log p_\theta(\mathbf{x}\mid\mathbf{z})]}_{\text{reconstruction}}-\underbrace{\mathrm{KL}(q_\phi(\mathbf{z}\mid\mathbf{x})\,\|\,p(\mathbf{z}))}_{\text{regularization}}\ \le\ \log p_\theta(\mathbf{x}).$$

**Intuition.** Reward codes from which the data can be rebuilt, but penalize encodings that wander from the prior; the two terms pull in opposite directions.

**Purpose and significance.** It is a tractable objective that raises the data likelihood and pushes $q_\phi$ towards the true posterior.

**Detailed explanation.** By Jensen's inequality (derivation in Section 4.1) $\log p_\theta(\mathbf{x})=\text{ELBO}+\mathrm{KL}(q_\phi(\mathbf{z}\mid\mathbf{x})\|p_\theta(\mathbf{z}\mid\mathbf{x}))$; the gap is a KL divergence, $\ge0$, and zero iff $q_\phi$ equals the true posterior. **Closed-form KL** for a diagonal Gaussian against $\mathcal{N}(\mathbf{0},\mathbf{I})$:
$$\mathrm{KL}=\tfrac12\sum_{j=1}^k(\mu_j^2+\sigma_j^2-1-\ln\sigma_j^2),$$
each term zero only at $\mu_j=0$, $\sigma_j=1$.

**Types and classifications.** Reconstruction term: squared error (Gaussian) or binary cross-entropy (Bernoulli).

**Formulation.** *Legend:* $\mu_j,\sigma_j$ encoder outputs. *Meaning:* distance of the encoding from the prior. *Reasoning:* Section 4.2. *Assumptions:* Gaussian $q$ and prior. *Use:* the loss. *Example:* $\mu=(1,-1)$, $\sigma=(0.5,2)$: $0.818+1.307=2.125$ (Section 5.1).

**Short example.** For the linear-Gaussian model of Section 5.1 the ELBO equals $\log p(x)$ exactly at the true posterior $q=\mathcal{N}(x/2,\tfrac12)$ and is lower for any other $q$.

**Visual representation.**

```mermaid
flowchart LR
    LP["log p(x)"] --> EQ["= ELBO + KL(q || true posterior)"]
    EQ --> R["maximize ELBO:<br/>raises log p(x) and tightens q"]
```

*The ELBO sits below $\log p(x)$ by exactly the KL gap.*

**Practical relevance.** Monitoring the two terms separately reveals whether the latent code is being used.

### 2.6 The reparameterization trick

**Definition.** Instead of sampling $\mathbf{z}\sim q_\phi$ directly, write $\mathbf{z}=\boldsymbol\mu_\phi(\mathbf{x})+\boldsymbol\sigma_\phi(\mathbf{x})\odot\boldsymbol\varepsilon$ with $\boldsymbol\varepsilon\sim\mathcal{N}(\mathbf{0},\mathbf{I})$.

**Intuition.** Move the randomness out of the network into an external noise input, so everything between parameters and loss is deterministic and differentiable.

**Purpose and significance.** Gradients cannot flow through a sampling operation; with the trick, $\partial z/\partial\mu=1$ and $\partial z/\partial\sigma=\varepsilon$ and backpropagation works.

**Detailed explanation.** The distribution of $\mathbf{z}$ is unchanged because a scaled and shifted standard normal is $\mathcal{N}(\boldsymbol\mu,\boldsymbol\sigma^2)$. In practice the encoder outputs $\log\boldsymbol\sigma^2$ so that the variance is positive.

**Types and classifications.** Closed-form KL (preferred) versus a sampled KL estimate.

**Formulation.** *Legend:* $\odot$ element-wise product. *Meaning:* a differentiable sample. *Reasoning:* location-scale family. *Assumptions:* Gaussian $q$. *Use:* training. *Example:* $\mu=0.5$, $\sigma=0.8$, $\varepsilon=-0.5$ gives $z=0.1$.

**Short example.** A Monte Carlo KL estimate ($200{,}000$ samples) gives $0.1678$ against the closed form $0.1681$.

**Visual representation.**

```mermaid
flowchart LR
    X["Input x"] --> ENC["Encoder q(z given x)"]
    ENC --> MU["mean mu"]
    ENC --> SG["std sigma"]
    EPS["noise eps from N(0, I)"] --> Z["z = mu + sigma * eps"]
    MU --> Z
    SG --> Z
    Z --> DEC["Decoder p(x given z)"]
    DEC --> XH["Reconstruction x_hat"]
    XH --> L["Loss = reconstruction + KL(q to N(0, I))"]
    MU --> L
    SG --> L
```

*Figure 3. VAE training graph: the only random node is the external noise $\varepsilon$, so gradients reach $\mu$ and $\sigma$.*

**Practical relevance.** The same trick underlies many stochastic-node models.

### 2.7 VAE training, sampling and latent interpolation

**Definition.** The loss is the negative ELBO averaged over data with one noise sample per point:
$$\mathcal{L}=\frac1N\sum_i\big[-\log p_\theta(\mathbf{x}_i\mid\mathbf{z}_i)+\mathrm{KL}(q_\phi(\mathbf{z}\mid\mathbf{x}_i)\|p(\mathbf{z}))\big],\quad\mathbf{z}_i=\boldsymbol\mu_i+\boldsymbol\sigma_i\odot\boldsymbol\varepsilon_i.$$

**Intuition.** Train like an autoencoder with an extra penalty that keeps the code space tidy; generate by sampling from the prior.

**Purpose and significance.** Generation needs no encoder; representation learning uses the encoder mean.

**Detailed explanation.** For a Gaussian decoder with variance $\sigma_x^2$ the first term is $\|\mathbf{x}-\hat{\mathbf{x}}\|^2/(2\sigma_x^2)$ plus a constant (Module 1); for a Bernoulli decoder it is binary cross-entropy. **Interpolation:** encode two inputs to $\boldsymbol\mu_1,\boldsymbol\mu_2$ and decode $\mathbf{z}_\alpha=(1-\alpha)\boldsymbol\mu_1+\alpha\boldsymbol\mu_2$; the KL term makes the latent space smooth so each decoded point is a plausible blend. The mean $\boldsymbol\mu(\mathbf{x})$ is a learned feature vector for classification or clustering.

**Types and classifications.** Training pass versus generation pass; $\beta$-VAE (weight $\beta>1$ on KL for disentanglement, at some reconstruction cost; *supplementary*).

**Formulation.** *Legend:* as above. *Meaning:* negative ELBO. *Reasoning:* Section 4.2. *Assumptions:* one-sample estimate. *Use:* the training loop below. *Example:* Section 6.1.

**Short example.** $\boldsymbol\mu_1=(1,-1)$, $\boldsymbol\mu_2=(-1,1)$: $\alpha=0.25$ gives $(0.5,-0.5)$, $\alpha=0.5$ gives the origin.

**Visual representation.**

```mermaid
flowchart TD
    A["Sample minibatch x"] --> B["Encoder gives mu, log-variance"]
    B --> C["z = mu + exp(0.5 logvar) * eps"]
    C --> D["Decoder gives x_hat"]
    D --> E["loss = reconstruction + KL"]
    E --> F["Backprop, update theta and phi"]
    G["Generation: z from N(0, I)"] --> H["Decoder gives a new sample"]
```

*Training uses the whole left path; generation needs only the decoder.*

**Practical relevance.** Cost per example is one encoder pass and one decoder pass, like a plain autoencoder.

### 2.8 Autoencoder versus VAE; posterior collapse

**Definition.** A deterministic **autoencoder (AE)** maps $\mathbf{x}$ to a single code $\mathbf{z}=e(\mathbf{x})$ and reconstructs it. **Posterior collapse** is the failure in which $q_\phi(\mathbf{z}\mid\mathbf{x})\approx p(\mathbf{z})$ for every input, KL $\approx0$, and the decoder ignores $\mathbf{z}$.

**Intuition.** A VAE with a decoder powerful enough to model the data by itself has no reason to use the code.

**Purpose and significance.** It marks where the VAE is a generator and where it is only a compressor.

**Detailed explanation.** It happens especially with powerful autoregressive text decoders. Signs: KL near $0$, inactive latent dimensions, samples that do not depend on $\mathbf{z}$. Mitigations: KL annealing, "free bits", a weaker decoder, word dropout, $\beta<1$. Other limits: blurry samples (a factorized Gaussian predicts the average of plausible outputs); the ELBO is a bound, not the exact likelihood; prior mismatch when the aggregate posterior differs from $\mathcal{N}(\mathbf{0},\mathbf{I})$.

**Types and classifications.**

| Aspect | Autoencoder | VAE |
|:--|:--|:--|
| Encoder output | single code | distribution $\mathcal{N}(\boldsymbol\mu,\boldsymbol\sigma^2)$, sampled |
| Loss | reconstruction only | reconstruction $+$ KL (negative ELBO) |
| Latent space | irregular, gaps | regularized, smooth |
| Generating new data | not principled | sample $\mathbf{z}\sim\mathcal{N}(0,I)$ and decode |
| Probabilistic model | none | yes, bound on $\log p(\mathbf{x})$ |
| Typical use | compression, denoising | generation, interpolation, representations |

**Formulation.** *Legend:* KL as above. *Meaning:* collapse $\Leftrightarrow$ per-dimension KL $\approx0$. *Reasoning:* the KL penalty is minimized by ignoring the input. *Assumptions:* strong decoder. *Use:* diagnosing training. *Example:* a dimension with $\mu\approx0,\sigma\approx1$ for all inputs is inactive.

**Short example.** An LSTM-decoder VAE for text often shows KL $\approx0$ from the start unless annealing is used.

**Visual representation.**

```mermaid
flowchart LR
    S["Strong decoder"] --> I["Ignores z"]
    I --> K["KL goes to 0"]
    K --> C["Posterior collapse"]
    C --> F["Fix: KL annealing, free bits,<br/>weaker decoder, word dropout"]
```

*Cause and cure of posterior collapse.*

**Practical relevance.** Monitor the KL term per latent dimension during training.

### 2.9 GANs: generator, discriminator and the minimax objective

**Definition.** The **generator** $G(\mathbf{z})$ maps noise $\mathbf{z}\sim p_z$ to a fake sample (implicitly defining $p_g$); the **discriminator** $D(\mathbf{x})\in(0,1)$ gives the probability that $\mathbf{x}$ is real. The game is
$$\min_G\max_DV(D,G)=\mathbb{E}_{\mathbf{x}\sim p_{\text{data}}}[\log D(\mathbf{x})]+\mathbb{E}_{\mathbf{z}\sim p_z}[\log(1-D(G(\mathbf{z})))].$$

**Intuition.** A forger and a detective improve each other.

**Purpose and significance.** It generates sharp samples without modelling $p(\mathbf{x})$ explicitly.

**Detailed explanation.** For fixed $G$, maximizing pointwise $p_{\text{data}}\log D+p_g\log(1-D)$ gives $D^*=\dfrac{p_{\text{data}}}{p_{\text{data}}+p_g}$. Substituting, $V(D^*,G)=-\log4+2\,\mathrm{JSD}(p_{\text{data}}\|p_g)$ (Section 4.3), so the generator minimizes the Jensen-Shannon divergence; the global optimum is $p_g=p_{\text{data}}$, $D^*\equiv\tfrac12$, $V=-\log4=-1.386$.

**Types and classifications.** Vanilla GAN, DCGAN, conditional GAN, Wasserstein GAN (Section 2.11).

**Formulation.** *Legend:* JSD Jensen-Shannon divergence ($\ge0$, zero iff equal). *Meaning:* the value of the game. *Reasoning:* Section 4.3. *Assumptions:* an optimal discriminator. *Use:* theory. *Example:* $p_{\text{data}}=(0.8,0.2)$, $p_g=(0.4,0.6)$: $D^*=(0.667,0.25)$, $V=-1.2137$ (Section 5.2).

**Short example.** If $p_g=p_{\text{data}}$ the best the discriminator can do is guess.

**Visual representation.**

```mermaid
flowchart LR
    Z["Noise z"] --> G["Generator G"]
    G --> F["Fake sample G(z)"]
    R["Real sample x"] --> D["Discriminator D"]
    F --> D
    D --> O["Probability real"]
    O -->|"loss updates D"| D
    O -->|"gradient flows back through D into G"| G
```

*Figure 4. GAN training: D learns real versus fake; G learns only through D's output.*

**Practical relevance.** Image synthesis, super-resolution, image-to-image translation, data augmentation.

### 2.10 Non-saturating loss and the training alternation

**Definition.** The **non-saturating generator loss** maximizes $\log D(G(\mathbf{z}))$ instead of minimizing $\log(1-D(G(\mathbf{z})))$.

**Intuition.** Early on the discriminator rejects fakes confidently and the original loss is flat; the alternative gives strong gradients exactly then.

**Purpose and significance.** It fixes vanishing generator gradients while keeping the same fixed point.

**Detailed explanation.** With $D=\sigma(a)$: the saturating gradient w.r.t. the logit is $-\sigma(a)\approx0$ when $D\approx0$; the non-saturating gradient is $1-\sigma(a)\approx1$.

| Logit $a$ of a fake | $D=\sigma(a)$ | Saturating $-\sigma(a)$ | Non-saturating $1-\sigma(a)$ |
|:--|:--|:--|:--|
| $-4$ | 0.018 | $-0.018$ | 0.982 |
| $-2$ | 0.119 | $-0.119$ | 0.881 |
| $0$ | 0.5 | $-0.5$ | 0.5 |
| $2$ | 0.881 | $-0.881$ | 0.119 |

*Training alternation:* $k$ discriminator steps (ordinary supervised updates on real versus fake, $G$ fixed), then one generator step on fresh noise, backpropagating **through $D$** into $G$ with $D$'s weights frozen. This requires $G$'s output to be differentiable in its parameters, which is why discrete outputs such as words are hard for plain GANs. **It is not ordinary supervised classification:** the "fake" class changes whenever $G$ changes, the objective is a two-player saddle-point game, and a falling discriminator loss signals that $G$ is losing.

**Types and classifications.** Saturating (minimax), non-saturating, Wasserstein losses.

**Formulation.** *Legend:* $a$ logit. *Meaning:* generator learning signal. *Reasoning:* $\frac{d}{da}\log(1-\sigma(a))=-\sigma(a)$, $\frac{d}{da}[-\log\sigma(a)]=-(1-\sigma(a))$. *Assumptions:* sigmoid output. *Use:* generator training. *Example:* the table above (Section 5.2).

**Short example.** At $a=-4$ the non-saturating signal is about $55\times$ stronger.

**Visual representation.**

```mermaid
flowchart TD
    A["Discriminator steps (k times):<br/>real vs fake, G frozen"] --> B["Generator step:<br/>maximize log D(G(z)), D frozen"]
    B --> A
```

*The alternating optimization of the two players.*

**Practical relevance.** Almost all practical GANs use the non-saturating or a Wasserstein-type loss.

### 2.11 GAN architectures, failure modes and evaluation

**Definition.** Common architectures and the characteristic ways GAN training goes wrong.

**Intuition.** The game has no single loss to watch; stability and evaluation are the hard parts.

**Purpose and significance.** Knowing the failure modes explains the many stabilization tricks.

**Detailed explanation.** *DCGAN-style:* the generator maps $\mathbf{z}$ through a fully connected layer to a small feature map, then transposed (up-sampling) convolutions with batch normalization and ReLU, ending in $\tanh$; the discriminator mirrors it with strided convolutions, LeakyReLU, no pooling and a final sigmoid. *Conditional GAN (supplementary):* condition $\mathbf{y}$ is given to both, $G(\mathbf{z},\mathbf{y})$, $D(\mathbf{x},\mathbf{y})$. *Wasserstein GAN (supplementary):* a Lipschitz-constrained critic with the Wasserstein distance keeps gradients informative when distributions do not overlap.

**Types and classifications.**

| Failure | Mechanism |
|:--|:--|
| Mode collapse | $G$ finds a few samples that fool the current $D$, ignoring other modes; $D$ then rejects them and $G$ jumps to another mode |
| Instability | simultaneous gradient steps on a game need not converge; for $\min_x\max_yxy$ the iterates spiral outwards, $x^2+y^2$ multiplied by $(1+\eta^2)$ each step |
| Vanishing gradients | a too-strong $D$ leaves $G$ with almost no signal |
| Hyperparameter sensitivity | learning rates, update ratio, architecture, normalization |

*Evaluation:* there is no likelihood and the loss does not measure quality. Metrics: **Inception Score** (individually recognizable, collectively diverse), **Frechet Inception Distance** $\text{FID}=\|\boldsymbol\mu_r-\boldsymbol\mu_g\|^2+\operatorname{Tr}(\boldsymbol\Sigma_r+\boldsymbol\Sigma_g-2(\boldsymbol\Sigma_r\boldsymbol\Sigma_g)^{1/2})$ on feature vectors (lower is better), precision/recall of generated sets and human judgement; all depend on the feature extractor and sample size and none detects every failure such as memorization.

**Formulation.** *Legend:* $r,g$ real and generated feature statistics. *Meaning:* distance between two Gaussians. *Reasoning:* compares sample statistics in a feature space. *Assumptions:* features are roughly Gaussian. *Use:* benchmarking. *Example:* the program shows $x^2+y^2$ growing from $2$ to $5.41$ in $100$ steps with $\eta=0.1$ (Section 5.2).

**Short example.** A GAN trained on a three-cluster data set that outputs only one cluster has collapsed.

**Visual representation.**

| Aspect | Autoencoder | VAE | GAN |
|:--|:--|:--|:--|
| Goal | compress and reconstruct | generate with explicit latent model | generate samples that look real |
| Training signal | reconstruction error | negative ELBO | adversarial game |
| Likelihood | none | lower bound | none (implicit) |
| Latent space | unstructured | regularized, has encoder | noise $\mathbf{z}$; no encoder in the basic model |
| Sample quality | not a generator | often blurry | sharp, can lack diversity |
| Stability | stable | stable | difficult |
| Evaluation | reconstruction loss | ELBO, inspection | FID, IS, human judgement |

*The three families side by side.*

**Practical relevance.** Applications: image synthesis, super-resolution, style transfer, synthetic tabular or medical data.

### 2.12 Pointer-generator networks

**Definition.** A **pointer-generator network** can at each step either **generate** a word from the vocabulary or **copy** a source word by pointing at it with attention. Final distribution over the extended vocabulary $V\cup\{\text{source words}\}$:
$$P(w)=p_{\text{gen}}P_{\text{vocab}}(w)+(1-p_{\text{gen}})\sum_{i:\,w_i=w}a_{t,i}.$$

**Intuition.** A writer who may copy a rare name directly from the page instead of inventing or writing UNK.

**Purpose and significance.** Names, numbers and rare words in the source are absent from a fixed vocabulary; abstractive summaries must reproduce facts accurately.

**Detailed explanation.** Start from seq2seq with attention: attention $a_{t,i}=\operatorname{softmax}_i(e_{t,i})$, context $h_t^*=\sum_ia_{t,i}h_i$; vocabulary distribution $P_{\text{vocab}}=\operatorname{softmax}(V'[s_t;h_t^*]+b)$; generation probability $p_{\text{gen}}=\sigma(w_h^\top h_t^*+w_s^\top s_t+w_x^\top x_t+b_{\text{ptr}})$; copy distribution $P_{\text{copy}}(w)=\sum_{i:\,w_i=w}a_{t,i}$ (weights of repeated words add). $P_{\text{vocab}}(w)=0$ for out-of-vocabulary words. The mixture sums to $1$; the loss is $-\log P(w_t^*)$, defined also for source-only words. $p_{\text{gen}}\to1$: plain generator; $\to0$: pure copier. *Coverage (supplementary):* $c_{t,i}=\sum_{t'<t}a_{t',i}$ is fed into the attention score and a penalty $\sum_i\min(a_{t,i},c_{t,i})$ discourages attending again to covered positions.

**Types and classifications.**

| Aspect | Attention encoder-decoder | Pointer-generator |
|:--|:--|:--|
| Output space | fixed vocabulary $V$ | $V\cup$ source words |
| Rare/unseen words | UNK or wrong word | copied exactly |
| Extra components | none | gate $p_{\text{gen}}$, copy distribution; coverage optional |
| Factual reproduction | weaker | stronger |
| Typical risk | hallucination, UNK | copies too much, repetition without coverage |

**Formulation.** *Legend:* $a_{t,i}$ attention on source position $i$. *Meaning:* mixture of generating and copying. *Reasoning:* law of total probability over the two modes. *Assumptions:* the gate learns when to copy. *Use:* summarization, dialogue. *Example:* source [Germany, beat, Zorblax, today], $a=(0.05,0.10,0.75,0.10)$, $P_{\text{vocab}}=(0.05,0.15,0.30,0.20,0.10,0.20)$ over (Germany, beat, won, the, today, UNK), $p_{\text{gen}}=0.3$: $P(\text{Zorblax})=0.7\cdot0.75=0.525$, $P(\text{beat})=0.045+0.070=0.115$, sum $1$. With $p_{\text{gen}}=0.9$ and $P_{\text{vocab}}(\text{the})=0.75$, $P(\text{the})=0.675$ while $P(\text{Zorblax})=0.075$ (Section 5.3).

**Short example.** A plain generator would give "Zorblax" probability $0$ (and UNK $0.2$); the pointer-generator gives it $0.525$.

**Visual representation.**

```mermaid
flowchart LR
    ENC["Encoder states h_i"] --> ATT["Attention a_t over source positions"]
    DEC["Decoder state s_t"] --> ATT
    ATT --> CTX["Context h*_t"]
    CTX --> PV["Vocabulary distribution P_vocab"]
    DEC --> PV
    CTX --> PG["Gate p_gen"]
    DEC --> PG
    PV -->|"times p_gen"| MIX["Final P(w)"]
    PG --> MIX
    ATT -->|"times 1 - p_gen, added per word"| MIX
```

*Figure 5. A pointer-generator step: a generation path through the vocabulary softmax and a copy path from attention weights re-assigned to word identities.*

**Practical relevance.** Extra cost $O(S)$ per step (scatter-add of attention onto word types), output size at most $|V|+S$; applications are abstractive summarization, headline generation, question generation and data-to-text.

### 2.13 Transformers: motivation, embeddings and positional encoding

**Definition.** A **Transformer** builds sequence models from attention and feed-forward layers only, with no recurrence. Token ids map to learned embeddings of size $d_{\text{model}}$ and a **positional encoding** is added:
$$PE_{(pos,2i)}=\sin\!\Big(\frac{pos}{10000^{2i/d_{\text{model}}}}\Big),\quad PE_{(pos,2i+1)}=\cos\!\Big(\frac{pos}{10000^{2i/d_{\text{model}}}}\Big).$$

**Intuition.** Let every word look at every other word in one step, and tell the model each word's position explicitly.

**Purpose and significance.** RNN computation runs one step after another (no parallelism across positions) and distant information passes through many recurrent steps. In a Transformer every position interacts with every other in a path of length $O(1)$ and all positions are processed in parallel.

**Detailed explanation.** Self-attention treats its input as a *set*: permuting the tokens just permutes the outputs (Section 5.3 checks this), so order must be injected. Different dimensions use different wavelengths (from $2\pi$ up to $10000\cdot2\pi$), like clock digits, and $PE_{pos+k}$ is a linear function of $PE_{pos}$, which lets the model learn relative offsets. *(Supplementary)* Learned position embeddings work equally well.

**Types and classifications.** Sinusoidal versus learned positions.

**Formulation.** *Legend:* $pos$ position, $i$ dimension pair. *Meaning:* a unique, smoothly varying vector per position. *Reasoning:* multi-scale sine and cosine. *Assumptions:* bounded length. *Use:* added to embeddings. *Example:* $d_{\text{model}}=4$:

| Position | $\sin(pos)$ | $\cos(pos)$ | $\sin(pos/100)$ | $\cos(pos/100)$ |
|:--|:--|:--|:--|:--|
| 0 | 0 | 1 | 0 | 1 |
| 1 | 0.8415 | 0.5403 | 0.0100 | 1.0000 |
| 2 | 0.9093 | $-0.4161$ | 0.0200 | 0.9998 |

**Short example.** The dot product $PE_p\cdot PE_{p+5}$ depends only on the offset $5$ ($23.504$ for $p=0,10,30$ at $d=64$).

**Visual representation.**

```mermaid
flowchart LR
    T["Token ids"] --> E["Embedding"]
    P["Positional encoding"] --> S(("add"))
    E --> S
    S --> X["Input to the first layer"]
```

*Embeddings plus positions form the Transformer input.*

**Practical relevance.** Without positions a Transformer cannot distinguish "dog bites man" from "man bites dog".

### 2.14 Scaled dot-product and multi-head attention

**Definition.** With $X\in\mathbb{R}^{n\times d_{\text{model}}}$: $Q=XW_Q$, $K=XW_K$, $V=XW_V$ and
$$\operatorname{Attention}(Q,K,V)=\operatorname{softmax}\!\Big(\frac{QK^\top}{\sqrt{d_k}}\Big)V.$$
**Multi-head:** $\operatorname{MultiHead}(X)=\operatorname{Concat}(\text{head}_1..\text{head}_h)W_O$ with $\text{head}_j=\operatorname{Attention}(XW_Q^{(j)},XW_K^{(j)},XW_V^{(j)})$.

**Intuition.** Each token asks a question (query), advertises what it offers (key) and carries information (value); one head produces one weighting pattern, several heads track different relations (syntax, nearby words, coreference).

**Purpose and significance.** It lets every position gather information from all others in parallel.

**Detailed explanation.**

| Matrix | Shape | Meaning |
|:--|:--|:--|
| $X$ | $n\times d_{\text{model}}$ | input token vectors |
| $W_Q,W_K$ | $d_{\text{model}}\times d_k$ | projections to queries and keys |
| $W_V$ | $d_{\text{model}}\times d_v$ | projection to values |
| $QK^\top$ | $n\times n$ | score between every pair of tokens |
| Output | $n\times d_v$ | row $i$ is a weighted average of value rows |

The $\sqrt{d_k}$ scaling keeps score variance at 1 (Module 3). In self-attention queries, keys and values come from the same sequence but with separate projections. With $d_k=d_v=d_{\text{model}}/h$ the multi-head cost equals one full-width head; $W_O\in\mathbb{R}^{d_{\text{model}}\times d_{\text{model}}}$ mixes the heads; the layer has $4d_{\text{model}}^2$ weights (without biases). For $d_{\text{model}}=512$, $h=8$: $d_k=64$.

**Types and classifications.** Self-attention, cross-attention (queries from the decoder, keys and values from the encoder), masked self-attention.

**Formulation.** *Legend:* above. *Meaning:* content-based mixing. *Reasoning:* softmax of scaled similarities. *Assumptions:* dot-product similarity is meaningful. *Use:* every Transformer layer. *Example:* $X=\begin{bmatrix}1&0\\0&1\\1&1\end{bmatrix}$, $W_Q=W_K=W_V=I$, $d_k=2$:

| Token | Attention weights | Output |
|:--|:--|:--|
| 1 | (0.401, 0.198, 0.401) | (0.802, 0.599) |
| 2 | (0.198, 0.401, 0.401) | (0.599, 0.802) |
| 3 | (0.248, 0.248, 0.504) | (0.752, 0.752) |

With a causal mask the rows become $(1,0,0)$, $(0.330,0.670,0)$, $(0.248,0.248,0.504)$ and the outputs $(1,0)$, $(0.330,0.670)$, $(0.752,0.752)$ (Section 5.3).

**Short example.** Cost: $QK^\top$ is $O(n^2d_k)$ and the weight matrix needs $O(n^2)$ memory.

**Visual representation.**

```mermaid
flowchart LR
    Q["Q"] --> MM1["Q times K transpose"]
    K["K"] --> MM1
    MM1 --> SC["Divide by sqrt of d_k"]
    SC --> MK["Mask (optional)"]
    MK --> SM["softmax per row"]
    SM --> MM2["times V"]
    V["V"] --> MM2
    MM2 --> OUT["Output n by d_v"]
```

*Figure 6. Scaled dot-product attention.*

**Practical relevance.** Heads specialise; pruning studies show that some are redundant *(supplementary)*.

### 2.15 Transformer layers, layouts and masks

**Definition.** Each layer combines multi-head attention and a **position-wise feed-forward network** $\operatorname{FFN}(x)=\max(0,xW_1+b_1)W_2+b_2$ ($d_{ff}=4d_{\text{model}}$) with **residual connections** $x+\operatorname{Sublayer}(x)$ and **layer normalization** $\operatorname{LN}(x)=\gamma\odot\frac{x-\mu}{\sqrt{\sigma^2+\epsilon}}+\beta$ over the features of one token.

**Intuition.** Attention mixes information across positions, the FFN transforms it within each position, residuals give gradients a direct route, normalization keeps scales stable.

**Purpose and significance.** These pieces make deep stacks trainable, the same idea as the additive memory path of the LSTM.

**Detailed explanation.** *Encoder layer:* self-attention $\to$ add and norm $\to$ FFN $\to$ add and norm, stacked $N$ times ($N=6$ originally). *Decoder layer:* *masked* self-attention $\to$ add and norm $\to$ **cross-attention** $\to$ add and norm $\to$ FFN $\to$ add and norm; a final linear layer and softmax give the vocabulary distribution. Post-LN is $\operatorname{LN}(x+\operatorname{Sublayer}(x))$; pre-LN eases very deep models *(supplementary)*. **Masks** set masked scores to $-\infty$ (in practice $-10^9$) before the softmax: a **padding mask** hides padding keys; a **causal (look-ahead) mask** hides entries above the diagonal so that position $t$ sees only positions $\le t$ and cannot "see the answer" in training.

**Types and classifications.**

| Layout | Attention | Typical use |
|:--|:--|:--|
| Encoder-only | bidirectional self-attention | representations, classification, tagging, retrieval (BERT-style) |
| Decoder-only | causal self-attention | text generation, language modelling (GPT-style) |
| Encoder-decoder | encoder self-attention; decoder causal self-attention and cross-attention | translation, summarization |

**Formulation.** *Legend:* $\gamma,\beta$ learned scale and shift. *Meaning:* per-token standardization. *Reasoning:* stabilizes activations. *Assumptions:* statistics over features, not over the batch. *Use:* after each sublayer. *Example:* $x=(1,2,3,6)$: $\mu=3$, $\sigma^2=3.5$, $\operatorname{LN}(x)\approx(-1.07,-0.53,0,1.60)$ (Section 5.3).

**Short example.** An encoder layer with $d_{\text{model}}=512$, $d_{ff}=2048$ has $3{,}152{,}384$ parameters (Section 5.3), about two thirds in the FFN.

**Visual representation.**

```mermaid
flowchart LR
    SRC["Source tokens"] --> E1["Embedding + positions"]
    E1 --> ENC["Encoder x N<br/>self-attention, FFN"]
    TGT["Target tokens shifted right"] --> E2["Embedding + positions"]
    subgraph DEC["Decoder x N"]
        MS["Masked self-attention"] --> CA["Cross-attention"]
        CA --> FF["FFN"]
    end
    E2 --> MS
    ENC -->|"keys and values"| CA
    FF --> LS["Linear + softmax over vocabulary"]
```

*Figure 7. Encoder-decoder Transformer. Each box inside is followed by a residual connection and layer normalization (not drawn).*

**Practical relevance.** Encoder-only models give contextual representations (Module 5), decoder-only models power chat systems.

### 2.16 Training, inference, complexity and comparison with RNNs

**Definition.** Training uses the token-level cross-entropy of Section 2.1; because the target is known and the causal mask enforces left-to-right dependence, **all target positions are computed in one parallel pass**. At inference the decoder runs autoregressively, one token at a time (greedy or beam search); keys and values of generated tokens are cached *(supplementary)*.

**Intuition.** Teacher forcing without any sequential loop.

**Purpose and significance.** Parallel training is the main practical advantage over recurrent decoders.

**Detailed explanation.** Typical training details *(supplementary)*: Adam with learning-rate warm-up, dropout, label smoothing. For sequence length $n$ and width $d$:

| Layer | Time | Memory for interactions | Sequential operations | Max path between positions |
|:--|:--|:--|:--|:--|
| Self-attention | $O(n^2d)$ | $O(n^2)$ | $O(1)$ | $O(1)$ |
| Recurrent | $O(nd^2)$ | $O(n)$ | $O(n)$ | $O(n)$ |
| FFN sublayer | $O(nd\,d_{ff})$ | - | $O(1)$ | - |

Self-attention is cheaper than recurrence when $n<d$ ($n=100$, $d=512$: $5.1\times10^6$ vs $2.6\times10^7$) and more expensive for long sequences ($n=2000$: $2.0\times10^9$ vs $5.2\times10^8$); the attention matrix of $n=4096$ has $1.7\times10^7$ entries per head per layer, so context length is limited by quadratic cost (remedies: sparse or sliding-window attention, linear attention, memory-efficient exact kernels; *supplementary*).

**Types and classifications.**

| Aspect | RNN/LSTM encoder-decoder with attention | Transformer |
|:--|:--|:--|
| Processing | one step after another | all positions in parallel (training) |
| Path between distant tokens | $O(n)$ | $O(1)$ |
| Order information | built in | must be added |
| Cost per layer | $O(nd^2)$ | $O(n^2d)$ |
| Memory with length | $O(n)$ | $O(n^2)$ for scores |
| Inference | constant state per step | attends to all earlier tokens (cache grows) |
| Typical downside | slow training, vanishing gradients | quadratic cost, data hungry |

**Formulation.** *Legend:* $n$ length, $d$ width. *Meaning:* asymptotic costs. *Reasoning:* $n^2$ pair scores of size $d$ versus $n$ steps of $d\times d$. *Assumptions:* dense attention. *Use:* choosing an architecture. *Example:* crossover at $n=d$.

**Short example.** Applications: encoder-decoder Transformers for translation, decoder-only or encoder-decoder models for conversation, encoder-only models for text representation (Modules 5.2 and 8.3).

**Visual representation.**

```mermaid
flowchart LR
    TR["Training: target known"] --> PAR["One parallel pass with causal mask"]
    INF["Inference: target unknown"] --> AR["One token at a time, feed back"]
```

*Parallel training versus sequential inference.*

**Practical relevance.** Long-context research is largely about reducing the $O(n^2)$ term.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Three ways to train a generator

Autoregressive models maximize an exact likelihood (stable, but sampling is sequential); VAEs maximize a lower bound on a latent-variable likelihood (stable, with blurry outputs and a regularized latent space); GANs avoid likelihoods and train an adversarial game (sharp samples, unstable). The choice is a trade between exact probabilities, sample quality, training stability and speed.

### 3.2 Why beam search helps and where it fails

The most probable sequence is not the product of locally best tokens (Section 2.2). Beam search reduces this gap but is still approximate, tends towards generic outputs for open-ended tasks and needs length normalization.

### 3.3 The tension inside the ELBO

Reconstruction pushes the encoder to carry information about $\mathbf{x}$ (small $\sigma$, distinct $\mu$); the KL term pushes every encoding towards $\mathcal{N}(\mathbf{0},\mathbf{I})$. Their balance determines both reconstruction fidelity and how well prior samples decode, and when the decoder is strong enough the KL wins entirely (collapse).

### 3.4 The adversarial game as a dynamical system

Descent-ascent on a game is not gradient descent on a loss: the simplest bilinear game spirals outward ($x^2+y^2$ grows by $(1+\eta^2)$ per step). Practical GAN training works only through additional structure (non-saturating loss, normalization, balanced learning rates), and even then the dynamics may oscillate (Section 5.2).

### 3.5 Copy versus generate as a mixture model

The pointer-generator is a two-component mixture whose weights are produced by the gate. Out-of-vocabulary words are reachable only through the copy component, and repeated source words accumulate attention mass.

### 3.6 Attention without recurrence

Self-attention computes a full $n\times n$ interaction matrix: parallel, direct, but quadratic and order-blind without positional encodings. Residual connections and layer normalization make deep stacks trainable.

### 3.7 Boundary conditions and special cases

$B=1$ beam search is greedy; $\tau\to0$ sampling is greedy and $\tau\to\infty$ is uniform; $\sigma\to0$ makes the VAE a deterministic autoencoder (KL $\to\infty$); $p_{\text{gen}}\in\{0,1\}$ gives a pure copier or generator; with one head and no positions a Transformer layer is a permutation-equivariant set function.

---

## 4. Mathematical Foundations and Derivations

### 4.1 The ELBO and the exact gap

*Statement.* $\log p_\theta(\mathbf{x})=\text{ELBO}+\mathrm{KL}(q_\phi(\mathbf{z}\mid\mathbf{x})\|p_\theta(\mathbf{z}\mid\mathbf{x}))$.

*Jensen route.* $\log p_\theta(\mathbf{x})=\log\int q_\phi(\mathbf{z}\mid\mathbf{x})\frac{p_\theta(\mathbf{x},\mathbf{z})}{q_\phi(\mathbf{z}\mid\mathbf{x})}d\mathbf{z}\ge\mathbb{E}_{q_\phi}\big[\log\frac{p_\theta(\mathbf{x},\mathbf{z})}{q_\phi(\mathbf{z}\mid\mathbf{x})}\big]$ because $\log$ is concave. With $p_\theta(\mathbf{x},\mathbf{z})=p_\theta(\mathbf{x}\mid\mathbf{z})p(\mathbf{z})$ the right side splits into reconstruction minus KL.

*Exact identity.* Write $\log p_\theta(\mathbf{x},\mathbf{z})=\log p_\theta(\mathbf{z}\mid\mathbf{x})+\log p_\theta(\mathbf{x})$ inside the expectation: ELBO $=\log p_\theta(\mathbf{x})-\mathrm{KL}(q_\phi\|p_\theta(\mathbf{z}\mid\mathbf{x}))$. Since a KL divergence is $\ge0$, the ELBO is a lower bound, tight iff $q_\phi$ is the true posterior. *Worked check:* Section 5.1 (linear-Gaussian model).

### 4.2 Closed-form Gaussian KL

For one dimension, $q=\mathcal{N}(\mu,\sigma^2)$, $p=\mathcal{N}(0,1)$: $\mathrm{KL}=\mathbb{E}_q[\ln q-\ln p]=\mathbb{E}_q[-\tfrac12\ln\sigma^2-\tfrac{(z-\mu)^2}{2\sigma^2}+\tfrac{z^2}2]=-\tfrac12\ln\sigma^2-\tfrac12+\tfrac12(\mu^2+\sigma^2)$, using $\mathbb{E}_q[(z-\mu)^2]=\sigma^2$ and $\mathbb{E}_q[z^2]=\mu^2+\sigma^2$. For $k$ independent dimensions the terms add.

### 4.3 Optimal discriminator and the JSD

For fixed $G$ maximize pointwise $f(D)=p_{\text{data}}\log D+p_g\log(1-D)$: $f'(D)=\frac{p_{\text{data}}}{D}-\frac{p_g}{1-D}=0\Rightarrow D^*=\frac{p_{\text{data}}}{p_{\text{data}}+p_g}$. Substituting, with $m=\tfrac12(p_{\text{data}}+p_g)$:
$$V(D^*,G)=\mathbb{E}_{p_{\text{data}}}\Big[\log\frac{p_{\text{data}}}{2m}\Big]+\mathbb{E}_{p_g}\Big[\log\frac{p_g}{2m}\Big]=-\log4+\mathrm{KL}(p_{\text{data}}\|m)+\mathrm{KL}(p_g\|m)=-\log4+2\,\mathrm{JSD}.$$
The JSD is $\ge0$ and zero only when $p_g=p_{\text{data}}$, so $-\log4$ is the global minimum.

### 4.4 Non-saturating gradient

With $D=\sigma(a)$: $\frac{d}{da}\log(1-\sigma(a))=-\sigma(a)$ and $\frac{d}{da}[-\log\sigma(a)]=-(1-\sigma(a))$ (magnitude $1-\sigma(a)$). As $a\to-\infty$ the first tends to $0$ and the second to $1$.

### 4.5 The descent-ascent spiral

For $\min_x\max_yxy$ the updates $x'=x-\eta y$, $y'=y+\eta x$ give $x'^2+y'^2=(x^2+y^2)(1+\eta^2)$, since the cross terms $-2\eta xy+2\eta xy$ cancel. The distance to the equilibrium $(0,0)$ grows geometrically.

### 4.6 Mixture normalization in the pointer-generator

$\sum_wP(w)=p_{\text{gen}}\sum_wP_{\text{vocab}}(w)+(1-p_{\text{gen}})\sum_i a_{t,i}=p_{\text{gen}}+(1-p_{\text{gen}})=1$, because the copy mass is distributed over the source positions that sum to $1$.

### 4.7 Attention parameter and cost counts

Multi-head attention has four $d_{\text{model}}\times d_{\text{model}}$ matrices: $4d_{\text{model}}^2$ weights (plus $4d_{\text{model}}$ biases). The FFN has $2d_{\text{model}}d_{ff}+d_{ff}+d_{\text{model}}$. An encoder layer adds two layer norms, $2\cdot2d_{\text{model}}$. For $d_{\text{model}}=512$, $d_{ff}=2048$: $1{,}050{,}624+2{,}099{,}712+2048=3{,}152{,}384$.

---

## 5. Executable Models (Python)

### 5.1 Decoding, the VAE loss, the ELBO identity and interpolation

**Pseudocode.**

```text
beam search B=1 and B=2 on the toy table; exhaustive size |V|^T
length-normalized scores; softmax(z / tau)
KL <- 0.5 sum(mu^2 + s^2 - 1 - log s^2)
z <- mu + s eps; loss <- 0.5 (x - (w z + b))^2 + KL
analytic gradient (chain rule) versus central finite differences
one gradient step; Monte Carlo estimate of the KL
linear-Gaussian model: ELBO(q) for three choices of q
interpolation between two means
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

# --- beam search vs greedy on the toy table
P = {"": {"a": .5, "b": .4, "e": .1},
     "a": {"a": .3, "b": .3, "e": .4},
     "b": {"a": .05, "b": .05, "e": .9}}
def beam_search(B, steps=2):
    beams, done = [("", 1.0)], []
    for _ in range(steps):
        cand = [(h + t, p * q) for h, p in beams
                for t, q in P[h[-1:]].items()]
        cand.sort(key=lambda c: -c[1])
        beams = []
        for h, p in cand[:B]:
            (done if h.endswith("e") else beams).append((h, p))
    return max(done, key=lambda c: c[1])
for B in (1, 2):
    h, p = beam_search(B)
    print("B=%d -> %s  prob %.3f" % (B, h, p))

# --- length normalization and temperature
lp = np.log([0.05, 0.02]); n = np.array([3, 5])
print("raw", lp, " per token", lp / n)
def sm(z, tau):
    e = np.exp(z / tau - (z / tau).max()); return e / e.sum()
z = np.array([2., 1., 0.])
for tau in (0.5, 1.0, 2.0):
    print("tau %.1f" % tau, sm(z, tau))
print("exhaustive search size |V|=30000,T=20: %.1e" % (3e4 ** 20))

# --- VAE: closed-form KL, reparameterization, worked example
kl = lambda mu, s: 0.5 * np.sum(mu**2 + s**2 - 1 - np.log(s**2))
print("KL mu=(1,-1) s=(.5,2): %.3f" % kl(np.array([1., -1.]),
                                          np.array([.5, 2.])))
x, w, b = 1.5, 2.0, 1.0
eps = -0.5
def nelbo(mu, s):
    z = mu + s * eps
    return 0.5 * (x - (w * z + b)) ** 2 + kl(np.array([mu]),
                                              np.array([s]))
mu, s = 0.5, 0.8
xh = w * (mu + s * eps) + b
gmu = (xh - x) * w + mu
gs = (xh - x) * w * eps + (s - 1 / s)
h = 1e-6
fmu = (nelbo(mu + h, s) - nelbo(mu - h, s)) / (2 * h)
fs = (nelbo(mu, s + h) - nelbo(mu, s - h)) / (2 * h)
print("z %.3f xhat %.3f  KL %.4f  -ELBO %.4f"
      % (mu + s * eps, xh, kl(np.array([mu]), np.array([s])),
         nelbo(mu, s)))
print("grad analytic (%.3f, %.3f) finite diff (%.3f, %.3f)"
      % (gmu, gs, fmu, fs))
mu2, s2 = mu - 0.1 * gmu, s - 0.1 * gs
print("after one step: mu %.3f sigma %.3f  -ELBO %.4f"
      % (mu2, s2, nelbo(mu2, s2)))
rng = np.random.default_rng(0)
zs = mu + s * rng.normal(size=200000)
q = -0.5 * np.log(s**2) - (zs - mu)**2 / (2 * s**2) + zs**2 / 2
print("Monte Carlo KL %.4f vs closed form %.4f"
      % (q.mean(), kl(np.array([mu]), np.array([s]))))

# --- ELBO identity on a 1-D linear-Gaussian model (exact check)
# prior z~N(0,1), x|z ~ N(z, 1)  =>  x ~ N(0,2), z|x ~ N(x/2, 1/2)
x0 = 1.0
logpx = -0.5 * np.log(2 * np.pi * 2) - x0**2 / 4
for m, sd in ((0.5, np.sqrt(0.5)), (0.0, 1.0), (0.8, 0.5)):
    rec = -0.5 * np.log(2 * np.pi) - 0.5 * ((x0 - m)**2 + sd**2)
    klq = 0.5 * (m**2 + sd**2 - 1 - np.log(sd**2))
    print("q=N(%.2f,%.2f^2): ELBO %.4f  (log p(x)=%.4f)"
          % (m, sd, rec - klq, logpx))

# --- latent interpolation
m1, m2 = np.array([1., -1.]), np.array([-1., 1.])
for a in (0.0, 0.25, 0.5, 1.0):
    print("alpha %.2f" % a, (1 - a) * m1 + a * m2)
```

*Output:*

```text
B=1 -> ae  prob 0.200
B=2 -> be  prob 0.360
raw [-2.9957 -3.912 ]  per token [-0.9986 -0.7824]
tau 0.5 [0.8668 0.1173 0.0159]
tau 1.0 [0.6652 0.2447 0.09  ]
tau 2.0 [0.5065 0.3072 0.1863]
exhaustive search size |V|=30000,T=20: 3.5e+89
KL mu=(1,-1) s=(.5,2): 2.125
z 0.100 xhat 1.200  KL 0.1681  -ELBO 0.2131
grad analytic (-0.100, -0.150) finite diff (-0.100, -0.150)
after one step: mu 0.510 sigma 0.815  -ELBO 0.2102
Monte Carlo KL 0.1678 vs closed form 0.1681
q=N(0.50,0.71^2): ELBO -1.5155  (log p(x)=-1.5155)
q=N(0.00,1.00^2): ELBO -1.9189  (log p(x)=-1.5155)
q=N(0.80,0.50^2): ELBO -1.7021  (log p(x)=-1.5155)
alpha 0.00 [ 1. -1.]
alpha 0.25 [ 0.5 -0.5]
alpha 0.50 [0. 0.]
alpha 1.00 [-1.  1.]
```

**Reading the output.** Greedy ($B=1$) returns $ae$ with probability $0.200$ while $B=2$ finds $be$ with $0.360$. Raw log-probabilities favour the 3-token hypothesis ($-2.996$ vs $-3.912$), per-token values the 5-token one ($-0.999$ vs $-0.782$). Temperature $0.5$ gives $(0.867,0.117,0.016)$, $\tau=2$ gives $(0.507,0.307,0.186)$. Exhaustive search over $30{,}000^{20}$ sequences is $3.5\times10^{89}$. The KL for $\mu=(1,-1)$, $\sigma=(0.5,2)$ is $2.125$. In the worked VAE, $z=0.1$, $\hat x=1.2$, KL $=0.1681$, negative ELBO $0.2131$, and the analytic gradient $(-0.100,-0.150)$ equals the finite difference; one step lowers the loss to $0.2102$. The Monte Carlo KL ($0.1678$) matches the closed form. In the linear-Gaussian model the ELBO equals $\log p(x)=-1.5155$ exactly at the true posterior $\mathcal{N}(0.5,0.5)$ and is lower for other $q$ ($-1.9189$, $-1.7021$). Interpolation passes through $(0.5,-0.5)$ and the origin.

**Complexity.** Beam search $O(TB|V|)$; VAE per example one encoder and one decoder pass. **Edge cases:** $\sigma\to0$ makes the KL blow up; the finite-difference check requires $\varepsilon$ fixed.

### 5.2 GAN theory, saturation, the descent-ascent spiral and a toy GAN

**Pseudocode.**

```text
D* <- p_data / (p_data + p_g)
V <- sum p_data log D* + p_g log(1 - D*)
JSD <- (KL(p_data||m) + KL(p_g||m)) / 2; check V = -log4 + 2 JSD
gradients wrt the logit a:
  saturating -sigmoid(a); non-saturating 1 - sigmoid(a)
x, y <- x - eta y, y + eta x   (min_x max_y x y); track x^2 + y^2
toy GAN: real N(3,1); G(z) = mu + s z
D = sigmoid(w1 x + w2 x^2 + c)
    repeat: D step on real and fake; G step on -log D(G(z))
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)
sig = lambda a: 1 / (1 + np.exp(-a))

# --- optimal discriminator, V and JSD on two points
pd_, pg = np.array([.8, .2]), np.array([.4, .6])
D = pd_ / (pd_ + pg)
V = (pd_ * np.log(D) + pg * np.log(1 - D)).sum()
m = (pd_ + pg) / 2
kl = lambda p, q: (p * np.log(p / q)).sum()
jsd = 0.5 * (kl(pd_, m) + kl(pg, m))
print("D*", D, " V %.4f  -log4+2JSD %.4f" % (V, -np.log(4) + 2*jsd))

# --- saturating vs non-saturating gradient (w.r.t. logit)
for a in (-4., -2., 0., 2.):
    print("logit %4.1f  D %.3f  sat %.3f  non-sat %.3f"
          % (a, sig(a), -sig(a), 1 - sig(a)))

# --- conceptual walkthrough values
for dr, df in (([.9, .8], [.2, .3]), ([.6, .55], [.45, .5])):
    dr, df = np.array(dr), np.array(df)
    print("V %.3f  generator loss %.3f"
          % (np.log(dr).mean() + np.log(1 - df).mean(),
             -np.log(df).mean()))

# --- simultaneous gradient descent-ascent on  min_x max_y x*y
x = y = 1.0; eta = 0.1
for k in range(1, 101):
    x, y = x - eta * y, y + eta * x
    if k in (1, 10, 50, 100):
        print("step %3d  x^2+y^2 = %.3f  (1+eta^2)^k*2 = %.3f"
              % (k, x*x + y*y, 2 * (1 + eta**2) ** k))

# --- tiny 1-D GAN: real N(3,1), G(z) = mu + s z,
#     D(x) = sigmoid(w1 x + w2 x^2 + c)
rng = np.random.default_rng(0)
mu, s = 0.0, 1.0
w1, w2, c = 0.0, 0.0, 0.0
lr_d, lr_g, B = 0.05, 0.02, 128
for it in range(1, 4001):
    xr = rng.normal(3.0, 1.0, B)
    z = rng.normal(size=B); xf = mu + s * z
    for X, lab in ((xr, 1.0), (xf, 0.0)):       # D step
        err = sig(w1 * X + w2 * X**2 + c) - lab
        w1 -= lr_d * (err * X).mean() / 2
        w2 -= lr_d * (err * X**2).mean() / 2
        c -= lr_d * err.mean() / 2
    z = rng.normal(size=B); xf = mu + s * z      # G step (non-sat.)
    a = w1 * xf + w2 * xf**2 + c
    dx = -(1 - sig(a)) * (w1 + 2 * w2 * xf)      # d(-log D)/dx
    mu -= lr_g * dx.mean(); s -= lr_g * (dx * z).mean()
    if it in (1, 500, 1000, 2000, 4000):
        print("iter %4d  G mean %.2f std %.2f" % (it, mu, abs(s)))
```

*Output:*

```text
D* [0.6667 0.25  ]  V -1.2137  -log4+2JSD -1.2137
logit -4.0  D 0.018  sat -0.018  non-sat 0.982
logit -2.0  D 0.119  sat -0.119  non-sat 0.881
logit  0.0  D 0.500  sat -0.500  non-sat 0.500
logit  2.0  D 0.881  sat -0.881  non-sat 0.119
V -0.454  generator loss 1.407
V -1.200  generator loss 0.746
step   1  x^2+y^2 = 2.020  (1+eta^2)^k*2 = 2.020
step  10  x^2+y^2 = 2.209  (1+eta^2)^k*2 = 2.209
step  50  x^2+y^2 = 3.289  (1+eta^2)^k*2 = 3.289
step 100  x^2+y^2 = 5.410  (1+eta^2)^k*2 = 5.410
iter    1  G mean 0.00 std 1.00
iter  500  G mean 2.68 std 1.03
iter 1000  G mean 3.11 std 0.53
iter 2000  G mean 2.82 std 0.98
iter 4000  G mean 2.79 std 0.97
```

**Reading the output.** For $p_{\text{data}}=(0.8,0.2)$, $p_g=(0.4,0.6)$: $D^*=(0.667,0.25)$ and $V=-1.2137$, equal to $-\log4+2\,\text{JSD}$. The gradient table reproduces Section 2.10. The walkthrough values are $V=-0.454$ (generator loss $1.407$) and $V=-1.200$ ($0.746$). In the descent-ascent game $x^2+y^2$ grows exactly as $2(1+\eta^2)^k$ (from $2$ to $5.41$ in $100$ steps). In the toy GAN the generator mean moves from $0$ towards the real mean $3$ ($2.68$ at iteration $500$) but the generator std dips to $0.53$ at iteration $1000$, a transient partial collapse, and ends at mean $2.79$, std $0.97$: close to the target but not exact, which is typical GAN behaviour (results depend on the seed and learning rates).

**Complexity.** $O(B)$ per toy-GAN step. **Edge cases:** the logistic discriminator with two features is far weaker than a real network; the demonstration shows dynamics, not performance.

### 5.3 Pointer-generator mixture, self-attention, positions and sizes

**Pseudocode.**

```text
P(w) <- p_gen P_vocab(w) + (1 - p_gen) * sum of attention on w
scenario A: p_gen = 0.3; scenario B: p_gen = 0.9; coverage penalty
self-attention: S <- Q K' / sqrt(d_k); optional causal mask;
    A <- softmax rows; out <- A V
check: permuting the inputs permutes the outputs
PE(pos, 2i) <- sin, PE(pos, 2i+1) <- cos; layer norm
encoder-layer parameter count; cost n^2 d vs n d^2
```

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

# --- pointer-generator: scenario A and B (Zorblax example)
vocab = ["Germany", "beat", "won", "the", "today", "UNK"]
src = ["Germany", "beat", "Zorblax", "today"]
a = [0.05, 0.10, 0.75, 0.10]
def mix(p_vocab, p_gen):
    fin = {w: p_gen * p for w, p in zip(vocab, p_vocab)}
    for w, ai in zip(src, a):
        fin[w] = fin.get(w, 0.0) + (1 - p_gen) * ai
    return fin
A = mix([.05, .15, .30, .20, .10, .20], 0.3)
for k, v in sorted(A.items(), key=lambda t: -t[1]):
    print("%-8s %.3f" % (k, v))
print("sum %.3f" % sum(A.values()))
Bm = mix([.02, .03, .10, .75, .05, .05], 0.9)
print("B: the %.3f  Zorblax %.3f" % (Bm["the"], Bm["Zorblax"]))
cov = np.array([0, 0, 0.7, 0]); att = np.array(a)
print("coverage penalty %.2f" % np.minimum(att, cov).sum())

# --- self-attention: scaled scores, weights, causal mask
def smr(S):
    e = np.exp(S - S.max(1, keepdims=True))
    return e / e.sum(1, keepdims=True)
def attn(X, Wq, Wk, Wv, causal=False):
    Q, K, V = X @ Wq, X @ Wk, X @ Wv
    S = Q @ K.T / np.sqrt(K.shape[1])
    if causal:
        S = np.where(np.triu(np.ones_like(S), 1) == 1, -1e9, S)
    A = smr(S); return A, A @ V
X = np.array([[1., 0.], [0., 1.], [1., 1.]]); I = np.eye(2)
for cz in (False, True):
    A_, O = attn(X, I, I, I, cz)
    print("causal" if cz else "full  ")
    print(A_); print(O)

# --- permutation equivariance without positions
rng = np.random.default_rng(0)
Xr = rng.normal(size=(5, 4)); Wq, Wk, Wv = (rng.normal(size=(4, 4))
                                            for _ in range(3))
perm = np.array([3, 1, 4, 0, 2])
_, O1 = attn(Xr, Wq, Wk, Wv)
_, O2 = attn(Xr[perm], Wq, Wk, Wv)
print("permuting inputs permutes outputs:",
      np.allclose(O1[perm], O2))

# --- sinusoidal positional encoding
def pe(pos, d):
    i = np.arange(d // 2)
    ang = pos / 10000 ** (2 * i / d)
    out = np.zeros(d)
    out[0::2] = np.sin(ang)
    out[1::2] = np.cos(ang)
    return out
print("PE d=4 pos 1:", pe(1, 4))
print("PE d=4 pos 2:", pe(2, 4))
d = 64
Pm = np.array([pe(p, d) for p in range(40)])
dots = [Pm[p] @ Pm[p + 5] for p in (0, 10, 30)]
print("dot(PE_p, PE_p+5) for p=0,10,30:", np.round(dots, 3))

# --- layer normalization
xl = np.array([1., 2., 3., 6.])
ln = (xl - xl.mean()) / np.sqrt(xl.var() + 1e-5)
print("mean %.1f var %.2f  LN" % (xl.mean(), xl.var()), ln)

# --- parameter counts and cost crossover
dm, ff = 512, 2048
mha = 4 * (dm * dm + dm)
ffn = dm * ff + ff + ff * dm + dm
print("encoder layer params", mha + ffn + 2 * 2 * dm)
for n in (100, 2000):
    print("n %4d  self-attn n^2 d %.2e  recurrent n d^2 %.2e"
          % (n, n**2 * dm, n * dm**2))
print("attention matrix n=4096: %.2e entries" % 4096**2)
```

*Output:*

```text
Zorblax  0.525
beat     0.115
today    0.100
won      0.090
the      0.060
UNK      0.060
Germany  0.050
sum 1.000
B: the 0.675  Zorblax 0.075
coverage penalty 0.70
full  
[[0.4011 0.1978 0.4011]
 [0.1978 0.4011 0.4011]
 [0.2483 0.2483 0.5035]]
[[0.8022 0.5989]
 [0.5989 0.8022]
 [0.7517 0.7517]]
causal
[[1.     0.     0.    ]
 [0.3302 0.6698 0.    ]
 [0.2483 0.2483 0.5035]]
[[1.     0.    ]
 [0.3302 0.6698]
 [0.7517 0.7517]]
permuting inputs permutes outputs: True
PE d=4 pos 1: [0.8415 0.5403 0.01   1.    ]
PE d=4 pos 2: [ 0.9093 -0.4161  0.02    0.9998]
dot(PE_p, PE_p+5) for p=0,10,30: [23.504 23.504 23.504]
mean 3.0 var 3.50  LN [-1.069  -0.5345  0.      1.6036]
encoder layer params 3152384
n  100  self-attn n^2 d 5.12e+06  recurrent n d^2 2.62e+07
n 2000  self-attn n^2 d 2.05e+09  recurrent n d^2 5.24e+08
attention matrix n=4096: 1.68e+07 entries
```

**Reading the output.** In scenario A "Zorblax" gets $0.525$ (copy only) and the probabilities sum to $1$; in scenario B "the" gets $0.675$ and "Zorblax" only $0.075$. The coverage penalty is $0.70$. The attention rows reproduce the table of Section 2.14, and the causal mask zeroes the upper triangle while keeping rows normalized. Permuting the inputs permutes the outputs (`True`), which is why positions are needed. The positional-encoding values match the table and $PE_p\cdot PE_{p+5}=23.504$ for all tested $p$. Layer norm of $(1,2,3,6)$ gives $(-1.069,-0.535,0,1.604)$. An encoder layer has $3{,}152{,}384$ parameters; self-attention costs $5.12\times10^6$ vs $2.62\times10^7$ for recurrence at $n=100$, and $2.05\times10^9$ vs $5.24\times10^8$ at $n=2000$.

**Complexity.** Attention $O(n^2d)$. **Edge cases:** a fully masked row would make the softmax undefined (guard with at least the diagonal visible); the masking constant $-10^9$ must exceed the score range.

---

## 6. Worked Examples and Problem Solving

### 6.1 A one-dimensional VAE: loss, gradients through reparameterization and a step

**Problem.** A 1-D VAE models $x=1.5$. The encoder gives $\mu=0.5$, $\sigma=0.8$. The decoder is $\hat x=wz+b$ with $w=2$, $b=1$ and a unit-variance Gaussian likelihood (reconstruction term $\tfrac12(x-\hat x)^2$). The prior is $\mathcal{N}(0,1)$ and the noise sample is $\varepsilon=-0.5$. (a) KL. (b) $z$. (c) Reconstruction. (d) Negative ELBO. (e) $\partial\mathcal{L}/\partial\mu$, $\partial\mathcal{L}/\partial\sigma$ with a numerical check. (f) One step with $\eta=0.1$. (g) Why the trick, and cost.

**Approach.** $\mathcal{L}=\tfrac12(x-wz-b)^2+\tfrac12(\mu^2+\sigma^2-1-\ln\sigma^2)$ with $z=\mu+\sigma\varepsilon$.

**(a)** $\mathrm{KL}=\tfrac12(0.25+0.64-1-\ln0.64)=\tfrac12(-0.11+0.4463)=0.1681$. **(b)** $z=0.5+0.8(-0.5)=0.1$. **(c)** $\hat x=2(0.1)+1=1.2$, error $0.3$, reconstruction $\tfrac12(0.3)^2=0.045$. **(d)** $\mathcal{L}=0.045+0.1681=0.2131$.

**(e)** With $\partial z/\partial\mu=1$, $\partial z/\partial\sigma=\varepsilon$ and $\partial\mathcal{L}_{\text{rec}}/\partial z=(\hat x-x)w=-0.6$:
$$\frac{\partial\mathcal{L}}{\partial\mu}=-0.6+\mu=-0.10,\qquad\frac{\partial\mathcal{L}}{\partial\sigma}=-0.6\varepsilon+\Big(\sigma-\frac1\sigma\Big)=0.30+(0.8-1.25)=-0.15.$$
Central differences give $-0.1000$ and $-0.1500$. *Interpretation:* $\partial\mathcal{L}/\partial\mu<0$ because the reconstruction ($1.2$) is below the target ($1.5$) and raising $z$ raises $\hat x$, outweighing the KL pull of $\mu$ towards $0$; $\partial\mathcal{L}/\partial\sigma<0$ because the KL wants $\sigma$ closer to $1$.

**(f)** $\mu\leftarrow0.5-0.1(-0.10)=0.51$, $\sigma\leftarrow0.8-0.1(-0.15)=0.815$; with the same $\varepsilon$ the loss is $0.2102<0.2131$ (with fresh noise the loss decreases only on average).

**(g)** Without the trick the sampling node has no derivative with respect to $\mu,\sigma$; with it the randomness is the external $\varepsilon$. The closed-form KL avoids sampling noise ($0.1681$ vs Monte Carlo $0.1678$). Cost: one encoder pass, one decoder pass and $O(k)$ for the KL.

### 6.2 GAN: optimal discriminator and the generator's learning signal

**Problem.** $p_{\text{data}}=(0.8,0.2)$, $p_g=(0.4,0.6)$ over two points. Find $D^*$, verify $V=-\log4+2\,\mathrm{JSD}$, and compare generator gradients at logit $a=-4$.

**Solution.** $D^*=(0.667,0.25)$. $V=0.8\ln0.667+0.2\ln0.25+0.4\ln0.333+0.6\ln0.75=-0.3244-0.2773-0.4394-0.1726=-1.2137$. With $m=(0.6,0.4)$: $\mathrm{KL}(p_{\text{data}}\|m)=0.0915$, $\mathrm{KL}(p_g\|m)=0.0811$, $\mathrm{JSD}=0.0863$ and $-1.3863+0.1726=-1.2137$. At $a=-4$: saturating gradient $-0.018$, non-saturating $0.982$, about $55$ times stronger. *Interpretation:* $V$ is above $-\log4$, so the generator is not yet perfect.

### 6.3 Pointer-generator step: copy versus generate

**Problem.** Source [Germany, beat, Zorblax, today], attention $a=(0.05,0.10,0.75,0.10)$, vocabulary (Germany, beat, won, the, today, UNK) with $P_{\text{vocab}}=(0.05,0.15,0.30,0.20,0.10,0.20)$ and $p_{\text{gen}}=0.3$. Compute the final distribution.

**Solution.**

| Word | Generate part | Copy part | Final |
|:--|:--|:--|:--|
| **Zorblax** | 0 (not in $V$) | $0.7\cdot0.75=0.525$ | **0.525** |
| beat | $0.3\cdot0.15=0.045$ | $0.7\cdot0.10=0.070$ | 0.115 |
| today | $0.030$ | $0.070$ | 0.100 |
| won | $0.090$ | 0 | 0.090 |
| the | $0.060$ | 0 | 0.060 |
| UNK | $0.060$ | 0 | 0.060 |
| Germany | $0.015$ | $0.035$ | 0.050 |
| **Sum** | | | **1.000** |

*Interpretation:* a plain generator could only emit UNK ($0.2$); the model copies "Zorblax" with probability $0.525$. With $p_{\text{gen}}=0.9$ and a function-word vocabulary distribution the same attention is overridden (Section 5.3).

---

## 7. Comparative Analysis

### 7.1 Autoencoder, VAE and GAN

See the table in Section 2.11. The fundamental differences: an AE has no generative model; a VAE optimizes a likelihood bound with an explicit latent model; a GAN uses a learned critic and no likelihood, trading stability for sharpness.

### 7.2 Greedy, beam and sampling

| Method | Idea | Best for | Risk |
|:--|:--|:--|:--|
| Greedy | $\arg\max$ per step | quick baselines | locally greedy, no recovery |
| Beam search | keep $B$ prefixes | translation, summarization | generic, short outputs without normalization |
| Sampling ($\tau$, top-$k$, top-$p$) | draw from the distribution | open-ended generation, diversity | incoherence at high $\tau$ |

### 7.3 Seq2seq with attention, pointer-generator and Transformer

| | Attention seq2seq | Pointer-generator | Transformer |
|:--|:--|:--|:--|
| Output space | $V$ | $V\cup$ source words | $V$ (copy needs extension) |
| Rare words | UNK | copied | sub-words help |
| Parallel training | no | no | yes |
| Cost | $O(Td^2+ST d)$ | plus $O(S)$ scatter | $O(n^2d)$ |

### 7.4 RNN versus Transformer

See Section 2.16: sequential versus parallel, $O(n)$ versus $O(1)$ path, linear versus quadratic memory, built-in versus added order information.

---

## 8. Real-World Applications and Case Studies

**Translation.** Transformer encoder-decoders with beam search, length normalization and BLEU evaluation.

**Summarization.** Pointer-generator networks with coverage reproduce names and numbers and reduce repetition.

**Dialogue.** Decoder-only Transformers with sampling (temperature, nucleus) to avoid generic replies.

**Image and data generation.** GANs for photo-realistic images, super-resolution and augmentation; VAEs for smooth latent spaces, interpolation and anomaly detection (low ELBO).

**Complete scenario.** A news-summarization service: a Transformer or pointer-generator model trained with teacher forcing and token cross-entropy; decoding by beam search ($B=4$, length normalization $\alpha=1$) with a coverage penalty; evaluation by ROUGE and human review of faithfulness (hallucinated facts are the main risk); a VAE or GAN would not be used because the output is discrete text with a clear conditioning input.

**Limitations.** Exposure bias and hallucination in autoregressive models, posterior collapse and blur in VAEs, instability and mode collapse in GANs, quadratic cost in Transformers.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** The ELBO is a **lower bound** on $\log p_\theta(\mathbf{x})$, not the likelihood, and the gap equals $\mathrm{KL}(q_\phi(\mathbf{z}\mid\mathbf{x})\|p_\theta(\mathbf{z}\mid\mathbf{x}))$. The KL term is between the **encoder's posterior and the prior**, and it enters the loss with a plus sign. To generate new data, sample $\mathbf{z}$ from the **prior** and decode; the encoder is used only in training and for encoding real inputs.

> **Watch Out:** A GAN is **not** an ordinary classifier trained to minimize a loss. If the discriminator's loss goes to zero it has won and starves the generator, so a very low $D$ loss signals failure. At the ideal equilibrium $D\equiv\tfrac12$ and $V=-\log4$. The generator is trained through the discriminator with $D$ frozen, and the saturating loss gives almost no gradient early (hence the non-saturating form).

> **Watch Out:** In a Transformer decoder the **causal mask** is essential in training: without it each position can attend to the token it must predict and the loss collapses. Padding and causal masks are different, masking is applied to the scores *before* the softmax, positional information must be added explicitly, and cross-attention takes **queries from the decoder** and keys and values from the encoder.

> **Watch Out:** In the pointer-generator, copy probabilities of the **same word at several source positions add up**, and out-of-vocabulary words receive probability only from the copy term. A high attention weight does not guarantee a copy: the gate $p_{\text{gen}}$ can override it (Section 5.3, scenario B).

> **Watch Out:** Beam search maximizes the *joint* sequence probability only approximately, and without length normalization it prefers short outputs. $B=1$ is greedy; a larger beam does not always give better text for open-ended generation.

> **Watch Out:** Using the encoder noise at generation time or forgetting that the reparameterization needs the *same* $\varepsilon$ in a finite-difference check. Also, a VAE whose KL is near $0$ has collapsed rather than "regularized well".

> **Watch Out:** Quoting "exact likelihood" for every Transformer. Only autoregressive (decoder or encoder-decoder) Transformers define a left-to-right sequence likelihood; encoder-only models give representations or masked-token conditionals.

---

## 10. Exam-Oriented Questions and Solved Problems

(The worked examples of Section 6 are also model answers.)

### Q1 (GAN: optimal discriminator and loss behaviour)

A data distribution over two points is $p_{\text{data}}=(0.8,0.2)$ and the generator gives $p_g=(0.4,0.6)$. (a) Find the optimal discriminator. (b) Compute $V(D^*,G)$ directly and check against $-\log4+2\,\mathrm{JSD}$. (c) A generated sample has logit $a=-4$: compare the gradients of the saturating and non-saturating generator losses.

**Solution.** (a) $D^*(A)=\frac{0.8}{1.2}=0.667$, $D^*(B)=\frac{0.2}{0.8}=0.25$. (b) $V=-1.2137$ and $-\log4+2(0.0863)=-1.2137$ (Section 6.2). Since the JSD is positive, $V$ lies above its minimum $-1.386$. (c) $D=\sigma(-4)=0.018$: saturating gradient $-0.018$, non-saturating $0.982$, about $55\times$ stronger exactly when the generator is doing badly.

### Q2 (Transformer size, cost and masking)

(a) Count the parameters of one encoder layer with $d_{\text{model}}=512$, $h=8$, $d_{ff}=2048$ (biases included; two layer norms). (b) Compare $O(n^2d)$ and $O(nd^2)$ for $n=100$ and $n=2000$ at $d=512$. (c) Which statement about masks is correct? (i) The causal mask is applied only at inference. (ii) The causal mask sets scores of future positions to $-\infty$ before the softmax so their weights are $0$. (iii) The padding mask removes the need for the causal mask. (iv) The causal mask is applied after the softmax by deleting columns.

**Solution.** (a) Attention $4(262{,}144+512)=1{,}050{,}624$; FFN $512\cdot2048+2048+2048\cdot512+512=2{,}099{,}712$; two layer norms $2\cdot2\cdot512=2048$; total $\mathbf{3{,}152{,}384}$ (head splitting does not change the count). (b) $n=100$: $5.12\times10^6$ vs $2.62\times10^7$, self-attention $5\times$ cheaper; $n=2000$: $2.05\times10^9$ vs $5.24\times10^8$, $3.9\times$ more expensive; crossover at $n=d$. (c) (ii): masking acts on the scores before the softmax (so the remaining weights still sum to 1) and is needed in training where the whole target is visible; the others are wrong for those reasons.

### Q3 (decoding: temperature, length normalization, beam width)

(a) For logits $z=(2,1,0)$ compute the softmax at $\tau=0.5,1,2$. (b) Two finished hypotheses have probabilities $0.05$ (3 tokens) and $0.02$ (5 tokens): which is chosen without and with length normalization ($\alpha=1$)? (c) Explain why $B=1$ equals greedy and give the cost of beam search for $T=20$, $B=5$, $|V|=30{,}000$.

**Solution.** (a) $\tau=1$: $(0.665,0.245,0.090)$; $\tau=0.5$: $(0.867,0.117,0.016)$; $\tau=2$: $(0.507,0.307,0.186)$ (Section 5.1): low temperature sharpens, high flattens. (b) Raw: $-2.996$ vs $-3.912$, the 3-token hypothesis wins; normalized: $-0.999$ vs $-0.782$, the 5-token one wins. (c) With $B=1$ the single best prefix is extended by its best token each step, which is greedy. For $B=5$ each step scores $B|V|=150{,}000$ candidates and runs $B$ decoder steps: about $100$ decoder evaluations and $3\times10^6$ candidate scores in total, against $20$ evaluations for greedy; exhaustive search needs about $10^{89}$.

### Q4 (reparameterized VAE gradient)

Show that with $z=\mu+\sigma\varepsilon$ the gradient of $\mathbb{E}_\varepsilon[f(z)]$ with respect to $\mu$ and $\sigma$ can be moved inside the expectation, and compute it for $f(z)=\frac12(z-2)^2$ at $\mu=0.5$, $\sigma=1$.

**Solution.** The distribution of $\varepsilon$ does not depend on $\mu,\sigma$, so $\nabla\mathbb{E}_\varepsilon[f(\mu+\sigma\varepsilon)]=\mathbb{E}_\varepsilon[\nabla f(\mu+\sigma\varepsilon)]$. Here $\partial/\partial\mu=\mathbb{E}[z-2]=\mu-2=-1.5$ and $\partial/\partial\sigma=\mathbb{E}[(z-2)\varepsilon]=\mathbb{E}[\sigma\varepsilon^2+(\mu-2)\varepsilon]=\sigma=1$. (Check with the closed form $\mathbb{E}f=\frac12[(\mu-2)^2+\sigma^2]$: derivatives $\mu-2=-1.5$ and $\sigma=1$.)

---

## 11. Independent Practice Questions

1. A VAE with a two-dimensional latent space encodes an input into $\boldsymbol\mu=(0.4,-1.2)$ and $\boldsymbol\sigma=(1.5,0.3)$. The decoder is $\hat x=z_1-2z_2+0.5$ with a unit-variance Gaussian likelihood, the data point is $x=1.0$ and the noise sample is $\boldsymbol\varepsilon=(1,-1)$. (a) Derive the ELBO from $\log p_\theta(\mathbf{x})$ using Jensen's inequality and state the exact gap. (b) Compute the KL term, the sampled $\mathbf{z}$, the reconstruction term and the negative ELBO. (c) Compute $\partial\mathcal{L}/\partial\mu_1$ and $\partial\mathcal{L}/\partial\sigma_2$ using the reparameterization trick. (d) Explain posterior collapse, how you would detect it in this model, and two ways to prevent it.

2. On a minibatch, a GAN discriminator outputs $D(\mathbf{x}_{\text{real}})=(0.7,0.9,0.8)$ and $D(G(\mathbf{z}))=(0.1,0.2,0.3)$. (a) Compute the value of $V$ for this batch. (b) Compute the saturating and the non-saturating generator losses and the gradient of each with respect to the logit of the first fake sample. (c) Explain, using the optimal discriminator, what $D\equiv0.5$ means and why it is the target of training. (d) The real data has three clusters but the generator only ever produces samples from one of them: name this problem, explain why the training dynamics produce it, and describe one remedy. (e) Why is a decreasing discriminator loss alone not evidence that the generator is improving?

3. (a) For three tokens with $X=\begin{bmatrix}1&1\\2&0\\0&1\end{bmatrix}$, $W_Q=W_K=W_V=I$ and $d_k=2$, compute the scaled score matrix, the attention weights and the output of self-attention with a causal mask. (b) For a source "cat dog cat" the pointer-generator has attention $a=(0.2,0.5,0.3)$, $P_{\text{vocab}}(\text{cat})=0.1$, $P_{\text{vocab}}(\text{dog})=0.2$, $P_{\text{vocab}}(\text{sat})=0.7$ and $p_{\text{gen}}=0.6$: compute the final probability of every word and verify that they sum to $1$. (c) Compare a Transformer encoder-decoder and an LSTM encoder-decoder with attention for translating 500-token documents: discuss training parallelism, memory, long-range dependencies and positional information, and state when you would prefer each.

4. A decoder has the next-token tables: start: $P(x)=0.45$, $P(y)=0.35$, $P(e)=0.20$; after $x$: $P(x)=0.1$, $P(y)=0.2$, $P(e)=0.7$; after $y$: $P(x)=0.4$, $P(y)=0.4$, $P(e)=0.2$ (maximum two tokens, $e$ = EOS, hypotheses are scored on the full string including $e$). (a) Run greedy decoding and beam search with $B=2$ and give the probabilities of the sequences found. (b) Are the two answers the same, and what does the result say about the relation between the greedy and the best sequence? (c) Compute the length-normalized scores ($\alpha=1$) of the sequences $e$ and $xe$ and say which is preferred with and without normalization.

5. (a) Compute the sinusoidal positional encoding for position $3$ with $d_{\text{model}}=4$. (b) Count the parameters (with biases) of one decoder layer with $d_{\text{model}}=256$, $h=4$, $d_{ff}=1024$ containing masked self-attention, cross-attention, the feed-forward sublayer and three layer norms, and state how many of them are in the attention blocks. (c) Explain why the cross-attention block takes its keys and values from the encoder, and what would break if the causal mask were removed during training.

---

## 12. Quick Revision Sheet

### Sequence-to-sequence and decoding

| Item | Key fact |
|:--|:--|
| Factorization | $p(\mathbf{y}\mid\mathbf{x})=\prod_tp(y_t\mid y_{<t},\mathbf{x})$ |
| Loss | token cross-entropy, teacher forcing, perplexity $=\exp$(mean loss) |
| Greedy | $\arg\max$ per step, no recovery |
| Beam search | keep $B$ prefixes by $\sum\log p$; $B=1$ is greedy; cost $O(TB|V|)$; normalize by $|\mathbf{y}|^\alpha$ |
| Temperature | $\operatorname{softmax}(z/\tau)$: low sharpens, high flattens |
| Metrics | BLEU, ROUGE, perplexity, human judgement |
| Failures | exposure bias, generic replies, repetition, hallucination, short-output bias, rare words |

### VAE

| Item | Key fact |
|:--|:--|
| Model | $\mathbf{z}\sim\mathcal{N}(0,I)$, $p_\theta(\mathbf{x}\mid\mathbf{z})$; encoder $q_\phi=\mathcal{N}(\boldsymbol\mu,\operatorname{diag}\boldsymbol\sigma^2)$ |
| ELBO | $\mathbb{E}_q[\log p_\theta(\mathbf{x}\mid\mathbf{z})]-\mathrm{KL}(q_\phi\|p(\mathbf{z}))$; $\log p=\text{ELBO}+\mathrm{KL}(q\|p_\theta(\mathbf{z}\mid\mathbf{x}))$ |
| KL | $\frac12\sum(\mu^2+\sigma^2-1-\ln\sigma^2)$ |
| Reparameterization | $\mathbf{z}=\boldsymbol\mu+\boldsymbol\sigma\odot\boldsymbol\varepsilon$ |
| Loss | reconstruction (MSE or BCE) $+$ KL; sample from the prior to generate |
| AE vs VAE | VAE has a distribution, KL regularization, a generative model |
| Limits | posterior collapse (KL annealing, free bits), blur, bound only |

### GAN

| Item | Key fact |
|:--|:--|
| Objective | $\min_G\max_D\mathbb{E}\log D(\mathbf{x})+\mathbb{E}\log(1-D(G(\mathbf{z})))$ |
| Optimal $D$ | $p_{\text{data}}/(p_{\text{data}}+p_g)$; $V=-\log4+2\,\mathrm{JSD}$ |
| Equilibrium | $p_g=p_{\text{data}}$, $D\equiv\frac12$, $V=-\log4$ |
| Non-saturating | maximize $\log D(G(\mathbf{z}))$; gradient $1-\sigma(a)$ |
| Training | alternate $k$ D steps and 1 G step; G learns through D |
| Failures | mode collapse, instability (spirals), vanishing gradients, hyperparameter sensitivity |
| Evaluation | IS, FID (lower better), precision/recall, humans |

### Pointer-generator

| Item | Key fact |
|:--|:--|
| Mixture | $P(w)=p_{\text{gen}}P_{\text{vocab}}(w)+(1-p_{\text{gen}})\sum_{i:w_i=w}a_{t,i}$ |
| Gate | $\sigma(w_h^\top h_t^*+w_s^\top s_t+w_x^\top x_t+b)$ |
| Vocabulary | extended: $V\cup$ source words; OOV only via copy |
| Coverage | $c_t=\sum_{t'<t}a_{t'}$; penalty $\sum\min(a,c)$ |

### Transformer

| Item | Key fact |
|:--|:--|
| Attention | $\operatorname{softmax}(QK^\top/\sqrt{d_k})V$ |
| Multi-head | $d_k=d_v=d_{\text{model}}/h$; concat then $W_O$; $4d^2$ weights |
| Positions | $\sin/\cos(pos/10000^{2i/d})$ added to embeddings |
| Sublayers | FFN $d_{ff}=4d$; residual; layer norm over features of a token |
| Layouts | encoder-only, decoder-only, encoder-decoder (cross-attention: Q from decoder, K, V from encoder) |
| Masks | padding, causal; set scores to $-\infty$ before softmax |
| Cost | $O(n^2d)$ time, $O(n^2)$ memory, $O(1)$ path vs RNN $O(nd^2)$, $O(n)$ path |
| Encoder layer size ($d=512$, $d_{ff}=2048$) | $3{,}152{,}384$ |

### Decision rules

- Exact probabilities for text: autoregressive model (beam search for translation, sampling for open-ended text).
- Rare names or numbers must be reproduced: pointer-generator.
- Long inputs, parallel training: Transformer; very long sequences: reduce quadratic attention.
- Need an encoder, a smooth latent space and a likelihood bound: VAE. Sharpest samples, tolerate instability: GAN.
- Compare long outputs with log-probabilities, per-token perplexity or length-normalized scores.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites.** Module 1 (likelihood, KL, gradients, reparameterization), Module 3 (encoder-decoder, attention, LSTM).

**Where this leads.**

| Later topic | Connection |
|:--|:--|
| Module 5 | encoder-only Transformers and learned representations |
| Module 6 | continuous-variable models related to latent-variable generation |
| Module 8 | modern generative applications and large language models |

**Suggested reading.**

- A. Vaswani et al., "Attention Is All You Need", NeurIPS 2017.
- D. Kingma and M. Welling, "Auto-Encoding Variational Bayes", ICLR 2014.
- I. Goodfellow et al., "Generative Adversarial Nets", NeurIPS 2014; M. Arjovsky et al., "Wasserstein GAN", ICML 2017 (supplementary).
- A. See, P. Liu, C. Manning, "Get To The Point: Summarization with Pointer-Generator Networks", ACL 2017.
- I. Sutskever, O. Vinyals, Q. Le, "Sequence to Sequence Learning with Neural Networks", NeurIPS 2014.
- I. Goodfellow, Y. Bengio, A. Courville, *Deep Learning*, Chapters 14, 20.
