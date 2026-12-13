{# 写真の画像の一覧。pipelines/ckan.py が画像の ZIP から取り出して data/photo_asset.parquet に書く。 #}

select *
from read_parquet('data/photo_asset.parquet')
