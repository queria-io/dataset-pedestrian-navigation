{# 取得したファイルの記録に型を付ける。この schema の地域（facility_）のものだけ。 #}

select
    cast(area_id as varchar) as area_id,
    cast(role as varchar) as role,
    cast(file as varchar) as file,
    cast(url as varchar) as source_url,
    cast(page_url as varchar) as page_url,
    cast(sha256 as varchar) as sha256,
    cast(bytes as bigint) as bytes,
    cast(media_type as varchar) as media_type,
    cast(retrieved_at as timestamptz) as retrieved_at,
    cast(etag as varchar) as etag,
    cast(last_modified as varchar) as last_modified
from {{ ref('raw_facilities_source_file') }}
where area_id like 'facility\_%' escape '\'
