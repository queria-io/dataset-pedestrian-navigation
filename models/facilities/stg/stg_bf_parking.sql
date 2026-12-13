{# 車椅子使用者用駐車施設に型を付け、列名を付け替える。 #}

select
    regexp_extract(filename, 'data/([^/]+)/', 1) as area_id,
    nullif(trim("equipId"), '') as equipment_id,
    nullif(trim("facilId"), '') as facility_id,
    nullif(trim("name"), '') as name,
    try_cast(nullif(trim("latitude"), '') as double) as latitude,
    try_cast(nullif(trim("longitude"), '') as double) as longitude,
    try_cast(nullif(trim("floor"), '') as double) as floor,
    try_cast(try_cast(nullif(trim("ps_wheelch"), '') as double) as integer) as wheelchair_spaces,
    case nullif(trim("p_pSystem"), '') when '1' then true when '2' then false end as has_parking_system,
    case nullif(trim("pe_sSpace"), '') when '1' then true when '2' then false end as has_side_boarding_space,
    case nullif(trim("pe_rSpace"), '') when '1' then true when '2' then false end as has_rear_boarding_space,
    case nullif(trim("pe_roof"), '') when '1' then true when '2' then false end as has_roof,
    try_cast(nullif(trim("createdAt"), '') as timestamp) as created_at,
    try_cast(nullif(trim("updatedAt"), '') as timestamp) as updated_at
from {{ ref('raw_bf_parking') }}
