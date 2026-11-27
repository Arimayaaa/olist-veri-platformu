-- BOYUT (DIMENSION) TABLOSU: Her satır bir ürünü temsil eder.
select
    product_id,
    category_name,
    category_name_pt,
    photos_qty,
    weight_g,
    length_cm,
    height_cm,
    width_cm
from {{ ref('stg_products') }}
