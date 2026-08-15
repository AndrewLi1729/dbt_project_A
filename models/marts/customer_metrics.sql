with customers as 
    (select * 
        from {{ref('stg_customers')}}),

    orders as 
    (select * 
        from {{ref('stg_orders')}}),

    customer_orders as
    (select 
    customer_id
    , sum(case when is_completed = 1 then amount else 0 end) as total_amount
    , count(order_id) as total_orders
    , sum(is_completed) as total_completed_orders
    , min(order_date) as first_order_date
    , max(order_date) as last_order_date
    from 
    {{ref('stg_orders')}}
    group by customer_id)

select 
c.customer_id
, c.first_name
, c.last_name
, c.country
, c.signup_date
, coalesce(co.total_amount, 0) as total_amount
, coalesce(co.total_orders, 0) as total_orders
, coalesce(co.total_completed_orders, 0) as total_completed_orders
, co.first_order_date
, co.last_order_date
from customers c
left join customer_orders co
on c.customer_id = co.customer_id