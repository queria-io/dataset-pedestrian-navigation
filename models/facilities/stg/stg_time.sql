{# 型を付け、列名を付け替える。 #}

select
    regexp_extract(filename, 'data/([^/]+)/', 1) as area_id,
    nullif(trim("hoursId"), '') as hours_id,
    nullif(trim("facilId"), '') as facility_id,
    nullif(trim("equipId"), '') as equipment_id,
    nullif(trim("from"), '') as valid_from,
    nullif(trim("through"), '') as valid_through,
    nullif(trim("hours"), '') as hours,
    nullif(trim("note"), '') as note,
    try_cast(nullif(trim("createdAt"), '') as timestamp) as created_at,
    try_cast(nullif(trim("updatedAt"), '') as timestamp) as updated_at,
    try_cast(nullif(trim("deletedAt"), '') as timestamp) as deleted_at
from {{ ref('raw_time') }}
