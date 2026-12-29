extends RefCounted

# Local +Z points away from the wall. Uses Blender-sculpted organic blooms, buds,
# arched leaves and terracotta pots tagged for Variant C (material_library.gd).
const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const O = preload("res://plant_objects.gd")
const U = Vector3.UP
const Z = Vector3.BACK
const X = Vector3.RIGHT
const GREEN = ["38583c", "547240", "466537", "6a8048", "435e39", "718244"]

static func add_mesh(m, origin: Vector3, rot: Basis, scale_v: Vector3, xyz: Array, faces: Array, tint, finish: int):
	m.ink(tint, finish)
	var xform = rot * Basis.from_scale(scale_v)
	for i in range(0, faces.size(), 3):
		var pts = PackedVector3Array()
		for j in 3:
			var n = faces[i + j] * 3
			pts.append(origin + xform * Vector3(xyz[n], xyz[n + 1], xyz[n + 2]))
		var normal = (pts[2] - pts[0]).cross(pts[1] - pts[0]).normalized()
		for pt in pts:
			m.indices.append(m.verts.size())
			m.vertex(pt, normal)

static func leaf_arch(m, p: Vector3, dir: Vector3, width: float, rise: float, tone):
	var length = dir.length()
	if length < 0.01:
		return
	var fwd = dir / length
	var lat = U.cross(fwd).normalized()
	if lat.length_squared() < 0.01:
		lat = X
	var b = Basis(lat, U, fwd)
	var sx = width / 0.22
	var sy = rise / 0.34
	add_mesh(m, p, b, Vector3(sx, sy, length), O.LEAF_ARCH_XYZ, O.LEAF_ARCH_TRIS, tone, C.LEAF)

static func bloom(m, root: Vector3, head: Vector3, tilt: Basis, tone, radius: float, clustered: bool = false):
	# Smooth matte botanical stem (C.PAPER = 100% noise reduction) with natural slight curve.
	var joint = root.lerp(head, .54) - tilt.z * .016
	m.rod(root, joint, .0048, "4a6639", C.PAPER, 5)
	m.rod(joint, head, .0038, "5e7a3f", C.PAPER, 5)
	var sv = Vector3(radius, radius, radius)
	add_mesh(m, head, tilt, sv, O.BLOOM_CALYX_XYZ, O.BLOOM_CALYX_TRIS, "4c6a38", C.LEAF)
	if clustered:
		add_mesh(m, head, tilt, sv * 1.04, O.BLOOM_CLUSTER_XYZ, O.BLOOM_CLUSTER_TRIS, tone, C.PAPER)
	else:
		add_mesh(m, head, tilt, sv, O.BLOOM_CUP_XYZ, O.BLOOM_CUP_TRIS, tone, C.PAPER)
	var center_col = "c4872c" if clustered else "cf9a34"
	add_mesh(m, head, tilt, sv, O.BLOOM_CENTER_XYZ, O.BLOOM_CENTER_TRIS, center_col, H.PAINT)

static func bud(m, branch_pt: Vector3, tip: Vector3, tone, radius: float):
	m.rod(branch_pt, tip, .0034, "56733c", C.PAPER, 5)
	var fwd = (tip - branch_pt).normalized()
	var up_ref = X if absf(fwd.y) > 0.92 else U
	var right = up_ref.cross(fwd).normalized()
	var up_v = fwd.cross(right).normalized()
	var b = Basis(right, up_v, fwd)
	var sv = Vector3(radius, radius, radius)
	add_mesh(m, tip, b, sv, O.BLOOM_CALYX_XYZ, O.BLOOM_CALYX_TRIS, "4c6a38", C.LEAF)
	add_mesh(m, tip, b, sv * 0.95, O.BLOOM_BUD_XYZ, O.BLOOM_BUD_TRIS, tone, C.PAPER)

static func bed(m, rng, s: int, width: float, depth: float, window: bool, origin: Vector3 = Vector3.ZERO):
	# Matte organic soil crumbs (C.SOIL) breaking up the bare soil between plants.
	var soil = RandomNumberGenerator.new()
	soil.seed = 234 + s
	for j in (96 if window else 116):
		var spot = Vector3(soil.randf_range(-.48, .48) * width, 0., soil.randf_range(-.45, .45) * depth)
		m.cyl(origin + spot + U * .0025, soil.randf_range(.006, .014), .005, ["5a3c29", "3a281d", "6d4d37"][j % 3], C.SOIL, H.VERTICAL, 5)
	# Warm, calibrated 1957 palettes that keep petal modelling even in direct midday sun on OpenGL.
	var palette = ["c4503a", "ccb386", "9a362a", "c68234"] if s < 0 else ["963848", "cbb082", "c26536", "c28c38"]
	var cols = 13 if window else 8
	var rows = 1 if window else 2
	# Keep strict wall/sill clearances verified by tests/house_props.gd:
	# window: z > -0.066 for y>=0.259 (z > -0.26 below); garden: z > -0.195 for y>=0.1595 (z > -0.389 below).
	var leaf_min_z = -0.045 if window else -0.170
	var head_min_z = 0.042 if window else -0.078
	for i in cols:
		for row in rows:
			var u = (i + .5 + rng.randf_range(-.12, .12)) / cols - .5
			var x = u * width
			var z = .048 if window else (row - .5) * depth * .34 + .044
			var root = Vector3(x, 0., z + rng.randf_range(-.020, .020))
			m.cyl(origin + root + U * .001, .068 if window else .074, .002, "33241c", C.SOIL, H.VERTICAL, 8)
			var size = rng.randf_range(.85, 1.07) * (.80 if window else 1.0)
			for j in 5:
				var a = j * TAU / 5. + rng.randf_range(-.28, .28)
				var dir = Vector3(cos(a), 0., sin(a)) * size * rng.randf_range(.118, .185)
				var target_z = origin.z + root.z + dir.z
				if target_z < leaf_min_z:
					dir.z = leaf_min_z - origin.z - root.z
				if dir.length() < 0.035:
					dir = Vector3(cos(a) * .08, 0., maxf(.04, dir.z))
				leaf_arch(m, origin + root, dir, .042 * size, rng.randf_range(.095, .175) * size, GREEN[rng.randi() % GREEN.size()])
			var stem = Vector3(rng.randf_range(-.026, .026), rng.randf_range(.235, .375) * size, .068 if window else rng.randf_range(-.020, .035))
			if not window and row == 0:
				stem.y += .072
				stem.z = maxf(stem.z, .024)
			var head = origin + root + stem
			if head.z < head_min_z:
				head.z = head_min_z
			var tilt = Basis(U, rng.randf_range(-.95, .95)) * Basis(X, rng.randf_range(-1.18, -.34))
			var tone = palette[(i + row * 2) % palette.size()]
			var rad = size * rng.randf_range(.066, .086)
			bloom(m, origin + root, head, tilt, tone, rad, (i + row) % 3 == 0)
			# Add an organic side bud on alternate stems for natural botanical rhythm.
			if (i + row) % 2 == 0:
				var mid = (origin + root).lerp(head, .52)
				var side_dir = Vector3(rng.randf_range(-.045, .045), rng.randf_range(.055, .095), rng.randf_range(.015, .048))
				var bud_tip = mid + side_dir
				if bud_tip.z < head_min_z:
					bud_tip.z = head_min_z
				bud(m, mid, bud_tip, Color(tone).darkened(.08), rad * .54)

static func pot(m, p: Vector3, tint):
	# Blender-sculpted ceramic/terracotta planter + mounded soil + 8 gracefully arched leaves.
	add_mesh(m, p, Basis.IDENTITY, Vector3.ONE, O.TERRACOTTA_POT_XYZ, O.TERRACOTTA_POT_TRIS, tint, C.CERAMIC)
	add_mesh(m, p, Basis.IDENTITY, Vector3.ONE, O.POT_SOIL_XYZ, O.POT_SOIL_TRIS, "463326", C.SOIL)
	for j in 8:
		var a = j * 2.3999
		var reach = .148 - j * .007
		var dir = Vector3(cos(a), 0., sin(a)) * reach
		leaf_arch(m, p + U * .156, dir, .034, .092 + j * .008, GREEN[j % GREEN.size()])
