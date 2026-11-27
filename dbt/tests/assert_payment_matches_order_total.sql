-- Özel (singular) test: Ödenen tutar, ürün + kargo toplamıyla uyuşmalı.
-- Bu sorgu SATIR DÖNDÜRÜRSE test başarısız olur.
-- 1 BRL'ye kadar farka (yuvarlama, taksit faizi) izin veriyoruz.
{{ config(severity = 'warn') }}

select
    order_id,
    items_value + freight_value   as expected_total,
    payment_value
from {{ ref('fct_orders') }}
where payment_value is not null
  and items_count > 0
  and abs((items_value + freight_value) - payment_value) > 1
