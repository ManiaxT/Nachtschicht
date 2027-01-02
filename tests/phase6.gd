extends SceneTree

class Sample:
	extends "res://game.gd"
	const UI=preload("res://coop_ui.gd")
	const Career=preload("res://career.gd")

	func press_key(code,shift=false):
		var ev=InputEventKey.new()
		ev.keycode=code
		ev.pressed=true
		ev.shift_pressed=shift
		_input(ev)

	func refresh_hud():
		hud.queue_redraw()
		await get_tree().process_frame
		await get_tree().process_frame

	func check_buttons_in_bounds(label):
		if hud.buttons.is_empty(): return fail(label+" buttons empty")
		var min_x=-hud.ui_offset.x-0.5
		var max_x=1280.0+hud.ui_offset.x+0.5
		var min_y=-hud.ui_offset.y-0.5
		var max_y=720.0+hud.ui_offset.y+0.5
		for item in hud.buttons:
			var r:Rect2=item[0]
			if r.position.x<min_x or r.position.y<min_y or r.end.x>max_x or r.end.y>max_y:
				return fail("%s button out of bounds: %s %s"%[label,str(item[1]),str(r)])
		return true

	func verify():
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../tmp")) != OK:
			return fail("create test output directory")
		var render=DisplayServer.get_name()!="headless"
		# 1. Atmospheric dark 3D Main Menu across all 3 maps: no barricades/person/zombies, distributed flickering lights.
		coop.outfit=Vector3i(1,2,4)
		career.camo=0
		element=2
		for loc in 3:
			location=loc
			menu()
			await refresh_hud()
			if stage.mode!="vista" or stage.hero!=null:
				return fail("menu should show clean atmospheric vista without hero on map "+str(loc))
			if not enemies.is_empty():
				return fail("menu should not spawn zombies on map "+str(loc))
			if stage.menu_lights.size()<5:
				return fail("menu missing distributed flickering lights on map "+str(loc))
		var yaw_before=cam.rotation.y
		var light_before=stage.menu_lights[0].light.light_energy
		step(0.6)
		if is_equal_approx(cam.rotation.y,yaw_before):
			return fail("menu camera not animating")
		if is_equal_approx(stage.menu_lights[0].light.light_energy,light_before):
			step(0.45)
			if is_equal_approx(stage.menu_lights[0].light.light_energy,light_before):
				return fail("menu flickering lights not animating")
		# Setup starter & attachments for UI badge verification.
		records[key_id()]=10
		starter=2
		element=1
		weapon_xp[2]=Arsenal.threshold(20)
		equip_attachment(2,"optic",1)
		location=0
		menu()
		await refresh_hud()
		if render:
			await screenshot("phase6_menu_frost_720p",6)
		location=2
		menu()
		await refresh_hud()
		if render:
			await screenshot("phase6_menu_hafen_720p",6)
		location=1
		menu()
		await refresh_hud()
		if render and not check_buttons_in_bounds("menu"): return
		if render:
			await screenshot("phase6_menu_720p",6)

		# 2. Keyboard & mouse navigation: Menu -> Gunsmith -> Menu -> Outfit -> Menu.
		if not hud.buttons.is_empty():
			press_key(KEY_DOWN)
			if pad_index<0: return fail("menu keyboard focus")
		location=0
		menu()
		await refresh_hud()
		weapon_xp[16]=Arsenal.threshold(24)
		equip_attachment(16,"optic",1)
		equip_attachment(16,"muzzle",1)
		equip_attachment(16,"underbarrel",2)
		editor_weapon=16
		open_editor()
		await refresh_hud()
		if render and not check_buttons_in_bounds("editor"): return
		if is_instance_valid(stage.root) and stage.root.visible:
			return fail("hero still visible in editor")
		if render:
			await screenshot("phase6_editor_720p",6)
		# Verify per-weapon camo challenges, Gold (all 6 normal camos on weapon), Diamond (Gold on entire class),
		# PaP without PaP camo (pap_skin=0), and Test Account (infinite marks + all camos unlocked).
		weapon_stats.clear()
		if camo_unlocked(29,Arsenal.CAMO_GOLD) or camo_unlocked(29,Arsenal.CAMO_DIAMOND):
			return fail("gold/diamond should start locked")
		weapon_stats[29]={"kills":400,"head_kills":499,"pap_kills":250,"boss_kills":10}
		if camo_unlocked(29,7) or camo_unlocked(29,Arsenal.CAMO_GOLD):
			return fail("blut-tiger/gold should need 500 headshots")
		weapon_stats[29].head_kills=500
		if not camo_unlocked(29,7) or not camo_unlocked(29,Arsenal.CAMO_GOLD):
			return fail("gold should unlock once all 6 weapon camos are done")
		if camo_unlocked(29,Arsenal.CAMO_DIAMOND):
			return fail("diamond should stay locked until entire weapon class has gold")
		for wid in [30,31]:
			weapon_stats[wid]={"kills":400,"head_kills":500,"pap_kills":250,"boss_kills":10}
		if not camo_unlocked(29,Arsenal.CAMO_DIAMOND) or not camo_unlocked(31,Arsenal.CAMO_DIAMOND):
			return fail("diamond should unlock once all weapons in class have gold")
		# Verify Test Account grants infinite marks & unlocks all camos across all 32 weapons.
		switch_account(true)
		var old_bal=career.balance
		career.balance=0
		if not career.buy(0) or career.balance!=0:
			return fail("test account infinite marks buy")
		if not camo_unlocked(16,Arsenal.CAMO_GOLD) or not camo_unlocked(16,Arsenal.CAMO_DIAMOND):
			return fail("test account should unlock gold & diamond on all weapons")
		if render:
			editor_weapon=16
			editor_slot="camo"
			select_weapon_camo(16,Arsenal.CAMO_GOLD)
			editor_element=-1
			rebuild_editor_preview()
			await refresh_hud()
			if not check_buttons_in_bounds("editor_camo"): return
			await screenshot("phase6_camo_gold_720p",6)
			select_weapon_camo(16,Arsenal.CAMO_DIAMOND)
			rebuild_editor_preview()
			await refresh_hud()
			await screenshot("phase6_camo_diamond_720p",6)
			select_weapon_camo(16,7)
			rebuild_editor_preview()
			await refresh_hud()
			await screenshot("phase6_camo_tiger_720p",6)
			select_weapon_camo(16,9)
			rebuild_editor_preview()
			await refresh_hud()
			await screenshot("phase6_camo_damast_720p",6)
			# Verify Pack-a-Punch without PaP skin keeps equipped Gold camo while forged!
			select_weapon_camo(16,Arsenal.CAMO_GOLD)
			editor_slot="pap"
			select_pap_skin(0)
			editor_element=1
			rebuild_editor_preview()
			await refresh_hud()
			if not check_buttons_in_bounds("editor_pap"): return
			await screenshot("phase6_camo_pap_noskin_720p",6)
			# Reset preview back to optic / un-forged & capture Career in Test Account mode.
			select_pap_skin(1)
			select_weapon_camo(16,0)
			editor_element=-1
			editor_slot="optic"
			rebuild_editor_preview()
			career_from="editor"
			change("career")
			await refresh_hud()
			if not check_buttons_in_bounds("career_testacc"): return
			await screenshot("phase6_career_testacc_720p",4)
			change("editor")
		career.balance=old_bal
		career.ranks.fill(0)
		switch_account(false)
		weapon_stats.clear()
		if not hud.buttons.is_empty():
			press_key(KEY_TAB)
			if pad_index<0: return fail("editor keyboard nav")
		press_key(KEY_ESCAPE)
		if state!="menu": return fail("editor escape")
		location=1
		menu()
		await refresh_hud()
		UI.action(coop,"outfit")
		if state!="lobby" or not coop.preview or coop.outfit_from!="menu":
			return fail("outfit from menu")
		await refresh_hud()
		if render and not check_buttons_in_bounds("wardrobe"): return
		if render:
			await screenshot("phase6_outfit_720p",6)
		press_key(KEY_RIGHT)
		press_key(KEY_ESCAPE)
		if state!="menu" or coop.preview!=null:
			return fail("outfit return to menu")
		if render:
			open_controls()
			await refresh_hud()
			if not check_buttons_in_bounds("controls"): return
			await screenshot("phase6_controls_720p",4)
			press_key(KEY_ESCAPE)
			if state!="menu": return fail("controls escape")

		# 3. 3D Co-op Lobby with 4 connected players, outfits, weapons, ready states, and live map switching.
		coop.lobby()
		await refresh_hud()
		if render and not check_buttons_in_bounds("lobby_setup"): return
		if render:
			await screenshot("phase6_lobby_setup_720p",6)
		coop.fields(false)
		coop.me=1
		coop.host=true
		coop.phase="room"
		coop.options=[0,1,3]
		var outfits=[Vector3i(0,0,0),Vector3i(1,1,4),Vector3i(2,2,3),Vector3i(1,0,1)]
		var nicks=["Adler","Fuchs","Luchs","Rabe"]
		for i in 4:
			coop.add_member(i+1,nicks[i],outfits[i])
			coop.roster[i+1].weapon=[0,5,12,18][i]
			coop.roster[i+1].ping=[0,28,74,165][i]
			coop.roster[i+1].ready=(i<3)
		coop.sync_lobby_world()
		await refresh_hud()
		stage.sync(self,0.2)
		if location!=0 or time_of_day!=3:
			return fail("lobby world sync")
		if stage.mode!="squad" or stage.squad.size()!=4:
			return fail("lobby 3D squad count: "+str(stage.squad.size()))
		for i in 4:
			var op=stage.squad.get(i+1)
			if not is_instance_valid(op) or op.outfit!=outfits[i]:
				return fail("lobby squad outfit "+str(i))
		await refresh_hud()
		if render and not check_buttons_in_bounds("lobby_room"): return
		if render:
			await screenshot("phase6_lobby_4p_720p",8)
		# Host switches map live in lobby -> resets ready & switches 3D backdrop.
		coop.update_option(0)
		await refresh_hud()
		if location!=1 or coop.roster[1].ready:
			return fail("lobby live map update")
		# Keyboard navigation in lobby room.
		if not hud.buttons.is_empty():
			press_key(KEY_TAB)
			if pad_index<0: return fail("lobby keyboard nav")
		coop.leave()
		if state!="menu" or location!=1:
			return fail("lobby leave restore")

		# 4. Solo run -> Post-game Summary exact agreement with saved ConfigFile.
		location=0
		difficulty=1
		records.clear()
		career=Career.new()
		weapon_xp.clear()
		weapon_loadouts.clear()
		starter=0
		start(654)
		var dummy=Actor.zombie(yard,"Taucher",body.position+Vector3.FORWARD*4.0,1.0)
		dummy.hp=600.0
		dummy.max=600.0
		enemies=[dummy]
		apply_hit(dummy,0,120.0,4.0,Vector3.FORWARD,dummy.node.position+Vector3.UP*1.5,false)
		secondary_damage(dummy,85.0,0,0)
		if roundi(run_damage)<=0: return fail("solo damage not tracked")
		# Trigger self-revive via Perk 5.
		perks=[5]
		self_revives=1
		safe=0.0
		damage(500.0)
		if run_revives!=1: return fail("solo self-revive not tracked")
		# Complete 5 waves (unlocks 2nd starter pistol) and earn kills + boss kill + weapon XP.
		for w_i in 5:
			wave=w_i+1
			finish_wave()
			if render and w_i==4:
				await refresh_hud()
				await screenshot("phase6_draft_720p",4)
			choice(0)
		if render:
			test_map=true
			await refresh_hud()
			await screenshot("phase6_map_720p",4)
			test_map=false
			change("pause")
			await refresh_hud()
			await screenshot("phase6_pause_720p",4)
			change("fight")
		for k_i in 50:
			kill_reward(0,k_i<15,"Taucher" if k_i==0 else "Infizierter",k_i==0)
		end_run()
		if state!="dead": return fail("end_run state")
		var s=run_summary
		if s.cleared!=5 or s.kills!=50 or s.head_kills!=15 or s.boss_kills!=1:
			return fail("summary combat counters")
		if s.damage!=roundi(run_damage) or s.revives!=1:
			return fail("summary damage/revives")
		if s.marks_total!=s.marks_rounds+s.marks_kills+s.marks_tasks:
			return fail("summary marks arithmetic")
		if s.weapons.is_empty() or s.weapons[0].id!=0 or s.weapons[0].gained<=0:
			return fail("summary weapon progress")
		var kinds={}
		for u in s.unlocks: kinds[u.kind]=true
		for req in ["starter","camo","task","attachment"]:
			if not kinds.has(req): return fail("summary missing unlock kind: "+req)
		# Verify exact match with saved ConfigFile round trip.
		var cfg=ConfigFile.new()
		cfg.set_value("profil","rekorde",records.duplicate())
		career.write_to(cfg)
		Arsenal.write_to(cfg,weapon_xp,weapon_loadouts,weapon_stats)
		var path=ProjectSettings.globalize_path("res://../tmp/phase6-summary-%d.cfg" % OS.get_process_id())
		if cfg.save(path)!=OK: return fail("save check cfg")
		var reloaded=ConfigFile.new()
		if reloaded.load(path)!=OK: return fail("reload check cfg")
		var saved_career=Career.new()
		saved_career.restore(reloaded)
		var saved_arsenal=Arsenal.restore_from(reloaded)
		if saved_arsenal.stats.get(0,{}) != weapon_stats.get(0,{}) or saved_arsenal.stats.get(0,{}).get("head_kills",0) != 15:
			return fail("weapon statistics mismatch vs saved")
		var saved_records=reloaded.get_value("profil","rekorde",{})
		if saved_career.balance!=s.balance_after: return fail("balance mismatch vs saved")
		if saved_records.get(key_id(),0)!=s.record: return fail("record mismatch vs saved")
		if int(saved_arsenal.xp.get(0,0))!=s.weapons[0].end_xp: return fail("weapon xp mismatch vs saved")
		if Arsenal.level_for_xp(int(saved_arsenal.xp.get(0,0)))!=s.weapons[0].new_level:
			return fail("weapon level mismatch vs saved")
		DirAccess.remove_absolute(path)
		await refresh_hud()
		if render and not check_buttons_in_bounds("dead_solo"): return
		if render:
			await screenshot("phase6_summary_solo_720p",6)

		# Keyboard navigation from End Summary -> Career -> Back -> New Match.
		if not hud.buttons.is_empty():
			press_key(KEY_TAB)
			press_key(KEY_TAB)
			press_key(KEY_TAB)
			press_key(KEY_ENTER)
			if state!="career": return fail("dead -> career via keyboard, got "+state)
			if render:
				career_tab=0
				await refresh_hud()
				if not check_buttons_in_bounds("career"): return
				await screenshot("phase6_career_720p",4)
				career_tab=4
				await refresh_hud()
				await screenshot("phase6_career_tasks_720p",4)
				career_tab=0
				await refresh_hud()
			press_key(KEY_ESCAPE)
			if state!="dead": return fail("career -> dead via escape")
		press_key(KEY_ENTER)
		if state!="fight" or wave!=1: return fail("dead -> next match via enter")

		# 5. Co-op summary snapshot check (team rows + damage + revives preserved after close_party).
		coop.me=1
		coop.host=true
		coop.options=[1,1,1]
		for i in 4: coop.add_member(i+1,nicks[i],outfits[i])
		coop.load_world()
		coop.begin_wave()
		cleared=7
		kills=42
		head_kills=16
		boss_kills=1
		coop.assists=11
		award_weapon_xp(0,480)
		award_weapon_xp(5,620)
		for i in 4:
			var a=coop.actors[i+1]
			a.kills=[42,35,28,19][i]
			a.damage=[8420.0,6910.0,5120.0,3240.0][i]
			a.revives=[3,2,1,0][i]
		if render:
			wave=6
			buffs[0]=1
			perks=[0,2,4]
			money=2450
			await refresh_hud()
			await screenshot("phase6_hud_720p",4)
			coop.test_board=true
			await refresh_hud()
			await screenshot("phase6_scoreboard_720p",4)
			coop.test_board=false
		coop.close_party("Host hat die Partie beendet.")
		if state!="dead" or not run_summary.coop or run_summary.team.size()!=4:
			return fail("coop summary team snapshot")
		if run_summary.damage!=8420 or run_summary.revives!=3 or run_summary.assists!=11:
			return fail("coop summary self stats")
		await refresh_hud()
		if render and not check_buttons_in_bounds("dead_coop"): return
		if render:
			await screenshot("phase6_summary_coop_720p",6)

		# 6. Multi-resolution visual captures (1080p & 21:9 Ultrawide) + Ultrawide transform checks.
		if render:
			var win=get_window()
			win.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
			win.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
			# 1080p (1920x1080)
			win.size=Vector2i(1920,1080)
			await refresh_hud()
			await screenshot("phase6_summary_1080p",6)
			# 21:9 Ultrawide (1680x720 == exact 21:9 aspect, identical layout to 2560x1080 / 3440x1440)
			win.size=Vector2i(1680,720)
			await refresh_hud()
			print("ULTRAWIDE viewport=",hud.vp_size," ui_offset=",hud.ui_offset)
			if hud.ui_offset.x<150.0:
				return fail("ultrawide expand not active: "+str(hud.vp_size))
			await screenshot("phase6_summary_ultrawide",6)
			location=1
			time_of_day=0
			menu()
			await refresh_hud()
			if not check_buttons_in_bounds("menu_ultrawide"): return
			for item in hud.buttons:
				var r:Rect2=item[0]
				if r.size.x>465.0:
					return fail("ultrawide ribbon stretched too wide: %s w=%s"%[str(item[1]),str(r.size.x)])
			await screenshot("phase6_menu_ultrawide",8)
			editor_weapon=16
			open_editor()
			await refresh_hud()
			if not check_buttons_in_bounds("editor_ultrawide"): return
			await screenshot("phase6_editor_ultrawide",6)
			close_editor()
			coop.lobby()
			coop.fields(false)
			coop.me=1
			coop.host=true
			coop.phase="room"
			coop.options=[0,1,3]
			for i in 4:
				coop.add_member(i+1,nicks[i],outfits[i])
				coop.roster[i+1].weapon=[0,5,12,18][i]
				coop.roster[i+1].ping=[0,28,74,165][i]
				coop.roster[i+1].ready=(i<3)
			coop.sync_lobby_world()
			await refresh_hud()
			stage.sync(self,0.2)
			await refresh_hud()
			await screenshot("phase6_lobby_4p_ultrawide",8)
			coop.leave()
		print("PASS PHASE 6: 3D menu, 4-player 3D lobby, keyboard/mouse flow, saved summary agreement, layout bounds")
		get_tree().quit()

func _initialize():
	root.add_child(Sample.new())
