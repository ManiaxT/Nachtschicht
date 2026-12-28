extends Node3D
const R=preload("res://rules.gd")
const Aug=preload("res://augments.gd")
const Arsenal=preload("res://arsenal.gd")
const Frost=preload("res://frost.gd")
const Town=preload("res://town.gd")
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
const Flux=preload("res://element_effects.gd")
var loudness=0.6
var music_volume=0.5
var high_detail=true
var show_fps=false
var sandbox_mode=false
var perks=[]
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
var editor_camo_hover=-1
var editor_yaw=-0.52
var editor_pitch=0.12
var editor_zoom=1.0
var editor_element=-1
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
	if state in ["menu","editor","help","dead","career"] or (state=="controls" and controls_from=="menu"):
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
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if next=="fight" and not testing else Input.MOUSE_MODE_VISIBLE
	sync_music()
	hud.queue_redraw()

func clear_guns():
	casings.delay=0.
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

func new_map(value):
	pings.clear()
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
	blade.set_fabric(coop.Avatar.FABRICS[coop.outfit.y])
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
	var view=yard.menu_camera()
	body.position=view.pos
	cam.rotation_degrees=view.rot
	cam_eye_y=0.0
	cam.position=Vector3.ZERO
	body.reset_physics_interpolation()
	cam.reset_physics_interpolation()
	enemies=[]

func menu():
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
	clean.camo=prev.camo
	weapon_loadouts[id]=clean
	save()

func camo_progress(id,cid):
	return Arsenal.camo_progress(id,cid,weapon_stats,career,test_account)

func camo_unlocked(id,cid):
	return camo_progress(id,cid).unlocked

func weapon_camo(id):
	var raw=weapon_loadouts.get(id,null)
	if raw is Dictionary and raw.has("camo"):
		var cid=clampi(int(raw.camo),0,Arsenal.CAMOS.size()-1)
		return cid if camo_unlocked(id,cid) else 0
	return career.camo if camo_unlocked(id,career.camo) else 0

func select_weapon_camo(id,cid):
	cid=clampi(int(cid),0,Arsenal.CAMOS.size()-1)
	if not camo_unlocked(id,cid): return false
	var current=weapon_loadout(id)
	current.camo=cid
	weapon_loadouts[id]=current
	if cid<=3: career.camo=cid
	save()
	return true

func select_pap_skin(mode:int):
	finish_applied_until=0
	var current=weapon_loadout(editor_weapon)
	current.pap_skin=clampi(mode,0,2)
	current.fracture=(current.pap_skin==2)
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
	var g=R.gun(editor_weapon,weapon_loadout(editor_weapon))
	g.camo=editor_camo_hover if editor_camo_hover>=0 else weapon_camo(editor_weapon)
	if editor_element>=0:
		g.level=R.FORGE_MAX
		g.infusion=editor_element
	editor_preview=Actor.Guns.model(editor_pivot,g,true)
	var bz=Actor.Guns.bounds_z(g)
	var span=maxf(0.32,bz.y-bz.x)
	var s=clampf(0.76/span,0.58,1.17 if g.akimbo else 1.45)
	editor_preview.rotation.y=PI*0.5
	editor_preview.scale=Vector3.ONE*s
	editor_preview.position=Vector3(-(bz.x+bz.y)*0.5*s,0.0,0.0)
	if g.akimbo:
		var second=Actor.Guns.model(editor_preview,g,true)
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
	editor_weapon=clampi(editor_weapon if editor_weapon>=0 else starter,0,R.NAMES.size()-1)
	editor_group=R.gun(editor_weapon).group
	editor_slot="optic"
	editor_hover=-1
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

func set_editor_camo_hover(cid:int):
	if cid==editor_camo_hover or state!="editor": return
	editor_camo_hover=cid
	rebuild_editor_preview()

func close_editor():
	editor_drag=false
	editor_hover=-1
	editor_camo_hover=-1
	editor_rig.visible=false
	if editor_preview:
		editor_preview.free()
		editor_preview=null
	for z in enemies: z.node.visible=true
	save()
	change("menu")
	stage.sync(self,0.)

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

func end_run():
	if state not in ["fight","pause"]: return
	settle_run()
	save()
	change("dead")

func settle_run():
	career.settle(cleared,kills,head_kills,boss_kills)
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
	var unlocks=[]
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
	qualities=[0,0,0]
	flux_wait=0.
	cherry_cooldown=0.
	pop_wait=0.
	editor_rig.visible=false
	weapon_toast=""
	weapon_toast_time=0.0
	new_map(seed_value if seed_value else randi_range(1,999999))
	yard.mystery.loadouts=weapon_loadouts
	wave=0; cleared=0; kills=0
	money=999999 if (sandbox_mode and not testing) else 500+50*career.ranks[career.START_MONEY]
	max_hp=100+5*career.ranks[career.START_HP]
	hp=max_hp
	high=records.get(key_id(),0)
	perks=[]; levels=[]; levels.resize(24); levels.fill(0)
	fire_time=0; reload_time=0; hit_time=0; safe=0; hurt_time=0; hurt_flash=0.; kick=0; knife_time=0
	starter=clampi(starter,0,unlocked()-1)
	weapons=[loaded(starter)]; slot=0
	equip()
	save()
	if not coop.playing: next_wave()

func next_wave():
	wave+=1
	buffs=R.buff_ranks(wave,game_seed)
	augments.on_wave(self)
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
	spawn_list=plan.queue
	yard.arrivals.next_warning=yard.arrivals.clock+(0.55 if wave==1 else 0.15)
	banner="RUNDE  %02d"%wave
	if boss!="": banner+="    /    "+boss.to_upper()
	elif wave>=15 and wave%10==5: banner+="    /    "+("ANSTURM" if wave%20==15 else "KLETTERER")
	title_time=2.1
	change("fight")
	audio.play_sfx("start")

func finish_wave():
	pings.clear()
	for h in yard.arrivals.hatches:
		if h.alarm!=null: yard.arrivals.close(h)
	cleared=wave
	if not sandbox_mode:
		records[key_id()]=maxi(records.get(key_id(),0),cleared)
	save()
	roll_cards(wave)
	change("draft")
	audio.play_sfx("reward")

func roll_cards(completed):
	qualities=Aug.draft(completed)
	picks=R.offer(levels,augments,qualities,augments.previous)
	augments.previous=picks.duplicate()

func choice(index):
	if index<0 or index>2: return
	if state=="draft":
		apply_card(picks[index],qualities[index])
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

func equip():
	weapon_motion.inspect_time=0.
	coop.sync_gear()
	bench_index=gun().infusion if gun().level>0 else element
	aimlight.light_color=Color(R.TINT[bench_index] if gun().level>0 else "ffb455")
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
	reload_rig=null
	var fabric=coop.Avatar.FABRICS[coop.outfit.y]
	var parts=Actor.weapon(yard,view_model,gun(),fabric)
	held=parts[0]; flash=parts[1]
	if gun().akimbo:
		left_rig=Node3D.new()
		view_model.add_child(left_rig)
		left_rig.scale.x=-1.
		left_parts=Actor.weapon(yard,left_rig,gun(),fabric)
		# Undo the reflection on slide lettering only.
		for label in left_parts[2].get_children():
			if label is Label3D: label.scale.x=-1.
		zoom=false
	bolt=parts[2]; pump=parts[3]; magazine=parts[4]; sight_height=parts[5]
	if not gun().akimbo and not Pistol.supported(gun()):
		reload_rig=ReloadRig.new(held,gun())
	aim_fraction=0
	kick=0
	shot_age=1.0
	reload_time=0
	fire_time=.10-.01*career.perk(0) if 0 in perks else .28
	dual_fire=[fire_time,fire_time]
	if coop.playing: coop.action("equip")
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
		Pistol.pose(held,magazine,bolt,progress,locked,g.atts.magazine,kick)
		var sweep=sin(PI*smoothstep(.18,.68,progress))
		held.position+=Vector3(-.026+.014*sweep,.13+.036*sweep,-.048-.022*sweep)*raise
		if locked: held.position+=Vector3(-.023,-.012,-.066)*ReloadRig.window(progress,.69,.8,.90,1.)
		var profile=R.ReloadPlan.PROFILES[g.style]
		held.rotation+=Vector3(.14+.053*sweep,profile[3]+.085*sweep,profile[2]-.064*sweep)*raise
		held.position.y+=.007*sin(PI*smoothstep(.66,.73,progress))
	elif reload_time>0:
		var progress=reload_progress()
		reload_rig.view(held,progress)
		reload_rig.pose(progress,reload_empty,reload_count)
	var ease=inspect_station*(1.-ads) if reload_time<=0 else 0.
	held.position+=Vector3(.061,-.092,0)*ease
	held.rotation.x-=.223*ease
	weapon_motion.pose(held,g,ads,shot_age,bob,1.,reload_time>0)
	if reload_rig: reload_rig.align_arms(held)
	elif Pistol.supported(g):
		Pistol.align_wrist(held)
		Pistol.align_wrist(held,true)
	flash.visible=shot_age<.29
	if flash.visible: flash.get_node("Plume").mesh.material.set_shader_parameter("age",shot_age)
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
		return R.REINFUSE_PRICE if g.level>=R.FORGE_MAX and bench_index!=g.infusion else R.forge_price(g.level)
	if st.kind=="ammo": return 200 if gun().group==0 else 400
	if st.kind=="gun":
		for g in weapons:
			if g.id==st.id: return 200
	return st.price

# Prices are part of the machines and signs. A failed payment only clicks.
func refresh_prices():
	for st in yard.stations:
		match st.kind:
			"bench":
				st.machine.refresh(yard.power,gun(),bench_index,controls)
			"gun":
				var tag="MUNITION" if cost(st)==200 else R.NAMES[st.id].to_upper()
				st.label.text=tag+"   /   "+str(cost(st))+" P"
			"ammo":
				st.label.pixel_size=.00425
				st.label.text="MUNITION   /   "+str(cost(st))+" P"

func acquire_weapon(id,quality=Aug.COMMON):
	var purchased=loaded(id,quality)
	if weapons.size()<2:
		slot=weapons.size()
		weapons.append(purchased)
	else: weapons[slot]=purchased
	equip()

func activate_power(st):
	yard.power=true
	yard.refresh_machines(perks)
	if winter: yard.lift_grilles(last_room)
	st.label.text="NETZ AKTIV"

func receive_perk(st):
	if st.id in perks: return
	perks.append(st.id)
	st.machine.dispense()
	if st.id==4: max_hp+=65+8*career.perk(4); hp=max_hp
	if st.id==6: coop.sync_gear()
	refresh_prices()

func use():
	if coop.playing and (coop.purchase!=-1 or coop.rescue_target(coop.me)!=0): return
	if interact==null: return
	var st=interact
	var k=st.kind
	var price=cost(st)
	info_time=0
	if k in ["bench","perk"] and not yard.power:
		audio.play_sfx("ui_deny")
		return
	if money<price:
		audio.play_sfx("ui_deny")
		return
	if k=="perk":
		if st.id in perks: return
		if perks.size()>=4: audio.play_sfx("ui_deny"); return
	if coop.playing and coop.shared_purchase(st):
		coop.buy(st)
		return
	match k:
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
		"bench":
			var current=gun()
			var was_full=current.level>=R.FORGE_MAX
			if not R.forge(current,bench_index): return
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
	if k=="bench": audio.play_sfx("forge",.9+.015*gun().level)
	elif k=="power": audio.play_sfx("power")
	else: audio.play_sfx("bottle" if k=="perk" else ("hatch" if k=="mystery" and price>0 else "buy"))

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
		"pulse": pulse_request=pulse_cooldown<=0
		"first","second":
			if knife_time<=0:
				var chosen=0 if action=="first" else mini(1,weapons.size()-1)
				if knife_out or slot!=chosen:
					slot=chosen
					equip()
		"swap": swap()
		"mod":
			if interact!=null and interact.kind=="bench" and yard.power:
				bench_index=(bench_index+1)%R.ELEMENTS.size()
				refresh_prices()
				info_time=0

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
			if b==JOY_BUTTON_DPAD_RIGHT and (not interact or interact.kind!="bench"): action_pressed("ping")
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
	if weapons.size()==2: slot=1-slot; equip()

func reload_duration(g):
	var speed=1.+levels[2]*.1+(.42+.06*career.perk(1) if 1 in perks else 0.)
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
	var speed=1.+levels[2]*.1+(.42+.06*career.perk(1) if 1 in perks else 0.)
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
	for pellet in range(g.pellets):
		var spread=g.spread*(0.46 if zoom else g.mods.hip_spread_mul)*g.mods.spread_mul*augments.spread_factor(self)/(1+levels[1]*0.1)
		var dir=cam.global_basis*Vector3(randf_range(-spread,spread),randf_range(-spread,spread),-1).normalized()
		var end=origin+dir*75.0
		var wall=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(origin,end,1))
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
		for j in mini(max_targets,hits.size()):
			var hit=hits[j]
			var amount=R.damage(g,levels[0])
			if charged and g.infusion==4 and j>0: amount*=career.power(4)
			apply_hit(hit[1],hit[2],amount,hit[0],dir,origin+dir*hit[0],false,0,charged and j>0,pellet)
		if wall and hits.size()<max_targets: impacts.wall(self,wall)
	weapon_motion.shot(g,aim_fraction,shot_left)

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
	damage=bonuses.hit(self,z,damage,zone,distance,dir,knife,attacker,affinity)
	if z.hp<=0.: return
	z.last_gun=-1 if knife else active_gun.id
	z.last_melee=knife
	if z.rime>0.: damage*=Flux.FROST_BONUS
	if head: damage*=(2+cards[9]*0.20)*(1.0 if knife else active_gun.mods.head_mul)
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
				secondary_damage(z,Flux.effect_damage(self,pop_gun,remote.gear if remote else null)*.45,attacker,active_gun.id)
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
	if coop.playing: coop.damage_done(attacker,z.hp,z.hp-damage)
	else: add_run_damage(z.hp,z.hp-damage)
	z.direct_hit=z.hp>0. and z.hp<=damage
	z.hp-=damage
	z.hurt=0.18
	if head and z.hp<=0 and not coop.playing: money+=25+cards[6]*20
	if not remote:
		hit_time=0.135; hit_head=head or zone==Actor.CORE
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

func tick_puffs(dt):
	for i in range(puffs.size()-1,-1,-1):
		var p=puffs[i]
		p.life-=dt
		if p.life<=0. or not is_instance_valid(p.node):
			if is_instance_valid(p.node): p.node.queue_free()
			puffs.remove_at(i)
		else:
			p.node.position+=p.vel*dt

func secondary_damage(target,amount,attacker,weapon_id=-1):
	if target.hp<=0 or amount<=0: return
	if coop.playing:
		coop.damage_done(attacker,target.hp,target.hp-amount)
		coop.credit(target,attacker)
	else: add_run_damage(target.hp,target.hp-amount)
	target.hp-=amount
	target.direct_hit=false
	target.hurt=.16
	target.last_head=false
	target.last_melee=false
	target.last_gun=weapon_id

func kill_reward(id,head,kind,boss_kill,melee=false):
	kills+=1
	if head: head_kills+=1
	if boss_kill: boss_kills+=1
	augments.on_kill(self,head,melee)
	audio.play_sfx("kill",1.08 if head else .96,.56)
	money+=R.kill_points(difficulty,boss_kill,levels[16])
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
	var attacker=z.get("attacker",coop.me)
	var remote=coop.actors.get(attacker) if attacker!=coop.me else null
	if coop.playing: coop.reward(z)
	else: kill_reward(int(z.get("last_gun",-1)),bool(z.get("last_head",false)),z.kind,z.boss,z.get("last_melee",false))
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
	augments.on_damage(self,amount*(1-levels[14]*0.08))
	if hp<=0:
		if 5 in perks:
			perks.erase(5); hp=max_hp; safe=4.+.5*career.perk(5)
			run_revives+=1
			yard.refresh_machines(perks)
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
	return seconds*factor*(.70-.03*career.perk(2) if 2 in perks else 1.)

func cast_pulse():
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
	cherry_cooldown=R.shock_cooldown(rank)
	audio.play_sfx("shock")
	if coop.playing: coop.local_fx+=1
	shock_reload_at(body.position,spent,coop.playing and not coop.host)

func shock_reload_at(pos,spent,visual_only=false,source=0):
	var ratio=clampf(spent,.15,1.)
	var gear=coop.actors[source].gear if source else null
	var rank=(gear.career if gear else career).perk(6)
	var radius=lerpf(2.8,4.8+0.25*rank,ratio)
	var origin=pos+Vector3.UP*.95
	var owner=source if source else coop.me
	var gun_id=gear.weapon.id if gear else gun().id
	var dmg=(55.0+12.0*rank+7.5*wave)*lerpf(0.45,1.0,ratio)
	var struck=0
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
	pulse_cooldown=maxf(0.,pulse_cooldown-dt)
	if pulse_request:
		cast_pulse()
		pulse_request=false
	if dash_request and dash_cooldown<=0 and dash_time<=0:
		dash_dir=direction.normalized() if direction.length()>.2 else -body.basis.z
		dash_time=DASH_DURATION
		dash_cooldown=ability_delay(2.4)
		augments.on_dash(self)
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
	if state!="fight" or weapons.is_empty() or not held or (coop.playing and not coop.alive(coop.me)): return
	var g=gun()
	var interp=body.get_global_transform_interpolated().origin
	cam.position=body.basis.inverse()*(interp-body.position)+Vector3(0,cam_eye_y,0)
	weapon_motion.recover(cam,dt)
	muzzle_sway*=exp(-11.*dt)
	aim_fraction=move_toward(aim_fraction,1.0 if zoom else 0.0,dt*(10 if g.group in [0,1] else 7)*g.mods.ads_mul)
	var target_fov=(g.mods.zoom_fov if g.mods.zoom_fov>0 else 60.0) if zoom else (75.0+slide_blend*9.0+7.*dash_time/DASH_DURATION)
	cam.fov=lerpf(cam.fov,target_fov,minf(1,dt*12))
	position_gun()

func _physics_process(dt):
	if testing: return
	step(dt)

func find_station():
	var closest=2.85
	interact=null
	for st in yard.stations:
		if not town and not fortress:
			if st.kind=="door" and last_room not in st.pair: continue
			if st.kind!="door" and yard.room(st.p)!=last_room: continue
		if st.kind in ["gun","mystery","bench"] and (body.position-st.p).dot(st.normal)<0: continue
		var vector=st.p+Vector3.UP*(1.68 if st.kind=="gun" else (0.8 if st.kind=="ammo" else 1.35))-cam.global_position
		var d=vector.length()
		if d<closest and (-cam.global_basis.z).dot(vector.normalized())>0.45:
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
	if yard.mystery.phase!=yard.mystery.IDLE: yard.mystery.advance(dt,audio,controls.label("use"))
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
		var regen=8+(5+career.perk(3) if 3 in perks else 0)+2*levels[15]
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
	if testing: aim_fraction=move_toward(aim_fraction,1.0 if zoom else 0.0,dt*(10 if gun().group in [0,1] else 7)*g.mods.ads_mul)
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
	body.move_and_slide()
	if body.position.y< (-5.0 if winter else -1.0):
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
	var inspecting=weapon_motion.inspect_time<=0 and interact!=null and interact.kind in ["gun","perk","mystery","bench","ammo"] and not zoom and not primary and not (secondary and g.akimbo) and shot_age>.45
	inspect_station=move_toward(inspect_station,1. if inspecting else 0.,dt*(5. if inspecting else 12.))
	position_gun()
	world_step(dt)

func world_step(dt):
	if town and time_of_day == DYNAMIC_TOD:
		yard.daylight.tick(yard,wave,boss != "",dt)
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
		if coop.playing: coop.finish_wave()
		else: finish_wave()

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
	equip()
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

func fail(reason):
	printerr("TEST FAILED: ",reason)
	get_tree().quit(1)

func screenshot(tag,frames=10):
	for i in frames: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/"+tag+".png"))
