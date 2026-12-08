import csv
import logging
from datetime import datetime, timedelta
from pathlib import Path
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.postgres.hooks.postgres import PostgresHook

log= logging.getLogger(__name__)

RAW_DATA_DIR = Path(__file__).parent.parent / "data" / "raw"    
SCHEMA = "raw"
TABLES = {
    "customers": "olist_customers_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "products": "olist_products_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "product_category_name_translation": "product_category_name_translation.csv",
    "geolocation": "olist_geolocation_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
}
def load_table(table: str) -> None:
    csv_path = RAW_DATA_DIR / TABLES[table]
    with open(csv_path, newline="", encoding="utf-8-sig") as files:
        reader = csv.reader(files)
        header = next(reader)
        csv_rows = sum(1 for _ in reader)

    col_defs = ", ".join([f'"{c}" TEXT' for c in header])
    col_names = ", ".join([f'"{c}"' for c in header])
    target = f'{SCHEMA}."{table}"'

    conn = PostgresHook(postgres_conn_id="warehouse_pg").get_conn()
    try:
        with conn.cursor() as cur:
            cur.execute(f"CREATE SCHEMA IF NOT EXISTS {SCHEMA};")
            cur.execute(f"CREATE TABLE IF NOT EXISTS {target} ({col_defs});")
            cur.execute(f"TRUNCATE TABLE {target};")
            with open(csv_path, encoding="utf-8-sig") as files:
                cur.copy_expert(
                    f"COPY {target} ({col_names}) FROM STDIN WITH (FORMAT csv, HEADER true)",
                    files,
                )
            cur.execute(f"SELECT COUNT(*) FROM {target}")
            db_rows = cur.fetchone()[0]

            log.info("table=%s csv_rows=%d db_rows=%d", table, csv_rows, db_rows)
            if db_rows != csv_rows:
                raise ValueError(
                    f"Row count mismatch for table {table}: CSV rows={csv_rows}, DB rows={db_rows}"
                )

        conn.commit()
        log.info("table=%s status committed OK", table)
    finally:
        conn.close()
with DAG(dag_id="load_raw_tables", start_date=datetime(2026,1,1), schedule=None, catchup=False, 
default_args={"retries": 1, "retry_delay": timedelta(minutes=1)},tags=["raw","load"],
) as dag:
    for t in TABLES:
        PythonOperator(
            task_id=f"load_{t}", python_callable=load_table, op_kwargs={"table": t},
        )