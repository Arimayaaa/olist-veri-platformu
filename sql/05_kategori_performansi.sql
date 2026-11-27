/*
  ANALİZ 5: Ürün kategorisi performansı
  İş sorusu: Ciroyu hangi kategoriler sürüklüyor? Ciro birkaç kategoride mi yoğunlaşmış?

  Kullanılan SQL teknikleri: JOIN, SUM() OVER () ile pay hesaplama,
  kümülatif toplam (running total), RANK()
*/

with category_sales as (
    select
        p.category_name,
        count(distinct oi.order_id)    as orders,
        sum(oi.price)                  as revenue,
        avg(oi.price)                  as avg_price
    from marts.fct_order_items oi
    join marts.dim_products p on oi.product_id = p.product_id
    where oi.order_status = 'delivered'
    group by p.category_name
)

select
    rank() over (order by revenue desc)                                  as sira,
    category_name                                                        as kategori,
    orders                                                               as siparis,
    round(revenue)                                                       as ciro_brl,
    round(avg_price, 2)                                                  as ort_fiyat_brl,
    round(100.0 * revenue / sum(revenue) over (), 1)                     as ciro_payi_yuzde,
    -- Kümülatif pay: ilk N kategori toplam cironun yüzde kaçını oluşturuyor?
    round(100.0 * sum(revenue) over (order by revenue desc)
          / sum(revenue) over (), 1)                                     as kumulatif_pay_yuzde
from category_sales
order by revenue desc
limit 15;
