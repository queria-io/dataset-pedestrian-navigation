{# 写真の画像の一覧に型を付ける。 #}

select
    cast(area_id as varchar) as area_id,
    cast(image_path as varchar) as image_path,
    cast(asset_sha256 as varchar) as asset_sha256
from {{ ref('raw_photo_asset') }}
