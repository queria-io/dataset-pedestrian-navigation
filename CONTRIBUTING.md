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
uv run python -m pytest -q tests_py                    # 写真の取得と欠落検知を確認
uv run python -c "import main; main.download_all()"   # data/ に取得
uv run dbt build --profiles-dir ci                      # テーブルを作り、tests/ を流す
uv run --no-project --with pyyaml --with jsonschema python shared/scripts/check_fdl.py .
```

列の名前と説明は `models/*/mart/*.fdl.yml` にあります。仕様の列名との対応は各列の説明に書きます。

画像 ZIP を取得できない場合や、CSV の `image_path` に対応する画像がない場合はビルドが失敗します。外部 URL だけの写真は対象外です。

池田市と豊中市の画像 ZIP 4 本は、配布元の証明書が期限切れの場合に限り、`pipelines/photo_zip.py` で証明書と ZIP の SHA-256 を照合します。どちらかが変わると取得を中止します。証明書の更新後は通常の HTTPS で取得できることを確認し、この暫定処理を削除してください。
