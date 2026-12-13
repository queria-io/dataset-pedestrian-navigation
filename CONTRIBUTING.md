# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

## ビルド

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl checkout → python main.py → fdl commit
```

- `pipelines/ckan.py` がカタログ（CKAN の API）から取り込む対象を決めます。名前が `nwd_`（歩行空間ネットワーク）と `facility_`（バリアフリー施設）で始まり、ライセンスが公共データ利用規約（第 1.0 版）のパッケージだけを取ります。名前に `oedo` を含むパッケージは期間限定の公開なので取りません
- ライセンスが違うパッケージが `nwd_`・`facility_` で現れたときは、取り込まずにビルドを止めます
- 新しい種類のパッケージ（名前の接頭辞が違うもの）は無視されます。取り込むときは `kind_of` と `wanted_resources` に足します

## 確認

```bash
uv run python -c "import main; main.download_all()"   # data/ に取得
uv run dbt build --profiles-dir ci                      # テーブルを作り、tests/ を流す
uv run --with tabledoc==0.10.0 tabledoc validate --strict
```

列の名前と説明は `models/*/mart/*.tabledoc.yml` にあります。仕様の列名との対応は各列の説明に書きます。
- 写真の画像の ZIP は別のホスト（ckan-resource.hokonavi.go.jp）にある。そのホストに届かないときは警告を出して画像だけ取り込まず、ほかのテーブルは作る。画像がある地域で、`image_path` が ZIP の中に無い写真があると `tests/photos_have_asset.sql` が失敗する
