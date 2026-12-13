{# バリアフリー施設データの photo.csv を、原典の列と文字列のまま読む。 #}

select *
from read_csv('data/facility_*/csv/photo.csv', header = true, all_varchar = true, union_by_name = true, filename = true)
