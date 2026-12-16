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

### Findings on Director Dashboard

1. Connect Looker Studio to the warehouse
Connected Looker Studio to the BigQuery table dash_orders (one row per order and seller, 97,811 rows). Its late orders total of 6,547 and the top seller's counts match seller_scorecard. The table is rebuilt every day by the Airflow DAG, and the report uses the owner's credentials so the director needs no BigQuery access.

2. Add KPI tiles, state heatmap and seller scorecard
The page has three tiles (late rate 6.69%, average days late for late orders, 97,811 orders), a Brazil map colored by late rate per state, and a seller table with orders, late orders, share of late orders, late rate and review score, sorted by late orders.

3. Add filters
Date range, customer state and product category. Products without a category show as unknown.

4. Take screenshots for the README
Overview and state-filtered screenshots are saved in docs/images and added to the README with the metric definitions.

### Conclusion from Dashboard Findings

- The director opens the report and the sellers behind the most late deliveries are already at the top of the table. The top seller causes 2.63% of all late orders (172 of 6,547).
- Clicking a state on the map narrows the table and the tiles to that state, so the sellers behind a region's late deliveries are one click away.
- The map shows the Northeast with the highest late rates, up to about 21%, and the South and Southeast the lowest, about 4%.
- Counts are by order and seller, so an order with several sellers counts once for each, the same as in seller_scorecard.
- The table has no 30-order minimum, so small sellers can appear when filters narrow the data. The all-time seller_scorecard keeps the minimum.


### Headline number validation

Recalculated from the raw tables in BigQuery, not from the dbt models.

| Check | Raw tables | Dashboard | Match |
|---|---|---|---|
| Overall late rate | 6.69% (6,547 / 97,811) | 6.69% | yes |
| State AL late rate | 21.3% (85 / 399) | 21.3% | yes |
| Seller 4a3ca931 late rate | 9.7% (172 / 1,772) | 9.7% | yes |

All data has been manually checked and verified and can be seen on [Report Dashboard Home](https://datastudio.google.com/reporting/4143b3f7-3601-463b-a22c-dc2fd8b1b891)
