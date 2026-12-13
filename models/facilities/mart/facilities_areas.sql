{# バリアフリー施設データの地域。1 行がカタログの 1 パッケージ（自治体ごと）。 #}

select
    a.area_id,
    a.title,
    a.description,
    a.source_updated_date,
    a.page_url,
    'JP-PDL-1.0' as license,
    a.metadata_modified_at
from {{ ref('stg_facilities_area') }} a
order by a.area_id
