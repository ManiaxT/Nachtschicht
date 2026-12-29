extends SceneTree
# Renders showcase inspection views of all 8 Nuketown Asset-Testwelt zones (+ overview & night).
# Usage:
#   godot --path ... --script tests/asset_world_views.gd -- <out_dir>

class Capture:
	extends "res://game.gd"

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
		var img := vp.get_texture().get_image()
		var err := img.save_png(folder.path_join(filename))
		printerr("AssetWorld Shot ", filename, " ", error_string(err), " size=", img.get_size())
		return err == OK

	func place_cam(pos: Vector3, target: Vector3, fov_deg: float = 68.0):
		cam.fov = fov_deg
		body.position = Vector3(pos.x, pos.y - 1.68, pos.z)
		body.rotation = Vector3.ZERO
		cam.position = Vector3(0.0, 1.68, 0.0)
		cam.rotation = Vector3.ZERO
		body.force_update_transform()
		cam.force_update_transform()
		cam.look_at(target)

	func verify():
		var args := OS.get_cmdline_user_args()
		if args.is_empty() or DisplayServer.get_name() == "headless":
			printerr("Absolute output dir and non-headless display required")
			get_tree().quit(2)
			return
		var folder := args[0]
		DirAccess.make_dir_recursive_absolute(folder)

		high_detail = RenderingServer.get_current_rendering_method() == "forward_plus"
		open_asset_world()
		await get_tree().process_frame
		await get_tree().process_frame

		set_physics_process(false)
		set_process(false)
		yard.hud_visible = false
		hud.visible = false

		var shots := [
			["00-Uebersicht.png", 1, Vector3(-42.0, 28.0, 118.0), Vector3(0.0, 1.0, 32.0), 66.0],
			["01-Vegetation-Flora.png", 1, Vector3(-2.0, 3.6, -15.5), Vector3(-2.0, 2.2, -31.0), 72.0],
			["01b-Vegetation-Garten.png", 1, Vector3(-2.0, 2.4, -12.5), Vector3(-2.0, 0.7, -21.0), 70.0],
			["02-Felsen-Materialien.png", 1, Vector3(-2.0, 3.4, 4.5), Vector3(-2.0, 1.2, -6.5), 72.0],
			["03-Strasse-Architektur.png", 1, Vector3(-6.0, 3.8, 22.0), Vector3(-6.0, 2.2, 8.5), 72.0],
			["03b-Strasse-Nah.png", 1, Vector3(-4.0, 2.3, 22.8), Vector3(-4.0, 1.0, 16.5), 70.0],
			["04-Fahrzeuge.png", 1, Vector3(-4.0, 4.8, 48.0), Vector3(-4.0, 1.8, 32.0), 70.0],
			["05-Garten-Feuerwache.png", 1, Vector3(0.0, 4.8, 66.0), Vector3(0.0, 1.5, 52.5), 72.0],
			["06-Innenraeume-Moebel.png", 1, Vector3(-4.0, 3.8, 84.5), Vector3(-4.0, 1.2, 70.5), 72.0],
			["07-Spielobjekte.png", 1, Vector3(-4.0, 3.6, 104.0), Vector3(-4.0, 1.4, 90.0), 72.0],
			["08-Figuren-Zombies.png", 1, Vector3(-2.0, 2.6, 117.5), Vector3(-2.0, 1.2, 106.5), 70.0],
			["09-Nacht-Inspektion.png", 3, Vector3(-6.0, 3.4, 103.5), Vector3(-6.0, 1.5, 89.5), 70.0],
		]
		for s in shots:
			yard.apply_time_of_day(s[1])
			place_cam(s[2], s[3], s[4])
			if not await snap(folder, s[0], 2):
				get_tree().quit(1)
				return

		# Also capture one HUD-visible view showing the live in-world Asset-Welt HUD strip!
		yard.apply_time_of_day(1)
		yard.teleport_zone(0)
		yard.sync_camera(body, cam)
		yard.hud_visible = true
		hud.visible = true
		hud.queue_redraw()
		await get_tree().process_frame
		if not await snap(folder, "10-HUD-Ansicht.png", 2):
			get_tree().quit(1)
			return

		print("AssetWorld views DONE")
		get_tree().quit(0)


func _initialize():
	root.add_child(Capture.new())
