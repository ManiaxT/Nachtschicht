extends SceneTree
# Fixed cameras for Step 2 (Plants, Planters, Hedges, Lawn & Desert Flora) Vorher/Nachher comparison.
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
	var views := {
		"Mint-Blumen": [town.at(-1, 15.95, 4.52, 1.43), town.at(-1, 17.42, 3.80, 0.85), 45],
		"Sonne-Seitenbeet": [town.at(1, 16.33, 9.43, 1.30), town.at(1, 17.48, 10.48, 0.86), 51],
		"Mint-Fenster": [town.at(-1, 14.97, 2.15, 4.54), town.at(-1, 17.59, 1.55, 3.97), 48],
		"Mint-Hecke": [town.at(-1, 35.8, -6.4, 1.65), town.at(-1, 39.2, -10.3, 0.92), 56],
		"Sonne-Garten": [town.at(1, 43.2, 3.2, 1.80), town.at(1, 50.0, -5.2, 0.95), 64],
		"Wueste-Flora": [Vector3(-25.0, 2.2, -31.0), Vector3(-44.0, 1.6, -48.0), 62],
		"Mint-Topf": [town.at(-1, 20.62, 7.12, 5.18), town.at(-1, 19.96, 5.63, 4.72), 42],
	}
	for tag in views:
		if args.size() > 1 and not args.has(tag):
			continue
		var shot: Array = views[tag]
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
