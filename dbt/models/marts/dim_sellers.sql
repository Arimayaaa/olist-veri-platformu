-- BOYUT (DIMENSION) TABLOSU: Her satır bir satıcıyı temsil eder.
select
    seller_id,
    city,
    state,
    zip_code_prefix
from {{ ref('stg_sellers') }}
