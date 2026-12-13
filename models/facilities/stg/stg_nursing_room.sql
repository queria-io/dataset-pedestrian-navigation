{# 乳幼児用施設に型を付け、列名を付け替える。 #}

select
    regexp_extract(filename, 'data/([^/]+)/', 1) as area_id,
    nullif(trim("equipId"), '') as equipment_id,
    nullif(trim("facilId"), '') as facility_id,
    nullif(trim("name"), '') as name,
    try_cast(nullif(trim("latitude"), '') as double) as latitude,
    try_cast(nullif(trim("longitude"), '') as double) as longitude,
    try_cast(nullif(trim("floor"), '') as double) as floor,
    case nullif(trim("b_nSpace"), '') when '1' then true when '2' then false end as has_nursing_space,
    case nullif(trim("b_dTable"), '') when '1' then true when '2' then false end as has_diaper_changing_table,
    try_cast(try_cast(nullif(trim("b_nSCount"), '') as double) as integer) as nursing_space_count,
    try_cast(try_cast(nullif(trim("b_dTCount"), '') as double) as integer) as diaper_changing_table_count,
    case nullif(trim("b_wHeater"), '') when '1' then true when '2' then false end as has_water_heater,
    case nullif(trim("b_sink"), '') when '1' then true when '2' then false end as has_sink,
    case nullif(trim("b_dTCan"), '') when '1' then true when '2' then false end as has_diaper_trash_can,
    try_cast(nullif(trim("createdAt"), '') as timestamp) as created_at,
    try_cast(nullif(trim("updatedAt"), '') as timestamp) as updated_at
from {{ ref('raw_nursing_room') }}
