extends SceneTree
# Renders side-by-side PaP/Overclock weapon skins (studio + ego) and active TITAN
# bunker machines. Run with --disable-render-loop --fixed-fps 60.
# Args: <output_dir> [low]
const Guns = preload("res://firearms.gd")
const Rules = preload("res://rules.gd")
const Workshop = preload("res://workshop.gd")
const TOWN = preload("res://town.gd")
const ReloadRig = preload("res://reload_rig.gd")

func _initialize():
	run.call_deferred()

func make_gun(pap_skin: int, level: int, oc_level: int, el1: int, el2: int, pap_dark: bool = false) -> Dictionary:
	var g = Rules.gun(16, {"pap_skin": pap_skin, "pap_dark": pap_dark})
	g.level = level
	g.oc_level = oc_level
	g.infusion = el1
	g.infusion2 = el2
	return g

func run():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Usage: pap_overclock_views.gd -- <output_dir> [low]")
		quit(2)
		return
	var folder: String = args[0]
	var compact := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var high := (not args.has("low")) and (not compact)
	var view_size := Vector2i(1280, 720) if high else Vector2i(960, 540)
	DirAccess.make_dir_recursive_absolute(folder)

	if Workshop.pattern == null:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.0105
		noise.fractal_octaves = 6
		noise.fractal_gain = 0.54
		var img := noise.get_seamless_image(1024, 1024)
		img.generate_mipmaps()
		Workshop.pattern = ImageTexture.create_from_image(img)

	var bunker_only := args.has("--bunker-only")
	var armory_only := args.has("--armory-only")
	var weapons_only := args.has("--weapons-only")
	var dark_compare := args.has("--dark-compare")
	print("PaP/Overclock views renderer=", RenderingServer.get_current_rendering_method(), " high=", high, " size=", view_size, " bunker_only=", bunker_only, " armory_only=", armory_only, " weapons_only=", weapons_only, " dark_compare=", dark_compare)

	if not bunker_only and not armory_only:
		await render_weapons(folder, view_size, high, dark_compare)
		if weapons_only or dark_compare:
			quit()
			return

	# --- Part B: 3 Active TITAN Bunker Machine Shots ---
	seed(9214)
	var bframe := SubViewport.new()
	bframe.size = view_size
	bframe.own_world_3d = true
	bframe.use_taa = root.use_taa and high
	bframe.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(bframe)

	var town = TOWN.new()
	bframe.add_child(town)
	town.build(9214)
	town.set_detail(high)
	town.apply_time_of_day(1)
	if town.town_fx:
		town.town_fx.set_process(false)
		town.town_fx.dust.hide()
		for cloud in town.town_fx.smoke:
			cloud.hide()
	for st in town.stations:
		if st.kind != "door":
			st.label.hide()

	town.targets.restore(town.targets.ALL)
	town.power = true
	town.bunker.pose_gate(town)
	town.bunker.advance_gate(town, town.bunker.OPEN_TIME)
	town.bunker.apply_generator_state(7, 3, true)
	town.bunker.sync_machines(3, 300.0)
	var preview_g := make_gun(3, 20, 10, 0, 1)
	if town.bunker.lab_ctl:
		town.bunker.lab_ctl.refresh_preview(preview_g, 1, true)
	town.bunker.tick_machines(2.0)

	var bcam := Camera3D.new()
	bframe.add_child(bcam)
	bcam.make_current()
	var p: Vector3 = town.bunker.ORIGIN
	var bshots := [
		["10-Bunker-Generator-HV", p + Vector3(48.8, 1.85, 14.8), p + Vector3(44.75, 1.45, 9.2), 48.0],
		["11-Bunker-Overclock-HV", p + Vector3(70.6, 1.68, 4.1), p + Vector3(71.8, 1.42, 7.65), 62.0],
		["12-Bunker-Armory", p + Vector3(72.4, 1.92, 22.4), p + Vector3(75.2, 1.30, 30.6), 64.0],
	]
	for entry in bshots:
		var tag: String = entry[0]
		if armory_only and tag != "12-Bunker-Armory":
			continue
		bcam.fov = entry[3]
		bcam.look_at_from_position(entry[1], entry[2])
		bcam.reset_physics_interpolation()
		bcam.force_update_transform()
		bframe.use_taa = false
		bframe.use_taa = root.use_taa and high
		await process_frame
		RenderingServer.camera_set_transform(bcam.get_camera_rid(), bcam.global_transform)
		for _i in 2:
			RenderingServer.force_draw(false, 1.0 / 60.0)
		var err := bframe.get_texture().get_image().save_png(folder.path_join(tag + ".png"))
		print("Saved ", tag, " ", error_string(err))
		if err != OK:
			bframe.free()
			quit(2)
			return

	bframe.free()
	await process_frame
	quit()

func render_weapons(folder: String, view_size: Vector2i, high: bool, dark_compare: bool = false):
	var frame := SubViewport.new()
	frame.size = view_size
	frame.own_world_3d = true
	frame.use_taa = root.use_taa and high
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(frame)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("16202a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b8cde2")
	env.ambient_light_energy = 0.52
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 5.5
	env.tonemap_exposure = 1.04
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.10
	env.adjustment_saturation = 1.12
	env.glow_enabled = true
	env.glow_intensity = 0.50
	env.glow_bloom = 0.045
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE

	for spec in [
		[Vector3(-1.1, 0.85, 0.55), 1.45, Color("fff7ed")],
		[Vector3(0.55, 0.65, -0.5), 1.05, Color("c7e0ff")],
	]:
		var light := DirectionalLight3D.new()
		frame.add_child(light)
		light.light_energy = spec[1]
		light.light_color = spec[2]
		light.look_at_from_position(spec[0], Vector3.ZERO)

	var shots := [
		["01-Galaxy-Mono", false, 1, 10, 0, 0, -1, false],
		["02-Galaxy-Dual", false, 1, 20, 10, 0, 1, false],
		["03-Energierisse-Mono", false, 2, 10, 0, 1, -1, false],
		["04-Energierisse-Dual", false, 2, 20, 10, 1, 2, false],
		["05-Hochspannung-Mono", false, 3, 10, 0, 0, -1, false],
		["06-Hochspannung-Dual-FrostFeuer", false, 3, 20, 10, 0, 1, false],
		["07-Hochspannung-Dual-BlitzMetall", false, 3, 20, 10, 2, 4, false],
		["08-Ego-Hochspannung-Dual", true, 3, 20, 10, 0, 1, false],
		["09-Ego-Galaxy-Dual", true, 1, 20, 10, 1, 2, false],
	]
	if dark_compare:
		shots = [
			["02-Galaxy-Dual-Hell", false, 1, 20, 10, 0, 1, false],
			["02b-Galaxy-Dual-Dunkel", false, 1, 20, 10, 0, 1, true],
			["04-Energierisse-Dual-Hell", false, 2, 20, 10, 1, 2, false],
			["04b-Energierisse-Dual-Dunkel", false, 2, 20, 10, 1, 2, true],
			["06-Hochspannung-Dual-Hell", false, 3, 20, 10, 0, 1, false],
			["06b-Hochspannung-Dual-Dunkel", false, 3, 20, 10, 0, 1, true],
			["08-Ego-Hochspannung-Hell", true, 3, 20, 10, 0, 1, false],
			["08b-Ego-Hochspannung-Dunkel", true, 3, 20, 10, 0, 1, true],
		]

	var center := Vector3(0.0, -0.04, -0.179)
	for entry in shots:
		var tag: String = entry[0]
		var ego: bool = entry[1]
		var g := make_gun(entry[2], entry[3], entry[4], entry[5], entry[6], entry[7])
		var cam := Camera3D.new()
		cam.environment = env
		cam.near = 0.007
		frame.add_child(cam)
		cam.make_current()
		var model: Node3D
		if ego:
			cam.transform = Transform3D.IDENTITY
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			cam.fov = 75.0
			var parts = Guns.model(frame, g, false, "605f49", high)
			model = parts[0]
			model.position = Guns.hip_position(g)
			model.rotation = Vector3(0.048, 0.222, 0.084)
			var rig = ReloadRig.new(model, g)
			rig.align_arms(model)
		else:
			model = Guns.model(frame, g, true, "605f49", high)
			cam.look_at_from_position(center + Vector3(-1.0, 0.24, 0.34), center)
			cam.set_orthogonal(0.56, 0.007, 8.0)
		cam.reset_physics_interpolation()
		model.reset_physics_interpolation()
		cam.force_update_transform()
		frame.use_taa = false
		frame.use_taa = root.use_taa and high
		await process_frame
		RenderingServer.camera_set_transform(cam.get_camera_rid(), cam.global_transform)
		for _i in (8 if high else 12):
			RenderingServer.force_draw(false, 1.0 / 60.0)
		var err := frame.get_texture().get_image().save_png(folder.path_join(tag + ".png"))
		print("Saved ", tag, " ", error_string(err))
		model.free()
		cam.free()
		if err != OK:
			frame.free()
			quit(2)
			return

	frame.free()
	await process_frame
