# Recent Topics and Application Areas

*EAI 6103 – Advanced Machine Learning*

> **Intuition:** The models of this course (sequence taggers, encoder-decoders, attention, Transformers, embeddings, clustering) are tools, and this module shows what they are used for. Reading text, translating, answering, summarizing, searching, and analysing DNA or proteins all reduce to the same few questions: how do we turn raw sequences into good numeric representations, how do we predict a label, a sequence or a ranking from them, and how do we honestly measure whether the prediction is any good.

**Notation.** $\mathbf{x}=(x_1,\dots,x_T)$ an input sequence, $\mathbf{y}$ an output sequence or label sequence, $L$ the number of labels, $q$ a query and $d$ a document, $N$ the number of documents, $\text{rel}_i$ the relevance of the item at rank $i$, and $TP,FP,FN,TN$ confusion counts. Parts marked *(supplementary)* go beyond the listed syllabus bullets. Module 2 (HMM, CRF, Viterbi), Module 3 (encoder-decoder, attention), Module 4 (Transformers, pointer-generator), Module 5 (embeddings, InfoNCE) and Module 7 (clustering) are assumed.

## 1. Introduction and Overview

**What the topic is about.** Three application areas of advanced machine learning: **natural language processing** (sequence labelling, translation, dialogue, summarization, Transformer text representations, semantic matching, evaluation), **bioinformatics** (biological sequences and expression data, with data and validation challenges) and **information retrieval** (sparse and dense retrieval, scoring, ranking and its evaluation).

**Why it matters.** These are the settings in which the models of Modules 1 to 7 meet real data: noisy, imbalanced, open-ended, and judged by imperfect metrics. In each area the hardest question is rarely "which network?" but "what is the right output, and how do I measure it honestly?".

**Problem addressed.** Map raw sequences (text, DNA, protein, queries and documents) into representations from which a model predicts a tag per element, a generated sequence, a class, or a ranking, and then evaluate that prediction with a metric that matches the real goal.

**Relevance within the subject.** It is the integration module: the same representation (Module 5), sequence model (Modules 2 to 4) and clustering (Module 7) ideas recur in all three areas. The curriculum treats bioinformatics only as application examples; no specific dataset or algorithm is prescribed.

**Prerequisites.** Conditional probability, Bayes' rule, HMM and CRF basics, attention, embeddings and cosine similarity, confusion matrices.

**Major components.**

```mermaid
flowchart TD
    A["Application areas"] --> B["NLP"]
    A --> C["Bioinformatics"]
    A --> D["Information retrieval"]
    B --> B1["Tagging, translation,<br/>dialogue, summarization"]
    B --> B2["Transformer representations,<br/>semantic matching"]
    B --> B3["Evaluation: fluency,<br/>relevance, factuality"]
    C --> C1["Sequence and expression data"]
    C --> C2["Imbalance, p much larger than n,<br/>few labels"]
    C --> C3["Homology-aware validation"]
    D --> D1["Sparse: BM25"]
    D --> D2["Dense: bi-encoder"]
    D --> D3["Rerank and evaluate"]
```

*Figure 1. Topic hierarchy of this module. The three areas share representations and evaluation ideas.*

Most NLP applications also share one pipeline and differ only in the output head:

```mermaid
flowchart LR
    T["Raw text"] --> TK["Tokenization<br/>BPE subwords"]
    TK --> R["Representation<br/>embeddings and<br/>Transformer encoder"]
    R --> A["Sequence labelling<br/>NER, POS"]
    R --> B["Encoder-decoder<br/>translation, summaries,<br/>dialogue"]
    R --> C["Matching and ranking<br/>retrieval, QA"]
```

*Figure 2. Tokens to learned representation, then one of three output heads: a tag per token, a generated sequence, or a relevance score.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 Sequence labelling and structured prediction (NLP)

**Definition.** **Sequence labelling** assigns one label $y_t$ to every token $x_t$ of $\mathbf{x}=(x_1,\dots,x_T)$. When the labels depend on each other the task is **structured prediction**: choose the best whole sequence $\mathbf{y}^\ast=\arg\max_{\mathbf{y}}\,s(\mathbf{x},\mathbf{y})$, not the best label at each position separately.

**Intuition.** In "Sundar Pichai works at Google", marking "Sundar" as a person start forces "Pichai" to be a person continuation. Labels must make sense together, like the words of a sentence.

**Purpose and significance.** Part-of-speech (POS) tagging, named-entity recognition (NER) and chunking feed almost every downstream language system, and the same formulation covers biological labelling (Section 2.8).

**Detailed explanation.** Multi-token entities are encoded with **B**egin, **I**nside and **O**utside tags. The scheme makes some adjacent pairs impossible, for example `O` followed by `I-PER`, or `B-PER` followed by `I-ORG`. An independent per-token softmax can emit such a sequence, whereas a model that scores transitions, with exact decoding by the **Viterbi algorithm** (Module 2), cannot.

| Token | Sundar | Pichai | works | at | Google | in | Mountain | View |
|---|---|---|---|---|---|---|---|---|
| Tag | B-PER | I-PER | O | O | B-ORG | O | B-LOC | I-LOC |

**Types and classifications.**

| Model | Idea | Structure handled |
|---|---|---|
| **HMM** (Module 2) | generative: $p(\mathbf{x},\mathbf{y})=\prod_tp(y_t\mid y_{t-1})p(x_t\mid y_t)$ | tag-to-tag transitions |
| **Linear-chain CRF** (Module 2) | discriminative: $p(\mathbf{y}\mid\mathbf{x})=\frac1{Z(\mathbf{x})}\exp\sum_t\mathbf{w}^\top\mathbf{f}(y_{t-1},y_t,\mathbf{x},t)$ | arbitrary overlapping features, global normalization |
| **BiLSTM-CRF** | a bidirectional LSTM (Module 3) gives context-aware features, a CRF layer scores transitions | learned features plus valid tag sequences |
| **Transformer + softmax or CRF** | contextual embeddings (Section 2.5) feed a tag classifier | long-range context |

**Formulation.** Entity-level evaluation counts an entity as correct only if its span and type both match a gold entity:
$$P=\frac{TP}{TP+FP},\qquad R=\frac{TP}{TP+FN},\qquad F_1=\frac{2PR}{P+R}.$$
*Legend:* $TP$ predicted entities that exactly match a gold entity, $FP$ predicted entities with no gold match, $FN$ gold entities not predicted. *Meaning:* precision is the fraction of predicted entities that are right, recall the fraction of gold entities found, $F_1$ their harmonic mean. *Reasoning:* the harmonic mean is low unless both are high. *Assumptions:* exact-match span scoring (partial credit schemes exist). *Use:* NER and chunking reports. *Example:* gold has 3 entities, the model gets two right and truncates the third: $TP=2,FP=1,FN=1$, so $P=R=F_1=2/3$ while token accuracy is $7/8=0.875$ (Section 5.1).

**Short example.** Predicting `B-LOC O` for "Mountain View" truncates the location, which gives one wrong entity and one missed entity even though seven of eight tags are right.

**Visual representation.** The tagging table above and the model table; read the table as one tag per token, and the legal pairs as a small grid of allowed transitions (Section 3.1).

**Practical relevance.** Clinical-note de-identification, contract analysis, search query understanding, and gene or secondary-structure labelling.

### 2.2 Machine translation with encoder-decoder and attention

**Definition.** **Neural machine translation** models the conditional probability of a target sentence $\mathbf{y}$ given a source sentence $\mathbf{x}$,
$$p(\mathbf{y}\mid\mathbf{x})=\prod_{t=1}^{T'}p\big(y_t\mid y_{<t},\mathbf{x}\big).$$

**Intuition.** Read the whole source sentence, then write the translation one word at a time while glancing back at the source words that matter for the next word.

**Purpose and significance.** It replaced phrase-based systems and is the prototype for all conditional text generation (summaries, dialogue, captioning).

**Detailed explanation.** An **encoder** (Module 3) turns $\mathbf{x}$ into hidden states $\mathbf{h}_1,\dots,\mathbf{h}_S$. A **decoder** generates $\mathbf{y}$ token by token. With **attention**, at output step $t$ the decoder computes alignment scores $e_{ti}$ against every source state, weights $\alpha_{ti}=\operatorname{softmax}_i(e_{ti})$, and uses the context $\mathbf{c}_t=\sum_i\alpha_{ti}\mathbf{h}_i$. The weights behave as a soft word alignment and remove the fixed-vector bottleneck that hurt long sentences. The **Transformer** (Module 4) replaces recurrence by self-attention and cross-attention and trains in parallel. Training uses cross-entropy with teacher forcing; inference uses **beam search** with length normalization; **subword units** (BPE, Module 5) give an open vocabulary.

**Types and classifications.** Recurrent encoder-decoder (no attention), recurrent with attention, Transformer; autoregressive decoding versus non-autoregressive *(supplementary)*; bilingual versus multilingual models.

**Formulation (BLEU).**
$$p_n=\frac{\sum_{g\in\text{cand}}\min\big(\text{count}_{\text{cand}}(g),\text{count}_{\text{ref}}(g)\big)}{\sum_{g\in\text{cand}}\text{count}_{\text{cand}}(g)},\qquad \text{BLEU}=\text{BP}\cdot\exp\Big(\sum_{n=1}^{N}w_n\log p_n\Big),\quad \text{BP}=\min\big(1,e^{1-r/c}\big).$$
*Legend:* $g$ an $n$-gram, $p_n$ the clipped $n$-gram precision, $w_n=1/N$ weights (usually $N=4$), $c$ candidate length, $r$ reference length. *Meaning:* a geometric mean of clipped precisions times a penalty for being too short. *Reasoning:* clipping stops "the the the the" scoring $100\%$ unigram precision (Section 4.2) and BP stops very short outputs being rewarded. *Assumptions:* surface overlap approximates quality. *Use:* corpus-level system comparison. *Example:* "the cat sat on the mat" against "the cat is on the mat" gives $p_1=5/6$, $p_2=3/5$, $p_3=1/4$, $p_4=0/3$, so $\text{BLEU-2}=0.707$ and unsmoothed $\text{BLEU-4}=0$ (Section 5.1).

**Short example.** A source word that matters for the current target word receives the largest attention weight, for example the verb "is" aligning with "sat" or "est".

**Visual representation.**

```mermaid
flowchart LR
    X["Source tokens x1..xS"] --> ENC["Encoder<br/>states h1..hS"]
    ENC --> ATT["Attention<br/>alpha(t,i) = softmax(e(t,i))<br/>context c(t)"]
    DEC["Decoder state s(t-1)"] --> ATT
    ATT --> DEC2["Decoder step t<br/>predict y(t)"]
    DEC2 --> Y["Target tokens y1..yT'"]
    DEC2 -. "next state" .-> DEC
```

*Figure 3. One attention-based decoding step: the decoder state queries the encoder states, builds a context vector, and predicts the next token.*

**Practical relevance.** Production translation, multilingual search, localization, and the template for every sequence-to-sequence application.

### 2.3 Conversation modelling and response generation

**Definition.** A **dialogue system** produces a response $\mathbf{r}$ to a context $\mathbf{c}$ (the previous turns). **Retrieval-based** systems rank a fixed set of candidate responses; **generative** systems model $p(\mathbf{r}\mid\mathbf{c})$ with an encoder-decoder or decoder-only Transformer.

**Intuition.** Retrieval picks a reply from a prepared script; generation writes a new one.

**Purpose and significance.** Assistants, customer support and tutoring need open-ended, context-aware replies.

**Detailed explanation.** Generative dialogue faces problems that translation does not. (i) **Generic responses:** maximum likelihood favours safe, high-frequency replies ("I do not know") because they are plausible after almost any context. (ii) **Context handling:** long histories need hierarchical encoders or attention over turns, and the model must stay consistent with facts stated earlier. (iii) **One-to-many mapping:** many valid replies exist for one context, so one reference is a poor target and reference-based metrics correlate weakly with human judgement. (iv) **Grounding and safety:** replies should be tied to knowledge (retrieved documents, a database, a persona) to avoid fabrication, and filtered for harm.

**Types and classifications.**

| Family | How | Strength | Weakness |
|---|---|---|---|
| **Retrieval-based** | rank a fixed set of candidate responses | fluent, controllable | cannot say anything new |
| **Generative** (seq2seq) | model $p(\mathbf{r}\mid\mathbf{c})$ | flexible | generic or inconsistent replies |
| **Retrieval-augmented generation** | retrieve passages, then generate from them | grounded, updatable | depends on retrieval quality |

**Formulation (MMI).**
$$\mathbf{r}^\ast=\arg\max_{\mathbf{r}}\big[\log p(\mathbf{r}\mid\mathbf{c})-\lambda\log p(\mathbf{r})\big].$$
*Legend:* $p(\mathbf{r}\mid\mathbf{c})$ response likelihood given the context, $p(\mathbf{r})$ its unconditional likelihood under a language model, $\lambda\ge0$ a penalty weight. *Meaning:* penalize replies that are likely whatever the context. *Reasoning:* Section 4.8 shows it equals a pointwise mutual information between context and reply. *Assumptions:* $p(\mathbf{r})$ is estimated reliably. *Use:* re-ranking beam candidates, or as a training objective. *Example:* with $\lambda=0.5$ a generic reply with $(\log p(r\mid c),\log p(r))=(-2.0,-2.5)$ scores $-0.75$ and a specific one with $(-4.0,-7.0)$ scores $-0.5$, so the specific reply wins (Section 5.2).

**Short example.** To "When does the train leave?" a generic model answers "I do not know"; MMI prefers a reply that actually depends on the question.

**Visual representation.** The family table above; also decoding controls: diversity-promoting sampling (temperature, top-$k$, nucleus or top-$p$, Module 4) and the distinct-$n$ ratio of Section 5.2.

**Practical relevance.** Chat assistants, support bots, voice assistants; evaluation uses human ratings, perplexity, distinct-$n$ and model-based judges.

### 2.4 Text summarization and pointer-generator concepts

**Definition.** **Extractive** summarization selects existing sentences; **abstractive** summarization generates new text. The **pointer-generator** network (Module 4) is an abstractive model that can also copy words from the source.

**Intuition.** A good summary writer paraphrases when it can and quotes exact names and numbers when it must.

**Purpose and significance.** Abstractive models must (i) reproduce rare names and numbers exactly, (ii) avoid repeating themselves, and (iii) stay faithful to the source.

**Detailed explanation.** At each step the output distribution mixes generation and copying through a learned switch $p_{\text{gen}}$. Copying lets the model emit out-of-vocabulary words. A **coverage** vector $\mathbf{c}_t=\sum_{t'<t}\mathbf{a}_{t'}$ and the penalty $\sum_i\min(a_{ti},c_{ti})$ discourage attending to the same text repeatedly.

**Types and classifications.**

| | Plain encoder-decoder | Pointer-generator |
|---|---|---|
| Rare words and names | replaced by `<unk>` | copied from the source |
| Repetition | frequent | reduced with coverage |
| Output space | fixed vocabulary | vocabulary together with source tokens |
| Faithfulness | can hallucinate | biased toward source wording |

**Formulation.**
$$P(w)=p_{\text{gen}}\,P_{\text{vocab}}(w)+(1-p_{\text{gen}})\sum_{i:\,x_i=w}a_i .$$
*Legend:* $p_{\text{gen}}\in[0,1]$ switch, $P_{\text{vocab}}$ softmax over the vocabulary, $a_i$ attention on source position $i$ (the sum collects positions holding word $w$). *Meaning:* probability of a word is its generated mass plus its copied mass. *Reasoning:* a mixture of two distributions is a distribution (Section 4.3). *Assumptions:* attention weights sum to $1$. *Use:* abstractive summarization with names and numbers. *Example:* source "flew to Zagreb today", attention $(0.1,0.1,0.6,0.2)$, $p_{\text{gen}}=0.3$: "Zagreb" is out of vocabulary so $P=0.7\times0.6=0.42$ (Section 5.2).

**ROUGE.** Overlap of a candidate summary with a reference, recall-oriented: $\text{ROUGE-N recall}=\frac{\text{overlapping }n\text{-grams}}{\text{reference }n\text{-grams}}$ and precision uses the candidate count in the denominator; ROUGE-L uses the longest common subsequence. For reference "the police shot the gunman" and candidate "police killed the gunman", ROUGE-1 has precision $3/4$, recall $3/5$, $F_1=0.667$ and ROUGE-2 has $1/3$, $1/4$, $0.286$.

**Short example.** The copy path reproduces "Zagreb" exactly even though no vocabulary entry exists.

**Visual representation.**

```mermaid
flowchart LR
    S["Source tokens"] --> E["Encoder"]
    E --> A["Attention a(i)"]
    E --> V["Vocabulary softmax<br/>P_vocab"]
    A --> G["p_gen switch"]
    V --> M["Mixture<br/>P(w) = p_gen P_vocab +<br/>(1 - p_gen) sum of a(i)"]
    A --> M
    G --> M
    M --> O["Next word"]
```

*Figure 4. The pointer-generator mixes a vocabulary distribution with a copy distribution taken from the attention weights.*

**Practical relevance.** News and report summaries, meeting notes, headline generation; faithfulness checks are essential.

### 2.5 Transformer-based text representation

**Definition.** A Transformer produces a **contextual embedding** for every token: the vector for "bank" differs in "river bank" and "bank loan" because self-attention mixes in neighbouring tokens.

**Intuition.** Each word's meaning is re-computed in light of all the other words around it.

**Purpose and significance.** Pre-training on unlabelled text, then adapting to a task (**transfer learning**), gives strong results with little labelled data.

**Detailed explanation.** *Feature extraction* freezes the model and uses its vectors; *fine-tuning* updates all parameters on the labelled task. A sequence is summarized into one vector by pooling (mean of token vectors or a special `[CLS]` token), and sentence encoders are trained with the contrastive InfoNCE objective (Module 5) so that related texts have high cosine similarity.

**Types and classifications.**

| Family | Attention | Pre-training task | Typical use |
|---|---|---|---|
| **Encoder-only** (BERT-style) | bidirectional | masked language modelling | classification, tagging, sentence embeddings, retrieval |
| **Decoder-only** (GPT-style) | causal (left to right) | next-token prediction | generation, conversation |
| **Encoder-decoder** (T5 and BART style) | bidirectional encoder, causal decoder with cross-attention | denoising or span prediction | translation, summarization |

**Formulation.** Self-attention cost: $O(n^2d)$ time for sequence length $n$ and width $d$. *Legend:* $n$ tokens, $d$ model width. *Meaning:* every token attends to every other token. *Reasoning:* an $n\times n$ score matrix of $d$-dimensional dot products. *Assumptions:* full attention. *Use:* it explains the limit on context length. *Example:* doubling $n$ from 512 to 1024 quadruples the attention cost.

**Short example.** Mean-pool the 8 token vectors of a sentence to get one 768-dimensional vector for classification or retrieval.

**Visual representation.** The family table above; read each row as which attention mask the model uses and which pre-training task shapes its vectors.

**Practical relevance.** Almost every modern NLP system starts from a pre-trained Transformer.

### 2.6 Evaluation challenges in NLP

**Definition.** Evaluation compares system output with a standard of quality; for language the standard is open-ended, so several dimensions must be assessed separately.

**Intuition.** A sentence can be fluent yet false, correct yet awkward, or on topic yet useless.

**Purpose and significance.** A wrong metric steers development toward the wrong target.

**Detailed explanation.** Single references under-represent the valid outputs; metrics can be gamed; test sets leak into pre-training corpora; automatic scores must be validated against human judgement; results should carry confidence intervals over several seeds.

**Types and classifications.**

| Dimension | Meaning | Common measures | Main weakness |
|---|---|---|---|
| **Fluency** | grammatical, natural | perplexity, human rating | low perplexity does not imply truth |
| **Relevance and adequacy** | addresses the input, preserves meaning | BLEU, ROUGE, BERTScore, human rating | overlap penalizes valid paraphrases |
| **Factuality and faithfulness** | claims supported by source or world | entailment or question-answering checks, human fact-checking | hard to automate; hallucination is common |
| **Diversity** | not repetitive or generic | distinct-$n$, self-BLEU | high diversity can be nonsense |
| **Task-specific** | correctness for the application | entity $F_1$, accuracy, exact match, ranking metrics | needs labelled data |

**Formulation.** $\text{distinct-}n=\dfrac{\#\text{unique }n\text{-grams}}{\#\text{all }n\text{-grams}}$. *Legend:* counts over all generated responses. *Meaning:* fraction of non-repeated $n$-grams. *Reasoning:* a generic system repeats itself, lowering the ratio. *Assumptions:* enough responses to compare. *Use:* diversity of generated text. *Example:* three identical replies "i do not know" give distinct-1 $=1/3$ while three different replies give $1.0$ (Section 5.2).

**Short example.** "Police killed the gunman" against the reference "police shot the gunman" is penalized by overlap metrics although the meaning is close.

**Visual representation.** The dimension table above: read each row as a different question that needs its own metric.

**Practical relevance.** Reporting a battery of metrics plus human or factuality checks is standard practice.

### 2.7 Biological sequence data and problem framing

**Definition.** Biology stores information in **sequences** over small alphabets; an **expression profile** is a real vector of gene activities rather than a sequence.

**Intuition.** DNA is a long text in a four-letter alphabet and a protein a text in a twenty-letter alphabet; the same machine-learning problems appear with biological meaning.

**Purpose and significance.** Framing the biological question as a classification, labelling, clustering or representation problem decides which model and metric apply.

**Detailed explanation.** A **motif** is a short recurring pattern, for example a transcription-factor binding site. A **position weight matrix (PWM)** summarizes aligned example sites; $k$-mer counts and learned embeddings turn sequences into model inputs.

**Types and classifications.**

| Data | Alphabet | Typical length | Example |
|---|---|---|---|
| DNA | $\{A,C,G,T\}$ | $10^2$ to $10^9$ bases | `ATGCGATG` |
| RNA | $\{A,C,G,U\}$ | $10^2$ to $10^4$ | transcript |
| Protein | 20 amino acids | $10^2$ to $10^3$ residues | `MKTAYIAK...` |
| Expression profile | real vector, about $2\times10^4$ genes | one per sample | microarray, RNA-seq |

| Biological task | ML formulation | Typical model (module) |
|---|---|---|
| Is this DNA window a promoter or binding site? | binary classification of a window | PWM, CNN, Transformer |
| Which residues form helix, strand or coil? | sequence labelling | CRF, BiLSTM-CRF (Modules 2, 3) |
| Where are genes and exons? | structured prediction with state segments | HMM, CRF (Module 2) |
| Which protein family? | multi-class classification | embeddings plus classifier |
| Which genes or patients group together? | clustering | hierarchical, k-means (Module 7) |
| Property from a learned embedding | representation learning | autoencoder, protein language model (Module 5) |

**Formulation (encodings and PWM).** One-hot: a length-$T$ DNA sequence becomes a $T\times4$ matrix. $k$-mer counts: $4^k$ dimensions ($64$ for $k=3$). PWM with pseudocount $\lambda$:
$$p_j(b)=\frac{\text{count}_j(b)+\lambda}{m+4\lambda},\qquad W_j(b)=\log_2\frac{p_j(b)}{q(b)},\qquad \text{score}(s_1\dots s_L)=\sum_jW_j(s_j).$$
*Legend:* $m$ aligned sites, $j$ column, $b$ a base, $q(b)=0.25$ background probability. *Meaning:* log-odds of "motif" against "background" per position, summed. *Reasoning:* a log-likelihood ratio under a position-independent model (Section 4.6); the pseudocount avoids $\log 0$. *Assumptions:* independent positions, known background. *Use:* motif scanning in $O(TL)$ for a sequence of length $T$. *Example:* for eight synthetic $-10$ promoter-like sites and $\lambda=0.5$, $W_1(T)=\log_2\frac{0.75}{0.25}=1.58$ and $W_1(A)=-2.32$; the consensus `TATAAT` scores $9.69$ (Section 5.5).

**Short example.** The sequence `ATGCGATG` has 6 overlapping 3-mers (`ATG` twice) and reverse complement `CATCGCAT`.

**Visual representation.**

```mermaid
flowchart LR
    S["Raw sequence<br/>DNA, RNA, protein"] --> E["Encoding<br/>one-hot, k-mers,<br/>learned embedding"]
    E --> M["Model<br/>classifier, CRF or HMM,<br/>CNN, Transformer"]
    M --> P["Prediction<br/>label, tags, cluster"]
    P --> V["Validation<br/>homology-aware split,<br/>PR-AUC, MCC"]
```

*Figure 5. A generic bioinformatics pipeline; the encoding and validation stages are where domain knowledge matters most.*

**Practical relevance.** Promoter and binding-site prediction, variant effect, protein function annotation, single-cell analysis.

### 2.8 Classification, clustering, representation learning and structured dependencies in biological data

**Definition.** The three learning modes applied to biological data, together with **sequence prediction**, which exploits the fact that neighbouring positions have dependent labels.

**Intuition.** Neighbouring residues tend to share a secondary-structure state, exons alternate with introns, and a start codon must precede a stop codon; labels are not independent.

**Purpose and significance.** It picks the right model for each biological task and explains why HMMs and CRFs transfer from NLP.

**Detailed explanation.** *Classification:* logistic regression or SVM on $k$-mer or expression features; CNNs learn motif detectors directly (first-layer filters resemble PWMs). *Clustering* (Module 7): group genes with similar expression across conditions or patients and cells into subtypes; because expression profiles care about shape rather than magnitude, a common dissimilarity is $1-r$ with $r$ the Pearson correlation. *Representation learning* (Modules 4 and 5): PCA or autoencoders compress about $2\times10^4$ genes into tens of latent factors; pre-trained protein or DNA language models give embeddings that cluster by function. *Structured dependencies:* an HMM has states (island, background; exon, intron, intergenic) with transition probabilities that favour long runs and forbid impossible orders, decoded by Viterbi. Long-range dependencies (residues far apart in sequence but touching in 3-D structure; distal regulatory elements) motivate attention.

**Types and classifications.** Supervised (site, family, response), unsupervised (expression clusters), self-supervised (masked-residue pre-training), and structured (HMM, CRF).

**Formulation.** For a two-state HMM with hidden state $z_t$ and base $x_t$:
$$p(\mathbf{x},\mathbf{z})=p(z_1)\,p(x_1\mid z_1)\prod_{t=2}^{T}p(z_t\mid z_{t-1})\,p(x_t\mid z_t).$$
*Legend:* $z_t$ hidden state (for example island or other), $x_t$ observed base. *Meaning:* joint probability of states and bases. *Reasoning:* first-order Markov states and conditionally independent emissions. *Assumptions:* Markov structure. *Use:* decode the most probable state path by Viterbi (Section 4.1). *Example:* with GC-rich emissions for "island" and sticky transitions $0.9$, a GC-rich stretch of a sequence is labelled as one island (Section 5.5).

**Short example.** Reading a long genome string, an HMM marks a contiguous GC-rich region instead of flipping at every base.

**Visual representation.**

```mermaid
stateDiagram-v2
    [*] --> Island
    [*] --> Other
    Island --> Island: stay 0.9
    Island --> Other: switch 0.1
    Other --> Other: stay 0.9
    Other --> Island: switch 0.1
```

*Figure 6. Two-state HMM for CpG-island style labelling. Self-loops make states persistent, which is the structured dependency.*

**Practical relevance.** Gene finding, secondary structure, cell-type discovery, protein function prediction.

### 2.9 Data challenges: imbalance, high dimensionality and limited labels

**Definition.** Typical difficulties of biological learning: **class imbalance** (rare positives), **high dimensionality** ($p\gg n$: many more features than samples) and **limited labels** (labels require wet-lab experiments or expert curation).

**Intuition.** Searching for a few needles in a huge haystack, with very few examples of what a needle looks like and a thousand colours to describe each straw.

**Purpose and significance.** They explain why accuracy fails, why models overfit, and why pre-training matters.

**Detailed explanation.** With $0.5\%$ positives, always predicting "negative" is $99.5\%$ accurate. With $p=2\times10^4$ genes and $n$ in the tens, a linear model can fit any labelling, and distances concentrate (Module 7).

**Types and classifications.**

| Challenge | Why it occurs | Consequence | Remedies |
|---|---|---|---|
| **Class imbalance** | true sites, pathogenic variants, disease cases are rare | accuracy dominated by the majority class | class weights, resampling, threshold tuning; judge by precision-recall, MCC, balanced accuracy |
| **High dimensionality ($p\gg n$)** | thousands of genes, few samples | overfitting, unstable features | $L_1$ or $L_2$ regularization, feature selection inside cross-validation, PCA, simple models |
| **Limited labels** | experiments or curation needed | small training sets, label noise | transfer learning, self-supervised pre-training, semi-supervised learning, augmentation (reverse complement), multi-task learning |
| **Batch effects and bias** | different labs, instruments, populations | the model learns the batch | normalization, batch in the split, external cohorts |

**Formulation.** Positive predictive value by Bayes' rule:
$$\text{PPV}=\frac{\text{sens}\cdot\pi}{\text{sens}\cdot\pi+(1-\text{spec})(1-\pi)}.$$
*Legend:* $\pi$ prevalence of positives, sens the true-positive rate, spec the true-negative rate. *Meaning:* the chance that a flagged item is truly positive. *Reasoning:* Section 4.7. *Assumptions:* test sensitivity and specificity are the same in the deployment population. *Use:* explain why precision collapses at low prevalence. *Example:* sens $0.8$, spec $0.99$, $\pi=0.01$ gives $\text{PPV}=0.447$.

**Short example.** A classifier with $99\%$ specificity applied to a $1\%$-prevalence population flags more false positives than true positives.

**Visual representation.** The challenge table; read each row left to right as cause, symptom and cure.

**Practical relevance.** Rare-variant calling, disease screening, off-target prediction.

### 2.10 Model validation, reproducibility and domain-specific evaluation

**Definition.** **Validation** estimates how a model will perform on genuinely new data; **reproducibility** means another team can regenerate the result; **domain-specific evaluation** uses metrics that reflect the scientific use.

**Intuition.** The test set must be as foreign to the model as tomorrow's data will be.

**Purpose and significance.** Biological data contain near-duplicates (related sequences, overlapping windows, the same patient), so ordinary random splits give inflated scores.

**Detailed explanation.** *Homology leakage:* relatives in train and test; cure: split by cluster, family, chromosome or patient. *Selection inside the loop:* choosing top genes on all samples before cross-validation leaks labels; do selection and scaling inside each training fold and use **nested cross-validation** to tune. *Multiple testing:* control the false discovery rate *(supplementary)*. *External validation* on an independent cohort is the strongest evidence. *Reproducibility:* record data version and accession, preprocessing code, seeds, library versions and the exact split; report variability over repeated runs; state limitations.

**Types and classifications.** Random split, group or family split, time or site split, nested cross-validation, external cohort.

**Formulation.**
$$\text{Balanced accuracy}=\tfrac12\Big(\frac{TP}{TP+FN}+\frac{TN}{TN+FP}\Big),\qquad \text{MCC}=\frac{TP\cdot TN-FP\cdot FN}{\sqrt{(TP+FP)(TP+FN)(TN+FP)(TN+FN)}}.$$
*Legend:* confusion counts. *Meaning:* balanced accuracy averages the per-class recalls; MCC is the correlation between prediction and truth, in $[-1,1]$. *Reasoning:* MCC equals the Pearson correlation of two binary variables (Section 4.6). *Assumptions:* binary labels, non-degenerate margins. *Use:* imbalanced problems; PR-AUC is preferred to ROC-AUC when positives are rare because the false-positive rate is diluted by the many negatives. *Example:* $TP=40,FP=60,FN=10,TN=9890$ give $\text{MCC}=0.563$ (Section 10).

**Short example.** Selecting 20 genes on all 60 samples then cross-validating gives $0.93$ accuracy on pure noise; doing the selection inside each fold gives $0.52$ (Section 5.6).

**Visual representation.**

```mermaid
flowchart TD
    D["All samples"] --> G["Cluster by family,<br/>patient or batch"]
    G --> S["Split by group"]
    S --> TR["Training folds<br/>fit scaling, selection,<br/>model"]
    S --> VA["Validation fold<br/>tune hyper-parameters<br/>nested CV"]
    VA --> TE["Held-out test<br/>or external cohort"]
```

*Figure 7. Leakage-safe validation: group the data first, split by group, and fit every preprocessing step on training data only.*

**Practical relevance.** Regulatory and clinical use depends on external validation and documented reproducibility.

### 2.11 Information retrieval: problem formulation and document and query representations

**Definition.** **Ad hoc retrieval**: given a corpus of $N$ documents and a query $q$, return a ranked list of documents ordered by decreasing relevance. Judgments may be binary or graded ($0$ irrelevant to $3$ highly relevant).

**Intuition.** A search engine decides which pages to show first.

**Purpose and significance.** Search, question answering, recommendation and retrieval-augmented generation all begin with retrieval.

**Detailed explanation.** Documents and queries need a representation: **Boolean or bag-of-words** (the set or multiset of terms), the **vector space with TF-IDF** weights, or **dense embeddings** from a neural encoder (Module 5, Section 2.5).

**Types and classifications.** Lexical (exact terms) versus semantic (meaning); sparse versus dense vectors.

**Formulation.**
$$\text{tfidf}(t,d)=\text{tf}(t,d)\cdot\ln\frac{N}{\text{df}(t)},\qquad \cos(\mathbf{u},\mathbf{v})=\frac{\mathbf{u}^\top\mathbf{v}}{\lVert\mathbf{u}\rVert\lVert\mathbf{v}\rVert}.$$
*Legend:* $\text{tf}(t,d)$ count of term $t$ in $d$, $\text{df}(t)$ number of documents containing $t$, $N$ corpus size. *Meaning:* frequent in the document but rare in the corpus means informative. *Reasoning:* the log factor is the inverse document frequency. *Assumptions:* terms are independent, order is ignored. *Use:* classical ranking and as a baseline. *Example:* a term in $3$ of $5$ documents has $\ln(5/3)=0.511$.

**Short example.** The query "neural retrieval" touches only documents containing those words.

**Visual representation.** See the cascade of Figure 9; the query and each document are mapped to vectors and compared.

**Practical relevance.** Web and enterprise search, legal and patent search, question answering.

### 2.12 Sparse retrieval

**Definition.** **Sparse** retrieval uses vectors with one dimension per vocabulary word, almost all zero, stored in an **inverted index** (term to list of documents containing it), scored by TF-IDF or **BM25**.

**Intuition.** A book's index: look up each query word and read only its pages.

**Purpose and significance.** It is fast, exact, interpretable and needs no training; BM25 is the baseline every neural retriever must beat.

**Detailed explanation.** The query touches only the postings of its own terms. BM25 rewards rare terms (IDF), saturates repeated terms, and normalizes for length. Limitation: **vocabulary mismatch**; a query "car" will not match a document that says "automobile".

**Types and classifications.** Boolean, TF-IDF, BM25, query-likelihood language models *(supplementary)*.

**Formulation.**
$$\text{BM25}(q,d)=\sum_{t\in q}\text{IDF}(t)\frac{f(t,d)(k_1+1)}{f(t,d)+k_1\big(1-b+b\frac{\lvert d\rvert}{\text{avgdl}}\big)},\qquad \text{IDF}(t)=\ln\!\Big(\frac{N-n_t+0.5}{n_t+0.5}+1\Big).$$
*Legend:* $f(t,d)$ frequency of $t$ in $d$, $\lvert d\rvert$ length, avgdl mean length, $n_t$ documents containing $t$, $k_1\approx1.2$ saturation, $b\approx0.75$ length normalization. *Meaning:* a sum over query terms of a rarity weight times a saturating, length-normalized term-frequency factor. *Reasoning:* Section 4.4. *Assumptions:* bag of words. *Use:* first-stage retrieval and baseline. *Example:* Section 6 Worked Example 1.

**Short example.** A term repeated $3$ times in a long document does not beat the same term repeated twice in a short one.

**Visual representation.** The comparison table of Section 2.13 (sparse versus dense).

**Practical relevance.** Elasticsearch, Lucene and most production search engines.

### 2.13 Dense retrieval, embedding-based retrieval and semantic matching

**Definition.** A **bi-encoder** encodes the query and each document independently, $\mathbf{q}=f_\theta(q)$, $\mathbf{d}=g_\theta(d)$, and scores them by cosine similarity or dot product. **Semantic matching** compares meaning rather than words.

**Intuition.** Place texts as points in a space so that related meanings are close together.

**Purpose and significance.** It solves vocabulary mismatch ("car" matches "automobile") and powers question answering and duplicate detection.

**Detailed explanation.** Documents are embedded offline, so search is a nearest-neighbour lookup, made sub-linear by **approximate nearest-neighbour (ANN)** indexes (HNSW graphs, inverted-file IVF, product quantization; *supplementary*). Training uses InfoNCE (Module 5) with relevant documents as positives and other documents in the batch, plus mined hard negatives, as negatives. Dense retrieval can miss exact keywords, rare names and numbers, and is harder to interpret.

**Types and classifications.**

| Aspect | Sparse (BM25, TF-IDF) | Dense (bi-encoder) | Hybrid |
|---|---|---|---|
| Representation | high-dimensional, mostly zeros | low-dimensional, all non-zero ($d\approx100$ to $1024$) | both |
| Matching | exact terms | semantic similarity | both |
| Vocabulary mismatch | fails | handled | handled |
| Rare terms, IDs, numbers | strong | weak | strong |
| Training needed | none | labelled pairs or contrastive data | yes |
| Index and speed | inverted index, very fast | ANN index, fast, more memory | two indexes |
| Interpretability | transparent term weights | opaque | partly |
| Domain shift | robust | can degrade out of domain | robust |

**Formulation.**
$$s(q,d)=\frac{\mathbf{q}^\top\mathbf{d}}{\lVert\mathbf{q}\rVert\lVert\mathbf{d}\rVert},\qquad \mathcal{L}=-\log\frac{\exp\big(s(q,d^+)/\tau\big)}{\sum_{j}\exp\big(s(q,d_j)/\tau\big)}.$$
*Legend:* $d^+$ a relevant document, $d_j$ all candidates in the batch including $d^+$, $\tau$ temperature. *Meaning:* score by angle; train so the relevant document has the largest similarity. *Reasoning:* the loss is a softmax cross-entropy over candidates. *Assumptions:* the training pairs represent real relevance; negatives are genuinely non-relevant. *Use:* training and scoring bi-encoders. *Example:* with toy embeddings, $\mathbf{q}=(0.6,0.8)$ and $\mathbf{d}_5=(0.7,0.7)$ give cosine $0.990$ (Section 5.3).

**Short example.** In a toy six-document corpus the query "car" has non-zero TF-IDF score for only 2 documents, but a latent (SVD) representation also reaches the "automobile" documents (Section 5.4).

**Visual representation.** The sparse-versus-dense table above; read each row as a property that favours one retriever.

**Practical relevance.** Enterprise search, retrieval-augmented generation, duplicate detection, recommendation.

### 2.14 Similarity scoring, candidate retrieval versus reranking *(supplementary context)*

**Definition.** A **cascade** uses a cheap, recall-oriented first stage (candidate retrieval) and an expensive, precision-oriented second stage (**reranking**).

**Intuition.** First skim the library shelves, then read the few shortlisted books carefully.

**Purpose and significance.** Scoring every document with an expensive model is impossible for large collections.

**Detailed explanation.** **Hybrid retrieval** combines rankings, for example by weighted score addition or **reciprocal rank fusion** $\text{RRF}(d)=\sum_r\frac1{k+\text{rank}_r(d)}$ *(supplementary)*. A **cross-encoder** reads query and document jointly and is the usual reranker. **Learning to rank** trains rerankers with pointwise, pairwise or listwise losses.

**Types and classifications.**

| | Bi-encoder | Cross-encoder |
|---|---|---|
| Input | query and document encoded separately | query and document concatenated and encoded jointly |
| Interaction | only at the final similarity | token-level attention between query and document |
| Cost | $O(1)$ similarity per document after offline encoding | one Transformer pass per (query, document) pair |
| Role | candidate retrieval | reranking a short list |
| Accuracy | good | usually best |

**Formulation.** RRF: $\text{RRF}(d)=\sum_{r}\dfrac{1}{k+\text{rank}_r(d)}$. *Legend:* $r$ indexes rankers, $\text{rank}_r(d)$ the position of $d$ in ranker $r$, $k$ a smoothing constant (commonly $60$). *Meaning:* documents ranked high by several rankers rise. *Reasoning:* reciprocal ranks reward top positions and ignore incomparable raw scores. *Assumptions:* each ranker is reasonably good. *Use:* hybrid fusion. *Example:* two rankings of four items with $k=60$ fuse to the order $(y,x,w,z)$ (Section 5.3).

**Short example.** Stage 1 returns 100 candidates with recall $0.95$; stage 2 reorders them so the best ten are shown.

**Visual representation.**

```mermaid
flowchart LR
    Q["Query"] --> F["Stage 1: candidate retrieval<br/>BM25 and/or dense ANN<br/>millions to top 1000"]
    F --> RR["Stage 2: reranking<br/>cross-encoder or<br/>learning-to-rank<br/>top 100 to top 10"]
    RR --> OUT["Ranked results<br/>optionally to a generator, RAG"]
```

*Figure 8. Two-stage retrieval: the first stage is cheap and recall-oriented, the second expensive and precision-oriented.*

**Practical relevance.** Every large-scale search and retrieval-augmented system.

### 2.15 Evaluation of ranked retrieval

**Definition.** Ranking metrics score an ordered list against relevance judgments, where $\text{rel}_i$ is the relevance at rank $i$ and $R$ the number of relevant documents in the collection.

**Intuition.** A relevant document at rank 1 is worth more than the same document at rank 50.

**Purpose and significance.** Different applications need different metrics: recall for first-stage retrieval, reciprocal rank for one-answer tasks, nDCG for graded relevance.

**Detailed explanation.** Precision and recall trade off: returning more documents raises recall and usually lowers precision. AP needs binary relevance and a known $R$; nDCG uses graded gains and does not need $R$.

**Types and classifications.**

| Measure | Formula | Notes |
|---|---|---|
| **Precision@k** | $\dfrac{\#\text{relevant in top }k}{k}$ | ignores order inside top $k$ and recall |
| **Recall@k** | $\dfrac{\#\text{relevant in top }k}{R}$ | important for first-stage retrieval |
| **Average precision (AP)** | $\dfrac1R\sum_{i:\ \text{rel}_i=1}P@i$ | rewards early relevant items; MAP is its mean over queries |
| **Reciprocal rank (RR)** | $1/\text{rank of the first relevant}$ | MRR is the mean over queries |
| **DCG@k** | $\sum_{i=1}^{k}\dfrac{\text{rel}_i}{\log_2(i+1)}$ | graded relevance; position discount |
| **nDCG@k** | $\text{DCG@}k/\text{IDCG@}k$ | normalized by the ideal ordering, in $[0,1]$ |

**Formulation.** $\text{nDCG@}k=\text{DCG@}k/\text{IDCG@}k$. *Legend:* IDCG is the DCG of the ideal ordering of the same documents. *Meaning:* how close the ranking is to the best possible. *Reasoning:* the ideal order maximizes DCG (Section 4.5), so the ratio is at most $1$. *Assumptions:* gains $\text{rel}_i$ are non-negative (linear gain used here; $2^{\text{rel}}-1$ is also common). *Use:* graded relevance. *Example:* relevances $(3,3,1,2,0)$ give $\text{nDCG@}3=0.915$ (Section 6).

**Short example.** Two queries with relevant documents at ranks $(1,3,4)$ and $(2,5)$ give $\text{AP}=0.806$ and $0.45$, so MAP $=0.628$ (Section 5.4).

**Visual representation.** The metric table above; each row differs in what it rewards (coverage, first hit, early hits, graded order).

**Practical relevance.** Benchmarking search engines and retrievers.

### 2.16 Connecting learned representations and sequence models to retrieval

**Definition.** Learned text representations (Module 5) are the building block of dense retrieval and semantic matching; sequence models (Modules 3 and 4) rewrite queries, generate answers from retrieved passages (**retrieval-augmented generation, RAG**) and summarize results.

**Intuition.** Retrieval finds the evidence; generation writes the answer from it.

**Purpose and significance.** Grounding generation in retrieved documents reduces hallucination and keeps knowledge updatable.

**Detailed explanation.** Contrastive training aligns queries with relevant passages (Section 2.13); clustering (Module 7) groups search results and builds ANN indexes; summarization (Section 2.4) condenses retrieved text.

**Types and classifications.** Retrieve-then-read, retrieve-then-generate (RAG), query expansion and rewriting.

**Formulation.** RAG factorizes $p(\mathbf{y}\mid x)\approx\sum_{d\in\text{top-}k}p(d\mid x)\,p(\mathbf{y}\mid x,d)$. *Legend:* $x$ the question, $d$ a retrieved passage, $\mathbf{y}$ the answer. *Meaning:* the answer is generated given each retrieved passage, weighted by retrieval score. *Reasoning:* marginalizing over a latent evidence document. *Assumptions:* retrieved passages contain the answer. *Use:* question answering. *Example:* if the best passage has retrieval weight $0.7$, its answer distribution dominates the mixture.

**Short example.** A question is encoded, the top passages are fetched, and a decoder produces a sentence quoting them.

**Visual representation.** Figure 8 (cascade) ending in a generator.

**Practical relevance.** Customer-support assistants, enterprise question answering, scientific literature search.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 Why structure matters in tagging

Under BIO coding the legal transition set is: `O`$\to$`O`, `B-X`; `B-X`$\to$`I-X`, `O`, any `B-Y`; `I-X`$\to$`I-X`, `O`, any `B-Y`. Illegal: `O`$\to$`I-X` and `B-X` or `I-X` $\to$ `I-Y` with $Y\ne X$. A linear-chain CRF or an HMM gives illegal transitions a score of $-\infty$ (or a tiny probability), so Viterbi decoding never returns them. Independent per-token argmax ignores the neighbours: in Section 5.2 the token-wise argmax gives `O I-PER I-PER`, which is not a legal sequence, while Viterbi returns `O B-PER I-PER`. Cost: per-token softmax $O(TL)$, Viterbi $O(TL^2)$.

### 3.2 The shared NLP pipeline and the three output heads

Tokenize (BPE), embed, encode with a Transformer, then attach a head: a tag classifier (one output per token), a decoder (output sequence), or a pooled vector with a similarity or relevance score. Changing the application changes the head and the loss, not the representation. This is why one pre-trained encoder serves tagging, matching and retrieval.

### 3.3 Generation versus evaluation

Generation models are trained with cross-entropy against **one** reference (teacher forcing) but are used with search (beam search, sampling) and judged against **possibly several** references or by humans. Three gaps follow: exposure bias (the model never sees its own mistakes in training), mode-seeking (beam search favours generic outputs; Section 2.3) and metric mismatch (overlap is not meaning). Each gap is a reason to use several metrics and to inspect samples.

### 3.4 Bioinformatics modelling workflow

1. Frame the task (Section 2.7). 2. Encode the sequence (one-hot, $k$-mers, embedding). 3. Choose a model whose structure matches the label (window classifier, sequence labeller, clustering). 4. Handle imbalance and $p\gg n$ (Section 2.9). 5. Validate with group-aware splits and nested cross-validation (Section 2.10). 6. Report imbalance-robust metrics, external validation and reproducibility details. Steps 5 and 6 decide whether the number can be believed.

### 3.5 Retrieval mechanics and cost

With an inverted index, BM25 touches only the postings of the query terms, $O\big(\sum_{t\in q}\lvert\text{postings}(t)\rvert\big)$. Exact dense scoring costs $O(Nd)$ per query, reduced by ANN indexes at some loss of recall. A cross-encoder costs one Transformer pass per pair, so it is applied to a short list only. Overall design rule: use the cheapest component that gives enough **recall** first, then spend compute on **precision** at the top.

### 3.6 Assumptions and boundary conditions

| Method | Key assumption | What happens if it fails |
|---|---|---|
| CRF or HMM tagging | labels depend mainly on neighbours | long-range label dependence is missed |
| BLEU, ROUGE | surface overlap tracks quality | paraphrases are penalized, unfaithful text rewarded |
| PWM | positions independent, known background | correlated positions and the reverse strand missed |
| HMM state model | first-order Markov states | long-range structure missed |
| BM25 | bag of words, query terms appear in relevant text | vocabulary mismatch gives zero score |
| Dense retrieval | training pairs resemble the deployment domain | out-of-domain degradation |
| Random split validation | samples independent | near-duplicates inflate scores |

---

## 4. Mathematical Foundations and Derivations

### 4.1 Viterbi recursion (algorithm, exactness and cost)

**Statement.** For a chain model with score $s(\mathbf{y})=\sum_{t=1}^{T}\big[a(y_{t-1},y_t)+e_t(y_t)\big]$, the maximum can be computed exactly in $O(TL^2)$ time.

**Symbols.** $a$ transition score (with $a(y_0,y_1)$ the start score), $e_t$ emission or feature score, $L$ labels, $\delta_t(j)$ the best score of any prefix ending in label $j$ at position $t$.

**Derivation.** Define $\delta_1(j)=a(y_0,j)+e_1(j)$. Any best prefix of length $t$ ending in $j$ must have a best prefix of length $t-1$ ending in some $i$ (otherwise swapping in a better prefix would improve the whole, contradicting optimality), so
$$\delta_t(j)=e_t(j)+\max_{i}\big[\delta_{t-1}(i)+a(i,j)\big],\qquad \psi_t(j)=\arg\max_i\big[\delta_{t-1}(i)+a(i,j)\big].$$
The best total score is $\max_j\delta_T(j)$ and the path is recovered by following $\psi$ backwards. Each of $T\times L$ entries needs a maximum over $L$ predecessors, so the cost is $O(TL^2)$ time and $O(TL)$ memory for the back-pointers.

**Interpretation.** Dynamic programming replaces the $L^T$ possible sequences by $TL^2$ operations. Setting an illegal transition score to $-\infty$ removes it from every maximum, which is how BIO legality is enforced. Worked trace: Section 6, Worked Example 2.

### 4.2 BLEU: clipping and the brevity penalty

**Statement.** Clipped precision satisfies $0\le p_n\le1$; without clipping a degenerate candidate can reach $1$.

**Derivation.** Take candidate "the the the the" and a reference containing "the" twice. Unclipped precision is $4/4=1$. Clipped: $\sum_g\min(4,2)=2$ over $4$, so $p_1=0.5$ (Section 5.1). Clipping caps each candidate $n$-gram's credit at its reference count, so the numerator is at most the number of reference $n$-grams that exist, preventing credit for repetition.

Precision alone rewards short outputs: a one-word candidate that appears in the reference has $p_1=1$. The brevity penalty fixes this. For $c<r$,
$$\text{BP}=e^{1-r/c}<1,\qquad \text{for }c\ge r:\ \text{BP}=1 .$$
Because $\text{BP}\to e^{1-r/c}$ decreases smoothly as $c/r$ falls, a candidate of length $c=5$ against $r=8$ is multiplied by $e^{1-1.6}=0.549$ (Section 5.1). The geometric mean $\exp\big(\sum_nw_n\log p_n\big)$ equals $0$ as soon as one $p_n=0$, which explains why unsmoothed sentence-level BLEU-4 is often exactly $0$.

**Interpretation.** BLEU is a precision measure made fair to short outputs; it has no recall term, so it is meant for corpus-level comparison.

### 4.3 The pointer-generator output is a distribution

**Statement.** If $P_{\text{vocab}}$ and the attention $\mathbf{a}$ are distributions and $p_{\text{gen}}\in[0,1]$ then $P(w)$ is a distribution over the extended vocabulary.

**Derivation.** Non-negativity is immediate. Summing over all words $w$ in the extended vocabulary,
$$\sum_wP(w)=p_{\text{gen}}\sum_wP_{\text{vocab}}(w)+(1-p_{\text{gen}})\sum_w\sum_{i:x_i=w}a_i=p_{\text{gen}}\cdot1+(1-p_{\text{gen}})\sum_ia_i=1 .$$
The double sum over $w$ and $i$ with $x_i=w$ visits each source position exactly once, giving $\sum_ia_i=1$. A word absent from the vocabulary has $P_{\text{vocab}}(w)=0$, so its probability is purely the copy term $(1-p_{\text{gen}})\sum a_i$.

**Interpretation.** Copying adds probability mass to source words without taking mass from a normalized vocabulary distribution except through the mixing weight.

### 4.4 BM25: saturation, length normalization, positive IDF

**Statement.** The term-frequency factor $g(f)=\dfrac{f(k_1+1)}{f+k_1K}$ with $K=1-b+b\lvert d\rvert/\text{avgdl}$ is increasing and concave in $f$ and tends to $k_1+1$.

**Derivation.** $g(0)=0$. Differentiating, $g'(f)=\dfrac{(k_1+1)\,k_1K}{(f+k_1K)^2}>0$, and $g''(f)<0$, so $g$ increases with diminishing returns. As $f\to\infty$, $g(f)\to k_1+1$. So no number of repetitions can add more than $\text{IDF}(t)(k_1+1)$ to the score. The factor $K$ scales the half-saturation point: $g=\tfrac{k_1+1}{2}$ at $f=k_1K$, so a long document ($K>1$) needs more occurrences to reach the same credit; $b=0$ switches length normalization off ($K=1$) and $b=1$ applies it fully ($K=\lvert d\rvert/\text{avgdl}$). Finally $\text{IDF}(t)=\ln\big(\frac{N-n_t+0.5}{n_t+0.5}+1\big)>0$ because the fraction is positive and the "$+1$" puts the argument above $1$; a term in every document ($n_t=N$) gets $\ln(0.5/(N+0.5)+1)\approx0$.

**Interpretation.** BM25 stops "keyword stuffing" and favours concise matching documents. Worked numbers: Section 6, Worked Example 1.

### 4.5 DCG is maximized by the ideal ordering; nDCG and AP are bounded

**Statement.** For non-negative gains, sorting documents by decreasing relevance maximizes $\text{DCG@}k$, so $0\le\text{nDCG@}k\le1$.

**Derivation.** The discounts $1/\log_2(i+1)$ decrease with rank $i$. By the **rearrangement inequality**, $\sum_i\text{rel}_{\pi(i)}w_i$ with decreasing weights $w_i$ is largest when the gains are also in decreasing order. Hence $\text{DCG@}k\le\text{IDCG@}k$, and non-negativity gives the lower bound $0$. For AP, every $P@i\le1$ and the sum has $R$ terms divided by $R$, so $\text{AP}\le1$, with equality only when all relevant documents occupy ranks $1..R$.

**Interpretation.** nDCG$=1$ means the ordering is as good as any ordering of these documents can be, though it says nothing about relevant documents missing from the list.

### 4.6 PWM as a log-likelihood ratio; MCC as a correlation

**PWM.** Assume a window $s_1\dots s_L$ is drawn either from the motif model $\prod_jp_j(s_j)$ or from the background $\prod_jq(s_j)$. The log-likelihood ratio is
$$\log\frac{\prod_jp_j(s_j)}{\prod_jq(s_j)}=\sum_j\log\frac{p_j(s_j)}{q(s_j)}=\sum_jW_j(s_j).$$
Using $\log_2$ gives bits. The pseudocount $\lambda$ in $p_j(b)=\frac{c_j(b)+\lambda}{m+4\lambda}$ keeps $p_j(b)>0$, so $W_j(b)$ is finite; the four probabilities still sum to $\frac{m+4\lambda}{m+4\lambda}=1$.

**MCC.** Treat truth $Y$ and prediction $\hat Y$ as $0/1$ variables over $n$ cases. Then $E[Y\hat Y]=TP/n$, $E[Y]=(TP+FN)/n$, $E[\hat Y]=(TP+FP)/n$, so
$$\text{cov}=\frac{TP}{n}-\frac{(TP+FN)(TP+FP)}{n^2}=\frac{n\,TP-(TP+FN)(TP+FP)}{n^2}=\frac{TP\cdot TN-FP\cdot FN}{n^2},$$
using $n=TP+FP+FN+TN$ and expanding. Variances are $\text{var}(Y)=\frac{(TP+FN)(TN+FP)}{n^2}$ and $\text{var}(\hat Y)=\frac{(TP+FP)(TN+FN)}{n^2}$, so the Pearson correlation is exactly the MCC formula of Section 2.10.

**Interpretation.** MCC is high only if prediction agrees with truth on both classes; it is $0$ for a constant prediction.

### 4.7 Precision at low prevalence (Bayes)

**Derivation.** Let $\pi=P(\text{positive})$. A flagged case is a true positive with probability $\text{sens}\cdot\pi$ and a false positive with probability $(1-\text{spec})(1-\pi)$. Bayes' rule,
$$\text{PPV}=P(\text{pos}\mid\text{flag})=\frac{\text{sens}\,\pi}{\text{sens}\,\pi+(1-\text{spec})(1-\pi)} .$$
Worked numbers: sens $0.8$, spec $0.99$, $\pi=0.01$ gives $\frac{0.008}{0.008+0.0099}=0.447$. Even with $99\%$ specificity, the many negatives generate more false alarms than the few positives generate hits.

**Interpretation.** At small $\pi$ the denominator is dominated by $(1-\text{spec})(1-\pi)$, so PPV falls roughly in proportion to $\pi$. This is why ROC curves (which use the false-positive *rate*) look optimistic and PR curves do not.

### 4.8 MMI as pointwise mutual information

**Derivation.** By Bayes, $p(\mathbf{r}\mid\mathbf{c})=\frac{p(\mathbf{c}\mid\mathbf{r})p(\mathbf{r})}{p(\mathbf{c})}$. Taking logs with $\lambda=1$,
$$\log p(\mathbf{r}\mid\mathbf{c})-\log p(\mathbf{r})=\log p(\mathbf{c}\mid\mathbf{r})-\log p(\mathbf{c})=\text{PMI}(\mathbf{c},\mathbf{r}).$$
The score for general $\lambda$ equals $(1-\lambda)\log p(\mathbf{r}\mid\mathbf{c})+\lambda\,\big[\log p(\mathbf{r}\mid\mathbf{c})-\log p(\mathbf{r})\big]$, a blend of likelihood and mutual information. A reply that is probable under every context has high $p(\mathbf{r})$, so its PMI is small and it is demoted.

**Interpretation.** MMI asks "how much does this context raise the probability of this reply?" rather than "how probable is the reply?".

---


## 5. Executable Models (Python)

All programs use numpy, scikit-learn and the standard library, with fixed seeds; the outputs below are the real captured outputs.

### 5.1 BLEU, ROUGE and entity-level F1

**Pseudocode.**

```text
clipped_match: sum over n-grams of min(count_c, count_r)
BLEU = BP * exp(mean of log p_n); return 0 if any p_n has no match
BP = exp(1 - r/c) when the candidate is shorter than the reference
ROUGE-N: precision = match/cand n-grams, recall = match/ref n-grams
spans(tags): scan BIO tags, close an entity when it stops
entity P, R, F1 from the set of exactly matching (start,end,type)
```

```python
import math
import numpy as np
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

# 1. BLEU with clipping and the brevity penalty
cand = "the cat sat on the mat".split()
ref = "the cat is on the mat".split()
print([clipped_match(cand, ref, n) for n in (1, 2, 3, 4)])
print(round(bleu(cand, ref, 2), 4), bleu(cand, ref, 4))
dg = "the the the the".split()
print("degenerate p1", clipped_match(dg, ref, 1))
print("BP c=5 r=8", round(math.exp(1 - 8 / 5), 4))

# 2. ROUGE-N and entity-level F1 from BIO tags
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
degenerate p1 (2, 4)
BP c=5 r=8 0.5488
1 [0.75, 0.6, 0.667]
2 [0.333, 0.25, 0.286]
2 0.667 0.667 0.667
0.875
```

**Reading the output.** The clipped counts $(5,6),(3,5),(1,4),(0,3)$ give $\text{BLEU-2}=0.7071$ and unsmoothed BLEU-4 $=0$. "the the the the" matches only $2$ of $4$ unigrams after clipping. A candidate of length $5$ against a reference of length $8$ has $\text{BP}=0.5488$. ROUGE-1 is $(0.75,0.6,0.667)$ and ROUGE-2 $(0.333,0.25,0.286)$ for precision, recall and $F_1$. For the NER example $TP=2$ and $P=R=F_1=0.667$ whereas token accuracy is $0.875$.

**Complexity.** $n$-gram counting is $O(\lvert\text{cand}\rvert+\lvert\text{ref}\rvert)$ per order; entity extraction is $O(T)$. **Edge cases:** an empty candidate divides by zero; no $n$-gram of order $n$ (a sentence shorter than $n$) gives an empty precision; unsmoothed BLEU-4 is $0$ for any sentence with no matching 4-gram.

### 5.2 Constrained Viterbi, pointer-generator mixture, MMI and distinct-n

**Pseudocode.**

```text
E[t][y]: log emission; T[i][j]: log transition (illegal: -inf)
delta[1] = start + E[1]
delta[t][j] = E[t][j] + max_i(delta[t-1][i] + T[i][j]); store argmax
backtrack from argmax of delta[T]
pointer-generator: P(w) = pgen*Pvocab(w) + (1-pgen)*sum of a_i
MMI score = log p(r|c) - lambda * log p(r)
distinct-n = unique n-grams / all n-grams
```

```python
import numpy as np

# 3. Viterbi with and without the BIO constraint (3 tags)
tags = ["O", "B-PER", "I-PER"]
# log-scores (emission) for the 3 tokens "met Ann Lee" -> O B I
E = np.log(np.array([[0.80, 0.15, 0.05],     # met
                     [0.30, 0.30, 0.40],     # Ann
                     [0.10, 0.20, 0.70]]))   # Lee
print("argmax", [tags[i] for i in E.argmax(1)])
T = np.log(np.array([[0.70, 0.30, 1e-9],     # from O
                     [0.30, 0.10, 0.60],     # from B-PER
                     [0.40, 0.10, 0.50]]))   # from I-PER
start = np.log(np.array([0.7, 0.3, 1e-9]))   # I cannot start
d = start + E[0]
back = []
for t in range(1, 3):
    s = d[:, None] + T + E[t][None, :]
    back.append(s.argmax(0))
    d = s.max(0)
path = [int(d.argmax())]
for b in reversed(back):
    path.append(int(b[path[-1]]))
print("viterbi", [tags[i] for i in path[::-1]],
      round(float(d.max()), 3))

# 4. Pointer-generator: copy probability of an unseen word
src = "flew to Zagreb today".split()
a = np.array([0.1, 0.1, 0.6, 0.2])           # attention weights
pgen, pvocab_to = 0.3, 0.05
p_zag = (1 - pgen) * a[src.index("Zagreb")]  # not in vocabulary
p_to = pgen * pvocab_to + (1 - pgen) * a[src.index("to")]
print("P(Zagreb)", round(p_zag, 3), "P(to)", round(p_to, 4))

# 5. MMI re-ranking of dialogue replies (lambda = 0.5)
cands = {"I do not know": (-2.0, -2.5),
         "the train leaves at six": (-4.0, -7.0)}
lam = 0.5
for r, (lc, lr) in cands.items():
    print(r, "| MLE", lc, "| MMI", round(lc - lam * lr, 3))

# 6. Distinct-n diversity of two response sets
def distinct(sents, n):
    g = [tuple(s[i:i + n]) for s in sents
         for i in range(len(s) - n + 1)]
    return len(set(g)) / len(g)
generic = [s.split() for s in ["i do not know", "i do not know",
                               "i do not know"]]
varied = [s.split() for s in ["i do not know", "it leaves at six",
                              "ask the driver"]]
print("distinct-1", round(distinct(generic, 1), 3),
      round(distinct(varied, 1), 3))
print("distinct-2", round(distinct(generic, 2), 3),
      round(distinct(varied, 2), 3))
```

*Output:*

```text
argmax ['O', 'I-PER', 'I-PER']
viterbi ['O', 'B-PER', 'I-PER'] -3.855
P(Zagreb) 0.42 P(to) 0.085
I do not know | MLE -2.0 | MMI -0.75
the train leaves at six | MLE -4.0 | MMI -0.5
distinct-1 0.333 1.0
distinct-2 0.333 1.0
```

**Reading the output.** Token-wise argmax gives `O I-PER I-PER`, an illegal sequence (a person continuation with no start). Viterbi with a near-zero transition into `I-PER` from `O` and a near-zero start for `I-PER` returns `O B-PER I-PER` with log score $-3.855$ (probability $0.0212$). "Zagreb" is not in the vocabulary, so $P=0.7\times0.6=0.42$ comes entirely from copying, and $P(\text{to})=0.3(0.05)+0.7(0.1)=0.085$ mixes both paths. MMI changes the choice from the generic reply (MLE $-2.0$ against $-4.0$) to the specific one ($-0.75$ against $-0.5$). Three identical replies have distinct-1 and distinct-2 equal to $0.333$; three different replies have $1.0$.

**Complexity.** Viterbi $O(TL^2)$. **Edge cases:** use log-space to avoid underflow; exact $-\infty$ in numpy needs care in subtraction (so $10^{-9}$ is used here); ties are broken by the lowest index.

### 5.3 BM25, ranking metrics, toy dense matching, inverted index and RRF

**Pseudocode.**

```text
IDF(t) = ln((N - n_t + 0.5)/(n_t + 0.5) + 1), avgdl = mean length
BM25(d) = sum over query terms of IDF * f(k1+1)/(f + k1*K_d)
rank by score; DCG = sum rel_i/log2(i+1); nDCG = DCG/IDCG
AP over binary hits; RR = 1/rank of first hit
cosine(query, document embeddings)
inverted index: term -> list of documents; score only touched ones
RRF: add 1/(60 + rank) from each ranker, sort by the total
```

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

# 1. BM25 ranking and ranking metrics (graded and binary)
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

# 2. Toy dense matching with 2-D embeddings
E = np.array([[.9, .1], [.8, .6], [.2, .8], [.9, -.4], [.7, .7]])
q = np.array([.6, .8])
cos = E @ q / (np.linalg.norm(E, axis=1) * np.linalg.norm(q))
print(cos.round(3), [f"d{i+1}" for i in (-cos).argsort()])

# 3. Inverted index: postings touched by the query
index = {}
for k, d in docs.items():
    for t in set(d):
        index.setdefault(t, []).append(k)
print({t: index[t] for t in query})
touched = set(sum((index[t] for t in query), []))
print("scored", sorted(touched), "of", N)

# 4. Reciprocal rank fusion (k = 60) of two rankings
A = ["x", "y", "z", "w"]
B = ["y", "w", "x", "z"]
rrf = {}
for rk in (A, B):
    for i, d in enumerate(rk, 1):
        rrf[d] = rrf.get(d, 0) + 1 / (60 + i)
print({d: round(v, 5) for d, v in rrf.items()})
print(sorted(rrf, key=rrf.get, reverse=True))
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
{'neural': ['d1', 'd2', 'd5'], 'retrieval': ['d2', 'd3', 'd5']}
scored ['d1', 'd2', 'd3', 'd5'] of 5
{'x': 0.03227, 'y': 0.03252, 'z': 0.0315, 'w': 0.03175}
['y', 'x', 'w', 'z']
```

**Reading the output.** BM25 ranks d2, d5, d1, d3, d4 with scores $1.2625,1.2251,0.5784,0.5300,0$; nDCG@3 $=0.9152$, nDCG@5 $=0.989$, P@3 $=R@3=0.667$, AP $=0.9167$, RR $=1$. The toy dense ranking is d5, d2, d3, d1, d4: it puts d3 above d1, which agrees with the graded judgments. The inverted index shows that scoring touches $4$ of $5$ documents (d4 is never visited). RRF with $k=60$ fuses the rankings $(x,y,z,w)$ and $(y,w,x,z)$ into $(y,x,w,z)$ with totals $0.03252,0.03227,0.03175,0.0315$.

**Complexity.** BM25 $O(\sum_{t\in q}\lvert\text{postings}(t)\rvert)$; exact dense scoring $O(Nd)$; RRF $O(\sum_r\lvert\text{list}_r\rvert)$. **Edge cases:** a query term absent from the corpus has $n_t=0$ and IDF $=\ln(N/0.5+1)$ but contributes $0$ because $f=0$; if $R=0$ then recall and AP are undefined; IDF never goes negative thanks to the "$+1$".

### 5.4 Vocabulary mismatch, MAP and MRR, and the two-stage cascade

**Pseudocode.**

```text
TF-IDF matrix X for 6 short documents; query vector "car"
latent space: truncated SVD of X with 2 components (LSA)
compare cosine scores in the two spaces
AP(rels) = mean of precision at each relevant rank; MAP, MRR
cascade: recall@k of stage 1 for k = 2, 4, 6
rerank the top 6 ideally and compare P@3 before and after
```

```python
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.decomposition import TruncatedSVD

# 5. Vocabulary mismatch: TF-IDF versus latent semantic indexing
corpus = ["car engine repair garage",
          "automobile engine repair garage",
          "automobile tyre repair shop",
          "pasta sauce cooking kitchen",
          "recipe pasta kitchen cooking",
          "car tyre shop"]
vec = TfidfVectorizer()
X = vec.fit_transform(corpus)
qv = vec.transform(["car"])
sparse_cos = (X @ qv.T).toarray().ravel()
svd = TruncatedSVD(2, algorithm="arpack", random_state=0)
Z = svd.fit_transform(X)
zq = svd.transform(qv)
dense_cos = Z @ zq.ravel() / (np.linalg.norm(Z, axis=1)
                              * np.linalg.norm(zq))
print("tfidf ", sparse_cos.round(3))
print("latent", dense_cos.round(3))
nz = lambda v: [i + 1 for i in range(6) if v[i] > 0.5]
print("tfidf  score>0.5:", nz(sparse_cos))
print("latent score>0.5:", nz(dense_cos))

# 6. MAP and MRR over two queries
def ap(rels):
    hits = [i + 1 for i, r in enumerate(rels) if r]
    return sum((j + 1) / h for j, h in enumerate(hits)) / len(hits)
q1 = [1, 0, 1, 1, 0, 0]
q2 = [0, 1, 0, 0, 1, 0]
print("AP", round(ap(q1), 4), round(ap(q2), 4),
      "MAP", round((ap(q1) + ap(q2)) / 2, 4))
rr = lambda r: 1 / (r.index(1) + 1)
print("MRR", round((rr(q1) + rr(q2)) / 2, 3))

# 7. Two-stage cascade: candidate recall versus final precision
first = [1, 0, 1, 0, 1, 0, 0, 0]      # stage-1 order, 3 relevant
R = 3
for k in (2, 4, 6):
    print("stage1 recall@%d" % k, round(sum(first[:k]) / R, 3))
short = first[:6]                     # rerank the top 6 only
re = sorted(short, reverse=True)      # ideal reranker
print("rerank P@3", round(sum(re[:3]) / 3, 3),
      "before", round(sum(short[:3]) / 3, 3))
```

*Output:*

```text
tfidf  [0.519 0.    0.    0.    0.    0.577]
latent [1. 1. 1. 0. 0. 1.]
tfidf  score>0.5: [1, 6]
latent score>0.5: [1, 2, 3, 6]
AP 0.8056 0.45 MAP 0.6278
MRR 0.75
stage1 recall@2 0.333
stage1 recall@4 0.667
stage1 recall@6 1.0
rerank P@3 1.0 before 0.667
```

**Reading the output.** With TF-IDF only documents 1 and 6 (which contain the word "car") have non-zero similarity ($0.519$ and $0.577$). In the 2-component latent space documents 1, 2, 3 and 6 all score $1.0$ and the two cooking documents score $0$, so the "automobile" documents 2 and 3 are retrieved although they never contain "car". For two queries with relevant ranks $(1,3,4)$ and $(2,5)$, AP is $0.8056$ and $0.45$, MAP $0.6278$, MRR $0.75$. Stage-1 recall is $0.333,0.667,1.0$ at $k=2,4,6$; reranking only the top $6$ lifts P@3 from $0.667$ to $1.0$, but cannot recover relevant documents beyond the first stage's list.

**Complexity.** SVD on a $n\times V$ matrix is $O(nVk)$ for rank $k$ with iterative solvers. **Edge cases:** an out-of-vocabulary query has an all-zero vector (cosine undefined); LSA is a tiny stand-in for a neural encoder and works here because the corpus is clean.

### 5.5 $k$-mers, PWM scanning, a CpG-style HMM and imbalanced classification

**Pseudocode.**

```text
kmers(s,k): all substrings of length k; reverse complement of s
PWM: W[j][b] = log2((count+lam)/(m+4*lam)/0.25); score = sum of W
two-state HMM (island, other): log emissions, sticky transitions
Viterbi path over the bases of a 20-base sequence
simulate 3% positives, 5 features, 2 carry signal
logistic regression, plain and class_weight=balanced
report accuracy, recall, precision, MCC, PR-AUC on held-out half
```

```python
import math
import numpy as np
from collections import Counter
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (average_precision_score,
                             matthews_corrcoef, recall_score,
                             precision_score, accuracy_score)
from sklearn.model_selection import (cross_val_score, KFold,
                                     GroupKFold)
from sklearn.feature_selection import SelectKBest, f_classif
from sklearn.pipeline import make_pipeline
from sklearn.neighbors import KNeighborsClassifier

# 1. k-mers and reverse complement
def kmers(s, k):
    return [s[i:i + k] for i in range(len(s) - k + 1)]
comp = {"A": "T", "C": "G", "G": "C", "T": "A"}
rc = lambda s: "".join(comp[c] for c in reversed(s))
print(Counter(kmers("ATGCGATG", 3)).most_common(2))
print(rc("ATGCGATG"), len(kmers("ATGCGATG", 3)), 4 ** 3)

# 2. Position weight matrix from eight aligned sites
sites = ["TATAAT", "TATGAT", "TACAAT", "TATAAT",
         "GATAAT", "TATAAC", "TTTAAT", "TATAAT"]
lam = 0.5
W = []
for j in range(6):
    c = Counter(s[j] for s in sites)
    W.append({b: math.log2(((c[b] + lam) / (len(sites) + 4 * lam))
                           / 0.25) for b in "ACGT"})
def scan(seq):
    return [(i, seq[i:i + 6],
             round(sum(W[j][seq[i + j]] for j in range(6)), 2))
            for i in range(len(seq) - 5)]
hits = scan("GCTATAATGCCTTGACA")
print(max(hits, key=lambda h: h[2]), hits[:2])
print(round(W[0]["T"], 2), round(W[0]["A"], 2))

# 3. Two-state HMM (CpG-island style) and Viterbi decoding
S = ["island", "other"]
em = {"island": dict(A=.15, C=.35, G=.35, T=.15),
      "other": dict(A=.30, C=.20, G=.20, T=.30)}
tr = np.log([[.9, .1], [.1, .9]])
seq = "ATATTAGCGCGCGGCATATA"
d = np.log([.5, .5]) + np.log([em[s][seq[0]] for s in S])
bp = []
for ch in seq[1:]:
    sc = d[:, None] + tr + np.log([em[s][ch] for s in S])[None]
    bp.append(sc.argmax(0))
    d = sc.max(0)
z = [int(d.argmax())]
for b in reversed(bp):
    z.append(int(b[z[-1]]))
path = "".join("I" if i == 0 else "." for i in z[::-1])
print(seq)
print(path)

# 4. Imbalanced classification: accuracy versus other metrics
rng = np.random.default_rng(0)
n = 2000
y = (rng.random(n) < 0.03).astype(int)
X = rng.normal(size=(n, 5)) + 1.2 * y[:, None] * np.array(
    [1, 1, 0, 0, 0])
for cw in (None, "balanced"):
    m = LogisticRegression(class_weight=cw).fit(X[:1000], y[:1000])
    yt, p = y[1000:], m.predict(X[1000:])
    pr = m.predict_proba(X[1000:])[:, 1]
    print(cw, "acc", round(accuracy_score(yt, p), 3),
          "rec", round(recall_score(yt, p), 3),
          "prec", round(precision_score(yt, p), 3))
    print("   MCC", round(matthews_corrcoef(yt, p), 3),
          "PR-AUC", round(average_precision_score(yt, pr), 3))
print("positive rate", round(y[1000:].mean(), 3))
```

*Output:*

```text
[('ATG', 2), ('TGC', 1)]
CATCGCAT 6 64
(2, 'TATAAT', 9.69) [(0, 'GCTATA', -4.53), (1, 'CTATAA', -8.26)]
1.58 -2.32
ATATTAGCGCGCGGCATATA
......IIIIIIIII.....
None acc 0.966 rec 0.175 prec 0.875
   MCC 0.383 PR-AUC 0.431
balanced acc 0.791 rec 0.775 prec 0.134
   MCC 0.263 PR-AUC 0.45
positive rate 0.04
```

**Reading the output.** `ATGCGATG` has 6 overlapping 3-mers (`ATG` twice) among $64$ possible and reverse complement `CATCGCAT`. The PWM gives $W_1(T)=1.58$, $W_1(A)=-2.32$, and the best window in `GCTATAATGCCTTGACA` is `TATAAT` at position 2 with score $9.69$. The HMM labels exactly the GC-rich stretch `GCGCGCGGC` as island (nine bases), and nothing else. On the imbalanced task (positive rate $0.04$ in the test half) the plain model reaches accuracy $0.966$ with recall only $0.175$, precision $0.875$, MCC $0.383$ and PR-AUC $0.431$. With balanced class weights recall rises to $0.775$ but precision falls to $0.134$, accuracy to $0.791$, MCC to $0.263$ and PR-AUC is about the same ($0.45$). Reweighting moves the operating point; it does not make the ranking better.

**Complexity.** $k$-mer extraction $O(T)$; PWM scan $O(TL)$; Viterbi $O(Tn_s^2)$ for $n_s$ states. **Edge cases:** ambiguous bases such as `N` need a policy; a window shorter than the PWM length cannot be scored; use the canonical $k$-mer (smaller of the $k$-mer and its reverse complement) when strand is irrelevant.

### 5.6 Leakage demonstrations: feature selection and homology

**Pseudocode.**

```text
labels are random: no feature carries information (p=2000, n=60)
leaky: select 20 best features on all data, then cross-validate
correct: pipeline(select 20, classifier) inside each training fold
families: 40 families of 5 near-identical samples, random labels
random folds + 1-NN versus group folds (by family) + 1-NN
```

```python
import numpy as np
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import (cross_val_score, KFold,
                                     GroupKFold)
from sklearn.feature_selection import SelectKBest, f_classif
from sklearn.pipeline import make_pipeline
from sklearn.neighbors import KNeighborsClassifier

# 5. Feature selection outside versus inside cross-validation
rng = np.random.default_rng(1)
n, p = 60, 2000                     # p >> n, labels are pure noise
X = rng.normal(size=(n, p))
y = np.array([0, 1] * (n // 2))
cv = KFold(5, shuffle=True, random_state=0)
Xs = SelectKBest(f_classif, k=20).fit_transform(X, y)  # leaks y
lr = LogisticRegression(max_iter=1000)
leak = cross_val_score(lr, Xs, y, cv=cv).mean()
pipe = make_pipeline(SelectKBest(f_classif, k=20), lr)
ok = cross_val_score(pipe, X, y, cv=cv).mean()
print("selection outside CV:", round(leak, 3))
print("selection inside CV :", round(ok, 3))

# 6. Homology leakage: random folds versus family-wise folds
fam = np.repeat(np.arange(40), 5)             # 40 families x 5
centre = rng.normal(size=(40, 30))
lab_f = rng.integers(0, 2, 40)                # random family labels
Xh = centre[fam] + 0.1 * rng.normal(size=(200, 30))
yh = lab_f[fam]
knn = KNeighborsClassifier(1)
rand = cross_val_score(knn, Xh, yh,
                       cv=KFold(5, shuffle=True, random_state=0))
grp = cross_val_score(knn, Xh, yh, cv=GroupKFold(5), groups=fam)
print("random folds:", round(rand.mean(), 3))
print("family folds:", round(grp.mean(), 3))
```

*Output:*

```text
selection outside CV: 0.933
selection inside CV : 0.517
random folds: 1.0
family folds: 0.56
```

**Reading the output.** The labels are pure noise, so honest accuracy is $0.5$. Selecting features on all samples before cross-validation reports $0.933$; selecting inside each fold reports $0.517$. For the families, random folds put siblings in train and test so 1-NN scores $1.0$ even though labels carry no transferable signal; family-wise folds give $0.56$.

**Complexity.** Cross-validation multiplies training cost by the number of folds. **Edge cases:** group folds need enough groups; the scaler, imputer and selector must all be inside the pipeline.

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: BM25 ranking, dense matching and ranking metrics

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

**Approach.** Compute document frequencies and IDF, then the BM25 contribution of each query term in each document, rank by total, and evaluate the ranking with the metrics of Section 2.15.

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

**Interpretation and complexity.** Both rankers put the two highly relevant documents first; the difference lies in the tail. BM25 costs $O\big(\sum_{t\in q}\lvert\text{postings}(t)\rvert\big)$ using the inverted index; scoring $N$ dense vectors exactly costs $O(Nd)$ per query, reduced by ANN indexes. The code is in Section 5.3.

### Worked Example 2: Viterbi decoding of a three-token BIO sequence

**Problem.** Tokens "met Ann Lee" with tags $\{O,\text{B-PER},\text{I-PER}\}$. Find the best legal tag sequence.

**Given.** Emission probabilities (rows tokens, columns $O,B,I$): met $(0.8,0.15,0.05)$; Ann $(0.3,0.3,0.4)$; Lee $(0.1,0.2,0.7)$. Transitions (row from, column to): from $O$: $(0.7,0.3,10^{-9})$; from $B$: $(0.3,0.1,0.6)$; from $I$: $(0.4,0.1,0.5)$. Start: $(0.7,0.3,10^{-9})$.

**Approach.** Use the recursion of Section 4.1 in probability space.

**Step 1 ($t=1$, met).** $\delta_1(O)=0.7\times0.8=0.56$; $\delta_1(B)=0.3\times0.15=0.045$; $\delta_1(I)\approx5\times10^{-11}$.

**Step 2 (Ann).** $\delta_2(O)=0.3\times\max(0.56\cdot0.7,\,0.045\cdot0.3)=0.3\times0.392=0.1176$ (from $O$). $\delta_2(B)=0.3\times\max(0.56\cdot0.3,\,0.045\cdot0.1)=0.3\times0.168=0.0504$ (from $O$). $\delta_2(I)=0.4\times\max(0.56\cdot10^{-9},\,0.045\cdot0.6,\,\dots)=0.4\times0.027=0.0108$ (from $B$).

**Step 3 (Lee).** $\delta_3(O)=0.1\times\max(0.1176\cdot0.7,\ 0.0504\cdot0.3,\ 0.0108\cdot0.4)=0.1\times0.08232=0.008232$ (from $O$). $\delta_3(B)=0.2\times\max(0.1176\cdot0.3,\ 0.0504\cdot0.1,\ 0.0108\cdot0.1)=0.2\times0.03528=0.007056$ (from $O$). $\delta_3(I)=0.7\times\max(\approx0,\ 0.0504\cdot0.6,\ 0.0108\cdot0.5)=0.7\times0.03024=0.021168$ (from $B$).

**Final answer.** The maximum is $\delta_3(I)=0.021168$ (log $-3.855$); backtracking gives $\text{O},\text{B-PER},\text{I-PER}$.

**Interpretation.** The token-wise argmax chooses `I-PER` for "Ann" because $0.4>0.3$, which is illegal after `O`; the transition structure overrides it. The program of Section 5.2 reproduces the result.

### Worked Example 3: A pointer-generator step and an MMI choice

**Problem.** (a) Source "flew to Zagreb today", attention $(0.1,0.1,0.6,0.2)$, $p_{\text{gen}}=0.3$, $P_{\text{vocab}}(\text{to})=0.05$ and $P_{\text{vocab}}(\text{Zagreb})=0$. Find $P(\text{Zagreb})$ and $P(\text{to})$. (b) Choose between a generic and a specific reply with MMI, $\lambda=0.5$.

**Solution.** (a) $P(\text{Zagreb})=(1-0.3)\times0.6=0.42$ (pure copy). $P(\text{to})=0.3\times0.05+0.7\times0.1=0.015+0.07=0.085$. (b) Generic: $\log p(r\mid c)=-2.0$, $\log p(r)=-2.5$, score $-2.0-0.5(-2.5)=-0.75$. Specific: $-4.0-0.5(-7.0)=-0.5$. The specific reply has the higher MMI score although it is less probable given the context alone.

**Interpretation.** The copy path rescues a word the vocabulary cannot generate; MMI turns "likely" into "likely because of this context".

---

## 7. Comparative Analysis

### 7.1 NLP tasks and their metrics

| Task | Output | Typical model | Main metric | Why the metric can mislead |
|---|---|---|---|---|
| NER, POS | tag per token | CRF, BiLSTM-CRF, Transformer | entity $F_1$ | exact-match boundaries punish near-misses; token accuracy inflated by `O` |
| Translation | sentence | Transformer encoder-decoder | BLEU, human rating | overlap misses paraphrase |
| Summarization | short text | pointer-generator, encoder-decoder | ROUGE, faithfulness checks | high overlap can hide hallucination |
| Dialogue | reply | generative or retrieval | human rating, distinct-$n$ | many valid replies |
| Matching and retrieval | score or ranking | bi-encoder, cross-encoder | nDCG, MRR, recall@k | needs judged relevance |

### 7.2 Retrieval versus generation, and sparse versus dense

Retrieval-based dialogue and extractive summarization copy existing text: fluent and safe but not novel. Generative dialogue and abstractive summarization write new text: flexible but may be generic or unfaithful. Retrieval-augmented generation combines the two. The sparse-versus-dense table in Section 2.13 and the bi-encoder-versus-cross-encoder table in Section 2.14 give the retrieval comparisons; the decisive differences are exact-match robustness (sparse) against semantic reach (dense) and cost per document (bi-encoder) against accuracy (cross-encoder).

### 7.3 Ranking and classification metrics

| Metric | Uses | Needs | Rewards | Weakness |
|---|---|---|---|---|
| Precision@k | top-$k$ list | binary judgments | few false hits | ignores order and recall |
| Recall@k | top-$k$ list | $R$ known | coverage | ignores order within $k$ |
| AP, MAP | whole ranking | binary, $R$ | early relevant items | binary only |
| MRR | first hit | binary | quick first answer | ignores later hits |
| nDCG | whole ranking | graded gains | high-gain items early | depends on gain function |
| Accuracy | all cases | labels | overall correctness | misleading under imbalance |
| MCC | all four cells | labels | balance on both classes | single threshold |
| PR-AUC | all thresholds | labels | ranking of rare positives | depends on prevalence |

### 7.4 Models for biological labelling

| | PWM | HMM | CRF or BiLSTM-CRF | CNN or Transformer |
|---|---|---|---|---|
| Assumption | independent positions | first-order Markov states | arbitrary features, global normalization | learned features |
| Training | counting | counting or EM | gradient-based | gradient-based, more data |
| Strength | transparent, tiny data | probabilistic segmentation | discriminative, flexible | long-range and learned motifs |
| Weakness | no dependencies | generative, fixed emissions | needs labelled sequences | needs large data, opaque |

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: clinical note de-identification (NLP)

A hospital must remove names, places and dates from free-text notes. Pipeline: tokenization, a pre-trained encoder, a BiLSTM-CRF or Transformer tagger with BIO labels, and Viterbi decoding. Evaluation uses entity-level recall first (a missed name is a privacy breach), then precision. Implementation concerns: abbreviations, misspellings, an `O`-dominated class distribution, and a split by patient to avoid leakage. Benefit: scalable de-identification; limitation: residual misses require human audit.

### 8.2 Case study: enterprise search with hybrid retrieval and reranking

A company wants search over 2 million support articles. Stage 1 combines BM25 (exact product codes and error numbers) with a dense retriever (paraphrased questions), fused by reciprocal rank fusion, returning the top 200. Stage 2 reranks with a cross-encoder to the top 10, which a generator then summarizes with citations (RAG). Offline evaluation: recall@200 for stage 1 and nDCG@10 for stage 2, on judged queries; online: click-through and resolution rates. Considerations: index refresh, ANN memory, domain shift, latency budget; limitation: the generator can still paraphrase wrongly, so faithfulness checks are needed.

### 8.3 Case study: promoter and variant-effect prediction (bioinformatics)

A lab wants to classify regulatory DNA windows as active or inactive. Pipeline: one-hot encode windows, optionally add reverse-complement augmentation, train a CNN (first-layer filters resemble PWMs) or fine-tune a pre-trained DNA language model, calibrate the threshold on a validation set. Positives are rare, so report PR-AUC and MCC; split by chromosome so overlapping windows and homologous regions never straddle train and test; confirm on an independent cell type. Benefit: prioritizes experiments; limitation: correlation with a held-out chromosome does not establish causal function.

### 8.4 Case study: machine-translation system evaluation

A team compares two translation systems. Corpus-level BLEU on a fixed test set with the same tokenization, a human adequacy and fluency rating on a sample, and an error analysis of named entities and numbers (where copy or subword failures occur). A $0.5$ BLEU difference without confidence intervals over several seeds is not treated as a real improvement.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Reporting token-level accuracy for NER or accuracy for imbalanced biological data. With $0.5\%$ positives a classifier that always predicts "negative" is $99.5\%$ accurate and useless. Use entity-level $F_1$ for tagging, and precision, recall, PR-AUC, balanced accuracy or MCC for rare-class detection; and never compare a model to a baseline without stating the majority-class baseline.

> **Watch Out:** Leaking information between training and test sets. In bioinformatics, random splits put homologous sequences, overlapping windows or the same patient on both sides; selecting features on the full dataset before cross-validation does the same (Section 5.6: $0.933$ on pure noise). In retrieval and NLP, test documents may appear in a pre-training corpus. Split by family, patient or time, fit every preprocessing step on training data only, and tune with nested cross-validation.

> **Watch Out:** Treating overlap metrics as measures of truth or meaning. BLEU and ROUGE are zero or low for a correct paraphrase ("killed" vs "shot") and can be high for a fluent but unfaithful summary; unsmoothed sentence-level BLEU-4 is $0$ whenever any 4-gram precision is $0$. Also, nDCG and AP are not interchangeable: AP needs binary relevance and a known $R$, nDCG uses graded gains; and Recall@k can only be computed if the number of relevant documents is known.

> **Watch Out:** Using independent per-token classification for tagging. The argmax at each position can produce an impossible sequence such as `O I-PER` (Section 5.2). Decode the whole sequence with Viterbi over transition scores, or post-process; and remember that a CRF layer adds $O(TL^2)$ decoding cost.

> **Watch Out:** Assuming dense retrieval always beats BM25. Dense models degrade out of domain and on rare names, identifiers and numbers, where exact matching is strong; BM25 is a strong, cheap baseline that must be beaten before a neural retriever is justified, and hybrid fusion is often best.

> **Watch Out:** Over-trusting a PWM or a motif score. A PWM assumes independent positions and one strand; a high score on a short window is expected by chance in a long genome, so a threshold must be calibrated against the background, and the reverse-complement strand must also be scanned.

> **Watch Out:** Using ROC-AUC or class weights as a cure for rare positives. ROC-AUC looks optimistic when negatives are numerous, and reweighting moves the operating point rather than improving the ranking (Section 5.5: recall $0.175\to0.775$ but precision $0.875\to0.134$). Examine the PR curve and the precision at the recall you need, and compute PPV from the expected prevalence.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (NLP evaluation).** (a) A NER model predicts `B-PER I-PER O O B-ORG O B-LOC O` for the gold tags `B-PER I-PER O O B-ORG O B-LOC I-LOC`. Compute entity-level precision, recall and $F_1$ and the token accuracy. (b) A translation system outputs "the cat sat on the mat" for the reference "the cat is on the mat"; compute the clipped $n$-gram precisions, BLEU-2 and BLEU-4. (c) A summary "police killed the gunman" is compared with the reference "the police shot the gunman"; compute ROUGE-1 and ROUGE-2 $F_1$.

*Solution.* (a) Gold entities: PER $(0,2)$, ORG $(4,5)$, LOC $(6,8)$. Predicted: PER $(0,2)$, ORG $(4,5)$, LOC $(6,7)$ (wrong span). $TP=2$, $FP=1$, $FN=1$; $P=R=F_1=2/3=0.667$. Seven of eight tags are correct, so accuracy $=0.875$: token accuracy overstates quality.

(b) Unigrams: candidate has $6$ tokens; "the" appears twice in both (clipped $\min(2,2)$), and cat, on, mat match, "sat" does not: $5/6$. Bigrams in the candidate: the-cat, cat-sat, sat-on, on-the, the-mat; reference bigrams: the-cat, cat-is, is-on, on-the, the-mat; matches: $3/5$. Trigrams: only "on the mat" matches: $1/4$. 4-grams: $0/3$. Lengths equal so $\text{BP}=1$. $\text{BLEU-2}=\sqrt{\frac56\cdot\frac35}=\sqrt{0.5}=0.707$. $\text{BLEU-4}=0$ (unsmoothed) because $\log0$ is undefined. Practical systems add smoothing or compute BLEU over a whole test set rather than one sentence.

(c) ROUGE-1: overlapping words police, the, gunman $=3$ ("the" occurs twice in the reference but once in the candidate, so clipped to $1$); $P=3/4$, $R=3/5$, $F_1=\frac{2(0.75)(0.6)}{1.35}=0.667$. ROUGE-2: candidate bigrams police-killed, killed-the, the-gunman; reference bigrams the-police, police-shot, shot-the, the-gunman; overlap $=1$, $P=1/3$, $R=1/4$, $F_1=0.286$. The code in Section 5.1 reproduces all of these.

**Question 2 (bioinformatics: $k$-mers and PWM).** (a) List the 3-mers of `ATGCGATG` and give the dimension of the 3-mer count vector. (b) Using the eight sites of Section 2.7 and $\lambda=0.5$, compute the weights $W_5(A)$ and $W_5(C)$ for the fifth column and the score of the window `TATGAT`.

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

**Question 4 (BM25 saturation).** A query term has IDF $0.539$. In a document of average length ($K=1$) with $k_1=1.2$, compute the term's BM25 contribution for $f=1,2,5,50$ and the upper limit. What does this say about repeating keywords?

*Solution.* Contribution $=\text{IDF}\cdot\frac{f(k_1+1)}{f+k_1}=0.539\cdot\frac{2.2f}{f+1.2}$. $f=1$: $0.539\times1.0=0.539$; $f=2$: $0.539\times1.375=0.741$; $f=5$: $0.539\times1.774=0.956$; $f=50$: $0.539\times2.148=1.158$. Limit: $0.539\times2.2=1.186$ (Section 4.4). Going from $5$ to $50$ occurrences adds only $0.20$, so repeating a keyword gives sharply diminishing returns, which is the intended defence against keyword stuffing.

**Question 5 (architecture and cost).** A collection has $10^6$ documents and a cross-encoder takes $20$ ms per (query, document) pair. Compare scoring the whole collection with a cascade that reranks $100$ candidates, and state what limits the cascade's recall.

*Solution.* Whole collection: $10^6\times0.02$ s $=20{,}000$ s $\approx5.6$ hours per query, which is impossible. Cascade: $100\times0.02=2$ s for the rerank plus a few milliseconds for BM25 or an ANN lookup. The cascade's final recall can never exceed stage-1 recall@100, because documents outside the candidate list are never seen by the reranker (compare recall@$k$ of $0.333,0.667,1.0$ in Section 5.4). Consequently stage 1 is tuned for recall and stage 2 for precision at the top (Figure 8).

---

## 11. Independent Practice Questions

1. Explain why a linear-chain CRF or a CRF layer on top of a BiLSTM is preferred to independent per-token softmax classification for named-entity recognition. Using BIO tags, state which transitions are illegal, show how Viterbi decoding uses transition scores to avoid them, give its complexity for $T$ tokens and $L$ labels, and compute entity-level precision, recall and $F_1$ for the gold sequence `B-PER I-PER O B-ORG O B-LOC` against the prediction `B-PER O O B-ORG I-ORG B-LOC`.

2. Four documents have lengths $3,6,6,9$ (average $6$). The query contains one term that appears in documents $1,2,3$ with frequencies $2,1,3$ and not in document $4$. Using BM25 with $k_1=1.5$ and $b=0.5$, compute the IDF and the BM25 score of each document and rank them. A system returns the ranking $(d_3,d_1,d_4,d_2)$ and the graded relevance of $d_1..d_4$ is $(2,0,3,1)$; compute DCG@4, IDCG@4 and nDCG@4, and explain the effect of changing $b$ to $0$ and $1$ qualitatively.

3. You are asked to build a classifier that predicts from a gene-expression matrix of $120$ patients and $20{,}000$ genes which patients will respond to a drug ($8\%$ responders). Describe your complete modelling and validation plan: preprocessing, feature handling for $p\gg n$, handling of the class imbalance, the evaluation metrics you would report and why accuracy is inappropriate, how you would split the data to avoid leakage (including batch and patient effects), how you would tune hyper-parameters, and what steps you would take to make the study reproducible.

4. A pointer-generator decoder step has source tokens "paris in spring" with attention $(0.5,0.3,0.2)$ and $p_{\text{gen}}=0.65$. The word "paris" is not in the vocabulary, $P_{\text{vocab}}(\text{in})=0.12$ and $P_{\text{vocab}}(\text{spring})=0.04$. Compute $P(\text{paris})$, $P(\text{in})$ and $P(\text{spring})$. Separately, a candidate translation of length $4$ is scored against a reference of length $6$ with clipped precisions $p_1,p_2,p_3,p_4=\frac34,\frac23,\frac12,1$; compute its BLEU-4 including the brevity penalty and say which of the two factors lowers the score more.

5. Two rankers return $(d_2,d_4,d_1,d_3)$ and $(d_1,d_2,d_3,d_4)$ for a query. Fuse them with reciprocal rank fusion using $k=10$ and give the final order. A genomic screening classifier has sensitivity $0.9$ and specificity $0.95$ and is applied to a population with prevalence $0.5\%$; compute its positive predictive value and the expected number of false positives among $10{,}000$ screened samples, and explain why precision-recall analysis is preferred to ROC analysis here.

---

## 12. Quick Revision Sheet

**12.1 Natural Language Processing**

| Topic | Key facts |
|---|---|
| Sequence labelling | one tag per token; BIO scheme; HMM (generative), CRF (discriminative, global normalization), BiLSTM-CRF; Viterbi $O(TL^2)$ |
| NER metric | entity-level $P,R,F_1$ (exact span and type); token accuracy inflated by `O` |
| Translation | $p(\mathbf{y}\mid\mathbf{x})=\prod_tp(y_t\mid y_{<t},\mathbf{x})$; attention $\alpha_{ti}=\operatorname{softmax}(e_{ti})$; beam search; BPE |
| BLEU | $\text{BP}\exp\sum w_n\log p_n$; clipped precision; $\text{BP}=\min(1,e^{1-r/c})$; zero if any $p_n=0$ |
| Dialogue | retrieval versus generative; generic replies; MMI $\log p(r\mid c)-\lambda\log p(r)$; top-$k$ and top-$p$ sampling; weak metrics |
| Summarization | extractive versus abstractive; $P(w)=p_{\text{gen}}P_{\text{vocab}}+(1-p_{\text{gen}})\sum a_i$; coverage; ROUGE-N and ROUGE-L (recall oriented) |
| Transformer representations | encoder-only (bidirectional, masked LM), decoder-only (causal), encoder-decoder; fine-tune or extract features; $O(n^2d)$ |
| Evaluation dimensions | fluency, relevance, factuality, diversity (distinct-$n$), task metrics |

**12.2 Bioinformatics (application examples)**

| Topic | Key facts |
|---|---|
| Data | DNA and RNA (4), protein (20) alphabets; expression matrices ($p\gg n$) |
| Task framing | classification (sites), sequence labelling (secondary structure), structured prediction (gene finding, HMM or CRF), clustering (expression), representation learning |
| Encodings | one-hot $T\times4$; $k$-mer counts ($4^k$ dims); learned embeddings, protein language models |
| PWM | $p_j(b)=\frac{c_j(b)+\lambda}{m+4\lambda}$; $W_j(b)=\log_2\frac{p_j(b)}{0.25}$; score $=\sum W$; scan $O(TL)$ |
| HMM | $p(\mathbf{x},\mathbf{z})=p(z_1)p(x_1\mid z_1)\prod p(z_t\mid z_{t-1})p(x_t\mid z_t)$; Viterbi decoding |
| Challenges | imbalance, high dimension, few labels, batch effects |
| Remedies | class weights, PR-based metrics, regularization, selection inside CV, transfer or self-supervised learning, reverse-complement augmentation |
| Metrics | recall, precision, specificity, balanced accuracy, MCC $=\frac{TP\,TN-FP\,FN}{\sqrt{(TP+FP)(TP+FN)(TN+FP)(TN+FN)}}$, PR-AUC, $\text{PPV}=\frac{\text{sens}\,\pi}{\text{sens}\,\pi+(1-\text{spec})(1-\pi)}$ |
| Validation | homology-aware (family, chromosome, patient) splits, nested CV, external cohort, FDR control; record data, code, seeds, versions |

**12.3 Information Retrieval**

| Topic | Key facts |
|---|---|
| Problem | rank documents by relevance to a query; graded or binary judgments |
| TF-IDF | $\text{tf}\cdot\ln\frac N{\text{df}}$, cosine similarity |
| BM25 | $\sum_t\text{IDF}(t)\frac{f(k_1+1)}{f+k_1(1-b+b\lvert d\rvert/\text{avgdl})}$; saturation limit $\text{IDF}(k_1+1)$; length normalization ($b$) |
| Sparse | inverted index, exact match, fast, vocabulary mismatch |
| Dense | bi-encoder, cosine or dot product, ANN index, InfoNCE training, semantic match, weaker on rare terms |
| Hybrid | combine rankings (score mix, $\text{RRF}=\sum\frac1{k+\text{rank}}$) |
| Cascade | candidate retrieval (BM25 or dense, recall) then reranking (cross-encoder, precision) |
| Metrics | P@k, R@k, AP and MAP, RR and MRR, $\text{DCG}=\sum\frac{\text{rel}_i}{\log_2(i+1)}$, nDCG $=$ DCG/IDCG |
| Connections | embeddings (Module 5), Transformers, retrieval-augmented generation, clustering for indexes |

**12.4 Decision rules and traps.** Report entity-level $F_1$ for tagging; do not rely on accuracy alone for imbalanced data, and pair it with precision, recall, PR-AUC or MCC; split by family, patient or time and fit preprocessing on training data only; use BM25 as the baseline before any neural ranker; use a cascade for large collections; judge generated text with several metrics plus human or factuality checks, not BLEU or ROUGE alone; decode tag sequences jointly.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** Module 2 (HMM, CRF, Viterbi) underlies tagging and gene finding; Module 3 (encoder-decoder, attention) and Module 4 (Transformers, pointer-generator, decoding) underlie translation and summarization; Module 5 (embeddings, InfoNCE, BPE) underlies dense retrieval and sequence encodings; Module 7 (clustering) underlies expression analysis and ANN indexes; Module 1 (maximum likelihood, regularization) underlies PWM estimation and $p\gg n$ methods.

**Established references.**

- Jurafsky and Martin, *Speech and Language Processing* (sequence labelling, machine translation, dialogue).
- Manning, Raghavan and Schutze, *Introduction to Information Retrieval* (BM25, evaluation measures).
- Durbin, Eddy, Krogh and Mitchison, *Biological Sequence Analysis* (PWM, profile HMMs, gene finding).
- Lafferty, McCallum and Pereira (2001), conditional random fields; Papineni et al. (2002), BLEU; Lin (2004), ROUGE; See, Liu and Manning (2017), pointer-generator networks; Robertson and Zaragoza (2009), the BM25 framework; Karpukhin et al. (2020), dense passage retrieval; Matthews (1975), the MCC.

**Optional advanced material *(supplementary)*.** Approximate nearest-neighbour indexes (HNSW, product quantization), learning-to-rank losses, BERTScore and model-based evaluation, false discovery rate control, protein language models.
