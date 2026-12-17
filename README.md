# E-commerce Logistics

An end-to-end data engineering project that finds and measures delivery bottlenecks across sellers, regions, and carriers using the Olist Brazilian E-Commerce dataset.

## Business Questions

1. Which sellers contribute most to late deliveries?
2. Which regions have the worst delivery performance?
3. How does late delivery affect customer review scores?

## Architecture

```mermaid
flowchart LR
    A[Olist CSV files] --> B[Python ingestion and validation]
    B --> C[(PostgreSQL raw)]
    C --> D[(BigQuery raw dataset)]

    subgraph dbt [dbt transformations]
        direction TB
        E[Staging] --> F[Intermediate] --> G[Marts]
        G --> H[Tests]
    end

    D --> E
    H --> I[Power BI dashboard]
    H --> J[dbt docs]

    K{{Airflow}} -.->|schedules and monitors| B
    K -.-> D
    K -.-> dbt
```

| Layer | Tool | Role |
|---|---|---|
| Ingestion | Python | Extract CSVs, validate files, load into PostgreSQL |
| Raw storage | PostgreSQL | Persistent local copy of source data |
| Warehouse | BigQuery | Raw dataset and analytical tables |
| Transformation | dbt | Staging, intermediate, and mart models with tests |
| Orchestration | Airflow | Runs the pipeline in order, with retries and failure handling |
| Reporting | Power BI | Dashboard built on the marts |

## Data Models

- **Staging:** cleaned versions of the nine Olist source tables
- **Intermediate:** order delivery, order sellers, order reviews
- **Core marts:** customer, seller, product, and date dimensions, plus a delivery performance fact table
- **Analytics marts:** seller scorecard, regional delivery, delivery vs. reviews

## Key Metrics

| Metric | Definition |
|---|---|
| Late Rate | Late delivered orders / delivered orders |
| On-Time Rate | On-time delivered orders / delivered orders |
| Average Days Late | Average delay among late orders |
| Seller Dispatch Time | Carrier handover date minus purchase date |
| Carrier Transit Time | Customer delivery date minus carrier handover date |

## Project Structure

```
dags/           Airflow DAGs
dbt/            dbt project (staging, intermediate, marts)
src/            Python ingestion and warehouse loading
infra/          Docker Compose, Airflow, PostgreSQL setup
scripts/        Utility scripts
notebooks/      Data profiling
tests/          Unit and integration tests
dashboards/     Power BI files and exports
docs/           Project documentation
```

## Setup

1. Clone the repo and create a virtualenv:
   ```
   git clone <repo-url> && cd E-commerce-Logistics
   python -m venv ecommerce && source ecommerce/bin/activate
   pip install -r requirements.txt
   ```
2. Put the nine CSV files in `data/raw/`.
3. Save the service account key as `key.json` in the repo root. It is git-ignored, never commit it.
4. Create the BigQuery dataset in the console, or with `bq mk --location=US ecommmerce_dataset`.
5. Create a file named `.env` in the repo root with these variables (replace the project id):
   ```
   GCP_PROJECT=your-gcp-project-id
   BQ_RAW_DATASET=ecommmerce_dataset
   DATA_DIR=./data
   LOAD_FILES=olist_dataset.csvs
   GOOGLE_APPLICATION_CREDENTIALS=/key
   DBT_DIR=./dbt
   LOAD_SCRIPT=./load.py
   ```
6. Create `~/.dbt/profiles.yml` for dbt (replace the project id):
   ```yaml
   ecommerce:
     target: dev
     outputs:
       dev:
         type: bigquery
         method: oauth
         project: your-gcp-project-id
         dataset: ecommmerce_dataset
         location: US
         threads: 4
   ```
7. Install the dbt packages:
   ```
   cd dbt/ecommerce-olist && dbt deps && cd ../..
   ```

## Documentation

- [Delay Metrics](docs/delay_metrics.md)
- [Data Profile](docs/data-profile.md)
- [Metrics](docs/metrics.md)
- [Dashboard](docs/dashboard.md)
- [Dashboard Insight](docs/dashboard_insight.md)

## Status

In Documentation.
