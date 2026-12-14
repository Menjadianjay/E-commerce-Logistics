{{config(materialized = 'table')}}

with order_seller as(
    select DISTINCT order_id, seller_id
    from {{ref('stg_order_items')}}
)

select f.order_id, os.seller_id, f.is_late, c.state as customer_state, c.zip_code_prefix as customer_zip, cg.lat as customer_lat,
    cg.lng as customer_lng, s.state as seller_state, s.zip_code_prefix as seller_zip, sg.lat as seller_lat, sg.lng as seller_lng,
    concat(s.state,' -> ', c.state) as state_pair
from {{ref('fact_delivery_performance')}} as f 
join {{ref('stg_orders')}} as o on f.order_id = o.order_id
join {{ref('stg_customers')}} as c on o.customer_id = c.customer_id
join order_seller as os on f.order_id = os.order_id
join {{ref('stg_sellers')}} as s on os.seller_id = s.seller_id
left join {{ref('int_geolocation_zip')}} as cg on c.zip_code_prefix = cg.zip_code_prefix
left join {{ref('int_geolocation_zip')}} as sg on s.zip_code_prefix = sg.zip_code_prefix
where f.order_status = 'delivered'