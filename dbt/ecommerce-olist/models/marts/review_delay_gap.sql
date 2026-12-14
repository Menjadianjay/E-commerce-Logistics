{{config(materialized = 'table')}}

with base as(
    select f.order_id, f.is_late, f.late_days, r.review_score
    from {{ref('fact_delivery_performance')}} as f
    join {{ref('int_order_reviews')}} as r on f.order_id = r.order_id
    where f.is_delivered and f.is_late is not null
),

on_time_avg as(
    select avg(review_score) as on_time_avg_score
    from base
    where not is_late
),

segments as(
    select 'on_time_vs_late' as level, 
        if(is_late, 'late', 'on_time') as segment, 
        if(is_late, 2, 1) as sort_order, review_score
    from base
    union all
    select 'days_late_bucket' as level,
        case
            when not is_late then 'on_time'
            when late_days = 1 then '1 day late'
            when late_days between 2 and 3 then '2-3 days late'
            when late_days between 4 and 7 then '4-7 days late'
            when late_days between 8 and 14 then '8-14 days late'
            else '15+ days late'
        end as segment,
        case
            when not is_late then 1
            when late_days = 1 then 2
            when late_days between 2 and 3 then 3
            when late_days between 4 and 7 then 4
            when late_days between 8 and 14 then 5
            else 6
        end as sort_order,
        review_score
    from base
)

select s.level, s.segment, s.sort_order, count(*) as order_count, avg(s.review_score) as avg_review_score,
    avg(s.review_score) - o.on_time_avg_score as gap_vs_on_time,
    safe_divide(countif(s.review_score <= 2), count(*)) as low_score_share
from segments as s
cross join on_time_avg as o
group by s.level, s.segment, s.sort_order, o.on_time_avg_score
order by s.level, s.sort_order