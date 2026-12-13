{# 乳幼児用施設。授乳室・おむつ交換のための施設です。1 行が 1 か所です。 #}

select
    t.area_id,
    t.equipment_id,
    t.facility_id,
    t.name,
    t.latitude,
    t.longitude,
    t.floor,
    t.has_nursing_space,
    t.has_diaper_changing_table,
    t.nursing_space_count,
    t.diaper_changing_table_count,
    t.has_water_heater,
    t.has_sink,
    t.has_diaper_trash_can,
    t.created_at,
    t.updated_at,
    case when t.longitude is not null and t.latitude is not null then st_point(t.longitude, t.latitude) end as geometry,
    s.source_url,
    s.sha256 as source_sha256
from {{ ref('stg_nursing_room') }} t
left join {{ ref('stg_facilities_source_file') }} s on s.area_id = t.area_id and s.role = 'facility_data'
order by t.area_id, t.equipment_id
