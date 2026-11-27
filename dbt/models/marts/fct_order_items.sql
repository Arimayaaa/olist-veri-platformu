-- OLAY (FACT) TABLOSU: Her satır bir sipariş kalemini (siparişteki bir ürünü) temsil eder.
-- Ürün, kategori ve satıcı bazlı analizler için kullanılır.
select
    oi.order_id || '-' || oi.order_item_number    as order_item_key,
    oi.order_id,
    oi.order_item_number,
    oi.product_id,
    oi.seller_id,
    c.customer_unique_id,
    o.order_status,
    o.purchased_at::date                          as purchase_date,
    oi.price,
    oi.freight_value
from {{ ref('stg_order_items') }} oi
join {{ ref('stg_orders') }} o      on oi.order_id = o.order_id
join {{ ref('stg_customers') }} c   on o.customer_id = c.customer_id
