{# 車椅子使用者用駐車施設。車椅子使用者用の駐車施設です。1 行が 1 か所です。 #}

select
    t.area_id,
    t.equipment_id,
    t.facility_id,
    t.name,
    t.latitude,
    t.longitude,
    t.floor,
    t.wheelchair_spaces,
    t.has_parking_system,
    t.has_side_boarding_space,
    t.has_rear_boarding_space,
    t.has_roof,
    t.created_at,
    t.updated_at,
    case when t.longitude is not null and t.latitude is not null then st_point(t.longitude, t.latitude) end as geometry,
    s.source_url,
    s.sha256 as source_sha256
from {{ ref('stg_bf_parking') }} t
left join {{ ref('stg_facilities_source_file') }} s on s.area_id = t.area_id and s.role = 'facility_data'
order by t.area_id, t.equipment_id
