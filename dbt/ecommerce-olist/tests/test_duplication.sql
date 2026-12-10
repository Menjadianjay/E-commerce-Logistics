select *
from (
    select
        (select count(*) from {{ ref('fact_orders') }}) as fact_rows,
        (select count(*) from {{ ref('stg_orders') }})  as order_rows
)
where fact_rows != order_rows