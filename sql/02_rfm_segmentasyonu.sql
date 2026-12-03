/*
  ANALİZ 2: RFM müşteri segmentasyonu
  İş sorusu: Müşterilerimiz kimler? Hangi müşterilere hangi pazarlama
  aksiyonunu uygulamalıyız?

  RFM nedir?
    R (Recency)   : Müşteri en son ne zaman alışveriş yaptı?  (yakın = iyi)
    F (Frequency) : Kaç kez alışveriş yaptı?                    (çok = iyi)
    M (Monetary)  : Toplam ne kadar harcadı?                    (çok = iyi)

  Önemli karar: Müşterilerin ~%97'si yalnızca 1 sipariş verdiği için F skorunu
  NTILE ile 5'e bölmek anlamsız olur (neredeyse herkes aynı dilimde kalır).
  Bu yüzden F doğrudan sipariş sayısıdır; R ve M ise NTILE(5) ile 1-5 arası puanlanır.

  Kullanılan SQL teknikleri: CTE, NTILE() window function, CASE WHEN
*/

with customer_orders as (
    select
        customer_unique_id,
        max(purchase_date)    as last_purchase,
        count(*)              as frequency,
        sum(payment_value)    as monetary
    from marts.fct_orders
    where order_status = 'delivered'
      and payment_value is not null
    group by customer_unique_id
),

scored as (
    select
        *,
        -- Referans tarih: veri setindeki son siparişten bir gün sonrası
        (select max(last_purchase) from customer_orders) + 1 - last_purchase  as recency_days,
        -- customer_unique_id eşitlik bozucudur: aynı değerli müşteriler her
        -- çalıştırmada aynı dilime düşer, sonuçlar tekrarlanabilir olur.
        ntile(5) over (order by last_purchase, customer_unique_id) as r_score,  -- 5 = en yakın tarihte alışveriş
        ntile(5) over (order by monetary, customer_unique_id)      as m_score   -- 5 = en çok harcayan
    from customer_orders
),

segmented as (
    select
        *,
        case
            when frequency >= 2 and r_score >= 4 then '1. Şampiyonlar'
            when frequency >= 2                  then '2. Sadık müşteriler'
            when r_score >= 4 and m_score >= 4   then '3. Yeni ve yüksek değerli'
            when r_score >= 4                    then '4. Yeni müşteriler'
            when r_score <= 2 and m_score >= 4   then '5. Kaybedilmek üzere (değerli)'
            when r_score <= 2                    then '7. Kaybedilmiş'
            else                                      '6. Uykuda'
        end as segment
    from scored
)

select
    segment,
    count(*)                                                     as musteri,
    round(100.0 * count(*) / sum(count(*)) over (), 1)           as musteri_yuzde,
    round(sum(monetary))                                         as ciro_brl,
    round(100.0 * sum(monetary) / sum(sum(monetary)) over (), 1) as ciro_yuzde,
    round(avg(recency_days))                                     as ort_gun_once,
    round(avg(frequency), 2)                                     as ort_siparis,
    round(avg(monetary), 2)                                      as ort_harcama_brl
from segmented
group by segment
order by segment;
