{# カタログのパッケージの情報。pipelines/ckan.py が data/area.parquet に書く。 #}

select *
from read_parquet('data/area.parquet')
