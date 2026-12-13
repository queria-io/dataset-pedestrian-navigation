{# 東京都のトイレの施設属性（男女別のトイレの設備）に型を付ける。 #}

select
    regexp_extract(filename, 'data/([^/]+)/', 1) as area_id,
    nullif(trim("facilId"), '') as facility_id,
    case nullif(trim("tm_wheelch"), '') when '1' then true when '2' then false end as has_male_wheelchair_accessible_toilet,
    case nullif(trim("tm_ostomat"), '') when '1' then true when '2' then false end as has_male_ostomate_toilet,
    case nullif(trim("tm_dTable"), '') when '1' then true when '2' then false end as has_male_diaper_changing_table,
    case nullif(trim("tm_bChair"), '') when '1' then true when '2' then false end as has_male_baby_chair,
    case nullif(trim("tf_wheelch"), '') when '1' then true when '2' then false end as has_female_wheelchair_accessible_toilet,
    case nullif(trim("tf_ostomat"), '') when '1' then true when '2' then false end as has_female_ostomate_toilet,
    case nullif(trim("tf_dTable"), '') when '1' then true when '2' then false end as has_female_diaper_changing_table,
    case nullif(trim("tf_bChair"), '') when '1' then true when '2' then false end as has_female_baby_chair,
    case nullif(trim("tu_wheelch"), '') when '1' then true when '2' then false end as has_unisex_wheelchair_accessible_toilet,
    case nullif(trim("tu_ostomat"), '') when '1' then true when '2' then false end as has_unisex_ostomate_toilet,
    case nullif(trim("tu_lBed"), '') when '1' then true when '2' then false end as has_unisex_large_bed,
    case nullif(trim("tu_dTable"), '') when '1' then true when '2' then false end as has_unisex_diaper_changing_table,
    case nullif(trim("tu_bChair"), '') when '1' then true when '2' then false end as has_unisex_baby_chair,
    case nullif(trim("t_vGuide"), '') when '1' then true when '2' then false end as has_toilet_voice_guidance
from {{ ref('raw_facility_ext') }}
