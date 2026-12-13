-- 施設に結び付かない設備
select 'toilets' as table_name, equipment_id from {{ ref('toilets') }} where facility_id not in (select facility_id from {{ ref('facilities') }})
union all
select 'elevators', equipment_id from {{ ref('elevators') }} where facility_id not in (select facility_id from {{ ref('facilities') }})
union all
select 'entrances', equipment_id from {{ ref('entrances') }} where facility_id not in (select facility_id from {{ ref('facilities') }})
union all
select 'parking_spaces', equipment_id from {{ ref('parking_spaces') }} where facility_id not in (select facility_id from {{ ref('facilities') }})
union all
select 'nursing_rooms', equipment_id from {{ ref('nursing_rooms') }} where facility_id not in (select facility_id from {{ ref('facilities') }})
