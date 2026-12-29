extends SceneTree
# Verify Blender botanical & outdoor flora meshes, Variant C bindings on all plants/gardens/flora,
# and hedge curb clearance on both Forward+ and Chromebook profiles.

const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const O = preload("res://plant_objects.gd")
const FO = preload("res://flora_objects.gd")
const FM = preload("res://flora_mesh.gd")
const P = preload("res://house_plants.gd")

var errors = 0

func check(ok: bool, label: String):
	if not ok:
		errors += 1
		push_error(label)

func check_part(xyz: Array, faces: Array, label: String) -> int:
	var m = H.new()
	P.add_mesh(m, Vector3.ZERO, Basis.IDENTITY, Vector3.ONE, xyz, faces, "ffffff", C.LEAF)
	var vol = 0.0
	var valid = true
	for i in range(0, m.indices.size(), 3):
		var a = m.verts[m.indices[i]]
		var b = m.verts[m.indices[i + 1]]
		var c = m.verts[m.indices[i + 2]]
		vol += a.dot(c.cross(b)) / 6.0
		valid = valid and (c - a).cross(b - a).normalized().dot(m.normals[m.indices[i]]) > 0.999
	check(valid and vol > 1e-8, "Blender plant/flora mesh winding/volume: " + label)
	return faces.size() / 3

func _initialize():
	run.call_deferred()

func run():
	var tris = (
		check_part(O.BLOOM_CUP_XYZ, O.BLOOM_CUP_TRIS, "BLOOM_CUP")
		+ check_part(O.BLOOM_CLUSTER_XYZ, O.BLOOM_CLUSTER_TRIS, "BLOOM_CLUSTER")
		+ check_part(O.BLOOM_CENTER_XYZ, O.BLOOM_CENTER_TRIS, "BLOOM_CENTER")
		+ check_part(O.BLOOM_CALYX_XYZ, O.BLOOM_CALYX_TRIS, "BLOOM_CALYX")
		+ check_part(O.BLOOM_BUD_XYZ, O.BLOOM_BUD_TRIS, "BLOOM_BUD")
		+ check_part(O.LEAF_ARCH_XYZ, O.LEAF_ARCH_TRIS, "LEAF_ARCH")
		+ check_part(O.TERRACOTTA_POT_XYZ, O.TERRACOTTA_POT_TRIS, "TERRACOTTA_POT")
		+ check_part(O.POT_SOIL_XYZ, O.POT_SOIL_TRIS, "POT_SOIL")
	)
	check(tris <= 1300, "Blender plant budget exceeded: %d" % tris)

	var flora_part_tris = (
		check_part(FO.HEDGE_SPRIG_XYZ, FO.HEDGE_SPRIG_TRIS, "HEDGE_SPRIG")
		+ check_part(FO.YUCCA_BLADE_XYZ, FO.YUCCA_BLADE_TRIS, "YUCCA_BLADE")
		+ check_part(FO.BORDER_ROCK_A_XYZ, FO.BORDER_ROCK_A_TRIS, "BORDER_ROCK_A")
		+ check_part(FO.BORDER_ROCK_B_XYZ, FO.BORDER_ROCK_B_TRIS, "BORDER_ROCK_B")
	)
	check(flora_part_tris <= 300, "Blender flora part budget exceeded: %d" % flora_part_tris)

	var town = preload("res://town.gd").new()
	root.add_child(town)
	town.build(9214)

	var ext = C.exterior_material()
	var cache: Dictionary = H.cache
	for key in ["entry garden -1", "entry garden 1", "sill -1", "sill 1"]:
		check(cache.has(key), "Missing planter mesh: " + key)
		var uvs: PackedVector2Array = cache[key].surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
		var ids := {}
		for uv in uvs:
			ids[roundi(uv.x)] = true
		for req in [C.LEAF, C.SOIL, C.PAPER, H.PAINT]:
			check(ids.has(req), "%s missing Variant C profile %d" % [key, req])

	# Verify all 8 Blender hero outdoor flora meshes decoded cleanly with valid normals & Variant C profiles.
	var hero_keys = [
		"suburb tree", "saguaro a", "saguaro b", "barrel cactus",
		"desert scrub a", "desert scrub b", "joshua a", "joshua b"
	]
	var hero_tris = 0
	for hkey in hero_keys:
		check(cache.has(hkey) and cache[hkey] != null, "Missing Blender hero flora mesh: " + hkey)
		var arr = cache[hkey].surface_get_arrays(0)
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
		hero_tris += idx.size() / 3
		check(idx.size() >= 3000, "Hero flora mesh too coarse (%s): %d tris" % [hkey, idx.size() / 3])
		var bad_n = 0
		for n in norms:
			if absf(n.length() - 1.0) > 0.02:
				bad_n += 1
		check(bad_n == 0, "%s has %d non-unit normals" % [hkey, bad_n])
		var ids := {}
		for uv in uvs:
			ids[roundi(uv.x)] = true
		check(ids.has(C.LEAF), "%s missing C.LEAF profile" % hkey)
	check(hero_tris <= 38000, "Blender hero flora budget exceeded: %d" % hero_tris)

	# Verify exterior Variant C material on planters, hedges, borders, trees & cacti.
	var flora_meshes := {}
	for key in ["entry garden -1", "entry garden 1", "sill -1", "sill 1"] + hero_keys:
		if cache.has(key) and cache[key] != null:
			flora_meshes[cache[key]] = key
	for key in cache:
		if key.begins_with("privet ") or key.begins_with("dry border "):
			flora_meshes[cache[key]] = key

	var matched := {}
	for node in town.get_children():
		if node is MeshInstance3D and flora_meshes.has(node.mesh):
			check(node.material_override == ext, "Plant mesh missing Variant C exterior material: " + flora_meshes[node.mesh])
			matched[flora_meshes[node.mesh]] = true
		elif node is MultiMeshInstance3D and node.multimesh and flora_meshes.has(node.multimesh.mesh):
			check(node.material_override == ext, "Flora MultiMesh missing Variant C exterior material: " + flora_meshes[node.multimesh.mesh])
			matched[flora_meshes[node.multimesh.mesh]] = true
	check(matched.size() >= 14, "Expected >=14 Variant C plant/flora meshes bound, got %d" % matched.size())

	# Verify hedge leaves stay clear of the y=0..0.14 wooden landscape curb.
	var curb_clips = 0
	for key in cache:
		if not key.begins_with("privet "):
			continue
		var verts: PackedVector3Array = cache[key].surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in verts:
			if v.y < 0.145:
				curb_clips += 1
	check(curb_clips == 0, "Hedge leaves clipping below wooden curb (y<0.145): %d verts" % curb_clips)

	print("Plant & Outdoor Flora Variant C OK: plant_tris=%d hero_flora_tris=%d part_tris=%d bound_meshes=%d errors=%d" % [
		tris, hero_tris, flora_part_tris, matched.size(), errors
	])
	quit(1 if errors else 0)
