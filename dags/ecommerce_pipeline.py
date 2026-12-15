from datetime import datetime, timedelta
from airflow import DAG
from airflow.providers.standard.operators.bash import BashOperator
import os
import sys

DBT_DIR = os.environ["DBT_DIR"]
LOAD_SCRIPT = os.environ["LOAD_SCRIPT"]
PYTHON = sys.executable                      
VENV_BIN = os.path.dirname(sys.executable)   
DBT = f"{VENV_BIN}/dbt"

def alert(context):
    ti = context['task_instance']
    print(
        f"Alert: task {ti.task_id} in DAG {ti.dag_id} failed "
        f"(run {context['run_id']}). log: {ti.log_url}"
    )

default_args = {
    "owner": "joseph",
    "retries": 3,
    "retry_delay": timedelta(minutes=5),
    "on_failure_callback": alert,
}

with DAG(
    dag_id = "ecommerce_pipeline",
    description= "Raw file to marts : load, dbt run, dbt test", 
    default_args= default_args,
    start_date = datetime(2026,12,15),
    schedule = "@daily",
    catchup = False,
    max_active_runs=1,
    tags = ["ecommerce","dbt"]
    
)as dag :
    load = BashOperator(
        task_id = "load",
        bash_command = f"{PYTHON} {LOAD_SCRIPT}",
    )
    dbt_run = BashOperator(
        task_id = "dbt_run",
        bash_command = f"cd {DBT_DIR} && {DBT} run",
    )
    dbt_test = BashOperator(
        task_id = "dbt_test",
        bash_command = f"cd {DBT_DIR} && {DBT} test",
        retries = 0,
    )
    load.set_downstream(dbt_run)
    dbt_run.set_downstream(dbt_test)