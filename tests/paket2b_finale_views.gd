extends SceneTree

# Renders all 9 Paket 2b visual comparison views (Draft-Reroll, Career, Bunker
# Exit + Spawn Hatch, Outdoor Firehouse Exit, Silo Red-Alert, 3 Nuke Cutscene
# keyframes, and TITAN Victory Summary) on both High-PC (Forward+ 1280x720) and
# Chromebook (OpenGL3 960x540).
# Args: <output_dir> [low]

const Career = preload("res://career.gd")

class ViewGame:
	extends "res://game.gd"
	func verify():
		pass

func _initialize():
	run.call_deferred()

func capture(folder: String, tag: String, high: bool):
	await process_frame
	for _i in 3:
		RenderingServer.force_draw(false, 1.0 / 60.0)
	var img := root.get_texture().get_image()
	var err := img.save_png(folder.path_join(tag + ".png"))
	print("Saved ", tag, " ", img.get_size(), " ", error_string(err))
	return err == OK

func run():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Usage: paket2b_finale_views.gd -- <output_dir> [low]")
		quit(2)
		return
	var folder: String = args[0]
	var compact := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var high := (not args.has("low")) and (not compact)
	var view_size := Vector2i(1280, 720) if high else Vector2i(960, 540)
	DirAccess.make_dir_recursive_absolute(folder)

	var win := root
	win.size = view_size
	DisplayServer.window_set_size(view_size)
	print("Paket2b views renderer=", RenderingServer.get_current_rendering_method(), " high=", high, " size=", view_size)

	var g := ViewGame.new()
	g.testing = true
	g.high_detail = high
	g.location = 1
	g.time_of_day = 1
	root.add_child(g)
	g.display_options.fit(win)
	await process_frame
	g.career = Career.new()
	g.career.balance = 320
	g.career.reroll_rank = 2 # 4 rerolls total (2 base + 2 purchased)
	g.career.titan_clears = 1
	g.start(9214)
	g.yard.set_detail(high)
	g.yard.apply_time_of_day(1)
	if g.yard.town_fx:
		g.yard.town_fx.set_process(false)
		g.yard.town_fx.dust.hide()
		for c in g.yard.town_fx.smoke:
			c.hide()
	await process_frame
	await process_frame

	var ok := true
	var exits_removed := args.has("--exits-removed")

	if not exits_removed:
		# 1. Draft screen with Reroll button ([R], 3/4 remaining pips)
		g.wave = 5
		g.finish_wave()
		g.picks = [0, 4, 20]
		g.qualities = [1, 2, 3]
		g.draft_rerolls = 3
		g.pad_index = -1
		g.hud.queue_redraw()
		ok = (await capture(folder, "01-Draft-Reroll", high)) and ok

		# 2. Career Tab 3 (Einsatz) showing Reroll upgrade row + TITAN-ABZEICHEN badge
		g.career_tab = 3
		g.career_from = "menu"
		g.change("career")
		g.hud.queue_redraw()
		ok = (await capture(folder, "02-Karriere-Reroll-Abzeichen", high)) and ok

	# Prepare open HV bunker for 3D shots
	g.change("fight")
	g.yard.power = true
	g.yard.targets.restore(g.yard.targets.ALL)
	g.yard.bunker.prepare(g.yard)
	g.yard.bunker.advance_gate(g.yard, g.yard.bunker.OPEN_TIME + 0.1)
	g.yard.bunker.apply_generator_state(7, 3, true)
	g.yard.refresh_machines(g.perks, g.perk_tiers, true)
	g.yard.bunker.sync_machines(3, 300.0)
	g.armor_tier = 3
	g.armor = 300.0
	g.yard.bunker.tick_machines(2.0)

	# Hide first-person weapon cleanly for environment inspection shots
	g.view_model.visible = false
	var ext_cam := Camera3D.new()
	ext_cam.fov = 62.0
	ext_cam.near = 0.2
	ext_cam.far = 900.0
	g.yard.add_child(ext_cam)
	ext_cam.current = true

	var p: Vector3 = g.yard.bunker.ORIGIN

	# 3. Bunker unlocked emergency exit door (West) + active bunker spawn hatch (Silo SW)
	if g.yard.bunker.bunker_hatches.size() >= 4:
		var bh = g.yard.bunker.bunker_hatches[3] # Zone 04 SW hatch near West door
		bh.alarm = OmniLight3D.new()
		bh.alarm.position = Vector3.UP * 0.55
		bh.alarm.omni_range = 4.2
		bh.alarm.light_color = Color("ff8c24")
		bh.alarm.light_energy = 3.6
		bh.alarm.light_cull_mask = 1 << 8
		bh.root.add_child(bh.alarm)
		for i in bh.plates.size():
			var s = -1.0 if i == 0 else 1.0
			bh.plates[i].rotation.z = -s * 1.25
	# 3. Clean West silo wall (no Notausgang door) + active glowing bunker floor spawn hatch
	g.body.position = p + Vector3(13.8, 0.0, 27.5)
	g.interact = null
	g.title_time = 0.0
	g.hud.queue_redraw()
	ext_cam.fov = 66.0
	ext_cam.look_at_from_position(p + Vector3(13.8, 2.35, 25.0), p + Vector3(5.2, 0.85, 29.0))
	ok = (await capture(folder, "03-Bunker-Spawnluke-Ohne-Notausgang", high)) and ok

	# 4. Feuerwache bay cleanly clear (no Notausgang floor pad or pole)
	g.interact = null
	g.body.position = Vector3(-1.4, 0.0, -22.0)
	g.title_time = 0.0
	g.hud.queue_redraw()
	ext_cam.fov = 60.0
	ext_cam.look_at_from_position(Vector3(-0.3, 2.15, -18.8), Vector3(-3.3, 0.75, -24.1))
	ok = (await capture(folder, "04-Feuerwache-Ohne-Notausgang", high)) and ok

	# 5. Zone 04 Silo in active Rocket Launch red-alert state + pit glow + HUD timer
	g.wave = 10
	g.exfil.start_nuke_exfil(g, g.exfil.DURATION_NUKE)
	g.exfil.timer = 48.0
	g.title_time = 0.0
	g.yard.bunker.tick_machines(1.3, true, 0.36)
	g.body.position = p + Vector3(15.5, 0.0, 7.6)
	g.interact = g.yard.bunker.stations[4] # rocket_launch
	g.hud.queue_redraw()
	ext_cam.fov = 72.0
	ext_cam.look_at_from_position(p + Vector3(23.5, 2.75, 13.8), p + Vector3(14.5, 1.35, 9.2))
	ok = (await capture(folder, "05-Silo-Startpult-Alarm", high)) and ok

	if exits_removed:
		ext_cam.queue_free()
		g.free()
		quit(0 if ok else 1)
		return

	# Remove extra helper camera before cutscene creates its own active Camera3D
	ext_cam.queue_free()
	await process_frame

	# 6-8. Panorama Nuke Cutscene keyframes (with cinema letterbox bars & captions!)
	g.exfil.nuke_won = true
	g.exfil.won = true
	g.exfil.nuke_mode = false
	g.exfil.active = false
	g.start_nuke_cutscene()

	g.nuke_cutscene.seek(g, 4.35)
	g.hud.queue_redraw()
	ok = (await capture(folder, "06-Cutscene-Siloklappen-Start", high)) and ok

	g.nuke_cutscene.seek(g, 7.05)
	g.hud.queue_redraw()
	ok = (await capture(folder, "07-Cutscene-Detonation-Druckwelle", high)) and ok

	g.nuke_cutscene.seek(g, 10.15)
	g.hud.queue_redraw()
	ok = (await capture(folder, "08-Cutscene-Atompilz-Panorama", high)) and ok

	# 9. Victory End Summary (TITAN ABGESCHLOSSEN, +100% ATOM-EXFIL, TITAN-ABZEICHEN)
	g.kills = 86
	g.head_kills = 34
	g.boss_kills = 2
	g.cleared = 10
	g.run_damage = 42850.0
	g.run_revives = 1
	g.run_weapon_xp[16] = 640
	g.run_weapon_xp[11] = 280
	g.career.titan_clears = 0 # so first victory badge shows nicely
	g.finish_nuke_cutscene()
	g.hud.queue_redraw()
	ok = (await capture(folder, "09-Sieges-Endabrechnung-TITAN", high)) and ok

	g.free()
	quit(0 if ok else 1)
