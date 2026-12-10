with orders as(
    select * from {{ref('stg_orders')}}
),

classified as(
    select order_id, customer_id, order_status, purchased_at, approved_at, shipped_at, delivered_at, estimated_delivery_at,
        case 
            when order_status = 'delivery' and delivered_at is not null then 'delivered'
            when order_status = 'delivered' then 'delivered'
            when order_status in ('canceled','unavailable' )then 'canceled'
            else 'undelivered'
        end as delivery_status
    from orders
),

metrics as (
    select *, 
        cast(purchased_at as date) as purchase_date,
        date_diff(cast(estimated_delivery_at as date), cast(purchased_at as date), DAY) as promised_days,
        if(delivery_status = 'delivered', date_diff(cast(delivered_at as date), cast(purchased_at as date), DAY), NULL) as actual_days,
        if(delivery_status = 'delivered', date_diff(cast(approved_at as date), cast(purchased_at as date), DAY), NULL) as approval_days,
        if(delivery_status = 'delivered', date_diff(cast(shipped_at as date), cast(approved_at as date), DAY), NULL) as seller_dispatch_days,
        if(delivery_status = 'delivered', date_diff(cast(delivered_at as date), cast(shipped_at as date), DAY), NULL) as carrier_days
    from classified
)

select order_id, customer_id, order_status, delivery_status, delivery_status='delivered' as is_delivered, purchase_date, promised_days, actual_days,
    actual_days - promised_days as delivery_delay_days, GREATEST(actual_days - promised_days, 0) as late_days, actual_days > promised_days as is_late,
    approval_days, seller_dispatch_days, carrier_days
from metrics 