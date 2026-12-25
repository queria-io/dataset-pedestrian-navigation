{# 取得したファイル。1 行が 1 ファイル。 #}

select area_id, role, file, source_url, page_url, sha256, bytes, media_type, retrieved_at, etag, last_modified
from {{ ref('stg_facilities_source_file') }}
order by area_id, role, file
