# Project II Proposal – FinPilot AI: Cross-Market Fraud Intelligence and Investigation Platform

**Project name:** FinPilot AI  
**Recommended domain:** Fintech / Financial Crime Analytics / Applied AI  
**Project type:** Academic research + data engineering + ML/DL + Generative AI + Reinforcement Learning + full-stack product engineering  
**Primary focus:** Financial fraud detection and investigation prioritisation  
**Markets:** India and the United States  
**Deployment target:** Local-first, self-hosted Fedora environment using Docker Compose and locally served models  
**Semester IV alignment:** EAI 6103 Advanced Machine Learning, EAI 6403 Selective Topics in Generative AI, and EAI 6401 Reinforcement Learning

---

## 1. Executive summary

FinPilot AI is a local-first financial fraud intelligence and investigation-support platform. It combines machine-learning fraud detection, behavioural and graph-based anomaly analysis, retrieval-augmented generation (RAG), and reinforcement-learning-based investigation prioritisation in one reproducible system.

The platform will ingest legally usable public benchmark, regulatory, aggregate financial and synthetic transaction data. It will normalize records, engineer behavioural features, score suspicious activity, explain relevant evidence, and simulate how a constrained investigation team should prioritize alerts.

The research will evaluate each component independently and as part of the integrated system. The project will not claim that synthetic records represent actual Indian or US fraud prevalence, nor that a model can autonomously determine criminality. It is a decision-support and research platform, not a live payment gateway or an automated account-blocking system.

### Formal research title

**“An Integrated Machine Learning, Generative AI and Reinforcement Learning Framework for Cross-Market Financial Fraud Detection and Adaptive Risk Investigation.”**

### Project objective

Design, implement and evaluate a reproducible system that:

1. Detects potentially fraudulent financial transactions using supervised and unsupervised ML.
2. Identifies behavioural and network patterns that may not be visible from an individual transaction alone.
3. Produces evidence-grounded investigation summaries using a local LLM and a curated financial/regulatory knowledge base.
4. Allocates limited investigation capacity using reinforcement learning in a controlled simulation.
5. Evaluates model robustness and workflow performance under clearly defined India-style and US-style data scenarios.

---

## 2. Problem statement

Financial fraud monitoring is challenging because fraud events are rare, patterns evolve, individual transactions may appear legitimate in isolation, and investigation teams have limited capacity. A high-risk score alone does not tell an analyst why an alert was raised, what supporting evidence exists, or which alert should be investigated first.

A useful research system therefore needs to address more than binary classification:

- **Detection:** distinguish suspicious transactions from ordinary activity under severe class imbalance.
- **Context:** incorporate customer behaviour, transaction sequences, device/location signals and relationships between accounts or merchants.
- **Explainability:** present the evidence and relevant policy or regulatory material behind an alert.
- **Prioritisation:** select alerts for investigation under limited time and analyst capacity.
- **Robustness:** measure how performance changes across datasets and simulated market contexts.

FinPilot AI will study these problems using a modular architecture and controlled experiments. India and the US will be treated as distinct data and regulatory contexts, not as interchangeable datasets.

---

## 3. Research questions and hypotheses

The research questions are proposed questions to test; they are not assumed results.

| ID | Research question | Evaluation approach |
|---|---|---|
| RQ1 | How effectively do supervised and unsupervised ML methods detect rare fraudulent transactions? | Compare baseline classifiers and anomaly detectors using imbalance-aware metrics. |
| RQ2 | Do behavioural, sequential and graph-derived features improve detection over transaction-only features? | Feature-family comparisons and ablation studies. |
| RQ3 | Can a local RAG system produce useful, evidence-grounded investigation summaries? | Retrieval, faithfulness, citation and analyst-task evaluation. |
| RQ4 | Can an RL policy improve alert selection when investigation capacity is constrained? | Compare learned policies with FIFO, risk-ranked and rule-based baselines in a simulator. |
| RQ5 | How robust are the models when evaluated across different datasets and market-style scenarios? | Within-dataset and controlled cross-domain experiments. |

### Testable hypotheses

- **H1:** Behavioural and contextual features will improve fraud detection over transaction-only features on at least one held-out evaluation dataset.
- **H2:** Graph-derived features will improve detection of selected coordinated or relationship-based synthetic scenarios.
- **H3:** Retrieval-grounded generation will improve citation correctness and factual grounding compared with an ungrounded LLM baseline.
- **H4:** An RL-based alert-selection policy will improve one or more capacity-aware investigation outcomes over simple prioritisation baselines in the defined simulator.
- **H5:** Cross-domain performance will degrade relative to in-domain performance unless suitable calibration, feature alignment or adaptation is applied.

The hypotheses must be accepted, rejected or qualified using experimental results. Do not write them as established findings in the final report.

---

## 4. Why this is a strong research and portfolio project

The project demonstrates a connected set of capabilities rather than three unrelated semester assignments.

- **Applied ML researcher:** class imbalance, feature engineering, model comparison, calibration, anomaly detection, explainability and domain shift.
- **Generative AI engineer:** document processing, embeddings, hybrid retrieval, RAG evaluation, local inference and grounded report generation.
- **RL researcher/engineer:** MDP formulation, reward design, constrained decision-making, policy evaluation and simulation.
- **Fintech engineer:** fraud-monitoring workflows, risk analytics, auditability and careful handling of financial data.
- **Full-stack engineer:** React dashboard, typed APIs, relational schema, asynchronous jobs, authentication boundaries and integration testing.
- **Platform engineer:** local container deployment, reproducibility, observability, resource management and recovery procedures.

A rigorous, reproducible implementation with honest limitations is more valuable than an oversized system or unsupported claims of production-grade fraud prevention.

---

## 5. Finalized scope

### 5.1 In scope – minimum complete product

- [ ] Import benchmark, public reference and synthetic transaction datasets from documented sources.
- [ ] Record source, licence/terms, dataset version, retrieval date and transformation lineage.
- [ ] Normalize transactions into a common internal schema without erasing source-specific fields.
- [ ] Validate data, detect duplicates and report missing or invalid values.
- [ ] Generate controlled synthetic India-style and US-style transaction scenarios.
- [ ] Train and evaluate supervised fraud classifiers.
- [ ] Train and evaluate at least one unsupervised anomaly detector.
- [ ] Engineer transaction velocity, behavioural and sequence features.
- [ ] Build graph-derived features for account/device/merchant relationships.
- [ ] Produce calibrated or thresholded risk scores with model/version metadata.
- [ ] Generate feature-level explanations for model outputs.
- [ ] Ingest a curated collection of public regulatory and financial reference documents.
- [ ] Implement local RAG using a locally served Qwen model through Ollama.
- [ ] Generate investigation summaries that cite retrieved source passages.
- [ ] Implement an investigation-queue simulator with a fixed capacity constraint.
- [ ] Compare FIFO, highest-risk-first, rule-based and RL policies.
- [ ] Provide a React dashboard for alerts, cases, model evaluation, graph context and the RAG assistant.
- [ ] Expose versioned APIs and asynchronous jobs.
- [ ] Track experiments, model artefacts, dataset versions and audit events.
- [ ] Run the complete system locally using Docker Compose.
- [ ] Provide automated tests, reproducible experiments and a research report.

### 5.2 Explicitly out of scope for the initial release

- [ ] Live connection to bank accounts, card networks, UPI rails, payment processors or US payment networks.
- [ ] Real-time authorization, payment blocking, fund freezing or account closure.
- [ ] Autonomous accusation of a customer or merchant of criminal activity.
- [ ] Production case-management integrations with banks or law-enforcement agencies.
- [ ] Use of private customer data without documented authorization and governance.
- [ ] Claims that aggregate payment statistics are transaction-level labelled fraud records.
- [ ] Claims that a European benchmark proves performance on Indian or US transactions.
- [ ] A general-purpose financial chatbot unrelated to fraud investigation.
- [ ] Multi-cloud deployment, Kubernetes or a large distributed streaming platform in the first version.
- [ ] A custom foundation model trained from scratch.

### 5.3 Definition of done

The project is complete when a user can import a documented dataset, validate and normalize it, run a versioned detection model, inspect an alert and its explanation, view related graph context, ask the local RAG assistant a question with source citations, and run an investigation-prioritisation simulation comparing baseline and RL policies. The workflow must be reproducible from documented commands and produce evaluation artefacts.

---

## 6. Users and primary workflows

### 6.1 Intended user roles

| Role | Main responsibilities |
|---|---|
| Researcher / administrator | Import datasets, configure experiments, train models and inspect evaluation results. |
| Fraud analyst (simulated workflow) | Review alerts, inspect evidence and record a simulated disposition. |
| Reviewer | Inspect model explanations, source citations, audit history and experiment reports. |

Authentication and role-based access should be implemented if multiple users are supported. A single-user local demonstration may begin with a restricted local account, but must not expose administrative endpoints without protection.

### 6.2 Primary workflow

1. Administrator creates a dataset source entry and imports a dataset.
2. Ingestion worker validates the file and records its provenance.
3. Normalization and feature-generation jobs create the canonical transaction representation.
4. A selected model version scores the transactions and creates alert records.
5. Analyst opens an alert and sees its risk score, feature explanation and relevant entity/transaction relationships.
6. Analyst asks the investigation assistant a question; the RAG service retrieves relevant source passages and generates a cited response.
7. The alert is placed into a simulated investigation queue.
8. The RL simulator evaluates how different policies allocate a fixed investigation budget.
9. Dashboard presents detection and queue-policy metrics for the selected experiment.

---

## 7. Functional requirements

Priority definitions: **P0 = required for the minimum complete project; P1 = important research extension; P2 = optional stretch goal.**

### FR-01 – Dataset and source management

- [ ] **P0** Register datasets with source name, source URL, source type, licence/terms note, retrieval date, version and market context.
- [ ] **P0** Upload supported CSV files through the local API or documented CLI.
- [ ] **P0** Store original files without silently overwriting previous versions.
- [ ] **P0** Record file checksum, row count, column names, data types and import status.
- [ ] **P0** Reject unsupported formats and report validation errors clearly.
- [ ] **P1** Support repeatable scheduled ingestion for selected public APIs where terms and rate limits permit.
- [ ] **P1** Track dataset lineage from raw import through normalized and feature datasets.

### FR-02 – Data validation and normalization

- [ ] **P0** Validate required identifiers, timestamps, amount and currency fields where present.
- [ ] **P0** Normalize timestamps to UTC internally while retaining source timezone/offset where available.
- [ ] **P0** Normalize currencies using ISO currency codes; do not convert amounts unless a dated FX source and conversion methodology are recorded.
- [ ] **P0** Detect duplicate records using source-aware keys and checksums.
- [ ] **P0** Report null rates, invalid values, duplicate counts and schema mismatches.
- [ ] **P0** Map source fields to the canonical schema using versioned mapping configurations.
- [ ] **P1** Add data-quality thresholds and quarantine records that fail critical validation.

### FR-03 – Synthetic transaction generation

- [ ] **P0** Generate clearly labelled synthetic transaction records for controlled experiments.
- [ ] **P0** Support ordinary activity and configurable fraud-like scenarios.
- [ ] **P0** Include reproducible random seeds and generator version.
- [ ] **P0** Keep generator scenario labels and rules separate from model input features to reduce target leakage.
- [ ] **P1** Generate connected synthetic entities, shared devices and coordinated transaction networks.
- [ ] **P1** Support configurable India-style and US-style currencies, channels and merchant categories without claiming to model actual national fraud distributions.

### FR-04 – Feature engineering

- [ ] **P0** Generate amount, time-of-day, day-of-week and transaction-type features where source fields permit.
- [ ] **P0** Generate velocity features over defined windows, such as transaction count and amount totals.
- [ ] **P0** Generate customer/account baseline deviation features where sufficient history exists.
- [ ] **P0** Prevent future records from contributing to historical features.
- [ ] **P1** Generate sequential features for transaction histories.
- [ ] **P1** Generate graph-derived degree, neighbour, shared-device and community features.
- [ ] **P1** Version feature definitions and persist feature-generation metadata.

### FR-05 – Fraud detection and risk scoring

- [ ] **P0** Train a Logistic Regression baseline.
- [ ] **P0** Train a Random Forest and/or gradient-boosted tree model such as XGBoost.
- [ ] **P0** Train an Isolation Forest anomaly detector.
- [ ] **P0** Evaluate models with chronological or source-appropriate partitions and leakage controls.
- [ ] **P0** Store model artefacts, parameters, training dataset version and evaluation metrics.
- [ ] **P0** Generate a score and model-version reference for each scored record.
- [ ] **P0** Support configurable alert thresholds and record the threshold used.
- [ ] **P0** Display a warning that a risk score is a model output, not proof of fraud.
- [ ] **P1** Add autoencoder-based anomaly detection.
- [ ] **P1** Add LSTM or Transformer sequence modelling if dataset size and compute permit.
- [ ] **P1** Evaluate probability calibration and threshold selection.
- [ ] **P2** Explore a graph neural network if graph data and evaluation quality justify the complexity.

### FR-06 – Explainability and evidence

- [ ] **P0** Provide feature contribution explanations for supported models, using SHAP where appropriate.
- [ ] **P0** Display the most influential features and their values for an alert.
- [ ] **P0** Preserve model name, version, score, threshold and explanation metadata.
- [ ] **P0** Distinguish model-derived evidence from analyst notes and retrieved regulatory text.
- [ ] **P1** Provide local explanations for individual alerts and aggregate feature importance for a model run.

### FR-07 – Graph intelligence

- [ ] **P0** Represent available customers/accounts, merchants, devices and transactions as typed entities and relationships.
- [ ] **P0** Display graph context for an alert when linked entities exist.
- [ ] **P1** Calculate graph features such as degree, shared-device count and suspicious-neighbour counts.
- [ ] **P1** Identify synthetic coordinated patterns and suspicious paths in controlled datasets.
- [ ] **P2** Evaluate graph neural networks against non-graph baselines.

### FR-08 – Document knowledge base and RAG

- [ ] **P0** Ingest a curated set of legally accessible public regulatory, policy and financial reference documents.
- [ ] **P0** Store document title, issuer, jurisdiction, publication/effective date where available, URL, retrieval date and checksum.
- [ ] **P0** Extract text, split it into traceable chunks and retain page/section metadata where available.
- [ ] **P0** Generate embeddings and index chunks in a local vector database.
- [ ] **P0** Retrieve relevant chunks for an analyst question.
- [ ] **P0** Generate answers through a local Qwen model served by Ollama.
- [ ] **P0** Cite retrieved document title and page/section or chunk reference in generated answers.
- [ ] **P0** State when the knowledge base does not contain sufficient evidence.
- [ ] **P0** Never present generated text as legal advice or as a verified regulatory conclusion without source support.
- [ ] **P1** Add hybrid lexical and vector retrieval with reranking.
- [ ] **P1** Evaluate retrieval recall, citation correctness, faithfulness and answer completeness.
- [ ] **P1** Generate structured investigation summaries from alert evidence and retrieved policy context.

### FR-09 – Reinforcement-learning investigation simulator

- [ ] **P0** Define the investigation queue as a finite-horizon or episodic decision process.
- [ ] **P0** Define state features using available alert risk, age, queue position, prior actions and remaining capacity.
- [ ] **P0** Define actions such as investigate an alert, defer an alert or select the next alert.
- [ ] **P0** Define reward terms for useful detections, missed events, false-positive investigations, delay and resource consumption.
- [ ] **P0** Prevent the agent from accessing the true fraud label before its action.
- [ ] **P0** Implement FIFO and highest-risk-first baselines.
- [ ] **P0** Implement a simple rule-based prioritisation baseline.
- [ ] **P0** Implement tabular Q-learning for a suitably discretized state/action space.
- [ ] **P1** Implement DQN if the state representation warrants it.
- [ ] **P1** Consider PPO or actor-critic only after baseline comparisons are stable.
- [ ] **P0** Evaluate policies over repeated seeds and fixed investigation capacity.
- [ ] **P0** Report reward components separately so that a high total reward cannot conceal poor operational outcomes.
- [ ] **P0** Label all results as simulator results, not proof of real-world operational improvement.

### FR-10 – Dashboard and case review

- [ ] **P0** Show dataset status, transaction volume and data-quality summaries.
- [ ] **P0** Show alert counts by risk band and model version.
- [ ] **P0** Provide searchable and filterable alert lists.
- [ ] **P0** Provide an alert detail view with score, explanation, source context and graph context where available.
- [ ] **P0** Provide an investigation assistant with citations.
- [ ] **P0** Provide model evaluation and experiment comparison views.
- [ ] **P0** Provide an RL simulator configuration and results view.
- [ ] **P1** Provide cross-market comparison views with clear dataset and domain labels.
- [ ] **P1** Provide export of research results and synthetic/demo data in documented formats.

### FR-11 – Jobs, audit and administration

- [ ] **P0** Run ingestion, feature generation, training, bulk scoring and document indexing as background jobs.
- [ ] **P0** Expose job status, progress, timestamps and error summaries.
- [ ] **P0** Make retried jobs idempotent where practical.
- [ ] **P0** Record audit events for imports, model training, scoring runs and simulated case actions.
- [ ] **P1** Support job cancellation and controlled retry.
- [ ] **P1** Add backup and restore scripts for database metadata and local artefacts.

---

## 8. Non-functional requirements

| ID | Category | Requirement / acceptance direction |
|---|---|---|
| NFR-01 | Local deployment | The minimum system must run on the target Fedora workstation/server using documented Docker Compose commands. |
| NFR-02 | Resource awareness | Services must have configurable CPU, memory and GPU usage; model inference must be able to fall back to CPU where supported. |
| NFR-03 | Reproducibility | Experiments must record seeds, dataset versions, feature versions, parameters, code revision and model artefact references. |
| NFR-04 | Data integrity | Raw imported files and source metadata must be retained or versioned; transformations must be traceable. |
| NFR-05 | Security | No secrets in source control; restrict local service exposure; validate uploads; use least-privilege service configuration. |
| NFR-06 | Privacy | Do not ingest real personal financial data without authorization, lawful basis, minimization and appropriate safeguards. Default demonstrations use public or synthetic data. |
| NFR-07 | Explainability | Every generated alert must identify the model/version and make clear that a score is not a determination of wrongdoing. |
| NFR-08 | RAG grounding | Generated answers must provide traceable citations or explicitly state that adequate evidence was not retrieved. |
| NFR-09 | Reliability | Background jobs must expose failure state and useful logs; retry behaviour must not silently duplicate outputs. |
| NFR-10 | Observability | Provide structured logs, health endpoints, job metrics and basic resource monitoring. |
| NFR-11 | Maintainability | Separate ingestion, feature engineering, ML, RAG, RL, API and UI modules with documented interfaces. |
| NFR-12 | Performance | Establish measured local baselines for ingestion throughput, scoring throughput, retrieval latency and dashboard response time; do not invent performance targets before benchmarking. |
| NFR-13 | Accessibility | Dashboard controls must be keyboard-operable, labelled and readable at common desktop resolutions. |
| NFR-14 | Portability | Configuration must be environment-driven; avoid hard-coded host paths and machine-specific secrets. |
| NFR-15 | Auditability | Important data and model operations must record actor, time, operation, input reference and outcome. |
| NFR-16 | Safety | The product must not execute payments, block accounts or make autonomous adverse decisions. |

### Local hardware considerations

The initial target is a Fedora environment with an NVIDIA RTX 5060 8GB GPU, 16GB system RAM and a modern Intel CPU. This is sufficient to build the system in stages, but it is not a reason to load every service and model simultaneously.

- Use compact/quantized local LLM variants and modest context lengths.
- Keep model training, document embedding and LLM inference workloads configurable and sequential where VRAM is constrained.
- Start with CPU-friendly classical ML and small datasets.
- Use batch inference and background jobs rather than large synchronous API requests.
- Treat GPU acceleration as an optimization; provide a documented CPU path for supported workloads.
- Do not assume that a container can access the GPU until NVIDIA Container Toolkit and container-level GPU visibility have been verified.

---

## 9. Dataset strategy and data governance

The project needs different data sources for different research questions. No single source should be presented as a complete representation of Indian and US transaction fraud.

### 9.1 India-oriented sources

| Source | Intended use | Important limitation |
|---|---|---|
| Reserve Bank of India – DBIE | Aggregate banking, payments and macro-financial context. https://data.rbi.org.in/ | Aggregate statistics are not labelled transaction-level fraud records. |
| National Payments Corporation of India | Public payment-system and UPI aggregate statistics. https://www.npci.org.in/ | Public aggregate data does not provide a labelled individual transaction dataset. |
| Securities and Exchange Board of India | Public circulars, regulations and investor-protection material for the document knowledge base. https://www.sebi.gov.in/ | Regulatory text is knowledge-base material, not a transaction fraud label source. |
| National Stock Exchange of India | Selected public market/context information where terms permit. https://www.nseindia.com/ | Check access terms and licensing before collection or redistribution. |

### 9.2 US-oriented sources

| Source | Intended use | Important limitation |
|---|---|---|
| SEC EDGAR APIs | Public company filings and structured company facts for contextual document experiments. https://www.sec.gov/search-filings/edgar-application-programming-interfaces | Not a labelled payment fraud dataset. Follow SEC fair-access guidance. |
| FRED API | Macroeconomic context for optional contextual analysis. https://fred.stlouisfed.org/docs/api/fred/ | Macro series are not transaction-level fraud labels. |
| CFPB Consumer Complaint Database | Consumer complaint records and issue categories for exploratory context. https://www.consumerfinance.gov/data-research/consumer-complaints/ | Complaints are not verified fraud labels; preserve the database's interpretation and limitations. |
| Public regulatory material | Document retrieval and evidence-grounded question answering. | Store issuer, jurisdiction, publication/effective dates and source links. |

### 9.3 Benchmark dataset

**ULB credit-card fraud dataset**  
https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud

- Commonly described as a European credit-card transaction benchmark from 2013.
- It contains 284,807 transactions and 492 fraud examples in the commonly distributed version.
- It is useful for imbalanced classification experiments and reproducible comparisons.
- It is not an Indian or US dataset and must not be described as one.
- Review dataset terms and cite the original dataset description in the report.

### 9.4 Synthetic data

Build a deterministic generator for UPI-style and card/payment-style scenarios. Example canonical fields:

- `transaction_id`
- `customer_id`
- `account_id`
- `merchant_id`
- `device_id`
- `amount`
- `currency`
- `event_time`
- `transaction_type`
- `channel`
- `merchant_category`
- `country_code` or market context
- `location_token` (synthetic or appropriately coarsened)
- `velocity_features`
- `is_synthetic`
- `scenario_id`
- `fraud_label` (available only for evaluation and offline training)

Possible controlled scenarios:

- Unusual amount relative to an account's historical baseline.
- Rapid repeated transactions.
- Sudden change in transaction channel or device.
- Synthetic account-takeover sequence.
- Unusual geographic pattern.
- Multiple accounts sharing a device or destination.
- Coordinated transfers across a synthetic network.
- Suspicious merchant relationship patterns.

**Leakage control:** Scenario identifiers, generator rules and direct proxies for the synthetic label must not be included in model features unless the experiment explicitly studies them. Keep ground-truth labels hidden from the RL policy until after an action is selected.

### 9.5 Data handling rules

- Record the original source and the date the data was obtained.
- Read and comply with source terms, rate limits and redistribution restrictions.
- Preserve raw source data separately from normalized records.
- Keep market context and dataset identity attached to every experiment.
- Do not merge unrelated datasets and then imply they represent one population.
- Do not infer real fraud prevalence from a deliberately generated synthetic dataset.
- Do not interpret complaints, alerts or anomalies as confirmed criminal conduct.
- Document missingness, sampling, anonymization and label quality.

---

## 10. Research methodology

### 10.1 Overall design

Use a quantitative experimental design with controlled comparisons, ablation studies and reproducible evaluation. Each technical contribution must have its own baseline and evaluation protocol before integration.

### 10.2 Data partitioning and leakage prevention

- Use source-appropriate train/validation/test partitions.
- Prefer chronological partitions when timestamps and temporal behaviour are meaningful.
- Group related entities or sequences where random row splitting could leak identity or behaviour across partitions.
- Fit scalers, encoders, feature selection and resampling procedures on training data only.
- Apply oversampling only within training folds.
- Tune thresholds on validation data, not on the final test set.
- Keep a final holdout set untouched until model selection is complete.
- Ensure graph construction for a test prediction uses only information available at that prediction time.
- Record dataset and feature pipeline versions for every run.

### 10.3 Experiment A – supervised and unsupervised detection

Models:

1. Logistic Regression baseline.
2. Random Forest.
3. XGBoost or another justified gradient-boosted tree.
4. Isolation Forest.
5. Optional autoencoder.
6. Optional LSTM/Transformer sequence model.

Evaluation metrics:

- Precision, recall and F1.
- PR-AUC as a primary metric for severe class imbalance.
- ROC-AUC as a secondary metric, not the sole performance measure.
- False-positive rate.
- Recall at a fixed alert/investigation capacity.
- Precision at K or recall at K where queue ranking is relevant.
- Calibration metrics and reliability plots where probability estimates are used.

Report the confusion matrix and class prevalence for every evaluated split. Compare thresholds and explain the operational trade-off between missed events and investigation workload.

### 10.4 Experiment B – behavioural, sequential and graph features

Compare:

- Transaction-only features.
- Transaction plus velocity/behavioural features.
- Transaction plus sequence features.
- Transaction plus graph-derived features.
- Combined feature set.

Use ablation studies to measure incremental contribution. Include error analysis for false positives and false negatives. Graph and sequence methods should only be retained if data quality and controlled experiments justify them.

### 10.5 Experiment C – explainability

- Generate local explanations for selected alerts.
- Check that explanations are consistent with model inputs and the correct model version.
- Review whether explanations are understandable and actionable in a simulated analyst task.
- Document limitations: feature attribution is not causal proof and does not establish intent.

### 10.6 Experiment D – RAG and investigation summaries

Compare at least:

1. Base local LLM without retrieval.
2. RAG with vector retrieval.
3. RAG with hybrid retrieval or reranking, if implemented.

Evaluate:

- Retrieval Recall@K.
- Mean Reciprocal Rank (MRR).
- Citation correctness.
- Faithfulness to retrieved evidence.
- Answer completeness against a prepared question set.
- Unsupported-claim rate.
- Ability to abstain when evidence is missing.

Create a manually reviewed evaluation set of questions and expected source passages. Use questions that distinguish jurisdictions and effective dates. A document from one jurisdiction must not be used as authority for another without an explicit explanation.

### 10.7 Experiment E – RL investigation prioritisation

**MDP formulation**

- **State:** current alert queue summary, model risk scores, alert age, relevant observable context, remaining investigation capacity and recent action history.
- **Action:** select an alert to investigate, defer an alert, or choose the next item according to the simulator's action design.
- **Transition:** update queue state and resource availability after an action.
- **Reward:** combine useful detections, missed events, false-positive investigation cost, delay and resource consumption.
- **Episode:** a defined simulated work period or fixed number of available investigation actions.

Candidate policies:

- FIFO.
- Highest risk score first.
- Transparent rule-based prioritisation.
- Tabular Q-learning.
- DQN.
- Optional PPO/actor-critic as a stretch experiment.

Evaluation:

- Useful events found within fixed capacity.
- Missed events.
- False-positive investigations.
- Average time-to-investigation or simulated delay.
- Resource/capacity utilization.
- Reward components and cumulative reward.
- Variation across random seeds and scenario mixes.

The policy must not observe the hidden fraud label before acting. Rewards may use the outcome after the simulated investigation, as delayed feedback. Compare policies using identical scenario seeds and capacity settings where possible.

### 10.8 Experiment F – cross-domain robustness

Use careful language:

- In-domain: train and test within the same dataset family using valid splits.
- Cross-dataset: train on one dataset and evaluate on another only where feature semantics are compatible.
- Synthetic domain shift: vary scenario distributions, currency, channel mix, behaviour and class prevalence in controlled ways.
- Calibration/adaptation: evaluate any adjustment using a separate validation set.

A cross-dataset result is evidence about the specific datasets and protocol, not proof of generalization to all banks, countries or payment systems.

### 10.9 Statistical reporting

- Report repeated runs where stochastic training or simulation is involved.
- Include confidence intervals or dispersion measures where appropriate.
- Document random seeds and hyperparameter search budgets.
- Report negative results and failed approaches.
- Avoid comparing metrics calculated on different populations as if they were directly equivalent.
- Include ablation tables and error analysis, not only a single headline score.

---

## 11. Detailed system architecture

### 11.1 Logical architecture

```text
 Public / Benchmark / Synthetic Data       Regulatory & Reference Documents
                 |                                      |
                 v                                      v
       Dataset Ingestion API / CLI             Document Ingestion Worker
                 |                                      |
                 v                                      v
       Validation + Normalization              Parsing + Chunking
                 |                                      |
                 v                                      v
        Canonical Transaction Store             Embedding + Vector Index
                 |
                 v
       Feature Engineering Pipeline
                 |
        +--------+---------+
        |        |         |
        v        v         v
     Tabular  Sequence   Graph Feature
      ML       Features    Builder
        |        |         |
        +--------+---------+
                 |
                 v
        Fraud Scoring / Explainability
                 |
                 v
          Alert + Case Store
                 |
       +---------+-------------------+
       |                             |
       v                             v
 Graph Context API             RAG Investigation API
       |                             |
       |                       Local Qwen via Ollama
       |                             |
       +--------------+--------------+
                      |
                      v
             Investigation Queue
                      |
                      v
             RL Simulation Service
                      |
                      v
          Metrics / Experiments / Reports
                      |
                      v
              FastAPI Application
                      |
                      v
             React + TypeScript UI

 PostgreSQL: metadata, transactions, alerts, jobs, audit, experiments
 Local filesystem/object directories: raw files, document files, model artefacts
 Qdrant: document embeddings and retrieval index
 Redis + worker queue: optional local asynchronous job broker
 MLflow: experiment tracking and model artefact metadata
```

### 11.2 Service boundaries

| Service/module | Responsibility | Initial implementation |
|---|---|---|
| `api` | Versioned REST API, validation, orchestration and auth boundary | FastAPI |
| `ingestion` | File/API imports, checksums, provenance and validation | Python worker module |
| `feature` | Canonical feature generation and dataset building | Python, pandas/Polars |
| `fraud` | Training, scoring, calibration and explanations | scikit-learn, XGBoost, PyTorch |
| `graph` | Entity relationship construction and graph features | NetworkX; optional PyTorch Geometric |
| `documents` | Document metadata, parsing, chunking and indexing jobs | Python document pipeline |
| `rag` | Retrieval, prompt construction, citations and local LLM calls | Qdrant + Ollama/Qwen |
| `rl` | MDP environment, baseline policies and RL training/evaluation | Gymnasium; Q-learning/DQN |
| `jobs` | Background job lifecycle, retries and status | Redis + RQ/Celery, or a simpler worker initially |
| `web` | Dashboard and research workflow | React + TypeScript |

These are logical boundaries. Begin as a modular monolith with a separate worker process rather than creating many independently deployed microservices prematurely.

### 11.3 Local deployment topology

Recommended first deployment:

- `frontend`: React production build served locally.
- `api`: FastAPI application.
- `worker`: ingestion, feature, training, scoring and indexing jobs.
- `postgres`: relational metadata and transactional records.
- `qdrant`: local vector database.
- `redis`: optional job broker/cache.
- `ollama`: local model runtime, preferably managed on the host if that simplifies GPU access.
- `mlflow`: optional experiment tracking service.
- `prometheus`/`grafana`: optional observability extension.

Use Docker Compose profiles to keep optional services disabled until needed. Persist database, vector index, model and uploaded-file volumes. Keep secrets and local configuration in an untracked `.env` file.

### 11.4 Key architecture decisions

1. **Modular monolith first:** one API and one worker codebase with explicit modules; split services only when operationally justified.
2. **PostgreSQL as system of record:** structured transactions, alerts, cases, jobs, provenance and audit data.
3. **Filesystem/object directory for raw artefacts:** preserve uploaded files and model files outside the relational database.
4. **Qdrant for retrieval:** store embeddings with document/chunk metadata; PostgreSQL remains authoritative for document records.
5. **Asynchronous long-running work:** ingestion, training, scoring and indexing must not block normal API requests.
6. **Local LLM boundary:** RAG calls the Ollama HTTP interface through a backend adapter; the browser never calls the model runtime directly.
7. **Versioned experiments:** datasets, features, models, policies and evaluation results must be traceable.
8. **No live payment actions:** all investigation actions are simulated or manually recorded in the research application.

---

## 12. Database schema

Use PostgreSQL as the primary database. The following is the proposed logical schema; implementation may use UUID primary keys, JSONB for extensible metadata and migrations managed by Alembic.

### 12.1 Entity relationship overview

```text
data_sources 1---N datasets 1---N import_jobs
                         |
                         v
                   transactions
                    |    |    |
                    v    v    v
                  alerts entities transaction_entities
                    |          |
                    v          v
                  cases      relationships
                    |
                    v
                case_events

documents 1---N document_chunks ---> vector index (Qdrant)

model_versions 1---N scoring_runs 1---N alerts
experiments 1---N experiment_runs
rl_policies 1---N rl_simulations 1---N rl_episode_metrics

jobs
audit_events
```

### 12.2 Core tables

#### `data_sources`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Source identifier |
| `name` | VARCHAR(200) | Human-readable source |
| `source_type` | VARCHAR(40) | `benchmark`, `public_api`, `public_file`, `synthetic`, `manual` |
| `market` | VARCHAR(10) | `IN`, `US`, `EU`, `GLOBAL`, `UNKNOWN` |
| `source_url` | TEXT | Original source URL |
| `terms_notes` | TEXT | Licence/access notes |
| `created_at` | TIMESTAMPTZ | Record creation |

#### `datasets`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Dataset version |
| `source_id` | UUID FK | References `data_sources.id` |
| `name` | VARCHAR(200) | Dataset name |
| `version` | VARCHAR(80) | Source or local version |
| `market_context` | VARCHAR(20) | Market/domain label |
| `is_synthetic` | BOOLEAN | Explicit synthetic marker |
| `file_uri` | TEXT | Local storage reference |
| `checksum_sha256` | CHAR(64) | Integrity checksum |
| `row_count` | BIGINT | Imported row count |
| `schema_json` | JSONB | Observed schema |
| `metadata_json` | JSONB | Licence, notes, generator seed, etc. |
| `created_at` | TIMESTAMPTZ | Import timestamp |

#### `import_jobs`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Import job |
| `dataset_id` | UUID FK | Dataset |
| `status` | VARCHAR(20) | `queued`, `running`, `succeeded`, `failed`, `cancelled` |
| `started_at` | TIMESTAMPTZ NULL | Start |
| `finished_at` | TIMESTAMPTZ NULL | End |
| `rows_read` | BIGINT | Rows read |
| `rows_accepted` | BIGINT | Rows accepted |
| `rows_rejected` | BIGINT | Rows rejected |
| `error_summary` | TEXT NULL | Safe diagnostic |
| `created_at` | TIMESTAMPTZ | Created |

#### `transactions`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Internal identifier |
| `dataset_id` | UUID FK | Dataset provenance |
| `source_record_id` | VARCHAR(200) | Original source ID where available |
| `customer_token` | VARCHAR(200) NULL | Synthetic/pseudonymous token |
| `account_token` | VARCHAR(200) NULL | Synthetic/pseudonymous token |
| `merchant_token` | VARCHAR(200) NULL | Synthetic/pseudonymous token |
| `device_token` | VARCHAR(200) NULL | Synthetic/pseudonymous token |
| `amount` | NUMERIC(20,6) NULL | Original amount |
| `currency` | CHAR(3) NULL | ISO currency code |
| `event_time` | TIMESTAMPTZ NULL | Event time |
| `transaction_type` | VARCHAR(80) NULL | Source-normalized type |
| `channel` | VARCHAR(80) NULL | Channel |
| `merchant_category` | VARCHAR(100) NULL | Category |
| `market` | VARCHAR(10) | Market context |
| `is_synthetic` | BOOLEAN | Synthetic marker |
| `source_payload` | JSONB | Selected source fields; avoid unnecessary personal data |
| `created_at` | TIMESTAMPTZ | Ingestion time |

Recommended indexes: `(dataset_id, event_time)`, `(account_token, event_time)`, `(customer_token, event_time)`, and source-aware uniqueness where reliable.

#### `entities`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Entity ID |
| `dataset_id` | UUID FK | Dataset |
| `entity_type` | VARCHAR(30) | `customer`, `account`, `merchant`, `device`, `location` |
| `entity_token` | VARCHAR(200) | Pseudonymous/synthetic key |
| `attributes_json` | JSONB | Minimal non-sensitive attributes |

Unique constraint: `(dataset_id, entity_type, entity_token)`.

#### `relationships`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Relationship ID |
| `dataset_id` | UUID FK | Dataset |
| `source_entity_id` | UUID FK | Origin entity |
| `target_entity_id` | UUID FK | Destination entity |
| `relationship_type` | VARCHAR(50) | `used_device`, `transferred_to`, `owns`, `merchant_activity`, etc. |
| `first_seen_at` | TIMESTAMPTZ NULL | First observed |
| `last_seen_at` | TIMESTAMPTZ NULL | Last observed |
| `weight` | NUMERIC(12,4) NULL | Optional aggregate weight |
| `metadata_json` | JSONB | Additional context |

#### `model_versions`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Model version |
| `name` | VARCHAR(150) | Model name |
| `model_type` | VARCHAR(50) | `classifier`, `anomaly_detector`, `sequence`, `graph` |
| `version` | VARCHAR(80) | Version label |
| `artifact_uri` | TEXT | Local model artefact |
| `dataset_id` | UUID FK | Training dataset |
| `feature_version` | VARCHAR(80) | Feature pipeline version |
| `parameters_json` | JSONB | Hyperparameters |
| `metrics_json` | JSONB | Evaluation summary |
| `created_at` | TIMESTAMPTZ | Training completion |

#### `scoring_runs`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Scoring run |
| `model_version_id` | UUID FK | Model used |
| `dataset_id` | UUID FK | Scored dataset |
| `threshold` | NUMERIC(10,8) NULL | Alert threshold |
| `status` | VARCHAR(20) | Run status |
| `record_count` | BIGINT | Records scored |
| `created_at` | TIMESTAMPTZ | Run creation |

#### `alerts`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Alert ID |
| `transaction_id` | UUID FK | Transaction |
| `scoring_run_id` | UUID FK | Scoring run |
| `model_version_id` | UUID FK | Model version |
| `risk_score` | NUMERIC(10,8) | Model score |
| `risk_band` | VARCHAR(20) | `low`, `medium`, `high`, `critical` |
| `threshold_used` | NUMERIC(10,8) NULL | Threshold |
| `status` | VARCHAR(30) | `new`, `queued`, `under_review`, `closed`, `dismissed` |
| `explanation_json` | JSONB | Feature contributions and values |
| `created_at` | TIMESTAMPTZ | Alert time |

#### `cases`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Case ID |
| `alert_id` | UUID FK | Related alert |
| `case_status` | VARCHAR(30) | `open`, `in_review`, `closed` |
| `disposition` | VARCHAR(40) NULL | `simulated_positive`, `simulated_false_positive`, `undetermined`, `not_applicable` |
| `analyst_notes` | TEXT NULL | Notes; synthetic/demo content by default |
| `created_at` | TIMESTAMPTZ | Created |
| `updated_at` | TIMESTAMPTZ | Updated |

#### `case_events`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Event |
| `case_id` | UUID FK | Case |
| `event_type` | VARCHAR(50) | `created`, `viewed`, `note_added`, `status_changed`, `simulated_action` |
| `actor_id` | UUID NULL | User if authentication exists |
| `payload_json` | JSONB | Event details |
| `created_at` | TIMESTAMPTZ | Event time |

#### `documents`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Document |
| `title` | TEXT | Document title |
| `issuer` | VARCHAR(200) | Issuing organization |
| `jurisdiction` | VARCHAR(20) | `IN`, `US`, `GLOBAL`, etc. |
| `document_type` | VARCHAR(60) | Circular, regulation, report, guidance, etc. |
| `publication_date` | DATE NULL | Publication date |
| `effective_date` | DATE NULL | Effective date if stated |
| `source_url` | TEXT | Original URL |
| `file_uri` | TEXT | Local document file |
| `checksum_sha256` | CHAR(64) | Document integrity |
| `metadata_json` | JSONB | Retrieval and parsing metadata |
| `created_at` | TIMESTAMPTZ | Ingestion time |

#### `document_chunks`

| Column | Type | Notes |
|---|---|---|
| `id` | UUID PK | Chunk ID |
| `document_id` | UUID FK | Parent document |
| `chunk_index` | INTEGER | Order in document |
| `text_content` | TEXT | Extracted text |
| `page_number` | INTEGER NULL | Page if available |
| `section_label` | TEXT NULL | Heading/section |
| `embedding_id` | VARCHAR(200) | Corresponding Qdrant point ID |
| `metadata_json` | JSONB | Chunk metadata |

#### `experiments` and `experiment_runs`

`experiments` stores a named research question and protocol. `experiment_runs` stores one execution with dataset version, code revision, seed, configuration, metrics, artefact references, start/end time and status. Keep metrics in JSONB for flexibility, but retain important searchable fields as columns when querying them frequently.

#### `rl_policies`, `rl_simulations` and `rl_episode_metrics`

Store policy name/version, algorithm and parameters; simulator configuration, dataset/scenario version, capacity and seed; and per-episode reward components, useful detections, misses, false-positive investigations, delay and resource usage. Do not store only a single aggregate reward.

#### `jobs` and `audit_events`

`jobs` stores type, status, progress, input/output references, retry count, timestamps and error summary. `audit_events` stores actor, action, resource type/ID, timestamp and minimal metadata for important operations.

### 12.3 Data model rules

- Use UUID primary keys for internal records.
- Use `NUMERIC` for monetary amounts; do not use floating-point types for stored currency values.
- Store timestamps with timezone.
- Use `JSONB` only for flexible metadata, not as a substitute for core relational columns.
- Use pseudonymous tokens for entity linkage; do not store real account numbers, card numbers or credentials.
- Add indexes based on measured query patterns.
- Use Alembic migrations and enforce foreign keys.
- Keep benchmark labels in a controlled evaluation/training path; the online scoring path must not expose ground-truth labels to the model or RL policy.

---

## 13. API design

Base path: `/api/v1`  
Format: JSON over HTTP. Use OpenAPI generated by FastAPI. Long-running operations return a job resource rather than holding the request open.

### 13.1 API conventions

- Use UUIDs for internal resource identifiers.
- Use pagination with `limit` and `cursor` or `offset`.
- Use consistent error responses with a machine-readable code and human-readable message.
- Validate uploaded files by type, size and content.
- Never return raw sensitive source payloads by default.
- Include dataset/model/feature version references in research responses.
- Use idempotency keys for import or job-creation operations where retries could create duplicates.
- Keep the API local-only by default; do not bind publicly without authentication and deployment hardening.

### 13.2 Endpoint catalogue

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/health` | API health and dependency status |
| `GET` | `/system/status` | Local component and worker status |
| `POST` | `/datasets` | Register dataset metadata |
| `GET` | `/datasets` | List datasets |
| `GET` | `/datasets/{dataset_id}` | Dataset details and provenance |
| `POST` | `/datasets/{dataset_id}/imports` | Upload/import dataset; returns job |
| `GET` | `/datasets/{dataset_id}/quality` | Data-quality report |
| `POST` | `/datasets/{dataset_id}/generate-synthetic` | Generate synthetic records; returns job |
| `GET` | `/transactions` | Search normalized transactions |
| `GET` | `/transactions/{transaction_id}` | Transaction detail |
| `POST` | `/features/build` | Start feature-generation job |
| `GET` | `/features/versions` | List feature definitions/versions |
| `POST` | `/models/train` | Start training job |
| `GET` | `/models` | List model versions |
| `GET` | `/models/{model_id}` | Model details and metrics |
| `POST` | `/scoring-runs` | Start bulk scoring job |
| `GET` | `/scoring-runs/{run_id}` | Scoring run status and summary |
| `GET` | `/alerts` | Filter and paginate alerts |
| `GET` | `/alerts/{alert_id}` | Alert details and explanation |
| `GET` | `/alerts/{alert_id}/graph` | Related graph context |
| `POST` | `/alerts/{alert_id}/cases` | Create or open a review case |
| `GET` | `/cases` | List cases |
| `GET` | `/cases/{case_id}` | Case details and event history |
| `POST` | `/cases/{case_id}/events` | Add note or simulated case event |
| `POST` | `/documents` | Register/upload a reference document |
| `POST` | `/documents/{document_id}/index` | Start parsing and indexing job |
| `GET` | `/documents` | List knowledge-base documents |
| `POST` | `/assistant/query` | RAG question and cited answer |
| `GET` | `/assistant/sources/{chunk_id}` | Retrieve cited chunk metadata/text |
| `POST` | `/experiments` | Create experiment definition |
| `POST` | `/experiments/{experiment_id}/runs` | Start experiment run |
| `GET` | `/experiments` | List experiments |
| `GET` | `/experiments/{experiment_id}/runs` | List experiment runs |
| `POST` | `/rl/simulations` | Start RL/baseline simulation |
| `GET` | `/rl/simulations/{simulation_id}` | Simulation status and summary |
| `GET` | `/rl/simulations/{simulation_id}/metrics` | Episode and policy metrics |
| `GET` | `/jobs/{job_id}` | Job status and progress |
| `POST` | `/jobs/{job_id}/cancel` | Request job cancellation |

### 13.3 Example request – create dataset

```json
{
  "name": "synthetic_upi_scenario_v1",
  "source_type": "synthetic",
  "market_context": "IN",
  "is_synthetic": true,
  "version": "1.0.0",
  "metadata": {
    "generator": "finpilot-synth",
    "seed": 42,
    "scenario_profile": "mixed"
  }
}
```

### 13.4 Example response – asynchronous job

```json
{
  "job_id": "9a6a9b12-4d68-4c76-9c5a-0d34aef2e5a1",
  "status": "queued",
  "job_type": "dataset_import",
  "status_url": "/api/v1/jobs/9a6a9b12-4d68-4c76-9c5a-0d34aef2e5a1"
}
```

### 13.5 Example request – RAG assistant

```json
{
  "question": "Which source documents in this knowledge base discuss customer authentication controls?",
  "jurisdiction": "IN",
  "top_k": 5,
  "alert_id": null
}
```

### 13.6 Example response – RAG assistant

```json
{
  "answer": "The retrieved documents discuss the following controls ...",
  "grounding_status": "sources_found",
  "citations": [
    {
      "document_id": "b1b0d0d5-ec1f-4e12-9ed7-51f3f0e52d12",
      "chunk_id": "fd1d30d8-22e7-42d0-bcbd-74c2e52bb22c",
      "title": "Example public reference document",
      "issuer": "Issuing authority",
      "jurisdiction": "IN",
      "page_number": 12,
      "source_url": "https://example.org/document"
    }
  ],
  "model": {
    "provider": "ollama",
    "name": "configured-local-model"
  },
  "disclaimer": "Research support only; verify the cited source and its current applicability."
}
```

The example issuer, document title and URL above are placeholders, not claims about an actual regulation.

### 13.7 Example request – RL simulation

```json
{
  "dataset_id": "a8dcb93e-4b39-4a0d-b6d5-bc2e8d4d0d9c",
  "policies": ["fifo", "risk_ranked", "rule_based", "q_learning"],
  "investigation_capacity": 100,
  "episode_count": 50,
  "seed": 42,
  "reward_config": {
    "useful_detection": 1.0,
    "false_positive_cost": -0.2,
    "missed_event_cost": -1.0,
    "delay_cost": -0.05,
    "resource_cost": -0.01
  }
}
```

Reward values are experimental configuration parameters, not universal business costs. They must be justified and tested through sensitivity analysis.

---

## 14. Repository structure

Recommended repository name: `finpilot-ai`

```text
finpilot-ai/
├── README.md
├── LICENSE
├── .gitignore
├── .env.example
├── docker-compose.yml
├── Makefile
├── pyproject.toml
├── package.json
│
├── docs/
│   ├── proposal/
│   │   └── project-ii-proposal.md
│   ├── architecture/
│   │   ├── system-architecture.md
│   │   ├── data-flow.md
│   │   └── deployment.md
│   ├── api/
│   │   └── api-conventions.md
│   ├── data/
│   │   ├── data-dictionary.md
│   │   ├── dataset-register.md
│   │   └── governance.md
│   ├── research/
│   │   ├── research-questions.md
│   │   ├── experiment-protocol.md
│   │   └── evaluation-plan.md
│   └── decisions/
│       └── adr/
│
├── apps/
│   └── web/
│       ├── package.json
│       ├── src/
│       │   ├── app/
│       │   ├── components/
│       │   ├── features/
│       │   │   ├── overview/
│       │   │   ├── datasets/
│       │   │   ├── transactions/
│       │   │   ├── alerts/
│       │   │   ├── investigations/
│       │   │   ├── graph/
│       │   │   ├── assistant/
│       │   │   ├── experiments/
│       │   │   └── rl-simulator/
│       │   ├── hooks/
│       │   ├── lib/
│       │   ├── routes/
│       │   └── types/
│       └── tests/
│
├── backend/
│   ├── Dockerfile
│   ├── alembic.ini
│   ├── migrations/
│   ├── app/
│   │   ├── main.py
│   │   ├── core/
│   │   │   ├── config.py
│   │   │   ├── logging.py
│   │   │   ├── security.py
│   │   │   └── errors.py
│   │   ├── api/
│   │   │   └── v1/
│   │   │       ├── router.py
│   │   │       ├── datasets.py
│   │   │       ├── transactions.py
│   │   │       ├── features.py
│   │   │       ├── models.py
│   │   │       ├── scoring.py
│   │   │       ├── alerts.py
│   │   │       ├── cases.py
│   │   │       ├── documents.py
│   │   │       ├── assistant.py
│   │   │       ├── experiments.py
│   │   │       ├── rl.py
│   │   │       └── jobs.py
│   │   ├── db/
│   │   │   ├── base.py
│   │   │   ├── session.py
│   │   │   └── models/
│   │   ├── schemas/
│   │   ├── repositories/
│   │   ├── services/
│   │   └── modules/
│   │       ├── ingestion/
│   │       ├── validation/
│   │       ├── normalization/
│   │       ├── synthetic_data/
│   │       ├── features/
│   │       ├── fraud_detection/
│   │       ├── explainability/
│   │       ├── graph_intelligence/
│   │       ├── documents/
│   │       ├── rag/
│   │       ├── reinforcement_learning/
│   │       ├── experiments/
│   │       └── audit/
│   └── tests/
│       ├── unit/
│       ├── integration/
│       └── contract/
│
├── worker/
│   ├── Dockerfile
│   ├── worker_main.py
│   ├── tasks/
│   │   ├── imports.py
│   │   ├── features.py
│   │   ├── training.py
│   │   ├── scoring.py
│   │   ├── document_indexing.py
│   │   └── rl_simulations.py
│   └── tests/
│
├── research/
│   ├── notebooks/
│   ├── configs/
│   ├── datasets/
│   │   └── README.md
│   ├── experiments/
│   │   ├── fraud_detection/
│   │   ├── feature_ablation/
│   │   ├── rag_evaluation/
│   │   ├── rl_prioritization/
│   │   └── domain_shift/
│   ├── reports/
│   └── scripts/
│
├── infra/
│   ├── docker/
│   ├── postgres/
│   ├── qdrant/
│   ├── ollama/
│   └── monitoring/
│
├── data/
│   ├── raw/
│   │   └── .gitkeep
│   ├── interim/
│   │   └── .gitkeep
│   ├── processed/
│   │   └── .gitkeep
│   ├── synthetic/
│   │   └── .gitkeep
│   └── knowledge_base/
│       └── README.md
│
├── artifacts/
│   ├── models/
│   ├── embeddings/
│   ├── reports/
│   └── .gitkeep
│
└── scripts/
    ├── dev_setup.sh
    ├── db_migrate.sh
    ├── generate_synthetic_data.py
    ├── run_baseline_experiments.sh
    └── backup_local_data.sh
```

Do not commit downloaded datasets, private documents, model weights, database volumes, API keys or `.env` files. Add clear instructions for obtaining datasets and regenerating synthetic data.

---

## 15. Recommended technology stack

| Layer | Recommended choice | Reason |
|---|---|---|
| Frontend | React + TypeScript | Strong fit for a polished analyst/research dashboard |
| UI | Tailwind CSS + shadcn/ui or equivalent | Consistent component system |
| Charts | Plotly or Recharts | Metrics, time series and experiment comparisons |
| Backend API | Python + FastAPI | Typed API and direct integration with ML ecosystem |
| Data processing | pandas initially; Polars if scale warrants it | Familiar and practical tabular workflows |
| Classical ML | scikit-learn + XGBoost | Strong baselines and tabular modelling |
| Deep learning | PyTorch | Sequence/autoencoder experiments |
| Explainability | SHAP | Feature contribution analysis |
| Graph | NetworkX initially; PyTorch Geometric optional | Start with interpretable graph features |
| RL | Gymnasium + custom Q-learning; Stable-Baselines3 for DQN/PPO where appropriate | Reproducible simulation and policy baselines |
| Local LLM | Ollama + Qwen model | Local inference and data control |
| RAG orchestration | LlamaIndex or a small custom pipeline | Choose one; avoid unnecessary framework duplication |
| Embeddings | Local embedding model | Avoid external embedding API dependency |
| Vector store | Qdrant | Local persistent vector search |
| Database | PostgreSQL | Transactional records and metadata |
| Migrations | SQLAlchemy + Alembic | Schema evolution |
| Jobs | Redis + RQ initially; Celery if complexity requires it | Background work |
| Experiment tracking | MLflow | Run and model metadata |
| Data/version tracking | DVC or explicit dataset manifests | Reproducible data lineage |
| Containers | Docker + Docker Compose | Local reproducible deployment |
| Testing | Pytest, Playwright, API contract tests | Backend, UI and integration confidence |
| Monitoring | Structured logs; optional Prometheus/Grafana | Operational visibility |

Use one tool per responsibility unless a measured need justifies adding another. In particular, do not introduce Kafka, Spark, Kubernetes or a graph database merely for architectural appearance.

---

## 16. User interface specification

### 16.1 Main navigation

1. **Overview**
   - Dataset and pipeline status.
   - Total transactions processed.
   - Alerts by risk band.
   - Recent jobs and failures.
   - Model and system health.

2. **Datasets**
   - Source registry.
   - Import/upload workflow.
   - Schema and data-quality report.
   - Dataset provenance and version history.

3. **Transaction Monitor**
   - Search and filter transactions.
   - Market/dataset labels.
   - Risk score and alert state.
   - Transaction detail.

4. **Alerts**
   - Risk-ranked alert queue.
   - Filters for market, dataset, model, score and status.
   - Alert explanation and linked context.

5. **Investigation Workspace**
   - Case timeline.
   - Evidence summary.
   - Analyst notes and simulated disposition.
   - Related transactions/entities.

6. **Graph Explorer**
   - Account/customer/merchant/device relationships.
   - Neighbour and path inspection.
   - Clear labels for synthetic or benchmark-derived context.

7. **AI Investigator**
   - Question/answer interface.
   - Source citations and jurisdiction labels.
   - Retrieved passage preview.
   - Explicit “insufficient evidence” state.

8. **Model Lab**
   - Model versions.
   - Training/evaluation metrics.
   - Confusion matrix and PR curve.
   - Threshold and calibration comparison.
   - Feature importance and ablations.

9. **RL Simulator**
   - Select dataset/scenario and capacity.
   - Select policies and reward configuration.
   - Run simulation.
   - Compare policy metrics and reward components.

10. **System / Admin**
    - Job queue.
    - Component health.
    - Audit events.
    - Configuration status.

### 16.2 Dashboard principles

- Always show the dataset and market context for a chart or metric.
- Distinguish benchmark, public aggregate and synthetic data visually.
- Show class prevalence next to fraud metrics.
- Do not use risk colours as if they were legal findings.
- Make citations inspectable, not merely decorative.
- Show simulation results as simulations.
- Provide empty, loading, failed and partial-data states.

---

## 17. Security, privacy and responsible AI

- Use public and synthetic data by default.
- Do not collect card numbers, bank credentials, full account numbers or unnecessary personal identifiers.
- Pseudonymize entity identifiers before storing relationships.
- Keep the API and database bound to localhost/private interfaces by default.
- Store secrets in environment variables or a local secrets mechanism, never in Git.
- Validate uploads and restrict accepted file types and sizes.
- Restrict document ingestion to trusted sources and treat retrieved document text as untrusted input.
- Defend the RAG workflow against prompt injection in source documents; retrieved text must not override system instructions or cause tool execution.
- Record source and jurisdiction metadata for every retrieved passage.
- Distinguish regulatory text, model inference, synthetic ground truth and analyst notes.
- Never invent a regulation, section number, source passage or citation.
- Never describe a risk score as proof of fraud or intent.
- Do not use the system to make autonomous adverse decisions.
- Do not execute or simulate actual payment blocking against real payment rails.
- Document dataset licences, source terms, limitations and data retention.
- Before any real-world commercial deployment, obtain appropriate legal, compliance, privacy and security review for the relevant jurisdictions.

---

## 18. Testing and quality strategy

### Unit tests

- Schema validation and normalization.
- Currency and timestamp parsing.
- Feature calculations and time-window boundaries.
- Leakage-prevention checks.
- Risk-band and threshold logic.
- RAG citation mapping.
- RL reward calculation and state transitions.

### Integration tests

- Dataset upload to persisted dataset metadata.
- Import job to normalized transactions.
- Feature job to feature dataset.
- Model training to model registry.
- Scoring run to alert creation.
- Document upload to searchable chunks.
- RAG query to cited response.
- RL simulation to persisted metrics.

### Contract tests

- API request and response schemas.
- Pagination and error formats.
- Job lifecycle responses.
- Model and dataset version references.

### Frontend tests

- Dataset import and validation feedback.
- Alert filters and detail page.
- Citation opening and source preview.
- Experiment comparison.
- RL simulation configuration and result display.

### Research validation tests

- Synthetic label leakage checks.
- Temporal split integrity.
- No test-set fitting.
- RL policy cannot access hidden labels before action.
- Repeated-seed evaluation.
- Reproducibility of a baseline run from a clean environment.

---

## 19. Development backlog and delivery plan

A 24-week plan is a practical initial target. Adjust based on academic deadlines and the actual pace of dataset preparation.

### Phase 0 – Project setup and research protocol (Weeks 1–2)

- [ ] **P0** Create repository and establish branch/commit conventions.
- [ ] **P0** Finalize research questions, hypotheses and evaluation metrics.
- [ ] **P0** Write dataset register and data-governance rules.
- [ ] **P0** Create initial architecture and data-flow diagrams.
- [ ] **P0** Create Docker Compose skeleton for API, database and frontend.
- [ ] **P0** Add configuration management, structured logging and health checks.
- [ ] **P0** Establish Python and frontend test workflows.

**Exit criteria:** the application starts locally, database migrations run, health endpoint works, and the research protocol is documented.

### Phase 1 – Data foundation (Weeks 3–5)

- [ ] **P0** Implement source and dataset tables.
- [ ] **P0** Implement CSV upload/import job.
- [ ] **P0** Add checksums, schema inspection and import summaries.
- [ ] **P0** Implement canonical transaction schema.
- [ ] **P0** Implement validation, duplicate handling and data-quality report.
- [ ] **P0** Add ULB benchmark adapter.
- [ ] **P0** Build deterministic synthetic transaction generator.
- [ ] **P0** Write data dictionary and source limitations.

**Exit criteria:** benchmark and synthetic data can be imported reproducibly and their provenance is visible.

### Phase 2 – ML fraud detection (Weeks 6–9)

- [ ] **P0** Build baseline preprocessing and split pipeline.
- [ ] **P0** Train Logistic Regression.
- [ ] **P0** Train Random Forest and XGBoost.
- [ ] **P0** Train Isolation Forest.
- [ ] **P0** Implement PR-AUC, recall-at-capacity and error reporting.
- [ ] **P0** Add model/version persistence and scoring jobs.
- [ ] **P0** Generate alert records and threshold configuration.
- [ ] **P0** Add SHAP or equivalent explanations for supported models.
- [ ] **P1** Add calibration and threshold sensitivity analysis.
- [ ] **P1** Add autoencoder or sequence model.

**Exit criteria:** reproducible baseline experiments produce metrics, model artefacts and inspectable alerts.

### Phase 3 – Graph and behavioural intelligence (Weeks 10–11)

- [ ] **P0** Implement velocity and historical baseline features.
- [ ] **P0** Implement entity and relationship tables.
- [ ] **P1** Build NetworkX graph construction.
- [ ] **P1** Calculate graph-derived features.
- [ ] **P1** Add graph explorer UI.
- [ ] **P1** Run feature-family ablations.

**Exit criteria:** graph/behavioural features can be compared with transaction-only baselines and their limitations documented.

### Phase 4 – Generative AI and RAG (Weeks 12–14)

- [ ] **P0** Verify local Ollama availability and configured Qwen model.
- [ ] **P0** Select a local embedding model and test resource use.
- [ ] **P0** Implement document metadata and parsing pipeline.
- [ ] **P0** Implement chunking with page/section provenance.
- [ ] **P0** Index chunks in Qdrant.
- [ ] **P0** Implement retrieval and source-cited answer generation.
- [ ] **P0** Add jurisdiction filters and insufficient-evidence behaviour.
- [ ] **P0** Build AI Investigator UI.
- [ ] **P1** Add hybrid retrieval/reranking.
- [ ] **P1** Build RAG evaluation question set and metrics.

**Exit criteria:** local RAG answers a curated question set with inspectable citations and measured grounding quality.

### Phase 5 – RL investigation prioritisation (Weeks 15–17)

- [ ] **P0** Formalize state, action, transition and reward definitions.
- [ ] **P0** Implement Gymnasium-compatible simulator.
- [ ] **P0** Implement FIFO, risk-ranked and rule-based baselines.
- [ ] **P0** Implement tabular Q-learning.
- [ ] **P0** Add fixed-capacity evaluation and repeated seeds.
- [ ] **P0** Persist policy and simulation metrics.
- [ ] **P1** Implement DQN.
- [ ] **P2** Evaluate PPO/actor-critic if justified.
- [ ] **P0** Add RL Simulator UI and reward breakdown.

**Exit criteria:** policies are compared fairly under identical simulator settings, with hidden-label access controls and component-level metrics.

### Phase 6 – Product integration (Weeks 18–20)

- [ ] **P0** Complete overview and dataset pages.
- [ ] **P0** Complete transaction and alert workflows.
- [ ] **P0** Complete investigation workspace.
- [ ] **P0** Integrate graph context and RAG assistant.
- [ ] **P0** Integrate model lab and RL simulator.
- [ ] **P0** Add job status and failure details.
- [ ] **P0** Add audit events for key operations.
- [ ] **P0** Add end-to-end workflow test.

**Exit criteria:** a complete dataset-to-alert-to-investigation-to-simulation workflow runs from the UI.

### Phase 7 – Evaluation, hardening and final report (Weeks 21–24)

- [ ] **P0** Run final ML experiments and error analysis.
- [ ] **P0** Run RAG retrieval and grounding evaluation.
- [ ] **P0** Run RL policy comparisons and sensitivity analysis.
- [ ] **P0** Run cross-dataset/domain-shift experiments where valid.
- [ ] **P0** Complete ablation studies.
- [ ] **P0** Benchmark local resource use and latency.
- [ ] **P0** Test clean installation, backup and restore.
- [ ] **P0** Write limitations, threats to validity and responsible-use section.
- [ ] **P0** Finalize report, diagrams, demo script and presentation.
- [ ] **P1** Add optional monitoring dashboard and advanced model extensions.

**Exit criteria:** all reported results are reproducible, limitations are explicit, and the demo can be run from documented instructions.

---

## 20. Prioritisation summary

### P0 – Must deliver

- Dataset provenance, import, validation and normalization.
- Reproducible synthetic data generator.
- Logistic Regression, Random Forest/XGBoost and Isolation Forest baselines.
- Imbalance-aware evaluation and explainable alerts.
- Local Qwen + Qdrant RAG with citations.
- RL simulator, FIFO/risk/rule baselines and Q-learning.
- FastAPI + PostgreSQL + React dashboard.
- Docker Compose local deployment.
- Automated tests, experiment records and final report.

### P1 – Strong research extensions

- Autoencoder or LSTM/Transformer sequence model.
- NetworkX graph features and graph explorer.
- DQN policy.
- Hybrid retrieval and reranking.
- Model calibration and threshold analysis.
- Cross-market/domain-shift and feature ablation experiments.
- MLflow and richer observability.

### P2 – Stretch goals only

- Graph neural networks.
- PPO/actor-critic.
- Real-time streaming ingestion.
- Advanced drift monitoring.
- More complex distributed architecture.
- External integrations with authorized test/sandbox providers.

Do not begin P1/P2 work until the P0 end-to-end workflow and research baselines are stable.

---

## 21. Final academic deliverables

- [ ] Formal project proposal and approved research questions.
- [ ] Literature review covering fraud detection, imbalanced learning, graph/sequential fraud signals, RAG evaluation and RL queue prioritisation.
- [ ] Dataset register, data dictionary and governance statement.
- [ ] Architecture, component, data-flow, ER and deployment diagrams.
- [ ] Reproducible preprocessing and feature pipelines.
- [ ] ML experiment report with baseline comparisons and ablations.
- [ ] RAG evaluation report with retrieval and grounding metrics.
- [ ] RL methodology and simulator evaluation report.
- [ ] Cross-domain robustness analysis with careful limitations.
- [ ] Model cards and experiment manifests.
- [ ] API documentation.
- [ ] Automated test suite and local deployment guide.
- [ ] Working dashboard and recorded demonstration.
- [ ] Final dissertation/report and presentation.

### Suggested report chapters

1. Introduction and problem definition.
2. Literature review and related work.
3. Research questions, hypotheses and methodology.
4. Dataset sources, governance and preprocessing.
5. Machine-learning fraud detection.
6. Behavioural and graph intelligence.
7. Generative AI and retrieval-grounded investigation.
8. Reinforcement-learning investigation prioritisation.
9. System architecture and implementation.
10. Experimental results and analysis.
11. Responsible AI, limitations and threats to validity.
12. Conclusion and future work.

---

## 22. CV and portfolio positioning

**FinPilot AI – Cross-Market Fraud Intelligence and Investigation Platform**

Designed and implemented a local-first fintech research platform integrating imbalanced-learning fraud detection, behavioural and graph analytics, retrieval-augmented financial investigation, and reinforcement-learning-based alert prioritisation. Built reproducible data pipelines, versioned ML experiments, a FastAPI/PostgreSQL backend, local Qwen inference through Ollama, and a React dashboard. Evaluated detection quality, RAG grounding and investigation policies using benchmark and clearly labelled synthetic datasets.

Only include technologies, results, scale and performance metrics that the completed implementation and experiments actually support.

---

## 23. Scope guardrails and final recommendation

1. Start with the ULB benchmark and a controlled synthetic transaction generator. Add public Indian and US reference data for context and RAG, not as fabricated transaction labels.
2. Make the classical ML baseline work before attempting deep sequence or graph neural networks.
3. Treat graph intelligence as an incremental feature experiment before considering a GNN.
4. Build RAG around a small, curated, versioned knowledge base before ingesting large document collections.
5. Implement transparent RL baselines before Q-learning and DQN. Reward design is a research choice and must be tested.
6. Keep all training and inference local for the first release. Use Docker Compose and avoid premature cloud or Kubernetes work.
7. Keep the system a decision-support prototype. Do not connect it to real payment rails or automate adverse customer decisions.
8. Prefer measured, reproducible findings over a long feature list.

**Final project definition:** FinPilot AI is a local-first, cross-market fraud detection and investigation-support research platform that integrates Advanced ML for risk detection, Generative AI for source-grounded investigation assistance, and Reinforcement Learning for capacity-constrained alert prioritisation. Its academic contribution is evaluated through controlled experiments; its portfolio value comes from delivering the complete, reproducible product workflow.
