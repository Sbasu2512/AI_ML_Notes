# EAI 6304 – Advanced Cloud Computing

## Instructions for generating study notes

For every topic and subtopic:
1. Start with intuition and a practical distributed-systems example.
2. Define the system model, assumptions, terminology, and guarantees.
3. Explain algorithms with message flows, pseudocode, and failure cases.
4. Work through examples involving nodes, replicas, requests, and failures.
5. Discuss consistency, availability, latency, throughput, fault tolerance, and cost.
6. Distinguish concepts explicitly listed in the official outline from supplementary implementation details.
7. End each major topic with exam takeaways and questions with answers.

## Detailed checklist

- [ ] **1. Introduction to cloud computing**
  - [ ] Cloud computing concepts, motivation, and characteristics.
  - [ ] Cloud systems as distributed systems.
  - [ ] Public, private, and hybrid cloud models.
  - [ ] Infrastructure as a Service (IaaS).
  - [ ] Platform as a Service (PaaS).
  - [ ] Software as a Service (SaaS).
  - [ ] Compare service models, responsibilities, advantages, and disadvantages.
  - [ ] Elasticity, scalability, resource pooling, and measured service.
  - [ ] Cloud technologies and examples from AWS and Microsoft Azure.

- [ ] **2. Virtualization and virtual machines**
  - [ ] Virtualization concepts and motivations.
  - [ ] Hypervisors and virtual-machine architecture.
  - [ ] Type 1 and Type 2 hypervisors.
  - [ ] CPU, memory, storage, and I/O virtualization.
  - [ ] Virtual machines and resource isolation.
  - [ ] VM provisioning, migration, and lifecycle.
  - [ ] Virtualization and elastic computing.
  - [ ] Containers versus virtual machines (supplementary comparison).
  - [ ] Performance overheads and isolation trade-offs.

- [ ] **3. Network virtualization and geo-distributed clouds**
  - [ ] Network virtualization concepts.
  - [ ] Virtual networks and logical isolation.
  - [ ] Addressing, routing, and network overlays at a conceptual level.
  - [ ] Data-centre and cloud network architecture.
  - [ ] Geo-distributed cloud systems.
  - [ ] Latency, bandwidth, locality, and data placement.
  - [ ] Replication across geographic regions.
  - [ ] Availability and disaster-recovery considerations.
  - [ ] Trade-offs between locality, consistency, and resilience.

- [ ] **4. Distributed systems foundations**
  - [ ] Distributed-system models and design goals.
  - [ ] Nodes, processes, messages, and communication failures.
  - [ ] Synchronous and asynchronous execution models.
  - [ ] Partial failures and failure detection.
  - [ ] Logical clocks and event ordering (supplementary foundation).
  - [ ] Fault tolerance, replication, and recovery.
  - [ ] Scalability: scale-up versus scale-out.
  - [ ] Performance metrics: latency, throughput, utilization, and tail latency.

- [ ] **5. Leader election in cloud and distributed systems**
  - [ ] Purpose of leader election.
  - [ ] Leader, followers, terms/epochs, and membership.
  - [ ] Failure scenarios that require a new leader.
  - [ ] Classical leader-election algorithm concepts.
  - [ ] Correctness properties: safety and liveness.
  - [ ] Split-brain risks and fencing concepts.
  - [ ] Leader election in industry systems: design motivations and trade-offs.

- [ ] **6. Classical distributed algorithms and industry systems**
  - [ ] Distributed coordination and synchronization.
  - [ ] Mutual exclusion and coordination concepts.
  - [ ] Failure detection and membership changes.
  - [ ] Replication and state-machine replication concepts.
  - [ ] Distributed algorithm correctness.
  - [ ] Message complexity and time/round complexity.
  - [ ] How industry systems apply distributed algorithms.
  - [ ] Operational trade-offs and failure handling.

- [ ] **7. Consensus, Paxos, and recovery in clouds**
  - [ ] Why consensus is required in distributed systems.
  - [ ] Agreement, validity, and termination properties.
  - [ ] Fault assumptions and quorum concepts.
  - [ ] Paxos roles and high-level protocol.
  - [ ] Proposer, acceptor, and learner responsibilities.
  - [ ] Prepare/promise and accept/accepted phases.
  - [ ] Majority quorums and safety intuition.
  - [ ] Failure and retry scenarios.
  - [ ] Consensus versus leader election.
  - [ ] Recovery after node or service failure.
  - [ ] Durable state, logs, snapshots, and replay concepts.
  - [ ] Limits and trade-offs of consensus protocols.

- [ ] **8. Cloud storage: key-value stores and NoSQL systems**
  - [ ] Cloud storage requirements and design goals.
  - [ ] Key-value data model.
  - [ ] NoSQL systems and their use in industry systems.
  - [ ] Compare key-value, document, column-family, and graph data models (supplementary classification).
  - [ ] Partitioning and sharding.
  - [ ] Replication and replica placement.
  - [ ] Consistency models and read/write behaviour.
  - [ ] Indexing and query limitations.
  - [ ] Durability, availability, and recovery.
  - [ ] Choosing a storage model for a cloud application.

- [ ] **9. Big-data programming patterns**
  - [ ] Motivation for distributed data processing.
  - [ ] Data-parallel computation.
  - [ ] MapReduce programming model.
  - [ ] Map and Reduce phases with a worked example.
  - [ ] Shuffle, sort, partitioning, and fault recovery.
  - [ ] Hadoop ecosystem overview.
  - [ ] Apache Spark architecture and execution model.
  - [ ] RDD/DataFrame concepts and transformations/actions.
  - [ ] Batch processing versus stream processing.
  - [ ] Vertex-centric graph processing model.
  - [ ] Continuous dataflow programming model.
  - [ ] Apache Storm as an example named in the course objectives.
  - [ ] Apache Kafka as a cloud application technology.
  - [ ] Topics, partitions, offsets, producers, and consumers.
  - [ ] Delivery semantics and ordering considerations.
  - [ ] Compare MapReduce, Spark, graph processing, and continuous dataflows.

- [ ] **10. Cloud-native computing and microservices**
  - [ ] Cloud-native application principles.
  - [ ] Monoliths and microservices: architecture and trade-offs.
  - [ ] Service boundaries and independent deployment.
  - [ ] Synchronous and asynchronous service communication.
  - [ ] API-based service integration.
  - [ ] Service discovery and configuration concepts.
  - [ ] Resilience patterns: timeouts, retries, circuit breakers, and bulkheads (supplementary implementation concepts).
  - [ ] Stateless and stateful services.
  - [ ] Horizontal scaling and load balancing.
  - [ ] Observability: logs, metrics, and traces.
  - [ ] Deployment, versioning, and service recovery.

- [ ] **11. Application execution models on clouds**
  - [ ] Synchronous execution patterns.
  - [ ] Asynchronous execution patterns.
  - [ ] Request/response versus queue-based workflows.
  - [ ] Designing applications that scale up on one VM.
  - [ ] Designing applications that scale out across multiple VMs.
  - [ ] Work queues, background workers, and task distribution.
  - [ ] Idempotency and safe retries (supplementary implementation concept).
  - [ ] Backpressure and workload management.
  - [ ] Compare execution models for latency-sensitive and batch workloads.

- [ ] **12. Performance, scalability, consistency, and CAP theorem**
  - [ ] Performance analysis at scale.
  - [ ] Latency, throughput, and resource utilization.
  - [ ] Horizontal and vertical scalability.
  - [ ] Consistency, Availability, and Partition Tolerance.
  - [ ] CAP theorem assumptions and interpretation.
  - [ ] Behaviour during network partitions.
  - [ ] Strong consistency and eventual consistency.
  - [ ] Consistency trade-offs in distributed data stores.
  - [ ] Classify application requirements and justify design choices.
  - [ ] Performance bottlenecks and basic capacity reasoning.

## Supplementary preparation (useful, but not separately enumerated in the official outline)

- [ ] Cloud security fundamentals: identity, access control, secrets, encryption, and network boundaries.
- [ ] Infrastructure as Code and repeatable environments.
- [ ] CI/CD and automated deployment.
- [ ] Kubernetes and container orchestration concepts.
- [ ] Database backup, restore testing, and disaster recovery.
- [ ] Cost observability, budgets, and capacity planning.
- [ ] SLOs, SLIs, and error budgets.
- [ ] Data governance and privacy for financial or personal data.

## Practical implementation checklist

- [ ] Deploy a small API and worker as separate services.
- [ ] Add a message broker and demonstrate asynchronous processing.
- [ ] Persist application state in a suitable NoSQL or relational store.
- [ ] Demonstrate horizontal scaling with multiple worker instances.
- [ ] Measure latency and throughput under increasing load.
- [ ] Simulate a worker failure and demonstrate recovery.
- [ ] Document consistency, retry, and failure-handling decisions.
- [ ] Produce an architecture diagram and deployment runbook.
