# Learning Representations

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** A model can only use what it is shown, and raw data (pixels, characters, word ids) are a poor way to show it. A **representation** is a better description of the same data: a list of numbers arranged so that things that *behave* alike are *close together* and the facts a task needs are easy to read off. For words, the raw description "word number 4,712" says nothing about meaning, whereas a learned vector places "cat" near "dog" and far from "tax". **Representation learning** lets the machine discover such descriptions from data instead of having a human design them by hand.

**Notation.** $\phi(\mathbf{x})$ is a representation (feature map) of an input $\mathbf{x}$, $E\in\mathbb{R}^{|V|\times d}$ an embedding matrix for a vocabulary $V$, $d$ the embedding dimension, $\sigma$ the sigmoid, $\tau$ a temperature. Parts marked *(supplementary)* go beyond the listed syllabus bullets. Modules 1 (probability, optimization), 3 (sequence models) and 4 (Transformers) are assumed.

## 1. Introduction and Overview

**What the topic is about.** How to turn raw data into vectors that make learning easy: the foundations of representation learning (5.1) and its application to text (5.2).

**Why it matters.** The quality of a representation bounds what any downstream model can achieve. Modern NLP, retrieval and multimodal systems are built on pretrained representations that are reused across tasks.

**Problem addressed.** Raw symbols such as word ids carry no notion of similarity, and hand-designed features are costly, task-specific and brittle. Representation learning trains the features from data.

**Prerequisites.** Vectors, dot products and norms; softmax and cross-entropy; gradient descent (Module 1); recurrent models and attention (Modules 3 and 4).

**Major components.**

```mermaid
flowchart TD
    R["Learning representations"] --> F["5.1 Foundations"]
    R --> T["5.2 Text"]
    F --> F1["Engineered versus learned"]
    F --> F2["Distributed embeddings"]
    F --> F3["Objectives and latent features"]
    F --> F4["Similarity and geometry"]
    F --> F5["Invariance and transfer"]
    F --> F6["Evaluation"]
    T --> T1["Tokenization and subwords"]
    T --> T2["Sparse: one-hot, BoW, TF-IDF"]
    T --> T3["Dense: PMI, word2vec, contextual"]
    T --> T4["Sentence vectors and retrieval"]
```

*Figure 1. Topic hierarchy. Section 5.1 supplies the general ideas and Section 5.2 applies them to text.*

```mermaid
flowchart LR
    subgraph A["Feature engineering"]
        direction LR
        R1["Raw data"] --> H1["Hand-designed features<br/>by a domain expert"] --> M1["Model"] --> O1["Output"]
    end
    subgraph B["Representation learning"]
        direction LR
        R2["Raw data"] --> L2["Learned representation<br/>trained from data"] --> M2["Model"] --> O2["Output"]
    end
```

*Figure 2. In feature engineering a person designs the middle step; in representation learning the middle step is trained, either jointly with the task (supervised) or beforehand on unlabelled data (self-supervised pre-training).*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Feature engineering versus learned representations

**Definition.** A **representation** is a function $\phi:\mathcal{X}\to\mathbb{R}^d$ that turns an input into a vector on which a simple model can work well. **Feature engineering** designs $\phi$ by hand; **representation learning** estimates $\phi$ from data.

**Intuition.** Compare handing a student a messy photograph of a table with handing them the table typed out: the information is the same, but the second form makes the task easy.

**Purpose and significance.** Whatever the final learner is, its accuracy is bounded by how much task-relevant information $\phi$ keeps and how easily it can be read out.

**Detailed explanation.** The XOR labels on $(0,0)\to0$, $(1,1)\to0$, $(0,1)\to1$, $(1,0)\to1$ cannot be separated by any line in the raw inputs $(x_1,x_2)$. Adding the hand-designed feature $x_1x_2$ gives $\phi=(x_1,x_2,x_1x_2)$ and the **linear** rule $x_1+x_2-2x_1x_2>0.5$ is correct on all four points. A hidden layer of a neural network learns such helpful features automatically, which is the whole idea.

**Types and classifications.**

| Aspect | Feature engineering | Learned representations |
|:--|:--|:--|
| Who designs the features | A domain expert | The optimization algorithm, from data |
| Examples | TF-IDF, $n$-gram counts, HOG and SIFT image descriptors, MFCC for speech, polynomial features | Word embeddings, hidden layers of deep networks, autoencoder codes |
| Strengths | Interpretable, little data needed, cheap to compute | Adapts to the task, captures complex patterns, hierarchical, reusable across tasks |
| Weaknesses | Labour-intensive, task-specific, brittle | Needs much data and compute, less interpretable, can absorb biases from the data |
| Dimension and sparsity | Often huge and sparse | Typically smaller (tens to thousands) and dense |

**Formulation.** A model on engineered features is $\hat y=f(\phi(\mathbf{x});\mathbf{w})$ with $\phi$ fixed; with learned features both are trained, $\min_{\theta,\mathbf{w}}\sum_i\ell\big(f(\phi_\theta(\mathbf{x}_i);\mathbf{w}),y_i\big)$. *Legend:* $\theta$ parameters of the representation, $\mathbf{w}$ parameters of the predictor, $\ell$ a loss. *Meaning:* the first fixes the features, the second adapts them to the task. *Reasoning:* gradients flow through $\phi_\theta$ by the chain rule (Module 1.1.3). *Assumptions:* enough data to estimate $\theta$. *Use:* choose engineered features for small data or interpretability, learned ones when data and compute are plentiful. *Example:* the XOR feature above (Section 5.1).

**Short example.** A spam filter using the hand-made features "number of exclamation marks" and "contains the word FREE" versus a network trained on raw words.

**Visual representation.** Figure 2 and the comparison table above: the only difference between the two pipelines is who builds the middle box.

**Practical relevance.** Classical vision (SIFT, HOG) and speech (MFCC) pipelines were engineered; modern systems learn their features, but engineered baselines such as TF-IDF remain strong on small data.

### 2.2 Distributed representations and embedding spaces

**Definition.** A **local (one-hot)** representation of item $i$ among $|V|$ items is the unit vector $\mathbf{e}_i$. A **distributed** representation describes an item by a pattern across many dimensions, each dimension taking part in describing many items. An **embedding** is a learned dense vector $\mathbf{v}_i\in\mathbb{R}^d$ for a discrete item; the **embedding space** is $\mathbb{R}^d$.

**Intuition.** A one-hot code is a coat-check ticket with a different number per coat: the numbers say nothing about the coats. A distributed code describes each coat by colour, length and material, so similar coats get similar descriptions.

**Purpose and significance.** Distributed codes are compact, let similar items share statistical strength and generalize to unseen combinations.

**Detailed explanation.** With $d$ binary features up to $2^d$ items can be distinguished ($d=10$ gives $1024$) whereas a local code needs $1024$ dimensions. Features combine compositionally: colour, shape and size need a few dimensions each, so a green large square can be described without ever having been seen. The embedding matrix $E\in\mathbb{R}^{|V|\times d}$ stores one row per item. In practice the multiplication by the one-hot vector is a table lookup, $O(d)$ instead of $O(|V|d)$, and only the looked-up rows receive gradient.

**Types and classifications.** Static embeddings (one vector per item), contextual embeddings (one vector per occurrence, Section 2.11), and embeddings for non-text items such as users, products or graph nodes.

**Formulation.**

$$\mathbf{v}_i=\mathbf{e}_i^\top E=E[i,:].$$

*Legend:* $\mathbf{e}_i$ one-hot vector, $E$ the embedding matrix. *Meaning:* selecting row $i$. *Reasoning:* a product with a unit vector picks out one row. *Assumptions:* a fixed vocabulary. *Use:* the first layer of every text network. *Example:* for $|V|=50{,}000$ and $d=300$ the table has $15{,}000{,}000$ parameters (Section 5.1).

**Short example.** Item 4 of six items with $d=3$: $E[4,:]$ is a row of three numbers, identical to $\mathbf{e}_4^\top E$ (verified in Section 5.1).

**Visual representation.**

```mermaid
flowchart LR
    T["Token id i"] --> OH["One-hot e_i<br/>dimension V, sparse"]
    OH --> EM["Multiply by E (V by d)<br/>equals row lookup"]
    EM --> V["Dense vector v_i<br/>dimension d"]
    V --> NN["Downstream network"]
    NN -->|"gradient updates only row i"| EM
```

*Figure 3. An embedding layer. The matrix $E$ is trained like any other weights.*

**Practical relevance.** Embedding layers feed all neural NLP models, recommender systems (user and item vectors) and knowledge-graph methods.

### 2.3 Representation objectives and latent features

**Definition.** A **representation objective** is the training loss that shapes $\phi$. **Latent features** are the unobserved factors (topic of a document, pose of an object, tense of a word) that the representation tries to capture.

**Intuition.** The objective decides what "good" means: reconstruct the input, predict a neighbour, separate positives from negatives, or solve a labelled task.

**Purpose and significance.** A representation is only as useful as the objective that produced it; self-supervised objectives let us learn from unlabelled data.

**Detailed explanation.** The dimension $d$ is a bottleneck: too small loses information, too large invites overfitting and wastes memory. *(Supplementary)* Representations whose individual dimensions correspond to single independent factors are called **disentangled**.

**Types and classifications.**

| Objective family | Idea | Examples |
|:--|:--|:--|
| **Supervised** | The hidden layer is shaped by the loss of a labelled task | Penultimate layer of a classifier, multi-task trunk (Module 1.2) |
| **Reconstruction** | Keep the information needed to rebuild the input | PCA, autoencoder, VAE (Module 4.2) |
| **Predictive / self-supervised** | Predict one part of the data from another | Language modelling, masked-word prediction, skip-gram (Section 2.9) |
| **Contrastive** | Pull related items together and push unrelated items apart | SimCLR-type image models, sentence encoders for retrieval |
| **Generative** | Model the data distribution through latent variables | VAE, GAN (Modules 4.2, 4.3) |

**Formulation.** Two objectives are worth knowing in detail.

*PCA (reconstruction).* For centered data $\mathbf{x}_i\in\mathbb{R}^D$ with covariance $C=\frac1{n-1}\sum_i\mathbf{x}_i\mathbf{x}_i^\top$ the best linear $k$-dimensional code is $\mathbf{z}=W_k^\top\mathbf{x}$, where the columns of $W_k$ are the top $k$ eigenvectors of $C$; the error left over is $(n-1)\sum_{j>k}\lambda_j$. *Legend:* $\lambda_j$ eigenvalues of $C$ in decreasing order. *Meaning:* keep the directions of largest variance. *Reasoning:* Section 4.1. *Assumptions:* linear structure, centered data. *Use:* compression, denoising, first look at data. *Example:* Solved Question 3.

*InfoNCE (contrastive).* For an anchor $a$, one positive $p$ and $N-1$ negatives, with similarity $s$ (usually cosine) and temperature $\tau>0$:

$$\mathcal{L}=-\log\frac{\exp\big(s(a,p)/\tau\big)}{\sum_{j=1}^{N}\exp\big(s(a,x_j)/\tau\big)}.$$

*Legend:* the sum runs over the positive and the negatives. *Meaning:* a softmax classification that must pick the positive out of $N$ candidates. *Reasoning:* it is the categorical cross-entropy of Module 1 applied to similarities; a model that cannot tell them apart scores $\log N$ and a perfect one scores $0$. A small $\tau$ sharpens the softmax and concentrates the loss on hard negatives. *Assumptions:* the other items really are negatives. *Use:* dense retrieval, sentence encoders. *Example:* Solved Question 2. *(Supplementary)* $\log N-\mathcal{L}$ is a lower bound on the mutual information between anchor and positive.

**Short example.** A representation for documents trained to predict the next word (predictive) versus one trained to place a document close to its summary (contrastive).

**Visual representation.**

```mermaid
flowchart LR
    X["Input x"] --> ENC["Encoder phi"]
    ENC --> Z["Representation z"]
    Z --> OBJ{"Objective"}
    OBJ --> SUP["Supervised: predict label"]
    OBJ --> REC["Reconstruction: rebuild x"]
    OBJ --> PRE["Predictive: guess hidden part"]
    OBJ --> CON["Contrastive: pick the positive"]
```

*Figure 4. One encoder, several possible training signals. The choice of objective decides what the vector captures.*

**Practical relevance.** Self-supervised language modelling and contrastive learning produce the pretrained encoders used for almost all text and image tasks.

### 2.4 Similarity, distance and geometry in embedding spaces

**Definition.** A **similarity** or **distance** function compares two vectors $\mathbf{a},\mathbf{b}\in\mathbb{R}^d$; the **geometry** is the structure (neighbourhoods, directions, offsets) that results.

**Intuition.** If training worked, items that behave alike lie near each other, and a consistent difference between two items shows up as a consistent direction.

**Purpose and significance.** Every use of embeddings (nearest neighbour, clustering, retrieval, classification) rests on the chosen similarity.

**Detailed explanation.** Nearest neighbours of a word's vector are semantically or syntactically related words, and consistent offsets can encode relations, so that $\mathbf{v}(\text{king})-\mathbf{v}(\text{man})+\mathbf{v}(\text{woman})$ lies close to $\mathbf{v}(\text{queen})$. Caveats: the analogy is evaluated by nearest-neighbour search **excluding the three query words** (the raw result is often closest to $\mathbf{v}(\text{king})$ itself), and many relations are not linear. High cosine means *similar contexts*, which is not the same as synonymy: "hot" and "cold" appear in similar contexts and are close. In high dimensions distances concentrate (Module 1.1.5), and learned spaces can be **anisotropic** (vectors occupy a narrow cone, so all cosines are high), which is why centering or normalizing is common (Section 5.2). Two-dimensional plots from PCA or $t$-SNE are useful for exploration but distort distances and cluster sizes.

**Types and classifications.**

| Measure | Formula | Notes |
|:--|:--|:--|
| Dot product | $\mathbf{a}^\top\mathbf{b}$ | Grows with the lengths of the vectors; in some models length encodes frequency or confidence |
| Cosine similarity | $\dfrac{\mathbf{a}^\top\mathbf{b}}{\Vert \mathbf{a}\Vert \Vert \mathbf{b}\Vert }\in[-1,1]$ | Compares **direction** only; the usual choice for text |
| Euclidean distance | $\Vert \mathbf{a}-\mathbf{b}\Vert _2$ | Sensitive to length |
| Manhattan distance | $\Vert \mathbf{a}-\mathbf{b}\Vert _1$ | More robust to single large differences |

**Formulation.**

$$\|\mathbf{a}-\mathbf{b}\|^2=\|\mathbf{a}\|^2+\|\mathbf{b}\|^2-2\,\mathbf{a}^\top\mathbf{b}\ \Longrightarrow\ \|\mathbf{a}-\mathbf{b}\|^2=2-2\cos\theta\ \text{ for unit vectors.}$$

*Legend:* $\theta$ angle between the vectors. *Meaning:* once vectors are normalized, ranking neighbours by cosine and by Euclidean distance is identical. *Reasoning:* expand the square (Section 4.4). *Assumptions:* unit length. *Use:* nearest-neighbour search on normalized embeddings. *Example:* $\mathbf{a}=(3,4)$, $\mathbf{b}=(4,3)$ have squared distance $2$ and $\cos\theta=0.96$; after normalization the squared distance is $0.08=2-2(0.96)$ (Section 5.1).

**Short example.** For $\mathbf{q}=(1,1)$ the vector $(2,2)$ has cosine $1$ but is farther in Euclidean distance than $(0.9,1.1)$; normalizing removes the disagreement (Solved Question 6).

**Visual representation.**

```mermaid
flowchart TD
    Q["Query vector"] --> N{"Normalized to unit length?"}
    N -->|"yes"| E1["Cosine ranking equals Euclidean ranking"]
    N -->|"no"| E2["Rankings can differ"]
    E2 --> C["Use cosine to compare direction only"]
    E2 --> D["Use dot product if length carries meaning"]
```

*Figure 5. Choosing a similarity. Normalization makes the choice immaterial for ranking.*

**Practical relevance.** Vector databases normalize embeddings and use inner product or cosine; analogy and neighbour tests are standard diagnostics.

### 2.5 Generalization, invariance and transferability

**Definition.** **Invariance:** $\phi(T\mathbf{x})=\phi(\mathbf{x})$ for a transformation $T$. **Equivariance:** $\phi(T\mathbf{x})=T'\phi(\mathbf{x})$. **Transfer:** reusing a representation learned on one task or data set on another.

**Intuition.** A good representation keeps what the task needs and discards nuisance variation: the class of an object does not change if the image shifts, and the sentiment of a review does not depend on capitalization.

**Purpose and significance.** A compact, invariant representation reduces the effective complexity of the downstream model, so it needs less labelled data and overfits less (Module 1.1.4).

**Detailed explanation.** Pooling layers and data augmentation encourage invariance; convolutional feature maps are equivariant (they shift when the image shifts). *(Supplementary)* The information bottleneck formalizes generalization: keep $Z$ informative about the label $Y$ while compressing $X$, $\min\ I(X;Z)-\beta\,I(Z;Y)$. Transfer works as in multi-task learning (Module 1.2.3) but sequentially. Risks: **domain shift** (the target distribution differs from the pretraining data), **catastrophic forgetting** when fine-tuning, **negative transfer**, and **propagation of bias**: associations in the pretraining data, such as stereotyped occupation and gender associations, are copied into the vectors and from there into every downstream use.

**Types and classifications.**

| Strategy | What happens | When to use |
|:--|:--|:--|
| **Feature extraction / linear probe** | Freeze the pretrained encoder, train only a simple classifier on its outputs | Little labelled data; to measure representation quality |
| **Fine-tuning** | Continue training the encoder (usually with a small learning rate) on the target task | Enough target data; domain differs somewhat |
| **From scratch** | Random initialization | Very large target data set, very different domain |

**Formulation.** Invariance and equivariance are stated above; transfer by fine-tuning minimizes the target loss starting from the pretrained parameters, $\theta\leftarrow\theta_{\text{pre}}-\eta\nabla_\theta\mathcal{L}_{\text{target}}$. *Legend:* $\theta_{\text{pre}}$ pretrained weights, $\eta$ a small learning rate. *Meaning:* start where pretraining ended. *Reasoning:* useful features are already close to a good solution. *Assumptions:* source and target share low-level structure. *Use:* any task with limited labels. *Example:* a language model pretrained on web text and fine-tuned for sentiment.

**Short example.** An image network trained to recognize cats is shifted by a few pixels; invariance says the class score stays the same, equivariance says the feature map moves by the same few pixels.

**Visual representation.**

```mermaid
flowchart LR
    P["Large unlabelled corpus"] --> PRE["Pretrain encoder"]
    PRE --> ENC["Pretrained representation"]
    ENC --> FE["Freeze: linear probe"]
    ENC --> FT["Unfreeze: fine-tune"]
    FE --> TASK["Target task"]
    FT --> TASK
```

*Figure 6. Transfer learning. The encoder is trained once and reused in two ways.*

**Practical relevance.** Pretraining followed by a probe or fine-tuning is the standard recipe for text, speech and vision.

### 2.6 Evaluating representations

**Definition.** **Intrinsic** evaluation measures properties of the space itself; **extrinsic** evaluation measures usefulness on a downstream task; **probing** tests whether a property can be read out of frozen vectors.

**Intuition.** One tests a map either by checking it against known distances (intrinsic) or by actually finding a destination with it (extrinsic).

**Purpose and significance.** Without evaluation one cannot choose between embeddings, dimensions or training settings.

**Detailed explanation.** Pitfalls: good intrinsic scores do not guarantee good downstream results and the reverse; results depend as much on hyperparameters (window size, dimension, training data) as on the algorithm; the evaluation data must not overlap with the pretraining data (leakage); results vary across random seeds, so report averages; a single benchmark can hide bias and failure cases. The standard check is a **linear probe** on several tasks.

**Types and classifications.**

| Type | What is measured | Typical methods |
|:--|:--|:--|
| **Intrinsic** | Properties of the space itself | Correlation with human similarity judgements, analogy accuracy, clustering quality (purity, normalized mutual information), neighbour inspection |
| **Extrinsic (downstream)** | Usefulness for a real task | Accuracy or F1 of a classifier on the representation, retrieval recall@$k$, BLEU after plugging in the embeddings |
| **Probing** | Whether a property (part of speech, tense) can be read out | Train a simple classifier on frozen vectors |

**Formulation.** Human similarity ratings and model cosines are compared with **Spearman's** rank correlation

$$\rho=1-\frac{6\sum_id_i^2}{n(n^2-1)}.$$

*Legend:* $n$ number of pairs, $d_i$ difference between the two rank positions of pair $i$. *Meaning:* $+1$ for identical rankings, $-1$ for reversed. *Reasoning:* ranks make the comparison independent of the scale of the scores. *Assumptions:* no ties. *Use:* word-similarity benchmarks. *Example:* ratings $(9,7,5,3,1)$ and cosines $(0.8,0.5,0.6,0.2,0.1)$ have rank differences $(0,-1,1,0,0)$ and $\rho=1-\frac{6\cdot2}{5\cdot24}=0.9$ (Section 5.1).

**Short example.** An embedding scores $\rho=0.9$ on a word-similarity list but loses accuracy as features of a sentiment classifier: the intrinsic score did not predict the extrinsic one.

**Visual representation.**

```mermaid
flowchart LR
    EMB["Embeddings"] --> I["Intrinsic<br/>similarity, analogies, clustering"]
    EMB --> X["Extrinsic<br/>classifier, retrieval, translation"]
    EMB --> PR["Probing<br/>frozen vectors, simple classifier"]
    I --> D["Decision<br/>pick the representation"]
    X --> D
    PR --> D
```

*Figure 7. Three complementary ways to judge a representation. No single one is enough.*

**Practical relevance.** Benchmark suites combine many extrinsic tasks; practitioners always confirm on their own task.

### 2.7 Tokenization and vocabulary

**Definition.** **Tokenization** splits a string into **tokens** (the units that will be embedded) and maps them to integer ids. The **vocabulary** is the fixed list of $|V|$ tokens plus special tokens. A **type** is a distinct vocabulary entry and a token is one occurrence.

**Intuition.** Before a model can read text it needs a dictionary of building blocks. Words are natural blocks but a dictionary cannot hold every word; characters are always enough but make long sentences.

**Purpose and significance.** The tokenizer fixes what the model can represent and how long its sequences are, so it affects cost and quality for every later step.

**Detailed explanation.**

```text
"Don't panic!"  --normalize-->  "don't panic!"
                --split------>  ["don", "'", "t", "panic", "!"]
                --map ids---->  [4172, 9, 17, 3856, 28]
```

Special tokens: $\langle\text{PAD}\rangle$ (batching), $\langle\text{UNK}\rangle$ (unknown), $\langle\text{BOS}\rangle,\langle\text{EOS}\rangle$ (sequence boundaries) and in encoder models $\langle\text{CLS}\rangle,\langle\text{SEP}\rangle,\langle\text{MASK}\rangle$. Word frequencies are heavy-tailed (**Zipf's law**): the $r$-th most frequent word has frequency roughly proportional to $1/r$, so the tenth word is about ten times rarer than the first. A few words cover most of the text and a long tail is seen only a few times, so any fixed word vocabulary meets words it has never seen (the OOV problem).

**Types and classifications.**

| Granularity | Vocabulary size | Sequence length | OOV words | Remarks |
|:--|:--|:--|:--|:--|
| **Word** | Large (50,000+) | Short | Common | Meaning is clear but rare and inflected forms ("run, runs, running") are unrelated |
| **Character** | Tiny (100s) | Very long | None | Never OOV, but long sequences and little meaning per token |
| **Subword** (BPE, WordPiece, unigram LM) | Moderate (8,000 to 50,000) | Medium | Essentially none | Frequent words stay whole, rare words split into reusable pieces (Section 2.13) |

**Formulation.** The trade-off is quantitative: the embedding table has $|V|\,d$ parameters and the output softmax costs $O(|V|d)$ per token (Module 4.1). *Legend:* $|V|$ vocabulary size, $d$ model dimension. *Meaning:* a larger vocabulary shortens sequences but enlarges both the table and the softmax, and its rare entries receive few training examples. *Reasoning:* each type owns one row of $E$. *Assumptions:* one embedding row per type. *Use:* choosing the vocabulary size. *Example:* $32{,}000\times512=16{,}384{,}000$ parameters (Solved Question 4).

**Short example.** "unfriendliest" is one OOV word for a word model, 13 characters for a character model and perhaps ["un", "friend", "li", "est"] for a subword model.

**Visual representation.**

```mermaid
flowchart LR
    S["Raw string"] --> NM["Normalize"]
    NM --> SP["Split into tokens"]
    SP --> ID["Map to ids"]
    ID --> EM["Embedding lookup"]
    SP -.->|"unknown piece"| UNK["UNK or byte fallback"]
```

*Figure 8. The tokenization pipeline. Subword tokenizers rarely reach the UNK branch.*

**Practical relevance.** Production language models use byte-level or subword vocabularies; tokenizer choice changes cost per request and quality for rare languages.

### 2.8 Sparse representations: one-hot, bag-of-words and TF-IDF

**Definition.** **One-hot:** a word is a vector of length $|V|$ with a single 1. **Bag of words (BoW):** a document is the vector of word counts $\mathbf{x}\in\mathbb{N}^{|V|}$, the sum of its one-hot vectors. **TF-IDF** reweights counts by how distinctive each term is.

**Intuition.** Two different words always have dot product $0$, so "cat" is exactly as far from "dog" as from "tax": a sparse code contains **no notion of similarity**. BoW is a word-count histogram; TF-IDF turns the volume down on words that appear everywhere.

**Purpose and significance.** These are the baselines that learned representations must beat, and they remain strong for search and topic classification.

**Detailed explanation.** BoW discards **word order**, so "dog bites man" and "man bites dog" get identical vectors. **$n$-grams** (counts of consecutive word pairs, triples) recover local order, but the dimension grows roughly like $|V|^n$. Raw counts over-weight words that are frequent everywhere ("the"); TF-IDF fixes this.

**Types and classifications.** One-hot, BoW, $n$-gram counts, TF-IDF (with variants: smoothed idf $\ln\frac{1+N}{1+\text{df}}+1$ and sublinear tf $1+\ln\text{tf}$), BM25 (a refined retrieval score).

**Formulation.**

$$\text{tfidf}(t,d)=\text{tf}(t,d)\cdot\text{idf}(t),\qquad\text{idf}(t)=\ln\frac{N}{\text{df}(t)}.$$

*Legend:* $\text{tf}(t,d)$ count of term $t$ in document $d$, $N$ number of documents, $\text{df}(t)$ number of documents containing $t$. *Meaning:* frequent in this document but rare overall means informative. *Reasoning:* a word in every document has $\text{idf}=\ln1=0$ and is ignored; a word in one document out of $N$ gets the highest weight $\ln N$. *Assumptions:* words are independent coordinates. *Use:* weighting before cosine-similarity retrieval. *Example:* Solved Question 1.

**Short example.** Documents $D_1$="cat sat", $D_2$="dog sat": "sat" appears in both, so its idf is $0$ and only "cat" and "dog" distinguish the documents.

**Visual representation.**

| Property | Consequence |
|:--|:--|
| Very high-dimensional and sparse | Fast with an inverted index (only documents sharing a term are touched) |
| Words are independent coordinates | **Vocabulary mismatch:** "car" and "automobile" never match; polysemy is not resolved |
| No learning required | Strong baseline for topic classification and search |
| Interpretable | Each dimension is a word |

*Table 1. What a sparse representation gives and costs; the mismatch row motivates dense embeddings.*

**Practical relevance.** Inverted indexes with BM25 still power much of web and enterprise search and serve as the first stage in hybrid systems.

### 2.9 Dense word embeddings and contextual representations

**Definition.** A **dense word embedding** is a low-dimensional learned vector per word type built from co-occurrence statistics. The **distributional hypothesis** states that words occurring in similar contexts have similar meanings ("you shall know a word by the company it keeps"). A **contextual representation** gives a token a vector that depends on the whole sentence.

**Intuition.** Count which words appear near which, then compress the counts so that words with similar neighbours end up with similar vectors. Contextual models go further and let the sentence modify the vector.

**Purpose and significance.** Dense vectors place "cat" near "dog", feed neural models cheaply and transfer across tasks.

**Detailed explanation.** Two routes exist: *counting and factorizing* (PMI and SVD, GloVe) or *predicting* (word2vec). **(a) Count-based.** Count how often each word $w$ occurs with each context word $c$ within a window. Raw counts are dominated by frequent contexts, so use the **pointwise mutual information**, which compares the observed co-occurrence with what independence would predict. A truncated SVD $M\approx U_k\Sigma_kV_k^\top$ of the PPMI matrix gives dense vectors $U_k\Sigma_k^{1/2}$; by the Eckart-Young theorem this is the best rank-$k$ approximation in the least-squares sense. **(b) Predictive: skip-gram.** Slide a window over the corpus. For a **center word** $c$ and a **context word** $o$ in its window train the model to predict $o$ from $c$. Each word has two vectors: $\mathbf{v}_w$ (used when it is the center) and $\mathbf{u}_w$ (used when it is a context). After training, $\mathbf{v}_w$ (or the average of $\mathbf{v}_w$ and $\mathbf{u}_w$) is the embedding. The **CBOW** variant predicts the center word from the average of its context vectors. **(c) Contextual.** ELMo runs a bidirectional LSTM language model and combines its layers; BERT-style Transformers (Module 4.5) train with **masked language modelling**, hiding about 15% of tokens and predicting them from the rest; GPT-style decoders train with next-token prediction. The pretrained network is then used as a feature extractor or fine-tuned (Section 2.5).

**Types and classifications.**

| Aspect | Count-based (PPMI + SVD, GloVe) | Predictive (word2vec) |
|:--|:--|:--|
| Statistic | Global co-occurrence matrix | Local windows, streamed |
| Training | Matrix factorization or weighted regression | SGD over word pairs |
| Memory | Stores the matrix | Only the embedding tables |
| Result | Similar quality when tuned (the PMI link of Section 4.3 shows why) | Similar |

| Aspect | Static (word2vec, GloVe) | Contextual (ELMo, BERT, GPT) |
|:--|:--|:--|
| Vector per word | One, fixed | One per occurrence, depends on the sentence |
| Polysemy | Mixed into one vector | Resolved by context |
| Cost at use time | Table lookup | Run a deep network over the sentence |
| Pretraining objective | Predict context words | Language modelling or masked prediction |
| Typical use | Light-weight features, initialization | State of the art for most NLP tasks |

**Formulation.** PMI and PPMI:

$$\text{PMI}(w,c)=\log\frac{p(w,c)}{p(w)\,p(c)},\qquad\text{PPMI}(w,c)=\max\big(0,\text{PMI}(w,c)\big).$$

*Legend:* $p(w,c)$ joint frequency of the pair, $p(w),p(c)$ marginals. *Meaning:* how much more often the pair occurs than chance; PPMI also replaces $-\infty$ for unseen pairs by $0$. *Reasoning:* subtracting what independence predicts removes the dominance of frequent words. *Assumptions:* a fixed window and enough counts. *Use:* count-based embeddings. *Example:* Worked Example 3.

Skip-gram with the full softmax:

$$p(o\mid c)=\frac{\exp(\mathbf{u}_o^\top\mathbf{v}_c)}{\sum_{w\in V}\exp(\mathbf{u}_w^\top\mathbf{v}_c)},\qquad L=-\log p(o\mid c).$$

*Legend:* $\mathbf{v}_c$ center vector, $\mathbf{u}_o$ context vector, $V$ vocabulary. *Meaning:* probability that $o$ appears near $c$. *Reasoning:* a softmax over dot products, exactly the classification form of Module 1. *Assumptions:* context words are conditionally independent given the center word. *Use:* training word2vec. *Cost:* the normalizer costs $O(|V|d)$ per pair; for $|V|=100{,}000$ and $d=300$ that is $3\times10^7$ multiply-adds.

**Negative sampling (SGNS)** replaces the softmax by a binary task: the true pair should score high and $k$ random noise words $n_1..n_k$ should score low:

$$L=-\log\sigma\big(\mathbf{u}_o^\top\mathbf{v}_c\big)-\sum_{i=1}^{k}\log\sigma\big(-\mathbf{u}_{n_i}^\top\mathbf{v}_c\big).$$

*Legend:* $k$ number of noise words. *Meaning:* separate the real context from noise. *Reasoning:* turns an $|V|$-way problem into $k+1$ binary ones, cost $O((k+1)d)$: for $k=5$ it is $6\cdot300=1800$ operations instead of $3\times10^7$. Noise words are drawn from $P_n(w)\propto f(w)^{3/4}$, which samples rare words more often than their frequency (Solved Question 5). *Assumptions:* noise words are unlikely to be true contexts. *Use:* word2vec training. *Example:* Worked Example 1. Gradients and the link to PMI are derived in Sections 4.2 and 4.3.

**Short example.** Counts of four words with four context words (total $93$): "the" occurs with every word, so on raw counts the unrelated words cat and car look similar (cosine $0.648$) purely because of "the"; PPMI removes that effect (Section 5.2).

| | pet | drive | road | the |
|:--|:--|:--|:--|:--|
| cat | 8 | 0 | 1 | 10 |
| dog | 9 | 1 | 1 | 12 |
| car | 1 | 8 | 6 | 11 |
| truck | 0 | 9 | 7 | 9 |

**Visual representation.**

```mermaid
flowchart LR
    C["Center word c"] --> V["Embedding v_c<br/>from matrix V"]
    O["True context word o"] --> UO["Output vector u_o<br/>from matrix U"]
    N["k noise words"] --> UN["Output vectors u_n"]
    V --> S1["score u_o dot v_c"]
    UO --> S1
    V --> S2["scores u_n dot v_c"]
    UN --> S2
    S1 -->|"sigmoid, push up"| LOSS["Loss"]
    S2 -->|"sigmoid, push down"| LOSS
```

*Figure 9. Skip-gram with negative sampling. Only $k+2$ vectors are touched per training pair.*

**Limits and practical relevance.** A static embedding gives "bank" (river) and "bank" (money) one averaged vector, and bias in the corpus is encoded in the geometry. Static vectors remain useful as light features and initializations; contextual models dominate state-of-the-art NLP.

### 2.10 Sentence and document representations

**Definition.** A sentence or document representation is **one** vector summarizing a variable-length text.

**Intuition.** Squeeze the whole passage into a single point so that passages with similar meaning land near each other.

**Purpose and significance.** Classification, clustering and retrieval need fixed-size inputs.

**Detailed explanation.** Pooling word vectors is simple but loses order: with $\mathbf{v}(\text{dog})=(1,0)$, $\mathbf{v}(\text{bites})=(0,1)$, $\mathbf{v}(\text{man})=(1,1)$, both "dog bites man" and "man bites dog" average to $(0.667,0.667)$ although they mean opposite things. Sequence encoders use order and context but untuned vectors are poor for similarity; contrastive training fixes this. For long documents the text is split into chunks, each encoded separately and then combined, because Transformer cost grows quadratically with length (Module 4.5).

**Types and classifications.**

| Method | Vector | Strength | Weakness |
|:--|:--|:--|:--|
| **Mean pooling** of word vectors | $\frac1T\sum_t\mathbf{v}_{w_t}$ | Simple, fast, good baseline | **Ignores order and structure** |
| TF-IDF weighted mean | $\sum_t\text{idf}(w_t)\mathbf{v}_{w_t}$ normalized | Downweights uninformative words | Still order-free |
| Max pooling | Element-wise maximum | Keeps strongest features | Loses counts |
| Sequence encoder state | Last or concatenated states of a (Bi)LSTM, or a Transformer's $\langle\text{CLS}\rangle$ vector | Uses order and context | Needs training |
| Contrastively trained sentence encoder *(supplementary)* | e.g. a Siamese Transformer trained so that cosine similarity of paraphrases is high | Best for similarity and retrieval | Needs paired training data |

**Formulation.** Mean pooling is $\bar{\mathbf{v}}=\frac1T\sum_{t=1}^T\mathbf{v}_{w_t}$. *Legend:* $T$ number of tokens. *Meaning:* the centroid of the word vectors. *Reasoning:* addition is commutative, which is exactly why order is lost. *Assumptions:* meaning is roughly additive. *Use:* fast baseline. *Example:* the dog/man example above (Section 5.3).

**Short example.** Averaging three 2-dimensional word vectors gives the same point for every permutation of the words.

**Visual representation.**

```mermaid
flowchart LR
    W["Word or token vectors"] --> P1["Mean or max pooling"]
    W --> P2["Sequence encoder"]
    P1 --> S["One sentence vector"]
    P2 --> S
    S --> U["Classify, cluster or retrieve"]
```

*Figure 10. Two routes from token vectors to a sentence vector.*

**Practical relevance.** Sentence vectors drive semantic search, duplicate detection, clustering of support tickets and the retrieval step of question answering.

### 2.11 Contextualization with sequence models and Transformers

**Definition.** **Contextualization** computes each token's vector from the whole sentence, using a bidirectional recurrent model or Transformer self-attention.

**Intuition.** Reading "river bank" and "money bank", the word "bank" should not look the same: its neighbours tell us which meaning is intended.

**Purpose and significance.** It resolves polysemy and lets the representation carry syntax and sentence-level meaning.

**Detailed explanation.** A bidirectional recurrent model has state $[\overrightarrow{h}_t;\overleftarrow{h}_t]$ at position $t$, a summary of everything to the left and to the right (Module 3.4). In Transformer self-attention (Module 4.5) the new vector of token $i$ is a weighted average of the (projected) vectors of all tokens, $\mathbf{h}_i=\sum_j\alpha_{ij}\mathbf{v}_j$. Stacking layers lets the representation mix more and more context; lower layers tend to capture local and syntactic information and higher layers more semantic information *(supplementary)*.

**Types and classifications.** BiLSTM encoders (ELMo), encoder-only Transformers (BERT, masked language modelling), decoder-only Transformers (GPT, next-token prediction).

**Formulation.** One scaled dot-product attention step, $A=\operatorname{softmax}(XX^\top/\sqrt{d})$ and output $AX$. *Legend:* $X$ the matrix of token vectors, $d$ their dimension. *Meaning:* each row of $AX$ is a context-weighted mix. *Reasoning:* similar tokens attend to each other. *Assumptions:* a single head, no learned projections (a simplification). *Use:* contextual encoders. *Example:* give "bank" the static vector $(1,1)$, "river" $(0,2)$ and "money" $(2,0)$. In "river bank" the scores of "bank" with (river, bank) are $(2,2)/\sqrt2$, so its weights are $(0.5,0.5)$ and its new vector is $(0.5,1.5)$; in "money bank" it is $(1.5,0.5)$.

**Short example.** The static vector $(1,1)$ has cosine $0.707$ to both "river" and "money"; the contextual vector in "river bank" has cosine $0.949$ to "river" and $0.316$ to "money": the same word receives different vectors in different sentences (Section 5.3).

**Visual representation.**

```mermaid
flowchart LR
    T["Raw text"] --> TK["Tokenizer<br/>subword ids"]
    TK --> EM["Embedding table<br/>static vectors + positions"]
    EM --> EN["Contextual encoder<br/>BiLSTM or Transformer"]
    EN --> TV["Token vectors<br/>depend on the sentence"]
    TV --> PL["Pooling<br/>sentence vector"]
    TV --> HD1["Token tasks<br/>tagging, QA"]
    PL --> HD2["Sentence tasks<br/>classification, retrieval"]
```

*Figure 11. From text to representations. The encoder is pretrained once on a large corpus and reused.*

**Practical relevance.** Contextual encoders are the backbone of modern tagging, question answering, classification and retrieval systems.

### 2.12 Semantic similarity and retrieval

**Definition.** **Semantic similarity** of two texts is scored by the cosine between their vectors. **Retrieval** returns the documents most similar to a query.

**Intuition.** Put the query and every document on the same map and return the documents closest to the query's point.

**Purpose and significance.** Matching meaning rather than exact words removes the vocabulary-mismatch problem of sparse search.

**Detailed explanation.** (1) **Index** offline: encode every document into a vector. (2) **Query:** encode the query with the same encoder. (3) **Search:** rank documents by cosine similarity. Exact search costs $O(Nd)$ per query for $N$ documents; *(supplementary)* approximate nearest-neighbour indexes (graph-based or clustering-based) make this sublinear. (4) *(Supplementary)* **Rerank** the top candidates with a more expensive model (Module 8.3). A dense retriever is typically trained with the contrastive loss of Section 2.3, using the relevant document as the positive and other documents in the batch as negatives.

**Types and classifications.**

| Aspect | Sparse (BoW, TF-IDF, BM25) | Dense (learned embeddings) |
|:--|:--|:--|
| Dimension | $\vert V\vert $, tens of thousands, mostly zeros | $d$ = 100 to 1024, all non-zero |
| Similarity | Exact word overlap | Learned semantic closeness |
| Synonyms and paraphrases | Not matched ("car" vs "automobile") | Matched |
| Rare terms, names, exact phrases | Matched very well | May be blurred |
| Training | None | Needs data and compute |
| Index and speed | Inverted index, fast | Vector index, approximate search |
| Interpretability | High (the matched words) | Low |
| Typical practice | Strong baseline | Often combined with sparse in a **hybrid** system |

**Formulation.** $\text{score}(q,d)=\cos(\mathbf{q},\mathbf{d})=\dfrac{\mathbf{q}^\top\mathbf{d}}{\Vert \mathbf{q}\Vert \Vert \mathbf{d}\Vert }$ and the answer is the top-$k$ documents by score. *Legend:* $\mathbf{q},\mathbf{d}$ query and document vectors. *Meaning:* direction agreement. *Reasoning:* Section 2.4. *Assumptions:* the same encoder and space for both. *Use:* search. *Example:* the toy corpus in Section 5.3, where the query "car" reaches documents that only say "automobile".

**Short example.** A sparse system scores a page that says "automobile" exactly $0$ for the query "car"; a dense system scores it high because the two words occur in similar contexts.

**Visual representation.**

```mermaid
flowchart LR
    D["Documents"] --> ED["Encoder"]
    ED --> IDX[("Vector index")]
    Q["Query"] --> EQ["Same encoder"]
    EQ --> S["Nearest neighbours by cosine"]
    IDX --> S
    S --> RR["Optional reranker"]
    RR --> OUT["Ranked results"]
```

*Figure 12. Dense retrieval. Documents are encoded once offline and each query needs a single encoder pass plus an index lookup.*

**Practical relevance.** Semantic search, question answering, retrieval-augmented generation and recommendation.

### 2.13 OOV words, rare tokens and subword representations

**Definition.** The **OOV problem** is that a word model replaces unseen words by $\langle\text{UNK}\rangle$, losing information (names, new terms, typos, inflected forms such as "unfriendliest"). **Subword** methods split words into frequent pieces; **byte-pair encoding (BPE)** builds the pieces by repeated merging; **fastText** represents a word by character $n$-grams.

**Intuition.** Even an unknown word is made of known parts: "lowest" is "low" plus "est".

**Purpose and significance.** Subwords keep sequences short (unlike characters) and never meet an unknown word (unlike whole words).

**Detailed explanation.** BPE starts with each word as a sequence of characters plus an end-of-word marker $\langle/w\rangle$ and repeatedly **merges the most frequent adjacent pair** into a new symbol. The list of merges is the tokenizer; to tokenize a new word, apply the merges **in the order learned**. The number of merges sets the vocabulary size. **fastText** represents a word as the **sum of the vectors of its character $n$-grams** plus the whole word, with boundary markers. For "where" with $n=3$: $\langle$wh, whe, her, ere, re$\rangle$ (5 trigrams) and the word $\langle$where$\rangle$. Words that share morphology ("walk", "walking", "walked") share $n$-grams, and an **unseen word still gets a vector** from its $n$-grams, which helps rare and morphologically rich languages. *(Supplementary)* **WordPiece** chooses merges by likelihood gain and marks continuation pieces ("##est"); the **unigram language model** tokenizer starts from a large candidate set and prunes it.

**Types and classifications.** BPE, WordPiece, unigram LM, byte-level BPE, and character $n$-gram embeddings (fastText).

**Formulation.** BPE merge rule: $(a,b)^\ast=\arg\max_{(a,b)}\text{count}(a,b)$ over adjacent pairs, weighted by word frequency. *Legend:* $\text{count}(a,b)$ total occurrences of adjacent symbols $a,b$. *Meaning:* fuse the most common neighbours into one symbol. *Reasoning:* frequent strings deserve a single token. *Assumptions:* training text resembles the text to be tokenized. *Use:* tokenizer training. *Cost:* $O(\text{merges}\times\text{unique words})$ in the simple form. *Example:* Worked Example 2.

**Short example.** The 3-grams of "where" listed above; two words with the same stem share most of their $n$-grams.

**Visual representation.**

```mermaid
flowchart LR
    W["l o w e s t"] --> M1["merge e s -> es"]
    M1 --> M2["merge es t -> est"]
    M2 --> M3["merge est and end marker"]
    M3 --> M4["merge l o -> lo"]
    M4 --> M5["merge lo w -> low"]
    M5 --> R["low | est"]
```

*Figure 13. Tokenizing an unseen word by applying learned BPE merges in order.*

**Practical relevance.** Almost every modern language model uses a BPE-family tokenizer; fastText vectors are used for rare and morphologically rich languages.

### 2.14 How text representations support translation, conversation and retrieval

**Definition.** One shared pipeline of tokenization, embeddings and a contextual encoder serves different task heads.

**Intuition.** The same reading skill is reused for different jobs: translate, answer, search.

**Purpose and significance.** Pretraining once and attaching small heads is far cheaper than training each system from scratch.

**Detailed explanation.** For **machine translation** subword embeddings let rare names and inflected words be handled, the encoder's contextual vectors are what attention looks at, and a shared or aligned vocabulary helps related languages (Modules 3.2, 3.3, 4.5). For **conversation modelling** the dialogue history is encoded into contextual vectors that condition the response, pretrained embeddings supply world knowledge, copying handles names and sentence vectors can also *retrieve* a stored reply (Modules 4.1, 4.4). For **information retrieval** query and documents are embedded in one space and ranked by similarity, combined with sparse methods for exact terms (Section 2.12, Module 8.3).

**Types and classifications.** Encoder-decoder (translation), decoder or encoder-decoder with history (conversation), bi-encoder and cross-encoder (retrieval).

**Formulation.** Typical heads: translation $p(\mathbf{y}\mid\mathbf{x})=\prod_tp(y_t\mid y_{<t},\mathbf{x})$; retrieval $\text{score}=\cos(\mathbf{q},\mathbf{d})$. *Legend:* as in earlier sections. *Meaning:* different outputs on the same representation. *Reasoning:* the representation is task-independent. *Assumptions:* the pretraining language matches the target. *Use:* system design. *Example:* one multilingual encoder feeding all three tasks.

**Short example.** A chatbot that encodes the last turns, retrieves three relevant help articles with dense search and generates a reply conditioned on them.

**Visual representation.**

```mermaid
flowchart LR
    T["Text"] --> TK["Subword tokenizer"]
    TK --> EM["Embeddings"]
    EM --> EN["Contextual encoder"]
    EN --> TR["Translation<br/>encoder-decoder with attention"]
    EN --> CV["Conversation<br/>encode history, generate reply"]
    EN --> IR["Retrieval<br/>query and document vectors"]
```

*Figure 14. One shared representation pipeline serves different task heads.*

**Practical relevance.** Translation services, assistants and enterprise search are built this way.

---

## 3. Detailed Theory and Working Mechanisms

**The learning loop for an embedding table.** Initialize $E$ randomly. For each training example look up rows, compute the objective, backpropagate: only the rows that were used receive a non-zero gradient, which makes training cheap even for huge vocabularies. Words that never appear keep their random vectors, which is why very rare words have poor embeddings and why subword units help.

**What skip-gram learns, step by step.** (1) The objective rewards a high dot product $\mathbf{u}_o^\top\mathbf{v}_c$ for words that co-occur and a low one for random words. (2) Two words with similar context distributions receive similar gradient updates to their $\mathbf{v}$ vectors, because the same context vectors pull them. (3) Hence similar words drift together. Section 4.3 shows exactly what is being fitted: the shifted PMI matrix.

**Counting versus predicting.** Both capture the distributional hypothesis. Counting uses global statistics and one matrix factorization; predicting uses streamed windows and SGD. Their near equivalence is a theorem (Section 4.3), not a coincidence.

**From static to contextual.** A static table cannot depend on the sentence. A contextual encoder runs a network over the tokens, so the vector of each token is a function of all of them. The cost of this flexibility is compute at use time: a table lookup becomes a forward pass.

**Boundary conditions and special cases.** (a) Window size: small windows capture syntax (what kind of word), large windows capture topic (what it is about). (b) Dimension $d$: too small blurs distinctions, too large needs more data. (c) Sparse retrieval is exact on rare terms; dense retrieval can blur them. (d) Cosine on anisotropic spaces: all similarities are high, so subtract the mean vector first (Section 5.2). (e) Mean pooling of very different words tends toward the centroid of the space.

**Assumptions and when they fail.** The distributional hypothesis fails for antonyms (similar contexts, opposite meanings) and for rare words with little evidence. Static embeddings assume one meaning per word. SGNS assumes noise words are rarely true contexts. Contrastive training assumes the sampled negatives really are negatives (false negatives hurt).

**Advantages and limitations.**

| Aspect | Advantages | Limitations |
|:--|:--|:--|
| Learned representations | Adapt to the task, reusable, handle similarity | Data hungry, biased by data, opaque |
| Static embeddings | Cheap, transferable | One vector per word, no context |
| Contextual encoders | Resolve polysemy, state of the art | Expensive at use time |
| Subword tokenization | No OOV, moderate length | Splits can be unintuitive, languages differ in token cost |

---

## 4. Mathematical Foundations and Derivations

### 4.1 PCA: maximum variance equals minimum reconstruction error (theorem)

**Statement.** For centered data, the unit vector $\mathbf{w}$ maximizing the retained variance also minimizes the squared reconstruction error, and it is the eigenvector of the covariance $C$ with the largest eigenvalue.

**Origin and intuition.** Projecting onto a line keeps some of each point and discards the rest; what is kept and what is lost always add up to the original length.

**Symbols.** $\mathbf{x}_i\in\mathbb{R}^D$ centered data points ($i=1..n$), $C=\frac1{n-1}\sum_i\mathbf{x}_i\mathbf{x}_i^\top$, $\mathbf{w}$ a unit direction ($\|\mathbf{w}\|=1$), $\lambda$ a Lagrange multiplier.

**Assumptions.** Data centered; linear projection.

**Derivation.** (1) The code of $\mathbf{x}$ is the scalar $\mathbf{w}^\top\mathbf{x}$ and the reconstruction is $\mathbf{w}(\mathbf{w}^\top\mathbf{x})$. (2) By Pythagoras the point splits into two orthogonal parts, $\|\mathbf{x}\|^2=(\mathbf{w}^\top\mathbf{x})^2+\|\mathbf{x}-\mathbf{w}\mathbf{w}^\top\mathbf{x}\|^2$. (3) Sum over all points; since $\sum_i(\mathbf{w}^\top\mathbf{x}_i)^2=(n-1)\mathbf{w}^\top C\mathbf{w}$,

$$\underbrace{\sum_i\|\mathbf{x}_i\|^2}_{\text{constant}}=\underbrace{(n-1)\,\mathbf{w}^\top C\mathbf{w}}_{\text{variance kept}}+\underbrace{\sum_i\|\mathbf{x}_i-\mathbf{w}\mathbf{w}^\top\mathbf{x}_i\|^2}_{\text{reconstruction error}}.$$

(4) The left side is fixed, so **maximizing the retained variance and minimizing the reconstruction error are the same problem.** (5) To maximize $\mathbf{w}^\top C\mathbf{w}$ subject to $\mathbf{w}^\top\mathbf{w}=1$ use the Lagrangian $\mathcal{L}=\mathbf{w}^\top C\mathbf{w}-\lambda(\mathbf{w}^\top\mathbf{w}-1)$. (6) Setting $\nabla_{\mathbf{w}}\mathcal{L}=2C\mathbf{w}-2\lambda\mathbf{w}=0$ gives $C\mathbf{w}=\lambda\mathbf{w}$. (7) The stationary points are eigenvectors with value $\mathbf{w}^\top C\mathbf{w}=\lambda$, so the first principal component is the eigenvector with the **largest eigenvalue**. The top $k$ eigenvectors give $\mathbf{z}=W_k^\top\mathbf{x}$ and the error left over equals $(n-1)$ times the sum of the discarded eigenvalues. *(Supplementary)* A linear autoencoder trained with squared error learns the same subspace.

**Interpretation.** Directions of large variance carry the information; small-variance directions are the cheapest to throw away.

**Worked application.** Solved Question 3: eigenvalues $6$ and $0.667$, variance kept $0.90$, reconstruction error $2.0=3(0.667)$.

### 4.2 Skip-gram gradients (derived result)

**Full softmax.** $L=-\log p(o\mid c)=-\mathbf{u}_o^\top\mathbf{v}_c+\log\sum_w\exp(\mathbf{u}_w^\top\mathbf{v}_c)$. Differentiate with respect to $\mathbf{v}_c$: the first term gives $-\mathbf{u}_o$; the derivative of the log-sum-exp is $\sum_w\frac{\exp(\mathbf{u}_w^\top\mathbf{v}_c)}{\sum_{w'}\exp(\mathbf{u}_{w'}^\top\mathbf{v}_c)}\mathbf{u}_w=\sum_wp(w\mid c)\mathbf{u}_w$. Hence

$$\frac{\partial L}{\partial\mathbf{v}_c}=-\mathbf{u}_o+\sum_{w}p(w\mid c)\,\mathbf{u}_w,$$

*observed context vector minus expected context vector* (the same "observed minus expected" form as the CRF gradient in Module 2).

**Negative sampling.** Using $\sigma'(x)=\sigma(x)(1-\sigma(x))$: $\dfrac{d}{dx}\big[-\log\sigma(x)\big]=-\dfrac{\sigma'(x)}{\sigma(x)}=\sigma(x)-1$ and $\dfrac{d}{dx}\big[-\log\sigma(-x)\big]=\dfrac{\sigma'(-x)}{\sigma(-x)}=\sigma(x)$. With $x_o=\mathbf{u}_o^\top\mathbf{v}_c$, $x_i=\mathbf{u}_{n_i}^\top\mathbf{v}_c$ and the chain rule,

$$\frac{\partial L}{\partial\mathbf{v}_c}=\big(\sigma(x_o)-1\big)\mathbf{u}_o+\sum_i\sigma(x_i)\mathbf{u}_{n_i},\quad\frac{\partial L}{\partial\mathbf{u}_o}=\big(\sigma(x_o)-1\big)\mathbf{v}_c,\quad\frac{\partial L}{\partial\mathbf{u}_{n_i}}=\sigma(x_i)\,\mathbf{v}_c.$$

**Interpretation.** $\mathbf{v}_c$ moves towards $\mathbf{u}_o$ (coefficient $1-\sigma(x_o)>0$ in the descent direction) and away from the noise vectors, and the context vectors move accordingly. A full numerical step is Worked Example 1.

### 4.3 SGNS implicitly factorizes the shifted PMI matrix (theorem)

**Statement.** At the optimum for a pair $(w,c)$, $\mathbf{u}_c^\top\mathbf{v}_w=\text{PMI}(w,c)-\log k$.

**Symbols.** $\#(w,c)$ count of the pair, $\#(w),\#(c)$ marginal counts, $|D|$ total number of pairs, $k$ number of noise samples, $x=\mathbf{u}_c^\top\mathbf{v}_w$.

**Assumptions.** Noise words are drawn from the unigram distribution $\#(c)/|D|$ (the $3/4$ power changes the constants only); each pair's score can be set freely (enough dimensions).

**Derivation.** (1) Each of the $\#(w,c)$ real occurrences contributes $\log\sigma(x)$ to the quantity being maximized. (2) Each occurrence of $w$ draws $k$ noise words, so the expected number of noise draws of $c$ with $w$ is $k\,\#(w)\#(c)/|D|$, each contributing $\log\sigma(-x)$. (3) The pair's total contribution is

$$\ell(x)=\#(w,c)\log\sigma(x)+k\frac{\#(w)\#(c)}{|D|}\log\sigma(-x).$$

(4) Differentiate using $\frac{d}{dx}\log\sigma(x)=1-\sigma(x)$ and $\frac{d}{dx}\log\sigma(-x)=-\sigma(x)$: $\ell'(x)=\#(w,c)\big(1-\sigma(x)\big)-k\frac{\#(w)\#(c)}{|D|}\sigma(x)$. (5) Setting it to zero gives $\dfrac{\sigma(x)}{1-\sigma(x)}=e^x=\dfrac{\#(w,c)\,|D|}{k\,\#(w)\#(c)}$. (6) Take logarithms:

$$x=\log\frac{\#(w,c)\,|D|}{\#(w)\#(c)}-\log k=\text{PMI}(w,c)-\log k.$$

**Interpretation.** Skip-gram with negative sampling **implicitly factorizes the PMI matrix** (shifted by $\log k$), which explains why count-based and predictive embeddings behave similarly. *(Supplementary)* GloVe fits the same kind of statistic explicitly, minimizing $\sum_{i,j}f(X_{ij})\big(\mathbf{w}_i^\top\tilde{\mathbf{w}}_j+b_i+\tilde b_j-\log X_{ij}\big)^2$.

**Worked application.** For $\#(w,c)=20$, $\#(w)=100$, $\#(c)=50$, $|D|=1000$, $k=5$: $\text{PMI}=\ln4=1.386$ and the optimum is $x=\ln(4/5)=-0.2231$; a numerical optimizer finds the same value (Section 5.2).

### 4.4 Cosine, Euclidean distance and normalization (identity)

**Statement.** $\|\mathbf{a}-\mathbf{b}\|^2=\|\mathbf{a}\|^2+\|\mathbf{b}\|^2-2\,\mathbf{a}^\top\mathbf{b}$.

**Derivation.** (1) Expand $\|\mathbf{a}-\mathbf{b}\|^2=(\mathbf{a}-\mathbf{b})^\top(\mathbf{a}-\mathbf{b})$. (2) Multiply out: $\mathbf{a}^\top\mathbf{a}-\mathbf{a}^\top\mathbf{b}-\mathbf{b}^\top\mathbf{a}+\mathbf{b}^\top\mathbf{b}$. (3) Use symmetry of the dot product to merge the middle terms. (4) For unit vectors $\|\mathbf{a}\|=\|\mathbf{b}\|=1$ and $\mathbf{a}^\top\mathbf{b}=\cos\theta$, so the squared distance is $2-2\cos\theta$, a decreasing function of $\cos\theta$: the two rankings coincide.

**Worked application.** Section 2.4 and Solved Question 6.

### 4.5 InfoNCE is a softmax cross-entropy over similarities (derived result)

**Derivation.** Define logits $\ell_j=s(a,x_j)/\tau$ for the $N$ candidates, with candidate $1$ the positive. The softmax probability of the positive is $p_+=e^{\ell_1}/\sum_je^{\ell_j}$, and the cross-entropy with the one-hot target on the positive is $-\log p_+$, which is exactly $\mathcal{L}$ in Section 2.3. If all logits are equal, $p_+=1/N$ and $\mathcal{L}=\log N$ (chance level); if the positive logit dominates, $p_+\to1$ and $\mathcal{L}\to0$. Dividing by a small $\tau$ stretches the logit gaps, so the loss falls for the same similarities and the gradient concentrates on the negatives with the largest $e^{\ell_j}$.

**Worked application.** Solved Question 2.


## 5. Executable Models (Python)

All programs use only numpy, scipy and scikit-learn, with fixed seeds, and the outputs below are the real captured outputs.

### 5.1 Foundations: XOR features, lookup, geometry, PCA, InfoNCE and Spearman

**Pseudocode.**

```text
XOR: fit logistic regression on raw (x1,x2), then on (x1,x2,x1*x2)
lookup E[i] versus onehot(i) @ E; parameter counts
cos and squared distance, raw and after scaling to unit length
PCA: C <- D'D/(n-1); eigh(C); z <- D w1; error versus 3 lambda_2
InfoNCE <- -log softmax(s / tau)[positive] for three temperatures
Spearman: rho <- 1 - 6 sum d^2 / (n (n^2 - 1)); compare with scipy
```

```python
import numpy as np
from sklearn.linear_model import LogisticRegression

# 1. XOR: raw inputs versus a hand-designed feature x1*x2
X = np.array([[0, 0], [1, 1], [0, 1], [1, 0]], float)
y = np.array([0, 0, 1, 1])
raw = LogisticRegression(C=1e4).fit(X, y)
Phi = np.c_[X, X[:, 0] * X[:, 1]]
eng = LogisticRegression(C=1e4).fit(Phi, y)
print("XOR raw acc", raw.score(X, y))
print("XOR with x1*x2 acc", eng.score(Phi, y))
rule = X.sum(1) - 2 * Phi[:, 2] > 0.5
print("rule x1+x2-2x1x2>0.5:", rule.astype(int))

# 2. Embedding lookup equals one-hot times E
rng = np.random.default_rng(0)
E = rng.normal(size=(6, 3)).round(2)
i = 4
onehot = np.eye(6)[i]
print("lookup == onehot@E:", np.allclose(E[i], onehot @ E))
print("params |V|*d:", E.size, "| 50k x 300:", 50000 * 300)

# 3. Cosine versus Euclidean for unit vectors
a, b = np.array([3., 4.]), np.array([4., 3.])
cos = a @ b / np.linalg.norm(a) / np.linalg.norm(b)
ua, ub = a / 5, b / 5
print("sq dist raw", np.sum((a - b) ** 2), "cos", round(cos, 2))
print("sq dist unit", round(np.sum((ua - ub) ** 2), 2),
      "= 2-2cos", round(2 - 2 * cos, 2))

# 4. PCA as a representation (data of Solved Question 3)
D = np.array([[2, 1], [1, 2], [-1, -2], [-2, -1]], float)
C = D.T @ D / 3
lam, W = np.linalg.eigh(C)
lam, W = lam[::-1], W[:, ::-1]
print("cov", C.round(3).tolist(), "eig", lam.round(3))
z = D @ W[:, 0]
print("1-d |codes|", np.abs(z).round(3), "var kept",
      round(lam[0] / lam.sum(), 2))
rec = np.outer(z, W[:, 0])
err = ((D - rec) ** 2).sum()
print("recon error", round(err, 3))
print("3 * lambda_2      ", round(3 * lam[1], 3))

# 5. InfoNCE for several temperatures (Solved Question 2)
s = np.array([0.8, 0.1, 0.3, -0.2])
for tau in (1.0, 0.5, 0.1):
    p = np.exp(s / tau); p /= p.sum()
    loss = -np.log(p[0])
    print("tau", tau, "p+", round(p[0], 4), "loss", round(loss, 4))
print("chance level log 4:", round(np.log(4), 4))

# 6. Spearman rank correlation by hand and by scipy
from scipy.stats import spearmanr, rankdata
h = np.array([9.0, 7.0, 5.0, 3.0, 1.0])
m = np.array([0.80, 0.50, 0.60, 0.20, 0.10])
dr = rankdata(-h) - rankdata(-m)
n = len(h)
rho = 1 - 6 * (dr ** 2).sum() / (n * (n * n - 1))
print("rank diffs", dr, "rho", round(rho, 3),
      "scipy", round(spearmanr(h, m)[0], 3))
```

*Output:*

```text
XOR raw acc 0.5
XOR with x1*x2 acc 1.0
rule x1+x2-2x1x2>0.5: [0 0 1 1]
lookup == onehot@E: True
params |V|*d: 18 | 50k x 300: 15000000
sq dist raw 2.0 cos 0.96
sq dist unit 0.08 = 2-2cos 0.08
cov [[3.333, 2.667], [2.667, 3.333]] eig [6.    0.667]
1-d |codes| [2.121 2.121 2.121 2.121] var kept 0.9
recon error 2.0
3 * lambda_2       2.0
tau 1.0 p+ 0.4047 loss 0.9046
tau 0.5 p+ 0.5715 loss 0.5595
tau 0.1 p+ 0.9924 loss 0.0077
chance level log 4: 1.3863
rank diffs [ 0. -1.  1.  0.  0.] rho 0.9 scipy 0.9
```

**Reading the output.** A linear model on the raw XOR inputs is right on only half of the points ($0.5$); after adding the feature $x_1x_2$ it is right on all four ($1.0$) and the hand rule gives $0,0,1,1$. The lookup $E[4,:]$ equals $\mathbf{e}_4^\top E$, and a $50{,}000\times300$ table has $15{,}000{,}000$ parameters. The squared distance of $(3,4)$ and $(4,3)$ is $2.0$ with cosine $0.96$; after scaling to unit length it is $0.08=2-2(0.96)$. For the PCA data the covariance is $\begin{bmatrix}3.333&2.667\\2.667&3.333\end{bmatrix}$ with eigenvalues $6$ and $0.667$; every point has $|z|=2.121$, the variance kept is $0.90$ and the reconstruction error $2.0$ equals $3\lambda_2$. The InfoNCE losses are $0.9046$, $0.5595$ and $0.0077$ for $\tau=1,0.5,0.1$ against chance $\log4=1.3863$. The Spearman coefficient is $0.9$ by hand and by scipy.

**Complexity.** Lookup $O(d)$; eigendecomposition $O(D^3)$ for $D$ features; InfoNCE $O(Nd)$ per anchor. **Edge cases:** an eigenvalue of $0$ means a direction carries no variance; a very small $\tau$ overflows the exponentials unless the maximum logit is subtracted (done by the standard stable softmax); Spearman as written assumes no ties.

### 5.2 Text: TF-IDF, PPMI with SVD, one SGNS step, the PMI optimum and a tiny word2vec

**Pseudocode.**

```text
TF-IDF: idf <- ln(N / df); cosine of query against each document
PMI <- log(P / (pw pc)); PPMI <- max(0, PMI); SVD of PPMI
one SGNS step: scores, sigmoids, loss, gradients, finite difference
SGD update with eta = 0.5 and the new loss
single-pair objective l(x); minimise -l(x); compare with PMI - log k
tiny SGNS: window 2, k = 5 noise words from f^(3/4), 20 epochs
centre the learned vectors, then compare cosines
```

```python
import numpy as np
from scipy.optimize import minimize_scalar
sig = lambda z: 1 / (1 + np.exp(-z))

def cos(a, b):
    return a @ b / np.linalg.norm(a) / np.linalg.norm(b)

# 1. TF-IDF retrieval (Solved Question 1)
docs = ["the cat sat on the mat", "the dog sat on the log",
        "the cat chased the dog"]
vocab = sorted({w for d in docs for w in d.split()})
tf = np.array([[d.split().count(w) for w in vocab]
               for d in docs], float)
df = (tf > 0).sum(0)
idf = np.log(len(docs) / df)
q = np.array([w in ("cat", "chased") for w in vocab], float)
T = tf * idf
for name, M, qq in (("tfidf", T, q * idf), ("count", tf, q)):
    c = [round(float(cos(qq, r)), 3) for r in M]
    print(name, "cosines D1..D3", c)

# 2. PPMI + SVD embeddings
X = np.array([[8, 0, 1, 10], [9, 1, 1, 12],
              [1, 8, 6, 11], [0, 9, 7, 9]], float)
P = X / X.sum()
pw, pc = P.sum(1, keepdims=True), P.sum(0, keepdims=True)
with np.errstate(divide="ignore"):
    pmi = np.log(P / (pw * pc))
ppmi = np.where(pmi > 0, pmi, 0.0)
print("PMI(cat,the)", round(pmi[0, 3], 3), "PMI(cat,pet)",
      round(pmi[0, 0], 3))
print("raw cos cat-car", round(cos(X[0], X[2]), 3),
      "cat-dog", round(cos(X[0], X[1]), 3))
print("PPMI cos cat-car", round(cos(ppmi[0], ppmi[2]), 3),
      "cat-dog", round(cos(ppmi[0], ppmi[1]), 3),
      "car-truck", round(cos(ppmi[2], ppmi[3]), 3))
U, S, Vt = np.linalg.svd(ppmi)
E = U[:, :2] * np.sqrt(S[:2])
print("2-d emb cat-dog", round(cos(E[0], E[1]), 3),
      "cat-car", round(cos(E[0], E[2]), 3))

# 3. One SGNS step (worked example) with a finite-difference check
v = np.array([0.5, -0.3])
uo = np.array([0.4, 0.6])
un = np.array([[-0.2, 0.5], [0.7, -0.1]])
def loss(v, uo, un):
    return -np.log(sig(uo @ v)) - np.log(sig(-un @ v)).sum()
so, sn = sig(uo @ v), sig(un @ v)
print("scores", round(uo @ v, 2), (un @ v).round(2))
print("sigmoids", round(so, 4), sn.round(4))
print("loss", round(loss(v, uo, un), 4))
g_v = (so - 1) * uo + sn @ un
g_uo = (so - 1) * v
g_un = np.outer(sn, v)
h = 1e-6
fd = [(loss(v + d, uo, un) - loss(v - d, uo, un)) / (2 * h)
      for d in np.eye(2) * h]
print("grad v", g_v.round(4), "fd", np.round(fd, 4))
print("grad uo", g_uo.round(4))
print("grad un", g_un.round(4).tolist())
eta = 0.5
v2, uo2, un2 = v - eta * g_v, uo - eta * g_uo, un - eta * g_un
print("new v", v2.round(4), "new uo", uo2.round(4))
print("new loss", round(loss(v2, uo2, un2), 4))

# 4. SGNS optimum for one pair equals PMI - log k
nwc, nw, nc, D, k = 20, 100, 50, 1000, 5
def neg_obj(x):
    noise = k * nw * nc / D
    return -(nwc * np.log(sig(x)) + noise * np.log(sig(-x)))
res = minimize_scalar(neg_obj, bounds=(-10, 10), method="bounded")
pmi_val = np.log(nwc * D / (nw * nc))
print("optimum x", round(res.x, 4))
print("PMI - log k", round(pmi_val - np.log(k), 4))

# 5. A tiny skip-gram with negative sampling (deterministic seed)
corpus = ("the cat purrs . the dog barks . a cat likes milk . "
          "a dog likes bones . the cat sleeps . the dog sleeps . "
          "the car drives fast . the truck drives fast . "
          "a car needs fuel . a truck needs fuel . "
          "the car brakes . the truck brakes . ") * 40
toks = corpus.split()
V = sorted(set(toks)); ix = {w: i for i, w in enumerate(V)}
ids = np.array([ix[w] for w in toks])
freq = np.bincount(ids).astype(float) ** 0.75
Pn = freq / freq.sum()
rng = np.random.default_rng(0)
d, win, kneg, lr = 8, 2, 5, 0.05
Vc = rng.normal(0, 0.1, (len(V), d))
Uc = rng.normal(0, 0.1, (len(V), d))
for epoch in range(20):
    for t in range(len(ids)):
        c = ids[t]
        left = list(ids[max(0, t - win):t])
        ctx = left + list(ids[t + 1:t + 1 + win])
        for o in ctx:
            ns = rng.choice(len(V), kneg, p=Pn)
            vc = Vc[c].copy()
            go = sig(Uc[o] @ vc) - 1
            gn = sig(Uc[ns] @ vc)
            Vc[c] -= lr * (go * Uc[o] + gn @ Uc[ns])
            Uc[o] -= lr * go * vc
            Uc[ns] -= lr * np.outer(gn, vc)
Z = Vc - Vc.mean(0)
def sim(a, b):
    return round(float(cos(Z[ix[a]], Z[ix[b]])), 3)
print("within: cat-dog", sim("cat", "dog"),
      "car-truck", sim("car", "truck"))
print("across: cat-car", sim("cat", "car"),
      "dog-truck", sim("dog", "truck"))
def raw(a, b):
    return round(float(cos(Vc[ix[a]], Vc[ix[b]])), 3)
print("raw cosines (anisotropic): cat-dog", raw("cat", "dog"),
      "cat-car", raw("cat", "car"))
```

*Output:*

```text
tfidf cosines D1..D3 [0.108, 0.0, 0.945]
count cosines D1..D3 [0.25, 0.0, 0.535]
PMI(cat,the) 0.153 PMI(cat,pet) 0.777
raw cos cat-car 0.648 cat-dog 0.997
PPMI cos cat-car 0.0 cat-dog 1.0 car-truck 0.998
2-d emb cat-dog 1.0 cat-car 0.0
scores 0.02 [-0.25  0.38]
sigmoids 0.505 [0.4378 0.5939]
loss 2.1602
grad v [ 0.1301 -0.1375] fd [ 0.1301 -0.1375]
grad uo [-0.2475  0.1485]
grad un [[0.2189, -0.1313], [0.2969, -0.1782]]
new v [ 0.4349 -0.2313] new uo [0.5238 0.5257]
new loss 2.0323
optimum x -0.2231
PMI - log k -0.2231
within: cat-dog 0.535 car-truck 0.637
across: cat-car 0.172 dog-truck 0.438
raw cosines (anisotropic): cat-dog 0.87 cat-car 0.735
```

**Reading the output.** TF-IDF cosines for the query "cat chased" are $0.108,\ 0,\ 0.945$ and raw-count cosines $0.25,\ 0,\ 0.535$: the same order, but idf removes the effect of "the" (Solved Question 1). PMI of (cat, the) is only $0.153$ against $0.777$ for (cat, pet). On raw counts cat and car have cosine $0.648$ (cat and dog $0.997$); after PPMI cat-car falls to $0.0$ while cat-dog is $1.0$ and car-truck $0.998$, and a 2-dimensional SVD embedding gives cat-dog $1.0$, cat-car $0.0$. In the SGNS step the scores are $(0.02,-0.25,0.38)$, the loss is $2.1602$, the analytic gradient of $\mathbf{v}$ $(0.1301,-0.1375)$ equals the finite difference, and one update with $\eta=0.5$ lowers the loss to $2.0323$ (Worked Example 1). The numerical optimum of the single-pair objective is $-0.2231$, equal to $\text{PMI}-\log k=\ln4-\ln5$. In the tiny word2vec the raw cosines are all high (cat-dog $0.87$, cat-car $0.735$, the anisotropy of Section 2.4) and the group structure shows only after centering: within groups cat-dog $0.535$, car-truck $0.637$ and across groups cat-car $0.172$, dog-truck $0.438$. The separation is clear but not perfect, as expected from a 12-word vocabulary and 8 dimensions.

**Complexity.** SGNS per pair $O((k+1)d)$; PPMI plus SVD $O(|V|^2\min(|V|,|C|))$ for the full decomposition; TF-IDF cosine $O(|V|)$ per document. **Edge cases:** $\log0$ for unseen pairs is why PPMI clips at $0$; the sigmoid saturates for large scores; the demo's result depends on the seed and corpus, so it illustrates rather than proves.

### 5.3 BPE, character n-grams, contextual vectors, pooling and dense versus sparse retrieval

**Pseudocode.**

```text
BPE: repeat 5 times: count adjacent pairs weighted by word frequency
     merge the most frequent pair everywhere; record the merge
segment(word): characters + end marker; apply merges in order
ngrams(word, 3) from "<word>"
contextual: S <- X X' / sqrt(d); A <- softmax rows; (A X)[1]
mean pooling of "dog bites man" versus "man bites dog"
retrieval: TF-IDF cosine versus a 2-d SVD (LSA) cosine for "car"
```

```python
import numpy as np
from collections import Counter
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.decomposition import TruncatedSVD

# 1. Byte-pair encoding on low/lower/newest/widest
def get_pairs(vocab):
    pairs = Counter()
    for word, freq in vocab.items():
        s = word.split()
        for a, b in zip(s, s[1:]):
            pairs[a, b] += freq
    return pairs

def merge_pair(pair, vocab):
    a, b = pair
    new = {}
    for word, freq in vocab.items():
        s, out, i = word.split(), [], 0
        while i < len(s):
            if i < len(s) - 1 and (s[i], s[i + 1]) == pair:
                out.append(a + b); i += 2
            else:
                out.append(s[i]); i += 1
        new[" ".join(out)] = freq
    return new

def segment(word, merges):
    s = list(word) + ["</w>"]
    for pair in merges:
        packed = {" ".join(s): 1}
        s = merge_pair(pair, packed).popitem()[0].split()
    return s

vocab = {"l o w </w>": 5, "l o w e r </w>": 2,
         "n e w e s t </w>": 6, "w i d e s t </w>": 3}
merges = []
for step in range(1, 6):
    pairs = get_pairs(vocab)
    best = max(pairs, key=pairs.get)
    merges.append(best)
    vocab = merge_pair(best, vocab)
    print(step, best, pairs[best])
print("lowest ->", segment("lowest", merges))
print("newest ->", segment("newest", merges))
print("lower  ->", segment("lower", merges))

# 2. fastText-style character n-grams of "where"
def ngrams(word, n=3):
    w = "<" + word + ">"
    return [w[i:i + n] for i in range(len(w) - n + 1)]
print("3-grams of where:", ngrams("where"))

# 3. Contextual vectors from one self-attention step
def contextual(ctx, word):
    X = np.array([ctx, word])
    S = X @ X.T / np.sqrt(X.shape[1])
    A = np.exp(S - S.max(1, keepdims=True))
    A /= A.sum(1, keepdims=True)
    return (A @ X)[1]
cosv = lambda a, b: a @ b / np.linalg.norm(a) / np.linalg.norm(b)
bank = np.array([1., 1.])
river, money = np.array([0., 2.]), np.array([2., 0.])
b1, b2 = contextual(river, bank), contextual(money, bank)
print("bank | river:", b1.round(3), " bank | money:", b2.round(3))
print("static cos to river", round(cosv(bank, river), 3),
      "to money", round(cosv(bank, money), 3))
print("contextual (river ctx) cos to river",
      round(cosv(b1, river), 3), "to money",
      round(cosv(b1, money), 3))

# 4. Mean pooling loses word order
vd = {"dog": (1., 0.), "bites": (0., 1.), "man": (1., 1.)}
m1 = np.mean([vd[w] for w in "dog bites man".split()], axis=0)
m2 = np.mean([vd[w] for w in "man bites dog".split()], axis=0)
print("mean pools equal:", np.allclose(m1, m2), m1.round(3))

# 5. Sparse versus latent-semantic retrieval
docs = ["the car engine needs oil", "an automobile engine uses oil",
        "the automobile needs fuel", "the car needs fuel",
        "the cat drinks milk", "a kitten drinks milk",
        "the kitten sleeps", "the cat sleeps"]
tv = TfidfVectorizer()
Xs = tv.fit_transform(docs)
q = tv.transform(["car"])
sp = (Xs @ q.T).toarray().ravel()
svd = TruncatedSVD(n_components=2, random_state=0)
Zd = svd.fit_transform(Xs)
Zq = svd.transform(q)
dn = (Zd @ Zq.T).ravel() / (np.linalg.norm(Zd, axis=1) *
                           np.linalg.norm(Zq))
print("sparse cos:", sp.round(2))
print("dense (LSA) cos:", dn.round(2))
print("doc 3 (automobile, no car): sparse", round(sp[2], 2),
      "dense", round(dn[2], 2))
```

*Output:*

```text
1 ('e', 's') 9
2 ('es', 't') 9
3 ('est', '</w>') 9
4 ('l', 'o') 7
5 ('lo', 'w') 7
lowest -> ['low', 'est</w>']
newest -> ['n', 'e', 'w', 'est</w>']
lower  -> ['low', 'e', 'r', '</w>']
3-grams of where: ['<wh', 'whe', 'her', 'ere', 're>']
bank | river: [0.5 1.5]  bank | money: [1.5 0.5]
static cos to river 0.707 to money 0.707
contextual (river ctx) cos to river 0.949 to money 0.316
mean pools equal: True [0.667 0.667]
sparse cos: [0.49 0.   0.   0.57 0.   0.   0.   0.  ]
dense (LSA) cos: [ 0.99  0.99  0.99  0.99 -0.   -0.21  0.14  0.18]
doc 3 (automobile, no car): sparse 0.0 dense 0.99
```

**Reading the output.** The merges are (e,s) with count $9$, (es,t) $9$, (est,$\langle/w\rangle$) $9$, (l,o) $7$ and (lo,w) $7$. The unseen word "lowest" becomes [low, est$\langle/w\rangle$], "newest" [n, e, w, est$\langle/w\rangle$] and "lower" [low, e, r, $\langle/w\rangle$]. The trigrams of "where" are $\langle$wh, whe, her, ere, re$\rangle$. The contextual vector of "bank" is $(0.5,1.5)$ next to "river" and $(1.5,0.5)$ next to "money"; the static vector has cosine $0.707$ to both, the contextual one $0.949$ to "river" and $0.316$ to "money". The mean-pooled vectors of the two sentences are equal, $(0.667,0.667)$. In the retrieval corpus the sparse cosines for the query "car" are non-zero only for the two documents containing "car" ($0.49$, $0.57$), so the "automobile" documents score exactly $0$ ($\text{sparse}=0.0$ for document 3), whereas the 2-dimensional latent (LSA) vectors give them $0.99$, because "car" and "automobile" occur with the same neighbours ("engine", "needs", "oil", "fuel"). The unrelated cat and kitten documents stay near zero (between $-0.21$ and $0.18$).

**Complexity.** BPE training $O(\text{merges}\times\text{unique words})$; applying merges $O(\text{merges}\times\text{word length})$ per word in this simple form; self-attention $O(n^2d)$; exact dense retrieval $O(Nd)$. **Edge cases:** ties in BPE pair counts are broken arbitrarily (any order reaches the same final symbol here); a character never seen in training needs a byte or UNK fallback; LSA is a linear stand-in for a learned dense encoder and is shown only to illustrate the vocabulary-mismatch fix.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: one skip-gram negative-sampling update

**Problem.** The center word is "cat" with vector $\mathbf{v}=(0.5,-0.3)$. The true context word "purrs" has output vector $\mathbf{u}_o=(0.4,0.6)$. Two noise words ($k=2$) have output vectors $\mathbf{u}_{n_1}=(-0.2,0.5)$ ("tax") and $\mathbf{u}_{n_2}=(0.7,-0.1)$ ("run").

**Given.** The vectors above, learning rate $\eta=0.5$. **Required.** (a) Scores and loss. (b) Gradients for all four vectors. (c) A numerical check. (d) One update and the new loss. (e) The cost compared with a full softmax for $|V|=100{,}000$, $d=300$.

**Concept and approach.** $L=-\log\sigma(\mathbf{u}_o^\top\mathbf{v})-\sum_i\log\sigma(-\mathbf{u}_{n_i}^\top\mathbf{v})$. Evaluate the three scores, push them through the sigmoid and apply the gradient formulas of Section 4.2.

**(a) Scores and loss.**

- Positive: $x_o=0.4(0.5)+0.6(-0.3)=0.20-0.18=0.02$, so $\sigma(x_o)=0.5050$.
- Noise 1: $x_1=(-0.2)(0.5)+0.5(-0.3)=-0.25$, so $\sigma(x_1)=0.4378$.
- Noise 2: $x_2=0.7(0.5)+(-0.1)(-0.3)=0.38$, so $\sigma(x_2)=0.5939$.

$L=-\ln0.5050-\ln(1-0.4378)-\ln(1-0.5939)=0.6832+0.5760+0.9010=\mathbf{2.1602}$. The loss is high because the model gives the true context almost the same score as the noise.

**(b) Gradients.** $\partial L/\partial\mathbf{v}=(\sigma(x_o)-1)\mathbf{u}_o+\sigma(x_1)\mathbf{u}_{n_1}+\sigma(x_2)\mathbf{u}_{n_2}$:

- $(0.5050-1)(0.4,0.6)=(-0.1980,\ -0.2970)$
- $0.4378(-0.2,0.5)=(-0.0876,\ 0.2189)$
- $0.5939(0.7,-0.1)=(0.4157,\ -0.0594)$

Sum: $\partial L/\partial\mathbf{v}=(0.1301,\ -0.1375)$. Output vectors: $\partial L/\partial\mathbf{u}_o=-0.4950(0.5,-0.3)=(-0.2475,\ 0.1485)$, $\partial L/\partial\mathbf{u}_{n_1}=0.4378(0.5,-0.3)=(0.2189,\ -0.1313)$, $\partial L/\partial\mathbf{u}_{n_2}=0.5939(0.5,-0.3)=(0.2969,\ -0.1782)$.

**(c) Numerical check.** Central differences with step $10^{-6}$ give $(0.1301,-0.1375)$ for $\mathbf{v}$ (Section 5.2), in agreement.

**(d) Update ($\eta=0.5$).** $\mathbf{v}\leftarrow(0.4349,\ -0.2313)$, $\mathbf{u}_o\leftarrow(0.5238,\ 0.5257)$, $\mathbf{u}_{n_1}\leftarrow(-0.3095,\ 0.5657)$, $\mathbf{u}_{n_2}\leftarrow(0.5515,\ -0.0109)$. New scores: $x_o=0.106$ (up from $0.02$), $x_1=-0.265$ and $x_2=0.242$ (down from $0.38$). New loss $\mathbf{2.0323}<2.1602$.

**(e) Cost.** Negative sampling touches $k+2=4$ vectors and does $(k+1)d=900$ multiply-adds for the scores; a full softmax needs $|V|d=3\times10^7$ and updates all $|V|$ output vectors, about **33,000 times** more work per pair.

**Interpretation.** The vector of "cat" moved towards the context word "purrs" and away from the noise words, which is the behaviour that places words with shared contexts close together.

### Worked Example 2: byte-pair encoding and tokenizing an unseen word

**Problem.** Word counts: low (5), lower (2), newest (6), widest (3). Run five merges and tokenize the unseen word "lowest".

**Given.** Words as characters plus end marker $\langle/w\rangle$. **Required.** The merge list and the segmentation. **Approach.** Count adjacent pairs weighted by word frequency, merge the maximum, repeat.

| Step | Most frequent pair (count) | New symbol | Words after the merge |
|:--|:--|:--|:--|
| 0 | - | - | l o w $\langle/w\rangle$; l o w e r $\langle/w\rangle$; n e w e s t $\langle/w\rangle$; w i d e s t $\langle/w\rangle$ |
| 1 | (e, s) (9) | es | ... n e w **es** t ...; ... w i d **es** t ... |
| 2 | (es, t) (9) | est | ... n e w **est** $\langle/w\rangle$; ... w i d **est** $\langle/w\rangle$ |
| 3 | (est, $\langle/w\rangle$) (9) | est$\langle/w\rangle$ | n e w **est$\langle/w\rangle$**; w i d **est$\langle/w\rangle$** |
| 4 | (l, o) (7) | lo | **lo** w $\langle/w\rangle$; **lo** w e r $\langle/w\rangle$ |
| 5 | (lo, w) (7) | low | **low** $\langle/w\rangle$; **low** e r $\langle/w\rangle$ |

At step 1 three pairs tie at 9: (e,s) occurs $6+3=9$ times, (s,t) $9$ and (t,$\langle/w\rangle$) $9$; ties are broken arbitrarily and any order reaches the same symbol est$\langle/w\rangle$ after step 3. **Tokenizing "lowest":** start with l o w e s t $\langle/w\rangle$, apply (e,s), (es,t), (est,$\langle/w\rangle$), (l,o), (lo,w) in that order to get **[low, est$\langle/w\rangle$]**, two known pieces. "newest" gives [n, e, w, est$\langle/w\rangle$] and "lower" [low, e, r, $\langle/w\rangle$] (Section 5.3). **Interpretation:** a word never seen in training is still represented by pieces that were; the order of the merges matters.

### Worked Example 3: PPMI removes the effect of a frequent context

**Problem.** Using the 4-by-4 count table of Section 2.9 (total $93$), compute PMI for (cat, the) and (cat, pet) and compare the cosine of cat with car before and after PPMI.

**Approach.** $\text{PMI}=\ln\frac{p(w,c)}{p(w)p(c)}$ with probabilities from counts.

**Solution.** $p(\text{cat},\text{the})=10/93$, $p(\text{cat})=19/93$, $p(\text{the})=42/93$, so $\text{PMI}=\ln\frac{10/93}{(19/93)(42/93)}=\ln\frac{10\cdot93}{19\cdot42}=\ln1.1654=0.153$. For (cat, pet): $p(\text{pet})=18/93$ and $\text{PMI}=\ln\frac{8\cdot93}{19\cdot18}=\ln2.1754=0.777$. Because "the" is so common, co-occurring with it is barely informative. On raw counts the cosine of cat and car is $0.648$ (inflated by "the"); after PPMI it is $0$ while cat and dog stay at about $1.0$. **Interpretation:** the matrix has two blocks, so a 2-dimensional SVD separates the {cat, dog} and {car, truck} groups; real matrices are noisier and the signs of SVD vectors are arbitrary.

### Worked Example 4: the same word, two contexts

**Problem.** With static vectors "bank" $(1,1)$, "river" $(0,2)$, "money" $(2,0)$, compute the contextual vector of "bank" in "river bank" and in "money bank" with one scaled dot-product self-attention step, and compare cosines.

**Solution.** For "river bank", $X=\begin{bmatrix}0&2\\1&1\end{bmatrix}$ and the score row of "bank" is $(2,2)/\sqrt2$, so the softmax weights are $(0.5,0.5)$ and the new vector is $0.5(0,2)+0.5(1,1)=(0.5,1.5)$. For "money bank" the score of "bank" with "money" is $(1,1)\cdot(2,0)/\sqrt2=2/\sqrt2$ and with itself $(1,1)\cdot(1,1)/\sqrt2=2/\sqrt2$, so the weights are again $(0.5,0.5)$ and the vector is $0.5(2,0)+0.5(1,1)=(1.5,0.5)$. Cosines: static $(1,1)$ to "river" and "money" is $0.707$ each; the contextual $(0.5,1.5)$ has cosine $0.949$ to "river" and $0.316$ to "money". **Interpretation:** the surrounding word pulls the vector towards its own meaning (Section 5.3).

---

## 7. Comparative Analysis

**Sparse versus dense text representations.**

| Aspect | One-hot / BoW | TF-IDF | PPMI + SVD | word2vec (SGNS) | Contextual encoder |
|:--|:--|:--|:--|:--|:--|
| Vector | Counts, $\vert V\vert $ dims | Weighted counts | Dense, 100-300 dims | Dense, 100-300 dims | Dense, per occurrence |
| Learning | None | None | Matrix factorization | SGD on windows | Deep pretraining |
| Synonyms | No | No | Yes | Yes | Yes |
| Polysemy | No | No | No | No | Yes |
| Word order | Lost (unless $n$-grams) | Lost | Lost | Lost | Used |
| Use cost | Cheap | Cheap | Table lookup | Table lookup | Network forward pass |
| Best for | Baseline | Keyword search | Small data, explainable | Light features | State-of-the-art NLP |

**Tokenization granularity** is compared in Section 2.7, **static versus contextual** and **count versus predict** in Section 2.9, and **sparse versus dense retrieval** in Section 2.12.

**Cosine versus Euclidean versus dot product.**

| Measure | Sensitive to length? | Range | When to use |
|:--|:--|:--|:--|
| Cosine | No | $[-1,1]$ | Text, when only direction matters |
| Euclidean | Yes | $[0,\infty)$ | Clustering of normalized or physical features |
| Dot product | Yes | $(-\infty,\infty)$ | When length encodes confidence, or on normalized vectors (equal to cosine) |

**Commonly confused pairs.** *Orthogonal versus opposite:* one-hot vectors have cosine $0$ (no information), not $-1$ (opposite). *Count-based versus predictive:* both fit the same statistic (Section 4.3). *Intrinsic versus extrinsic evaluation:* the first checks the space, the second the use. *Fine-tuning versus a linear probe:* the first updates the encoder, the second does not.

---

## 8. Real-World Applications and Case Studies

- **Semantic and enterprise search.** Documents are embedded offline into a vector index; a query is embedded at request time and ranked by cosine. *Implementation:* a hybrid design runs BM25 for exact terms and a dense retriever for paraphrases, merges both ranked lists and reranks the top results. *Benefit:* handles "car" versus "automobile". *Limitation:* dense vectors blur rare names and need approximate indexes at scale.
- **Machine translation and dialogue.** A subword tokenizer feeds a contextual encoder whose vectors are attended to by the decoder. *Benefit:* rare and inflected words are handled; no UNK tokens. *Limitation:* token counts differ by language, so some languages cost more per sentence.
- **Recommendation.** User and item embeddings trained from interaction data place related items near each other; nearest-neighbour search returns candidates. *Limitation:* cold-start items have no learned vector.
- **Transfer to a small data set.** A pretrained encoder is frozen, sentence vectors are extracted and a logistic regression is trained on a few hundred labelled examples; if accuracy is too low, the encoder is fine-tuned with a small learning rate. *Risk:* bias in the pretraining data is inherited and must be audited.
- **Case study, combining concepts.** A customer-support assistant tokenizes a question into subwords, encodes it with a pretrained contextual encoder, retrieves the five most similar help articles by cosine, and hands the question and articles to a generator. Evaluation is extrinsic: answer accuracy and retrieval recall@5, plus a probe-based check that the encoder keeps product names distinguishable.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Do not confuse the similarity measures or read too much into them. A raw dot product grows with vector length, so compare directions with cosine similarity (or normalize first, after which cosine and Euclidean ranking agree). One-hot vectors are *orthogonal* (cosine $0$), which means "no similarity information at all", not "very different". A high cosine means similar *contexts*, which is not synonymy: antonyms such as "hot" and "cold" are close.

> **Watch Out:** In skip-gram each word has **two** vectors ($\mathbf{v}$ as center, $\mathbf{u}$ as context), the negative-sampling loss is a set of *binary* problems and does **not** define a probability distribution over the vocabulary, and negatives are drawn from $f(w)^{3/4}$, not uniformly.

> **Watch Out:** In TF-IDF a word present in every document has $\text{idf}=\ln1=0$ and contributes nothing, and the cosine uses the TF-IDF vectors, not raw counts. Libraries use a smoothed idf, so hand calculations and library output differ slightly.

> **Watch Out:** The BPE merge list must be learned on the **training** text and applied in the learned order; applying it in another order, or relearning it on the test text, changes the segmentation and leaks information.

> **Watch Out:** A pooled (averaged) sentence vector cannot distinguish "dog bites man" from "man bites dog". Averaging is commutative, so word order is lost; use a sequence encoder when order matters.

> **Watch Out:** A good score on an intrinsic test (word similarity, analogies) does not guarantee good downstream performance, and an analogy such as king $-$ man $+$ woman only works when the query words themselves are excluded from the nearest-neighbour search.

> **Watch Out:** Static embeddings give "bank" one vector regardless of the sentence; contextual embeddings give one vector per occurrence, so they must be computed by running the encoder over the whole sentence rather than looked up in a table. Raw cosines in a learned space are often all high (anisotropy), so interpret them relative to the other pairs, or centre the vectors first.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (TF-IDF and cosine retrieval).** Documents: $D_1$ = "the cat sat on the mat", $D_2$ = "the dog sat on the log", $D_3$ = "the cat chased the dog". Use $\text{idf}(t)=\ln(N/\text{df}(t))$. Rank the documents for the query "cat chased" by cosine similarity of TF-IDF vectors, and compare with ranking by raw word counts.

*Solution.* $N=3$. Document frequencies: the 3, cat 2, sat 2, on 2, dog 2, mat 1, log 1, chased 1. So $\text{idf}$: the $=\ln1=0$; cat, sat, on, dog $=\ln1.5=0.4055$; mat, log, chased $=\ln3=1.0986$.

- Query: cat $0.4055$, chased $1.0986$; $\|q\|=\sqrt{0.1644+1.2069}=1.1710$.
- $D_1$: the $0$, cat $0.4055$, sat $0.4055$, on $0.4055$, mat $1.0986$; $\|D_1\|=\sqrt{3(0.1644)+1.2069}=1.3039$; $q\cdot D_1=0.4055^2=0.1644$; cosine $=0.1644/(1.1710\cdot1.3039)=\mathbf{0.108}$.
- $D_2$: no term in common with the query, cosine $=\mathbf{0}$.
- $D_3$: cat $0.4055$, chased $1.0986$, dog $0.4055$, the $0$; $\|D_3\|=\sqrt{0.1644+1.2069+0.1644}=1.2393$; $q\cdot D_3=0.1644+1.2069=1.3713$; cosine $=1.3713/(1.1710\cdot1.2393)=\mathbf{0.945}$.

Ranking: $D_3>D_1>D_2$. With raw counts the cosines are $0.535$ ($D_3$), $0.25$ ($D_1$) and $0$ ($D_2$): the same order, but "the" inflates $D_1$ and $D_3$; the idf weights remove it and make the rare term "chased" count much more than the common term "cat" (verified in Section 5.2). Limitation: a query "feline pursued" would score $0$ on every document, because sparse vectors only match identical words.

**Question 2 (contrastive loss and temperature).** An anchor has cosine similarity $0.8$ to its positive and $0.1,\ 0.3,\ -0.2$ to three negatives. Compute the InfoNCE loss for $\tau=1$, $0.5$ and $0.1$, and interpret.

*Solution.* The logits are $s/\tau$ and the loss is $-\log\operatorname{softmax}(\cdot)_{\text{positive}}$.

- $\tau=1$: logits $(0.8,0.1,0.3,-0.2)$; $e^{(\cdot)}=(2.226,\ 1.105,\ 1.350,\ 0.819)$ with sum $5.500$; $p_{+}=0.4047$; $\mathcal{L}=-\ln0.4047=\mathbf{0.905}$.
- $\tau=0.5$: logits $(1.6,0.2,0.6,-0.4)$; $e^{(\cdot)}=(4.953,\ 1.221,\ 1.822,\ 0.670)$, sum $8.666$; $p_{+}=0.5715$; $\mathcal{L}=\mathbf{0.560}$.
- $\tau=0.1$: logits $(8,1,3,-2)$; $e^{(\cdot)}=(2981,\ 2.718,\ 20.09,\ 0.135)$, sum $3003.9$; $p_{+}=0.9924$; $\mathcal{L}=\mathbf{0.0077}$.

For comparison a model that cannot discriminate scores $\log4=1.386$. A smaller temperature magnifies the gaps between similarities, so the same similarities look more decisive and the loss falls; it also makes the loss dominated by the *hardest* negatives (here the one with $0.3$), which is why $\tau$ is an important hyperparameter (Section 5.1).

**Question 3 (PCA as a representation).** The centered data points are $(2,1),(1,2),(-1,-2),(-2,-1)$. (a) Compute the covariance matrix and its eigen-decomposition. (b) Give the one-dimensional representation of each point and the proportion of variance it keeps. (c) Compute the reconstruction error and check it against the eigenvalues.

*Solution.* (a) $\sum_i\mathbf{x}_i\mathbf{x}_i^\top=\begin{bmatrix}10&8\\8&10\end{bmatrix}$, so with $n-1=3$, $C=\begin{bmatrix}3.333&2.667\\2.667&3.333\end{bmatrix}$. The eigenvalues satisfy $\lambda=3.333\pm2.667$, i.e. $\lambda_1=6$ with eigenvector $\mathbf{w}_1=(1,1)/\sqrt2$ and $\lambda_2=0.667$ with $\mathbf{w}_2=(1,-1)/\sqrt2$.

(b) The scores on the first component $z=\mathbf{w}_1^\top\mathbf{x}$ are $3/\sqrt2=2.121,\ 2.121,\ -2.121,\ -2.121$. The proportion of variance kept is $6/(6+0.667)=\mathbf{0.90}$. The four points collapse onto two values: the representation separates $\{(2,1),(1,2)\}$ from $\{(-1,-2),(-2,-1)\}$ and ignores the small difference inside each group.

(c) The reconstruction of each point is $z\,\mathbf{w}_1$, e.g. $(2,1)\to(1.5,1.5)$. The residuals along $\mathbf{w}_2$ are $\pm0.707$, so the squared error is $4\cdot0.5=\mathbf{2.0}$, which equals $(n-1)\lambda_2=3(0.667)=2.0$, as derived in Section 4.1 (verified in Section 5.1).

**Question 4 (vocabulary size trade-off).** A model has $d=512$. Compare the embedding tables for $|V|=32{,}000$ and $|V|=8{,}000$ in parameters and in 32-bit memory, and state the cost of the output softmax per token and the trade-off in sequence length.

*Solution.* Parameters: $32{,}000\times512=16{,}384{,}000$ and $8{,}000\times512=4{,}096{,}000$. At 4 bytes each, $16{,}384{,}000\times4=65{,}536{,}000$ bytes ($\approx65.5$ MB) against $\approx16.4$ MB. The output softmax needs $|V|d$ multiply-adds per token: $16.4$ million against $4.1$ million, so the larger vocabulary is four times costlier per token. The smaller vocabulary splits more words into pieces, so the same text becomes a longer token sequence, which raises the cost of attention ($O(n^2)$) and of generation (one step per token). The best size balances table and softmax cost against sequence length; rare entries in a big vocabulary also receive few training examples.

**Question 5 (why noise from $f^{3/4}$).** Two words have unigram probabilities $0.9$ and $0.1$. Find their noise-sampling probabilities under $f^{3/4}$ and explain the effect.

*Solution.* $0.9^{0.75}=0.9240$ and $0.1^{0.75}=0.1778$, with sum $1.1018$. Normalizing gives $0.8386$ and $0.1614$. The rare word is drawn with probability $0.161$ instead of $0.1$, about $1.6$ times more often, and the frequent word less often ($0.839$ instead of $0.9$). The exponent therefore gives rare words more chances to appear as negatives, so their vectors are trained against noise and not only against rare true contexts, while avoiding the extreme of uniform sampling, which would draw very rare words far too often.

**Question 6 (cosine versus Euclidean ranking).** For the query $\mathbf{q}=(1,1)$ and documents $A=(2,2)$, $B=(0.9,1.1)$, rank by cosine, by Euclidean distance, and after normalizing all vectors.

*Solution.* Cosines: $\cos(\mathbf{q},A)=1$; $\cos(\mathbf{q},B)=\dfrac{2.0}{1.4142\cdot1.4213}=0.995$, so cosine prefers $A$. Distances: $\|\mathbf{q}-A\|=\sqrt2=1.414$ and $\|\mathbf{q}-B\|=\sqrt{0.01+0.01}=0.141$, so Euclidean distance prefers $B$. After normalization $A$ becomes $(0.707,0.707)$, identical to the normalized $\mathbf{q}$, and $B$ becomes $(0.633,0.774)$ with squared distance $2-2(0.995)=0.0099$; now both measures prefer $A$. The disagreement was only caused by the length of $A$ (Section 4.4).

**Question 7 (diagram-based: from text to a retrieval score).** Draw the pipeline that turns the sentence "the car needs fuel" (4 tokens) into a score against a document, with the shape of each intermediate object for $d=768$.

*Solution.* The shapes are: ids $(4)$, embedding lookup $4\times768$, contextual encoder output $4\times768$, pooled sentence vector $768$, cosine score a scalar.

```mermaid
flowchart LR
    A["Text: 4 tokens"] --> B["Token ids: shape 4"]
    B --> C["Embeddings: 4 x 768"]
    C --> D["Contextual encoder: 4 x 768"]
    D --> E["Pooling: 768"]
    E --> F["Cosine with document vector 768"]
    F --> G["Score: one number"]
```

Each box changes only the representation: the encoder keeps the number of tokens (one vector per token), pooling removes the token axis, and the cosine compares two $768$-dimensional vectors computed in the same way.

---

## 11. Independent Practice Questions

1. In skip-gram with negative sampling, the center vector is $\mathbf{v}=(1,0)$, the positive context vector is $\mathbf{u}_o=(0.5,0.5)$ and a single noise word ($k=1$) has $\mathbf{u}_n=(-0.5,1)$. (a) Compute the loss. (b) Derive the gradients with respect to $\mathbf{v}$, $\mathbf{u}_o$ and $\mathbf{u}_n$ and evaluate them. (c) Perform one update with $\eta=1$ and compute the new loss. (d) For $|V|=200{,}000$, $d=300$ and $k=10$, compare the cost of one negative-sampling update with one full-softmax update. (e) For the counts $\#(w,c)=30$, $\#(w)=200$, $\#(c)=60$, $|D|=2000$ and $k=10$, find the value of $\mathbf{u}_c^\top\mathbf{v}_w$ at the optimum of the SGNS objective and say what it means.

2. A training corpus has these word counts, written with an end-of-word marker: "hug" (4), "pug" (3), "pun" (2), "bun" (3). (a) Run byte-pair encoding for four merges, listing the pair counts at each step, and give the final segmentation of each training word. (b) Segment the unseen words "hugs" and "bug" with your merge list and explain what happens to a character that was never seen. (c) List the character 3-grams (with boundary markers) that fastText would use for the word "unhappy" and explain how an unseen word obtains a vector. (d) Compare word-level, character-level and subword vocabularies for a morphologically rich language.

3. (a) A word-similarity benchmark has five word pairs with human ratings $(8.5,\ 6.0,\ 7.0,\ 2.0,\ 4.5)$ and your embedding's cosines are $(0.71,\ 0.62,\ 0.35,\ 0.05,\ 0.40)$. Compute Spearman's rank correlation. (b) With the embeddings $\mathbf{a}=(1,2)$ (for "paris"), $\mathbf{b}=(2,1)$ (for "france") and $\mathbf{c}=(3,4)$ (for "rome"), compute $\mathbf{a}-\mathbf{b}+\mathbf{c}$ and state what analogy is being tested and why the query words must be excluded from the answer. (c) A search engine must match the query "cheap flights" with a page about "inexpensive airfare". Compare a TF-IDF system, a dense bi-encoder and a hybrid design: explain which succeeds, what each costs, and how a contrastive loss with in-batch negatives would train the dense encoder. (d) Explain, with an example, why mean-pooled static embeddings and a contextual Transformer encoder would give different results for a sentence containing a polysemous word, and what a linear probe would reveal about each.

4. The word-context counts for three words and three contexts are

| | drink | hot | ride |
|:--|:--|:--|:--|
| tea | 6 | 3 | 0 |
| coffee | 5 | 4 | 0 |
| bus | 0 | 1 | 7 |

(a) Compute the PMI and PPMI matrices (natural logarithm). (b) Compute the cosine of tea with coffee and of tea with bus, on raw counts and on PPMI vectors. (c) Compute a one-dimensional SVD embedding of the PPMI matrix and comment on whether it separates the words. (d) Explain why the context "hot" carries less information than "drink" for separating tea from bus.

5. (a) Three documents are "red apple pie", "green apple" and "apple pie recipe". Using the smoothed idf $\ln\frac{1+N}{1+\text{df}}+1$, compute the L2-normalized TF-IDF vectors and the cosine ranking for the query "apple pie". (b) A batch of three anchor-positive pairs has the similarity matrix with rows as anchors and columns as candidates, $S=\begin{bmatrix}0.9&0.2&0.1\\0.3&0.8&0.4\\0.0&0.5&0.7\end{bmatrix}$ where the diagonal entries are the positives. Using $\tau=0.5$ and in-batch negatives, compute the InfoNCE loss of each row and the average, and compare it with chance level. (c) Explain what would go wrong if two of the three pairs were in fact paraphrases of each other.

---

## 12. Quick Revision Sheet

### Foundations (5.1)

| Item | Key fact |
|:--|:--|
| Representation | $\phi:\mathcal{X}\to\mathbb{R}^d$ that makes the task easier |
| Feature engineering vs learned | Hand-designed, interpretable, little data vs learned from data, adaptive, needs data and compute |
| Local vs distributed | One-hot $\vert V\vert $ dims, orthogonal vs dense; $d$ binary features distinguish $2^d$ items |
| Embedding layer | $\mathbf{v}_i=\mathbf{e}_i^\top E$ = row lookup; $\vert V\vert d$ parameters |
| Objectives | Supervised, reconstruction, predictive (self-supervised), contrastive, generative |
| PCA | Maximize $\mathbf{w}^\top C\mathbf{w}$ s.t. $\Vert \mathbf{w}\Vert =1\Rightarrow C\mathbf{w}=\lambda\mathbf{w}$; error $=(n-1)\sum$ discarded $\lambda$ |
| InfoNCE | $-\log\dfrac{e^{s(a,p)/\tau}}{\sum_je^{s(a,x_j)/\tau}}$; chance level $\log N$; small $\tau$ stresses hard negatives |
| Similarity | Cosine compares direction; for unit vectors $\Vert \mathbf{a}-\mathbf{b}\Vert ^2=2-2\cos\theta$ |
| Geometry | Neighbours and offsets carry meaning; cosine $\ne$ synonymy; anisotropy; 2-D plots distort |
| Invariance / equivariance | $\phi(T\mathbf{x})=\phi(\mathbf{x})$ / $=T'\phi(\mathbf{x})$ |
| Transfer | Linear probe (frozen), fine-tune, scratch; risks: domain shift, forgetting, negative transfer, bias |
| Evaluation | Intrinsic (Spearman $\rho=1-\frac{6\sum d^2}{n(n^2-1)}$, analogies, clustering), extrinsic, probing |

### Text representations (5.2)

| Item | Key fact |
|:--|:--|
| Tokenization | Normalize, split, map to ids; special tokens PAD, UNK, BOS, EOS, CLS, SEP, MASK; Zipf: frequency $\propto1/\text{rank}$ |
| Granularity | Word (short, OOV), character (long, no OOV), subword (balanced) |
| Vocabulary size | Large $\vert V\vert $: shorter sequences but $\vert V\vert d$ parameters and $O(\vert V\vert d)$ softmax cost |
| Sparse | One-hot (cosine 0 between words); BoW (loses order); TF-IDF $=\text{tf}\cdot\ln(N/\text{df})$ |
| PPMI + SVD | $\text{PMI}=\log\frac{p(w,c)}{p(w)p(c)}$, PPMI $=\max(0,\text{PMI})$, embeddings $U_k\Sigma_k^{1/2}$ |
| Skip-gram | $p(o\mid c)=\frac{e^{\mathbf{u}_o^\top\mathbf{v}_c}}{\sum_we^{\mathbf{u}_w^\top\mathbf{v}_c}}$, cost $O(\vert V\vert d)$; gradient = observed minus expected context vector |
| SGNS | $L=-\log\sigma(\mathbf{u}_o^\top\mathbf{v}_c)-\sum_{i=1}^k\log\sigma(-\mathbf{u}_{n_i}^\top\mathbf{v}_c)$; noise $\propto f^{3/4}$; cost $O((k+1)d)$ |
| SGNS gradients | $\partial L/\partial\mathbf{v}_c=(\sigma(x_o)-1)\mathbf{u}_o+\sum_i\sigma(x_i)\mathbf{u}_{n_i}$; $\partial L/\partial\mathbf{u}_o=(\sigma(x_o)-1)\mathbf{v}_c$; $\partial L/\partial\mathbf{u}_{n_i}=\sigma(x_i)\mathbf{v}_c$ |
| SGNS = PMI factorization | Optimum $\mathbf{u}_c^\top\mathbf{v}_w=\text{PMI}(w,c)-\log k$ |
| Static vs contextual | One vector per type vs per occurrence; contextual from LM or masked-LM pretraining |
| Sentence vectors | Mean pooling (fast, order-blind), weighted mean, $\langle\text{CLS}\rangle$, contrastive encoders |
| Contextualization | BiLSTM states $[\overrightarrow{h};\overleftarrow{h}]$; self-attention $\mathbf{h}_i=\sum_j\alpha_{ij}\mathbf{v}_j$ |
| Retrieval | Embed documents offline, embed query, rank by cosine; $O(Nd)$ exact; dense trained with InfoNCE |
| BPE | Merge the most frequent adjacent pair repeatedly; apply merges in learned order |
| fastText | Word vector $=$ sum of character $n$-gram vectors; works for unseen words |

### Sparse versus dense

| | Sparse | Dense |
|:--|:--|:--|
| Dimension | $\vert V\vert $ | 100 to 1024 |
| Synonyms | Not matched | Matched |
| Exact terms and names | Excellent | Weaker |
| Training | None | Required |
| Interpretability | High | Low |

### Assumptions, traps and decision rules

- Compare directions, not lengths: use cosine, or normalize and use Euclidean distance.
- Need exact keyword matching: TF-IDF or BM25; need paraphrase matching: dense; need both: hybrid.
- Rare or unseen words: subword tokenization or character $n$-grams, not $\langle\text{UNK}\rangle$.
- Polysemy or sentence-dependent meaning: contextual encoder; very small resources: static embeddings or TF-IDF.
- Word order matters: avoid mean pooling; use a sequence encoder.
- Large-vocabulary softmax too slow: negative sampling or sampled softmax.
- Judge a representation by downstream or probing performance, not intrinsic benchmarks alone.
- Traps: cosine $\neq$ synonymy; one-hot cosine $0$ means no information; analogies exclude the query words; mean pooling is order-blind.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** Module 1 (vectors, probability, softmax and cross-entropy, regularization) supplies the mathematics; Module 3 (recurrent encoders, attention) and Module 4 (VAE latent codes, Transformers) supply the models that produce representations; Module 6 (continuous variables) and Module 7 (clustering) use embedding spaces as their input; Module 8 uses dense retrieval and pretrained encoders.

**Established knowledge.** The distributional hypothesis, word2vec and GloVe, the PMI-factorization result, BPE and the contrastive loss are standard and well documented.

**Suggested resources.**

- Jurafsky and Martin, *Speech and Language Processing* (chapters on vector semantics and embeddings, and on subword tokenization), freely available online.
- Mikolov et al., "Distributed Representations of Words and Phrases and their Compositionality" (word2vec, negative sampling).
- Levy and Goldberg, "Neural Word Embedding as Implicit Matrix Factorization" (the PMI result of Section 4.3).
- Pennington, Socher and Manning, "GloVe: Global Vectors for Word Representation".
- Sennrich, Haddow and Birch, "Neural Machine Translation of Rare Words with Subword Units" (BPE).
- Bojanowski et al., "Enriching Word Vectors with Subword Information" (fastText).
- Devlin et al., "BERT" and Peters et al., "Deep contextualized word representations" (contextual embeddings).
- Goodfellow, Bengio and Courville, *Deep Learning*, chapter on representation learning.

**Optional advanced material.** Information-bottleneck theory, disentanglement, approximate nearest-neighbour indexes and probing methodology are interpretive or research-level topics and are not required for the syllabus.
