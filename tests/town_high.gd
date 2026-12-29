extends SceneTree
# Run in the main project using the high override, Forward+ and an absolute output folder.
const MINT_SHOTS = {"Mint-A-18cm":18, "Mint-B-23cm":23, "Mint-C-28cm":28}

func _initialize():
	run.call_deferred()

func run():
	var args := OS.get_cmdline_user_args()
	var houses := args.has("--houses")
	var props := args.has("--props")
	var upper := args.has("--kitchen")
	var review := args.has("--mint-review") or houses or props or upper
	var compact := RenderingServer.get_current_rendering_method()=="gl_compatibility"
	if args.is_empty() or DisplayServer.get_name()=="headless" or (RenderingServer.get_current_rendering_method()!="forward_plus" and not (review and compact)):
		quit(2)
		return
	var folder := args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var town = preload("res://town.gd").new()
	# One fresh process per variant gives TAA and reflection probes the same history.
	var mint := args.size() == 2 and MINT_SHOTS.has(args[1])
	if mint:
		town.mint_board_height_cm = MINT_SHOTS[args[1]]
	var frame := SubViewport.new()
	frame.size = Vector2i(960,540)
	frame.own_world_3d = true
	frame.use_taa = root.use_taa
	frame.screen_space_aa = root.screen_space_aa
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(frame)
	frame.add_child(town)
	town.build(9214)
	town.set_detail(not compact)
	town.apply_time_of_day(1 if mint or review else 4)
	if mint or review:
		if not town.materials.has(town.MINT_FACADE):
			push_error("Missing Mint siding material")
			quit(1)
			return
		town.town_fx.set_process(false)
		town.town_fx.dust.hide()
		for plume in town.town_fx.smoke: plume.hide()
	print("Low " if compact else "High ",frame.size," sets=",town.town_surfaces.sets.size()," ssil=",town.environment.ssil_enabled," probes=",town.town_fx.probes.size()," shadows=",ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size"))
	var camera := Camera3D.new()
	frame.add_child(camera)
	camera.make_current()
	for st in town.stations:
		if st.kind != "door": st.label.hide()
	var view := {
		"01-Asphalt":[Vector3(1.7,1.04,13.7),Vector3(.1,.24,9.3),60,9],
		"02-Fassade":[town.at(-1,13.,11.3,3.6),town.at(-1,18,8.,3.8),62,9],
		"03-Ziegel":[town.at(-1,30.,.5,9.),town.at(-1,33.5,1.66,8.45),46,9],
		"04-Dach":[town.at(-1,30.,-1.,11.5),town.at(-1,32,3.,7.9),58,9],
		"05-Putz":[town.at(1,16.,4.7,1.35),town.at(1,18.,3.8,1.32),52,9],
		"06-Beton":[town.at(1,18,-5.,1.2),town.at(1,21,-6.8,.46),60,9],
		"07-Eiche":[town.at(-1,19.,1.,1.4),town.at(-1,20.,2.6,.38),64,9],
		"08-Stahl":[Vector3(-1.3,1.12,-13.6),Vector3(-.2,1.35,-16),55,9],
		"09-Zaun":[town.at(1,58.,2.,1.45),town.at(1,60.9,0.,1.27),56,9],
		"10-Wueste":[Vector3(-20.,1.4,-40.),Vector3(-24.,.4,-44.),66,9],
		"11-Morgen":[Vector3(1.,3.2,13.),Vector3(0.,2.8,-6.),69,1],
		"12-Nachmittag":[Vector3(1.,3.2,13.),Vector3(0.,2.8,-6.),69,10],
		"13-Abend":[Vector3(1.,3.2,13.),Vector3(0.,2.8,-6.),69,20],
		"14-Nacht":[Vector3(1.,3.2,13.),Vector3(0.,2.8,-6.),69,25],
		"15-Schild":[Vector3(4.,2.1,15.),Vector3(0.,6.,27.),48,25],
	}
	if mint:
		view = {args[1]: view["02-Fassade"]}
	if review:
		view = {
			"01-Fassade":view["02-Fassade"],
			"02-Spielhoehe":[town.at(-1,12.1,6.5,1.67),town.at(-1,18,6.2,3.42),74],
			"03-Ecke":[town.at(-1,15.,14.,1.67),town.at(-1,18,11.8,3.45),75],
			"04-Dach":[town.at(-1,14.95,14.8,8.7),town.at(-1,18.,10.,6.92),52],
			"05-Treppe":[town.at(-1,44.,15.,5.),town.at(-1,38.,10.,4.7),65],
			"06-Garage":[town.at(-1,13.,-6.,4.8),town.at(-1,18.,-.5,4.55),69],
			"07-Seite":[town.at(-1,23.5,16.,1.67),town.at(-1,24.,12.,3.55),75],
		}
	if houses:
		view = {}
		for s in [1,-1]:
			var name_tag = "Mint" if s<0 else "Sonne"
			view[name_tag+"-Strasse"] = [town.at(s,10.7,3.8,1.67),town.at(s,18.,3.4,3.27),65]
			view[name_tag+"-Eingang"] = [town.at(s,14.,1.16,1.62),town.at(s,18.,1.12,1.52),60]
			view[name_tag+"-Veranda"] = [town.at(s,13.,-4.1,1.72),town.at(s,17.4,1.05,1.87),55]
			view[name_tag+"-Ecke"] = [town.at(s,14.4,13.55,2.),town.at(s,18.,11.,3.66),76]
			view[name_tag+"-Garten"] = [town.at(s,43.,4.7,1.67),town.at(s,38.,1.,2.15),62]
			view[name_tag+"-Innen"] = [town.at(s,21.6,1.24,1.62),town.at(s,18.,1.02,1.42),61]
			view[name_tag+"-Dach"] = [town.at(s,14.8,14.,8.7),town.at(s,18.,9.,6.92),62]
	if props:
		view = {}
		for s in [-1,1]:
			var house = "Mint" if s<0 else "Sonne"
			view[house+"-Blumen"] = [town.at(s,15.95,4.52,1.43),town.at(s,17.42,3.8,.85),45]
			view[house+"-Fenster"] = [town.at(s,14.97,2.15,4.54),town.at(s,17.59,1.55,3.97),48]
			view[house+"-Fernseher"] = [town.at(s,21.95,1.96,1.38),town.at(s,21.59,-1.00,1.02),48]
			view[house+"-Regal"] = [town.at(s,24.40,1.28,1.54),town.at(s,25.02,-1.48,1.31),57]
			view[house+"-Buecher"] = [town.at(s,25.25,.04,1.60),town.at(s,24.92,-1.43,1.36),47]
			view[house+"-Sofa"] = [town.at(s,20.36,1.20,1.53),town.at(s,22.2,4.02,1.19),58]
			view[house+"-Tisch"] = [town.at(s,20.91,2.52,1.34),town.at(s,19.98,4.15,.786),45]
			view[house+"-Wohnzimmer"] = [town.at(s,19.22,2.17,1.63),town.at(s,23.38,-1.02,1.17),56]
			view[house+"-Seitenbeet"] = [town.at(s,16.33,9.43,1.30),town.at(s,17.48,10.48,.86),51]
	if upper:
		view = {}
		for s in [-1,1]:
			var house = "Mint" if s<0 else "Sonne"
			view[house+"-Kueche"] = [town.at(s,33.23,3.98,1.66),town.at(s,34.02,-1.15,1.47),50]
			view[house+"-Geschirr"] = [town.at(s,31.54,1.23,1.71),town.at(s,32.14,-1.3,1.98),48]
			view[house+"-Spuele"] = [town.at(s,32.14,.47,1.89),town.at(s,33.28,-1.24,1.32),46]
			view[house+"-Herd"] = [town.at(s,34.45,.42,1.67),town.at(s,35.374,-1.14,1.32),46]
			view[house+"-Ofen"] = [town.at(s,34.95,1.96,1.39),town.at(s,36.16,-.76,1.16),53]
			view[house+"-Musikecke"] = [town.at(s,22.72,8.52,5.08),town.at(s,21.82,5.6,4.95),58]
			view[house+"-Anlage"] = [town.at(s,21.13,7.36,5.39),town.at(s,21.62,5.66,4.91),44]
			view[house+"-Galerie"] = [town.at(s,23.61,10.69,5.06),town.at(s,28.22,8.55,5.04),63]
			view[house+"-Fenster"] = [town.at(s,25.39,8.63,5.17),town.at(s,22.61,11.67,5.018),55]
	await process_frame
	for tag in view:
		if args.size()>(2 if review else 1) and not args.has(tag): continue
		var shot: Array = view[tag]
		if not (mint or review): town.daylight.tick(town,shot[3],false,7.)
		camera.fov = shot[2]
		camera.look_at_from_position(shot[0],shot[1])
		camera.reset_physics_interpolation()
		camera.force_update_transform()
		await process_frame
		print("Start ",tag," ",Time.get_ticks_msec())
		if mint or review: RenderingServer.force_draw(false,1./60.)
		RenderingServer.force_draw(false,1./60.)
		print("Read ",tag," ",Time.get_ticks_msec())
		var result := frame.get_texture().get_image().save_png(folder.path_join(tag+".png"))
		print("Shot ",tag," ",error_string(result)," ",Time.get_ticks_msec())
		if result != OK:
			quit(1)
			return
	quit()
