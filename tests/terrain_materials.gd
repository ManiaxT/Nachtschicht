extends SceneTree
# Verify Step 4 (Terrain, Asphalt/Markings, Sidewalks, Mojave Sand, Blender Stratified Rocks, Mountains & Sky on Variant C)
# on both Forward+ and Chromebook profiles.

const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const TM = preload("res://terrain_mesh.gd")
const TO = preload("res://terrain_objects.gd")

var errors = 0

func check(ok: bool, label: String):
	if not ok:
		errors += 1
		push_error(label)

func check_rock(key: String) -> int:
	var mesh := TM.ensure(key)
	check(mesh != null and mesh.get_surface_count() == 1, "Failed to decode rock mesh: " + key)
	if mesh == null:
		return 0
	var arr := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var tris := verts.size() / 3
	check(tris > 100 and verts.size() == norms.size() and verts.size() == uvs.size(), "Invalid rock arrays: " + key)
	var vol := 0.0
	var bad_n := 0
	var bad_uv := 0
	for i in range(0, verts.size(), 3):
		var a := verts[i]
		var b := verts[i + 1]
		var c := verts[i + 2]
		vol += a.dot(c.cross(b)) / 6.0
		var fn := (c - a).cross(b - a).normalized()
		for j in 3:
			var n := norms[i + j]
			if absf(n.length() - 1.0) > 0.02 or fn.dot(n) < 0.25:
				bad_n += 1
			if int(round(uvs[i + j].x)) != C.ROCK:
				bad_uv += 1
	check(vol > 1.0, "Rock signed volume too small for %s: %.4f" % [key, vol])
	check(bad_n == 0, "Invalid/flipped rock normals for %s: %d" % [key, bad_n])
	check(bad_uv == 0, "Rock UV material tag mismatch for %s: %d" % [key, bad_uv])
	return tris

func _initialize():
	run.call_deferred()

func run():
	check(C.ROCK == 30 and C.PROFILES.size() >= 31, "Missing Variant C ROCK material profile")
	check(C.PROFILES[C.ROCK][0] >= 0.80 and C.PROFILES[C.ROCK][1] == 0.0, "ROCK profile must be matte non-metallic")

	var rock_tris := check_rock("desert rock a") + check_rock("desert rock b") + check_rock("desert rock c")
	check(rock_tris == TO.DESERT_ROCK_A_TRIS + TO.DESERT_ROCK_B_TRIS + TO.DESERT_ROCK_C_TRIS, "Rock triangle count mismatch")
	check(rock_tris <= 3600, "Rock triangle budget exceeded: %d" % rock_tris)

	var town = preload("res://town.gd").new()
	root.add_child(town)
	town.build(9214)

	var ext = C.exterior_material()
	var rock_meshes := [H.cache.get("desert rock a"), H.cache.get("desert rock b"), H.cache.get("desert rock c")]
	var rock_nodes := 0
	var rock_instances := 0
	var bad_rock_bindings := 0
	var found_ground := false
	for ch in town.get_children():
		if ch is MultiMeshInstance3D and ch.multimesh != null and rock_meshes.has(ch.multimesh.mesh):
			rock_nodes += 1
			rock_instances += ch.multimesh.instance_count
			var bounds = ch.multimesh.mesh.get_aabb()
			var travel = AABB(town.silo_pad.root.position-Vector3(9.3,0.,4.4),Vector3(18.6,1.1,8.8))
			for i in ch.multimesh.instance_count:
				check(not travel.intersects(ch.multimesh.get_instance_transform(i)*bounds), "Outcrop crosses open silo door")
			if ch.material_override != ext:
				bad_rock_bindings += 1
				check(false, "Desert rock MultiMesh missing Variant C exterior_material")
		elif ch is MeshInstance3D and ch.mesh is PlaneMesh and ch.mesh.material is ShaderMaterial:
			var sh: Shader = ch.mesh.material.shader
			if sh != null and sh.resource_path.ends_with("suburb.gdshader"):
				found_ground = true

	check(rock_nodes == 3, "Expected 3 desert rock MultiMesh nodes, got %d" % rock_nodes)
	check(rock_instances == 56, "Expected 56 placed desert rock outcrops, got %d" % rock_instances)
	check(bad_rock_bindings == 0, "Bad rock bindings: %d" % bad_rock_bindings)
	check(found_ground, "Missing suburb.gdshader ground plane")
	check(town.mesa_mat != null and town.mesa_mat.shader.resource_path.ends_with("mesa.gdshader"), "Missing mesa.gdshader")

	var sky_mat: ShaderMaterial = town.environment.sky.sky_material
	check(sky_mat != null and sky_mat.shader.resource_path.ends_with("fallout.gdshader"), "Missing fallout.gdshader sky")
	check(bool(sky_mat.get_shader_parameter("compact")) == town.town_surfaces.compact, "Sky compact flag mismatch")

	town.apply_time_of_day(1)
	check(float(sky_mat.get_shader_parameter("night")) < 0.01 and float(town.mesa_mat.get_shader_parameter("night")) < 0.01, "Midday night param nonzero")
	town.apply_time_of_day(2)
	check(float(sky_mat.get_shader_parameter("dusk")) > 0.9 and float(town.mesa_mat.get_shader_parameter("dusk")) > 0.9, "Dusk param mismatch")
	town.apply_time_of_day(3)
	check(float(sky_mat.get_shader_parameter("night")) > 0.99 and float(town.mesa_mat.get_shader_parameter("night")) > 0.99, "Night param mismatch")

	print("Terrain, Rocks, Mountains & Sky Variant C OK: rock_tris=%d rocks=%d nodes=%d compact=%s errors=%d" % [
		rock_tris, rock_instances, rock_nodes, str(town.town_surfaces.compact), errors
	])
	quit(1 if errors else 0)
