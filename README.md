# 歩行空間ナビゲーション（歩行空間ネットワーク・バリアフリー施設）

国土交通省の歩行空間ナビゲーションデータプラットフォーム（ほこナビ）のオープンデータサイトで公開されている、歩行空間ネットワークデータとバリアフリー施設データを、SQL で集計・地図表示できるテーブルにしたデータセットです。

- 歩行空間ネットワーク（`network` スキーマ）: 駅周辺や市街地の歩行者の通り道を、ノード（交差点・出入口など）とリンク（歩道・横断歩道・階段・エレベーターなど）で表したデータです。リンクごとに幅員・縦断勾配・段差・信号・視覚障害者誘導用ブロックなどの属性があります。28 地域、リンク 52,169 本、ノード 46,437 個
- バリアフリー施設（`facilities` スキーマ）: 大阪府池田市・大阪府豊中市・東京都の施設と、施設にあるバリアフリートイレ・エレベーター・出入口・駐車場・授乳室の情報です。施設 5,959 件

## 出典と利用条件

[ほこナビ オープンデータサイト](https://ckan.hokonavi.go.jp/)のカタログのうち、名前が `nwd_` と `facility_` で始まるパッケージを取り込んでいます。

- [公共データ利用規約（第1.0版）](https://www.hokonavi.go.jp/terms/)（PDL1.0）で提供されています。クリエイティブ・コモンズ・ライセンスの表示 4.0 国際（CC BY 4.0）と互換性があります
- 使うときは出典を書き、加工したことを明記してください。例: 「歩行空間ナビゲーションデータプラットフォーム オープンデータサイト」（国土交通省）（https://ckan.hokonavi.go.jp/）を加工して作成
- 提供情報の最新性・正確性・完全性は保証されません
- データの仕様は国土交通省の[歩行空間ネットワークデータ整備仕様（2024年7月）](https://www.mlit.go.jp/sogoseisaku/soukou/sogoseisaku_soukou_tk_000056.html)と、同じページのバリアフリー施設等データ整備仕様にあります
- 大江戸線の駅のデータ（名前に `oedo` を含むパッケージ）は期間限定の公開なので取り込んでいません
- 施設の写真は、池田市・豊中市の画像を FDL のアセットとして取り込み、`facilities.photos.asset_sha256` から取得できます。東京都の写真は画像を取り込まず、`facilities.photos.image_url` に配布元の URL があります

加工の内容:

- 列名を仕様の略称から英語の名前に付け替えています。仕様の列名は各列の説明に書いてあります
- 1（有）・2（無）のコードは true・false にしています。そのほかのコードは仕様の数値のままで、意味は各列の説明にあります
- 歩行空間ネットワークのリンクの形は、起点と終点のノードの位置を結んだ線です。ランク（`rank`）は、幅員・縦断勾配・段差の 3 つの列に分けています
- 東京都の施設属性（男女別のトイレの設備）は `facilities.facilities` の列にまとめています
- 値そのものは変更していません

## テーブル

| テーブル | 内容 |
| --- | --- |
| `network.areas` | 1 行が 1 つの地域（カタログの 1 パッケージ）。名称・データの最終更新日・範囲 |
| `network.links` | 1 行が 1 地域の 1 リンク。属性と線の形 |
| `network.nodes` | 1 行が 1 地域の 1 ノード。位置・階層・標高 |
| `network.source_files` | 取得した CSV |
| `facilities.areas` | 1 行が 1 つの自治体のデータ |
| `facilities.facilities` | 1 行が 1 施設。設備の有無 |
| `facilities.toilets` | バリアフリートイレ |
| `facilities.elevators` | バリアフリー対応エレベーター |
| `facilities.entrances` | 出入口 |
| `facilities.parking_spaces` | 車椅子使用者用駐車施設 |
| `facilities.nursing_rooms` | 授乳室・おむつ交換の施設 |
| `facilities.photos` | 写真の一覧 |
| `facilities.hours` | 利用時間（東京都のトイレ） |
| `facilities.source_files` | 取得した ZIP |

各行の `source_url` は取り込んだファイルの URL、`source_sha256` は `source_files.sha256` を指します。

## 使い方

車椅子で通りにくい（幅員・縦断勾配・段差のどれかのランクが C か Z）リンクの割合を地域ごとに数えます。

```sql
SELECT area_id,
       count(*) AS links,
       round(100.0 * count(*) FILTER (
         WHERE 'C' IN (width_rank, slope_rank, level_difference_rank)
            OR 'Z' IN (width_rank, slope_rank, level_difference_rank)) / count(*), 1) AS hard_percent
FROM pedestrian_navigation.network.links
GROUP BY area_id
ORDER BY hard_percent DESC;
```

## 収録範囲の注意

- 地域が重なる範囲（東京駅周辺と千代田区・中央区、渋谷・新宿周辺と千駄ヶ谷駅・新宿駅・渋谷区南部など）では、同じ `link_id`・`node_id` が複数の地域にあり、属性が違うことがあります。主キーは `area_id` と ID です。重複を除くときは、最新の `source_updated_date`（`network.areas`）の地域を選んでください
- 経路の通れるかどうかは、リンクごとのランクと属性で決まります。ランクが X や属性が 99 のリンクは、調査されていません
- 歩行空間ネットワークは、整備された地域だけです。全国の歩道を網羅してはいません

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
