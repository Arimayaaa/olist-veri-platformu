-- Ürünler: Portekizce kategori adına İngilizce karşılığını ekler.
-- Not: Ham veride kolon adları yazım hatalı ("lenght"); burada düzeltiyoruz.
select
    p.product_id,
    p.product_category_name                                    as category_name_pt,
    coalesce(t.product_category_name_english, 'unknown')       as category_name,
    p.product_name_lenght::int                                 as name_length,
    p.product_description_lenght::int                          as description_length,
    p.product_photos_qty::int                                  as photos_qty,
    p.product_weight_g::int                                    as weight_g,
    p.product_length_cm::int                                   as length_cm,
    p.product_height_cm::int                                   as height_cm,
    p.product_width_cm::int                                    as width_cm
from {{ source('raw', 'products') }} p
left join {{ source('raw', 'product_category_translation') }} t
    on p.product_category_name = t.product_category_name
