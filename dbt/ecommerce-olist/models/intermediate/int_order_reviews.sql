{{config(materialized = 'table')}}

with ranked as(
    select order_id, review_id, review_score, created_at, answered_at,
    row_number() OVER(
        PARTITION BY order_id
        ORDER BY answered_at DESC, created_at DESC, review_id desc
    )as review_rank
    from {{ref('stg_order_reviews')}}
)
select order_id, review_id, review_score
from ranked
where review_rank = 1