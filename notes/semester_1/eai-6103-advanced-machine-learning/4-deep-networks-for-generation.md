# Deep Networks for Generation

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** A generative model learns what "realistic" looks like well enough to produce new examples of it. A **sequence-to-sequence** model writes a sentence one word at a time, always asking "what is the most sensible next word given what I have written and what I was asked to respond to?". A **VAE** learns a compact "recipe space" (the latent space) and a decoder that cooks an example from any recipe. A **GAN** trains a forger against a detective until the detective can no longer tell fakes from real data. A **pointer-generator** is a writer who may also copy rare names directly from the source text, and a **Transformer** is a writer who reads the entire page at once instead of word by word.
 
**Notation.** $\mathbf{x}$ is data, $\mathbf{z}$ a latent vector, $\theta,\phi$ network parameters, $p_{\text{data}}$ the true data distribution, $p_g$ the generator's distribution, $n$ the sequence length, $d$ a model dimension. Parts marked *(Supplementary)* are supporting context beyond the listed syllabus bullets. Module 3 (sequence prediction) is assumed.

```mermaid
flowchart TD
    G["Generative modelling<br/>produce new realistic samples"] --> S["4.1 Sequence-to-sequence<br/>autoregressive, exact likelihood"]
    G --> V["4.2 VAE<br/>latent variable, ELBO"]
    G --> A["4.3 GAN<br/>adversarial game, no likelihood"]
    S --> P["4.4 Pointer-generator<br/>generate or copy"]
    S --> T["4.5 Transformer<br/>attention replaces recurrence"]
```

*Figure 1. Map of the module. Autoregressive sequence models (4.1, 4.4 and decoder-based Transformers in 4.5) assign normalized probabilities to output tokens and therefore define a sequence likelihood. Encoder-only Transformers provide representations or masked-token conditionals, not a left-to-right joint sequence likelihood. VAEs optimize a bound on the likelihood, and GANs avoid likelihoods altogether.*

---

## 4.1 Sequence-to-Sequence Models

### 4.1.1 Encoder–decoder generation and conditional factorization

A sequence-to-sequence (seq2seq) model maps a source $\mathbf{x}=(x_1,\dots,x_S)$ to a target $\mathbf{y}=(y_1,\dots,y_T)$ with an encoder that builds a representation of $\mathbf{x}$ and a decoder that generates $\mathbf{y}$ one token at a time (Module 3.2). The decoder is a **conditional language model**: by the chain rule,

$$p_\theta(\mathbf{y}\mid\mathbf{x})=\prod_{t=1}^{T+1}p_\theta\big(y_t\mid y_{<t},\mathbf{x}\big),\qquad p_\theta(y_t\mid y_{<t},\mathbf{x})=\operatorname{softmax}\big(W_os_t+b_o\big),$$

where $s_t$ is the decoder state (which depends on the source through the context vector or attention, and on the previous tokens through its recurrence) and the softmax runs over the vocabulary $V$. Because the factorization is exact, the model gives a true probability to every complete output sequence.

### 4.1.2 Training objective and teacher forcing

Training maximizes the log-likelihood of the reference outputs, i.e. minimizes the **token-level cross-entropy**

$$\mathcal{L}(\theta)=-\sum_{(\mathbf{x},\mathbf{y})}\sum_{t=1}^{T+1}\log p_\theta\big(y_t\mid y_{<t},\mathbf{x}\big).$$

With **teacher forcing** the decoder input at step $t$ is the true $y_{t-1}$, not the model's own earlier prediction, so each term is an independent classification problem over the vocabulary given a clean prefix. At inference the true prefix is unknown and the model must consume its own outputs (Module 3.1.6).

### 4.1.3 Decoding: greedy and beam search

Finding the best output $\hat{\mathbf{y}}=\arg\max_{\mathbf{y}}p(\mathbf{y}\mid\mathbf{x})$ exactly would require scoring $|V|^T$ sequences, which is infeasible (for $|V|=30{,}000$ and $T=20$ it is about $10^{89}$). Two practical approximations are used.

**Greedy decoding.** At each step choose $\hat y_t=\arg\max_vp(v\mid\hat y_{<t},\mathbf{x})$ and feed it back. It costs one decoder step per token, but it can never revise a choice, so an early locally best word may block a better sentence.

**Beam search.** Keep the $B$ highest-scoring partial sequences (the **beam**). At each step extend every hypothesis by every vocabulary word, score the $B|V|$ candidates by their cumulative log-probability $\sum_{t'\le t}\log p(y_{t'}\mid y_{<t'},\mathbf{x})$, and keep the best $B$. A hypothesis that produces $\langle\text{EOS}\rangle$ is moved to a list of finished hypotheses. Search stops when $B$ hypotheses are finished or a maximum length is reached, and the best finished one is returned. With $B=1$ beam search is greedy decoding.

```text
BEAM-SEARCH(x, B):                 # O(T * B * |V|) scoring
    beam <- { (BOS, score = 0) } ;  finished <- empty
    for t = 1 .. MAX_LEN:
        candidates <- empty
        for each (h, score) in beam:
            for each token v in V:
                add (h + v, score + log p(v | h, x)) to candidates
        beam <- top B of candidates by score
        move hypotheses ending in EOS from beam to finished
        if |finished| >= B: stop
    return best of finished (after length normalization)
```

*Worked toy example.* Vocabulary $\{a,b,e\}$ with $e=\langle\text{EOS}\rangle$, sequences of at most two tokens. The model's conditional probabilities are

| Context | $P(a)$ | $P(b)$ | $P(e)$ |
|:--|:--|:--|:--|
| start | 0.5 | 0.4 | 0.1 |
| after $a$ | 0.3 | 0.3 | 0.4 |
| after $b$ | 0.05 | 0.05 | 0.9 |

*Greedy:* the best first token is $a$ (0.5); after $a$ the best continuation is $e$ (0.4), giving "$a\,e$" with probability $0.5\cdot0.4=0.20$.

*Beam search with $B=2$:* after step 1 keep $a\ (0.5)$ and $b\ (0.4)$. Step 2 expands to $ae=0.20$, $aa=0.15$, $ab=0.15$, $be=0.36$, $ba=0.02$, $bb=0.02$. The top two are $be\ (0.36)$ and $ae\ (0.20)$, both finished, so the answer is "$b\,e$" with probability **0.36**, better than the greedy 0.20. Greedy chose $a$ because it looked best *locally*, while $b$ leads to a very confident ending.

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

*Figure 2. Search tree of the toy example. Greedy follows $a$; beam search with $B=2$ keeps both $a$ and $b$ alive and finds $be$.*

```python
P = {"": {"a": .5, "b": .4, "e": .1},   # P(next | last token)
     "a": {"a": .3, "b": .3, "e": .4},
     "b": {"a": .05, "b": .05, "e": .9}}

def beam_search(B, steps=2):
    beams, done = [("", 1.0)], []
    for _ in range(steps):
        cand = [(h + t, p * q)
                for h, p in beams
                for t, q in P[h[-1:]].items()]
        cand.sort(key=lambda c: -c[1])
        beams = []
        for h, p in cand[:B]:              # keep the B best
            (done if h.endswith("e") else beams).append((h, p))
    return max(done, key=lambda c: c[1])

print(beam_search(1))   # ('ae', 0.2): same as greedy
print(beam_search(2))   # ('be', 0.36) up to rounding
```

**Length normalization.** Every extra token multiplies the probability by a number below 1, so raw scores favour **short** outputs. Beam search therefore ranks finished hypotheses by $\dfrac{1}{|\mathbf{y}|^{\alpha}}\sum_t\log p(y_t\mid\cdot)$ with $\alpha\in[0,1]$ (e.g. $\alpha=1$ is the mean log-probability). For a 3-token hypothesis with probability $0.05$ and a 5-token hypothesis with probability $0.02$: raw log-probabilities are $-2.996$ and $-3.912$ (the short one wins), but per token they are $-0.999$ and $-0.782$ (the longer one wins).

| Aspect | Greedy decoding | Beam search (width $B$) |
|:--|:--|:--|
| Hypotheses kept | 1 | $B$ |
| Cost | $T$ decoder steps | About $B\cdot T$ decoder steps, $O(TB\vert V\vert )$ scoring |
| Finds the highest-probability sequence? | No | Not guaranteed, but usually closer |
| Typical quality | Fluent, can be locally greedy | Better for translation (e.g. $B=4$ to $10$) |
| Weaknesses | Cannot recover from an early mistake | Hypotheses become near-duplicates; favours short or generic outputs without length normalization |
| Relation | – | $B=1$ is greedy |

*(Supplementary)* **Sampling-based decoding** is preferred for open-ended generation (stories, dialogue). Sample $v\sim\operatorname{softmax}(z/\tau)$ with temperature $\tau$: for logits $z=(2,1,0)$, $\tau=1$ gives $(0.665,0.245,0.090)$, $\tau=0.5$ sharpens it to $(0.867,0.117,0.016)$ and $\tau=2$ flattens it to $(0.507,0.307,0.186)$. Top-$k$ and nucleus (top-$p$) sampling restrict sampling to the most probable words.

### 4.1.4 Translation and conversation examples

- **Machine translation:** source "Ich esse Brot", target "I eat bread". The mapping is nearly deterministic (a few valid translations), so beam search with length normalization works well and the quality is measured against reference translations.
- **Conversation generation:** source is the user's utterance (and possibly earlier turns, encoded as one sequence), target is the reply, e.g. "How was your trip?" $\to$ "It was great, thank you." Many replies are valid, so the output distribution is broad and likelihood-based decoding tends to produce the safest, most frequent answers.

### 4.1.5 Evaluation and common failure modes

**Evaluation.** Perplexity (exponential of the mean per-token loss) measures fit to reference text; **BLEU** (clipped $n$-gram precision with a brevity penalty, Module 3.2.6) is standard for translation; **ROUGE** (overlap of $n$-grams, recall-oriented) is standard for summarization; human ratings of fluency, adequacy and relevance are the final judge. For dialogue, overlap metrics correlate weakly with quality because many different replies are acceptable.

| Failure mode | Cause | Typical remedy |
|:--|:--|:--|
| **Exposure bias** | Trained on true prefixes, tested on own prefixes | Scheduled sampling, beam search, sequence-level training |
| **Generic replies** ("I don't know") | High-frequency answers have the highest likelihood | Diversity-promoting objectives, sampling, richer context |
| **Repetition** | Decoder states repeat, attention keeps returning to the same source words | Coverage (Section 4.4), repetition penalties |
| **Hallucination** | Fluent output unsupported by the source | Copying (Section 4.4), constraints, factuality checks |
| **Short-output bias** | Probabilities of long outputs are smaller | Length normalization |
| **Out-of-vocabulary / rare words** | Closed vocabulary, rare names | Sub-word units, pointer-generator copying |
| **Lost information in long inputs** | Fixed-vector bottleneck | Attention (Module 3.3), Transformers |

---

## 4.2 Variational Autoencoders (VAEs)

### 4.2.1 Latent-variable generative model

We want a model $p_\theta(\mathbf{x})$ from which new data can be sampled. A **latent-variable model** explains each data point by a hidden code $\mathbf{z}\in\mathbb{R}^k$ with $k\ll\dim(\mathbf{x})$:

$$\mathbf{z}\sim p(\mathbf{z})=\mathcal{N}(\mathbf{0},\mathbf{I}),\qquad\mathbf{x}\sim p_\theta(\mathbf{x}\mid\mathbf{z}),\qquad p_\theta(\mathbf{x})=\int p_\theta(\mathbf{x}\mid\mathbf{z})\,p(\mathbf{z})\,d\mathbf{z}.$$

Sampling is easy (draw $\mathbf{z}$ from the prior, decode it). Training is the difficulty: the integral has no closed form when the decoder is a neural network, and the true posterior $p_\theta(\mathbf{z}\mid\mathbf{x})=p_\theta(\mathbf{x}\mid\mathbf{z})p(\mathbf{z})/p_\theta(\mathbf{x})$ is intractable too.

### 4.2.2 Encoder as approximate posterior, decoder as likelihood

The VAE introduces two networks.

- The **encoder** (inference network) $q_\phi(\mathbf{z}\mid\mathbf{x})=\mathcal{N}\big(\boldsymbol\mu_\phi(\mathbf{x}),\operatorname{diag}(\boldsymbol\sigma^2_\phi(\mathbf{x}))\big)$ is an **approximation** of the intractable posterior. It outputs a mean vector and a (log-)variance vector for each input.
- The **decoder** $p_\theta(\mathbf{x}\mid\mathbf{z})$ is the **likelihood model**: for real-valued data a Gaussian with mean $\hat{\mathbf{x}}=f_\theta(\mathbf{z})$, for binary data a Bernoulli with probabilities $f_\theta(\mathbf{z})$.
- The **prior** $p(\mathbf{z})=\mathcal{N}(\mathbf{0},\mathbf{I})$ is fixed.

### 4.2.3 The evidence lower bound (ELBO)

For any distribution $q_\phi(\mathbf{z}\mid\mathbf{x})$, multiply and divide inside the integral and use Jensen's inequality ($\log$ is concave, $\log\mathbb{E}[\cdot]\ge\mathbb{E}[\log\cdot]$):

$$\log p_\theta(\mathbf{x})=\log\!\int q_\phi(\mathbf{z}\mid\mathbf{x})\frac{p_\theta(\mathbf{x},\mathbf{z})}{q_\phi(\mathbf{z}\mid\mathbf{x})}d\mathbf{z}\ \ge\ \mathbb{E}_{q_\phi}\!\Big[\log\frac{p_\theta(\mathbf{x},\mathbf{z})}{q_\phi(\mathbf{z}\mid\mathbf{x})}\Big].$$

Using $p_\theta(\mathbf{x},\mathbf{z})=p_\theta(\mathbf{x}\mid\mathbf{z})p(\mathbf{z})$ the right-hand side splits:

$$\boxed{\ \text{ELBO}(\theta,\phi;\mathbf{x})=\underbrace{\mathbb{E}_{q_\phi(\mathbf{z}\mid\mathbf{x})}\big[\log p_\theta(\mathbf{x}\mid\mathbf{z})\big]}_{\text{reconstruction term}}-\underbrace{\mathrm{KL}\big(q_\phi(\mathbf{z}\mid\mathbf{x})\,\big\|\,p(\mathbf{z})\big)}_{\text{regularization (KL) term}}\ }$$

*The size of the gap.* Writing $\log p_\theta(\mathbf{x},\mathbf{z})=\log p_\theta(\mathbf{z}\mid\mathbf{x})+\log p_\theta(\mathbf{x})$ inside the expectation gives the exact identity

$$\log p_\theta(\mathbf{x})=\text{ELBO}+\mathrm{KL}\big(q_\phi(\mathbf{z}\mid\mathbf{x})\,\big\|\,p_\theta(\mathbf{z}\mid\mathbf{x})\big),$$

and since a KL divergence is $\ge0$ the ELBO is a lower bound; the bound is tight exactly when $q_\phi$ equals the true posterior. Maximizing the ELBO therefore (i) raises the data likelihood and (ii) pushes $q_\phi$ towards the true posterior.

*Interpretation.* The reconstruction term rewards codes from which the data can be rebuilt. The KL term penalizes encodings that depart from the prior, so that the latent space stays smooth and samples from the prior decode to realistic data. The two terms pull in opposite directions.

**Closed-form KL.** For one latent dimension with $q=\mathcal{N}(\mu,\sigma^2)$ and $p=\mathcal{N}(0,1)$,

$$\mathrm{KL}=\mathbb{E}_q[\ln q-\ln p]=\mathbb{E}_q\Big[-\tfrac12\ln\sigma^2-\tfrac{(z-\mu)^2}{2\sigma^2}+\tfrac{z^2}{2}\Big]=-\tfrac12\ln\sigma^2-\tfrac12+\tfrac12(\mu^2+\sigma^2),$$

using $\mathbb{E}_q[(z-\mu)^2]=\sigma^2$ and $\mathbb{E}_q[z^2]=\mu^2+\sigma^2$. For a $k$-dimensional diagonal Gaussian the terms add:

$$\mathrm{KL}\big(q_\phi\,\|\,p\big)=\frac12\sum_{j=1}^{k}\big(\mu_j^2+\sigma_j^2-1-\ln\sigma_j^2\big).$$

Each term is $0$ only when $\mu_j=0$ and $\sigma_j=1$. For example $\mu=(1,-1)$, $\sigma=(0.5,2)$ gives $\tfrac12(1+0.25-1+1.386)=0.818$ and $\tfrac12(1+4-1-1.386)=1.307$, total $2.125$.

### 4.2.4 Reparameterization trick

The reconstruction term is an expectation over $\mathbf{z}\sim q_\phi$, estimated by sampling. A sample drawn *from* $q_\phi$ is a random node, and gradients cannot flow through randomness back to $\phi$. The trick moves the randomness into a parameter-free noise variable:

$$\mathbf{z}=\boldsymbol\mu_\phi(\mathbf{x})+\boldsymbol\sigma_\phi(\mathbf{x})\odot\boldsymbol\varepsilon,\qquad\boldsymbol\varepsilon\sim\mathcal{N}(\mathbf{0},\mathbf{I}).$$

Now $\mathbf{z}$ is a deterministic, differentiable function of $\phi$ given $\boldsymbol\varepsilon$, with $\partial\mathbf{z}/\partial\boldsymbol\mu=\mathbf{1}$ and $\partial\mathbf{z}/\partial\boldsymbol\sigma=\boldsymbol\varepsilon$, and ordinary backpropagation works. The distribution of $\mathbf{z}$ is unchanged, because a scaled and shifted standard normal is $\mathcal{N}(\boldsymbol\mu,\boldsymbol\sigma^2)$. (In practice the encoder outputs $\log\boldsymbol\sigma^2$ so that the variance is automatically positive.)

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
    XH --> L["Loss = reconstruction error + KL(q to N(0, I))"]
    X --> L
    MU --> L
    SG --> L
```

*Figure 3. VAE training graph. The only random node is the external noise $\varepsilon$, so gradients reach $\mu$ and $\sigma$.*

### 4.2.5 Training objective and sampling

The loss is the negative ELBO, averaged over data, with one noise sample per data point:

$$\mathcal{L}(\theta,\phi)=\frac1N\sum_{i=1}^{N}\Big[-\log p_\theta\big(\mathbf{x}_i\mid\mathbf{z}_i\big)+\mathrm{KL}\big(q_\phi(\mathbf{z}\mid\mathbf{x}_i)\,\|\,p(\mathbf{z})\big)\Big],\quad\mathbf{z}_i=\boldsymbol\mu_i+\boldsymbol\sigma_i\odot\boldsymbol\varepsilon_i.$$

For a Gaussian decoder with variance $\sigma_x^2$ the first term is $\|\mathbf{x}-\hat{\mathbf{x}}\|^2/(2\sigma_x^2)$ plus a constant (squared error, Module 1); for a Bernoulli decoder it is binary cross-entropy.

```text
TRAIN-VAE(data):
    repeat:
        sample a minibatch x
        (mu, logvar) <- ENCODER(x)
        eps ~ N(0, I) ;  z <- mu + exp(0.5 * logvar) * eps
        x_hat <- DECODER(z)
        loss <- RECON(x, x_hat) + KL(mu, logvar)    # negative ELBO
        backpropagate through decoder, z, encoder; update theta, phi
GENERATE():                       # no encoder needed
    z ~ N(0, I) ;  return DECODER(z)
```

Cost per example: one encoder and one decoder pass, the same order as a plain autoencoder.

### 4.2.6 Latent-space interpolation and representation learning

Because the KL term makes the latent space smooth and fills the region around the prior, nearby codes decode to similar data. To **interpolate** between two inputs encode both to $\boldsymbol\mu_1,\boldsymbol\mu_2$ and decode $\mathbf{z}_\alpha=(1-\alpha)\boldsymbol\mu_1+\alpha\boldsymbol\mu_2$ for $\alpha\in[0,1]$: with $\boldsymbol\mu_1=(1,-1)$ and $\boldsymbol\mu_2=(-1,1)$ the code at $\alpha=0.25$ is $(0.5,-0.5)$ and at $\alpha=0.5$ it is the origin, and each decoded sample is a plausible blend. The encoder mean $\boldsymbol\mu(\mathbf{x})$ is a compact **learned representation** usable as features for classification or clustering. *(Supplementary)* Weighting the KL term by $\beta>1$ ($\beta$-VAE) encourages more disentangled factors at the cost of reconstruction quality.

### 4.2.7 Deterministic autoencoder versus VAE

| Aspect | Autoencoder (AE) | VAE |
|:--|:--|:--|
| Encoder output | A single code $\mathbf{z}=e(\mathbf{x})$ | Distribution $\mathcal{N}(\boldsymbol\mu,\boldsymbol\sigma^2)$, a sampled code |
| Loss | Reconstruction error only | Reconstruction $+$ KL to the prior (negative ELBO) |
| Latent space | Irregular, gaps between codes | Regularized towards $\mathcal{N}(\mathbf{0},\mathbf{I})$, smooth |
| Generating new data | Not principled: unknown where valid codes lie | Sample $\mathbf{z}\sim\mathcal{N}(\mathbf{0},\mathbf{I})$ and decode |
| Probabilistic model | None | Yes, lower bound on $\log p(\mathbf{x})$ |
| Typical use | Compression, denoising, features | Generation, interpolation, representation learning |

### 4.2.8 Posterior collapse and other limitations

- **Posterior collapse.** The model sets $q_\phi(\mathbf{z}\mid\mathbf{x})\approx p(\mathbf{z})$ for every input, so the KL term is nearly $0$ and the decoder **ignores** $\mathbf{z}$, modelling the data alone. It happens especially when the decoder is very powerful (an autoregressive text decoder can predict the next word from earlier words without any latent code). Signs: KL near $0$, "inactive" latent dimensions, samples that do not depend on $\mathbf{z}$. Mitigations: KL annealing (increase the KL weight from $0$ gradually), "free bits" (do not penalize KL below a threshold), a weaker decoder, word dropout, $\beta<1$.
- **Blurry samples.** A factorized Gaussian likelihood predicts the average of the plausible outputs, which looks blurred for images.
- **Bound, not exact likelihood.** The gap $\mathrm{KL}(q_\phi\,\|\,p_\theta(\mathbf{z}\mid\mathbf{x}))$ is limited by how expressive $q_\phi$ is.
- **Prior mismatch.** If the aggregate posterior does not match $\mathcal{N}(\mathbf{0},\mathbf{I})$, samples from the prior may fall in regions the decoder never saw.

---

## 4.3 Generative Adversarial Networks (GANs)

### 4.3.1 Generator and discriminator

A GAN avoids modelling $p(\mathbf{x})$ explicitly. Two networks play a game:

- The **generator** $G_{\theta_g}(\mathbf{z})$ maps random noise $\mathbf{z}\sim p_z$ (e.g. $\mathcal{N}(\mathbf{0},\mathbf{I})$) to a fake sample $G(\mathbf{z})$. It implicitly defines a distribution $p_g$.
- The **discriminator** $D_{\theta_d}(\mathbf{x})\in(0,1)$ outputs the probability that $\mathbf{x}$ is real, i.e. drawn from $p_{\text{data}}$ rather than $p_g$.

The discriminator tries to tell real from fake; the generator tries to fool it. Like a forger and a detective, each improves because the other does.

### 4.3.2 The minimax objective

$$\min_G\max_D\ V(D,G)=\mathbb{E}_{\mathbf{x}\sim p_{\text{data}}}\big[\log D(\mathbf{x})\big]+\mathbb{E}_{\mathbf{z}\sim p_z}\big[\log\big(1-D(G(\mathbf{z}))\big)\big].$$

For a fixed $G$, $D$ maximizes this binary cross-entropy objective. **Optimal discriminator:** for each $\mathbf{x}$ maximize $p_{\text{data}}(\mathbf{x})\log D+p_g(\mathbf{x})\log(1-D)$. Setting the derivative $p_{\text{data}}/D-p_g/(1-D)=0$ gives

$$D^*(\mathbf{x})=\frac{p_{\text{data}}(\mathbf{x})}{p_{\text{data}}(\mathbf{x})+p_g(\mathbf{x})}.$$

Substituting $D^*$ and adding and subtracting $\log2$ twice,

$$V(D^*,G)=-\log4+\mathrm{KL}\Big(p_{\text{data}}\,\Big\|\,\tfrac{p_{\text{data}}+p_g}{2}\Big)+\mathrm{KL}\Big(p_g\,\Big\|\,\tfrac{p_{\text{data}}+p_g}{2}\Big)=-\log4+2\,\mathrm{JSD}\big(p_{\text{data}}\,\|\,p_g\big),$$

where JSD is the Jensen–Shannon divergence ($\ge0$, and $=0$ only if the two distributions are equal). So the generator minimizes the JSD between the data and its own distribution. The **global optimum** is $p_g=p_{\text{data}}$, where $D^*\equiv\tfrac12$ everywhere and $V=-\log4=-1.386$: the discriminator can do no better than guessing.

### 4.3.3 Non-saturating generator loss

Early in training $G$ is poor and $D$ rejects its samples confidently, $D(G(\mathbf{z}))\approx0$. Writing $D=\sigma(a)$ for a logit $a$, the derivative of the generator term $\log(1-\sigma(a))$ with respect to $a$ is $-\sigma(a)$, which is $\approx0$ when $\sigma(a)\approx0$: the gradient **vanishes** exactly when the generator most needs it. The standard remedy is for $G$ to **maximize** $\log D(G(\mathbf{z}))$ instead, whose derivative $1-\sigma(a)$ is large in that regime:

| Logit $a$ of a fake | $D=\sigma(a)$ | Saturating gradient $-\sigma(a)$ | Non-saturating gradient $1-\sigma(a)$ |
|:--|:--|:--|:--|
| $-4$ | 0.018 | $-0.018$ | 0.982 |
| $-2$ | 0.119 | $-0.119$ | 0.881 |
| $0$ | 0.5 | $-0.5$ | 0.5 |
| $2$ | 0.881 | $-0.881$ | 0.119 |

Both losses have the same fixed point but the non-saturating one gives strong gradients when $D$ is winning.

### 4.3.4 Training alternation and gradient flow

```text
TRAIN-GAN(data, k):
    repeat:
        for k steps:                       # 1. update discriminator
            x_real <- minibatch from data ;  z <- noise minibatch
            x_fake <- G(z)                 # G held fixed
            ascend  log D(x_real) + log(1 - D(x_fake))
            w.r.t. theta_d
        z <- fresh noise minibatch         # 2. update generator
        descend  -log D(G(z))  w.r.t. theta_g     (D fixed)
```

- **Discriminator step:** an ordinary supervised update with labels "real" and "fake". The fake examples are treated as constants.
- **Generator step:** $G$ has no labels. Its gradient is obtained by backpropagating **through the discriminator** into the generator: $\nabla_{\theta_g}=\mathbb{E}_{\mathbf{z}}\big[\nabla_{\mathbf{x}}\ell(D(\mathbf{x}))\big|_{\mathbf{x}=G(\mathbf{z})}\,\partial G(\mathbf{z})/\partial\theta_g\big]$, i.e. $D$ tells $G$ in which direction in sample space a fake would look more real. The discriminator's weights are not updated in this step. This requires $G$'s output to be a differentiable function of its parameters, which is why discrete outputs such as words are hard for plain GANs.

**This is not ordinary supervised classification.** The "fake" class changes every time $G$ is updated, so $D$'s target distribution is non-stationary; there is no single fixed loss that both networks minimize but a two-player game with a **saddle-point** (Nash) equilibrium; and a loss that keeps falling for $D$ is a warning, not progress, because it means $G$ is losing.

### 4.3.5 Common architectures and conditional GANs

- **DCGAN-style architectures (images):** the generator maps $\mathbf{z}$ through a fully connected layer to a small feature map and then through **transposed (up-sampling) convolutions**, with batch normalization and ReLU, ending in $\tanh$; the discriminator mirrors it with **strided convolutions**, LeakyReLU and a final sigmoid, with no pooling.
- **Conditional GAN** *(Supplementary)*: feed a condition $\mathbf{y}$ (a class label, text or an image) to both networks, $G(\mathbf{z},\mathbf{y})$ and $D(\mathbf{x},\mathbf{y})$, so the generator can be told what to produce.
- **Wasserstein GAN** *(Supplementary)*: replaces the JSD with the Wasserstein distance, using a "critic" with a Lipschitz constraint; gradients remain informative even when the real and generated distributions do not overlap.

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

*Figure 4. GAN training. The discriminator is trained on real versus fake labels; the generator receives its learning signal only through the discriminator's output.*

### 4.3.6 A conceptual training walkthrough

Use a batch of two real and two fake samples (a toy illustration). In the discriminator's objective $V=\overline{\log D(\text{real})}+\overline{\log(1-D(\text{fake}))}$ (averages over the batch):

| Stage | $D(\text{real})$ | $D(\text{fake})$ | $V$ | Generator loss $-\overline{\log D(\text{fake})}$ | What is happening |
|:--|:--|:--|:--|:--|:--|
| 0. Start | 0.9, 0.8 | 0.2, 0.3 | $-0.454$ | 1.407 | Fakes are easy to spot: $D$ wins, $V$ is high |
| 1. After several $G$ updates, $D$ re-adapted | 0.6, 0.55 | 0.45, 0.5 | $-1.200$ | 0.746 | Fakes look more real, $D$ is unsure |
| $\infty$. Equilibrium $p_g=p_{\text{data}}$ | 0.5 | 0.5 | $-1.386=-\log4$ | $0.693=\log2$ | $D$ cannot do better than guessing |

The generator moves $V$ **down** towards $-\log4$ while the discriminator tries to push it up; at the equilibrium neither can improve. Watching only $D$'s loss or accuracy would not reveal whether the generated samples are any good.

### 4.3.7 Failure modes

- **Mode collapse:** $G$ finds a few samples that fool the current $D$ and produces only those, ignoring the other modes of $p_{\text{data}}$. $D$ then learns to reject them and $G$ jumps to a different mode, so the output cycles through a small set.
- **Instability and non-convergence:** simultaneous gradient steps on a game need not converge. For the simplest game $\min_x\max_yxy$ the updates $x\leftarrow x-\eta y$, $y\leftarrow y+\eta x$ multiply the squared distance $x^2+y^2$ by $(1+\eta^2)$ at every step: the iterates **spiral outwards** around the equilibrium at $(0,0)$.
- **Vanishing gradients:** a too-strong $D$ gives $G$ almost no usable gradient (Section 4.3.3).
- **Sensitivity to hyperparameters:** learning rates of the two networks, the ratio of updates, architecture and normalization choices can make the difference between convergence and failure.

### 4.3.8 Evaluation challenges

There is no likelihood to report, and the loss values do not measure sample quality. Practical metrics: the **Inception Score** (generated images should be individually recognizable and collectively diverse); the **Fréchet Inception Distance**, $\text{FID}=\|\boldsymbol\mu_r-\boldsymbol\mu_g\|^2+\operatorname{Tr}\big(\boldsymbol\Sigma_r+\boldsymbol\Sigma_g-2(\boldsymbol\Sigma_r\boldsymbol\Sigma_g)^{1/2}\big)$ between Gaussian fits of feature vectors of real and generated samples (lower is better); precision/recall of the generated set; and human judgement. All depend on the chosen feature extractor and sample size, and none detects every kind of failure such as memorizing training images.

### 4.3.9 Applications and comparison with other generators

Image synthesis, super-resolution, image-to-image translation, style transfer, data augmentation and synthetic tabular or medical data.

| Aspect | Autoencoder | VAE | GAN |
|:--|:--|:--|:--|
| Goal | Compress and reconstruct | Generate with an explicit latent model | Generate samples that look real |
| Training signal | Reconstruction error | Negative ELBO (reconstruction $+$ KL) | Adversarial game against a discriminator |
| Likelihood | None | Lower bound on $\log p(\mathbf{x})$ | None (implicit model) |
| Latent space | Unstructured | Regularized, has an encoder | Noise $\mathbf{z}$; no encoder in the basic model |
| Sample quality | Not a generator | Often blurry | Sharp, can lack diversity |
| Training stability | Stable | Stable | Difficult |
| Evaluation | Reconstruction loss | ELBO, plus sample inspection | FID, IS, human judgement |

---

## 4.4 Pointer-Generator Networks

### 4.4.1 Motivation: generate or copy

A standard decoder can only output words from its fixed vocabulary. In summarization or dialogue the right output often contains **names, numbers or rare words that appear in the source** ("Zorblax") and are absent from the vocabulary, where a normal model emits $\langle\text{UNK}\rangle$ or invents something. Abstractive summaries also need to reproduce facts accurately. A **pointer-generator network** (See et al.) can, at every step, either **generate** a word from the vocabulary or **copy** a word from the source by pointing at it with attention.

### 4.4.2 Attention, vocabulary and copy distributions

Start from a seq2seq model with attention (Module 3.3) with encoder states $h_1,\dots,h_S$ and decoder state $s_t$.

- **Attention distribution over source positions:** $a_{t,i}=\operatorname{softmax}_i(e_{t,i})$, $\sum_ia_{t,i}=1$; **context vector** $h_t^*=\sum_ia_{t,i}h_i$.
- **Vocabulary distribution:** $P_{\text{vocab}}(w)=\operatorname{softmax}\big(V'[s_t;h_t^*]+b\big)_w$ over the fixed vocabulary.
- **Generation probability:** a gate $p_{\text{gen}}=\sigma\big(w_h^\top h_t^*+w_s^\top s_t+w_x^\top x_t+b_{\text{ptr}}\big)\in(0,1)$, where $x_t$ is the decoder input. It is the probability of generating rather than copying.
- **Copy distribution:** the attention weight is moved onto the word type found at each source position, $P_{\text{copy}}(w)=\sum_{i:\,w_i=w}a_{t,i}$. If a word occurs at several positions its weights add.

### 4.4.3 Final mixture distribution

Define the **extended vocabulary** $V\cup\{\text{words in the current source}\}$. The final distribution is the mixture

$$P(w)=p_{\text{gen}}\,P_{\text{vocab}}(w)+\big(1-p_{\text{gen}}\big)\sum_{i:\,w_i=w}a_{t,i},$$

with $P_{\text{vocab}}(w)=0$ for words outside $V$. It sums to $p_{\text{gen}}+(1-p_{\text{gen}})=1$. The loss is the usual $-\log P(w_t^*)$ for the reference word $w_t^*$, now defined also for source-only words. When $p_{\text{gen}}\to1$ the model is a plain generator, and when $p_{\text{gen}}\to0$ it is a pure copier.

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

*Figure 5. Pointer-generator step. The final distribution mixes a generation path (through the vocabulary softmax) and a copy path (attention weights re-assigned to word identities).*

### 4.4.4 Worked copy-versus-generate example

Source tokens: [Germany, beat, Zorblax, today]. Vocabulary $V=\{$Germany, beat, won, the, today, UNK$\}$ ("Zorblax" is out-of-vocabulary). At the decoding step the attention is $a=(0.05,\,0.10,\,0.75,\,0.10)$, so the model is looking at "Zorblax".

*Scenario A: the model should copy.* $P_{\text{vocab}}=(0.05,\,0.15,\,0.30,\,0.20,\,0.10,\,0.20)$ and $p_{\text{gen}}=0.3$.

| Word | Generate part $p_{\text{gen}}P_{\text{vocab}}$ | Copy part $(1-p_{\text{gen}})\sum a$ | Final $P(w)$ |
|:--|:--|:--|:--|
| **Zorblax** | $0$ (not in $V$) | $0.7\cdot0.75=0.525$ | **0.525** |
| beat | $0.3\cdot0.15=0.045$ | $0.7\cdot0.10=0.070$ | 0.115 |
| today | $0.3\cdot0.10=0.030$ | $0.7\cdot0.10=0.070$ | 0.100 |
| won | $0.3\cdot0.30=0.090$ | $0$ | 0.090 |
| the | $0.3\cdot0.20=0.060$ | $0$ | 0.060 |
| UNK | $0.3\cdot0.20=0.060$ | $0$ | 0.060 |
| Germany | $0.3\cdot0.05=0.015$ | $0.7\cdot0.05=0.035$ | 0.050 |
| **Sum** | | | **1.000** |

A plain generator could give "Zorblax" probability $0$ (it would emit UNK with $0.2$); the pointer-generator gives it the highest probability, $0.525$.

*Scenario B: the model should generate a function word.* Now $P_{\text{vocab}}=(0.02,\,0.03,\,0.10,\,0.75,\,0.05,\,0.05)$ with a high $p_{\text{gen}}=0.9$. Then $P(\text{the})=0.9\cdot0.75=0.675$, while "Zorblax" only receives $0.1\cdot0.75=0.075$: the gate has switched the model into generate mode even though the attention still points at the rare word.

```python
vocab = ["Germany", "beat", "won", "the", "today", "UNK"]
src = ["Germany", "beat", "Zorblax", "today"]
a = [0.05, 0.10, 0.75, 0.10]               # attention over src
p_vocab = [0.05, 0.15, 0.30, 0.20, 0.10, 0.20]
p_gen = 0.3

final = {w: p_gen * p for w, p in zip(vocab, p_vocab)}
for w, ai in zip(src, a):                  # add copy probability
    final[w] = final.get(w, 0.0) + (1 - p_gen) * ai
print(round(final["Zorblax"], 3))          # 0.525
print(round(sum(final.values()), 3))       # 1.0
```

*Cost:* the extra work per step is $O(S)$ to scatter-add the attention weights onto word types, and the output size grows from $|V|$ to at most $|V|+S$.

### 4.4.5 Coverage mechanism *(Supplementary)*

Summarizers tend to repeat themselves because attention returns to the same source words. Coverage keeps a running sum of past attention, $c_{t,i}=\sum_{t'<t}a_{t',i}$, feeds it into the attention score $e_{t,i}=v^\top\tanh\big(W_hh_i+W_ss_t+w_cc_{t,i}+b\big)$ so the model knows what it has already covered, and adds a penalty $\sum_i\min(a_{t,i},c_{t,i})$ for attending again to covered positions. With the attention above and earlier coverage $c=(0,0,0.7,0)$ the penalty is $\min(0.75,0.7)=0.7$, which strongly discourages copying "Zorblax" a second time.

### 4.4.6 Applications and comparison

Applications: abstractive and extractive-abstractive summarization, headline generation, dialogue and question generation, data-to-text and any generation where names, numbers and rare terms must be reproduced exactly.

| Aspect | Encoder–decoder (with attention) | Pointer-generator |
|:--|:--|:--|
| Output space | Fixed vocabulary $V$ | $V\ \cup$ source words (extended vocabulary) |
| Rare and unseen words | UNK or wrong word | Can copy them exactly |
| Extra components | – | Gate $p_{\text{gen}}$, copy distribution; coverage optional |
| Factual reproduction | Weaker | Stronger |
| Output distribution | $P_{\text{vocab}}$ | $p_{\text{gen}}P_{\text{vocab}}+(1-p_{\text{gen}})P_{\text{copy}}$ |
| Typical risk | Hallucination, UNK | Copies too much (little abstraction), repetition without coverage |

---

## 4.5 Transformer Networks

### 4.5.1 Motivation

An RNN encoder–decoder (even with attention) has two limits: its computation must run **one time step after another**, so training cannot be parallelized across positions, and information between distant positions must travel through many recurrent steps. The Transformer ("attention is all you need") removes recurrence and builds the whole model from **attention and feed-forward layers**: every position can interact with every other position in a single layer (a path of length $O(1)$) and all positions are processed in parallel.

### 4.5.2 Token embeddings and positional information

Each token id is mapped to a learned embedding of size $d_{\text{model}}$. Self-attention treats its input as a *set* (permuting the tokens simply permutes the outputs), so word order must be injected explicitly by adding a **positional encoding** to each embedding. The original **sinusoidal** encoding for position $pos$ and dimension pair $i$ is

$$PE_{(pos,2i)}=\sin\!\Big(\frac{pos}{10000^{2i/d_{\text{model}}}}\Big),\qquad PE_{(pos,2i+1)}=\cos\!\Big(\frac{pos}{10000^{2i/d_{\text{model}}}}\Big).$$

Different dimensions use different wavelengths (from $2\pi$ up to $10000\cdot2\pi$), like the digits of a clock, and $PE_{pos+k}$ is a linear function of $PE_{pos}$, which lets the model learn relative offsets. For $d_{\text{model}}=4$:

| Position | $\sin(pos)$ | $\cos(pos)$ | $\sin(pos/100)$ | $\cos(pos/100)$ |
|:--|:--|:--|:--|:--|
| 0 | 0 | 1 | 0 | 1 |
| 1 | 0.8415 | 0.5403 | 0.0100 | 1.0000 |
| 2 | 0.9093 | $-0.4161$ | 0.0200 | 0.9998 |

*(Supplementary)* Learned position embeddings work equally well in practice.

### 4.5.3 Scaled dot-product attention

Stack the $n$ token vectors in a matrix $X\in\mathbb{R}^{n\times d_{\text{model}}}$. Self-attention projects them three times with learned matrices:

$$Q=XW_Q,\qquad K=XW_K,\qquad V=XW_V,\qquad\operatorname{Attention}(Q,K,V)=\operatorname{softmax}\!\Big(\frac{QK^\top}{\sqrt{d_k}}\Big)V.$$

| Matrix | Shape | Meaning |
|:--|:--|:--|
| $X$ | $n\times d_{\text{model}}$ | Input token vectors |
| $W_Q,W_K$ | $d_{\text{model}}\times d_k$ | Projections to queries and keys |
| $W_V$ | $d_{\text{model}}\times d_v$ | Projection to values |
| $Q,K$ | $n\times d_k$ | Row $i$ is the query (what token $i$ looks for) or key (what token $i$ offers) |
| $V$ | $n\times d_v$ | Information carried by each token |
| $QK^\top$ | $n\times n$ | Score between every pair of tokens |
| Output | $n\times d_v$ | Row $i$ is the weighted average of the value rows, weights from the softmax of row $i$ |

The scaling by $\sqrt{d_k}$ keeps the score variance at 1 (Module 3.3.4). The query–key–value roles are the same as in Module 3.3, but here queries, keys and values all come from the **same** sequence ("self"-attention) and have separate learned projections.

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

*Numerical example.* Three tokens $X=\begin{bmatrix}1&0\\0&1\\1&1\end{bmatrix}$ with $W_Q=W_K=W_V=I$ and $d_k=2$. The score matrix is $XX^\top/\sqrt2=\dfrac1{\sqrt2}\begin{bmatrix}1&0&1\\0&1&1\\1&1&2\end{bmatrix}$. Softmax of row 3 $(0.707,0.707,1.414)$ is $(0.248,0.248,0.504)$, so the output for token 3 is $0.248(1,0)+0.248(0,1)+0.504(1,1)=(0.752,0.752)$. All rows:

| Token | Attention weights | Output |
|:--|:--|:--|
| 1 | (0.401, 0.198, 0.401) | (0.802, 0.599) |
| 2 | (0.198, 0.401, 0.401) | (0.599, 0.802) |
| 3 | (0.248, 0.248, 0.504) | (0.752, 0.752) |

With a **causal mask** (Section 4.5.7) the rows become $(1,0,0)$, $(0.330,0.670,0)$ and $(0.248,0.248,0.504)$, giving outputs $(1,0)$, $(0.330,0.670)$ and $(0.752,0.752)$.

```python
import numpy as np
np.set_printoptions(precision=4, suppress=True)

def softmax_rows(S):
    e = np.exp(S - S.max(axis=1, keepdims=True))
    return e / e.sum(axis=1, keepdims=True)

def self_attention(X, Wq, Wk, Wv, causal=False):
    Q, K, V = X @ Wq, X @ Wk, X @ Wv
    S = Q @ K.T / np.sqrt(K.shape[1])      # (n, n) scaled scores
    if causal:                             # hide future positions
        future = np.triu(np.ones_like(S), k=1) == 1
        S = np.where(future, -1e9, S)
    A = softmax_rows(S)
    return A, A @ V

X = np.array([[1., 0.], [0., 1.], [1., 1.]])
I = np.eye(2)
A, out = self_attention(X, I, I, I)
print(A[2], out[2])
# [0.2483 0.2483 0.5035] [0.7517 0.7517]
A, out = self_attention(X, I, I, I, causal=True)
print(A[1], out[1])
# [0.3302 0.6698 0.    ] [0.3302 0.6698]
```

*Cost:* $QK^\top$ is $O(n^2d_k)$ and the attention matrix needs $O(n^2)$ memory.

### 4.5.4 Multi-head attention

One attention head produces one weighting pattern per token. **Multi-head attention** runs $h$ attention operations in parallel in different learned subspaces, so that different heads can track different relations (for example syntax, nearby words, coreference):

$$\operatorname{head}_j=\operatorname{Attention}\big(XW_Q^{(j)},XW_K^{(j)},XW_V^{(j)}\big),\qquad\operatorname{MultiHead}(X)=\operatorname{Concat}\big(\operatorname{head}_1,\dots,\operatorname{head}_h\big)W_O,$$

with $d_k=d_v=d_{\text{model}}/h$ so that the total cost is the same as a single full-width head. The concatenation has shape $n\times d_{\text{model}}$ and $W_O\in\mathbb{R}^{d_{\text{model}}\times d_{\text{model}}}$ mixes the heads. The layer has $4d_{\text{model}}^2$ weights (ignoring biases): $W_Q,W_K,W_V,W_O$. For $d_{\text{model}}=512$ and $h=8$, each head has $d_k=64$.

### 4.5.5 Feed-forward sublayers, residual connections and layer normalization

- **Position-wise feed-forward network:** the same two-layer network applied independently to every position, $\operatorname{FFN}(x)=\max(0,xW_1+b_1)W_2+b_2$, with $W_1\in\mathbb{R}^{d_{\text{model}}\times d_{ff}}$, $W_2\in\mathbb{R}^{d_{ff}\times d_{\text{model}}}$, usually $d_{ff}=4d_{\text{model}}$. Attention mixes information *across* positions; the FFN transforms it *within* each position.
- **Residual connection:** each sublayer's output is added to its input, $x+\operatorname{Sublayer}(x)$. This identity path gives gradients a direct route through a deep stack, the same idea as the additive memory path of the LSTM.
- **Layer normalization:** $\operatorname{LN}(x)=\gamma\odot\dfrac{x-\mu}{\sqrt{\sigma^2+\epsilon}}+\beta$, with $\mu,\sigma^2$ computed over the features of **one token** (not over the batch), and learned $\gamma,\beta$. For $x=(1,2,3,6)$: $\mu=3$, $\sigma^2=3.5$, so $\operatorname{LN}(x)\approx(-1.07,-0.53,0,1.60)$ with $\gamma=1,\beta=0$.

The original ("post-LN") sublayer is $\operatorname{LN}\big(x+\operatorname{Sublayer}(x)\big)$; *(Supplementary)* applying the normalization before the sublayer ("pre-LN") makes very deep models easier to train.

### 4.5.6 Encoder, decoder and encoder–decoder layouts

- **Encoder layer:** multi-head self-attention $\to$ add and norm $\to$ FFN $\to$ add and norm. A stack of $N$ layers ($N=6$ in the original model).
- **Decoder layer:** *masked* self-attention (each position sees only earlier ones) $\to$ add and norm $\to$ **cross-attention** whose queries come from the decoder and whose keys and values come from the **encoder output** $\to$ add and norm $\to$ FFN $\to$ add and norm. Cross-attention is the Transformer's version of the encoder–decoder attention of Module 3.3.
- A final linear layer and softmax turn each decoder output into a distribution over the vocabulary.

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

*Figure 7. Encoder–decoder Transformer. Each box inside the encoder and decoder is followed by a residual connection and layer normalization (not drawn).*

| Layout | Attention | Typical use |
|:--|:--|:--|
| **Encoder-only** | Bidirectional self-attention | Contextual text representations, classification, tagging, retrieval (BERT-style) |
| **Decoder-only** | Causal self-attention | Text generation, conversation, language modelling (GPT-style) |
| **Encoder–decoder** | Encoder self-attention, decoder causal self-attention and cross-attention | Translation, summarization |

### 4.5.7 Causal and padding masks

Masks are added to the scores before the softmax: a masked score is set to $-\infty$ (in practice $-10^9$), so its weight becomes $0$.

- **Padding mask:** sentences in a batch are padded to equal length; keys at padding positions are masked so that no token attends to padding.
- **Causal (look-ahead) mask:** in the decoder, position $t$ may attend only to positions $\le t$, i.e. the entries above the diagonal of the $n\times n$ score matrix are masked. This stops the model from "seeing the answer" during training.

### 4.5.8 Training objective and autoregressive inference

The objective is the same token-level cross-entropy as for RNN seq2seq, $-\sum_t\log p(y_t\mid y_{<t},\mathbf{x})$. Because the target sequence is known during training and the causal mask enforces the left-to-right dependency, **all target positions are computed in a single parallel forward pass** (teacher forcing without any sequential loop), which is the main training advantage over recurrent decoders. At **inference** the next token is not yet known, so the decoder runs autoregressively, one token at a time (greedy or beam search); *(Supplementary)* the keys and values of already generated tokens are cached so that each new step only computes attention for the new position. *(Supplementary)* Typical training details: Adam with a learning-rate warm-up, dropout, and label smoothing.

### 4.5.9 Complexity and sequence-length limitations

For sequence length $n$ and model width $d$:

| Layer type | Time per layer | Memory for interactions | Sequential operations | Maximum path between two positions |
|:--|:--|:--|:--|:--|
| Self-attention | $O(n^2d)$ | $O(n^2)$ | $O(1)$ | $O(1)$ |
| Recurrent (RNN/LSTM) | $O(nd^2)$ | $O(n)$ states | $O(n)$ | $O(n)$ |
| Feed-forward sublayer | $O(nd\,d_{ff})$ | – | $O(1)$ | – |

Self-attention is cheaper than a recurrent layer when $n<d$ (for $n=100,d=512$: $5.1\times10^6$ against $2.6\times10^7$ operations) but more expensive for long sequences (for $n=2000$: $2.0\times10^9$ against $5.2\times10^8$). The attention matrix of $n=4096$ tokens has $4096^2\approx1.7\times10^7$ entries *per head per layer*, so **context length is limited by quadratic time and memory**. *(Supplementary)* Remedies include sparse or sliding-window attention, low-rank and linear-attention approximations, and memory-efficient exact implementations.

### 4.5.10 Comparison with RNN/LSTM encoder–decoder models

| Aspect | RNN / LSTM encoder–decoder (with attention) | Transformer |
|:--|:--|:--|
| Sequence processing | One step after another | All positions in parallel (training) |
| Training speed | Limited by sequential dependency | Much faster on parallel hardware |
| Path between distant tokens | $O(n)$ steps | $O(1)$ (direct attention) |
| Long-range dependencies | Gated memory helps, still hard | Direct access to every token |
| Order information | Built in through recurrence | Must be added (positional encodings) |
| Cost per layer | $O(nd^2)$ | $O(n^2d)$ |
| Memory with sequence length | $O(n)$ | $O(n^2)$ for attention scores |
| Inference | Constant state per step | Attends to all earlier tokens (cache grows with $n$) |
| Typical downside | Slow training, vanishing gradients | Quadratic cost, needs large data |

### 4.5.11 Applications

- **Translation:** encoder–decoder Transformers.
- **Conversation modelling:** decoder-only (or encoder–decoder) models that attend to the whole dialogue history.
- **Text representation:** encoder-only Transformers produce a contextual vector for every token and for the whole sentence, used for classification, tagging, semantic similarity and retrieval (see Module 5.2 and 8.3).

---

## Worked Example

**Problem.** A one-dimensional VAE models a data point $x=1.5$ with a one-dimensional latent code. The encoder has produced $\mu=0.5$ and $\sigma=0.8$. The decoder is linear, $\hat x=wz+b$ with $w=2$, $b=1$, and the likelihood is Gaussian with unit variance, so the reconstruction term is $\tfrac12(x-\hat x)^2$. The prior is $\mathcal{N}(0,1)$ and the noise sample drawn is $\varepsilon=-0.5$.

(a) Compute the KL term. (b) Reparameterize to get $z$. (c) Decode and compute the reconstruction term. (d) Compute the negative ELBO. (e) Compute $\partial\mathcal{L}/\partial\mu$ and $\partial\mathcal{L}/\partial\sigma$ through the reparameterization and verify them numerically. (f) Take one gradient step with $\eta=0.1$ (holding $\varepsilon$ fixed). (g) Explain why the trick was necessary and state the cost.

**Approach.** The loss is $\mathcal{L}=\tfrac12(x-wz-b)^2+\tfrac12(\mu^2+\sigma^2-1-\ln\sigma^2)$ with $z=\mu+\sigma\varepsilon$. The first term is evaluated at the sampled $z$; the second is the closed-form KL of Section 4.2.3.

**(a) KL.** $\mathrm{KL}=\tfrac12\big(0.25+0.64-1-\ln0.64\big)=\tfrac12(-0.11+0.4463)=0.1681$.

**(b) Reparameterization.** $z=\mu+\sigma\varepsilon=0.5+0.8(-0.5)=0.1$.

**(c) Decode and reconstruct.** $\hat x=2(0.1)+1=1.2$, so the error is $x-\hat x=0.3$ and the reconstruction term is $\tfrac12(0.3)^2=0.045$.

**(d) Negative ELBO.** $\mathcal{L}=0.045+0.1681=0.2131$.

**(e) Gradients.** By the chain rule through $z=\mu+\sigma\varepsilon$ (so $\partial z/\partial\mu=1$, $\partial z/\partial\sigma=\varepsilon$), with $\partial\mathcal{L}_{\text{rec}}/\partial z=(\hat x-x)\,w=(-0.3)(2)=-0.6$:

$$\frac{\partial\mathcal{L}}{\partial\mu}=-0.6\cdot1+\mu=-0.6+0.5=-0.10,\qquad\frac{\partial\mathcal{L}}{\partial\sigma}=-0.6\cdot\varepsilon+\Big(\sigma-\frac1\sigma\Big)=0.30+(0.8-1.25)=-0.15 .$$

(The KL derivatives are $\partial/\partial\mu=\mu$ and $\partial/\partial\sigma=\sigma-1/\sigma$.) *Numerical check:* central differences of $\mathcal{L}(\mu,\sigma)$ with $\varepsilon$ fixed give $-0.1000$ and $-0.1500$, which match.

*Interpretation.* $\partial\mathcal{L}/\partial\mu<0$: increasing $\mu$ lowers the loss, because the reconstruction ($\hat x=1.2$) is below the target ($1.5$) and a larger $z$ raises $\hat x$; this outweighs the KL pull of $\mu$ towards $0$. $\partial\mathcal{L}/\partial\sigma<0$: the KL term wants $\sigma$ closer to $1$ (larger), which also moves in the direction of the loss decrease.

**(f) One step.** $\mu\leftarrow0.5-0.1(-0.10)=0.51$ and $\sigma\leftarrow0.8-0.1(-0.15)=0.815$. Re-evaluating with the same $\varepsilon$ gives $\mathcal{L}=0.2102<0.2131$. (With a fresh $\varepsilon$ at every step the loss only decreases on average, because the training objective is an expectation over $\varepsilon$.)

**(g) Why the trick.** Without it, $z$ would be drawn from $\mathcal{N}(\mu,\sigma^2)$ and the sampling operation has no derivative with respect to $\mu,\sigma$, so the encoder could not be trained by backpropagation. With the trick the randomness is the external $\varepsilon$ and every operation is differentiable. A Monte Carlo estimate of the KL by sampling gives $0.1686$, close to the closed form $0.1681$, which shows why the closed form is preferred (no sampling noise). **Complexity:** per example one encoder pass, one decoder pass and $O(k)$ for the KL with $k$ latent dimensions.

```python
import numpy as np

x, w, b = 1.5, 2.0, 1.0       # data; decoder x_hat = w*z + b
eps = -0.5                    # the fixed noise sample

def neg_elbo(mu, s):
    z = mu + s * eps                       # reparameterization
    rec = 0.5 * (x - (w * z + b)) ** 2
    kl = 0.5 * (mu**2 + s**2 - 1 - np.log(s**2))
    return rec + kl

mu, s, h = 0.5, 0.8, 1e-6
xh = w * (mu + s * eps) + b
g_mu = (xh - x) * w + mu                       # analytic gradients
g_s = (xh - x) * w * eps + (s - 1 / s)
fd_mu = (neg_elbo(mu + h, s) - neg_elbo(mu - h, s)) / (2 * h)
fd_s = (neg_elbo(mu, s + h) - neg_elbo(mu, s - h)) / (2 * h)
print(round(neg_elbo(mu, s), 4))               # 0.2131
print(round(g_mu, 3), round(g_s, 3))           # -0.1 -0.15
print(round(fd_mu, 3), round(fd_s, 3))         # -0.1 -0.15
```

---

## Common Mistakes

> **Watch Out:** The ELBO is a **lower bound** on $\log p_\theta(\mathbf{x})$, not the likelihood itself, and the gap equals $\mathrm{KL}(q_\phi(\mathbf{z}\mid\mathbf{x})\,\|\,p_\theta(\mathbf{z}\mid\mathbf{x}))$. The KL term is taken between the **encoder's posterior and the prior** (not between data and model), and it enters the loss with a *plus* sign (it is subtracted in the ELBO that is maximized). To generate new data, sample $\mathbf{z}$ from the **prior** and decode; the encoder and its noise are used only in training and for encoding real inputs.

> **Watch Out:** A GAN is **not** an ordinary classifier trained to minimize a loss. If the discriminator's loss goes to zero it has won, which starves the generator of useful gradients, so a very low $D$ loss signals failure, not success. At the ideal equilibrium $D\equiv\tfrac12$ and $V=-\log4$. Also remember that the generator is trained through the discriminator, with $D$'s weights frozen, and that the saturating loss $\log(1-D(G(\mathbf{z})))$ gives almost no gradient early in training, which is why the non-saturating form is used.

> **Watch Out:** In a Transformer decoder the **causal mask** is essential during training: without it each position can attend to the very token it must predict, the loss collapses to nearly zero and the model learns nothing useful for generation. Padding masks and causal masks are different and are often both needed. Also, do not forget the $1/\sqrt{d_k}$ scaling, that positional information must be added explicitly, and that cross-attention takes its **queries from the decoder** and its keys and values from the encoder. For the pointer-generator, remember that copy probabilities of the **same word at several source positions add up**, and that out-of-vocabulary words get probability only from the copy term.

---

## Solved Practice Questions

**Question 1 (GAN: optimal discriminator and loss behaviour).** A data distribution over two points $\{A,B\}$ is $p_{\text{data}}=(0.8,0.2)$ and the generator produces $p_g=(0.4,0.6)$. (a) Find the optimal discriminator. (b) Compute $V(D^*,G)$ directly and check it against $-\log4+2\,\mathrm{JSD}$. (c) A generated sample has discriminator logit $a=-4$: compare the gradients of the saturating and the non-saturating generator losses.

*Solution.* (a) $D^*(A)=\dfrac{0.8}{0.8+0.4}=0.667$ and $D^*(B)=\dfrac{0.2}{0.2+0.6}=0.25$.

(b) $V=\sum_x\big[p_{\text{data}}\ln D^*+p_g\ln(1-D^*)\big]=0.8\ln0.667+0.2\ln0.25+0.4\ln0.333+0.6\ln0.75=-0.3244-0.2773-0.4394-0.1726=-1.2137$.
For the JSD take $m=\tfrac12(p_{\text{data}}+p_g)=(0.6,0.4)$. $\mathrm{KL}(p_{\text{data}}\|m)=0.8\ln\tfrac{0.8}{0.6}+0.2\ln\tfrac{0.2}{0.4}=0.2301-0.1386=0.0915$ and $\mathrm{KL}(p_g\|m)=0.4\ln\tfrac{0.4}{0.6}+0.6\ln\tfrac{0.6}{0.4}=-0.1622+0.2433=0.0811$, so $\mathrm{JSD}=\tfrac12(0.0915+0.0811)=0.0863$ and $-\log4+2(0.0863)=-1.3863+0.1726=-1.2137$. The two agree. Since the JSD is positive, $V$ is above its minimum $-1.386$: the generator is not yet perfect.

(c) With $a=-4$, $D=\sigma(-4)=0.018$. The saturating loss $\ln(1-D)$ has gradient $-\sigma(a)=-0.018$ with respect to the logit (almost none), whereas the non-saturating loss $-\ln D$ has gradient magnitude $1-\sigma(a)=0.982$. The generator receives a roughly 55 times stronger signal exactly when it is doing badly.

**Question 2 (Transformer size, cost and masking).** (a) Count the parameters of one encoder layer with $d_{\text{model}}=512$, $h=8$, $d_{ff}=2048$ (include biases; two layer norms). (b) Compare the cost of self-attention $O(n^2d)$ with that of a recurrent layer $O(nd^2)$ for $n=100$ and $n=2000$ at $d=512$. (c) Which statement about masks is correct? (i) The causal mask is applied only at inference. (ii) The causal mask sets scores of future positions to $-\infty$ before the softmax so that their weights are $0$. (iii) The padding mask removes the need for the causal mask. (iv) The causal mask is applied after the softmax by deleting columns.

*Solution.* (a) Multi-head attention: four matrices $W_Q,W_K,W_V,W_O$ of size $512\times512$ plus four biases of 512: $4(262{,}144+512)=1{,}050{,}624$ (splitting into 8 heads of width 64 does not change the count). Feed-forward: $512\cdot2048+2048+2048\cdot512+512=2{,}099{,}712$. Two layer norms with $\gamma$ and $\beta$: $2\cdot2\cdot512=2048$. Total $=1{,}050{,}624+2{,}099{,}712+2048=\mathbf{3{,}152{,}384}$. About two thirds of the weights are in the FFN.

(b) $n=100$: $n^2d=5.12\times10^6$ against $nd^2=2.62\times10^7$, so self-attention is about $5\times$ cheaper. $n=2000$: $n^2d=2.05\times10^9$ against $nd^2=5.24\times10^8$, so self-attention is about $3.9\times$ more expensive. The crossover is at $n=d$. The recurrent layer, however, cannot be parallelized over time.

(c) Statement (ii) is correct. Masking is done on the *scores before the softmax* (so the remaining weights still sum to 1) and it is needed in **training**, where the whole target is visible; (i) and (iv) are wrong for these reasons and (iii) is wrong because padding and future positions are different things.

**Question 3 (decoding: temperature, length normalization, beam width).** (a) The decoder logits are $z=(2,1,0)$. Compute the softmax with temperature $\tau=0.5$, $1$ and $2$. (b) Two finished beam hypotheses have probabilities $0.05$ (3 tokens) and $0.02$ (5 tokens). Which is chosen without and with length normalization ($\alpha=1$)? (c) Explain why beam width $B=1$ equals greedy decoding and give the cost of beam search for $T=20$, $B=5$, $|V|=30{,}000$.

*Solution.* (a) $\operatorname{softmax}(z/\tau)$: for $\tau=1$, $e^{(2,1,0)}=(7.389,2.718,1)$ with sum $11.107$, giving $(0.665,0.245,0.090)$; for $\tau=0.5$, $e^{(4,2,0)}=(54.60,7.389,1)$ with sum $62.99$, giving $(0.867,0.117,0.016)$; for $\tau=2$, $e^{(1,0.5,0)}=(2.718,1.649,1)$ with sum $5.367$, giving $(0.507,0.307,0.186)$. Low temperature sharpens the distribution (closer to greedy), high temperature flattens it (more diverse).

(b) Raw log-probabilities: $\ln0.05=-2.996$ and $\ln0.02=-3.912$, so the 3-token hypothesis wins. Normalized by length: $-2.996/3=-0.999$ and $-3.912/5=-0.782$, so the 5-token hypothesis wins. Normalization removes the built-in preference for short outputs.

(c) With $B=1$ the single best partial hypothesis is extended by its single best token at every step, which is exactly greedy decoding. For $B=5$ each step scores $B|V|=150{,}000$ candidates and runs $B$ decoder steps, so $T=20$ steps need about $20\cdot5=100$ decoder evaluations and $20\cdot150{,}000=3\times10^6$ candidate scores, against 20 evaluations for greedy decoding. Exhaustive search would need $|V|^T\approx10^{89}$.

---

## Unsolved Practice Set

**Question 1.** A VAE with a two-dimensional latent space encodes an input into $\boldsymbol\mu=(0.4,-1.2)$ and $\boldsymbol\sigma=(1.5,0.3)$. The decoder is $\hat x=z_1-2z_2+0.5$ with a unit-variance Gaussian likelihood, the data point is $x=1.0$ and the noise sample is $\boldsymbol\varepsilon=(1,-1)$. (a) Derive the ELBO from $\log p_\theta(\mathbf{x})$ using Jensen's inequality and state the exact gap. (b) Compute the KL term, the sampled $\mathbf{z}$, the reconstruction term and the negative ELBO. (c) Compute $\partial\mathcal{L}/\partial\mu_1$ and $\partial\mathcal{L}/\partial\sigma_2$ using the reparameterization trick. (d) Explain posterior collapse, how you would detect it in this model, and two ways to prevent it.

**Question 2.** On a minibatch, a GAN discriminator outputs $D(\mathbf{x}_{\text{real}})=(0.7,\,0.9,\,0.8)$ and $D(G(\mathbf{z}))=(0.1,\,0.2,\,0.3)$. (a) Compute the value of $V$ for this batch. (b) Compute the saturating and the non-saturating generator losses and the gradient of each with respect to the logit of the first fake sample. (c) Explain, using the optimal discriminator, what $D\equiv0.5$ means and why it is the target of training. (d) The real data has three clusters but the generator only ever produces samples from one of them: name this problem, explain why the training dynamics produce it, and describe one remedy. (e) Why is a decreasing discriminator loss alone not evidence that the generator is improving?

**Question 3.** (a) For three tokens with $X=\begin{bmatrix}1&1\\2&0\\0&1\end{bmatrix}$, $W_Q=W_K=W_V=I$ and $d_k=2$, compute the scaled score matrix, the attention weights and the output of self-attention with a causal mask. (b) For a source "cat dog cat" the pointer-generator has attention $a=(0.2,0.5,0.3)$, $P_{\text{vocab}}(\text{cat})=0.1$, $P_{\text{vocab}}(\text{dog})=0.2$, $P_{\text{vocab}}(\text{sat})=0.7$ and $p_{\text{gen}}=0.6$: compute the final probability of every word and verify that they sum to $1$. (c) Compare a Transformer encoder–decoder and an LSTM encoder–decoder with attention for translating 500-token documents: discuss training parallelism, memory, long-range dependencies and positional information, and state when you would prefer each.

---

## One-Page Revision Sheet

### Sequence-to-sequence and decoding (4.1)

| Item | Key fact |
|:--|:--|
| Factorization | $p(\mathbf{y}\mid\mathbf{x})=\prod_tp(y_t\mid y_{<t},\mathbf{x})$ |
| Loss | Token cross-entropy, teacher forcing (true $y_{t-1}$ as input), perplexity $=\exp$(mean loss) |
| Greedy | $\arg\max$ per step, cannot recover from early errors |
| Beam search | Keep $B$ best prefixes by $\sum\log p$; $B=1$ is greedy; cost $O(TB\vert V\vert )$; use length normalization $\frac1{\vert \mathbf{y}\vert ^\alpha}\sum\log p$ |
| Temperature | $\operatorname{softmax}(z/\tau)$: low $\tau$ sharpens, high $\tau$ flattens |
| Metrics | BLEU (translation), ROUGE (summarization), perplexity, human judgement |
| Failure modes | Exposure bias, generic replies, repetition, hallucination, short-output bias, rare words |

### VAE (4.2)

| Item | Key fact |
|:--|:--|
| Model | $\mathbf{z}\sim\mathcal{N}(0,I)$, $p_\theta(\mathbf{x}\mid\mathbf{z})$; encoder $q_\phi(\mathbf{z}\mid\mathbf{x})=\mathcal{N}(\boldsymbol\mu,\operatorname{diag}\boldsymbol\sigma^2)$ |
| ELBO | $\mathbb{E}_q[\log p_\theta(\mathbf{x}\mid\mathbf{z})]-\mathrm{KL}(q_\phi\Vert p(\mathbf{z}))$; $\log p(\mathbf{x})=\text{ELBO}+\mathrm{KL}(q_\phi\Vert p_\theta(\mathbf{z}\mid\mathbf{x}))$ |
| KL (Gaussian) | $\tfrac12\sum_j(\mu_j^2+\sigma_j^2-1-\ln\sigma_j^2)$ |
| Reparameterization | $\mathbf{z}=\boldsymbol\mu+\boldsymbol\sigma\odot\boldsymbol\varepsilon$, $\boldsymbol\varepsilon\sim\mathcal{N}(0,I)$; $\partial z/\partial\mu=1$, $\partial z/\partial\sigma=\varepsilon$ |
| Loss | Negative ELBO: reconstruction (MSE or BCE) $+$ KL |
| Sampling | $\mathbf{z}\sim\mathcal{N}(0,I)$, decode |
| AE vs VAE | AE: one code, no generative model; VAE: distribution, KL regularization, generates |
| Limits | Posterior collapse (KL$\to0$, decoder ignores $\mathbf{z}$; fix by KL annealing, free bits, weaker decoder), blurry samples, bound is not equality |

### GAN (4.3)

| Item | Key fact |
|:--|:--|
| Objective | $\min_G\max_D\ \mathbb{E}_{p_{\text{data}}}[\log D(\mathbf{x})]+\mathbb{E}_{p_z}[\log(1-D(G(\mathbf{z})))]$ |
| Optimal $D$ | $D^*=\dfrac{p_{\text{data}}}{p_{\text{data}}+p_g}$; $V(D^*,G)=-\log4+2\,\mathrm{JSD}(p_{\text{data}}\Vert p_g)$ |
| Equilibrium | $p_g=p_{\text{data}}$, $D\equiv\tfrac12$, $V=-\log4$ |
| Non-saturating loss | Maximize $\log D(G(\mathbf{z}))$; gradient $1-\sigma(a)$ instead of $-\sigma(a)$ |
| Training | Alternate: $k$ discriminator steps, one generator step (through $D$, $D$ frozen) |
| Failures | Mode collapse, instability (gradient descent–ascent spirals), vanishing gradients, hyperparameter sensitivity |
| Evaluation | IS, FID (lower is better), precision/recall, human judgement; loss is not a quality measure |
| Variants | DCGAN (transposed/strided convs), conditional GAN, WGAN |

### Pointer-generator (4.4)

| Item | Key fact |
|:--|:--|
| Final distribution | $P(w)=p_{\text{gen}}P_{\text{vocab}}(w)+(1-p_{\text{gen}})\sum_{i:\,w_i=w}a_{t,i}$ |
| Gate | $p_{\text{gen}}=\sigma(w_h^\top h_t^*+w_s^\top s_t+w_x^\top x_t+b)$ |
| Extended vocabulary | $V\cup$ source words, size $\le\vert V\vert +S$; OOV words get probability only from copying |
| Coverage | $c_t=\sum_{t'<t}a_{t'}$, penalty $\sum_i\min(a_{t,i},c_{t,i})$ to reduce repetition |
| Use | Summarization, dialogue, data-to-text |

### Transformer (4.5)

| Item | Key fact |
|:--|:--|
| Attention | $\operatorname{softmax}(QK^\top/\sqrt{d_k})V$, $Q=XW_Q$, $K=XW_K$, $V=XW_V$ |
| Multi-head | $h$ heads, $d_k=d_v=d_{\text{model}}/h$, concat then $W_O$; $4d_{\text{model}}^2$ weights |
| Positions | $PE_{(pos,2i)}=\sin(pos/10000^{2i/d})$, $PE_{(pos,2i+1)}=\cos(\cdot)$ added to embeddings |
| Sublayers | FFN $\max(0,xW_1+b)W_2+b$ ($d_{ff}=4d$); residual $x+\text{Sublayer}(x)$; layer norm over features of a token |
| Layouts | Encoder-only (representations), decoder-only (generation), encoder–decoder (translation, cross-attention: Q from decoder, K, V from encoder) |
| Masks | Padding mask (ignore pads), causal mask (no future tokens), set scores to $-\infty$ before softmax |
| Training / inference | Parallel over all positions with teacher forcing / autoregressive, one token at a time |
| Cost | Self-attention $O(n^2d)$ time, $O(n^2)$ memory, $O(1)$ path; RNN $O(nd^2)$, $O(n)$ path |
| Encoder layer parameters ($d=512$, $d_{ff}=2048$) | $3{,}152{,}384$ with biases and 2 layer norms |

### Comparisons and decision rules

| | Autoregressive seq2seq / Transformer | VAE | GAN |
|:--|:--|:--|:--|
| Likelihood | Exact token-by-token sequence likelihood | Lower bound (ELBO) | None |
| Training | Stable | Stable | Hard |
| Typical data | Text, discrete sequences | Images, representations | Images, continuous data |

The exact-likelihood entry applies to autoregressive and encoder–decoder Transformers; encoder-only Transformers do not define a left-to-right joint sequence likelihood.

- Text output with exact probabilities needed: autoregressive model; use beam search for translation, sampling for open-ended generation.
- Rare names or numbers must be reproduced: add copying (pointer-generator).
- Long inputs, parallel training: Transformer; very long sequences: reduce the quadratic attention cost.
- Need an encoder, smooth latent space or likelihood bound: VAE. Need the sharpest samples and can tolerate unstable training: GAN.
- Probability of long sequences: add log-probabilities and compare using per-token perplexity or length-normalized scores.
