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

## Getting Started

1. Clone the repository.

   ```bash
   git clone https://github.com/Menjadianjay/E-commerce-Logistics.git
   cd E-commerce-Logistics
   ```

2. Download the [Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and place the CSV files in `data/raw/`.

3. Copy `.env.example` to `.env` and fill in your values.

   ```
   POSTGRES_HOST=localhost
   POSTGRES_PORT=5432
   POSTGRES_DB=ecommerce_logistics
   POSTGRES_USER=postgres
   POSTGRES_PASSWORD=

   GOOGLE_CLOUD_PROJECT=
   BIGQUERY_DATASET=olist_warehouse
   GOOGLE_APPLICATION_CREDENTIALS=

   AIRFLOW_UID=
   ```

4. Start the local services.

   ```bash
   docker compose -f infra/docker-compose.yml up -d
   ```

5. Run the dbt models.

   ```bash
   cd dbt/ecommerce_logistics
   dbt build
   ```

Do not commit `.env`, `profiles.yml`, or any credentials.

## Documentation

- [Architecture](docs/architecture.md)
- [Data Profile](docs/data-profile.md)
- [Data Dictionary](docs/data-dictionary.md)
- [Metrics](docs/metrics.md)
- [Dashboard](docs/dashboard.md)

## Status

In development.
