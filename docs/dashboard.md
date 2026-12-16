# Dashboard

Looker Studio report on the `dash_orders` table in BigQuery. The table is rebuilt every day by the Airflow DAG.

Report: [[Report Dashboard Home](https://datastudio.google.com/reporting/4143b3f7-3601-463b-a22c-dc2fd8b1b891)]

## Overview

![Dashboard overview](/docs/images/Dashboard-Home.png)

The page shows three KPI tiles (late rate, average days late, orders), a map of late rate by state and a table of the sellers with the most late orders.

## Filtered by state

![Dashboard filtered by state](/docs/images/Dashboard-Filter.png)

Clicking a state on the map filters the table and the tiles to that state.

## Filters

- Date range
- Customer state
- Product category

## Metrics

- Late rate: late orders divided by orders.
- Average days late: days late divided by late orders, so on-time orders are not included.
- Counts are by order and seller, so an order with several sellers counts once for each.