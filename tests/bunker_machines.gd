extends SceneTree

# Comprehensive test for TITAN V3.1 bunker machines, fuses, armor, rarity,
# split forge / overclock dual-element, perk overloads II/III, and coop sync.
class DummyModel:
	func equip(_w):
		pass

class Sample:
	extends "res://game.gd"
	var failures := 0

	func check(ok: bool, why: String):
		if not ok:
			push_error(why)
			failures += 1

	func find_bunker_st(kind: String):
		for st in yard.bunker.interactive_stations():
			if st.kind == kind:
				return st
		return null

	func find_perk_st(id: int):
		for st in yard.stations:
			if st.kind == "perk" and st.id == id:
				return st
		return null

	func find_bench_st():
		for st in yard.stations:
			if st.kind == "bench":
				return st
		return null

	func open_bunker():
		yard.power = true
		for i in 6:
			yard.targets.remove(i)
		yard.bunker.prepare(yard)
		yard.bunker.advance_gate(yard, yard.bunker.OPEN_TIME + 0.1)
		yard.refresh_machines(perks, perk_tiers, is_high_voltage())
		check(yard.bunker.active, "Bunker did not open")

	func verify():
		location = 1
		start(9214)
		await get_tree().physics_frame

		# 1. Verify 3 fuses placed on Nuketown & collectible without double count
		check(yard.bunker.fuse_pickups.size() == 3, "Expected 3 fuses")
		check(yard.bunker.fuses_found_count() == 0 and yard.bunker.fuses_carried() == 0, "Initial fuse count nonzero")
		for i in 3:
			var fp = yard.bunker.fuse_pickups[i]
			check(not fp.taken and is_instance_valid(fp.node) and fp.node.visible, "Fuse %d not visible" % i)
			body.position = fp.p + Vector3(0.8, 0.0, 0.0)
			body.position.y = yard.ground(body.position)
			cam.look_at(fp.p + Vector3.UP * 0.16)
			cam.force_update_transform()
			find_station()
			check(interact != null and interact.kind == "fuse" and interact.id == i, "Cannot target fuse %d" % i)
		# Pick up fuse 0 via use(), ensure no double count
		interact = yard.bunker.fuse_pickups[0]
		use()
		check(yard.bunker.fuses_found_count() == 1 and yard.bunker.fuses_carried() == 1, "Fuse 0 pickup failed")
		check(not yard.bunker.pickup_fuse(0), "Fuse 0 double counted")

		# 2. Open bunker, test generator locked/partial/full
		open_bunker()
		var gen_st = find_bunker_st("bunker_gen")
		var oc_st = find_bunker_st("overclock")
		var armor_st = find_bunker_st("armor")
		var rarity_st = find_bunker_st("rarity")
		check(gen_st != null and oc_st != null and armor_st != null and rarity_st != null, "Missing bunker machine stations")
		# Check interaction detection from valid floor spots
		var checks = [
			[gen_st, yard.bunker.ORIGIN + Vector3(44.75, 0, 11.9), Vector3.UP * 1.4],
			[oc_st, yard.bunker.ORIGIN + Vector3(71.75, 0, 5.2), Vector3.UP * 1.4],
			[armor_st, yard.bunker.ORIGIN + Vector3(78.55, 0, 30.5), Vector3.UP * 1.5],
			[rarity_st, yard.bunker.ORIGIN + Vector3(71.75, 0, 24.4), Vector3.UP * 1.2],
		]
		for row in checks:
			body.position = row[1]
			cam.position = Vector3.UP * 1.63
			cam.look_at(row[0].p + row[2])
			cam.force_update_transform()
			find_station()
			check(interact == row[0], "find_station missed " + row[0].kind)

		# Overclock must be blocked before HV
		money = 500000
		interact = oc_st
		use()
		check(gun().level == 0 and money == 500000, "Overclock allowed before HV")

		# Install fuse 0 (partial: 1/3, HV still false)
		interact = gen_st
		use()
		check(yard.bunker.fuses_installed == 1 and not yard.bunker.high_voltage, "Partial fuse install wrong")
		check(yard.bunker.power_ctl.fuse_nodes[0].visible and not yard.bunker.power_ctl.fuse_nodes[1].visible, "Fuse visual mismatch")
		# Pressing again with 0 carried does nothing
		use()
		check(yard.bunker.fuses_installed == 1, "Empty generator install changed state")

		# Perk overload must be blocked before HV
		var qd_st = find_perk_st(0)
		interact = qd_st
		use()
		check(0 in perks and perk_tier(0) == 1, "Initial Schnellzug purchase failed")
		var before_m = money
		use()
		check(perk_tier(0) == 1 and money == before_m, "Perk overload allowed before HV")

		# Pick up remaining 2 fuses and activate HV
		check(collect_bunker_fuse(1) and collect_bunker_fuse(2), "Failed collecting fuses 1 & 2")
		check(yard.bunker.fuses_carried() == 2, "Carried fuses should be 2")
		interact = gen_st
		use()
		check(yard.bunker.fuses_installed == 3 and yard.bunker.high_voltage, "HV did not activate at 3/3")
		tick_bunker(2.0)
		check(yard.bunker.power_ctl.spin_speed > 2.0, "Generator flywheel did not spin up")
		check(yard.bunker.power_ctl.lever_pivot.rotation.x > 0.5, "Generator lever did not flip")

		# 3. Armor station I -> II -> III, absorption 35/45/55%, break & refill, plate pickup
		money = 20000
		interact = armor_st
		for tier in [1, 2, 3]:
			var m0 = money
			use()
			check(armor_tier == tier and is_equal_approx(armor, R.ARMOR_MAX[tier]), "Armor tier %d failed" % tier)
			check(money == m0 - R.ARMOR_PRICES[tier], "Armor tier %d price wrong" % tier)
			# Test exact absorption
			safe = 0.0
			hp = max_hp
			var a0 = armor
			var dmg_in = 40.0
			damage(dmg_in)
			var exp_abs = dmg_in * R.ARMOR_ABSORB[tier]
			check(is_equal_approx(armor, a0 - exp_abs), "Armor tier %d absorb wrong" % tier)
			check(is_equal_approx(hp, max_hp - (dmg_in - exp_abs)), "Armor tier %d HP leak wrong" % tier)
		# Refill at tier III with [E]
		var m_ref = money
		use()
		check(is_equal_approx(armor, R.ARMOR_MAX[3]) and money == m_ref - R.ARMOR_REFILL_PRICE, "Tier III refill failed")
		# Test [T] refill on tier II
		armor_tier = 2
		armor = 50.0
		m_ref = money
		interact = armor_st
		action_pressed("mod")
		check(is_equal_approx(armor, 200.0) and money == m_ref - R.ARMOR_REFILL_PRICE, "Tier II [T] refill failed")
		# Test armor break & ARMOR_PLATE pickup
		safe = 0.0
		hp = max_hp
		armor = 10.0
		damage(50.0)
		check(armor == 0.0 and state == "fight", "Armor did not break cleanly")
		powerups.collect(self, powerups.ARMOR_PLATE, 0)
		check(is_equal_approx(armor, R.ARMOR_PLATE_AMOUNT), "ARMOR_PLATE pickup did not restore 100")

		# 4. Rarity workbench: COMMON -> RARE -> EPIC -> LEGENDARY -> MASTERWORK (+42% dmg, +15% head)
		weapons[slot] = loaded(16, Aug.COMMON) # M4A1
		equip()
		money = 50000
		interact = rarity_st
		var base_dmg = R.damage(gun(), 0)
		for q in range(1, 5):
			var m0 = money
			use()
			check(gun().quality == q and money == m0 - Aug.RARITY_UPGRADE_PRICES[q - 1], "Rarity upgrade %d failed" % q)
		check(is_equal_approx(R.damage(gun(), 0) / base_dmg, 1.42), "Masterwork damage multiplier != 1.42")
		# Verify +15% headshot bonus in apply_hit()
		var z_mw = Actor.zombie(yard, "Infizierter", yard.bunker.ORIGIN + Vector3(71.75, 0, 22.0), 5000.0)
		enemies = [z_mw]
		var hp_before = z_mw.hp
		apply_hit(z_mw, 0, 100.0, 4.0, Vector3.FORWARD, Flux.chest(z_mw), false)
		check(is_equal_approx(hp_before - z_mw.hp, 100.0 * 2.0 * 1.15), "Masterwork headshot bonus missing: got %f" % (hp_before - z_mw.hp))
		enemies.clear()
		z_mw.node.queue_free()

		# 5. Split forge (Nuketown normal cap = 10) + Overclock forge (11..20 + Dual-Element)
		weapons[slot] = loaded(16, Aug.COMMON)
		equip()
		money = 500000
		var bench_st = find_bench_st()
		interact = bench_st
		bench_index = 0 # Frost
		for i in 10:
			use()
		check(gun().level == 10 and gun().oc_level == 0 and gun().infusion == 0, "Normal forge did not stop at 10")
		# Pressing again with same element at 10 must be no-op
		var m_cap = money
		use()
		check(gun().level == 10 and money == m_cap, "Normal forge bypassed cap of 10 on Nuketown")
		# Re-infuse primary element at cap 10
		bench_index = 1 # Feuer
		use()
		check(gun().level == 10 and gun().infusion == 1 and money == m_cap - R.REINFUSE_PRICE, "Re-infusion at cap 10 failed")

		# Now Overclock 11..20 with Dual-Element
		interact = oc_st
		overclock_index = 2 # Blitz
		var dmg_10 = R.damage(gun(), 0)
		var delay_10 = R.shot_delay(gun(), 0)
		var mag_10 = mag(gun())
		use()
		check(gun().level == 11 and gun().oc_level == 1 and gun().infusion == 1 and gun().infusion2 == 2, "Overclock 11 failed")
		var lab=yard.bunker.lab_ctl
		tick_bunker(.36)
		check(lab.sample_rifle.position.y>lab.rifle_rest.origin.y+.1, "Overclock lift missing")
		tick_bunker(.6)
		check(lab.sample_rifle.transform.is_equal_approx(lab.rifle_rest), "Display rifle drifted")
		check(is_equal_approx(lab.coil_lights[0].light_energy,lab.COIL_READY), "Coil flash did not reset")
		check(R.damage(gun(), 0) > dmg_10 * 1.10, "Overclock damage jump too small")
		check(R.shot_delay(gun(), 0) < delay_10, "Overclock fire rate did not improve")
		check(mag(gun()) > mag_10, "Overclock magazine did not grow")
		for i in 9:
			use()
		check(gun().level == 20 and gun().oc_level == 10, "Overclock did not reach 20")
		# Switch 2nd element at Lv 20 using [T]
		action_pressed("mod")
		check(overclock_index != gun().infusion and overclock_index != 2, "[T] did not cycle 2nd element")
		var m_oc = money
		use()
		check(gun().level == 20 and gun().infusion2 == overclock_index and money == m_oc - R.OVERCLOCK_REINFUSE_PRICE, "Lv 20 2nd element switch failed")

		# Verify Dual-Element trigger in combat (Feuer + Blitz)
		gun().infusion = 1
		gun().infusion2 = 2
		flux_wait = 0.0
		var z1 = Actor.zombie(yard, "Infizierter", yard.bunker.ORIGIN + Vector3(71.75, 0, 10.0), 5000.0)
		var z2 = Actor.zombie(yard, "Infizierter", z1.node.position + Vector3(1.5, 0.0, 0.0), 5000.0)
		enemies = [z1, z2]
		apply_hit(z1, 1, 10.0, 4.0, Vector3.BACK, Flux.chest(z1), false)
		check(z1.ember > 0.0, "Dual-element primary Feuer did not trigger")
		check(z2.hp < z2.max, "Dual-element secondary Blitz did not jump to neighbor")
		enemies.clear()
		z1.node.queue_free()
		z2.node.queue_free()

		# 6. Perk overloads II & III
		money = 500000
		# Schnellzug (0): already I -> II -> III (3 weapon slots)
		interact = find_perk_st(0)
		use()
		check(perk_tier(0) == 2, "Schnellzug II failed")
		use()
		check(perk_tier(0) == 3 and max_weapon_slots() == 3, "Schnellzug III failed")
		acquire_weapon(11)
		acquire_weapon(17)
		check(weapons.size() == 3, "Could not carry 3 weapons with Schnellzug III")
		slot = 0
		swap()
		check(slot == 1, "Swap 0->1 failed")
		swap()
		check(slot == 2, "Swap 1->2 failed")
		swap()
		check(slot == 0, "Swap 2->0 failed")

		# Taktgeber (2): I -> II -> III (2 pulse charges)
		interact = find_perk_st(2)
		use(); use(); use()
		check(perk_tier(2) == 3 and max_pulse_charges() == 2 and pulse_charges == 2, "Taktgeber III failed")
		cast_pulse()
		check(pulse_charges == 1, "First pulse charge not consumed")
		cast_pulse()
		check(pulse_charges == 0, "Second pulse charge not consumed")

		# Vitalität (4): I (+65) -> II (+50) -> III (+60, -10% dmg)
		var base_hp = max_hp
		interact = find_perk_st(4)
		use(); use(); use()
		check(perk_tier(4) == 3 and max_hp == base_hp + 175 + 8 * career.perk(4), "Vitalität III max_hp wrong")

		# Selbstrettung (5): I -> II -> III (2 charges)
		interact = find_perk_st(5)
		use(); use(); use()
		check(perk_tier(5) == 3 and self_revives == 2, "Selbstrettung III failed")
		armor = 0.0; safe = 0.0
		damage(9999.0)
		check(self_revives == 1 and 5 in perks and hp == max_hp, "Selbstrettung III 1st charge failed")
		safe = 0.0
		damage(9999.0)
		check(self_revives == 0 and not (5 in perks) and hp == max_hp, "Selbstrettung III 2nd charge failed")

		# Funkenschlag (6): I -> II -> III
		perks.erase(0)
		perk_tiers.erase(0)
		interact = find_perk_st(6)
		use(); use(); use()
		check(perk_tier(6) == 3, "Funkenschlag III failed")

		# 7. Coop protocol 15: gear validation + generator recovery snapshot
		check(coop.VERSION == 15, "coop VERSION != 15")
		coop.host = true
		coop.playing = true
		coop.phase = "fight"
		coop.actors[2] = {"gear":null,"pos":Vector3.ZERO,"vel":Vector3.ZERO,"yaw":0.,"pitch":0.,"hp":100.,"maxhp":100.,"down":0.,"out":false,"hold":false,"help":0.,"flags":0,"money":500,"flux":0.,"pop":0.,"cherry":0.,"volt":true,"volt_tier":3,"kills":0,"damage":0.,"revives":0,"last":0.,"pulse":0.,"action":coop.Actions.new(),"fx":0,"model":DummyModel.new()}
		coop.roster[2] = {"offline":false}
		var gear_arr = [16, 15, 1, weapon_loadout(16), levels.duplicate(), element, career.ranks.duplicate(), Aug.MASTERWORK, 0, augments.counts.duplicate(), 3, 5, 2]
		coop.set_gear(2, gear_arr)
		var g2 = coop.actors[2].gear
		check(g2 != null and g2.weapon.quality == Aug.MASTERWORK and g2.weapon.oc_level == 5 and g2.weapon.infusion2 == 2 and g2.volt_tier == 3, "Coop set_gear failed for OC/Masterwork/VoltIII")
		coop.host = false
		coop.playing = false
		coop.actors.erase(2)
		coop.roster.erase(2)

		# Reconnect snapshot restore with fuses & HV
		yard.bunker.apply_generator_state(0, 0, false)
		coop.station_list = yard.stations.duplicate()
		var snap = {"doors":[],"power":true,"box":[yard.mystery.IDLE,0.,[],0],"titan":[63,yard.bunker.OPEN_TIME,7,3,true]}
		coop.recovery.restore_stations(coop, snap)
		check(yard.bunker.fuses_found_mask == 7 and yard.bunker.fuses_installed == 3 and yard.bunker.high_voltage, "Reconnect did not restore bunker HV state")

		# 8. PaP & Overclock camo (Option C: Dual-Tone + Hochspannung skin + pap_dark toggle + muzzle tint2 + editor + teammate key)
		check(Arsenal.PAP_SKIN_NAMES.size() == 4 and Arsenal.PAP_SKIN_NAMES[3] == "Hochspannung", "PAP_SKIN_NAMES missing Hochspannung")
		check(Arsenal.normalized_loadout(16, {"pap_skin": 3}).pap_skin == 3, "normalized_loadout rejected pap_skin 3")
		check(Arsenal.normalized_loadout(16, {"pap_skin": 3}).pap_dark == false, "pap_dark default should be false")
		check(Arsenal.normalized_loadout(16, {"pap_skin": 3, "pap_dark": true}).pap_dark == true, "normalized_loadout rejected pap_dark=true")
		var get_param = func(mesh: MeshInstance3D, key: String):
			if mesh.material_override:
				return mesh.material_override.get_shader_parameter(key)
			return mesh.get_instance_shader_parameter(key)
		for pap in [1, 2, 3]:
			var exp_frac = 2.0 if pap == 3 else (1.0 if pap == 2 else 0.0)
			# Lv 10 mono
			var mg = R.gun(16, {"pap_skin": pap})
			mg.level = 10
			mg.oc_level = 0
			mg.infusion = 1
			mg.infusion2 = -1
			var built_m = Actor.Guns.model(self, mg, false, "605f49", high_detail)
			var m_root: Node3D = built_m[0]
			var m_found = false
			for mesh in m_root.find_children("*", "MeshInstance3D", true, false):
				if mesh.get_parent() in [m_root, m_root.get_node("Slide"), m_root.get_node("Magazine")]:
					check(is_equal_approx(float(get_param.call(mesh, "fracture")), exp_frac), "pap %d mono fracture mismatch" % pap)
					check(is_equal_approx(float(get_param.call(mesh, "element2")), -1.0), "pap %d mono element2 != -1" % pap)
					check(is_equal_approx(float(get_param.call(mesh, "overclock")), 0.0), "pap %d mono overclock != 0" % pap)
					m_found = true
			check(m_found, "pap %d mono checked no meshes" % pap)
			var m_plume: ShaderMaterial = built_m[1].get_node("Plume").mesh.material
			check(m_plume.get_shader_parameter("tint2").a <= 0.01, "pap %d mono muzzle tint2 should be transparent" % pap)
			m_root.free()
			# Lv 20 dual overclock
			var dg = R.gun(16, {"pap_skin": pap})
			dg.level = 20
			dg.oc_level = 10
			dg.infusion = 1
			dg.infusion2 = 2
			var built_d = Actor.Guns.model(self, dg, false, "605f49", high_detail)
			var d_root: Node3D = built_d[0]
			var d_found = false
			for mesh in d_root.find_children("*", "MeshInstance3D", true, false):
				if mesh.get_parent() in [d_root, d_root.get_node("Slide"), d_root.get_node("Magazine")]:
					check(is_equal_approx(float(get_param.call(mesh, "fracture")), exp_frac), "pap %d dual fracture mismatch" % pap)
					check(is_equal_approx(float(get_param.call(mesh, "element2")), 2.0), "pap %d dual element2 != 2" % pap)
					check(is_equal_approx(float(get_param.call(mesh, "overclock")), 1.0), "pap %d dual overclock != 1" % pap)
					d_found = true
			check(d_found, "pap %d dual checked no meshes" % pap)
			var d_plume: ShaderMaterial = built_d[1].get_node("Plume").mesh.material
			check(d_plume.get_shader_parameter("tint2").a > 0.9, "pap %d dual muzzle tint2 missing" % pap)
			d_root.free()

		# Weapon Editor preview for Hochspannung & Overclock dual element
		editor_weapon = 16
		open_editor()
		editor_slot = "pap"
		select_pap_skin(3)
		check(weapon_loadout(16).pap_skin == 3 and editor_element == 0 and editor_element2 == 1, "Editor select_pap_skin(3) did not enable dual preview")
		var ed_found = false
		for mesh in editor_preview.find_children("*", "MeshInstance3D", true, false):
			if mesh.get_parent() in [editor_preview, editor_preview.get_node("Slide"), editor_preview.get_node("Magazine")]:
				check(is_equal_approx(float(get_param.call(mesh, "fracture")), 2.0), "Editor preview fracture != 2")
				check(is_equal_approx(float(get_param.call(mesh, "element2")), 1.0), "Editor preview element2 != 1")
				check(is_equal_approx(float(get_param.call(mesh, "overclock")), 1.0), "Editor preview overclock != 1")
				ed_found = true
		check(ed_found, "Editor preview checked no meshes")

		# Toggle Hell/Dunkel in Weapon Editor + apply_finish_to_all copies pap_dark
		check(float(get_param.call(editor_preview.get_node("Slide").get_child(0), "pap_dark")) == 0.0, "Editor preview default pap_dark != 0")
		toggle_pap_dark()
		check(weapon_loadout(16).pap_dark == true, "toggle_pap_dark did not enable pap_dark")
		check(is_equal_approx(float(get_param.call(editor_preview.get_node("Slide").get_child(0), "pap_dark")), 1.0), "Editor preview pap_dark != 1 after toggle")
		apply_finish_to_all()
		check(weapon_loadout(0).pap_dark == true and weapon_loadout(0).pap_skin == 3, "apply_finish_to_all did not copy pap_dark/pap_skin")
		toggle_pap_dark()
		check(weapon_loadout(16).pap_dark == false, "toggle_pap_dark did not disable pap_dark")

		# Teammate equip cache key includes oc_level & infusion2
		var tm_src = FileAccess.get_file_as_string("res://teammate.gd")
		check(tm_src.contains("oc_level") and tm_src.contains("infusion2"), "teammate.gd equip key missing overclock fields")

		print("BUNKER MACHINES: fuses, generator, armor, rarity, split forge, overclock dual-element, perks II/III, coop v15, pap overclock camo. Errors: ", failures)
		get_tree().quit(1 if failures else 0)

func _initialize():
	root.add_child(Sample.new())
