import hashlib
import ssl
import zipfile
from pathlib import Path
from unittest.mock import MagicMock
from urllib.error import URLError

import duckdb
import pytest
from jinja2 import Template

from pipelines import ckan, photo_zip


def package(monkeypatch, *names):
    metadata = {
        "license_id": ckan.LICENSE_ID,
        "title": "施設",
        "resources": [{"url": f"https://example.org/{name}"} for name in names],
    }
    monkeypatch.setattr(ckan, "api", lambda *args, **kwargs: metadata)


def test_paths_and_split_archives(tmp_path, monkeypatch):
    package(monkeypatch, "image1.zip", "image2.zip")

    def download(url, path, **kwargs):
        with zipfile.ZipFile(path, "w") as archive:
            archive.writestr("ikeda_bf-facility/images/1/image.jpg", b"a")
            archive.writestr("__MACOSX/images/1/._image.jpg", b"extra")
            if path.name == "image2.zip":
                archive.writestr("images/2/image.jpg", b"b")
        return {"url": url}

    monkeypatch.setattr(ckan, "fetch_photo_zip", download)
    _, sources, images = ckan.download_package("facility_ikeda", {}, tmp_path)
    assert len(sources) == 2
    assert [row["image_path"] for row in images] == ["images/1/image.jpg", "images/2/image.jpg"]
    for row, data in zip(images, [b"a", b"b"], strict=True):
        assert row["asset_sha256"] == hashlib.sha256(data).hexdigest()
        assert (tmp_path / "assets" / f"{row['asset_sha256']}.jpg").read_bytes() == data


@pytest.mark.parametrize("failure", ["download", "empty", "conflict"])
def test_incomplete_package_fails(tmp_path, monkeypatch, failure):
    package(monkeypatch, "image.zip")

    def download(url, path, **kwargs):
        if failure == "download":
            raise OSError("download failed")
        with zipfile.ZipFile(path, "w") as archive:
            if failure == "conflict":
                archive.writestr("a/images/1.jpg", b"a")
                archive.writestr("b/images/1.jpg", b"b")
        return {"url": url}

    monkeypatch.setattr(ckan, "fetch_photo_zip", download)
    with pytest.raises(OSError if failure == "download" else ValueError):
        ckan.download_package("facility_toyonaka", {}, tmp_path)


@pytest.fixture
def expired(monkeypatch):
    error = ssl.SSLCertVerificationError()
    error.verify_code = 10
    monkeypatch.setattr(photo_zip, "fetch_file", MagicMock(side_effect=URLError(error)))
    pool = MagicMock()
    monkeypatch.setattr(photo_zip.urllib3, "HTTPSConnectionPool", pool)
    return error, pool


URL = f"https://{photo_zip.HOST}/facility_toyonaka_image.zip"


@pytest.mark.parametrize("url,code", [(URL, 62), (URL + ".other", 10)])
def test_only_known_expired_sources(tmp_path, expired, url, code):
    error, pool = expired
    error.verify_code = code
    with pytest.raises(URLError):
        photo_zip.fetch_photo_zip(url, tmp_path / "image.zip", previous=None, user_agent="test")
    pool.assert_not_called()


def test_pinned_download(tmp_path, monkeypatch, expired):
    _, pool = expired
    request = pool.return_value.__enter__.return_value.request
    response = request.return_value.__enter__.return_value
    response.status = 200
    response.stream.return_value = [b"zip"]
    path = tmp_path / "image.zip"
    path.write_bytes(b"original")
    with pytest.raises(ValueError, match="SHA-256"):
        photo_zip.fetch_photo_zip(URL, path, previous=None, user_agent="test")
    assert path.read_bytes() == b"original"
    assert pool.call_args.kwargs["assert_fingerprint"] == photo_zip.CERT_SHA256
    assert request.call_args.kwargs["redirect"] is False
    monkeypatch.setitem(photo_zip.ZIP_SHA256, URL, hashlib.sha256(b"zip").hexdigest())
    record = photo_zip.fetch_photo_zip(URL, path, previous=None, user_agent="test")
    assert path.read_bytes() == b"zip"
    assert record["bytes"] == 3
    pool.reset_mock()
    assert photo_zip.fetch_photo_zip(URL, path, previous=record, user_agent="test") == record
    pool.assert_not_called()


def test_missing_city_and_partial_loss():
    sql = Template(Path("tests/photos_have_asset.sql").read_text()).render(ref=lambda name: name)
    with duckdb.connect() as db:
        db.execute("""create table photos as select * from (values
            ('facility_ikeda', 1, 'images/1.jpg', null, null),
            ('facility_toyonaka', 2, 'images/2.jpg', null, null),
            ('facility_toyonaka', 3, 'images/3.jpg', 'digest', null),
            ('facility_tokyo', 4, null, null, 'https://example.org/image.jpg')
        ) as t(area_id, photo_id, image_path, asset_sha256, image_url)""")
        assert sorted(row[1] for row in db.execute(sql).fetchall()) == [1, 2]
        db.execute("update photos set asset_sha256 = 'digest' where image_path is not null")
        assert not db.execute(sql).fetchall()
        db.execute("delete from photos where area_id = 'facility_ikeda'")
        assert db.execute(sql).fetchall() == [("facility_ikeda", None, None)]


def test_renewed_certificate_uses_normal_download(monkeypatch, tmp_path):
    normal = MagicMock(return_value={"sha256": "new-version"})
    monkeypatch.setattr(photo_zip, "fetch_file", normal)
    monkeypatch.setattr(photo_zip.urllib3, "HTTPSConnectionPool", MagicMock(side_effect=AssertionError))
    result = photo_zip.fetch_photo_zip(URL, tmp_path / "image.zip", previous=None, user_agent="test")
    assert result == normal.return_value
