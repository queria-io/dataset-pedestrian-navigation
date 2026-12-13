{# 歩行空間ネットワークの地域。1 行がカタログの 1 パッケージ。extent はその地域のノードを囲む四角形。 #}

with extent as (
    select area_id, st_envelope(st_collect(list(geometry))) as extent
    from {{ ref('nodes') }}
    group by area_id
)

select
    a.area_id,
    a.title,
    a.description,
    a.source_updated_date,
    a.page_url,
    'JP-PDL-1.0' as license,
    a.metadata_modified_at,
    e.extent
from {{ ref('stg_area') }} a
left join extent e using (area_id)
order by a.area_id
