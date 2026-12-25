-- 写真の ZIP は 1 つの地域に複数ある
select area_id, role, file from {{ ref('facilities_source_files') }} group by all having count(*) > 1
