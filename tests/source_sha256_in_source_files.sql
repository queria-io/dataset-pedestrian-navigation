-- 取得元のファイルの記録に無い source_sha256
select 'links' as table_name, area_id from {{ ref('links') }} where source_sha256 not in (select sha256 from {{ ref('network_source_files') }})
union all
select 'nodes', area_id from {{ ref('nodes') }} where source_sha256 not in (select sha256 from {{ ref('network_source_files') }})
union all
select 'facilities', area_id from {{ ref('facilities') }} where source_sha256 not in (select sha256 from {{ ref('facilities_source_files') }})
