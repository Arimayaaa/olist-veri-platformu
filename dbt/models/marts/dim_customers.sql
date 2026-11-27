-- BOYUT (DIMENSION) TABLOSU: Her satır bir gerçek müşteriyi (customer_unique_id) temsil eder.
-- Müşterinin konumu olarak en son siparişindeki adres kullanılır.

with orders_with_customer as (
    select
        c.customer_unique_id,
        c.city,
        c.state,
        c.zip_code_prefix,
        o.order_id,
        o.purchased_at,
        row_number() over (
            partition by c.customer_unique_id
            order by o.purchased_at desc
        ) as rn
    from {{ ref('stg_orders') }} o
    join {{ ref('stg_customers') }} c on o.customer_id = c.customer_id
)

select
    customer_unique_id,
    max(case when rn = 1 then city end)              as city,
    max(case when rn = 1 then state end)             as state,
    max(case when rn = 1 then zip_code_prefix end)   as zip_code_prefix,
    min(purchased_at)                                as first_order_at,
    max(purchased_at)                                as last_order_at,
    count(distinct order_id)                         as total_orders
from orders_with_customer
group by customer_unique_id
