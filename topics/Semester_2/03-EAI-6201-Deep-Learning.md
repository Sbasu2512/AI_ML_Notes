# EAI 6201 – Deep Learning

## 1. Introduction: big-data problems and linear algebra
- [ ] Characteristics and challenges of big-data problems
- [ ] Data volume, velocity, variety and computational constraints
- [ ] Overview of vectors, matrices, tensors and operations
- [ ] Matrix multiplication and tensor shapes in neural networks
- [ ] Dot products, norms and basic derivatives
- [ ] Dataset representation: samples, features, labels and batches
- [ ] Training, validation and test splits
- [ ] Data leakage and reproducible experiments

## 2. Feature engineering and machine-learning foundations
- [ ] Feature representation and feature-engineering workflow
- [ ] Numerical and categorical feature handling
- [ ] Feature scaling and normalization
- [ ] Missing values and basic data preprocessing
- [ ] Linear regression: model, loss and fitting
- [ ] Logistic regression and binary classification
- [ ] Multiclass classification overview
- [ ] Classification losses and evaluation metrics
- [ ] Limits of linear models and motivation for neural networks

## 3. Neural networks
- [ ] Biological inspiration versus computational neural networks
- [ ] Artificial neuron, weights, bias and weighted sum
- [ ] Perceptron and multilayer perceptron (MLP)
- [ ] Deep feed-forward network architecture
- [ ] Forward propagation through layers
- [ ] Activation functions: sigmoid, tanh, ReLU and variants
- [ ] Output activations for regression and classification
- [ ] Cost/loss functions: mean squared error and cross-entropy
- [ ] Softmax and multiclass probability outputs
- [ ] Parameters, hyperparameters and model capacity
- [ ] Overfitting and underfitting
- [ ] Bias-variance intuition and generalization
- [ ] Universal approximation theorem: statement and interpretation

## 4. Gradient-based learning
- [ ] Optimization objective and empirical risk
- [ ] Derivatives, partial derivatives and gradients
- [ ] Chain rule and computational graphs
- [ ] Gradient descent (GD)
- [ ] Stochastic gradient descent (SGD)
- [ ] Mini-batch gradient descent
- [ ] Learning rate and convergence behaviour
- [ ] Backpropagation: computational intuition
- [ ] Backpropagation through a multilayer network
- [ ] Gradients for common activation and loss functions
- [ ] Vanishing and exploding gradients
- [ ] Gradient checking and debugging training

## 5. Regularization
- [ ] Why regularization is needed
- [ ] L1 regularization
- [ ] L2 regularization and weight decay
- [ ] L-infinity regularization: concept and interpretation
- [ ] Dropout and training/inference behaviour
- [ ] Early stopping using validation performance
- [ ] Data augmentation and label-preserving transformations
- [ ] Regularization trade-offs and choosing a method

## 6. Optimization strategies
- [ ] Multivariable Taylor series and local approximation
- [ ] Momentum-based optimization
- [ ] Nesterov accelerated gradient
- [ ] Adaptive learning-rate methods
- [ ] AdaGrad
- [ ] Adam and its moment estimates
- [ ] Learning-rate schedules and warm-up: supplementary practice
- [ ] Compare GD, SGD, momentum, Nesterov, AdaGrad and Adam
- [ ] Practical diagnosis of unstable or slow training

## 7. Convolutional Neural Networks (CNNs)
- [ ] Motivation for CNNs and image structure
- [ ] Convolution operation and filters/kernels
- [ ] Feature maps and channels
- [ ] Stride, padding and output dimensions
- [ ] Receptive fields and hierarchical feature learning
- [ ] Pooling operations
- [ ] CNN architecture: convolution, activation and pooling blocks
- [ ] Fully connected output layers
- [ ] CNN applications in computer vision
- [ ] Transfer learning and pretrained CNNs: supplementary practice
- [ ] Evaluate CNN performance and common failure modes

## 8. Recurrent Neural Networks (RNNs)
- [ ] Sequential data and temporal dependencies
- [ ] RNN architecture and hidden state
- [ ] Forward computation through a sequence
- [ ] Backpropagation through time (BPTT)
- [ ] Vanishing/exploding gradients in recurrent models
- [ ] Long Short-Term Memory (LSTM) architecture
- [ ] LSTM cell state and gates
- [ ] Gated Recurrent Unit (GRU) architecture
- [ ] Compare vanilla RNN, LSTM and GRU
- [ ] Applications of RNN-family models in NLP
- [ ] Sequence batching, padding and masking: supplementary practice

## 9. Advanced topics
- [ ] Autoencoders and encoder-decoder structure
- [ ] Reconstruction loss and latent representation
- [ ] Denoising and regularized autoencoders: supplementary concepts
- [ ] Transformer architecture overview
- [ ] Attention mechanism and self-attention
- [ ] Positional information and sequence representations
- [ ] Encoder and decoder blocks: introductory overview
- [ ] Deep reinforcement learning: motivation and basic architecture
- [ ] Relationship between neural networks and value/policy approximation
- [ ] Deep Q-network (DQN): high-level workflow

## 10. Open-source tools and practical work
- [ ] Set up a deep-learning environment and supported framework
- [ ] Load, inspect and preprocess a dataset
- [ ] Implement linear regression and classification baselines
- [ ] Build an MLP for a classification task
- [ ] Inspect loss curves and learning behaviour
- [ ] Implement or verify backpropagation on a small network
- [ ] Compare regularization methods experimentally
- [ ] Train a CNN on an image dataset
- [ ] Train an RNN/LSTM/GRU on sequence data
- [ ] Build an autoencoder
- [ ] Explore a small Transformer model or attention example
- [ ] Record dataset, model, hyperparameters and evaluation metrics
- [ ] Analyse performance on a large-volume dataset within available compute

## 11. Revision and examination preparation
- [ ] Derive forward propagation for a small MLP
- [ ] Work through a backpropagation numerical example
- [ ] Compare common activation and loss functions
- [ ] Explain overfitting, underfitting and regularization
- [ ] Compare GD, SGD and adaptive optimizers
- [ ] Calculate CNN output dimensions for given kernel, stride and padding
- [ ] Explain RNN, LSTM and GRU architectures
- [ ] Explain autoencoders, Transformers and deep RL at outline level
- [ ] Practise model-selection and debugging questions
