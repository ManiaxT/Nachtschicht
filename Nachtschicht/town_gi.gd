extends Node3D
# Dynamic VoxelGI for Nuketown on Forward+ High.
# Bakes once at map start with true-color albedo proxy materials so Godot's CPU voxelizer
# captures real Mint/Yellow/Red/Brick/Wood/Sand/Asphalt bounce colors while keeping all
# lights BAKE_DYNAMIC so day, dusk, night, and dynamic daylight shifts update live.

const BOX_POS := Vector3(0.0, 6.5, -5.0)
const BOX_SIZE := Vector3(104.0, 18.0, 74.0)

var voxel_gi: VoxelGI = null
var baked := false
var active := false
var last_bake_ms := 0

func install(town):
	name = "TownVoxelGI"
	town.add_child(self)

func configure(enable: bool):
	if RenderingServer.get_current_rendering_method() != "forward_plus" or DisplayServer.get_name() == "headless":
		active = false
		if voxel_gi:
			voxel_gi.visible = false
		return
	if not enable:
		active = false
		if voxel_gi:
			voxel_gi.visible = false
		return
	if not baked:
		_build_and_bake(get_parent())
	if voxel_gi != null:
		voxel_gi.visible = true
		active = true

func _should_skip_node(node: Node, atm: Node) -> bool:
	if node == self or node == atm or node.has_meta("omit_voxel_bake"):
		return true
	if node is CPUParticles3D or node is GPUParticles3D or node is Label3D:
		return true
	return false

func _make_proxy_mat(color: Color, rough: float, cache: Dictionary) -> StandardMaterial3D:
	var key := "%s:%.2f" % [color.to_html(false), rough]
	if cache.has(key):
		return cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	cache[key] = m
	return m

func _build_and_bake(town):
	if town == null:
		return
	var atm: Node = town.town_fx if "town_fx" in town else null
	var mat_cache := {}
	var vtx_proxy := StandardMaterial3D.new()
	vtx_proxy.vertex_color_use_as_albedo = true
	vtx_proxy.roughness = 0.82
	var ground_proxy := _make_proxy_mat(Color("5e5042"), 0.92, mat_cache)

	var saved: Array = []
	var stack: Array = [town]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if _should_skip_node(node, atm):
			continue
		for ch in node.get_children():
			stack.append(ch)
		if node is Light3D:
			node.light_bake_mode = Light3D.BAKE_DYNAMIC
		elif node is MeshInstance3D:
			var mi: MeshInstance3D = node
			if mi.mesh == null or not mi.visible:
				continue
			var mat: Material = mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
			if mat is BaseMaterial3D:
				if mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
					continue
			mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
			var proxy: Material = null
			if mi.has_meta("gi_albedo"):
				var c: Color = mi.get_meta("gi_albedo")
				proxy = _make_proxy_mat(c, 0.85, mat_cache)
			elif mat is ShaderMaterial and mat.shader != null:
				var sp: String = mat.shader.resource_path
				if sp.ends_with("material_c.gdshader"):
					var fk = mat.get_shader_parameter("fixed_kind")
					var fk_val: int = int(fk) if fk != null else -1
					if fk_val >= 0:
						var tint = mat.get_shader_parameter("tint")
						var tc: Color = tint if tint is Color else Color.WHITE
						proxy = _make_proxy_mat(tc, 0.84, mat_cache)
					else:
						proxy = vtx_proxy
				elif sp.ends_with("suburb.gdshader"):
					proxy = ground_proxy
				elif sp.ends_with("town_surface.gdshader") or sp.ends_with("siding.gdshader"):
					var tint = mat.get_shader_parameter("tint")
					if tint is Color:
						proxy = _make_proxy_mat(tint, 0.85, mat_cache)
			if proxy != null:
				saved.append([mi, mi.material_override])
				mi.material_override = proxy

	voxel_gi = VoxelGI.new()
	voxel_gi.name = "VoxelGI"
	voxel_gi.position = BOX_POS
	voxel_gi.size = BOX_SIZE
	voxel_gi.subdiv = VoxelGI.SUBDIV_256
	add_child(voxel_gi)

	var t0 := Time.get_ticks_msec()
	voxel_gi.bake(town, false)
	last_bake_ms = Time.get_ticks_msec() - t0

	if voxel_gi.data != null:
		voxel_gi.data.dynamic_range = 2.0
		voxel_gi.data.energy = 1.05
		voxel_gi.data.propagation = 0.55
		voxel_gi.data.use_two_bounces = true
		voxel_gi.data.bias = 1.4
		voxel_gi.data.normal_bias = 1.2
		voxel_gi.data.interior = false

	# Restore every original shader/override cleanly right after baking.
	for entry in saved:
		var mi: MeshInstance3D = entry[0]
		if is_instance_valid(mi):
			mi.material_override = entry[1]

	baked = true
	print("TownVoxelGI baked in %d ms (subdiv=%d, size=%s, proxies=%d)" % [
		last_bake_ms, voxel_gi.subdiv, str(voxel_gi.size), saved.size()
	])
