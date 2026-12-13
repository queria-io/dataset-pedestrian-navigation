-- 画像のパスがあるのに、画像の ZIP の中に見つからなかった写真
select area_id, photo_id, image_path
from {{ ref('photos') }}
where image_path is not null and asset_sha256 is null
