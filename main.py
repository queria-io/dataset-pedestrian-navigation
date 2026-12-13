"""歩行空間ナビゲーションデータプラットフォームのオープンデータのパイプライン。

1. ckan: 歩行空間ネットワークデータとバリアフリー施設データを取得する
2. dbt: dbt ビルド
"""

import logging

from dbt.cli.main import dbtRunner

from pipelines.ckan import download_all

logging.basicConfig(level=logging.INFO, format="%(message)s")
logger = logging.getLogger("pipelines")


def dbt_build():
    dbt = dbtRunner()
    for command in (["deps"], ["build"], ["docs", "generate"]):
        result = dbt.invoke(command)
        if not result.success:
            raise SystemExit(f"dbt {' '.join(command)} failed")


def main():
    logger.info("1/2: ckan (歩行空間ネットワーク・バリアフリー施設)")
    logger.info("%d パッケージ", download_all())

    logger.info("2/2: dbt build")
    dbt_build()


if __name__ == "__main__":
    main()
