# EAI 6204 – Federated Learning

## 1. Introduction to Federated Learning
- [ ] Motivation for learning from distributed data
- [ ] Definition and core principles of Federated Learning (FL)
- [ ] Centralized machine learning versus federated learning
- [ ] Data locality and keeping raw data at its source
- [ ] Clients, server, local model and global model
- [ ] Federated training round: participation, local training and aggregation
- [ ] Categories and architectural forms of FL
- [ ] Cross-device and cross-silo FL
- [ ] Centralized, decentralized and hierarchical FL: overview
- [ ] Benefits, assumptions and limitations of FL

## 2. Current developments and challenges
- [ ] Research landscape and current directions in FL
- [ ] Communication cost and communication-efficient learning
- [ ] Client availability and partial participation
- [ ] Statistical heterogeneity and non-IID data
- [ ] System heterogeneity: compute, memory and network differences
- [ ] Client drift and convergence challenges
- [ ] Scalability and deployment considerations
- [ ] Reproducibility and evaluation challenges in FL

## 3. Distributed machine-learning foundations
- [ ] Distributed ML concepts relevant to FL
- [ ] Local objectives and global objective
- [ ] Weighted aggregation across participating clients
- [ ] Data partitioning and client sampling
- [ ] Synchronous and asynchronous training: overview
- [ ] Model aggregation across heterogeneous data sources
- [ ] Communication rounds, local epochs and batch sizes
- [ ] Trade-offs between local computation and communication

## 4. Federated Averaging and optimization
- [ ] Federated Averaging (FedAvg): motivation and algorithm
- [ ] Local model training on each participating client
- [ ] Weighted averaging of client model parameters
- [ ] FedAvg pseudocode and round-by-round execution
- [ ] Worked numerical example of weighted parameter aggregation
- [ ] Effect of client data size on aggregation
- [ ] Effect of local epochs and client participation
- [ ] Optimization challenges in heterogeneous settings
- [ ] Approaches for improving FL optimization: overview
- [ ] Evaluate convergence and global-model performance

## 5. Privacy-Preserving Machine Learning
- [ ] Privacy goals and threat models in distributed learning
- [ ] Why keeping raw data local does not guarantee privacy
- [ ] Information exposure through model updates
- [ ] Gradient leakage and reconstruction risks: conceptual overview
- [ ] Privacy-preserving machine-learning approaches
- [ ] Differential privacy: intuition and formal vocabulary
- [ ] Clipping and noise addition: purpose and trade-offs
- [ ] Privacy budget and privacy-utility trade-off
- [ ] Secure aggregation: purpose and high-level workflow
- [ ] Secure computation, homomorphic encryption and multiparty computation: concepts
- [ ] Compare privacy mechanisms by protection, cost and limitations

## 6. Secure machine learning and FL security
- [ ] Security objectives: confidentiality, integrity and availability
- [ ] Trust assumptions in client-server FL
- [ ] Malicious or compromised participants: threat overview
- [ ] Poisoning and malicious model updates: conceptual understanding
- [ ] Byzantine or faulty client updates
- [ ] Membership-inference and model-inversion risks: conceptual overview
- [ ] Secure communication and authentication concepts
- [ ] Robustness, monitoring and validation of client updates
- [ ] Distinguish privacy protection from security and robustness

## 7. Horizontal Federated Learning
- [ ] Definition and data-partitioning assumptions
- [ ] Sample-space and feature-space relationship
- [ ] HFL architecture and workflow
- [ ] Local training and global aggregation in HFL
- [ ] HFL use cases and limitations
- [ ] Compare HFL with centralized training

## 8. Vertical Federated Learning
- [ ] Definition and data-partitioning assumptions
- [ ] Shared entities and different feature spaces
- [ ] Entity alignment: conceptual overview
- [ ] VFL architecture and workflow
- [ ] Training with vertically partitioned features
- [ ] Privacy and coordination challenges in VFL
- [ ] Compare HFL and VFL
- [ ] Identify when horizontal or vertical FL is appropriate

## 9. Applications of Federated Learning
- [ ] FL applications in computer vision
- [ ] FL applications in natural language processing
- [ ] FL applications in reinforcement learning
- [ ] Applications across organizations and edge devices
- [ ] Practical constraints in real-world deployment
- [ ] Domain-specific privacy, fairness and governance considerations

## 10. Practical frameworks and implementation
- [ ] Understand components of an FL simulation
- [ ] Partition a dataset across simulated clients
- [ ] Build a centralized baseline for comparison
- [ ] Implement a basic FedAvg training loop
- [ ] Simulate IID and non-IID client partitions
- [ ] Measure global and per-client performance
- [ ] Track communication rounds and transmitted model size
- [ ] Compare local training settings and client participation
- [ ] Explore a federated-learning framework
- [ ] Document privacy assumptions and security limitations
- [ ] Reproduce results with fixed seeds and recorded configurations

## 11. Evaluation and research reading
- [ ] Accuracy and task-specific evaluation metrics
- [ ] Per-client performance and fairness
- [ ] Communication and computation cost
- [ ] Convergence behaviour across rounds
- [ ] Privacy-utility trade-offs
- [ ] Read and summarize a relevant FL research paper
- [ ] Identify assumptions, datasets, baselines and limitations in a paper

## 12. Revision and examination preparation
- [ ] Explain FL architecture and training lifecycle
- [ ] Trace one complete FedAvg round
- [ ] Solve a weighted model-aggregation example
- [ ] Compare centralized ML, distributed ML and FL
- [ ] Compare cross-device and cross-silo FL
- [ ] Compare HFL and VFL
- [ ] Explain non-IID data and system heterogeneity
- [ ] Compare privacy-preserving techniques conceptually
- [ ] Discuss FL applications and practical challenges
