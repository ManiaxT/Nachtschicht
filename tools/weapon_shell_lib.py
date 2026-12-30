"""Shared Blender 4.5 exterior weapon-shell library for Nachtschicht.

Follows the exact conventions of tools/build_m4_shell.py:
- Run in Blender background mode only: blender -b --factory-startup --python-exit-code 1 -P ...
- Coordinates in Blender millimeters (X, Y, Z):
    -X = muzzle (Godot -Z), +Y = right (Godot +X), +Z = up (Godot +Y).
- Every solid is closed manifold, smooth-shaded, BEVEL + WEIGHTED_NORMAL(weight=75).
- Vertex AO is baked via BVHTree strictly within each rigid assembly (never across joints).
- Binary deflate+base64 export into Nachtschicht/weapon_shells_<class>.gd.
"""
import base64
import math
import struct
import zlib
from pathlib import Path

import bmesh
import bpy
from mathutils import Euler, Vector
from mathutils.bvhtree import BVHTree

if not bpy.app.background:
    raise SystemExit("Run in Blender background mode only")

# Workshop material IDs (must match Nachtschicht/workshop.gd).
STEEL = 0
RUBBER = 1
BRASS = 2
ENAMEL = 3
WOOD = 4
CHROME = 5
LIGHT = 6
CLOTH = 8
PAINT = 9
GLASS = 10
SATIN = 12

ROOT = Path(__file__).resolve().parents[1]


def clear_scene():
    data = bpy.data
    for obj in list(data.objects):
        data.objects.remove(obj, do_unlink=True)
    for mesh in list(data.meshes):
        if mesh.users == 0:
            data.meshes.remove(mesh)
    for mat in list(data.materials):
        if mat.users == 0:
            data.materials.remove(mat)


class WeaponBuilder:
    """Builds one weapon's rigid assemblies in Blender mm space."""

    def __init__(self, style, palette):
        self.style = style
        # palette: {tone_key: (hex_rrggbb, material_kind)}
        self.palette = palette
        self.assemblies = {}  # name -> [objects]
        self.current = None
        self.tri_counts = {}
        self._seq = 0

    def assembly(self, name):
        self.current = name
        self.assemblies.setdefault(name, [])
        self.tri_counts.setdefault(name, 0)
        return self

    def _finish_obj(self, tone, verts, faces, bevel):
        assert self.current is not None, "Call builder.assembly(name) first"
        assert tone in self.palette, f"Unknown tone '{tone}' for {self.style}"
        self._seq += 1
        name = f"{self.style}__{self.current}__{self._seq:04d}_{tone}"
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        for f in bm.faces:
            f.smooth = True
        bm.to_mesh(mesh)
        bm.clear()

        obj = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        obj["tone"] = tone
        obj["style"] = self.style
        obj["assembly"] = self.current

        bpy.context.view_layer.objects.active = obj
        if bevel > 0.0:
            mod = obj.modifiers.new("edge", "BEVEL")
            mod.width = float(bevel)
            mod.segments = 1 if bevel < 0.9 else 2
            mod.limit_method = "NONE"
            mod.use_clamp_overlap = True
        wn = obj.modifiers.new("normal", "WEIGHTED_NORMAL")
        wn.weight = 75
        for mod in list(obj.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)

        bm.from_mesh(mesh)
        assert len(bm.edges) > 0, f"Empty mesh for {name}"
        non_m = [e for e in bm.edges if not e.is_manifold]
        assert not non_m, f"Non-manifold edges ({len(non_m)}) in {name}"
        bm.free()

        mesh.calc_loop_triangles()
        self.tri_counts[self.current] += len(mesh.loop_triangles)
        self.assemblies[self.current].append(obj)
        return obj

    def part(self, tone, pts, half_w, bevel=1.2, y=0.0, ax=False):
        """Extrude a closed 2D profile.

        ax=False: pts are (x, z) side profile, extruded along Y in [y-half_w, y+half_w].
        ax=True:  pts are (y, z) cross-section, extruded along X in [y-half_w, y+half_w].
        """
        n = len(pts)
        assert n >= 3
        hw = float(half_w)
        c = float(y)
        if ax:
            verts = [(h, p[0], p[1]) for h in (c - hw, c + hw) for p in pts]
        else:
            verts = [(p[0], h, p[1]) for h in (c - hw, c + hw) for p in pts]
        faces = [list(range(n)), list(range(n, 2 * n))]
        for i in range(n):
            j = (i + 1) % n
            faces.append([i, j, j + n, i + n])
        return self._finish_obj(tone, verts, faces, bevel)

    def bar(self, tone, x0, x1, z0, z1, half_w, bevel=1.0, y=0.0, skew=0.0):
        """Beveled side-profile rectangle with optional top X skew."""
        pts = [(x0, z0), (x1, z0), (x1 + skew, z1), (x0 + skew, z1)]
        return self.part(tone, pts, half_w, bevel, y=y, ax=False)

    def box(self, tone, cx, cy, cz, sx, sy, sz, bevel=1.0):
        """Axis-aligned beveled box centered at (cx, cy, cz) with full sizes (sx, sy, sz)."""
        hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
        return self.part(
            tone,
            [(cx - hx, cz - hz), (cx + hx, cz - hz), (cx + hx, cz + hz), (cx - hx, cz + hz)],
            hy,
            bevel,
            y=cy,
            ax=False,
        )

    def box_rot(self, tone, cx, cy, cz, sx, sy, sz, rx=0.0, ry=0.0, rz=0.0, bevel=0.9):
        """Rotated beveled box (Euler degrees in Blender XYZ)."""
        hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
        local = [
            Vector((-hx, -hy, -hz)),
            Vector((hx, -hy, -hz)),
            Vector((hx, hy, -hz)),
            Vector((-hx, hy, -hz)),
            Vector((-hx, -hy, hz)),
            Vector((hx, -hy, hz)),
            Vector((hx, hy, hz)),
            Vector((-hx, hy, hz)),
        ]
        rot = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), "XYZ").to_matrix()
        center = Vector((cx, cy, cz))
        verts = [tuple(center + rot @ v) for v in local]
        faces = [
            [0, 3, 2, 1],
            [4, 5, 6, 7],
            [0, 1, 5, 4],
            [2, 3, 7, 6],
            [1, 2, 6, 5],
            [3, 0, 4, 7],
        ]
        return self._finish_obj(tone, verts, faces, bevel)

    def shell(self, tone, x0, x1, hw, z_bot, z_top, bevel=1.8, c_bot=7.0, c_top=9.0):
        """Octagonal barrel-axis shroud or handguard spanning X in [x0, x1]."""
        hw = float(hw)
        cb = min(float(c_bot), hw * 0.6, (z_top - z_bot) * 0.42)
        ct = min(float(c_top), hw * 0.6, (z_top - z_bot) * 0.42)
        pts = [
            (-hw, z_bot + cb),
            (cb - hw, z_bot),
            (hw - cb, z_bot),
            (hw, z_bot + cb),
            (hw, z_top - ct),
            (hw - ct, z_top),
            (ct - hw, z_top),
            (-hw, z_top - ct),
        ]
        return self.part(tone, pts, (x1 - x0) * 0.5, bevel, y=(x0 + x1) * 0.5, ax=True)

    @staticmethod
    def oct_ring(hw_bot, hw_top, z_bot, z_top, c_bot=5.0, c_top=6.0):
        """Helper returning an 8-point (y, z) cross-section ring for loft()."""
        h = z_top - z_bot
        cb = min(c_bot, hw_bot * 0.72, h * 0.42)
        ct = min(c_top, hw_top * 0.72, h * 0.42)
        return [
            (-hw_bot, z_bot + cb),
            (-hw_bot + cb, z_bot),
            (hw_bot - cb, z_bot),
            (hw_bot, z_bot + cb),
            (hw_top, z_top - ct),
            (hw_top - ct, z_top),
            (-hw_top + ct, z_top),
            (-hw_top, z_top - ct),
        ]

    def loft(self, tone, stations, bevel=1.0):
        """Closed multi-station loft along X.

        stations = [(x_mm, [(y_mm, z_mm), ...]), ...] with equal ring lengths >= 3.
        """
        assert len(stations) >= 2
        n = len(stations[0][1])
        assert n >= 3
        verts = []
        for x_mm, ring in stations:
            assert len(ring) == n
            for y_mm, z_mm in ring:
                verts.append((float(x_mm), float(y_mm), float(z_mm)))
        faces = [list(range(n))]
        last = (len(stations) - 1) * n
        faces.append(list(range(last, last + n)))
        for s in range(len(stations) - 1):
            a = s * n
            b = (s + 1) * n
            for i in range(n):
                j = (i + 1) % n
                faces.append([a + i, a + j, b + j, b + i])
        return self._finish_obj(tone, verts, faces, bevel)

    def loft_oct(self, tone, stations, bevel=1.1):
        """Shorthand loft of octagonal stations: (x, hw_bot, hw_top, z_bot, z_top, c_bot, c_top)."""
        rings = [(st[0], self.oct_ring(*st[1:])) for st in stations]
        return self.loft(tone, rings, bevel)

    def cyl(self, tone, x0, x1, cy, cz, r, segs=22, bevel=0.8):
        """Longitudinal closed beveled cylinder along X (Godot Z)."""
        pts = [
            (cy + math.cos(i * math.tau / segs) * r, cz + math.sin(i * math.tau / segs) * r)
            for i in range(segs)
        ]
        return self.part(tone, pts, (x1 - x0) * 0.5, bevel, y=(x0 + x1) * 0.5, ax=True)

    def cyl_taper(self, tone, stations, cy=0.0, cz=0.0, segs=22, bevel=0.6):
        """Turned solid along X: stations = [(x_mm, r_mm), ...]."""
        rings = []
        for x_mm, r in stations:
            ring = [
                (cy + math.cos(i * math.tau / segs) * r, cz + math.sin(i * math.tau / segs) * r)
                for i in range(segs)
            ]
            rings.append((x_mm, ring))
        return self.loft(tone, rings, bevel)

    def cyl_y(self, tone, cx, cz, y0, y1, r, segs=16, bevel=0.5):
        """Lateral closed beveled cylinder along Y (Godot X)."""
        pts = [
            (cx + math.cos(i * math.tau / segs) * r, cz + math.sin(i * math.tau / segs) * r)
            for i in range(segs)
        ]
        return self.part(tone, pts, (y1 - y0) * 0.5, bevel, y=(y0 + y1) * 0.5, ax=False)

    def cyl_z(self, tone, cx, cy, z0, z1, r, segs=16, bevel=0.5):
        """Vertical closed beveled cylinder along Z (Godot Y)."""
        n = segs
        verts = []
        for z in (z0, z1):
            for i in range(n):
                a = i * math.tau / n
                verts.append((cx + math.cos(a) * r, cy + math.sin(a) * r, z))
        faces = [list(range(n)), list(range(n, 2 * n))]
        for i in range(n):
            j = (i + 1) % n
            faces.append([i, j, j + n, i + n])
        return self._finish_obj(tone, verts, faces, bevel)

    def rod(self, tone, p0, p1, r, segs=10, bevel=0.35):
        """Closed beveled cylinder rod between two 3D points p0 and p1 in Blender mm."""
        a = Vector(p0)
        b = Vector(p1)
        vec = b - a
        length = vec.length
        assert length > 0.1
        axis = vec.normalized()
        up = Vector((0, 0, 1)) if abs(axis.z) < 0.92 else Vector((1, 0, 0))
        u = axis.cross(up).normalized()
        v = axis.cross(u).normalized()
        n = segs
        verts = []
        for pt in (a, b):
            for i in range(n):
                ang = i * math.tau / n
                verts.append(tuple(pt + (u * math.cos(ang) + v * math.sin(ang)) * r))
        faces = [list(range(n)), list(range(n, 2 * n))]
        for i in range(n):
            j = (i + 1) % n
            faces.append([i, j, j + n, i + n])
        return self._finish_obj(tone, verts, faces, bevel)

    def ring_x(self, tone, x0, x1, cy, cz, r_out, r_in, segs=24, bevel=0.5):
        """Closed manifold hollow ring/tube along X (Godot Z)."""
        n = segs
        verts = []
        for x in (x0, x1):
            for r in (r_out, r_in):
                for i in range(n):
                    a = i * math.tau / n
                    verts.append((x, cy + math.cos(a) * r, cz + math.sin(a) * r))
        # Rings: 0=x0_out, 1=x0_in, 2=x1_out, 3=x1_in
        o0, i0, o1, i1 = 0, n, 2 * n, 3 * n
        faces = []
        for k in range(n):
            kn = (k + 1) % n
            faces.append([o0 + k, o0 + kn, o1 + kn, o1 + k])  # outer wall
            faces.append([i0 + kn, i0 + k, i1 + k, i1 + kn])  # inner wall
            faces.append([o0 + kn, o0 + k, i0 + k, i0 + kn])  # x0 cap
            faces.append([o1 + k, o1 + kn, i1 + kn, i1 + k])  # x1 cap
        return self._finish_obj(tone, verts, faces, bevel)


def _ao_visibility(tree, p, n):
    q = n.to_track_quat("Z", "Y")
    value = 0.0
    for i in range(32):
        r = math.sqrt((i + 0.5) / 32.0)
        a = i * 2.39996323
        d = q @ Vector((r * math.cos(a), r * math.sin(a), math.sqrt(1.0 - r * r)))
        dist = tree.ray_cast(p + n * 0.04, d, 13.0)[3]
        if dist is not None:
            value += 1.0 - dist / 13.0
    return round(255 * (1.0 - 0.39 * value / 32.0))


def _encode_assembly(objects, palette):
    points, faces = [], []
    for obj in objects:
        mesh = obj.data
        mesh.calc_loop_triangles()
        base = len(points)
        faces.extend(tuple(base + i for i in f.vertices) for f in mesh.loop_triangles)
        points.extend(v.co for v in mesh.vertices)
    tree = BVHTree.FromPolygons(points, faces, all_triangles=True)

    buf = bytearray()
    buf.extend(struct.pack("<H", len(objects)))
    total_tris = len(faces)
    for obj in objects:
        mesh = obj.data
        hex_col, kind = palette[obj["tone"]]
        rgb = bytes.fromhex(hex_col)
        unique = {}
        verts_data = []
        indices = []
        for f in mesh.loop_triangles:
            # Blender (X, Y, Z) -> Godot (Y, Z, X), reversed loop winding for CW front faces.
            for j in reversed(f.loops):
                p = mesh.vertices[mesh.loops[j].vertex_index].co
                n = mesh.corner_normals[j].vector.normalized()
                assert n.length > 0.99
                key = (
                    round(p.y * 100.0),
                    round(p.z * 100.0),
                    round(p.x * 100.0),
                    max(-32767, min(32767, round(n.y * 32767.0))),
                    max(-32767, min(32767, round(n.z * 32767.0))),
                    max(-32767, min(32767, round(n.x * 32767.0))),
                )
                idx = unique.get(key)
                if idx is None:
                    idx = len(unique)
                    assert idx < 65535, f"Too many vertices in {obj.name}"
                    unique[key] = idx
                    ao = _ao_visibility(tree, p, n)
                    verts_data.append((*key, ao))
                indices.append(idx)

        buf.extend(struct.pack("<BBBBHI", rgb[0], rgb[1], rgb[2], kind, len(verts_data), len(indices)))
        for px, py, pz, nx, ny, nz, ao in verts_data:
            buf.extend(struct.pack("<iiihhhB", px, py, pz, nx, ny, nz, ao))
        buf.extend(struct.pack(f"<{len(indices)}H", *indices))

    raw = bytes(buf)
    comp = zlib.compress(raw, 9)
    b64 = base64.b64encode(comp).decode("ascii")
    chunks = [b64[i : i + 120] for i in range(0, len(b64), 120)]
    return len(raw), chunks, total_tris


def _assign_preview_materials(builders):
    created = {}
    for b in builders:
        for key, (hex_col, kind) in b.palette.items():
            mat_name = f"{b.style}_{key}"
            mat = created.get(mat_name)
            if mat is None:
                mat = bpy.data.materials.new(mat_name)
                mat.diffuse_color = [pow(v / 255.0, 2.2) for v in bytes.fromhex(hex_col)] + [1.0]
                mat.roughness = 0.62 if kind == RUBBER else (0.45 if kind == WOOD else (0.20 if kind == CHROME else 0.34))
                mat.metallic = 0.0 if kind in (RUBBER, WOOD, PAINT, CLOTH) else (0.92 if kind == CHROME else 0.75)
                created[mat_name] = mat
        for objs in b.assemblies.values():
            for obj in objs:
                obj.data.materials.append(created[f"{b.style}_{obj['tone']}"])


def export_class(class_name, blend_name, builders):
    """Exports all WeaponBuilders in a class to weapon_shells_<class_name>.gd and output/Waffen/<blend_name>.blend."""
    dst = ROOT / "Nachtschicht" / f"weapon_shells_{class_name}.gd"
    blend_path = ROOT / "output" / "Waffen" / f"{blend_name}.blend"
    blend_path.parent.mkdir(parents=True, exist_ok=True)

    _assign_preview_materials(builders)

    lines = [
        f"# Generated by tools/build_weapons_{class_name}.py (Blender 4.5).",
        "# Packed binary weapon shells: position (0.01mm s32), normal (s16), vertex AO (u8).",
        "extends RefCounted",
        "const SHELLS = {",
    ]
    grand_tris = 0
    for b in builders:
        lines.append(f'\t"{b.style}": {{')
        w_tris = 0
        for asm_name in sorted(b.assemblies.keys()):
            objs = b.assemblies[asm_name]
            raw_len, chunks, t_count = _encode_assembly(objs, b.palette)
            w_tris += t_count
            grand_tris += t_count
            lines.append(f'\t\t"{asm_name}": [{raw_len}, [')
            for ch in chunks:
                lines.append(f'\t\t\t"{ch}",')
            lines.append("\t\t]],")
        lines.append("\t},")
        print(f"  [{class_name}] {b.style}: {w_tris} tris ({dict(b.tri_counts)})")
    lines.append("}")
    dst.write_text("\n".join(lines) + "\n", encoding="utf-8")

    # Spread weapons apart along Blender Y for clean inspection in the .blend file.
    for idx, b in enumerate(builders):
        offset_y = (idx - (len(builders) - 1) * 0.5) * 260.0
        for objs in b.assemblies.values():
            for obj in objs:
                obj.location.y += offset_y

    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(blend_path), compress=True)
    size_kb = dst.stat().st_size / 1024.0
    print(f"Exported {class_name}: {len(builders)} weapons, {grand_tris} tris total, {size_kb:.1f} KB -> {dst.name}")
