{# 利用時間。 #}

select
    t.area_id,
    t.hours_id,
    t.facility_id,
    t.equipment_id,
    t.valid_from,
    t.valid_through,
    t.hours,
    t.note,
    t.created_at,
    t.updated_at,
    t.deleted_at,
    s.source_url,
    s.sha256 as source_sha256
from {{ ref('stg_time') }} t
left join {{ ref('stg_facilities_source_file') }} s on s.area_id = t.area_id and s.role = 'facility_data'
order by t.area_id, t.hours_id
