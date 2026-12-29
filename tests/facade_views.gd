extends SceneTree
# Fixed cameras for Variant C facade, garage, stairs and firehouse comparison.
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
	# [eye, target, fov, tod_mode]  (tod_mode: 1=Mittag, 3=Nacht)
	var views := {
		"Mint-Strasse": [town.at(-1, 10.7, 3.8, 1.67), town.at(-1, 18.0, 3.4, 3.27), 65, 1],
		"Mint-Ecke": [town.at(-1, 14.4, 13.55, 2.0), town.at(-1, 18.0, 11.0, 3.66), 76, 1],
		"Mint-Garage": [town.at(-1, 12.2, -9.2, 1.95), town.at(-1, 22.0, -6.2, 2.25), 62, 1],
		"Mint-Treppe": [town.at(-1, 47.6, 14.4, 2.55), town.at(-1, 39.2, 8.8, 2.45), 64, 1],
		"Sonne-Strasse": [town.at(1, 10.7, 3.8, 1.67), town.at(1, 18.0, 3.4, 3.27), 65, 1],
		"Sonne-Garage": [town.at(1, 14.6, -10.4, 1.95), town.at(1, 22.0, -6.6, 2.15), 68, 1],
		"Feuerwache-Front": [Vector3(-1.4, 2.35, -10.2), Vector3(0.0, 2.55, -16.0), 76, 1],
		"Feuerwache-Seite": [Vector3(-13.8, 2.6, -14.2), Vector3(-6.2, 2.5, -20.5), 64, 1],
		"Wendeplatz-Nacht": [Vector3(1.0, 3.2, 13.0), Vector3(0.0, 2.8, -6.0), 69, 3],
	}
	var last_tod := 1
	for tag in views:
		if args.size() > 1 and not args.has(tag):
			continue
		var shot: Array = views[tag]
		if shot[3] != last_tod:
			town.apply_time_of_day(shot[3])
			town.town_fx.set_process(false)
			town.town_fx.dust.hide()
			for plume in town.town_fx.smoke:
				plume.hide()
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
