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

- [x] **2. Undirected graphical models**

  - [x] **2.1 Graphical-model foundations**
  - [x] Random variables as nodes and undirected edges as dependency relationships.
  - [x] Graph structure and probabilistic factorization.
  - [x] Joint probability distribution represented through an undirected graph.
  - [x] Conditional independence statements and separation in an undirected graph.
  - [x] Markov properties: local, pairwise, and global concepts.
  - [x] Cliques, maximal cliques, and potential functions.
  - [x] Partition function and normalization.
  - [x] Factorization of a joint distribution into local factors.
  - [x] Interpret the graph and derive a factorized probability expression for small examples.

  - [x] **2.2 Conditional Random Fields (CRFs)**
  - [x] Motivation for conditional rather than generative sequence modelling.
  - [x] Conditional distribution P(Y|X) and structured prediction.
  - [x] Linear-chain CRF structure and feature functions.
  - [x] Potential functions, parameterization, and partition function.
  - [x] Log-likelihood objective and regularization.
  - [x] Inference: forward-backward intuition and sequence decoding using Viterbi.
  - [x] Parameter learning and gradient intuition.
  - [x] Compare CRFs with Hidden Markov Models (HMMs) and independent classifiers.
  - [x] Applications such as sequence labelling, named-entity recognition, and part-of-speech tagging.

  - [x] **2.3 Applications of graphical models to NLP**
  - [x] Token, label, and context representation.
  - [x] Sequence labelling problem formulation.
  - [x] Feature design and contextual dependencies.
  - [x] Example: assign labels to a short sentence and explain the role of transition and observation features.
  - [x] Strengths, limitations, and computational considerations.

- [x] **3. Deep networks for sequence prediction**

  - [x] **3.1 Sequence modelling foundations**
  - [x] Sequential data, order, context, and variable-length inputs/outputs.
  - [x] Teacher forcing and autoregressive prediction as supporting concepts.
  - [x] Encoder and decoder roles.
  - [x] Sequence-to-sequence learning objective and token-level loss.
  - [x] Training versus inference differences; exposure-bias intuition as supplementary context.

  - [x] **3.2 Encoder–decoder models**
  - [x] Encoder representation and decoder generation process.
  - [x] Fixed-length context-vector bottleneck.
  - [x] Conditional sequence probability factorization.
  - [x] Training and inference workflow.
  - [x] Case study: machine translation, including source tokens, target tokens, vocabulary, and decoding.
  - [x] Evaluation concepts for translation as supplementary context.

  - [x] **3.3 Attention models**
  - [x] Motivation: allowing the decoder to use different encoder states at each output step.
  - [x] Query, key, value intuition.
  - [x] Alignment scores, normalization, context vector, and weighted sum.
  - [x] Additive and dot-product attention as useful variants.
  - [x] Attention in encoder–decoder networks.
  - [x] Step-by-step numerical attention example.
  - [x] Attention benefits and limitations; do not equate attention weights automatically with causal explanations.

  - [x] **3.4 Long Short-Term Memory (LSTM)**
  - [x] Limitations of a basic recurrent neural network for long-range dependencies.
  - [x] Cell state and hidden state.
  - [x] Forget, input, and output gates.
  - [x] Gate equations and interpretation of each parameter.
  - [x] Forward pass through an LSTM cell.
  - [x] Backpropagation-through-time overview and gradient-flow intuition.
  - [x] Sequence classification and sequence generation applications.
  - [x] Compare vanilla RNN, LSTM, and GRU as supplementary context.

  - [x] **3.5 Memory Networks**
  - [x] Motivation for explicit memory in neural architectures.
  - [x] Memory slots, addressing, reading, and writing.
  - [x] Attention-based memory retrieval.
  - [x] Multi-hop reasoning intuition.
  - [x] Memory networks for question answering and conversation modelling.
  - [x] Limitations and comparison with recurrent hidden-state memory.

- [x] **4. Deep networks for generation**

  - [x] **4.1 Sequence-to-sequence models**
  - [x] Encoder–decoder sequence generation.
  - [x] Conditional probability factorization over output tokens.
  - [x] Training objective and teacher forcing.
  - [x] Greedy decoding and beam search as supporting inference methods.
  - [x] Translation and conversation-generation examples.
  - [x] Evaluation and common failure modes.

  - [x] **4.2 Variational Autoencoders (VAEs)**
  - [x] Generative modelling and latent-variable formulation.
  - [x] Encoder as approximate posterior and decoder as likelihood model.
  - [x] Latent prior, approximate posterior, and reparameterization trick.
  - [x] Evidence Lower Bound (ELBO): reconstruction term and KL-divergence term.
  - [x] Training objective and sampling procedure.
  - [x] Latent-space interpolation and representation learning.
  - [x] Compare deterministic autoencoders and VAEs.
  - [x] Explain posterior collapse and other limitations at a conceptual level.

  - [x] **4.3 Generative Adversarial Networks (GANs)**
  - [x] Generator and discriminator roles.
  - [x] Adversarial/minimax objective.
  - [x] Training alternation and gradient flow.
  - [x] Common GAN architecture concepts.
  - [x] Mode collapse, instability, vanishing gradients, and sensitivity to hyperparameters.
  - [x] Evaluation challenges for generated samples.
  - [x] Conditional GANs as supplementary context.
  - [x] Applications to image and data generation.
  - [x] Include a small conceptual training walkthrough; do not treat GAN training as ordinary supervised classification.

  - [x] **4.4 Pointer-generator networks**
  - [x] Motivation: generating words while also copying rare or out-of-vocabulary words from the source.
  - [x] Attention distribution over source positions.
  - [x] Generation probability and vocabulary distribution.
  - [x] Copy distribution and final mixture distribution.
  - [x] Coverage mechanism as supplementary context.
  - [x] Applications in summarization and text generation.
  - [x] Work through a small example showing copy versus generate behavior.

  - [x] **4.5 Transformer networks**
  - [x] Motivation for attention-based sequence modelling without recurrence.
  - [x] Token embeddings and positional information.
  - [x] Scaled dot-product attention.
  - [x] Self-attention and multi-head attention.
  - [x] Query, key, value matrices and dimensionality.
  - [x] Feed-forward sublayers, residual connections, and layer normalization.
  - [x] Encoder, decoder, and encoder–decoder Transformer layouts.
  - [x] Causal masking and padding masks.
  - [x] Training objective and autoregressive inference.
  - [x] Computational complexity and sequence-length limitations.
  - [x] Compare Transformer models with RNN/LSTM encoder–decoder models.
  - [x] Applications in translation, conversation modelling, and text representation.

- [x] **5. Learning representations**

  - [x] **5.1 Representation-learning foundations**
  - [x] Feature engineering versus learned representations.
  - [x] Distributed representations and embedding spaces.
  - [x] Representation objectives and latent features.
  - [x] Similarity, distance, and geometry in embedding spaces.
  - [x] Generalization, invariance, and transferability.
  - [x] Representation evaluation and downstream tasks.

  - [x] **5.2 Learning representations for text**
  - [x] Tokenization and vocabulary concepts.
  - [x] Sparse representations: one-hot and bag-of-words as baselines.
  - [x] Dense word embeddings and contextual representations.
  - [x] Sentence/document representations.
  - [x] Contextualization using sequence models and Transformers.
  - [x] Semantic similarity and retrieval.
  - [x] OOV/rare-token issues and subword representations as supporting context.
  - [x] Explain how text representations support translation, conversation modelling, and information retrieval.

- [ ] **6. Models for continuous variables**

  - [ ] **6.1 Continuous-variable modelling**
  - [ ] Continuous targets and probability densities.
  - [ ] Regression and conditional distribution modelling.
  - [ ] Likelihood-based objectives and prediction uncertainty.
  - [ ] Distinguish point prediction from probabilistic prediction.
  - [ ] Connect continuous-variable modelling to time-series forecasting.

  - [ ] **6.2 Time-series forecasting**
  - [ ] Time-indexed observations, trend, seasonality, cycles, and noise.
  - [ ] Lagged variables and forecasting horizon.
  - [ ] Autocorrelation and temporal dependence.
  - [ ] Train/validation/test splitting without temporal leakage.
  - [ ] Baseline forecasting methods.
  - [ ] Classical forecasting overview (such as moving averages and autoregressive ideas) as supporting context.
  - [ ] ML approaches using lag features and supervised learning.
  - [ ] Neural sequence approaches and their relation to RNN/LSTM/attention models.
  - [ ] Forecast evaluation: MAE, MSE, RMSE, MAPE and their limitations.
  - [ ] Rolling-origin/time-series cross-validation.
  - [ ] Forecast intervals and uncertainty as supplementary context.
  - [ ] Worked example: construct lagged features, make a forecast, and calculate error metrics.
  - [ ] Common issues: non-stationarity, concept drift, leakage, sparse history, and changing seasonality.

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
