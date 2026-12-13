{# 型を付け、列名を付け替える。 #}

select
    regexp_extract(filename, 'data/([^/]+)/', 1) as area_id,
    nullif(trim("imageId"), '') as photo_id,
    nullif(trim("facilId"), '') as facility_id,
    nullif(trim("equipId"), '') as equipment_id,
    nullif(trim("imagePath"), '') as image_path,
    nullif(trim("imageFilename"), '') as image_filename,
    nullif(trim("imageUrl"), '') as image_url,
    try_cast(nullif(trim("photoDate"), '') as date) as photo_date,
    try_cast(nullif(trim("createdAt"), '') as timestamp) as created_at,
    try_cast(nullif(trim("updatedAt"), '') as timestamp) as updated_at,
    try_cast(nullif(trim("deletedAt"), '') as timestamp) as deleted_at
from {{ ref('raw_photo') }}
