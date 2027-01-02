extends SceneTree

const Career = preload("res://career.gd")

# Comprehensive test suite for Paket 2b final steps:
# 1. Draft-Rerolls (2 base + [60, 150, 280, 450] permanent career upgrades -> max 6)
# 2. 5 Bunker Spawn Hatches (dynamic on open/close, underground preference, clear path)
# 3. 2 HV-gated Emergency Exits (Westgarten & Feuerwache, indoor<->outdoor, zero Label3D leaks)
# 4. TITAN-06 Rocket Exfil (HV gate, Co-op vote, timeout fallback, cutscene 4-beat progression, +100% bonus & persistent badge)

class Sample:
	extends "res://game.gd"
	var failures := 0

	func check(ok: bool, why: String):
		if not ok:
			push_error(why)
			failures += 1

	func open_bunker():
		yard.power = true
		for i in 6:
			yard.targets.remove(i)
		yard.bunker.prepare(yard)
		yard.bunker.advance_gate(yard, yard.bunker.OPEN_TIME + 0.1)
		yard.refresh_machines(perks, perk_tiers, is_high_voltage())
		check(yard.bunker.active, "Bunker did not open")

	func find_bunker_st(kind: String, id_filter := -1, dir_filter := ""):
		for st in yard.bunker.interactive_stations():
			if st.kind == kind and (id_filter < 0 or int(st.get("id", -1)) == id_filter) and (dir_filter == "" or st.get("dir", "") == dir_filter):
				return st
		return null

	func check_labels():
		var forbidden := []
		for n in yard.NAMES:
			forbidden.append(n.to_upper())
		for z in yard.bunker.ZONES:
			for part in z[1].substr(4).split(" · "):
				forbidden.append(part.to_upper())
		for lbl in yard.find_children("*", "Label3D", true, false):
			var up: String = lbl.text.to_upper()
			for bad in forbidden:
				check(not up.contains(bad), "Forbidden area name in Label3D: %s (matched %s)" % [lbl.text, bad])

	func verify():
		# --- 1. DRAFT-REROLLS & CAREER PERSISTENCE ---
		career = Career.new()
		check(career.COUNT == 23, "Career.COUNT must stay 23")
		check(career.max_rerolls() == 2, "Base rerolls must be 2")
		check(career.REROLL_COSTS == [60, 150, 280, 450], "Reroll costs mismatch")
		# Cannot buy without enough marks
		career.balance = 59
		check(not career.buy_reroll(), "Should reject reroll upgrade with 59 marks")
		career.balance = 60 + 150 + 280 + 450
		for expected_cost in [60, 150, 280, 450]:
			check(career.reroll_cost() == expected_cost, "Expected reroll cost %d" % expected_cost)
			check(career.buy_reroll(), "Failed buying reroll upgrade at %d" % expected_cost)
		check(career.max_rerolls() == 6, "Max rerolls must be 6")
		check(career.reroll_cost() == 0 and not career.buy_reroll(), "Should cap at 4 upgrades")
		check(career.balance == 0, "Exact marks deduction failed")
		# Persistence across ConfigFile + retention across Prestige promote()
		career.titan_clears = 2
		var cfg := ConfigFile.new()
		career.write_to(cfg)
		var restored := Career.new()
		restored.restore(cfg, 86400)
		check(restored.reroll_rank == 4 and restored.max_rerolls() == 6, "Reroll rank did not persist")
		check(restored.titan_clears == 2 and restored.has_titan_badge(), "TITAN badge did not persist")
		restored.balance = 200
		for i in 10:
			restored.buy(i)
		restored.paid = true
		check(restored.promote(), "Prestige promote failed")
		check(restored.reroll_rank == 4 and restored.has_titan_badge(), "Prestige must retain rerolls and TITAN badge")

		# Gameplay draft reroll flow
		career = Career.new()
		location = 1
		start(9214)
		await get_tree().physics_frame
		check(draft_rerolls == 2, "New run should start with 2 rerolls")
		wave = 3
		finish_wave()
		check(state == "draft", "Should be in draft state")
		var old_picks = picks.duplicate()
		check(reroll_draft(), "First draft reroll failed")
		check(draft_rerolls == 1, "draft_rerolls should decrement to 1")
		var overlap = 0
		for p in picks:
			if p in old_picks: overlap += 1
		check(overlap == 0, "Reroll should avoid repeating current 3 picks (overlap=%d)" % overlap)
		check(reroll_draft(), "Second draft reroll failed")
		check(draft_rerolls == 0 and not reroll_draft(), "Should block reroll at 0")
		choice(0)
		check(state == "fight", "Choice should resume fight")

		# --- 2. BUNKER SPAWN HATCHES & EMERGENCY EXITS ---
		check(yard.arrivals.hatches.size() == 28, "Closed bunker must have exactly 28 hatches (got %d)" % yard.arrivals.hatches.size())
		open_bunker()
		check(yard.arrivals.hatches.size() == 33, "Open bunker must have 33 hatches (28 + 5, got %d)" % yard.arrivals.hatches.size())
		check(yard.bunker.bunker_hatches.size() == 5, "Expected 5 bunker hatches")
		for h in yard.bunker.bunker_hatches:
			check(h.style != "shelter", "Bunker hatch must not use shelter style")
			check(h.p.y < -2.0, "Bunker hatch must be underground")
			check(yard.lanes.clear_path(h.p, h.exit), "Blocked bunker hatch exit at %s" % str(h.p))
		# Verify underground player gets bunker hatch selected
		body.position = yard.bunker.ORIGIN + Vector3(15.5, 0.0, 26.0)
		var picked_h = yard.arrivals.select_hatch(self, Vector3.FORWARD)
		check(picked_h != null and picked_h.p.y < -2.0, "Underground player must receive bunker hatch spawn")
		# Surface player gets outdoor hatch
		body.position = Vector3(0.0, 0.0, 0.0)
		var out_h = yard.arrivals.select_hatch(self, Vector3.FORWARD)
		check(out_h != null and out_h.p.y >= -1.0, "Surface player must receive surface hatch spawn")

		# Confirm emergency exits are completely removed (before & after HV)
		check(find_bunker_st("bunker_exit") == null, "Emergency exit stations must not exist before HV")
		for node in yard.find_children("Notausgang*", "Node", true, false):
			check(false, "Found leftover Notausgang node: " + node.name)
		for lbl in yard.find_children("*", "Label3D", true, false):
			check(not lbl.text.to_upper().contains("NOTAUSGANG"), "Found leftover NOTAUSGANG label: " + lbl.text)
		check_labels()

		# Activate HV via 3 fuses
		for i in 3:
			check(collect_bunker_fuse(i), "Failed collecting fuse %d" % i)
		interact = find_bunker_st("bunker_gen")
		use()
		check(is_high_voltage(), "HV should be active")
		check(find_bunker_st("bunker_exit") == null, "Emergency exit stations must not exist after HV")

		# Closing bunker restores exactly 28 hatches
		yard.bunker.set_open(yard, false)
		check(yard.arrivals.hatches.size() == 28, "Closing bunker must restore 28 hatches (got %d)" % yard.arrivals.hatches.size())
		open_bunker()
		check(yard.arrivals.hatches.size() == 33, "Reopening bunker must register 33 hatches")

		# --- 3. TITAN-06 ROCKET EXFIL, CO-OP VOTE, CUTSCENE & +100% VICTORY ---
		check(coop.VERSION == 15, "coop.VERSION must remain 15")
		var launch_st = find_bunker_st("rocket_launch")
		check(launch_st != null, "Missing rocket_launch station")
		check(yard.silo_pad.has("doors") and yard.silo_pad.doors.size() == 2, "Missing desert surface silo blast doors")

		# Test timeout fallback -> retry next wave
		wave = 6
		interact = launch_st
		use()
		check(exfil.active and exfil.nuke_mode, "Rocket exfil did not start")
		check(spawn_list.size() >= 14, "Rocket ambush queue too small: %d" % spawn_list.size())
		check(spawn_list.any(func(k): return k in ["Taucher", "Lotsin", "Echogeber"]), "Rocket ambush missing boss")
		var silo=yard.bunker.silo_ctl
		check(silo.ceiling.size()==4, "Missing alarm sectors")
		var early_glow=silo.pit_light.light_energy
		exfil.timer=10.0
		tick_bunker(.5)
		check(silo.pit_light.light_energy>early_glow and silo.pit_light.light_energy<5.0, "Shaft lighting must build without clipping")
		check(silo.ceiling[0].albedo_color.g<.35, "Red warning lights missing")
		exfil.tick(self, exfil.DURATION_NUKE + 1.0)
		check(silo.ceiling[0].albedo_color.g>.6 and silo.pit_light.light_energy<1., "Silo alarm did not reset")
		check(not exfil.active and not exfil.nuke_mode and exfil.failed and exfil.nuke_failed_wave == 6, "Timeout should fail cleanly")
		check(not exfil.can_start_nuke(self), "Should be locked for rest of same wave")
		next_wave() # Wave 7
		check(exfil.can_start_nuke(self), "Should re-enable on next wave")

		# Start again and verify win -> cutscene -> +100% settlement & TITAN badge
		career = Career.new()
		career.begin_run()
		run_weapon_xp[16] = 200
		kills = 40
		interact = launch_st
		use()
		check(exfil.active and exfil.nuke_mode, "Second rocket exfil did not start")
		# Check silo alert lights energized
		tick_bunker(0.5)
		check(yard.bunker.silo_ctl.status_label.text.contains("STARTSEQUENZ"), "Silo status label did not update")
		# Clear all enemies -> victory cutscene
		clear_zombies()
		world_step(0.016)
		check(state == "cutscene" and exfil.nuke_won and nuke_cutscene.active, "Victory must start nuke cutscene")

		# Verify 4 cutscene beats deterministically
		check(not nuke_cutscene.ignition_played, "Ignition sound played before doors opened")
		nuke_cutscene.seek(self, 2.5)
		check(nuke_cutscene.ignition_played, "Missing ignition sound")
		check(absf(yard.silo_pad.doors[1].position.x - 2.22) > 3.5, "Surface blast doors did not open")
		var nc = nuke_cutscene
		check(nc.cut_cam.current and not view_model.visible, "Cutscene camera did not take control")
		for second in [3.51, 4.12, 4.18, 4.64, 5.12]:
			nc.seek(self, second)
			var nose = nc.rocket_ext.to_global(Vector3.UP * nc.Launch.HEIGHT)
			check(nc.cut_cam.is_position_in_frustum(nose), "Rocket tip left the frame at %.2f" % second)
			check(nc.cut_cam.is_position_in_frustum(nc.rocket_ext.global_position), "Nozzle left the frame at %.2f" % second)
			check(nc.gas.mist.visible_instance_count > 0, "Missing wake at %.2f" % second)
		nuke_cutscene.seek(self, 5.2)
		check(nuke_cutscene.rocket_ext.visible and nuke_cutscene.rocket_ext.position.y > 40.0, "Rocket did not ascend")
		nc.seek(self, 5.94)
		check(nc.streak.visible and not nc.rocket_ext.visible and not nc.boom_played, "Missing street approach")
		nuke_cutscene.seek(self, 6.45)
		check(nuke_cutscene.flash_alpha > 0.5 and nuke_cutscene.cloud_root.visible, "Detonation flash / cloud missing")
		var first_height = nc.cap_root.position.y
		nc.seek(self, 9.6)
		check(nc.gas.debris.visible_instance_count > 0 and not nc.streak.visible, "Missing blast front")
		nuke_cutscene.seek(self, 10.2)
		check(nuke_cutscene.cap_root.scale.x > 0.8 and nuke_cutscene.flash_alpha < 0.05, "Mushroom cloud did not mature cleanly")
		check(nc.cap_root.position.y > first_height + 28.0, "Cloud did not rise")

		# Finish cutscene -> Victory End Summary with +100% marks & XP + TITAN badge
		var xp_before = int(weapon_xp.get(16, 0))
		nuke_cutscene.tick(self, 2.0)
		check(not nc.active and cam.current and nc.gas == null, "Cutscene did not release FX / camera")
		check(is_equal_approx(yard.silo_pad.doors[1].position.x, 2.22), "Door left open after cutscene")
		check(state == "dead", "Cutscene end should transition to dead/summary state")
		check(run_summary.get("nuke_exfil", false) == true, "run_summary missing nuke_exfil=true")
		check(run_summary.get("titan_badge", false) == true, "run_summary missing titan_badge=true")
		check(career.titan_clears == 1, "career.titan_clears must be 1")
		var base_marks = 2 * cleared + floori(kills / 10.0) + career.extra
		check(int(run_summary.marks_exfil) == maxi(10, base_marks), "Expected +100%% marks bonus %d, got %d" % [maxi(10, base_marks), int(run_summary.marks_exfil)])
		check(int(weapon_xp.get(16, 0)) == xp_before + 200, "Expected +100%% weapon XP bonus (+200)")

		print("PASS paket2b_finale: rerolls, bunker hatches, no exits, rocket exfil, nuke cutscene, +100%% victory. Errors: ", failures)
		get_tree().quit(1 if failures else 0)

func _initialize():
	var g := Sample.new()
	g.testing = true
	root.add_child(g)
