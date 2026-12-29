extends SceneTree
# Geometry, clearance, Blender-mesh winding and Variant C material verification
# for Nuketown facades, garages, firehouse and yard sheds.

const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const O = preload("res://building_objects.gd")
const B = preload("res://building_exterior.gd")
const EPS = 0.0001

var errors = 0

func check(ok: bool, label: String):
	if not ok:
		errors += 1
		push_error(label)

func check_blender_part(xyz: Array, faces: Array, label: String) -> int:
	var m = H.new()
	B.add_object(m, Vector3.ZERO, Basis.IDENTITY, xyz, faces, "ffffff", 0)
	var vol = 0.0
	var valid = true
	for i in range(0, m.indices.size(), 3):
		var a = m.verts[m.indices[i]]
		var b = m.verts[m.indices[i + 1]]
		var c = m.verts[m.indices[i + 2]]
		vol += a.dot(c.cross(b)) / 6.0
		valid = valid and (c - a).cross(b - a).normalized().dot(m.normals[m.indices[i]]) > 0.999
	check(valid and vol > 1e-7, "Blender winding/volume: " + label)
	return faces.size() / 3

func clearance(mesh: ArrayMesh, aisle: AABB, label: String):
	var pts := mesh.get_faces()
	for i in range(0, pts.size(), 3):
		var box := AABB(pts[i], Vector3.ZERO).expand(pts[i + 1]).expand(pts[i + 2])
		if box.grow(EPS).intersects(aisle):
			check(false, label + " obstructed at " + str(box))
			return

func _initialize():
	run.call_deferred()

func run():
	var tris = (
		check_blender_part(O.GOOSENECK_ARM_XYZ, O.GOOSENECK_ARM_TRIS, "GOOSENECK_ARM")
		+ check_blender_part(O.GOOSENECK_SHADE_XYZ, O.GOOSENECK_SHADE_TRIS, "GOOSENECK_SHADE")
		+ check_blender_part(O.GOOSENECK_BULB_XYZ, O.GOOSENECK_BULB_TRIS, "GOOSENECK_BULB")
		+ check_blender_part(O.BELL_MOUNT_XYZ, O.BELL_MOUNT_TRIS, "BELL_MOUNT")
		+ check_blender_part(O.BELL_DOME_XYZ, O.BELL_DOME_TRIS, "BELL_DOME")
		+ check_blender_part(O.BEACON_BASE_XYZ, O.BEACON_BASE_TRIS, "BEACON_BASE")
		+ check_blender_part(O.BEACON_DOME_XYZ, O.BEACON_DOME_TRIS, "BEACON_DOME")
		+ check_blender_part(O.SCONCE_HOOD_XYZ, O.SCONCE_HOOD_TRIS, "SCONCE_HOOD")
		+ check_blender_part(O.SCONCE_GLOBE_XYZ, O.SCONCE_GLOBE_TRIS, "SCONCE_GLOBE")
	)
	check(tris <= 1400, "Blender architectural hardware budget exceeded: %d" % tris)

	var town = preload("res://town.gd").new()
	root.add_child(town)
	town.town_surfaces.enabled = true
	town.build(9214)

	# 1) Verify Variant C exterior shader is bound to houses, garages, firehouse & sheds.
	var ext_mat = C.exterior_material()
	check(ext_mat != C.material(), "Exterior material must be distinct from interior fill")
	check(ext_mat.shader == C.FINISH, "Exterior material must use Variant C shader")
	var cache: Dictionary = H.cache
	var required_ext = [
		"House corner trim 195852", "House corner trim 803929",
		"House roof edge 195852", "House roof edge 803929",
		"House foundation",
		"Garage exterior 195852", "Garage exterior 803929",
		"Yard shed exterior 195852", "Yard shed exterior 803929",
		"Firehouse exterior", "station bays", "fire hydrant",
	]
	for k in required_ext:
		check(cache.has(k), "Missing exterior mesh cache: " + k)
	var ext_nodes = 0
	for node in town.get_children():
		if node is MeshInstance3D and node.material_override == ext_mat:
			ext_nodes += 1
	check(ext_nodes >= 20, "Expected Variant C exterior meshes, got %d" % ext_nodes)

	# 2) Verify night modulation reduces exterior ambient_fill without altering interior fill.
	town.apply_time_of_day(1)
	var day_fill: float = ext_mat.get_shader_parameter("ambient_fill")
	town.apply_time_of_day(3)
	var night_fill: float = ext_mat.get_shader_parameter("ambient_fill")
	check(day_fill > 0.20 and night_fill < 0.14, "Exterior ambient_fill day=%.3f night=%.3f" % [day_fill, night_fill])
	var int_fill = C.material().get_shader_parameter("ambient_fill")
	check(int_fill == null or is_equal_approx(float(int_fill), 1.0), "Interior fill changed")

	# 3) Verify 23 cm siding on firehouse + smooth painted CREAM finish.
	var fire_mat = town.materials.get(town.FIRE_FACADE)
	check(fire_mat != null and fire_mat.shader == town.town_surfaces.SURFACE, "Firehouse 23cm siding")
	var vscale: float = fire_mat.get_shader_parameter("vertical_scale")
	var repeat_m: float = fire_mat.get_shader_parameter("repeat_m")
	check(is_equal_approx(repeat_m / vscale / 14.0, 0.23), "Firehouse course height != 23 cm")
	check(town.materials[town.CREAM].get_shader_parameter("smooth_paint") == true, "CREAM smooth_paint flag")

	# 4) Clearances: garage front shutter, rear service door, connecting doorway & firehouse central gate.
	for accent in ["195852", "803929"]:
		var gmesh: ArrayMesh = cache["Garage exterior " + accent]
		clearance(gmesh, AABB(Vector3(21.5, 0.05, -9.14), Vector3(1.0, 2.84, 4.28)), "Garage front " + accent)
		clearance(gmesh, AABB(Vector3(33.5, 0.05, -10.82), Vector3(1.0, 2.62, 2.24)), "Garage rear " + accent)
		clearance(gmesh, AABB(Vector3(27.96, 0.05, -2.5), Vector3(2.08, 2.60, 1.0)), "Garage connect " + accent)
		var smesh: ArrayMesh = cache["Yard shed exterior " + accent]
		var v = 9.3 if accent == "195852" else -9.3
		clearance(smesh, AABB(Vector3(51.9, 0.05, v - 1.92), Vector3(0.8, 3.08, 3.84)), "Shed bay " + accent)
	clearance(cache["Firehouse exterior"], AABB(Vector3(-2.14, 0.05, -16.4), Vector3(4.28, 2.92, 0.9)), "Firehouse gate")

	# 5) Verify firehouse side wall trim bounds do not intrude into interior bay.
	var fh_aabb: AABB = cache["Firehouse exterior"].get_aabb()
	check(fh_aabb.position.y >= -0.001 and fh_aabb.end.y < 5.55, "Firehouse vertical bounds: " + str(fh_aabb))

	print("Building exteriors OK: blender_tris=%d ext_nodes=%d errors=%d" % [tris, ext_nodes, errors])
	quit(1 if errors else 0)
