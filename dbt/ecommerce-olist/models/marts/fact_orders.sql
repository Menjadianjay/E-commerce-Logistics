with orders as (
    select * from {{ref('stg_orders')}}
),

items as(
    select * from {{ref('stg_order_items')}}
),
item_total as(
    select order_id, count(*) as item_count, count(DISTINCT product_id) as product_count, count(DISTINCT seller_id) as seller_count,
        sum(price) as item_value, sum(freight_value) as freight_value
    from items
    group by order_id
),
ranked_items as (
    select order_id, product_id, seller_id,
        row_number() over (
            PARTITION BY order_id
            order by price DESC, order_item_id
        )as rn 
    from items
),
primary_item as (
    select order_id, product_id as primary_product_id, seller_id as primary_seller_id
    from ranked_items
    where rn=1
),
payments as (
    select order_id, sum(payment_value) as total_payment_value, max(payment_installments) as max_installments, count(*) as payment_count
    from {{ref('stg_order_payments')}}
    group by order_id
),
ranked_reviews as(
    select order_id, review_score, 
        ROW_NUMBER() over(
            PARTITION BY order_id
            ORDER BY answered_at desc, review_id
        )as rn 
    from {{ref('stg_order_reviews')}}
),
review as(
    select order_id, review_score
    from ranked_reviews
    where rn=1
)

select o.order_id, o.customer_id, p.primary_seller_id, p.primary_product_id, 
    cast(o.purchased_at as date) as purchase_date, cast(o.delivered_at as date) as delivered_date, cast(o.estimated_delivery_at as date) as estimated_delivery_date,
    o.order_status, o.purchased_at, o.approved_at, o.shipped_at, o.delivered_at, o.estimated_delivery_at,
    timestamp_diff(o.approved_at, o.purchased_at, HOUR) as hour_to_approval, 
    date_diff(cast(o.shipped_at as date), cast(o.purchased_at as date), DAY) as days_to_carrier,
    date_diff(cast(o.estimated_delivery_at as date), cast(o.purchased_at as date), DAY) as estimated_delivery_days,
    date_diff(cast(o.delivered_at as date), cast(o.estimated_delivery_at as date), DAY) as delivery_delay,
    cast(o.delivered_at as date) > cast(o.estimated_delivery_at as date) as is_late,
    COALESCE(t.item_count, 0) as item_count,
    COALESCE(t.product_count, 0) as product_count,
    COALESCE(t.seller_count, 0) as seller_count,
    COALESCE(t.seller_count, 0) > 1 as multi_seller_count,
    t.item_value, t.freight_value, pay.total_payment_value, pay.max_installments, r.review_score
from orders o
left join item_total t on o.order_id = t.order_id
left join primary_item p on o.order_id = p.order_id
left join payments pay on o.order_id = pay.order_id
left join review r on o.order_id = r.order_id