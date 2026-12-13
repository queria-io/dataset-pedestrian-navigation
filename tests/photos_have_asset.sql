-- 画像の ZIP を取り込んだ地域で、画像のパスがあるのに ZIP の中に見つからなかった写真
select area_id, photo_id, image_path
from {{ ref('photos') }}
where image_path is not null
  and asset_sha256 is null
  and area_id in (select area_id from {{ ref('stg_photo_asset') }})
