extends SceneTree
# Fixed cameras for Outdoor Flora (Trees, Saguaros, Barrel Cacti, Joshua Trees, Agaves, Bushes, Hedges) comparison.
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
		"Vorortbaum": [Vector3(10.2, 2.7, 17.2), Vector3(18.2, 3.3, 21.8), 52],
		"Saguaro-Kugelkaktus": [Vector3(-17.8, 2.0, -41.5), Vector3(-23.5, 2.0, -34.8), 52],
		"Joshua-Busch": [Vector3(5.0, 1.9, -44.6), Vector3(6.2, 2.0, -37.6), 54],
		"Agave-Kugelkaktus": [Vector3(28.2, 1.45, 11.2), Vector3(30.2, 1.05, 16.5), 52],
		"Hecke-Saum": [town.at(-1, 35.8, -6.4, 1.55), town.at(-1, 39.2, -10.3, 0.90), 54],
		"Wueste-Panorama": [Vector3(-28.5, 2.35, -33.8), Vector3(-44.0, 1.75, -48.0), 58],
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
