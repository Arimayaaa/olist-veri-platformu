-- Ödemeler: bir sipariş birden fazla ödemeyle (ör. kart + kupon) yapılabilir.
select
    order_id,
    payment_sequential::int            as payment_sequence,
    payment_type,
    payment_installments::int          as installments,
    payment_value::numeric(10, 2)      as payment_value
from {{ source('raw', 'order_payments') }}
