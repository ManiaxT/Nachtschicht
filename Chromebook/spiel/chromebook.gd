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
	# The menu camera stays at spawn. Keep distant lamps out of OpenGL's
	# per-object light budget so the stage lights reach the courtyard.
	var center = yard.center(9)
	for lamp in yard.find_children("*", "OmniLight3D", true, false):
		if lamp.global_position.distance_squared_to(center) > 12.0 * 12.0:
			lamp.hide()

func new_map(value):
	if winter and AlpineScene.branches.is_empty():
		_prepare_firs()
	super.new_map(value)
	for sun in yard.find_children("*", "DirectionalLight3D", true, false):
		sun.shadow_enabled = false

	yard.environment.ambient_light_energy = 0.78
	for gate in yard.gates.values():
		_batch_hardware(gate.node)
	for hatch in yard.arrivals.hatches:
		_batch_hardware(hatch.root)
	for draw in yard.get_children():
		if draw is MultiMeshInstance3D:
			_simplify_batch(draw.multimesh)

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

func _simplify_batch(batch):
	var mesh = batch.mesh
	if mesh is CylinderMesh:
		# Straight pipes and cones need no intermediate ring along their axis.
		mesh.rings = 0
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
