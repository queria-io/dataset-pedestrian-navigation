-- 起点または終点のノードが同じ地域に無いリンク
select area_id, link_id
from {{ ref('links') }}
where geometry is null
