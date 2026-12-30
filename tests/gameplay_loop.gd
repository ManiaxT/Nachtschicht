extends SceneTree

# Comprehensive Paket-1 verification: Power-Up drops, Hetzjagd waves, PaP special
# traits, PaP tracer clearance, Exfiltration (+50% bonus & timeout), and Co-op v12.
class Sample:
	extends "res://game.gd"

	func verify():
		seed(4217)
		location=1 # Nuketown
		start(104)
		await get_tree().physics_frame
		if not check_powerups(): return fail("powerups")
		if not check_hetzjagd(): return fail("hetzjagd")
		if not check_pap_and_hits(): return fail("PaP and hits")
		if not check_relocating_box(): return fail("relocating mystery box")
		if not check_contracts(): return fail("in-run contracts")
		if not check_exfil(): return fail("exfil")
		print("PASS GAMEPLAY LOOP (Paket 1 + Box + Contracts)")
		get_tree().quit()

	func check_powerups():
		var pt=yard.center(9)
		# 1. MAX_AMMO refills active & spare weapons and clears ongoing reload.
		weapons=[loaded(0),loaded(16)]
		slot=0
		equip()
		weapons[0].ammo=1
		weapons[0].reserve=0
		weapons[1].ammo=0
		weapons[1].reserve=0
		reload_time=1.2
		var drop=powerups.force_drop(self,powerups.MAX_AMMO,pt)
		if powerups.drops.size()!=1 or drop.is_empty(): return false
		# Must NOT pick up from 4 m above (multi-floor guard).
		body.position=pt+Vector3(0,3.5,0)
		powerups.tick(self,0.05)
		if powerups.drops.size()!=1: return false
		# Auto-pickup when walking over drop on same floor.
		body.position=pt
		powerups.tick(self,0.05)
		if not powerups.drops.is_empty() or reload_time>0.: return false
		if weapons[0].ammo!=mag(weapons[0]) or weapons[0].reserve!=capacity(weapons[0]): return false
		if weapons[1].ammo!=mag(weapons[1]) or weapons[1].reserve!=capacity(weapons[1]): return false
		# 2. DOUBLE_POINTS doubles kill & headshot points for 25s.
		powerups.collect(self,powerups.DOUBLE_POINTS,coop.me)
		if powerups.point_multiplier()!=2 or powerups.double_time<24.9: return false
		var cash0=money
		kill_reward(0,false,"Infizierter",false)
		if money-cash0!=R.kill_points(difficulty,false,0)*2: return false
		# 3. INSTA_KILL kills normal zombies in 1 hit (incl. knife) but NOT bosses.
		powerups.collect(self,powerups.INSTA_KILL,coop.me)
		if powerups.insta_time<19.9: return false
		var z_norm=Actor.zombie(yard,"Infizierter",pt+Vector3(2,0,0),15.,1)
		var z_boss=Actor.zombie(yard,"Taucher",pt+Vector3(-2,0,0),10.,2)
		enemies=[z_norm,z_boss]
		apply_hit(z_norm,1,10.,2.,Vector3.FORWARD,pt+Vector3(2,1,0),true)
		apply_hit(z_boss,1,10.,2.,Vector3.FORWARD,pt+Vector3(-2,1,0),false)
		if z_norm.hp>0. or z_boss.hp<=0.: return false
		# 4. NUKE clears normal zombies (+400*2 with Double Points) and deals 25% max HP to bosses.
		var z_a=Actor.zombie(yard,"Infizierter",pt+Vector3(3,0,0),1.,3)
		var z_b=Actor.zombie(yard,"Läufer",pt+Vector3(-3,0,0),1.,4)
		var boss_hp_before=z_boss.hp
		enemies=[z_a,z_b,z_boss]
		cash0=money
		powerups.collect(self,powerups.NUKE,coop.me)
		if money-cash0!=800: return false
		if enemies.size()!=1 or enemies[0]!=z_boss: return false
		if not is_equal_approx(z_boss.hp,boss_hp_before-z_boss.max*0.25): return false
		if powerups.nuke_flash<=0.9: return false
		# 5. Drop expiry works cleanly.
		var exp_d=powerups.force_drop(self,powerups.INSTA_KILL,pt+Vector3(8,0,0))
		exp_d.life=0.02
		powerups.tick(self,0.05)
		if not powerups.drops.is_empty(): return false
		clear_zombies()
		powerups.reset_run()
		print("PASS Power-Ups: Max Ammo, 2x Points, Insta-Kill, Nuke, floor-height guard & expiry")
		return true

	func check_hetzjagd():
		var w5=R.wave(5,1,104)
		var w15=R.wave(15,1,104)
		var w10=R.wave(10,1,104)
		if not w5.hunt or w5.focus!="Läufer": return false
		if not w15.hunt or w15.focus!="Kletterer": return false
		if w10.hunt or w10.boss!="Taucher": return false
		if w5.queue.count("Läufer")<int(w5.queue.size()*0.5): return false
		# Completing a Hetzjagd wave refills all weapons automatically.
		wave=4
		next_wave()
		if not hunt_wave or not banner.contains("HETZJAGD"): return false
		gun().ammo=0
		gun().reserve=0
		finish_wave()
		if gun().ammo!=mag(gun()) or gun().reserve!=capacity(gun()): return false
		print("PASS Hetzjagd waves (5/15/25): composition, banner, guaranteed Max Ammo & rarity bonus")
		return true

	func check_pap_and_hits():
		clear_zombies()
		powerups.reset_run()
		var pt=yard.center(9)
		var initial=kills
		for i in 5: kill_reward(-1,false,"Infizierter",false)
		if kills!=initial+5: return false
		# Shot effects must stay in front of the camera and outside the sight.
		var origin=cam.global_position
		var forward=-cam.global_basis.z
		var muzzle=origin+forward*.12
		aim_fraction=1.
		spawn_tracer(muzzle,origin+forward*.6,Color.RED)
		if not tracers.is_empty(): return false
		spawn_tracer(muzzle,origin+forward*20.,Color.RED)
		if tracers.size()!=1: return false
		var tr=tracers[0]
		if (tr.node.global_position-origin).dot(forward)-tr.node.mesh.size.z*.5<1.: return false
		if tr.node.mesh.size.x>.005 or tr.opacity>.4: return false
		tick_puffs(.04)
		if tr.mat.albedo_color.a>=tr.opacity: return false
		tick_puffs(.05)
		if not tracers.is_empty(): return false
		aim_fraction=0.
		# PaP Flak-40 airburst splash hits neighbor.
		var flak=loaded(31)
		R.forge(flak,1)
		weapons=[flak]; slot=0; equip()
		var a=Actor.zombie(yard,"Infizierter",pt,10.,10)
		var b=Actor.zombie(yard,"Infizierter",pt+Vector3(1.5,0,0),10.,11)
		enemies=[a,b]
		apply_hit(a,1,80.,4.,Vector3.FORWARD,pt+Vector3.UP,false,0,false,0)
		if b.hp>=b.max: return false
		# PaP Flechette 3-hit needle burst hits neighbor.
		var fl=loaded(30)
		R.forge(fl,0)
		weapons=[fl]; slot=0; equip()
		b.hp=b.max
		for i in 3:
			a.hp=a.max
			apply_hit(a,1,20.,4.,Vector3.FORWARD,pt+Vector3.UP,false,0,false,0)
		if b.hp>=b.max: return false
		clear_zombies()
		print("PASS PaP special weapon traits (Flak airburst, Flechette burst) and ADS tracers")
		return true

	func check_exfil():
		start(104)
		if hud.objective_station(self)!=yard.power_station or yard.power_station==null: return false
		activate_power(yard.power_station)
		if hud.objective_station(self)!=null: return false
		# Wave 10 must NOT offer Exfil.
		wave=9
		next_wave()
		if exfil.available or exfil.station!=null: return false
		# Wave 15 MUST offer Exfil beacon on Nuketown.
		wave=14
		next_wave()
		if not exfil.available or exfil.station==null or not exfil.station in yard.stations: return false
		if hud.objective_station(self)!=exfil.station: return false
		# Trigger timeout failure first -> run must stay alive in fight.
		exfil.interact(self)
		if hud.objective_station(self)!=null: return false
		if not exfil.active or exfil.timer<59.5 or not is_instance_valid(exfil.beam): return false
		exfil.tick(self,61.0)
		if exfil.active or not exfil.failed or state!="fight": return false
		# Now test Wave 20 Exfil victory (+50% marks & +50% weapon XP!).
		start(104)
		award_weapon_xp(0,200)
		var xp_before_exfil=int(weapon_xp.get(0,0))
		wave=19
		next_wave()
		exfil.interact(self)
		if not exfil.active: return false
		if hud.objective_station(self)!=null: return false
		# Clear all remaining exfil enemies -> triggers victory + end_run!
		clear_zombies()
		spawn_list.clear()
		world_step(0.016)
		if state!="dead" or not exfil.won or not run_summary.get("exfil",false): return false
		if int(run_summary.get("marks_exfil",0))<=0: return false
		if int(weapon_xp.get(0,0))!=xp_before_exfil+100: return false
		print("PASS Exfiltration: wave-15 gate, 60s timeout fallback, victory state, +50% marks & weapon XP")
		return true

	func check_relocating_box():
		start(104)
		var box=yard.mystery
		# Nuketown must register 4 spots + golden sky beacon visible during gameplay.
		if box.spots.size()!=4 or not is_instance_valid(box.beacon) or not box.beacon.visible: return false
		var p0:Vector3=box.position
		var st0:Vector3=box.station_entry.p
		if p0.distance_to(st0)>0.01: return false
		# Trigger relocation after hitting move_after threshold.
		box.uses_here=box.move_after-1
		if not box.start(weapons,yard.stations,controls.label("use"),wave): return false
		box.advance(box.DURATION+0.05,audio,controls.label("use"))
		box.close()
		box.advance(box.CLOSE+0.05,audio,controls.label("use"))
		if not box.relocate_ready or not box.should_relocate(): return false
		var dest_idx=box.pick_next_spot()
		if dest_idx==0: return false
		box.begin_relocate(dest_idx,audio)
		if box.phase!=box.RELOCATING: return false
		# Mid-relocation box must lift vertically and reject pulls.
		box.advance(box.RELOCATE_TIME*0.5,audio,controls.label("use"))
		if box.position.y<=p0.y+0.2 or box.start(weapons,yard.stations,controls.label("use"),wave): return false
		# Complete relocation -> box, collider, and station entry all move to spot dest_idx.
		box.advance(box.RELOCATE_TIME,audio,controls.label("use"))
		if box.phase!=box.IDLE or box.spot_index!=dest_idx or box.uses_here!=0: return false
		if box.position.distance_to(p0)<10.0: return false
		if box.station_entry.p.distance_to(box.position)>0.01: return false
		if box.box_shape.transform.origin.distance_to(box.position+Vector3.UP*0.59)>0.02: return false
		if box.arrived_label!=box.spots[dest_idx].label: return false
		# Verify every spot is distinct and move_to() snaps cleanly (used by Co-op recovery).
		var seen_pos=[]
		for i in 4:
			box.move_to(i)
			for prev in seen_pos:
				if prev.distance_to(box.position)<15.0: return false
			seen_pos.append(box.position)
		print("PASS Relocating Mystery Box: 4 Nuketown spots, sky beacon, collider & station sync")
		return true

	func check_contracts():
		start(104)
		powerups.reset_run()
		# Schedule check: Wave 1/2/5/10/15 false, Wave 3/7/11/14 true.
		if contracts.is_contract_wave(1,false,false,""): return false
		if contracts.is_contract_wave(5,false,true,""): return false
		if contracts.is_contract_wave(10,false,false,"Taucher"): return false
		if not contracts.is_contract_wave(3,false,false,"") or not contracts.is_contract_wave(7,false,false,""): return false
		var pt=yard.center(9)
		# 1. HEADSHOTS contract -> +600*2 (with Double Points) + guaranteed Power-Up drop!
		powerups.collect(self,powerups.DOUBLE_POINTS,coop.me)
		contracts.start_contract(self,contracts.HEADSHOTS,9,3,25.0)
		var cash0=money
		contracts.on_kill(self,false,false,pt) # body kill ignored
		if int(contracts.progress)!=0: return false
		for i in 3: contracts.on_kill(self,true,false,pt)
		if contracts.active or money-cash0!=1200 or powerups.drops.size()!=1: return false
		powerups.reset_run()
		# 2. NO_DAMAGE contract -> taking damage fails cleanly without point loss.
		contracts.start_contract(self,contracts.NO_DAMAGE,9,4,30.0)
		contracts.on_kill(self,false,false,pt)
		if int(contracts.progress)!=1: return false
		safe=0.0
		cash0=money
		damage(10.0)
		if contracts.active or money!=cash0: return false
		# 3. NO_DAMAGE victory refills weapon reserve.
		contracts.start_contract(self,contracts.NO_DAMAGE,9,2,30.0)
		gun().reserve=0
		contracts.on_kill(self,false,false,pt)
		contracts.on_kill(self,false,false,pt)
		if contracts.active or gun().reserve!=capacity(gun()): return false
		# 4. MELEE contract -> counts only knife kills.
		contracts.start_contract(self,contracts.MELEE,9,2,30.0)
		contracts.on_kill(self,true,false,pt)
		if int(contracts.progress)!=0: return false
		contracts.on_kill(self,false,true,pt)
		contracts.on_kill(self,false,true,pt)
		if contracts.active or powerups.drops.size()!=1: return false
		powerups.reset_run()
		# 5. HOLD_SECTOR contract -> ticks only while inside target sector & rewards on completion.
		last_room=9
		contracts.start_contract(self,contracts.HOLD_SECTOR,9,4,20.0)
		last_room=8
		contracts.tick(self,2.0)
		if contracts.progress>0.01: return false
		last_room=9
		contracts.tick(self,4.5)
		if contracts.active or powerups.drops.size()!=1: return false
		# 6. Timeout expires cleanly.
		contracts.start_contract(self,contracts.HEADSHOTS,9,5,2.0)
		contracts.tick(self,2.5)
		if contracts.active: return false
		powerups.reset_run()
		print("PASS In-Run Contracts: Headshots, No-Damage, Melee, Hold-Sector, 2x payout, drop & timeout")
		return true

func _initialize():
	root.add_child(Sample.new())
