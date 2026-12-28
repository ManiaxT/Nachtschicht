#!/usr/bin/env python3
"""Download the pinned CC0 Poly Haven maps. No API key, Blender or editor required."""
import hashlib
import json
from pathlib import Path
import sys
import time
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "Nachtschicht" / "town_pbr"
LOCK = Path(__file__).with_name("town_assets.json")
SETS = {
    "asphalt": "asphalt_02", "siding": "weathered_plank_siding",
    "brick": "brick_wall_005", "roof": "grey_roof_01",
    "plaster": "grey_plaster", "desert": "dry_ground_01",
    "oak": "oak_wood_planks", "concrete": "brushed_concrete",
    "steel": "metal_plate", "timber": "weathered_brown_planks",
}
MAPS = {"albedo": "Diffuse", "normal": "nor_gl", "orm": "arm"}


def get(url):
    for attempt in range(3):
        try:
            with urlopen(Request(url, headers={"User-Agent": "NachtschichtAssets/1.0"}), timeout=30) as response:
                return response.read(8 * 1024 * 1024)
        except OSError:
            if attempt == 2:
                raise
            time.sleep(2 ** attempt)


def main():
    refresh = "--refresh" in sys.argv
    verify = "--verify" in sys.argv
    catalog = {} if refresh else json.loads(LOCK.read_text())
    OUT.mkdir(exist_ok=True)
    for name, asset in SETS.items():
        if refresh:
            files = json.loads(get("https://api.polyhaven.com/files/" + asset))
            catalog[name] = {"source": "https://polyhaven.com/a/" + asset,
                             "license": "https://polyhaven.com/license", "maps": {}}
        maps = catalog[name]["maps"]
        for channel, key in MAPS.items():
            dest = OUT / f"{name}_{channel}.jpg"
            entry = files[key]["1k"]["jpg"] if refresh else maps[channel]
            if not entry["url"].startswith("https://dl.polyhaven.org/file/ph-assets/Textures/"):
                raise ValueError(entry["url"])
            data = dest.read_bytes() if dest.exists() else b""
            if hashlib.md5(data).hexdigest() != entry["md5"] and not verify:
                data = get(entry["url"])
            if len(data) != entry["size"] or hashlib.md5(data).hexdigest() != entry["md5"]:
                raise ValueError(dest)
            if refresh:
                maps[channel] = entry
            if not verify and (not dest.exists() or dest.read_bytes() != data):
                dest.write_bytes(data)
        print(name, "OK", flush=True)
    if refresh:
        LOCK.write_text(json.dumps(catalog, indent=2) + "\n")


if __name__ == "__main__":
    main()
