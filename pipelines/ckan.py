"""歩行空間ナビゲーションデータプラットフォームのカタログ（CKAN）から、歩行空間ネットワークデータと
バリアフリー施設データを取得する。

- 取るのは公共データ利用規約（第 1.0 版）で公開されている nwd_*（歩行空間ネットワーク）と
  facility_*（バリアフリー施設）。大江戸線の駅のデータ（名前に oedo を含む）は期間限定の公開なので取らない
- nwd_*: link.csv と node.csv をそのまま data/<パッケージ名>/ に置く
- facility_*: ZIP を取得し、中の CSV を UTF-8 にして data/<パッケージ名>/csv/ に置く。
  写真の画像だけの ZIP（名前に image を含む）は、中の画像を data/assets/<sha256>.<拡張子> に置き、
  画像のパスと sha256 の対応を data/photo_asset.parquet に書く（FDL のアセットとして公開する）
- 取得したファイルの記録を data/source_file.parquet、パッケージの情報を data/area.parquet に書く

値の加工は dbt の stg と mart で行う。

データソース: 国土交通省 歩行空間ナビゲーションデータプラットフォーム オープンデータサイト
https://ckan.hokonavi.go.jp/
"""

import csv
import hashlib
import io
import json
import logging
import re
import zipfile
from pathlib import Path

import duckdb

from pipelines.photo_zip import fetch_photo_zip
from shared.fetch import fetch, fetch_file, replacing

logger = logging.getLogger("pipelines")

BASE = "https://ckan.hokonavi.go.jp"
USER_AGENT = "dataset-pedestrian-navigation (+https://github.com/queria-io/dataset-pedestrian-navigation)"
LICENSE_ID = "pdl-jp-1.0"
OUTPUT_DIR = Path("data")
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".gif", ".webp"}

SOURCE_COLUMNS = {
    "area_id": "VARCHAR",
    "role": "VARCHAR",
    "file": "VARCHAR",
    "url": "VARCHAR",
    "page_url": "VARCHAR",
    "sha256": "VARCHAR",
    "bytes": "BIGINT",
    "media_type": "VARCHAR",
    "retrieved_at": "VARCHAR",
    "etag": "VARCHAR",
    "last_modified": "VARCHAR",
}
PHOTO_ASSET_COLUMNS = {
    "area_id": "VARCHAR",
    "image_path": "VARCHAR",
    "asset_sha256": "VARCHAR",
    "bytes": "BIGINT",
}
AREA_COLUMNS = {
    "area_id": "VARCHAR",
    "kind": "VARCHAR",
    "title": "VARCHAR",
    "notes": "VARCHAR",
    "page_url": "VARCHAR",
    "license_id": "VARCHAR",
    "organization": "VARCHAR",
    "metadata_created": "VARCHAR",
    "metadata_modified": "VARCHAR",
}


def api(action: str, **params: str) -> dict:
    query = "&".join(f"{k}={v}" for k, v in params.items())
    body = fetch(f"{BASE}/api/3/action/{action}?{query}", user_agent=USER_AGENT, timeout=60)
    return json.loads(body)["result"]


def kind_of(name: str) -> str | None:
    """nwd_ は network、facility_ は facility。期間限定の大江戸線のデータと、ほかの名前は None。"""
    if "oedo" in name:
        return None
    return {"nwd": "network", "facility": "facility"}.get(name.split("_", 1)[0])


def wanted_resources(package: dict, kind: str) -> list[tuple[str, dict]]:
    """(役割, リソース) の一覧。network は link・node の CSV、facility は CSV と画像の ZIP。"""
    pairs = [(Path(r["url"]).name, r) for r in package["resources"]]
    if kind == "network":
        return [(Path(name).stem, r) for name, r in pairs if name in ("link.csv", "node.csv")]
    return [
        ("photo_images" if "image" in name else "facility_data", r) for name, r in pairs if name.endswith(".zip")
    ]


def decode(raw: bytes) -> str:
    try:
        return raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        return raw.decode("cp932")


def unique_header(header: list[str]) -> list[str]:
    """同じ名前の列が 2 つあるとき、後ろの列の接頭辞（tf_ など）を直前の列のものにそろえる（tu_ostomat の誤記）。"""
    seen: set[str] = set()
    out: list[str] = []
    for i, name in enumerate(header):
        if name in seen and i > 0:
            name = header[i - 1].split("_", 1)[0] + "_" + name.split("_", 1)[1]
        seen.add(name)
        out.append(name)
    return out


def extract_zip(zip_path: Path, directory: Path) -> list[str]:
    """ZIP の中の CSV を UTF-8 で directory に書き、テーブル名（ファイル名の語幹）を返す。"""
    directory.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(zip_path) as archive:
        members = [m for m in archive.namelist() if m.lower().endswith(".csv")]
        for member in members:
            rows = list(csv.reader(io.StringIO(decode(archive.read(member)))))
            rows[0] = unique_header(rows[0])
            with replacing(directory / Path(member).name) as partial, partial.open("w", newline="", encoding="utf-8") as f:
                csv.writer(f).writerows(rows)
    return [Path(m).stem for m in members]


def extract_images(zip_path: Path, assets_dir: Path, area_id: str) -> list[dict]:
    """ZIP の中の画像を assets_dir/<sha256>.<拡張子> に書き、画像のパスと sha256 の行を返す。"""
    assets_dir.mkdir(parents=True, exist_ok=True)
    rows = []
    with zipfile.ZipFile(zip_path) as archive:
        for info in archive.infolist():
            member = info.filename.replace("\\", "/")
            parts = Path(member).parts
            if info.is_dir() or "__MACOSX" in parts or Path(member).name.startswith("._"):
                continue
            # CSV は images/ から始まり、ZIP にはその上に自治体のフォルダーが付くことがある。
            if "images" in parts:
                member = "/".join(parts[parts.index("images"):])
            suffix = Path(member).suffix.lower()
            if suffix not in IMAGE_SUFFIXES:
                continue
            data = archive.read(info)
            if not data:
                raise ValueError(f"{zip_path}: 空の画像 {member}")
            digest = hashlib.sha256(data).hexdigest()
            target = assets_dir / f"{digest}{suffix}"
            with replacing(target) as partial:
                partial.write_bytes(data)
            rows.append({"area_id": area_id, "image_path": member, "asset_sha256": digest, "bytes": len(data)})
    return rows


def write_parquet(rows: list[dict], columns: dict[str, str], path: Path) -> None:
    lines = path.with_suffix(".jsonl")
    lines.write_text("".join(json.dumps({c: r.get(c) for c in columns}, ensure_ascii=False) + "\n" for r in rows))
    if not rows:
        duckdb.execute(f"COPY (SELECT {', '.join(f'NULL::{t} AS {c}' for c, t in columns.items())} WHERE false) TO '{path}'")
        lines.unlink()
        return
    spec = json.dumps(columns)
    duckdb.execute(
        f"COPY (SELECT * FROM read_json('{lines}', format = 'newline_delimited', columns = {spec.replace(chr(34), chr(39))})) TO '{path}'"
    )
    lines.unlink()


def previous_rows(path: Path) -> dict[str, dict]:
    if not path.exists():
        return {}
    cursor = duckdb.execute(f"SELECT * FROM read_parquet('{path}')")
    names = [d[0] for d in cursor.description]
    return {row["url"]: row for row in (dict(zip(names, values)) for values in cursor.fetchall())}


def download_package(name: str, previous: dict[str, dict], output_dir: Path) -> tuple[dict, list[dict], list[dict]]:
    package = api("package_show", id=name)
    kind = kind_of(name)
    license_id = package.get("license_id")
    if license_id != LICENSE_ID:
        raise SystemExit(f"{name}: ライセンスが {license_id!r}（{LICENSE_ID} 以外は取り込まない）")
    page_url = f"{BASE}/dataset/{name}"
    directory = output_dir / name
    directory.mkdir(parents=True, exist_ok=True)
    resources = wanted_resources(package, kind)
    if not resources:
        raise SystemExit(f"{name}: 取り込む資源が見つからない")
    sources, images = [], {}
    for role, resource in resources:
        url = resource["url"]
        path = directory / Path(url).name
        if role == "photo_images":
            record = fetch_photo_zip(url, path, previous=previous.get(url), user_agent=USER_AGENT)
        else:
            record = fetch_file(url, path, previous=previous.get(url), user_agent=USER_AGENT, timeout=180)
        if role == "facility_data":
            extract_zip(path, directory / "csv")
        if role == "photo_images":
            photos = extract_images(path, output_dir / "assets", name)
            if not photos:
                raise ValueError(f"{url}: ZIP に画像がありません")
            for photo in photos:
                key = photo["image_path"]
                if images.setdefault(key, photo) != photo:
                    raise ValueError(f"{name}: 同じパスに異なる画像があります: {key}")
        sources.append({"area_id": name, "role": role, "file": path.name, "page_url": page_url, **record})
    area = {
        "area_id": name,
        "kind": kind,
        "title": package["title"],
        "notes": package.get("notes"),
        "page_url": page_url,
        "license_id": license_id,
        "organization": (package.get("organization") or {}).get("title"),
        "metadata_created": package.get("metadata_created"),
        "metadata_modified": package.get("metadata_modified"),
    }
    return area, sources, list(images.values())


def download_all(output_dir: Path = OUTPUT_DIR) -> int:
    output_dir.mkdir(parents=True, exist_ok=True)
    previous = previous_rows(output_dir / "source_file.parquet")
    names = [n for n in api("package_list") if kind_of(n)]
    if not names:
        raise SystemExit("取り込む対象のパッケージが 1 つも無い（カタログの形が変わった？）")
    results = []
    for name in names:
        logger.info("%s", name)
        results.append(download_package(name, previous, output_dir))
    write_parquet([a for a, _, _ in results], AREA_COLUMNS, output_dir / "area.parquet")
    write_parquet([s for _, ss, _ in results for s in ss], SOURCE_COLUMNS, output_dir / "source_file.parquet")
    write_parquet([i for _, _, ims in results for i in ims], PHOTO_ASSET_COLUMNS, output_dir / "photo_asset.parquet")
    return len(names)
