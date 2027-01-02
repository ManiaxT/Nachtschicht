extends Node3D
const R=preload("res://rules.gd")
const Aug=preload("res://augments.gd")
const Arsenal=preload("res://arsenal.gd")
const Frost=preload("res://frost.gd")
const Town=preload("res://town.gd")
const Targets=preload("res://titan_targets.gd")
const AssetWorld=preload("res://asset_world.gd")
const Fortress=preload("res://frost_v2.gd")
const LOCATIONS=["FROSTWACHT","NUKETOWN","HAFEN","FROSTWACHT V2"]
var fortress: bool:
	get: return location==3
const DYNAMIC_TOD = preload("res://town_daylight.gd").DYNAMIC
const TOD_NAMES=["Standard","Tag","Abend","Nacht","Dynamisch"]

static func tod_count(map_id: int) -> int:
	return TOD_NAMES.size() if map_id == 1 else TOD_NAMES.size()-1

var location=0
var time_of_day=0
var winter: bool:
	get: return location==0 or fortress
	set(value): location=0 if value else 2
var town: bool:
	get: return location==1
const Yard=preload("res://yard.gd")
const Actor=preload("res://actors.gd")
const Hud=preload("res://hud.gd")
const Audio=preload("res://sound.gd")
var yard
var cam=Camera3D.new()
var body=CharacterBody3D.new()
var hud
var audio
var state="menu"
var previous=""
var difficulty=1
var element=0
var wave=0
var cleared=0
var high=0
var kills=0
var head_kills=0
var boss_kills=0
var buffs=R.buff_ranks(0,0)
var augments=Aug.new()
var qualities=[0,0,0]
var money=500
var hp=100.0
var max_hp=100
const WALK_SPEED=5.9
const DASH_DURATION=.18
const DASH_SPEED=28.
const PULSE_RADIUS=6.5
const SPRINT_FACTOR=1.57
const JUMP_SPEED=6.05
const GRAVITY=23.0
const HOP_WINDOW=0.09
const HOP_LIMIT=1.075
const SLIDE_JUMP_LIMIT=1.17
var dash_request=false
var pulse_request=false
var dash_dir=Vector3.ZERO
var dash_time=0.
var dash_cooldown=0.
var pulse_cooldown=0.
var jump_request=0.0
var hop_window=0.0
var landing_speed=0.0
var air_time=0.0
var landing_dip=0.0
var zoom=false
var records={}
var controls=preload("res://controls.gd").new()
var controls_from="menu"
var bench_index=0
var overclock_index=1
const Flux=preload("res://element_effects.gd")
var loudness=0.6
var music_volume=0.5
var high_detail=true
var display_options=preload("res://display_options.gd").new()
var show_fps=false
var sandbox_mode=false
var hunt_wave=false
var perks=[]
var perk_tiers={}
var self_revives=0
var pulse_charges=1
var armor=0.0
var armor_tier=0
var levels=[]
var weapons=[]
var slot=0
var held
var flash
var bolt
var pump
var magazine
var sight_height=0.12
var shot_age=1.0
var aim_fraction=0.0
var enemies=[]
var spawn_list=[]
var scale_hp=1.0
var boss=""
var picks=[]
var interact=null
var feedback=""
var info_time=0.0
var banner=""
var title_time=0.0
var fire_time=0.0
const Pistol=preload("res://pistol_motion.gd")
var reload_time=0.0
var reload_total=0.
var reload_empty=false
const ReloadRig=preload("res://reload_rig.gd")
var reload_rig
var reload_count=1
var reload_step=0
var reload_from=0.
var reload_amount=0
var fire_held=false
var kick=0.0
var knife_time=0.0
var contact_time=0.0
var knife_duration=0.52
var knife_side=1
var knife_out=false
var blade_switch=0.
var knife_stab=false
var last_swing=-10.0
var knife_hits=[]
var view_model=Node3D.new()
var blade=preload("res://blade.gd").new()
var shape=CollisionShape3D.new()
const SLIDE_DURATION=0.54
const SLIDE_INTERVAL=1.15
var slide_cooldown=0.0
var slide_time=0.0
var slide_dir=Vector3.ZERO
var slide_blend=0.0
var slide_request=0.0
var sprinting=false
var slide_speed=0.0
var hit_time=0.0
var hit_head=false
var hit_kill=false
var tracers=[]
var hurt_time=0.0
var hurt_flash=0.
var safe=0.0
var time=0.0
var bob=0.0
var profile=ConfigFile.new()
var testing=false
var pad_index=-1
var starter=0
var game_seed=0
var test_map=false
var muzzle_sway=0.0
var inspect_station=0.
var casings=preload("res://casings.gd").new()
var remains=preload("res://remains.gd").new()
var impacts=preload("res://impacts.gd").new()
var weapon_motion=preload("res://weapon_motion.gd").new()
var foot_clock=0.0
var last_threat=0.0
var last_room=9
var aimlight=OmniLight3D.new()
var career=preload("res://career.gd").new()
var career_tab=0
var career_from="menu"
var confirm_prestige=false
var flux_wait=0.
var cherry_cooldown=0.
var pop_wait=0.
var left_rig
var left_parts=[]
var shot_left=false
var next_left=false
var other_age=1.
var right_age=1.
var left_age=1.
var dual_fire=[0.,0.]
var dual_rel_delay=[0.,0.]
var dual_rel_time=[0.,0.]
var dual_rel_total=[0.,0.]
var dual_rel_from=[0.,0.]
var dual_rel_empty=[false,false]
var dual_rel_done=[false,false]
var cam_eye_y=1.63
var visual_time=0.0
var puffs=[]
var los_ray=PhysicsRayQueryParameters3D.new()
var last_pop_count=-1
var weapon_xp={}
var weapon_loadouts={}
var weapon_stats={}
var weapon_toast=""
var weapon_toast_time=0.0
var editor_group=0
var editor_weapon=0
var editor_slot="optic"
var editor_hover=-1
var editor_att_hover=-1
var editor_camo_hover=-1
var editor_yaw=-0.52
var editor_pitch=0.12
var editor_zoom=1.0
var editor_element=-1
var editor_element2=-1
var tracer_alt=false
var finish_applied_until=0
var editor_drag=false
var editor_rig=Node3D.new()
var editor_pivot=Node3D.new()
var editor_preview=null
var profile_ready=false
var restored_backup=false
var test_account=false
var coop=preload("res://coop.gd").new()
var pings=preload("res://pings.gd").new()
var powerups=preload("res://powerups.gd").new()
var exfil=preload("res://exfil.gd").new()
var nuke_cutscene=preload("res://nuke_cutscene.gd").new()
var contracts=preload("res://contracts.gd").new()
var draft_rerolls:=2
var draft_bonus:=0
var stage=preload("res://menu_stage.gd").new()
var run_damage=0.0
var run_revives=0
var run_weapon_start={}
var run_weapon_xp={}
var run_weapon_unlocks=[]
var run_camo_unlocks=[]
var run_unlocked_before=1
var run_summary={}

func profile_path():
	return "user://profil_test.cfg" if test_account else "user://profil.cfg"

func load_account_choice():
	var acfg=ConfigFile.new()
	if acfg.load("user://account.cfg")==OK:
		test_account=acfg.get_value("account","test_account",false)==true
	else:
		test_account=false

func save_account_choice():
	if testing: return
	var acfg=ConfigFile.new()
	acfg.set_value("account","test_account",test_account)
	acfg.save("user://account.cfg")

func load_profile_file():
	profile=ConfigFile.new()
	records={}
	career=preload("res://career.gd").new()
	weapon_xp={}
	weapon_loadouts={}
	weapon_stats={}
	restored_backup=false
	var path=profile_path()
	var source=path
	var loaded_ok=profile.load(path)==OK
	if not loaded_ok and FileAccess.file_exists(path+".bak"):
		source=path+".bak"
		loaded_ok=profile.load(source)==OK
		restored_backup=loaded_ok
	profile_ready=not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak")
	if loaded_ok:
		profile_ready=true if test_account else career.backup_legacy(profile,path,source)
		coop.restore_outfit(profile)
		career.restore(profile)
		records=profile.get_value("profil","rekorde",{})
		for value in records.values(): career.best[2]=maxi(career.best[2],value)
		controls.restore(profile)
		loudness=profile.get_value("option","lautstaerke",0.6)
		music_volume=profile.get_value("option","musik",0.5)
		high_detail=profile.get_value("option","grafik",true)
		show_fps=profile.get_value("option","fps",false)
		sandbox_mode=profile.get_value("option","testmodus",false)
		element=profile.get_value("option","element",0)
		difficulty=profile.get_value("option","stufe",1)
		location=clampi(profile.get_value("option","karte",0 if profile.get_value("option","frostwacht",true) else 2),0,LOCATIONS.size()-1)
		time_of_day=posmod(clampi(int(profile.get_value("option","tageszeit",0)),0,TOD_NAMES.size()-1),tod_count(location))
		starter=profile.get_value("option","startwaffe",0)
		var restored=Arsenal.restore_from(profile)
		weapon_xp=restored.xp
		weapon_loadouts=restored.loadouts
		weapon_stats=restored.stats
	display_options.restore(profile)
	display_options.apply_size(get_window())
	display_options.fit(get_window())
	career.infinite_marks=test_account
	starter=clampi(int(starter),0,unlocked()-1)
	if not profile_ready: push_error("Profil konnte nicht geladen oder gesichert werden. Speichern deaktiviert.")

func switch_account(use_test:bool):
	if use_test==test_account: return
	if not testing: save()
	test_account=use_test
	if testing:
		career.infinite_marks=test_account
	else:
		save_account_choice()
		load_profile_file()
		if audio:
			audio.volume=loudness
			audio.music_volume=music_volume
		if yard:
			yard.set_detail(high_detail)
			yard.apply_time_of_day(time_of_day)
	starter=clampi(int(starter),0,unlocked()-1)
	if state=="editor": rebuild_editor_preview()
	elif state=="menu": stage.sync(self,0.)
	if hud: hud.queue_redraw()

func _ready():
	var uargs=OS.get_cmdline_user_args()
	var cargs=OS.get_cmdline_args()
	testing=uargs.has("--verify") or uargs.has("--capture") or cargs.has("--script") or cargs.has("-s")
	var script_path=get_script().resource_path if get_script() else ""
	if testing and script_path in ["res://game.gd","res://chromebook.gd"]:
		return _launch_selftest(script_path)
	get_window().size_changed.connect(display_options.fit.bind(get_window()))
	display_options.fit(get_window())
	if not testing:
		load_account_choice()
		load_profile_file()
		if uargs.has("--frost-v2"): location=LOCATIONS.find("FROSTWACHT V2")
	audio=Audio.new()
	add_child(audio)
	audio.volume=0.0 if testing else loudness
	audio.music_volume=0.0 if testing else music_volume
	audio.init_music(testing)
	shape.position.y=0.92
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=0.33
	shape.shape.height=1.84
	body.add_child(shape)
	body.collision_layer=2
	body.set_collision_mask_value(3,true)
	body.floor_snap_length=0.24
	add_child(body)
	body.add_child(cam)
	cam.fov=75
	cam.near=0.007
	if not testing: cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	los_ray.collision_mask=1
	cam.add_child(view_model)
	# Compress the view model toward the camera to avoid clipping through walls.
	view_model.scale=Vector3.ONE*0.145
	view_model.add_child(blade)
	cam.add_child(aimlight)
	aimlight.position=Vector3(0,0,-0.75)
	aimlight.omni_range=4.5
	aimlight.light_color=Color("ffb455")
	aimlight.light_energy=0
	aimlight.visible=false
	editor_rig.visible=false
	editor_rig.scale=Vector3.ONE*0.37
	editor_rig.position=Vector3(0.036,0.022,-0.245)
	cam.add_child(editor_rig)
	editor_rig.add_child(editor_pivot)
	for spec_light in [
		[Vector3(0.55,1.05,0.85),"ffe2b5",1.95,4.2],
		[Vector3(-1.25,0.55,-0.75),"78b8ff",1.55,4.2],
		[Vector3(0.15,-0.60,0.95),"b4c9dc",0.55,3.5]]:
		var lamp=OmniLight3D.new()
		lamp.position=spec_light[0]
		lamp.light_color=Color(spec_light[1])
		lamp.light_energy=spec_light[2]
		lamp.omni_range=spec_light[3]
		editor_rig.add_child(lamp)
	hud=Hud.new()
	hud.game=self
	add_child(hud)
	add_child(coop)
	coop.setup(self)
	menu()
	if not testing and uargs.has("--asset-world"):
		open_asset_world()
	if testing: call_deferred("verify")

func save():
	if testing or not profile_ready: return
	var path=profile_path()
	if not restored_backup and FileAccess.file_exists(path):
		var raw=FileAccess.get_file_as_bytes(path)
		if raw.size()>32:
			var bak=FileAccess.open(path+".bak",FileAccess.WRITE)
			if bak: bak.store_buffer(raw)
	profile.set_value("profil","rekorde",records)
	coop.write_outfit(profile)
	controls.write_to(profile)
	display_options.write_to(profile)
	profile.set_value("option","lautstaerke",loudness)
	profile.set_value("option","musik",music_volume)
	profile.set_value("option","grafik",high_detail)
	profile.set_value("option","fps",show_fps)
	profile.set_value("option","testmodus",coop.original[3] if coop.playing else sandbox_mode)
	profile.set_value("option","tageszeit",coop.original[2] if coop.playing else time_of_day)
	profile.set_value("option","element",element)
	profile.set_value("option","stufe",coop.original[1] if coop.playing else difficulty)
	profile.set_value("option","startwaffe",starter)
	profile.set_value("option","karte",coop.original[0] if coop.playing else location)
	career.write_to(profile)
	Arsenal.write_to(profile,weapon_xp,weapon_loadouts,weapon_stats)
	if profile.save(path)==OK:
		restored_backup=false
	else:
		profile_ready=false
		push_error("Das Profil konnte nicht gespeichert werden.")

func map_music_key():
	return "nuketown" if town else ("frostwacht" if winter else "hafen")

func sync_music():
	if not audio: return
	if state in ["menu","editor","help","dead","career","assets"] or (state=="controls" and controls_from=="menu"):
		audio.set_music_mode("menu",1.0)
	elif state=="fight":
		audio.set_music_mode(map_music_key(),1.0)
	elif state in ["pause","draft"] or (state=="controls" and controls_from=="pause"):
		audio.set_music_mode(map_music_key(),0.45)

func change(next):
	if next!="fight": weapon_motion.inspect_time=0.
	state=next
	if next=="pause": hud.augment_page=0
	pad_index=-1
	hud.buttons.clear()
	var cap=next=="fight" or (next=="assets" and yard and not yard.show_pause_bar)
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if cap and not testing else Input.MOUSE_MODE_VISIBLE
	sync_music()
	hud.queue_redraw()

func clear_guns(reset_casings=true):
	if reset_casings: casings.delay=0.
	if held:
		held.free()
		held=null
	if left_rig:
		left_rig.free()
		left_rig=null
	left_parts.clear()

func clear_puffs():
	for p in puffs:
		if is_instance_valid(p.node): p.node.queue_free()
	puffs.clear()
	for tr in tracers:
		if is_instance_valid(tr.node): tr.node.queue_free()
	tracers.clear()

func new_map(value):
	nuke_cutscene.stop(self)
	pings.clear()
	powerups.clear_drops()
	exfil.clear(self)
	contracts.clear()
	remains.reset()
	impacts.reset()
	casings.reset()
	weapon_motion.reset(cam)
	bob=0.
	clear_guns()
	clear_puffs()
	last_pop_count=-1
	stage.reset()
	if yard: yard.free()
	enemies=[]
	interact=null
	inspect_station=0.
	info_time=0
	game_seed=value
	yard=Fortress.new() if fortress else Town.new() if town else (Frost.new() if winter else Yard.new())
	add_child(yard)
	yard.build(value)
	yard.apply_time_of_day(0 if testing and time_of_day != DYNAMIC_TOD else time_of_day)
	yard.set_detail(high_detail)
	if not blade.get_child_count(): blade.build(yard)
	blade.set_fabric(coop.Avatar.Style.dye(coop.outfit,1),coop.Avatar.Style.pattern(coop.outfit,1))
	blade.visible=false
	knife_out=false
	blade_switch=0.
	knife_time=0
	contact_time=0
	knife_hits.clear()
	last_swing=-10.0
	slide_time=0
	slide_cooldown=0
	slide_blend=0
	dash_request=false
	pulse_request=false
	dash_cooldown=0.
	pulse_cooldown=0.
	dash_time=0.
	slide_request=0
	jump_request=0
	hop_window=0
	landing_speed=0
	air_time=0
	landing_dip=0
	foot_clock=0
	sprinting=false
	shape.shape.height=1.84
	shape.position.y=0.92
	body.velocity=Vector3.ZERO
	zoom=false
	aimlight.light_energy=0
	aimlight.visible=false
	body.position=yard.start_spawn()
	body.rotation=Vector3.ZERO
	cam.rotation=Vector3.ZERO
	cam_eye_y=1.63
	cam.position=Vector3.UP*cam_eye_y
	cam.fov=75
	body.reset_physics_interpolation()
	cam.reset_physics_interpolation()
	last_room=yard.start_room()

func menu_background():
	view_model.visible=true
	new_map(9214)
	for st in yard.stations:
		st.label.visible=false
		if st.kind=="door": st.back.visible=false
		elif st.kind=="bench": st.machine.hide_readout()
		elif st.kind=="gun" and st.label.get_parent(): st.label.get_parent().visible=false
	yard.mystery.set_beacon_visible(false)
	var view=yard.menu_camera()
	body.position=view.pos
	cam.rotation_degrees=view.rot
	cam_eye_y=0.0
	cam.position=Vector3.ZERO
	body.reset_physics_interpolation()
	cam.reset_physics_interpolation()
	enemies=[]

func menu():
	nuke_cutscene.stop(self)
	coop.last_result=false
	menu_background()
	change("menu")
	stage.sync(self,0.)

func weapon_level(id):
	return Arsenal.level_for_xp(int(weapon_xp.get(id,0)))

func weapon_loadout(id):
	return Arsenal.normalized_loadout(id,weapon_loadouts.get(id,{}),weapon_level(id))

func equip_attachment(id,slot_name,att_id):
	var valid=false
	for opt in Arsenal.options_for(id,slot_name):
		if opt.id==att_id and opt.req<=weapon_level(id):
			valid=true
			break
	if not valid: return false
	var current=weapon_loadout(id)
	current[slot_name]=att_id
	weapon_loadouts[id]=current
	save()
	return true

func strip_attachments(id):
	var prev=weapon_loadout(id)
	var clean=Arsenal.empty_loadout()
	clean.fracture=prev.fracture
	clean.pap_skin=prev.pap_skin
	clean.pap_dark=prev.pap_dark
	clean.camo=prev.camo
	clean.camo_set=prev.camo_set
	weapon_loadouts[id]=clean
	save()

func camo_progress(id,cid):
	return Arsenal.camo_progress(id,cid,weapon_stats,career,test_account)

func camo_unlocked(id,cid):
	return camo_progress(id,cid).unlocked

func weapon_camo(id):
	var raw=weapon_loadouts.get(id,null)
	if raw is Dictionary and (raw.get("camo_set",false)==true or int(raw.get("camo",0))>0):
		var cid=clampi(int(raw.get("camo",0)),0,Arsenal.CAMOS.size()-1)
		return cid if camo_unlocked(id,cid) else 0
	return career.camo if camo_unlocked(id,career.camo) else 0

func select_weapon_camo(id,cid):
	cid=clampi(int(cid),0,Arsenal.CAMOS.size()-1)
	if not camo_unlocked(id,cid): return false
	var current=weapon_loadout(id)
	current.camo=cid
	current.camo_set=true
	weapon_loadouts[id]=current
	save()
	return true

func select_pap_skin(mode:int):
	finish_applied_until=0
	var current=weapon_loadout(editor_weapon)
	current.pap_skin=clampi(mode,0,3)
	current.fracture=(current.pap_skin==2)
	weapon_loadouts[editor_weapon]=current
	if editor_element<0: editor_element=0
	if current.pap_skin==3 and editor_element2<0:
		editor_element2=(editor_element+1)%R.ELEMENTS.size()
	rebuild_editor_preview()
	save()

func toggle_pap_dark():
	finish_applied_until=0
	var current=weapon_loadout(editor_weapon)
	current.pap_dark=not bool(current.get("pap_dark",false))
	weapon_loadouts[editor_weapon]=current
	if editor_element<0: editor_element=0
	rebuild_editor_preview()
	save()

func select_finish(fracture):
	select_pap_skin(2 if fracture else 1)

func apply_finish_to_all():
	var src=weapon_loadout(editor_weapon)
	for id in R.NAMES.size():
		var current=weapon_loadout(id)
		current.pap_skin=src.pap_skin
		current.fracture=src.fracture
		current.pap_dark=bool(src.get("pap_dark",false))
		weapon_loadouts[id]=current
	save()
	finish_applied_until=Time.get_ticks_msec()+2200

func record_weapon_kill(id,head,boss_kill,pap=false):
	if id<0 or id>=R.NAMES.size(): return
	var check_ids=Arsenal.WEAPON_CAMO_IDS+[Arsenal.CAMO_GOLD,Arsenal.CAMO_DIAMOND]
	var before={}
	for cid in check_ids:
		before[cid]=Arsenal.camo_progress(id,cid,weapon_stats,career,false).unlocked
	var row=weapon_stats.get(id,Arsenal.empty_stats()).duplicate()
	row.kills=int(row.get("kills",0))+1
	if head: row.head_kills=int(row.get("head_kills",0))+1
	if pap: row.pap_kills=int(row.get("pap_kills",0))+1
	if boss_kill: row.boss_kills=int(row.get("boss_kills",0))+1
	weapon_stats[id]=row
	for cid in check_ids:
		if not before[cid] and Arsenal.camo_progress(id,cid,weapon_stats,career,false).unlocked:
			var cname=Arsenal.camo_by_id(cid).name
			var detail=("%s · Klassen-Meisterschaft"%R.CLASS_NAMES[Arsenal.gun_group(id)]) if cid==Arsenal.CAMO_DIAMOND else ("%s · Waffentarnung"%R.NAMES[id])
			run_camo_unlocks.append({"weapon":R.NAMES[id],"camo":cname,"detail":detail,"cid":cid})
			weapon_toast=("MEISTERSCHAFT  ·  %s  ·  %s"%[cname.to_upper(),R.CLASS_NAMES[Arsenal.gun_group(id)].to_upper()]) if cid==Arsenal.CAMO_DIAMOND else ("TARNUNG FREIGESCHALTET  ·  %s  ·  %s"%[cname.to_upper(),R.NAMES[id].to_upper()])
			weapon_toast_time=4.5
			audio.play_sfx("level_up",1.12)
			save()

func award_weapon_xp(id,amount):
	if id<0 or id>=R.NAMES.size() or amount<=0: return
	if not run_weapon_start.has(id): run_weapon_start[id]=int(weapon_xp.get(id,0))
	run_weapon_xp[id]=int(run_weapon_xp.get(id,0))+amount
	var old_lvl=weapon_level(id)
	weapon_xp[id]=int(weapon_xp.get(id,0))+amount
	var new_lvl=weapon_level(id)
	if new_lvl>old_lvl:
		var unlocked=[]
		for lv in range(old_lvl+1,new_lvl+1):
			var items=Arsenal.unlocks_at_level(id,lv)
			unlocked.append_array(items)
			for item in items:
				run_weapon_unlocks.append({"weapon":R.NAMES[id],"level":lv,"label":item})
		weapon_toast="WAFFEN-LEVEL %d  ·  %s"%[new_lvl,R.NAMES[id].to_upper()]
		if unlocked.size()>2:
			weapon_toast+="  ·  NEU: %s / %s (+%d)"%[unlocked[0],unlocked[1],unlocked.size()-2]
		elif not unlocked.is_empty():
			weapon_toast+="  ·  NEU: "+" / ".join(unlocked)
		weapon_toast_time=4.0
		audio.play_sfx("level_up")
		save()

func rebuild_editor_preview():
	if editor_preview:
		editor_preview.free()
		editor_preview=null
	var preview_load=weapon_loadout(editor_weapon).duplicate()
	if editor_att_hover>=0 and editor_slot in Arsenal.SLOTS:
		preview_load[editor_slot]=editor_att_hover
	var g=R.gun(editor_weapon,preview_load)
	g.camo=editor_camo_hover if editor_camo_hover>=0 else weapon_camo(editor_weapon)
	if editor_element>=0:
		if editor_element2>=0 and editor_element2!=editor_element:
			g.level=R.FORGE_MAX
			g.oc_level=R.FORGE_MAX-R.NORMAL_FORGE_MAX
			g.infusion=editor_element
			g.infusion2=editor_element2
		else:
			g.level=R.NORMAL_FORGE_MAX
			g.oc_level=0
			g.infusion=editor_element
			g.infusion2=-1
	editor_preview=Actor.Guns.model(editor_pivot,g,true,"605f49",high_detail)
	var bz=Actor.Guns.bounds_z(g)
	var span=maxf(0.32,bz.y-bz.x)
	var s=clampf(0.76/span,0.58,1.17 if g.akimbo else 1.45)
	editor_preview.rotation.y=PI*0.5
	editor_preview.scale=Vector3.ONE*s
	editor_preview.position=Vector3(-(bz.x+bz.y)*0.5*s,0.0,0.0)
	if g.akimbo:
		var second=Actor.Guns.model(editor_preview,g,true,"605f49",high_detail)
		editor_preview.position.y=.16
		second.position=Vector3(-.045,-.192,.076)

func editor_slot_screen_pos(slot_name:String) -> Vector2:
	if not is_instance_valid(editor_preview) or not is_instance_valid(cam): return Vector2(-999,-999)
	var g=R.gun(editor_weapon,weapon_loadout(editor_weapon))
	var bz=Actor.Guns.bounds_z(g)
	var mid_z=(bz.x+bz.y)*0.5
	var local_pt=Vector3(0.0,0.09,mid_z)
	match slot_name:
		"optic": local_pt=Vector3(0.0,0.095,lerpf(bz.x,bz.y,0.57))
		"muzzle": local_pt=Vector3(0.0,0.025,bz.x+0.03)
		"underbarrel": local_pt=Vector3(0.0,-0.055,lerpf(bz.x,bz.y,0.34))
		"magazine": local_pt=Vector3(0.0,-0.095,lerpf(bz.x,bz.y,0.52))
		"stock": local_pt=Vector3(0.0,0.010,lerpf(bz.x,bz.y,0.84))
		"ammo": local_pt=Vector3(0.0,0.030,lerpf(bz.x,bz.y,0.56))
	var world_pt=editor_preview.to_global(local_pt)
	var cam_local=cam.to_local(world_pt)
	if cam_local.z>=-0.02: return Vector2(-999,-999)
	return cam.unproject_position(world_pt)-hud.ui_offset

func open_editor():
	editor_element=-1
	editor_element2=-1
	editor_weapon=clampi(editor_weapon if editor_weapon>=0 else starter,0,R.NAMES.size()-1)
	editor_group=R.gun(editor_weapon).group
	editor_slot="optic"
	editor_hover=-1
	editor_att_hover=-1
	editor_camo_hover=-1
	editor_drag=false
	editor_yaw=-0.12
	editor_pitch=0.05
	editor_zoom=1.0
	for z in enemies: z.node.visible=false
	if is_instance_valid(stage.root): stage.root.visible=false
	editor_rig.visible=true
	rebuild_editor_preview()
	editor_pivot.rotation=Vector3(editor_pitch,editor_yaw,0)
	editor_pivot.scale=Vector3.ONE*editor_zoom
	change("editor")

func set_editor_att_hover(att_id:int):
	if att_id==editor_att_hover or state!="editor": return
	editor_att_hover=att_id
	rebuild_editor_preview()

func set_editor_camo_hover(cid:int):
	if cid==editor_camo_hover or state!="editor": return
	editor_camo_hover=cid
	rebuild_editor_preview()

func close_editor():
	editor_drag=false
	editor_hover=-1
	editor_att_hover=-1
	editor_camo_hover=-1
	editor_rig.visible=false
	if editor_preview:
		editor_preview.free()
		editor_preview=null
	for z in enemies: z.node.visible=true
	save()
	change("menu")
	stage.sync(self,0.)

func open_asset_world():
	pings.clear()
	powerups.clear_drops()
	exfil.clear(self)
	contracts.clear()
	remains.reset()
	impacts.reset()
	casings.reset()
	clear_guns()
	clear_puffs()
	stage.reset()
	enemies=[]
	editor_rig.visible=false
	view_model.visible=false
	if yard: yard.free()
	yard=AssetWorld.new()
	add_child(yard)
	yard.build(9214)
	yard.set_detail(high_detail)
	yard.sync_camera(body,cam)
	change("assets")

func close_asset_world():
	view_model.visible=true
	cam.fov=75.0
	menu()

# Keep the original endless record keys for existing profiles.
func key_id():
	if coop.playing: return "coop-%d-%d"%[location,difficulty]
	if fortress: return "frost-v2-"+str(difficulty)
	return ("town-" if town else ("frost-" if winter else ""))+"1-"+str(difficulty)

func unlocked():
	if test_account or (sandbox_mode and not testing): return 5
	var best=0
	for value in records.values(): best=maxi(best,value)
	return mini(5,1+floori(best/5.0))

func add_run_damage(before,after):
	run_damage+=maxf(0.,before-maxf(0.,after))

func start_nuke_cutscene():
	clear_zombies()
	interact=null
	change("cutscene")
	nuke_cutscene.start(self)

func finish_nuke_cutscene():
	nuke_cutscene.stop(self)
	if coop.playing:
		coop.close_party("TITAN-Atomrakete gestartet  ·  +100 % Bonus!")
	else:
		end_run()

func end_run():
	if state not in ["fight","pause","cutscene"]: return
	nuke_cutscene.stop(self)
	settle_run()
	save()
	change("dead")

func settle_run():
	career.settle(cleared,kills,head_kills,boss_kills)
	var exfil_marks=0
	var unlocks=[]
	if exfil.nuke_won:
		exfil_marks=maxi(10,career.reward)
		career.balance+=exfil_marks
		career.reward+=exfil_marks
		for wid in run_weapon_xp.keys():
			var extra_xp=int(run_weapon_xp[wid])
			if extra_xp>0: award_weapon_xp(wid,extra_xp)
		var had_titan=career.has_titan_badge()
		if not sandbox_mode or testing:
			career.titan_clears+=1
		unlocks.append({"kind":"badge","title":"TITAN-Abschluss-Abzeichen","detail":"Erster Atomraketen-Sieg (+100 % Bonus)" if not had_titan else "Atomraketen-Exfil #%d (+100 %% Bonus)"%career.titan_clears})
	elif exfil.won:
		exfil_marks=maxi(5,ceili(float(career.reward)*0.50))
		career.balance+=exfil_marks
		career.reward+=exfil_marks
		for wid in run_weapon_xp.keys():
			var extra_xp=ceili(float(run_weapon_xp[wid])*0.50)
			if extra_xp>0: award_weapon_xp(wid,extra_xp)
	var weapons_progress=[]
	for wid in run_weapon_xp:
		var gained=int(run_weapon_xp[wid])
		if gained<=0: continue
		var start_xp=int(run_weapon_start.get(wid,0))
		var end_xp=int(weapon_xp.get(wid,start_xp+gained))
		var prog=Arsenal.xp_progress(end_xp)
		weapons_progress.append({
			"id":wid,
			"name":R.NAMES[wid],
			"gained":gained,
			"start_xp":start_xp,
			"end_xp":end_xp,
			"old_level":Arsenal.level_for_xp(start_xp),
			"new_level":prog.level,
			"cur":prog.cur,
			"need":prog.need,
			"maxed":prog.maxed
		})
	weapons_progress.sort_custom(func(a,b): return a.gained>b.gained if a.gained!=b.gained else a.id<b.id)
	var now_unlocked=unlocked()
	for i in range(run_unlocked_before,now_unlocked):
		unlocks.append({"kind":"starter","title":R.NAMES[i],"detail":"Neue Startpistole freigeschaltet"})
	for camo_name in career.news:
		unlocks.append({"kind":"camo","title":camo_name,"detail":"Karriere-Tarnung freigeschaltet"})
	for cu in run_camo_unlocks:
		unlocks.append({"kind":"camo","title":cu.camo,"detail":cu.detail})
	for ct in career.completed_tasks:
		unlocks.append({"kind":"task","title":ct.name,"detail":"%s · +%d Marken"%[ct.period,ct.reward]})
	for u in run_weapon_unlocks:
		unlocks.append({"kind":"attachment","title":u.label,"detail":"%s · Level %d"%[u.weapon,u.level]})
	var is_coop=coop.playing or coop.last_result or not coop.last_summary.is_empty()
	run_summary={
		"location":LOCATIONS[location],
		"difficulty":["Leicht","Normal","Schwer"][difficulty],
		"coop":is_coop,
		"cleared":cleared,
		"high_before":high,
		"record":maxi(high,cleared),
		"new_record":cleared>high and cleared>0,
		"kills":kills,
		"head_kills":head_kills,
		"boss_kills":boss_kills,
		"damage":roundi(run_damage),
		"revives":run_revives,
		"assists":int(coop.last_summary.get("assists",coop.assists)) if is_coop else 0,
		"marks_total":career.reward,
		"marks_rounds":2*cleared,
		"marks_kills":floori(kills/10.),
		"marks_tasks":career.extra,
		"marks_exfil":exfil_marks,
		"exfil":exfil.won,
		"nuke_exfil":exfil.nuke_won,
		"titan_badge":career.has_titan_badge(),
		"titan_clears":career.titan_clears,
		"balance_after":career.balance,
		"weapons":weapons_progress,
		"unlocks":unlocks,
		"team":coop.last_summary.get("members",[]) if is_coop else []
	}

func clear_zombies():
	remains.reset()
	spawn_list=[]
	if yard and yard.arrivals:
		for h in yard.arrivals.hatches:
			if h.alarm!=null: yard.arrivals.close(h)
	for z in enemies:
		Flux.extinguish(z)
		if is_instance_valid(z.node): z.node.queue_free()
	enemies.clear()

func toggle_sandbox():
	if coop.playing: return
	sandbox_mode=not sandbox_mode
	if sandbox_mode and state in ["fight","pause"]:
		money=999999
		clear_zombies()
		feedback="TESTMODUS AN  ·  ∞ Geld, keine Zombies"
		info_time=2.6
	elif not sandbox_mode and state in ["fight","pause"]:
		feedback="TESTMODUS AUS  ·  Welle startet"
		info_time=2.4
		if enemies.is_empty() and spawn_list.is_empty():
			var plan=R.wave(maxi(1,wave),difficulty,game_seed)
			boss=plan.boss; scale_hp=plan.scale; spawn_list=plan.queue
			yard.arrivals.next_warning=yard.arrivals.clock+0.8
	save()
	hud.queue_redraw()

func start(seed_value=0):
	coop.last_result=false
	coop.last_summary={}
	view_model.visible=true
	career.begin_run()
	head_kills=0
	boss_kills=0
	run_damage=0.0
	run_revives=0
	run_weapon_start.clear()
	run_weapon_xp.clear()
	run_weapon_unlocks.clear()
	run_camo_unlocks.clear()
	run_unlocked_before=unlocked()
	run_summary={}
	buffs=R.buff_ranks(0,0)
	augments=Aug.new()
	powerups.reset_run()
	exfil.reset_run(self)
	contracts.reset_run()
	draft_rerolls=career.max_rerolls()
	draft_bonus=0
	qualities=[0,0,0]
	flux_wait=0.
	cherry_cooldown=0.
	pop_wait=0.
	editor_rig.visible=false
	weapon_toast=""
	weapon_toast_time=0.0
	new_map(seed_value if seed_value else randi_range(1,999999))
	yard.mystery.loadouts=weapon_loadouts
	yard.mystery.set_beacon_visible(true)
	wave=0; cleared=0; kills=0
	money=999999 if (sandbox_mode and not testing) else 500+50*career.ranks[career.START_MONEY]
	max_hp=100+5*career.ranks[career.START_HP]
	hp=max_hp
	high=records.get(key_id(),0)
	perks=[]; perk_tiers={}; self_revives=0; pulse_charges=1; armor=0.0; armor_tier=0
	overclock_index=(element+1)%R.ELEMENTS.size()
	levels=[]; levels.resize(24); levels.fill(0)
	fire_time=0; reload_time=0; hit_time=0; hit_kill=false; safe=0; hurt_time=0; hurt_flash=0.; kick=0; knife_time=0
	hunt_wave=false
	starter=clampi(starter,0,unlocked()-1)
	weapons=[loaded(starter)]; slot=0
	equip()
	save()
	if not coop.playing: next_wave()

func next_wave():
	wave+=1
	buffs=R.buff_ranks(wave,game_seed)
	augments.on_wave(self)
	powerups.on_wave()
	if sandbox_mode and not testing:
		boss=""; scale_hp=1.0
		spawn_list=[]
		banner="TESTMODUS  ·  ∞ GELD"
		title_time=2.1
		change("fight")
		audio.play_sfx("start")
		return
	var plan=R.wave(wave,difficulty,game_seed)
	if coop.playing: coop.scale_wave(plan)
	boss=plan.boss; scale_hp=plan.scale
	hunt_wave=bool(plan.get("hunt",false))
	spawn_list=plan.queue
	yard.arrivals.next_warning=yard.arrivals.clock+(0.55 if wave==1 else (0.15 if testing else 2.6))
	banner="RUNDE  %02d"%wave
	if boss!="": banner+="    /    "+boss.to_upper()
	elif hunt_wave: banner+="    /    HETZJAGD"
	title_time=2.6 if hunt_wave else 2.1
	exfil.on_wave(self)
	contracts.on_wave(self)
	change("fight")
	audio.play_sfx("hunt" if hunt_wave else "start",1.0,1.0 if hunt_wave or wave==1 else 0.65)

func finish_wave():
	pings.clear()
	exfil.clear(self)
	contracts.clear()
	for h in yard.arrivals.hatches:
		if h.alarm!=null: yard.arrivals.close(h)
	cleared=wave
	var was_hunt=hunt_wave
	if was_hunt and not sandbox_mode:
		powerups.collect(self,powerups.MAX_AMMO,coop.me)
	if not sandbox_mode:
		records[key_id()]=maxi(records.get(key_id(),0),cleared)
	save()
	draft_bonus=15 if was_hunt else 0
	roll_cards(wave,draft_bonus)
	change("draft")
	audio.play_sfx("draft_open")

func reroll_draft() -> bool:
	if state!="draft" or draft_rerolls<=0: return false
	if coop.playing and coop.selected: return false
	draft_rerolls-=1
	roll_cards(wave,draft_bonus)
	audio.play_sfx("draft_reroll")
	hud.queue_redraw()
	return true

func roll_cards(completed,bonus=0):
	qualities=Aug.draft(completed,bonus)
	picks=R.offer(levels,augments,qualities,augments.previous)
	augments.previous=picks.duplicate()

func choice(index):
	if index<0 or index>2: return
	if state=="draft":
		apply_card(picks[index],qualities[index])
		audio.play_sfx("draft_pick")
		if coop.playing: coop.picked()
		else: next_wave()

func apply_card(id,tier=Aug.COMMON):
	return augments.grant(self,id,tier)

func loaded(id,quality=Aug.COMMON):
	var g=R.gun(id,weapon_loadout(id),quality)
	g.camo=weapon_camo(id)
	g.mods.dmg_mul*=career.damage_multiplier(g.group)
	fill_gun(g)
	g.reserve=capacity(g)
	return g

func mag(g): return R.magazine_size(g,levels[5])
func side_mag(g,left=false):
	var total=mag(g)
	if not g.akimbo: return total
	var r=total>>1
	return (total-r) if left else r
func capacity(g): return R.reserve_size(g,levels[10],career.ranks[career.RESERVE])
func gun(): return weapons[slot]

func fill_gun(g):
	var total=mag(g)
	g.ammo=total
	if g.akimbo:
		g.ammo_r=total>>1
		g.ammo_l=total-g.ammo_r
		g.cycle_r=false
		g.cycle_l=false

func sync_akimbo_ammo(g):
	if not g.akimbo: return
	if g.ammo_r+g.ammo_l==g.ammo: return
	g.ammo_r=mini(side_mag(g,false),ceili(g.ammo*.5))
	g.ammo_l=clampi(g.ammo-g.ammo_r,0,side_mag(g,true))
	g.ammo=g.ammo_r+g.ammo_l

func clear_dual_reload():
	for h in 2:
		dual_rel_delay[h]=0.
		dual_rel_time[h]=0.
		dual_rel_total[h]=0.
		dual_rel_from[h]=0.
		dual_rel_empty[h]=false
		dual_rel_done[h]=false

func hand_reloading(h):
	return dual_rel_time[h]>0. or dual_rel_delay[h]>0.

func hand_progress(h):
	if dual_rel_delay[h]>0. or dual_rel_time[h]<=0.: return 0.
	return clampf(1.-(1.-dual_rel_from[h])*dual_rel_time[h]/maxf(dual_rel_total[h],.001),0.,1.)

func perk_tier(id) -> int:
	return int(perk_tiers.get(id,1 if id in perks else 0))

func is_high_voltage() -> bool:
	return town and yard!=null and yard.bunker.high_voltage

func forge_cap() -> int:
	return R.NORMAL_FORGE_MAX if town else R.FORGE_MAX

func max_weapon_slots() -> int:
	return 3 if perk_tier(0)>=3 else 2

func max_pulse_charges() -> int:
	return 2 if perk_tier(2)>=3 else 1

func next_overclock_element(primary_el,current_el) -> int:
	var nxt=(current_el+1)%R.ELEMENTS.size()
	if nxt==primary_el: nxt=(nxt+1)%R.ELEMENTS.size()
	return nxt

func equip():
	weapon_motion.inspect_time=0.
	coop.sync_gear()
	bench_index=gun().infusion if gun().level>0 else element
	var g_el2=int(gun().get("infusion2",-1))
	if gun().level>=R.NORMAL_FORGE_MAX and g_el2>=0 and g_el2!=gun().infusion:
		overclock_index=g_el2
	elif overclock_index==bench_index:
		overclock_index=(bench_index+1)%R.ELEMENTS.size()
	aimlight.light_color=Color(R.TINT[bench_index]).lerp(Color(R.TINT[g_el2]),0.45) if (gun().level>0 and g_el2>=0 and g_el2!=gun().infusion) else Color(R.TINT[bench_index] if gun().level>0 else "ffb455")
	refresh_prices()
	clear_guns()
	knife_out=false
	blade_switch=0.
	shot_left=false
	next_left=false
	other_age=1.
	right_age=1.
	left_age=1.
	clear_dual_reload()
	sync_akimbo_ammo(gun())
	build_held_model()
	aim_fraction=0
	kick=0
	shot_age=1.0
	reload_time=0
	var qt=perk_tier(0)
	fire_time=(0.06 if qt>=2 else .10-.01*career.perk(0)) if 0 in perks else .28
	dual_fire=[fire_time,fire_time]
	if coop.playing: coop.action("equip")
	position_gun()

func build_held_model():
	reload_rig=null
	var fabric=coop.Avatar.Style.dye(coop.outfit,1)
	var design=coop.Avatar.Style.pattern(coop.outfit,1)
	var parts=Actor.weapon(yard,view_model,gun(),fabric,high_detail,design)
	held=parts[0]; flash=parts[1]
	if gun().akimbo:
		left_rig=Node3D.new()
		view_model.add_child(left_rig)
		left_rig.scale.x=-1.
		left_parts=Actor.weapon(yard,left_rig,gun(),fabric,high_detail,design)
		# Undo the reflection on slide lettering only.
		for label in left_parts[2].get_children():
			if label is Label3D: label.scale.x=-1.
		zoom=false
	bolt=parts[2]; pump=parts[3]; magazine=parts[4]; sight_height=parts[5]
	if not gun().akimbo and not Pistol.supported(gun()):
		reload_rig=ReloadRig.new(held,gun())

func set_graphics_detail(high):
	if high_detail==high: return
	high_detail=high
	yard.set_detail(high)
	if held and not weapons.is_empty():
		# Rebuild only the meshes. Preserve reload progress, shot timers,
		# chamber state and both independent Akimbo magazines while paused.
		clear_guns(false)
		build_held_model()
		position_gun()

func position_gun():
	var melee=knife_time>0
	var t=1.0-knife_time/knife_duration if melee else -1.0
	# Hide the swap below the screen edge. Quick strikes keep their original hit window.
	var draw=1.-blade_switch if knife_out else blade_switch
	if melee and not knife_out:
		draw=smoothstep(.0,.20,t)*(1.-smoothstep(.74,1.,t))
	var lower=1.-absf(2.*draw-1.)
	view_model.position.y=-view_model.scale.y*.64*lower
	view_model.rotation.x=-.26*lower
	blade.visible=draw>=.5
	held.visible=not blade.visible
	if left_rig: left_rig.visible=held.visible
	if blade.visible:
		blade.pose(t,knife_side,knife_stab,bob,slide_blend)
		blade.position.y=-.018*weapon_motion.rise-.022*weapon_motion.compression
		blade.position.z=contact_time*0.66
		aimlight.light_energy=0
		aimlight.visible=false
		return
	var g=gun()
	if g.akimbo:
		sync_akimbo_ammo(g)
		magazine.set_feed(g.mag_set&1,g.ammo_r>0)
		left_parts[4].set_feed((g.mag_set>>1)&1,g.ammo_l>0)
		pose_pistol(g,1.,right_age,held,flash)
		pose_pistol(g,-1.,left_age,left_parts[0],left_parts[1])
		aimlight.light_energy=kick*1.5
		aimlight.visible=aimlight.light_energy>0.005
		return
	magazine.set_feed(g.mag_set&1,g.ammo>0)
	var ads=smoothstep(0,1,aim_fraction)
	var glass_node=held.get_node_or_null("Action/Glass" if g.style in ["m249","pkm"] else "Glass")
	if glass_node and g.mods.has_scope:
		glass_node.mesh.material.set_shader_parameter("aiming",smoothstep(.88,1.,ads))
	var hip=Actor.Guns.hip_position(g)
	var ads_z=-0.249 if g.mods.has_scope else (-0.275 if g.atts.optic==3 else (-0.289 if g.atts.optic>0 else (-0.345 if g.group==0 else -0.305)))
	held.position=hip.lerp(Vector3(0,-sight_height,ads_z),ads)
	var lean=muzzle_sway*(1-ads)
	held.rotation=Vector3((1-ads)*0.048,lean+(1-ads)*(.254 if g.group==0 else .222),lean*.4-(1-ads)*.084)
	if reload_rig and reload_time<=0: reload_rig.reset()
	bolt.position.z=kick*(0.045 if g.group==0 else 0.063)
	var cycle=shot_age/minf(0.42,R.shot_delay(g,levels[8])/augments.fire_rate())
	pump.position.z=ReloadRig.pump_travel(g.style,cycle)
	magazine.position=Vector3.ZERO
	if Pistol.supported(g):
		var progress=reload_progress()
		var raise=Pistol.lift(progress)
		var locked=reload_empty if reload_time>0 else (g.ammo==0 or g.needs_cycle)
		Pistol.pose(held,magazine,bolt,progress,locked,g.atts.magazine,kick,false,reload_time>0 and reload_count==0)
		var sweep=sin(PI*smoothstep(.18,.68,progress))
		held.position+=Vector3(-.026+.014*sweep,.13+.036*sweep,-.048-.022*sweep)*raise
		if locked: held.position+=Vector3(-.023,-.012,-.066)*ReloadRig.window(progress,.69,.8,.90,1.)
		var profile=R.ReloadPlan.PROFILES[g.style]
		held.rotation+=Vector3(.14+.053*sweep,profile[3]+.085*sweep,profile[2]-.064*sweep)*raise
		held.position.y+=.007*sin(PI*smoothstep(.66,.73,progress))
	elif reload_time>0:
		var progress=reload_progress()
		reload_rig.view(held,progress,reload_count==0)
		reload_rig.pose(progress,reload_empty,reload_count)
	var ease=inspect_station*(1.-ads) if reload_time<=0 else 0.
	held.position+=Vector3(.061,-.092,0)*ease
	held.rotation.x-=.223*ease
	weapon_motion.pose(held,g,ads,shot_age,bob,1.,reload_time>0)
	if reload_rig: reload_rig.align_arms(held,kick)
	elif Pistol.supported(g):
		Pistol.align_wrist(held)
		Pistol.align_wrist(held,true)
	flash.visible=shot_age<.29
	if flash.visible:
		var plume=flash.get_node("Plume")
		plume.mesh.material.set_shader_parameter("age",shot_age)
		if g.level>0:
			# Keep the elemental flash below the sight line even with a scope.
			plume.scale=Vector3.ONE*lerpf(1.,.36,ads)
	aimlight.light_energy=kick*1.5
	aimlight.visible=aimlight.light_energy>0.005

func pose_pistol(g,side,age,model,flare):
	# A mirrored parent handles handedness. Keep each slide, reload and flash independent.
	var h=1 if side<0 else 0
	var recoil=maxf(0.,1.-age*10.)*g.mods.recoil_mul
	var lower=inspect_station*.08
	model.position=Vector3(.208+side*muzzle_sway*.35,-.137-lower,-.39)
	model.rotation=Vector3(.046,.28+side*muzzle_sway,-.12)
	var ammo_h=g.ammo_l if h==1 else g.ammo_r
	var cycle_h=g.cycle_l if h==1 else g.cycle_r
	var phase=hand_progress(h)
	var other=hand_progress(1-h)
	var active_rel=dual_rel_time[h]>0. and dual_rel_delay[h]<=0.
	var locked=dual_rel_empty[h] if active_rel else (ammo_h==0 or cycle_h)
	ReloadRig.dual_hand(model,phase,other,g.style=="revolver",locked,recoil)
	weapon_motion.pose(model,g,0.,age,bob,side,active_rel)
	Pistol.align_wrist(model,true)
	flare.visible=age<.29
	if flare.visible: flare.get_node("Plume").mesh.material.set_shader_parameter("age",age)

func hint(msg,dur=2.4):
	feedback=msg; info_time=dur

func cost(st):
	if st.kind=="mystery" and st.box.phase==st.box.READY: return 0
	if st.kind=="bench":
		var g=gun()
		var cap=forge_cap()
		return R.REINFUSE_PRICE if g.level>=cap and bench_index!=g.infusion else R.forge_price(g.level)
	if st.kind=="overclock":
		var g=gun()
		if g.level<R.NORMAL_FORGE_MAX: return 0
		if g.level>=R.FORGE_MAX:
			return R.OVERCLOCK_REINFUSE_PRICE if overclock_index!=int(g.get("infusion2",-1)) and overclock_index!=g.infusion else 0
		return R.overclock_price(g.level)
	if st.kind=="armor":
		if armor_tier<3: return R.ARMOR_PRICES[armor_tier+1]
		return R.ARMOR_REFILL_PRICE if armor<float(R.ARMOR_MAX[armor_tier])-.1 else 0
	if st.kind=="rarity":
		var q=int(gun().quality)
		return Aug.RARITY_UPGRADE_PRICES[q] if q<Aug.MASTERWORK else 0
	if st.kind in ["fuse","bunker_gen","rocket_launch"]: return 0
	if st.kind=="perk":
		if st.id in perks:
			var t=perk_tier(st.id)
			return R.PERK_UPGRADE_PRICES[t] if (is_high_voltage() and t<3) else 0
		return st.price
	if st.kind=="ammo": return 200 if gun().group==0 else 400
	if st.kind=="gun":
		for g in weapons:
			if g.id==st.id: return 200
	return st.price

# Prices are part of the machines and signs. A failed payment only clicks.
func refresh_prices():
	if not yard: return
	var cap=forge_cap()
	for st in yard.stations:
		match st.kind:
			"bench":
				st.machine.refresh(yard.power,gun(),bench_index,controls,cap)
			"gun":
				var tag="MUNITION" if cost(st)==200 else R.NAMES[st.id].to_upper()
				st.label.text=tag+"   /   "+str(cost(st))+" P"
			"ammo":
				st.label.pixel_size=.00425
				st.label.text="MUNITION   /   "+str(cost(st))+" P"
	if town and yard.bunker.root:
		yard.bunker.sync_machines(armor_tier,armor)
		if yard.bunker.lab_ctl:
			yard.bunker.lab_ctl.refresh_preview(gun(),overclock_index,is_high_voltage())

func acquire_weapon(id,quality=Aug.COMMON):
	var purchased=loaded(id,quality)
	if weapons.size()<max_weapon_slots():
		slot=weapons.size()
		weapons.append(purchased)
	else: weapons[slot]=purchased
	equip()

func activate_power(st):
	yard.power=true
	yard.refresh_machines(perks,perk_tiers,is_high_voltage())
	if winter: yard.lift_grilles(last_room)
	st.label.text="NETZ AKTIV"

func receive_perk(st,tier=0):
	var cur=perk_tier(st.id)
	var next_t=tier if tier>0 else (cur+1 if st.id in perks else 1)
	next_t=clampi(next_t,1,3)
	if st.id in perks and next_t<=cur: return
	if not st.id in perks:
		perks.append(st.id)
	perk_tiers[st.id]=next_t
	match st.id:
		2:
			if next_t>=3: pulse_charges=2; pulse_cooldown=0.0
		4:
			if next_t==1: max_hp+=65+8*career.perk(4)
			elif next_t==2: max_hp+=50
			elif next_t==3: max_hp+=60
			hp=max_hp
		5:
			self_revives=2 if next_t>=3 else maxi(self_revives,1)
		6:
			coop.sync_gear()
	st.machine.dispense(next_t,is_high_voltage())
	yard.refresh_machines(perks,perk_tiers,is_high_voltage())
	refresh_prices()

func collect_bunker_fuse(index:int) -> bool:
	if not town or not yard.bunker.pickup_fuse(index): return false
	audio.play_sfx("fuse",1.0,0.92)
	var found=yard.bunker.fuses_found_count()
	hint("SICHERUNG GEFUNDEN  ·  %d / 3"%found,3.0)
	refresh_prices()
	return true

func activate_bunker_generator() -> bool:
	if not town: return false
	var res=yard.bunker.install_fuses_at_generator()
	if res.added<=0: return false
	if res.get("turned_on",false):
		yard.refresh_machines(perks,perk_tiers,true)
		audio.play_sfx("generator")
		hint("HOCHSPANNUNG AKTIV  ·  OVERCLOCK & PERKS II–III FREI",4.2)
	else:
		audio.play_sfx("fuse",1.12,0.95)
		hint("SICHERUNGEN EINGESETZT  ·  %d / 3"%res.installed,2.8)
	refresh_prices()
	return true

func use():
	if coop.playing and (coop.purchase!=-1 or coop.rescue_target(coop.me)!=0): return
	if interact==null: return
	var st=interact
	var k=st.kind
	var price=cost(st)
	info_time=0
	if k=="fuse":
		if coop.playing and not coop.host:
			coop.send(1,["bunker_fuse",st.id])
		else:
			if collect_bunker_fuse(st.id) and coop.playing and coop.host:
				coop.broadcast(["bunker_fuse",st.id])
		return
	if k=="rocket_launch":
		exfil.interact_nuke(self)
		return
	if k=="bunker_gen":
		if yard.bunker.fuses_carried()<=0:
			audio.play_sfx("ui_deny")
			return
		if coop.playing and not coop.host:
			coop.send(1,["bunker_gen"])
		else:
			if activate_bunker_generator() and coop.playing and coop.host:
				coop.broadcast(["bunker_gen",yard.bunker.fuses_installed,yard.bunker.high_voltage])
		return
	if k in ["bench","perk"] and not yard.power:
		audio.play_sfx("ui_deny")
		return
	if k=="overclock":
		if not is_high_voltage() or gun().level<R.NORMAL_FORGE_MAX or price<=0:
			audio.play_sfx("ui_deny")
			return
	if k in ["armor","rarity"] and price<=0:
		audio.play_sfx("ui_deny")
		return
	if k=="perk":
		if st.id in perks:
			var cur_t=perk_tier(st.id)
			if not is_high_voltage() or cur_t>=3:
				audio.play_sfx("ui_deny")
				return
		elif perks.size()>=4:
			audio.play_sfx("ui_deny")
			return
	if money<price:
		audio.play_sfx("ui_deny")
		return
	if coop.playing and coop.shared_purchase(st):
		coop.buy(st)
		return
	match k:
		"exfil":
			exfil.interact(self)
			return
		"door":
			yard.unlock(st)
			yard.repath(yard.room(body.position))
			interact=null
		"power":
			if yard.power: return
			activate_power(st)
		"ammo":
			if gun().reserve>=capacity(gun()): audio.play_sfx("ui_deny"); return
			gun().reserve=capacity(gun())
		"perk": receive_perk(st)
		"armor":
			if armor_tier<3:
				armor_tier+=1
				armor=float(R.ARMOR_MAX[armor_tier])
				hint("PANZERUNG %s AKTIV"%["","I","II","III"][armor_tier],2.6)
			else:
				armor=float(R.ARMOR_MAX[armor_tier])
				hint("PANZERPLATTEN AUFGEFÜLLT",2.0)
			if yard.bunker.armory_ctl: yard.bunker.armory_ctl.flash_armor()
		"rarity":
			var rw=gun()
			if rw.quality>=Aug.MASTERWORK: return
			rw.quality+=1
			coop.sync_gear()
			if yard.bunker.armory_ctl: yard.bunker.armory_ctl.flash_workbench(Aug.COLORS[rw.quality])
			hint("WAFFE AUFGEWERTET  ·  "+Aug.NAMES[rw.quality].to_upper(),2.6)
		"overclock":
			var oc_gun=gun()
			var was_max=oc_gun.level>=R.FORGE_MAX
			if overclock_index==oc_gun.infusion:
				overclock_index=next_overclock_element(oc_gun.infusion,overclock_index)
			if not R.overclock(oc_gun,overclock_index): return
			if not was_max:
				fill_gun(oc_gun)
				oc_gun.reserve=capacity(oc_gun)
			if yard.bunker.lab_ctl:
				yard.bunker.lab_ctl.strike(R.TINT[oc_gun.infusion],R.TINT[oc_gun.infusion2])
			equip()
		"bench":
			var current=gun()
			var cap=forge_cap()
			var was_full=current.level>=cap
			if not R.forge(current,bench_index,cap): return
			st.machine.strike()
			if not was_full:
				fill_gun(current)
				current.reserve=capacity(current)
			equip()
		"gun":
			if price==200:
				for g in weapons:
					if g.id==st.id:
						if g.reserve>=capacity(g): audio.play_sfx("ui_deny"); return
						g.reserve=capacity(g)
			else:
				acquire_weapon(st.id,Aug.wall_quality(game_seed,st.id))
		"mystery":
			if st.box.phase==st.box.READY:
				acquire_weapon(st.box.offer,st.box.quality)
				st.box.close()
			elif not st.box.start(weapons,yard.stations,controls.label("use"),wave): return

	money-=price
	refresh_prices()
	audio.play_purchase(st,price)

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and coop.playing: coop.leave()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="fight" and not testing:
		previous=state
		change("pause")

func open_controls():
	controls_from=state
	controls.capture=""
	controls.note=""
	change("controls")

func close_controls():
	if controls_from=="pause": refresh_prices()
	hud.drag=""
	controls.capture=""
	save()
	change(controls_from)

func action_pressed(action):
	if state!="fight" or (coop.playing and not coop.alive(coop.me)): return
	if action in ["fire","aim","reload","strike","blade","swap","first","second","slide","slide2","dash","use","map"]:
		weapon_motion.inspect_time=0.
	match action:
		"ping": pings.request(self)
		"inspect":
			if not knife_out and knife_time<=0 and reload_time<=0 and not zoom and slide_time<=0 and dash_time<=0 and not sprinting:
				weapon_motion.toggle()
		"reload": reload_weapon()
		"use": use()
		"strike": begin_knife()
		"blade": toggle_blade()
		"slide","slide2": slide_request=0.16
		"jump": jump_request=0.14
		"dash": dash_request=dash_cooldown<=0
		"pulse": pulse_request=(pulse_charges>0 or pulse_cooldown<=0) if max_pulse_charges()>1 else pulse_cooldown<=0
		"first","second":
			if knife_time<=0:
				var chosen=0
				if action=="second":
					chosen=2 if (weapons.size()==3 and slot==1 and not knife_out) else mini(1,weapons.size()-1)
				if knife_out or slot!=chosen:
					slot=chosen
					equip()
		"swap": swap()
		"mod":
			if interact!=null:
				if interact.kind=="bench" and yard.power:
					bench_index=(bench_index+1)%R.ELEMENTS.size()
					refresh_prices()
					info_time=0
				elif interact.kind=="overclock" and is_high_voltage():
					overclock_index=next_overclock_element(gun().infusion,overclock_index)
					refresh_prices()
					info_time=0
				elif interact.kind=="armor" and armor_tier>0 and armor_tier<3 and armor<float(R.ARMOR_MAX[armor_tier])-.1:
					if money<R.ARMOR_REFILL_PRICE:
						audio.play_sfx("ui_deny")
					else:
						money-=R.ARMOR_REFILL_PRICE
						armor=float(R.ARMOR_MAX[armor_tier])
						if yard.bunker.armory_ctl: yard.bunker.armory_ctl.flash_armor()
						audio.play_sfx("armor",1.0,0.95)
						hint("PANZERPLATTEN AUFGEFÜLLT",2.0)
						refresh_prices()

func _nav_buttons(e):
	if hud.buttons.is_empty(): return false
	var idx=clampi(pad_index,0,hud.buttons.size()-1)
	match e.keycode:
		KEY_UP,KEY_DOWN,KEY_TAB:
			var backwards=e.keycode==KEY_UP or (e.keycode==KEY_TAB and e.shift_pressed)
			if pad_index<0: idx=0 if backwards else -1
			pad_index=posmod(idx+(-1 if backwards else 1),hud.buttons.size())
			return true
		KEY_ENTER,KEY_KP_ENTER:
			hud.click(hud.buttons[idx][0].get_center())
			return true
	return false

func _input(e):
	var active=state=="fight"
	var key=e is InputEventKey and e.pressed and not e.echo
	var mouse=e is InputEventMouseButton and e.pressed
	var mp=hud.ui_pos(e.position) if (e is InputEventMouseButton or e is InputEventMouseMotion) else Vector2.ZERO
	if e is InputEventMouseMotion: pad_index=-1
	if state=="assets" and yard:
		if mouse and e.button_index==MOUSE_BUTTON_LEFT and yard.show_pause_bar:
			hud.click(mp)
			return
		var res=yard.handle_input(e,0.0021*controls.look_scale(false))
		if res=="toggle_pause":
			Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if yard.show_pause_bar else (Input.MOUSE_MODE_CAPTURED if not testing else Input.MOUSE_MODE_VISIBLE)
			hud.queue_redraw()
		elif res=="teleport":
			yard.sync_camera(body,cam)
			hud.queue_redraw()
		elif res=="redraw":
			hud.queue_redraw()
		elif res=="close":
			close_asset_world()
		return
	if state=="lobby":
		if coop.preview:
			if key and e.keycode==KEY_ESCAPE: coop.close_outfit()
			elif key and e.keycode in [KEY_LEFT,KEY_RIGHT]:
				coop.preview.yaw+=(0.35 if e.keycode==KEY_RIGHT else -0.35)
				coop.preview.refresh()
			elif key and _nav_buttons(e): return
			elif not coop.preview.handle(e,hud.ui_offset) and mouse and e.button_index==MOUSE_BUTTON_LEFT: hud.click(mp)
			return
		var focused=get_viewport().gui_get_focus_owner()
		var typing=coop.phase=="setup" and focused in coop.input_fields
		if typing:
			if key and e.keycode==KEY_ESCAPE:
				focused.release_focus()
				get_viewport().set_input_as_handled()
			elif key and e.keycode in [KEY_ENTER,KEY_KP_ENTER]:
				var fi=coop.input_fields.find(focused)
				if fi>=0 and fi<coop.input_fields.size()-1:
					coop.input_fields[fi+1].grab_focus()
				else:
					focused.release_focus()
					coop.connect_party(coop.input_fields[1].text.strip_edges()=="")
				get_viewport().set_input_as_handled()
			elif mouse and e.button_index==MOUSE_BUTTON_LEFT:
				var hit_field=false
				for f in coop.input_fields:
					if f.visible and f.get_global_rect().has_point(e.position): hit_field=true
				if not hit_field:
					focused.release_focus()
					hud.click(mp)
			return
		if key and e.keycode==KEY_ESCAPE: coop.leave()
		elif key and coop.phase=="room" and e.keycode in [KEY_LEFT,KEY_RIGHT] and not hud.buttons.is_empty():
			var idx=clampi(pad_index,0,hud.buttons.size()-1)
			var act=hud.buttons[idx][1]
			if act is String and act in ["net/map","net/skill","net/time"]:
				hud.click(hud.buttons[idx][0].get_center())
				pad_index=idx
		elif key and _nav_buttons(e): return
		elif mouse and e.button_index==MOUSE_BUTTON_LEFT: hud.click(mp)
		elif mouse and coop.phase=="room" and e.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			for item in hud.buttons:
				if item[0].has_point(mp) and item[1] is String and item[1] in ["net/map","net/skill","net/time"]:
					hud.click(mp)
					break
		return
	if state in ["waiting","loading","reconnect"]:
		if key and e.keycode==KEY_ESCAPE: coop.leave()
		return
	if active and coop.playing and not coop.alive(coop.me):
		if key and e.keycode==KEY_ESCAPE:
			previous="fight"
			change("pause")
		elif key and e.keycode==KEY_SPACE: coop.cycle_view()
		return
	if state=="controls":
		if controls.capture!="":
			if (key and e.keycode==KEY_ESCAPE) or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
				controls.capture=""
				controls.note=""
			elif key or mouse:
				controls.bind(controls.capture,e.keycode if key else -e.button_index)
				save()
			return
		if hud.drag!="":
			if e is InputEventMouseMotion:
				hud.move_slider(mp.x)
				return
			if e is InputEventMouseButton and not e.pressed:
				hud.drag=""
				save()
				return
		if key and e.keycode==KEY_ESCAPE:
			close_controls()
			return
		if key and e.keycode in [KEY_LEFT,KEY_RIGHT] and pad_index>=0 and pad_index<hud.buttons.size():
			var act=hud.buttons[pad_index][1]
			if act in ["window_size","render_scale"]:
				hud.click(hud.buttons[pad_index][0].get_center(),1 if e.keycode==KEY_RIGHT else -1)
				return
			if act is String and act.begins_with("drag"):
				var id=act.trim_prefix("drag")
				controls.adjust(id,controls.get(id)+(0.05 if e.keycode==KEY_RIGHT else -0.05))
				save()
				return
		if key and _nav_buttons(e): return
	if state=="editor":
		if e is InputEventMouseMotion and editor_drag:
			editor_yaw+=e.relative.x*0.01
			editor_pitch=clampf(editor_pitch+e.relative.y*0.008,-0.7,0.7)
			return
		if e is InputEventMouseButton:
			if not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
				editor_drag=false
				return
			if e.pressed:
				var box=Rect2(-hud.ui_offset.x+290.0,88.0,hud.vp_size.x-310.0,414.0)
				if e.button_index==MOUSE_BUTTON_WHEEL_UP and box.has_point(mp):
					editor_zoom=clampf(editor_zoom+0.08,0.68,1.5)
					return
				if e.button_index==MOUSE_BUTTON_WHEEL_DOWN and box.has_point(mp):
					editor_zoom=clampf(editor_zoom-0.08,0.68,1.5)
					return
				if e.button_index==MOUSE_BUTTON_LEFT:
					if not hud.click(mp) and box.has_point(mp):
						editor_drag=true
					return
		if key and e.keycode==KEY_ESCAPE:
			close_editor()
			return
		if key and e.keycode==KEY_R:
			editor_yaw=-0.12
			editor_pitch=0.05
			editor_zoom=1.0
			return
		if key and e.keycode in [KEY_LEFT,KEY_RIGHT] and not hud.buttons.is_empty():
			if pad_index<0:
				editor_weapon=posmod(editor_weapon+(1 if e.keycode==KEY_RIGHT else -1),R.NAMES.size())
				editor_group=R.gun(editor_weapon).group
				if editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(editor_weapon,editor_slot): editor_slot="optic"
				rebuild_editor_preview()
			else:
				pad_index=posmod(pad_index+(1 if e.keycode==KEY_RIGHT else -1),hud.buttons.size())
			return
		if key and _nav_buttons(e): return
		return
	if state in ["menu","career"] and not hud.buttons.is_empty():
		if mouse and e.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			hud.cycle(mp,1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
			return
		if key:
			var idx=clampi(pad_index,0,hud.buttons.size()-1)
			match e.keycode:
				KEY_UP,KEY_DOWN,KEY_TAB:
					var backwards=e.keycode==KEY_UP or (e.keycode==KEY_TAB and e.shift_pressed)
					if pad_index<0: idx=0 if backwards else -1
					pad_index=posmod(idx+(-1 if backwards else 1),hud.buttons.size())
					return
				KEY_LEFT,KEY_RIGHT:
					if state=="career":
						confirm_prestige=false
						career_tab=posmod(career_tab+(1 if e.keycode==KEY_RIGHT else -1),career.CATEGORIES.size())
						pad_index=career_tab
						hud.buttons.clear()
						return
					if pad_index<0: idx=1
					if hud.cycle(hud.buttons[idx][0].get_center(),1 if e.keycode==KEY_RIGHT else -1): pad_index=idx
					return
				KEY_ENTER,KEY_KP_ENTER:
					hud.click(hud.buttons[idx][0].get_center())
					return
	if state=="pause":
		var delta=0
		if mouse and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			delta=1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
		if key and e.keycode in [KEY_PAGEUP,KEY_PAGEDOWN]:
			delta=1 if e.keycode==KEY_PAGEDOWN else -1
		if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
			delta=1 if e.button_index==JOY_BUTTON_RIGHT_SHOULDER else -1
		if delta:
			hud.augment_page+=delta
			hud.queue_redraw()
			return
	if state in ["pause","help","dead"] and key and not hud.buttons.is_empty():
		if e.keycode in [KEY_LEFT,KEY_RIGHT]:
			var idx=clampi(pad_index,0,hud.buttons.size()-1)
			if pad_index<0: idx=0 if e.keycode==KEY_LEFT else -1
			pad_index=posmod(idx+(-1 if e.keycode==KEY_LEFT else 1),hud.buttons.size())
			return
		if e.keycode in [KEY_UP,KEY_DOWN,KEY_TAB]:
			_nav_buttons(e)
			return
		if e.keycode in [KEY_ENTER,KEY_KP_ENTER] and (pad_index>=0 or state!="dead"):
			_nav_buttons(e)
			return
	if e is InputEventJoypadButton and e.pressed:
		var b=e.button_index
		if not active and not hud.buttons.is_empty():
			if b in [JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT]:
				pad_index=posmod(pad_index+(1 if b in [JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT] else -1),hud.buttons.size())
				return
			if b==JOY_BUTTON_A:
				hud.click(hud.buttons[clampi(pad_index,0,hud.buttons.size()-1)][0].get_center())
				return
		if active and b!=JOY_BUTTON_START:
			var pad={JOY_BUTTON_DPAD_LEFT:"inspect",JOY_BUTTON_RIGHT_STICK:"dash",JOY_BUTTON_DPAD_UP:"pulse",JOY_BUTTON_LEFT_STICK:"jump",JOY_BUTTON_DPAD_DOWN:"blade",JOY_BUTTON_B:"slide",JOY_BUTTON_A:"use",JOY_BUTTON_X:"reload",JOY_BUTTON_Y:"swap",JOY_BUTTON_RIGHT_SHOULDER:"strike",JOY_BUTTON_DPAD_RIGHT:"mod"}
			if b==JOY_BUTTON_DPAD_RIGHT and (not interact or interact.kind not in ["bench","overclock","armor"]): action_pressed("ping")
			elif pad.has(b): action_pressed(pad[b])
		elif b in [JOY_BUTTON_START,JOY_BUTTON_B]:
			var ev=InputEventKey.new()
			ev.keycode=KEY_ESCAPE
			ev.pressed=true
			_input(ev)
		return
	if e is InputEventMouseMotion and active and not testing:
		var s=0.0021*controls.look_scale(zoom)
		muzzle_sway=clampf(muzzle_sway-e.relative.x*0.00015,-0.062,0.062)
		weapon_motion.pitch_lag=clampf(weapon_motion.pitch_lag+e.relative.y*.00013,-.041,.041)
		body.rotate_y(-e.relative.x*s)
		cam.rotation.x=clampf(cam.rotation.x-e.relative.y*s,-1.42,1.42)
	if mouse:
		if not active:
			if e.button_index==MOUSE_BUTTON_LEFT: hud.click(mp)
			return
		if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			swap()
			return
	if not key and not mouse: return
	var k=e.keycode if key else -e.button_index
	if k==KEY_F3:
		show_fps=not show_fps
		save()
		hud.queue_redraw()
		return
	if k==KEY_F4:
		toggle_sandbox()
		return
	if k==KEY_ESCAPE:
		if active: previous=state; change("pause")
		elif state=="pause": change(previous)
		elif state=="career":
			if confirm_prestige: confirm_prestige=false
			else: change(career_from)
		elif state in ["dead","help"]: menu()
		return
	if state=="draft":
		if k in [KEY_1,KEY_2,KEY_3]: choice(k-KEY_1)
		elif k==KEY_R: reroll_draft()
		return
	if state=="cutscene":
		if nuke_cutscene.elapsed>=0.8 and k in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE]:
			finish_nuke_cutscene()
		return
	if state=="menu" and k==KEY_ENTER: start(); return
	if state=="dead" and k==KEY_ENTER:
		if coop.last_result: coop.lobby()
		else: start()
		return
	var action=controls.keys.find_key(k)
	if action=="fullscreen":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif active: action_pressed(action)

func swap():
	if knife_time>0: return
	if knife_out: toggle_blade(); return
	if weapons.size()>=2: slot=(slot+1)%weapons.size(); equip()

func reload_duration(g):
	var pt=perk_tier(1)
	var perk_bonus=[0.0,0.42,0.68,0.95][clampi(pt,0,3)]+(0.06*career.perk(1) if 1 in perks else 0.)
	var speed=1.+levels[2]*.1+perk_bonus
	return R.ReloadPlan.duration(g,mini(g.reserve,mag(g)-g.ammo),speed)*augments.reload_factor(self,g.ammo==0)

func start_dual_hand(g,h,delay=0.):
	if hand_reloading(h): return false
	var ammo_h=g.ammo_l if h==1 else g.ammo_r
	var cycle_h=g.cycle_l if h==1 else g.cycle_r
	var cap=side_mag(g,h==1)
	if cycle_h and ammo_h>0:
		dual_rel_from[h]=.705
		dual_rel_total[h]=maxf(.36,g.reload*.61*(1.-.705))
		dual_rel_time[h]=dual_rel_total[h]
		dual_rel_delay[h]=delay
		dual_rel_empty[h]=true
		dual_rel_done[h]=true
		return true
	if ammo_h>=cap or g.reserve<=0: return false
	var pt=perk_tier(1)
	var perk_bonus=[0.0,0.42,0.68,0.95][clampi(pt,0,3)]+(0.06*career.perk(1) if 1 in perks else 0.)
	var speed=1.+levels[2]*.1+perk_bonus
	var bonus=maxf(.60,(1.-.04*floori(g.level/5.))/speed)
	var base_s=g.reload
	if ammo_h>0:
		base_s-=R.ReloadPlan.rack_allowance(g)
		base_s*=.94 if g.style=="revolver" else .84
	var single_s=base_s*g.mods.reload_mul*bonus*.61*augments.reload_factor(self,ammo_h==0)
	dual_rel_from[h]=0.
	dual_rel_total[h]=single_s
	dual_rel_time[h]=single_s
	dual_rel_delay[h]=delay
	dual_rel_empty[h]=ammo_h==0
	dual_rel_done[h]=false
	return true

func reload_weapon(hand=-1):
	weapon_motion.inspect_time=0.
	if knife_out or knife_time>0: return
	var g=gun()
	if g.akimbo:
		sync_akimbo_ammo(g)
		var was_idle=reload_time<=0.
		var missing=0
		var cap_total=0
		var started=false
		if hand in [0,1]:
			var side_c=side_mag(g,hand==1)
			var cur_h=g.ammo_l if hand==1 else g.ammo_r
			started=start_dual_hand(g,hand,0.)
			if started and not dual_rel_done[hand] and cur_h<side_c:
				missing=side_c-cur_h
				cap_total=side_c
		else:
			var need_r=(not hand_reloading(0)) and ((g.cycle_r and g.ammo_r>0) or (g.ammo_r<side_mag(g,false) and g.reserve>0))
			var need_l=(not hand_reloading(1)) and ((g.cycle_l and g.ammo_l>0) or (g.ammo_l<side_mag(g,true) and g.reserve>0))
			var miss_r=maxi(0,side_mag(g,false)-g.ammo_r)
			var miss_l=maxi(0,side_mag(g,true)-g.ammo_l)
			if need_r and need_l:
				var ok0=start_dual_hand(g,0,0.)
				var stagger=(dual_rel_total[0]/.61)*.39 if (ok0 and not dual_rel_done[0]) else 0.
				var ok1=start_dual_hand(g,1,stagger)
				started=ok0 or ok1
				if ok0 and not dual_rel_done[0]: missing+=miss_r; cap_total+=side_mag(g,false)
				if ok1 and not dual_rel_done[1]: missing+=miss_l; cap_total+=side_mag(g,true)
			elif need_r:
				started=start_dual_hand(g,0,0.)
				if started and not dual_rel_done[0]: missing=miss_r; cap_total=side_mag(g,false)
			elif need_l:
				started=start_dual_hand(g,1,0.)
				if started and not dual_rel_done[1]: missing=miss_l; cap_total=side_mag(g,true)
		if not started: return
		if missing>0: augments.streak=0
		var span=maxf(dual_rel_delay[0]+dual_rel_time[0],dual_rel_delay[1]+dual_rel_time[1])
		reload_from=0.
		if was_idle or span>reload_total: reload_total=span
		reload_time=span
		reload_empty=dual_rel_empty[0] or dual_rel_empty[1]
		if missing>0 and 6 in perks and cherry_cooldown<=0.:
			trigger_reload_shock(float(missing)/maxf(1.,float(cap_total)))
		if coop.playing: coop.action("reload")
		return
	if reload_time>0: return
	if g.needs_cycle and g.ammo>0:
		# Resume just the interrupted chambering stroke, even without reserve.
		reload_from=R.ReloadPlan.cycle_start(g)
		reload_total=maxf(.46,g.reload*(1.-reload_from))
		reload_empty=true
		reload_count=0
		reload_step=0
		reload_amount=0
		reload_time=reload_total
		if coop.playing: coop.action("reload")
		return
	if g.ammo>=mag(g) or g.reserve<=0: return
	augments.streak=0
	var missing_rounds=mag(g)-g.ammo
	reload_from=0.
	reload_total=reload_duration(g)
	reload_empty=g.ammo==0
	reload_amount=mini(g.reserve,missing_rounds)
	reload_count=R.ReloadPlan.steps(g,reload_amount)
	reload_step=0
	reload_time=reload_total
	if missing_rounds>0 and 6 in perks and cherry_cooldown<=0.:
		trigger_reload_shock(float(missing_rounds)/maxf(1.,float(mag(g))))
	if coop.playing: coop.action("reload")

func reload_progress():
	return clampf(1.-(1.-reload_from)*reload_time/maxf(reload_total,.001),0.,1.) if reload_time>0 else 0.

func advance_reload(dt):
	var g=gun()
	if g.akimbo:
		if not hand_reloading(0) and not hand_reloading(1):
			reload_time=0.
			return
		var pitch=1.04
		for h in 2:
			if not hand_reloading(h): continue
			var step_dt=dt
			if dual_rel_delay[h]>0.:
				var used=minf(dual_rel_delay[h],step_dt)
				dual_rel_delay[h]-=used
				step_dt-=used
				if dual_rel_delay[h]>0.: continue
			var prev=hand_progress(h)
			dual_rel_time[h]=maxf(0.,dual_rel_time[h]-step_dt)
			var prog=hand_progress(h) if dual_rel_time[h]>0. else 1.
			if g.style=="revolver" and prev<.28 and prog>=.28: casings.empty_chambers(self,g,h==1)
			if prev<.16 and prog>=.16: audio.play_sfx("mag_out",pitch)
			if not dual_rel_done[h] and prog>=.705:
				dual_rel_done[h]=true
				var cap=side_mag(g,h==1)
				var cur=g.ammo_l if h==1 else g.ammo_r
				var moved=mini(cap-cur,g.reserve)
				if h==1: g.ammo_l+=moved
				else: g.ammo_r+=moved
				g.reserve-=moved
				if moved>0 and augments.counts[Aug.RELOAD_DASH]: dash_cooldown=0.
				g.ammo=g.ammo_r+g.ammo_l
				if g.style!="revolver": g.mag_set^=1<<h
				if dual_rel_empty[h] and R.ReloadPlan.cycles(g) and (g.ammo_l if h==1 else g.ammo_r)>0:
					if h==1: g.cycle_l=true
					else: g.cycle_r=true
				audio.play_sfx("shell_in" if g.style=="revolver" else "mag_in",pitch)
			if prog>=.90:
				if h==1: g.cycle_l=false
				else: g.cycle_r=false
			if prev<.84 and prog>=.84 and (dual_rel_empty[h] or g.style=="revolver"):
				audio.play_sfx("rack",pitch)
			if dual_rel_time[h]<=0.:
				dual_rel_empty[h]=false
		g.needs_cycle=g.cycle_r or g.cycle_l
		reload_time=maxf(dual_rel_delay[0]+dual_rel_time[0],dual_rel_delay[1]+dual_rel_time[1])
		return
	if reload_time<=0: return
	var previous=reload_progress()
	reload_time=maxf(0.,reload_time-dt)
	var progress=reload_progress() if reload_time>0 else 1.
	var pitch=1.04-.032*g.group
	if g.style in casings.MANUAL and previous<.28 and progress>=.28: casings.empty_chambers(self,g,false)
	if previous<.17 and progress>=.17 and not R.ReloadPlan.tube(g):
		audio.play_sfx("rifle_out" if g.group>0 else "mag_out",pitch)
	# Count each completed insertion once, even across a long frame or an
	# interruption. Keep upgrades and any ammo pickups during reload intact.
	while reload_step<reload_count and progress>=R.ReloadPlan.insert_at(g,reload_step,reload_count):
		var prior=ceili(float(reload_amount)*reload_step/reload_count)
		reload_step+=1
		var rounds=ceili(float(reload_amount)*reload_step/reload_count)-prior
		var moved=mini(rounds,clampi(mag(g)-g.ammo,0,g.reserve))
		g.ammo+=moved
		g.reserve-=moved
		if moved>0 and augments.counts[Aug.RELOAD_DASH]: dash_cooldown=0.
		if not R.ReloadPlan.tube(g) and g.style not in ["revolver","double_barrel","kar98"]:
			g.mag_set^=1<<(reload_step-1)
		if reload_empty and R.ReloadPlan.cycles(g) and g.ammo>0:
			g.needs_cycle=true
		var single_round=R.ReloadPlan.tube(g) or g.style in ["revolver","double_barrel","kar98"]
		var insert="mag_in" if g.group==0 else "rifle_in"
		audio.play_sfx("shell_in" if single_round else insert,pitch)
	if g.needs_cycle and progress>=R.ReloadPlan.cycle_end(g): g.needs_cycle=false
	var rack=.89 if R.ReloadPlan.tube(g) else .84
	if previous<rack and progress>=rack and (reload_empty or g.style in ["revolver","double_barrel","kar98","m249","pkm"]):
		var action="rack" if g.group==0 else "bolt"
		audio.play_sfx("pump" if R.ReloadPlan.tube(g) else action,pitch)

func toggle_blade():
	weapon_motion.inspect_time=0.
	if knife_time>0: return
	knife_out=not knife_out
	blade_switch=1.-blade_switch
	reload_time=0
	clear_dual_reload()
	zoom=false
	fire_time=0.16
	if coop.playing: coop.action("draw")
	audio.play_sfx("draw",1.0 if knife_out else 0.8)
	position_gun()

func begin_knife(stab=false):
	weapon_motion.inspect_time=0.
	if knife_time>0 or (fire_time>0 and (knife_out or kick>0.15)): return
	knife_stab=stab
	knife_duration=0.66 if stab else 0.52
	knife_time=knife_duration
	knife_side=-knife_side if time-last_swing<1.0 else 1
	last_swing=time
	knife_hits.clear()
	reload_time=0
	clear_dual_reload()
	zoom=false
	kick=0
	fire_time=knife_duration
	if coop.playing: coop.action("knife",knife_side*(2 if stab else 1))
	audio.play_sfx("knife",0.86 if stab else 1.08)

# Sweep a short arc over the active part of the animation. All contacts
# share the same damage and element rules as a shot, but ignore gun upgrades.
func sweep_blade(previous_t,t):
	var limit=1 if knife_stab else 2
	if t<0.24 or previous_t>0.60 or knife_hits.size()>=limit: return
	var origin=cam.global_position
	var reach=(2.12 if knife_stab else 1.72)+levels[18]*0.4
	var forward=-cam.global_basis.z
	var left=lerpf(0.86,-0.86,smoothstep(0.22,0.60,previous_t))
	var right=lerpf(0.86,-0.86,smoothstep(0.22,0.60,t))
	var candidates=[]
	for z in enemies:
		if z.hp<=0 or z.rising>0.85 or z.node.get_instance_id() in knife_hits: continue
		var point=z.node.position
		# Use the nearest height on the upright body or the crawler's low body.
		var low=point.y+0.36*z.scale
		var high=point.y+(0.76 if z.crawl else 1.78)*z.scale
		point.y=clampf(origin.y+forward.y*point.distance_to(origin),low,high)
		var offset=point-origin
		var distance=offset.length()
		if distance>reach+0.24*z.scale or forward.dot(offset.normalized())<0.41: continue
		var local=cam.global_basis.inverse()*offset
		var angle=atan2(local.x,-local.z)*knife_side
		var margin=atan2(0.28*z.scale,maxf(distance,0.1))
		if absf(atan2(local.y,-local.z))>0.51+margin: continue
		if knife_stab:
			if absf(angle)>0.16+margin: continue
		elif angle>left+margin or angle<right-margin: continue
		var trace=PhysicsRayQueryParameters3D.create(origin,point,1)
		if not get_world_3d().direct_space_state.intersect_ray(trace).is_empty(): continue
		candidates.append([distance,z,point])
	candidates.sort_custom(func(a,b): return a[0]<b[0])
	for h in candidates:
		var z=h[1]
		var dir=origin.direction_to(h[2])
		var amount=(165 if knife_stab else 110)*(1+levels[7]*0.40)
		if not knife_hits.is_empty(): amount*=0.72
		knife_hits.append(z.node.get_instance_id())
		apply_hit(z,1,amount,h[0],dir,h[2]-dir*0.18,true,0,knife_hits.size()>1)
		# Brief contact resistance on the hand only. Movement stays responsive.
		if knife_hits.size()==1: contact_time=0.031
		if not z.boss:
			Actor.interrupt_attack(z)
			z.delay=maxf(z.delay,0.28)
			z.push+=Vector3(dir.x,0,dir.z)*2.6
		audio.play_sfx("impact")
		if knife_hits.size()>=limit: break

# Carry the unused fraction of a physics tick only while holding the trigger.
func trigger(pressed,dt):
	var remaining=fire_time
	fire_time=maxf(0.0,remaining-dt)
	if not pressed or reload_time>0 or remaining>=dt-.000001: return
	var carry=dt-remaining
	# Top-tier SMGs can fire more than once per tick with cards and attachments.
	while true:
		shoot()
		if reload_time>0 or fire_time<=0: return
		if fire_time>=carry-.000001:
			fire_time=maxf(0.,fire_time-carry)
			return
		carry-=fire_time

func trigger_hand(pressed,left,dt):
	var h=1 if left else 0
	var remaining=dual_fire[h]
	dual_fire[h]=maxf(0.0,remaining-dt)
	if not pressed or remaining>=dt-.000001: return
	var g=gun()
	sync_akimbo_ammo(g)
	var ammo_h=g.ammo_l if left else g.ammo_r
	var cycle_h=g.cycle_l if left else g.cycle_r
	if dual_rel_delay[h]>0. and ammo_h>0 and not cycle_h:
		dual_rel_delay[h]=0.
		dual_rel_time[h]=0.
		reload_time=maxf(dual_rel_delay[0]+dual_rel_time[0],dual_rel_delay[1]+dual_rel_time[1])
		if coop.playing: coop.action("reload" if reload_time>0 else "idle")
	if hand_reloading(h): return
	var carry=dt-remaining
	while true:
		shoot(left)
		if hand_reloading(h) or dual_fire[h]<=0.: return
		if dual_fire[h]>=carry-.000001:
			dual_fire[h]=maxf(0.,dual_fire[h]-carry)
			return
		carry-=dual_fire[h]

func weapon_sfx(g):
	var sup=bool(g.mods.suppressed)
	var pap=g.level>0
	if pap:
		match g.group:
			0: return "pap_pistol_sup" if sup else ("pap_revolver" if g.style in ["revolver","deagle"] else "pap_pistol")
			1: return "pap_smg_sup" if sup else "pap_smg"
			2: return "pap_shotgun_sup" if sup else ("pap_shotgun_auto" if g.style in ["origin12","aa12"] else "pap_shotgun")
			3: return "pap_ar_sup" if sup else ("pap_ar_ak" if g.style in ["ak47","scar"] else "pap_ar")
			4: return "pap_sniper_sup" if sup else ("pap_dmr" if g.style=="ebr14" else "pap_sniper")
			5: return "pap_lmg_sup" if sup else "pap_lmg"
			6:
				if sup:
					return "pap_smg_sup" if g.style=="needler" else ("pap_shotgun_sup" if g.style=="flak" else "pap_sniper_sup")
				return "pap_needler" if g.style=="needler" else ("pap_flak" if g.style=="flak" else "pap_railgun")
		return "pap_ar_sup" if sup else "pap_ar"
	match g.group:
		0: return "pistol_sup" if sup else ("revolver" if g.style in ["revolver","deagle"] else "pistol")
		1: return "smg_sup" if sup else "smg"
		2: return "shotgun_sup" if sup else ("shotgun_auto" if g.style in ["origin12","aa12"] else "shotgun")
		3: return "ar_sup" if sup else ("ar_ak" if g.style in ["ak47","scar"] else "ar")
		4: return "sniper_sup" if sup else ("dmr" if g.style=="ebr14" else "sniper")
		5: return "lmg_sup" if sup else "lmg"
		6:
			if sup:
				return "smg_sup" if g.style=="needler" else ("shotgun_sup" if g.style=="flak" else "sniper_sup")
			return "needler" if g.style=="needler" else ("flak" if g.style=="flak" else "railgun")
	return "ar_sup" if sup else "ar"

func shoot(left=false):
	weapon_motion.inspect_time=0.
	var g=gun()
	if g.akimbo:
		sync_akimbo_ammo(g)
		var h=1 if left else 0
		if hand_reloading(h): return
		var ammo_h=g.ammo_l if left else g.ammo_r
		var cycle_h=g.cycle_l if left else g.cycle_r
		if ammo_h<=0 or cycle_h: reload_weapon(h); return
		if left: g.ammo_l-=1
		else: g.ammo_r-=1
		g.ammo=g.ammo_r+g.ammo_l
		other_age=shot_age
		shot_left=left
		if left: left_age=0.0
		else: right_age=0.0
		dual_fire[h]=R.shot_delay(g,levels[8])/augments.fire_rate()*1.7
	else:
		if reload_time>0: return
		if g.ammo<=0 or g.needs_cycle: reload_weapon(); return
		g.ammo-=1
		other_age=shot_age
		shot_left=false
		fire_time=R.shot_delay(g,levels[8])/augments.fire_rate()
	if coop.playing: coop.action("shot",int(shot_left))
	casings.shot(self,g,shot_left)
	var muzzle_flash=left_parts[1] if shot_left else flash
	muzzle_flash.get_node("Plume").mesh.material.set_shader_parameter("seed",randf()*TAU)
	var sfx=weapon_sfx(g)
	var pap_pitch=[1.04,0.96,1.07,0.91,1.00][clampi(g.infusion,0,4)] if g.level>0 else 1.0
	audio.play_sfx(sfx,pap_pitch,0.88 if g.mods.suppressed else 1.0)
	kick=1.0
	shot_age=0.0
	var origin=cam.global_position
	var shot_mask=1|Targets.HEAD_LAYER if town else 1
	tracer_alt=not tracer_alt
	for pellet in range(g.pellets):
		var spread=g.spread*(0.46 if zoom else g.mods.hip_spread_mul)*g.mods.spread_mul*augments.spread_factor(self)/(1+levels[1]*0.1)
		var dir=cam.global_basis*Vector3(randf_range(-spread,spread),randf_range(-spread,spread),-1).normalized()
		var end=origin+dir*75.0
		var wall=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(origin,end,shot_mask))
		if wall: end=wall.position
		var distance=origin.distance_to(end)
		var hits=[]
		for z in enemies:
			if z.hp<=0 or z.rising>0.85: continue
			var contact=Actor.trace(z,origin,dir,distance)
			if not contact.is_empty(): hits.append(contact)
		hits.sort_custom(func(a,b): return a[0]<b[0])
		var charged=g.level>0 and flux_wait<=0.
		var max_targets=R.pierce_count(g,charged)+levels[17]+(levels[20] if element==4 else 0)
		var tracer_end=end
		for j in mini(max_targets,hits.size()):
			var hit=hits[j]
			var amount=R.damage(g,levels[0])
			if charged and g.infusion==4 and j>0: amount*=career.power(4)
			if j==mini(max_targets,hits.size())-1 and hits.size()>=max_targets: tracer_end=origin+dir*hit[0]
			apply_hit(hit[1],hit[2],amount,hit[0],dir,origin+dir*hit[0],false,0,charged and j>0,pellet)
		if wall and hits.size()<max_targets:
			var target=yard.targets.heads.find(wall.collider) if town else -1
			if target<0:
				impacts.wall(self,wall)
			elif coop.playing and not coop.host:
				coop.send(1,["mannequin",wave,target,end,coop.local_action,pellet])
			else:
				break_mannequin(target)
		if g.level>0 and pellet<2 and not testing:
			var tr_el2=int(g.get("infusion2",-1))
			var tr_el=tr_el2 if (tr_el2>=0 and tr_el2!=g.infusion and (pellet==1 or (g.pellets==1 and tracer_alt))) else g.infusion
			spawn_tracer(muzzle_flash.global_position,tracer_end,Color(R.TINT[clampi(tr_el,0,4)]),0.022 if g.id==29 else 0.011)
	weapon_motion.shot(g,aim_fraction,shot_left)

func break_mannequin(index):
	if not town or not yard.targets.remove(index): return
	if coop.playing and coop.host: coop.broadcast(["mannequin",index])
	var point=yard.targets.center(index)
	puff(point,"ebd9bd",14)
	puff(point,"!ffb24a",6)
	audio.play_sfx("plaster",1.,clampf(10./maxf(1.,point.distance_to(cam.global_position)),.2,1.))
	var count=yard.targets.hits()
	if count==Targets.COUNT and not yard.power:
		yard.bunker.pose_gate(yard)
		hint("6 / 6   ·   Bunker ohne Strom   ·   Schalter in der Westgarage",4.)
	else:
		hint("Schaufensterpuppen   ·   %d / %d"%[count,Targets.COUNT],1.6)

func tick_bunker(dt):
	var door=yard.bunker
	var n_act=exfil.active and exfil.nuke_mode
	var n_prog=1.0-clampf(exfil.timer/maxf(1.0,exfil.duration_max),0.0,1.0) if n_act else 0.0
	door.tick_machines(dt,n_act,n_prog)
	if door.active or (door.elapsed==0. and not door.permitted(yard)): return
	var starting=door.elapsed==0.
	door.advance_gate(yard,dt)
	if starting:
		audio.spatial_sfx("blast_gate",door.gate.global_position+Vector3.UP*1.35)
		hint("6 / 6   ·   Panzertür im Ostgarten entriegelt",3.)
	if door.active:
		door.sync_machines(armor_tier,armor)
		yard.repath(last_room)
		hint("Bunker offen   ·   Schutzraum im Ostgarten",3.)

func elemental_delay(base,active_gun,affinity,cards,bonuses,has_volt=false,volt_rank=0):
	var d=bonuses.cooldown(base,active_gun,affinity,cards)
	return d/(1.30+.04*volt_rank) if has_volt else d

func apply_hit(z,zone,damage,distance,dir,point,knife,source=0,secondary=false,pellet=0):
	if z.hp<=0.: return
	if coop.playing and not coop.host:
		coop.report_hit(z,zone,point,knife,secondary,pellet)
		return
	var remote=coop.actors[source] if source!=0 else null
	var active_gun=remote.gear.weapon if remote else gun()
	var cards=remote.gear.levels if remote else levels
	var affinity=remote.gear.element if remote else element
	var bonuses=remote.gear.augments if remote else augments
	var attacker=source if remote else coop.me
	if coop.playing: coop.credit(z,attacker)
	var head=zone==0
	z.last_gun=-1 if knife else active_gun.id
	z.last_melee=knife
	z.last_head=head
	z.impact_zone=zone
	z.impact_dir=dir
	z.direct_hit=true
	damage=bonuses.hit(self,z,damage,zone,distance,dir,knife,attacker,affinity)
	if z.hp<=0.:
		if head and not coop.playing: money+=(25+cards[6]*20)*powerups.point_multiplier()
		if not remote:
			hit_time=0.16; hit_head=head or zone==Actor.CORE; hit_kill=true
			if head: audio.play_sfx("headshot",1.0,0.72)
			elif not knife: audio.play_sfx("hit",1.0,0.54)
		puff(point,"!ff9b59" if head else "8c2f26",8 if knife else 4)
		return
	z.last_gun=-1 if knife else active_gun.id
	z.last_melee=knife
	if z.rime>0.: damage*=Flux.FROST_BONUS
	if head: damage*=(2+cards[9]*0.20)*(1.0 if knife else active_gun.mods.head_mul)*(1.0+0.01*Aug.WEAPON_HEAD_BONUS[clampi(int(active_gun.quality),0,Aug.MASTERWORK)])
	if distance>10: damage*=(1+cards[12]*0.16)*(1.0 if knife else active_gun.mods.long_dmg_mul)
	if distance<5: damage*=1+cards[13]*0.12
	z.last_head=head
	z.impact_zone=zone
	z.impact_dir=dir
	if zone in [2,3] and z.kind in ["Läufer","Infizierter"]: z.crawl=true
	if not knife and zone in [4,5] and damage>=45 and not z.arm:
		z.arm=true
		z.missing=zone-4
	if zone==Actor.CORE:
		damage*=3.
		z.rush=0.
		z.slow=maxf(z.slow,1.25)
		if is_instance_valid(z.get("warning")): z.warning.queue_free()
		puff(point,"!ffcb63",8)
	elif z.get("blood_until",0.)<=time:
		impacts.blood(self,point,dir)
		z.blood_until=time+.11
	var n=cards[20]+(cards[23] if knife else 0)
	match affinity:
		0:
			if z.slow>0: damage*=1+0.25*cards[21]
			if n>0: z.slow=maxf(z.slow,1.1*n)
		1:
			if z.fire>0 or z.ember>0: damage*=1+0.25*cards[21]
			if n>0:
				Flux.ignite_card(z,1.2*n,22.+8.*n,-1 if knife else active_gun.id,attacker)
		2,4:
			var multi=(n if affinity==2 else 0)+(cards[21] if head else 0)
			if multi>0:
				for other in enemies:
					if other!=z and other.hp>0 and other.node.position.distance_to(z.node.position)<4:
						secondary_damage(other,damage*.28*multi,attacker,z.last_gun)
						break
			if affinity==4 and z.boss: damage*=1+0.35*cards[23]
		3: z.push+=Vector3(dir.x,0,dir.z)*3*(n+(cards[21] if head else 0))
	var has_volt=remote.gear.get("volt",false) if remote else (6 in perks)
	var volt_rank=(remote.gear.career if remote else career).perk(6)
	var effect=not knife and active_gun.level>0 and (remote.flux if remote else flux_wait)<=0.
	var popped=false
	if effect:
		var delay=elemental_delay(Flux.COOLDOWN[active_gun.infusion],active_gun,affinity,cards,bonuses,has_volt,volt_rank)
		if remote: remote.flux=delay
		else: flux_wait=delay
		var before=[]
		if coop.playing:
			for target in enemies: before.append([target,target.hp,target.ember])
		Flux.inflict(self,active_gun,z,dir,point,remote.gear if remote else null)
		if coop.playing:
			var arcs=[]
			for row in before:
				var target=row[0]
				if target.hp<row[1] or target.ember>row[2]:
					coop.damage_done(attacker,row[1],target.hp)
					if target.ember>row[2]: target.fire_owner=attacker
					coop.credit(target,attacker)
					arcs.append(target.net_id)
			coop.broadcast(["effect",z.net_id,active_gun.infusion,arcs,attacker,delay])
		var second_el=int(active_gun.get("infusion2",-1))
		if second_el>=0 and second_el!=active_gun.infusion:
			var dual_gun=active_gun.duplicate()
			dual_gun.infusion=second_el
			var before2=[]
			if coop.playing:
				for target in enemies: before2.append([target,target.hp,target.ember])
			Flux.inflict(self,dual_gun,z,dir,point,remote.gear if remote else null)
			if coop.playing:
				var arcs2=[]
				for row in before2:
					var target=row[0]
					if target.hp<row[1] or target.ember>row[2]:
						coop.damage_done(attacker,row[1],target.hp)
						if target.ember>row[2]: target.fire_owner=attacker
						coop.credit(target,attacker)
						arcs2.append(target.net_id)
				coop.broadcast(["effect",z.net_id,second_el,arcs2,attacker,-1.])
	elif not knife and has_volt and (remote.pop if remote else pop_wait)<=0.:
		var chance=(.16+.025*volt_rank)/sqrt(float(maxi(1,active_gun.pellets)))
		if randf()<chance:
			popped=true
			var pop_cd=maxf(.95,1.65-.10*volt_rank)
			if remote: remote.pop=pop_cd
			else: pop_wait=pop_cd
			var pop_elem=randi()%R.ELEMENTS.size()
			var pop_gun=active_gun.duplicate()
			pop_gun.infusion=pop_elem
			pop_gun.level=maxi(1,active_gun.level)
			var before_pop=[]
			if coop.playing:
				for target in enemies: before_pop.append([target,target.hp,target.ember])
			Flux.inflict(self,pop_gun,z,dir,point,remote.gear if remote else null)
			if pop_elem==4:
				secondary_damage(z,Flux.effect_damage(self,pop_gun,remote.gear if remote else null)*.45,attacker,active_gun.id,true)
			if not remote: audio.play_sfx("pop_elem",1.,0.72)
			if coop.playing:
				var pop_arcs=[]
				for row in before_pop:
					var target=row[0]
					if target.hp<row[1] or target.ember>row[2]:
						coop.damage_done(attacker,row[1],target.hp)
						if target.ember>row[2]: target.fire_owner=attacker
						coop.credit(target,attacker)
						pop_arcs.append(target.net_id)
				coop.broadcast(["effect",z.net_id,pop_elem,pop_arcs,attacker,-1.])
	if not knife and active_gun.id==29: z.push+=Vector3(dir.x,0,dir.z)*15
	# Pack-a-Punch special weapon traits (Railgun kinetic wave, Flechette needle detonation, Flak airburst).
	if not knife and active_gun.level>0:
		if active_gun.id==29:
			for other in Flux.blast_targets(self,z,2.8,5):
				if other!=z:
					secondary_damage(other,damage*0.35,attacker,active_gun.id)
					other.push=(other.push+(other.node.position-z.node.position).normalized()*8.0).limit_length(18.0)
			puff(point,"!"+R.TINT[clampi(active_gun.infusion,0,4)],6)
		elif active_gun.id==30:
			z.needles=int(z.get("needles",0))+1
			if z.needles>=3 or z.hp<=damage:
				z.needles=0
				for other in Flux.blast_targets(self,z,2.6,5):
					if other!=z: secondary_damage(other,damage*0.45,attacker,active_gun.id)
				puff(Flux.chest(z),"!66f0e8",8)
		elif active_gun.id==31 and pellet==0:
			for other in Flux.blast_targets(self,z,3.2,6):
				if other!=z: secondary_damage(other,damage*0.55,attacker,active_gun.id)
			puff(point,"!ff9238",10)
	var is_insta=powerups.insta_time>0. and not z.boss
	if is_insta: damage=maxf(damage,z.hp+1.0)
	if z.hp>0.:
		if coop.playing: coop.damage_done(attacker,z.hp,z.hp-damage)
		else: add_run_damage(z.hp,z.hp-damage)
		z.direct_hit=z.hp<=damage
		z.hp-=damage
	else:
		z.direct_hit=true
	z.hurt=0.18
	if head and z.hp<=0 and not coop.playing: money+=(25+cards[6]*20)*powerups.point_multiplier()
	if not remote:
		hit_time=0.16 if z.hp<=0 else 0.135
		hit_head=head or zone==Actor.CORE
		hit_kill=z.hp<=0
		if head: audio.play_sfx("headshot",1.0,0.72)
		elif not knife: audio.play_sfx("hit",1.0,0.54)
	if knife or active_gun.level==0 or head:
		puff(point,"!ff9b59" if head else "8c2f26",8 if knife else 4)
	elif not effect and not popped:
		puff(point,"8c2f26",3)
	if knife:
		var cut=Actor.pivot(yard,point)
		cut.basis=cam.global_basis
		cut.rotation.z+=knife_side*0.38
		var cut_size=0.14 if knife_stab else 0.41
		Actor.part(yard,cut,Vector3.ZERO,Vector3(cut_size,0.012,0.01),"!ffd396")
		var trail=cut.create_tween()
		trail.tween_property(cut,"scale",Vector3(1.7,0.01,0.1),0.075)
		trail.tween_callback(cut.queue_free)

func puff(pos,color,num):
	var cap=mini(num,48-puffs.size())
	if cap<=0: return
	var parent=body.get_parent()
	for i in cap:
		var b=Actor.part(yard,parent,pos,Vector3.ONE*randf_range(0.026,0.075),color)
		var vel=Vector3(randf_range(-0.3,0.3),randf_range(-0.45,0.3),randf_range(-0.3,0.3))/0.16
		puffs.append({"node":b,"vel":vel,"life":0.16})

func spawn_tracer(a:Vector3,b:Vector3,col:Color,width:float=0.011):
	if not yard or tracers.size()>=10: return
	# The view model is only 14.5% of world scale. A world-width tracer
	# starting there projects as a bright slab across the reticle.
	var ads=smoothstep(0.,1.,aim_fraction)
	var forward=-cam.global_basis.z
	var depth=(a-cam.global_position).dot(forward)
	var span=(b-a).dot(forward)
	var clearance=lerpf(.36,1.05,ads)
	if span<=0. or depth+span<clearance+.12: return
	a=a.lerp(b,clampf((clearance-depth)/span,0.,1.))
	var dist=a.distance_to(b)
	if dist<.12: return
	width*=lerpf(1.,.40,ads)*minf(1.,tan(deg_to_rad(cam.fov*.5))/tan(deg_to_rad(30.)))
	var opacity=lerpf(.88,.34,ads)
	var mi=MeshInstance3D.new()
	var bm=BoxMesh.new()
	bm.size=Vector3(width,width,dist)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=Color(col.r,col.g,col.b,opacity)
	mat.emission_enabled=true
	mat.emission=col
	mat.emission_energy_multiplier=lerpf(2.2,.65,ads)
	bm.material=mat
	mi.mesh=bm
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	yard.add_child(mi)
	var mid=(a+b)*0.5
	var up=Vector3.UP if absf((b-a).normalized().y)<0.95 else Vector3.RIGHT
	mi.global_transform=Transform3D(Basis.looking_at((b-a).normalized(),up),mid)
	tracers.append({"node":mi,"mat":mat,"opacity":opacity,"life":0.075,"max_life":0.075})

func tick_puffs(dt):
	for i in range(puffs.size()-1,-1,-1):
		var p=puffs[i]
		p.life-=dt
		if p.life<=0. or not is_instance_valid(p.node):
			if is_instance_valid(p.node): p.node.queue_free()
			puffs.remove_at(i)
		else:
			p.node.position+=p.vel*dt
	for i in range(tracers.size()-1,-1,-1):
		var tr=tracers[i]
		tr.life-=dt
		if tr.life<=0. or not is_instance_valid(tr.node):
			if is_instance_valid(tr.node): tr.node.queue_free()
			tracers.remove_at(i)
		else:
			tr.mat.albedo_color.a=clampf(tr.life/tr.max_life,0.0,1.0)*tr.opacity

func secondary_damage(target,amount,attacker,weapon_id=-1,preserve_credit=false):
	if target.hp<=0 or amount<=0: return
	if coop.playing:
		coop.damage_done(attacker,target.hp,target.hp-amount)
		coop.credit(target,attacker)
	else: add_run_damage(target.hp,target.hp-amount)
	target.hp-=amount
	target.hurt=.16
	if not preserve_credit:
		target.direct_hit=false
		target.last_head=false
		target.last_melee=false
		target.last_gun=weapon_id

func kill_reward(id,head,kind,boss_kill,melee=false):
	kills+=1
	if head: head_kills+=1
	if boss_kill: boss_kills+=1
	augments.on_kill(self,head,melee)
	audio.play_sfx("kill",1.08 if head else .96,.56)
	money+=R.kill_points(difficulty,boss_kill,levels[16])*powerups.point_multiplier()
	if id>=0:
		award_weapon_xp(id,Arsenal.kill_xp(kind,head,boss_kill))
		var is_pap=false
		for w in weapons:
			if w.id==id and w.level>0:
				is_pap=true
				break
		record_weapon_kill(id,head,boss_kill,is_pap)

func corpse(z):
	Flux.extinguish(z)
	if z.get("shadow"): z.shadow.visible=false
	remains.drop(z)

func eliminate(z):
	if not z in enemies: return
	enemies.erase(z)
	corpse(z)
	if z.get("nuked",false): return
	var attacker=z.get("attacker",coop.me)
	var remote=coop.actors.get(attacker) if attacker!=coop.me else null
	if coop.playing: coop.reward(z)
	else: kill_reward(int(z.get("last_gun",-1)),bool(z.get("last_head",false)),z.kind,z.boss,z.get("last_melee",false))
	powerups.maybe_drop(self,z.node.position,z.boss)
	contracts.on_kill(self,bool(z.get("last_head",false)),bool(z.get("last_melee",false)),z.node.position)
	var cards=remote.gear.levels if remote and remote.gear else levels
	var affinity=remote.gear.element if remote and remote.gear else element
	var book=remote.gear.augments if remote and remote.gear else augments
	book.on_eliminate(self,z,attacker,affinity)
	if cards[22]:
		for other in enemies:
			if other.hp<=0: continue
			var offset=other.node.position-z.node.position
			if offset.length()<4:
				match affinity:
					0: other.slow=maxf(other.slow,cards[22]*2)
					1:
						Flux.ignite_card(other,cards[22]*1.3,22.+8.*cards[22],-1,attacker)
					2,4:
						secondary_damage(other,cards[22]*34,attacker)
					3: other.push=offset.normalized()*cards[22]*8

func damage(amount):
	if safe>0 or (state!="fight" and not coop.playing) or (coop.playing and not coop.alive(coop.me)): return
	contracts.on_damage(self)
	if perk_tier(4)>=3: amount*=0.90
	amount*=1-levels[14]*0.08
	if not augments.armor_ready and armor_tier>0 and armor>0.0:
		var absorbed=minf(armor,amount*R.ARMOR_ABSORB[clampi(armor_tier,0,3)])
		armor=maxf(0.0,armor-absorbed)
		amount-=absorbed
		if armor<=0.0:
			audio.play_sfx("armor_break",1.0,0.92)
			hint("PANZERUNG GEBROCHEN",2.0)
		if town and yard.bunker.root:
			yard.bunker.sync_machines(armor_tier,armor)
	augments.on_damage(self,amount)
	var rt=perk_tier(3)
	if rt>=2:
		hurt_time=maxf(0.5,hurt_time-(1.5 if rt>=3 else 0.8))
	if hp<=0:
		if 5 in perks and self_revives>0:
			var st_tier=perk_tier(5)
			self_revives-=1
			hp=max_hp
			safe=4.+.5*career.perk(5)+(2.0 if st_tier>=2 else 0.0)
			if st_tier>=2:
				pulse_at(body.position,coop.playing and not coop.host)
			if self_revives<=0:
				perks.erase(5)
				perk_tiers.erase(5)
			run_revives+=1
			yard.refresh_machines(perks,perk_tiers,is_high_voltage())
			hint("Selbstrettung   /   %.1f Sekunden Schutz"%safe)
		else:
			hp=0
			if coop.playing: coop.knock(coop.me)
			else: end_run()

func spawn_from(h):
	var kind=spawn_list.pop_front()
	var health=scale_hp*coop.boss_factor() if coop.playing and kind==boss else scale_hp
	var infected=Actor.zombie(yard,kind,h.p,health,coop.next_id+1 if coop.playing else -1)
	if coop.playing: coop.spawned(infected,h.p,health)
	infected.rising=yard.arrivals.RISE
	infected.exit_point=h.exit
	infected.entry_y=h.p.y
	infected.node.position.y=h.p.y-1.98*infected.scale
	var dir=h.p.direction_to(h.exit)
	infected.node.rotation.y=atan2(-dir.x,-dir.z)
	if kind=="Läufer": audio.play_sfx("roar",1.58)
	if infected.boss: audio.play_sfx("roar",0.76)
	enemies.append(infected)

func advance_enemy(z,dt,sep=Vector3.ZERO):
	if z.rising>0:
		yard.arrivals.emerge(z,dt)
		return
	var n=z.node
	var loc=n.position
	var id=coop.target(z) if coop.playing else 0
	var peer=coop.actors.get(id) if id!=coop.me else null
	var target_pos=peer.pos if peer else body.position
	var target_vel=peer.vel if peer else body.velocity
	var right_axis=Basis(Vector3.UP,peer.yaw).x if peer else body.basis.x
	var target_room=yard.room(target_pos) if peer else last_room
	var goal=target_pos
	goal.y=yard.ground(goal)
	var dist=loc.distance_to(goal)
	var loc_room=yard.room(loc)
	var exposed=loc_room==target_room
	if dist<9:
		var los_t=z.get("los_t",0.0)-dt
		if dist<2.6 or los_t<=0.0 or not z.has("los_ok"):
			los_ray.from=loc+Vector3.UP*0.68
			los_ray.to=target_pos+Vector3.UP*0.68
			z.los_ok=get_world_3d().direct_space_state.intersect_ray(los_ray).is_empty()
			z.los_t=0.12
		else:
			z.los_t=los_t
		exposed=z.los_ok
	z.delay=maxf(0,z.delay-dt)
	z.special-=dt
	z.slow-=dt
	Flux.tick(z,dt,coop if coop.playing else null,self)
	if z.hp<=0: return
	var dest=goal
	if z.exit_point!=null and (loc.distance_to(z.exit_point)<0.42 or dist<2.8): z.exit_point=null
	if z.recover>0:
		z.recover-=dt
		dest=yard.center(loc_room)
	elif z.exit_point!=null: dest=z.exit_point
	elif z.kind=="Läufer" and dist>3 and loc_room==target_room:
		# Intercept a moving player without cutting across locked gates.
		var lead=Vector3(target_vel.x,0,target_vel.z).limit_length(8.0)*0.40
		if yard.room(goal+lead)==target_room: dest+=lead
	elif z.kind=="Brecher" and dist>4.5 and loc_room==target_room:
		# Approach a reachable side of the player from the current cell.
		var side=1. if z.lean>=0. else -1.
		for sign_side in [side,-side]:
			var flank=goal+right_axis*2.7*sign_side
			if yard.room(flank)!=target_room or not yard.lanes.clear_path(goal,flank): continue
			if loc.distance_to(flank)>1. and yard.lanes.clear_path(loc,flank):
				dest=flank
				break
	dest=yard.lanes.target(z,loc,dest,dt)
	var dir=dest-loc
	dir.y=0
	dir=dir.normalized()
	# Close long gaps briskly, then ease down to pursuit pace near the player.
	var speed=(z.speed+minf(1.2,0.065*wave))*(1.45+0.36*smoothstep(9.,24.,dist))
	speed*=R.buff_factor(buffs,R.FAST)
	if z.kind=="Läufer": speed*=1.62
	if z.slow>0: speed*=0.48
	if z.crawl: speed*=0.46
	if z.special<=0 and dist<9 and exposed and (z.kind!="Echogeber" or dist<5.6):
		z.special=6.0
		if z.kind in ["Brecher","Taucher"]:
			z.charge=dir; z.rush=1.18
			audio.play_sfx("roar")
		elif z.kind in ["Echogeber","Zünder"]:
			z.blast=loc if z.kind=="Echogeber" else goal
			z.rush=1.75 if z.kind=="Echogeber" else 1.35
			z.charge=loc.direction_to(goal)
			audio.play_sfx("roar",.67 if z.boss else 1.37)
			special_warning(z)
		elif z.kind=="Rufer":
			yard.arrivals.next_warning=yard.arrivals.clock
			for o in enemies: o.speed=minf(2.6,o.speed+0.18)
			audio.play_sfx("roar")
		elif z.kind=="Lotsin":
			z.rush=1.26; z.charge=dir; audio.play_sfx("roar")
			special_warning(z)
	if z.rush>0:
		z.rush-=dt
		dir=z.charge
		if z.kind in ["Echogeber","Zünder","Lotsin"]:
			speed=0
			if z.rush<=0:
				if z.kind!="Lotsin": detonate(z)
				elif exposed and (goal-loc).dot(dir)>0 and (goal-loc).cross(dir).length()<0.94: hurt_target(id,42)
		else:
			speed=0 if z.rush>0.67 else 11.6
			if dist<1.6 and z.rush<=0.67 and exposed: hurt_target(id,30); z.rush=0
			elif z.rush<=0 and z.kind=="Taucher": z.slow=1.55
	elif z.wind>0:
		speed=0
		z.wind-=dt
		if z.wind<=0:
			if dist<2.08*z.scale and exposed:
				hurt_target(id,(32 if z.boss else 22)*(0.68 if z.arm else 1))
			z.delay=R.MELEE_INTERVAL/R.buff_factor(buffs,R.FRENZY)-R.WINDUP
	elif dist<1.4*z.scale and z.delay<=0 and exposed:
		z.wind=R.WINDUP
	if dist<1.02 and z.rush<=0 and exposed: speed=0
	var change_pos=(dir*speed+sep+z.push)*dt
	change_pos.y=0
	z.push=z.push.lerp(Vector3.ZERO,minf(1,dt*7))
	var next=yard.walk_surface(loc,loc+change_pos)
	n.position=next
	if dir.length_squared()>0.01: n.rotation.y=atan2(-dir.x,-dir.z)
	Actor.animate(z,dt,speed)
	n.position.y=next.y
	if n.position.distance_to(z.mark)<0.15: z.lost+=dt
	else: z.mark=n.position; z.lost=0
	if z.lost>=2 and dist>3:
		z.exit_point=null
		z.recover=1.3
		z.lost=0

func hurt_target(id,amount):
	amount*=R.INCOMING_DAMAGE[difficulty]*R.buff_factor(buffs,R.BRUTAL)
	if coop.playing: coop.hurt(id,amount)
	else: damage(amount)

func detonate(z):
	var center=z.blast+Vector3.UP*.38
	puff(center,"!ff62c7" if z.boss else "!ff8c17",16)
	audio.play_sfx("impact")
	for id in (coop.actors.keys() if coop.playing else [0]):
		if coop.playing and not coop.alive(id): continue
		var pos=body.position if not coop.playing or id==coop.me else coop.actors[id].pos
		if pos.distance_to(z.blast)>(5.6 if z.boss else 1.85): continue
		var ray=PhysicsRayQueryParameters3D.create(center,pos+Vector3.UP*.78,1)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			hurt_target(id,38 if z.boss else 22)

func special_warning(z):
	if coop.playing and coop.host: coop.broadcast(["signal",z.net_id,z.get("blast",z.node.position)])
	if z.kind in ["Echogeber","Zünder"]:
		var alert=Actor.pivot(z.node,Vector3.ZERO)
		alert.top_level=true
		alert.global_transform=Transform3D(Basis.IDENTITY,z.blast+Vector3.UP*.085)
		z.warning=alert
		var duration=1.75 if z.boss else 1.35
		var radius=5.6 if z.boss else 1.85
		for i in 2:
			var ring=MeshInstance3D.new()
			ring.mesh=TorusMesh.new()
			ring.mesh.outer_radius=radius
			ring.mesh.inner_radius=radius-.085
			ring.mesh.material=yard.material("!ff49d7" if z.boss else "!ff861a")
			alert.add_child(ring)
			if i:
				ring.scale=Vector3(.04,1.,.04)
				ring.create_tween().tween_property(ring,"scale",Vector3.ONE,duration)
		alert.create_tween().tween_interval(duration).finished.connect(alert.queue_free)
	else:
		var beam=Actor.part(yard,z.node,Vector3(0,0.05,-3.6),Vector3(0.75,0.03,7.2),"!ff6942")
		var tween=beam.create_tween()
		tween.tween_interval(1.26)
		tween.tween_callback(beam.queue_free)

func ability_delay(seconds):
	var factor=1.-.04*career.ranks[career.DASH] if seconds==2.4 else 1.
	var tt=perk_tier(2)
	var perk_factor=[1.0,.70,.58,.58][clampi(tt,0,3)]-(.03*career.perk(2) if 2 in perks else 0.)
	return seconds*factor*maxf(.25,perk_factor)

func cast_pulse():
	var multi=max_pulse_charges()>1
	if multi:
		if pulse_charges<=0 and pulse_cooldown>0: return
		if pulse_charges<=0: pulse_charges=1
		pulse_charges-=1
		if pulse_cooldown<=0.: pulse_cooldown=ability_delay(9.0)
	else:
		if pulse_cooldown>0: return
		pulse_cooldown=ability_delay(9.0)
	if augments.counts[Aug.PULSE_HEAL]:
		hp=minf(max_hp,hp+20)
		dash_cooldown=0.
	audio.play_sfx("pulse")
	if coop.playing:
		coop.local_fx+=1
		if not coop.host: coop.send(1,["pulse"])
	pulse_at(body.position,coop.playing and not coop.host)

func pulse_at(pos,visual_only=false,source=0):
	var origin=pos+Vector3.UP*.85
	var gear=coop.actors[source].gear if source else null
	var book=gear.augments if gear else augments
	var bonuses=book.counts
	var affinity=gear.element if gear else element
	var rank=0 if visual_only else book.element_rank(gear.levels if gear else levels)
	var owner=source if source else coop.me
	for z in ([] if visual_only else enemies):
		if z.rising>0 or z.hp<=0: continue
		var point=z.node.position+Vector3.UP*.85
		var delta=point-origin
		if delta.length_squared()>PULSE_RADIUS*PULSE_RADIUS: continue
		var trace=PhysicsRayQueryParameters3D.create(origin,point,1)
		if not get_world_3d().direct_space_state.intersect_ray(trace).is_empty(): continue
		delta.y=0
		var strength=1.-.4*delta.length()/PULSE_RADIUS
		z.push=delta.normalized()*strength*(6. if z.boss else 19.)
		z.slow=maxf(z.slow,(.65 if z.boss else 1.8)+2.*bonuses[Aug.PULSE_SLOW])
		var impact=100.*bonuses[Aug.PULSE_DAMAGE]
		if rank:
			var power=1.+.1*(rank-1)
			match affinity:
				0: Flux.freeze(z,1,2.2*power)
				1:
					Flux.ignite_card(z,2.,28.*power,-1,owner)
				2: impact+=45.*power
				3: z.push*=1.5*power
				4: impact+=(100. if z.boss else 25.)*power
			puff(point,"!"+R.TINT[affinity],4)
		secondary_damage(z,impact,owner)
		if not z.boss:
			Actor.interrupt_attack(z)
			z.rush=0.
			if is_instance_valid(z.get("warning")): z.warning.queue_free()
			z.delay=maxf(z.delay,.85)
	# Expanding ripples stay at the point of activation.
	for i in 2:
		var ring=MeshInstance3D.new()
		var mesh=TorusMesh.new()
		mesh.inner_radius=.965
		mesh.outer_radius=1.
		mesh.rings=64
		mesh.ring_segments=6
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color=Color(Color(R.TINT[affinity]),.82) if rank else Color(.32,.89,1.,.82)
		mesh.material=mat
		ring.mesh=mesh
		ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		yard.add_child(ring)
		ring.position=pos
		ring.position.y=yard.ground(pos)+.15+i*.23
		ring.scale=Vector3(.1,1.,.1)
		var tween=ring.create_tween()
		tween.tween_interval(i*.07)
		tween.tween_property(ring,"scale",Vector3(PULSE_RADIUS,1.,PULSE_RADIUS),.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(mat,"albedo_color:a",0.,.36)
		tween.tween_callback(ring.queue_free)

func trigger_reload_shock(spent):
	var rank=career.perk(6)
	var vtier=perk_tier(6)
	cherry_cooldown=maxf(1.5,R.shock_cooldown(rank)-(.5 if vtier>=2 else 0.))
	audio.play_sfx("shock")
	if coop.playing: coop.local_fx+=1
	shock_reload_at(body.position,spent,coop.playing and not coop.host)

func shock_reload_at(pos,spent,visual_only=false,source=0):
	var ratio=clampf(spent,.15,1.)
	var gear=coop.actors[source].gear if source else null
	var rank=(gear.career if gear else career).perk(6)
	var vtier=int(gear.get("volt_tier",1 if gear.get("volt",false) else 0)) if gear else perk_tier(6)
	var radius=lerpf(2.8,4.8+0.25*rank,ratio)+[0.,0.,1.,1.8][clampi(vtier,0,3)]
	var origin=pos+Vector3.UP*.95
	var owner=source if source else coop.me
	var gun_obj=gear.weapon if gear else gun()
	var gun_id=gun_obj.id
	var dmg=(55.0+12.0*rank+7.5*wave)*lerpf(0.45,1.0,ratio)*[1.,1.,1.35,1.75][clampi(vtier,0,3)]
	var struck=0
	var elem_hits=0
	for z in ([] if visual_only else enemies):
		if z.rising>0 or z.hp<=0: continue
		var point=Flux.chest(z)
		var delta=point-origin
		if delta.length_squared()>radius*radius: continue
		var trace=PhysicsRayQueryParameters3D.create(origin,point,1)
		if not get_world_3d().direct_space_state.intersect_ray(trace).is_empty(): continue
		struck+=1
		secondary_damage(z,dmg*(0.5 if z.boss else 1.0),owner,gun_id)
		var hdir=Vector3(delta.x,0,delta.z)
		if hdir.length_squared()>.0001: hdir=hdir.normalized()
		z.push+=hdir*(4.5 if z.boss else 10.5)*lerpf(0.5,1.0,ratio)
		z.push=z.push.limit_length(18.)
		z.slow=maxf(z.slow,0.55 if z.boss else lerpf(1.4,2.8,ratio))
		if not z.boss:
			Actor.interrupt_attack(z)
			z.rush=0.
			if is_instance_valid(z.get("warning")): z.warning.queue_free()
			z.delay=maxf(z.delay,lerpf(0.75,1.65+0.12*rank,ratio))
		if vtier>=3 and elem_hits<2:
			elem_hits+=1
			var pop_g=gun_obj.duplicate()
			pop_g.infusion=gun_obj.infusion if gun_obj.level>0 else (gear.element if gear else element)
			pop_g.level=maxi(1,gun_obj.level)
			Flux.inflict(self,pop_g,z,hdir,point,gear)
		Flux.arc(yard,origin,point)
		puff(point,"!ff5ce6",5)
	if coop.playing and coop.host and not visual_only:
		coop.broadcast(["shock_fx",owner,pos,ratio])
	# Electric Cherry plasma discharge rings + ambient crackling arcs around the reloader.
	var base_y=yard.ground(pos)
	for k in 4:
		var ang=k*PI*0.5+0.4
		var tip=pos+Vector3(cos(ang),0,sin(ang))*minf(radius*0.72,2.6)+Vector3.UP*(0.35+0.25*(k%2))
		Flux.arc(yard,origin,tip)
	var cols=[Color("ff5ce6"),Color("68f0ff")]
	for i in 2:
		var ring=MeshInstance3D.new()
		var mesh=TorusMesh.new()
		mesh.inner_radius=.945
		mesh.outer_radius=1.
		mesh.rings=48
		mesh.ring_segments=6
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color=Color(cols[i],.92)
		mesh.material=mat
		ring.mesh=mesh
		ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		yard.add_child(ring)
		ring.position=Vector3(pos.x,base_y+.18+i*.34,pos.z)
		ring.scale=Vector3(.18,1.,.18)
		var tween=ring.create_tween()
		tween.tween_interval(i*.05)
		tween.tween_property(ring,"scale",Vector3(radius,1.,radius),.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(mat,"albedo_color:a",0.,.28)
		tween.tween_callback(ring.queue_free)

func move_player(input,sprint_key,dt):
	var direction=body.basis*input.limit_length(1.0)
	# A floor recovery contact on the launch tick must not cancel the jump.
	var grounded=body.is_on_floor() and not is_equal_approx(body.velocity.y,JUMP_SPEED)
	var speed=WALK_SPEED*(1+0.05*levels[3])
	if augments.recent_kill>0 and augments.counts[Aug.KILL_SPEED]: speed*=1.25
	var run_speed=speed*(SPRINT_FACTOR+0.1*levels[19])
	var walk_speed=speed*(minf(0.95,0.6*gun().mods.ads_move_mul) if zoom else 1.0)
	if zoom and augments.counts[Aug.AIM_WALK]: walk_speed*=1.35
	dash_cooldown=maxf(0.,dash_cooldown-dt)
	if max_pulse_charges()>1:
		if pulse_charges<max_pulse_charges():
			pulse_cooldown=maxf(0.,pulse_cooldown-dt)
			if pulse_cooldown<=0.:
				pulse_charges+=1
				if pulse_charges<max_pulse_charges():
					pulse_cooldown=ability_delay(9.0)
		else:
			pulse_cooldown=0.
	else:
		pulse_cooldown=maxf(0.,pulse_cooldown-dt)
		pulse_charges=1 if pulse_cooldown<=0. else 0
	if pulse_request:
		cast_pulse()
		pulse_request=false
	if dash_request and dash_cooldown<=0 and dash_time<=0:
		dash_dir=direction.normalized() if direction.length()>.2 else -body.basis.z
		dash_time=DASH_DURATION
		dash_cooldown=ability_delay(2.4)
		augments.on_dash(self)
		if perk_tier(3)>=3:
			hp=minf(max_hp,hp+2.0)
		slide_time=0
		slide_request=0
		hop_window=0
		audio.play_sfx("dash")
	dash_request=false
	sprinting=not zoom and sprint_key and direction.length()>0.2 and slide_time<=0 and dash_time<=0
	slide_cooldown=maxf(0.,slide_cooldown-dt)
	if slide_request>0 and slide_cooldown<=0 and sprinting and grounded:
		slide_cooldown=SLIDE_INTERVAL
		slide_request=0
		slide_time=SLIDE_DURATION
		slide_dir=direction.normalized()
		slide_speed=minf(17.0,run_speed*1.34)
		hop_window=0
		sprinting=false
		audio.play_sfx("slide")
	slide_request=maxf(0,slide_request-dt)
	var sliding=slide_time>0
	var target=direction*(run_speed if sprinting else walk_speed)
	if sliding:
		if slide_dir.dot(direction)>0:
			slide_dir=slide_dir.slerp(direction.normalized(),minf(1.0,dt*0.94))
		var ratio=slide_time/SLIDE_DURATION
		target=slide_dir*lerpf(speed*0.8,slide_speed,ratio*ratio)
		slide_time=maxf(0,slide_time-dt)
	# Only fresh presses enter the short input buffer before landing.
	if grounded and jump_request>0:
		if sliding:
			var launch=clampf(target.length()+run_speed*0.15,run_speed*1.025,run_speed*SLIDE_JUMP_LIMIT)
			target=slide_dir*launch
			slide_time=0
		elif hop_window>0 and not zoom and target.length()>0.2:
			var cap=(run_speed if sprinting else speed)*HOP_LIMIT
			var carry=minf(landing_speed,target.length()*HOP_LIMIT)
			target=target.normalized()*minf(cap,maxf(carry,target.length())+speed*0.06)
		body.velocity=target+Vector3.UP*JUMP_SPEED
		hop_window=0
		jump_request=0
		audio.play_sfx("step",1.24,0.48)
	elif grounded:
		body.velocity=target+Vector3.DOWN*2
	else:
		# Steer the actual post-collision velocity. A wall cannot store a speed boost.
		var flat=Vector3(body.velocity.x,0,body.velocity.z)
		if direction.length_squared()>0.01:
			var desired=direction.normalized()*maxf(flat.length(),target.length())
			flat=flat.move_toward(desired,dt*22.0)
		if zoom: flat=flat.move_toward(flat.limit_length(walk_speed),dt*16.0)
		body.velocity=flat.limit_length(run_speed*SLIDE_JUMP_LIMIT)+Vector3.UP*maxf(-28.0,body.velocity.y-GRAVITY*dt)
	jump_request=maxf(0,jump_request-dt)
	hop_window=maxf(0,hop_window-dt)
	# Sweep through the regular player collision path, preserving jump and fall speed.
	if dash_time>0:
		var burst=DASH_SPEED*minf(1.,dash_time/dt)
		body.velocity=dash_dir*burst+Vector3.UP*body.velocity.y
		dash_time=maxf(0.,dash_time-dt)

func update_slide_camera(dt,vertical_speed=0.):
	if dash_time>0 and body.is_on_wall() and body.get_wall_normal().dot(dash_dir)<-.55:
		dash_time=0
	if slide_time>0 and body.is_on_wall() and body.get_wall_normal().dot(slide_dir)<-0.64:
		slide_time=0
	var low=slide_time>0
	slide_blend=move_toward(slide_blend,1.0 if low else 0.0,dt*(8.0 if low else 5.3))
	var blend=smoothstep(0,1,slide_blend)
	var height=lerpf(1.84,1.04,blend)
	if not is_equal_approx(shape.shape.height,height):
		shape.shape.height=height
		shape.position.y=height*0.5
	var landed=body.is_on_floor() and air_time>.12
	landing_dip=.036*weapon_motion.vertical(dt,body.is_on_floor(),vertical_speed,JUMP_SPEED,landed)
	if body.is_on_floor():
		if landed:
			hop_window=HOP_WINDOW
			landing_speed=Vector2(body.velocity.x,body.velocity.z).length()
			foot_clock=0.18
			audio.play_sfx("step",0.73,0.62)
		air_time=0
	else:
		air_time+=dt
	var walk=Vector2(body.velocity.x,body.velocity.z).length() if body.is_on_floor() and not low else 0.0
	var running=walk>.35 and dash_time<=0
	var step_length=.23 if sprinting else .34
	if running:
		bob+=dt*TAU/step_length
	foot_clock-=dt
	if running and foot_clock<=0:
		audio.play_sfx("step",1.0,0.42)
		foot_clock=step_length
	var strength=weapon_motion.walk*(1.-blend)*(1.-.78*aim_fraction)
	cam_eye_y=1.63-.79*blend-landing_dip+sin(bob)*(.010+.007*weapon_motion.run)*strength
	cam.position.y=cam_eye_y
	cam.rotation.z=(-.038+.016*weapon_motion.slide_side)*blend+.005*sin(bob*.5)*strength

func _process(dt):
	if testing: return
	visual_time+=dt
	tick_puffs(dt)
	if state in ["menu","lobby"]:
		stage.sync(self,dt)
		return
	if state=="editor":
		var sway=0.0 if editor_drag else sin(visual_time*0.55)*0.055
		editor_pivot.rotation=Vector3(editor_pitch,editor_yaw+sway,0)
		editor_pivot.scale=Vector3.ONE*editor_zoom
		return
	if state=="assets" and yard:
		yard.tick_showcase(dt,body,cam,0.0021*controls.look_scale(false))
		hud.queue_redraw()
		return
	if state!="fight" or weapons.is_empty() or not held or (coop.playing and not coop.alive(coop.me)): return
	var g=gun()
	var interp=body.get_global_transform_interpolated().origin
	cam.position=body.basis.inverse()*(interp-body.position)+Vector3(0,cam_eye_y,0)
	weapon_motion.recover(cam,dt)
	muzzle_sway*=exp(-11.*dt)
	aim_fraction=move_toward(aim_fraction,1.0 if zoom else 0.0,dt*(10 if g.group in [0,1] else 7)*g.mods.ads_mul*(1.2 if perk_tier(0)>=2 else 1.0))
	var target_fov=(g.mods.zoom_fov if g.mods.zoom_fov>0 else 60.0) if zoom else (75.0+slide_blend*9.0+7.*dash_time/DASH_DURATION)
	cam.fov=lerpf(cam.fov,target_fov,minf(1,dt*12))
	position_gun()

func _physics_process(dt):
	if testing or state=="assets": return
	step(dt)

func find_station():
	var closest=3.15
	interact=null
	var list=yard.stations
	if town:
		list=yard.stations.duplicate()
		list.append_array(yard.bunker.interactive_stations())
	for st in list:
		if not town and not fortress:
			if st.kind=="door" and last_room not in st.pair: continue
			if st.kind!="door" and yard.room(st.p)!=last_room: continue
		if st.kind=="mystery" and st.box.phase==st.box.RELOCATING: continue
		var normal=st.get("normal",Vector3.ZERO)
		if st.kind in ["gun","mystery","bench","overclock","bunker_gen","armor","rocket_launch"] and normal!=Vector3.ZERO and (body.position-st.p).dot(normal)<0: continue
		var anchor=st.p
		if st.has("span"):
			var axis: Vector3=st.span_axis
			var off=clampf((cam.global_position-st.p).dot(axis),-float(st.span),float(st.span))
			anchor=st.p+axis*off
		var h=float(st.get("height",1.68 if st.kind=="gun" else (0.8 if st.kind=="ammo" else 1.35)))
		var vector=anchor+Vector3.UP*h-cam.global_position
		var d=vector.length()
		var max_dist=2.5 if st.kind=="fuse" else (3.15 if st.kind in ["bunker_gen","overclock","armor","rarity","rocket_launch"] else 2.85)
		if d<minf(closest,max_dist) and (-cam.global_basis.z).dot(vector.normalized())>0.45:
			if town or fortress:
				var end=cam.global_position+vector.normalized()*maxf(.01,d-.86)
				var trace=PhysicsRayQueryParameters3D.create(cam.global_position,end,1)
				if not get_world_3d().direct_space_state.intersect_ray(trace).is_empty(): continue
			closest=d; interact=st

func step(dt):
	coop.process_net(dt)
	if state=="fight" or (coop.playing and coop.phase=="fight"): pings.tick(self,dt)
	time+=dt
	weapon_toast_time=maxf(0.0,weapon_toast_time-dt)
	if state=="cutscene":
		nuke_cutscene.tick(self,dt)
		return
	if state=="menu":
		if testing: stage.sync(self,dt)
		for z in enemies: Actor.animate(z,dt*0.27)
		return
	if state=="lobby":
		if testing: stage.sync(self,dt)
		return
	if state=="editor":
		if testing:
			if not editor_drag: editor_yaw+=dt*0.28
			editor_pivot.rotation=Vector3(editor_pitch,editor_yaw,0)
			editor_pivot.scale=Vector3.ONE*editor_zoom
		return
	if state!="fight" and not (coop.playing and coop.phase=="fight"): return
	if testing: tick_puffs(dt)
	casings.tick(self,dt)
	impacts.tick(dt)
	yard.mystery.tick_beacon(dt)
	if yard.mystery.phase!=yard.mystery.IDLE: yard.mystery.advance(dt,audio,controls.label("use"))
	if yard.mystery.relocate_ready:
		yard.mystery.relocate_ready=false
		if not testing and (not coop.playing or coop.host):
			var next_idx=yard.mystery.pick_next_spot()
			if coop.playing and coop.host: coop.broadcast(["box_move",next_idx])
			yard.mystery.begin_relocate(next_idx,audio)
			hint("MYSTERY BOX ZIEHT UM  ·  "+yard.mystery.spots[next_idx].label.to_upper(),3.2)
	if yard.mystery.arrived_label!="":
		hint("MYSTERY BOX  →  "+yard.mystery.arrived_label.to_upper(),3.4)
		yard.mystery.arrived_label=""
	hurt_time=maxf(0,hurt_time-dt); safe-=dt
	hurt_flash=maxf(0.,hurt_flash-dt)
	augments.tick(dt)
	if coop.playing and (state!="fight" or not coop.alive(coop.me)):
		world_step(dt)
		return
	cam.position=Vector3(0,cam_eye_y,0)
	title_time-=dt; info_time-=dt; hit_time-=dt
	shot_age+=dt
	other_age+=dt
	right_age+=dt
	left_age+=dt
	flux_wait=maxf(0.,flux_wait-dt)
	cherry_cooldown=maxf(0.,cherry_cooldown-dt)
	pop_wait=maxf(0.,pop_wait-dt)
	kick=maxf(0,kick-dt*(17 if gun().group==1 else 10))
	if testing:
		weapon_motion.recover(cam,dt)
		muzzle_sway*=exp(-11.*dt)
	if hurt_time<=0:
		var regen=8+[0,5,11,18][clampi(perk_tier(3),0,3)]+(career.perk(3) if 3 in perks else 0)+2*levels[15]
		if augments.counts[Aug.SURGE] and hp<max_hp*.5: regen*=3
		hp=minf(max_hp,hp+dt*regen)
	var g=gun()
	if coop.playing: coop.action_time+=dt
	var was_reloading=reload_time>0.
	advance_reload(dt)
	if coop.playing and was_reloading and reload_time<=0.: coop.action("idle")
	var input=Vector3(float(controls.held("right"))-float(controls.held("left")),0,float(controls.held("back"))-float(controls.held("forward"))).normalized()
	var stick=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
	if stick.length()>0.2: input=Vector3(stick.x,0,stick.y).limit_length(1)
	var look=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
	if look.length()>0.18:
		var amount=dt*2.7*controls.look_scale(zoom)*look.length()
		weapon_motion.pitch_lag=clampf(weapon_motion.pitch_lag+look.y*amount*.6,-.041,.041)
		body.rotate_y(-look.x*amount)
		cam.rotation.x=clampf(cam.rotation.x-look.y*amount,-1.42,1.42)
	var secondary=controls.held("aim") or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_LEFT)>0.4
	zoom=secondary and not g.akimbo and not knife_out and knife_time<=0 and slide_time<=0 and reload_time<=0
	if testing: aim_fraction=move_toward(aim_fraction,1.0 if zoom else 0.0,dt*(10 if gun().group in [0,1] else 7)*g.mods.ads_mul*(1.2 if perk_tier(0)>=2 else 1.0))
	var sprint_key=controls.held("sprint") or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_SHOULDER)
	move_player(input,sprint_key,dt)
	if testing:
		var target_fov=(g.mods.zoom_fov if g.mods.zoom_fov>0 else 60.0) if zoom else (75.0+slide_blend*9.0+7.*dash_time/DASH_DURATION)
		cam.fov=lerpf(cam.fov,target_fov,minf(1,dt*12))
	for z in enemies:
		if z.rising>0: continue
		var offset=body.position-z.node.position
		if (town or fortress) and absf(offset.y)>1.65: continue
		offset.y=0
		if offset.length()<0.82: body.velocity+=offset.normalized()*(0.82-offset.length())*13
	var vertical_speed=body.velocity.y
	if town and body.is_on_floor():
		body.velocity=yard.stair_velocity(body.position,body.velocity,shape.shape.radius,dt)
	body.move_and_slide()
	var below_town=town and yard.bunker.active and yard.bunker.contains(body.position)
	if town and yard.bunker.active:
		yard.bunker.rinse.tick(body.position-yard.bunker.ORIGIN,dt)
	if body.position.y< (-6.0 if below_town else (-5.0 if winter else -1.0)):
		body.position=yard.center(last_room)+Vector3.UP
		body.velocity=Vector3.ZERO
		dash_time=0
		slide_time=0
		jump_request=0
		air_time=0
	var now=yard.room(body.position)
	if now!=last_room: last_room=now; yard.repath(now)
	update_slide_camera(dt,vertical_speed)
	var primary=controls.held("fire") or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>0.4
	# Only a fresh press interrupts shell loading, never sustained auto-fire.
	if primary and not fire_held and reload_time>0 and R.ReloadPlan.tube(g) and g.ammo>0 and reload_count>0:
		reload_time=0
		if coop.playing: coop.action("idle")
		if g.needs_cycle: reload_weapon()
		fire_time=maxf(.12,fire_time)
	var busy=primary or secondary or knife_out or knife_time>0 or reload_time>0
	weapon_motion.move(dt,body.basis.inverse()*body.velocity,body.is_on_floor(),sprinting,slide_time>0,dash_time>0,zoom,busy)
	fire_held=primary
	blade_switch=move_toward(blade_switch,0.,dt/.16)
	var old_knife=knife_time
	if knife_out and (primary or secondary): begin_knife(secondary)
	if knife_time>0:
		var old_t=1-knife_time/knife_duration
		var pause_time=minf(contact_time,dt)
		contact_time-=pause_time
		knife_time=maxf(0,knife_time-dt+pause_time)
		sweep_blade(old_t,1-knife_time/knife_duration)
		if coop.playing and knife_time<=0.: coop.action("idle")
	var can_shoot=not knife_out and knife_time<=0 and old_knife<=0 and blade_switch<=0.
	if g.akimbo:
		# Dual triggers tick their own timers, but the knife still uses the shared one.
		fire_time=maxf(0.,fire_time-dt)
		var fire_left=controls.held("fire") or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_LEFT)>0.4
		var fire_right=controls.held("aim") or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>0.4
		trigger_hand(fire_left and can_shoot,true,dt)
		trigger_hand(fire_right and can_shoot,false,dt)
	else:
		trigger(primary and can_shoot,dt)
	find_station()
	var inspecting=weapon_motion.inspect_time<=0 and interact!=null and interact.kind in ["gun","perk","mystery","bench","ammo","overclock","armor","rarity","bunker_gen"] and not zoom and not primary and not (secondary and g.akimbo) and shot_age>.45
	inspect_station=move_toward(inspect_station,1. if inspecting else 0.,dt*(5. if inspecting else 12.))
	position_gun()
	world_step(dt)

func world_step(dt):
	if town: tick_bunker(dt)
	if town and time_of_day == DYNAMIC_TOD:
		yard.daylight.tick(yard,wave,boss != "",dt)
	powerups.tick(self,dt)
	exfil.tick(self,dt)
	contracts.tick(self,dt)
	last_threat-=dt
	if last_threat<=0 and not enemies.is_empty():
		audio.play_sfx("groan",randf_range(0.85,1.3))
		last_threat=randf_range(3.0,6.0)
	if coop.playing and not coop.host:
		yard.arrivals.tick(self,dt)
		if town and yard.pop_label:
			var pop=enemies.size()+coop.remaining
			if pop!=last_pop_count:
				last_pop_count=pop
				yard.pop_label.text="NEVADA  •  POP %02d"%pop
		return
	if sandbox_mode and not testing:
		money=999999
	else:
		yard.arrivals.tick(self,dt)
	var n_en=enemies.size()
	yard.lanes.update_traffic(enemies,dt)
	var pos_arr=PackedVector3Array()
	var sep_arr=PackedVector3Array()
	pos_arr.resize(n_en)
	sep_arr.resize(n_en)
	for i in n_en: pos_arr[i]=enemies[i].node.position
	for i in n_en:
		if enemies[i].rising>0: continue
		var pi=pos_arr[i]
		for j in range(i+1,n_en):
			if enemies[j].rising>0: continue
			var diff=pi-pos_arr[j]
			if absf(diff.x)>0.75 or absf(diff.z)>0.75: continue
			var d2=diff.length_squared()
			if d2<0.56 and d2>0.00001:
				var push_v=diff*(1.04/sqrt(d2))
				sep_arr[i]+=push_v
				sep_arr[j]-=push_v
	for i in range(n_en-1,-1,-1):
		var z=enemies[i]
		if z.hp<=0: eliminate(z)
		else: advance_enemy(z,dt,sep_arr[i])
		if state!="fight" and not coop.playing: return
	if town and yard.pop_label:
		var pop=enemies.size()+spawn_list.size()
		if pop!=last_pop_count:
			last_pop_count=pop
			yard.pop_label.text="NEVADA  •  POP %02d"%pop
	if (state=="fight" or coop.playing) and not (sandbox_mode and not testing) and enemies.is_empty() and spawn_list.is_empty():
		if exfil.active:
			var was_nuke=exfil.nuke_mode
			if coop.playing and coop.host: coop.broadcast(["nuke_end" if was_nuke else "exfil_end",true])
			exfil.finish_exfil(self,true)
		elif coop.playing: coop.finish_wave()
		else: finish_wave()

func _launch_selftest(base_script):
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	for rel in ["res://../tests/selftest.gd","res://../../tests/selftest.gd"]:
		var path=ProjectSettings.globalize_path(rel)
		if not FileAccess.file_exists(path): continue
		var runner=GDScript.new()
		var src=FileAccess.get_file_as_string(path)
		if base_script!="res://game.gd": src=src.replace('extends "res://game.gd"','extends "'+base_script+'"')
		runner.source_code=src
		if runner.reload()!=OK: return fail("selftest compile failed: "+path)
		get_parent().add_child.call_deferred(runner.new())
		for orphan in [cam,body,view_model,blade,shape,aimlight,editor_rig,editor_pivot,coop]:
			orphan.free()
		queue_free()
		return
	fail("selftest.gd not found")

func verify():
	pass

func fail(reason):
	printerr("TEST FAILED: ",reason)
	get_tree().quit(1)

func screenshot(tag,frames=10):
	for i in frames: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/"+tag+".png"))
