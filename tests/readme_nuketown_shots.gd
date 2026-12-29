extends SceneTree
# Renders all 1280x720 Forward+ High Nuketown showcase images for README.md.
# Run via:
# W=1280 H=720 bash ../.tools/virtual-screen/run.sh --path "$PWD/tmp/town-import" \
#   --disable-render-loop --fixed-fps 60 --script "$PWD/tests/readme_nuketown_shots.gd" -- "$PWD/output"

class Capture:
	extends "res://game.gd"

	func menu():
		# Skip constructing the Frostwacht V2 3D menu stage during Nuketown screenshot capture.
		state = "menu"

	func snap(folder: String, filename: String, warm_draws := 2) -> bool:
		body.reset_physics_interpolation()
		cam.reset_physics_interpolation()
		body.force_update_transform()
		cam.force_update_transform()
		var vp := get_viewport()
		var had_taa := vp.use_taa
		vp.use_taa = false
		vp.use_taa = had_taa
		await get_tree().process_frame
		for _i in warm_draws:
			RenderingServer.force_draw(false, 1.0 / 60.0)
		var out_path := folder.path_join(filename)
		var img := vp.get_texture().get_image()
		var err := img.save_png(out_path)
		printerr("README Shot ", filename, " ", error_string(err), " size=", img.get_size(), " ms=", Time.get_ticks_msec())
		return err == OK

	func verify():
		var args := OS.get_cmdline_user_args()
		if args.is_empty() or DisplayServer.get_name() == "headless":
			printerr("Absolute output directory and non-headless display required")
			get_tree().quit(2)
			return
		var folder := args[0]
		DirAccess.make_dir_recursive_absolute(folder)
		var only := args.slice(1)
		printerr("README Capture start ms=", Time.get_ticks_msec(), " only=", only)

		location = 1 # Nuketown
		high_detail = true
		time_of_day = 1 # Tag / Mittag
		start(654)
		yard.apply_time_of_day(1)
		yard.set_detail(true)
		await get_tree().physics_frame
		title_time = 0.0
		info_time = 0.0
		# Let weapon viewmodel and HUD settle cleanly for the first-person hero shot.
		cam.rotation.x = 0.114
		for _i in 3:
			await get_tree().process_frame
		if hud:
			hud.queue_redraw()
		printerr("README Capture ready: method=", RenderingServer.get_current_rendering_method(),
			" size=", get_viewport().size, " ssil=", yard.environment.ssil_enabled,
			" shadows=", ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size"),
			" ms=", Time.get_ticks_msec())

		if only.is_empty() or only.has("Nuketown.png"):
			if not await snap(folder, "Nuketown.png", 3):
				return fail("Nuketown.png")

		# Freeze gameplay simulation so midair cameras and interiors stay completely clean.
		set_physics_process(false)
		set_process(false)
		held.visible = false
		hud.visible = false
		cam.position = Vector3(0.0, cam_eye_y, 0.0)
		cam.fov = 75.0

		var day_shots := [
			["Nuketown-Draufsicht.png", Vector3(0.0, 59.0, 0.0), Vector3(0.0, 0.0, -0.01), 75.0],
			["Nuketown-Uebersicht.png", Vector3(-8.0, 10.0, 24.0), Vector3(1.0, 1.4, -1.0), 75.0],
			["Nuketown-Garten.png", yard.at(-1, 51.0, 3.0, 1.0), yard.at(-1, 38.0, 5.0, 3.0), 75.0],
			["Nuketown-Wohnzimmer.png", yard.at(1, 19.0, 1.0, 0.05), yard.at(1, 31.0, 2.0, 1.67), 75.0],
			["Nuketown-Mint.png", yard.at(-1, 25.9, 1.3, 0.04), yard.at(-1, 21.0, 2.4, 1.35), 75.0],
			["Nuketown-Kueche.png", yard.at(1, 32.0, 3.9, 0.04), yard.at(1, 33.0, -1.0, 1.4), 75.0],
			["Nuketown-Fenster.png", yard.at(1, 35.0, 10.0, yard.LEVEL + 0.035), yard.at(1, 23.0, 9.0, 5.03), 75.0],
			["Nuketown-Laster.png", yard.truck_frame * Vector3(-2.2, 0.27, -11.0), yard.truck_frame * Vector3(0.0, 2.33, -4.0), 75.0],
			["Nuketown-Umzugswagen.png", yard.truck_frame * Vector3(-6.0, 0.25, -3.9), yard.truck_frame * Vector3(0.0, 2.0, -2.36), 75.0],
			["Nuketown-Ortsschild.png", Vector3(-4.8, 2.2 - cam_eye_y, 11.8), Vector3(0.0, 5.2, 27.0), 56.0],
		]
		for s in day_shots:
			var fname: String = s[0]
			if not only.is_empty() and not only.has(fname):
				continue
			cam.fov = s[3]
			body.position = s[1]
			body.force_update_transform()
			cam.look_at(s[2])
			if not await snap(folder, fname, 2):
				return fail(fname)

		if only.is_empty() or only.has("Nuketown-Nacht.png"):
			# Hide station floating buy-labels for a clean cinematic night vista, keep doors/marquee intact.
			for st in yard.stations:
				if st.kind != "door" and st.label:
					st.label.hide()
			yard.apply_time_of_day(3) # Mondlicht & beleuchtetes Ortsschild + kantige 1950er-Laternen
			cam.fov = 69.0
			body.position = Vector3(1.0, 3.2 - cam_eye_y, 13.4)
			body.force_update_transform()
			cam.look_at(Vector3(0.0, 2.6, -6.0))
			if not await snap(folder, "Nuketown-Nacht.png", 3):
				return fail("Nuketown-Nacht.png")

		print("README Nuketown capture DONE")
		get_tree().quit()

func _initialize():
	root.add_child(Capture.new())
