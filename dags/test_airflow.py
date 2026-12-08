from datetime import datetime
from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator

with DAG(dag_id="test_dag", start_date=datetime(2026, 1, 1), schedule=None,
         catchup=False, tags=["test"]) as dag:
    create_table = SQLExecuteQueryOperator(task_id="create_table", conn_id="warehouse_pg", 
    sql="""
        CREATE TABLE IF NOT EXISTS raw.test_ping(
            id SERIAL PRIMARY KEY,
            note TEXT,
            created_at TIMESTAMPTZ DEFAULT now()
        );
    """,
    )

    insert_row = SQLExecuteQueryOperator(task_id="insert_row", conn_id="warehouse_pg",
    sql="INSERT INTO raw.test_ping(note) VALUES('WASSSAP PEOPLE!');",
    )

    create_table >> insert_row
                                            