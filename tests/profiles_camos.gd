extends SceneTree

# Regression suite covering Umsetzungsplan Kapitel 6 & 8:
# - Standard profile <-> Test-Account isolation (incl. first switch without existing test file)
# - Per-weapon camo vs global career camo across save & reload (no unintended overwrites)
# - Weapon Editor locked-attachment live 3D hover preview (without mutating loadout) & numeric deltas
class Sample:
	extends "res://game.gd"
	const EditorUI=preload("res://hud_editor.gd")

	var tmp_prefix=""

	func profile_path():
		return tmp_prefix+("_test.cfg" if test_account else "_std.cfg")

	func save_account_choice():
		var acfg=ConfigFile.new()
		acfg.set_value("account","test_account",test_account)
		acfg.save(tmp_prefix+"_acc.cfg")

	func load_account_choice():
		var acfg=ConfigFile.new()
		if acfg.load(tmp_prefix+"_acc.cfg")==OK:
			test_account=acfg.get_value("account","test_account",false)==true
		else:
			test_account=false

	func verify():
		var tmp_dir=ProjectSettings.globalize_path("res://../tmp")
		if DirAccess.make_dir_recursive_absolute(tmp_dir)!=OK:
			return fail("create tmp dir")
		tmp_prefix=tmp_dir+"/prof_camo_test_%d"%Time.get_ticks_usec()
		if not check_account_isolation(): return fail("profile/test-account isolation")
		if not check_camo_isolation(): return fail("weapon vs career camo isolation")
		if not check_editor_locked_preview(): return fail("weapon editor locked hover preview & stat deltas")
		_cleanup()
		print("PASS PROFILES, CAMOS & EDITOR PREVIEW")
		get_tree().quit()

	func _cleanup():
		for suf in ["_std.cfg","_std.cfg.bak","_std.cfg.vor-phase4","_test.cfg","_test.cfg.bak","_acc.cfg"]:
			var p=tmp_prefix+suf
			if FileAccess.file_exists(p): DirAccess.remove_absolute(p)

	func check_account_isolation() -> bool:
		# Temporarily run with real disk save/load semantics against isolated tmp files.
		testing=false
		test_account=false
		load_profile_file()
		if not profile_ready: testing=true; return false
		# 1. Seed Standard profile with concrete progress, marks, records, stats & camo.
		career.balance=42
		career.best=[120,30,18,2] # Unlocks Career Camos 1 (50 kills) & 2 (1 boss)
		career.camo=1
		records={"town-1-1":18}
		weapon_xp={0:Arsenal.threshold(8)}
		weapon_stats={0:{"kills":200,"head_kills":60,"pap_kills":20,"boss_kills":1}}
		if not equip_attachment(0,"optic",1): testing=true; return false
		if not select_weapon_camo(0,4): testing=true; return false # Wüsten-Splitter (150 kills)
		save()
		# Verify test profile does NOT exist yet before first switch.
		if FileAccess.file_exists(tmp_prefix+"_test.cfg"): testing=true; return false
		# 2. First switch to Test-Account (no existing profil_test.cfg yet!).
		switch_account(true)
		if not test_account or not profile_ready or not career.infinite_marks: testing=true; return false
		if not records.is_empty(): testing=true; return false
		# Spend marks in Test-Account, buy upgrades, equip Diamond camo, write test record.
		if not career.buy(0) or not career.buy(18): testing=true; return false
		if not select_weapon_camo(16,Arsenal.CAMO_DIAMOND): testing=true; return false
		records={"town-1-1":99}
		save()
		# Simulate restart while on Test-Account, then switch back to Standard.
		load_account_choice()
		if not test_account: testing=true; return false
		load_profile_file()
		if weapon_camo(16)!=Arsenal.CAMO_DIAMOND or records.get("town-1-1",0)!=99: testing=true; return false
		# 3. Switch back to Standard profile -> MUST match pre-switch state 100%!
		switch_account(false)
		if test_account or career.infinite_marks: testing=true; return false
		if career.balance!=42 or career.ranks[0]!=0 or career.ranks[18]!=0: testing=true; return false
		if records.get("town-1-1",0)!=18 or career.camo!=1: testing=true; return false
		if weapon_camo(0)!=4 or weapon_loadout(0).optic!=1: testing=true; return false
		if int(weapon_stats.get(0,{}).get("kills",0))!=200: testing=true; return false
		if weapon_camo(16)==Arsenal.CAMO_DIAMOND: testing=true; return false
		testing=true
		print("PASS Profile Isolation: Standard <-> Test-Account (first switch + reload)")
		return true

	func check_camo_isolation() -> bool:
		testing=false
		test_account=false
		load_profile_file()
		# Career camo globally set to 1 (Gletscher).
		career.best=[120,30,18,2]
		career.camo=1
		weapon_loadouts.clear()
		# Weapon 0 -> Camo 2 (Glut); Weapon 16 (no attachments!) -> explicitly Standard (0); Weapon 5 -> untouched!
		if not select_weapon_camo(0,2): testing=true; return false
		if not select_weapon_camo(16,0): testing=true; return false
		if career.camo!=1: testing=true; return false # Per-weapon choice MUST NOT clobber global career camo!
		if weapon_camo(0)!=2 or weapon_camo(16)!=0 or weapon_camo(5)!=1: testing=true; return false
		save()
		# Full reload from disk -> explicit Standard on weapon 16 must NOT revert to Gletscher!
		load_profile_file()
		if career.camo!=1: testing=true; return false
		if weapon_camo(0)!=2 or weapon_camo(16)!=0 or weapon_camo(5)!=1: testing=true; return false
		testing=true
		print("PASS Camo Isolation: per-weapon camo, explicit Standard & global career camo across reload")
		return true

	func check_editor_locked_preview() -> bool:
		# Reset weapon 0 to Level 1 (Akimbo stock id=4 requires Level 12 -> locked!).
		weapon_xp.erase(0)
		weapon_loadouts.erase(0)
		test_account=false
		editor_weapon=0
		open_editor()
		editor_slot="stock"
		if weapon_level(0)!=1 or weapon_loadout(0).stock!=0: return false
		var single_y=editor_preview.position.y
		# Hover locked Akimbo stock -> 3D preview updates (akimbo shifts y to 0.16), saved loadout stays untouched!
		set_editor_att_hover(4)
		if editor_preview==null or editor_preview.position.y<=single_y+0.1: return false
		if weapon_loadout(0).stock!=0 or weapon_loadouts.has(0): return false
		if equip_attachment(0,"stock",4): return false # Must still reject equipping locked part!
		# Check numeric pro/con delta chips & stat_bars raw comparison!
		var eq_load=weapon_loadout(0)
		var prev_load=eq_load.duplicate()
		prev_load["stock"]=4
		var chips=EditorUI._stat_delta_chips(0,eq_load,prev_load)
		var has_good=false; var has_bad=false
		for ch in chips:
			if int(ch[1])>0 and String(ch[0]).contains("FEUERRATE"): has_good=true
			if int(ch[1])<0 and String(ch[0]).contains("HÜFTE"): has_bad=true
		if not has_good or not has_bad: return false
		var base_g=R.gun(0)
		var b_eq=Arsenal.stat_bars(base_g,eq_load,1.0)
		var b_pr=Arsenal.stat_bars(base_g,prev_load,1.0)
		var rpm_delta=EditorUI._bar_delta_text(1,b_eq[1],b_pr[1])
		if int(rpm_delta[1])<=0 or not String(rpm_delta[0]).begins_with("▲+"): return false
		# Unhover restores single pistol cleanly.
		set_editor_att_hover(-1)
		if absf(editor_preview.position.y-single_y)>0.01: return false
		close_editor()
		print("PASS Editor Preview: locked attachment 3D hover without save + numeric pro/con deltas")
		return true

func _initialize():
	root.add_child(Sample.new())
