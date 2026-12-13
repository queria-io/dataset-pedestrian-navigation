{# 取得したファイルの記録。pipelines/ckan.py が data/source_file.parquet に書く。 #}

select *
from read_parquet('data/source_file.parquet')
