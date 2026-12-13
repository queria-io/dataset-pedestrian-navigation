{# ノードに型を付け、列名を付け替える。接続リンクの列（link1_id…）は links の start_node_id・end_node_id から分かるので取らない。 #}

select
    regexp_extract(filename, 'data/([^/]+)/', 1) as area_id,
    nullif(trim("node_id"), '') as node_id,
    try_cast(nullif(trim("lat"), '') as double) as latitude,
    try_cast(nullif(trim("lon"), '') as double) as longitude,
    try_cast(nullif(trim("floor"), '') as double) as floor,
    try_cast(nullif(trim("elevation"), '') as double) as elevation_m,
    try_cast(try_cast(nullif(trim("in_out"), '') as double) as integer) as indoor_outdoor_code
from {{ ref('raw_node') }}
