# Recent Topics and Application Areas

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** The models in this course (sequence taggers, encoder-decoders, attention, Transformers, embeddings, clustering) are tools, and this module shows what they are used for. Reading text, translating, answering, summarizing, searching and analysing DNA or proteins all reduce to the same few questions: how do we turn raw sequences into good numeric representations, how do we predict a label, a sequence or a ranking from them, and how do we honestly measure whether the prediction is any good.

---

## 8.1 Natural Language Processing

```mermaid
flowchart LR
    T["Raw text"] --> TK["Tokenization<br/>BPE subwords"]
    TK --> R["Representation<br/>embeddings +<br/>Transformer encoder"]
    R --> A["Sequence labelling<br/>NER, POS"]
    R --> B["Encoder-decoder<br/>translation, summaries,<br/>dialogue"]
    R --> C["Matching and ranking<br/>retrieval, QA"]
```

*Figure 1. Most NLP applications share one pipeline (tokens to learned representation) and differ only in the output head: a tag per token, a generated sequence, or a relevance score.*

### 8.1.1 Sequence labelling and structured prediction

**Sequence labelling** assigns one label to every token of an input sequence $\mathbf{x}=(x_1,\dots,x_T)$, giving output $\mathbf{y}=(y_1,\dots,y_T)$. Typical tasks: **part-of-speech (POS) tagging**, **named-entity recognition (NER)** and chunking. The labels are *not independent* (a verb tag is unlikely to follow another verb tag; an `I-PER` tag cannot follow `O`), so this is **structured prediction**: we want the best *whole sequence*, not the best tag at each position separately.

**BIO encoding.** Entities spanning several tokens are encoded with **B**egin, **I**nside and **O**utside tags:

| Token | Sundar | Pichai | works | at | Google | in | Mountain | View |
|---|---|---|---|---|---|---|---|---|
| Tag | B-PER | I-PER | O | O | B-ORG | O | B-LOC | I-LOC |

**Models** (all build on earlier modules):

| Model | Idea | Structure handled |
|---|---|---|
| **HMM** (Module 2) | generative, $p(\mathbf{x},\mathbf{y})=\prod_tp(y_t\mid y_{t-1})p(x_t\mid y_t)$ | transitions between tags |
| **Linear-chain CRF** (Module 2) | discriminative $p(\mathbf{y}\mid\mathbf{x})=\frac1{Z(\mathbf{x})}\exp\sum_t\big(\mathbf{w}^\top\mathbf{f}(y_{t-1},y_t,\mathbf{x},t)\big)$ | arbitrary overlapping features, global normalization |
| **BiLSTM-CRF** | a bidirectional LSTM (Module 3) computes a context-aware feature vector per token; a CRF layer scores tag transitions | learned features plus a valid tag sequence |
| **Transformer + CRF/softmax** | contextual embeddings (Section 8.1.5) feed a tag classifier | long-range context |

**Decoding.** Given learned scores, the best sequence is found exactly by the **Viterbi algorithm** in $O(TL^2)$ time for $L$ labels (Module 2). A per-token softmax with independent argmax is $O(TL)$ but can produce illegal sequences such as `O I-PER`.

**Evaluation.** Token accuracy is misleading because most tokens are `O`. NER is scored at **entity level**: a predicted entity is correct only if its span *and* type exactly match a gold entity.

$$P=\frac{TP}{TP+FP},\quad R=\frac{TP}{TP+FN},\quad F_1=\frac{2PR}{P+R}.$$

For the sentence above, suppose the model predicts `B-LOC O` for "Mountain View" (the span is truncated). Gold has 3 entities, prediction has 3, and only PER and ORG match: $TP=2,FP=1,FN=1$, so $P=R=F_1=2/3$, while token accuracy is $7/8=0.875$. Section 8.1.7 reproduces this in code.

### 8.1.2 Machine translation with encoder-decoder and attention

**Task.** Map a source sentence $\mathbf{x}$ to a target sentence $\mathbf{y}$ in another language by modelling

$$p(\mathbf{y}\mid\mathbf{x})=\prod_{t=1}^{T'}p\big(y_t\mid y_{<t},\mathbf{x}\big).$$

- **Encoder-decoder** (Module 3): an encoder reads $\mathbf{x}$ into hidden states $\mathbf{h}_1..\mathbf{h}_S$; a decoder generates $\mathbf{y}$ one token at a time.
- **Attention** (Module 3): at output step $t$ the decoder computes alignment scores $e_{ti}$ against every source state, weights $\alpha_{ti}=\operatorname{softmax}_i(e_{ti})$, and uses the context $\mathbf{c}_t=\sum_i\alpha_{ti}\mathbf{h}_i$. The weights act as a soft word alignment (source words that matter for the current target word), removing the fixed-vector bottleneck that hurt long sentences.
- **Transformer** (Module 4) replaces recurrence with self-attention and cross-attention, enabling parallel training.
- **Training:** cross-entropy with teacher forcing; **inference:** beam search (Module 4) with length normalization.
- **Open vocabulary:** subword tokenization (BPE, Module 5) lets the model write unseen words.

**BLEU (evaluation).** BLEU compares a candidate translation with one or more references through **clipped (modified) $n$-gram precision**:

$$p_n=\frac{\sum_{g\in\text{cand}}\min\big(\text{count}_{\text{cand}}(g),\ \text{count}_{\text{ref}}(g)\big)}{\sum_{g\in\text{cand}}\text{count}_{\text{cand}}(g)},\qquad \text{BLEU}=\text{BP}\cdot\exp\Big(\sum_{n=1}^{N}w_n\log p_n\Big),$$

where $g$ ranges over $n$-grams, $w_n=1/N$ (usually $N=4$), and the **brevity penalty** is $\text{BP}=\min\big(1,\,e^{1-r/c}\big)$ with $c$ the candidate length and $r$ the reference length. Clipping stops a degenerate candidate such as "the the the the" from scoring $100\%$ unigram precision, and BP stops very short outputs from being rewarded. Limitations: it counts surface overlap, so valid paraphrases score low; it is zero if any $p_n=0$ (hence smoothing for single sentences); it correlates poorly with quality at sentence level.

**Example.** Candidate "the cat sat on the mat", reference "the cat is on the mat" ($c=r=6$). $p_1=5/6$, $p_2=3/5$, $p_3=1/4$, $p_4=0/3$. So $\text{BLEU-2}=\sqrt{\frac56\cdot\frac35}=0.707$ but the unsmoothed BLEU-4 is $0$ because $p_4=0$.

### 8.1.3 Conversation modelling and response generation

A dialogue system must produce a response $\mathbf{r}$ to a context $\mathbf{c}$ (the previous turns). Two families:

| Family | How | Strength | Weakness |
|---|---|---|---|
| **Retrieval-based** | rank a fixed set of candidate responses | fluent, controllable | cannot say anything new |
| **Generative** (seq2seq) | model $p(\mathbf{r}\mid\mathbf{c})$ with an encoder-decoder or Transformer | flexible | generic or inconsistent replies |

Generative dialogue models face problems that translation does not:

- **Generic responses.** Maximum likelihood favours safe, high-frequency replies ("I don't know", "OK"), because they are plausible after almost any context. Remedies: the **maximum mutual information (MMI)** objective $\log p(\mathbf{r}\mid\mathbf{c})-\lambda\log p(\mathbf{r})$ (penalize replies that are likely regardless of the context), diversity-promoting sampling (temperature, top-$k$, nucleus/top-$p$; Module 4), and more informative training data.
- **Context handling.** Long histories require hierarchical encoders or attention over turns; the model must track speaker identity and facts stated earlier (consistency).
- **One-to-many mapping.** Many valid replies exist for one context, so a single reference is a poor target; this is also why reference-based metrics correlate weakly with human judgement.
- **Grounding and safety.** Responses should be grounded in knowledge (retrieved documents, a persona, a database) to avoid fabricated facts, and filtered for harmful content.

**Evaluation** relies on human ratings (fluency, relevance, engagement), perplexity, diversity measures (distinct-$n$) and, increasingly, model-based judges; $n$-gram overlap alone is unreliable.

### 8.1.4 Text summarization and pointer-generator concepts

**Extractive** summarization selects existing sentences; **abstractive** summarization generates new text with an encoder-decoder. Abstractive models must (i) reproduce rare names and numbers exactly, (ii) avoid repeating themselves, and (iii) remain faithful to the source.

The **pointer-generator** network (Module 4) mixes generation and copying. At each step the final distribution over words is

$$P(w)=p_{\text{gen}}\,P_{\text{vocab}}(w)+(1-p_{\text{gen}})\sum_{i:\,x_i=w}a_i ,$$

where $p_{\text{gen}}\in[0,1]$ is a learned switch, $P_{\text{vocab}}$ the usual softmax over the vocabulary, and $a_i$ the attention weight on source position $i$ (the sum collects the attention on all positions holding the word $w$). Copying lets the model output out-of-vocabulary words. A **coverage** vector $\mathbf{c}_t=\sum_{t'<t}\mathbf{a}_{t'}$ and the penalty $\sum_i\min(a_{ti},c_{ti})$ discourage attending to the same text repeatedly.

| | Plain encoder-decoder | Pointer-generator |
|---|---|---|
| Rare words / names | replaced by `<unk>` | copied from the source |
| Repetition | frequent | reduced with coverage |
| Output space | fixed vocabulary | vocabulary $\cup$ source tokens |
| Faithfulness | can hallucinate | biased toward source wording |

**ROUGE (evaluation).** ROUGE measures overlap of the system summary with a reference, mainly **recall** oriented:

$$\text{ROUGE-N recall}=\frac{\text{overlapping }n\text{-grams}}{\text{reference }n\text{-grams}},\qquad \text{precision}=\frac{\text{overlapping }n\text{-grams}}{\text{candidate }n\text{-grams}},$$

and ROUGE-L uses the length of the longest common subsequence instead. Example: reference "the police shot the gunman", candidate "police killed the gunman": ROUGE-1 has $3$ overlapping words, giving $P=3/4$, $R=3/5$, $F_1=0.667$; ROUGE-2 has only "the gunman" in common, giving $P=1/3$, $R=1/4$, $F_1=0.286$. The substitution of "killed" for "shot" is penalized even though the meaning is close, which shows why overlap metrics are imperfect.

### 8.1.5 Transformer-based text representation

A Transformer produces a **contextual embedding** for every token (Module 5): the vector for "bank" differs in "river bank" and "bank loan" because self-attention mixes in neighbouring tokens. Three families:

| Family | Attention | Pre-training task | Typical use |
|---|---|---|---|
| **Encoder-only** (BERT-style) | bidirectional | masked language modelling: predict hidden tokens | classification, tagging, sentence embeddings, retrieval |
| **Decoder-only** (GPT-style) | causal (left to right) | next-token prediction | text generation, conversation |
| **Encoder-decoder** (T5/BART-style) | bidirectional encoder + causal decoder with cross-attention | denoising / span prediction | translation, summarization |

**Using pre-trained representations.** (1) *Feature extraction*: freeze the model and use its vectors; (2) *fine-tuning*: update all parameters on the labelled task (**transfer learning**: pre-training on unlabelled text, then adaptation on little labelled data). A sequence is summarized into a single vector by pooling (mean of token vectors, or a special `[CLS]` token), and sentence encoders are trained with the **contrastive InfoNCE objective** from Module 5 so that related texts have high cosine similarity. Cost: self-attention is $O(n^2d)$ in the sequence length $n$ and model width $d$, which limits context length.

### 8.1.6 Information retrieval and semantic matching in NLP

Many NLP applications (question answering, FAQ matching, duplicate detection, retrieval-augmented generation) need to decide how well a piece of text *matches* another. This is **semantic matching**: compare meanings rather than words. A **bi-encoder** embeds the two texts independently and compares them by cosine similarity (fast); a **cross-encoder** reads the pair jointly and outputs a relevance score (accurate but slower). Full treatment is in Section 8.3.

### 8.1.7 Evaluation challenges in NLP

Language output is open-ended, so no single metric captures quality.

| Dimension | Meaning | Common measures | Main weakness |
|---|---|---|---|
| **Fluency** | grammatical, natural | perplexity, human rating | low perplexity does not imply truth |
| **Relevance / adequacy** | addresses the input, preserves meaning | BLEU, ROUGE, BERTScore, human rating | overlap penalizes valid paraphrases |
| **Factuality / faithfulness** | claims supported by the source or world | entailment or question-answering based checks, human fact-checking | hard to automate; hallucination is common |
| **Diversity** | not repetitive or generic | distinct-$n$, self-BLEU | high diversity can be nonsense |
| **Task-specific** | correctness for the application | entity $F_1$, accuracy, exact match, ranking metrics | needs labelled data |

Further issues: single references under-represent the valid outputs; metrics can be gamed; test sets leak into pre-training corpora; automatic scores must be validated against human judgement; and results should be reported with confidence intervals over several seeds.

```python
import math
from collections import Counter

def ngrams(toks, n):
    return Counter(tuple(toks[i:i + n])
                   for i in range(len(toks) - n + 1))

def clipped_match(cand, ref, n):
    c, r = ngrams(cand, n), ngrams(ref, n)
    return (sum(min(v, r[g]) for g, v in c.items()),
            sum(c.values()))

def bleu(cand, ref, max_n=4):
    ps = [clipped_match(cand, ref, n) for n in range(1, max_n + 1)]
    if any(m == 0 for m, _ in ps):
        return 0.0                      # no smoothing: log(0)
    bp = min(1.0, math.exp(1 - len(ref) / len(cand)))
    return bp * math.exp(sum(math.log(m / t)
                             for m, t in ps) / max_n)

cand = "the cat sat on the mat".split()
ref = "the cat is on the mat".split()
print([clipped_match(cand, ref, n) for n in (1, 2, 3, 4)])
print(round(bleu(cand, ref, 2), 4), bleu(cand, ref, 4))

def rouge_n(cand, ref, n):
    m, tc = clipped_match(cand, ref, n)
    tr = sum(ngrams(ref, n).values())
    p, r = m / tc, m / tr
    return p, r, (2 * p * r / (p + r) if m else 0.0)

ref2 = "the police shot the gunman".split()
cand2 = "police killed the gunman".split()
for n in (1, 2):
    print(n, [round(x, 3) for x in rouge_n(cand2, ref2, n)])

def spans(tags):
    """BIO tags -> set of (start, end, type) entities."""
    out, start, typ = set(), None, None
    for i, t in enumerate(tags + ["O"]):
        if start is not None and not (t.startswith("I-")
                                      and t[2:] == typ):
            out.add((start, i, typ))
            start = None
        if t.startswith("B-"):
            start, typ = i, t[2:]
    return out

gold = "B-PER I-PER O O B-ORG O B-LOC I-LOC".split()
pred = "B-PER I-PER O O B-ORG O B-LOC O".split()
g, p = spans(gold), spans(pred)
tp = len(g & p)
P, R = tp / len(p), tp / len(g)
print(tp, round(P, 3), round(R, 3), round(2 * P * R / (P + R), 3))
print(sum(a == b for a, b in zip(gold, pred)) / len(gold))
```

*Output:*

```text
[(5, 6), (3, 5), (1, 4), (0, 3)]
0.7071 0.0
1 [0.75, 0.6, 0.667]
2 [0.333, 0.25, 0.286]
2 0.667 0.667 0.667
0.875
```

Complexity: $n$-gram counting is $O(\lvert\text{cand}\rvert+\lvert\text{ref}\rvert)$ per order; entity extraction is $O(T)$.

---

## 8.2 Bioinformatics

*This section treats bioinformatics as a set of application examples; the curriculum names the area but prescribes no specific dataset or algorithm, so the tasks and the illustrative numbers below are examples, not a required syllabus of methods.*

### 8.2.1 Biological sequence data and problem framing

Biology stores information in **sequences** over small alphabets:

| Data | Alphabet | Typical length | Example |
|---|---|---|---|
| DNA | $\{A,C,G,T\}$ (4 letters) | $10^2$ to $10^9$ bases | `ATGCGATG` |
| RNA | $\{A,C,G,U\}$ | $10^2$ to $10^4$ | transcript |
| Protein | 20 amino acids | $10^2$ to $10^3$ residues | `MKTAYIAK...` |
| Expression profile (not a sequence) | real vector of gene activities | $\sim2\times10^4$ genes per sample | microarray, RNA-seq |

The same machine-learning problem types appear, with biological meaning:

| Biological task | ML formulation | Typical model (module) |
|---|---|---|
| Is this DNA window a promoter or binding site? | binary **classification** of a window | PWM, CNN, Transformer |
| Which residues form helix, strand or coil (secondary structure)? | **sequence labelling**, one label per residue | CRF, BiLSTM-CRF (Modules 2, 3) |
| Where are genes and exons in a genome? | **structured prediction** with state segments | HMM, CRF (Module 2) |
| Which protein family or function? | multi-class **classification** | embeddings plus classifier |
| Which genes or patients group together? | **clustering** | hierarchical, k-means (Module 7) |
| Predict a protein's property from a learned embedding | **representation learning** | autoencoder, protein language model (Module 5) |
| Effect of a mutation | regression or classification on sequence pairs | Transformers |

```mermaid
flowchart LR
    S["Raw sequence<br/>DNA / RNA / protein"] --> E["Encoding<br/>one-hot, k-mers,<br/>learned embedding"]
    E --> M["Model<br/>classifier, CRF/HMM,<br/>CNN, Transformer"]
    M --> P["Prediction<br/>label, tags, cluster"]
    P --> V["Validation<br/>homology-aware split,<br/>PR-AUC, MCC"]
```

*Figure 2. A generic bioinformatics machine-learning pipeline; the encoding and validation stages are where domain knowledge matters most.*

### 8.2.2 Representations for biological sequences

- **One-hot encoding:** each position becomes a vector of length $4$ (or $20$), so a sequence of length $T$ is a $T\times4$ matrix, usable by CNNs and RNNs.
- **$k$-mer counts (bag of $k$-mers):** count every substring of length $k$, analogous to bag-of-words (Module 5). The feature space has $4^k$ dimensions ($64$ for $k=3$, $4096$ for $k=6$). For `ATGCGATG` the 3-mers are `ATG, TGC, GCG, CGA, GAT, ATG`, so `ATG` has count $2$.
- **Learned embeddings:** word2vec-style ($k$-mer or residue embeddings), autoencoders, and **protein language models** trained by masked prediction on millions of unlabelled sequences; their contextual vectors transfer to tasks with few labels (Module 5).

**Position weight matrix (PWM) for motif scanning.** A **motif** is a short recurring sequence pattern (for example a transcription-factor binding site). Given $m$ aligned example sites, estimate for each position $j$ and base $b$ the probability with a pseudocount $\lambda$,

$$p_j(b)=\frac{\text{count}_j(b)+\lambda}{m+4\lambda},$$

and define the log-odds weight against a background probability $q(b)$ (here $0.25$)

$$W_j(b)=\log_2\frac{p_j(b)}{q(b)} .$$

The score of a window $s_1\dots s_L$ is $\sum_jW_j(s_j)$, a log-likelihood ratio of "motif" versus "background" under a position-independent model. The pseudocount prevents $\log0$. Windows scoring above a threshold are predicted sites. **Complexity** of scanning a sequence of length $T$: $O(TL)$.

*Illustration with eight synthetic sites resembling the bacterial promoter $-10$ element* (`TATAAT`, `TATGAT`, `TACAAT`, `TATAAT`, `GATAAT`, `TATAAC`, `TTTAAT`, `TATAAT`) with $\lambda=0.5$: column 1 has base `T` in $7$ of $8$ sites, so $p_1(T)=7.5/10=0.75$ and $W_1(T)=\log_2(0.75/0.25)=+1.58$, while $W_1(A)=\log_2(0.5/10/0.25)=\log_2(0.2)=-2.32$. Scanning `GCTATAATGCCTTGACA` the window `TATAAT` at position $2$ (0-based) scores $9.69$, the maximum possible score, and every other window scores at most $-1.18$.

```python
import math
from collections import Counter

def kmers(seq, k):
    return [seq[i:i + k] for i in range(len(seq) - k + 1)]

print(kmers("ATGCGATG", 3))
print(Counter(kmers("ATGCGATG", 3)).most_common(2))

sites = ["TATAAT", "TATGAT", "TACAAT", "TATAAT",
         "GATAAT", "TATAAC", "TTTAAT", "TATAAT"]
lam = 0.5                               # pseudocount per base
W = []                                  # log-odds weight per column
for j in range(6):
    c = Counter(s[j] for s in sites)
    W.append({b: math.log2(((c[b] + lam) / (len(sites) + 4 * lam))
                           / 0.25) for b in "ACGT"})

def scan(seq):
    return [(i, seq[i:i + 6],
             round(sum(W[j][seq[i + j]] for j in range(6)), 2))
            for i in range(len(seq) - 5)]

hits = scan("GCTATAATGCCTTGACA")
print(max(hits, key=lambda h: h[2]))    # (2, 'TATAAT', 9.69)
print(hits[:3])
```

*Output:*

```text
['ATG', 'TGC', 'GCG', 'CGA', 'GAT', 'ATG']
[('ATG', 2), ('TGC', 1)]
(2, 'TATAAT', 9.69)
[(0, 'GCTATA', -4.53), (1, 'CTATAA', -8.26), (2, 'TATAAT', 9.69)]
```

### 8.2.3 Classification, clustering and representation learning

- **Classification:** logistic regression/SVM on $k$-mer or expression features; CNNs learn motif detectors directly (their first-layer filters resemble PWMs); sequence models (CRF, BiLSTM) when labels are positional.
- **Clustering** (Module 7): group genes with similar expression across conditions, or patients/cells into subtypes. Because expression profiles care about *shape* rather than magnitude, a common dissimilarity is $1-r$ with $r$ the Pearson correlation. Hierarchical clustering with a dendrogram plus heatmap is the standard display; density- or graph-based methods are used for single-cell data.
- **Representation learning** (Modules 4 and 5): PCA or autoencoders compress $\sim2\times10^4$ genes into tens of latent factors; VAEs model the expression distribution; pre-trained sequence models give embeddings that cluster by function.

### 8.2.4 Sequence prediction and structured dependencies

Biological labels are strongly dependent along the sequence: neighbouring residues share secondary-structure state; exons alternate with introns; a start codon must precede a stop codon. This is exactly the setting of **HMMs and linear-chain CRFs**: states (exon, intron, intergenic) with transition probabilities that forbid impossible sequences, decoded by Viterbi. Long-range dependencies (residues far apart in the sequence but touching in the 3-D structure; distal regulatory elements) motivate attention and Transformers, whose pairwise attention maps can reflect such contacts.

### 8.2.5 Data challenges: imbalance, high dimensionality, scarce labels

| Challenge | Why it occurs | Consequence | Remedies |
|---|---|---|---|
| **Class imbalance** | true sites, pathogenic variants or disease cases are rare (e.g. $1$ in $10^3$) | accuracy is dominated by the majority class; classifiers predict "negative" | class weights, resampling, threshold tuning; judge by precision-recall, MCC, balanced accuracy, not accuracy |
| **High dimensionality ($p\gg n$)** | $\sim2\times10^4$ genes, tens to hundreds of samples | overfitting, unstable features, distance concentration (Module 7) | regularization ($L_1$/$L_2$), feature selection *inside* cross-validation, PCA, simpler models |
| **Limited labels** | labels need wet-lab experiments or expert curation | small training sets, label noise | transfer learning from pre-trained sequence models, self-supervised pre-training, semi-supervised learning, data augmentation (e.g. reverse-complement of DNA), multi-task learning (Module 1) |
| **Batch effects and bias** | different labs, instruments, populations | models learn the batch, not biology | normalization, include batch in the split, external validation cohorts |

### 8.2.6 Model validation, reproducibility and domain-specific evaluation

**Metrics for imbalanced problems.** With confusion counts $TP,FP,FN,TN$:

$$\text{Recall (sensitivity)}=\frac{TP}{TP+FN},\quad \text{Precision}=\frac{TP}{TP+FP},\quad \text{Specificity}=\frac{TN}{TN+FP},$$

$$\text{Balanced accuracy}=\tfrac12(\text{recall}+\text{specificity}),\qquad \text{MCC}=\frac{TP\cdot TN-FP\cdot FN}{\sqrt{(TP+FP)(TP+FN)(TN+FP)(TN+FN)}}.$$

The **Matthews correlation coefficient** MCC $\in[-1,1]$ uses all four cells and is high only if the classifier does well on both classes. **Precision-recall curves** (PR-AUC) are more informative than ROC-AUC when positives are rare because ROC's false-positive rate is diluted by the huge number of negatives.

**Validation pitfalls specific to biology.**

- **Homology leakage:** related sequences (same protein family, overlapping genomic windows, the same patient) are near-duplicates. A random split puts relatives in both train and test and over-estimates performance. Use **homology-aware splits** (cluster sequences by similarity, e.g. at 30% identity, and split by cluster; hold out whole chromosomes, families or patients).
- **Selection inside the loop:** choosing the top genes using *all* samples before cross-validation leaks label information. Do feature selection and scaling inside each training fold, and use **nested cross-validation** to tune hyper-parameters.
- **Multiple testing:** testing thousands of genes inflates false positives, so control the false discovery rate (FDR) *(Supplementary)*.
- **External validation** on an independent cohort or lab is the strongest evidence.

**Reproducibility.** Record the data version and accession, preprocessing code, random seeds, library and model versions and the exact split; report variability over repeated runs; share code and trained weights; and state limitations (population bias, batch effects).

---

## 8.3 Information Retrieval

### 8.3.1 Retrieval problem formulation and representations

**Ad hoc retrieval.** Given a collection (corpus) of $N$ documents $\mathcal{D}$ and a user **query** $q$, return a **ranked list** of documents ordered by decreasing relevance. Relevance labels (judgments) may be binary or graded ($0$ = irrelevant to $3$ = highly relevant).

**Document and query representations:**

- **Boolean / bag-of-words:** a document is the set or multiset of its terms (Module 5).
- **Vector space (TF-IDF):** weight $\text{tf}(t,d)\cdot\ln\frac N{\text{df}(t)}$, where $\text{tf}(t,d)$ is the count of term $t$ in document $d$ and $\text{df}(t)$ the number of documents containing $t$; compare by cosine similarity.
- **Dense embeddings:** a neural encoder maps text to $\mathbf{v}\in\mathbb{R}^d$ (Module 5, Section 8.1.5).

### 8.3.2 Sparse retrieval

**Sparse** vectors have one dimension per vocabulary word and are almost all zeros. They are stored in an **inverted index** (a map from each term to the list of documents containing it), so a query only touches the postings of its own terms, which makes retrieval very fast and exact. The standard scoring function is **BM25**:

$$\text{BM25}(q,d)=\sum_{t\in q}\text{IDF}(t)\cdot\frac{f(t,d)\,(k_1+1)}{f(t,d)+k_1\Big(1-b+b\,\dfrac{\lvert d\rvert}{\text{avgdl}}\Big)},\qquad \text{IDF}(t)=\ln\!\Big(\frac{N-n_t+0.5}{n_t+0.5}+1\Big),$$

where $f(t,d)$ is the frequency of $t$ in $d$, $\lvert d\rvert$ the document length, $\text{avgdl}$ the average document length, $n_t$ the number of documents containing $t$, and $k_1\approx1.2$, $b\approx0.75$ are parameters. Intuition: **IDF** gives rare terms more weight; the fraction gives **diminishing returns** for repeated terms (saturation, controlled by $k_1$); and the denominator performs **length normalization** (controlled by $b$) so long documents do not win merely by containing more words. **Limitation: vocabulary mismatch**: a query "car" will not match a document that says "automobile".

### 8.3.3 Dense retrieval, embedding-based matching and similarity

A **bi-encoder** encodes the query and each document independently,
$\mathbf{q}=f_\theta(q)$, $\mathbf{d}=g_\theta(d)$, and scores them by cosine similarity or dot product

$$s(q,d)=\frac{\mathbf{q}^\top\mathbf{d}}{\lVert\mathbf{q}\rVert\lVert\mathbf{d}\rVert}.$$

Because documents are embedded **offline**, search is a nearest-neighbour lookup among stored vectors, made sub-linear by **approximate nearest-neighbour (ANN)** indexes (graph-based HNSW, inverted-file IVF, product quantization; *Supplementary*). Training uses the contrastive **InfoNCE** loss (Module 5) with relevant documents as positives and other documents in the batch (and mined hard negatives) as negatives:

$$\mathcal{L}=-\log\frac{\exp\big(s(q,d^+)/\tau\big)}{\sum_{j}\exp\big(s(q,d_j)/\tau\big)},$$

with temperature $\tau$. Dense retrieval matches *meaning* (it can match "car" with "automobile") but needs training data, can miss exact keywords, rare names and numbers, and is harder to interpret.

| Aspect | Sparse (BM25, TF-IDF) | Dense (bi-encoder) | Hybrid |
|---|---|---|---|
| Representation | high-dimensional, mostly zeros ($\lvert V\rvert$ dims) | low-dimensional, all non-zero ($d\approx$ 100 to 1024) | both |
| Matching | exact terms | semantic similarity | both |
| Vocabulary mismatch | fails | handled | handled |
| Rare terms, IDs, numbers | strong | weak | strong |
| Training needed | none | yes, labelled pairs or contrastive data | yes |
| Index and speed | inverted index, very fast | ANN index, fast, large memory | two indexes |
| Interpretability | transparent term weights | opaque | partly |
| Domain shift | robust | can degrade out of domain | robust |

**Hybrid retrieval** combines both rankings, for example by weighted score addition or **reciprocal rank fusion** $\text{RRF}(d)=\sum_{r}\frac1{k+\text{rank}_r(d)}$ *(Supplementary)*.

### 8.3.4 Candidate retrieval versus reranking *(Supplementary context)*

Scoring every document with an expensive model is impossible for large collections, so real systems use a **cascade**:

```mermaid
flowchart LR
    Q["Query"] --> F["Stage 1: candidate retrieval<br/>BM25 and/or dense ANN<br/>millions to top 100-1000"]
    F --> RR["Stage 2: reranking<br/>cross-encoder or<br/>learning-to-rank model<br/>top 100 to top 10"]
    RR --> OUT["Ranked results<br/>(optionally passed to<br/>a generator, RAG)"]
```

*Figure 3. Two-stage retrieval. The first stage is cheap and recall-oriented; the second is expensive and precision-oriented.*

| | Bi-encoder | Cross-encoder |
|---|---|---|
| Input | query and document encoded separately | query and document concatenated and encoded jointly |
| Interaction | only at the final similarity | full token-level attention between query and document |
| Cost | $O(1)$ similarity per document after offline encoding | one Transformer pass per (query, document) pair |
| Role | candidate retrieval | reranking a short list |
| Accuracy | good | usually best |

**Learning to rank** trains the reranker with pointwise (predict relevance), pairwise (prefer relevant over non-relevant) or listwise (optimize the whole ordering) losses.

### 8.3.5 Evaluation of ranked retrieval

Let the system return ranking $d_{(1)},d_{(2)},\dots$ with relevance $\text{rel}_i$ at rank $i$, and $R$ the number of relevant documents in the collection.

| Measure | Formula | Notes |
|---|---|---|
| **Precision@k** | $\dfrac{\#\text{relevant in top }k}{k}$ | ignores order inside top $k$ and recall |
| **Recall@k** | $\dfrac{\#\text{relevant in top }k}{R}$ | important for first-stage retrieval |
| **Average precision (AP)** | $\dfrac1R\sum_{i:\ \text{rel}_i=1}P@i$ | rewards putting relevant items early; MAP is its mean over queries |
| **Reciprocal rank (RR)** | $1/\text{rank of the first relevant}$ | MRR is the mean over queries; for "one right answer" tasks |
| **DCG@k** | $\sum_{i=1}^{k}\dfrac{\text{rel}_i}{\log_2(i+1)}$ | graded relevance; position discount |
| **nDCG@k** | $\text{DCG@}k/\text{IDCG@}k$ | normalized by the ideal ordering; in $[0,1]$ |

(Other gain functions such as $2^{\text{rel}}-1$ are also used; the linear gain is used here.) Precision and recall trade off: returning more documents raises recall and usually lowers precision.

### 8.3.6 Connecting representations and sequence models to retrieval

- **Learned text representations** (Module 5): word, sentence and Transformer embeddings are the building block of dense retrieval and semantic matching; contrastive training aligns queries with relevant passages.
- **Sequence models:** encoder-decoder and Transformer models rewrite or expand queries, generate answers from retrieved passages (**retrieval-augmented generation**) and summarize results (Section 8.1.4); retrieval in turn grounds generation in documents, reducing hallucination.
- **Clustering** (Module 7) is used to group search results and to build ANN indexes.

---

## Worked Example: BM25 Ranking, Dense Matching and Ranking Metrics

**Problem.** A collection of $N=5$ short documents is searched with the query "neural retrieval":

| Doc | Terms | Length | Relevance (graded) |
|---|---|---|---|
| d1 | neural network sequence model | 4 | 1 |
| d2 | dense retrieval neural embedding retrieval | 5 | 3 |
| d3 | sparse retrieval inverted index lookup | 5 | 2 |
| d4 | pasta recipe cooking | 3 | 0 |
| d5 | neural retrieval neural ranking model neural reranking | 7 | 3 |

(a) Rank the documents with BM25 ($k_1=1.2$, $b=0.75$). (b) Compute P@3, R@3, AP, RR and nDCG@3 and nDCG@5, treating relevance $\ge2$ as "relevant" for the binary measures. (c) Compare with a dense (embedding) ranking and discuss.

**Given.** $N=5$, $\text{avgdl}=(4+5+5+3+7)/5=4.8$, query terms "neural" and "retrieval", $R=3$ relevant documents (d2, d3, d5).

**Approach.** Compute document frequencies and IDF, then the BM25 contribution of each query term in each document, rank by total, and evaluate the ranking with the metrics of Section 8.3.5.

**Step 1: IDF.** "neural" occurs in d1, d2, d5 so $n=3$; "retrieval" occurs in d2, d3, d5 so $n=3$. Both have
$$\text{IDF}=\ln\!\Big(\frac{5-3+0.5}{3+0.5}+1\Big)=\ln(0.7143+1)=0.5390 .$$

**Step 2: length normalization** $K_d=1-b+b\lvert d\rvert/\text{avgdl}$: d1 $=0.25+0.75\cdot\frac4{4.8}=0.875$; d2, d3 $=0.25+0.75\cdot\frac5{4.8}=1.0312$; d4 $=0.7188$; d5 $=0.25+0.75\cdot\frac7{4.8}=1.3438$.

**Step 3: term scores** $\text{IDF}\cdot\frac{f(k_1+1)}{f+k_1K_d}$ with $k_1+1=2.2$:

| Doc | $f$(neural) | $f$(retrieval) | neural part | retrieval part | BM25 |
|---|---|---|---|---|---|
| d1 | 1 | 0 | $0.5390\cdot\frac{2.2}{1+1.2(0.875)}=0.5784$ | 0 | **0.5784** |
| d2 | 1 | 2 | $0.5390\cdot\frac{2.2}{1+1.2(1.0312)}=0.5300$ | $0.5390\cdot\frac{2(2.2)}{2+1.2(1.0312)}=0.7325$ | **1.2625** |
| d3 | 0 | 1 | 0 | $0.5300$ | **0.5300** |
| d4 | 0 | 0 | 0 | 0 | **0** |
| d5 | 3 | 1 | $0.5390\cdot\frac{3(2.2)}{3+1.2(1.3438)}=0.7712$ | $0.5390\cdot\frac{2.2}{1+1.2(1.3438)}=0.4539$ | **1.2251** |

**(a) Ranking:** d2 (1.2625) $>$ d5 (1.2251) $>$ d1 (0.5784) $>$ d3 (0.5300) $>$ d4 (0). Observe: d5 repeats "neural" three times but is long, so saturation and length normalization keep it below d2; d1 beats d3 only because it is shorter, although d3 is judged more relevant.

**(b) Metrics.** Graded relevance in rank order $=(3,3,1,2,0)$; binary relevance (rel $\ge2$) $=(1,1,0,1,0)$.

- $P@3=2/3=0.667$; $R@3=2/3=0.667$ (d3 at rank 4 is missed); $P@4=3/4$, $R@4=1$.
- $\text{AP}=\frac13\big(\frac11+\frac22+\frac34\big)=\frac{2.75}{3}=0.917$.
- $\text{RR}=1$ (first result is relevant).
- DCG terms $\text{rel}_i/\log_2(i+1)$: $3,\ 1.8928,\ 0.5,\ 0.8614,\ 0$. $\text{DCG@3}=5.3928$, $\text{DCG@5}=6.2541$.
- Ideal order $(3,3,2,1,0)$: terms $3,\ 1.8928,\ 1.0,\ 0.4307,\ 0$; $\text{IDCG@3}=5.8928$, $\text{IDCG@5}=6.3235$.
- $\text{nDCG@3}=5.3928/5.8928=\mathbf{0.915}$, $\text{nDCG@5}=6.2541/6.3235=\mathbf{0.989}$.

**(c) Dense matching.** Suppose a bi-encoder maps the query to $\mathbf{q}=(0.6,0.8)$ and the documents to $\mathbf{d}_1=(0.9,0.1)$, $\mathbf{d}_2=(0.8,0.6)$, $\mathbf{d}_3=(0.2,0.8)$, $\mathbf{d}_4=(0.9,-0.4)$, $\mathbf{d}_5=(0.7,0.7)$. Cosine similarities are $0.685,\ 0.960,\ 0.922,\ 0.223,\ 0.990$, giving the dense ranking d5, d2, d3, d1, d4. Dense retrieval ranks d3 (which discusses retrieval but never says "neural") **above** d1 because the embeddings capture topical similarity, which agrees with the human judgements (d3 relevance $2$, d1 relevance $1$); BM25 could only reward exact terms. A hybrid of the two would give d2 and d5 at the top from both rankers.

**Interpretation and complexity.** Both rankers put the two highly relevant documents first; the difference lies in the tail. BM25 costs $O\big(\sum_{t\in q}\lvert\text{postings}(t)\rvert\big)$ using the inverted index; scoring $N$ dense vectors exactly costs $O(Nd)$ per query, reduced by ANN indexes.

```python
import math
import numpy as np
from collections import Counter

docs = {
    "d1": "neural network sequence model",
    "d2": "dense retrieval neural embedding retrieval",
    "d3": "sparse retrieval inverted index lookup",
    "d4": "pasta recipe cooking",
    "d5": "neural retrieval neural ranking model neural reranking",
}
docs = {k: v.split() for k, v in docs.items()}
query = "neural retrieval".split()
N = len(docs)
avgdl = sum(len(d) for d in docs.values()) / N
df = {t: sum(t in d for d in docs.values()) for t in query}
idf = {t: math.log((N - df[t] + .5) / (df[t] + .5) + 1)
       for t in query}

def bm25(d, k1=1.2, b=0.75):
    c, s = Counter(d), 0.0
    for t in query:
        f = c[t]
        if f:
            norm = f + k1 * (1 - b + b * len(d) / avgdl)
            s += idf[t] * f * (k1 + 1) / norm
    return s

score = {k: bm25(d) for k, d in docs.items()}
rank = sorted(score, key=score.get, reverse=True)
print({k: round(v, 4) for k, v in score.items()})
print(rank)

rel = {"d1": 1, "d2": 3, "d3": 2, "d4": 0, "d5": 3}   # graded
gains = [rel[d] for d in rank]
def dcg(g, k):
    return sum(x / math.log2(i + 2) for i, x in enumerate(g[:k]))
ideal = sorted(rel.values(), reverse=True)
for k in (3, 5):
    print("nDCG@%d" % k, round(dcg(gains, k) / dcg(ideal, k), 4))

hit = [1 if g >= 2 else 0 for g in gains]     # binary: rel >= 2
R = sum(hit)
ap = sum(sum(hit[:i + 1]) / (i + 1)
         for i in range(len(hit)) if hit[i]) / R
print("P@3", round(sum(hit[:3]) / 3, 3),
      "R@3", round(sum(hit[:3]) / R, 3))
print("AP", round(ap, 4), "RR", 1 / (hit.index(1) + 1))

E = np.array([[.9, .1], [.8, .6], [.2, .8], [.9, -.4], [.7, .7]])
q = np.array([.6, .8])                        # toy 2-D embeddings
cos = E @ q / (np.linalg.norm(E, axis=1) * np.linalg.norm(q))
print(cos.round(3), [f"d{i+1}" for i in (-cos).argsort()])
```

*Output:*

```text
{'d1': 0.5784, 'd2': 1.2625, 'd3': 0.53, 'd4': 0.0, 'd5': 1.2251}
['d2', 'd5', 'd1', 'd3', 'd4']
nDCG@3 0.9152
nDCG@5 0.989
P@3 0.667 R@3 0.667
AP 0.9167 RR 1.0
[0.685 0.96  0.922 0.223 0.99 ] ['d5', 'd2', 'd3', 'd1', 'd4']
```

Edge cases: a query term absent from the corpus has $n_t=0$ and IDF $=\ln(N/0.5+1)$, large but it contributes $0$ because $f=0$; a query with no matching term scores every document $0$ (ties); if $R=0$ then recall and AP are undefined; IDF is never negative thanks to the "$+1$" inside the logarithm.

---

## Common Mistakes

> **Watch Out:** Reporting token-level accuracy for NER or accuracy for imbalanced biological data. With $0.5\%$ positives a classifier that always predicts "negative" is $99.5\%$ accurate and useless. Use entity-level $F_1$ for tagging, and precision, recall, PR-AUC, balanced accuracy or MCC for rare-class detection; and never compare a model to a baseline without stating the majority-class baseline.

> **Watch Out:** Leaking information between training and test sets. In bioinformatics, random splits put homologous sequences, overlapping windows or the same patient on both sides; selecting features on the full dataset before cross-validation does the same. In retrieval and NLP, test documents may appear in a pre-training corpus. Split by family, patient or time, fit every preprocessing step on training data only, and tune with nested cross-validation.

> **Watch Out:** Treating overlap metrics as measures of truth or meaning. BLEU and ROUGE are zero or low for a correct paraphrase ("killed" vs "shot") and can be high for a fluent but unfaithful summary; unsmoothed sentence-level BLEU-4 is $0$ whenever any 4-gram precision is $0$. Also, nDCG and AP are not interchangeable: AP needs binary relevance and a known $R$, nDCG uses graded gains; and Recall@k can only be computed if the number of relevant documents is known.

---

## Solved Practice Questions

**Question 1 (NLP evaluation).** (a) A NER model predicts `B-PER I-PER O O B-ORG O B-LOC O` for the gold tags `B-PER I-PER O O B-ORG O B-LOC I-LOC`. Compute entity-level precision, recall and $F_1$ and the token accuracy. (b) A translation system outputs "the cat sat on the mat" for the reference "the cat is on the mat"; compute the clipped $n$-gram precisions, BLEU-2 and BLEU-4. (c) A summary "police killed the gunman" is compared with the reference "the police shot the gunman"; compute ROUGE-1 and ROUGE-2 $F_1$.

*Solution.* (a) Gold entities: PER $(0,2)$, ORG $(4,5)$, LOC $(6,8)$. Predicted: PER $(0,2)$, ORG $(4,5)$, LOC $(6,7)$ (wrong span). $TP=2$, $FP=1$, $FN=1$; $P=R=F_1=2/3=0.667$. Seven of eight tags are correct, so accuracy $=0.875$: token accuracy overstates quality.

(b) Unigrams: candidate has $6$ tokens; "the" appears twice in both (clipped $\min(2,2)$), and cat, on, mat match, "sat" does not: $5/6$. Bigrams in the candidate: the-cat, cat-sat, sat-on, on-the, the-mat; reference bigrams: the-cat, cat-is, is-on, on-the, the-mat; matches: $3/5$. Trigrams: only "on the mat" matches: $1/4$. 4-grams: $0/3$. Lengths equal so $\text{BP}=1$. $\text{BLEU-2}=\sqrt{\frac56\cdot\frac35}=\sqrt{0.5}=0.707$. $\text{BLEU-4}=0$ (unsmoothed) because $\log0$ is undefined. Practical systems add smoothing or compute BLEU over a whole test set rather than one sentence.

(c) ROUGE-1: overlapping words police, the, gunman $=3$ ("the" occurs twice in the reference but once in the candidate, so clipped to $1$); $P=3/4$, $R=3/5$, $F_1=\frac{2(0.75)(0.6)}{1.35}=0.667$. ROUGE-2: candidate bigrams police-killed, killed-the, the-gunman; reference bigrams the-police, police-shot, shot-the, the-gunman; overlap $=1$, $P=1/3$, $R=1/4$, $F_1=0.286$. The code in Section 8.1.7 reproduces all of these.

**Question 2 (bioinformatics: $k$-mers and PWM).** (a) List the 3-mers of `ATGCGATG` and give the dimension of the 3-mer count vector. (b) Using the eight sites of Section 8.2.2 and $\lambda=0.5$, compute the weights $W_5(A)$ and $W_5(C)$ for the fifth column and the score of the window `TATGAT`.

*Solution.* (a) Length $8$ gives $8-3+1=6$ overlapping 3-mers: ATG, TGC, GCG, CGA, GAT, ATG (`ATG` twice). The count vector has $4^3=64$ dimensions, mostly zeros; with $k=6$ it would have $4096$.

(b) Column 5 (0-based index 4) is `A` in all $8$ sites: $p_5(A)=\frac{8+0.5}{8+2}=0.85$ and $p_5(C)=\frac{0+0.5}{10}=0.05$. Hence $W_5(A)=\log_2\frac{0.85}{0.25}=\log_2 3.4=1.77$ and $W_5(C)=\log_2\frac{0.05}{0.25}=\log_2 0.2=-2.32$. The pseudocount keeps the unseen base finite rather than $-\infty$. For `TATGAT`: the weights by column are $W_1(T)=1.58$, $W_2(A)=1.58$, $W_3(T)=1.58$, $W_4(G)=\log_2\frac{1.5/10}{0.25}=-0.74$, $W_5(A)=1.77$, $W_6(T)=1.58$, so the score is $7.37$ (sum of the unrounded weights; with the rounded values shown, $1.58+1.58+1.58-0.74+1.77+1.58=7.35$), below the consensus score $9.69$ because of the single mismatch at the fourth position, yet far above background windows (about $-10$ to $-1$). A threshold between these values separates sites from non-sites.

**Question 3 (imbalanced classification).** A variant-calling classifier is tested on $10{,}000$ candidates containing $50$ true variants and gives $TP=40$, $FP=60$, $FN=10$, $TN=9890$. Compute accuracy, precision, recall, $F_1$, specificity, balanced accuracy and MCC, and compare with a classifier that always predicts "not a variant".

*Solution.* Accuracy $=(40+9890)/10000=0.993$. Precision $=40/100=0.40$. Recall $=40/50=0.80$. $F_1=\frac{2(0.4)(0.8)}{1.2}=0.533$. Specificity $=9890/9950=0.994$. Balanced accuracy $=(0.80+0.994)/2=0.897$.
$$\text{MCC}=\frac{40\cdot9890-60\cdot10}{\sqrt{100\cdot50\cdot9950\cdot9900}}=\frac{395000}{\sqrt{4.925\times10^{11}}}=\frac{395000}{701{,}800}=0.563 .$$
The "always negative" classifier has accuracy $9950/10000=0.995$, which is *higher* than the real model's $0.993$, but its recall is $0$ and MCC is $0$ (undefined denominator, taken as $0$). So accuracy would wrongly prefer the useless classifier. The model finds $80\%$ of the true variants, but only $40\%$ of its calls are correct, so the practical cost is $60$ false leads to verify for $40$ true ones; raising the decision threshold would trade recall for precision. The same calculation in code:

```python
import math

TP, FP, FN, TN = 40, 60, 10, 9890
n = TP + FP + FN + TN
prec, rec = TP / (TP + FP), TP / (TP + FN)
spec = TN / (TN + FP)
mcc = (TP * TN - FP * FN) / math.sqrt(
    (TP + FP) * (TP + FN) * (TN + FP) * (TN + FN))
print("acc", (TP + TN) / n, "trivial", (TN + FP) / n)
print("prec", prec, "rec", rec,
      "F1", round(2 * prec * rec / (prec + rec), 3))
print("bal.acc", round((rec + spec) / 2, 3), "MCC", round(mcc, 3))
```

*Output:*

```text
acc 0.993 trivial 0.995
prec 0.4 rec 0.8 F1 0.533
bal.acc 0.897 MCC 0.563
```

---

## Unsolved Practice Set

1. Explain why a linear-chain CRF or a CRF layer on top of a BiLSTM is preferred to independent per-token softmax classification for named-entity recognition. Using BIO tags, state which transitions are illegal, show how Viterbi decoding uses transition scores to avoid them, give its complexity for $T$ tokens and $L$ labels, and compute entity-level precision, recall and $F_1$ for the gold sequence `B-PER I-PER O B-ORG O B-LOC` against the prediction `B-PER O O B-ORG I-ORG B-LOC`.

2. Four documents have lengths $3,6,6,9$ (average $6$). The query contains one term that appears in documents $1,2,3$ with frequencies $2,1,3$ and not in document $4$. Using BM25 with $k_1=1.5$ and $b=0.5$, compute the IDF and the BM25 score of each document and rank them. A system returns the ranking $(d_3,d_1,d_4,d_2)$ and the graded relevance of $d_1..d_4$ is $(2,0,3,1)$; compute DCG@4, IDCG@4 and nDCG@4, and explain the effect of changing $b$ to $0$ and $1$ qualitatively.

3. You are asked to build a classifier that predicts from a gene-expression matrix of $120$ patients and $20{,}000$ genes which patients will respond to a drug ($8\%$ responders). Describe your complete modelling and validation plan: preprocessing, feature handling for $p\gg n$, handling of the class imbalance, the evaluation metrics you would report and why accuracy is inappropriate, how you would split the data to avoid leakage (including batch and patient effects), how you would tune hyper-parameters, and what steps you would take to make the study reproducible.

---

## One-Page Revision Sheet

**8.1 Natural Language Processing**

| Topic | Key facts |
|---|---|
| Sequence labelling | one tag per token; BIO scheme; HMM (generative), CRF (discriminative, global normalization), BiLSTM-CRF; Viterbi $O(TL^2)$ |
| NER metric | entity-level $P,R,F_1$ (exact span and type); token accuracy inflated by `O` |
| Translation | $p(\mathbf{y}\mid\mathbf{x})=\prod_tp(y_t\mid y_{<t},\mathbf{x})$; encoder-decoder, attention $\alpha_{ti}=\operatorname{softmax}(e_{ti})$, Transformer; beam search; BPE |
| BLEU | $\text{BP}\exp\sum w_n\log p_n$; clipped precision; $\text{BP}=\min(1,e^{1-r/c})$; zero if any $p_n=0$ |
| Dialogue | retrieval vs generative; generic replies; MMI $\log p(r\mid c)-\lambda\log p(r)$; top-$k$/top-$p$ sampling; weak metrics |
| Summarization | extractive vs abstractive; pointer-generator $P(w)=p_{\text{gen}}P_{\text{vocab}}+(1-p_{\text{gen}})\sum a_i$; coverage; ROUGE-N/L (recall oriented) |
| Transformer representations | encoder-only (BERT, bidirectional, masked LM), decoder-only (GPT, causal), encoder-decoder (T5/BART); fine-tune or extract features; $O(n^2d)$ |
| Evaluation dimensions | fluency, relevance, factuality, diversity, task metrics; references under-represent valid outputs |

**8.2 Bioinformatics (application examples)**

| Topic | Key facts |
|---|---|
| Data | DNA (4), RNA (4), protein (20) alphabets; expression matrices ($p\gg n$) |
| Task framing | classification (sites), sequence labelling (secondary structure), structured prediction (gene finding, HMM/CRF), clustering (expression), representation learning |
| Encodings | one-hot $T\times4$; $k$-mer counts ($4^k$ dims); learned embeddings, protein language models |
| PWM | $p_j(b)=\frac{c_j(b)+\lambda}{m+4\lambda}$; $W_j(b)=\log_2\frac{p_j(b)}{0.25}$; score $=\sum W$; scan $O(TL)$ |
| Challenges | imbalance, high dimension, few labels, batch effects |
| Remedies | class weights, PR-based metrics, regularization, selection inside CV, transfer/self-supervised learning, augmentation (reverse complement) |
| Metrics | recall, precision, specificity, balanced accuracy, MCC $=\frac{TP\,TN-FP\,FN}{\sqrt{(TP+FP)(TP+FN)(TN+FP)(TN+FN)}}$, PR-AUC |
| Validation | homology-aware (family, chromosome, patient) splits, nested CV, external cohort, FDR control; record data/code/seed versions |

**8.3 Information Retrieval**

| Topic | Key facts |
|---|---|
| Problem | rank documents by relevance to a query; graded or binary judgments |
| TF-IDF | $\text{tf}\cdot\ln\frac N{\text{df}}$, cosine similarity |
| BM25 | $\sum_t\text{IDF}(t)\frac{f(k_1+1)}{f+k_1(1-b+b\lvert d\rvert/\text{avgdl})}$; saturation ($k_1$), length normalization ($b$) |
| Sparse | inverted index, exact match, fast, vocabulary mismatch |
| Dense | bi-encoder, cosine/dot product, ANN index, InfoNCE training, semantic match, weaker on rare terms |
| Hybrid | combine rankings (score mix, RRF) |
| Cascade | candidate retrieval (BM25/dense, recall) then reranking (cross-encoder, precision) |
| Metrics | P@k, R@k, AP/MAP, RR/MRR, DCG$=\sum\frac{\text{rel}_i}{\log_2(i+1)}$, nDCG $=$ DCG/IDCG |
| Connections | embeddings (Module 5), Transformers, retrieval-augmented generation, clustering for indexes |

**Decision rules:** report entity-level $F_1$ for tagging; do not rely on accuracy alone for imbalanced data, and pair it with metrics such as precision, recall, PR-AUC or MCC; split by family/patient/time and fit preprocessing on training data only; use BM25 as the baseline before any neural ranker; use a cascade for large collections; judge generated text with several metrics plus human or factuality checks, not BLEU or ROUGE alone.
