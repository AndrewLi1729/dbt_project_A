-- Staging model for orders: clean, standardise, and deduplicate on order_id
with cleaned as (
    select
        order_id,
        customer_id,
        cast(order_date as date) as order_date,
        amount,
        lower(status) as status,
        case when status = 'completed' then true else false end as is_completed
    from {{ source('raw', 'raw_orders') }}
),

deduplicated as (
    select
        *,
        row_number() over (
            partition by order_id
            order by order_date desc
        ) as row_num
    from cleaned
)

select
    order_id,
    customer_id,
    order_date,
    amount,
    status,
    is_completed
from deduplicated
where row_num = 1