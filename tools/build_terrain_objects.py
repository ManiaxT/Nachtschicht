"""Run Blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_terrain_objects.py from repo root.

Generates closed, manifold, sharp angular flat-cleaved Mojave sandstone rock outcrops in Blender 4.5
for Nuketown Step 4 Feinschliff (Variant C Gelände, Wüstenfelsen & Ferne):
- DESERT_ROCK_A: Broad angular basal sandstone slab + stepped caprock ledge + leaning fault block + shoulder blocks + scree
- DESERT_ROCK_B: Tall jagged canyon sandstone crag + stepped mid-shelf + split twin slab + wedged slab + scree chunks
- DESERT_ROCK_C: Wide tiered desert mesa shelf + tall fractured red-rock buttress + leaning split corner + talus wedges
Each block is carved by exact planar cleavage (bmesh.ops.bisect_plane with fill), baked with razor-sharp
8-degree crease normals, subtle per-facet geological tone separation, horizontal sedimentary strata
colors, and crevice/base grounding AO on Variant C ROCK (id=30).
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


def bisect_cleave(bm, plane_co: Vector, plane_no: Vector):
    """Slices bm with a flat fracture plane, discarding the outer half and capping cleanly."""
    geom = list(bm.verts) + list(bm.edges) + list(bm.faces)
    if not geom:
        return
    n = plane_no.normalized()
    res = bmesh.ops.bisect_plane(
        bm,
        geom=geom,
        dist=1e-4,
        plane_co=plane_co,
        plane_no=n,
        use_snap_center=False,
        clear_outer=True,
        clear_inner=False,
    )
    cut_edges = [e for e in res.get("geom_cut", []) if isinstance(e, bmesh.types.BMEdge)]
    if cut_edges:
        bmesh.ops.edgeloop_fill(bm, edges=cut_edges)


def add_cleaved_block(
    bm,
    center: Vector,
    rx: float,
    ry: float,
    rz: float,
    tilt_x: float,
    tilt_y: float,
    yaw: float,
    seed: int,
    n_sides: int = 7,
    n_shoulders: int = 3,
    top_min: float = 0.76,
    top_max: float = 0.94,
    base_z: float = -0.18,
):
    """Builds one solid, closed, manifold, flat-cleaved angular Mojave sandstone block
    by bisecting a solid prism with genuine geological fracture planes."""
    rng = random.Random(seed)
    tmp = bmesh.new()
    bmesh.ops.create_cube(tmp, size=2.0)

    # Stretch cube into local unit space X in [-1, 1], Y in [-1, 1], Z in [base_z - 0.12, 1.10]
    for v in tmp.verts:
        v.co.z = lerp(base_z - 0.12, 1.10, (v.co.z + 1.0) * 0.5)

    origin = Vector((rng.uniform(-0.06, 0.06), rng.uniform(-0.06, 0.06), 0.32))
    base_ang = rng.uniform(0.0, tau)

    # 1. Steep perimeter cliff cleavage planes (6..8 asymmetric fracture walls)
    for k in range(n_sides):
        a = base_ang + tau * k / n_sides + rng.uniform(-0.24, 0.24)
        pitch = rng.uniform(0.06, 0.36)  # 3°..21° inward lean from vertical
        pn = Vector((cos(a) * cos(pitch), sin(a) * cos(pitch), sin(pitch))).normalized()
        dist = rng.uniform(0.64, 0.90)
        bisect_cleave(tmp, origin + pn * dist, pn)

    # 2. Lower-flank angular chisel planes to break boxy bottom corners
    for k in range(2):
        a = base_ang + tau * (k + rng.uniform(0.15, 0.45)) / 2.0
        pitch = rng.uniform(0.02, 0.18)
        pn = Vector((cos(a) * cos(pitch), sin(a) * cos(pitch), sin(pitch))).normalized()
        dist = rng.uniform(0.70, 0.88)
        bisect_cleave(tmp, Vector((0.0, 0.0, 0.08)) + pn * dist, pn)

    # 3. Tilted flat mesa caprock plane (7°..18° tilt)
    cap_tilt = math.radians(rng.uniform(7.0, 18.0))
    cap_az = rng.uniform(0.0, tau)
    cap_n = Vector((cos(cap_az) * sin(cap_tilt), sin(cap_az) * sin(cap_tilt), cos(cap_tilt))).normalized()
    cap_z = rng.uniform(top_min, top_max)
    bisect_cleave(tmp, Vector((0.0, 0.0, cap_z)), cap_n)

    # 4. Sharp diagonal upper-shoulder & corner fracture cuts
    for k in range(n_shoulders):
        a = base_ang + tau * (k + 0.5) / n_shoulders + rng.uniform(-0.38, 0.38)
        pitch = rng.uniform(0.48, 0.92)
        pn = Vector((cos(a) * cos(pitch), sin(a) * cos(pitch), sin(pitch))).normalized()
        dist = rng.uniform(0.56, 0.78)
        bisect_cleave(tmp, Vector((0.0, 0.0, 0.24)) + pn * dist, pn)

    # 5. Clean flat buried base cut
    bisect_cleave(tmp, Vector((0.0, 0.0, base_z)), Vector((0.0, 0.0, -1.0)))

    # Scale to real metres and apply block orientation & placement
    rot = Matrix.Rotation(yaw, 4, "Z") @ Matrix.Rotation(tilt_x, 4, "X") @ Matrix.Rotation(tilt_y, 4, "Y")
    scale_m = Matrix.Diagonal((rx, ry, rz, 1.0))
    bmesh.ops.transform(tmp, matrix=Matrix.Translation(center) @ rot @ scale_m, verts=list(tmp.verts))

    # Clean micro-slivers & verify strictly closed manifold positive volume
    bmesh.ops.remove_doubles(tmp, verts=list(tmp.verts), dist=1e-3)
    bmesh.ops.dissolve_degenerate(tmp, dist=1e-3, edges=list(tmp.edges))
    bmesh.ops.recalc_face_normals(tmp, faces=list(tmp.faces))
    bmesh.ops.triangulate(tmp, faces=list(tmp.faces))
    # Fill any stray open loop just in case bisect/dissolve left one (never expected)
    open_edges = [e for e in tmp.edges if not e.is_manifold]
    if open_edges:
        bmesh.ops.contextual_create(tmp, geom=open_edges)
        bmesh.ops.recalc_face_normals(tmp, faces=list(tmp.faces))
        bmesh.ops.triangulate(tmp, faces=list(tmp.faces))

    vol = tmp.calc_volume(signed=True)
    assert len(tmp.faces) >= 8, f"seed={seed}: too few faces ({len(tmp.faces)})"
    assert all(e.is_manifold for e in tmp.edges), f"seed={seed}: non-manifold edge in cleaved block"
    assert vol > 1e-3, f"seed={seed}: invalid signed volume {vol:.5f}"

    # Copy closed manifold cleaved block into target outcrop bmesh
    vert_map = [bm.verts.new(v.co) for v in tmp.verts]
    for f in tmp.faces:
        bm.faces.new([vert_map[v.index] for v in f.verts])
    tmp.free()


def bake_rock(name: str, blocks, palette_shift: float = 0.0):
    bm = bmesh.new()
    for blk in blocks:
        add_cleaved_block(bm, *blk)

    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bmesh.ops.triangulate(bm, faces=list(bm.faces))
    vol = bm.calc_volume(signed=True)
    assert all(e.is_manifold for e in bm.edges), f"{name}: non-manifold edge"
    assert vol > 1.0, f"{name}: invalid signed volume {vol}"

    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    assert not mesh.validate(), f"{name}: mesh validation failed"

    # Razor-sharp 8-deg crease normals: coplanar triangles of each cleavage plane stay clean,
    # while every fractured rock edge > 8° remains crisp and flat-faceted!
    cos_limit = cos(math.radians(8.0))
    verts_co = [v.co.copy() for v in mesh.vertices]
    poly_normals = [p.normal.copy() for p in mesh.polygons]
    poly_areas = [p.area for p in mesh.polygons]
    vert_polys = [[] for _ in verts_co]
    for pi_idx, poly in enumerate(mesh.polygons):
        for vi in poly.vertices:
            vert_polys[vi].append(pi_idx)

    # Authentic Mojave / Red Rock Canyon sandstone palette (harmonized with suburb sand & mesa cliffs)
    c_fissure = hex_rgb("65412e")
    c_terracotta = hex_rgb("8c593c")
    c_ochre = hex_rgb("ac7652")
    c_buff = hex_rgb("c19770")
    c_cap = hex_rgb("ccb28f")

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
        # Subtle per-facet geological tone separation so adjacent cleavage planes read crisply
        face_var = 1.0 + 0.055 * sin(pn.x * 13.7 + pn.y * 19.3 + pn.z * 7.1 + palette_shift * 3.0)
        for vi in v_ids:
            co = verts_co[vi]
            acc = Vector((0.0, 0.0, 0.0))
            for opi in vert_polys[vi]:
                on = poly_normals[opi]
                if pn.dot(on) >= cos_limit:
                    acc += on * max(poly_areas[opi], 1e-6)
            sn = acc.normalized() if acc.length_squared > 1e-12 else pn

            # Horizontal tilted sedimentary sandstone strata + sun-bleached top dust + crevice/base AO
            h_norm = clamp((co.z - z_min) / z_span, 0.0, 1.0)
            bed = co.z * 3.1 + co.x * 0.24 - co.y * 0.17 + palette_shift * 2.1
            band_a = 0.5 + 0.5 * sin(bed * 2.6)
            band_b = 0.5 + 0.5 * sin(bed * 6.4 + 1.3)
            strata_t = clamp(band_a * 0.66 + band_b * 0.34, 0.0, 1.0)

            col = lerp3(c_terracotta, c_ochre, smoothstep(0.20, 0.74, strata_t))
            col = lerp3(col, c_buff, smoothstep(0.62, 0.94, strata_t) * 0.66)
            top_dust = smoothstep(0.60, 0.94, sn.z) * smoothstep(0.26, 0.85, h_norm)
            col = lerp3(col, c_cap, top_dust * 0.50)
            under = smoothstep(0.10, -0.45, sn.z)
            base_ao = lerp(0.72, 1.03, smoothstep(0.0, 0.34, h_norm)) * face_var
            col = lerp3(col, c_fissure, under * 0.48)
            col = (
                clamp(col[0] * base_ao, 0.04, 0.95),
                clamp(col[1] * base_ao, 0.04, 0.95),
                clamp(col[2] * base_ao, 0.04, 0.95),
            )

            gx, gy, gz = co.x, co.z, -co.y
            nx, ny, nz = sn.x, sn.z, -sn.y
            out_pos.extend(struct.pack("<fff", gx, gy, gz))
            out_nrm.extend(struct.pack("<fff", nx, ny, nz))
            out_col.extend(struct.pack("<BBBB", int(col[0] * 255), int(col[1] * 255), int(col[2] * 255), 255))
            out_uv.extend(struct.pack("<ff", float(MAT_ROCK), strata_t))

    print(f"{name:16s}: {tri_count:4d} tris (vol={vol:.4f}, z=[{z_min:.2f},{z_max:.2f}])")
    return tri_count, out_pos, out_nrm, out_col, out_uv


# Tuple format:
# (center, rx, ry, rz, tilt_x, tilt_y, yaw, seed, n_sides=7, n_shoulders=3, top_min=0.76, top_max=0.94, base_z=-0.18)
ROCK_SPECS = [
    (
        "DESERT_ROCK_A",
        0.0,
        [
            # Broad angular basal sandstone slab
            (Vector((-0.08, -0.05, 0.0)), 2.25, 1.72, 1.18, 0.04, -0.03, 0.22, 4101, 8, 3, 0.78, 0.90, -0.22),
            # Offset stepped upper caprock ledge (sharp horizontal bedding tier)
            (Vector((-0.26, -0.18, 0.82)), 1.56, 1.24, 1.16, 0.06, -0.05, 0.62, 4102, 7, 3, 0.74, 0.92, -0.20),
            # Split steep leaning fault-block separated by a jagged cleft
            (Vector((1.38, -0.52, 0.0)), 1.32, 1.04, 1.48, -0.12, 0.14, 1.48, 4103, 7, 4, 0.78, 0.95, -0.20),
            # Rear angular shoulder buttress
            (Vector((-1.36, 0.74, 0.0)), 1.18, 0.96, 1.08, 0.09, 0.11, 2.52, 4104, 6, 3, 0.76, 0.92, -0.20),
            # Mid-height side step block
            (Vector((0.68, 0.92, 0.0)), 1.04, 0.82, 0.86, -0.06, -0.08, 0.96, 4105, 6, 2, 0.74, 0.88, -0.20),
            # Talus / scree wedges anchoring the perimeter
            (Vector((1.95, 0.56, 0.0)), 0.68, 0.54, 0.54, -0.14, 0.12, 2.08, 4106, 6, 2, 0.72, 0.90, -0.22),
            (Vector((-1.78, -0.78, 0.0)), 0.76, 0.60, 0.62, 0.11, -0.10, 3.45, 4107, 6, 2, 0.74, 0.90, -0.22),
            (Vector((0.28, -1.52, 0.0)), 0.64, 0.52, 0.48, 0.08, 0.14, 1.12, 4108, 5, 2, 0.72, 0.88, -0.22),
            (Vector((-0.94, 1.42, 0.0)), 0.58, 0.46, 0.44, -0.10, -0.12, 4.18, 4109, 5, 2, 0.72, 0.88, -0.22),
        ],
    ),
    (
        "DESERT_ROCK_B",
        1.0,
        [
            # Tall jagged canyon sandstone crag
            (Vector((0.06, -0.04, 0.0)), 1.92, 1.46, 1.88, -0.08, 0.07, 0.68, 5201, 8, 4, 0.78, 0.95, -0.20),
            # Stepped mid-shelf horizontal bedding tier
            (Vector((-0.82, -0.34, 0.0)), 1.62, 1.24, 1.12, 0.05, -0.04, 1.92, 5202, 7, 3, 0.76, 0.88, -0.20),
            # Tilted split twin slab leaning against main crag
            (Vector((1.28, 0.44, 0.0)), 1.18, 0.98, 1.50, -0.14, -0.11, 2.75, 5203, 7, 3, 0.76, 0.94, -0.20),
            # Low wide wedged foreground slab
            (Vector((-0.44, 1.06, 0.0)), 1.22, 0.88, 0.80, 0.07, 0.09, 0.25, 5204, 6, 3, 0.74, 0.88, -0.20),
            # Sharp cap block stepping up on crag flank
            (Vector((0.24, -0.22, 0.98)), 1.08, 0.84, 1.04, -0.10, 0.06, 1.38, 5205, 6, 3, 0.74, 0.92, -0.22),
            # Broken angular scree chunks
            (Vector((-1.92, -0.68, 0.0)), 0.78, 0.62, 0.64, 0.12, -0.08, 3.12, 5206, 6, 2, 0.72, 0.90, -0.22),
            (Vector((1.88, -0.62, 0.0)), 0.68, 0.56, 0.56, -0.11, 0.13, 0.84, 5207, 6, 2, 0.72, 0.90, -0.22),
            (Vector((0.68, 1.38, 0.0)), 0.64, 0.50, 0.46, 0.09, -0.14, 2.24, 5208, 5, 2, 0.72, 0.88, -0.22),
            (Vector((-1.32, 0.82, 0.0)), 0.62, 0.48, 0.50, -0.08, 0.11, 4.65, 5209, 5, 2, 0.74, 0.90, -0.22),
        ],
    ),
    (
        "DESERT_ROCK_C",
        2.0,
        [
            # Wide tiered desert mesa lower shelf
            (Vector((-0.34, 0.10, 0.0)), 2.40, 1.82, 0.92, 0.03, 0.04, 1.14, 6301, 8, 3, 0.78, 0.90, -0.22),
            # Stepped upper mesa slab (shifted for sharp strata overhang/ledge)
            (Vector((-0.56, 0.24, 0.62)), 1.68, 1.28, 0.82, 0.05, 0.03, 1.56, 6302, 7, 3, 0.76, 0.88, -0.20),
            # Tall sharp fractured red-rock buttress/spire on the flank
            (Vector((1.16, -0.44, 0.0)), 1.34, 1.12, 1.96, -0.09, -0.08, 2.86, 6303, 7, 4, 0.78, 0.96, -0.20),
            # Leaning split corner block wedged beside spire
            (Vector((0.88, 0.86, 0.0)), 1.04, 0.88, 1.26, 0.11, -0.13, 0.42, 6304, 6, 3, 0.76, 0.92, -0.20),
            # Low angular shoulder slab on west edge
            (Vector((-1.58, -0.74, 0.0)), 1.06, 0.86, 0.86, 0.08, 0.09, 3.68, 6305, 6, 3, 0.74, 0.90, -0.20),
            # Sharp talus wedges around mesa apron
            (Vector((2.12, 0.28, 0.0)), 0.70, 0.54, 0.58, -0.12, 0.10, 1.88, 6306, 6, 2, 0.72, 0.90, -0.22),
            (Vector((-1.82, 1.08, 0.0)), 0.72, 0.58, 0.52, -0.08, -0.12, 2.42, 6307, 5, 2, 0.72, 0.88, -0.22),
            (Vector((0.08, -1.42, 0.0)), 0.66, 0.52, 0.50, 0.13, 0.08, 4.92, 6308, 5, 2, 0.74, 0.90, -0.22),
        ],
    ),
]

out = [
    "# Generated by tools/build_terrain_objects.py (Blender 4.5). Sharp flat-cleaved Mojave sandstone rock outcrops.",
    "extends RefCounted",
]
total_tris = 0
for name, shift, blocks in ROCK_SPECS:
    tris, pos_b, nrm_b, col_b, uv_b = bake_rock(name, blocks, shift)
    total_tris += tris
    out.append(f"const {name}_TRIS = {tris}")
    for suffix, raw in [("POS", pos_b), ("NRM", nrm_b), ("COL", col_b), ("UV", uv_b)]:
        chunks = pack_b64_chunks(raw)
        joined = ",\n\t".join(f'"{c}"' for c in chunks)
        out.append(f"const {name}_{suffix} = [\n\t{joined}\n]")

assert total_tris <= 3600, f"Terrain rock budget exceeded: {total_tris}"
Path("Nachtschicht/terrain_objects.gd").write_text("\n".join(out) + "\n", encoding="utf-8")
print(f"Total Blender desert rock triangles: {total_tris}")
