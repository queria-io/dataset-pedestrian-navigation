{# 歩行空間ネットワークのノード。1 行が 1 地域の 1 ノード。 #}

select
    n.area_id,
    n.node_id,
    n.latitude,
    n.longitude,
    st_point(n.longitude, n.latitude) as geometry,
    n.floor,
    n.elevation_m,
    n.indoor_outdoor_code,
    f.source_url,
    f.sha256 as source_sha256
from {{ ref('stg_node') }} n
left join {{ ref('stg_source_file') }} f on f.area_id = n.area_id and f.role = 'node'
order by n.area_id, n.node_id
