extends SceneTree
# godot --path Chromebook/spiel --rendering-method gl_compatibility --resolution 640x360 --script ../../tests/town_views.gd -- /absolute/output [1|2|3] [legacy]
# Add --headless before --path to check construction and camera transforms only.
func _initialize():
	run.call_deferred()

func run():
	var args := OS.get_cmdline_user_args()
	var headless := DisplayServer.get_name() == "headless"
	var mode := 1
	if args.size() > 1:
		if args[1] not in ["0","1","2","3"]:
			quit(2)
			return
		mode = int(args[1])
	if not headless:
		if args.is_empty() or not args[0].is_absolute_path() or DirAccess.make_dir_recursive_absolute(args[0]) != OK:
			push_error("Absolute output directory required")
			quit(2)
			return
	var town = preload("res://town.gd").new()
	var legacy := args.size() > 2 and args[2] == "legacy"
	if legacy: town.town_surfaces.enabled = false
	root.add_child(town)
	town.build(9214)
	town.apply_time_of_day(mode)
	town.set_detail(not town.town_surfaces.compact)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	camera.fov = 68
	var views := {
		"asphalt": [Vector3(0,1.55,14),Vector3(0,0,10)],
		"wendeplatz": [Vector3(0,1.7,12),Vector3(0,2,0)],
		"bus": [Vector3(-.6,1.55,6),town.bus_frame.origin+Vector3.UP*1.35],
		"mint": [town.at(-1,13,4,1.7),town.at(-1,23,4,3)],
		"innen": [town.at(-1,21,2,1.6),town.at(-1,26,6,1.5)],
		"garten": [town.at(-1,43,5,1.7),town.at(-1,51,10,1.4)]
	}
	for tag in views:
		camera.look_at_from_position(views[tag][0],views[tag][1])
		camera.reset_physics_interpolation()
		if not camera.global_transform.is_finite():
			quit(1)
			return
		if headless: continue
		# Let visibility, mip selection and one-shot probes settle after camera cuts.
		for frame in 12: await process_frame
		await RenderingServer.frame_post_draw
		var path := args[0].path_join("%s-%d-%s.png" % [tag,mode,"legacy" if legacy else "pbr"])
		if root.get_texture().get_image().save_png(path) != OK:
			push_error(path)
			quit(1)
			return
	print("Town views: ",views.size()," headless=",headless)
	quit()
