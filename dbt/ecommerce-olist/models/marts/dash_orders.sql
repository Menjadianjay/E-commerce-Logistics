{{config(materialized = 'table')}}

with item_category as(
    select oi.order_id, oi.seller_id, p.category_name_pt,
        row_number() over(
            PARTITION BY oi.order_id, oi.seller_id 
            ORDER BY oi.order_item_id
        ) as rn
    from {{ref('stg_order_items')}} as oi
    join {{ref('stg_products')}} as p on oi.product_id = p.product_id
)

select ol.order_id, ol.seller_id, 
    concat(left(ol.seller_id,8), '(', s.city, '-', s.state, ')') as seller_label, 
    f.purchase_date, ol.customer_state,
    concat('BR-', ol.customer_state) as state_iso,
    coalesce(ic.category_name_pt, 'unknown') as product_category,
    if(ol.is_late, 1, 0) as late_flag, f.late_days, f.seller_dispatch_days, r.review_score
from {{ref('int_order_locations')}} as ol 
join {{ref('fact_delivery_performance')}} as f on ol.order_id = f.order_id
join {{ref('stg_sellers')}} as s on ol.seller_id = s.seller_id
left join item_category as ic on ol.order_id = ic.order_id and ol.seller_id = ic.seller_id and ic.rn = 1
left join {{ref('int_order_reviews')}} as r on ol.order_id = r.order_id
where ol.is_late is not null