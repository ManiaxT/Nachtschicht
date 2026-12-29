"""Run Blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_terrain_objects.py from repo root.

Generates closed, manifold, blocky & angular Mojave sandstone rock outcrops in Blender 4.5
for Nuketown Step 4 (Variant C Gelände, Wüstenfelsen & Ferne):
- DESERT_ROCK_A: Broad angular flat-topped Mojave cliff block + leaning shoulder boulder + base scree
- DESERT_ROCK_B: Fractured canyon sandstone crag with stepped vertical facets + companion angular slabs
- DESERT_ROCK_C: Wide tiered desert sandstone shelf + tall fractured pinnacle block + scree blocks
Each boulder is sculpted by slicing a subdivided rock prism with clean geological fracture planes
and monotonic stepped terraces (ZERO pancake/UFO overhangs!), baked with crisp 30-deg crease normals
and horizontal red-ochre/buff sedimentary strata colors + crevice AO on Variant C ROCK (id=30).
"""
import base64
import math
import random
import struct
import zlib
from math import cos, sin, tau
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
MAT_ROCK = 30


def clamp(v: float, lo: float, hi: float) -> float:
    return lo if v < lo else (hi if v > hi else v)


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def lerp3(a, b, t: float):
    return (lerp(a[0], b[0], t), lerp(a[1], b[1], t), lerp(a[2], b[2], t))


def smoothstep(e0: float, e1: float, x: float) -> float:
    t = clamp((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def hex_rgb(h: str):
    return (int(h[0:2], 16) / 255.0, int(h[2:4], 16) / 255.0, int(h[4:6], 16) / 255.0)


def pack_b64_chunks(data: bytes, chunk: int = 120):
    s = base64.b64encode(zlib.compress(data, 9)).decode("ascii")
    return [s[i : i + chunk] for i in range(0, len(s), chunk)]


def add_fractured_boulder(
    bm,
    center: Vector,
    rx: float,
    ry: float,
    rz: float,
    tilt_x: float,
    tilt_y: float,
    yaw: float,
    seed: int,
    subdiv: int = 2,
):
    """Builds one solid, closed, manifold angular Mojave sandstone boulder by carving
    geological fracture planes & flat mesa cap cuts into a subdivided 3D stone mass."""
    rng = random.Random(seed)
    tmp = bmesh.new()
    bmesh.ops.create_icosphere(tmp, subdivisions=subdiv, radius=1.0)

    # 1. Stretch into a grounded rock block with flat buried bottom (z = -0.18) and broad lower base.
    # Deterministic asymmetric rock fracture axes in local unit space.
    planes = []
    # Flat-ish mesa caprock cleavage plane (slightly tilted sedimentary top!)
    cap_n = Vector((rng.uniform(-0.18, 0.18), rng.uniform(-0.18, 0.18), 1.0)).normalized()
    planes.append((cap_n, rng.uniform(0.72, 0.86)))
    # 5..6 steep vertical/angled fracture cliff faces around the perimeter -> crisp blocky facets!
    n_sides = rng.randint(5, 6)
    base_ang = rng.uniform(0.0, tau)
    for k in range(n_sides):
        a = base_ang + tau * k / n_sides + rng.uniform(-0.22, 0.22)
        pitch = rng.uniform(0.14, 0.42)  # slopes monotonically INWARD going up!
        pn = Vector((cos(a) * cos(pitch), sin(a) * cos(pitch), sin(pitch))).normalized()
        dist = rng.uniform(0.68, 0.88)
        planes.append((pn, dist))
    # 2 upper shoulder bevel fractures (like cleaved sandstone corner blocks)
    for k in range(2):
        a = base_ang + tau * (k + 0.5) / 2.0 + rng.uniform(-0.4, 0.4)
        pitch = rng.uniform(0.55, 0.85)
        pn = Vector((cos(a) * cos(pitch), sin(a) * cos(pitch), sin(pitch))).normalized()
        planes.append((pn, rng.uniform(0.74, 0.90)))

    # Push vertices monotonically inward onto the carved cleavage planes + sharp canyon strata ledges!
    for v in tmp.verts:
        p = v.co.copy()
        # Shift sphere upward so z in [0, 1] sits above ground, bottom buried slightly below 0
        p.z = (p.z + 1.0) * 0.5  # now in [0..1]
        # Grounded pyramidal rock base tapering naturally upward
        base_w = lerp(1.16, 0.84, smoothstep(0.0, 0.96, p.z))
        p.x *= base_w
        p.y *= base_w
        # Apply cleavage planes crisply -> chiseled angular Mojave sandstone cliff faces!
        q = Vector((p.x, p.y, p.z - 0.36))
        for pn, pd in planes:
            d = q.dot(pn)
            if d > pd:
                q -= pn * (d - pd) * 0.96
        p = Vector((q.x, q.y, q.z + 0.36))
        # Subtle multi-scale craggy canyon relief & crisp horizontal sedimentary bedding ledges
        ang_v = math.atan2(p.y, p.x)
        # Ridged rock fissures running across the rock face (abs-sine canyon fracture creases)
        fissure = abs(sin(ang_v * 3.0 + p.z * 2.2 + seed * 0.9)) * 0.055 + abs(sin(p.x * 5.8 - p.y * 4.7 + seed)) * 0.042
        # Monotonic subtle stepped horizontal sandstone strata (steps inward softly at bedding planes)
        strata_step = (smoothstep(0.28, 0.36, p.z) * 0.055 + smoothstep(0.62, 0.70, p.z) * 0.065)
        radial_mod = 1.0 - fissure - strata_step + 0.025 * cos(p.z * 16.0 + p.x * 2.5 + seed)
        p.x *= radial_mod
        p.y *= radial_mod
        p.z += 0.028 * sin(p.x * 4.5 + p.y * 3.8 + seed) * smoothstep(0.15, 0.85, p.z)
        # Anchor bottom cleanly into the desert floor (-0.18 * rz) so zero floating gaps!
        if p.z < 0.08:
            p.z = lerp(-0.18, 0.06, clamp((p.z + 0.25) / 0.33, 0.0, 1.0))
        # Scale to real metres and apply boulder orientation
        v.co = Vector((p.x * rx, p.y * ry, p.z * rz))

    rot = Matrix.Rotation(yaw, 4, "Z") @ Matrix.Rotation(tilt_x, 4, "X") @ Matrix.Rotation(tilt_y, 4, "Y")
    bmesh.ops.transform(tmp, matrix=Matrix.Translation(center) @ rot, verts=list(tmp.verts))

    # Copy closed manifold boulder directly into target bmesh
    vert_map = [bm.verts.new(v.co) for v in tmp.verts]
    for f in tmp.faces:
        bm.faces.new([vert_map[v.index] for v in f.verts])
    tmp.free()


def bake_rock(name: str, boulders, palette_shift: float = 0.0):
    bm = bmesh.new()
    for b in boulders:
        add_fractured_boulder(bm, *b)

    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bmesh.ops.triangulate(bm, faces=list(bm.faces))
    vol = bm.calc_volume(signed=True)
    assert all(e.is_manifold for e in bm.edges), f"{name}: non-manifold edge"
    assert vol > 1e-4, f"{name}: invalid signed volume {vol}"

    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    assert not mesh.validate(), f"{name}: mesh validation failed"

    # Crisp angular rock normals (tight 28-deg crease threshold -> sharp cliff edges, flat fractured stone faces!)
    cos_limit = cos(math.radians(28.0))
    verts_co = [v.co.copy() for v in mesh.vertices]
    poly_normals = [p.normal.copy() for p in mesh.polygons]
    poly_areas = [p.area for p in mesh.polygons]
    vert_polys = [[] for _ in verts_co]
    for pi_idx, poly in enumerate(mesh.polygons):
        for vi in poly.vertices:
            vert_polys[vi].append(pi_idx)

    # Authentic Mojave / Red Rock Canyon sandstone palette (harmonized with suburb sand & mesa cliffs)
    c_fissure = hex_rgb("694532")
    c_terracotta = hex_rgb("8c5a3e")
    c_ochre = hex_rgb("ac7653")
    c_buff = hex_rgb("c19770")
    c_cap = hex_rgb("cbb18e")

    z_min = min(v.z for v in verts_co)
    z_max = max(v.z for v in verts_co)
    z_span = max(0.25, z_max - z_min)

    out_pos = bytearray()
    out_nrm = bytearray()
    out_col = bytearray()
    out_uv = bytearray()
    tri_count = 0

    for pi_idx, poly in enumerate(mesh.polygons):
        pn = poly_normals[pi_idx]
        v_ids = list(reversed(list(poly.vertices)))
        assert len(v_ids) == 3
        tri_count += 1
        for vi in v_ids:
            co = verts_co[vi]
            acc = Vector((0.0, 0.0, 0.0))
            for opi in vert_polys[vi]:
                on = poly_normals[opi]
                if pn.dot(on) >= cos_limit:
                    acc += on * max(poly_areas[opi], 1e-6)
            sn = acc.normalized() if acc.length_squared > 1e-12 else pn

            # Horizontal tilted sedimentary sandstone strata + sun-bleached top dust + crevice AO
            h_norm = clamp((co.z - z_min) / z_span, 0.0, 1.0)
            bed = co.z * 2.9 + co.x * 0.22 - co.y * 0.16 + palette_shift * 2.1
            band_a = 0.5 + 0.5 * sin(bed * 2.5)
            band_b = 0.5 + 0.5 * sin(bed * 6.2 + 1.3)
            strata_t = clamp(band_a * 0.68 + band_b * 0.32, 0.0, 1.0)

            col = lerp3(c_terracotta, c_ochre, smoothstep(0.20, 0.74, strata_t))
            col = lerp3(col, c_buff, smoothstep(0.62, 0.94, strata_t) * 0.68)
            top_dust = smoothstep(0.58, 0.92, sn.z) * smoothstep(0.28, 0.85, h_norm)
            col = lerp3(col, c_cap, top_dust * 0.52)
            under = smoothstep(0.10, -0.45, sn.z)
            base_ao = lerp(0.76, 1.03, smoothstep(0.0, 0.34, h_norm))
            col = lerp3(col, c_fissure, under * 0.45)
            col = (clamp(col[0] * base_ao, 0.04, 0.95), clamp(col[1] * base_ao, 0.04, 0.95), clamp(col[2] * base_ao, 0.04, 0.95))

            gx, gy, gz = co.x, co.z, -co.y
            nx, ny, nz = sn.x, sn.z, -sn.y
            out_pos.extend(struct.pack("<fff", gx, gy, gz))
            out_nrm.extend(struct.pack("<fff", nx, ny, nz))
            out_col.extend(struct.pack("<BBBB", int(col[0] * 255), int(col[1] * 255), int(col[2] * 255), 255))
            out_uv.extend(struct.pack("<ff", float(MAT_ROCK), strata_t))

    print(f"{name:16s}: {tri_count:4d} tris (vol={vol:.4f})")
    return tri_count, out_pos, out_nrm, out_col, out_uv


ROCK_SPECS = [
    (
        "DESERT_ROCK_A",
        0.0,
        [
            # Broad blocky Mojave sandstone outcrop + leaning flank block + twin angular scree rocks
            (Vector((0.0, 0.0, 0.0)), 1.98, 1.56, 1.90, 0.04, -0.04, 0.25, 411, 3),
            (Vector((1.35, -0.58, 0.0)), 1.26, 1.06, 1.22, -0.07, 0.06, 1.42, 412, 3),
            (Vector((-1.25, 0.68, 0.0)), 1.06, 0.90, 0.90, 0.06, 0.08, 2.55, 413, 2),
            (Vector((0.42, 1.18, 0.0)), 0.74, 0.64, 0.58, -0.08, -0.05, 0.92, 414, 2),
        ],
    ),
    (
        "DESERT_ROCK_B",
        1.0,
        [
            # Angular canyon ridge boulder + low wide stepped companion slab + scree block
            (Vector((0.0, 0.0, 0.0)), 2.10, 1.60, 1.66, -0.06, 0.05, 0.72, 521, 3),
            (Vector((-1.32, -0.62, 0.0)), 1.20, 1.08, 1.14, 0.08, -0.05, 2.15, 522, 3),
            (Vector((1.22, 0.65, 0.0)), 0.96, 0.86, 0.78, -0.05, -0.09, 3.80, 523, 2),
            (Vector((-0.38, 1.16, 0.0)), 0.76, 0.60, 0.50, 0.07, 0.06, 1.30, 524, 2),
        ],
    ),
    (
        "DESERT_ROCK_C",
        2.0,
        [
            # Wide flat-topped Mojave shelf + taller fractured red-rock crag + flanking scree
            (Vector((-0.28, 0.12, 0.0)), 2.20, 1.68, 1.28, 0.03, 0.05, 1.18, 631, 3),
            (Vector((1.08, -0.42, 0.0)), 1.30, 1.14, 1.76, -0.05, -0.07, 2.82, 632, 3),
            (Vector((-1.38, -0.72, 0.0)), 0.90, 0.82, 0.74, 0.09, 0.04, 0.52, 633, 2),
        ],
    ),
]

out = [
    "# Generated by tools/build_terrain_objects.py (Blender 4.5). Blocky stratified Mojave sandstone rock outcrops.",
    "extends RefCounted",
]
total_tris = 0
for name, shift, boulders in ROCK_SPECS:
    tris, pos_b, nrm_b, col_b, uv_b = bake_rock(name, boulders, shift)
    total_tris += tris
    out.append(f"const {name}_TRIS = {tris}")
    for suffix, raw in [("POS", pos_b), ("NRM", nrm_b), ("COL", col_b), ("UV", uv_b)]:
        chunks = pack_b64_chunks(raw)
        joined = ",\n\t".join(f'"{c}"' for c in chunks)
        out.append(f"const {name}_{suffix} = [\n\t{joined}\n]")

assert total_tris <= 3600, f"Terrain rock budget exceeded: {total_tris}"
Path("Nachtschicht/terrain_objects.gd").write_text("\n".join(out) + "\n", encoding="utf-8")
print(f"Total Blender desert rock triangles: {total_tris}")
