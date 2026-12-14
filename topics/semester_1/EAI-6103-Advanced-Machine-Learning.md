# EAI 6103 – Advanced Machine Learning

Keep the notes organized by the exact module/topic hierarchy below. Distinguish core syllabus coverage from clearly labelled supplementary context. Do not claim that supplementary material is explicitly prescribed by the university.

## Detailed topic breakdown

- [x] **1. Mathematics of machine learning**

  - [x] **1.1 Mathematical foundations**
  - [x] Vectors, matrices, tensors, norms, inner products, and matrix operations used in ML.
  - [x] Probability distributions, conditional probability, expectation, variance, covariance, and likelihood.
  - [x] Differentiation, partial derivatives, gradients, Jacobians, and chain rule.
  - [x] Optimization objectives, loss functions, regularization, and constrained optimization.
  - [x] Linear algebra and probability concepts used in model representation and learning.
  - [x] Numerical stability and high-dimensional data considerations.

  - [x] **1.2 Learning paradigms overview**
  - [x] Supervised learning: labelled data, prediction functions, classification, and regression.
  - [x] Unsupervised learning: structure discovery, clustering, density and representation learning.
  - [x] Multi-task learning: related tasks, shared representations, task-specific outputs, and joint objectives.
  - [x] Compare data requirements, objectives, assumptions, strengths, and limitations.
  - [x] Explain how multi-task learning differs from training independent models and from transfer learning.

- [ ] **2. Undirected graphical models**

  - [ ] **2.1 Graphical-model foundations**
  - [ ] Random variables as nodes and undirected edges as dependency relationships.
  - [ ] Graph structure and probabilistic factorization.
  - [ ] Joint probability distribution represented through an undirected graph.
  - [ ] Conditional independence statements and separation in an undirected graph.
  - [ ] Markov properties: local, pairwise, and global concepts.
  - [ ] Cliques, maximal cliques, and potential functions.
  - [ ] Partition function and normalization.
  - [ ] Factorization of a joint distribution into local factors.
  - [ ] Interpret the graph and derive a factorized probability expression for small examples.

  - [ ] **2.2 Conditional Random Fields (CRFs)**
  - [ ] Motivation for conditional rather than generative sequence modelling.
  - [ ] Conditional distribution P(Y|X) and structured prediction.
  - [ ] Linear-chain CRF structure and feature functions.
  - [ ] Potential functions, parameterization, and partition function.
  - [ ] Log-likelihood objective and regularization.
  - [ ] Inference: forward-backward intuition and sequence decoding using Viterbi.
  - [ ] Parameter learning and gradient intuition.
  - [ ] Compare CRFs with Hidden Markov Models (HMMs) and independent classifiers.
  - [ ] Applications such as sequence labelling, named-entity recognition, and part-of-speech tagging.

  - [ ] **2.3 Applications of graphical models to NLP**
  - [ ] Token, label, and context representation.
  - [ ] Sequence labelling problem formulation.
  - [ ] Feature design and contextual dependencies.
  - [ ] Example: assign labels to a short sentence and explain the role of transition and observation features.
  - [ ] Strengths, limitations, and computational considerations.

- [ ] **3. Deep networks for sequence prediction**

  - [ ] **3.1 Sequence modelling foundations**
  - [ ] Sequential data, order, context, and variable-length inputs/outputs.
  - [ ] Teacher forcing and autoregressive prediction as supporting concepts.
  - [ ] Encoder and decoder roles.
  - [ ] Sequence-to-sequence learning objective and token-level loss.
  - [ ] Training versus inference differences; exposure-bias intuition as supplementary context.

  - [ ] **3.2 Encoder–decoder models**
  - [ ] Encoder representation and decoder generation process.
  - [ ] Fixed-length context-vector bottleneck.
  - [ ] Conditional sequence probability factorization.
  - [ ] Training and inference workflow.
  - [ ] Case study: machine translation, including source tokens, target tokens, vocabulary, and decoding.
  - [ ] Evaluation concepts for translation as supplementary context.

  - [ ] **3.3 Attention models**
  - [ ] Motivation: allowing the decoder to use different encoder states at each output step.
  - [ ] Query, key, value intuition.
  - [ ] Alignment scores, normalization, context vector, and weighted sum.
  - [ ] Additive and dot-product attention as useful variants.
  - [ ] Attention in encoder–decoder networks.
  - [ ] Step-by-step numerical attention example.
  - [ ] Attention benefits and limitations; do not equate attention weights automatically with causal explanations.

  - [ ] **3.4 Long Short-Term Memory (LSTM)**
  - [ ] Limitations of a basic recurrent neural network for long-range dependencies.
  - [ ] Cell state and hidden state.
  - [ ] Forget, input, and output gates.
  - [ ] Gate equations and interpretation of each parameter.
  - [ ] Forward pass through an LSTM cell.
  - [ ] Backpropagation-through-time overview and gradient-flow intuition.
  - [ ] Sequence classification and sequence generation applications.
  - [ ] Compare vanilla RNN, LSTM, and GRU as supplementary context.

  - [ ] **3.5 Memory Networks**
  - [ ] Motivation for explicit memory in neural architectures.
  - [ ] Memory slots, addressing, reading, and writing.
  - [ ] Attention-based memory retrieval.
  - [ ] Multi-hop reasoning intuition.
  - [ ] Memory networks for question answering and conversation modelling.
  - [ ] Limitations and comparison with recurrent hidden-state memory.

- [ ] **4. Deep networks for generation**

  - [ ] **4.1 Sequence-to-sequence models**
  - [ ] Encoder–decoder sequence generation.
  - [ ] Conditional probability factorization over output tokens.
  - [ ] Training objective and teacher forcing.
  - [ ] Greedy decoding and beam search as supporting inference methods.
  - [ ] Translation and conversation-generation examples.
  - [ ] Evaluation and common failure modes.

  - [ ] **4.2 Variational Autoencoders (VAEs)**
  - [ ] Generative modelling and latent-variable formulation.
  - [ ] Encoder as approximate posterior and decoder as likelihood model.
  - [ ] Latent prior, approximate posterior, and reparameterization trick.
  - [ ] Evidence Lower Bound (ELBO): reconstruction term and KL-divergence term.
  - [ ] Training objective and sampling procedure.
  - [ ] Latent-space interpolation and representation learning.
  - [ ] Compare deterministic autoencoders and VAEs.
  - [ ] Explain posterior collapse and other limitations at a conceptual level.

  - [ ] **4.3 Generative Adversarial Networks (GANs)**
  - [ ] Generator and discriminator roles.
  - [ ] Adversarial/minimax objective.
  - [ ] Training alternation and gradient flow.
  - [ ] Common GAN architecture concepts.
  - [ ] Mode collapse, instability, vanishing gradients, and sensitivity to hyperparameters.
  - [ ] Evaluation challenges for generated samples.
  - [ ] Conditional GANs as supplementary context.
  - [ ] Applications to image and data generation.
  - [ ] Include a small conceptual training walkthrough; do not treat GAN training as ordinary supervised classification.

  - [ ] **4.4 Pointer-generator networks**
  - [ ] Motivation: generating words while also copying rare or out-of-vocabulary words from the source.
  - [ ] Attention distribution over source positions.
  - [ ] Generation probability and vocabulary distribution.
  - [ ] Copy distribution and final mixture distribution.
  - [ ] Coverage mechanism as supplementary context.
  - [ ] Applications in summarization and text generation.
  - [ ] Work through a small example showing copy versus generate behavior.

  - [ ] **4.5 Transformer networks**
  - [ ] Motivation for attention-based sequence modelling without recurrence.
  - [ ] Token embeddings and positional information.
  - [ ] Scaled dot-product attention.
  - [ ] Self-attention and multi-head attention.
  - [ ] Query, key, value matrices and dimensionality.
  - [ ] Feed-forward sublayers, residual connections, and layer normalization.
  - [ ] Encoder, decoder, and encoder–decoder Transformer layouts.
  - [ ] Causal masking and padding masks.
  - [ ] Training objective and autoregressive inference.
  - [ ] Computational complexity and sequence-length limitations.
  - [ ] Compare Transformer models with RNN/LSTM encoder–decoder models.
  - [ ] Applications in translation, conversation modelling, and text representation.

- [ ] **5. Learning representations**

  - [ ] **5.1 Representation-learning foundations**
  - [ ] Feature engineering versus learned representations.
  - [ ] Distributed representations and embedding spaces.
  - [ ] Representation objectives and latent features.
  - [ ] Similarity, distance, and geometry in embedding spaces.
  - [ ] Generalization, invariance, and transferability.
  - [ ] Representation evaluation and downstream tasks.

  - [ ] **5.2 Learning representations for text**
  - [ ] Tokenization and vocabulary concepts.
  - [ ] Sparse representations: one-hot and bag-of-words as baselines.
  - [ ] Dense word embeddings and contextual representations.
  - [ ] Sentence/document representations.
  - [ ] Contextualization using sequence models and Transformers.
  - [ ] Semantic similarity and retrieval.
  - [ ] OOV/rare-token issues and subword representations as supporting context.
  - [ ] Explain how text representations support translation, conversation modelling, and information retrieval.

- [x] **6. Models for continuous variables**

  - [x] **6.1 Continuous-variable modelling**
  - [x] Continuous targets and probability densities.
  - [x] Regression and conditional distribution modelling.
  - [x] Likelihood-based objectives and prediction uncertainty.
  - [x] Distinguish point prediction from probabilistic prediction.
  - [x] Connect continuous-variable modelling to time-series forecasting.

  - [x] **6.2 Time-series forecasting**
  - [x] Time-indexed observations, trend, seasonality, cycles, and noise.
  - [x] Lagged variables and forecasting horizon.
  - [x] Autocorrelation and temporal dependence.
  - [x] Train/validation/test splitting without temporal leakage.
  - [x] Baseline forecasting methods.
  - [x] Classical forecasting overview (such as moving averages and autoregressive ideas) as supporting context.
  - [x] ML approaches using lag features and supervised learning.
  - [x] Neural sequence approaches and their relation to RNN/LSTM/attention models.
  - [x] Forecast evaluation: MAE, MSE, RMSE, MAPE and their limitations.
  - [x] Rolling-origin/time-series cross-validation.
  - [x] Forecast intervals and uncertainty as supplementary context.
  - [x] Worked example: construct lagged features, make a forecast, and calculate error metrics.
  - [x] Common issues: non-stationarity, concept drift, leakage, sparse history, and changing seasonality.

- [ ] **7. Modern clustering techniques**

  - [ ] Clustering problem formulation and unsupervised objectives.
  - [ ] Similarity/distance measures and feature scaling.
  - [ ] Centroid-based clustering: k-means objective, assignment/update steps, initialization, convergence, and limitations.
  - [ ] Hierarchical clustering: agglomerative/divisive approaches, linkage criteria, dendrograms.
  - [ ] Density-based clustering: DBSCAN concepts, core/border/noise points, epsilon and minimum samples.
  - [ ] Model-based/probabilistic clustering and mixture-model intuition as supplementary depth.
  - [ ] High-dimensional clustering challenges.
  - [ ] Cluster validation: internal and external evaluation, silhouette score, and limitations.
  - [ ] Compare algorithms by cluster shape, noise handling, scalability, and parameter requirements.
  - [ ] Include worked examples and explain why different methods produce different cluster structures.

- [ ] **8. Recent topics and application areas**

  - [ ] **8.1 Natural Language Processing**
  - [ ] Sequence labelling and structured prediction.
  - [ ] Machine translation with encoder–decoder and attention.
  - [ ] Conversation modelling and response generation.
  - [ ] Text summarization and pointer-generator concepts.
  - [ ] Transformer-based text representation.
  - [ ] Information retrieval and semantic matching.
  - [ ] Evaluation challenges: fluency, relevance, factuality, and task-specific metrics.

  - [ ] **8.2 Bioinformatics**
  - [ ] Biological sequence data and sequence-analysis problem framing.
  - [ ] Classification, clustering, and representation learning for biological data.
  - [ ] Sequence prediction and structured dependencies.
  - [ ] Data imbalance, high dimensionality, and limited labelled data.
  - [ ] Model validation, reproducibility, and domain-specific evaluation.
  - [ ] Treat these as application examples; the curriculum names bioinformatics but does not prescribe a specific biological dataset or algorithm.

  - [ ] **8.3 Information retrieval**
  - [ ] Retrieval problem formulation and document/query representations.
  - [ ] Sparse and dense retrieval concepts.
  - [ ] Similarity scoring and ranking.
  - [ ] Embedding-based retrieval and semantic matching.
  - [ ] Candidate retrieval versus reranking as supplementary context.
  - [ ] Evaluation concepts such as precision, recall, and ranking measures.
  - [ ] Connect learned text representations and sequence models to retrieval applications.

## Recommended comparative study tables

Create comparison tables for:
- Supervised vs unsupervised vs multi-task learning.
- Directed vs undirected graphical models.
- HMM vs CRF.
- RNN vs LSTM vs attention-based sequence models vs Transformers.
- Autoencoder vs VAE vs GAN.
- Encoder–decoder vs pointer-generator.
- Greedy decoding vs beam search.
- Classical time-series methods vs ML-based forecasting.
- K-means vs hierarchical vs density-based clustering.
- Sparse vs dense text representations.

## Practical study and implementation plan

Although the official course credit is **3–0–0–3** and the outline does not list a separate lab component, use small experiments to reinforce the concepts:
1. Implement a simple probabilistic graphical-model factorization example.
2. Train or inspect a linear-chain CRF for sequence labelling.
3. Build an encoder–decoder sequence model and add attention.
4. Explain or implement an LSTM cell on a small sequence.
5. Demonstrate VAE latent sampling and reconstruction.
6. Explain GAN generator/discriminator training with a small illustrative experiment.
7. Demonstrate pointer-generator copying on a toy text example.
8. Visualize Transformer self-attention on a short sentence.
9. Build a time-series forecasting baseline and compare metrics.
10. Compare clustering algorithms on a small synthetic dataset.
11. Create text embeddings and perform a simple semantic retrieval task.

For each experiment, include objective, dataset assumptions, model architecture, loss/objective, training steps, evaluation, visualizations, limitations, and reproducibility details.

## Assessment preparation

- Be able to derive and explain the CRF factorization and conditional likelihood.
- Explain attention mathematically and trace a small example.
- Understand LSTM gates and their equations.
- Derive the VAE ELBO at a conceptual and mathematical level.
- Explain the GAN minimax objective and training dynamics.
- Explain Transformer attention, masking, and architecture.
- Solve time-series feature construction and metric calculations.
- Compare clustering methods and justify algorithm selection.
- Explain how representation learning supports NLP and information retrieval.

## Textbooks listed in the curriculum

- Kevin P. Murphy, *Machine Learning: A Probabilistic Perspective*, MIT Press, 2012.
- Ian Goodfellow, Yoshua Bengio, and Aaron Courville, *Deep Learning*, MIT Press, 2016.

## Output quality checklist

Cover all official outline areas: mathematical foundations and learning paradigms; undirected graphical models and CRFs; sequence prediction with encoder–decoder, attention, LSTM, and memory networks; generative models including sequence-to-sequence, VAE, GAN, pointer-generator, and Transformer; representation learning for text; continuous-variable models and time-series forecasting; modern clustering; NLP, bioinformatics, and information retrieval applications. Keep supplementary details clearly labelled.
