{{config(materialized='table')}}

select zip_code_prefix, avg(latitude) as lat, avg(longitude) as lng, count(*) as raw_rows
from {{ref('stg_geolocation')}}
group by zip_code_prefix

