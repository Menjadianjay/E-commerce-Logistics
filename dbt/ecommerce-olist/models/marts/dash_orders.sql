{{config(materialized = 'table')}}

with item_category as(
    select oi.order_id, oi.seller_id, p.category_name_pt,
        row_number() over(
            PARTITION BY oi.order_id, oi.seller_id 
            ORDER BY oi.order_item_id
        ) as rn
    from {{ref('stg_order_items')}} as oi
    join {{ref('stg_products')}} as p on oi.product_id = p.product_id
),

seller_limit as(
    select order_id, seller_id, min(shipping_limit_at) as shipping_limit_at
    from {{ref('stg_order_items')}}
    group by order_id, seller_id
)

select ol.order_id, ol.seller_id, 
    concat(left(ol.seller_id,8), '(', s.city, '-', s.state, ')') as seller_label, 
    f.purchase_date, date_trunc(f.purchase_date, month) as purchase_month,
    ol.customer_state, concat('BR-', ol.customer_state) as state_iso,
    ol.seller_state, concat(ol.seller_state, ' to ', ol.customer_state) as state_pair,
    coalesce(ic.category_name_pt, 'unknown') as product_category, 
    if(ol.is_late, 1, 0) as late_flag,
    if(ol.is_late, 'Late', 'On time') as on_time_or_late,
    f.late_days,
    case when not ol.is_late then null
         when f.late_days <= 3 then '1-3 days'
         when f.late_days <= 7 then '4-7 days'
         when f.late_days <= 14 then '8-14 days'
         else '15+ days' end as late_bucket,
    f.promised_days, f.actual_days, f.approval_days, f.seller_dispatch_days, f.carrier_days,
    case when o.shipped_at is null or sl.shipping_limit_at is null then null
         when date(o.shipped_at) > date(sl.shipping_limit_at) then 1 else 0 end as handover_late_flag,
    if(ol.is_late and date(o.shipped_at) > date(sl.shipping_limit_at), 1, 0) as late_handover_flag,
    r.review_score
from {{ref('int_order_locations')}} as ol 
join {{ref('fact_delivery_performance')}} as f on ol.order_id = f.order_id
join {{ref('stg_orders')}} as o on ol.order_id = o.order_id
join {{ref('stg_sellers')}} as s on ol.seller_id = s.seller_id
left join item_category as ic on ol.order_id = ic.order_id and ol.seller_id = ic.seller_id and ic.rn = 1
left join seller_limit as sl on ol.order_id = sl.order_id and ol.seller_id = sl.seller_id
left join {{ref('int_order_reviews')}} as r on ol.order_id = r.order_id
where ol.is_late is not null