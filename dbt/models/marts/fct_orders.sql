-- OLAY (FACT) TABLOSU: Her satır bir siparişi temsil eder.
-- Sipariş tutarı, ödeme, teslimat süresi ve yorum puanı tek tabloda toplanır.

with items as (
    select
        order_id,
        count(*)            as items_count,
        sum(price)          as items_value,
        sum(freight_value)  as freight_value
    from {{ ref('stg_order_items') }}
    group by order_id
),

payments as (
    select
        order_id,
        sum(payment_value)  as payment_value,
        max(installments)   as installments,
        -- Siparişte en yüksek tutarla kullanılan ödeme yöntemi
        (array_agg(payment_type order by payment_value desc))[1] as main_payment_type
    from {{ ref('stg_order_payments') }}
    group by order_id
)

select
    o.order_id,
    c.customer_unique_id,
    o.order_status,
    o.purchased_at,
    o.purchased_at::date                                    as purchase_date,
    o.delivered_at,
    o.estimated_delivery_at,

    coalesce(i.items_count, 0)                              as items_count,
    coalesce(i.items_value, 0)                              as items_value,
    coalesce(i.freight_value, 0)                            as freight_value,
    p.payment_value,
    p.main_payment_type,
    p.installments,

    -- Teslimat metrikleri (sadece teslim edilmiş siparişler için dolu)
    round(extract(epoch from o.delivered_at - o.purchased_at) / 86400.0, 1)
                                                            as delivery_days,
    (o.delivered_at::date - o.estimated_delivery_at::date)  as delay_days,
    case
        when o.delivered_at is null then null
        when o.delivered_at::date > o.estimated_delivery_at::date then true
        else false
    end                                                     as is_late,
    -- Gecikme grubu (sql/04 analiziyle aynı gruplar; Power BI grafikleri için)
    case
        when o.delivered_at is null                                     then null
        when o.delivered_at::date - o.estimated_delivery_at::date <= -10 then '1. 10+ gün erken'
        when o.delivered_at::date - o.estimated_delivery_at::date <= 0   then '2. Zamanında'
        when o.delivered_at::date - o.estimated_delivery_at::date <= 3   then '3. 1-3 gün geç'
        when o.delivered_at::date - o.estimated_delivery_at::date <= 7   then '4. 4-7 gün geç'
        else                                                                  '5. 7+ gün geç'
    end                                                     as delivery_status,

    r.review_score
from {{ ref('stg_orders') }} o
join {{ ref('stg_customers') }} c       on o.customer_id = c.customer_id
left join items i                       on o.order_id = i.order_id
left join payments p                    on o.order_id = p.order_id
left join {{ ref('stg_order_reviews') }} r on o.order_id = r.order_id
