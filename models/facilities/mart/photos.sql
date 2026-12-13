{# 写真。 #}

select
    t.area_id,
    t.photo_id,
    t.facility_id,
    t.equipment_id,
    t.image_path,
    t.image_filename,
    t.image_url,
    t.photo_date,
    t.created_at,
    t.updated_at,
    t.deleted_at,
    a.asset_sha256,
    s.source_url,
    s.sha256 as source_sha256
from {{ ref('stg_photo') }} t
left join {{ ref('stg_photo_asset') }} a on a.area_id = t.area_id and a.image_path = t.image_path
left join {{ ref('stg_facilities_source_file') }} s on s.area_id = t.area_id and s.role = 'facility_data'
order by t.area_id, t.photo_id
