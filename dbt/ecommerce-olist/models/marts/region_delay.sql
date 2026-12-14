{{config(materialized = 'table')}}

{% set min_orders = var('min_region_orders',30 )%}

with by_state as(
    select 'customer_state' as level, customer_state as region, count(*) as order_count, countif(is_late) as late_orders,
        safe_divide(countif(is_late), count(*)) as late_rate
    from {{ref('int_order_locations')}}
    group by customer_state
), 
by_pair as(
    select 'state_pair' as level, state_pair as region, count(*) as order_count, countif(is_late) as late_orders, 
        safe_divide(countif(is_late), count(*)) as late_rate
    from {{ref('int_order_locations')}}
    group by state_pair
)

select *, order_count < {{min_orders}} as low_sample
from (
    select * from by_state
    union all
    select * from by_pair
)
order by level, late_rate DESC