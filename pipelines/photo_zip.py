"""ほこナビの画像配布サーバーで証明書の更新を待つ間の取得処理。"""

import hashlib
import logging
import ssl
from datetime import datetime, timezone
from pathlib import Path
from urllib.error import URLError

import urllib3

from shared.fetch import fetch_file, replacing

HOST = "ckan-resource.hokonavi.go.jp"
# 2026-03-19 の配布時点でホスト名と証明書チェーンを照合したリーフ証明書の SHA-256。
CERT_SHA256 = "78ce3d412631ab8d4eec54cdf2df9a072c7d0cf75bee2f89e11baab22a8edeca"
ZIP_SHA256 = {
    f"https://{HOST}/facility_ikeda_image1.zip": "ffa099eab25947c926143851533b7ffe7c93bd4f4f66005f5f01e76964331ea2",
    f"https://{HOST}/facility_ikeda_image2.zip": "c4fe734166b832c1432194b5d3775af6d0cdf9b67d4ecf8b8ed06ec762039061",
    f"https://{HOST}/facility_ikeda_image3.zip": "ed352285a94a02f821180b4ed4ef60790f51824d341519545db17802d95b91d9",
    f"https://{HOST}/facility_toyonaka_image.zip": "438677d462e4f500aba07227d6e8e05b0c772b153130518322e6b93526e06b81",
}


def fetch_photo_zip(url: str, path: Path, *, previous: dict | None, user_agent: str) -> dict:
    options = dict(previous=previous, user_agent=user_agent, timeout=180)
    if url not in ZIP_SHA256:
        return fetch_file(url, path, **options)
    try:
        return fetch_file(url, path, retries=0, **options)
    except URLError as error:
        # X509_V_ERR_CERT_HAS_EXPIRED。別の検証エラーでは取得を中止する。
        if isinstance(error.reason, ssl.SSLCertVerificationError):
            if error.reason.verify_code != 10:
                raise
        else:
            return fetch_file(url, path, **options)

    logging.getLogger("pipelines").warning("%s: 証明書の期限切れ。証明書と ZIP の SHA-256 を照合します", url)
    expected = ZIP_SHA256[url]
    if previous and previous.get("sha256") == expected and path.is_file():
        with path.open("rb") as source:
            if hashlib.file_digest(source, "sha256").hexdigest() == expected:
                return previous

    # この接続だけ、CA による有効期間検証の代わりに TLS 接続時に証明書そのものを照合する。
    with urllib3.HTTPSConnectionPool(
        HOST, cert_reqs=ssl.CERT_NONE, assert_fingerprint=CERT_SHA256, timeout=180
    ) as pool:
        with pool.request(
            "GET", url, headers={"User-Agent": user_agent}, redirect=False, preload_content=False
        ) as response:
            if response.status != 200:
                raise OSError(f"{url}: HTTP {response.status}")
            digest = hashlib.sha256()
            with replacing(path) as partial:
                with partial.open("wb") as out:
                    for block in response.stream(1 << 20):
                        digest.update(block)
                        out.write(block)
                    size = out.tell()
                if digest.hexdigest() != expected:
                    raise ValueError(f"{url}: ZIP の SHA-256 が配布時の記録と一致しません")
            return {
                "url": url,
                "sha256": expected,
                "bytes": size,
                "media_type": "application/zip",
                "retrieved_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
                "etag": response.headers.get("ETag"),
                "last_modified": response.headers.get("Last-Modified"),
            }
