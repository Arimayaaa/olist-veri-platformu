/*
  ANALİZ 3: Cohort (müşteri tutma / retention) analizi
  İş sorusu: İlk kez alışveriş yapan müşteriler sonraki aylarda geri geliyor mu?

  Cohort nedir?
    Müşterileri İLK alışveriş yaptıkları aya göre gruplarız (ör. "2017-03 cohort'u").
    Sonra her grubun 1, 2, 3... ay sonra yüzde kaçının tekrar alışveriş yaptığına bakarız.

  Kullanılan SQL teknikleri: CTE, MIN() OVER (PARTITION BY), tarih farkı hesaplama,
  FILTER ile pivot (satırları kolonlara çevirme)
*/

with orders as (
    select
        customer_unique_id,
        date_trunc('month', purchase_date)::date as order_month
    from marts.fct_orders
    where order_status = 'delivered'
      and purchase_date between '2017-01-01' and '2018-08-31'
),

with_cohort as (
    select
        customer_unique_id,
        order_month,
        min(order_month) over (partition by customer_unique_id) as cohort_month
    from orders
),

with_offset as (
    select distinct
        customer_unique_id,
        cohort_month,
        -- İlk alışverişten kaç ay sonra? (0 = ilk ay)
        (extract(year from age(order_month, cohort_month)) * 12
         + extract(month from age(order_month, cohort_month)))::int as month_number
    from with_cohort
),

cohort_counts as (
    select
        cohort_month,
        month_number,
        count(distinct customer_unique_id) as customers
    from with_offset
    group by 1, 2
),

cohort_size as (
    select cohort_month, customers as size
    from cohort_counts
    where month_number = 0
),

-- İlk 12 ay içinde EN AZ BİR KEZ geri gelen müşteri sayısı
-- (aylık sayıları toplasaydık, birden fazla ay gelen müşteriyi çift sayardık)
returned_12m as (
    select cohort_month, count(distinct customer_unique_id) as returned
    from with_offset
    where month_number between 1 and 12
    group by cohort_month
)

select
    to_char(c.cohort_month, 'YYYY-MM')                                          as cohort,
    s.size                                                                      as yeni_musteri,
    round(100.0 * sum(c.customers) filter (where month_number = 1) / s.size, 2) as ay_1,
    round(100.0 * sum(c.customers) filter (where month_number = 2) / s.size, 2) as ay_2,
    round(100.0 * sum(c.customers) filter (where month_number = 3) / s.size, 2) as ay_3,
    round(100.0 * sum(c.customers) filter (where month_number = 6) / s.size, 2) as ay_6,
    round(100.0 * coalesce(r.returned, 0) / s.size, 2)                         as ilk_12_ayda_donen
from cohort_counts c
join cohort_size s       on c.cohort_month = s.cohort_month
left join returned_12m r on c.cohort_month = r.cohort_month
group by c.cohort_month, s.size, r.returned
order by c.cohort_month;
