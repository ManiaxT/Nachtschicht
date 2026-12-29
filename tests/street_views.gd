extends SceneTree
# Fixed cameras for Step 3 (Street Objects, Signs, Streetlamps, Transformers, Trash Bins, Curbs, Fences & Vehicles).
# Run with --disable-render-loop --fixed-fps 60 --script ... -- /absolute/folder
func _initialize():
	run.call_deferred()

func run():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		quit(2)
		return
	var folder := args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var compact := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var frame := SubViewport.new()
	frame.size = Vector2i(960, 540)
	frame.own_world_3d = true
	frame.use_taa = root.use_taa
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(frame)
	var town = preload("res://town.gd").new()
	frame.add_child(town)
	town.build(9214)
	town.set_detail(not compact)
	town.apply_time_of_day(1)
	town.town_fx.set_process(false)
	town.town_fx.dust.hide()
	for plume in town.town_fx.smoke:
		plume.hide()
	for st in town.stations:
		if st.kind != "door":
			st.label.hide()
	var camera := Camera3D.new()
	frame.add_child(camera)
	camera.make_current()
	# [pos, target, fov, tod_mode (1=midday, 3=night)]
	var views := {
		"Ortsschild-Sued": [Vector3(-4.8, 2.2, 11.8), Vector3(0.0, 5.2, 27.0), 56, 1],
		"Wendeplatz-Bus-Lkw": [Vector3(-1.6, 2.5, 13.8), Vector3(0.2, 1.8, -1.5), 60, 1],
		"Briefkasten-Auto": [town.at(-1, 8.8, -4.6, 1.55), town.at(-1, 14.2, -5.2, 1.05), 54, 1],
		"Laterne-Trafo": [Vector3(2.8, 2.2, 6.6), Vector3(9.0, 5.6, 12.0), 56, 1],
		"Muelltonne-Zaun": [town.at(-1, 17.8, -9.2, 1.42), town.at(-1, 21.8, -10.5, 0.72), 52, 1],
		"Bordstein-Gully": [Vector3(-5.8, 1.35, 10.4), Vector3(-4.2, 0.25, 13.8), 54, 1],
		"Cabrio-Nah": [Vector3(-3.2, 1.48, 12.8), Vector3(1.5, 0.85, 15.8), 50, 1],
		"Strasse-Nacht": [Vector3(-4.8, 2.3, 12.2), Vector3(0.4, 2.4, -2.0), 60, 3],
	}
	var last_tod := 1
	for tag in views:
		if args.size() > 1 and not args.has(tag):
			continue
		var shot: Array = views[tag]
		if shot[3] != last_tod:
			town.apply_time_of_day(shot[3])
			last_tod = shot[3]
		camera.fov = shot[2]
		camera.look_at_from_position(shot[0], shot[1])
		camera.force_update_transform()
		frame.use_taa = false
		frame.use_taa = root.use_taa
		await process_frame
		for i in 2:
			RenderingServer.force_draw(false, 1.0 / 60.0)
		var out := folder.path_join(tag + ".png")
		if frame.get_texture().get_image().save_png(out) != OK:
			quit(4)
			return
		print("Saved ", tag)
	quit()
