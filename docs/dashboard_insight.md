### Findings on Scheduled Pipeline

1. Run dbt from Airflow after the raw load
Built the DAG ecommerce_pipeline with three tasks in order: load, dbt_run, dbt_test. The load task loads the nine raw CSV files into BigQuery (about 80 seconds, 1,000,163 geolocation rows and 99,224 review rows among them). dbt_run starts only after the load succeeds and builds all 21 models in about 20 seconds. 

2. Run dbt test and stop the DAG if tests fail
dbt_test runs after dbt_run and has retries set to 0, because a failed test fails again on the same data. To prove the stop behavior, one test was made impossible (late_rate maximum set to 0.01). The run produced 238 failing rows, 59 of 60 tests passed, dbt_test failed and the DAG run ended as failed. The test was reverted afterwards and the pipeline is green again.

3. Schedule the DAG daily and add retries and a failure alert
The DAG runs on @daily with catchup disabled and one active run at a time. Load and dbt_run retry up to 3 times with a 5 minute delay. A failure callback writes an alert line with the task, DAG, run id and a link to the log. In the failed test run the alert fired for dbt_test.

| Run | Load | dbt run | dbt test | Result |
|---|---|---|---|---|
| Normal | 9 tables loaded | 21 of 21 models | 60 of 60 tests passed | success (about 150 seconds) |
| Broken test | 9 tables loaded | 21 of 21 models | 59 of 60 passed, 1 failed | failed, alert fired |

### Conclusion from Scheduled Pipeline Findings

- The DAG runs load, build and test end to end, and fails when a test fails.
- A full run takes about 2.5 minutes, so a daily schedule is cheap.
- A failure stops the DAG at the failing task and the alert points to the log of that task.
- Load uses WRITE_TRUNCATE and keeps each table's existing schema, so reruns and retries do not duplicate rows or change column types.
- dbt run goes before dbt test and a failing test stops the DAG but the marts have already been rebuilt with that data. 
- The alert is a log line. Sending it by email or Slack would need a notification channel to be configured.