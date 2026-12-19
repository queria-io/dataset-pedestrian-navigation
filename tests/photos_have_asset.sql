-- CSV にパスがある全写真を検査する。外部 URL だけの写真は対象外。
select area_id, photo_id, image_path
from {{ ref('photos') }}
where (image_path is not null and asset_sha256 is null)
   or (image_path is null and image_url is null)

union all

-- CSV やパッケージごと消えると、上の検査には行が渡らない。
select expected.area_id, null, null
from (values ('facility_ikeda'), ('facility_toyonaka')) as expected(area_id)
where not exists (
    select 1 from {{ ref('photos') }} p
    where p.area_id = expected.area_id and p.image_path is not null
)
