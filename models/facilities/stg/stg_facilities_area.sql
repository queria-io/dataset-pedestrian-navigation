{# カタログのパッケージの情報に型を付ける。 #}

select
    cast(area_id as varchar) as area_id,
    cast(kind as varchar) as kind,
    cast(title as varchar) as title,
    cast(notes as varchar) as description,
    cast(page_url as varchar) as page_url,
    cast(license_id as varchar) as license_id,
    try_strptime(regexp_extract(notes, '最終更新日[:：]\s*([0-9]{4}/[0-9]{1,2}/[0-9]{1,2})', 1), '%Y/%m/%d')::date as source_updated_date,
    cast(metadata_modified as timestamp) as metadata_modified_at
from {{ ref('raw_facilities_area') }}
where kind = 'facility'
