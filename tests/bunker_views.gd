extends SceneTree
# Fixed camera capture for the TITAN bunker. Use --disable-render-loop --fixed-fps 60.
const TOWN = preload("res://town.gd")

func _initialize():
	run.call_deferred()

# Material comparison on software Vulkan. Build the actual shelter, terrain and
# interior without the distant streets, vehicles or their GI bake.
func build_section(town):
	# Own the unused mystery-box parts so the scene tear-down frees them too.
	town.add_child(town.mystery)
	town.mystery.hide()
	for part in [town.mystery.lid,town.mystery.stage,town.mystery.lamp]:
		town.mystery.add_child(part)
	town.frames={-1:Basis(Vector3.UP,PI-.33),1:Basis(Vector3.UP,.257),0:Basis.IDENTITY}
	town.add_child(town.solid_body)
	town.atmosphere()
	town.sunlight()
	town.terrain()
	town.backyard(1)
	town.mannequins()
	town.station(town.at(1,57.,-9.3),"perk",1,town.R.PRICES[1],-town.frame(1).x)
	var dispenser=town.stations.back().machine
	if dispenser.has_method("use_variant_c"): dispenser.use_variant_c()
	town.hatch(1,[54.2,-9.3,-1,0,"shelter"])
	town.bake()
	town.lanes.build(town)
	town.bunker.sync_gate(town)

func run():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(args[0])
	seed(9214)
	var frame := SubViewport.new()
	frame.size = Vector2i(1152, 648)
	frame.use_taa = root.use_taa
	frame.own_world_3d = true
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(frame)
	var town = TOWN.new()
	frame.add_child(town)
	if args.has("--section"):
		build_section(town)
	else:
		town.build(9214)
	var compact=RenderingServer.get_current_rendering_method()=="gl_compatibility"
	town.set_detail(not compact)
	print("Bunker views ",RenderingServer.get_current_rendering_method()," detail=",town.town_detail)
	if town.town_fx:
		town.town_fx.set_process(false)
		town.town_fx.dust.hide()
		for cloud in town.town_fx.smoke: cloud.hide()
	for station in town.stations:
		if station.kind != "door": station.label.hide()
	var camera := Camera3D.new()
	frame.add_child(camera)
	camera.make_current()
	var p=town.bunker.ORIGIN
	var shots={
		"Westgarage":[town.at(-1,17.92,-7.65,1.65),town.at(-1,22,-7,1.64),63.],
		"Feuerwache":[Vector3(-1.28,1.73,-12.38),Vector3(0,2.36,-16),79.],
		"Ostgarten":[town.at(1,47.5,-8.8,1.68),town.at(1,54,-9.6,1.95),68.],
		"Tor":[town.at(1,55.25,-6.8,1.64),town.at(1,55.25,-14,1.38),69.],
		"Abgang":[town.at(1,55.25,-6.8,1.64),town.at(1,55.25,-14,1.38),69.],
		"Rampe":[Vector3(50.15,1.63,-28.4),Vector3(50.15,-3.,-41),65.],
		"Schleuse":[p+Vector3(90.8,1.71,17),p+Vector3(74,1.61,17),65.],
		"DekonInnen":[p+Vector3(76.5,1.68,17),p+Vector3(84,1.86,17),67.],
		"DekonSeite":[p+Vector3(79.4,1.68,17.4),p+Vector3(83.3,1.74,13.4),64.],
		"DekonEingang":[p+Vector3(84.5,1.68,16.3),p+Vector3(85.57,1.66,13.52),66.],
		"Spruehnebel":[p+Vector3(90.8,1.71,17),p+Vector3(74,1.61,17),65.],
		"Dekon":[p+Vector3(76.5,1.69,18.55),p+Vector3(65,1.6,15.9),70.],
		"Duschen":[p+Vector3(65.5,1.65,20.55),p+Vector3(59.3,1.46,16.9),65.],
		"Spinde":[p+Vector3(67.35,1.62,17.92),p+Vector3(72.5,1.5,12),64.],
		"Waffenkammer":[p+Vector3(71.75,2.08,13.65),p+Vector3(71.75,1.28,25),73.],
		"Labor":[p+Vector3(63.25,1.71,10.72),p+Vector3(72.6,1.65,4.55),64.],
		"Einblick":[p+Vector3(66.89,1.87,11.02),p+Vector3(72.4,1.52,6.55),53.],
		"Messplatz":[p+Vector3(75.16,1.7,5.87),p+Vector3(71.3,1.42,.9),61.],
		"Laborrueckseite":[p+Vector3(72.73,1.665,11.15),p+Vector3(71.5,1.465,7.65),64.],
		"Overclock":[p+Vector3(70.77,1.665,4.15),p+Vector3(72.,1.465,7.65),64.],
		"Kammer":[p+Vector3(77.9,1.72,6.51),p+Vector3(84.82,1.7,4.72),60.],
		"Laborwege":[p+Vector3(82.65,1.62,5.5),p+Vector3(66.1,1.54,6.6),64.],
		"Lack":[p+Vector3(68.08,1.46,9.34),p+Vector3(69.95,1.35,7.86),52.],
		"Depot":[p+Vector3(64.9,1.68,25.4),p+Vector3(71.75,1.21,29.3),67.],
		"Werkbank":[p+Vector3(68.25,1.85,23.23),p+Vector3(72.04,1.02,26.67),54.],
		"Panzerung":[p+Vector3(77.29,1.61,28.96),p+Vector3(78.55,1.47,32.85),53.],
		"Maschinenhalle":[p+Vector3(55.16,1.75,12.65),p+Vector3(43.6,1.7,6.51),62.],
		"Schalttafel":[p+Vector3(40.76,1.68,5.24),p+Vector3(45.44,1.55,1.33),60.],
		"Startpult":[p+Vector3(14.17,1.87,7.78),p+Vector3(15.48,1.19,4.75),52.],
		"Silozugang":[p+Vector3(21.3,1.72,11.46),p+Vector3(19.9,1.45,4.3),69.],
		"Silomitte":[p+Vector3(15.5,1.69,9.43),p+Vector3(15.5,1.34,4.),65.],
		"Schacht":[p+Vector3(19.45,1.81,21.97),p+Vector3(15.59,.89,17.04),75.],
		"Kantine":[p+Vector3(51.34,1.77,27.56),p+Vector3(45.35,1.24,24.07),62.],
		"Ausgabe":[p+Vector3(49.27,1.66,22.37),p+Vector3(48.31,1.48,18.3),56.],
		"Quartiere":[p+Vector3(39.15,1.73,28.5),p+Vector3(34.85,1.05,32.13),64.],
		"Generator":[p+Vector3(49.45,2.1,16.1),p+Vector3(44.75,1.65,8.75),34.],
		"Kueche":[p+Vector3(37.8,1.73,29.8),p+Vector3(44,1.55,17),69.],
		"Silo":[p+Vector3(29,1.66,11),p+Vector3(15,1.75,17),64.]
	}
	town.apply_time_of_day(1)
	var sequence=args.has("--door")
	if sequence:
		var cam_pose=[town.at(1,55.25,-8.25,1.66),town.at(1,55.25,-12.76,1.45),51.]
		shots={"Tor":cam_pose,"Stromlos":cam_pose}
		for i in 41: shots["Schott%02d"%i]=cam_pose
	for tag in shots:
		if not sequence and args.size() > 1 and not args.has(tag): continue
		if tag not in ["Tor","Westgarage","Feuerwache","Ostgarten"]:
			town.targets.restore(town.targets.ALL)
			town.power=tag!="Stromlos"
			town.bunker.pose_gate(town)
			town.bunker.advance_gate(town,1./16. if sequence else town.bunker.OPEN_TIME)
		if tag=="Spruehnebel":
			town.bunker.rinse.tick(Vector3(84.,0,17),1./60.)
			for i in 27: await process_frame
		var shot: Array = shots[tag]
		camera.fov = shot[2]
		camera.look_at_from_position(shot[0], shot[1])
		camera.reset_physics_interpolation()
		camera.force_update_transform()
		# Do not reuse the previous room as temporal history after a camera cut.
		frame.use_taa=false
		frame.use_taa=root.use_taa
		await process_frame
		RenderingServer.camera_set_transform(camera.get_camera_rid(), camera.global_transform)
		for i in (1 if compact else 2):
			RenderingServer.force_draw(false, 1./60.)
		var err = frame.get_texture().get_image().save_png(args[0].path_join(tag+".png"))
		print(tag, " ", error_string(err))
		if tag=="Spruehnebel": town.bunker.rinse.reset()
		if err != OK:
			quit(1)
			return
	frame.free()
	await process_frame
	quit()
