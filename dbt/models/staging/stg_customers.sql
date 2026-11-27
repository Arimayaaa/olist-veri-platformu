-- Müşteriler
-- Dikkat: Olist'te her siparişe yeni bir customer_id verilir.
-- Gerçek müşteriyi temsil eden kolon customer_unique_id'dir.
-- (Aynı kişi 3 sipariş verdiyse 3 farklı customer_id, 1 customer_unique_id olur.)
select
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix   as zip_code_prefix,
    initcap(customer_city)     as city,
    customer_state             as state
from {{ source('raw', 'customers') }}
