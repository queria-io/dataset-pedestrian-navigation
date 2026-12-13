{# 歩行空間ネットワークデータのノード。pipelines/ckan.py が取得した node.csv を、原典の列と文字列のまま読む。link1_id 以降の接続リンクの列は数が地域ごとに違う。 #}

select *
from read_csv('data/nwd_*/node.csv', header = true, all_varchar = true, union_by_name = true, filename = true)
