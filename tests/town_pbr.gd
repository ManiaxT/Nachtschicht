extends SceneTree
# Run with --headless from either project. Exercises the real map builder.
func _initialize():
	run.call_deferred()

var failed := false
func check(ok: bool, label: String):
	if not ok:
		failed = true
		push_error(label)

func run():
	var town = preload("res://town.gd").new()
	root.add_child(town)
	town.town_surfaces.enabled = true
	town.build(9214)
	var library = town.town_surfaces
	var side := 512 if library.compact else 1024
	check(library.sets.size() == 10, "Expected 10 texture sets")
	for key in library.sets:
		var maps: Dictionary = library.sets[key]
		check(maps.size() == 3, "Incomplete: " + key)
		for channel in maps:
			var tex: Texture2D = maps[channel]
			check(tex.get_size() == Vector2(side, side), key + " " + channel)
	var expected = {town.MINT:"siding",town.YELLOW:"siding",town.WOOD:"timber",
		town.INNER_PLASTER:"plaster",town.STUCCO:"plaster",town.BRICK:"brick",town.ROOF:"roof","435663":"steel","75513a":"oak"}
	for code in expected:
		var mat = town.materials.get(code)
		check(mat != null and mat.shader == library.SURFACE, code)
		if mat == null: continue
		check_maps(mat, "base_", library.sets.get(expected[code], {}))
	for pair in [[town.MINT_FACADE,town.MINT],[town.SUN_FACADE,town.YELLOW]]:
		var facade = town.materials[pair[0]]
		check(facade != town.materials[pair[1]], "Facade must not change the garage")
		check(facade.get_shader_parameter("tint") == Color(pair[1]), "Facade paint "+pair[0])
		check_maps(facade, "base_", library.sets.siding)
		var vertical: float = facade.get_shader_parameter("vertical_scale")
		var repeat_m: float = facade.get_shader_parameter("repeat_m")
		check(is_equal_approx(repeat_m,1.75) and is_equal_approx(repeat_m / vertical / 14.,.23), "Siding scale "+pair[0])
	check_maps(town.materials[town.STUCCO], "pave_", library.sets.get("concrete", {}))
	var inside=town.materials[town.INNER_PLASTER]
	var outside=town.materials[town.STUCCO]
	check(inside!=outside and inside.get_shader_parameter("interior_plaster"),"Separate plaster finish")
	check(not inside.get_shader_parameter("paving") and outside.get_shader_parameter("paving"),"Exterior paving")
	for key in ["variation","relief"]:
		check(inside.get_shader_parameter(key)<outside.get_shader_parameter(key),"Interior "+key)
	var found := false
	for node in town.get_children():
		if node is MeshInstance3D and node.mesh is PlaneMesh and node.mesh.size == Vector2(435,435):
			var ground = node.mesh.material
			check_maps(ground, "road_", library.sets.get("asphalt", {}))
			check_maps(ground, "soil_", library.sets.get("desert", {}))
			found = true
	check(found, "No terrain")
	town.set_detail(true)
	var advanced: bool = not library.compact and RenderingServer.get_current_rendering_method() == "forward_plus"
	print("Advanced lighting: ",advanced)
	for mode in [1,2,3]:
		town.apply_time_of_day(mode)
		check(town.current_tod == mode-1, "Time of day")
		check(town.town_fx.probes.size() == (3 if advanced else 0), "Reflection probes")
		check(town.town_fx.lamps[0].visible == (advanced and mode != 1), "Street lighting")
		check(town.town_fx.smoke.size() == 2, "Grills")
		check(town.town_fx.dust.emitting == (advanced and mode != 3), "Dust")
	town.set_detail(false)
	check(town.town_fx.probes.is_empty() and not town.town_fx.is_processing(), "Low detail")
	print("Town PBR ",side," px, ",library.sets.size()," sets, failed=",failed)
	quit(1 if failed else 0)

func check_maps(mat: ShaderMaterial, prefix: String, maps: Dictionary):
	var uniforms = mat.shader.get_shader_uniform_list().map(func(v): return v.name)
	for channel in ["albedo", "normal", "orm"]:
		var param = prefix + channel
		check(param in uniforms and maps.has(channel) and mat.get_shader_parameter(param) == maps[channel], param)
