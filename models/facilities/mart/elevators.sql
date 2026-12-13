{# バリアフリー対応エレベーター。施設にあるバリアフリー対応エレベーターです。1 行が 1 基です。 #}

select
    t.area_id,
    t.equipment_id,
    t.facility_id,
    t.name,
    t.latitude,
    t.longitude,
    t.door_width_cm,
    t.car_width_cm,
    t.car_depth_cm,
    t.capacity,
    t.max_load_kg,
    t.has_car_handrail,
    t.has_car_mirror,
    t.has_door_glass_window,
    t.has_car_wheelchair_panel,
    t.has_car_braille_panel,
    t.has_car_raised_text_panel,
    t.has_car_voice_guidance,
    t.has_car_display_guidance,
    t.emergency_button_code,
    t.has_lobby_wheelchair_button,
    t.has_lobby_braille_panel,
    t.has_lobby_raised_text_panel,
    t.has_lobby_tactile_paving,
    t.has_lobby_voice_guidance,
    t.has_lobby_roof,
    t.has_lobby_direction_sign,
    t.created_at,
    t.updated_at,
    case when t.longitude is not null and t.latitude is not null then st_point(t.longitude, t.latitude) end as geometry,
    s.source_url,
    s.sha256 as source_sha256
from {{ ref('stg_bf_elevator') }} t
left join {{ ref('stg_facilities_source_file') }} s on s.area_id = t.area_id and s.role = 'facility_data'
order by t.area_id, t.equipment_id
