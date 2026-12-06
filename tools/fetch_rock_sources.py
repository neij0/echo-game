"""Downloads the scanned rocks the Ocean rock kit is built from (Poly Haven,
CC0) into a cache folder outside the repository. Only the geometry is
fetched (the .gltf and its .bin): the kit carries no textures, the ocean rock
shader paints every piece in world space.

  python tools/fetch_rock_sources.py [cache folder] [manifest]

Default cache folder: .cache/rock_sources (git-ignored). Files already there
with the right md5 are kept, so a second run downloads nothing. It prints the
credits of every asset (author, licence, date) for the licence files.

Poly Haven assets are CC0 1.0. The API is public and needs no key:
https://api.polyhaven.com
"""

import hashlib
import json
import os
import sys
import urllib.request

API = "https://api.polyhaven.com"
RESOLUTION = "1k"  # only the .gltf and .bin are taken, so this picks the smallest set
MANIFEST = os.path.join("tools", "blender", "ocean_rock_sources.json")
CACHE = os.path.join(".cache", "rock_sources")
AGENT = "echo-game-asset-fetcher"


def get_json(url: str) -> dict:
    request = urllib.request.Request(url, headers={"User-Agent": AGENT})
    with urllib.request.urlopen(request, timeout=60) as answer:
        return json.loads(answer.read().decode("utf-8"))


def md5_of(path: str) -> str:
    digest = hashlib.md5()
    with open(path, "rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def download(url: str, path: str, md5: str) -> bool:
    """Downloads unless the file is already there with the right md5."""
    if os.path.exists(path) and (not md5 or md5_of(path) == md5):
        return False
    os.makedirs(os.path.dirname(path), exist_ok=True)
    request = urllib.request.Request(url, headers={"User-Agent": AGENT})
    with urllib.request.urlopen(request, timeout=600) as answer, open(path, "wb") as out:
        while True:
            block = answer.read(1 << 20)
            if not block:
                break
            out.write(block)
    if md5 and md5_of(path) != md5:
        raise SystemExit("FETCH: %s does not match its md5" % path)
    return True


def main() -> None:
    cache = sys.argv[1] if len(sys.argv) > 1 else CACHE
    manifest_path = sys.argv[2] if len(sys.argv) > 2 else MANIFEST
    with open(manifest_path, "r", encoding="utf-8") as handle:
        manifest = json.load(handle)
    credits = {}
    for asset in manifest["assets"]:
        info = get_json("%s/info/%s" % (API, asset))
        files = get_json("%s/files/%s" % (API, asset))
        entry = files["gltf"][RESOLUTION]["gltf"]
        folder = os.path.join(cache, asset)
        wanted = {os.path.basename(entry["url"]): (entry["url"], entry["md5"])}
        for name, part in entry["include"].items():
            if name.endswith(".bin"):  # textures are not used by the kit
                wanted[name] = (part["url"], part["md5"])
        new = 0
        for name, (url, md5) in wanted.items():
            new += int(download(url, os.path.join(folder, name), md5))
        credits[asset] = {
            "name": info.get("name", asset),
            "authors": info.get("authors", {}),
            "polycount": info.get("polycount", 0),
            "page": "https://polyhaven.com/a/%s" % asset,
        }
        print("%-26s %d file(s), %d new, %d triangles in the scan, by %s" % (
            asset, len(wanted), new, info.get("polycount", 0), ", ".join(credits[asset]["authors"])))
    with open(os.path.join(cache, "credits.json"), "w", encoding="utf-8") as handle:
        json.dump(credits, handle, indent=1)
    print("FETCH done ->", os.path.abspath(cache))


main()
