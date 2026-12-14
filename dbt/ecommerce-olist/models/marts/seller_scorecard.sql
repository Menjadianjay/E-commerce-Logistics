{{ config(materialized='table') }}

{% set min_orders = var('min_seller_orders', 30) %}

with order_sellers as (
    select distinct order_id, seller_id
    from {{ ref('stg_order_items') }}
),

reviews as (
    select order_id, avg(review_score) as review_score
    from {{ ref('stg_order_reviews') }}
    group by order_id
),

seller_orders as (
    select os.seller_id, f.order_id, f.is_late, f.seller_dispatch_days, r.review_score
    from order_sellers as os
    join {{ ref('fact_delivery_performance') }} as f
        on os.order_id = f.order_id
    left join reviews as r
        on os.order_id = r.order_id
    where f.order_status = 'delivered'
),

seller_agg as (
    select seller_id, count(*) as order_count, countif(is_late) as late_orders, safe_divide(countif(is_late), count(*)) as late_rate,
        avg(seller_dispatch_days) as avg_dispatch_days,
        avg(review_score) as avg_review_score
    from seller_orders
    group by seller_id
),

totals as (
    select sum(late_orders) as total_late_orders from seller_agg
),

ranked as (
    select s.*, t.total_late_orders, row_number() over (order by s.late_orders desc, s.seller_id) as late_rank,
        sum(s.late_orders) over (
            order by s.late_orders desc, s.seller_id
            rows between unbounded preceding and current row
        ) as cumulative_late_orders
    from seller_agg as s
    cross join totals as t
    where s.order_count >= {{ min_orders }}
)

select
    r.*,
    sl.city  as seller_city,
    sl.state as seller_state,
    safe_divide(r.late_orders, r.total_late_orders) as late_share,
    safe_divide(r.cumulative_late_orders, r.total_late_orders) as cumulative_late_share
from ranked as r
left join {{ ref('stg_sellers') }} as sl
    on r.seller_id = sl.seller_id
order by r.late_rank