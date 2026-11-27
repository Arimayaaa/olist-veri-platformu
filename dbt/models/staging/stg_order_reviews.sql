-- Müşteri yorumları
-- Veri kalitesi notu: Ham veride aynı review_id birden fazla siparişe bağlı olabiliyor
-- ve bazı siparişlerin birden fazla yorumu var. Burada her sipariş için
-- EN SON cevaplanan yorumu tutuyoruz, böylece her siparişin en fazla 1 yorumu olur.
with ranked as (
    select
        review_id,
        order_id,
        review_score::int                       as review_score,
        review_comment_title                    as comment_title,
        review_comment_message                  as comment_message,
        review_creation_date::timestamp         as created_at,
        review_answer_timestamp::timestamp      as answered_at,
        row_number() over (
            partition by order_id
            order by review_answer_timestamp::timestamp desc
        ) as rn
    from {{ source('raw', 'order_reviews') }}
)

select
    review_id,
    order_id,
    review_score,
    comment_title,
    comment_message,
    created_at,
    answered_at
from ranked
where rn = 1
