{# バリアフリー施設データの facility.csv。pipelines/ckan.py が ZIP から取り出した CSV を、原典の列と文字列のまま読む。 #}

select *
from read_csv('data/facility_*/csv/facility.csv', header = true, all_varchar = true, union_by_name = true, filename = true)
