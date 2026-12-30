extends "res://game.gd"

# Eingebettete Selbsttests und Screenshot-Studio (geladen über --verify / --capture).

func studio():
	winter=false
	start(752)
	await get_tree().physics_frame
	title_time=0
	info_time=0
	if OS.get_cmdline_user_args().has("--props"):
		winter=true
		start(654)
		await get_tree().physics_frame
		title_time=0
		info_time=0
		inspect_station=1.
		position_gun()
		yard.power=true
		yard.refresh_machines(perks)
		for st in yard.stations:
			if st.kind=="perk":
				last_room=yard.room(st.p)
				body.position=st.p+st.machine.basis.z*2.7
				cam.look_at(st.p+Vector3.UP*1.39-st.machine.basis.z.cross(Vector3.UP)*.42)
				await screenshot("soda"+str(st.id))
		if not await check_mystery(true): fail("mystery visual test")
		return
	if OS.get_cmdline_user_args().has("--all-weapons"):
		var dir=ProjectSettings.globalize_path("res://../tmp/all_weapons")
		DirAccess.make_dir_recursive_absolute(dir)
		menu()
		open_editor()
		for id in R.NAMES.size():
			editor_weapon=id
			editor_group=R.gun(id).group
			editor_slot="optic"
			editor_yaw=-0.58
			editor_pitch=0.13
			editor_zoom=1.08
			editor_pivot.rotation=Vector3(editor_pitch,editor_yaw,0)
			editor_pivot.scale=Vector3.ONE*editor_zoom
			rebuild_editor_preview()
			await screenshot("all_weapons/%02d_%s"%[id,R.gun(id).style])
		award_weapon_xp(16,5000)
		for pair in [["optic",2],["muzzle",2],["underbarrel",2],["magazine",3],["stock",3]]:
			equip_attachment(16,pair[0],pair[1])
		editor_weapon=16
		editor_group=R.gun(16).group
		editor_slot="optic"
		editor_yaw=-0.54
		editor_pitch=0.13
		editor_zoom=1.06
		editor_pivot.rotation=Vector3(editor_pitch,editor_yaw,0)
		editor_pivot.scale=Vector3.ONE*editor_zoom
		rebuild_editor_preview()
		await screenshot("all_weapons/32_anker16_voll")
		award_weapon_xp(22,5000)
		for pair in [["optic",4],["muzzle",2],["underbarrel",4],["magazine",2],["stock",3]]:
			equip_attachment(22,pair[0],pair[1])
		editor_weapon=22
		editor_group=R.gun(22).group
		editor_slot="optic"
		editor_yaw=-0.56
		editor_pitch=0.12
		editor_zoom=1.02
		editor_pivot.rotation=Vector3(editor_pitch,editor_yaw,0)
		editor_pivot.scale=Vector3.ONE*editor_zoom
		rebuild_editor_preview()
		await screenshot("all_weapons/33_ferne_scope")
		close_editor()
		weapon_xp.clear()
		weapon_loadouts.clear()
		return
	if OS.get_cmdline_user_args().has("--all-zombies"):
		var dir=ProjectSettings.globalize_path("res://../tmp/all_zombies")
		DirAccess.make_dir_recursive_absolute(dir)
		menu()
		await screenshot("all_zombies/08_menu")
		for e in enemies: e.node.queue_free()
		enemies.clear()
		hud.visible=false
		var anchor=yard.center(9)+Vector3(-0.6,0,2.8)
		body.position=anchor
		cam.fov=70
		var spot=yard.center(9)+Vector3(-0.6,0,0.4)
		yard.light(spot+Vector3(-1.8,2.5,2.2),"ffd8b4",1.6,10.0)
		yard.light(spot+Vector3(2.2,2.2,-1.8),"68e4ff",1.8,10.0)
		yard.light(spot+Vector3(1.8,1.3,2.3),"9eb8d8",0.65,9.0)
		var kinds=[
			["Infizierter","00_infizierter",2.05,0.96,0.38],
			["Läufer","01_laeufer",2.05,0.96,0.40],
			["Rufer","02_rufer",2.05,0.96,0.35],
			["Kletterer","03_kletterer",2.05,0.96,-0.38],
			["Brecher","04_brecher",2.48,1.18,0.44],
			["Taucher","05_taucher",3.08,1.48,0.52],
			["Lotsin","06_lotsin",3.08,1.48,-0.36],
			["Echogeber","07_echogeber",3.35,1.62,0.54]
		]
		for row in kinds:
			var kind=row[0]
			var fname=row[1]
			var dist=row[2]
			var look_y=row[3]
			var yaw_off=row[4]
			body.position=spot+Vector3(0,0,dist)
			cam.position=Vector3(0,look_y+0.10,0)
			cam.look_at(spot+Vector3(0,look_y,0),Vector3.UP)
			var z=Actor.zombie(yard,kind,spot,1.0)
			z.t=0.42
			z.node.rotation.y=PI+yaw_off
			Actor.animate(z,0.016)
			await screenshot("all_zombies/"+fname)
			z.node.queue_free()
		cam.fov=39.
		body.position=spot+Vector3.BACK*1.19
		cam.position=Vector3.UP*1.62
		cam.look_at(spot+Vector3.UP*1.53)
		for j in 3:
			var model=Actor.zombie(yard,"Infizierter",spot+Vector3.RIGHT*j*.137,1.)
			model.node.position=spot
			model.t=1.35
			model.node.rotation.y=PI+.16
			Actor.animate(model,0.)
			await screenshot("all_zombies/portrait"+str(j))
			model.node.queue_free()
		cam.fov=75
		cam.position=Vector3.UP*1.63
		location=1
		start(654)
		await get_tree().physics_frame
		title_time=0
		info_time=0
		body.position=Vector3(0,.01,8.85)
		yard.light(body.position+Vector3(-1.4,2.,-.3),"ffddb9",1.33,6.)
		for i in 4:
			var pos=Vector3(-1.29+i*.78,0,6.11-absf(i-1.42)*1.09)
			var enemy=Actor.zombie(yard,"Läufer" if i==2 else "Infizierter",pos,1.)
			enemy.node.look_at(Vector3(0,0,8.85))
			enemy.t=i*2.7+.35
			Actor.animate(enemy,0.)
			enemies.append(enemy)
		for id in [16,0,11,7]:
			weapons[slot]=loaded(id)
			equip()
			await screenshot("all_zombies/grip"+str(id))
		knife_out=true
		position_gun()
		await screenshot("all_zombies/knife")
		hud.visible=true
		return
	menu()
	await screenshot("studio_menu")
	open_editor()
	for pair in [[3,"editor_revolver"],[6,"editor_vector"],[9,"editor_bizon"],[14,"editor_double_barrel"],[16,"editor_m4"],[17,"editor_ak"],[18,"editor_scar"],[29,"editor_railgun"]]:
		editor_weapon=pair[0]
		editor_group=R.gun(editor_weapon).group
		editor_yaw=-0.52
		editor_pitch=0.14
		editor_pivot.rotation=Vector3(editor_pitch,editor_yaw,0)
		editor_pivot.scale=Vector3.ONE
		rebuild_editor_preview()
		await screenshot(pair[1])
	award_weapon_xp(16,5000)
	equip_attachment(16,"optic",2)
	equip_attachment(16,"muzzle",2)
	equip_attachment(16,"underbarrel",2)
	equip_attachment(16,"magazine",3)
	equip_attachment(16,"stock",3)
	editor_weapon=16
	editor_group=R.gun(16).group
	editor_slot="optic"
	editor_yaw=-0.46
	editor_pitch=0.14
	editor_pivot.rotation=Vector3(editor_pitch,editor_yaw,0)
	rebuild_editor_preview()
	await screenshot("editor_full")
	close_editor()
	start(752)
	await get_tree().physics_frame
	title_time=0
	info_time=0
	for id in R.NAMES.size():
		weapons[slot]=loaded(id)
		equip()
		await screenshot("study"+str(id))
		if id in [0,5,7,11,16,17,22]:
			aim_fraction=1
			cam.fov=60
			position_gun()
			await screenshot("iron"+str(id))
			cam.fov=75
			aim_fraction=0
	award_weapon_xp(22,5000)
	equip_attachment(22,"optic",4)
	weapon_toast_time=0.
	weapons[slot]=loaded(22)
	equip()
	aim_fraction=1
	cam.fov=42
	position_gun()
	await screenshot("scope_22")
	cam.fov=75
	aim_fraction=0
	for st in yard.stations:
		if st.kind=="gun":
			inspect_station=1.
			position_gun()
			last_room=st.room
			body.position=st.p+st.normal*2.35
			cam.look_at(st.p+Vector3.UP*1.72)
			await screenshot("rack_"+R.gun(st.id).style)
	weapon_xp.clear()
	weapon_loadouts.clear()

func verify():
	if OS.get_cmdline_user_args().has("--movement"):
		for cold in [true,false]:
			winter=cold
			start(752)
			await get_tree().physics_frame
			if not check_movement(): return fail("movement")
		get_tree().quit()
		return
	var take_pictures=OS.get_cmdline_user_args().has("--capture")
	if OS.get_cmdline_user_args().has("--town"):
		if not await check_town(take_pictures): return fail("Nuketown")
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--forge"):
		if not await check_forge(take_pictures): return fail("forge")
		get_tree().quit()
		return
	if take_pictures and OS.get_cmdline_user_args().has("--studio"):
		await studio()
		get_tree().quit()
		return
	if take_pictures and OS.has_feature("editor"):
		var license_file=FileAccess.open(ProjectSettings.globalize_path("res://../output/Windows/Godot-Lizenzen.txt"),FileAccess.WRITE)
		license_file.store_line(Engine.get_license_text())
		for component in Engine.get_copyright_info():
			license_file.store_line(component.name)
			for part in component.parts:
				license_file.store_line("\n".join(part.copyright))
				license_file.store_line(part.license)
		var texts=Engine.get_license_info()
		for title in texts:
			license_file.store_line(title)
			license_file.store_line(texts[title])
		license_file.close()
	await get_tree().process_frame
	for i in 12: await get_tree().process_frame
	var probe=null
	var infected_mesh=get_tree().get_first_node_in_group("infected_geometry")
	if infected_mesh==null:
		probe=Actor.zombie(yard,"Infizierter",yard.center(9),1)
		infected_mesh=get_tree().get_first_node_in_group("infected_geometry")
	if infected_mesh==null: return fail("missing infected mesh")
	yard.set_detail(false)
	if infected_mesh.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: return fail("detail off")
	yard.set_detail(true)
	if infected_mesh.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_ON: return fail("detail on")
	if probe:
		Actor.animate(probe,.016)
		probe.node.free()
	for z in enemies: Actor.animate(z,.016)
	if take_pictures: await screenshot("menu")
	if not await check_controls(take_pictures): return fail("controls")
	if not await check_frost(take_pictures): return fail("Frostwacht")
	winter=false
	for n in range(1,1001):
		var plan=R.wave(n,1)
		if plan.queue.is_empty() or plan.queue.size()>207: return fail("wave count")
		if n==1 and plan.queue.size()!=9: return fail("start count")
		if n==10 and plan.queue.size()!=43: return fail("boss count")
	var seen_day=false
	for i in 8:
		start(1000+i)
		if take_pictures and not seen_day and not yard.night and not yard.storm:
			seen_day=true
			title_time=0
			info_time=0
			cam.rotation.x=.18
			await screenshot("hafen_tag")
			cam.rotation.x=0.
		if not check_stations() or not check_layout(i==0): return fail("harbor layout")
		for st in yard.stations.duplicate():
			if st.kind=="door": yard.unlock(st)
		yard.repath(9)
		if yard.opened.size()!=16: return fail("map unreachable")
		await get_tree().physics_frame
		if i==0:
			if check_passages()!=yard.layout.LINKS.size()*2: return fail("harbor crossings")
			print("PASS: Harbor, 50 passage directions")
			if not check_movement(): return fail("harbor jumps")
	start(752)
	await get_tree().physics_frame
	for i in 5: await get_tree().process_frame
	spawn_list.clear()
	for i in 3:
		var z=Actor.zombie(yard,["Infizierter","Läufer","Infizierter"][i],yard.center(9)+Vector3((i-1)*1.95,0,-1.7-abs(i-1)*1.85),1)
		enemies.append(z)
		advance_enemy(z,0.016)
	title_time=0
	info_time=0
	if take_pictures:
		await screenshot("fight")
		weapons[slot]=loaded(5)
		equip()
		await screenshot("smg")
		aim_fraction=1
		cam.fov=60
		position_gun()
		await screenshot("aim")
		cam.fov=75
		aim_fraction=0
		casings.shot(self,gun(),false)
		kick=1.0
		shot_age=0.01
		position_gun()
		await screenshot("feuer")
		weapons[slot]=loaded(11)
		equip()
		await screenshot("shotgun")
		weapons[slot]=loaded(0)
		equip()
	if take_pictures:
		toggle_blade()
		await screenshot("knife")
		toggle_blade()
		test_map=true
		await screenshot("map")
		test_map=false
	# Aim at the animated target rather than empty space above a sprinting head.
	cam.look_at(enemies[1].head.global_position)
	shoot()
	cam.rotation=Vector3.ZERO
	if enemies[1].hp>=enemies[1].max: return fail("hitscan")
	for z in enemies: z.hp=0
	step(0.016)
	if state!="draft": return fail("no draft")
	if take_pictures: await screenshot("draft")
	choice(0)
	if state!="fight" or wave!=2 or spawn_list.is_empty(): return fail("wave did not start immediately")
	money=40000
	for st in yard.stations.duplicate():
		if st.kind=="door" and 9 in st.pair: interact=st; use(); break
	if yard.opened.size()<2: return fail("locked")
	if info_time>0: return fail("door popup")
	for k in ["power","gun","perk","bench"]:
		for st in yard.stations:
			if st.kind==k:
				interact=st
				if k=="bench": action_pressed("mod")
				use()
				break
	if state!="fight" or gun().infusion!=(element+1)%R.ELEMENTS.size() or not yard.power or gun().level!=1 or perks.size()!=1 or weapons.size()!=2: return fail("shop")
	wave=9; next_wave()
	if boss!="Taucher": return fail("wave 10")
	finish_wave()
	if state!="draft": return fail("endless stopped")
	choice(1)
	if state!="fight" or wave!=11 or boss!="": return fail("wave after boss")
	if 5 in perks:
		damage(500)
		if 5 in perks or hp!=max_hp: return fail("self revive")
		safe=0
	damage(500)
	if state!="dead": return fail("death")
	# Check ordinary gameplay without injecting kills, including navigation.
	start(654)
	await get_tree().physics_frame
	for tick in 2400:
		if state=="dead": break
		step(1.0/60.0)
	if state!="dead": return fail("unattended player survived")
	start(654)
	for id in 32:
		weapons[0]=loaded(id)
		equip()
		if gun().id!=id or gun().ammo<1: return fail("arsenal")
	for kind in ["Taucher","Lotsin","Echogeber","Brecher","Rufer","Kletterer"]:
		var special=Actor.zombie(yard,kind,body.position+Vector3.FORWARD*4.2,1.0)
		special.special=0
		enemies=[special]
		safe=5
		for i in 150: advance_enemy(special,0.016)
		special.node.queue_free()
		enemies=[]
	for i in 24: levels[i]=5
	if R.offer(levels)!=[24,25,26]: return fail("endless draft")
	if not await check_armory(take_pictures): return fail("weapon handling")
	slot=0
	equip()
	if not await check_mystery(take_pictures): return fail("mystery box")
	if not await check_arrivals(take_pictures): return fail("hatch entry")
	if not await check_actions(take_pictures): return fail("slide or blade")
	if not check_grips_and_transitions(): return fail("foregrip or movement transition")
	if not check_casings(): return fail("ejected casings")
	if not check_weapon_audio(): return fail("weapon audio")
	if not check_combat_cycle(): return fail("combat cycle")
	if not check_weapon_motion(): return fail("weapon handling")
	if not check_pistol_reload(): return fail("pistol reload")
	if not check_reloads(): return fail("reload profiles")
	if not check_magazine_exchange(): return fail("replacement magazine or interrupted rack")
	if not check_progression(): return fail("career and Akimbo")
	if not await check_gunsmith(take_pictures): return fail("gunsmith")
	if not await check_forge(take_pictures): return fail("forge")
	if not await check_town(take_pictures): return fail("Nuketown")
	await get_tree().process_frame
	print("PASS NACHTSCHICHT: 1000 waves, 3 locations, hits, instant next wave, 7 dispensers, upgrades, endless bosses, loss")
	get_tree().quit()

func check_controls(take_pictures):
	if take_pictures:
		hud.click(Vector2(133,582))
		if state!="controls": return false
		await screenshot("steuerung")
		hud.click(Vector2(320,218))
		if controls.capture!="forward": return false
	else:
		open_controls()
		controls.capture="forward"
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=KEY_S
	_input(e)
	if controls.keys.forward!=KEY_S or controls.keys.back!=KEY_W: return false
	controls.capture="reload"
	var mouse=InputEventMouseButton.new()
	mouse.pressed=true
	mouse.button_index=MOUSE_BUTTON_XBUTTON1
	_input(mouse)
	if controls.keys.reload!=-MOUSE_BUTTON_XBUTTON1: return false
	controls.capture="inspect"
	e.keycode=KEY_V
	_input(e)
	if controls.keys.inspect!=KEY_V: return false
	controls.capture="blade"
	e.keycode=KEY_ESCAPE
	_input(e)
	if controls.capture!="" or state!="controls" or controls.keys.blade!=KEY_3: return false
	if take_pictures:
		hud.click(Vector2(220,157))
		if hud.drag!="sens": return false
	else: hud.drag="sens"
	var motion=InputEventMouseMotion.new()
	motion.position=Vector2(526,157)
	_input(motion)
	mouse.button_index=MOUSE_BUTTON_LEFT
	mouse.pressed=false
	_input(mouse)
	if hud.drag!="" or controls.sens!=4.0: return false
	controls.adjust("aim",0.75)
	var config=ConfigFile.new()
	controls.write_to(config)
	var copy=ConfigFile.new()
	if copy.parse(config.encode_to_text())!=OK: return false
	controls.reset()
	controls.restore(copy)
	if controls.keys.inspect!=KEY_V or controls.keys.reload!=-MOUSE_BUTTON_XBUTTON1 or controls.keys.back!=KEY_W or controls.look_scale(true)!=3.0: return false
	controls.reset()
	_input(e)
	if state!="menu": return false
	var legacy=ConfigFile.new()
	legacy.set_value("option","tasten",{"swap":KEY_Q,"jump":KEY_V})
	controls.restore(legacy)
	if controls.keys.dash!=KEY_Q or controls.keys.swap!=KEY_X or controls.keys.jump!=KEY_V: return false
	controls.reset()
	print("PASS: key swap, mouse binding, cancel, slider, profile round trip")
	return true

# Walk each individual connection, including the turns and each side of a fork.
func check_stations():
	for st in yard.stations:
		if st.kind not in ["power","door","bench","mystery","ammo","gun","perk"]:
			printerr("Unexpected station: ",st.kind)
			return false
	return true

func check_layout(report):
	var seen={}
	var guns={}
	var supplies=[]
	var stops=[]
	var min_area=INF
	var max_area=0.
	var spacing=INF
	for i in 16:
		var polygon=yard.layout.courts.outlines[i]
		var area=0.
		for k in polygon.size():
			area+=polygon[k].cross(polygon[(k+1)%polygon.size()])*.5
		min_area=minf(area,min_area)
		max_area=maxf(area,max_area)
		if area<400.: return false
		for other in range(i):
			if not Geometry2D.intersect_polygons(polygon,yard.layout.courts.outlines[other]).is_empty(): return false
	for hatch in yard.arrivals.hatches:
		if yard.layout.anchor(hatch.p)!=hatch.room or not yard.lanes.clear_path(hatch.p,hatch.exit):
			printerr("Blocked hatch ",hatch.room," ",hatch.p)
			return false
	for st in yard.stations:
		var i=yard.layout.anchor(st.p)
		if st.kind=="door": continue
		var approach=st.p.move_toward(yard.center(i),2.2)
		if yard.lanes.grid.get_id_path(yard.lanes.cell(yard.center(i)),yard.lanes.cell(approach)).is_empty():
			printerr("Station approach blocked ",st.kind," ",i)
			return false
		if st.kind=="ammo": supplies.append(i)
		if st.kind not in ["gun","perk"]: continue
		if i<0 or seen.has(i): return false
		seen[i]=true
		if st.kind=="gun": guns[st.id]=i
		for other in stops: spacing=minf(spacing,st.p.distance_to(other))
		stops.append(st.p)
	if report: print("PASS layout: ",roundi(min_area),"–",roundi(max_area)," m2, nearest weapon/perk pair ",snappedf(spacing,.1)," m")
	return spacing>18. and seen.size()==8+R.PERKS.size() and supplies==[8,7] and guns.size()==8 and guns.get(5)==9 and guns.get(11)==12

func movement_tick(direction,run):
	var dt=1.0/Engine.physics_ticks_per_second
	move_player(direction,run,dt)
	var vertical_speed=body.velocity.y
	body.move_and_slide()
	update_slide_camera(dt,vertical_speed)

func check_movement():
	var origin=yard.center(9)+Vector3.BACK*9
	body.rotation=Vector3.ZERO
	body.position=origin+Vector3.UP*.02
	body.velocity=Vector3.ZERO
	for i in 5: movement_tick(Vector3.ZERO,false)
	if not body.is_on_floor(): return false
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_SPACE
	_input(key)
	var peak=0.0
	for tick in 42:
		if tick==10: _input(key) # A second tap in mid-air must not restart the jump.
		movement_tick(Vector3.FORWARD,true)
		peak=maxf(peak,body.position.y-origin.y)
		if tick==13 and body.velocity.y>1.5: return false
	if not body.is_on_floor() or peak<.74 or peak>.93: return false
	key.keycode=KEY_C
	_input(key)
	for i in 8: movement_tick(Vector3.FORWARD,true)
	if slide_time<=0: return false
	key.keycode=KEY_SPACE
	_input(key)
	movement_tick(Vector3.FORWARD,true)
	var launch=-body.velocity.z
	if body.is_on_floor() or slide_time>0 or launch<WALK_SPEED*SPRINT_FACTOR*1.04 or launch>WALK_SPEED*SPRINT_FACTOR*SLIDE_JUMP_LIMIT+.01: return false
	for i in 42: movement_tick(Vector3.ZERO,false)
	if not body.is_on_floor() or absf(shape.shape.height-1.84)>.01: return false
	body.position=origin+Vector3.UP*.01
	body.velocity=Vector3.ZERO
	for i in 4: movement_tick(Vector3.ZERO,false)
	var speeds=[]
	for i in 117:
		var grounded=body.is_on_floor()
		if i==0 or (i<90 and grounded and hop_window>0): action_pressed("jump")
		movement_tick(Vector3.FORWARD,true)
		if grounded and body.velocity.y>4.0: speeds.append(-body.velocity.z)
	if speeds.size()!=3 or speeds[0]>=speeds[1] or speeds[1]>=speeds[2]: return false
	if not body.is_on_floor() or speeds[-1]>WALK_SPEED*SPRINT_FACTOR*HOP_LIMIT+.01: return false
	# Cross the sloping deck toward its outside edge. Repeated jumps stay on the bridge.
	var span=yard.layout.spans[Vector2i(9,13)]
	var mid=span.points.size()/2
	var p=span.points[mid]
	body.position=Vector3(p.x,0,p.y)
	body.position.y=yard.ground(body.position)+.015
	body.velocity=Vector3.ZERO
	for i in 4: movement_tick(Vector3.ZERO,false)
	if not body.is_on_floor(): return false
	var along=span.points[mid+1]-span.points[mid-1]
	var across=Vector3(along.y,0,-along.x).normalized()
	var hit_edge=false
	for i in 85:
		if body.is_on_floor(): action_pressed("jump")
		movement_tick(across,true)
		if body.is_on_wall(): hit_edge=true
	for i in 40: movement_tick(Vector3.ZERO,false)
	var end=yard.layout.on_span(body.position)
	if not body.is_on_floor() or not hit_edge or end.x!=9 or end.y!=13: return false
	if absf(body.position.y-yard.ground(body.position))>.1: return false
	# A long sprint and repeated slides never depend on an energy reserve.
	for i in 1800:
		move_player(Vector3.FORWARD,true,1./60)
		if not sprinting: return false
	for i in 10:
		action_pressed("slide")
		move_player(Vector3.FORWARD,true,1./60)
		if slide_time<=0: return false
		for j in 40: move_player(Vector3.FORWARD,true,1./60)
		action_pressed("slide")
		for j in 35:
			move_player(Vector3.FORWARD,true,1./60)
			if slide_time>0: return false
	if not check_abilities(): return false
	print("PASS: ", "Frostwacht" if winter else "Hafen", " jump peak ",snappedf(peak,.01)," m, slide-jump ",snappedf(launch,.01)," m/s, hops ",speeds,", release and bridge edge")
	return true

func check_abilities():
	var dt=1./60
	body.position=yard.center(9)+Vector3.UP*.01
	body.velocity=Vector3.ZERO
	for i in 4: movement_tick(Vector3.ZERO,false)
	var origin=body.position
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_Q
	_input(key)
	for i in 11: movement_tick(Vector3.RIGHT,false)
	var distance=body.position.x-origin.x
	if absf(distance-DASH_DURATION*DASH_SPEED)>.08 or dash_cooldown<=0: return false
	_input(key)
	movement_tick(Vector3.ZERO,false)
	if dash_time>0: return false
	var foe=Actor.zombie(yard,"Infizierter",body.position+Vector3.LEFT*2,1.0)
	var far=Actor.zombie(yard,"Infizierter",body.position+Vector3.LEFT*9,1.0)
	foe.wind=.1
	Actor.animate(foe,.12,0.)
	enemies.append_array([foe,far])
	key.keycode=KEY_G
	_input(key)
	movement_tick(Vector3.ZERO,false)
	if foe.push.x>=0 or foe.slow<=0 or foe.wind>0 or far.slow>0 or pulse_cooldown<=0: return false
	Actor.animate(foe,dt,0.)
	if foe.attack_time<.66: return false
	foe.push=Vector3.ZERO
	_input(key)
	movement_tick(Vector3.ZERO,false)
	if foe.push!=Vector3.ZERO: return false
	for z in [foe,far]:
		enemies.erase(z)
		z.node.free()
	for i in 550: move_player(Vector3.ZERO,false,dt)
	if dash_cooldown>0 or pulse_cooldown>0: return false
	if not 2 in perks:
		perks.append(2)
		if not is_equal_approx(ability_delay(9.),6.3): return false
		perks.erase(2)
	print("PASS: unlimited sprint, slide cooldown, dash ",snappedf(distance,.01)," m, pulse range and cooldowns")
	return true

func check_passages():
	var crossed=0
	for i in 16:
		for j in yard.linked[i]:
			var key=Vector2i(mini(i,j),maxi(i,j))
			var targets=[]
			if yard.layout.spans.has(key):
				var data=yard.layout.spans[key]
				for n in data.points.size():
					var at=data.points[n]
					if key in yard.layout.FORKS:
						var t=float(n)/(data.points.size()-1)
						at+=data.normals[n].orthogonal()*sin(t*PI)*2.76*(1 if i<j else -1)
					targets.append(Vector3(at.x,0,at.y))
				if i>j: targets.reverse()
			targets.append(yard.center(j))
			body.position=yard.center(i)+Vector3.UP*.02
			for target in targets:
				for tick in 350:
					var aim=target-body.position
					aim.y=0
					if aim.length()<.14: break
					body.velocity=aim.normalized()*6+Vector3.DOWN*2
					body.move_and_slide()
					if absf(body.position.y-yard.ground(body.position))>.18:
						printerr("Floor mismatch ",i," to ",j," at ",body.position," versus ",yard.ground(body.position))
						return -1
				if Vector2(target.x-body.position.x,target.z-body.position.z).length()>.3:
					printerr("Blocked ",i," to ",j," at ",body.position," towards ",target)
					return -1
			crossed+=1
	return crossed

func check_frost(take_pictures):
	winter=true
	start(654)
	await get_tree().physics_frame
	if not check_stations() or not check_layout(true): return false
	if not yard.winter or key_id()!="frost-1-1" or yard.opened.size()!=5 or not yard.opened.has(8) or not yard.opened.has(10) or not yard.opened.has(12) or not yard.opened.has(13): return false
	previous=state
	change("pause")
	open_controls()
	close_controls()
	if state!="pause" or previous!="fight": return false
	change(previous)
	title_time=0
	info_time=0
	if take_pictures:
		cam.rotation.x=0.22
		await screenshot("frost")
		var prev_st_f=state
		var prev_pk_f=picks
		state="draft"
		picks=[0,20,4]
		await screenshot("frostdraft")
		picks=prev_pk_f
		state=prev_st_f
		body.position=yard.layout.mouth(9,Vector3.FORWARD)+Vector3(0,.02,2.2)
		body.position.y=yard.ground(body.position)+0.02
		cam.look_at(yard.layout.mouth(9,Vector3.FORWARD)+Vector3(-2.2,1.8,0))
		await screenshot("bruestung")
		body.position=yard.layout.mouth(9,Vector3.BACK)+Vector3(0,.02,-1.6)
		cam.look_at(yard.center(13)+Vector3(1.86,-4.,0))
		await screenshot("abstieg")
		body.position=yard.layout.mouth(9,Vector3.LEFT)+Vector3(-3.8,.05,1.3)
		cam.look_at(yard.layout.mouth(8,Vector3.RIGHT)+Vector3(7.5,2.,2.2))
		await screenshot("brunnen")
		last_room=8
		body.position=yard.center(8)+Vector3(0,0.05,1.4)
		cam.look_at(yard.center(8)+Vector3(-8.1,2.1,-0.6))
		await screenshot("bastei")
		yard.set_detail(false)
		await screenshot("bastei_reduziert")
		yard.set_detail(high_detail)
		last_room=9
		body.position=yard.center(9)
		cam.rotation=Vector3.ZERO
		test_map=true
		await screenshot("plan")
		test_map=false
		body.position=yard.center(13)+Vector3.BACK*3.1
		last_room=13
		await screenshot("gruft")
		body.position=yard.center(0)+Vector3.BACK*3.0
		last_room=0
		cam.rotation.x=0.29
		await screenshot("gipfel")
		body.position=yard.center(3)+Vector3.BACK*4.9
		last_room=3
		cam.rotation.x=0.56
		await screenshot("sterne")
		var scenic=yard.layout.spans[Vector2i(7,11)]
		var at=scenic.points[2]
		body.position=Vector3(at.x,0,at.y)
		body.position.y=yard.ground(body.position)+.02
		last_room=7
		var view=scenic.points[8]
		cam.look_at(Vector3(view.x-1.6,2.38,view.y))
		await screenshot("ostweg")
		cam.rotation=Vector3.ZERO
	last_room=9
	money=40000
	for st in yard.stations.duplicate():
		if st.kind=="door":
			last_room=st.pair[0]
			body.position=st.p.move_toward(yard.center(last_room),1.9)
		else:
			last_room=yard.room(st.p)
			body.position=st.p.move_toward(yard.center(last_room),1.85)
		body.position.y=yard.ground(body.position)
		cam.look_at(st.p+Vector3.UP*1.46)
		find_station()
		if interact!=st:
			printerr("Station unreachable ",st.kind," in ",last_room)
			return false
		if st.kind in ["door","power"]: use()
	if not yard.power: return false
	var dispensers=0
	for st in yard.stations:
		if st.kind!="perk": continue
		dispensers+=1
		if not st.machine.powered: return false
		if st.id==1:
			body.position=st.p+st.machine.basis.z*2.7
			last_room=yard.room(st.p)
			cam.look_at(st.p+Vector3.UP*1.39-st.machine.basis.z.cross(Vector3.UP)*.6)
			find_station()
			if interact!=st: return false
			if take_pictures:
				inspect_station=1.
				position_gun()
				await screenshot("automat")
				inspect_station=0.
				position_gun()
			if info_time>0: return false
			var wallet=money
			use()
			if not st.machine.owned or info_time>0 or money!=wallet-R.PRICES[1]: return false
			use()
			if money!=wallet-R.PRICES[1]: return false
	if dispensers!=R.PERKS.size(): return false
	for pair in yard.LIFTS:
		if pair.y not in yard.linked[pair.x]: return false
	cam.rotation=Vector3.ZERO
	yard.repath(9)
	if yard.opened.size()!=16: return false
	await get_tree().physics_frame
	for i in 16:
		for axis in yard.layout.courts.AXES:
			if yard.layout.ports[i].has(axis): continue
			body.position=yard.center(i)+Vector3.UP*.02
			for tick in 270:
				body.velocity=axis*5+Vector3.DOWN*2
				body.move_and_slide()
			if body.position.distance_to(yard.layout.mouth(i,axis))>1. or absf(body.position.y-yard.center(i).y)>.05:
				printerr("Outlook blocked ",i," ",body.position)
				return false
	var crossed=check_passages()
	if crossed!=yard.layout.LINKS.size()*2: return false
	if not check_movement(): return false
	last_room=9
	body.position=yard.center(9)
	body.velocity=Vector3.ZERO
	for i in 16:
		if i==9: continue
		var walker=Actor.zombie(yard,"Infizierter",yard.center(i),1.0)
		walker.speed=4.0
		enemies=[walker]
		for tick in 5200:
			advance_enemy(walker,1.0/60)
			if walker.node.position.distance_to(body.position)<1.9: break
		if walker.node.position.distance_to(body.position)>=1.9:
			printerr("Enemy stuck ",i," at ",walker.node.position)
			return false
		walker.node.free()
		enemies=[]
	for hatch in yard.arrivals.hatches:
		spawn_list=["Kletterer"]
		spawn_from(hatch)
		var crawler=enemies[0]
		if yard.lanes.grid.is_point_solid(yard.lanes.cell(hatch.p)):
			printerr("Hatch intersects solid ",hatch.room," ",hatch.p)
			return false
		for tick in 67: advance_enemy(crawler,1.0/60)
		if absf(crawler.node.position.y-hatch.p.y)>0.08: return false
		crawler.speed=5.0
		for tick in 4900:
			advance_enemy(crawler,1.0/60)
			if crawler.node.position.distance_to(body.position)<1.9: break
		if crawler.node.position.distance_to(body.position)>=1.9:
			printerr("Hatch route blocked ",hatch.room," from ",hatch.p," at ",crawler.node.position)
			return false
		crawler.node.free()
		enemies=[]
	wave=19
	next_wave()
	if boss!="Lotsin": return false
	finish_wave()
	if state!="draft": return false
	start(654)
	await get_tree().physics_frame
	if key_id()!="frost-1-1" or not yard.winter: return false
	for tick in 2400:
		if state=="dead": break
		step(1.0/60)
	if state!="dead": return false
	print("PASS: Frostwacht, 16 rooms, ",crossed," passage directions, purchases, all hatch routes, boss wave")
	return true

func check_mystery(take_pictures):
	var box=yard.mystery
	var panel
	for st in yard.stations:
		if st.kind=="mystery": panel=st
	if not panel or yard.room(panel.p)!=13: return false
	var wallet=money
	var start_weapon=gun()
	last_room=13
	body.position=panel.p+panel.normal*2.52
	cam.look_at(panel.p+Vector3.UP*1.11)
	inspect_station=1.
	position_gun()
	find_station()
	if interact!=panel: return false
	if take_pictures: await screenshot("mystery")
	money=panel.price-1
	use()
	if money!=panel.price-1 or box.phase!=box.IDLE: return false
	money=panel.price*2
	use()
	if money!=panel.price or box.phase!=box.ROLLING: return false
	var drawn=box.offer
	for st in yard.stations:
		if st.kind=="gun" and st.id==drawn: return false
	use()
	if money!=panel.price or gun()!=start_weapon or info_time>0: return false
	for i in 145: box.advance(1./60.,audio,controls.label("use"))
	if box.phase!=box.READY or box.candidate!=drawn: return false
	if take_pictures:
		cam.look_at(panel.p+Vector3.UP*1.34)
		await screenshot("mystery_open")
	use()
	if money!=panel.price or gun().id!=drawn or info_time>0: return false
	box.advance(1.,audio,"E")
	use()
	if money!=0 or box.offer==drawn: return false
	box.advance(3.,audio,"E")
	if box.phase!=box.READY: return false
	box.advance(13.,audio,"E")
	box.advance(1.,audio,"E")
	if gun().id!=drawn or box.phase!=box.IDLE or money!=0: return false
	money=wallet
	inspect_station=0.
	print("PASS: mystery box, price, non-wall selection, double input, pickup, expiry")
	return true

func check_armory(take_pictures):
	start(752)
	await get_tree().physics_frame
	money=4000
	title_time=0
	info_time=0
	var rack
	var supply
	for st in yard.stations:
		if st.kind=="gun" and st.id==5: rack=st
		if st.kind=="ammo": supply=st
	body.position=rack.p+rack.normal*2.35
	cam.look_at(rack.p+Vector3.UP*1.72)
	find_station()
	if interact!=rack: return false
	if take_pictures:
		inspect_station=1.
		position_gun()
		await screenshot("wandkauf")
		inspect_station=0.
		position_gun()
	money=100
	use()
	if money!=100 or weapons.size()!=1 or state!="fight": return false
	money=4000
	info_time=0
	body.position=rack.p-rack.normal*1.35
	last_room=yard.room(body.position)
	cam.look_at(rack.p+Vector3.UP*1.72)
	find_station()
	if interact!=null and interact.kind=="gun": return false
	body.position=rack.p+rack.normal*2.35
	cam.look_at(rack.p+Vector3.UP*1.72)
	last_room=9
	body.rotation.y=0
	find_station()
	controls.bind("use",KEY_G)
	var key_event=InputEventKey.new()
	key_event.pressed=true
	key_event.keycode=KEY_E
	_input(key_event)
	if money!=4000: return false
	key_event.keycode=KEY_G
	_input(key_event)
	controls.reset()
	if state!="fight" or weapons.size()!=2: return false
	if info_time>0 or money!=3250 or gun().id!=5 or cost(rack)!=200: return false
	gun().reserve=0
	use()
	if money!=3050 or gun().reserve!=capacity(gun()): return false
	use()
	if money!=3050: return false
	body.position=supply.p+Vector3.BACK*2.3
	last_room=yard.room(body.position)
	cam.look_at(supply.p+Vector3.UP*0.91)
	find_station()
	if interact!=supply: return false
	gun().reserve=0
	info_time=0
	if take_pictures: await screenshot("munition")
	use()
	if money!=2650 or gun().reserve!=capacity(gun()) or info_time>0: return false
	for st in yard.stations:
		if st.kind=="gun" and st.id==11:
			interact=st
			use()
			if gun().id!=11 or weapons.size()!=2 or state!="fight" or money!=1650: return false
			break
	for st in yard.stations:
		if st.kind=="bench":
			interact=st
			yard.power=true
			money=2500
			action_pressed("mod")
			action_pressed("mod")
			var before=gun().level
			action_pressed("use")
			if gun().level!=before+1 or gun().infusion!=(element+2)%R.ELEMENTS.size() or money!=0 or state!="fight" or info_time>0: return false
			break
	print("PASS: direct wall purchase, insufficient funds, weapon replacement, bench without pause")
	body.position=yard.center(9)
	last_room=9
	cam.rotation=Vector3.ZERO
	for id in [0,5,6,11,13,16,22,26]:
		weapons[slot]=loaded(id)
		equip()
		for rate in [30,60,120]:
			gun().ammo=100
			fire_time=0.0
			for i in rate*2: trigger(true,1.0/rate)
			var fired=100-gun().ammo
			if absf(fired-R.RPM[id]/30.0)>=1.0:
				printerr("Rate mismatch ",id," at ",rate," Hz: ",fired)
				return false
			cam.rotation=Vector3.ZERO
		if gun().group==2 and gun().pellets!=9: return false
	print("PASS: 8 wall buys, 6 rotating slots, two supplies, buy/refill, fire cadence at 30/60/120 Hz")
	return true

func check_arrivals(take_pictures):
	start(752)
	await get_tree().physics_frame
	var a=yard.arrivals
	var dt=1.0/60.0
	var spacing=INF
	for h in a.hatches:
		for other in a.hatches:
			if h!=other: spacing=minf(spacing,h.p.distance_to(other.p))
	if spacing<7.0 or a.hatches.size()!=32: return false
	print("PASS: ",a.hatches.size()," hatch positions, min distance ",snappedf(spacing,.01)," m")
	for x in range(-6,7):
		for z in range(-6,7):
			var player=yard.center(9)+Vector3(x,0,z)
			for j in 32:
				var front=Vector3.FORWARD.rotated(Vector3.UP,j*TAU/32)
				var found=false
				for h in a.hatches:
					if not yard.routes.has(h.room): continue
					var delta=h.p-player
					var dot=delta.normalized().dot(front)
					var required=10 if dot< -0.8 else (7 if dot<0 else 6)
					if a.safe(h.p,player,front):
						if delta.length()<required: return false
						found=true
				if not found: return false
	spawn_list=["Läufer"]
	a.next_warning=0
	a.tick(self,dt)
	var first=null
	for h in a.hatches:
		if h.reserved: first=h
	if first==null or not yard.routes.has(first.room) or a.waiting!=1: return false
	body.position=first.p
	for i in 78: a.tick(self,dt)
	if first.reserved or not enemies.is_empty() or spawn_list.size()!=1: return false
	start(752)
	await get_tree().physics_frame
	a=yard.arrivals
	spawn_list=["Läufer"]
	body.position=yard.center(9)
	# Exercise cancellation for a close hatch. Distant approaches remain safe even behind the player.
	for h in a.hatches:
		if h.room!=9: h.ready=10
	a.next_warning=0
	a.tick(self,dt)
	var turned=false
	for h in a.hatches:
		if h.reserved:
			body.look_at(2*body.position-h.p)
			turned=true
	for i in 78: a.tick(self,dt)
	if not turned or not enemies.is_empty() or spawn_list.size()!=1: return false
	start(752)
	await get_tree().physics_frame
	a=yard.arrivals
	spawn_list=["Infizierter"]
	title_time=0
	info_time=0
	a.next_warning=0
	for h in a.hatches:
		if h.room!=9: h.ready=10
	for i in 65: a.tick(self,dt)
	if not enemies.is_empty() or a.waiting!=1: return false
	var active=null
	for h in a.hatches:
		if h.reserved: active=h
	if active==null: return false
	if take_pictures:
		body.look_at(Vector3(active.p.x,body.position.y,active.p.z))
		cam.look_at(active.p+Vector3.UP*0.68)
		await screenshot("warning")
	for i in 13: a.tick(self,dt)
	if enemies.size()!=1 or a.waiting!=0 or not spawn_list.is_empty(): return false
	var foe=enemies[0]
	if foe.node.position.y>=-1.6: return false
	for i in 70:
		a.tick(self,dt)
		var before=foe.node.position
		advance_enemy(foe,dt)
		if foe.node.position.y<before.y or foe.wind>0 or hp!=100: return false
		if i==36 and take_pictures: await screenshot("entry")
	if foe.rising>0 or foe.node.position.y!=0 or foe.delay<=0: return false
	foe.lost=5.1
	foe.mark=foe.node.position
	var prev=foe.mark
	advance_enemy(foe,dt)
	if prev.distance_to(foe.node.position)>0.1 or foe.recover<=0: return false
	for st in yard.stations.duplicate():
		if st.kind=="door": yard.unlock(st)
	yard.repath(9)
	for h in a.hatches:
		if h.room!=9: h.ready=0
	var other=a.select_hatch(self,Vector3.FORWARD)
	if other==null or yard.depth[other.room]!=1: return false
	wave=40
	spawn_list=[]
	for i in a.MAX_ACTIVE+6: spawn_list.append("Infizierter")
	for i in 1200:
		a.tick(self,dt)
		for enemy in enemies: advance_enemy(enemy,dt)
		if a.waiting+enemies.size()>a.MAX_ACTIVE or enemies.size()+spawn_list.size()!=a.MAX_ACTIVE+7: return false
	if enemies.size()!=a.MAX_ACTIVE or a.waiting!=0: return false
	print("PASS: 5408 spawn positions and angles, approach and turn cancellation, warning, rise, recovery, adjacent rooms, wave 40 cap ",a.MAX_ACTIVE)
	return true

func check_actions(take_pictures):
	start(752)
	await get_tree().physics_frame
	var dt=1.0/60.0
	yard.arrivals.next_warning=999
	title_time=0
	info_time=0
	body.position.y=0.001
	body.velocity=Vector3.DOWN*2
	body.move_and_slide()
	var start_pos=body.position
	var ammo=gun().ammo
	for at in [Vector3(0.56,0,-1.42),Vector3(-0.49,0,-1.51),Vector3(0,0,1.3)]:
		var foe=Actor.zombie(yard,"Infizierter",body.position+at,5.0)
		foe.node.rotation.y=PI
		enemies.append(foe)
	fire_time=0
	reload_time=1.0
	begin_knife()
	for i in 6: step(dt)
	if enemies[0].hp!=enemies[0].max or reload_time>0: return false
	for i in 7: step(dt)
	if take_pictures:
		await screenshot("slash")
		await get_tree().physics_frame
	for i in 23: step(dt)
	if enemies[0].hp!=enemies[0].max-110 or enemies[1].hp>=enemies[1].max: return false
	if enemies[2].hp!=enemies[2].max or not held.visible or gun().ammo!=ammo: return false
	toggle_blade()
	for i in 12: step(dt)
	enemies[0].node.position=body.position+Vector3.FORWARD*2.16
	enemies[1].node.position=body.position+Vector3.FORWARD*2.95
	for z in enemies: z.speed=0
	var before=enemies[0].hp
	begin_knife(true)
	for i in 45: step(dt)
	if enemies[0].hp!=before-165 or held.visible: return false
	body.position=yard.gates[Vector2i(5,9)].p+Vector3.BACK*.72
	enemies[0].node.position=body.position+Vector3.FORWARD*1.52
	before=enemies[0].hp
	begin_knife()
	sweep_blade(0.1,0.65)
	if enemies[0].hp!=before: return false
	start(752)
	await get_tree().physics_frame
	title_time=0
	info_time=0
	for i in 5: step(dt)
	start_pos=body.position
	slide_request=0.15
	move_player(Vector3.FORWARD,false,dt)
	if slide_time>0: return false
	for i in 50:
		move_player(Vector3.FORWARD,i==0,dt)
		body.move_and_slide()
		update_slide_camera(dt)
		position_gun()
		if i==10:
			if slide_time<=0 or shape.shape.height>1.1 or cam.position.y>1.0: return false
			if take_pictures:
				await screenshot("slide")
				# move_and_slide() uses the frame delta of its caller. Return to the fixed clock.
				await get_tree().physics_frame
	if slide_time>0 or start_pos.distance_to(body.position)<3.2: return false
	for i in 22: movement_tick(Vector3.ZERO,false)
	if not is_equal_approx(shape.shape.height,1.84): return false
	body.position=yard.gates[Vector2i(5,9)].p+Vector3.BACK*.72
	slide_request=0.15
	for i in 8:
		move_player(Vector3.FORWARD,true,dt)
		body.move_and_slide()
		update_slide_camera(dt)
	if slide_time>0 or yard.room(body.position)!=9: return false
	action_pressed("dash")
	for i in 12: movement_tick(Vector3.FORWARD,false)
	if dash_time>0 or yard.room(body.position)!=9 or not body.is_on_floor(): return false
	for i in 55: movement_tick(Vector3.ZERO,false)
	# Check the actual shortcuts as well as slide/knife overlap.
	var key_event=InputEventKey.new()
	key_event.pressed=true
	key_event.keycode=KEY_3
	_input(key_event)
	if not knife_out: return false
	_input(key_event)
	key_event.keycode=KEY_CTRL
	_input(key_event)
	move_player(Vector3.BACK,true,dt)
	key_event.keycode=KEY_F
	_input(key_event)
	if knife_time<=0 or slide_time<=0: return false
	for tick in 74: step(dt)
	if knife_time>0 or slide_time>0 or not held.visible: return false
	key_event.keycode=KEY_C
	_input(key_event)
	move_player(Vector3.BACK,true,dt)
	if slide_time<=0: return false
	print("PASS: sweep, thrust, recovery, door occlusion, ammo, slide height, timed slides, wall stop")
	return true

func check_casings():
	for surface in ["metal","wood","stone","soft"]:
		if not audio.bank.has("case_"+surface) or not audio.bank.has("hull_"+surface): return false
	var w=R.gun(0,{"stock":4})
	fill_gun(w)
	w.reserve=capacity(w)
	weapons=[w]
	equip()
	var before=w.ammo
	body.velocity=Vector3.ZERO
	casings.shot(self,w,false)
	casings.shot(self,w,true)
	var right=casings.pool[0]
	var left=casings.pool[1]
	if cam.global_basis.x.dot(right.velocity)<=0. or cam.global_basis.x.dot(left.velocity)>=0.: return false
	var origin=right.obj.global_position
	held.position.x+=.1
	if not origin.is_equal_approx(right.obj.global_position): return false
	for i in 90: casings.tick(self,1./60.)
	if right.hits==0 or left.hits==0 or before!=w.ammo: return false
	for i in 23: casings.shot(self,w,false)
	if casings.pool.size()!=casings.LIMIT: return false
	for i in 141: casings.tick(self,1./60.)
	for c in casings.pool:
		if c.obj.visible: return false
	for id in [3,14]:
		weapons=[loaded(id)]
		equip()
		var cursor=casings.next
		shoot()
		if cursor!=casings.next: return false
		reload_weapon()
		advance_reload(reload_total*.31)
		if (cursor+1)%casings.LIMIT!=casings.next or gun().spent_r!=0: return false
	weapons=[loaded(15)]
	equip()
	var cursor=casings.next
	shoot()
	if casings.delay<=0. or cursor!=casings.next: return false
	casings.tick(self,.17)
	if casings.next==cursor or casings.pool[cursor].velocity.y>=0.: return false
	print("PASS: casing directions, pump timing, manual extraction, floor contact, pool limit and expiry")
	return true

func check_weapon_audio():
	for key in audio.WEAPON_SAMPLES:
		var s=audio.bank.get(key)
		if not s is AudioStreamWAV or s.mix_rate!=audio.RATE or s.stereo or s.format!=AudioStreamWAV.FORMAT_16_BITS or s.data.size()<5000:
			return false
	for id in R.NAMES.size():
		for suppressed in [false,true]:
			for forged in [0,1]:
				var g=R.gun(id)
				g.mods.suppressed=suppressed
				g.level=forged
				var key=weapon_sfx(g)
				var s=audio.bank.get(key)
				if not s is AudioStreamWAV or s.data.size()<5000: return false
	print("PASS: ",audio.WEAPON_SAMPLES.size()," weapon audio samples and 32 weapon SFX mappings")
	return true

func check_grips_and_transitions():
	start(654)
	var partner=preload("res://teammate.gd").new()
	yard.add_child(partner)
	partner.build(1,"Test")
	var pose={"pos":body.position,"yaw":0.,"pitch":0.,"flags":0,"out":false,"down":0.}
	var cases=0
	for id in range(5,R.NAMES.size()):
		for under in Arsenal.options_for(id,"underbarrel"):
			var g=R.gun(id,{"underbarrel":under.id})
			g.ammo=mag(g)
			g.reserve=capacity(g)
			weapons=[g]
			equip()
			partner.equip(g)
			var hand=reload_rig.hand
			if not hand or not hand.transform.is_finite(): return false
			if not hand.position.is_equal_approx(partner.reload_rig.hand.position): return false
			var mount=Actor.Guns.mounts[id]
			if under.id==4 and hand.position.z<mount.z+.070: return false
			if under.id==1 and not is_equal_approx(hand.position.y,mount.y-.023): return false
			if under.id==2 and not is_equal_approx(hand.position.z,mount.z): return false
			if g.style in ["pump","ksg"]:
				var wrist=partner.grips[0]
				var rest=hand.transform
				var distance=.075 if g.style=="ksg" else .095
				shot_age=.56*minf(.42,R.shot_delay(g,0))
				position_gun()
				partner.fire()
				partner.tick(pose,partner.pump_period*.56)
				if hand.get_parent()!=pump or not hand.transform.is_equal_approx(rest): return false
				if not is_equal_approx(pump.position.z,distance): return false
				if not is_equal_approx(partner.grips[0].z-wrist.z,distance): return false
				partner.tick(pose,.5)
				if not partner.grips[0].is_equal_approx(wrist): return false
			cases+=1
	partner.queue_free()
	for hz in [30,60,120]:
		var dt=1./hz
		weapon_motion.reset(cam)
		for frame in hz/2:
			weapon_motion.vertical(dt,false,JUMP_SPEED-GRAVITY*frame*dt,JUMP_SPEED,false)
		if weapon_motion.rise>=0.: return false
		var peak=0.
		for frame in hz/2:
			var dip=weapon_motion.vertical(dt,true,-JUMP_SPEED,JUMP_SPEED,frame==0)
			peak=maxf(dip,peak)
		if peak<.97 or peak>1. or absf(weapon_motion.compression)>.001: return false
	weapons=[R.gun(0,{"stock":4})]
	fill_gun(gun())
	gun().reserve=capacity(gun())
	var old_detail=high_detail
	equip()
	for detail in [false,true]:
		set_graphics_detail(detail)
		var right_mesh=held.get_node("TriggerHand/Joints/Glove").mesh
		var left_mesh=left_parts[0].get_node("TriggerHand/Joints/Glove").mesh
		if left_mesh!=right_mesh or (right_mesh.get_faces().size()/3>3000)!=detail: return false
	set_graphics_detail(old_detail)
	toggle_blade()
	for tick in 14: step(1./60.)
	if not blade.visible or left_rig.visible or held.visible: return false
	begin_knife()
	if knife_time<=0.: return false
	for tick in 37: step(1./60.)
	toggle_blade()
	for tick in 14: step(1./60.)
	if blade.visible or not left_rig.visible or not held.visible: return false
	if not view_model.position.is_zero_approx() or not view_model.rotation.is_zero_approx(): return false
	print("PASS: ",cases," foregrip setups, pump tracking in both views, landing at 30/60/120 Hz, Akimbo knife")
	return true

func check_combat_cycle():
	# One continuous burst, empty reload and follow-up shot per class.
	for id in [0,5,11,16,22,26,29]:
		var expected=-1
		for hz in [30,60,120]:
			var dt=1./hz
			var w=loaded(id)
			weapons=[w]
			equip()
			w.ammo=3
			w.reserve=mag(w)
			fire_time=0.
			for i in hz*4:
				trigger(true,dt)
				position_gun()
				if reload_time>0.: break
			if w.ammo!=0 or reload_time<=0.: return false
			for i in hz*10:
				advance_reload(dt)
				position_gun()
				if reload_time<=0.: break
			if w.ammo!=mag(w) or w.reserve!=0 or w.needs_cycle: return false
			for i in hz/2:
				trigger(true,dt)
				position_gun()
			if w.ammo>=mag(w) or (expected>=0 and expected!=w.ammo): return false
			expected=w.ammo
	print("PASS: fire, empty reload and second burst for seven weapon classes at 30/60/120 Hz")
	return true

func check_weapon_motion():
	start(654)
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_I
	if controls.keys.inspect!=KEY_I: return false
	var motion=weapon_motion
	for i in R.NAMES.size()+5:
		var g=R.gun(i%32,{"stock":4 if i>=32 else 0})
		g.ammo=mag(g)
		g.reserve=capacity(g)
		weapons=[g]
		motion.reset(cam)
		equip()
		var rest=held.transform
		_input(key)
		if motion.inspect_time<=0.: return false
		for t in [.8,1.1]:
			motion.move(t,Vector3.ZERO,true,false,false,false,false,false)
			position_gun()
			if held.transform.is_equal_approx(rest) or not held.transform.is_finite(): return false
		action_pressed("fire")
		position_gun()
		if not held.transform.is_equal_approx(rest) or motion.inspect_time>0.: return false
		_input(key)
		action_pressed("aim")
		if motion.inspect_time>0.: return false
		_input(key)
		motion.move(3.4,Vector3.ZERO,true,false,false,false,false,false)
		if motion.inspect_time>0. or g.ammo!=mag(g): return false
		motion.move(.4,Vector3.FORWARD*9.,true,true,false,false,false,false)
		position_gun()
		if motion.run<.9 or held.position.y>=rest.origin.y: return false
		motion.move(.25,Vector3.RIGHT*10.,true,false,true,false,false,false)
		position_gun()
		if motion.skid<.9 or motion.slide_side<.9: return false
		if not g.akimbo:
			shot_age=.02
			aim_fraction=1.
			position_gun()
			if absf(held.position.x)>.0001 or not held.rotation.is_zero_approx(): return false
	for id in [0,5,11,16,22,26,29]:
		var data=R.gun(id)
		for hz in [30,60,120]:
			motion.reset(cam)
			cam.rotation=Vector3(.14,0.,0.)
			for frame in hz*2:
				if frame<hz/2 and frame%(hz/10)==0: motion.shot(data,0.,false)
				if frame==hz/2: cam.rotation.x-=.035
				motion.recover(cam,1./hz)
				if frame==0 and cam.rotation.x<=.14: return false
				if motion.offset.x>.073: return false
			if absf(cam.rotation.x-.105)>.0001 or absf(cam.rotation.y)>.0001: return false
	motion.reset(cam)
	print("PASS: inspect, 32 weapons + 5 dual, sprint, slide, sight alignment, recoil recovery at 30/60/120 Hz")
	return true

func check_pistol_reload():
	start(654)
	weapons=[loaded(0),loaded(6)]
	var w=gun()
	if not Pistol.supported(w): return false
	equip()
	var count=mag(w)
	for i in 12:
		w.needs_cycle=false
		var before=0 if i%2==0 else 3
		var amount=[.12,.34,.52,.67,.71,.88][i%6]
		w.ammo=before
		w.reserve=count
		reload_weapon()
		advance_reload(reload_total*amount)
		position_gun()
		if amount==.52 and magazine.position.y>-.11: return false
		if i<6:
			swap()
			if slot!=1: return false
			swap()
		else:
			fire_time=0
			begin_knife()
			if knife_time<=0: return false
			knife_time=0
		position_gun()
		if reload_time>0 or w.ammo+w.reserve!=count+before: return false
		if w.ammo!=(count if amount>Pistol.INSERT else before): return false
		if not magazine.position.is_zero_approx(): return false
		if not held.get_node("SupportHand").position.is_equal_approx(Pistol.SUPPORT): return false
		if not is_equal_approx(bolt.position.z,Pistol.LOCK if w.ammo==0 or w.needs_cycle else 0.): return false
	for hz in [30,60,120]:
		for before in [0,3]:
			w.ammo=before
			w.reserve=4
			reload_weapon()
			var duration=reload_total
			for i in ceili(duration*hz)+2:
				move_player(Vector3.FORWARD,true,1./hz)
				advance_reload(1./hz)
				position_gun()
				var t=(i+1.)/(duration*hz)
				if w.ammo+w.reserve!=before+4: return false
				if w.ammo!=before+(4 if t>=Pistol.INSERT else 0): return false
				if t<.79 and (bolt.position.z>.02)!=(before==0): return false
				if t>.94 and bolt.position.z>.001: return false
			if reload_time>0 or w.reserve!=0 or w.ammo!=before+4: return false
			reload_weapon()
			if reload_time>0: return false
	w.ammo=0
	w.reserve=count*2
	reload_weapon()
	advance_reload(reload_total*2.)
	if w.ammo!=count or w.reserve!=count: return false
	print("PASS: pistol reload, 12 interrupts, slide lock, sprint, partial reserve, 30/60/120 Hz")
	return true

func check_reloads():
	var partner=preload("res://teammate.gd").new()
	yard.add_child(partner)
	partner.build(1,"Test")
	var pose={"pos":body.position,"yaw":0.,"pitch":0.,"flags":0,"out":false,"down":0.}
	for i in R.NAMES.size()+5:
		for upgraded in [false,true]:
			var id=i%R.NAMES.size()
			var w=R.gun(id,{"stock":4 if i>=32 else 0,"magazine":2 if upgraded else 0,"underbarrel":2 if upgraded else 0})
			w.level=20 if upgraded else 0
			w.ammo=0
			w.reserve=mag(w)+3
			weapons=[w]
			slot=0
			equip()
			partner.equip(w)
			reload_weapon()
			var total=w.reserve
			var seconds=reload_total
			if not upgraded and not w.akimbo and not is_equal_approx(seconds,w.reload): return false
			if not is_equal_approx(seconds,reload_duration(w)): return false
			for n in range(1,21):
				advance_reload(seconds*(.06 if n==20 else .05))
				position_gun()
				pose.flags=(4|128|(roundi(reload_progress()*255.)<<8)|(reload_count<<16)) if reload_time>0 else 0
				partner.tick(pose,.1)
				if w.reserve+w.ammo!=total or w.ammo>mag(w) or w.reserve<0: return false
				if not held.transform.is_finite() or not magazine.transform.is_finite(): return false
				if n==10 and (w.akimbo or R.ReloadPlan.tube(w)) and (w.ammo<=0 or w.ammo==mag(w)): return false
			if reload_time>0 or w.ammo!=mag(w) or w.reserve!=3: return false
			if not magazine.transform.is_equal_approx(Transform3D.IDENTITY): return false
			if not pump.transform.is_equal_approx(Transform3D.IDENTITY): return false
			w.ammo-=1
			reload_weapon()
			if reload_total>=seconds: return false
			advance_reload(seconds*2.)
			if w.ammo!=mag(w) or w.reserve!=2: return false
			w.ammo=0
			reload_weapon()
			advance_reload(reload_total*.52)
			position_gun()
			var saved=w.ammo
			toggle_blade()
			toggle_blade()
			advance_reload(seconds)
			if w.ammo!=saved or w.ammo+w.reserve!=2 or reload_time>0: return false
			if not magazine.transform.is_equal_approx(Transform3D.IDENTITY): return false
			if not pump.transform.is_equal_approx(Transform3D.IDENTITY): return false
	partner.free()
	print("PASS: 32 reload profiles + 5 dual, standard and forged, tactical, interrupted, teammate poses")
	return true

func check_magazine_exchange():
	for id in range(R.NAMES.size()+5):
		var w=R.gun(id%R.NAMES.size(),{"stock":4 if id>=32 else 0})
		if not R.ReloadPlan.cycles(w): continue
		weapons=[w,loaded(5)]
		slot=0
		w.ammo=0
		w.reserve=mag(w)
		equip()
		var detachable=not magazine.bodies.is_empty()
		var old=magazine.bodies[0] if detachable else null
		reload_weapon()
		var duration=reload_total
		advance_reload(.31*duration)
		position_gun()
		if id in [16,32]:
			var progress=reload_time
			var detail=high_detail
			var shells=w.ammo+w.reserve
			set_graphics_detail(not detail)
			set_graphics_detail(detail)
			if reload_time!=progress or w.ammo+w.reserve!=shells: return false
			if detachable: old=magazine.bodies[0]
		advance_reload(.14*duration)
		position_gun()
		if detachable and not w.akimbo:
			if not magazine.bodies[1].visible or old==magazine.bodies[1]: return false
			if old.visible and old.transform.is_equal_approx(Transform3D.IDENTITY): return false
		var stop=R.ReloadPlan.cycle_start(w)+.025
		advance_reload((stop-.45)*duration)
		position_gun()
		if w.ammo!=mag(w) or w.reserve!=0 or not w.needs_cycle: return false
		if detachable and (old.visible or not magazine.bodies[1].visible): return false
		if w.akimbo and not left_parts[4].bodies[1].visible: return false
		swap()
		swap()
		if not w.needs_cycle or reload_time>0: return false
		shoot(w.akimbo)
		if w.ammo!=mag(w) or reload_time<=0: return false
		if not w.akimbo and reload_count!=0: return false
		advance_reload(reload_total*.5)
		position_gun()
		if detachable and not magazine.bodies[1].visible: return false
		advance_reload(reload_total)
		position_gun()
		if w.needs_cycle or reload_time>0 or w.reserve!=0 or w.ammo!=mag(w): return false
		w.ammo-=1
		w.reserve=1
		reload_weapon()
		advance_reload(reload_total*.89)
		position_gun()
		# The Kar98 loads through the open action even with rounds remaining.
		if w.needs_cycle or w.ammo!=mag(w): return false
		if w.style!="kar98" and bolt.position.z>.001: return false
		advance_reload(reload_total)
		position_gun()
		if w.akimbo:
			if not left_parts[4].bodies[0].visible or not magazine.bodies[1].visible: return false
		elif detachable and not magazine.bodies[0].visible: return false
	print("PASS: distinct replacement, tactical return, interrupted chambering with zero reserve, no skipped rack")
	return true

func check_progression():
	for lvl in range(1,Arsenal.MAX_LEVEL+1):
		var xp=Arsenal.threshold(lvl)
		if Arsenal.level_for_xp(xp)!=lvl: return false
		if lvl>1 and Arsenal.level_for_xp(xp-1)!=lvl-1: return false
	var record=preload("res://career.gd").new()
	record.begin_run()
	record.settle(8,241)
	record.settle(8,241)
	if record.balance!=46 or not record.buy(0) or not record.buy(7) or not record.buy(13): return false
	if record.balance!=28 or not record.buy(0) or record.buy(0): return false
	var cfg=ConfigFile.new()
	record.write_to(cfg)
	Arsenal.write_to(cfg,{0:Arsenal.threshold(100)},{0:{"stock":4,"ammo":5}})
	var copy=ConfigFile.new()
	if copy.parse(cfg.encode_to_text())!=OK: return false
	var restored=preload("res://career.gd").new()
	restored.restore(copy)
	if restored.balance!=14 or restored.ranks!=record.ranks: return false
	if restored.damage_multiplier(0)!=1.08 or restored.perk(0)!=1 or restored.power(0)!=1.1: return false
	if Arsenal.restore_from(copy).loadouts[0].ammo!=5: return false
	record.balance=10000
	for id in record.COUNT:
		while record.cost(id)>0:
			if not record.buy(id): return false
		if record.buy(id) or record.ranks[id]!=5: return false
	start(654)
	for id in R.NAMES.size():
		var full=R.gun(id,{"muzzle":4,"stock":4,"ammo":5})
		var can_suppress=full.style not in ["revolver","double_barrel","flak"]
		if full.akimbo!=(id<5) or full.mods.suppressed!=can_suppress or full.mods.pierce_add!=1: return false
		var preview=Actor.Guns.model(yard,full,true)
		preview.free()
		if id>=5: continue
		weapon_xp[id]=Arsenal.threshold(11)
		if equip_attachment(id,"stock",4): return false
		weapon_xp[id]=Arsenal.threshold(12)
		if not equip_attachment(id,"stock",4): return false
		var base=mag(R.gun(id))
		weapons[0]=loaded(id)
		equip()
		if not left_rig or held.has_node("SupportHand") or left_parts[0].has_node("SupportHand") or gun().ammo!=base*2: return false
		# Left click fires ONLY left pistol, right click fires ONLY right pistol.
		shoot(true)
		position_gun()
		if not shot_left or not left_parts[1].visible or flash.visible or gun().ammo_l!=base-1 or gun().ammo_r!=base: return false
		shoot(false)
		position_gun()
		if shot_left or not flash.visible or gun().ammo_r!=base-1 or gun().ammo!=base*2-2: return false
		# Empty ONLY left pistol -> clicking left reloads ONLY left while right can still shoot!
		gun().ammo_l=0
		gun().ammo=gun().ammo_r
		shoot(true)
		if not hand_reloading(1) or hand_reloading(0): return false
		shoot(false)
		if gun().ammo_r!=base-2 or not hand_reloading(1): return false
		advance_reload(reload_total*1.5)
		if hand_reloading(1) or gun().ammo_l!=base or gun().ammo_r!=base-2: return false
		# Now only right is missing rounds -> pressing R reloads ONLY right!
		reload_weapon()
		if not hand_reloading(0) or hand_reloading(1) or reload_time<=0: return false
		knife_out=true
		position_gun()
		if left_rig.visible or held.visible: return false
	weapons[0]=loaded(16)
	equip()
	if left_rig or not held.visible: return false
	print("PASS: 100 weapon levels, 5 dual pistols, 32 muzzle models, 23 permanent tracks, payout and save round trip")
	return true

func check_gunsmith(take_pictures):
	weapon_xp.clear()
	weapon_loadouts.clear()
	weapon_toast=""
	weapon_toast_time=0.0
	var drafts=preload("res://drafts.gd")
	var seen_styles={}
	for id in R.NAMES.size():
		if weapon_level(id)!=1: return false
		var bare=R.gun(id,weapon_loadout(id))
		if Arsenal.equipped_count(bare.atts)!=0: return false
		var mat=drafts.material(id,yard.paint)
		if mat==null:
			printerr("Wall plate failed for ",id)
			return false
		seen_styles[bare.style]=true
		var disp=Actor.Guns.model(yard,bare,true)
		if disp==null: return false
		if disp.get_node_or_null("Glass")!=null: return false
		disp.free()
		weapons[0]=loaded(id)
		slot=0
		equip()
		if held.get_node_or_null("Glass")!=null: return false
		if not held.has_node("TriggerHand"): return false
		var anchor=pump if bare.style in ["pump","ksg","double_barrel"] else held
		var support=anchor.get_node_or_null("SupportHand")
		if not support: return false
		if bare.group>0:
			var mount=Actor.Guns.mounts[id]
			# The bare glove rests on the housing or magazine, which can
			# sit above or behind the mounting point of a rail accessory.
			var expected=Vector3(0,mount.y,mount.z)
			match bare.style:
				"bizon": expected=Vector3(0,-.063,-.277)
				"p90": expected=Vector3(0,-.067,-.229)
				"m249": expected.y=-.036
				"flak","railgun": expected.y=-.014
			if not support.position.is_equal_approx(expected): return false
			if maxf(absf(mount.z),absf(support.position.z))>=bare.length: return false
	if seen_styles.size()!=R.NAMES.size(): return false
	if equip_attachment(16,"optic",1): return false
	var base_m4=loaded(16)
	var base_mag=mag(base_m4)
	award_weapon_xp(16,100)
	if weapon_level(16)!=2 or weapon_toast_time<=0.0: return false
	if not equip_attachment(16,"optic",1): return false
	weapons[0]=loaded(16)
	equip()
	if not gun().mods.has_glass or held.get_node_or_null("Glass")==null: return false
	award_weapon_xp(16,5000)
	award_weapon_xp(22,5000)
	if weapon_level(16)!=10 or weapon_level(22)!=10: return false
	for pair in [["optic",4],["muzzle",2],["underbarrel",3],["magazine",3],["stock",3]]:
		if not equip_attachment(16,pair[0],pair[1]): return false
	# Verify weapon-specific slot & attachment restrictions.
	for wid in [1,3,14,23]:
		if Arsenal.slot_available(wid,"underbarrel"): return false
		if R.gun(wid,{"underbarrel":2}).atts.underbarrel!=0: return false
	for wid in [3,7,11,14,23,29]:
		if R.gun(wid,{"magazine":3}).atts.magazine!=0: return false
	if R.gun(0,{"optic":2}).atts.optic!=0 or R.gun(3,{"optic":3}).atts.optic!=3: return false
	if R.gun(22,{"underbarrel":4}).atts.underbarrel!=4 or R.gun(26,{"underbarrel":4}).atts.underbarrel!=4: return false
	if R.gun(14,{"muzzle":2}).mods.suppressed or R.gun(31,{"muzzle":2}).mods.suppressed: return false
	weapons[0]=loaded(16)
	equip()
	aim_fraction=1.0
	position_gun()
	aim_fraction=0.0
	if mag(gun())<=base_mag or not gun().mods.suppressed or not gun().mods.has_scope: return false
	if held.get_node_or_null("Glass")==null: return false
	var cfg=ConfigFile.new()
	var test_xp={16:5100,0:0}
	var test_load={16:weapon_loadout(16),0:{"optic":2,"muzzle":0,"underbarrel":0,"magazine":0,"stock":0}}
	test_load[17]={"fracture":true}
	Arsenal.write_to(cfg,test_xp,test_load)
	var copy=ConfigFile.new()
	if copy.parse(cfg.encode_to_text())!=OK: return false
	var restored=Arsenal.restore_from(copy)
	if restored.xp.get(16,0)!=5100 or restored.loadouts.has(0): return false
	if not restored.loadouts.get(17,{}).get("fracture",false) or restored.loadouts[16].fracture: return false
	if Arsenal.equipped_count(restored.loadouts[17])!=0: return false
	if restored.loadouts.get(16,{}).get("optic",0)!=4: return false
	menu()
	open_editor()
	if state!="editor" or not editor_rig.visible or editor_preview==null: return false
	editor_weapon=16
	editor_group=R.gun(16).group
	editor_slot="optic"
	rebuild_editor_preview()
	if take_pictures: await screenshot("editor")
	close_editor()
	if state!="menu" or editor_rig.visible or editor_preview!=null: return false
	weapon_xp.clear()
	weapon_loadouts.clear()
	weapon_toast=""
	weapon_toast_time=0.0
	print("PASS: gunsmith, 32 distinct models & wallplates, weapon XP/levels, attachment unlocks, profile round trip")
	return true

func check_forge(take_pictures):
	winter=true
	start(654)
	await get_tree().physics_frame
	for id in R.NAMES.size():
		var sample=loaded(id)
		for index in R.FORGE_MAX:
			var prior=sample.duplicate()
			if not R.forge(sample,index%5) or sample.name==prior.name: return false
			if mag(sample)<=mag(prior) or capacity(sample)<=capacity(prior): return false
			if R.shot_delay(sample,0)>=R.shot_delay(prior,0) or R.damage(sample,0)<=R.damage(prior,0): return false
		if R.forge(sample,4): return false
		if not R.forge(sample,0) or sample.level!=R.FORGE_MAX or sample.infusion!=0: return false
	print("PASS: 32 weapons, 640 forge steps, name, magazine, reserve, damage, shot delay")
	title_time=0
	var station=null
	for st in yard.stations:
		if st.kind=="bench": station=st; break
	if station==null: return false
	acquire_weapon(16)
	last_room=yard.room(station.p)
	body.position=station.p+station.normal*2.52
	cam.look_at(station.p+Vector3.UP*1.41)
	find_station()
	if interact!=station: return false
	money=2500
	use()
	if gun().level!=0 or money!=2500: return false
	yard.power=true
	yard.refresh_machines(perks)
	money=2499
	use()
	if gun().level!=0 or money!=2499: return false
	var spent=0
	var last_price=0
	for i in R.FORGE_MAX:
		var price=cost(station)
		if price<=last_price: return false
		last_price=price
		money=price
		spent+=price
		action_pressed("mod")
		if i==7 and take_pictures:
			inspect_station=1.
			position_gun()
			await screenshot("schmiede")
		gun().ammo=0
		gun().reserve=0
		action_pressed("use")
		if money!=0 or gun().level!=i+1 or gun().infusion!=(element+i+1)%5 or info_time>0: return false
		if gun().ammo!=mag(gun()) or gun().reserve!=capacity(gun()): return false
	money=65000
	gun().ammo-=1
	action_pressed("mod")
	use()
	if money!=65000-R.REINFUSE_PRICE or gun().level!=20 or gun().infusion!=(element+1)%5 or gun().ammo!=mag(gun())-1: return false
	# Pressing use again with the same element at Lv 20 must be a free no-op.
	use()
	if money!=65000-R.REINFUSE_PRICE or gun().level!=20: return false
	swap()
	if gun().level!=0 or gun().infusion!=-1: return false
	swap()
	if gun().level!=20 or gun().infusion!=(element+1)%5: return false
	print("PASS: power, payment, refill, independent slots, cap, Lv20 re-infusion, total cost ",spent)
	inspect_station=0.
	last_room=9
	body.position=yard.center(9)+Vector3.BACK*3.0
	cam.rotation=Vector3.ZERO
	interact=null
	weapons[slot]=loaded(6)
	for i in 20: R.forge(gun(),0)
	equip()
	levels[8]=5
	for rate in [30,60,120]:
		cam.rotation=Vector3.ZERO
		fire_time=0.
		gun().ammo=100
		for i in rate*2: trigger(true,1./rate)
		if absf(100-gun().ammo-2./R.shot_delay(gun(),5))>=1.:
			printerr("Upgraded SMG shots at ",rate," Hz: ",100-gun().ammo)
			return false
	levels[8]=0
	cam.rotation=Vector3.ZERO
	print("PASS: maxed SMG cadence with five cards at 30/60/120 Hz")
	for which in 5:
		var z=Actor.zombie(yard,"Infizierter",yard.center(9)+Vector3(0,0,-1.7),25.)
		var near=Actor.zombie(yard,"Läufer",z.node.position+Vector3(1.68,0,-.64),25.)
		var far=Actor.zombie(yard,"Infizierter",z.node.position+Vector3(-1.9,0,-1.1),25.)
		enemies=[z,near,far]
		for target in enemies:
			target.node.look_at(body.position)
			Actor.animate(target,.05)
		weapons[slot]=loaded(16)
		for i in R.FORGE_MAX: R.forge(gun(),which)
		gun().ammo=mag(gun())
		gun().reserve=capacity(gun())
		equip()
		flux_wait=0.
		cherry_cooldown=0.
		pop_wait=0.
		var point=Flux.chest(z)
		if which==4: near.node.position=z.node.position+Vector3.FORWARD*.95
		cam.look_at(point+Vector3.UP*.1)
		if take_pictures:
			for i in 6: await get_tree().process_frame
		shoot()
		if z.hp>=z.max or flux_wait!=Flux.COOLDOWN[which]: return false
		var before=z.hp
		match which:
			0:
				for target in enemies:
					if target.slow<=0 or not target.ice.visible: return false
				var health=near.hp
				apply_hit(near,1,100.,6.,Vector3.FORWARD,Flux.chest(near),false)
				if not is_equal_approx(health-near.hp,115.): return false
			1:
				for target in enemies:
					if target.ember<=0: return false
					Flux.tick(target,.25)
				if z.hp>=before or near.hp>=near.max or far.hp>=far.max: return false
			2:
				if near.hp>=near.max or far.hp>=far.max: return false
			3:
				if z.push.z>=0 or near.push.x<=0 or near.delay<.55 or near.hp>=near.max: return false
			4:
				if R.pierce_count(gun())!=4: return false
				if near.hp>=near.max: return false
		if take_pictures:
			shot_age=.055
			kick=.35
			position_gun()
			await screenshot("element"+str(which),3)
		# A fresh target and a re-equip must not bypass the shared timer.
		var waiting=flux_wait
		equip()
		if flux_wait!=waiting: return false
		if which==0:
			near.slow=0.
			Flux.tick(near,5.)
			apply_hit(near,1,1.,2.,Vector3.FORWARD,Flux.chest(near),false)
			if near.rime>0 or near.ice.visible: return false
			if Flux.blast_targets(self,z,.5,6).size()!=1: return false
			if Flux.blast_targets(self,z,4.,2)!=[z,near]: return false
		if which==1:
			var initial=near.hp
			Flux.ignite_card(near,3.,20.,-1)
			Flux.tick(near,2.)
			if not is_equal_approx(initial-near.hp,near.burn_dps*1.55+40.): return false
			if near.ember>0 or near.fire<=0: return false
			# Put a solid partition between the center and the closest neighbor.
			var wall=StaticBody3D.new()
			var collision=CollisionShape3D.new()
			collision.shape=BoxShape3D.new()
			collision.shape.size=Vector3(.1,3.,1.)
			wall.add_child(collision)
			yard.add_child(wall)
			wall.global_position=(Flux.chest(z)+Flux.chest(near))*.5
			await get_tree().physics_frame
			var visible_targets=Flux.blast_targets(self,z,4.,6)
			wall.free()
			if near in visible_targets or far not in visible_targets: return false
		if which==4 and R.pierce_count(gun(),false)!=1: return false
		for target in enemies: target.node.free()
		enemies.clear()
	# Verify Funkenschlag (Perk 6): reload AoE shock field + faster/bonus Elemental Pop proc chance.
	perks=[6]
	cherry_cooldown=0.
	pop_wait=0.
	var base_gun=loaded(16)
	weapons[slot]=base_gun
	equip()
	var d_plain=elemental_delay(Flux.COOLDOWN[0],base_gun,element,levels,augments,false,0)
	var d_volt=elemental_delay(Flux.COOLDOWN[0],base_gun,element,levels,augments,true,0)
	if not is_equal_approx(d_volt,d_plain/1.30): return false
	var shock_a=Actor.zombie(yard,"Infizierter",body.position+Vector3.FORWARD*2.4,1.,21)
	var shock_b=Actor.zombie(yard,"Infizierter",body.position+Vector3.RIGHT*2.2,1.,22)
	shock_a.max=500.; shock_a.hp=500.
	shock_b.max=500.; shock_b.hp=500.
	enemies=[shock_a,shock_b]
	gun().ammo=mag(gun())-4
	gun().reserve=capacity(gun())
	reload_weapon()
	if cherry_cooldown<=0. or shock_a.hp>=500. or shock_b.hp>=500. or shock_a.delay<.75 or shock_a.slow<=0.: return false
	var popped_once=false
	for trial in 50:
		pop_wait=0.
		shock_a.hp=500.
		apply_hit(shock_a,1,5.,2.4,Vector3.FORWARD,Flux.chest(shock_a),false)
		if pop_wait>0.:
			popped_once=true
			break
	if not popped_once: return false
	perks.clear()
	cherry_cooldown=0.
	pop_wait=0.
	reload_time=0.
	for target in enemies: target.node.free()
	enemies.clear()
	print("PASS: group frost, vulnerability, area burn, card stacking, walls, range and target caps, chain arcs, interrupt, penetration, Funkenschlag reload shock & Elemental Pop")
	return true

func check_town_shortcuts():
	var valid=true
	for s in [-1,1]:
		for height in [3.58,4.7,5.8]:
			var wall=PhysicsRayQueryParameters3D.create(yard.at(s,29.,6.5,height),yard.at(s,33.,6.5,height),1)
			if get_world_3d().direct_space_state.intersect_ray(wall).is_empty():
				printerr("Open ceiling void at staircase ",s," height ",height)
				return false
	body.rotation=Vector3.ZERO
	var truck=yard.truck_frame
	var hub=truck*Vector3(0,0,yard.Vehicles.DOOR_Z)
	var entrances=[truck*Vector3(0,0,-9.25),truck*Vector3(-3.21,0,-2.36),truck*Vector3(3.21,0,-2.36)]
	for p in entrances:
		body.position=hub+Vector3.UP*yard.Vehicles.BED
		last_room=yard.room(body.position)
		var walker=Actor.zombie(yard,"Infizierter",p,1.0)
		walker.speed=3.
		enemies=[walker]
		for tick in 160:
			advance_enemy(walker,1./60.)
			if walker.node.position.distance_to(body.position)<1.17: break
		if walker.node.position.distance_to(body.position)>=1.17 or walker.node.position.y<.59:
			printerr("Cargo pursuit failed from ",p," at ",walker.node.position)
			valid=false
		walker.node.free()
		enemies=[]
		for reverse in [false,true]:
			var a=hub if reverse else p
			var b=p if reverse else hub
			body.position=a+Vector3.UP*(yard.ground(a)+.03)
			body.velocity=Vector3.ZERO
			for i in 4: movement_tick(Vector3.ZERO,false)
			if not reverse:
				for i in 24: movement_tick(a.direction_to(b),false)
				if body.position.distance_to(a)>1.55 or body.position.y>.1:
					printerr("Cargo lip can be walked through")
					valid=false
				body.position=a+Vector3.UP*.02
				for i in 4: movement_tick(Vector3.ZERO,false)
				jump_request=.12
			for i in 140:
				movement_tick(a.direction_to(b),false)
				var d=body.position-b
				if Vector2(d.x,d.z).length()<.12: break
			for i in 18: movement_tick(Vector3.ZERO,false)
			if body.position.distance_to(b+Vector3.UP*yard.ground(b))>.19 or not yard.lanes.clear_path(a,b):
				printerr("Trailer blocked ",a," -> ",b," at ",truck.affine_inverse()*body.position)
				valid=false
	for s in [-1,1]:
		for w in [[18,8.5,Vector3.LEFT],[22,12,Vector3.BACK],[28,12,Vector3.BACK],[34,12,Vector3.BACK]]:
			var out=yard.frame(s)*w[2]
			var sill=yard.at(s,w[0],w[1],yard.LEVEL)
			for run in [false,true]:
				body.position=sill-out*1.72+Vector3.UP*.025
				body.velocity=Vector3.ZERO
				for i in 4: movement_tick(Vector3.ZERO,false)
				jump_request=.12
				for i in 66:
					movement_tick(out if (body.position-sill).dot(out)<1.9 else Vector3.ZERO,run)
					if body.position.y<.09: break
				if (body.position-sill).dot(out)<.75 or body.position.y>.1:
					printerr("Window failed ",s," ",w," sprint=",run," at ",body.position*yard.frame(s))
					valid=false
	var car=yard.Vehicles.CAR_POS
	for h in [1.49,.72]:
		var origin=car+Vector3(0,h,3)
		var ray=PhysicsRayQueryParameters3D.create(origin,origin+Vector3.FORWARD*6.,1)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty()!=(h>1.):
			printerr("Car cover failed at ",h)
			valid=false
	# School bus walk-through interior, zombie pursuits from rear & side doors, and jump exits.
	var bus=yard.bus_frame
	var bhub=bus*Vector3(0,0,0.4)
	var bentrances=[bus*Vector3(0,0,yard.Vehicles.BUS_REAR-1.2),bus*Vector3(yard.Vehicles.BUS_HALF+1.2,0,yard.Vehicles.BUS_DOOR_Z)]
	for bp in bentrances:
		body.position=bhub+Vector3.UP*yard.Vehicles.BUS_BED
		last_room=yard.room(body.position)
		var bwalker=Actor.zombie(yard,"Infizierter",bp,1.0)
		bwalker.speed=3.
		enemies=[bwalker]
		for tick in 240:
			advance_enemy(bwalker,1./60.)
			if bwalker.node.position.distance_to(body.position)<1.25: break
		if bwalker.node.position.distance_to(body.position)>=1.25 or bwalker.node.position.y<.55:
			printerr("Bus pursuit failed from ",bp," at ",bwalker.node.position)
			valid=false
		bwalker.node.free()
		enemies=[]
	# Rear upstairs stairs → gallery A* path must stay open (< 22 m).
	for s in [-1,1]:
		var st_a=yard.lanes.free_cell(yard.at(s,48.,10.))
		var st_b=yard.lanes.free_cell(yard.at(s,36.,10.,yard.LEVEL))
		var st_path=yard.lanes.grid.get_point_path(st_a,st_b)
		if st_path.is_empty() or st_path.size()*yard.lanes.CELL>=22.:
			printerr("Rear stairs A* sealed/too long for house ",s,": ",st_path.size()*yard.lanes.CELL)
			valid=false
	# Upstairs window jump+dash must stay inside perimeter boundary.
	for s in [-1,1]:
		var out=yard.frame(s)*Vector3.BACK
		var sill=yard.at(s,28.,12.,yard.LEVEL)
		body.position=sill-out*1.72+Vector3.UP*.025
		body.velocity=Vector3.ZERO
		dash_cooldown=0.
		for i in 4: movement_tick(Vector3.ZERO,false)
		jump_request=.12
		dash_dir=out; dash_time=DASH_DURATION
		for i in 75:
			movement_tick(out,true)
			if body.position.y<.09: break
		if not Geometry2D.is_point_in_polygon(Vector2(body.position.x,body.position.z),yard.boundary):
			printerr("Window jump+dash escaped boundary for house ",s," at ",body.position)
			valid=false
	if valid: print("PASS: all three cargo jumps, pursuits and exits, bus pursuits, rear stairs A*, window escape guard, eight jump exits, low car cover")
	return valid

func check_town(take_pictures):
	location=1
	if take_pictures:
		menu()
		await screenshot("townmenu")
		var nav=InputEventKey.new()
		nav.pressed=true
		var initial=difficulty
		for action in [KEY_DOWN,KEY_TAB,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
			nav.keycode=action
			_input(nav)
			if action==KEY_LEFT and difficulty!=posmod(initial-1,3): return false
			await get_tree().process_frame
			await get_tree().process_frame
		if difficulty!=initial or pad_index!=2: return false
		print("PASS: menu focus, tab, difficulty in both directions")
	start(654)
	await get_tree().physics_frame
	title_time=0
	info_time=0
	if not check_stations() or not town or not key_id().begins_with("town-1-") or yard.opened.size()!=13: return false
	if take_pictures:
		cam.rotation.x=.114
		await screenshot("town")
		test_map=true
		await screenshot("townmap")
		test_map=false
		var prev_st_t=state
		var prev_pk_t=picks
		state="draft"
		picks=[8,22,11]
		await screenshot("towndraft")
		picks=prev_pk_t
		state=prev_st_t
		held.visible=false
		hud.visible=false
		body.position=Vector3(0,59,0)
		cam.look_at(Vector3(0,0,-.01))
		await screenshot("overhead")
		body.position=Vector3(-8,10,24)
		cam.look_at(Vector3(1.,1.4,-1))
		await screenshot("nevada")
		body.position=yard.at(-1,51,3,1)
		cam.look_at(yard.at(-1,38,5,3))
		await screenshot("garden")
		body.position=yard.at(1,19,1,.05)
		cam.look_at(yard.at(1,31,2,1.67))
		await screenshot("lounge")
		body.position=yard.at(-1,25.9,1.3,.04)
		cam.look_at(yard.at(-1,21,2.4,1.35))
		await screenshot("mint")
		body.position=yard.at(1,32,3.9,.04)
		cam.look_at(yard.at(1,33,-1.,1.4))
		await screenshot("kitchen")
		body.position=yard.at(1,35.,10.,yard.LEVEL+.035)
		cam.look_at(yard.at(1,23.,9.,5.03))
		await screenshot("gallery")
		body.position=yard.truck_frame*Vector3(-2.2,.27,-11.)
		cam.look_at(yard.truck_frame*Vector3(0,2.33,-4.))
		await screenshot("trailer")
		body.position=yard.truck_frame*Vector3(-6.,.25,-3.9)
		cam.look_at(yard.truck_frame*Vector3(0,2.,-2.36))
		await screenshot("loading")
		hud.visible=true
		held.visible=true
	var lanes=yard.lanes
	var spawn=lanes.cell(yard.center(9))
	var valid=check_town_shortcuts()
	if yard.arrivals.hatches.size()!=28: return false
	for i in 16:
		var path=lanes.grid.get_id_path(spawn,lanes.cell(yard.center(i)))
		if path.is_empty()==yard.opened.has(i):
			printerr("Incorrect sector access ",i)
			valid=false
	for h in yard.arrivals.hatches:
		if h.style=="manhole":
			# Keep the entire cast-iron rim on the asphalt, clear of the curb.
			if Vector2(h.p.x,h.p.z).length()>10.05 and not (h.p.z>0 and absf(h.p.x)<4.86):
				return false
		elif h.style=="floorboard":
			if h.room not in [2,3,11,12]: return false
		elif h.style=="service":
			if h.room not in [4,7,13]: return false
		elif h.style=="shelter":
			if h.room!=15: return false
		elif h.style not in ["soil","path"]: return false
		if not lanes.clear_path(h.p,h.exit) or lanes.grid.is_point_solid(lanes.cell(h.p)):
			printerr("Blocked hatch ",h.p," -> ",h.exit)
			valid=false
	money=10000
	for st in yard.stations.duplicate():
		var seen=false
		for j in 16:
			var dir=st.normal if st.has("normal") else Basis(Vector3.UP,j*TAU/16)*Vector3.BACK
			body.position=st.p+dir*2.12+Vector3.UP*.04
			if lanes.grid.is_point_solid(lanes.cell(body.position)): continue
			if absf(yard.ground(body.position)-st.p.y)>.2: continue
			cam.look_at(st.p+Vector3.UP*1.35)
			find_station()
			if interact==st:
				seen=true
				break
		if not seen:
			printerr("Station unreachable ",st.kind," ",st.id," ",st.p)
			valid=false
		elif st.kind in ["door","power"]: use()
	await get_tree().physics_frame
	if not yard.power or yard.opened.size()!=16:
		printerr("Gates or power failed")
		valid=false
	for h in yard.arrivals.hatches:
		if lanes.grid.get_id_path(spawn,lanes.cell(h.p)).is_empty():
			printerr("Disconnected hatch ",h.p)
			valid=false
	for s in [-1,1]:
		for route in [[[14,1],[42,1]],[[33,6.5],[23,6.5],[23,10],[49,10]],[[49,10],[23,10],[23,6.5],[33,6.5]]]:
			body.position=yard.at(s,route[0][0],route[0][1],.035)
			for i in range(1,route.size()):
				var a=route[i]
				var goal=yard.at(s,a[0],a[1])
				for k in 355:
					var d=goal-body.position
					d.y=0
					if d.length()<.127: break
					body.velocity=d.normalized()*6.2+Vector3.DOWN*2.
					body.move_and_slide()
				if body.position.distance_to(goal+Vector3.UP*yard.ground(goal))>.33:
					printerr("Blocked passage ",s," at ",body.position*yard.frame(s)," toward ",a)
					valid=false
					break
	if not valid: return false
	body.velocity=Vector3.ZERO
	for h in yard.arrivals.hatches:
		for other in yard.arrivals.hatches:
			if h!=other and h.p.distance_to(other.p)<7.:
				printerr("Hatches too close ",h.p," ",other.p)
				return false
		last_room=9 if h.p.y>0 else (3 if h.p.x<0 else 12)
		body.position=yard.center(last_room)
		yard.repath(last_room)
		spawn_list=["Infizierter"]
		spawn_from(h)
		var walker=enemies[0]
		walker.speed=4.
		for tick in 2200:
			advance_enemy(walker,1./60.)
			if walker.node.position.distance_to(body.position)<1.9: break
		if walker.node.position.distance_to(body.position)>=1.9:
			printerr("Pursuit failed ",h.p," to ",last_room," stuck at ",walker.node.position)
			valid=false
		walker.node.free()
		enemies=[]
	if not valid: return false
	finish_wave()
	if state!="draft": return false
	choice(0)
	if wave!=2 or state!="fight": return false
	start(655)
	await get_tree().physics_frame
	if not key_id().begins_with("town-1-"): return false
	for k in 1800:
		step(1./60.)
		if hp<=0: break
	if hp>0:
		printerr("No zombie pressure at spawn")
		return false
	print("Nuketown PASS: 16 sectors, ",yard.arrivals.hatches.size()," pursuits, gates, stations, stairs and wave")
	return true

