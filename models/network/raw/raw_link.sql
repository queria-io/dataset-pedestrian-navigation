{# 歩行空間ネットワークデータのリンク。pipelines/ckan.py が取得した link.csv を、原典の列と文字列のまま読む。 #}

select *
from read_csv('data/nwd_*/link.csv', header = true, all_varchar = true, union_by_name = true, filename = true)
