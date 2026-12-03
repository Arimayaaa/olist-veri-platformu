-- Her müşterinin RFM skorları ve segmenti (Power BI için).
-- Mantık sql/02_rfm_segmentasyonu.sql ile aynıdır; burada müşteri seviyesinde tablo olarak tutulur.

with customer_orders as (
    select
        customer_unique_id,
        max(purchase_date)    as last_purchase_date,
        count(*)              as frequency,
        sum(payment_value)    as monetary
    from {{ ref('fct_orders') }}
    where order_status = 'delivered'
      and payment_value is not null
    group by customer_unique_id
),

scored as (
    select
        *,
        (select max(last_purchase_date) from customer_orders) + 1 - last_purchase_date  as recency_days,
        -- customer_unique_id eşitlik bozucudur: aynı tarihli/tutarlı müşteriler
        -- her çalıştırmada aynı dilime düşer (sonuçlar tekrarlanabilir olur).
        ntile(5) over (order by last_purchase_date, customer_unique_id)   as r_score,
        ntile(5) over (order by monetary, customer_unique_id)             as m_score
    from customer_orders
)

select
    customer_unique_id,
    last_purchase_date,
    recency_days,
    frequency,
    monetary,
    r_score,
    m_score,
    case
        when frequency >= 2 and r_score >= 4 then 'Şampiyonlar'
        when frequency >= 2                  then 'Sadık müşteriler'
        when r_score >= 4 and m_score >= 4   then 'Yeni ve yüksek değerli'
        when r_score >= 4                    then 'Yeni müşteriler'
        when r_score <= 2 and m_score >= 4   then 'Kaybedilmek üzere'
        when r_score <= 2                    then 'Kaybedilmiş'
        else                                      'Uykuda'
    end as segment,
    -- Power BI'da segmentleri doğru sırada göstermek için
    case
        when frequency >= 2 and r_score >= 4 then 1
        when frequency >= 2                  then 2
        when r_score >= 4 and m_score >= 4   then 3
        when r_score >= 4                    then 4
        when r_score <= 2 and m_score >= 4   then 5
        when r_score <= 2                    then 7
        else                                      6
    end as segment_order
from scored
