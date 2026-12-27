extends "res://game.gd"

const AlpineScene = preload("res://alpine.gd")

func _init():
	high_detail = false
	show_fps = true

func _ready():
	get_window().size_changed.connect(_fit_render_size)
	_fit_render_size()
	super._ready()

func _fit_render_size():
	# Keep the UI at native resolution. Limit only the 3D cost when maximized.
	var window = get_window()
	var pixels = window.size.x * window.size.y
	if pixels > 0:
		window.scaling_3d_scale = clampf(sqrt(960.0 * 540.0 / pixels), 0.25, 0.85)

func menu_background():
	super.menu_background()
	# The menu camera stays near the start area. Keep distant lamps out of OpenGL's
	# per-object light budget so the foreground & gatehouse lights stay active.
	var center = body.position
	var radius_sq = 12.0 * 12.0
	for lamp in yard.find_children("*", "OmniLight3D", true, false):
		# The bridge already has its own stage lights.
		if fortress or lamp.global_position.distance_squared_to(center) > radius_sq:
			lamp.hide()

func new_map(value):
	if winter and AlpineScene.branches.is_empty():
		_prepare_firs()
	if winter and AlpineScene.panorama.is_empty():
		AlpineScene.panorama = AlpineScene.new().build_range(240, 8)
	super.new_map(value)
	for sun in yard.find_children("*", "DirectionalLight3D", true, false):
		sun.shadow_enabled = false

	get_viewport().use_occlusion_culling = fortress
	yard.environment.ambient_light_energy = 0.78
	if fortress:
		for lamp in yard.find_children("*", "OmniLight3D", true, false):
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = clampf(lamp.omni_range, 7.0, 13.0)
			lamp.distance_fade_length = 4.0
	for gate in yard.gates.values():
		_batch_hardware(gate.node)
	for hatch in yard.arrivals.hatches:
		_batch_hardware(hatch.root)
	# Only static scenery. Do not touch weapon models or actor meshes.
	for draw in yard.find_children("*", "MultiMeshInstance3D", true, false):
		var batch = draw.multimesh
		if not batch: continue
		_simplify_mesh(batch.mesh)
		if fortress and draw.get_parent() == yard and batch.mesh is BoxMesh and batch.mesh.material == yard.material(yard.STONE):
			_occlude_walls(batch)
		if fortress and draw.get_parent() == yard and batch.instance_count >= 100:
			_split_detail(draw, batch)
	for draw in yard.find_children("*", "MeshInstance3D", true, false):
		_simplify_mesh(draw.mesh)
		if fortress and draw.mesh:
			var size = (draw.global_transform * draw.get_aabb()).get_longest_axis_size()
			if size < 0.6 and draw.visibility_range_end == 0.0:
				draw.visibility_range_end = 29.0
				draw.visibility_range_end_margin = 2.0

# Only actual, opaque stone blocks count. Each occluder is inset, leaving
# doorways and arches clear, even when a gate opens during the fight.
func _occlude_walls(batch):
	for i in batch.instance_count:
		var xf = batch.get_instance_transform(i)
		var size = xf.basis.get_scale().abs() * batch.mesh.size
		if size.y < 3. or maxf(size.x, size.z) < 6. or minf(size.x, size.z) < 0.35: continue
		var wall = OccluderInstance3D.new()
		wall.occluder = BoxOccluder3D.new()
		wall.occluder.size = size - Vector3.ONE * 0.12
		wall.transform = xf.orthonormalized()
		yard.add_child(wall)

# World-spanning batches include hundreds of tiny bolts, bars and icicles.
# Keep structural pieces at every distance. Cull the fittings in local groups.
func _split_detail(draw, batch):
	var mesh = batch.mesh
	if not (mesh is CylinderMesh or mesh is BoxMesh): return
	var detail = {}
	var structure = []
	var bounds = mesh.get_aabb()
	for i in batch.instance_count:
		var xf = batch.get_instance_transform(i)
		var size = (xf * bounds).get_longest_axis_size()
		if size > 1.4:
			structure.append(xf)
		else:
			var cell = Vector2i(floori((xf.origin.x + 16.) / 32.), floori(xf.origin.z / 24.))
			if not detail.has(cell): detail[cell] = []
			detail[cell].append(xf)
	if batch.instance_count - structure.size() < 80: return
	var small = mesh
	if mesh is CylinderMesh:
		small = mesh.duplicate()
		small.radial_segments = 6
	for group in detail.values():
		var piece = MultiMeshInstance3D.new()
		piece.multimesh = _instances(small, group)
		piece.cast_shadow = draw.cast_shadow
		piece.visibility_range_end = 42.0
		piece.visibility_range_end_margin = 3.0
		yard.add_child(piece)
	if structure.is_empty(): draw.free()
	else: draw.multimesh = _instances(mesh, structure)

func _instances(mesh, transforms):
	var batch = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in transforms.size(): batch.set_instance_transform(i, transforms[i])
	return batch

# Only combine identical, fixed fittings on the same parent. Doors and hatch
# leaves still move independently. Collision bodies, labels and lamps stay put.
func _batch_hardware(parent):
	var groups = {}
	for item in parent.get_children():
		if not item is MeshInstance3D or item.material_override or not item.visible:
			continue
		if not (item.mesh is BoxMesh or item.mesh is TorusMesh):
			continue
		if not groups.has(item.mesh):
			groups[item.mesh] = []
		groups[item.mesh].append(item)
	for mesh in groups:
		var parts = groups[mesh]
		if parts.size() < 2:
			continue
		var batch = MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = mesh
		batch.instance_count = parts.size()
		for i in parts.size():
			batch.set_instance_transform(i, parts[i].transform)
			parts[i].free()
		var draw = MultiMeshInstance3D.new()
		draw.multimesh = batch
		parent.add_child(draw)

func _simplify_mesh(mesh):
	if mesh is SphereMesh:
		mesh.radial_segments = mini(mesh.radial_segments, 12)
		mesh.rings = mini(mesh.rings, 6)
	elif mesh is TorusMesh:
		mesh.rings = mini(mesh.rings, 16)
		mesh.ring_segments = mini(mesh.ring_segments, 6)
	elif mesh is CylinderMesh:
		# Straight pipes and cones need no intermediate ring along their axis.
		mesh.rings = 0
		if mesh.radial_segments > 10:
			mesh.radial_segments = 10
	elif mesh is QuadMesh and mesh.subdivide_width == 29 and mesh.subdivide_depth == 17:
		# Wind-animated banners only.
		mesh.subdivide_width = 13
		mesh.subdivide_depth = 8

func _prepare_firs():
	# Preserve the four close-up models. Only the tall background forest gets
	# wider, simpler boughs, using the same snow UVs and local mesh cache.
	var alpine = AlpineScene.new()
	for index in 4:
		AlpineScene.branches.append(alpine.fir_mesh(index))
	for index in [4, 5]:
		var tool = SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_smooth_group(-1)
		var rng = RandomNumberGenerator.new()
		rng.seed = 4329 + index
		for tier in 14:
			var ratio = tier / 14.0
			var count = 9 - floori(tier / 3.0)
			for j in count:
				var angle = TAU * (j + rng.randf_range(-0.15, 0.15)) / count + tier * 2.31
				var direction = Vector3(cos(angle), 0, sin(angle))
				var reach = (0.226 - 0.184 * ratio) * rng.randf_range(0.82, 1.08)
				var root = Vector3.UP * (0.255 + tier * 0.055)
				alpine.spray(tool, root, direction, reach, reach * 0.5 + ratio * 0.042,
					reach * 0.58, rng.randf_range(0.72, 1.15))
		tool.generate_normals()
		AlpineScene.branches.append(tool.commit())
