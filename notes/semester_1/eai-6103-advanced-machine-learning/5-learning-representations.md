# Learning Representations

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** A model can only use what it is shown, and raw data (pixels, characters, word ids) are a poor way to show it. A **representation** is a better description of the same data: a list of numbers arranged so that things that *behave* alike are *close together* and the facts a task needs are easy to read off. For words, the raw description "word number 4,712" says nothing about meaning, whereas a learned vector places "cat" near "dog" and far from "tax". **Representation learning** lets the machine discover such descriptions from data instead of having a human design them by hand.

**Notation.** $\phi(\mathbf{x})$ is a representation (feature map) of an input $\mathbf{x}$, $E\in\mathbb{R}^{|V|\times d}$ an embedding matrix for a vocabulary $V$, $d$ the embedding dimension, $\sigma$ the sigmoid. Parts marked *(Supplementary)* are supporting context beyond the listed syllabus bullets.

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

*Figure 1. In feature engineering a person designs the middle step; in representation learning the middle step is trained, either jointly with the task (supervised) or beforehand on unlabelled data (self-supervised pre-training).*

---

## 5.1 Representation-Learning Foundations

### 5.1.1 Feature engineering versus learned representations

A **representation** is a function $\phi:\mathcal{X}\to\mathbb{R}^d$ that turns an input into a vector on which a simple model can work well. Whatever the final learner is, its accuracy is bounded by how much of the task-relevant information the representation keeps and how easily it can be read out.

*A minimal illustration.* The XOR labels on $(0,0)\to0$, $(1,1)\to0$, $(0,1)\to1$, $(1,0)\to1$ cannot be separated by any line in the raw inputs $(x_1,x_2)$. Adding the hand-designed feature $x_1x_2$ gives $\phi=(x_1,x_2,x_1x_2)$ and the **linear** rule $x_1+x_2-2x_1x_2>0.5$ is correct on all four points ($0,0,1,1$ before thresholding). A hidden layer of a neural network learns such helpful features automatically, which is the whole idea.

| Aspect | Feature engineering | Learned representations |
|:--|:--|:--|
| Who designs the features | A domain expert | The optimization algorithm, from data |
| Examples | TF-IDF, $n$-gram counts, HOG and SIFT image descriptors, MFCC for speech, polynomial features | Word embeddings, hidden layers of deep networks, autoencoder codes |
| Strengths | Interpretable, little data needed, cheap to compute | Adapts to the task, captures complex patterns, hierarchical (low-level to abstract), reusable across tasks |
| Weaknesses | Labour-intensive, task-specific, brittle, expert knowledge is a bottleneck | Needs much data and compute, less interpretable, can absorb biases from the data |
| Dimension and sparsity | Often huge and sparse | Typically smaller (tens to thousands) and dense |

### 5.1.2 Distributed representations and embedding spaces

**Local (one-hot) representation.** Item $i$ of $|V|$ items is the unit vector $\mathbf{e}_i$: one coordinate is 1 and all others are 0. Each dimension means exactly one item, so the dimension grows with the number of items and every pair of distinct items is equally different.

**Distributed representation.** An item is described by a *pattern across many dimensions*, each dimension taking part in describing many items. With $d$ binary features, up to $2^d$ different items can be distinguished ($d=10$ gives $1024$), whereas a local code needs $1024$ dimensions. Features can also be combined *compositionally*: colour, shape and size are each a few dimensions, so a red large circle and a blue small circle share the "circle" part and generalize to unseen combinations (a green large square can be described without ever having been seen).

**Embedding.** A learned dense vector $\mathbf{v}_i\in\mathbb{R}^d$ for each discrete item (word, user, product, character). Stored as a matrix $E\in\mathbb{R}^{|V|\times d}$, the vector of item $i$ is the $i$-th row, which equals the product of the one-hot vector with $E$:

$$\mathbf{v}_i=\mathbf{e}_i^\top E=E[i,:].$$

In practice this is a table lookup, $O(d)$ instead of a full $O(|V|d)$ matrix product, and during training the gradient only updates the rows that were looked up. The layer has $|V|\cdot d$ parameters.

```mermaid
flowchart LR
    T["Token id i"] --> OH["One-hot e_i<br/>dimension V, sparse"]
    OH --> EM["Multiply by E (V by d)<br/>equals row lookup"]
    EM --> V["Dense vector v_i<br/>dimension d"]
    V --> NN["Downstream network"]
    NN -->|"gradient updates only row i"| EM
```

*Figure 2. An embedding layer. The matrix $E$ is trained like any other weights.*

An **embedding space** is the geometric space $\mathbb{R}^d$ in which these vectors live. Training arranges it so that *distance reflects similarity of behaviour*, and directions can correspond to consistent differences between items (Section 5.1.4).

### 5.1.3 Representation objectives and latent features

A representation is only as good as the objective that shapes it. The main families are:

| Objective family | Idea | Examples |
|:--|:--|:--|
| **Supervised** | The hidden layer is shaped by the loss of a labelled task | Penultimate layer of a classifier, multi-task trunk (Module 1.2) |
| **Reconstruction** | Keep the information needed to rebuild the input | PCA, autoencoder, VAE (Module 4.2) |
| **Predictive / self-supervised** | Predict one part of the data from another | Language modelling, masked-word prediction, skip-gram (Section 5.2.3) |
| **Contrastive** | Pull related items together and push unrelated items apart | SimCLR-type image models, sentence encoders for retrieval |
| **Generative** | Model the data distribution through latent variables | VAE, GAN (Modules 4.2, 4.3) |

**Latent features** are the unobserved factors that the representation tries to capture (topic of a document, pose of an object, gender and tense of a word). The dimension $d$ is a bottleneck: too small loses information, too large invites overfitting and wastes memory. *(Supplementary)* Representations whose individual dimensions correspond to single independent factors are called **disentangled**.

**Reconstruction objective: PCA.** Principal component analysis finds the best linear representation of centered data $\mathbf{x}_i\in\mathbb{R}^D$ ($i=1..n$) with covariance $C=\frac1{n-1}\sum_i\mathbf{x}_i\mathbf{x}_i^\top$. For a single unit direction $\mathbf{w}$ ($\|\mathbf{w}\|=1$) the code is the scalar $\mathbf{w}^\top\mathbf{x}$ and the reconstruction is $\mathbf{w}(\mathbf{w}^\top\mathbf{x})$. By Pythagoras, $\|\mathbf{x}\|^2=(\mathbf{w}^\top\mathbf{x})^2+\|\mathbf{x}-\mathbf{w}\mathbf{w}^\top\mathbf{x}\|^2$, so over the whole data set

$$\underbrace{\sum_i\|\mathbf{x}_i\|^2}_{\text{constant}}=\underbrace{(n-1)\,\mathbf{w}^\top C\mathbf{w}}_{\text{variance kept}}+\underbrace{\sum_i\|\mathbf{x}_i-\mathbf{w}\mathbf{w}^\top\mathbf{x}_i\|^2}_{\text{reconstruction error}}.$$

**Maximizing the retained variance and minimizing the reconstruction error are the same problem.** To maximize $\mathbf{w}^\top C\mathbf{w}$ subject to $\mathbf{w}^\top\mathbf{w}=1$ use a Lagrange multiplier (Module 1.1.4): $\mathcal{L}=\mathbf{w}^\top C\mathbf{w}-\lambda(\mathbf{w}^\top\mathbf{w}-1)$ and $\nabla_{\mathbf{w}}\mathcal{L}=2C\mathbf{w}-2\lambda\mathbf{w}=0$, i.e. $C\mathbf{w}=\lambda\mathbf{w}$. The stationary points are eigenvectors of $C$, with value $\mathbf{w}^\top C\mathbf{w}=\lambda$, so the first principal component is the eigenvector with the **largest eigenvalue**. The top $k$ eigenvectors give a $k$-dimensional representation $\mathbf{z}=W_k^\top\mathbf{x}$, and the error left over equals $(n-1)$ times the sum of the discarded eigenvalues. *(Supplementary)* A linear autoencoder trained with squared error learns the same subspace; non-linear autoencoders generalize PCA.

**Contrastive objective (InfoNCE).** Given an anchor $a$, one positive $p$ (related to $a$) and $N-1$ negatives, with a similarity score $s$ (usually cosine) and a temperature $\tau>0$:

$$\mathcal{L}=-\log\frac{\exp\big(s(a,p)/\tau\big)}{\sum_{j=1}^{N}\exp\big(s(a,x_j)/\tau\big)},$$

where the sum runs over the positive and the negatives. This is exactly a softmax classification that must **pick the positive out of $N$ candidates**, so it is the categorical cross-entropy of Module 1 applied to similarities. A model that cannot tell them apart scores $\log N$; a perfect one scores $0$. A small $\tau$ sharpens the softmax and concentrates the loss on hard negatives. *(Supplementary)* $\log N-\mathcal{L}$ is a lower bound on the mutual information between anchor and positive. A worked numerical example is Solved Question 2.

### 5.1.4 Similarity, distance and geometry in embedding spaces

For vectors $\mathbf{a},\mathbf{b}\in\mathbb{R}^d$:

| Measure | Formula | Notes |
|:--|:--|:--|
| Dot product | $\mathbf{a}^\top\mathbf{b}$ | Grows with the lengths of the vectors; in some models the length encodes frequency or confidence |
| Cosine similarity | $\dfrac{\mathbf{a}^\top\mathbf{b}}{\Vert \mathbf{a}\Vert \Vert \mathbf{b}\Vert }\in[-1,1]$ | Compares **direction** only; the usual choice for text |
| Euclidean distance | $\Vert \mathbf{a}-\mathbf{b}\Vert _2$ | Sensitive to length |
| Manhattan distance | $\Vert \mathbf{a}-\mathbf{b}\Vert _1$ | More robust to single large differences |

*Link between cosine and Euclidean distance.* Expanding the square,

$$\|\mathbf{a}-\mathbf{b}\|^2=\|\mathbf{a}\|^2+\|\mathbf{b}\|^2-2\,\mathbf{a}^\top\mathbf{b},$$

so for **unit vectors** $\|\mathbf{a}-\mathbf{b}\|^2=2-2\cos\theta$: ranking neighbours by cosine and by Euclidean distance is identical once the vectors are normalized. For $\mathbf{a}=(3,4)$ and $\mathbf{b}=(4,3)$ the squared distance is $2$ and $\cos\theta=24/25=0.96$; after normalization to $(0.6,0.8)$ and $(0.8,0.6)$ the squared distance is $0.08=2-2(0.96)$.

*Geometry and structure.* Nearest neighbours of a word's vector are semantically or syntactically related words, and **consistent offsets** can encode relations, so that $\mathbf{v}(\text{king})-\mathbf{v}(\text{man})+\mathbf{v}(\text{woman})$ lies close to $\mathbf{v}(\text{queen})$. Caveats: the analogy is evaluated by *nearest neighbour search excluding the three query words* (the raw result is often closest to $\mathbf{v}(\text{king})$ itself), and many relations are not linear. High cosine means *similar contexts*, which is not the same as synonymy: "hot" and "cold" appear in similar contexts and are close. In high dimensions distances concentrate (Module 1.1.5), and learned spaces can be **anisotropic** (vectors occupy a narrow cone, so all cosines are high), which is why centering or normalizing is common. Two-dimensional plots from PCA or $t$-SNE are useful for exploration but distort distances and cluster sizes and should not be used as evidence on their own.

### 5.1.5 Generalization, invariance and transferability

A good representation keeps **what the task needs** and discards **nuisance variation**.

- **Invariance:** $\phi(T\mathbf{x})=\phi(\mathbf{x})$ for a transformation $T$ (the object class does not change if the image is shifted; the sentiment of a review does not depend on capitalization). Pooling layers and data augmentation encourage it.
- **Equivariance:** $\phi(T\mathbf{x})=T'\phi(\mathbf{x})$ (a convolutional feature map shifts when the image shifts).
- **Generalization:** a compact representation reduces the effective complexity of the downstream model, so it needs less labelled data and overfits less (Module 1.1.4). *(Supplementary)* The information bottleneck formalizes this: keep $Z$ informative about the label $Y$ while compressing $X$, $\min\ I(X;Z)-\beta\,I(Z;Y)$.
- **Transferability:** features learned on a large data set are reused on another task, as in multi-task learning (Module 1.2.3) but sequentially:

| Strategy | What happens | When to use |
|:--|:--|:--|
| **Feature extraction / linear probe** | Freeze the pretrained encoder, train only a simple classifier on its outputs | Little labelled data; to measure representation quality |
| **Fine-tuning** | Continue training the encoder (usually with a small learning rate) on the target task | Enough target data; domain differs somewhat |
| **From scratch** | Random initialization | Very large target data set, very different domain |

Risks: **domain shift** (the target distribution differs from the pretraining data), **catastrophic forgetting** when fine-tuning, **negative transfer** (Module 1.2.3), and **propagation of bias**: associations in the pretraining data, such as stereotyped occupation and gender associations, are copied into the vectors and from there into every downstream use.

### 5.1.6 Evaluating representations

| Type | What is measured | Typical methods |
|:--|:--|:--|
| **Intrinsic** | Properties of the space itself | Correlation with human similarity judgements, analogy accuracy, clustering quality (purity, normalized mutual information), neighbour inspection |
| **Extrinsic (downstream)** | Usefulness for a real task | Accuracy or F1 of a classifier on the representation, retrieval recall@$k$, translation BLEU after plugging in the embeddings |
| **Probing** | Whether a property (part of speech, tense) can be read out | Train a simple classifier on frozen vectors |

*Rank correlation.* Human similarity ratings and model cosines are compared with **Spearman's** $\rho=1-\dfrac{6\sum_id_i^2}{n(n^2-1)}$, where $d_i$ is the difference between the two rank positions of pair $i$ (no ties). Ranks make the comparison independent of the scale of the scores.

**Pitfalls.** Good intrinsic scores do not guarantee good downstream results, and the reverse; results depend as much on hyperparameters (window size, dimension, training data) as on the algorithm; the evaluation data must not overlap with the pretraining data (leakage); results vary across random seeds, so report averages; and a single benchmark can hide bias and failure cases. The standard check is a **linear probe** on several tasks.

---

## 5.2 Learning Representations for Text

### 5.2.1 Tokenization and vocabulary

A text model first converts a string into a sequence of **tokens** (the units it will embed) and then into integer ids.

```text
"Don't panic!"  --normalize-->  "don't panic!"
                --split------>  ["don", "'", "t", "panic", "!"]
                --map ids---->  [4172, 9, 17, 3856, 28]
```

*Vocabulary.* The fixed list of $|V|$ tokens, together with **special tokens**: $\langle\text{PAD}\rangle$ (batching), $\langle\text{UNK}\rangle$ (unknown), $\langle\text{BOS}\rangle,\langle\text{EOS}\rangle$ (sequence boundaries), and in encoder models $\langle\text{CLS}\rangle,\langle\text{SEP}\rangle,\langle\text{MASK}\rangle$. A **type** is a distinct vocabulary entry and a **token** is one occurrence.

*Word frequencies are heavy-tailed (Zipf's law).* The $r$-th most frequent word has frequency roughly proportional to $1/r$: the tenth word is about ten times rarer than the first, the hundredth about a hundred times rarer. A few words cover most of the text, and a very long tail of words is seen only a few times, so any fixed word vocabulary will meet words it has never seen (the OOV problem).

| Granularity | Vocabulary size | Sequence length | OOV words | Remarks |
|:--|:--|:--|:--|:--|
| **Word** | Large (50,000+) | Short | Common | Meaning is clear but rare and inflected forms ("run, runs, running") are unrelated |
| **Character** | Tiny (100s) | Very long | None | Never OOV, but long sequences and little meaning per token |
| **Subword** (BPE, WordPiece, unigram LM) | Moderate (8,000 to 50,000) | Medium | Essentially none | Frequent words stay whole, rare words split into reusable pieces (Section 5.2.7) |

*Trade-off.* A larger vocabulary shortens sequences but enlarges the embedding table ($|V|d$ parameters) and the output softmax (cost $O(|V|d)$ per token, Module 4.1), and its rare entries receive few training examples.

### 5.2.2 Sparse representations: one-hot and bag-of-words

**One-hot.** A word is a vector of length $|V|$ with a single 1. Two different words always have dot product $0$ and cosine $0$, so "cat" is exactly as far from "dog" as from "tax": the representation contains **no notion of similarity**, and it is enormous (50,000 dimensions) and almost entirely zeros.

**Bag of words (BoW).** A document is the vector of word counts $\mathbf{x}\in\mathbb{N}^{|V|}$, the sum of its one-hot vectors. Word **order is discarded**, so "dog bites man" and "man bites dog" get identical vectors. **$n$-grams** (counts of consecutive word pairs, triples) recover local order, but the dimension grows roughly like $|V|^n$.

**TF-IDF.** Counts over-weight words that are frequent everywhere ("the"). TF-IDF reweights each term by how *distinctive* it is:

$$\text{tfidf}(t,d)=\text{tf}(t,d)\cdot\text{idf}(t),\qquad\text{idf}(t)=\ln\frac{N}{\text{df}(t)},$$

where $\text{tf}(t,d)$ is the count of term $t$ in document $d$, $N$ the number of documents and $\text{df}(t)$ the number of documents containing $t$. A word in every document has $\text{idf}=\ln1=0$ and is ignored; a word in one document out of $N$ gets the highest weight $\ln N$. Common variants are the smoothed idf $\ln\frac{1+N}{1+\text{df}}+1$ (used in libraries) and the sublinear tf $1+\ln\text{tf}$. Documents are then compared by cosine similarity (a worked example is Solved Question 1).

| Property | Consequence |
|:--|:--|
| Very high-dimensional and sparse | Fast with an inverted index (only documents sharing a term are touched) |
| Words are independent coordinates | **Vocabulary mismatch:** "car" and "automobile" never match; polysemy is not resolved |
| No learning required | Strong baseline for topic classification and search (BM25 is a refined version) |
| Interpretable | Each dimension is a word |

### 5.2.3 Dense word embeddings and contextual representations

**Distributional hypothesis.** Words that occur in similar contexts have similar meanings ("you shall know a word by the company it keeps"). Dense embeddings are built by turning co-occurrence statistics into low-dimensional vectors, either by *counting and factorizing* or by *predicting*.

**(a) Count-based: PMI and SVD.** Count how often each word $w$ occurs with each context $c$ (words within a window) in a matrix $X$. Raw counts are dominated by frequent contexts, so use the **pointwise mutual information**, which compares the observed co-occurrence with what independence would predict:

$$\text{PMI}(w,c)=\log\frac{p(w,c)}{p(w)\,p(c)},\qquad\text{PPMI}(w,c)=\max\big(0,\text{PMI}(w,c)\big).$$

($\text{PPMI}$ also replaces $-\infty$ for unseen pairs by $0$.) A truncated **singular value decomposition** $M\approx U_k\Sigma_kV_k^\top$ of the PPMI matrix gives dense vectors $U_k\Sigma_k^{1/2}$; by the Eckart–Young theorem this is the best rank-$k$ approximation of $M$ in the least-squares sense.

*Example.* Counts of four words with four context words (total $93$):

| | pet | drive | road | the |
|:--|:--|:--|:--|:--|
| cat | 8 | 0 | 1 | 10 |
| dog | 9 | 1 | 1 | 12 |
| car | 1 | 8 | 6 | 11 |
| truck | 0 | 9 | 7 | 9 |

The context "the" occurs with every word, so on raw counts the unrelated words cat and car look quite similar (cosine $0.648$), well below cat–dog ($0.997$) yet inflated purely by "the". PMI of (cat, the) is only $\ln\frac{10/93}{(19/93)(42/93)}=0.153$ against $0.777$ for (cat, pet), because "the" is so common that co-occurring with it is not informative. After PPMI the cosine of cat and car drops to $0$ while cat and dog stay at $\approx1.0$ and car and truck at $0.998$. In this toy case the matrix has two blocks, so a 2-dimensional SVD embedding separates the {cat, dog} and {car, truck} groups perfectly; real matrices are noisier and the vectors are not exactly orthogonal. (The signs of SVD vectors are arbitrary.)

```python
import numpy as np

words = ["cat", "dog", "car", "truck"]
X = np.array([[8, 0, 1, 10], [9, 1, 1, 12],
              [1, 8, 6, 11], [0, 9, 7, 9]], float)
P = X / X.sum()
pw, pc = P.sum(1, keepdims=True), P.sum(0, keepdims=True)
with np.errstate(divide="ignore"):
    pmi = np.log(P / (pw * pc))        # -inf where the count is 0
ppmi = np.where(pmi > 0, pmi, 0.0)     # keep positive PMI only
U, S, Vt = np.linalg.svd(ppmi)
E = U[:, :2] * np.sqrt(S[:2])          # 2-d word embeddings

def cos(a, b):
    return a @ b / np.linalg.norm(a) / np.linalg.norm(b)

print(round(cos(X[0], X[2]), 3))        # raw cat-car: 0.648
print(round(cos(ppmi[0], ppmi[2]), 3))  # PPMI: 0.0
print(round(cos(E[0], E[1]), 3))        # cat-dog emb: 1.0
```

**(b) Predictive: word2vec skip-gram.** Slide a window over the corpus. For a **center word** $c$ and a **context word** $o$ in its window, train the model to predict $o$ from $c$. Each word has two vectors: $\mathbf{v}_w$ (used when the word is the center) and $\mathbf{u}_w$ (used when it is a context). The softmax model is

$$p(o\mid c)=\frac{\exp(\mathbf{u}_o^\top\mathbf{v}_c)}{\sum_{w\in V}\exp(\mathbf{u}_w^\top\mathbf{v}_c)},\qquad L=-\log p(o\mid c).$$

Gradient: $\dfrac{\partial L}{\partial\mathbf{v}_c}=-\mathbf{u}_o+\sum_{w}p(w\mid c)\,\mathbf{u}_w$, i.e. *observed context vector minus expected context vector* (the same "observed minus expected" form as the CRF gradient in Module 2). The normalizer costs $O(|V|d)$ per training pair: for $|V|=100{,}000$ and $d=300$ that is $3\times10^7$ multiply-adds.

**Negative sampling (SGNS).** Replace the full softmax by a binary task: the true pair $(c,o)$ should score high and $k$ random "noise" words $n_1..n_k$ should score low:

$$L=-\log\sigma\big(\mathbf{u}_o^\top\mathbf{v}_c\big)-\sum_{i=1}^{k}\log\sigma\big(-\mathbf{u}_{n_i}^\top\mathbf{v}_c\big).$$

Noise words are drawn from the unigram distribution raised to the power $3/4$, $P_n(w)\propto f(w)^{3/4}$, which samples rare words more often than their frequency. The cost per pair falls to $O((k+1)d)$: for $k=5$ it is $6\cdot300=1800$ operations instead of $3\times10^7$.

*Gradients.* Using $\sigma'(x)=\sigma(x)(1-\sigma(x))$: $\dfrac{d}{dx}\big[-\log\sigma(x)\big]=\sigma(x)-1$ and $\dfrac{d}{dx}\big[-\log\sigma(-x)\big]=\sigma(x)$. With $x_o=\mathbf{u}_o^\top\mathbf{v}_c$ and $x_i=\mathbf{u}_{n_i}^\top\mathbf{v}_c$,

$$\frac{\partial L}{\partial\mathbf{v}_c}=\big(\sigma(x_o)-1\big)\mathbf{u}_o+\sum_i\sigma(x_i)\mathbf{u}_{n_i},\quad\frac{\partial L}{\partial\mathbf{u}_o}=\big(\sigma(x_o)-1\big)\mathbf{v}_c,\quad\frac{\partial L}{\partial\mathbf{u}_{n_i}}=\sigma(x_i)\,\mathbf{v}_c.$$

So $\mathbf{v}_c$ moves towards $\mathbf{u}_o$ and away from the noise vectors, and the context vectors move accordingly. A full numerical step is in the Worked Example.

*What SGNS computes.* Fix a pair $(w,c)$ with corpus counts $\#(w,c)$, $\#(w)$, $\#(c)$ and total $|D|$ and let $x=\mathbf{u}_c^\top\mathbf{v}_w$. Summed over the corpus, this pair contributes $\ell(x)=\#(w,c)\log\sigma(x)+k\dfrac{\#(w)\#(c)}{|D|}\log\sigma(-x)$ to the objective being maximized. Setting $\ell'(x)=\#(w,c)\big(1-\sigma(x)\big)-k\dfrac{\#(w)\#(c)}{|D|}\sigma(x)=0$ gives $e^x=\dfrac{\#(w,c)\,|D|}{k\,\#(w)\#(c)}$, i.e.

$$\mathbf{u}_c^\top\mathbf{v}_w=\text{PMI}(w,c)-\log k .$$

Skip-gram with negative sampling therefore **implicitly factorizes the PMI matrix** (shifted by $\log k$), which explains why count-based and predictive embeddings behave similarly. *(Supplementary)* GloVe fits the same kind of statistic explicitly, minimizing $\sum_{i,j}f(X_{ij})\big(\mathbf{w}_i^\top\tilde{\mathbf{w}}_j+b_i+\tilde b_j-\log X_{ij}\big)^2$. The **CBOW** variant predicts the center word from the average of its context vectors. After training, $\mathbf{v}_w$ (or the average of $\mathbf{v}_w$ and $\mathbf{u}_w$) is used as the word's embedding.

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

*Figure 3. Skip-gram with negative sampling. Only $k+2$ vectors are touched per training pair.*

| Aspect | Count-based (PPMI + SVD, GloVe) | Predictive (word2vec) |
|:--|:--|:--|
| Statistic | Global co-occurrence matrix | Local windows, streamed |
| Training | Matrix factorization or weighted regression | SGD over word pairs |
| Memory | Stores the matrix | Only the embedding tables |
| Result | Similar quality when tuned (as the PMI link shows) | Similar |

**Limits of static embeddings.** One vector per *word type*: "bank" (river) and "bank" (money) share a single vector that averages their uses, and the vector cannot depend on the sentence. Bias in the corpus is encoded in the geometry.

**Contextual representations.** A contextual model gives a token a vector that depends on the **whole sentence**. ELMo runs a bidirectional LSTM language model and combines its layers; BERT-style Transformers (Module 4.5) train with **masked language modelling**: hide about 15% of the tokens and predict them from the rest, $L=-\sum_{i\in\mathcal{M}}\log p(x_i\mid\mathbf{x}_{\setminus\mathcal{M}})$; GPT-style decoders train with next-token prediction. The pretrained network is then used as a feature extractor or fine-tuned (Section 5.1.5).

| Aspect | Static (word2vec, GloVe) | Contextual (ELMo, BERT, GPT) |
|:--|:--|:--|
| Vector per word | One, fixed | One per occurrence, depends on the sentence |
| Polysemy | Mixed into one vector | Resolved by context |
| Cost at use time | Table lookup | Run a deep network over the sentence |
| Pretraining objective | Predict context words | Language modelling or masked prediction |
| Typical use | Light-weight features, initialization | State of the art for most NLP tasks |

### 5.2.4 Sentence and document representations

A sentence or document needs **one** vector. Options:

| Method | Vector | Strength | Weakness |
|:--|:--|:--|:--|
| **Mean pooling** of word vectors | $\frac1T\sum_t\mathbf{v}_{w_t}$ | Simple, fast, good baseline | **Ignores order and structure** |
| TF-IDF weighted mean | $\sum_t\text{idf}(w_t)\mathbf{v}_{w_t}$ normalized | Downweights uninformative words | Still order-free |
| Max pooling | Element-wise maximum | Keeps strongest features | Loses counts |
| Sequence encoder state | Last or concatenated states of a (Bi)LSTM, or a Transformer's $\langle\text{CLS}\rangle$ vector | Uses order and context | Needs training; untuned vectors are poor for similarity |
| Contrastively trained sentence encoder *(Supplementary)* | e.g. a Siamese Transformer trained so that cosine similarity of paraphrases is high | Best for similarity and retrieval | Needs paired training data |

*Order loss in mean pooling.* With $\mathbf{v}(\text{dog})=(1,0)$, $\mathbf{v}(\text{bites})=(0,1)$, $\mathbf{v}(\text{man})=(1,1)$, both "dog bites man" and "man bites dog" average to $(0.667,0.667)$, although they mean opposite things. For long documents the text is usually split into chunks, each encoded separately and then combined (or a hierarchical encoder is used), because Transformer cost grows quadratically with length (Module 4.5).

### 5.2.5 Contextualization with sequence models and Transformers

- **Bidirectional recurrent model:** the state at position $t$ is $[\overrightarrow{h}_t;\overleftarrow{h}_t]$, a summary of everything to the left and to the right (Module 3.4), so it depends on the whole sentence.
- **Transformer self-attention** (Module 4.5): the new vector of token $i$ is a weighted average of the (projected) vectors of all tokens, $\mathbf{h}_i=\sum_j\alpha_{ij}\mathbf{v}_j$. Stacking layers lets the representation mix more and more context; lower layers tend to capture local and syntactic information and higher layers more semantic information *(Supplementary)*.

*A numerical illustration.* Give "bank" the static vector $(1,1)$, "river" $(0,2)$ and "money" $(2,0)$. One scaled dot-product self-attention step over a two-token phrase uses scores $X X^\top/\sqrt2$. In "river bank" the scores of "bank" with (river, bank) are $(2,2)/\sqrt2$, so its attention weights are $(0.5,0.5)$ and its new vector is $0.5(0,2)+0.5(1,1)=(0.5,1.5)$. In "money bank" the same computation gives $(1.5,0.5)$. The static vector $(1,1)$ has cosine $0.707$ to both "river" and "money"; the contextual vectors have cosine $0.949$ to the right context word and $0.316$ to the wrong one: **the same word receives different vectors in different sentences**.

```python
import numpy as np

def contextual(ctx, word):
    X = np.array([ctx, word])           # tiny two-token "sentence"
    S = X @ X.T / np.sqrt(X.shape[1])   # scaled dot-product scores
    A = np.exp(S - S.max(1, keepdims=True))
    A /= A.sum(1, keepdims=True)        # softmax over the tokens
    return (A @ X)[1]                   # 2nd token vector

bank = np.array([1., 1.])
river, money = np.array([0., 2.]), np.array([2., 0.])
print(contextual(river, bank))          # [0.5 1.5]
print(contextual(money, bank))          # [1.5 0.5]
```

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

*Figure 4. From text to representations. The encoder is pretrained once on a large corpus and reused.*

### 5.2.6 Semantic similarity and retrieval

**Semantic similarity** of two texts is scored by the cosine between their vectors. **Retrieval** returns the documents most similar to a query:

1. **Indexing (offline):** encode every document into a vector.
2. **Query:** encode the query with the same encoder.
3. **Search:** rank documents by cosine similarity. Exact search costs $O(N d)$ per query for $N$ documents; *(Supplementary)* approximate nearest-neighbour indexes (graph-based or clustering-based) make this sublinear.
4. *(Supplementary)* **Rerank** the top candidates with a more expensive model (Module 8.3).

A dense retriever is typically trained with the contrastive loss of Section 5.1.3, using the relevant document as the positive and other documents in the batch as negatives.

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

### 5.2.7 OOV words, rare tokens and subword representations

*Problem.* A word-level model replaces unseen words by $\langle\text{UNK}\rangle$, losing information (names, new terms, typos, inflected forms such as "unfriendliest"). Characters avoid it but make sequences long. **Subword** methods split words into frequent pieces.

**Byte-pair encoding (BPE).** Start with each word as a sequence of characters plus an end-of-word marker $\langle/w\rangle$, then repeatedly **merge the most frequent adjacent pair** into a new symbol. Training corpus word counts: low (5), lower (2), newest (6), widest (3).

| Step | Most frequent pair (count) | New symbol | Words after the merge |
|:--|:--|:--|:--|
| 0 | – | – | l o w $\langle/w\rangle$; l o w e r $\langle/w\rangle$; n e w e s t $\langle/w\rangle$; w i d e s t $\langle/w\rangle$ |
| 1 | (e, s) (9) | es | … n e w **es** t …; … w i d **es** t … |
| 2 | (es, t) (9) | est | … n e w **est** $\langle/w\rangle$; … w i d **est** $\langle/w\rangle$ |
| 3 | (est, $\langle/w\rangle$) (9) | est$\langle/w\rangle$ | n e w **est$\langle/w\rangle$**; w i d **est$\langle/w\rangle$** |
| 4 | (l, o) (7) | lo | **lo** w $\langle/w\rangle$; **lo** w e r $\langle/w\rangle$ |
| 5 | (lo, w) (7) | low | **low** $\langle/w\rangle$; **low** e r $\langle/w\rangle$ |

(At step 1 three pairs tie at 9; ties are broken arbitrarily, and any order gives the same symbol est$\langle/w\rangle$ after step 3.) The list of merges is the tokenizer. To tokenize a new word, apply the merges **in the order learned**: the unseen word "lowest" becomes l o w e s t $\langle/w\rangle$, then (e,s), (es,t), (est,$\langle/w\rangle$), (l,o), (lo,w), giving **["low", "est$\langle/w\rangle$"]**, two known pieces. "newest" gives [n, e, w, est$\langle/w\rangle$] and "lower" gives [low, e, r, $\langle/w\rangle$]. A final vocabulary size is chosen by the number of merges.

```python
from collections import Counter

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
    for pair in merges:                  # apply in learned order
        s = merge_pair(pair, {" ".join(s): 1}).popitem()[0].split()
    return s

vocab = {"l o w </w>": 5, "l o w e r </w>": 2,
         "n e w e s t </w>": 6, "w i d e s t </w>": 3}
merges = []
for _ in range(5):
    pairs = get_pairs(vocab)
    best = max(pairs, key=pairs.get)     # ties: first found
    merges.append(best)
    vocab = merge_pair(best, vocab)
print(merges)  # 5 merges, see trace
print(segment("lowest", merges))         # ['low', 'est</w>']
```

*Cost:* each merge scans the (word-frequency) vocabulary, so training is $O(\text{merges}\times\text{unique words})$ in this simple form. *(Supplementary)* **WordPiece** chooses merges by likelihood gain and marks continuation pieces ("##est"); the **unigram language model** tokenizer starts from a large candidate set and prunes it. All avoid $\langle\text{UNK}\rangle$.

**fastText: character $n$-gram embeddings.** Represent a word as the **sum of the vectors of its character $n$-grams** plus the whole word, with boundary markers. For "where" with $n=3$: $\langle$wh, whe, her, ere, re$\rangle$ (5 trigrams) and the word $\langle$where$\rangle$. Words that share morphology ("walk", "walking", "walked") share $n$-grams and hence parts of their vectors, and an **unseen word still gets a vector** from its $n$-grams, which helps rare and morphologically rich languages. Cost: more parameters (hashed to a fixed table in practice).

### 5.2.8 How text representations support translation, conversation and retrieval

```mermaid
flowchart LR
    T["Text"] --> TK["Subword tokenizer"]
    TK --> EM["Embeddings"]
    EM --> EN["Contextual encoder"]
    EN --> TR["Translation<br/>encoder-decoder with attention"]
    EN --> CV["Conversation<br/>encode history, generate reply"]
    EN --> IR["Retrieval<br/>query and document vectors"]
```

*Figure 5. One shared pipeline of tokenization, embeddings and a contextual encoder serves different task heads.*

| Task | Role of the representation | Where it connects |
|:--|:--|:--|
| **Machine translation** | Subword embeddings let rare names and inflected words be handled; the encoder's contextual vectors are what attention looks at; a shared or aligned vocabulary helps related languages | Modules 3.2, 3.3, 4.5 |
| **Conversation modelling** | Dialogue history is encoded into contextual vectors that condition the response; pretrained embeddings supply world knowledge; copying handles names; sentence vectors can also *retrieve* a stored reply | Modules 4.1, 4.4 |
| **Information retrieval** | Query and documents are embedded in one space and ranked by similarity, matching meaning rather than exact words; combined with sparse methods for exact terms | Section 5.2.6, Module 8.3 |

---

## Worked Example

**Problem.** Train word embeddings with skip-gram and negative sampling for one training pair. The center word is "cat" with vector $\mathbf{v}=(0.5,-0.3)$. The true context word "purrs" has output vector $\mathbf{u}_o=(0.4,0.6)$. Two noise words ($k=2$) have output vectors $\mathbf{u}_{n_1}=(-0.2,0.5)$ ("tax") and $\mathbf{u}_{n_2}=(0.7,-0.1)$ ("run").

(a) Compute the scores and the loss. (b) Derive and compute the gradients with respect to all four vectors. (c) Verify the gradient of $\mathbf{v}$ numerically. (d) Apply one update with learning rate $\eta=0.5$ and recompute the loss and scores. (e) Compare the cost with a full-softmax update for $|V|=100{,}000$, $d=300$.

**Approach.** The loss is $L=-\log\sigma(\mathbf{u}_o^\top\mathbf{v})-\sum_i\log\sigma(-\mathbf{u}_{n_i}^\top\mathbf{v})$. Evaluate the three scores, push them through the sigmoid and apply the gradient formulas of Section 5.2.3.

**(a) Scores and loss.**

- Positive: $x_o=\mathbf{u}_o^\top\mathbf{v}=0.4(0.5)+0.6(-0.3)=0.20-0.18=0.02$, so $\sigma(x_o)=0.5050$.
- Noise 1: $x_1=(-0.2)(0.5)+0.5(-0.3)=-0.10-0.15=-0.25$, so $\sigma(x_1)=0.4378$.
- Noise 2: $x_2=0.7(0.5)+(-0.1)(-0.3)=0.35+0.03=0.38$, so $\sigma(x_2)=0.5939$.

$L=-\ln0.5050-\ln\sigma(0.25)-\ln\sigma(-0.38)=-\ln0.5050-\ln(1-0.4378)-\ln(1-0.5939)=0.6832+0.5760+0.9010=\mathbf{2.1602}$.

The loss is high because the model currently gives the true context almost the same score as the noise.

**(b) Gradients.**

$$\frac{\partial L}{\partial\mathbf{v}}=\big(\sigma(x_o)-1\big)\mathbf{u}_o+\sigma(x_1)\mathbf{u}_{n_1}+\sigma(x_2)\mathbf{u}_{n_2}.$$

- $(0.5050-1)(0.4,0.6)=(-0.1980,\ -0.2970)$
- $0.4378(-0.2,0.5)=(-0.0876,\ 0.2189)$
- $0.5939(0.7,-0.1)=(0.4157,\ -0.0594)$

Sum: $\partial L/\partial\mathbf{v}=(0.1301,\ -0.1375)$. For the output vectors:

- $\partial L/\partial\mathbf{u}_o=(\sigma(x_o)-1)\mathbf{v}=-0.4950(0.5,-0.3)=(-0.2475,\ 0.1485)$
- $\partial L/\partial\mathbf{u}_{n_1}=0.4378(0.5,-0.3)=(0.2189,\ -0.1313)$
- $\partial L/\partial\mathbf{u}_{n_2}=0.5939(0.5,-0.3)=(0.2969,\ -0.1782)$

**(c) Numerical check.** Central differences of $L$ in each coordinate of $\mathbf{v}$ (step $10^{-6}$) give $(0.1301,\ -0.1375)$, which agrees; the same holds for $\mathbf{u}_o$, $(-0.2475,\ 0.1485)$.

**(d) Update ($\eta=0.5$).**

- $\mathbf{v}\leftarrow(0.5,-0.3)-0.5(0.1301,-0.1375)=(0.4349,\ -0.2313)$
- $\mathbf{u}_o\leftarrow(0.4,0.6)-0.5(-0.2475,0.1485)=(0.5238,\ 0.5257)$
- $\mathbf{u}_{n_1}\leftarrow(-0.2,0.5)-0.5(0.2189,-0.1313)=(-0.3095,\ 0.5657)$
- $\mathbf{u}_{n_2}\leftarrow(0.7,-0.1)-0.5(0.2969,-0.1782)=(0.5515,\ -0.0109)$

New scores: $x_o=0.106$ (up from $0.02$), $x_1=-0.265$ and $x_2=0.242$ (down from $0.38$). The new loss is $\mathbf{2.0323}<2.1602$. The vector of "cat" has moved towards the context word "purrs" and away from the noise words, and the context vectors have moved accordingly, which is exactly the behaviour that places words with shared contexts close together.

**(e) Cost.** Negative sampling touches $k+2=4$ vectors of size $d$ and does $(k+1)d=3\cdot300=900$ multiply-adds for the scores; a full softmax needs $|V|d=100{,}000\cdot300=3\times10^7$ for the normalizer and updates all $|V|$ output vectors, about **33,000 times** more work per training pair for $k=2$.

```python
import numpy as np
sig = lambda z: 1 / (1 + np.exp(-z))

v = np.array([0.5, -0.3])                  # center vector
uo = np.array([0.4, 0.6])                  # positive context vector
un = np.array([[-0.2, 0.5], [0.7, -0.1]])  # k = 2 negatives

def loss(v, uo, un):
    return -np.log(sig(uo @ v)) - np.log(sig(-un @ v)).sum()

so, sn = sig(uo @ v), sig(un @ v)
g_v = (so - 1) * uo + sn @ un
g_uo = (so - 1) * v
g_un = np.outer(sn, v)
h = 1e-6
fd = [(loss(v + d, uo, un) - loss(v - d, uo, un)) / (2 * h)
      for d in np.eye(2) * h]
print(round(loss(v, uo, un), 4))           # 2.1602
print(g_v.round(4), np.round(fd, 4))       # [ 0.1301 -0.1375] same
eta = 0.5
v2, uo2, un2 = v - eta * g_v, uo - eta * g_uo, un - eta * g_un
print(round(loss(v2, uo2, un2), 4))        # 2.0323
```

---

## Common Mistakes

> **Watch Out:** Do not confuse the similarity measures or read too much into them. A raw dot product grows with vector length, so compare directions with cosine similarity (or normalize first, after which cosine and Euclidean ranking agree). One-hot vectors are *orthogonal* (cosine $0$), which means "no similarity information at all", not "very different". And a high cosine between embeddings means similar *contexts*, which is not synonymy: antonyms such as "hot" and "cold" are close.

> **Watch Out:** In skip-gram each word has **two** vectors ($\mathbf{v}$ as center, $\mathbf{u}$ as context), the negative-sampling loss is a set of *binary* problems and does **not** define a probability distribution over the vocabulary, and negatives are drawn from $f(w)^{3/4}$, not uniformly. In TF-IDF, a word present in every document has $\text{idf}=\ln1=0$ and contributes nothing, and cosine similarity uses the TF-IDF vectors, not raw counts. The BPE merge list must be learned on the **training** text and applied in the learned order, and a pooled (averaged) sentence vector cannot distinguish "dog bites man" from "man bites dog".

> **Watch Out:** A good score on an intrinsic test (word similarity, analogies) does not guarantee good downstream performance, and an analogy such as king $-$ man $+$ woman only works when the query words themselves are excluded from the nearest-neighbour search. Static embeddings give "bank" one vector regardless of the sentence; contextual embeddings give one vector per occurrence, so they must be computed by running the encoder over the whole sentence rather than looked up in a table.

---

## Solved Practice Questions

**Question 1 (TF-IDF and cosine retrieval).** Documents: $D_1$ = "the cat sat on the mat", $D_2$ = "the dog sat on the log", $D_3$ = "the cat chased the dog". Use $\text{idf}(t)=\ln(N/\text{df}(t))$. Rank the documents for the query "cat chased" by cosine similarity of TF-IDF vectors, and compare with ranking by raw word counts.

*Solution.* $N=3$. Document frequencies: the 3, cat 2, sat 2, on 2, dog 2, mat 1, log 1, chased 1. So $\text{idf}$: the $=\ln1=0$; cat, sat, on, dog $=\ln1.5=0.4055$; mat, log, chased $=\ln3=1.0986$.

- Query: cat $0.4055$, chased $1.0986$; $\|q\|=\sqrt{0.1644+1.2069}=1.1710$.
- $D_1$: the $2\cdot0=0$, cat $0.4055$, sat $0.4055$, on $0.4055$, mat $1.0986$; $\|D_1\|=\sqrt{3(0.1644)+1.2069}=1.3039$; $q\cdot D_1=0.4055^2=0.1644$; cosine $=0.1644/(1.1710\cdot1.3039)=\mathbf{0.108}$.
- $D_2$: no term in common with the query, cosine $=\mathbf{0}$.
- $D_3$: cat $0.4055$, chased $1.0986$, dog $0.4055$, the $0$; $\|D_3\|=\sqrt{0.1644+1.2069+0.1644}=1.2393$; $q\cdot D_3=0.1644+1.2069=1.3713$; cosine $=1.3713/(1.1710\cdot1.2393)=\mathbf{0.945}$.

Ranking: $D_3>D_1>D_2$. With raw counts the cosines are $0.534$ ($D_3$), $0.25$ ($D_1$) and $0$ ($D_2$): the same order, but "the" inflates $D_1$ and $D_3$; the idf weights remove it and make the rare term "chased" count much more than the common term "cat". Limitation: a query "feline pursued" would score $0$ on every document, because sparse vectors only match identical words.

**Question 2 (contrastive loss and temperature).** An anchor has cosine similarity $0.8$ to its positive and $0.1,\ 0.3,\ -0.2$ to three negatives. Compute the InfoNCE loss for $\tau=1$, $0.5$ and $0.1$, and interpret.

*Solution.* The logits are $s/\tau$ and the loss is $-\log\operatorname{softmax}(\cdot)_{\text{positive}}$.

- $\tau=1$: logits $(0.8,0.1,0.3,-0.2)$; $e^{(\cdot)}=(2.226,\ 1.105,\ 1.350,\ 0.819)$ with sum $5.500$; $p_{+}=0.4047$; $\mathcal{L}=-\ln0.4047=\mathbf{0.905}$.
- $\tau=0.5$: logits $(1.6,0.2,0.6,-0.4)$; $e^{(\cdot)}=(4.953,\ 1.221,\ 1.822,\ 0.670)$, sum $8.666$; $p_{+}=0.5715$; $\mathcal{L}=\mathbf{0.560}$.
- $\tau=0.1$: logits $(8,1,3,-2)$; $e^{(\cdot)}=(2981,\ 2.718,\ 20.09,\ 0.135)$, sum $3003.9$; $p_{+}=0.9924$; $\mathcal{L}=\mathbf{0.0077}$.

For comparison a model that cannot discriminate scores $\log4=1.386$. A smaller temperature magnifies the gaps between similarities, so the same similarities look more decisive and the loss falls; it also makes the loss dominated by the *hardest* negatives (here the one with $0.3$), which is why $\tau$ is an important hyperparameter. The loss is only small when the positive's similarity is clearly larger than every negative's.

**Question 3 (PCA as a representation).** The centered data points are $(2,1),(1,2),(-1,-2),(-2,-1)$. (a) Compute the covariance matrix and its eigen-decomposition. (b) Give the one-dimensional representation of each point and the proportion of variance it keeps. (c) Compute the reconstruction error and check it against the eigenvalues.

*Solution.* (a) $\sum_i\mathbf{x}_i\mathbf{x}_i^\top=\begin{bmatrix}10&8\\8&10\end{bmatrix}$, so with $n-1=3$, $C=\begin{bmatrix}3.333&2.667\\2.667&3.333\end{bmatrix}$. The eigenvalues satisfy $\lambda=3.333\pm2.667$, i.e. $\lambda_1=6$ with eigenvector $\mathbf{w}_1=(1,1)/\sqrt2$ and $\lambda_2=0.667$ with $\mathbf{w}_2=(1,-1)/\sqrt2$.

(b) The scores on the first component $z=\mathbf{w}_1^\top\mathbf{x}$ are $3/\sqrt2=2.121,\ 2.121,\ -2.121,\ -2.121$. The proportion of variance kept is $6/(6+0.667)=\mathbf{0.90}$. The four points collapse onto two values: the representation separates $\{(2,1),(1,2)\}$ from $\{(-1,-2),(-2,-1)\}$ and ignores the small difference between points inside each group.

(c) The reconstruction of each point is $z\,\mathbf{w}_1$, e.g. $(2,1)\to(1.5,1.5)$. The residuals along $\mathbf{w}_2$ are $\pm0.707$, so the squared error is $4\cdot0.5=\mathbf{2.0}$, which equals $(n-1)\lambda_2=3(0.667)=2.0$, the sum of the discarded eigenvalues times $(n-1)$, as derived in Section 5.1.3.

---

## Unsolved Practice Set

**Question 1.** In skip-gram with negative sampling, the center vector is $\mathbf{v}=(1,0)$, the positive context vector is $\mathbf{u}_o=(0.5,0.5)$ and a single noise word ($k=1$) has $\mathbf{u}_n=(-0.5,1)$. (a) Compute the loss. (b) Derive the gradients with respect to $\mathbf{v}$, $\mathbf{u}_o$ and $\mathbf{u}_n$ and evaluate them. (c) Perform one update with $\eta=1$ and compute the new loss. (d) For $|V|=200{,}000$, $d=300$ and $k=10$, compare the cost of one negative-sampling update with one full-softmax update. (e) Prove that the optimum of the SGNS objective for a pair $(w,c)$ satisfies $\mathbf{u}_c^\top\mathbf{v}_w=\text{PMI}(w,c)-\log k$ and state what this means.

**Question 2.** A training corpus has these word counts, written with an end-of-word marker: "hug" (4), "pug" (3), "pun" (2), "bun" (3). (a) Run byte-pair encoding for four merges, listing the pair counts at each step, and give the final segmentation of each training word. (b) Segment the unseen words "hugs" and "bug" with your merge list and explain what happens to a character that was never seen. (c) List the character 3-grams (with boundary markers) that fastText would use for the word "unhappy" and explain how an unseen word obtains a vector. (d) Compare word-level, character-level and subword vocabularies for a morphologically rich language.

**Question 3.** (a) A word-similarity benchmark has five word pairs with human ratings $(8.5,\ 6.0,\ 7.0,\ 2.0,\ 4.5)$ and your embedding's cosines are $(0.71,\ 0.62,\ 0.35,\ 0.05,\ 0.40)$. Compute Spearman's rank correlation. (b) With the embeddings $\mathbf{a}=(1,2)$ (for "paris"), $\mathbf{b}=(2,1)$ (for "france") and $\mathbf{c}=(3,4)$ (for "rome"), compute $\mathbf{a}-\mathbf{b}+\mathbf{c}$ and state what analogy is being tested and why the query words must be excluded from the answer. (c) A search engine must match the query "cheap flights" with a page about "inexpensive airfare". Compare a TF-IDF system, a dense bi-encoder and a hybrid design: explain which succeeds, what each costs, and how a contrastive loss with in-batch negatives would train the dense encoder. (d) Explain, with an example, why mean-pooled static embeddings and a contextual Transformer encoder would give different results for a sentence containing a polysemous word, and what a linear probe would reveal about each.

---

## One-Page Revision Sheet

### Foundations (5.1)

| Item | Key fact |
|:--|:--|
| Representation | $\phi:\mathcal{X}\to\mathbb{R}^d$ that makes the task easier |
| Feature engineering vs learned | Hand-designed, interpretable, little data vs learned from data, adaptive, needs data and compute |
| Local vs distributed | One-hot $\vert V\vert $ dims, orthogonal vs dense; $d$ binary features distinguish $2^d$ items |
| Embedding layer | $\mathbf{v}_i=\mathbf{e}_i^\top E$ = row lookup; $\vert V\vert d$ parameters |
| Objectives | Supervised, reconstruction, predictive (self-supervised), contrastive, generative |
| PCA | Maximize $\mathbf{w}^\top C\mathbf{w}$ s.t. $\Vert \mathbf{w}\Vert =1\Rightarrow C\mathbf{w}=\lambda\mathbf{w}$; max variance = min reconstruction error; error $=(n-1)\sum$ discarded $\lambda$ |
| InfoNCE | $-\log\dfrac{e^{s(a,p)/\tau}}{\sum_je^{s(a,x_j)/\tau}}$; chance level $\log N$; small $\tau$ stresses hard negatives |
| Similarity | Cosine compares direction; for unit vectors $\Vert \mathbf{a}-\mathbf{b}\Vert ^2=2-2\cos\theta$ |
| Geometry | Neighbours and offsets carry meaning; cosine $\ne$ synonymy; anisotropy; 2-D plots distort |
| Invariance / equivariance | $\phi(T\mathbf{x})=\phi(\mathbf{x})$ / $=T'\phi(\mathbf{x})$ |
| Transfer | Linear probe (frozen), fine-tune, scratch; risks: domain shift, forgetting, negative transfer, bias |
| Evaluation | Intrinsic (Spearman $\rho=1-\frac{6\sum d^2}{n(n^2-1)}$, analogies, clustering), extrinsic (downstream, retrieval recall@$k$), probing |

### Text representations (5.2)

| Item | Key fact |
|:--|:--|
| Tokenization | Normalize, split, map to ids; special tokens PAD, UNK, BOS, EOS, CLS, SEP, MASK; Zipf: frequency $\propto1/\text{rank}$ |
| Granularity | Word (short, OOV), character (long, no OOV), subword (balanced) |
| Vocabulary size | Large $\vert V\vert $: shorter sequences but $\vert V\vert d$ parameters and $O(\vert V\vert d)$ softmax cost |
| Sparse | One-hot (cosine 0 between words); BoW (loses order); TF-IDF $=\text{tf}\cdot\ln(N/\text{df})$ (idf $=0$ if in every document) |
| PPMI + SVD | $\text{PMI}=\log\frac{p(w,c)}{p(w)p(c)}$, PPMI $=\max(0,\text{PMI})$, embeddings $U_k\Sigma_k^{1/2}$ |
| Skip-gram (full softmax) | $p(o\mid c)=\frac{e^{\mathbf{u}_o^\top\mathbf{v}_c}}{\sum_we^{\mathbf{u}_w^\top\mathbf{v}_c}}$, cost $O(\vert V\vert d)$; gradient = observed minus expected context vector |
| SGNS | $L=-\log\sigma(\mathbf{u}_o^\top\mathbf{v}_c)-\sum_{i=1}^k\log\sigma(-\mathbf{u}_{n_i}^\top\mathbf{v}_c)$; noise $\propto f^{3/4}$; cost $O((k+1)d)$ |
| SGNS gradients | $\partial L/\partial\mathbf{v}_c=(\sigma(x_o)-1)\mathbf{u}_o+\sum_i\sigma(x_i)\mathbf{u}_{n_i}$; $\partial L/\partial\mathbf{u}_o=(\sigma(x_o)-1)\mathbf{v}_c$; $\partial L/\partial\mathbf{u}_{n_i}=\sigma(x_i)\mathbf{v}_c$ |
| SGNS = PMI factorization | Optimum $\mathbf{u}_c^\top\mathbf{v}_w=\text{PMI}(w,c)-\log k$ |
| Static vs contextual | One vector per type vs per occurrence; contextual from LM or masked-LM pretraining (BERT, ELMo, GPT) |
| Sentence vectors | Mean pooling (fast, order-blind), weighted mean, $\langle\text{CLS}\rangle$, contrastively trained sentence encoders |
| Contextualization | BiLSTM states $[\overrightarrow{h};\overleftarrow{h}]$; self-attention $\mathbf{h}_i=\sum_j\alpha_{ij}\mathbf{v}_j$ |
| Retrieval | Embed documents offline, embed query, rank by cosine; $O(Nd)$ exact; dense trained with InfoNCE |
| BPE | Merge the most frequent adjacent pair repeatedly; tokenize by applying merges in learned order; unseen words split into known pieces |
| fastText | Word vector $=$ sum of character $n$-gram vectors; works for unseen words |

### Sparse versus dense

| | Sparse | Dense |
|:--|:--|:--|
| Dimension | $\vert V\vert $ | 100 to 1024 |
| Synonyms | Not matched | Matched |
| Exact terms and names | Excellent | Weaker |
| Training | None | Required |
| Interpretability | High | Low |

### Exam decision rules

- Compare directions, not lengths: use cosine, or normalize and use Euclidean distance.
- Need exact keyword matching: TF-IDF/BM25; need paraphrase matching: dense; need both: hybrid.
- Rare or unseen words: subword tokenization or character $n$-grams, not $\langle\text{UNK}\rangle$.
- Polysemy or sentence-dependent meaning: contextual encoder; very small resources: static embeddings or TF-IDF.
- Word order matters: avoid mean pooling; use a sequence encoder.
- Large vocabulary softmax is too slow: negative sampling (word2vec) or sampled softmax.
- Judge a representation by downstream or probing performance, not intrinsic benchmarks alone.
