# EAI 6302 – Natural Language Processing

Keep the official syllabus topics distinct from the clearly labelled supplementary preparation topics.

## Detailed checklist

- [ ] **1. Introduction to Natural Language Processing**
  - [ ] Definition, goals, scope, and applications of NLP.
  - [ ] Natural language understanding versus natural language generation.
  - [ ] Levels of language analysis: morphology, syntax, semantics, and pragmatics.
  - [ ] Challenges: ambiguity, context, vocabulary variation, noisy text, and multilinguality.
  - [ ] Language data, corpora, annotations, and train/validation/test splits.
  - [ ] NLP task families: classification, sequence labelling, language modelling, translation, QA, and summarization.

- [ ] **2. Text preprocessing and normalization**
  - [ ] Text cleaning and normalization.
  - [ ] Sentence segmentation and tokenization.
  - [ ] Word-level, subword-level, and character-level tokenization.
  - [ ] Stop-word handling and its task-dependent trade-offs.
  - [ ] Stemming and lemmatization: methods, differences, and limitations.
  - [ ] Handling punctuation, casing, numbers, URLs, emojis, and noisy text.
  - [ ] Vocabulary construction, unknown tokens, and out-of-vocabulary words.
  - [ ] Preprocessing pipelines and prevention of train/test data leakage.

- [ ] **3. Simple word-vector representations**
  - [ ] One-hot and count-based word representations.
  - [ ] Distributional hypothesis and context windows.
  - [ ] Word-context co-occurrence matrices.
  - [ ] Similarity and distance measures for word vectors.
  - [ ] Cosine similarity and vector arithmetic.
  - [ ] Strengths and weaknesses of sparse representations.

- [ ] **4. Distributed representations of words and phrases**
  - [ ] Motivation for dense distributed word representations.
  - [ ] Word2Vec architecture and training objective.
  - [ ] Continuous Bag of Words (CBOW).
  - [ ] Skip-gram.
  - [ ] Negative sampling and hierarchical softmax.
  - [ ] Context-window size and its effect on learned representations.
  - [ ] Phrase representations and compositionality.
  - [ ] Distributed representations of words and phrases.
  - [ ] Efficient estimation of word representations in vector space.
  - [ ] Intrinsic evaluation and downstream evaluation of embeddings.
  - [ ] Limitations of static embeddings, including polysemy and domain shift.

- [ ] **5. Advanced word-vector representations and language models**
  - [ ] Review of count-based and predictive representation approaches.
  - [ ] GloVe: Global Vectors for Word Representation.
  - [ ] Co-occurrence statistics and the GloVe objective.
  - [ ] Comparing Word2Vec and GloVe.
  - [ ] Language models: purpose, probability formulation, and applications.
  - [ ] N-gram language models and conditional probability.
  - [ ] Sparsity and smoothing in traditional language models.
  - [ ] Neural language-model overview.
  - [ ] Contextual versus static word representations.

- [ ] **6. Part-of-Speech (PoS) tagging**
  - [ ] Parts of speech and grammatical categories.
  - [ ] PoS tagging as a sequence-labelling problem.
  - [ ] Tagsets and annotation conventions.
  - [ ] Rule-based, statistical, and neural approaches.
  - [ ] Hidden Markov Model formulation for sequence tagging.
  - [ ] Viterbi decoding intuition and worked example.
  - [ ] Evaluation using token accuracy and class-wise metrics.
  - [ ] Ambiguity, unknown words, and domain-specific vocabulary.

- [ ] **7. Named Entity Recognition (NER)**
  - [ ] Entity types, spans, and BIO/BIOES tagging schemes.
  - [ ] NER as sequence labelling.
  - [ ] Feature-based and traditional ML approaches.
  - [ ] Neural NER and contextual representations.
  - [ ] Entity-level precision, recall, and F1.
  - [ ] Nested entities, ambiguous names, and domain-specific entities.
  - [ ] Financial entities: companies, people, instruments, currencies, dates, and quantities.

- [ ] **8. Language modelling and other NLP tasks**
  - [ ] Language modelling objectives and next-token prediction.
  - [ ] Perplexity and its interpretation.
  - [ ] Conditional language models.
  - [ ] Training, validation, and generalization.
  - [ ] Applications of language models across NLP tasks.
  - [ ] Model limitations: bias, hallucination, context length, and domain mismatch.

- [ ] **9. Opinion mining and sentiment analysis**
  - [ ] Opinion mining versus sentiment classification.
  - [ ] Document-, sentence-, and aspect-level sentiment.
  - [ ] Lexicon-based, classical ML, and neural approaches.
  - [ ] Naive Bayes and SVM for text classification.
  - [ ] Feature extraction using bag-of-words and TF-IDF.
  - [ ] Class imbalance and evaluation metrics.
  - [ ] Negation, sarcasm, mixed sentiment, and context.
  - [ ] Financial sentiment: news, filings, analyst commentary, and social text.
  - [ ] Avoiding look-ahead bias when aligning text with market outcomes.

- [ ] **10. Parsing**
  - [ ] Constituency and dependency parsing.
  - [ ] Parse trees and grammatical structure.
  - [ ] Syntactic structure and its use in semantic interpretation.
  - [ ] Parsing approaches and parsing evaluation.
  - [ ] Applications and limitations of parsing in real-world text.

- [ ] **11. Sentence classification**
  - [ ] Sentence classification problem formulation.
  - [ ] Feature-based representations and TF-IDF.
  - [ ] Naive Bayes and SVM classifiers.
  - [ ] Neural sentence representations.
  - [ ] Training and evaluation pipelines.
  - [ ] Multi-class, multi-label, and imbalanced classification.

- [ ] **12. Machine translation**
  - [ ] Translation problem formulation and evaluation.
  - [ ] Rule-based, statistical, and neural machine translation overview.
  - [ ] Sequence-to-sequence modelling.
  - [ ] Encoder-decoder architecture.
  - [ ] Attention mechanism intuition.
  - [ ] Transformer-based translation overview.
  - [ ] BLEU and other translation evaluation considerations.
  - [ ] Translation challenges: ambiguity, idioms, morphology, and low-resource languages.

- [ ] **13. Dynamic Memory Networks**
  - [ ] Motivation for memory-augmented neural architectures.
  - [ ] Input, question, episodic-memory, and answer components.
  - [ ] Attention over input facts.
  - [ ] Memory updates and iterative reasoning.
  - [ ] Training objectives and evaluation.
  - [ ] Strengths, limitations, and use cases.

- [ ] **14. Question Answering**
  - [ ] QA task types: extractive, abstractive, and open-domain.
  - [ ] Question understanding and answer representation.
  - [ ] Passage retrieval and answer extraction.
  - [ ] Reading-comprehension approaches.
  - [ ] Evaluation using exact match and token-level F1.
  - [ ] Retrieval-augmented QA overview.
  - [ ] Grounding, citation, and answer-verification challenges.

- [ ] **15. Natural Language Generation and summarization**
  - [ ] NLG task formulation and pipeline.
  - [ ] Content planning and surface realization.
  - [ ] Extractive versus abstractive summarization.
  - [ ] Sequence generation and decoding strategies.
  - [ ] Greedy decoding, beam search, and sampling concepts.
  - [ ] ROUGE and complementary evaluation methods.
  - [ ] Factual consistency, coverage, redundancy, and hallucination.
  - [ ] Summarization of long and domain-specific documents.

- [ ] **16. Contextual word representations: BERT**
  - [ ] Why contextual representations are needed.
  - [ ] Transformer encoder overview.
  - [ ] Self-attention and positional information.
  - [ ] BERT architecture and bidirectional context.
  - [ ] Masked Language Modeling and Next Sentence Prediction as described in the original BERT formulation.
  - [ ] Input embeddings and special tokens.
  - [ ] Fine-tuning BERT for classification, NER, and QA.
  - [ ] Tokenization and subword alignment for sequence labelling.
  - [ ] Evaluation, computational cost, and limitations.
  - [ ] Comparison of static embeddings and contextual representations.

## Supplementary preparation (useful, but not separately enumerated in the official outline)

- [ ] Transformer decoder and encoder-decoder architectures.
- [ ] Modern pretrained language-model adaptation and parameter-efficient fine-tuning.
- [ ] Retrieval-augmented generation (RAG), embeddings, and vector search.
- [ ] Domain adaptation for financial and legal text.
- [ ] Multilingual NLP and Indian-language text processing.
- [ ] NLP experiment tracking, reproducibility, and deployment.
- [ ] Data privacy, licensing, bias, and responsible use of text datasets.

## Practical implementation checklist

- [ ] Build a reproducible text-preprocessing pipeline.
- [ ] Train a TF-IDF + Naive Bayes baseline.
- [ ] Train a TF-IDF + SVM baseline.
- [ ] Train or fine-tune a Word2Vec/GloVe-based model.
- [ ] Implement one sequence-labelling task such as PoS tagging or NER.
- [ ] Fine-tune a BERT model for a classification or NER task.
- [ ] Compare models using suitable metrics and error analysis.
- [ ] Document dataset provenance, preprocessing, hyperparameters, and limitations.
