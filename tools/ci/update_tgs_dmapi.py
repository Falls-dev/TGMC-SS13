#!/usr/bin/env python3
"""Install the published tgstation-server DMAPI source archive for a reviewable update."""

import hashlib
import io
import json
from pathlib import Path, PurePosixPath
import shutil
import stat
import tempfile
from urllib.parse import quote
from urllib.request import Request, urlopen
import zipfile

RELEASES_URL = "https://api.github.com/repos/tgstation/tgstation-server/releases?per_page=100"
DOWNLOAD_ROOT = "https://github.com/tgstation/tgstation-server/releases/download/"
MAX_DOWNLOAD = 10 * 1024 * 1024
MAX_EXTRACTED = 50 * 1024 * 1024


def fetch(url, limit):
    request = Request(url, headers={"User-Agent": "TGMC-DMAPI-Updater"})
    with urlopen(request, timeout=30) as response:
        data = response.read(limit + 1)
    if len(data) > limit:
        raise ValueError("Download exceeds size limit")
    return data


def download_release():
    releases = json.loads(fetch(RELEASES_URL, MAX_DOWNLOAD))
    release = next(item for item in releases if item["tag_name"].startswith("dmapi"))
    asset = next(item for item in release["assets"] if item["name"] == "DMAPI.zip")
    expected_url = DOWNLOAD_ROOT + quote(release["tag_name"], safe="") + "/DMAPI.zip"
    if asset["browser_download_url"] != expected_url or asset["size"] > MAX_DOWNLOAD:
        raise ValueError("Unexpected DMAPI release asset")
    data = fetch(expected_url, MAX_DOWNLOAD)
    if len(data) != asset["size"]:
        raise ValueError("DMAPI asset size mismatch")
    digest = asset.get("digest")
    if digest and digest != "sha256:" + hashlib.sha256(data).hexdigest():
        raise ValueError("DMAPI asset digest mismatch")
    print(f"Downloaded {release['tag_name']}")
    return data


def extract_dmapi(data, staging):
    seen = set()
    extracted_size = 0
    staging = Path(staging)
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        for entry in archive.infolist():
            name = entry.filename.rstrip("/")
            path = PurePosixPath(name)
            if (
                not name or path.is_absolute() or "\\" in name or ":" in name
                or any(part in ("", ".", "..") for part in name.split("/"))
                or (name != "tgs.dm" and path.parts[0] != "tgs")
                or stat.S_ISLNK(entry.external_attr >> 16)
                or name.casefold() in seen
            ):
                raise ValueError(f"Invalid DMAPI archive entry: {name!r}")
            seen.add(name.casefold())
            if entry.is_dir():
                if name == "tgs.dm":
                    raise ValueError("DMAPI header must be a file")
                (staging / path).mkdir(parents=True, exist_ok=True)
                continue
            if name == "tgs":
                raise ValueError("Invalid library root")
            extracted_size += entry.file_size
            if extracted_size > MAX_EXTRACTED:
                raise ValueError("DMAPI archive exceeds extracted size limit")
            target = staging / path
            target.parent.mkdir(parents=True, exist_ok=True)
            with archive.open(entry) as source, target.open("xb") as output:
                shutil.copyfileobj(source, output)
    if not (staging / "tgs.dm").is_file() or not (staging / "tgs/includes.dm").is_file():
        raise ValueError("DMAPI archive does not contain the expected header and library")


def install(data, repository):
    with tempfile.TemporaryDirectory() as directory:
        staging = Path(directory)
        extract_dmapi(data, staging)
        header = repository / "code/__DEFINES/tgs.dm"
        library = repository / "code/modules/tgs"
        if header.is_symlink() or library.is_symlink():
            raise ValueError("Unexpected symbolic link in DMAPI destination")
        shutil.copyfile(staging / "tgs.dm", header)
        shutil.rmtree(library)
        shutil.copytree(staging / "tgs", library)


if __name__ == "__main__":
    install(download_release(), Path(__file__).resolve().parents[2])
