extends Node3D
const R=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const Frost=preload("res://frost.gd")
var winter=true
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
var endless=true
var wave=0
var cleared=0
var high=0
var kills=0
var money=500
var hp=100.0
var max_hp=100
var stamina=100.0
var zoom=false
var records={}
var controls=preload("res://controls.gd").new()
var controls_from="menu"
var bench_index=0
const MODS=["Magazin +30 %","Präzision","Durchschlag +1"]
var loudness=0.6
var high_detail=true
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
var deferred=""
var boss=""
var radio_order=[0,1,2]
var radio_step=0
var echo=false
var solved=false
var picks=[]
var interact=null
var feedback=""
var info_time=0.0
var banner=""
var title_time=0.0
var fire_time=0.0
var reload_time=0.0
var kick=0.0
var knife_time=0.0
var contact_time=0.0
var knife_duration=0.52
var knife_side=1
var knife_out=false
var knife_stab=false
var last_swing=-10.0
var knife_hits=[]
var view_model=Node3D.new()
var blade=preload("res://blade.gd").new()
var shape=CollisionShape3D.new()
const SLIDE_DURATION=0.72
const SLIDE_COST=24
var slide_time=0.0
var slide_cooldown=0.0
var slide_dir=Vector3.ZERO
var slide_blend=0.0
var slide_request=0.0
var sprinting=false
var slide_speed=0.0
var hit_time=0.0
var hit_head=false
var hurt_time=0.0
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
var foot_clock=0.0
var last_threat=0.0
var last_room=9
var aimlight=OmniLight3D.new()
var weapon_xp={}
var weapon_loadouts={}
var weapon_toast=""
var weapon_toast_time=0.0
var editor_group=0
var editor_weapon=0
var editor_slot="optic"
var editor_hover=-1
var editor_yaw=-0.52
var editor_pitch=0.12
var editor_zoom=1.0
var editor_drag=false
var editor_rig=Node3D.new()
var editor_pivot=Node3D.new()
var editor_preview=null

func _ready():
	testing=OS.get_cmdline_user_args().has("--verify") or OS.get_cmdline_user_args().has("--capture")
	if not testing and profile.load("user://profil.cfg")==OK:
		records=profile.get_value("profil","rekorde",{})
		controls.restore(profile)
		loudness=profile.get_value("option","lautstaerke",0.6)
		high_detail=profile.get_value("option","grafik",true)
		element=profile.get_value("option","element",0)
		difficulty=profile.get_value("option","stufe",1)
		winter=profile.get_value("option","frostwacht",true)
		starter=profile.get_value("option","startwaffe",0)
		var restored=Arsenal.restore_from(profile)
		weapon_xp=restored.xp
		weapon_loadouts=restored.loadouts
	audio=Audio.new()
	add_child(audio)
	audio.volume=0.0 if testing else loudness
	shape.position.y=0.92
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=0.33
	shape.shape.height=1.84
	body.add_child(shape)
	body.collision_layer=2
	add_child(body)
	body.add_child(cam)
	cam.fov=75
	cam.near=0.007
	cam.add_child(view_model)
	# Compress the view model toward the camera to avoid clipping through walls.
	view_model.scale=Vector3.ONE*0.145
	view_model.add_child(blade)
	cam.add_child(aimlight)
	aimlight.position=Vector3(0,0,-0.75)
	aimlight.omni_range=4.5
	aimlight.light_color=Color("ffb455")
	aimlight.light_energy=0
	editor_rig.visible=false
	editor_rig.scale=Vector3.ONE*0.32
	editor_rig.position=Vector3(-0.017,0.044,-0.275)
	cam.add_child(editor_rig)
	editor_rig.add_child(editor_pivot)
	for spec_light in [
		[Vector3(1.1,0.85,0.75),"fff0d8",1.35,3.5],
		[Vector3(-1.15,0.45,-0.65),"7de8ff",1.25,3.5],
		[Vector3(0.0,-0.65,0.85),"c9d8e8",0.45,3.0]]:
		var lamp=OmniLight3D.new()
		lamp.position=spec_light[0]
		lamp.light_color=Color(spec_light[1])
		lamp.light_energy=spec_light[2]
		lamp.omni_range=spec_light[3]
		editor_rig.add_child(lamp)
	hud=Hud.new()
	hud.game=self
	add_child(hud)
	menu()
	if testing: call_deferred("verify")

func save():
	if testing: return
	profile.set_value("profil","rekorde",records)
	controls.write_to(profile)
	profile.set_value("option","lautstaerke",loudness)
	profile.set_value("option","grafik",high_detail)
	profile.set_value("option","element",element)
	profile.set_value("option","stufe",difficulty)
	profile.set_value("option","startwaffe",starter)
	profile.set_value("option","frostwacht",winter)
	Arsenal.write_to(profile,weapon_xp,weapon_loadouts)
	profile.save("user://profil.cfg")

func change(next):
	state=next
	pad_index=-1
	hud.buttons.clear()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if next=="fight" and not testing else Input.MOUSE_MODE_VISIBLE
	hud.queue_redraw()

func new_map(value):
	if held: held.free()
	if yard: yard.free()
	enemies=[]
	interact=null
	inspect_station=0.
	info_time=0
	bench_index=0
	game_seed=value
	yard=Frost.new() if winter else Yard.new()
	add_child(yard)
	yard.build(value)
	yard.set_detail(high_detail)
	if not blade.get_child_count(): blade.build(yard)
	blade.visible=false
	knife_out=false
	knife_time=0
	contact_time=0
	knife_hits.clear()
	last_swing=-10.0
	slide_time=0
	slide_blend=0
	slide_cooldown=0
	slide_request=0
	sprinting=false
	shape.shape.height=1.84
	shape.position.y=0.92
	body.velocity=Vector3.ZERO
	zoom=false
	aimlight.light_energy=0
	body.position=yard.center(9)+Vector3(0,0.06,2)
	body.rotation=Vector3.ZERO
	cam.rotation=Vector3.ZERO
	cam.position=Vector3.UP*1.63
	cam.fov=75
	last_room=9

func menu():
	new_map(9214)
	for st in yard.stations:
		st.label.visible=false
		if st.kind=="door": st.back.visible=false
	body.position=yard.center(9)+Vector3(-1,0.3,4)
	cam.rotation_degrees=Vector3(10 if winter else 1,-23,0)
	var diver=Actor.zombie(yard,"Taucher",yard.center(9)+Vector3(3.2,0,0.64),1)
	var runner=Actor.zombie(yard,"Läufer",yard.center(9)+Vector3(2,0,-2),1)
	diver.node.rotation.y=2.28
	runner.node.rotation.y=2.6
	yard.light(yard.center(9)+Vector3(4,2.1,2.4),"ff7733",4.8,5.8)
	yard.light(yard.center(9)+Vector3(1,2,-0.5),"4ef8e0",4,5.8)
	enemies=[diver,runner]
	change("menu")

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
	weapon_loadouts[id]=Arsenal.empty_loadout()
	save()

func award_weapon_xp(id,amount):
	if id<0 or id>=R.NAMES.size() or amount<=0: return
	var old_lvl=weapon_level(id)
	weapon_xp[id]=int(weapon_xp.get(id,0))+amount
	var new_lvl=weapon_level(id)
	if new_lvl>old_lvl:
		var unlocked=[]
		for lv in range(old_lvl+1,new_lvl+1):
			unlocked.append_array(Arsenal.unlocks_at_level(id,lv))
		weapon_toast="WAFFEN-LEVEL %d  ·  %s"%[new_lvl,R.NAMES[id].to_upper()]
		if unlocked.size()>2:
			weapon_toast+="  ·  NEU: %s / %s (+%d)"%[unlocked[0],unlocked[1],unlocked.size()-2]
		elif not unlocked.is_empty():
			weapon_toast+="  ·  NEU: "+" / ".join(unlocked)
		weapon_toast_time=4.0
		audio.play_sfx("reward",1.18)
		save()

func rebuild_editor_preview():
	if editor_preview:
		editor_preview.free()
		editor_preview=null
	var g=R.gun(editor_weapon,weapon_loadout(editor_weapon))
	editor_preview=Actor.Guns.model(editor_pivot,g,true)
	var bz=Actor.Guns.bounds_z(g)
	var span=maxf(0.32,bz.y-bz.x)
	var s=clampf(0.76/span,0.58,1.45)
	editor_preview.rotation.y=PI*0.5
	editor_preview.scale=Vector3.ONE*s
	editor_preview.position=Vector3(-(bz.x+bz.y)*0.5*s,0.0,0.0)

func open_editor():
	editor_weapon=clampi(editor_weapon if editor_weapon>=0 else starter,0,R.NAMES.size()-1)
	editor_group=R.gun(editor_weapon).group
	editor_slot="optic"
	editor_hover=-1
	editor_drag=false
	editor_yaw=-0.52
	editor_pitch=0.12
	editor_zoom=1.0
	for z in enemies: z.node.visible=false
	editor_rig.visible=true
	rebuild_editor_preview()
	change("editor")

func close_editor():
	editor_drag=false
	editor_hover=-1
	editor_rig.visible=false
	if editor_preview:
		editor_preview.free()
		editor_preview=null
	for z in enemies: z.node.visible=true
	save()
	change("menu")

func key_id(mode=endless):
	return ("frost-" if winter else "")+str(int(mode))+"-"+str(difficulty)

func unlocked():
	var best=0
	for value in records.values(): best=maxi(best,value)
	return mini(5,1+floori(best/5.0))

func start(mode,seed_value=0):
	endless=mode
	editor_rig.visible=false
	weapon_toast=""
	weapon_toast_time=0.0
	new_map(seed_value if seed_value else randi_range(1,999999))
	yard.mystery.loadouts=weapon_loadouts
	wave=0; cleared=0; kills=0; money=500; hp=100; max_hp=100; stamina=100
	high=records.get(key_id(),0)
	perks=[]; levels=[]; levels.resize(24); levels.fill(0)
	radio_order=yard.shuffled([0,1,2])
	radio_step=0; solved=false; echo=false; deferred=""
	fire_time=0; reload_time=0; hit_time=0; safe=0; hurt_time=0; kick=0; knife_time=0
	starter=clampi(starter,0,unlocked()-1)
	weapons=[loaded(starter)]; slot=0
	equip()
	save()
	next_wave()

func next_wave():
	wave+=1
	var plan=R.wave(wave,difficulty,echo,deferred)
	deferred=plan.deferred; boss=plan.boss; scale_hp=plan.scale
	spawn_list=plan.queue
	yard.arrivals.next_warning=yard.arrivals.clock+(0.55 if wave==1 else 0.15)
	echo=false
	banner="RUNDE  %02d"%wave
	if boss!="": banner+="    /    "+boss.to_upper()
	elif wave>=15 and wave%10==5: banner+="    /    "+("ANSTURM" if wave%20==15 else "KLETTERER")
	title_time=2.1
	change("fight")
	audio.play_sfx("start")

func finish_wave():
	for h in yard.arrivals.hatches:
		if h.alarm!=null: yard.arrivals.close(h)
	cleared=wave
	records[key_id()]=maxi(records.get(key_id(),0),cleared)
	if boss=="Echogeber": solved=true
	save()
	if solved and not endless:
		change("win")
	else:
		picks=R.offer(levels)
		change("draft")
	audio.play_sfx("reward")

func choice(index):
	if index<0 or index>2: return
	if state=="draft":
		var id=picks[index]
		if id<24: levels[id]+=1
		if id==4 or id==26:
			max_hp+=15 if id==4 else 5
			hp=max_hp
		if id==24:
			for g in weapons: g.reserve=capacity(g)
		if id==25: money+=500
		next_wave()

func loaded(id):
	var g=R.gun(id,weapon_loadout(id))
	g.ammo=mag(g)
	g.reserve=capacity(g)
	return g

func mag(g): return maxi(1,roundi(g.mag*g.mods.mag_mul*(1+0.15*levels[5]+0.3*g.ext)))
func capacity(g): return maxi(1,roundi(g.mag*g.mods.mag_mul*g.mods.reserve_mul*(6 if g.group!=5 else 3)*(1+0.25*levels[10])))
func gun(): return weapons[slot]

func equip():
	refresh_prices()
	if held: held.free()
	knife_out=false
	var parts=Actor.weapon(yard,view_model,gun())
	held=parts[0]; flash=parts[1]
	bolt=parts[2]; pump=parts[3]; magazine=parts[4]; sight_height=parts[5]
	aim_fraction=0
	kick=0
	shot_age=1.0
	reload_time=0
	fire_time=0.1 if 0 in perks else 0.28
	position_gun()

func position_gun():
	var melee=knife_time>0
	var t=1.0-knife_time/knife_duration if melee else -1.0
	blade.visible=knife_out or melee
	held.visible=not blade.visible
	if blade.visible:
		blade.pose(t,knife_side,knife_stab,bob,slide_blend)
		if not knife_out:
			blade.position.y=-0.5*(1.0-smoothstep(0,0.17,t)+smoothstep(0.76,1.0,t))
		else: blade.position.y=0
		blade.position.z=contact_time*0.66
		aimlight.light_energy=0
		return
	var g=gun()
	var ads=smoothstep(0,1,aim_fraction)
	var glass_node=held.get_node_or_null("Glass")
	if glass_node and g.mods.has_scope:
		glass_node.mesh.material.set_shader_parameter("aiming",smoothstep(.88,1.,ads))
	var hip=Vector3(.191,-.137,-.325) if g.group==0 else Vector3(.223,-.19,-.37)
	var ads_z=-0.249 if g.mods.has_scope else (-0.275 if g.atts.optic==3 else (-0.289 if g.atts.optic>0 else (-0.275 if g.group==0 else -0.305)))
	held.position=hip.lerp(Vector3(0,-sight_height,ads_z),ads)
	held.position+=Vector3(cos(bob*0.5),sin(bob),0)*(1.0-ads)*0.005
	var recoil=kick*(0.5 if g.group==1 else (1.25 if g.group==2 else 0.85))*g.mods.recoil_mul
	held.position.z+=recoil*0.042
	var lean=muzzle_sway*(1-ads)
	held.rotation=Vector3(recoil*lerpf(0.105,0.023,ads)+(1-ads)*0.048,lean+(1-ads)*.225,lean*.4-(1-ads)*.084)
	bolt.position.z=kick*(0.045 if g.group==0 else 0.063)
	var cycle=shot_age/minf(0.42,(g.delay/g.mods.rpm_mul)/(1+levels[8]*0.08))
	pump.position.z=0.109*smoothstep(0.22,0.54,cycle)*(1-smoothstep(0.59,0.9,cycle))
	magazine.position=Vector3.ZERO
	if reload_time>0:
		var phase=reload_time/(g.reload*g.mods.reload_mul*(1 if g.ammo==0 else 0.8)/(1+levels[2]*0.1+(0.42 if 1 in perks else 0.0)))
		var amount=smoothstep(0,0.27,phase)*(1.0-smoothstep(0.65,1.0,phase))
		var mag_move=smoothstep(0.28,0.5,phase)*(1.0-smoothstep(0.59,0.77,phase))
		if g.style=="p90": magazine.position.y=0.20*mag_move
		elif g.style=="revolver": magazine.position.x=-0.14*mag_move
		else: magazine.position.y=-0.43*mag_move
		held.rotation.z=-0.75*amount
		held.rotation.x+=0.45*amount
		held.rotation.y-=0.36*amount
		held.position+=Vector3(-0.104,-0.042,0.06)*amount
	var ease=inspect_station*(1.-ads) if reload_time<=0 else 0.
	held.position+=Vector3(.061,-.092,0)*ease
	held.rotation.x-=.223*ease
	held.rotation.z-=0.29*slide_blend
	held.position.y-=0.035*slide_blend
	flash.visible=shot_age<.29
	if flash.visible: flash.get_node("Plume").mesh.material.set_shader_parameter("age",shot_age)
	aimlight.light_energy=kick*1.5

func hint(msg,dur=2.4):
	feedback=msg; info_time=dur

func cost(st):
	if st.kind=="mystery" and st.box.phase==st.box.READY: return 0
	if st.kind=="bench": return 2500+1500*gun().level
	if st.kind=="ammo": return 200 if gun().group==0 else 400
	if st.kind=="gun":
		for g in weapons:
			if g.id==st.id: return 200
	return st.price

func prompt(st):
	var k=st.kind
	if k=="power": return "Strom einschalten" if not yard.power else "Netz aktiv"
	if k=="tower": return "Echogeber rufen"
	return "Funkempfänger  "+"ABC"[st.id]

func objective():
	if not yard.power: return "Strom im Torhaus einschalten" if winter else "Finde den Stromschalter"
	if solved: return "Funkspruch entschlüsselt"
	if boss=="Echogeber": return "Besiege den Echogeber"
	if echo: return "Signal gesendet"
	if radio_step==3: return "Aktiviere den Sendemast"
	return "Funkfolge    "+code_text()+"     /     "+str(radio_step)+" von 3"

func code_text():
	var s=""
	for v in radio_order: s+="ABC"[v]+"  "
	return s.strip_edges()

# Prices are part of the machines and signs. A failed payment only clicks.
func refresh_prices():
	for st in yard.stations:
		match st.kind:
			"bench":
				st.label.pixel_size=.0047
				st.label.text="WERKBANK   /   "+str(cost(st))+" P\n"+controls.label("mod")+"   "+MODS[bench_index]
			"gun":
				var tag="MUNITION" if cost(st)==200 else R.NAMES[st.id].to_upper()
				st.label.text=tag+"   /   "+str(cost(st))+" P"
			"ammo":
				st.label.pixel_size=.00425
				st.label.text="MUNITION   /   "+str(cost(st))+" P"

func acquire_weapon(id):
	var purchased=loaded(id)
	if weapons.size()<2:
		slot=weapons.size()
		weapons.append(purchased)
	else: weapons[slot]=purchased
	equip()

func use():
	if interact==null: return
	var st=interact
	var k=st.kind
	var price=cost(st)
	info_time=0
	if k in ["bench","perk","radio","tower"] and not yard.power:
		audio.play_sfx("draw",.55)
		return
	if money<price:
		audio.play_sfx("draw",.55)
		return
	var message=""
	match k:
		"door":
			yard.unlock(st)
			yard.repath(yard.room(body.position))
			interact=null
		"power":
			if yard.power: return
			yard.power=true
			yard.refresh_machines(perks)
			if winter: yard.lift_grilles(last_room)
			st.label.text="NETZ AKTIV"
		"radio":
			if radio_step>=3: return
			radio_step=radio_step+1 if radio_order[radio_step]==st.id else 0
			message="Signal bestätigt" if radio_step else "Falsche Folge   /   "+code_text()
		"tower":
			if solved or echo or boss=="Echogeber": return
			if radio_step<3: hint("Erst die Funkfolge eingeben"); return
			echo=true; message="Der Echogeber kommt in der nächsten Runde"
		"ammo":
			if gun().reserve>=capacity(gun()): audio.play_sfx("draw",.55); return
			gun().reserve=capacity(gun())
		"perk":
			if st.id in perks: return
			if perks.size()>=4: audio.play_sfx("draw",.55); return
			perks.append(st.id)
			st.machine.dispense()
			if st.id==4: max_hp+=65; hp=max_hp
		"bench":
			var current=gun()
			current.level+=1
			match bench_index:
				0: current.ext+=1
				1: current.tune+=1
				2: current.pierce+=1
			current.ammo=mag(current)
			current.reserve=capacity(current)
			equip()
		"gun":
			if price==200:
				for g in weapons:
					if g.id==st.id:
						if g.reserve>=capacity(g): audio.play_sfx("draw",.55); return
						g.reserve=capacity(g)
			else:
				acquire_weapon(st.id)
		"mystery":
			if st.box.phase==st.box.READY:
				acquire_weapon(st.box.offer)
				st.box.close()
			elif not st.box.start(weapons,yard.stations,controls.label("use")): return

	money-=price
	refresh_prices()
	audio.play_sfx("bottle" if k=="perk" else ("hatch" if k=="mystery" and price>0 else "buy"))
	if message!="": hint(message)

func _notification(what):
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
	if state!="fight": return
	match action:
		"reload": reload_weapon()
		"use": use()
		"strike": begin_knife()
		"blade": toggle_blade()
		"slide","slide2": slide_request=0.16
		"first","second":
			if knife_time<=0:
				var chosen=0 if action=="first" else mini(1,weapons.size()-1)
				if knife_out or slot!=chosen:
					slot=chosen
					equip()
		"swap": swap()
		"mod":
			if interact!=null and interact.kind=="bench":
				bench_index=(bench_index+1)%3
				refresh_prices()
				info_time=0

func _input(e):
	var active=state=="fight"
	var key=e is InputEventKey and e.pressed and not e.echo
	var mouse=e is InputEventMouseButton and e.pressed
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
				hud.move_slider(e.position.x)
				return
			if e is InputEventMouseButton and not e.pressed:
				hud.drag=""
				save()
				return
		if key and e.keycode==KEY_ESCAPE:
			close_controls()
			return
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
				var box=Rect2(290,86,640,390)
				if e.button_index==MOUSE_BUTTON_WHEEL_UP and box.has_point(e.position):
					editor_zoom=clampf(editor_zoom+0.08,0.72,1.4)
					return
				if e.button_index==MOUSE_BUTTON_WHEEL_DOWN and box.has_point(e.position):
					editor_zoom=clampf(editor_zoom-0.08,0.72,1.4)
					return
				if e.button_index==MOUSE_BUTTON_LEFT:
					if not hud.click(e.position) and box.has_point(e.position):
						editor_drag=true
					return
		if key and e.keycode==KEY_ESCAPE:
			close_editor()
			return
		if key and e.keycode==KEY_R:
			editor_yaw=-0.52
			editor_pitch=0.12
			editor_zoom=1.0
			return
		return
	if e is InputEventMouseMotion: pad_index=-1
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
			var pad={JOY_BUTTON_DPAD_DOWN:"blade",JOY_BUTTON_B:"slide",JOY_BUTTON_A:"use",JOY_BUTTON_X:"reload",JOY_BUTTON_Y:"swap",JOY_BUTTON_RIGHT_SHOULDER:"strike",JOY_BUTTON_DPAD_RIGHT:"mod"}
			if pad.has(b): action_pressed(pad[b])
		elif b in [JOY_BUTTON_START,JOY_BUTTON_B]:
			var ev=InputEventKey.new()
			ev.keycode=KEY_ESCAPE
			ev.pressed=true
			_input(ev)
		return
	if e is InputEventMouseMotion and active and not testing:
		var s=0.0021*controls.look_scale(zoom)
		muzzle_sway=clampf(muzzle_sway-e.relative.x*0.00015,-0.062,0.062)
		body.rotate_y(-e.relative.x*s)
		cam.rotation.x=clampf(cam.rotation.x-e.relative.y*s,-1.42,1.42)
	if mouse:
		if not active:
			if e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
			return
		if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			swap()
			return
	if not key and not mouse: return
	var k=e.keycode if key else -e.button_index
	if k==KEY_ESCAPE:
		if active: previous=state; change("pause")
		elif state=="pause": change(previous)
		elif state in ["win","dead","help"]: menu()
		return
	if state=="draft":
		if k in [KEY_1,KEY_2,KEY_3]: choice(k-KEY_1)
		return
	if state=="menu" and k==KEY_ENTER: start(true); return
	if state in ["dead","win"] and k==KEY_ENTER: start(endless); return
	var action=controls.keys.find_key(k)
	if action=="fullscreen":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif active: action_pressed(action)

func swap():
	if knife_time>0: return
	if knife_out: toggle_blade(); return
	if weapons.size()==2: slot=1-slot; equip()

func reload_weapon():
	if knife_out or knife_time>0: return
	var g=gun()
	if reload_time>0 or g.ammo>=mag(g) or g.reserve<=0: return
	reload_time=g.reload*g.mods.reload_mul*(1 if g.ammo==0 else 0.8)/(1+levels[2]*0.1+(0.42 if 1 in perks else 0.0))
	audio.play_sfx("reload")

func toggle_blade():
	if knife_time>0: return
	knife_out=not knife_out
	reload_time=0
	zoom=false
	fire_time=0.16
	audio.play_sfx("draw",1.0 if knife_out else 0.8)
	position_gun()

func begin_knife(stab=false):
	if knife_time>0 or (fire_time>0 and (knife_out or kick>0.15)): return
	knife_stab=stab
	knife_duration=0.66 if stab else 0.52
	knife_time=knife_duration
	knife_side=-knife_side if time-last_swing<1.0 else 1
	last_swing=time
	knife_hits.clear()
	reload_time=0
	zoom=false
	kick=0
	fire_time=knife_duration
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
		var amount=(165 if knife_stab else 110)*(1+levels[7]*0.45)
		if not knife_hits.is_empty(): amount*=0.72
		knife_hits.append(z.node.get_instance_id())
		apply_hit(z,1,amount,h[0],dir,h[2]-dir*0.18,true)
		# Brief contact resistance on the hand only. Movement stays responsive.
		if knife_hits.size()==1: contact_time=0.031
		if not z.boss:
			z.wind=0
			z.delay=maxf(z.delay,0.28)
			z.push+=Vector3(dir.x,0,dir.z)*2.6
		audio.play_sfx("impact")
		if knife_hits.size()>=limit: break

# Carry the unused fraction of a physics tick only while holding the trigger.
func trigger(pressed,dt):
	var remaining=fire_time
	fire_time=maxf(0.0,remaining-dt)
	if not pressed or reload_time>0 or remaining>dt: return
	shoot()
	if remaining>0: fire_time=maxf(0.0,fire_time-(dt-remaining))

func shoot():
	var g=gun()
	if g.ammo<=0: reload_weapon(); return
	g.ammo-=1
	Actor.Guns.eject(held,g.group,g.id)
	flash.get_node("Plume").mesh.material.set_shader_parameter("seed",randf()*TAU)
	fire_time=(g.delay/g.mods.rpm_mul)/(1+levels[8]*0.08)
	var sfx="smg" if g.group==1 else ("shotgun" if g.pellets>1 else "bang")
	var pitch=0.58 if g.mods.suppressed else (0.77 if g.group in [4,5] else 1.0)
	audio.play_sfx(sfx,pitch)
	kick=1.0
	shot_age=0.0
	var origin=cam.global_position
	for pellet in range(g.pellets):
		var spread=g.spread*(0.46 if zoom else g.mods.hip_spread_mul)*g.mods.spread_mul/(1+levels[1]*0.1+g.tune*0.36)
		var dir=cam.global_basis*Vector3(randf_range(-spread,spread),randf_range(-spread,spread),-1).normalized()
		var end=origin+dir*75.0
		var wall=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(origin,end,1))
		if wall: end=wall.position
		var distance=origin.distance_to(end)
		var hits=[]
		for z in enemies:
			if z.hp<=0 or z.rising>0.85: continue
			var base=z.node.position
			var size=z.scale
			var h=0.48 if z.crawl else 1.0
			var part=-1
			var depth=(base-origin).dot(dir)
			if depth<0 or depth>distance+0.2: continue
			var index=0
			for zone in [[1.66,0.249],[1.16,0.42],[0.49,0.41]]:
				var point=base+Vector3.UP*zone[0]*h*size
				var closest=origin+dir*(point-origin).dot(dir)
				if point.distance_to(closest)<zone[1]*size:
					part=index
					break
				index+=1
			if part>=0: hits.append([depth,z,part])
		hits.sort_custom(func(a,b): return a[0]<b[0])
		var max_targets=1+g.pierce+g.mods.pierce_add+levels[17]+(levels[20] if element==4 else 0)
		for j in mini(max_targets,hits.size()):
			var hit=hits[j]
			var amount=g.dmg*g.mods.dmg_mul*(1+0.20*g.level+0.12*levels[0])
			apply_hit(hit[1],hit[2],amount,hit[0],dir,origin+dir*hit[0],false)
		if hits.is_empty() and wall: puff(end,"!feb774",2)
	cam.rotation.x=minf(1.42,cam.rotation.x+(0.015 if g.group in [2,4] else 0.005)*g.mods.recoil_mul)

func apply_hit(z,zone,damage,distance,dir,point,knife):
	var head=zone==0
	var active_gun=gun()
	if head: damage*=(2+levels[9]*0.25)*(1.0 if knife else active_gun.mods.head_mul)
	if distance>10: damage*=(1+levels[12]*0.2)*(1.0 if knife else active_gun.mods.long_dmg_mul)
	if distance<5: damage*=1+levels[13]*0.15
	z.last_gun=-1 if knife else active_gun.id
	z.last_head=head
	if zone==2 and z.kind in ["Läufer","Infizierter"]: z.crawl=true
	if not knife and zone==1 and damage>=45: z.arm=true
	var n=levels[20]+(levels[23] if knife else 0)
	match element:
		0:
			if z.slow>0: damage*=1+0.25*levels[21]
			if n>0: z.slow=1.1*n
		1:
			if z.fire>0: damage*=1+0.25*levels[21]
			if n>0: z.fire=1.2*n
		2,4:
			var multi=(n if element==2 else 0)+(levels[21] if head else 0)
			if multi>0:
				for other in enemies:
					if other!=z and other.node.position.distance_to(z.node.position)<4:
						other.hp-=damage*0.28*multi
						break
			if element==4 and z.boss: damage*=1+0.35*levels[23]
		3: z.push+=Vector3(dir.x,0,dir.z)*3*(n+(levels[21] if head else 0))
	if not knife and gun().id==29: z.push+=Vector3(dir.x,0,dir.z)*15
	z.hp-=damage
	z.hurt=0.18
	if head and z.hp<=0: money+=25+levels[6]*20
	hit_time=0.135; hit_head=head
	puff(point,"!ff9b59" if head else "8c2f26",8 if knife else 4)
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
	for i in num:
		var b=Actor.part(yard,body.get_parent(),pos,Vector3.ONE*randf_range(0.026,0.075),color)
		var tween=create_tween()
		tween.tween_property(b,"position",pos+Vector3(randf_range(-0.3,0.3),randf_range(-0.45,0.3),randf_range(-0.3,0.3)),0.16)
		tween.tween_callback(b.queue_free)

func eliminate(z):
	enemies.erase(z)
	kills+=1
	money+=100+levels[16]*10
	hp=minf(max_hp,hp+levels[11]*3)
	if int(z.get("last_gun",-1))>=0:
		award_weapon_xp(int(z.last_gun),Arsenal.kill_xp(z.kind,bool(z.get("last_head",false)),bool(z.boss)))
	var fall=z.node.create_tween()
	fall.tween_property(z.node,"rotation:x",1.49,0.28)
	fall.tween_property(z.node,"position:y",-1.1,0.7)
	fall.tween_callback(z.node.queue_free)
	if levels[22]:
		for other in enemies:
			var offset=other.node.position-z.node.position
			if offset.length()<4:
				match element:
					0: other.slow=levels[22]*2
					1: other.fire=levels[22]*1.3
					2,4: other.hp-=levels[22]*34
					3: other.push=offset.normalized()*levels[22]*8

func damage(amount):
	if safe>0 or state!="fight": return
	hp-=amount*(1-levels[14]*0.08)
	hurt_time=3.6
	safe=0.42
	audio.play_sfx("pain")
	if hp<=0:
		if 5 in perks:
			perks.erase(5); hp=max_hp; safe=4
			yard.refresh_machines(perks)
			hint("Selbstrettung   /   4 Sekunden Schutz")
		else:
			hp=0; save(); change("dead")

func spawn_from(h):
	var kind=spawn_list.pop_front()
	var infected=Actor.zombie(yard,kind,h.p,scale_hp)
	infected.rising=yard.arrivals.RISE
	infected.exit_point=h.exit
	infected.entry_y=h.p.y
	infected.node.position.y=h.p.y-1.98*infected.scale
	var dir=h.p.direction_to(h.exit)
	infected.node.rotation.y=atan2(-dir.x,-dir.z)
	if kind=="Läufer": audio.play_sfx("roar",1.58)
	if infected.boss: audio.play_sfx("roar",0.76)
	enemies.append(infected)

func advance_enemy(z,dt):
	if z.rising>0:
		yard.arrivals.emerge(z,dt)
		return
	var n=z.node
	var loc=n.position
	var goal=body.position
	goal.y=yard.ground(goal)
	var dist=loc.distance_to(goal)
	var exposed=yard.room(loc)==last_room
	if dist<9:
		var ray=PhysicsRayQueryParameters3D.create(loc+Vector3.UP*0.68,goal+Vector3.UP*0.68,1)
		exposed=get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	z.delay=maxf(0,z.delay-dt)
	z.special-=dt
	z.fire-=dt; z.slow-=dt
	if z.fire>0: z.hp-=dt*36
	var dest=goal
	if z.exit_point!=null and (loc.distance_to(z.exit_point)<0.42 or dist<2.8): z.exit_point=null
	if z.recover>0:
		z.recover-=dt
		dest=yard.center(yard.room(loc))
	elif z.exit_point!=null: dest=z.exit_point
	elif z.kind=="Läufer" and dist>3 and yard.room(loc)==last_room:
		# Intercept a moving player without cutting across locked gates.
		var lead=Vector3(body.velocity.x,0,body.velocity.z).limit_length(5.0)*0.46
		if yard.room(goal+lead)==last_room: dest+=lead
	elif z.kind=="Brecher" and dist>4.5 and yard.room(loc)==last_room:
		var flank=goal+body.basis.x*2.7
		if yard.room(flank)==last_room: dest=flank
	dest=yard.lanes.target(z,loc,dest,dt)
	var dir=dest-loc
	dir.y=0
	dir=dir.normalized()
	var speed=(z.speed+minf(1.2,0.065*wave))
	if z.kind=="Läufer": speed*=1.62
	if z.slow>0: speed*=0.48
	if z.crawl: speed*=0.46
	if z.special<=0 and dist<9 and exposed:
		z.special=6.0
		if z.kind in ["Brecher","Taucher"]:
			z.charge=dir; z.rush=1.18
			audio.play_sfx("roar")
		elif z.kind=="Echogeber":
			z.rush=1.75; z.charge=dir; audio.play_sfx("roar",0.67)
			var ring=Actor.pivot(z.node,Vector3.ZERO)
			for i in 32:
				var a=i*TAU/32
				var mark=Actor.part(yard,ring,Vector3(cos(a),0.018,sin(a)),Vector3(0.026,0.025,0.165),"!ff674d")
				mark.rotation.y=-a
			var tween=ring.create_tween()
			tween.tween_property(ring,"scale",Vector3.ONE*(5.6/z.scale),1.75)
			tween.tween_callback(ring.queue_free)
		elif z.kind=="Rufer":
			yard.arrivals.next_warning=yard.arrivals.clock
			for o in enemies: o.speed=minf(2.6,o.speed+0.18)
			audio.play_sfx("roar")
		elif z.kind=="Lotsin":
			z.rush=1.26; z.charge=dir; audio.play_sfx("roar")
			var beam=Actor.part(yard,z.node,Vector3(0,0.05,-3.6),Vector3(0.75,0.03,7.2),"!ff6942")
			var tween=beam.create_tween()
			tween.tween_interval(1.26)
			tween.tween_callback(beam.queue_free)
	if z.rush>0:
		z.rush-=dt
		dir=z.charge
		if z.kind in ["Echogeber","Lotsin"]:
			speed=0
			if z.rush<=0 and exposed:
				if z.kind=="Echogeber" and dist<5.6: damage(38)
				if z.kind=="Lotsin" and (goal-loc).dot(dir)>0 and (goal-loc).cross(dir).length()<0.94: damage(42)
		else:
			speed=0 if z.rush>0.67 else 8.3
			if dist<1.6 and z.rush<=0.67 and exposed: damage(30); z.rush=0
			elif z.rush<=0 and z.kind=="Taucher": z.slow=1.55
	elif z.wind>0:
		speed=0
		z.wind-=dt
		if z.wind<=0:
			if dist<2.08*z.scale and exposed:
				damage((28 if z.boss else 18)*(0.68 if z.arm else 1))
			z.delay=0.88
	elif dist<1.4*z.scale and z.delay<=0 and exposed:
		z.wind=0.39
	var sep=Vector3.ZERO
	for o in enemies:
		if o==z or o.rising>0: continue
		var diff=loc-o.node.position
		if diff.length_squared()<0.56: sep+=diff.normalized()*1.04
	if dist<1.02 and z.rush<=0 and exposed: speed=0
	var change_pos=(dir*speed+sep+z.push)*dt
	change_pos.y=0
	z.push=z.push.lerp(Vector3.ZERO,minf(1,dt*7))
	var next=yard.walk_surface(loc,loc+change_pos)
	n.position=next
	if dir.length_squared()>0.01: n.rotation.y=atan2(-dir.x,-dir.z)
	Actor.animate(z,dt)
	n.position.y=next.y
	if n.position.distance_to(z.mark)<0.15: z.lost+=dt
	else: z.mark=n.position; z.lost=0
	if z.lost>=2 and dist>3:
		z.exit_point=null
		z.recover=1.3
		z.lost=0

func move_player(input,sprint_key,dt):
	var direction=body.basis*input
	var speed=4.5*(1+0.05*levels[3])
	var run_speed=speed*(1.57+0.1*levels[19])
	slide_cooldown=maxf(0,slide_cooldown-dt)
	sprinting=not zoom and sprint_key and stamina>0 and input.length()>0.2 and slide_time<=0
	if slide_request>0 and sprinting and body.is_on_floor():
		slide_request=0
		if slide_cooldown<=0 and stamina>=SLIDE_COST:
			slide_time=SLIDE_DURATION
			slide_cooldown=1.12
			slide_dir=direction.normalized()
			slide_speed=minf(14.5,run_speed*1.52)
			stamina-=SLIDE_COST
			sprinting=false
			audio.play_sfx("slide")
	slide_request=maxf(0,slide_request-dt)
	if slide_time>0:
		if input.length()>0.2:
			slide_dir=slide_dir.slerp(direction.normalized(),dt*0.94) if slide_dir.dot(direction.normalized())>0 else slide_dir
		var ratio=slide_time/SLIDE_DURATION
		body.velocity=slide_dir*lerpf(3.0,slide_speed,ratio*ratio)
		slide_time=maxf(0,slide_time-dt)
	elif sprinting:
		stamina=maxf(0,stamina-dt*(11 if 2 in perks else 21))
		body.velocity=direction*run_speed
	else:
		stamina=minf(100,stamina+dt*13)
		body.velocity=direction*speed*(minf(0.95,0.6*gun().mods.ads_move_mul) if zoom else 1.0)
	body.velocity.y=-2

func update_slide_camera(dt):
	if slide_time>0 and body.is_on_wall() and body.get_wall_normal().dot(slide_dir)<-0.64:
		slide_time=0
	var low=slide_time>0
	slide_blend=move_toward(slide_blend,1.0 if low else 0.0,dt*(8.0 if low else 5.3))
	var blend=smoothstep(0,1,slide_blend)
	var height=lerpf(1.84,1.04,blend)
	if not is_equal_approx(shape.shape.height,height):
		shape.shape.height=height
		shape.position.y=height*0.5
	var walk=Vector2(body.velocity.x,body.velocity.z).length() if not low else 0.0
	bob+=dt*walk*2.7
	foot_clock-=dt
	if walk>0.35 and foot_clock<=0:
		audio.play_sfx("step")
		foot_clock=0.28 if sprinting else 0.41
	cam.position.y=1.63-0.79*blend+sin(bob)*0.024*(1.0-blend)
	cam.rotation.z=-0.047*blend

func _physics_process(dt):
	if testing: return
	step(dt)

func find_station():
	var closest=2.85
	interact=null
	for st in yard.stations:
		if st.kind=="door" and last_room not in st.pair: continue
		if st.kind!="door" and yard.room(st.p)!=last_room: continue
		if st.kind in ["gun","mystery"] and (body.position-st.p).dot(st.normal)<0: continue
		var vector=st.p+Vector3.UP*(1.68 if st.kind=="gun" else (0.8 if st.kind=="ammo" else 1.35))-cam.global_position
		var d=vector.length()
		if d<closest and (-cam.global_basis.z).dot(vector.normalized())>0.45:
			closest=d; interact=st

func step(dt):
	time+=dt
	weapon_toast_time=maxf(0.0,weapon_toast_time-dt)
	if state=="menu":
		cam.rotation.y=-0.38+0.045*sin(time*0.25)
		for z in enemies: Actor.animate(z,dt*0.27)
		return
	if state=="editor":
		if not editor_drag: editor_yaw+=dt*0.28
		editor_pivot.rotation=Vector3(editor_pitch,editor_yaw,0)
		editor_pivot.scale=Vector3.ONE*editor_zoom
		return
	if state!="fight": return
	if yard.mystery.phase!=yard.mystery.IDLE: yard.mystery.advance(dt,audio,controls.label("use"))
	hurt_time=maxf(0,hurt_time-dt); safe-=dt
	title_time-=dt; info_time-=dt; hit_time-=dt
	shot_age+=dt
	kick=maxf(0,kick-dt*(17 if gun().group==1 else 10))
	muzzle_sway=lerpf(muzzle_sway,0,dt*11)
	if hurt_time<=0: hp=minf(max_hp,hp+dt*(10+(9 if 3 in perks else 0)+2.5*levels[15]))
	var g=gun()
	if reload_time>0:
		reload_time-=dt
		if reload_time<=0:
			var moved=mini(g.reserve,mag(g)-g.ammo)
			g.ammo+=moved; g.reserve-=moved
	var input=Vector3(float(controls.held("right"))-float(controls.held("left")),0,float(controls.held("back"))-float(controls.held("forward"))).normalized()
	var stick=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
	if stick.length()>0.2: input=Vector3(stick.x,0,stick.y).limit_length(1)
	var look=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
	if look.length()>0.18:
		var amount=dt*2.7*controls.look_scale(zoom)*look.length()
		body.rotate_y(-look.x*amount)
		cam.rotation.x=clampf(cam.rotation.x-look.y*amount,-1.42,1.42)
	var secondary=controls.held("aim") or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_LEFT)>0.4
	zoom=secondary and not knife_out and knife_time<=0 and slide_time<=0 and reload_time<=0
	aim_fraction=move_toward(aim_fraction,1.0 if zoom else 0.0,dt*(10 if gun().group in [0,1] else 7)*g.mods.ads_mul)
	var sprint_key=controls.held("sprint") or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_SHOULDER)
	move_player(input,sprint_key,dt)
	var target_fov=(g.mods.zoom_fov if g.mods.zoom_fov>0 else 60.0) if zoom else (75.0+slide_blend*9.0)
	cam.fov=lerpf(cam.fov,target_fov,minf(1,dt*12))
	for z in enemies:
		if z.rising>0: continue
		var offset=body.position-z.node.position
		offset.y=0
		if offset.length()<0.82: body.velocity+=offset.normalized()*(0.82-offset.length())*13
	body.move_and_slide()
	if body.position.y< (-5.0 if winter else -1.0): body.position=yard.center(last_room)+Vector3.UP
	var now=yard.room(body.position)
	if now!=last_room: last_room=now; yard.repath(now)
	update_slide_camera(dt)
	var primary=controls.held("fire") or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>0.4
	var old_knife=knife_time
	if knife_out and (primary or secondary): begin_knife(secondary)
	if knife_time>0:
		var old_t=1-knife_time/knife_duration
		var pause_time=minf(contact_time,dt)
		contact_time-=pause_time
		knife_time=maxf(0,knife_time-dt+pause_time)
		sweep_blade(old_t,1-knife_time/knife_duration)
	trigger(primary and not knife_out and knife_time<=0 and old_knife<=0,dt)
	find_station()
	var inspecting=interact!=null and interact.kind in ["gun","perk","mystery","bench","ammo"] and not zoom and not primary and shot_age>.45
	inspect_station=move_toward(inspect_station,1. if inspecting else 0.,dt*(5. if inspecting else 12.))
	position_gun()
	last_threat-=dt
	if last_threat<=0 and not enemies.is_empty():
		audio.play_sfx("groan",randf_range(0.85,1.3))
		last_threat=randf_range(3.0,6.0)
	yard.arrivals.tick(self,dt)
	for i in range(enemies.size()-1,-1,-1):
		var z=enemies[i]
		if z.hp<=0: eliminate(z)
		else: advance_enemy(z,dt)
	if state=="fight" and enemies.is_empty() and spawn_list.is_empty(): finish_wave()

func studio():
	winter=false
	start(true,752)
	await get_tree().physics_frame
	title_time=0
	info_time=0
	if OS.get_cmdline_user_args().has("--props"):
		winter=true
		start(true,654)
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
		for pair in [["optic",4],["muzzle",2],["underbarrel",1],["magazine",2],["stock",3]]:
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
		cam.fov=75
		cam.position=Vector3.UP*1.63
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
	start(true,752)
	await get_tree().physics_frame
	title_time=0
	info_time=0
	for id in [0,3,5,6,11,16,17,18,22,29]:
		weapons[slot]=loaded(id)
		equip()
		await screenshot("study"+str(id))
		if id in [5,16,17]:
			aim_fraction=1
			cam.fov=60
			position_gun()
			await screenshot("iron"+str(id))
			cam.fov=75
			aim_fraction=0
	award_weapon_xp(22,5000)
	equip_attachment(22,"optic",4)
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
	var take_pictures=OS.get_cmdline_user_args().has("--capture")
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
	if take_pictures: await screenshot("menu")
	if not await check_controls(take_pictures): return fail("controls")
	if not await check_frost(take_pictures): return fail("Frostwacht")
	winter=false
	for n in range(1,1001):
		var plan=R.wave(n,1,false,"")
		if plan.queue.is_empty() or plan.queue.size()>141: return fail("wave count")
		if n==10 and plan.queue.size()!=28: return fail("boss count")
	var seen_day=false
	for i in 8:
		start(true,1000+i)
		if take_pictures and not seen_day and not yard.night and not yard.storm:
			seen_day=true
			title_time=0
			info_time=0
			cam.rotation.x=.18
			await screenshot("hafen_tag")
			cam.rotation.x=0.
		if not check_layout(i==0): return fail("harbor layout")
		for st in yard.stations.duplicate():
			if st.kind=="door": yard.unlock(st)
		yard.repath(9)
		if yard.opened.size()!=16: return fail("map unreachable")
		await get_tree().physics_frame
		if i==0:
			if check_passages()!=yard.layout.LINKS.size()*2: return fail("harbor crossings")
			print("PASS: Harbor, 50 passage directions")
	start(true,752)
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
		Actor.Guns.eject(held,gun().group)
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
	shoot()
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
	if state!="fight" or gun().tune!=1 or not yard.power or gun().level!=1 or perks.size()!=1 or weapons.size()!=2: return fail("shop")
	for v in radio_order:
		for st in yard.stations:
			if st.kind=="radio" and st.id==v: interact=st; use()
	for st in yard.stations:
		if st.kind=="tower": interact=st; use()
	if not echo: return fail("radio")
	wave=9; next_wave()
	if boss!="Echogeber": return fail("echo")
	finish_wave()
	if state!="draft": return fail("endless stopped")
	choice(1)
	if boss!="Taucher": return fail("missing deferred boss")
	if 5 in perks:
		damage(500)
		if 5 in perks or hp!=max_hp: return fail("self revive")
		safe=0
	damage(500)
	if state!="dead": return fail("death")
	start(false,333); echo=true; next_wave(); finish_wave()
	if state!="win": return fail("win")
	# Check ordinary gameplay without injecting kills, including navigation.
	start(true,654)
	await get_tree().physics_frame
	for tick in 2400:
		if state=="dead": break
		step(1.0/60.0)
	if state!="dead": return fail("unattended player survived")
	start(true,654)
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
	if not await check_gunsmith(take_pictures): return fail("gunsmith")
	await get_tree().process_frame
	print("PASS NACHTSCHICHT: 1000 waves, 8 maps, hits, instant next wave, 6 dispensers, upgrades, radio, bosses, loss, victory")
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
	if controls.keys.reload!=-MOUSE_BUTTON_XBUTTON1 or controls.keys.back!=KEY_W or controls.look_scale(true)!=3.0: return false
	controls.reset()
	_input(e)
	if state!="menu": return false
	print("PASS: key swap, mouse binding, cancel, slider, profile round trip")
	return true

# Walk each individual connection, including the turns and each side of a fork.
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
	return spacing>18. and seen.size()==14 and supplies==[8,7] and guns.size()==8 and guns.get(5)==9 and guns.get(11)==12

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
	start(true,654)
	await get_tree().physics_frame
	if not check_layout(true): return false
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
	if dispensers!=6: return false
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
	for channel in radio_order:
		for st in yard.stations:
			if st.kind=="radio" and st.id==channel:
				interact=st
				use()
	for st in yard.stations:
		if st.kind=="tower":
			interact=st
			use()
	if not echo: return false
	next_wave()
	if boss!="Echogeber": return false
	finish_wave()
	if state!="draft": return false
	start(false,654)
	await get_tree().physics_frame
	if key_id()!="frost-0-1" or not yard.winter: return false
	for tick in 2400:
		if state=="dead": break
		step(1.0/60)
	if state!="dead": return false
	print("PASS: Frostwacht, both modes, 16 rooms, ",crossed," passage directions, purchases, all hatch routes, radio")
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
	start(true,752)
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
			var before=gun().pierce
			action_pressed("use")
			if gun().pierce!=before+1 or money!=0 or state!="fight" or info_time>0: return false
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
	start(true,752)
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
	start(true,752)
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
	start(true,752)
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
	for i in 42: spawn_list.append("Infizierter")
	for i in 1200:
		a.tick(self,dt)
		for enemy in enemies: advance_enemy(enemy,dt)
		if a.waiting+enemies.size()>a.MAX_ACTIVE or enemies.size()+spawn_list.size()!=43: return false
	if enemies.size()!=30 or a.waiting!=0: return false
	print("PASS: 5408 spawn positions and angles, approach and turn cancellation, warning, rise, recovery, adjacent rooms, wave 40 cap")
	return true

func check_actions(take_pictures):
	start(true,752)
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
	start(true,752)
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
	if slide_time>0 or start_pos.distance_to(body.position)<3.2 or stamina>=100: return false
	slide_request=0.1
	move_player(Vector3.FORWARD,true,dt)
	if slide_time>0: return false
	for i in 20: update_slide_camera(dt)
	if not is_equal_approx(shape.shape.height,1.84): return false
	slide_cooldown=0
	body.position=yard.gates[Vector2i(5,9)].p+Vector3.BACK*.72
	slide_request=0.15
	for i in 8:
		move_player(Vector3.FORWARD,true,dt)
		body.move_and_slide()
		update_slide_camera(dt)
	if slide_time>0 or yard.room(body.position)!=9: return false
	# Check the actual shortcuts as well as slide/knife overlap.
	var key_event=InputEventKey.new()
	key_event.pressed=true
	key_event.keycode=KEY_3
	_input(key_event)
	if not knife_out: return false
	_input(key_event)
	key_event.keycode=KEY_CTRL
	slide_cooldown=0
	stamina=100
	_input(key_event)
	move_player(Vector3.BACK,true,dt)
	key_event.keycode=KEY_F
	_input(key_event)
	if knife_time<=0 or slide_time<=0: return false
	for tick in 50: step(dt)
	if knife_time>0 or slide_time>0 or not held.visible: return false
	key_event.keycode=KEY_C
	_input(key_event)
	slide_cooldown=0
	stamina=SLIDE_COST-1
	move_player(Vector3.BACK,true,dt)
	if slide_time>0: return false
	print("PASS: sweep, thrust, recovery, door occlusion, ammo, slide height, stamina, cooldown, wall stop")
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
	if weapon_level(16)!=Arsenal.MAX_LEVEL or weapon_level(22)!=Arsenal.MAX_LEVEL: return false
	for pair in [["optic",4],["muzzle",2],["underbarrel",3],["magazine",3],["stock",3]]:
		if not equip_attachment(16,pair[0],pair[1]): return false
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
	Arsenal.write_to(cfg,test_xp,test_load)
	var copy=ConfigFile.new()
	if copy.parse(cfg.encode_to_text())!=OK: return false
	var restored=Arsenal.restore_from(copy)
	if restored.xp.get(16,0)!=5100 or restored.loadouts.has(0): return false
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

func fail(reason):
	printerr("TEST FAILED: ",reason)
	get_tree().quit(1)

func screenshot(tag):
	for i in 10: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/"+tag+".png"))
