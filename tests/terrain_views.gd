extends SceneTree
# Fixed cameras for Step 4 (Terrain, Asphalt/Markings, Sidewalks, Mojave Sand, Stratified Rocks, Mountains & Sky).
# Run with --disable-render-loop --fixed-fps 60 --script ... -- /absolute/folder [tags...]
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

	# Locked deterministic desert rock outcrop coordinate (identical in Vorher and Nachher).
	var rock_pos := Vector3(-16.11397, 0.0, -52.91069)
	print("Felsen-Nah target rock=", rock_pos)

	var camera := Camera3D.new()
	frame.add_child(camera)
	camera.make_current()
	# [pos, target, fov, tod_mode (1=midday, 2=dusk/sunset, 3=night)]
	var views := {
		"Asphalt-Markierung": [Vector3(-4.6, 1.85, 11.8), Vector3(-1.4, 0.0, 21.8), 56, 1],
		"Gehweg-Beton": [Vector3(6.9, 1.75, 11.6), Vector3(6.2, 0.05, 22.4), 56, 1],
		"Wueste-Felsen": [Vector3(-42.0, 3.6, -28.0), Vector3(-62.0, 1.4, -52.0), 60, 1],
		"Felsen-Nah": [rock_pos + Vector3(5.4, 2.25, 6.2), rock_pos + Vector3(0.0, 0.95, 0.0), 48, 1],
		"Berge-Himmel-Tag": [Vector3(-12.0, 9.5, 24.0), Vector3(4.0, 14.5, -45.0), 64, 1],
		"Abend-Berge": [Vector3(-12.0, 9.5, 24.0), Vector3(4.0, 12.5, -45.0), 64, 2],
		"Nacht-Entwurf3": [Vector3(1.0, 3.1, 13.4), Vector3(0.0, 3.2, -12.0), 68, 3],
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
		for _i in 2:
			RenderingServer.force_draw(false, 1.0 / 60.0)
		var out := folder.path_join(tag + ".png")
		if frame.get_texture().get_image().save_png(out) != OK:
			quit(4)
			return
		print("Saved ", tag)
	quit()
