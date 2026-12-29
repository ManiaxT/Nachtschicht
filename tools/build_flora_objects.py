"""Run Blender -b --factory-startup -t 1 --python-exit-code 1 --python tools/build_flora_objects.py from repo root.

Generates high-craft Variant C outdoor botanical meshes in Blender 4.5:
- Full hero GPU-instanced meshes (packed with positions, smooth/blended normals, sRGB vertex colors & material profile IDs):
  * suburb tree     (organic gnarled fluted shade tree + volumetric layered 3D leafy canopy)
  * saguaro a / b   (deep 16-ribbed pleated Mojave saguaros, Bezier-curved pinched-neck arms, sculpted flower wreaths)
  * barrel cactus   (3-cluster deep 16-ribbed golden barrel cacti with spine-areole crests, woolly crown & golden flower ring)
  * desert scrub a  (lush 4-tier sculpted fleshy 3D Mojave agave rosette + dried basal leaves)
  * desert scrub b  (gnarled multi-stemmed Mojave creosote/sagebrush shrub with layered 3D leaf sprays & golden blossoms)
  * joshua a / b    (shaggy gnarled multi-forked Mojave Joshua trees with drooping dry skirts & dense 3D dagger-blade starbursts)
- Repeatable garden/hedge components (plain vertex/tri arrays for nevada_details.gd):
  * HEDGE_SPRIG     (4-leaf rounded 3D privet/boxwood sprig cluster replacing spiky flat darts)
  * YUCCA_BLADE     (thick curved 3D narrow sword blade for dry garden borders)
  * BORDER_ROCK_A/B (sculpted organic weathered desert cobblestones replacing 6-sided pyramids)
"""
import base64
import math
import random
import struct
import zlib
from math import cos, pi, sin, sqrt, tau
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

bpy.ops.wm.read_factory_settings(use_empty=True)

# Material profile IDs matching workshop.gd & material_library.gd (material_c.gdshader).
MAT_WOOD = 4
MAT_PAINT = 9
MAT_PAPER = 18
MAT_CONCRETE = 25
MAT_LEAF = 28
MAT_SOIL = 29


def hex_rgb(h: str):
    h = h.lstrip("#")
    return (int(h[0:2], 16) / 255.0, int(h[2:4], 16) / 255.0, int(h[4:6], 16) / 255.0)


def lerp_rgb(a, b, t: float):
    t = max(0.0, min(1.0, t))
    return (
        a[0] + (b[0] - a[0]) * t,
        a[1] + (b[1] - a[1]) * t,
        a[2] + (b[2] - a[2]) * t,
    )


def mul_rgb(c, s: float):
    return (max(0.0, min(1.0, c[0] * s)), max(0.0, min(1.0, c[1] * s)), max(0.0, min(1.0, c[2] * s)))


def to_godot_v(v: Vector) -> Vector:
    # Blender (X, Y, Z-up) -> Godot (X, Y-up, Z-back = -Y_blender)
    return Vector((v.x, v.z, -v.y))


def cubic_bezier(p0: Vector, p1: Vector, p2: Vector, p3: Vector, t: float) -> Vector:
    u = 1.0 - t
    return (u * u * u) * p0 + (3.0 * u * u * t) * p1 + (3.0 * u * t * t) * p2 + (t * t * t) * p3


class FloraMeshBuilder:
    """Accumulates welded or creased geometry in Blender Z-up coordinates with per-vertex
    color, material ID, polish, and optional foliage normal-blend targets."""

    def __init__(self, name: str):
        self.name = name
        self.verts = []       # list[Vector] in Blender space
        self.colors = []      # list[tuple[float, float, float]] sRGB 0..1
        self.mats = []        # list[int] material profile ID
        self.polishes = []    # list[float] 0..1
        self.norm_hints = []  # list[tuple[Vector, float] | None] (target_dir, blend_weight)
        self.tris = []        # list[tuple[int, int, int]] CCW in Blender space
        self.smooth_groups = []  # list[int] vertices with same non-zero group weld normals; 0 = flat/auto-crease

    def add_vert(self, p: Vector, col, mat: int, polish: float = 0.0, smooth_group: int = 1, norm_hint=None) -> int:
        idx = len(self.verts)
        self.verts.append(p.copy())
        self.colors.append(col)
        self.mats.append(mat)
        self.polishes.append(polish)
        self.smooth_groups.append(smooth_group)
        self.norm_hints.append(norm_hint)
        return idx

    def add_tri(self, a: int, b: int, c: int):
        # Skip degenerate triangles
        pa, pb, pc = self.verts[a], self.verts[b], self.verts[c]
        if (pb - pa).cross(pc - pa).length_squared < 1e-12:
            return
        self.tris.append((a, b, c))

    def add_quad(self, a: int, b: int, c: int, d: int):
        self.add_tri(a, b, c)
        self.add_tri(a, c, d)

    def add_tube(
        self,
        spine_pts,
        radii,
        sides: int,
        mat: int,
        col_fn,
        radius_mod_fn=None,
        cap_start: bool = True,
        cap_end: bool = True,
        twist_rate: float = 0.0,
        smooth_group: int = 1,
        dome_end: bool = False,
    ):
        """Parallel-transported organic loft from base (index 0) to tip (index -1).
        Outward normals point away from the tube centerline (CCW viewed from tip)."""
        n = len(spine_pts)
        assert n >= 2
        rings = []
        right = Vector((1.0, 0.0, 0.0))
        for i in range(n):
            pt = spine_pts[i]
            t_frac = i / float(n - 1)
            if i == 0:
                tang = (spine_pts[1] - spine_pts[0]).normalized()
            elif i == n - 1:
                tang = (spine_pts[-1] - spine_pts[-2]).normalized()
            else:
                tang = (spine_pts[i + 1] - spine_pts[i - 1]).normalized()
            if tang.length_squared < 1e-8:
                tang = Vector((0.0, 0.0, 1.0))
            if i == 0:
                ref = Vector((0.0, 1.0, 0.0)) if abs(tang.dot(Vector((0.0, 1.0, 0.0)))) < 0.9 else Vector((1.0, 0.0, 0.0))
                right = ref.cross(tang).normalized()
            else:
                proj = right - tang * right.dot(tang)
                if proj.length_squared < 1e-8:
                    ref = Vector((0.0, 1.0, 0.0)) if abs(tang.dot(Vector((0.0, 1.0, 0.0)))) < 0.9 else Vector((1.0, 0.0, 0.0))
                    right = ref.cross(tang).normalized()
                else:
                    right = proj.normalized()
            fwd = tang.cross(right).normalized()
            base_r = radii[i]
            ring = []
            twist = twist_rate * t_frac
            for k in range(sides):
                ang = tau * k / sides + twist
                r_k = base_r
                if radius_mod_fn is not None:
                    r_k = radius_mod_fn(base_r, ang - twist, t_frac, i, k)
                pos = pt + (right * cos(ang) + fwd * sin(ang)) * r_k
                col = col_fn(t_frac, ang - twist, k, pos)
                ring.append(self.add_vert(pos, col, mat, 0.0, smooth_group))
            rings.append(ring)

        tri_start = len(self.tris)
        for i in range(n - 1):
            r0, r1 = rings[i], rings[i + 1]
            for k in range(sides):
                kn = (k + 1) % sides
                # CCW outward: r0[k] -> r0[kn] -> r1[kn] -> r1[k]
                self.add_quad(r0[k], r0[kn], r1[kn], r1[k])

        if cap_start:
            c_idx = self.add_vert(spine_pts[0], col_fn(0.0, 0.0, 0, spine_pts[0]), mat, 0.0, smooth_group)
            r0 = rings[0]
            for k in range(sides):
                kn = (k + 1) % sides
                self.add_tri(c_idx, r0[kn], r0[k])

        if cap_end:
            tip_pt = spine_pts[-1]
            if dome_end:
                tang_end = (spine_pts[-1] - spine_pts[-2]).normalized()
                tip_pt = tip_pt + tang_end * (radii[-1] * 0.25)
            c_idx = self.add_vert(tip_pt, col_fn(1.0, 0.0, 0, tip_pt), mat, 0.0, smooth_group)
            rn = rings[-1]
            for k in range(sides):
                kn = (k + 1) % sides
                self.add_tri(c_idx, rn[k], rn[kn])

        if cap_start and cap_end:
            vol = 0.0
            for a, b, c in self.tris[tri_start:]:
                pa, pb, pc = self.verts[a], self.verts[b], self.verts[c]
                vol += pa.dot(pb.cross(pc)) / 6.0
            assert vol > 1e-10, f"{self.name}: inverted tube winding vol={vol}"

    def add_3d_blade(
        self,
        origin: Vector,
        rot: Matrix,
        stations,
        tip_local: Vector,
        col_base,
        col_mid,
        col_tip,
        mat: int = MAT_LEAF,
        smooth_group: int = 2,
        norm_hint=None,
    ):
        """Closed thick 3D V-channeled / fleshy curved blade extending along local +X, up +Z, width +-Y.
        stations: list of (x, z_mid, half_w, channel_up, thick_down) -> 4-point closed cross-section."""
        rings = []
        n = len(stations)
        for idx, (x, zm, hw, ch, td) in enumerate(stations):
            t = idx / float(max(1, n))
            col = lerp_rgb(col_base, col_mid, t * 1.4) if t < 0.7 else lerp_rgb(col_mid, col_tip, (t - 0.7) / 0.3)
            # Top-mid (concave trough), Left-edge (-Y), Bot-mid (fleshy keel), Right-edge (+Y)
            # Winding CCW outward looking along +X: top -> left -> bot -> right.
            pts = [
                Vector((x, 0.0, zm)),
                Vector((x, -hw, zm + ch)),
                Vector((x, 0.0, zm - td)),
                Vector((x, hw, zm + ch)),
            ]
            # Slight shading difference: underside keel slightly darker for crisp 3D depth!
            cols = [col, mul_rgb(col, 1.04), mul_rgb(col, 0.84), mul_rgb(col, 1.04)]
            rings.append([
                self.add_vert(origin + rot @ pts[j], cols[j], mat, 0.0, smooth_group, norm_hint)
                for j in range(4)
            ])
        tri_start = len(self.tris)
        # Base cap (faces -X)
        b0 = rings[0]
        self.add_quad(b0[0], b0[3], b0[2], b0[1])
        # Side faces between rings
        for i in range(n - 1):
            a, b = rings[i], rings[i + 1]
            for j in range(4):
                jn = (j + 1) % 4
                self.add_quad(a[j], a[jn], b[jn], b[j])
        # Pointed tip cap
        tip_v = self.add_vert(origin + rot @ tip_local, col_tip, mat, 0.0, smooth_group, norm_hint)
        last = rings[-1]
        for j in range(4):
            jn = (j + 1) % 4
            self.add_tri(last[j], last[jn], tip_v)
        # Verify positive signed volume (guarantees outward CCW winding!)
        vol = 0.0
        for a, b, c in self.tris[tri_start:]:
            pa, pb, pc = self.verts[a], self.verts[b], self.verts[c]
            vol += pa.dot(pb.cross(pc)) / 6.0
        assert vol > 1e-10, f"{self.name}: inverted blade winding vol={vol}"

    def add_desert_blossom(
        self,
        center: Vector,
        up_dir: Vector,
        radius: float,
        petal_col_outer,
        petal_col_inner,
        center_col,
        calyx_col,
        petal_count: int = 7,
        seed: int = 0,
    ):
        """Compact sculpted 3D cupped desert flower (calyx + cupped petals + domed pollen center)."""
        up = up_dir.normalized()
        ref = Vector((1.0, 0.0, 0.0)) if abs(up.x) < 0.85 else Vector((0.0, 1.0, 0.0))
        right = ref.cross(up).normalized()
        fwd = up.cross(right).normalized()
        basis = Matrix((
            (right.x, fwd.x, up.x),
            (right.y, fwd.y, up.y),
            (right.z, fwd.z, up.z),
        ))
        # Calyx cup underneath
        self.add_tube(
            [center - up * (radius * 0.24), center + up * (radius * 0.06)],
            [radius * 0.22, radius * 0.36],
            6,
            MAT_LEAF,
            lambda t, a, k, p: calyx_col,
            cap_start=True,
            cap_end=False,
            smooth_group=5,
        )
        # Cupped rounded petals (5 wide lush cupped 3D petals = 60 tris total per flower!)
        n_pet = min(5, petal_count)
        for i in range(n_pet):
            ang = tau * i / n_pet + seed * 0.73
            p_rot = basis @ Matrix.Rotation(ang, 3, "Z")
            arch = 0.28 + 0.08 * sin(i * 2.3 + seed)
            p_len = radius * (0.98 + 0.10 * cos(i * 1.9))
            p_w = radius * 0.44
            self.add_3d_blade(
                center + up * (radius * 0.04),
                p_rot,
                [
                    (p_len * 0.14, p_len * 0.04, p_w * 0.46, p_len * 0.08, p_len * 0.07),
                    (p_len * 0.62, p_len * arch, p_w * 0.98, p_len * 0.18, p_len * 0.08),
                ],
                Vector((p_len * 1.02, 0.0, p_len * (arch + 0.14))),
                petal_col_inner,
                petal_col_outer,
                mul_rgb(petal_col_outer, 1.04),
                mat=MAT_PAPER,
                smooth_group=6 + i,
                norm_hint=(up, 0.45),
            )
        # Domed golden stamen cushion
        self.add_tube(
            [center + up * (radius * 0.05), center + up * (radius * 0.22)],
            [radius * 0.32, radius * 0.16],
            6,
            MAT_PAINT,
            lambda t, a, k, p: lerp_rgb(mul_rgb(center_col, 0.85), center_col, t),
            cap_start=False,
            cap_end=True,
            smooth_group=7,
            dome_end=True,
        )

    def add_flower_bud(self, center: Vector, up_dir: Vector, radius: float, bud_col, calyx_col):
        up = up_dir.normalized()
        self.add_tube(
            [
                center - up * (radius * 0.15),
                center + up * (radius * 0.20),
                center + up * (radius * 0.58),
                center + up * (radius * 0.92),
            ],
            [radius * 0.24, radius * 0.50, radius * 0.44, radius * 0.12],
            6,
            MAT_PAPER,
            lambda t, a, k, p: calyx_col if t < 0.35 else bud_col,
            cap_start=True,
            cap_end=True,
            smooth_group=8,
            dome_end=True,
        )

    def add_sculpted_cluster_core(
        self,
        center: Vector,
        radii: Vector,
        col_dark,
        col_mid,
        col_top,
        rng: random.Random,
        subdiv: int = 1,
        ruffle: float = 0.24,
        mat: int = MAT_LEAF,
    ):
        """Ruffled, organically lumpy shaded foliage mass (zero smooth balloons!) with outward-softened normals."""
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=1.0)
        ph1 = rng.uniform(0, tau)
        ph2 = rng.uniform(0, tau)
        ph3 = rng.uniform(0, tau)
        v_map = {}
        for v in bm.verts:
            d = v.co.normalized()
            bump = (
                1.0
                + ruffle * 0.55 * sin(d.x * 4.3 + ph1) * cos(d.y * 3.9 + ph2)
                + ruffle * 0.45 * cos(d.z * 5.1 + ph3)
            )
            p = center + Vector((d.x * radii.x * bump, d.y * radii.y * bump, d.z * radii.z * bump))
            # Soft canopy AO gradient: darker underside, medium sides, subtle warm crown
            up_w = max(0.0, min(1.0, (d.z + 0.85) / 1.75))
            c = lerp_rgb(col_dark, col_mid, up_w * 1.15) if up_w < 0.65 else lerp_rgb(col_mid, col_top, (up_w - 0.65) / 0.35)
            c = mul_rgb(c, 0.92 + 0.14 * (bump - (1.0 - ruffle)) / max(0.01, 2.0 * ruffle))
            v_map[v.index] = self.add_vert(p, c, mat, 0.0, 20, norm_hint=(d, 0.55))
        for f in bm.faces:
            ids = [v_map[v.index] for v in f.verts]
            self.add_tri(ids[0], ids[1], ids[2])
        bm.free()

    def add_leaf_oval_8(
        self,
        origin: Vector,
        rot: Matrix,
        length: float,
        width: float,
        arch: float,
        col_base,
        col_tip,
        norm_target: Vector,
        norm_blend: float = 0.55,
        mat: int = MAT_LEAF,
        smooth_group: int = 30,
    ):
        """Compact double-sided 12-triangle true rounded-oval botanical leaf (broad organic silhouette, zero kite triangles!).
        Extends along local +X, width +-Y, arch/cup along +Z."""
        # 7 verts per side -> 6 tris top + 6 tris bottom = 12 tris total:
        # base(0), lower-L(1), mid-ridge(2), lower-R(3), upper-L(4), upper-R(5), soft-rounded-tip(6).
        pts_l = [
            Vector((0.0, 0.0, 0.0)),
            Vector((length * 0.30, -width * 0.46, arch * 0.58 + width * 0.14)),
            Vector((length * 0.48, 0.0, arch * 0.78)),
            Vector((length * 0.30, width * 0.46, arch * 0.58 + width * 0.14)),
            Vector((length * 0.74, -width * 0.40, arch * 0.66 + width * 0.12)),
            Vector((length * 0.74, width * 0.40, arch * 0.66 + width * 0.12)),
            Vector((length, 0.0, arch * 0.34)),
        ]
        cols = [
            col_base,
            lerp_rgb(col_base, col_tip, 0.35),
            lerp_rgb(col_base, col_tip, 0.52),
            lerp_rgb(col_base, col_tip, 0.35),
            lerp_rgb(col_base, col_tip, 0.80),
            lerp_rgb(col_base, col_tip, 0.80),
            col_tip,
        ]
        top_hint = (norm_target, norm_blend)
        tv = [
            self.add_vert(origin + rot @ pts_l[i], cols[i], mat, 0.0, smooth_group, top_hint)
            for i in range(7)
        ]
        # Top surface (CCW facing +Z)
        self.add_tri(tv[0], tv[1], tv[2])
        self.add_tri(tv[0], tv[2], tv[3])
        self.add_tri(tv[1], tv[4], tv[2])
        self.add_tri(tv[2], tv[5], tv[3])
        self.add_tri(tv[2], tv[4], tv[6])
        self.add_tri(tv[2], tv[6], tv[5])
        # Bottom surface (offset 2.5mm down, reversed winding, shaded underside)
        down_off = rot @ Vector((0.0, 0.0, -0.0025))
        bot_hint = (norm_target, norm_blend * 0.60)
        bv = [
            self.add_vert(origin + rot @ pts_l[i] + down_off, mul_rgb(cols[i], 0.80), mat, 0.0, smooth_group + 1, bot_hint)
            for i in range(7)
        ]
        self.add_tri(bv[0], bv[2], bv[1])
        self.add_tri(bv[0], bv[3], bv[2])
        self.add_tri(bv[1], bv[2], bv[4])
        self.add_tri(bv[2], bv[3], bv[5])
        self.add_tri(bv[2], bv[6], bv[4])
        self.add_tri(bv[2], bv[5], bv[6])

    def finalize_and_pack(self):
        """Compute area-weighted smooth normals + foliage normal transfer, validate, and pack zlib+base64 blob."""
        nv = len(self.verts)
        assert nv > 0 and len(self.tris) > 0, f"{self.name}: empty mesh"
        # Accumulate area-weighted face normals per vertex index (already welded within tubes/lobes!)
        acc = [Vector((0.0, 0.0, 0.0)) for _ in range(nv)]
        for a, b, c in self.tris:
            pa, pb, pc = self.verts[a], self.verts[b], self.verts[c]
            fn = (pb - pa).cross(pc - pa)
            acc[a] += fn
            acc[b] += fn
            acc[c] += fn

        norms = []
        for i in range(nv):
            n = acc[i]
            if n.length_squared > 1e-14:
                n = n.normalized()
            else:
                n = Vector((0.0, 0.0, 1.0))
            hint = self.norm_hints[i]
            if hint is not None:
                t_dir, w = hint
                if t_dir.length_squared > 1e-10:
                    blended = n.lerp(t_dir.normalized(), w)
                    if blended.length_squared > 1e-10:
                        n = blended.normalized()
            norms.append(n)

        # Pack binary payload in Godot coordinate space:
        # Header: <II (v_count, i_count)
        # Positions: float32[3*v_count]
        # Normals:   float32[3*v_count]
        # Colors:    uint8[4*v_count] (R, G, B, 255)
        # UVs:       uint8[2*v_count] (mat_id, polish_byte)
        # Indices:   uint32[i_count]  (reversed per tri for Godot CW front faces!)
        pos_floats = []
        norm_floats = []
        col_bytes = bytearray(nv * 4)
        uv_bytes = bytearray(nv * 2)
        for i in range(nv):
            gv = to_godot_v(self.verts[i])
            gn = to_godot_v(norms[i]).normalized()
            pos_floats.extend((gv.x, gv.y, gv.z))
            norm_floats.extend((gn.x, gn.y, gn.z))
            r, g, b = self.colors[i]
            col_bytes[i * 4 + 0] = max(0, min(255, int(round(r * 255.0))))
            col_bytes[i * 4 + 1] = max(0, min(255, int(round(g * 255.0))))
            col_bytes[i * 4 + 2] = max(0, min(255, int(round(b * 255.0))))
            col_bytes[i * 4 + 3] = 255
            uv_bytes[i * 2 + 0] = max(0, min(255, int(self.mats[i])))
            uv_bytes[i * 2 + 1] = max(0, min(255, int(round(self.polishes[i] * 255.0))))

        idx_ints = []
        for a, b, c in self.tris:
            # Reverse Blender CCW (a,b,c) -> Godot CW (c,b,a)
            idx_ints.extend((c, b, a))

        raw = bytearray()
        raw += struct.pack("<II", nv, len(idx_ints))
        raw += struct.pack(f"<{len(pos_floats)}f", *pos_floats)
        raw += struct.pack(f"<{len(norm_floats)}f", *norm_floats)
        raw += col_bytes
        raw += uv_bytes
        raw += struct.pack(f"<{len(idx_ints)}I", *idx_ints)
        comp = zlib.compress(bytes(raw), level=9)
        b64 = base64.b64encode(comp).decode("ascii")
        tris_n = len(self.tris)
        # Compute Godot AABB for sanity log
        xs = pos_floats[0::3]
        ys = pos_floats[1::3]
        zs = pos_floats[2::3]
        print(
            f"HERO {self.name:16s}: {tris_n:5d} tris, {nv:5d} verts, "
            f"raw={len(raw)//1024:4d}KB -> b64={len(b64)//1024:3d}KB  "
            f"aabb=({min(xs):.2f}..{max(xs):.2f}, {min(ys):.2f}..{max(ys):.2f}, {min(zs):.2f}..{max(zs):.2f})"
        )
        return tris_n, len(raw), b64


# ==============================================================================
# 1. SUBURBAN SHADE TREE ("suburb tree") — ZERO BLOBS, 100% LEAFY BOUGHS + MATTE BARK!
# ==============================================================================
def build_suburb_tree() -> FloraMeshBuilder:
    rng = random.Random(5701)
    m = FloraMeshBuilder("suburb tree")
    # Dry, matte sun-weathered bark (MAT_SOIL = rough 0.91, specular 0.14 — zero plastic gloss!)
    bark_dark = hex_rgb("463527")
    bark_mid = hex_rgb("604b38")
    bark_light = hex_rgb("755e47")

    # Single continuous organically curving trunk running smoothly from root buttresses all the way
    # into the upper crown leader (ZERO flat trunk-cap ledge at the branch crotch!).
    trunk_pts = [
        Vector((0.00, 0.00, -0.10)),
        Vector((0.00, 0.00, 0.18)),
        Vector((0.01, -0.01, 0.58)),
        Vector((0.04, -0.02, 1.18)),
        Vector((0.08, -0.04, 1.85)),
        Vector((0.10, -0.05, 2.50)),
        Vector((0.09, -0.05, 3.15)),
        Vector((0.11, -0.06, 3.85)),
        Vector((0.07, -0.03, 4.55)),
        Vector((0.09, 0.02, 5.20)),
        Vector((0.06, 0.04, 5.75)),
    ]
    trunk_r = [0.45, 0.36, 0.30, 0.27, 0.24, 0.22, 0.19, 0.145, 0.105, 0.070, 0.038]

    def trunk_rad(r, ang, t, i, k):
        flute = 1.0 + 0.058 * cos(7.0 * ang + t * 1.6) + 0.030 * sin(13.0 * ang - t * 2.4)
        if t < 0.24:
            fw = ((0.24 - t) / 0.24) ** 1.65
            buttress = 0.5 + 0.5 * cos(5.0 * ang + 0.4)
            flute *= 1.0 + 0.34 * fw * (buttress ** 1.4)
        if 0.38 < t < 0.58:
            sw = sin((t - 0.38) / 0.20 * pi)
            flute *= 1.0 + 0.08 * sw
        return r * flute

    def trunk_col(t, ang, k, p):
        ridge = 0.5 + 0.5 * cos(7.0 * ang + t * 1.6)
        c = lerp_rgb(bark_dark, bark_light, ridge * 0.85)
        if t < 0.16:
            c = mul_rgb(c, 0.78 + 0.22 * (t / 0.16))
        return c

    m.add_tube(trunk_pts, trunk_r, 14, MAT_SOIL, trunk_col, trunk_rad, cap_start=True, cap_end=True, twist_rate=0.50, smooth_group=1)

    canopy_boughs = []  # list of (center, radii, leaf_count)

    def add_limb(pts, rads, sides, sg):
        m.add_tube(
            pts,
            rads,
            sides,
            MAT_SOIL,
            lambda t, a, k, p: lerp_rgb(bark_dark, bark_mid, 0.32 + 0.58 * (0.5 + 0.5 * cos(5.0 * a + t))),
            lambda r, a, t, i, k: r * (1.0 + 0.045 * cos(5.0 * a + t * 1.8)),
            cap_start=True,
            cap_end=True,
            twist_rate=0.32,
            smooth_group=sg,
        )

    # 5 primary gnarled limbs (anchored cleanly inside trunk core!) + 10 secondary boughs + upper crown forks
    primary_specs = [
        (0.28, 2.38, 2.22, 2.02, 0.145, 2),
        (1.56, 2.58, 2.12, 2.22, 0.138, 2),
        (2.85, 2.48, 2.28, 1.96, 0.142, 2),
        (4.15, 2.75, 2.04, 2.28, 0.132, 2),
        (5.42, 2.95, 1.88, 2.38, 0.126, 2),
    ]
    sg_id = 2
    for bi, (az, sz, reach, rise, r0, sub_n) in enumerate(primary_specs):
        d = Vector((cos(az), sin(az), 0.0))
        lat = Vector((-sin(az), cos(az), 0.0))
        # Start deep inside trunk core so there is zero gap or collar notch!
        p0 = Vector((0.09, -0.05, sz)) - d * 0.05
        p1 = p0 + d * (reach * 0.36) + lat * (0.14 * sin(bi * 2.1)) + Vector((0.0, 0.0, rise * 0.34))
        p2 = p0 + d * (reach * 0.74) - lat * (0.10 * cos(bi * 1.7)) + Vector((0.0, 0.0, rise * 0.78))
        p3 = p0 + d * reach + Vector((0.0, 0.0, rise))
        pts = [cubic_bezier(p0, p1, p2, p3, i / 5.0) for i in range(6)]
        rads = [r0 * (1.0 - 0.58 * (i / 5.0)) for i in range(6)]
        add_limb(pts, rads, 9, sg_id)
        sg_id += 1
        canopy_boughs.append((p3 + Vector((0.0, 0.0, 0.28)), Vector((1.15, 1.10, 0.78)), 30))
        canopy_boughs.append((pts[4] + Vector((0.0, 0.0, 0.25)), Vector((0.88, 0.85, 0.65)), 18))

        for si in range(sub_n):
            side_sign = -1.0 if si == 0 else 1.0
            sp0 = pts[3 if si == 0 else 4]
            s_dir = (d * 0.72 + lat * (side_sign * 0.68)).normalized()
            s_reach = 0.96 + 0.24 * ((bi + si) % 2)
            s_rise = 0.70 + 0.30 * si
            sp1 = sp0 + s_dir * (s_reach * 0.48) + Vector((0.0, 0.0, s_rise * 0.46))
            sp2 = sp0 + s_dir * s_reach + Vector((0.0, 0.0, s_rise))
            add_limb([sp0, sp0.lerp(sp1, 0.55), sp1, sp2], [r0 * 0.50, r0 * 0.38, r0 * 0.27, r0 * 0.16], 6, sg_id)
            sg_id += 1
            canopy_boughs.append((sp2 + Vector((0.0, 0.0, 0.22)), Vector((0.96, 0.92, 0.70)), 22))

    # Upper crown sub-limbs forking from continuous leader (z = 4.2..5.75)
    for ui, uaz in enumerate((0.9, 3.0, 5.0)):
        ud = Vector((cos(uaz), sin(uaz), 0.0))
        up0 = Vector((0.08, -0.02, 4.35 + ui * 0.28))
        up2 = up0 + ud * 1.15 + Vector((0.0, 0.0, 1.05))
        add_limb([up0, up0.lerp(up2, 0.5) + Vector((0, 0, 0.22)), up2], [0.082, 0.056, 0.032], 6, sg_id)
        sg_id += 1
        canopy_boughs.append((up2 + Vector((0.0, 0.0, 0.20)), Vector((1.08, 1.04, 0.78)), 26))

    # Crowning apex + lush dappled inner canopy foliage boughs (100% real layered leaves — ZERO blobs!)
    canopy_boughs.append((Vector((0.06, 0.02, 5.92)), Vector((1.28, 1.24, 0.88)), 34))
    canopy_boughs.append((Vector((0.04, -0.02, 4.68)), Vector((1.42, 1.38, 0.86)), 32))

    deep_greens = [hex_rgb(c) for c in ("213c1b", "2a4722", "305026", "26421f")]
    mid_greens = [hex_rgb(c) for c in ("3d612d", "476d33", "517739", "395b2a")]
    sun_greens = [hex_rgb(c) for c in ("5e833e", "6a8e46", "76984d", "567a39")]
    canopy_center = Vector((0.06, 0.0, 4.85))

    # Dense, multi-layered 3D arched oval leaf clusters (inner dark shade leaves + outer sunlit sprays!)
    leaf_sg = 40
    for ci, (c_pos, c_rad, n_leaves) in enumerate(canopy_boughs):
        for li in range(n_leaves):
            is_inner = li < int(n_leaves * 0.34)
            u = (li + 0.5) / float(n_leaves)
            z_dir = -0.68 + 1.66 * u if not is_inner else rng.uniform(-0.75, 0.75)
            z_dir = max(-0.82, min(0.98, z_dir))
            r_xy = sqrt(max(0.0, 1.0 - z_dir * z_dir))
            az = li * 2.39996 + ci * 1.37 + rng.uniform(-0.22, 0.22)
            out_dir = Vector((cos(az) * r_xy, sin(az) * r_xy, z_dir)).normalized()

            rad_frac = rng.uniform(0.18, 0.58) if is_inner else rng.uniform(0.55, 0.98)
            pt = c_pos + Vector((
                out_dir.x * c_rad.x * rad_frac,
                out_dir.y * c_rad.y * rad_frac,
                out_dir.z * c_rad.z * rad_frac,
            ))
            # Natural overlapping leaf spray angles (drooping gently outward along canopy bough)
            l_fwd = (out_dir + Vector((rng.uniform(-0.35, 0.35), rng.uniform(-0.35, 0.35), rng.uniform(-0.32, 0.16)))).normalized()
            ref = Vector((0.0, 0.0, 1.0)) if abs(l_fwd.z) < 0.88 else Vector((1.0, 0.0, 0.0))
            l_side = ref.cross(l_fwd).normalized()
            l_up = l_fwd.cross(l_side).normalized()
            rot = Matrix((
                (l_fwd.x, l_side.x, l_up.x),
                (l_fwd.y, l_side.y, l_up.y),
                (l_fwd.z, l_side.z, l_up.z),
            )) @ Matrix.Rotation(rng.uniform(-0.65, 0.65), 3, "X")

            rel_global = pt - canopy_center
            sun_w = max(0.0, min(1.0, (rel_global.z + 1.45) / 2.85 + 0.16 * out_dir.z))
            if is_inner or sun_w < 0.35:
                cb = deep_greens[rng.randrange(len(deep_greens))]
                ct = lerp_rgb(cb, mid_greens[rng.randrange(len(mid_greens))], 0.45 if is_inner else 0.85)
            elif sun_w < 0.70:
                cb = mid_greens[rng.randrange(len(mid_greens))]
                ct = lerp_rgb(cb, sun_greens[rng.randrange(len(sun_greens))], 0.55)
            else:
                cb = mid_greens[rng.randrange(len(mid_greens))]
                ct = sun_greens[rng.randrange(len(sun_greens))]

            n_target = (out_dir * 0.62 + rel_global.normalized() * 0.38).normalized()
            # Inner shade leaves slightly larger to build lush canopy depth; outer leaves finer & crisp!
            l_len = rng.uniform(0.42, 0.60) if is_inner else rng.uniform(0.30, 0.48)
            l_w = l_len * rng.uniform(0.58, 0.78)
            l_arch = l_len * rng.uniform(0.18, 0.30)
            m.add_leaf_oval_8(pt, rot, l_len, l_w, l_arch, cb, ct, n_target, norm_blend=0.58, mat=MAT_LEAF, smooth_group=leaf_sg)
            leaf_sg += 2

    return m


# ==============================================================================
# 2. MOJAVE SAGUARO CACTI ("saguaro a" & "saguaro b")
# ==============================================================================
def build_saguaro(variant: int) -> FloraMeshBuilder:
    rng = random.Random(6200 + variant * 91)
    name = "saguaro a" if variant == 0 else "saguaro b"
    m = FloraMeshBuilder(name)

    valley_col = hex_rgb("294524" if variant == 0 else "2f4d28")
    flank_col = hex_rgb("476c3a" if variant == 0 else "517642")
    crest_col = hex_rgb("6f8a54" if variant == 0 else "79945d")
    wood_base = hex_rgb("6c5f45")
    crown_wool = hex_rgb("7f875e")
    petal_outer = hex_rgb("e4d9bc")
    petal_inner = hex_rgb("cfc099")
    pollen_gold = hex_rgb("d6a436")

    height = 4.55 if variant == 0 else 3.92
    lean_x = 0.08 if variant == 0 else -0.07
    lean_y = -0.05 if variant == 0 else 0.06

    # Main 16-ribbed accordion fluted Saguaro trunk (32 radial vertices per ring!)
    # Smooth vertical profile with domed crown + subtle seasonal growth undulations.
    n_rings = 22
    trunk_pts = []
    trunk_r = []
    for i in range(n_rings):
        t = i / float(n_rings - 1)
        if t < 0.88:
            z = -0.10 + (height - 0.32 + 0.10) * (t / 0.88)
            sway = sin(t * pi * 0.9)
            pt = Vector((lean_x * sway, lean_y * sway, z))
            # Natural woody base flare -> slightly slender waist -> stout upper column -> subtle growth rings
            if t < 0.10:
                r = 0.39 - 0.04 * (t / 0.10)
            else:
                r = 0.35 + 0.025 * sin(t * pi) + 0.012 * sin(t * tau * 3.0)
        else:
            # Smooth hemispherical dome cap at apex
            u = (t - 0.88) / 0.12  # 0..1
            ang_d = u * (pi * 0.48)
            z = (height - 0.32) + sin(ang_d) * 0.32
            pt = Vector((lean_x * sin(0.88 * pi * 0.9), lean_y * sin(0.88 * pi * 0.9), z))
            r = max(0.025, 0.355 * cos(ang_d))
        trunk_pts.append(pt)
        trunk_r.append(r)

    trunk_ribs = 14
    trunk_sides = trunk_ribs * 2  # 28 vertices = alternating sharp crests & deep pinched V-valleys!

    def saguaro_rib_mod(base_r, ang, t, i, k, n_ribs=trunk_ribs):
        # Smooth fade of rib depth right at the very top crown dome
        fade = 1.0 if t < 0.88 else max(0.18, 1.0 - ((t - 0.88) / 0.12) * 0.82)
        # k even = rib crest, k odd = deep pinched valley!
        is_crest = (k % 2 == 0)
        if is_crest:
            # Subtle spine-areole rhythm along the crest every second ring
            areole = 1.0 + (0.018 if (i % 2 == 0 and 0.10 < t < 0.88) else 0.0)
            return base_r * (1.0 + 0.085 * fade) * areole
        else:
            return base_r * (1.0 - 0.125 * fade)

    def saguaro_col(t, ang, k, pos):
        is_crest = (k % 2 == 0)
        c = crest_col if is_crest else valley_col
        c = lerp_rgb(flank_col, c, 0.78 if is_crest else 0.88)
        # Weathered woody corky base collar on lowest 45 cm
        if t < 0.13:
            w = (0.13 - t) / 0.13
            c = lerp_rgb(c, wood_base, w * 0.72)
        elif t > 0.94:
            c = lerp_rgb(c, crown_wool, (t - 0.94) / 0.06 * 0.75)
        return c

    m.add_tube(trunk_pts, trunk_r, trunk_sides, MAT_LEAF, saguaro_col, saguaro_rib_mod, cap_start=True, cap_end=True, twist_rate=0.06, smooth_group=1)

    # Crown wreath of sculpted 3D creamy Saguaro blossoms & buds on main trunk apex!
    apex = trunk_pts[-1] + Vector((0.0, 0.0, 0.02))
    for fi in range(5):
        fa = fi * tau / 5.0 + variant * 0.5
        fdir = Vector((cos(fa) * 0.45, sin(fa) * 0.45, 0.90)).normalized()
        fpos = apex + Vector((cos(fa) * 0.15, sin(fa) * 0.15, -0.02))
        if fi % 2 == 0:
            m.add_desert_blossom(fpos, fdir, 0.122, petal_outer, petal_inner, pollen_gold, flank_col, petal_count=5, seed=fi + variant * 5)
        else:
            m.add_flower_bud(fpos, fdir, 0.072, petal_outer, flank_col)

    # Smoothly Bezier-swept 12-ribbed Saguaro arms with pinched woody arm-sockets!
    # (attach_z, dir_xy, reach, rise, arm_r)
    if variant == 0:
        arm_specs = [
            (1.62, Vector((1.0, 0.16, 0.0)).normalized(), 1.06, 1.72, 0.235),
            (2.38, Vector((-0.96, -0.24, 0.0)).normalized(), 0.95, 1.38, 0.222),
            (2.85, Vector((0.18, -0.98, 0.0)).normalized(), 0.56, 0.62, 0.185),  # natural young budding 3rd arm
        ]
    else:
        arm_specs = [
            (1.42, Vector((0.98, 0.18, 0.0)).normalized(), 0.94, 1.52, 0.225),
            (2.04, Vector((-0.95, 0.28, 0.0)).normalized(), 0.88, 1.30, 0.218),
            (1.86, Vector((0.22, -0.96, 0.0)).normalized(), 0.84, 1.18, 0.210),
        ]

    arm_ribs = 10
    arm_sides = arm_ribs * 2  # 20 verts = 10 deep sharp pleats
    for ai, (az_h, adir, reach, rise, arm_r) in enumerate(arm_specs):
        # Find trunk center at attach height
        t_h = max(0.15, min(0.82, az_h / height))
        sway = sin(t_h * pi * 0.9)
        base_c = Vector((lean_x * sway, lean_y * sway, az_h))

        # True Saguaro arm elbow: emerges slightly dipped from trunk, curves smoothly wide, then sweeps straight up!
        p0 = base_c + adir * 0.22
        p1 = base_c + adir * (reach * 0.68) - Vector((0.0, 0.0, 0.16))
        p2 = base_c + adir * (reach * 1.04) + Vector((0.0, 0.0, rise * 0.18))
        p3 = base_c + adir * (reach * 0.98) + Vector((0.0, 0.0, rise - 0.22))

        arm_pts = []
        arm_rads = []
        n_a = 18
        for i in range(n_a):
            u = i / float(n_a - 1)
            if u < 0.84:
                su = u / 0.84
                pt = cubic_bezier(p0, p1, p2, p3, su)
                # Pinched neck at trunk socket -> swells smoothly into stout ribbed elbow & column!
                if su < 0.16:
                    r = arm_r * (0.56 + 0.44 * (su / 0.16))
                else:
                    r = arm_r * (0.98 + 0.05 * sin(su * pi))
            else:
                du = (u - 0.84) / 0.16
                ang_d = du * (pi * 0.48)
                pt = p3 + Vector((0.0, 0.0, sin(ang_d) * 0.22))
                r = max(0.02, arm_r * cos(ang_d))
            arm_pts.append(pt)
            arm_rads.append(r)

        def arm_rib_mod(base_r, ang, t, i, k):
            fade = 1.0
            if t < 0.10:
                fade = 0.45 + 0.55 * (t / 0.10)
            elif t > 0.84:
                fade = max(0.18, 1.0 - ((t - 0.84) / 0.16) * 0.82)
            if k % 2 == 0:
                areole = 1.0 + (0.016 if (i % 2 == 0 and 0.12 < t < 0.84) else 0.0)
                return base_r * (1.0 + 0.085 * fade) * areole
            return base_r * (1.0 - 0.125 * fade)

        def arm_col(t, ang, k, pos):
            is_crest = (k % 2 == 0)
            c = lerp_rgb(flank_col, crest_col if is_crest else valley_col, 0.78 if is_crest else 0.86)
            if t < 0.10:
                c = lerp_rgb(c, wood_base, (0.10 - t) / 0.10 * 0.55)
            elif t > 0.93:
                c = lerp_rgb(c, crown_wool, (t - 0.93) / 0.07 * 0.70)
            return c

        m.add_tube(arm_pts, arm_rads, arm_sides, MAT_LEAF, arm_col, arm_rib_mod, cap_start=True, cap_end=True, twist_rate=0.05, smooth_group=10 + ai)

        # Crown flowers on full-sized arms (and 2 buds on the small 3rd stub arm)
        arm_tip = arm_pts[-1] + Vector((0.0, 0.0, 0.015))
        n_fl = 3 if reach > 0.7 else 2
        for fi in range(n_fl):
            fa = fi * tau / n_fl + ai * 1.1
            fdir = Vector((cos(fa) * 0.42, sin(fa) * 0.42, 0.90)).normalized()
            fpos = arm_tip + Vector((cos(fa) * 0.095, sin(fa) * 0.095, -0.015))
            if fi == 0 and reach > 0.7:
                m.add_desert_blossom(fpos, fdir, 0.088, petal_outer, petal_inner, pollen_gold, flank_col, petal_count=6, seed=ai * 7 + fi)
            else:
                m.add_flower_bud(fpos, fdir, 0.055, petal_outer, flank_col)

    return m


# ==============================================================================
# 3. MOJAVE GOLDEN BARREL CACTUS CLUSTER ("barrel cactus")
# ==============================================================================
def build_barrel_cactus() -> FloraMeshBuilder:
    m = FloraMeshBuilder("barrel cactus")
    valley_col = hex_rgb("264521")
    flank_col = hex_rgb("4a7239")
    spine_crest = hex_rgb("b8a260")   # Iconic Golden Barrel spine-areole ridge!
    wool_crown = hex_rgb("c4b27c")
    petal_gold = hex_rgb("e2ae32")
    petal_amber = hex_rgb("c97f26")
    center_rust = hex_rgb("b44d1f")

    # 3 organically clustered barrels (preserve approx footprint matching original AABB)
    barrels = [
        # (offset_blender, scale, tilt_x, tilt_y, n_ribs)
        (Vector((0.00, 0.00, 0.0)), 1.00, 0.04, -0.03, 14),
        (Vector((0.76, -0.40, 0.0)), 0.66, -0.09, 0.06, 12),
        (Vector((-0.60, -0.52, 0.0)), 0.54, 0.10, 0.08, 12),
    ]

    for bi, (cp, sc, tx, ty, n_ribs) in enumerate(barrels):
        sides = n_ribs * 2
        rot = Matrix.Rotation(tx, 3, "X") @ Matrix.Rotation(ty, 3, "Y")
        # Sunken woolly apex depression at top of ribbed barrel!
        profile = [
            (-0.05, 0.30),
            (0.04, 0.39),
            (0.16, 0.46),
            (0.32, 0.50),
            (0.49, 0.49),
            (0.64, 0.44),
            (0.76, 0.35),
            (0.84, 0.24),
            (0.86, 0.13),
            (0.82, 0.03),  # Sunken woolly center dimple!
        ]
        pts = [cp + rot @ Vector((0.0, 0.0, z * sc)) for z, _ in profile]
        rads = [r * sc for _, r in profile]

        def barrel_mod(base_r, ang, t, i, k):
            # Deep sharp V-pleats around belly, tapering softly into the woolly crown dimple
            fade = 1.0 if t < 0.78 else max(0.10, 1.0 - ((t - 0.78) / 0.22) * 0.90)
            if k % 2 == 0:
                # Subtle golden spine-areole bump along crest rings!
                bump = 1.0 + (0.038 if (i in (2, 3, 4, 5, 6)) else 0.0)
                return base_r * (1.0 + 0.115 * fade) * bump
            return base_r * (1.0 - 0.145 * fade)

        def barrel_col(t, ang, k, pos):
            if t > 0.84:
                return wool_crown
            is_crest = (k % 2 == 0)
            if is_crest:
                # Golden-straw spine tuft tint along the rib ridge!
                sp_w = 0.72 if 0.18 < t < 0.84 else 0.40
                return lerp_rgb(flank_col, spine_crest, sp_w)
            return lerp_rgb(valley_col, flank_col, 0.18)

        m.add_tube(pts, rads, sides, MAT_LEAF, barrel_col, barrel_mod, cap_start=True, cap_end=True, twist_rate=0.28, smooth_group=1 + bi)

        # Woolly crown cushion inside apex dimple
        top_c = cp + rot @ Vector((0.0, 0.0, 0.835 * sc))
        up_v = (rot @ Vector((0.0, 0.0, 1.0))).normalized()
        # Ring of sculpted 3D golden barrel blossoms + unopened buds around crown rim!
        n_fl = 5 if bi == 0 else 4
        for fi in range(n_fl):
            fa = fi * tau / n_fl + bi * 0.9
            ring_d = rot @ Vector((cos(fa), sin(fa), 0.0))
            fpos = top_c + ring_d * (0.14 * sc) + up_v * (0.025 * sc)
            fdir = (up_v * 0.88 + ring_d * 0.46).normalized()
            if fi % 2 == 0 or bi == 0:
                m.add_desert_blossom(fpos, fdir, 0.095 * sc, petal_gold, petal_amber, center_rust, flank_col, petal_count=6, seed=bi * 10 + fi)
            else:
                m.add_flower_bud(fpos, fdir, 0.062 * sc, petal_gold, flank_col)

    return m


# ==============================================================================
# 4. MOJAVE BLUE-GREEN AGAVE ("desert scrub a")
# ==============================================================================
def build_agave() -> FloraMeshBuilder:
    rng = random.Random(4410)
    m = FloraMeshBuilder("desert scrub a")

    heart_col = hex_rgb("2d4f40")
    palette = [hex_rgb(c) for c in ("4c7763", "598570", "436b58", "69947d", "527e68")]
    spine_tip = hex_rgb("4a3829")
    dry_base = hex_rgb("8c7754")
    dry_tip = hex_rgb("6f5c3e")

    # 1) Dried weathered tan-brown basal leaves tucked closely under the green rosette
    sg = 1
    for i in range(6):
        az = i * tau / 6.0 + rng.uniform(-0.18, 0.18)
        sc = rng.uniform(0.52, 0.68)
        rot = Matrix.Rotation(az, 3, "Z") @ Matrix.Rotation(0.08, 3, "Y")
        m.add_3d_blade(
            Vector((cos(az) * 0.06, sin(az) * 0.06, 0.02)),
            rot,
            [
                (0.02, 0.02, 0.062 * sc, 0.012, 0.024),
                (0.22 * sc, 0.05 * sc, 0.072 * sc, 0.016, 0.022),
                (0.42 * sc, 0.01 * sc, 0.040 * sc, 0.010, 0.014),
            ],
            Vector((0.54 * sc, 0.0, -0.02)),
            dry_base,
            dry_base,
            dry_tip,
            mat=MAT_PAPER,
            smooth_group=sg,
        )
        sg += 1

    # 2) 4 lush overlapping phyllotaxis tiers of thick fleshy sculpted succulent sword blades!
    # (count, pitch_deg_up, length, width, arch_curve, recurve_drop, thick)
    tiers = [
        (12, 18.0, 0.98, 0.122, 0.14, 0.05, 0.054),  # Lower spreading fleshy rosette
        (10, 40.0, 0.94, 0.108, 0.12, 0.03, 0.050),  # Mid-lower sculptural tier
        (8,  60.0, 0.88, 0.092, 0.09, 0.01, 0.044),  # Mid-upper proud tier
        (5,  79.0, 0.78, 0.072, 0.05, 0.00, 0.038),  # Tight upright heart spears!
    ]
    for ti, (cnt, pitch_deg, blen, bw, arch, drop, thick) in enumerate(tiers):
        for bi in range(cnt):
            az = bi * tau / cnt + ti * 1.18 + rng.uniform(-0.11, 0.11)
            pitch = math.radians(pitch_deg + rng.uniform(-4.5, 4.5))
            sc = rng.uniform(0.90, 1.12)
            L = blen * sc
            W = bw * sc
            # Local +X goes along blade length; rotating around Y by -pitch lifts +X toward +Z!
            rot = Matrix.Rotation(az, 3, "Z") @ Matrix.Rotation(-pitch, 3, "Y") @ Matrix.Rotation(rng.uniform(-0.12, 0.12), 3, "X")
            r_off = (3 - ti) * 0.036 + 0.015
            orig = Vector((cos(az) * r_off, sin(az) * r_off, 0.05 + ti * 0.028))

            # 4 smooth cross-section stations for graceful succulent S-curve + fleshy concave trough
            stations = [
                (0.00, 0.00, W * 0.78, thick * 0.35, thick * 0.95),
                (L * 0.28, L * arch * 0.65, W * 1.00, thick * 0.52, thick * 0.78),
                (L * 0.62, L * arch * 0.92, W * 0.76, thick * 0.42, thick * 0.50),
                (L * 0.86, L * (arch * 0.75 - drop * 0.55), W * 0.34, thick * 0.20, thick * 0.26),
            ]
            tip = Vector((L * 1.02, 0.0, L * (arch * 0.55 - drop)))
            mid_c = palette[(bi + ti * 2) % len(palette)]
            base_c = lerp_rgb(heart_col, mid_c, 0.25 + ti * 0.10)
            m.add_3d_blade(orig, rot, stations, tip, base_c, mid_c, spine_tip, mat=MAT_LEAF, smooth_group=sg)
            sg += 1

    # Central tight unfurling heart bud tip
    m.add_tube(
        [Vector((0, 0, 0.06)), Vector((0, 0, 0.28)), Vector((0, 0, 0.46))],
        [0.095, 0.052, 0.012],
        7,
        MAT_LEAF,
        lambda t, a, k, p: lerp_rgb(heart_col, palette[3], t * 0.85),
        cap_start=True,
        cap_end=True,
        smooth_group=sg,
        dome_end=True,
    )
    return m


# ==============================================================================
# 5. MOJAVE CREOSOTE / SAGEBRUSH DESERT SHRUB ("desert scrub b") — ZERO BLOBS!
# ==============================================================================
def build_creosote_bush() -> FloraMeshBuilder:
    rng = random.Random(4487)
    m = FloraMeshBuilder("desert scrub b")

    wood_dark = hex_rgb("4f4032")
    wood_light = hex_rgb("72604c")
    deep_sage = [hex_rgb(c) for c in ("334426", "3d502d", "2d3d22")]
    mid_sage = [hex_rgb(c) for c in ("53663b", "607346", "4b5d35", "697b4e")]
    tip_sage = [hex_rgb(c) for c in ("7a8b5a", "869564", "718252")]
    flower_gold = hex_rgb("dcb642")
    flower_inner = hex_rgb("c4962c")

    # Gnarled dry woody rootstock (MAT_SOIL = matte weathered desert wood)
    m.add_tube(
        [Vector((0, 0, -0.05)), Vector((0, 0, 0.07)), Vector((0, 0, 0.16))],
        [0.13, 0.10, 0.05],
        8,
        MAT_SOIL,
        lambda t, a, k, p: wood_dark,
        lambda r, a, t, i, k: r * (1.0 + 0.18 * cos(4.0 * a + 0.5)),
        smooth_group=1,
    )

    bush_center = Vector((0.0, 0.0, 0.48))
    sg = 2
    leaf_sg = 40
    # 11 gnarled multi-forked woody desert stems clothed in ~350 fine layered 3D sage/creosote leaves!
    for si in range(11):
        az = si * 2.39996 + rng.uniform(-0.20, 0.20)
        d = Vector((cos(az), sin(az), 0.0))
        lat = Vector((-sin(az), cos(az), 0.0))
        is_inner_stem = si < 3
        reach = rng.uniform(0.22, 0.38) if is_inner_stem else rng.uniform(0.46, 0.72)
        rise = rng.uniform(0.68, 0.96) if is_inner_stem else rng.uniform(0.50, 0.86)
        p0 = d * 0.03 + Vector((0.0, 0.0, 0.04))
        p1 = d * (reach * 0.42) + lat * rng.uniform(-0.10, 0.10) + Vector((0.0, 0.0, rise * 0.40))
        p2 = d * (reach * 0.78) + lat * rng.uniform(-0.12, 0.12) + Vector((0.0, 0.0, rise * 0.78))
        p3 = d * reach + Vector((0.0, 0.0, rise))
        pts = [cubic_bezier(p0, p1, p2, p3, i / 4.0) for i in range(5)]
        rads = [0.028, 0.022, 0.016, 0.011, 0.006]
        m.add_tube(
            pts,
            rads,
            5,
            MAT_SOIL,
            lambda t, a, k, p: lerp_rgb(wood_dark, wood_light, t * 0.75),
            cap_start=True,
            cap_end=True,
            smooth_group=sg,
        )
        sg += 1

        # Fork two delicate desert twigs along each stem
        side_sign = 1.0 if si % 2 == 0 else -1.0
        f0 = pts[2]
        f_dir = (d * 0.62 + lat * (side_sign * 0.78)).normalized()
        f1 = f0 + f_dir * rng.uniform(0.18, 0.30) + Vector((0.0, 0.0, rng.uniform(0.12, 0.26)))
        m.add_tube([f0, f0.lerp(f1, 0.5) + Vector((0, 0, 0.03)), f1], [0.014, 0.009, 0.005], 4, MAT_SOIL, lambda t, a, k, p: wood_light, smooth_group=sg)
        sg += 1

        # Dense layered botanical leaf tufts clothing stems & forks (22 rounded oval leaves per stem!)
        anchors = [pts[1].lerp(pts[2], 0.6), pts[2], pts[3], pts[4], f0.lerp(f1, 0.55), f1]
        for li in range(22):
            anc = anchors[li % len(anchors)]
            la = li * 2.39996 + si * 1.1 + rng.uniform(-0.28, 0.28)
            el = rng.uniform(-0.42, 0.92)
            odir = Vector((cos(la) * cos(el), sin(la) * cos(el), sin(el))).normalized()
            lpos = anc + odir * rng.uniform(0.02, 0.16)
            if lpos.z < 0.15:
                lpos.z = 0.15 + rng.uniform(0.02, 0.10)
            ref = Vector((0, 0, 1)) if abs(odir.z) < 0.88 else Vector((1, 0, 0))
            lside = ref.cross(odir).normalized()
            lup = odir.cross(lside).normalized()
            rot = Matrix((
                (odir.x, lside.x, lup.x),
                (odir.y, lside.y, lup.y),
                (odir.z, lside.z, lup.z),
            )) @ Matrix.Rotation(rng.uniform(-0.65, 0.65), 3, "X")

            dist_c = (lpos - bush_center).length
            sun_w = max(0.0, min(1.0, (lpos.z - 0.16) / 0.72 + 0.25 * (dist_c / 0.65)))
            if sun_w < 0.42:
                cb = deep_sage[rng.randrange(len(deep_sage))]
                ct = mid_sage[rng.randrange(len(mid_sage))]
            elif sun_w < 0.74:
                cb = mid_sage[rng.randrange(len(mid_sage))]
                ct = lerp_rgb(cb, tip_sage[rng.randrange(len(tip_sage))], 0.55)
            else:
                cb = mid_sage[rng.randrange(len(mid_sage))]
                ct = tip_sage[rng.randrange(len(tip_sage))]
            n_tgt = ((lpos - bush_center).normalized() * 0.72 + Vector((0, 0, 0.28))).normalized()
            ll = rng.uniform(0.11, 0.19)
            lw = ll * rng.uniform(0.55, 0.80)
            m.add_leaf_oval_8(lpos, rot, ll, lw, ll * 0.24, cb, ct, n_tgt, norm_blend=0.58, mat=MAT_LEAF, smooth_group=leaf_sg)
            leaf_sg += 2

        # Tiny sculpted golden Mojave creosote blossom tufts on sunlit upper tips
        if si % 2 == 0:
            m.add_flower_bud(p3 + Vector((0, 0, 0.03)), Vector((d.x * 0.3, d.y * 0.3, 0.95)), 0.042, flower_gold, deep_sage[0])
            m.add_flower_bud(f1 + Vector((0, 0, 0.025)), Vector((f_dir.x * 0.35, f_dir.y * 0.35, 0.92)), 0.034, flower_inner, deep_sage[1])

    return m


# ==============================================================================
# 6. MOJAVE JOSHUA TREES ("joshua a" & "joshua b")
# ==============================================================================
def build_joshua_tree(variant: int) -> FloraMeshBuilder:
    rng = random.Random(9210 + variant * 131)
    name = "joshua a" if variant == 0 else "joshua b"
    m = FloraMeshBuilder(name)

    # Authentic weathered shaggy gray-brown Mojave Joshua bark (NOT flat smooth chocolate!)
    bark_dark = hex_rgb("4f3e2d")
    bark_mid = hex_rgb("6c5842")
    bark_light = hex_rgb("856f55")
    dry_skirts = [hex_rgb(c) for c in ("9c8356", "8a7248", "ae9567", "7c653e")]
    rosette_dark = hex_rgb("314622")
    rosette_greens = [hex_rgb(c) for c in ("536e38", "607c41", "486230", "6e884a", "59753c")]
    dagger_tip = hex_rgb("4c3f28")
    yucca_bloom = hex_rgb("ddd2b4")

    trunk_h = 2.48 if variant == 0 else 2.08
    # Curved shaggy bark trunk (MAT_SOIL = rough dry fibrous bark, rounded dome crotch — ZERO flat cap edge!)
    trunk_pts = [
        Vector((0.00, 0.00, -0.10)),
        Vector((0.00, 0.00, 0.22)),
        Vector((0.05, -0.02, trunk_h * 0.34)),
        Vector((0.11, -0.05, trunk_h * 0.68)),
        Vector((0.08, -0.04, trunk_h - 0.10)),
        Vector((0.08, -0.04, trunk_h + 0.06)),
    ]
    trunk_r = [0.30, 0.23, 0.20, 0.18, 0.165, 0.075]

    def joshua_bark_mod(r, ang, t, i, k):
        # Shaggy horizontal fibrous rings + vertical bark cracks + root flare
        shag = 1.0 + 0.065 * cos(6.0 * ang + t * 2.1) + 0.045 * sin(t * pi * 9.0)
        if t < 0.22:
            fw = (0.22 - t) / 0.22
            shag *= 1.0 + 0.24 * fw * (0.5 + 0.5 * cos(5.0 * ang + 0.6))
        if 0.72 < t < 0.90:
            shag *= 1.0 + 0.10 * sin((t - 0.72) / 0.18 * pi)
        return r * shag

    def joshua_bark_col(t, ang, k, p):
        v = 0.5 + 0.5 * cos(6.0 * ang + t * 2.1)
        c = lerp_rgb(bark_dark, bark_light, v * 0.85)
        if t < 0.18:
            c = mul_rgb(c, 0.82 + 0.18 * (t / 0.18))
        return c

    m.add_tube(trunk_pts, trunk_r, 12, MAT_SOIL, joshua_bark_col, joshua_bark_mod, cap_start=True, cap_end=True, twist_rate=0.40, smooth_group=1, dome_end=True)

    rosette_tips = []  # list of (tip_pos, tip_axis_dir, scale, has_bloom)
    sg = 2

    def add_joshua_arm(p0: Vector, d_xy: Vector, reach: float, rise: float, r0: float, r1: float, has_fork: bool, bloom: bool):
        nonlocal sg
        lat = Vector((-d_xy.y, d_xy.x, 0.0))
        # Iconic crooked Mojave Joshua tree limb sweeping smoothly up and out from trunk fork!
        a0 = p0 - d_xy * 0.04 - Vector((0.0, 0.0, 0.08))
        c1 = p0 + d_xy * (reach * 0.52) + lat * rng.uniform(-0.08, 0.08) + Vector((0.0, 0.0, rise * 0.24))
        c2 = p0 + d_xy * (reach * 1.04) + Vector((0.0, 0.0, rise * 0.54))
        p3 = p0 + d_xy * reach + Vector((0.0, 0.0, rise))
        pts = [cubic_bezier(a0, c1, c2, p3, i / 7.0) for i in range(8)]
        rads = [r0 + (r1 - r0) * (i / 7.0) for i in range(8)]
        m.add_tube(pts, rads, 10, MAT_SOIL, joshua_bark_col, joshua_bark_mod, cap_start=True, cap_end=True, twist_rate=0.30, smooth_group=sg)
        sg += 1
        end_dir = (pts[-1] - pts[-2]).normalized()
        rosette_tips.append((pts[-1], end_dir, 1.04 if r1 > 0.095 else 0.90, bloom))

        if has_fork:
            # Secondary crooked sub-branch forking off the mid-elbow!
            f0 = pts[4]
            f_dir = (d_xy * 0.45 + lat * (0.88 if sg % 2 == 0 else -0.88)).normalized()
            f_reach = reach * 0.62
            f_rise = rise * 0.68
            fc1 = f0 + f_dir * (f_reach * 0.65) + Vector((0.0, 0.0, f_rise * 0.15))
            fc2 = f0 + f_dir * (f_reach * 1.02) + Vector((0.0, 0.0, f_rise * 0.55))
            fp3 = f0 + f_dir * f_reach + Vector((0.0, 0.0, f_rise))
            fpts = [cubic_bezier(f0, fc1, fc2, fp3, i / 5.0) for i in range(6)]
            frads = [r0 * 0.78, r0 * 0.72, r0 * 0.68, r0 * 0.64, r0 * 0.60, r1 * 0.88]
            m.add_tube(fpts, frads, 8, MAT_SOIL, joshua_bark_col, joshua_bark_mod, cap_start=True, cap_end=True, twist_rate=0.25, smooth_group=sg)
            sg += 1
            f_end_dir = (fpts[-1] - fpts[-2]).normalized()
            rosette_tips.append((fpts[-1], f_end_dir, 0.88, False))

    fork_p = Vector((0.08, -0.04, trunk_h - 0.14))
    if variant == 0:
        arm_defs = [
            (Vector((0.88, 0.48, 0.0)).normalized(), 0.92, 1.32, 0.142, 0.102, True, True),
            (Vector((-0.82, 0.58, 0.0)).normalized(), 0.96, 1.12, 0.136, 0.098, True, False),
            (Vector((0.12, -0.98, 0.0)).normalized(), 0.82, 1.04, 0.130, 0.096, False, False),
        ]
    else:
        arm_defs = [
            (Vector((0.86, 0.50, 0.0)).normalized(), 0.86, 1.18, 0.138, 0.098, True, False),
            (Vector((-0.72, 0.70, 0.0)).normalized(), 0.88, 1.04, 0.134, 0.096, False, True),
            (Vector((0.36, -0.92, 0.0)).normalized(), 0.78, 1.24, 0.132, 0.096, True, False),
            (Vector((-0.58, -0.78, 0.0)).normalized(), 0.70, 0.88, 0.125, 0.092, False, False),
        ]

    for d_xy, reach, rise, r0, r1, fork_flag, bloom_flag in arm_defs:
        add_joshua_arm(fork_p, d_xy, reach, rise, r0, r1, fork_flag, bloom_flag)

    # Build LUSH, BRISTLING, FULL-VOLUME 3D DAGGER-LEAF ROSETTES + SHAGGY DRY SKIRTS on every branch tip!
    for ti, (tip, axis, sc, has_bloom) in enumerate(rosette_tips):
        up = axis.normalized()
        ref = Vector((1, 0, 0)) if abs(up.x) < 0.85 else Vector((0, 1, 0))
        right = ref.cross(up).normalized()
        fwd = up.cross(right).normalized()
        tip_basis = Matrix((
            (right.x, fwd.x, up.x),
            (right.y, fwd.y, up.y),
            (right.z, fwd.z, up.z),
        ))

        # 1) Shaggy drooping dry dead-leaf collar skirt hugging the stem beneath the green rosette!
        for sk in range(14):
            az = sk * tau / 14.0 + ti * 0.7 + rng.uniform(-0.14, 0.14)
            ring_tier = sk % 2
            droop_pitch = math.radians(-58.0 - ring_tier * 12.0 + rng.uniform(-6.0, 6.0))
            b_rot = tip_basis @ Matrix.Rotation(az, 3, "Z") @ Matrix.Rotation(-droop_pitch, 3, "Y")
            orig = tip - up * ((0.06 + ring_tier * 0.13) * sc) + (tip_basis @ Vector((cos(az), sin(az), 0.0))) * (0.09 * sc)
            dl = rng.uniform(0.28, 0.40) * sc
            dw = 0.036 * sc
            c_dry = dry_skirts[(sk + ti) % len(dry_skirts)]
            m.add_3d_blade(
                orig,
                b_rot,
                [
                    (0.00, 0.00, dw * 0.85, 0.006, 0.014),
                    (dl * 0.50, -dl * 0.08, dw * 0.72, 0.006, 0.010),
                ],
                Vector((dl, 0.0, -dl * 0.16)),
                mul_rgb(c_dry, 0.82),
                c_dry,
                mul_rgb(c_dry, 0.76),
                mat=MAT_PAPER,
                smooth_group=sg,
            )
            sg += 1

        # 2) Dark shaded leafy heart core hidden deep inside the dagger starburst (zero bare golf ball!)
        m.add_sculpted_cluster_core(
            tip + up * (0.08 * sc),
            Vector((0.16 * sc, 0.16 * sc, 0.18 * sc)),
            rosette_dark,
            rosette_greens[2],
            rosette_greens[0],
            rng,
            subdiv=1,
            ruffle=0.18,
            mat=MAT_LEAF,
        )

        # 3) Dense spherical Fibonacci starburst of 44 thick 3D curved Yucca dagger blades (1.05..1.25m wide!)
        n_daggers = 44
        for k in range(n_daggers):
            u = k / float(n_daggers - 1)
            # From drooping lower-horizontal (-26 deg) all the way up to tight vertical crown spears (+82 deg)!
            elev = math.radians(-26.0 + 108.0 * u + rng.uniform(-3.5, 3.5))
            az = k * 2.39996 + ti * 1.61 + rng.uniform(-0.10, 0.10)
            b_rot = tip_basis @ Matrix.Rotation(az, 3, "Z") @ Matrix.Rotation(-elev, 3, "Y")
            r_dir = tip_basis @ Vector((cos(az) * cos(elev), sin(az) * cos(elev), sin(elev)))
            orig = tip + up * (0.06 * sc) + r_dir * (0.05 * sc)

            blen = rng.uniform(0.48, 0.65) * sc * (0.86 if u < 0.18 else (0.94 if u > 0.85 else 1.06))
            bw = rng.uniform(0.040, 0.052) * sc
            arch = 0.05 if u > 0.35 else -0.05
            mid_c = dry_skirts[k % 2] if u < 0.10 else rosette_greens[(k + ti) % len(rosette_greens)]
            base_c = lerp_rgb(rosette_dark, mid_c, 0.35)
            # Soft radial normal blending for lush cohesive Mojave crown modeling!
            m.add_3d_blade(
                orig,
                b_rot,
                [
                    (0.00, 0.00, bw * 0.90, 0.009 * sc, 0.020 * sc),
                    (blen * 0.48, blen * arch, bw * 0.78, 0.008 * sc, 0.014 * sc),
                ],
                Vector((blen, 0.0, blen * arch * 0.6)),
                base_c,
                mid_c,
                dagger_tip,
                mat=MAT_LEAF,
                smooth_group=sg,
                norm_hint=(r_dir, 0.38),
            )
            sg += 1

        # Optional creamy Yucca blossom panicle crowning 1 arm per Joshua tree!
        if has_bloom:
            b_base = tip + up * (0.48 * sc)
            for bk in range(5):
                ba = bk * tau / 5.0
                bdir = (up * 0.85 + (tip_basis @ Vector((cos(ba), sin(ba), 0.0))) * 0.50).normalized()
                bpos = b_base + (tip_basis @ Vector((cos(ba) * 0.055 * sc, sin(ba) * 0.055 * sc, (bk % 2) * 0.06 * sc)))
                m.add_flower_bud(bpos, bdir, 0.068 * sc, yucca_bloom, rosette_greens[1])

    return m


# ==============================================================================
# 7. COMPACT REPEATABLE GARDEN / HEDGE COMPONENTS (plain arrays for nevada_details.gd)
# ==============================================================================
def emit_simple_part(name: str, bm):
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bmesh.ops.triangulate(bm, faces=list(bm.faces))
    vol = bm.calc_volume(signed=True)
    assert all(e.is_manifold for e in bm.edges), f"{name}: non-manifold edge"
    assert vol > 1e-8, f"{name}: invalid volume {vol}"
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    assert not mesh.validate(), f"{name}: mesh validation failed"
    coords = [round(v, 5) for pt in mesh.vertices for v in (pt.co.x, pt.co.z, -pt.co.y)]
    faces = [i for f in mesh.polygons for i in reversed(list(f.vertices))]
    tris = len(faces) // 3
    print(f"PART {name:16s}: {tris:4d} tris (vol={vol:.6f})")
    return coords, faces, tris


def add_tiny_boxwood_leaf_bm(bm, origin: Vector, rot: Matrix, length: float, width: float, thick: float):
    """Compact closed manifold plump oval boxwood leaf (12 tris) extending along Blender +X (tangent to hedge!)."""
    # Local +X = leaf direction in hedge tangent plane; local -Y (= Godot +Z) = outward from hedge wall!
    pts_base = [
        Vector((0.00, 0.00, 0.00)),
        Vector((length * 0.45, -thick * 0.7, width * 0.50)),
        Vector((length * 0.45, -thick * 1.4, 0.00)),
        Vector((length * 0.45, -thick * 0.7, -width * 0.50)),
        Vector((length * 0.45, thick * 0.5, 0.00)),
        Vector((length, -thick * 0.5, 0.00)),
    ]
    v = [bm.verts.new(origin + rot @ p) for p in pts_base]
    # Closed bipyramid / plump 3D oval pillow leaf (8 tris, 100% manifold, positive volume!)
    bm.faces.new([v[0], v[2], v[1]])
    bm.faces.new([v[0], v[3], v[2]])
    bm.faces.new([v[0], v[1], v[4]])
    bm.faces.new([v[0], v[4], v[3]])
    bm.faces.new([v[5], v[1], v[2]])
    bm.faces.new([v[5], v[2], v[3]])
    bm.faces.new([v[5], v[4], v[1]])
    bm.faces.new([v[5], v[3], v[4]])


def build_hedge_sprig():
    """Asymmetric organic 5-leaf trimmed privet/boxwood twig cluster (40 tris, zero star-stamp repetition!)."""
    bm = bmesh.new()
    # Staggered irregular cluster of plump rounded boxwood leaves (offset along twig, varied angles & scales)
    # Godot +Z (= Blender -Y) points outward from the hedge wall/top.
    specs = [
        # (offset_xyz_blender, rot_y_in_plane, tilt_out_z, roll_x, len, width, thick)
        (Vector((-0.036, -0.004, -0.016)), 0.42, 0.24, 0.18, 0.072, 0.048, 0.017),
        (Vector((0.004, -0.010, -0.022)), 1.95, 0.34, -0.22, 0.068, 0.046, 0.016),
        (Vector((0.034, -0.006, 0.006)), 3.25, 0.20, 0.25, 0.074, 0.050, 0.017),
        (Vector((-0.012, -0.012, 0.026)), 4.65, 0.30, -0.15, 0.066, 0.045, 0.016),
        (Vector((0.016, -0.014, 0.018)), 0.92, 0.42, 0.10, 0.062, 0.044, 0.016),
    ]
    for off, ang, tilt_out, roll_x, ln, wd, th in specs:
        rot = Matrix.Rotation(ang, 3, "Y") @ Matrix.Rotation(tilt_out, 3, "Z") @ Matrix.Rotation(roll_x, 3, "X")
        add_tiny_boxwood_leaf_bm(bm, off, rot, ln, wd, th)
    return emit_simple_part("HEDGE_SPRIG", bm)


def build_yucca_blade():
    """Gracefully curved thick 3D narrow sword blade extending along Godot +Z (len=1.0, arch=+Y 0.24)."""
    bm = bmesh.new()
    stations = [
        (0.02, 0.01, 0.085, 0.012, 0.036),
        (0.34, 0.18, 0.095, 0.016, 0.030),
        (0.70, 0.23, 0.058, 0.010, 0.020),
    ]
    rings = []
    for gz, gy, hw, dip, th in stations:
        pts = [
            Vector((0.0, -gz, gy - dip + th * 0.5)),
            Vector((hw, -gz, gy + dip * 0.6)),
            Vector((0.0, -gz, gy - dip - th * 0.5)),
            Vector((-hw, -gz, gy + dip * 0.6)),
        ]
        rings.append([bm.verts.new(p) for p in pts])
    for i in range(len(rings) - 1):
        a, b = rings[i], rings[i + 1]
        for j in range(4):
            bm.faces.new([a[j - 1], a[j], b[j], b[j - 1]])
    bm.faces.new(rings[0][::-1])
    tip = bm.verts.new(Vector((0.0, -1.00, 0.14)))
    last = rings[-1]
    for j in range(4):
        bm.faces.new([last[j - 1], last[j], tip])
    return emit_simple_part("YUCCA_BLADE", bm)


def build_border_rock(name: str, seed: int):
    """Organic weathered desert cobblestone (flattened bottom, softly sculpted irregular dome, ~80 tris)."""
    rng = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    # Keep subdivisions=1? Subdiv 1 = 20 faces (too blocky); let's use custom 10-sided x 3-tier organic cobble (60 tris)!
    bm.free()
    bm = bmesh.new()
    ph1 = rng.uniform(0, tau)
    ph2 = rng.uniform(0, tau)
    tiers = [(-0.08, 0.88), (0.14, 1.00), (0.44, 0.82), (0.64, 0.42)]
    sides = 10
    rings = []
    for ti, (z, r_base) in enumerate(tiers):
        ring = []
        for k in range(sides):
            a = tau * k / sides + ti * 0.18
            n = 1.0 + 0.18 * cos(2.0 * a + ph1) + 0.11 * sin(3.0 * a + ph2) + 0.06 * cos(4.0 * a - ti)
            z_j = z + (0.04 * sin(3.0 * a + ph1) if 0 < ti < 3 else 0.0)
            ring.append(bm.verts.new(Vector((cos(a) * r_base * n, sin(a) * r_base * n * 0.86, z_j))))
        rings.append(ring)
    for i in range(len(rings) - 1):
        a, b = rings[i], rings[i + 1]
        for k in range(sides):
            bm.faces.new([a[k - 1], a[k], b[k], b[k - 1]])
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[-1])
    return emit_simple_part(name, bm)


# ==============================================================================
# BUILD ALL FLORA & EMIT Nachtschicht/flora_objects.gd
# ==============================================================================
builders = [
    build_suburb_tree(),
    build_saguaro(0),
    build_saguaro(1),
    build_barrel_cactus(),
    build_agave(),
    build_creosote_bush(),
    build_joshua_tree(0),
    build_joshua_tree(1),
]

out = [
    "# Generated by tools/build_flora_objects.py (Blender 4.5). Do not edit by hand.",
    "# Pre-baked Variant C outdoor flora hero meshes (positions, smooth/blended normals, sRGB colors, material IDs)",
    "# plus compact botanical components for hedges and dry garden borders.",
    "extends RefCounted",
    "",
    "const HERO_MESHES = {",
]

total_hero_tris = 0
for b in builders:
    tris_n, raw_len, b64 = b.finalize_and_pack()
    total_hero_tris += tris_n
    # Split base64 into an Array of 120-char chunks (O(1) GDScript AST depth!)
    chunks = [f'\t\t"{b64[i:i+120]}"' for i in range(0, len(b64), 120)]
    out.append(f'\t"{b.name}": [{raw_len}, [')
    out.append(",\n".join(chunks))
    out.append("\t]],")

out.append("}")
out.append("")

part_tris = 0
for pname, builder_fn in [
    ("HEDGE_SPRIG", build_hedge_sprig),
    ("YUCCA_BLADE", build_yucca_blade),
    ("BORDER_ROCK_A", lambda: build_border_rock("BORDER_ROCK_A", 7101)),
    ("BORDER_ROCK_B", lambda: build_border_rock("BORDER_ROCK_B", 7199)),
]:
    coords, faces, t_n = builder_fn()
    part_tris += t_n
    out.append(f"const {pname}_XYZ = {coords}")
    out.append(f"const {pname}_TRIS = {faces}")

assert total_hero_tris <= 38000, f"Hero flora Blender budget exceeded: {total_hero_tris}"
target = Path("Nachtschicht/flora_objects.gd")
target.write_text("\n".join(out) + "\n", encoding="utf-8")
print(f"Wrote {target} ({target.stat().st_size // 1024} KB) — hero_tris={total_hero_tris}, part_tris={part_tris}")
