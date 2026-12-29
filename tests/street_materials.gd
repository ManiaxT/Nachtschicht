extends SceneTree
# Verify Step 3 (Street Objects, Cobra Streetlamps, Marquee, Transformers, Curbs & Vehicles on Variant C)
# on both Forward+ and Chromebook profiles.

const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const SO = preload("res://street_objects.gd")
const P = preload("res://house_plants.gd")

var errors = 0

func check(ok: bool, label: String):
	if not ok:
		errors += 1
		push_error(label)

func check_part(xyz: Array, faces: Array, label: String) -> int:
	var m = H.new()
	P.add_mesh(m, Vector3.ZERO, Basis.IDENTITY, Vector3.ONE, xyz, faces, "ffffff", H.STEEL)
	var vol = 0.0
	var valid = true
	for i in range(0, m.indices.size(), 3):
		var a = m.verts[m.indices[i]]
		var b = m.verts[m.indices[i + 1]]
		var c = m.verts[m.indices[i + 2]]
		vol += a.dot(c.cross(b)) / 6.0
		valid = valid and (c - a).cross(b - a).normalized().dot(m.normals[m.indices[i]]) > 0.999
	check(valid and vol > 1e-8, "Blender street mesh winding/volume: " + label)
	return faces.size() / 3

func _initialize():
	run.call_deferred()

func run():
	var tris = (
		check_part(SO.COBRA_ARM_XYZ, SO.COBRA_ARM_TRIS, "COBRA_ARM")
		+ check_part(SO.COBRA_HOOD_XYZ, SO.COBRA_HOOD_TRIS, "COBRA_HOOD")
		+ check_part(SO.COBRA_LENS_XYZ, SO.COBRA_LENS_TRIS, "COBRA_LENS")
		+ check_part(SO.CERAMIC_BELL_XYZ, SO.CERAMIC_BELL_TRIS, "CERAMIC_BELL")
		+ check_part(SO.MARQUEE_SOCKET_XYZ, SO.MARQUEE_SOCKET_TRIS, "MARQUEE_SOCKET")
		+ check_part(SO.MARQUEE_BULB_XYZ, SO.MARQUEE_BULB_TRIS, "MARQUEE_BULB")
	)
	check(tris <= 1300, "Blender street hardware budget exceeded: %d" % tris)

	var town = preload("res://town.gd").new()
	root.add_child(town)
	town.build(9214)

	var ext = C.exterior_material()
	var cache: Dictionary = H.cache
	var required_keys = [
		"letterbox 13746e", "letterbox b84627",
		"dustbin", "garden tap",
		"turnaround marquee", "nuketown sputnik",
		"pole fittings", "cobra streetlamp",
		"concrete and cast iron",
		"nevada bus", "nevada truck",
		"nevada aqua", "nevada rose", "nevada ivory",
	]
	var target_meshes := {}
	for key in required_keys:
		check(cache.has(key) and cache[key] != null, "Missing cached street/vehicle mesh: " + key)
		if cache.has(key) and cache[key] != null:
			target_meshes[cache[key]] = key

	var bound_counts := {}
	var bad_bindings := 0
	for node in town.get_children():
		if node is MeshInstance3D and target_meshes.has(node.mesh):
			var k: String = target_meshes[node.mesh]
			if node.material_override != ext:
				bad_bindings += 1
				check(false, "Street/vehicle node missing Variant C exterior material: " + k)
			bound_counts[k] = bound_counts.get(k, 0) + 1

	for key in required_keys:
		check(bound_counts.get(key, 0) >= 1, "Expected >=1 mounted instance for: " + key)
	check(bound_counts.get("cobra streetlamp", 0) == 12, "Expected 12 Cobra streetlamps, got %d" % bound_counts.get("cobra streetlamp", 0))
	check(bound_counts.get("nevada ivory", 0) >= 2, "Expected >=2 Ivory convertibles, got %d" % bound_counts.get("nevada ivory", 0))

	# Verify marquee pop_label still exists for live population counter.
	check(town.pop_label != null, "Missing Nuketown marquee pop_label")

	# Verify night dimming works on exterior_material() without leaving bright daytime glow.
	town.apply_time_of_day(1)
	var day_fill = float(ext.get_shader_parameter("ambient_fill"))
	town.apply_time_of_day(3)
	var night_fill = float(ext.get_shader_parameter("ambient_fill"))
	check(day_fill > 0.35 and night_fill < 0.14, "Exterior night ambient_fill mismatch: day=%.3f night=%.3f" % [day_fill, night_fill])

	print("Street & Vehicle Variant C OK: blender_tris=%d keys=%d bad=%d lamps=%d errors=%d" % [
		tris, bound_counts.size(), bad_bindings, bound_counts.get("cobra streetlamp", 0), errors
	])
	quit(1 if errors else 0)
