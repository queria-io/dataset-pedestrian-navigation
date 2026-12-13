-- リンクとノードの両方が 1 行以上ある地域だけが載っている
select a.area_id
from {{ ref('network_areas') }} a
where not exists (select 1 from {{ ref('links') }} l where l.area_id = a.area_id)
   or not exists (select 1 from {{ ref('nodes') }} n where n.area_id = a.area_id)
