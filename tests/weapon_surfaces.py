"""Sample visible weapon surfaces from six directions. Requires NumPy and Godot 4."""
import argparse
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

import numpy as np


def read_triangles(path):
    chunks = []
    with path.open("rb") as stream:
        while header := stream.read(8):
            vertex_count, index_count = np.frombuffer(header, "<u4")
            vertices = np.fromfile(stream, "<f4", int(vertex_count) * 3).reshape(-1, 3)
            indices = np.fromfile(stream, "<u4", int(index_count)).reshape(-1, 3)
            chunks.append(vertices[indices])
    return np.concatenate(chunks).astype(float) * 1000  # millimetres


def depth_ties(triangles, axis):
    # Rasterize projected bounding boxes at 1 mm spacing. Offset the grid
    # to avoid sitting on shared edges and perfectly symmetric model seams.
    tri = triangles[:, :, [(axis + 1) % 3, (axis + 2) % 3, axis]]
    a, b, c = tri.transpose(1, 0, 2)
    b, c = b - a, c - a
    det = b[:, 0] * c[:, 1] - b[:, 1] * c[:, 0]
    offset = np.array([0.38197, 0.21371])
    lo = np.ceil(tri[:, :, :2].min(axis=1) - offset).astype(int)
    hi = np.floor(tri[:, :, :2].max(axis=1) - offset).astype(int)
    width = hi - lo + 1
    counts = width.prod(axis=1) * (abs(det) > 1e-5)
    i = np.repeat(np.arange(len(tri)), counts)
    local = np.arange(len(i)) - np.repeat(np.cumsum(counts) - counts, counts)
    x = lo[i, 0] + local % width[i, 0]
    y = lo[i, 1] + local // width[i, 0]
    dx = x + offset[0] - a[i, 0]
    dy = y + offset[1] - a[i, 1]
    u = (dx * c[i, 1] - dy * c[i, 0]) / det[i]
    v = (dy * b[i, 0] - dx * b[i, 1]) / det[i]
    inside = (u > 0) & (v > 0) & (u + v < 1)
    i, x, y, u, v = (arr[inside] for arr in (i, x, y, u, v))

    # Godot uses clockwise faces. Keep the two viewing directions separate
    # and discard occluded layers, including intentional internal joints.
    side = -np.sign(det[i])
    depth = side * (a[i, 2] + u * b[i, 2] + v * c[i, 2])
    row = y - y.min() + (np.ptp(y) + 1) * (side > 0)
    pixel = x - x.min() + (np.ptp(x) + 1) * row
    nearest = np.full(pixel.max() + 1, -np.inf)
    np.maximum.at(nearest, pixel, depth)
    visible = pixel[nearest[pixel] - depth < 0.001]
    return len(visible) - np.count_nonzero(np.bincount(visible))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("godot", help="Path to Godot or its command name")
    parser.add_argument("--motion", action="store_true", help="Sample six reload phases across attachment presets")
    parser.add_argument("--low", action="store_true", help="Inspect reduced weapon geometry")
    args = parser.parse_args()
    count = 6 if args.motion else 5
    project = Path(__file__).resolve().parents[1] / "Nachtschicht"
    failures = 0
    with TemporaryDirectory() as output:
        subprocess.run([args.godot, "--headless", "--path", str(project), "--script",
                        "../tests/weapon_surfaces.gd", "--", output] + (["motion"] if args.motion else []) + (["low"] if args.low else []), check=True, timeout=120)
        for weapon in range(32):
            for preset in range(count):
                triangles = read_triangles(Path(output) / f"{weapon:02}_{preset}.bin")
                hits = [depth_ties(triangles, axis) for axis in range(3)]
                # Slanted intersecting edges can give isolated ties. Flag broad patches.
                if sum(hits) >= 25:
                    print(f"Weapon {weapon}, preset {preset}, X/Y/Z depth ties {hits}")
                    failures += 1
    print(f"{32 * count} samples, {failures} flagged")
    return int(failures > 0)


if __name__ == "__main__":
    raise SystemExit(main())
