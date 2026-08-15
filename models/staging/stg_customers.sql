select
customer_id
, first_name
, last_name
, first_name || ' ' || last_name as full_name
, signup_date
, country
from {{source('raw', 'raw_customers')}}

