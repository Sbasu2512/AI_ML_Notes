# Project I Proposal – Research-to-Production Quantitative Intelligence Platform

**Recommended domain:** Fintech / Quantitative Research / Applied AI  
**Project type:** Research + data engineering + ML/NLP + distributed systems + production software  
**Fit with Semester III:** EAI 6302 Natural Language Processing and EAI 6304 Advanced Cloud Computing

## 1. Project idea

Build a reproducible platform that converts market data and timestamped financial documents/news into research features, evaluates forecasting and ranking models, runs realistic backtests, and serves research outputs through APIs and dashboards.

The aim is not to claim that an AI model can reliably predict markets. The aim is to demonstrate that you can build a rigorous, testable, observable research system with careful data handling and defensible evaluation.

## 2. Why this project is a strong portfolio choice

The project can demonstrate several complementary skill sets:

- **Quant researcher:** hypothesis design, feature research, time-series validation, risk-adjusted evaluation, transaction-cost-aware backtesting.
- **Fintech / AI startup:** financial-text processing, data products, model APIs, monitoring, and a usable research workflow.
- **Data scientist:** data quality, exploratory analysis, statistical testing, feature engineering, model comparison, and communication.
- **ML/DL engineer:** training pipelines, experiment tracking, model packaging, inference, evaluation, and drift monitoring.
- **SDE / platform engineer:** APIs, distributed workers, event-driven processing, databases, reliability, testing, deployment, and observability.

A polished, reproducible system is more valuable than a large model with an unclear evaluation methodology.

## 3. Core system capabilities

- [ ] Ingest historical market data with source and timestamp metadata.
- [ ] Ingest timestamped financial news, filings, and other legally usable text sources.
- [ ] Store raw records immutably or retain versioned raw snapshots.
- [ ] Normalize instruments, companies, currencies, timestamps, and duplicate records.
- [ ] Run NLP extraction for entities, sentiment, event categories, and concise summaries.
- [ ] Build numerical features from market data and text-derived signals.
- [ ] Train simple baselines before testing more complex ML/DL models.
- [ ] Use chronological and walk-forward validation.
- [ ] Backtest strategies with fees, slippage assumptions, and position constraints.
- [ ] Compare model outputs against simple benchmarks.
- [ ] Track experiments, model versions, datasets, and parameters.
- [ ] Serve predictions and research results through versioned APIs.
- [ ] Monitor pipeline health, model performance, latency, and data quality.
- [ ] Provide a dashboard for research, model comparison, and system status.

## 4. Suggested architecture

```text
Market Data Sources       Financial Text Sources
        |                          |
        v                          v
     Ingestion Services / Scheduled Collectors
                    |
                    v
          Validation + Normalization
                    |
          +---------+----------+
          |                    |
          v                    v
   Market Data Store     Raw Text Store
          |                    |
          |                    v
          |             NLP Processing Workers
          |       (entities, sentiment, events, summaries)
          |                    |
          +---------+----------+
                    |
                    v
             Feature Store / Dataset Builder
                    |
                    v
       Research + Training + Backtesting Pipeline
                    |
                    v
          Model Registry / Experiment Tracking
                    |
                    v
             Inference API / Async Workers
                    |
                    v
           Dashboard + Alerts + Monitoring
```

This is a logical architecture, not a requirement to use a particular cloud provider or paid service. Start locally and deploy only the components needed for the demonstration.

## 5. NLP research component

- [ ] Compare TF-IDF + Naive Bayes and TF-IDF + SVM baselines.
- [ ] Evaluate a suitable pretrained transformer for financial sentiment.
- [ ] Extract company and instrument entities from text.
- [ ] Classify event categories such as earnings, guidance, product, regulatory, and macroeconomic news.
- [ ] Link entities to canonical instrument identifiers.
- [ ] Generate short summaries with source references.
- [ ] Preserve original publication timestamps and ingestion timestamps separately.
- [ ] Evaluate sentiment and entity extraction using labelled examples.
- [ ] Perform error analysis for negation, ambiguity, sarcasm, and entity-linking errors.
- [ ] Compare text-derived features with market-only baselines.
- [ ] Test whether text features add measurable out-of-sample value.

**Important research control:** A document may only influence a simulated decision after its actual public-availability timestamp. Do not use later revisions, future prices, or future-derived labels as features.

## 6. Quantitative research component

- [ ] Define one narrow, testable research question.
- [ ] Establish a simple benchmark before building complex models.
- [ ] Create lagged returns, volatility, volume, and other justified features.
- [ ] Explore time-series models and tree-based ML baselines.
- [ ] Test whether NLP features add incremental predictive value.
- [ ] Use chronological train/validation/test partitions.
- [ ] Use walk-forward or expanding-window evaluation.
- [ ] Prevent leakage in scaling, feature selection, and preprocessing.
- [ ] Include realistic transaction-cost and slippage assumptions.
- [ ] Report returns alongside risk and drawdown measures.
- [ ] Compare with buy-and-hold and other simple baselines.
- [ ] Include confidence intervals or repeated-period analysis where appropriate.
- [ ] Document negative results and limitations.

Suggested evaluation measures:
- Predictive: MAE, RMSE, directional accuracy, precision/recall, PR-AUC where appropriate.
- Ranking: information coefficient and rank correlation.
- Portfolio/backtest: cumulative return, volatility, Sharpe ratio, maximum drawdown, turnover, and exposure.
- Operational: data freshness, pipeline success rate, inference latency, and cost per processed record.

Do not optimize only for one metric. A model with attractive classification scores may still be unsuitable after costs, turnover, and risk are considered.

## 7. Cloud and distributed-systems component

- [ ] Separate ingestion, NLP processing, feature generation, training, and inference responsibilities.
- [ ] Use asynchronous queues for workloads that should not block API requests.
- [ ] Make workers safe to retry and design idempotent processing.
- [ ] Use a relational database for transactional metadata and experiment records.
- [ ] Choose object or document storage for raw files and large artifacts where appropriate.
- [ ] Use a streaming platform only if the project needs event-driven ingestion or continuous processing.
- [ ] Demonstrate horizontal worker scaling.
- [ ] Document partitioning, ordering, duplicate handling, and replay behaviour.
- [ ] Explain consistency choices for each data component.
- [ ] Demonstrate recovery after a worker or service failure.
- [ ] Add health checks, structured logs, metrics, and traces.
- [ ] Measure throughput, latency, resource use, and failure recovery.
- [ ] Document deployment, configuration, secrets handling, and backup/restore.

## 8. Suggested implementation stack

Choose tools based on what you can operate and explain. Avoid adding infrastructure only to make the architecture look complex.

| Layer | Practical options |
|---|---|
| Language | Python for research/ML; TypeScript or Python for APIs |
| Data processing | pandas or Polars; NumPy; scikit-learn |
| NLP | spaCy, Hugging Face Transformers, PyTorch |
| ML/DL | XGBoost, CatBoost, PyTorch |
| API | FastAPI |
| Database | PostgreSQL; SQLite for a local prototype |
| Queue/streaming | Redis/RQ or Kafka when justified |
| Batch processing | Spark when data volume or course objectives justify it |
| Experiment tracking | MLflow or a well-documented equivalent |
| Packaging | Docker |
| Deployment | Local Docker Compose first; cloud deployment as a later stage |
| Observability | Structured logs, Prometheus/Grafana or lightweight equivalents |
| Frontend | React + TypeScript or a simple research dashboard |

## 9. Phased delivery plan

### Phase 1 – Research question and data foundation
- [ ] Select a liquid, well-documented market universe.
- [ ] Define the prediction horizon and target without looking at test results.
- [ ] Record data licences, source limitations, and timestamps.
- [ ] Build repeatable ingestion and data validation.
- [ ] Produce a data dictionary and dataset version.

### Phase 2 – Baselines and NLP
- [ ] Establish market-only baselines.
- [ ] Build the NLP preprocessing and evaluation pipeline.
- [ ] Add entity extraction and sentiment/event classification.
- [ ] Align text signals using publication-time availability.
- [ ] Compare market-only and market-plus-text features.

### Phase 3 – Quant evaluation
- [ ] Implement walk-forward experiments.
- [ ] Build a backtesting engine with fees and slippage assumptions.
- [ ] Add risk and benchmark reporting.
- [ ] Run ablation studies to test which features contribute value.
- [ ] Record failed experiments and sensitivity analysis.

### Phase 4 – Cloud-native engineering
- [ ] Split long-running jobs into asynchronous workers.
- [ ] Add persistence, retries, idempotency, and recovery.
- [ ] Containerize the services.
- [ ] Add API versioning, health checks, and observability.
- [ ] Load-test the system and document bottlenecks.

### Phase 5 – Final delivery
- [ ] Publish architecture and data-flow diagrams.
- [ ] Write a research report with methodology and limitations.
- [ ] Provide reproducible experiment instructions.
- [ ] Include API documentation and a demo dashboard.
- [ ] Add automated tests and a clean setup guide.
- [ ] Record a short demo showing a complete data-to-research workflow.

## 10. Final deliverables

- [ ] Source-code repository with clean project structure.
- [ ] Reproducible data-ingestion and feature-generation pipelines.
- [ ] NLP evaluation report.
- [ ] Quantitative research report and backtest methodology.
- [ ] Experiment logs and model cards.
- [ ] Containerized API and worker services.
- [ ] Architecture, sequence, and deployment diagrams.
- [ ] Dashboard or API demo.
- [ ] Automated tests and CI workflow.
- [ ] README covering setup, data sources, limitations, and responsible use.

## 11. Scope control: what not to build first

- [ ] Do not start with high-frequency trading or exchange connectivity.
- [ ] Do not claim production-grade profitability from a short backtest.
- [ ] Do not use random train/test splitting for time-ordered market prediction.
- [ ] Do not allow future information to leak into historical features.
- [ ] Do not make a large language model the sole source of trading decisions.
- [ ] Do not collect or redistribute data without checking source terms and licensing.
- [ ] Do not deploy paid cloud infrastructure until a local prototype demonstrates a need.

## 12. How to position it on a CV

**Research-to-Production Quantitative Intelligence Platform**  
Designed and implemented a reproducible financial research platform integrating market-data engineering, financial NLP, machine-learning experiments, walk-forward backtesting, and cloud-native inference services. Evaluated text-derived signals against market-only baselines while controlling for timestamp leakage, transaction costs, and model risk. Built asynchronous processing, versioned APIs, experiment tracking, and operational monitoring.

Only include claims and metrics that your implementation and experiments actually support.
