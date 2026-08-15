with duplicate as (select 
order_id,
    count(*) as duplicate_count
from
{{ref('stg_orders')}}
    group by order_id
    having count(*) > 1)

select * from {{ref('stg_orders')}} o
inner join duplicate d
on o.order_id = d.order_id