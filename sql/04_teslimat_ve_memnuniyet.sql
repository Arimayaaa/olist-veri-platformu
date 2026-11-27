/*
  ANALİZ 4: Teslimat performansı ve müşteri memnuniyeti
  İş sorusu: Gecikme ne kadar büyürse memnuniyet ne kadar düşüyor?
  Hangi eyaletlerde teslimat sorunu daha büyük?

  Kullanılan SQL teknikleri: CASE ile gruplama (bucketing), koşullu ortalama,
  HAVING, iki sorgu
*/

-- 4a) Gecikme süresine göre ortalama yorum puanı
select
    case
        when delay_days <= -10 then '1. 10+ gün erken'
        when delay_days <= 0   then '2. Zamanında (0-9 gün erken)'
        when delay_days <= 3   then '3. 1-3 gün geç'
        when delay_days <= 7   then '4. 4-7 gün geç'
        else                        '5. 7+ gün geç'
    end                                                                   as teslimat_durumu,
    count(*)                                                              as siparis,
    round(avg(review_score), 2)                                           as ort_puan,
    round(100.0 * avg(case when review_score <= 2 then 1 else 0 end), 1)  as kotu_yorum_yuzde
from marts.fct_orders
where order_status = 'delivered'
  and delay_days is not null
  and review_score is not null
group by 1
order by 1;


-- 4b) Eyaletlere göre geç teslim oranı (en az 500 siparişi olan eyaletler)
select
    c.state                                                     as eyalet,
    count(*)                                                    as siparis,
    round(avg(o.delivery_days), 1)                              as ort_teslim_gun,
    round(100.0 * avg(case when o.is_late then 1 else 0 end), 1) as gec_teslim_yuzde,
    round(avg(o.review_score), 2)                               as ort_puan
from marts.fct_orders o
join marts.dim_customers c on o.customer_unique_id = c.customer_unique_id
where o.order_status = 'delivered'
  and o.is_late is not null
group by c.state
having count(*) >= 500
order by gec_teslim_yuzde desc;
