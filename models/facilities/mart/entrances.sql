{# 出入口。施設の出入口です。1 行が 1 つの出入口です。 #}

select
    t.area_id,
    t.equipment_id,
    t.facility_id,
    t.name,
    t.latitude,
    t.longitude,
    t.floor,
    t.width_cm,
    t.has_step,
    t.has_tactile_paving,
    t.has_tactile_paving_to_information_desk,
    t.has_tactile_paving_to_information_board,
    t.door_type_code,
    t.has_roof,
    t.has_voice_guidance,
    t.has_wheelchair_lift,
    t.has_fixed_slope,
    t.has_portable_slope,
    t.has_fixed_slope_handrail,
    t.fixed_slope_width_cm,
    t.fixed_slope_max_gradient,
    t.has_information_desk,
    t.has_braille_information_board,
    t.has_voice_information_board,
    t.intercom_code,
    t.created_at,
    t.updated_at,
    case when t.longitude is not null and t.latitude is not null then st_point(t.longitude, t.latitude) end as geometry,
    s.source_url,
    s.sha256 as source_sha256
from {{ ref('stg_entrance') }} t
left join {{ ref('stg_facilities_source_file') }} s on s.area_id = t.area_id and s.role = 'facility_data'
order by t.area_id, t.equipment_id
