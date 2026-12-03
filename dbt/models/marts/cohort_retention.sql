-- Cohort tablosu (Power BI matris görseli için).
-- Her satır: bir cohort (ilk alışveriş ayı) x ilk alışverişten sonraki ay sayısı.
-- Mantık sql/03_cohort_analizi.sql ile aynıdır, ancak pivot yerine uzun (long) formattadır.

with orders as (
    select
        customer_unique_id,
        date_trunc('month', purchase_date)::date as order_month
    from {{ ref('fct_orders') }}
    where order_status = 'delivered'
      and purchase_date between '2017-01-01' and '2018-08-31'
),

with_offset as (
    select distinct
        customer_unique_id,
        min(order_month) over (partition by customer_unique_id) as cohort_month,
        order_month
    from orders
),

counts as (
    select
        cohort_month,
        (extract(year from age(order_month, cohort_month)) * 12
         + extract(month from age(order_month, cohort_month)))::int as month_number,
        count(distinct customer_unique_id)                          as customers
    from with_offset
    group by 1, 2
)

select
    to_char(c.cohort_month, 'YYYY-MM') || '-' || c.month_number    as cohort_key,
    c.cohort_month,
    to_char(c.cohort_month, 'YYYY-MM')                             as cohort_label,
    c.month_number,
    c.customers,
    s.customers                                                    as cohort_size,
    round(c.customers::numeric / s.customers, 4)                   as retention_rate
from counts c
join counts s
  on c.cohort_month = s.cohort_month
 and s.month_number = 0
