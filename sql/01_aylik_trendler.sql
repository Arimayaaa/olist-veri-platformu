/*
  ANALİZ 1: Aylık ciro ve sipariş trendi
  İş sorusu: Satışlar nasıl büyüyor? Mevsimsellik var mı?

  Varsayımlar:
    - Ciro = teslim edilmiş siparişlerin ödeme tutarı (payment_value), BRL
    - Analiz dönemi 2017-01 – 2018-08 (2016 ve 2018-09 sonrası veri eksik)

  Kullanılan SQL teknikleri: CTE, GROUP BY, LAG() window function
*/

with monthly as (
    select
        date_trunc('month', purchase_date)::date   as month,
        count(*)                                   as orders,
        count(distinct customer_unique_id)         as customers,
        sum(payment_value)                         as revenue
    from marts.fct_orders
    where order_status = 'delivered'
      and purchase_date between '2017-01-01' and '2018-08-31'
    group by 1
)

select
    to_char(month, 'YYYY-MM')                                   as ay,
    orders                                                      as siparis,
    customers                                                   as musteri,
    round(revenue)                                              as ciro_brl,
    round(revenue / orders, 2)                                  as ort_sepet_brl,
    -- LAG: bir önceki ayın değerini getirir -> aylık büyüme oranı
    round(100.0 * (revenue - lag(revenue) over (order by month))
          / lag(revenue) over (order by month), 1)              as aylik_buyume_yuzde
from monthly
order by month;
